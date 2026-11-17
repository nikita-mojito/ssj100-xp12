
defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed")) 
defineProperty("AoA", globalPropertyf("sim/flightmodel2/misc/AoA_angle_degrees")) 
defineProperty("angle", globalPropertyf("misc/AoA")) 

defineProperty("flight_time", globalPropertyf("flight_time")) -- flight time

defineProperty("power", globalPropertyf("power"))
defineProperty("avionics", globalPropertyf("sim/cockpit/electrical/avionics_on"))

defineProperty("PSI", globalPropertyf("sim/cockpit2/gauges/actuators/barometer_setting_in_hg_pilot")) -- pressure
defineProperty("pressure", globalPropertyf("pressure")) -- pressure dispayed
defineProperty("PS", globalPropertyf("misc/PS")) -- pressure to dispay
defineProperty("baroWarning", globalPropertyi("sim/cockpit2/gauges/actuators/barometer_setting_warn_pilot"))
defineProperty("baroStd", globalPropertyi("sim/cockpit2/gauges/actuators/barometer_setting_is_std_pilot"))
defineProperty("baroClock", globalPropertyf("sim/time/total_flight_time_sec"))
local savedBaro = nil
local lastBaroStd = get(baroStd) ~= 0
local lastQnh = get(PSI)
local STD_IN_HG = 29.92
local function isStdBaro()
	return math.abs(get(PSI) - STD_IN_HG) < 0.005
end

defineProperty("gpu", globalPropertyf("sim/cockpit/electrical/gpu_on"))
defineProperty("gpu1", globalPropertyf("elec/gpu1"))
defineProperty("RA", globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")) 
defineProperty("GR", globalPropertyf("ground")) 


-- XP12 thrust capacity belongs to each engine. Never write legacy acf_tmax:
-- its scalar setter changes all engines. Keep the original curve per RUD.
local thrustClock = globalPropertyf("sim/time/total_flight_time_sec")
local thrustPaused = globalPropertyi("sim/time/paused")
local thrustReplay = globalPropertyi("sim/time/is_in_replay")
local thrustArrayAPI = type(globalPropertyfa) == "function"
local function thrustArray(path)
    if thrustArrayAPI then return {native = globalPropertyfa(path)} end
    -- SASL 2 has no array get/set overloads; its native bindings use [0..15].
    local elements = {}
    for i = 1, 2 do elements[i] = globalPropertyf(path .. "[" .. (i - 1) .. "]", -1) end
    return {elements = elements}
end
local function thrustGet(array, i)
    if array.native then return get(array.native, i) end
    return get(array.elements[i])
end
local function thrustSet(array, i, value)
    if array.native then set(array.native, value, i)
    else set(array.elements[i], value) end
end
local thrustCommand = thrustArray("sim/cockpit2/engine/actuators/throttle_ratio")
local thrustMaximum = thrustArray("sim/aircraft/engine/acf_tmax_per_engine")
local thrustN1 = thrustArray("sim/flightmodel/engine/ENGN_N1_")
local thrustN2 = thrustArray("sim/flightmodel/engine/ENGN_N2_")
local thrustFF = thrustArray("sim/flightmodel/engine/ENGN_FF_")
local thrustUse = thrustArray("sim/flightmodel/engine/ENGN_thro_use")
local thrustQNH = globalPropertyf("sim/weather/barometer_current_inhg")
local thrustRequested, thrustLastLever = {}, {}
local thrustNextDiagnostic, thrustNextWarning = 0, 0
local function thrustFinite(value)
    return type(value) == "number" and value == value
        and value ~= math.huge and value ~= -math.huge
end
-- Real SaM146 quadrant calibration (tuned 2026-11-17, flight-verified):
-- the CLB detent at 75% lever travel carries the 74.48 kN climb rating; with
-- the starter.lua detent mapping (use = 0.96 there) thrust is 71.5 kN - the
-- real climb rating. Full travel keeps the 78 kN takeoff rating; zero travel
-- keeps the 17 kN idle capacity.
local thrustOAT = globalPropertyf("sim/weather/temperature_ambient_c")
local function thrustForLever(lever)
    -- Native N1 follows ENGN_thro_use, not frac: 2026-11-17 flight data
    -- showed +11% TMAX at equal use moving N1 by ~1. Thrust here is only
    -- the capacity per lever position; N1 stays with the starter.lua map
    -- (detent 0.75 -> use 0.96).
    if lever <= 0.75 then
        return 17000 + 57479 * (lever / 0.75)
    end
    return 74479 + 3521 * ((lever - 0.75) / 0.25)
end
local function updateIndependentThrust()
    if get(thrustPaused) ~= 0 or get(thrustReplay) ~= 0 then return end
    local now, changed, problem = get(thrustClock), false, false
    local prior = {thrustGet(thrustMaximum, 1), thrustGet(thrustMaximum, 2)}
    for i = 1, 2 do
        -- Read back last frame's write before repairing it. A later writer or
        -- an unsupported binding must be visible, not masked by this update.
        if thrustRequested[i] and (not thrustFinite(prior[i])
            or math.abs(prior[i] - thrustRequested[i]) > 1) then problem = true end
        local lever = thrustGet(thrustCommand, i)
        if thrustFinite(lever) and lever >= 0 then
            lever = math.max(0, math.min(1, lever))
            local requested = thrustForLever(lever)
            local other = i == 1 and 2 or 1
            local beforeOther = thrustGet(thrustMaximum, other)
            if not thrustFinite(prior[i]) or math.abs(thrustGet(thrustMaximum, i) - requested) > 0.01 then
                thrustSet(thrustMaximum, i, requested)
                local afterOther = thrustGet(thrustMaximum, other)
                if thrustFinite(beforeOther) and thrustFinite(afterOther)
                    and math.abs(afterOther - beforeOther) > 0.01 then problem = true end
            end
            thrustRequested[i] = requested
            if not thrustLastLever[i] or math.abs(lever - thrustLastLever[i]) > 0.02 then changed = true end
            thrustLastLever[i] = lever
            local actual = thrustGet(thrustMaximum, i)
            if not thrustFinite(actual) or math.abs(actual - requested) > 1 then problem = true end
        else problem = true end
    end
    if problem and now >= thrustNextWarning then
        print(string.format("[SSJ THRUST v26] WRITE_MISMATCH PREV=%.0f/%.0f READ=%.0f/%.0f WANT=%.0f/%.0f API=%s",
            prior[1], prior[2], thrustGet(thrustMaximum, 1), thrustGet(thrustMaximum, 2),
            thrustRequested[1] or -1, thrustRequested[2] or -1, thrustArrayAPI and "SASL3_ARRAY" or "SASL2_INDEX"))
        thrustNextWarning = now + 5
    end
    if now >= thrustNextDiagnostic and (changed or now >= thrustNextDiagnostic + 8) then
        print(string.format("[SSJ THRUST v26] OAT=%.1f QNH=%.2f RUD=%.4f/%.4f USE=%.4f/%.4f TMAX=%.0f/%.0f WANT=%.0f/%.0f N1=%.2f/%.2f N2=%.2f/%.2f FF_KGH=%.1f/%.1f",
            get(thrustOAT), get(thrustQNH),
            thrustGet(thrustCommand, 1), thrustGet(thrustCommand, 2),
            thrustGet(thrustUse, 1), thrustGet(thrustUse, 2),
            thrustGet(thrustMaximum, 1), thrustGet(thrustMaximum, 2),
            thrustRequested[1] or -1, thrustRequested[2] or -1,
            thrustGet(thrustN1, 1), thrustGet(thrustN1, 2), thrustGet(thrustN2, 1), thrustGet(thrustN2, 2),
            3600 * thrustGet(thrustFF, 1), 3600 * thrustGet(thrustFF, 2)))
        thrustNextDiagnostic = now + 2
    end
end
print("[SSJ THRUST v26] curve: 0->17kN idle, 0.75->74.48kN CLB rating (use 0.96 via starter.lua => 71.5kN, N1 89), 1.0->78kN TOGA; N1 follows USE not frac; "
    .. (thrustArrayAPI and "SASL3_ARRAY" or "SASL2_INDEX"))

function update()
	
	set(angle, get(AoA)*2+5)
	
	-- Thrust: same curve, separate RUD and indexed maximum per engine.
	updateIndependentThrust()
	
	-- The 3D BARO pushbutton writes the native is_std flag directly. Detect both
	-- edges here; lastQnh preserves the value even if X-Plane also changed PSI.
	local std=get(baroStd)~=0
	if std~=lastBaroStd then
		if std then
			savedBaro=lastQnh
			set(PSI,STD_IN_HG)
		elseif savedBaro~=nil then
			set(PSI,savedBaro)
			lastQnh=savedBaro
			savedBaro=nil
		end
		lastBaroStd=std
	elseif not std then
		lastQnh=get(PSI)
	end

	-- Pressure. A zero value hides the PFD numeric field during the dark
	-- half-cycle. The native warning follows the FMS transition altitude/level.
	local QNH=33.865*get(PSI)
	local blinkOff=get(baroWarning)~=0 and (get(baroClock)%1)<0.5
	set(pressure, blinkOff and 0 or 100*get(PSI)*(1-get(PS))+QNH*get(PS))
		
	-- Avionics
	--if get(power)==0 then set(avionics, 0) end
	
	--	GPU
	if get(speed)>2 then set(gpu, 0) set(gpu1, 0) end
	
	set(GR, 1.05-get(RA)/760)
end

QNHPSI = findCommand("QNHPSI")
function QNHPSI_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(baroStd,get(baroStd)==0 and 1 or 0)
	end
return 0
end
registerCommandHandler(QNHPSI, 0, QNHPSI_handler)

-- The 3D knob issues barometer_2992, whose native action only writes 29.92.
-- Consume it before X-Plane and provide the actual push-to-STD/push-to-QNH logic.
local function baroPushHandler(phase)
	if phase==0 then set(baroStd,get(baroStd)==0 and 1 or 0) end
	return 0
end
for _,name in ipairs({"sim/instruments/barometer_2992","sim/instruments/barometer_std"}) do
	local command=findCommand(name)
	if command~=nil then registerCommandHandler(command,1,baroPushHandler) end
end







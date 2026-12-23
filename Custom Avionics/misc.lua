defineProperty("frame_time", globalPropertyf("frame_time"))
defineProperty("pause", globalPropertyf("sim/time/paused"))
defineProperty("gload", globalPropertyf("sim/flightmodel/forces/g_nrml"))
defineProperty("power", globalPropertyf("power")) -- is power on

defineProperty("view", globalPropertyf("sim/graphics/view/view_is_external"))
defineProperty("onground", globalPropertyf("sim/flightmodel/failures/onground_any"))
defineProperty("reverse", globalPropertyf("sim/cockpit/warnings/annunciators/reverser_on"))

-- Radio system behavior aligned with the SSJ-100 RLE:
-- RMP1 and RMP2 are linked: selecting VHF on either panel updates both panels.
-- VHF2 remains on receive; its receiver/audio selection cannot be switched off here.
-- RMP2 has power only when both the RMP1 supply and its own power switch are ON.
defineProperty("vhf1RxSwitch", globalPropertyf("radio/vhf1/rx_switch"))
defineProperty("vhf2RxSwitch", globalPropertyf("radio/vhf2/rx_switch"))
defineProperty("radioRxCom1", globalPropertyi("sim/cockpit2/radios/actuators/audio_selection_com1"))
defineProperty("radioRxCom2", globalPropertyi("sim/cockpit2/radios/actuators/audio_selection_com2"))
defineProperty("rmp1PowerSwitch", globalPropertyf("radio/left/switch"))
defineProperty("rmp2PowerSwitch", globalPropertyf("radio/right/switch"))
defineProperty("rmp2Powered", globalPropertyf("radio/rmp2/powered"))

defineProperty("rmpLeftVhf1", globalPropertyf("radio/rmp_left/vhf1"))
defineProperty("rmpLeftVhf2", globalPropertyf("radio/rmp_left/vhf2"))
defineProperty("rmpRightVhf1", globalPropertyf("radio/rmp_right/vhf1"))
defineProperty("rmpRightVhf2", globalPropertyf("radio/rmp_right/vhf2"))
defineProperty("rmpBtnLeftVhf1", globalPropertyf("radio/rmp/button/left/vhf1"))
defineProperty("rmpBtnLeftVhf2", globalPropertyf("radio/rmp/button/left/vhf2"))
defineProperty("rmpBtnRightVhf1", globalPropertyf("radio/rmp/button/right/vhf1"))
defineProperty("rmpBtnRightVhf2", globalPropertyf("radio/rmp/button/right/vhf2"))

local rmpLeftSelectedVhf = get(rmpLeftVhf2) >= 0.5 and 2 or 1
local rmpRightSelectedVhf = get(rmpRightVhf2) >= 0.5 and 2 or 1

local function writeRmpSelections()
    local leftOne = rmpLeftSelectedVhf == 1 and 1 or 0
    local leftTwo = 1 - leftOne
    local rightOne = rmpRightSelectedVhf == 1 and 1 or 0
    local rightTwo = 1 - rightOne
    set(rmpLeftVhf1, leftOne)
    set(rmpLeftVhf2, leftTwo)
    set(rmpRightVhf1, rightOne)
    set(rmpRightVhf2, rightTwo)
end

local function updateRmpSelection()
    -- Each RMP selects its own transmitter; consume the OBJ toggle as a click pulse.
    if get(rmpBtnLeftVhf1) >= 0.5 then rmpLeftSelectedVhf = 1 end
    if get(rmpBtnLeftVhf2) >= 0.5 then rmpLeftSelectedVhf = 2 end
    if get(rmpBtnRightVhf1) >= 0.5 then rmpRightSelectedVhf = 1 end
    if get(rmpBtnRightVhf2) >= 0.5 then rmpRightSelectedVhf = 2 end

    if get(rmpBtnLeftVhf1) ~= 0 then set(rmpBtnLeftVhf1, 0) end
    if get(rmpBtnLeftVhf2) ~= 0 then set(rmpBtnLeftVhf2, 0) end
    if get(rmpBtnRightVhf1) ~= 0 then set(rmpBtnRightVhf1, 0) end
    if get(rmpBtnRightVhf2) ~= 0 then set(rmpBtnRightVhf2, 0) end

    writeRmpSelections()
end

local function updateVhfReceiveAndRmpPower()
    -- VHF1 receive is controlled by its existing mode property (0=TX/RX, 1=TX-only).
    local rx1 = get(vhf1RxSwitch) < 0.5 and 1 or 0
    if get(radioRxCom1) ~= rx1 then set(radioRxCom1, rx1) end

    -- VHF2 is deliberately receive-enabled at all times per the requested system setup.
    if get(vhf2RxSwitch) ~= 0 then set(vhf2RxSwitch, 0) end
    if get(radioRxCom2) ~= 1 then set(radioRxCom2, 1) end

    local leftPowered = get(rmp1PowerSwitch) >= 0.5
    local powered = (leftPowered and get(rmp2PowerSwitch) >= 0.5) and 1 or 0
    if get(rmp2Powered) ~= powered then set(rmp2Powered, powered) end

end

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

defineProperty("X", globalPropertyf("sim/graphics/view/pilots_head_x"))
defineProperty("Y", globalPropertyf("sim/graphics/view/pilots_head_y"))
defineProperty("Z", globalPropertyf("sim/graphics/view/pilots_head_z"))
defineProperty("turbic", globalPropertyf("sim/weather/wind_turbulence_percent"))

defineProperty("wiper_speed", globalPropertyi("sim/cockpit2/switches/wiper_speed_switch[0]"))
defineProperty("wiper_speed_right", globalPropertyi("sim/cockpit2/switches/wiper_speed_switch[1]"))
defineProperty("wiper", globalPropertyf("misc/wiper"))
defineProperty("wiper_right", createGlobalPropertyf("misc/wiper_right", get(wiper)))
defineProperty("rain", globalPropertyf("sim/weather/aircraft/precipitation_on_aircraft_ratio"))

defineProperty("mapson", globalPropertyf("misc/mapson"))
defineProperty("map1", globalPropertyf("misc/map1"))
defineProperty("map2", globalPropertyf("misc/map2"))
defineProperty("map3", globalPropertyf("misc/map3"))
defineProperty("map4", globalPropertyf("misc/map4"))
defineProperty("map5", globalPropertyf("misc/map5"))
defineProperty("map6", globalPropertyf("misc/map6"))
defineProperty("map7", globalPropertyf("misc/map7"))
defineProperty("map8", globalPropertyf("misc/map8"))
defineProperty("map9", globalPropertyf("misc/map9"))
defineProperty("map10", globalPropertyf("misc/map10"))
defineProperty("map11", globalPropertyf("misc/map11"))
defineProperty("map12", globalPropertyf("misc/map12"))
defineProperty("map13", globalPropertyf("misc/map13"))
defineProperty("map14", globalPropertyf("misc/map14"))
defineProperty("map15", globalPropertyf("misc/map15"))
local map={map1, map2, map3, map4, map5, map6, map7, map8, map9, map10, map11, map12, map13, map14, map15}

defineProperty("ins1", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[1]"))

defineProperty("throttle", globalPropertyf("misc/throttle"))
defineProperty("req", globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[0]"))
-- Separate engine 2 lever animation; the A/T updates its throttle ratio.
defineProperty("throttleRight", createGlobalPropertyf("misc/throttle_right", 0))
defineProperty("reqRight", globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[1]"))
-- Mouse commands use signed travel; native engine requests use 0..1 magnitude.
-- The reverse selector belongs to each engine, independently of bucket travel.
defineProperty("leverCommandLeft", createGlobalPropertyf("ssj100/controls/throttle_left", 0))
defineProperty("leverCommandRight", createGlobalPropertyf("ssj100/controls/throttle_right", 0))
defineProperty("leverModeLeft", globalPropertyi("sim/cockpit2/engine/actuators/prop_mode[0]"))
defineProperty("leverModeRight", globalPropertyi("sim/cockpit2/engine/actuators/prop_mode[1]"))
defineProperty("leverReplay", globalPropertyi("sim/time/is_in_replay"))

local throttleLevers = {
    {command = leverCommandLeft, request = req, mode = leverModeLeft,
        visual = throttle, published = get(leverCommandLeft)},
    {command = leverCommandRight, request = reqRight, mode = leverModeRight,
        visual = throttleRight, published = get(leverCommandRight)}
}

local function limitLever(value)
    if value ~= value then return 0 end
    return math.max(-1, math.min(1, value))
end

local function setLeverIfChanged(property, value)
    if math.abs(get(property) - value) > 0.000001 then
        set(property, value)
    end
end

local function updateThrottleLevers()
    for _, lever in ipairs(throttleLevers) do
        local command = get(lever.command)
        -- Only an external mouse edit is a command. Publishing feedback must
        -- never reassert a previous throttle or fight hardware / autothrottle.
        if get(leverReplay) == 0
            and math.abs(command - lever.published) > 0.000001 then
            command = limitLever(command)
            setLeverIfChanged(lever.mode, command < 0 and 3 or 1)
            setLeverIfChanged(lever.request, math.abs(command))
        end

        -- Use the same native request as the working forward-thrust animation.
        -- IDLE = 0, TOGA = 1: no half-range offset or artificial N1 writes.
        local request = get(lever.request)
        local magnitude = math.min(1, math.abs(request))
        local reversing = get(lever.mode) == 3 or request < 0
        local position = reversing and -magnitude or magnitude
        setLeverIfChanged(lever.visual, position)
        setLeverIfChanged(lever.command, position)
        lever.published = get(lever.command)
    end
end

defineProperty("flap_lever", globalPropertyf("sim/cockpit2/controls/flap_ratio[0]"))
defineProperty("speedbrake_lever", globalPropertyf("sim/cockpit2/controls/speedbrake_ratio"))
defineProperty("flap_rqst", globalPropertyf("flaps/req"))
defineProperty("flap_handle_rqst", globalPropertyf("sim/flightmodel/controls/flaprqst"))
defineProperty("flap_pos_disp", globalPropertyf("flaps/pos"))
defineProperty("flap_deg", globalPropertyf("sim/flightmodel2/wing/flap1_deg[0]"))

-- Flap detent angles in degrees (as commanded by the FBW in FBW.lua) and where
-- each detent has to land on the ECAM indicator scale. The ECAM FLAPS
-- annunciators in the .acf are driven by bands on flaps/pos:
--   FLAPS0  <0.10 | 05 0.10-0.24 | 1  0.24-0.35 | 15 0.35-0.49 | 2 0.49-0.60
--   FLAPS25 0.60-0.75 | 3 0.75-0.80 | 35 0.80-0.90 | FULL >0.90
-- The anchors are the band centres, not detent/4: a raw 0.75 for detent 3 sits
-- exactly on the FLAPS25/FLAPS3 edge (both use a strict comparison, so neither
-- annunciator lights), and a raw angle/40 ratio puts detents 1/2/3 at
-- 0.125/0.375/0.625 - right on top of the half-step "in transit" images.
-- Interpolating between the anchors also makes travel sweep the half-step
-- annunciators in the correct order.
local FLAP_DEG  = {0, 5, 15, 25, 40}
local FLAP_DISP = {0, 0.29, 0.545, 0.775, 1}

-- physical flap angle (deg) -> ECAM indicator scale
local function flap_disp(deg)
	if deg <= FLAP_DEG[1] then return FLAP_DISP[1] end
	for i = 2, #FLAP_DEG do
		if deg <= FLAP_DEG[i] then
			local k = (deg - FLAP_DEG[i - 1]) / (FLAP_DEG[i] - FLAP_DEG[i - 1])
			return FLAP_DISP[i - 1] + k * (FLAP_DISP[i] - FLAP_DISP[i - 1])
		end
	end
	return FLAP_DISP[#FLAP_DISP]
end

defineProperty("lock", globalPropertyf("door/lock"))
defineProperty("angle", globalPropertyf("door/angle"))

defineProperty("regime", globalPropertys("misc/regime"))
defineProperty("vol", globalPropertys("misc/volume"))
defineProperty("version", globalPropertys("misc/version"))
defineProperty("easy", globalPropertyf("easy"))

defineProperty("lock1", globalPropertyf("prep/lock1"))
defineProperty("lock2", globalPropertyf("prep/lock2"))
defineProperty("lock3", globalPropertyf("prep/lock3"))
defineProperty("lock4", globalPropertyf("prep/lock4"))
defineProperty("lock5", globalPropertyf("prep/lock5"))
defineProperty("lock6", globalPropertyf("prep/lock6"))
local lock={lock1, lock2, lock3, lock4, lock5, lock6}

defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed"))

defineProperty("chair1", globalPropertyf("animations/chair1"))
defineProperty("chair2", globalPropertyf("animations/chair2"))
defineProperty("blade1", globalPropertyf("animations/blade1"))
defineProperty("blade2", globalPropertyf("animations/blade2"))

defineProperty("volume", globalPropertyf("volumeX"))
--defineProperty("snow", globalPropertyf("misc/snow"))
--defineProperty("temperature", globalPropertyf("sim/weather/temperature_ambient_c"))




local m=0
timer=100
set(version, "v4.0 dev")

-- BEGIN SSJ SMOOTH COCKPIT SWITCHES v5
-- Visual followers only: commands, systems and sound use their original
-- datarefs. Most requested switches take 0.3 s; each flap detent takes 0.5 s.
-- Gear, the cockpit door and ENG MASTER take 1 s. Pressure units and both RMP
-- power switches take 0.5 s. Smoothstep easing matches ENG MASTER; reversals
-- start where displayed.
local updateCockpitSwitches
do
    local DEFAULT_TRAVEL_SECONDS = 1.0
    local clock = globalPropertyf("sim/time/total_flight_time_sec")
    local states = {
        {sourcePath = "sim/cockpit2/switches/landing_lights_switch[0]", sourceKind = "f", name = "landing", seconds = 0.3, low = 0, high = 1, step = 1},
        {sourcePath = "sim/cockpit2/switches/landing_lights_switch[1]", sourceKind = "f", name = "landing_right", seconds = 0.3, low = 0, high = 1, step = 1},
        {sourcePath = "lights/taxi_switch", sourceKind = "f", name = "taxi", seconds = 0.3, low = 0, high = 1, step = 1},
        {sourcePath = "sim/cockpit2/switches/strobe_lights_on", sourceKind = "i", name = "strobe", seconds = 0.3, low = 0, high = 1, step = 1},
        {sourcePath = "sim/cockpit2/switches/beacon_on", sourceKind = "i", name = "beacon", seconds = 0.3, low = 0, high = 1, step = 1},
        {sourcePath = "sim/cockpit2/switches/navigation_lights_on", sourceKind = "i", name = "nav", seconds = 0.3, low = 0, high = 1, step = 1},
        {sourcePath = "lights/flood", sourceKind = "f", name = "flood_switch", seconds = 0.3, low = 0, high = 1, step = 0.5},
        {sourcePath = "door/lock", sourceKind = "f", name = "ckpt_door", low = 0, high = 1, step = 1},
        {sourcePath = "xap/steering_status", sourceKind = "f", name = "nosewheel_steering", seconds = 0.3, low = 0, high = 1, step = 1},
        {sourcePath = "misc/PS", sourceKind = "f", name = "pressure_units", seconds = 0.5, low = 0, high = 1, step = 1},
        {sourcePath = "radio/left/switch", sourceKind = "f", name = "radio", seconds = 0.5, low = 0, high = 1, step = 1},
        {sourcePath = "but/ice/wing", sourceKind = "f", name = "wing_anti_ice", seconds = 0.3, low = 0, high = 2, step = 1},
        {sourcePath = "but/ice/ignite0", sourceKind = "f", name = "ignition_left", seconds = 0.3, low = 0, high = 2, step = 1},
        {sourcePath = "but/ice/ignite1", sourceKind = "f", name = "ignition_right", seconds = 0.3, low = 0, high = 2, step = 1},
        {sourcePath = "hyd/sys1", sourceKind = "f", name = "hydraulic_1", seconds = 0.3, low = 0, high = 2, step = 1},
        {sourcePath = "hyd/sys2", sourceKind = "f", name = "hydraulic_2", seconds = 0.3, low = 0, high = 2, step = 1},
        {sourcePath = "hyd/sys3", sourceKind = "f", name = "hydraulic_3", seconds = 0.3, low = 0, high = 2, step = 1},
        {sourcePath = "hyd/sys4", sourceKind = "f", name = "hydraulic_4", seconds = 0.3, low = 0, high = 2, step = 1},
        {sourcePath = "sim/cockpit2/EFIS/EFIS_1_selection_pilot", sourceKind = "i", name = "efis_1", seconds = 0.3, low = 0, high = 2, step = 1},
        {sourcePath = "sim/cockpit2/EFIS/EFIS_2_selection_pilot", sourceKind = "i", name = "efis_2", seconds = 0.3, low = 0, high = 2, step = 1},
        {sourcePath = "sim/cockpit2/radios/actuators/HSI_source_select_pilot", sourceKind = "i", name = "hsi_source", seconds = 0.3, low = 0, high = 2, step = 1, positions = {[0] = 0, [2] = 1, [1] = 2}},
        {sourcePath = "eng/starter", sourceKind = "f", name = "engine_start_selector", seconds = 0.3, low = -1, high = 1, step = 1},
        {sourcePath = "sim/cockpit/radios/transponder_mode", sourceKind = "i", name = "transponder", seconds = 0.3, low = 0, high = 5, step = 1},
        {sourcePath = "misc/wiper", sourceKind = "f", name = "wiper_selector", seconds = 0.3, low = 0, high = 4, step = 1},
        {sourcePath = "misc/wiper_right", sourceKind = "f", name = "wiper_selector_right", seconds = 0.3, low = 0, high = 4, step = 1},
        {sourcePath = "misc/voltmeter", sourceKind = "f", name = "voltmeter_selector", seconds = 0.3, low = 0, high = 4, step = 1},
        {sourcePath = "sim/cockpit/switches/gear_handle_status", sourceKind = "i", name = "gear_lever", low = 0, high = 1, step = 1, seconds = 1.0},
        {sourcePath = "sim/cockpit2/controls/flap_ratio[0]", sourceKind = "f", name = "flap_lever", low = 0, high = 1, step = 0.25, seconds = 0.5, detents = true},
        {sourcePath = "radio/right/switch", sourceKind = "f", name = "radio_right", seconds = 0.5, low = 0, high = 1, step = 1},
    }

    local function targetPosition(s)
        local value = get(s.source)
        if type(value) ~= "number" or value ~= value then
            return s.target or s.low
        end
        if s.positions then
            return s.positions[value] or s.target or s.low
        end
        return math.max(s.low, math.min(s.high, value))
    end

    for _, s in ipairs(states) do
        local initial = s.low
        s.visual = createGlobalPropertyf("anim/switch/" .. s.name, initial)
        s.value, s.target, s.from, s.goal = initial, initial, initial, initial
        s.elapsed, s.duration = 0, 0
    end

    local function beginSegment(s, from)
        local goal = s.target
        s.from, s.goal, s.elapsed = from, goal, 0
        -- Reversing partway shortens the stroke by the distance remaining.
        local travel = math.abs(goal - from) / s.step
        if not s.detents then travel = math.min(1, travel) end
        -- One flap detent takes 0.5 s. Longer moves use one uninterrupted
        -- curve to the selected position: 1/1.5/2 s for 2/3/4 detents.
        s.duration = (s.seconds or DEFAULT_TRAVEL_SECONDS) * travel
    end

    local previousTime = nil
    local initialized = false

    local function updateSwitches()
        if not initialized then
            -- Custom switches may be created by components after misc.lua.
            -- Bind them only once the full aircraft has completed loading.
            for _, s in ipairs(states) do
                if s.sourceKind == "i" then
                    s.source = globalPropertyi(s.sourcePath)
                else
                    s.source = globalPropertyf(s.sourcePath)
                end
            end
        end
        -- Use the aircraft's established frame-time dataref, as its other
        -- animations do. An unavailable native clock cannot freeze visuals.
        local dt = get(frame_time)
        if type(dt) ~= "number" or dt ~= dt then dt = 0 end
        local pauseState = get(pause)
        if pauseState == 1 or pauseState == true then dt = 0 end
        dt = math.max(0, math.min(1, dt))
        local now = get(clock)
        local validClock = type(now) == "number" and now == now
        local resync = not initialized or
            (validClock and previousTime ~= nil and now < previousTime)
        if validClock then previousTime = now end
        if not initialized then
            print("[SSJ SWITCH ANIM v5] FIRST_UPDATE; frame_time=", dt,
                "; strobe=", get(states[4].source),
                "; gear=", get(states[27].source),
                "; flaps=", get(states[28].source))
        end
        for _, s in ipairs(states) do
            local target = targetPosition(s)
            local value = s.value
            if resync then
                s.from, s.target, s.goal = target, target, target
                s.elapsed, s.duration = 0, 0
                value = target
            else
                if target ~= s.target then
                    s.target = target
                    beginSegment(s, s.value)
                end
                local remaining = dt
                while s.duration > 0 and s.elapsed < s.duration do
                    local used = math.min(remaining, s.duration - s.elapsed)
                    s.elapsed = math.min(s.duration, s.elapsed + used)
                    remaining = remaining - used
                    local p = s.elapsed / s.duration
                    p = p * p * (3 - 2 * p)
                    value = s.from + (s.goal - s.from) * p
                    if s.elapsed >= s.duration then
                        value = s.goal
                        if s.goal ~= s.target then
                            beginSegment(s, value)
                        else
                            break
                        end
                    end
                    if remaining <= 0 then break end
                end
                if s.duration == 0 then value = s.target end
            end
            if value ~= s.value then
                set(s.visual, value)
                s.value = value
            end
        end
        initialized = true
    end

    updateCockpitSwitches = updateSwitches
    print("[SSJ SWITCH ANIM v5] LOADED; 28 visual channels; L/R wipers and LAND independent; switches=0.3s; pressure/RMP=0.5s; gear=1s; flaps=0.5s/detent continuous")
end
-- END SSJ SMOOTH COCKPIT SWITCHES v5

function update ()
	--set(blade1, 2) set(blade2 ,1)
	if get(easy)==1 then set(regime,"archade") else set(regime, "real") end

	local vl=math.floor(10*get(volume))/10
	if vl==1 then set(vol, "default")
	else
		set(vol, (vl-1)*10)
	end




	--if get(temperature)<0 then set(snow, 1) else set(snow, 0) end


	if get(chair1)>=1 then set(chair2, math.min(0.3, get(chair2))) end

	local FT=get(frame_time)
	--------- Retter

	local LOC={X,Y,Z}
	local tur=get(turbic)
	local G=math.abs(get(gload)-1)

	if (tur>0.05 or G>0.6) and get(pause)==0 and get(onground)==0 then set(LOC[2], get(LOC[2])+0.006*tur*(math.random()-0.5)) end

	--------- Wipers
	-- Independent L/R native controllers; preserve the existing mode/speed mapping.
	if get(power)==1 then
		local selectors={wiper,wiper_right}
		local speeds={wiper_speed,wiper_speed_right}
		for side=1,2 do
			local w=get(selectors[side])
			if w==2 then set(speeds[side],0)
			elseif w==3 then set(speeds[side],1)
			elseif w==4 then set(speeds[side],2)
			elseif w==1 and get(rain)>0.1 and get(rain)<0.4 then set(speeds[side],1)
			elseif w==0 and get(rain)>0.4 then set(speeds[side],2)
			elseif w==0 or w==1 and get(rain)<0.1 then set(speeds[side],0)
			end
		end
	end

	---------- Maps
	if get(mapson)==1 then
		for i=1,15 do if m==i then set(map[i], get(ins1)) else set(map[i], 0) end end
	end


	--- Throttle

	updateThrottleLevers()

	--- Speedbrake handle: ARMED is the only negative stop. Leave 0..1 continuous.
	local speedbrake_input = get(speedbrake_lever)
	if speedbrake_input < 0 then
		local speedbrake_stop = speedbrake_input <= -0.25 and -0.5 or 0
		if math.abs(speedbrake_input - speedbrake_stop) > 0.000001 then
			set(speedbrake_lever, speedbrake_stop)
		end
	end

	--- Flap request + position display
	-- The pedestal lever drives flap_ratio. The REQUEST travels to the FBW
	-- (FBW.lua) via the Lua-owned dataref flaps/req below, NOT through
	-- sim/flightmodel/controls/flaprqst: in X-Plane 12 X-Plane drives that
	-- dataref itself from its own flap handle logic, so it overwrites our write
	-- with a stale value every frame. When the FBW then read that stale request
	-- it would self-deploy the flaps and ignore the lever. flaps/req is owned by
	-- Lua, X-Plane cannot touch it.
	-- We still mirror the lever into the sim dataref (flap_handle_rqst) so the
	-- X-Plane native aero model gets a sane value when the FBW is not driving
	-- (autopilot / FBW off), and ice.lua's anti-ice flap-retraction keeps its
	-- existing write path.
	-- The FBW turns the request into a flap angle on sim/flightmodel2/wing/flap1_deg,
	-- which is the true physical surface angle whether the FBW or the X-Plane
	-- native flap system is driving it. We normalise that angle onto the ECAM
	-- indicator scale (see flap_disp above) and publish it as flaps/pos, which
	-- the FLAPS annunciators in the .acf read, so the displayed position always
	-- matches the real flaps.
	-- Do NOT try to drive sim/cockpit2/controls/flap_handle_deploy_ratio here:
	-- X-Plane marks it read-only ("n" in Resources/plugins/DataRefs.txt), so
	-- writes are silently discarded. The annunciators used to be wired to it,
	-- which is why the indication ignored the real flap position.
	-- Four intervals between five stops: 0 / 1 / 2 / 3 / FULL.
	-- Snap the selector before sending the request to FBW and X-Plane.
	local flap_input = get(flap_lever)
	local flap_stop = math.floor(math.max(0, math.min(1, flap_input)) * 4 + 0.5) / 4
	if math.abs(flap_input - flap_stop) > 0.000001 then
		set(flap_lever, flap_stop)
	end
	set(flap_rqst, flap_stop)
	set(flap_handle_rqst, flap_stop)
	set(flap_pos_disp, flap_disp(get(flap_deg)))

	-- Publish only visual switch and handle positions.
	updateCockpitSwitches()
	updateVhfReceiveAndRmpPower()
	updateRmpSelection()

	--- Door lock

	if get(lock)==1 then set(angle, 0) end


	-- Reverse
	REV=findCommand("sim/engines/thrust_reverse_hold")

	--if get(onground)==1 and get(reverse)==1 and timer==100 then timer=5
	--elseif get(onground)==1 and timer>0 and timer<100 then timer=timer-FT commandBegin(REV)
	--elseif get(reverse)==0 then timer=110 commanEND(REV) end


	--if timer<5 and timer>0 then commandBegin(REV) else commanEND(REV)end

--	set(dsp1, get(timer))
	--set(dsp2, get(reverse))

end

M1 = findCommand("misc/M1")
function M1_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=1
	end
return 0
end
registerCommandHandler(M1, 0, M1_handler)

M2 = findCommand("misc/M2")
function M2_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=2
	end
return 0
end
registerCommandHandler(M2, 0, M2_handler)

M3 = findCommand("misc/M3")
function M3_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=3
	end
return 0
end
registerCommandHandler(M3, 0, M3_handler)

M4 = findCommand("misc/M4")
function M4_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=4
	end
return 0
end
registerCommandHandler(M4, 0, M4_handler)

M5 = findCommand("misc/M5")
function M5_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=5
	end
return 0
end
registerCommandHandler(M5, 0, M5_handler)

M6 = findCommand("misc/M6")
function M6_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=6
	end
return 0
end
registerCommandHandler(M6, 0, M6_handler)

M7 = findCommand("misc/M7")
function M7_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=7
	end
return 0
end
registerCommandHandler(M7, 0, M7_handler)

M8 = findCommand("misc/M8")
function M8_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=8
	end
return 0
end
registerCommandHandler(M8, 0, M8_handler)

M9 = findCommand("misc/M9")
function M9_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=9
	end
return 0
end
registerCommandHandler(M9, 0, M9_handler)

M10 = findCommand("misc/M10")
function M10_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=10
	end
return 0
end
registerCommandHandler(M10, 0, M10_handler)

M11 = findCommand("misc/M11")
function M11_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=11
	end
return 0
end
registerCommandHandler(M11, 0, M11_handler)

M12 = findCommand("misc/M12")
function M12_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=12
	end
return 0
end
registerCommandHandler(M12, 0, M12_handler)

M13 = findCommand("misc/M13")
function M13_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=13
	end
return 0
end
registerCommandHandler(M13, 0, M13_handler)

M14 = findCommand("misc/M14")
function M14_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=14
	end
return 0
end
registerCommandHandler(M14, 0, M14_handler)

M15 = findCommand("misc/M15")
function M15_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=15
	end
return 0
end
registerCommandHandler(M15, 0, M15_handler)

PLUS_wl = findCommand("PLUS_wl")
function PLUS_wl_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(easy, 1-get(easy))
		if get(easy)==0 and get(speed)<3 then for i=1,6 do set(lock[i], 1) end 	end
	end
return 0
end
registerCommandHandler(PLUS_wl, 0, PLUS_wl_handler)

MINUS_wl = findCommand("MINUS_wl")
function MINUS_wl_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(easy, 1-get(easy))
	end
return 0
end
registerCommandHandler(MINUS_wl, 0, MINUS_wl_handler)


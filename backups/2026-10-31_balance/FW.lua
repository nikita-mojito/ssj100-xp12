defineProperty("pause", globalPropertyf("sim/time/paused"))
defineProperty("frame_time", globalPropertyf("frame_time"))
defineProperty("ENGN", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("ENGN2", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]"))
defineProperty("door1", globalPropertyf("sim/cockpit2/switches/custom_slider_on[0]"))

defineProperty("COMP", globalPropertyf("screens/COMP"))
defineProperty("PA", globalPropertyf("screens/PA"))
defineProperty("LINE", globalPropertyf("screens/LINE"))

defineProperty("NumPas", globalPropertyf("screens/NumPas"))
defineProperty("CargoWT", globalPropertyf("screens/CargoWT"))
defineProperty("Distance", globalPropertyf("screens/Distance"))
defineProperty("Alternative", globalPropertyf("screens/Alternative"))
defineProperty("Contingiency", globalPropertyf("screens/Contingiency"))
defineProperty("Taxi", globalPropertyf("screens/Taxi"))
defineProperty("Apu", globalPropertyf("screens/Apu"))

defineProperty("PW", globalPropertyf("WF/PW"))
defineProperty("CW", globalPropertyf("WF/CW"))
defineProperty("TF", globalPropertyf("WF/TF"))
defineProperty("CF", globalPropertyf("WF/CF"))
defineProperty("PF", globalPropertyf("WF/PF"))
defineProperty("TW", globalPropertyf("WF/TW"))
defineProperty("NF", globalPropertyf("WF/NF"))
defineProperty("load", globalPropertyf("WF/LOAD"))
defineProperty("pointer", globalPropertyf("WF/loadingN"))

defineProperty("fuelC", globalPropertyf("sim/flightmodel/weight/m_fuel[0]"))
defineProperty("fuelL", globalPropertyf("sim/flightmodel/weight/m_fuel[1]"))
defineProperty("fuelLt", globalPropertyf("sim/flightmodel/weight/m_fuel[3]"))
defineProperty("fuelR", globalPropertyf("sim/flightmodel/weight/m_fuel[2]"))
defineProperty("fuelRt", globalPropertyf("sim/flightmodel/weight/m_fuel[4]"))
defineProperty("fuelTOT", globalPropertyf("sim/flightmodel/weight/m_fuel_total"))
defineProperty("cargo", globalPropertyf("sim/flightmodel/weight/m_fixed"))
defineProperty("emptyWeight", globalPropertyf("sim/aircraft/weight/acf_m_empty"))
defineProperty("grossWeight", globalPropertyf("sim/flightmodel/weight/m_total"))
-- Plane Maker station order follows the visible slots (left to right, top to bottom):
-- native 0 = PAX FWD; native 1 = PAX AFT; native 2 = intentionally blank;
-- native 3 = CARGO FWD; native 4 = CARGO AFT.
-- Lua table indices are native station index + 1, so the blank slot is [3].
-- Cabin payload is 95 kg per passenger: 80 kg person + 15 kg hand baggage.
-- Checked baggage/freight entered with CargoWT is placed in the two holds only.
-- All nine native stations are written on load so stale mass cannot remain elsewhere.
local PAX_FWD_STATION, PAX_AFT_STATION = 1, 2 -- native station 0, 1.
local EMPTY_STATION_INDEX = 3 -- native station 2; must stay at zero.
local CARGO_FWD_STATION, CARGO_AFT_STATION = 4, 5 -- native station 3, 4.
local PAX_MASS_KG = 95.0
local MAX_PASSENGERS = 108
local MAX_COMMERCIAL_PAYLOAD_KG = 12245.0
local FWD_HOLD_MAX_KG = 1945.0
local AFT_HOLD_MAX_KG = 2255.0
local TOTAL_HOLD_MAX_KG = FWD_HOLD_MAX_KG + AFT_HOLD_MAX_KG
local payloadStations, stationMax = {}, {}
for i=1,9 do
	local index = "["..(i-1).."]"
	payloadStations[i] = globalPropertyf("sim/flightmodel/weight/m_stations"..index)
	stationMax[i] = globalPropertyf("sim/aircraft/weight/acf_m_station_max"..index)
end

defineProperty("startF", globalPropertyf("fuel/start"))

defineProperty("onground", globalPropertyf("sim/flightmodel/failures/onground_any"))
defineProperty("groundspeed", globalPropertyf("sim/flightmodel/position/groundspeed"))
defineProperty("startupEpoch", globalPropertyf("startup/state_epoch"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

local LOADING_SECONDS = 30
local VERIFY_SECONDS = 5
local MASS_TOLERANCE = 1 -- kg; allow float rounding and APU consumption between frames.
local tanks = {fuelC, fuelL, fuelR, fuelLt, fuelRt}
local tankRatios = {0.4, 0.225, 0.225, 0.075, 0.075}
local inputs = {NumPas, CargoWT, Distance, Alternative, Contingiency, Apu, Taxi}
local loading = nil
local confirmedPlan = nil
local previousPlan = nil
local previousEpoch = nil

local function loadingLog(message, warning)
	local logger = warning and logWarning or logInfo
	if type(logger)=="function" then logger("[SSJ EFB v3] "..message) end
end

loadingLog("Payload loader ready; Plane Maker order: PAX FWD, PAX AFT, blank, CARGO FWD, CARGO AFT.")

local function stationPayload()
	local mass = 0
	for i=1,#payloadStations do mass = mass+get(payloadStations[i]) end
	return mass
end

local function payloadStationsReady(plan)
	local checks = {
		{index=PAX_FWD_STATION, name="PAX FWD", required=plan.paxFwd},
		{index=PAX_AFT_STATION, name="PAX AFT", required=plan.paxAft},
		{index=CARGO_FWD_STATION, name="CARGO FWD", required=plan.cargoFwd},
		{index=CARGO_AFT_STATION, name="CARGO AFT", required=plan.cargoAft}
	}
	for i=1,#checks do
		local check = checks[i]
		local capacity = get(stationMax[check.index])
		if capacity<=0 or check.required>capacity+MASS_TOLERANCE then
			return false, check.name, capacity, check.required
		end
	end
	return true
end

local function maxAdditionalCargo(passengerCount)
	-- Cargo is limited by both the 4,200 kg combined hold limit and the
	-- 12,245 kg commercial-payload limit after passenger + cabin hand-bag mass.
	return math.max(0, math.min(TOTAL_HOLD_MAX_KG,
		MAX_COMMERCIAL_PAYLOAD_KG - passengerCount*PAX_MASS_KG))
end

local function normalizeLoadingInputs()
	local passengerCount = math.floor(math.max(0, math.min(MAX_PASSENGERS, get(NumPas))) + 0.00001)
	if passengerCount ~= get(NumPas) then set(NumPas, passengerCount) end
	local cargoRequest = math.max(0, get(CargoWT))
	local allowedCargo = maxAdditionalCargo(passengerCount)
	if cargoRequest > allowedCargo then set(CargoWT, allowedCargo) end
end

local function writePayload(paxFwdMass, paxAftMass, cargoFwdMass, cargoAftMass)
	-- Lua table positions map to native stations 0..8. Position 3/native 2
	-- is the unused Plane Maker slot between the first and second row.
	local targets = {
		[PAX_FWD_STATION] = paxFwdMass,
		[PAX_AFT_STATION] = paxAftMass,
		[EMPTY_STATION_INDEX] = 0,
		[CARGO_FWD_STATION] = cargoFwdMass,
		[CARGO_AFT_STATION] = cargoAftMass
	}
	for i=1,#payloadStations do set(payloadStations[i], targets[i] or 0) end
end

local function calculatePlan()
	local plan = {inputs = {}}
	for i=1,#inputs do plan.inputs[i] = get(inputs[i]) end
	plan.passengerCount = math.floor(math.max(0, math.min(MAX_PASSENGERS, plan.inputs[1])) + 0.00001)
	-- Keep the two cabin zones simple and balanced. For odd counts, the aft
	-- zone carries one extra passenger; at 108 seats the split is exactly 54/54.
	plan.paxFwdCount = math.floor(plan.passengerCount/2)
	plan.paxAftCount = plan.passengerCount-plan.paxFwdCount
	plan.paxFwd = plan.paxFwdCount*PAX_MASS_KG
	plan.paxAft = plan.paxAftCount*PAX_MASS_KG
	plan.passengers = plan.paxFwd+plan.paxAft -- 95 kg/person, including cabin hand baggage.
	plan.cargo = math.max(0, math.min(plan.inputs[2], maxAdditionalCargo(plan.passengerCount)))
	-- A single EFB CargoWT input is shared between the two holds proportional to
	-- their certified compartment limits. BCLM per-sector distribution is not
	-- represented by this simplified four-station model.
	plan.cargoFwd = plan.cargo*(FWD_HOLD_MAX_KG/TOTAL_HOLD_MAX_KG)
	plan.cargoAft = plan.cargo-plan.cargoFwd
	plan.payload = plan.passengers+plan.cargo
	plan.groundFuel = (plan.inputs[6]+plan.inputs[7])*0.4*60
	local d = (plan.inputs[3]+plan.inputs[4])/540
	local w = 2.2*plan.payload
	if d>1.1 then
		plan.tripFuel = 2800+(d-1)*(0.016*w+2135)/(1-0.016*(d-1))
	else
		plan.tripFuel = 2000
	end
	plan.reserveFuel = plan.tripFuel*plan.inputs[5]*0.01
	plan.fuel = plan.tripFuel+plan.reserveFuel+plan.groundFuel
	return plan
end

local function samePlan(a, b)
	if not a or not b then return false end
	for i=1,#inputs do
		if a.inputs[i]~=b.inputs[i] then return false end
	end
	return true
end

local function canLoad()
	return get(onground)==1 and get(groundspeed)<0.5
		and get(ENGN)<1 and get(ENGN2)<1 and get(door1)==1
end

local function clearLoading()
	loading = nil
	confirmedPlan = nil
	set(load, 0)
	set(pointer, 0)
end

local function beginLoading(plan)
	-- Do not start a fuel-only load when the matching ACF was not installed.
	local stationsReady, badStation, stationCapacity, stationRequired = payloadStationsReady(plan)
	if not stationsReady then
		loadingLog(string.format("Cannot load: %s station capacity %.1f kg, required %.1f kg. Check Plane Maker order: PAX FWD, PAX AFT, blank, CARGO FWD, CARGO AFT; then reload.",
			badStation, stationCapacity, stationRequired), true)
		clearLoading()
		return
	end
	loading = {plan=plan, elapsed=0, verifyTime=0, finalWritten=false,
		initialStations={}, initialFuel={}}
	for i=1,#payloadStations do loading.initialStations[i] = get(payloadStations[i]) end
	for i=1,#tanks do loading.initialFuel[i] = get(tanks[i]) end
	confirmedPlan = nil
	set(load, 1)
	set(pointer, 0)
	loadingLog(string.format("Loading: %d pax (%d/%d), cabin payload %.1f kg at 95 kg/pax, hold cargo %.1f kg (FWD %.1f / AFT %.1f), fuel %.1f kg.",
		plan.passengerCount, plan.paxFwdCount, plan.paxAftCount, plan.passengers,
		plan.cargo, plan.cargoFwd, plan.cargoAft, plan.fuel))
end

local function massApplied(plan)
	-- Verify each of the four load stations, aggregate payload, fuel and gross weight.
	return math.abs(get(cargo)-plan.payload)<=MASS_TOLERANCE
		and math.abs(get(payloadStations[PAX_FWD_STATION])-plan.paxFwd)<=MASS_TOLERANCE
		and math.abs(get(payloadStations[PAX_AFT_STATION])-plan.paxAft)<=MASS_TOLERANCE
		and math.abs(get(payloadStations[CARGO_FWD_STATION])-plan.cargoFwd)<=MASS_TOLERANCE
		and math.abs(get(payloadStations[CARGO_AFT_STATION])-plan.cargoAft)<=MASS_TOLERANCE
		and math.abs(stationPayload()-plan.payload)<=MASS_TOLERANCE
		and math.abs(get(fuelTOT)-plan.fuel)<=MASS_TOLERANCE
		and math.abs(get(grossWeight)-(get(emptyWeight)+get(cargo)+get(fuelTOT)))<=MASS_TOLERANCE
end

function update()
	local epoch = get(startupEpoch)
	if epoch~=previousEpoch then
		loading = nil
		confirmedPlan = nil
		previousPlan = nil
		previousEpoch = epoch
		set(pointer, 0)
		if epoch>0 and get(load)==0 then writePayload(0, 0, 0, 0) end
	end
	normalizeLoadingInputs()
	local plan = calculatePlan()
	set(PW, plan.passengers)
	set(CW, plan.cargo)
	set(TF, plan.tripFuel)
	set(CF, plan.reserveFuel)
	set(PF, plan.groundFuel)
	set(NF, plan.fuel)

	-- Editing a completed plan requires a new load. Hot starts retain native mass.
	if get(load)==1.5 and ((previousPlan and not samePlan(previousPlan, plan))
		or (confirmedPlan and math.abs(get(cargo)-confirmedPlan.payload)>MASS_TOLERANCE)) then
		clearLoading()
	end
	if get(load)==1 then
		if not canLoad() or (loading and not samePlan(loading.plan, plan)) then
			clearLoading() -- A moving aircraft or interrupted load is never "loaded".
		elseif not loading then
			beginLoading(plan)
		end
	else
		loading = nil
	end

	local dt = get(frame_time)
	if loading and get(pause)==0 and dt>0 and dt==dt and dt<math.huge then
		if loading.finalWritten and massApplied(loading.plan) then
			loadingLog(string.format("Loaded: PAX FWD %.1f kg, PAX AFT %.1f kg, CARGO FWD %.1f kg, CARGO AFT %.1f kg; payload %.1f kg, fuel %.1f kg, gross %.1f kg.",
				get(payloadStations[PAX_FWD_STATION]), get(payloadStations[PAX_AFT_STATION]),
				get(payloadStations[CARGO_FWD_STATION]), get(payloadStations[CARGO_AFT_STATION]),
				get(cargo), get(fuelTOT), get(grossWeight)))
			confirmedPlan = loading.plan
			loading = nil
			set(load, 1.5)
			set(pointer, 0)
			set(startF, get(fuelTOT))
		else
			if loading.finalWritten then loading.verifyTime = loading.verifyTime+dt end
			loading.elapsed = math.min(loading.elapsed+dt, LOADING_SECONDS)
			local progress = loading.elapsed/LOADING_SECONDS
			-- Absolute targets avoid losing per-frame increments to native readback lag.
			local stationTargets = {
				[PAX_FWD_STATION] = loading.plan.paxFwd,
				[PAX_AFT_STATION] = loading.plan.paxAft,
				[EMPTY_STATION_INDEX] = 0,
				[CARGO_FWD_STATION] = loading.plan.cargoFwd,
				[CARGO_AFT_STATION] = loading.plan.cargoAft
			}
			for i=1,#payloadStations do
				local target = stationTargets[i] or 0
				set(payloadStations[i], loading.initialStations[i]+(target-loading.initialStations[i])*progress)
			end
			for i=1,#tanks do
				local target = loading.plan.fuel*tankRatios[i]
				set(tanks[i], loading.initialFuel[i]+(target-loading.initialFuel[i])*progress)
			end
			set(pointer, loading.elapsed*0.5-math.floor(loading.elapsed*0.5))
			loading.finalWritten = progress==1
			if loading.verifyTime>=VERIFY_SECONDS then
				loadingLog(string.format("Load not applied: PAX FWD %.1f/%.1f, PAX AFT %.1f/%.1f, CARGO FWD %.1f/%.1f, CARGO AFT %.1f/%.1f kg; payload %.1f/%.1f kg, station sum %.1f kg, fuel %.1f/%.1f kg, gross %.1f kg.",
					get(payloadStations[PAX_FWD_STATION]), loading.plan.paxFwd,
					get(payloadStations[PAX_AFT_STATION]), loading.plan.paxAft,
					get(payloadStations[CARGO_FWD_STATION]), loading.plan.cargoFwd,
					get(payloadStations[CARGO_AFT_STATION]), loading.plan.cargoAft,
					get(cargo), loading.plan.payload, stationPayload(), get(fuelTOT), loading.plan.fuel, get(grossWeight)), true)
				clearLoading()
			end
		end
	end
	if get(load)==1 then set(startF, get(fuelTOT)) end
	-- TOW includes fuel. Once loaded, show the same actual mass as ECAM.
	if get(load)==1.5 then set(TW, get(grossWeight))
	else set(TW, get(emptyWeight)+plan.payload+plan.fuel) end
	previousPlan = plan
end

PLUS_fw = findCommand("PLUS_fw")
function PLUS_fw_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	local line=get(LINE)
	if 0 == phase then
		if line==0 then	set(NumPas, math.min(math.max(get(NumPas)+1,0),108)) 
		elseif line==1 then	set(CargoWT, math.min(math.max(get(CargoWT)+100,0),4200)) 
		elseif line==2 then	set(Distance, math.min(math.max(get(Distance)+100,0),2500)) 
		elseif line==3 then	set(Alternative, math.min(math.max(get(Alternative)+50,0),1000)) 
		elseif line==4 then	set(Contingiency, math.min(math.max(get(Contingiency)+2,0),10)) 
		elseif line==5 then	set(Apu, math.min(math.max(get(Apu)+5,0),60)) 
		elseif line==6 then	set(Taxi, math.min(math.max(get(Taxi)+5,0),60)) 
		end
	end
return 0
end
registerCommandHandler(PLUS_fw, 0, PLUS_fw_handler)

MINUS_fw = findCommand("MINUS_fw")
function MINUS_fw_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	local line=get(LINE)
	if 0 == phase then
		if 0 == phase then
		if line==0 then	set(NumPas, math.min(math.max(get(NumPas)-1,0),108)) 
		elseif line==1 then	set(CargoWT, math.min(math.max(get(CargoWT)-100,0),4200)) 
		elseif line==2 then	set(Distance, math.min(math.max(get(Distance)-100,0),2500)) 
		elseif line==3 then	set(Alternative, math.min(math.max(get(Alternative)-50,0),1000)) 
		elseif line==4 then	set(Contingiency, math.min(math.max(get(Contingiency)-2,0),10)) 
		elseif line==5 then	set(Apu, math.min(math.max(get(Apu)-5,0),60)) 
		elseif line==6 then	set(Taxi, math.min(math.max(get(Taxi)-5,0),60)) 
		end
	end
	end
return 0
end
registerCommandHandler(MINUS_fw, 0, MINUS_fw_handler)	

PPLUS_fw = findCommand("PPLUS_fw")
function PPLUS_fw_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	local line=get(LINE)
	if 0 == phase then
		if line==0 then	set(NumPas, math.min(math.max(get(NumPas)+10,0),108)) 
		elseif line==1 then	set(CargoWT, math.min(math.max(get(CargoWT)+500,0),4200)) 
		elseif line==2 then	set(Distance, math.min(math.max(get(Distance)+500,0),2500)) 
		elseif line==3 then	set(Alternative, math.min(math.max(get(Alternative)+250,0),1000)) 
		elseif line==4 then	set(Contingiency, math.min(math.max(get(Contingiency)+10,0),10)) 
		elseif line==5 then	set(Apu, math.min(math.max(get(Apu)+20,0),60)) 
		elseif line==6 then	set(Taxi, math.min(math.max(get(Taxi)+20,0),60)) 
		end
	end
return 0
end
registerCommandHandler(PPLUS_fw, 0, PPLUS_fw_handler)

MMINUS_fw = findCommand("MMINUS_fw")
function MMINUS_fw_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	local line=get(LINE)
	if 0 == phase then
		if 0 == phase then
		if line==0 then	set(NumPas, math.min(math.max(get(NumPas)-10,0),108)) 
		elseif line==1 then	set(CargoWT, math.min(math.max(get(CargoWT)-500,0),4200)) 
		elseif line==2 then	set(Distance, math.min(math.max(get(Distance)-500,0),2500)) 
		elseif line==3 then	set(Alternative, math.min(math.max(get(Alternative)-250,0),1000)) 
		elseif line==4 then	set(Contingiency, math.min(math.max(get(Contingiency)-10,0),10)) 
		elseif line==5 then	set(Apu, math.min(math.max(get(Apu)-20,0),60)) 
		elseif line==6 then	set(Taxi, math.min(math.max(get(Taxi)-20,0),60)) 
		end
	end
	end
return 0
end
registerCommandHandler(MMINUS_fw, 0, MMINUS_fw_handler)	

LOAD = findCommand("LOAD")
function LOAD_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if canLoad() then
			if get(load)==0 then
				normalizeLoadingInputs()
				set(load, 1) -- update() creates the load plan after startup-epoch checks.
			elseif get(load)==1.5 then 
				clearLoading()
				for i=1,#tanks do set(tanks[i], 2000*tankRatios[i]) end
				writePayload(0, 0, 0, 0)
			end
		end			
	end
	
return 0
end
registerCommandHandler(LOAD, 0, LOAD_handler)	

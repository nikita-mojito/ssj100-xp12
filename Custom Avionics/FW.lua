defineProperty("pause", globalPropertyf("sim/time/paused"))
defineProperty("frame_time", globalPropertyf("frame_time"))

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

local targetCG = createGlobalPropertyf("WF/targetCG", -1) -- -1 = proportional/auto.
local zfwCGOut = createGlobalPropertyf("WF/zfwCG", 0)
local takeoffCGOut = createGlobalPropertyf("WF/towCG", 0)
local landingCGOut = createGlobalPropertyf("WF/landingCG", 0)
local cgFwdOut = createGlobalPropertyf("WF/cgFwd", 0)
local cgAftOut = createGlobalPropertyf("WF/cgAft", 0)
local cgTargetMetOut = createGlobalPropertyf("WF/cgTargetMet", 1)

local balanceBase=nil
for _,p in ipairs({(panelDir or '.')..'/Custom Avionics/',(panelDir or '.')..'/', 'Custom Avionics/'}) do
	local f=io.open(p..'efb_balance.lua','r')
	if f then f:close(); balanceBase=p; break end
end
assert(balanceBase,'EFB balance module directory not found')
local balance=assert(loadfile(balanceBase..'efb_balance.lua'))()

-- RRJ-95B balance model, RLE PDF 704-706 and AFM revision C PDF 59/60/77/85.
-- Native stations 0..6: PAX OA/OB/OC/OD/OE, CARGO FWD/AFT; 7..8 unused.
-- The 15/25/25/25/18-seat zone split is an engineering 108-seat assumption.
-- RLE's 87Y example supplies provisional OEW/CG, not a 108-seat weighing record.
local REFERENCE_OEW_KG = 30723.0
local EMPTY_CG_MAC = 14.0
local MAC_M = 3.063
local PAX_MASS_KG = 95.0 -- Operational assumption: 80 kg person + 15 kg cabin baggage.
local MAX_PASSENGERS = 108
local MAX_COMMERCIAL_PAYLOAD_KG = 12245.0
local FWD_HOLD_MAX_KG = 1945.0
local AFT_HOLD_MAX_KG = 2255.0
local TOTAL_HOLD_MAX_KG = FWD_HOLD_MAX_KG + AFT_HOLD_MAX_KG
local MAX_USABLE_FUEL_KG = 12292.0
local MTOW_KG, MTW_KG, MZFW_KG, MLW_KG = 45880.0, 46055.0, 40000.0, 41000.0
local PAX_ZONE_SEATS = {15, 25, 25, 25, 18}
local PAX_ZONE_ARMS_M = {-6.25, -2.50, 1.25, 3.75, 6.666666667}
local HOLD_ARMS_M = {-5.659125964, 5.513082040}
local CARGO_FWD_STATION, CARGO_AFT_STATION = 6, 7
local FWD_CG_POINTS = {{27400,14.30},{27830,11.97},{41000,12.0},{46055,12.0}}
local AFT_CG_POINTS = {{27400,17.30},{29400,29.10},{30150,33.40},{32600,35.0},
	{36730,35.0},{37500,36.05},{41000,36.0},{42184,35.95},
	{43700,34.35},{45880,32.10},{46055,32.0}}
local ZFW_AFT_CG_POINTS = {{27400,17.30},{29400,29.10},{35830,30.96},{39150,32.58},{40000,31.70}}
local payloadStations, stationMax = {}, {}
for i=1,9 do
	local index = "["..(i-1).."]"
	payloadStations[i] = globalPropertyf("sim/flightmodel/weight/m_stations"..index)
	stationMax[i] = globalPropertyf("sim/aircraft/weight/acf_m_station_max"..index)
end

defineProperty("startF", globalPropertyf("fuel/start"))

defineProperty("onground", globalPropertyf("sim/flightmodel/failures/onground_any"))
defineProperty("startupEpoch", globalPropertyf("startup/state_epoch"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

local LOADING_SECONDS = 30
local VERIFY_SECONDS = 5
local MASS_TOLERANCE = 1 -- kg; allow float rounding and APU consumption between frames.
local tanks = {fuelC, fuelL, fuelR, fuelLt, fuelRt}
local tankRatios = {0.358481382, 0.226819177, 0.226819177, 0.093940131, 0.093940131}
local tankArmsM = {-0.50, -0.40, -0.40, 0.20, 0.20} -- Full-fuel calibration, approximate below full.
local inputs = {NumPas, CargoWT, Distance, Alternative, Contingiency, Apu, Taxi, targetCG}
local loading = nil
local confirmedPlan = nil
local previousPlan = nil
local previousEpoch = nil

-- Short failure code shown on the EFB under the load status line.
-- Panel fonts carry digits and A-Z only, so codes are uppercase Latin.
local loadMsg = createGlobalPropertys("WF/loadMsg", "")

local function setLoadMsg(message) set(loadMsg, message or "") end

local function planIssueCode(issues)
	local text = table.concat(issues or {}, " ")
	if string.find(text, "outside the AFM CG chart") then return "CG CHART" end
	if string.find(text, "CG") then return "CG LIMIT" end
	if string.find(text, "fuel") then return "FUEL LIMIT" end
	if string.find(text, "payload") then return "PAYLOAD LIMIT" end
	if string.find(text, "exceeds") then return "OVERWEIGHT" end
	return "PLAN INVALID"
end

local function verifyFailCode(reason)
	if not reason then return "VERIFY FAIL" end
	if string.find(reason, "station") then return "CHK STATIONS" end
	if string.find(reason, "fuel") then return "CHK FUEL" end
	if string.find(reason, "gross") then return "CHK GROSS" end
	if string.find(reason, "m_fixed") then return "CHK PAYLOAD" end
	return "VERIFY FAIL"
end

local function loadingLog(message, warning)
	local logger = warning and logWarning or logInfo
	if type(logger)=="function" then logger("[SSJ EFB v3] "..message) end
end

loadingLog("RRJ-95B balance loader ready: OA/OB/OC/OD/OE + FWD/AFT holds; 108-seat provisional configuration.")

local RLE_FUEL_INDEX_POINTS = {{0,0},{1000,0},{1500,0},{2000,0.1},{2500,0.2},
	{3000,0.7},{3500,1.3},{4000,2},{4500,3},{5000,4},{5500,3},{6000,3},
	{6500,2},{7000,2},{7500,1},{8000,1},{8500,0},{9000,0},{9500,-1},
	{10000,-1},{10500,-2},{11000,-3},{11500,-3},{12000,-4}}

local function interpolate(points, value)
	if value<points[1][1] or value>points[#points][1] then return nil end
	for i=1,#points-1 do
		local a, b = points[i], points[i+1]
		if value>=a[1] and value<=b[1] then
			return a[2]+(b[2]-a[2])*(value-a[1])/(b[1]-a[1])
		end
	end
	return points[#points][2]
end

local function cgFromIndex(mass, index)
	if mass<=0 then return 0 end
	return (55.8+100000*(index-30)/mass)/MAC_M
end

local function stationPayload()
	local mass = 0
	for i=1,#payloadStations do mass = mass+get(payloadStations[i]) end
	return mass
end

local function payloadStationsReady(plan)
	local checks = {}
	local zoneNames = {"OA", "OB", "OC", "OD", "OE"}
	for i=1,5 do checks[#checks+1] = {index=i, name="PAX "..zoneNames[i], required=plan.zoneMasses[i]} end
	checks[#checks+1] = {index=CARGO_FWD_STATION, name="CARGO FWD", required=plan.cargoFwd}
	checks[#checks+1] = {index=CARGO_AFT_STATION, name="CARGO AFT", required=plan.cargoAft}
	for i=1,#checks do
		local check = checks[i]
		local capacity = get(stationMax[check.index])
		if capacity<=0 or check.required>capacity+MASS_TOLERANCE then
			return false, check.name, capacity, check.required
		end
	end
	return true
end

local function normalizeLoadingInputs()
	local passengerCount = math.floor(math.max(0, math.min(MAX_PASSENGERS, get(NumPas))) + 0.00001)
	if passengerCount ~= get(NumPas) then set(NumPas, passengerCount) end
	-- Only physical input bounds are clipped. MZFW/payload violations remain visible
	-- in the plan and reject loading instead of silently reducing the request.
	local cargoRequest = math.max(0, math.min(TOTAL_HOLD_MAX_KG, get(CargoWT)))
	if cargoRequest~=get(CargoWT) then set(CargoWT, cargoRequest) end
	local target = get(targetCG)
	if target>=0 then
		target=math.floor(math.max(12,math.min(36,target))*10+0.5)/10
	else target=-1 end
	if target~=get(targetCG) then set(targetCG,target) end
end

local function allocatePassengers(count)
	local counts, masses, raw = {}, {}, {}
	local assigned = 0
	for i=1,5 do
		raw[i] = count*PAX_ZONE_SEATS[i]/MAX_PASSENGERS
		counts[i] = math.floor(raw[i])
		assigned = assigned+counts[i]
	end
	local order = {1,2,3,4,5}
	table.sort(order, function(a,b)
		local da, db = raw[a]-counts[a], raw[b]-counts[b]
		if math.abs(da-db)<0.000001 then return a<b end
		return da>db
	end)
	for i=1,count-assigned do counts[order[i]] = counts[order[i]]+1 end
	for i=1,5 do masses[i] = counts[i]*PAX_MASS_KG end
	return counts, masses
end

local function writePayload(zoneMasses, cargoFwdMass, cargoAftMass)
	local targets = {}
	for i=1,5 do targets[i] = zoneMasses and zoneMasses[i] or 0 end
	targets[CARGO_FWD_STATION] = cargoFwdMass or 0
	targets[CARGO_AFT_STATION] = cargoAftMass or 0
	for i=1,#payloadStations do set(payloadStations[i], targets[i] or 0) end
end

local function addIssue(plan, message)
	plan.valid = false
	plan.issues[#plan.issues+1] = message
end

local function checkEnvelope(plan, label, mass, cg, isZFW)
	local fwd = interpolate(FWD_CG_POINTS, mass)
	local aft = interpolate(isZFW and ZFW_AFT_CG_POINTS or AFT_CG_POINTS, mass)
	if not fwd or not aft then
		addIssue(plan, string.format("%s mass %.0f kg is outside the AFM CG chart.", label, mass))
	elseif not cg then
		addIssue(plan, string.format("%s CG index is outside the AFM index chart.", label))
	elseif cg<fwd-0.0001 or cg>aft+0.0001 then
		addIssue(plan, string.format("%s CG %.2f%% MAC is outside %.2f..%.2f%%.", label, cg, fwd, aft))
	end
end

local function validatePlan(plan)
	plan.valid, plan.issues = true, {}
	if plan.payload>MAX_COMMERCIAL_PAYLOAD_KG then
		addIssue(plan, string.format("Commercial payload %.0f exceeds 12245 kg.", plan.payload))
	end
	if plan.zfw>MZFW_KG then addIssue(plan, string.format("ZFW %.0f exceeds 40000 kg.", plan.zfw)) end
	if plan.fuel>MAX_USABLE_FUEL_KG then addIssue(plan, string.format("Usable fuel %.0f exceeds 12292 kg.", plan.fuel)) end
	if plan.rampWeight>MTW_KG then addIssue(plan, string.format("Ramp weight %.0f exceeds 46055 kg.", plan.rampWeight)) end
	if plan.takeoffWeight>MTOW_KG then addIssue(plan, string.format("TOW %.0f exceeds 45880 kg.", plan.takeoffWeight)) end
	if plan.landingWeight>MLW_KG then addIssue(plan, string.format("Planned landing weight %.0f exceeds 41000 kg.", plan.landingWeight)) end
	checkEnvelope(plan, "ZFW", plan.zfw, plan.zfwCG, true)
	checkEnvelope(plan, "Ramp", plan.rampWeight, plan.rleRampCG or plan.rampCG, false)
	checkEnvelope(plan, "Takeoff", plan.takeoffWeight, plan.rleTakeoffCG or plan.takeoffCG, false)
	checkEnvelope(plan, "Landing", plan.landingWeight, plan.rleLandingCG or plan.landingCG, false)
	return plan
end

local function calculatePlan()
	local plan = {inputs = {}}
	for i=1,#inputs do plan.inputs[i] = get(inputs[i]) end
	plan.passengerCount = math.floor(math.max(0, math.min(MAX_PASSENGERS, plan.inputs[1])) + 0.00001)
	plan.passengers = plan.passengerCount*PAX_MASS_KG
	plan.cargo = math.max(0, math.min(TOTAL_HOLD_MAX_KG, plan.inputs[2]))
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
	plan.zfw = get(emptyWeight)+plan.payload
	plan.rampWeight = plan.zfw+plan.fuel
	plan.takeoffWeight = plan.rampWeight-plan.groundFuel
	plan.landingWeight = plan.takeoffWeight-plan.tripFuel
	local emptyMass = get(emptyWeight)
	local emptyIndex = emptyMass*(MAC_M*EMPTY_CG_MAC-55.8)/100000+30
	local tankArm = 0
	for i=1,#tankRatios do tankArm = tankArm+tankRatios[i]*tankArmsM[i] end
	local takeoffFuel = math.max(0, plan.fuel-plan.groundFuel)
	local landingFuel = math.max(0, takeoffFuel-plan.tripFuel)
	local rampRLEIndex = interpolate(RLE_FUEL_INDEX_POINTS, plan.fuel)
	local takeoffRLEIndex = interpolate(RLE_FUEL_INDEX_POINTS, takeoffFuel)
	local landingRLEIndex = interpolate(RLE_FUEL_INDEX_POINTS, landingFuel)

	-- Select station allocation for the requested TOW CG. If seat/hold limits
	-- make the request unreachable, use the closest allocation and report it.
	plan.cgTarget=plan.inputs[8]
	local targetPayloadIndex=nil
	if plan.cgTarget>=0 then
		local targetIndex=30+plan.takeoffWeight*(MAC_M*plan.cgTarget-55.8)/100000
		targetPayloadIndex=targetIndex-emptyIndex-(takeoffRLEIndex or takeoffFuel*tankArm/1000)
	end
	plan.zoneCounts,plan.zoneMasses,plan.cargoFwd,plan.cargoAft,plan.cgTargetMet=
		balance.allocate(plan.passengerCount,plan.cargo,targetPayloadIndex)
	local payloadIndex = 0
	for i=1,5 do payloadIndex = payloadIndex+plan.zoneMasses[i]*PAX_ZONE_ARMS_M[i]/1000 end
	payloadIndex = payloadIndex+(plan.cargoFwd*HOLD_ARMS_M[1]+plan.cargoAft*HOLD_ARMS_M[2])/1000
	local baseIndex = emptyIndex+payloadIndex
	plan.zfwCG = cgFromIndex(plan.zfw, baseIndex)
	plan.rampCG = cgFromIndex(plan.rampWeight, baseIndex+plan.fuel*tankArm/1000)
	plan.takeoffCG = cgFromIndex(plan.takeoffWeight, baseIndex+takeoffFuel*tankArm/1000)
	plan.landingCG = cgFromIndex(plan.landingWeight, baseIndex+landingFuel*tankArm/1000)
	if rampRLEIndex then plan.rleRampCG = cgFromIndex(plan.rampWeight, baseIndex+rampRLEIndex) end
	if takeoffRLEIndex then plan.rleTakeoffCG = cgFromIndex(plan.takeoffWeight, baseIndex+takeoffRLEIndex) end
	if landingRLEIndex then plan.rleLandingCG = cgFromIndex(plan.landingWeight, baseIndex+landingRLEIndex) end
	plan.cgFwd=interpolate(FWD_CG_POINTS,plan.takeoffWeight) or 0
	plan.cgAft=interpolate(AFT_CG_POINTS,plan.takeoffWeight) or 0
	return validatePlan(plan)
end

local function samePlan(a, b)
	if not a or not b then return false end
	for i=1,#inputs do
		if a.inputs[i]~=b.inputs[i] then return false end
	end
	return true
end

local function canLoad()
	return get(onground)==1
end

local function clearLoading()
	loading = nil
	confirmedPlan = nil
	set(load, 0)
	set(pointer, 0)
end

local function beginLoading(plan)
	if not plan.valid then
		for i=1,#plan.issues do loadingLog("Cannot load: "..plan.issues[i], true) end
		setLoadMsg(planIssueCode(plan.issues))
		clearLoading()
		return
	end
	if math.abs(get(emptyWeight)-REFERENCE_OEW_KG)>MASS_TOLERANCE then
		loadingLog(string.format("Cannot load: ACF empty weight %.1f kg, expected %.1f kg. Install the matching ACF and reload.",
			get(emptyWeight), REFERENCE_OEW_KG), true)
		setLoadMsg("ACF MISMATCH")
		clearLoading()
		return
	end
	local stationsReady, badStation, stationCapacity, stationRequired = payloadStationsReady(plan)
	if not stationsReady then
		loadingLog(string.format("Cannot load: %s station capacity %.1f kg, required %.1f kg. Check Plane Maker order: PAX OA/OB/OC/OD/OE, CARGO FWD/AFT, two unused; then reload.",
			badStation, stationCapacity, stationRequired), true)
		setLoadMsg("CHK STATIONS")
		clearLoading()
		return
	end
	setLoadMsg("")
	loading = {plan=plan, elapsed=0, verifyTime=0, finalWritten=false,
		initialStations={}, initialFuel={}}
	for i=1,#payloadStations do loading.initialStations[i] = get(payloadStations[i]) end
	for i=1,#tanks do loading.initialFuel[i] = get(tanks[i]) end
	confirmedPlan = nil
	set(load, 1)
	set(pointer, 0)
	loadingLog(string.format("Loading: %d pax (%s), cabin payload %.1f kg at 95 kg/pax, hold cargo %.1f kg (FWD %.1f / AFT %.1f), fuel %.1f kg.",
		plan.passengerCount, table.concat(plan.zoneCounts, "/"), plan.passengers,
		plan.cargo, plan.cargoFwd, plan.cargoAft, plan.fuel))
	loadingLog(string.format("Plan: ZFW %.1f kg / %.2f%% MAC, ramp %.1f kg / %.2f%% MAC, TOW %.1f kg / %.2f%% MAC, planned landing %.1f kg / %.2f%% MAC.",
		plan.zfw, plan.zfwCG, plan.rampWeight, plan.rleRampCG or plan.rampCG,
		plan.takeoffWeight, plan.rleTakeoffCG or plan.takeoffCG,
		plan.landingWeight, plan.rleLandingCG or plan.landingCG))
	if plan.rleRampCG and math.abs(plan.rleRampCG-plan.rampCG)>0.01 then
		loadingLog(string.format("Native tank-arm CG approximation: ramp %.2f%%, TOW %.2f%%, landing %.2f%% MAC.",
			plan.rampCG, plan.takeoffCG, plan.landingCG))
	end
end

local function massApplied(plan)
	-- Verify all nine native stations, aggregate payload, fuel and gross weight.
	-- Returns ok plus a diagnostic string naming the first failed check.
	for i=1,#payloadStations do
		local target = 0
		if i<=5 then target = plan.zoneMasses[i]
		elseif i==CARGO_FWD_STATION then target = plan.cargoFwd
		elseif i==CARGO_AFT_STATION then target = plan.cargoAft end
		if math.abs(get(payloadStations[i])-target)>MASS_TOLERANCE then
			return false, string.format("station %d %.2f vs target %.2f", i-1, get(payloadStations[i]), target)
		end
	end
	if math.abs(get(cargo)-plan.payload)>MASS_TOLERANCE then
		return false, string.format("m_fixed %.2f vs payload %.2f", get(cargo), plan.payload)
	end
	if math.abs(stationPayload()-plan.payload)>MASS_TOLERANCE then
		return false, string.format("station sum %.2f vs payload %.2f", stationPayload(), plan.payload)
	end
	if math.abs(get(fuelTOT)-plan.fuel)>MASS_TOLERANCE then
		return false, string.format("fuel %.2f vs plan %.2f", get(fuelTOT), plan.fuel)
	end
	local expectedGross = get(emptyWeight)+get(cargo)+get(fuelTOT)
	if math.abs(get(grossWeight)-expectedGross)>MASS_TOLERANCE then
		return false, string.format("gross %.2f vs empty %.2f + fixed %.2f + fuel %.2f = %.2f",
			get(grossWeight), get(emptyWeight), get(cargo), get(fuelTOT), expectedGross)
	end
	return true, ""
end

function update()
	local epoch = get(startupEpoch)
	if epoch~=previousEpoch then
		loading = nil
		confirmedPlan = nil
		previousPlan = nil
		previousEpoch = epoch
		set(pointer, 0)
		if epoch>0 and get(load)==0 then writePayload(nil, 0, 0) end
	end
	normalizeLoadingInputs()
	local plan = calculatePlan()
	set(PW, plan.passengers)
	set(CW, plan.cargo)
	set(TF, plan.tripFuel)
	set(CF, plan.reserveFuel)
	set(PF, plan.groundFuel)
	set(NF, plan.fuel)
	set(zfwCGOut,plan.zfwCG)
	set(takeoffCGOut,plan.rleTakeoffCG or plan.takeoffCG)
	set(landingCGOut,plan.rleLandingCG or plan.landingCG)
	set(cgFwdOut,plan.cgFwd)
	set(cgAftOut,plan.cgAft)
	set(cgTargetMetOut,plan.cgTargetMet and 1 or 0)

	-- Editing a completed plan requires a new load. Hot starts retain native mass.
	if get(load)==1.5 and ((previousPlan and not samePlan(previousPlan, plan))
		or (confirmedPlan and math.abs(get(cargo)-confirmedPlan.payload)>MASS_TOLERANCE)) then
		setLoadMsg("PLAN CHANGED")
		clearLoading()
	end
	if get(load)==1 then
		if loading and not samePlan(loading.plan, plan) then
			loadingLog("Load aborted: loading inputs changed during load.", true)
			setLoadMsg("PLAN CHANGED")
			clearLoading()
		elseif not loading then
			if canLoad() then
				beginLoading(plan)
			else
				loadingLog(string.format("Cannot load: aircraft must be on ground (onground=%d).", get(onground)), true)
				setLoadMsg("IN FLIGHT")
				clearLoading()
			end
		end
	else
		loading = nil
	end

	local dt = get(frame_time)
	if loading and get(pause)==0 and dt>0 and dt==dt and dt<math.huge then
		if loading.finalWritten and massApplied(loading.plan) then
			loadingLog(string.format("Loaded: PAX OA/OB/OC/OD/OE %.1f/%.1f/%.1f/%.1f/%.1f kg; CARGO FWD %.1f kg, CARGO AFT %.1f kg; payload %.1f kg, fuel %.1f kg, gross %.1f kg.",
				get(payloadStations[1]), get(payloadStations[2]), get(payloadStations[3]),
				get(payloadStations[4]), get(payloadStations[5]),
				get(payloadStations[CARGO_FWD_STATION]), get(payloadStations[CARGO_AFT_STATION]),
				get(cargo), get(fuelTOT), get(grossWeight)))
			confirmedPlan = loading.plan
			loading = nil
			set(load, 1.5)
			set(pointer, 0)
			set(startF, get(fuelTOT))
			setLoadMsg("")
		else
			if loading.finalWritten then
					-- Count only consecutive failing frames; a passing frame resets
					-- the timer so transient dataref readback lag cannot accumulate.
					-- Keep the first failing reason for diagnostics.
					local applied, reason = massApplied(loading.plan)
					loading.diagT = (loading.diagT or 0)+dt
					if loading.diagT>=1 then
						loading.diagT = 0
						loadingLog(string.format("Verify diag: st=%.1f/%.1f/%.1f/%.1f/%.1f/%.1f/%.1f fixed=%.2f fuel=%.2f ok=%s",
							get(payloadStations[1]), get(payloadStations[2]), get(payloadStations[3]),
							get(payloadStations[4]), get(payloadStations[5]),
							get(payloadStations[6]), get(payloadStations[7]),
							get(cargo), get(fuelTOT), tostring(applied)))
					end
					if applied then loading.verifyTime = 0 loading.failReason = nil
					else
						if loading.verifyTime==0 then loadingLog("Verify failing: "..(reason or "?"), true) end
						loading.verifyTime = loading.verifyTime+dt
						loading.failReason = reason
					end
				end
			loading.elapsed = math.min(loading.elapsed+dt, LOADING_SECONDS)
			local progress = loading.elapsed/LOADING_SECONDS
			-- Absolute targets avoid losing per-frame increments to native readback lag.
			for i=1,#payloadStations do
				local target = 0
				if i<=5 then target = loading.plan.zoneMasses[i]
				elseif i==CARGO_FWD_STATION then target = loading.plan.cargoFwd
				elseif i==CARGO_AFT_STATION then target = loading.plan.cargoAft end
				set(payloadStations[i], loading.initialStations[i]+(target-loading.initialStations[i])*progress)
			end
			for i=1,#tanks do
				local target = loading.plan.fuel*tankRatios[i]
				set(tanks[i], loading.initialFuel[i]+(target-loading.initialFuel[i])*progress)
			end
			set(pointer, loading.elapsed*0.5-math.floor(loading.elapsed*0.5))
			loading.finalWritten = progress==1
			if loading.verifyTime>=VERIFY_SECONDS then
				local failReason = loading.failReason or "unknown"
				setLoadMsg(verifyFailCode(failReason))
				loadingLog(string.format("Load not applied (%s): PAX OA/OB/OC/OD/OE %.1f/%.1f/%.1f/%.1f/%.1f kg; CARGO FWD %.1f/%.1f, CARGO AFT %.1f/%.1f kg; payload %.1f/%.1f kg, station sum %.1f kg, fuel %.1f/%.1f kg, gross %.1f kg.",
					failReason or "unknown",
					get(payloadStations[1]), get(payloadStations[2]), get(payloadStations[3]),
					get(payloadStations[4]), get(payloadStations[5]),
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
		if get(load)==0 then
			-- Do not gate here: update() validates the plan and on-ground state.
			normalizeLoadingInputs()
			set(load, 1) -- update() creates the load plan after startup-epoch checks.
		elseif get(load)==1.5 then 
			clearLoading()
			for i=1,#tanks do set(tanks[i], 2000*tankRatios[i]) end
			writePayload(nil, 0, 0)
		end
	end
	
return 0
end
registerCommandHandler(LOAD, 0, LOAD_handler)	

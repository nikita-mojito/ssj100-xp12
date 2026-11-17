--[[RRJ-95/SSJ-100
  Program Script Name	:	AP.lua
  Editing Author Name :	Andrey Bogomolov, rewritten by Nikita K.
  Revisions:
  DATE       REV NO        DESCRIPTION
  2022-05-20	0.01a				Start of Dev
sim/cockpit2/autopilot/altitude_hold_status Autopilot Altitude hold status. 0=off,1=armed,2=captured
sim/cockpit/autopilot/autopilot_mode The autopilot master mode (off=0, flight director=1, on=2)

--]]
defineProperty("load", globalPropertyf("elec/AP/load"))

defineProperty("dsp1", globalPropertys("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

defineProperty("flight_time", globalPropertyf("flight_time")) -- flight time
defineProperty("frame_time", globalPropertyf("frame_time"))

defineProperty("power", globalPropertyf("power"))
defineProperty("avionics", globalPropertyf("sim/cockpit/electrical/avionics_on"))


defineProperty("override", globalPropertyf("sim/operation/override/override_nav_heading"))
defineProperty("OVR", globalPropertyf("sim/operation/override/override_autopilot"))
defineProperty("heading", globalPropertyf("sim/cockpit/autopilot/nav_steer_deg_mag"))
defineProperty("state", globalPropertyf("sim/cockpit/autopilot/autopilot_state"))
defineProperty("statemode", globalPropertyf("sim/cockpit/autopilot/autopilot_mode"))
defineProperty("HSI", globalPropertyf("sim/cockpit/switches/HSI_selector"))
defineProperty("mach", globalPropertyf("sim/flightmodel/misc/machno"))
defineProperty("bearing", globalPropertyf("sim/cockpit/autopilot/nav_steer_deg_mag"))
defineProperty("HDG", globalPropertyf("sim/cockpit2/gauges/indicators/heading_electric_deg_mag_pilot"))
defineProperty("HDGdial", globalPropertyf("sim/cockpit2/autopilot/heading_dial_deg_mag_pilot"))
defineProperty("HDGlegacy", globalPropertyf("sim/cockpit/autopilot/heading_mag"))
defineProperty("ALTdial", globalPropertyf("sim/cockpit/autopilot/altitude"))
defineProperty("VVIdial", globalPropertyf("sim/cockpit/autopilot/vertical_velocity"))
defineProperty("OBS1", globalPropertyf("sim/cockpit2/radios/actuators/nav1_obs_deg_mag_pilot"))
defineProperty("heading_status", globalPropertyf("sim/cockpit2/autopilot/heading_status"))
defineProperty("vvi_status", globalPropertyf("sim/cockpit2/autopilot/vvi_status"))
defineProperty("step", globalPropertyf("AP/step"))
defineProperty("ALTpos", globalPropertyf("AP/ALTpos"))
defineProperty("alt", globalPropertyf("disp/alt"))
defineProperty("altitude", globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot"))
defineProperty("metric", globalPropertyf("disp/metric"))
defineProperty("GA", globalPropertyf("AP/ga"))
defineProperty("GAE", globalPropertyf("AP/gaE"))
defineProperty("DH", globalPropertyf("sim/cockpit/misc/radio_altimeter_minimum"))
defineProperty("RA", globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot"))
defineProperty("SPDdial", globalPropertyf("sim/cockpit2/autopilot/airspeed_dial_kts_mach"))
defineProperty("IasMach", globalPropertyf("sim/cockpit2/autopilot/airspeed_is_mach"))
defineProperty("mode", globalPropertyf("sim/cockpit2/autopilot/flight_director_mode"))
defineProperty("ATHR", globalPropertyf("sim/cockpit2/autopilot/autothrottle_enabled"))
defineProperty("HNAVM", globalPropertyf("sim/cockpit/autopilot/mode_hnav"))
defineProperty("ALTAP", globalPropertyf("sim/cockpit2/autopilot/altitude_dial_ft"))


defineProperty("gatrk", globalPropertyf("AP/gatrk"))
defineProperty("DES", globalPropertyf("AP/des"))
defineProperty("CLB", globalPropertyf("AP/clb"))
defineProperty("clbup", globalPropertyf("AP/clbup"))
defineProperty("clbdown", globalPropertyf("AP/clbdown"))
defineProperty("vertMode", globalPropertyf("AP/active_vert_mode")) -- 0=V/S, 1=CLB, 2=DES
defineProperty("manvs", globalPropertyf("AP/manvs"))               -- 1=pilot took the V/S selector back
defineProperty("vviAuto", globalPropertyf("AP/vvi_auto"))          -- V/S last commanded by the CLB/DES controller (FBW.lua)
defineProperty("altHoldStatus", globalPropertyf("sim/cockpit2/autopilot/altitude_hold_status")) -- 0=off,1=armed,2=captured
defineProperty("althold", globalPropertyf("AP/althold"))
defineProperty("vnav", globalPropertyf("AP/vnav"))
defineProperty("APhz", globalPropertyf("AP/hz"))
defineProperty("fl", globalPropertyf("AP/fl"))
defineProperty("flM", globalPropertyf("AP/flM"))
defineProperty("hdg", globalPropertyf("AP/hdg"))
defineProperty("tyaga",globalPropertyf("misc/throttle"))
defineProperty("GSON", globalPropertyi("sim/cockpit2/autopilot/glideslope_status"))
defineProperty("lnav", globalPropertyf("AP/lnav"))
defineProperty("podgot", globalPropertyf("AP/podgot"))
defineProperty("GROUNDS", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh"))
defineProperty("speeddeg", globalPropertyf("AP/speeddeg"))
defineProperty("speedpfd", globalPropertyf("sim/cockpit/autopilot/airspeed"))
defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed"))
defineProperty("speedwarn", globalPropertyf("AP/speedwarn"))
defineProperty("speedup", globalPropertyf("AP/speedup"))
defineProperty("speeddown", globalPropertyf("AP/speeddown"))
defineProperty("speeds", globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot"))
defineProperty("speeddown", globalPropertyf("sim/cockpit2/gauges/indicators/vvi_fpm_pilot"))
defineProperty("flapsup", globalPropertyf("sim/cockpit2/controls/flap_ratio"))
defineProperty("atgotovka", globalPropertyf("AP/atgotovka"))
defineProperty("FLOOR", globalPropertyf("sim/flightmodel/position/alpha"))
defineProperty("afloors", globalPropertyf("AP/afloors"))
defineProperty("ENGINERPM", globalPropertyf("sim/flightmodel/engine/ENGN_N1_"))
defineProperty("zaborniks", globalPropertyf("AP/zaborniks"))
defineProperty("zaborniksco", globalPropertyf("AP/zaborniksco"))
defineProperty("zaborokno", globalPropertyf("AP/zaborokno"))
defineProperty("zaboroknoco", globalPropertyf("AP/zaboroknoco"))
defineProperty("vsdegs", globalPropertyf("AP/vsdegs"))
defineProperty("retards", globalPropertyf("AP/retards"))
defineProperty("deltap", globalPropertyf("AP/deltap"))
defineProperty("deltaps", globalPropertyf("AP/deltaps"))
defineProperty("deltapw", globalPropertyf("AP/deltapw"))
defineProperty("lwings", globalPropertyf("AP/lwings"))
defineProperty("flapsoff", globalPropertyf("AP/flapsoff"))
defineProperty("spoilers", globalPropertyf("sim/cockpit2/controls/speedbrake_ratio"))
defineProperty("groundAny", globalPropertyi("sim/flightmodel/failures/onground_any"))
defineProperty("Throttle1", globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[0]"))
defineProperty("Throttle2", globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[1]"))






local StartHeading=0
local hz=0
local flag=0
local flag1=0
local flag2=0
local Dt=0

-- A/T logic state.
-- AT READY is allowed to engage the autothrottle automatically only ONCE per
-- takeoff. After that the pilot can disconnect A/T at any time and this script
-- will not immediately switch it back on.
local atTakeoffAutoDone = false

-- A TOGA selection retracts deployed speedbrakes once. It may come from the
-- two thrust levers or from the go-around button on the pedestal.
local togaSpoilersHandled = false
local reverseModes = {
	globalPropertyi("sim/cockpit2/engine/actuators/prop_mode[0]"),
	globalPropertyi("sim/cockpit2/engine/actuators/prop_mode[1]")
}
local reverseDeploys = {
	globalPropertyf("sim/flightmodel2/engines/thrust_reverser_deploy_ratio[0]"),
	globalPropertyf("sim/flightmodel2/engines/thrust_reverser_deploy_ratio[1]")
}
local function reverseActive()
	-- Reverse also uses a positive throttle magnitude. Its selection and the
	-- physical buckets must both be clear before interpreting thrust as TOGA.
	return get(reverseModes[1])==3 or get(reverseModes[2])==3
		or get(reverseDeploys[1])>0.001 or get(reverseDeploys[2])>0.001
		or get(Throttle1)<0 or get(Throttle2)<0
end
local function retractSpoilersForToga()
	if reverseActive() then return end
	if not togaSpoilersHandled then
		-- Preserve the handle above CLB in flight so the FBW can later
		-- extend the panels again when the inhibit condition ends.
		if get(spoilers) > 0 and (get(groundAny) > 0
			or (get(Throttle1) <= 0.85 and get(Throttle2) <= 0.85)) then
			set(spoilers, 0)
		end
		togaSpoilersHandled = true
	end
end

local function updateTogaSpoilers()
	local lever1, lever2 = get(Throttle1), get(Throttle2)
	if reverseActive() then
		togaSpoilersHandled=false
	elseif lever1>=0.95 and lever2>=0.95 then
		retractSpoilersForToga()
	elseif lever1<0.90 or lever2<0.90 then
		togaSpoilersHandled=false
	end
end

-- Alpha Floor is the only mode that is allowed to force A/T ON. Remember the
-- exact A/T mode that existed before AFLOOR so it can be restored afterwards.
local afloorWasActive = false
local athrBeforeAfloor = 0

------ Vertical mode: V/S <-> CLB/DES
--
-- AP/active_vert_mode is the single source of truth for the vertical mode:
--   0 = plain V/S - the pilot owns the V/S selector
--   1 = CLB, 2 = DES - the speed-holding controller in FBW.lua owns the selector
-- It is armed here by the CLB button and cleared by clearVertMode() below.
-- The controller in FBW.lua must never arm itself: it used to switch on whenever
-- the V/S selector happened to point at the selected altitude, which is exactly
-- what the pilot does when flying V/S by hand, so after the first CLB/DES press
-- it grabbed the selector back every frame for the rest of the flight and V/S
-- could never be used again.
-- The FMA (fma.lua and the CLB/DES/VS elements in the .acf) reads the same
-- dataref, so the annunciation and the control law cannot disagree any more.
local vertArmGrace = 0
local gsVviDial = nil
local gsWasCaptured = false

-- set(state, N) writes the WHOLE sim/cockpit/autopilot/autopilot_state bitfield,
-- so it drops bit 1 (auto-throttle) together with every other mode. Keep the A/T
-- arm state across the write, otherwise arming a vertical mode silently switches
-- the autothrottle off and nothing holds the selected speed any more.
local vsCommand = findCommand("sim/autopilot/vertical_speed")
local function engageVS()
	local at, dial = get(ATHR), get(VVIdial)
	set(OVR, 1)
	-- Restore A/T and the selected value BEFORE activating V/S. X-Plane applies
	-- the command later in the frame: any state/A/T write after it can cancel V/S.
	set(ATHR, at)
	set(VVIdial, dial)
	-- vertical_speed TOGGLES the mode. CLB/DES already runs on an active V/S
	-- channel, so sending it again on a knob turn switches V/S OFF. Only engage
	-- when inactive; from G/S, explicitly replace the captured vertical mode.
	if vsCommand ~= nil and (get(vvi_status) < 2 or get(GSON) == 2) then
		commandOnce(vsCommand)
	elseif vsCommand == nil and get(vvi_status) < 2 then
		set(state, 16)
	end
end

local function clearVertMode(manual)
	set(vertMode, 0)
	set(clbup, 0)
	set(clbdown, 0)
	if manual then set(manvs, 1) end
end

local function armVertMode(m, vs)
	set(OVR, 1)
	engageVS()
	set(VVIdial, vs)
	set(vviAuto, get(VVIdial)) -- read back, so the pilot-input test starts in sync
	set(vertMode, m)
	set(manvs, 0)
	set(clbup,   m == 1 and 1 or 0)
	set(clbdown, m == 2 and 1 or 0)
	-- Ignore only the first frames of X-Plane's own V/S selector re-sync.
	-- A full second also swallowed a real VS-knob input after re-selecting CLB.
	vertArmGrace = 0.15
end


function update()
	local APS=get(state)
	local TL=0

	--- Vertical mode supervision (see the CLB/DES comment block above).
	-- Any of these hands the V/S selector back to the pilot, which is what makes
	-- V/S usable again after a CLB or DES has been flown.
	local vm = get(vertMode)
	local onGround = get(groundAny) > 0
	if vertArmGrace > 0 then vertArmGrace = vertArmGrace - get(frame_time) end
	if vm > 0 then
		-- PUSH ALT retains the selected CLB/DES on the ground, after liftoff and
		-- while AP is off. The same selection becomes active when AP is engaged.
		if not onGround and vm == 1 and get(altitude) >= get(ALTAP) - 50 then
			clearVertMode(false)                                  -- climb finished
		elseif not onGround and vm == 2 and get(altitude) <= get(ALTAP) + 50 then
			clearVertMode(false)                                  -- descent finished
		elseif vertArmGrace <= 0 then
			-- Both of these need X-Plane to have digested the mode change first,
			-- which is what the arming grace is for: on the first frames after the
			-- CLB button altitude_hold_status can still read "captured" and the V/S
			-- selector can still hold its old value, and either would cancel the
			-- mode again immediately.
			if get(altHoldStatus) == 2 and not onGround then
				clearVertMode(false)                              -- ALT captured
			elseif math.abs(get(VVIdial) - get(vviAuto)) > 50 then
				clearVertMode(true)                               -- pilot moved the V/S selector
				engageVS()                                        -- immediate manual V/S
			end
		end
		-- Watchdog: re-assert the V/S channel while a CLB/DES is armed. Whole-
		-- bitfield state writes elsewhere silently drop the mode, while the FMA
		-- keeps showing CLB/DES (it reads the latched mode, not the channel),
		-- so the aircraft could descend with CLB still annunciated.
		if get(altHoldStatus) ~= 2 and get(vvi_status) < 2 and get(GSON) ~= 2 then
			engageVS()
		end
	end

	-- G/S capture cancels any armed CLB/DES: the glideslope owns the vertical
	-- channel now. Otherwise the DES controller kept driving a negative V/S
	-- into the selector and the pilot-input guard below then kicked the
	-- aircraft OUT of G/S into manual V/S at that value (hard descent below
	-- the glideslope with AP still engaged).
	local gsOn = get(GSON) == 2
	if gsOn and not gsWasCaptured then
		clearVertMode(false)
	end
	gsWasCaptured = gsOn

	-- G/S does not use the CLB/DES selector mirror. Keep its own baseline so
	-- the first VS-knob detent leaves G/S and engages ordinary V/S immediately.
	if get(GSON) == 2 then
		local dial = get(VVIdial)
		if gsVviDial == nil then
			gsVviDial = dial
		elseif math.abs(dial - gsVviDial) > 50 then
			clearVertMode(true)
			engageVS()
			set(vviAuto, get(VVIdial))
			gsVviDial = nil
		end
	else
		gsVviDial = nil
	end

	--TOFLAPScheck
	if get(ENGINERPM) > 90 and get(RA) < 40 and get(flapsup) < 0.15 then
	set(flapsoff, 1)
	else
	set(flapsoff, 0)
	end

	--DELTA P

	if get(altitude) > 0 and get(altitude) < 5000 then
	set(deltap, 1)
	else
	set(deltap, 0)
	end

	if get(altitude) > 5000 and get(altitude) < 15000 then
	set(deltapw, 1)
	else
	set(deltapw, 0)
	end

	if get(altitude) > 15000 and get(altitude) < 50000 then
	set(deltaps, 1)
	else
	set(deltaps, 0)
	end

	--RETARDlogika?

	if get(RA) < 100 and get(flapsup) == 1 and get(speeds) > 80 and get(speeds) < 180 then
	set(retards, 1)
	else
	set(retards, 0)
	end

	--VSDEG

	if get(speeds) < 250 and get(RA) > 400 and get(VVIdial) > 3000 then
	set(vsdegs, 1)
	else
	set(vsdegs, 0)
	end


	-- Both thrust levers at TOGA: act only on entry, including a TOGA start.
	-- The lower reset threshold prevents repeated writes near the detent.
	updateTogaSpoilers()

	-- Calculate AFLOOR condition before normal A/T logic so AFLOOR always has
	-- priority and can remember the real pre-AFLOOR A/T state.
	-- RLE 2.27.10 p.11: AFLOOR is inhibited below 98 ft / 65 kt or above M 0.5.
	local afloorAvailable = get(RA) >= 98
		and get(speeds) >= 65 and get(mach) <= 0.5
	-- RLE hysteresis: engage above 9 deg; release only below 8.5 deg.
	-- Leaving the allowed envelope clears the latch immediately.
	local alpha = get(FLOOR)
	if not afloorAvailable then
		afloorWasActive = false
	elseif alpha > 9 then
		afloorWasActive = true
	elseif alpha < 8.5 then
		afloorWasActive = false
	end
	local afloorActive = afloorWasActive

	-- AT READY -> A/T ON
	--
	-- ONE-SHOT takeoff transition. The old code forced ATHR=1 every frame while
	-- its conditions were true, so A/T DISCONNECT was immediately cancelled.
	-- After this automatic engagement has happened once, pilot disconnect has
	-- priority for the rest of the flight. Reset only after landing.
	if get(RA) < 10 and get(speeds) < 80 then
		atTakeoffAutoDone = false
	end

	if not atTakeoffAutoDone
		and not afloorActive
		and get(ENGINERPM) > 95
		and get(speeds) > 120
		and get(RA) > 800
		and get(atgotovka) == 1 then

		set(ATHR, 1)
		set(SPDdial, get(speeds))
		atTakeoffAutoDone = true
	end

	--AFLOOR

	if afloorActive then
    set(afloors, 1)
	set(Throttle1, 1)
	set(Throttle2, 1)
	set(SPDdial, 200)
	set(ATHR, 1)
	-- High AFLOOR thrust makes the FBW stow the panels; keep the handle
	-- position so they can return when the thrust block is removed.
	else
	set(afloors, 0)
	end

	--SPEED WARN

	if get(ATHR) == 1 and get(speedpfd) < get(speeds) then
	set(speedwarn, 1)
	else
	set(speedwarn, 0)
	end

	--SPEED DEGradation

	if get(statemode) < 2 then
	set(speeddeg, 1)
	else
	set(speeddeg, 0)
	end



	---------- ALT dial

	if get(metric)==0 then
		set(alt, math.floor(get(altitude) / 20 + 0.5) * 20)
		set(fl, math.floor(get(ALTdial)/100))
		set(ALTpos, get(ALTdial)/50)
	else
		set(alt, math.floor(get(altitude)*0.3048 / 10 + 0.5) * 10)
		set(flM, math.floor(get(ALTdial)*0.3048))
		set(ALTpos, get(ALTdial)/500)
	end


		------- VNAVtest

	if get(heading_status)==2 and hz==0 then set(hdg, 1) else set(hdg, 0) end

	------- Holding Position
	if hz==1 and flag==0 then
		flag=1
		StartHeading=get(OBS1)
		Dt=0
	end

	if flag==1 and Dt<10 then
		set(HDGdial, StartHeading)
		Dt=Dt+get(speed)*get(frame_time)*0.000539956803
	elseif	flag==1 and Dt>10 then
		StartHeading=math.mod(StartHeading+180,360)
		Dt=0
	end


	------------ LNAV

	if get(lnav) == 1 and get(mach)>0.5 then
		set(override, 0)
		--set(heading, get(bearing))
	else
		set(override, 0)
	end
	set(APhz, hz)
	set(GAE, flag1)



	TL=TL+get(mode)*30
	set(load, TL)
	--set(dsp1, type(DEC_HEX(APS)))
	--set(dsp2, get(HNAVM))
	--set(dsp3, get(OVR))
end

------------ Air intake covers and cockpit window blinds
--
-- These blocks used to sit INSIDE update(), so findCommand() and
-- registerCommandHandler() ran on every single frame: a new handler was attached
-- to each command every frame, and SASL logged two lines per frame for each name
-- it could not resolve. That is what grew Log.txt to 106 MB in one session, and
-- the frame-time it costs destabilises the discrete PI loops in FBW.lua, which
-- integrate with the frame time. They belong at file scope, running once.
--
-- Registration is guarded: registering a handler on a command that does not
-- exist, or with a nil handler, is exactly what SASL was complaining about.

local function registerIfPresent(cmd, handler, name)
	if cmd ~= nil and handler ~= nil then
		registerCommandHandler(cmd, 0, handler)
	else
		print("AP.lua: skipping command "..tostring(name).." - not registered")
	end
end

ZAB = findCommand("ZAB")
function ZAB_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(zaborniks, 1)
	elseif 2 == phase then
		set(zaborniks, 0)
	end
	return 0
end
registerIfPresent(ZAB, ZAB_handler, "ZAB")

ZABCO = findCommand("ZABCO")
function ZABCO_handler(phase)
	if 0 == phase then
		set(zaborniksco, 1)
	elseif 2 == phase then
		set(zaborniksco, 0)
	end
	return 0
end
registerIfPresent(ZABCO, ZABCO_handler, "ZABCO")

ZABOKNO = findCommand("ZABOKNO")
function ZABOKNO_handler(phase)
	if 0 == phase then
		set(zaborokno, 2)
	elseif 2 == phase then
		set(zaborokno, 0)
	end
	return 0
end
registerIfPresent(ZABOKNO, ZABOKNO_handler, "ZABOKNO")

-- This one was also named ZABOKNO_handler, so it overwrote the handler above and
-- the captain's blind switch drove the FIRST OFFICER's blind instead. The
-- registration below already referred to ZABOKNOCO_handler, which consequently
-- did not exist at all - hence "can't load component ZABOKNOCO_handler".
ZABOKNOCO = findCommand("ZABOKNOCO")
function ZABOKNOCO_handler(phase)
	if 0 == phase then
		set(zaboroknoco, 2)
	elseif 2 == phase then
		set(zaboroknoco, 0)
	end
	return 0
end
registerIfPresent(ZABOKNOCO, ZABOKNOCO_handler, "ZABOKNOCO")

-- The LIWING block that used to live here has been removed: the command is never
-- created by avionics.lua and nothing reads AP/lwings - no object animation, no
-- .acf element - so it only produced two log lines per frame.

LNAV = findCommand("LNAV")
function LNAV_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(OVR, 1)
		set(state, 512)
		set(HSI, 2)
		if get(lnav) == 1 then
		set(state, 2)
		set(lnav, 0)
		set(podgot, 0)
		else
		set(lnav, 1)
		set(podgot, 1)
		set(gatrk, 0)
		end
	elseif 2 == phase then
		set(OVR, 0)
		end
		return 0
end
registerCommandHandler(LNAV, 0, LNAV_handler)

--ALT HOLD

ALTHOLD = findCommand("ALTHOLD")
function ALTHOLD_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
if 0 == phase then
	clearVertMode(true) -- ALT HOLD gives the V/S selector back to the pilot
	if get(vvi_status) < 2 then
	engageVS()
	set(VVIdial, 0)
end
elseif 2 == phase then
set(VVIdial, 0)
end
return 0
end
registerCommandHandler(ALTHOLD, 0, ALTHOLD_handler)

--AT PODGOTOVKA

ATGOTOV = findCommand("ATGOTOV")
function ATGOTOV_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	-- РЛЭ 2.22.20 стр.43-44: кнопка A/T на FCP.
	-- АТ включён: нажатие отключает АТ. «Подготовка» снята: повторное нажатие
	-- снимает «Подготовку». На земле ниже 80 kt: включает «Подготовку».
	-- В полёте: сразу включает АТ. Отпускание кнопки ничего не меняет.
	if 0 == phase then
		if get(ATHR) ~= 0 then
			set(ATHR, 0)
			set(atgotovka, 0)
		elseif get(atgotovka) == 1 then
			set(atgotovka, 0)
		elseif get(RA) < 10 and get(speeds) < 80 then
			set(atgotovka, 1)
		else
			set(ATHR, 1)
		end
	end
	return 0
end
registerCommandHandler(ATGOTOV, 0, ATGOTOV_handler)



----- Go Around

	APGA = findCommand("APGA")
	function APGA_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
		if 0 == phase then
			retractSpoilersForToga()
			set(OVR, 1)
			clearVertMode(false) -- the go-around flies its own V/S and needs the A/T
			engageVS()
			set(HSI, 2)
			if get(ATHR) == 1 then
			set(VVIdial, 2500)
			set(SPDdial, 190)
			set(gatrk, 1)
			set(lnav, 0)
			else
			set(gatrk, 0)
			end
			elseif 2 == phase then
			set(gatrk, 2)
			set(OVR, 0)
			end
			return 0
	end
	registerCommandHandler(APGA, 0, APGA_handler)

--CLB/DES

CLB = findCommand("CLB")
function CLB_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
if 0 == phase then
	-- Compare against altitude (ft) and NOT against disp/alt: disp/alt carries
	-- METRES while the metric readout is selected, which made the direction test
	-- pick CLB even when the selected altitude was below the aircraft.
	local target = get(ALTAP)
	local now    = get(altitude)
	if get(groundAny) > 0 then
	armVertMode(1, 2500)   -- ground selection is always CLB, never manual V/S
	elseif target > now + 100 then
	armVertMode(1, 2500)   -- CLB
	elseif target < now - 100 then
	armVertMode(2, -2500)  -- DES
	else
	clearVertMode(false)   -- already at the selected altitude, nothing to fly
	end
	elseif 2 == phase then
	set(OVR, 0)
	end
return 0
end
registerCommandHandler(CLB, 0, CLB_handler)

VNAV = findCommand("VNAV")
function VNAV_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		clearVertMode(false) -- VNAV drives its own V/S
		set(vnav, 1-get(vnav))
		set(OVR, 1)
		set(state, 4096)
			if get(vnav)==1 then
			set(HSI, 2)
			set(state, 4096)
			end
			if get(vvi_status)<2 then
			set(state, 16)
		else
			set(VVIdial, 0)
			if get(vvi_status)==2 then
			set(state, 4096)
			end
			if get(IasMach)==1 then
			set(SPDdial, 0.4)
			else
			set(SPDdial, 250)
			end
			set(VVIdial, 1000)
		end
	elseif 2 == phase then
	set(OVR, 0)
	end
return 0
end
registerCommandHandler(VNAV, 0, VNAV_handler)

-- HDG/TRK selector: true cyclic 000 <-> 359.
-- The original OBJ uses bounded axis_knob manipulators, so counter-clockwise
-- rotation physically stops at 0. These custom commands do the wrap explicitly.
local HDG_UP_CMD = findCommand("SSJ/HDG_UP")
if HDG_UP_CMD == nil then
	createCommand("SSJ/HDG_UP", "SSJ HDG/TRK selector clockwise")
	HDG_UP_CMD = findCommand("SSJ/HDG_UP")
end

local HDG_DN_CMD = findCommand("SSJ/HDG_DN")
if HDG_DN_CMD == nil then
	createCommand("SSJ/HDG_DN", "SSJ HDG/TRK selector counter-clockwise")
	HDG_DN_CMD = findCommand("SSJ/HDG_DN")
end

local function setSelectedHeading(v)
	set(HDGdial, v)
	set(HDGlegacy, v)
end

local function HDG_UP_handler(phase)
	if phase == 0 then
		local h = math.floor(get(HDGdial) + 0.5)
		if h >= 359 then
			setSelectedHeading(0)
		else
			setSelectedHeading(h + 1)
		end
	end
	return 0
end

local function HDG_DN_handler(phase)
	if phase == 0 then
		local h = math.floor(get(HDGdial) + 0.5)
		if h <= 0 then
			setSelectedHeading(359)
		else
			setSelectedHeading(h - 1)
		end
	end
	return 0
end

if HDG_UP_CMD ~= nil then registerCommandHandler(HDG_UP_CMD, 0, HDG_UP_handler) end
if HDG_DN_CMD ~= nil then registerCommandHandler(HDG_DN_CMD, 0, HDG_DN_handler) end

HZ = findCommand("HZ")
function HZ_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if hz==0 then
			if get(hdg)==0 then set(statemode, 1) end
			hz=1
		else hz=0 flag=0
		end
	end
return 0
end
registerCommandHandler(HZ, 0, HZ_handler)

APUP = findCommand("APUP")
function APUP_handler(phase)
	if 1 == phase then
		local current = get(ALTdial)
		local increment = get(step) == 0 and 100 or 1000
		local rounded = math.ceil(current / increment) * increment
		set(ALTdial, rounded)
	end
return 0
end
registerCommandHandler(APUP, 0, APUP_handler)

APDN = findCommand("APDN")
function APDN_handler(phase)
	if 1 == phase then
		local current = get(ALTdial)
		local increment = get(step) == 0 and 100 or 1000
		local rounded = math.floor(current / increment) * increment
		set(ALTdial, rounded)
	end
return 0
end
registerCommandHandler(APDN, 0, APDN_handler)

METRIC = findCommand("METRIC")
function METRIC_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(metric, 1-get(metric))
	end
return 0
end
registerCommandHandler(METRIC, 0, METRIC_handler)


function DEC_HEX(IN)
    local B,K,OUT,I,D=16,"0123456789ABCDEF","",0
    while IN>0 do
        I=I+1
        IN,D=math.floor(IN/B),math.mod(IN,B)+1
        OUT=string.sub(K,D,D)..OUT
    end
    return OUT
end


defineProperty("power", globalPropertyf("power"))
defineProperty("avionics", globalPropertyf("sim/cockpit2/switches/avionics_power_on"))
defineProperty("ENGN", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("flight_time", globalPropertyf("flight_time")) -- flight time
--Saveliy Kanaev

--- Systems

defineProperty("p0", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[0]"))
defineProperty("p1", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[1]"))
defineProperty("p2", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[2]"))
defineProperty("p3", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[3]"))
defineProperty("p4", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[4]"))
defineProperty("pLt", globalPropertyf("fuel/pumpLt"))
defineProperty("pRt", globalPropertyf("fuel/pumpRt"))
defineProperty("R1", globalPropertyf("fuel/butR1"))
defineProperty("R2", globalPropertyf("fuel/butR2"))
defineProperty("L1", globalPropertyf("fuel/butL1"))
defineProperty("L2", globalPropertyf("fuel/butL2"))
defineProperty("cross", globalPropertyf("fuel/cross"))
defineProperty("jARM", globalPropertyf("fuel/jettisonARM"))
defineProperty("jACT", globalPropertyf("fuel/jettisonACT"))

local sys_fuel={p0, p1, p2, p3, p4, pLt, pRt, R1, R2, L1, L2, cross, jARM, jACT}

defineProperty("lemer", globalPropertyf("lights/emer"))

local sys_light={lemer}

defineProperty("auto1", globalPropertyf("gear/autoL"))
defineProperty("auto2", globalPropertyf("gear/autoR"))
defineProperty("auto3", globalPropertyf("gear/autoF"))
defineProperty("emer", globalPropertyf("gear/emer"))
defineProperty("cool", globalPropertyf("gear/coolant"))

local sys_gear={auto1, auto2, auto3, emer, cool}

defineProperty("airL", globalPropertyf("temp/airL"))
defineProperty("airR", globalPropertyf("temp/airR"))
defineProperty("airG", globalPropertyf("temp/airG"))
defineProperty("bleed", globalPropertyf("air/bleed"))
defineProperty("heater", globalPropertyf("temp/heater"))
defineProperty("auto_alt", globalPropertyf("air/auto_alt"))
defineProperty("auto_vvi", globalPropertyf("air/auto_vvi"))
defineProperty("vent", globalPropertyf("air/vent"))
defineProperty("extract", globalPropertyf("air/extract"))
defineProperty("test", globalPropertyf("air/test"))
defineProperty("avio", globalPropertyf("temp/fan_avio"))
defineProperty("smoke_ext", globalPropertyf("temp/smoke_extract"))
defineProperty("smoke_off", globalPropertyf("temp/smoke_off"))
defineProperty("cooling", globalPropertyf("temp/cooling"))
defineProperty("mask", globalPropertyf("air/mask_on"))
defineProperty("oxy", globalPropertyf("air/oxy_off"))

local sys_air={airL, airR, airG, bleed, heater, auto_alt, auto_vvi, vent, extract, test, avio, smoke_ext, smoke_off, cooling, mask, oxy}

defineProperty("ign0", globalPropertyf("ice/ignite0"))
defineProperty("ign1", globalPropertyf("ice/ignite1"))
defineProperty("win", globalPropertyf("ice/window"))
defineProperty("aoa", globalPropertyf("ice/aoa"))
defineProperty("pitot", globalPropertyf("ice/pitot"))
defineProperty("wing", globalPropertyf("ice/wing"))
defineProperty("inlet", globalPropertyf("ice/inlet"))

local sys_deice={ign0, ign1, win, aoa, pitot, wing, inlet}

defineProperty("apuS", globalPropertyf("apu/start"))
defineProperty("apuW", globalPropertyf("apu/sw"))
defineProperty("aux", globalPropertyf("hyd/aux"))
defineProperty("e3",globalPropertyf("elec/bat1"))
defineProperty("e4",globalPropertyf("elec/bat2"))
defineProperty("e5",globalPropertyf("elec/bat3"))
defineProperty("e6",globalPropertyf("elec/bat4"))
defineProperty("e7",globalPropertyf("elec/genL"))
defineProperty("e8",globalPropertyf("elec/genR"))
defineProperty("e9",globalPropertyf("elec/genA"))
defineProperty("e10",globalPropertyf("elec/galley"))
defineProperty("e11",globalPropertyf("elec/ext"))
defineProperty("e12",globalPropertyf("elec/disc1"))
defineProperty("e13",globalPropertyf("elec/disc2"))
defineProperty("e14",globalPropertyf("elec/disc3"))


local sys_elec={apuS, apuW, aux, e7, e8, e9, e10, e11, e12, e13, e14, e3, e4, e5, e6}

defineProperty("d0", globalPropertyf("fire/disch0"))
defineProperty("d1", globalPropertyf("fire/disch1"))
defineProperty("d2", globalPropertyf("fire/disch2"))
defineProperty("d3", globalPropertyf("fire/disch3"))
defineProperty("d4", globalPropertyf("fire/disch4"))
defineProperty("fireL", globalPropertyf("fire/fireL"))
defineProperty("fireA", globalPropertyf("fire/fireA"))
defineProperty("fireR", globalPropertyf("fire/fireR"))

local sys_fire={d0,d1,d2,d3,d4,fireL, fireA, fireR}

defineProperty("startL", globalPropertyf("startL"))
defineProperty("startR", globalPropertyf("startR"))

local sys_start={startL, startR}

--- Buttons

defineProperty("bfp0", globalPropertyf("but/sim/cockpit2/fuel/fuel_tank_pump_on0"))
defineProperty("bfp1", globalPropertyf("but/sim/cockpit2/fuel/fuel_tank_pump_on1"))
defineProperty("bfp2", globalPropertyf("but/sim/cockpit2/fuel/fuel_tank_pump_on2"))
defineProperty("bfp3", globalPropertyf("but/sim/cockpit2/fuel/fuel_tank_pump_on3"))
defineProperty("bfp4", globalPropertyf("but/sim/cockpit2/fuel/fuel_tank_pump_on4"))
defineProperty("bfp5", globalPropertyf("but/fuel/pumpLt"))
defineProperty("bfp6", globalPropertyf("but/fuel/pumpRt"))
defineProperty("bR1", globalPropertyf("but/fuel/butR1"))
defineProperty("bR2", globalPropertyf("but/fuel/butR2"))
defineProperty("bL1", globalPropertyf("but/fuel/butL1"))
defineProperty("bL2", globalPropertyf("but/fuel/butL2"))
defineProperty("bcross", globalPropertyf("but/fuel/cross"))
defineProperty("bjARM", globalPropertyf("but/fuel/jettisonARM"))
defineProperty("bjACT", globalPropertyf("but/fuel/jettisonACT"))

local  but_fuel={bfp0, bfp1, bfp2, bfp3, bfp4, bfp5, bfp6, bR1, bR2, bL1, bL2, bcross, bjARM, bjACT}

defineProperty("blemer", globalPropertyf("but/lights/emer"))

local but_light={blemer}

defineProperty("bauto1", globalPropertyf("but/gear/autoL"))
defineProperty("bauto2", globalPropertyf("but/gear/autoR"))
defineProperty("bauto3", globalPropertyf("but/gear/autoF"))
defineProperty("bemer", globalPropertyf("but/gear/emer"))
defineProperty("bcool", globalPropertyf("but/gear/coolant"))

local but_gear={bauto1, bauto2, bauto3, bemer, bcool}

defineProperty("bairL", globalPropertyf("but/temp/airL"))
defineProperty("bairR", globalPropertyf("but/temp/airR"))
defineProperty("bairG", globalPropertyf("but/temp/airG"))
defineProperty("bbleed", globalPropertyf("but/temp/airbleed"))
defineProperty("bheater", globalPropertyf("but/temp/heater"))
defineProperty("bauto_alt", globalPropertyf("but/air/auto_alt"))
defineProperty("bauto_vvi", globalPropertyf("but/air/auto_vvi"))
defineProperty("bvent", globalPropertyf("but/air/vent"))
defineProperty("bextract", globalPropertyf("but/air/extract"))
defineProperty("btest", globalPropertyf("but/air/test"))
defineProperty("bavio", globalPropertyf("but/temp/fan_avio"))
defineProperty("bsmoke_ext", globalPropertyf("but/temp/smoke_extract"))
defineProperty("bsmoke_off", globalPropertyf("but/temp/smoke_off"))
defineProperty("bcooling", globalPropertyf("but/temp/cooling"))
defineProperty("bmask", globalPropertyf("but/air/mask_on"))
defineProperty("boxy", globalPropertyf("but/air/oxy_off"))

local but_air={bairL, bairR, bairG, bbleed, bheater, bauto_alt, bauto_vvi, bvent, bextract, btest, bavio, bsmoke_ext, bsmoke_off, bcooling, bmask, boxy}

defineProperty("bign0", globalPropertyf("but/ice/ignite0"))
defineProperty("bign1", globalPropertyf("but/ice/ignite1"))
defineProperty("bwin", globalPropertyf("but/ice/window"))
defineProperty("baoa", globalPropertyf("but/ice/aoa"))
defineProperty("bpitot", globalPropertyf("but/ice/pitot"))
defineProperty("bwing", globalPropertyf("but/ice/wing"))
defineProperty("binlet", globalPropertyf("but/ice/inlet"))

local but_deice={bign0, bign1, bwin, baoa, bpitot, bwing, binlet}
-- Maintained rotary selectors work even with avionics/electrical power OFF.
local antiIceSystems = {wing, ign0, ign1}
local antiIceButtons = {bwing, bign0, bign1}

defineProperty("bapuS", globalPropertyf("but/apu/start"))
defineProperty("bapuW", globalPropertyf("but/apu/sw"))
defineProperty("baux", globalPropertyf("but/hyd/aux"))
defineProperty("be3",globalPropertyf("but/elec/bat1"))
defineProperty("be4",globalPropertyf("but/elec/bat2"))
defineProperty("be5",globalPropertyf("but/elec/bat3"))
defineProperty("be6",globalPropertyf("but/elec/bat4"))
defineProperty("be7",globalPropertyf("but/elec/genL"))
defineProperty("be8",globalPropertyf("but/elec/genR"))
defineProperty("be9",globalPropertyf("but/elec/genA"))
defineProperty("be10",globalPropertyf("but/elec/galley"))
defineProperty("be11",globalPropertyf("but/elec/ext"))
defineProperty("be12",globalPropertyf("but/elec/disc1"))
defineProperty("be13",globalPropertyf("but/elec/disc2"))
defineProperty("be14",globalPropertyf("but/elec/disc3"))
-- Existing INV panel binding: 0 = selected ON, 1 = selected OFF.
-- This is a maintained switch, not an avionics-power indication.
defineProperty("bavionics",globalPropertyf("but/elec/avio"))


local but_elec={bapuS, bapuW, baux, be7, be8, be9, be10, be11, be12, be13, be14, be3, be4, be5, be6}

defineProperty("bd0", globalPropertyf("but/fire/disch0"))
defineProperty("bd1", globalPropertyf("but/fire/disch1"))
defineProperty("bd2", globalPropertyf("but/fire/disch2"))
defineProperty("bd3", globalPropertyf("but/fire/disch3"))
defineProperty("bd4", globalPropertyf("but/fire/disch4"))
defineProperty("bfireL", globalPropertyf("but/fire/fireL"))
defineProperty("bfireA", globalPropertyf("but/fire/fireA"))
defineProperty("bfireR", globalPropertyf("but/fire/fireR"))

local but_fire={bd0,bd1,bd2,bd3,bd4,bfireL, bfireA, bfireR}

defineProperty("bstartL", globalPropertyf("but/startL"))
defineProperty("bstartR", globalPropertyf("but/startR"))

local but_start={bstartL, bstartR}

defineProperty("zero", globalPropertyf("zero"))

defineProperty("sys1", globalPropertyf("hyd/sys1"))
defineProperty("sys2", globalPropertyf("hyd/sys2"))
defineProperty("sys3", globalPropertyf("hyd/sys3"))
defineProperty("sys4", globalPropertyf("hyd/sys4"))
defineProperty("starter", globalPropertyf("eng/starter"))
defineProperty("steer", globalPropertyf("xap/steering_status"))


defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))
defineProperty("startupEpoch", globalPropertyf("startup/state_epoch"))
defineProperty("lock3", globalPropertyf("prep/lock3"))


flag=0
local electricalButtonsInitialized=false
local electricalStartupEpoch=nil
function update()
	set(zero, 0)
	local temp=0

	set(bfp0, 1)
	set(bfp1, 1)
	set(bfp2, 1)

	-- Capture the startup selections once, including cold-and-dark.
	-- Thereafter electrical controls must also work with avionics unpowered.
	if not electricalButtonsInitialized or electricalStartupEpoch ~= get(startupEpoch) then
		electricalButtonsInitialized=true
		electricalStartupEpoch=get(startupEpoch)
		for i=1,15 do set(but_elec[i], get(sys_elec[i])) end
		for i=1,3 do set(antiIceButtons[i], get(antiIceSystems[i])) end
	end
	for i=1,15 do set(sys_elec[i], get(but_elec[i])) end
	for i=1,3 do set(antiIceSystems[i], get(antiIceButtons[i])) end

	-- INV is owned by the pilot through but/elec/avio.  Its one-time default
	-- and connection to X-Plane's inverter switch are handled in power.lua.
	-- Never derive this button from batteries or the avionics master.

	if get(avionics)==0 then
		flag=0
		for i=1,14 do
			if i==13 or i==14 then set(but_fuel[i], 0)
			else set(but_fuel[i], 1) end
		end

		for i=1,1 do set(but_light[i], 0) end

		for i=1,5 do set(but_gear[i], 0) end

		for i=1,16 do set(but_air[i], 0) end

		--for i=1,15 do set(but_elec[i], 0) end

		for i=1,7 do
			-- 1/2 = engine selectors, 6 = wing selector; never reset their positions.
			if i~=1 and i~=2 and i~=6 then set(but_deice[i], 0) end
		end

		for i=1,8 do set(but_fire[i], 0) end

		for i=1,2 do set(but_start[i], 0) end


	end

	if get(avionics)==1 and flag==0 then
		flag=1
		for i=1,14 do set(but_fuel[i], get(sys_fuel[i])) end
		for i=1,1 do set(but_light[i], get(sys_light[i])) end
		for i=1,5 do set(but_gear[i], get(sys_gear[i])) end
		for i=1,16 do set(but_air[i], get(sys_air[i])) end
		for i=1,7 do set(but_deice[i], get(sys_deice[i])) end
		for i=1,8 do set(but_fire[i], get(sys_fire[i])) end
		for i=1,2 do set(but_start[i], get(sys_start[i])) end
	elseif get(avionics)==1 and flag==1 then
		for i=1,14 do set(sys_fuel[i], get(but_fuel[i])) end
		for i=1,1 do set(sys_light[i], get(but_light[i])) end
		for i=1,5 do set(sys_gear[i], get(but_gear[i])) end
		for i=1,16 do set(sys_air[i], get(but_air[i])) end
		for i=1,7 do set(sys_deice[i], get(but_deice[i])) end
		for i=1,8 do set(sys_fire[i], get(but_fire[i])) end
		for i=1,2 do set(sys_start[i], get(but_start[i])) end
	end


	if get(ENGN)>10 and get(flight_time)<0.1 then
		for i=1,14 do
			if i==4 or i==5 or i==6 or i==7 or i==12 or i==13 or i==14 then set(but_fuel[i], 0)
			else set(but_fuel[i], 1) end
		end
	end



	--set(dsp1, get(be3))
	--set(dsp2, get(e3))
	--set(dsp3, get(bapuW))
	--set(dsp4, get(bauto1))

end

-- Retain the legacy command name; it now operates INV, not avionics.
bat = findCommand("shortcuts/batteries")
function bat_handler(phase)  -- 0 press, 1 hold, 2 release
	if 0 == phase then
		set(bavionics, 1-get(bavionics))
	end
return 0
end
registerCommandHandler(bat, 0, bat_handler)


apu = findCommand("shortcuts/apu_master")
function apu_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(bapuW, 1-get(bapuW))
	end
	return 0
end
registerCommandHandler(apu, 0, apu_handler)

apus = findCommand("shortcuts/apu_start")
function apus_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(bapuS, 1-get(lock3))
	end
return 0
end
registerCommandHandler(apus, 0, apus_handler)

apug = findCommand("shortcuts/apu_generator")
function apug_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(be9, 1-get(be9))
	end
return 0
end
registerCommandHandler(apug, 0, apug_handler)

ext = findCommand("shortcuts/external_power")
function ext_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(be11, 1-get(be11))
	end
return 0
end
registerCommandHandler(ext, 0, ext_handler)

airs = findCommand("shortcuts/ground_air")
function airs_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(bbleed, 1-get(bbleed))
	end
return 0
end
registerCommandHandler(airs, 0, airs_handler)

airb = findCommand("shortcuts/air_both")
function airb_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(bairL, 1-get(bairL))
		set(bairR, 1-get(bairR))
	end
return 0
end
registerCommandHandler(airb, 0, airb_handler)

aira = findCommand("shortcuts/air_apu")
function aira_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(bairG, 1-get(bairG))
	end
return 0
end
registerCommandHandler(aira, 0, aira_handler)

hyd = findCommand("shortcuts/hydraulic_system_auto_tgl")
function hyd_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sys1)==1 then set(sys1, 0) else set(sys1, 1) end
		if get(sys2)==1 then set(sys2, 0) else set(sys2, 1) end
		if get(sys3)==1 then set(sys3, 0) else set(sys3, 1) end
		if get(sys4)==1 then set(sys4, 0) else set(sys4, 1) end
	end
return 0
end
registerCommandHandler(hyd, 0, hyd_handler)

pumps = findCommand("shortcuts/fuel_pumps")
function pumps_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	local pumps={sys1, sys2. sys3, sys4}
	if 0 == phase then
		for i=1,12 do set(but_fuel[i], 1-get(but_fuel[i])) end
	end
return 0
end
registerCommandHandler(pumps, 0, pumps_handler)

start = findCommand("shortcuts/igniter")
function start_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(starter, 1-get(starter))
	end
return 0
end
registerCommandHandler(start, 0, start_handler)	start = findCommand("shortcuts/starter")

Lstart = findCommand("shortcuts/starter_L")
function Lstart_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(bstartL, 1-get(bstartL))
	end
return 0
end
registerCommandHandler(Lstart, 0, Lstart_handler)

Rstart = findCommand("shortcuts/starter_R")
function Rstart_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(bstartR, 1-get(bstartR))
	end
return 0
end
registerCommandHandler(Rstart, 0, Rstart_handler)

st = findCommand("shortcuts/steering_tgl")
function st_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(steer, 1-get(steer))
	end
return 0
end
registerCommandHandler(st, 0, st_handler)

brake = findCommand("shortcuts/brake_tgl")
function brake_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(bauto1)==1 then set(bauto1, 0) set(bauto2, 1) set(bauto3, 0)
		elseif get(bauto2)==1 then set(bauto1, 0) set(bauto2, 0) set(bauto3, 1)
		elseif get(bauto3)==1 then set(bauto1, 0) set(bauto2, 0) set(bauto3, 0)
		else set(bauto1, 1) set(bauto2, 0) set(bauto3, 0) end
	end
return 0
end
registerCommandHandler(brake, 0, brake_handler)

deice = findCommand("shortcuts/deice")
function deice_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		for i=1,7 do set(but_deice[i], 1-get(but_deice[i])) end
	end
return 0
end
registerCommandHandler(deice, 0, deice_handler)

pressA = findCommand("shortcuts/press_auto")
function pressA_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(bauto_vvi,1-get(bauto_vvi))
		set(bauto_alt,1-get(bauto_alt))
	end
return 0
end
registerCommandHandler(pressA, 0, pressA_handler)

--xx--
--xx--

genall = findCommand("shortcuts/generators_all")
function genall_handler(phase)
	if 0 == phase then
		set(be7, 1-get(be7))
		set(be8, 1-get(be8))
	end
return 0
end
registerCommandHandler(genall, 0, genall_handler)

--xx--

battall = findCommand("shortcuts/batteries_all")
function battall_handler(phase)
	if 0 == phase then
		set(be3, 1-get(be3))
    		set(be4, 1-get(be4))
    		set(be5, 1-get(be5))
    		set(be6, 1-get(be6))
	end
return 0
end
registerCommandHandler(battall, 0, battall_handler)

--xx--

pitsens = findCommand("shortcuts/pitot_sensors")
function pitsens_handler(phase)
	if 0 == phase then
		set(bpitot, 1-get(bpitot))
    		set(baoa, 1-get(baoa))
	end
return 0
end
registerCommandHandler(pitsens, 0, pitsens_handler)

--xx--

suht = findCommand("shortcuts/surf_heat")
function suht_handler(phase)
	if 0 == phase then
		set(bwing, 1-get(bwing))
	end
return 0
end
registerCommandHandler(suht, 0, suht_handler)

--xx--

wiht = findCommand("shortcuts/window_heat")
function wiht_handler(phase)
	if 0 == phase then
		set(bwin, 1-get(bwin))
	end
return 0
end
registerCommandHandler(wiht, 0, wiht_handler)

--xx--

conign = findCommand("shortcuts/con_ign")
function conign_handler(phase)
	if 0 == phase then
		set(bign0, 1-get(bign0))
		set(bign1, 1-get(bign1))
	end
return 0
end
registerCommandHandler(conign, 0, conign_handler)

--xx--

inht = findCommand("shortcuts/inlet_heat")
function inht_handler(phase)
	if 0 == phase then
		set(binlet, 1-get(binlet))
	end
return 0
end
registerCommandHandler(inht, 0, inht_handler)

--xx--

caght = findCommand("shortcuts/cargo_heat")
function caght_handler(phase)
	if 0 == phase then
		set(bheater, 1-get(bheater))
	end
return 0
end
registerCommandHandler(caght, 0, caght_handler)

--xx--

caltup = findCommand("shortcuts/cabin_press_up")
function caltup_handler(phase)
	if 0 == phase then
		set(stcpr, get(stcpr)+100)
	end
return 0
end
registerCommandHandler(caltup, 0, caltup_handler)

--xx--

caltdo = findCommand("shortcuts/cabin_press_down")
function caltdo_handler(phase)
	if 0 == phase then
		set(stcpr, get(stcpr)-100)
	end
return 0
end
registerCommandHandler(caltdo, 0, caltdo_handler)

--xx--

vviup = findCommand("shortcuts/vvi_up")
function vviup_handler(phase)
	if 0 == phase then
		set(stvvi, get(stvvi)-100)
	end
return 0
end
registerCommandHandler(vviup, 0, vviup_handler)

--xx--

vvido = findCommand("shortcuts/vvi_down")
function vvido_handler(phase)
	if 0 == phase then
		set(stvvi, get(stvvi)+100)
	end
return 0
end
registerCommandHandler(vvido, 0, vvido_handler)

--xx--

strmi1 = findCommand("shortcuts/rmi_1")
function strmi1_handler(phase)
	if get(rmi1)==0 then set(rmi1, 1)
	elseif get(rmi1)==1 then set(rmi1, 2)
	else set(rmi1,0)
	end
return 0
end
registerCommandHandler(strmi1, 0, strmi1_handler)

--xx--

strmi2 = findCommand("shortcuts/rmi_2")
function strmi2_handler(phase)
	if get(rmi2)==0 then set(rmi2, 1)
	elseif get(rmi2)==1 then set(rmi2, 2)
	else set(rmi2,0)
	end
return 0
end
registerCommandHandler(strmi2, 0, strmi2_handler)

--xx--

arspoil = findCommand("shortcuts/spoiler_arm")
defineProperty("spoil", globalPropertyf("sim/cockpit2/controls/speedbrake_ratio"))
function arspoil_handler(phase)
	if 0 == phase then
		if get(spoil)<0 then set(spoil, 0) else set(spoil, -0.5) end
	end
return 0
end
registerCommandHandler(arspoil, 0, arspoil_handler)

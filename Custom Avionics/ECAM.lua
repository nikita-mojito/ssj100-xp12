defineProperty("time_p", globalPropertyf("sim/time/total_flight_time_sec"))
defineProperty("power", globalPropertyf("power"))
defineProperty("avionics", globalPropertyf("sim/cockpit/electrical/avionics_on"))

defineProperty("mode", globalPropertyf("ecam/mode"))
defineProperty("submode", globalPropertyf("ecam/submode"))
defineProperty("sfd", globalPropertyf("ecam/sfd"))
defineProperty("Smode", globalPropertyf("ecam/SFDmode"))
defineProperty("Ssubmode", globalPropertyf("ecam/SFDsubmode"))

defineProperty("alr", globalPropertyf("ecam/alr_trim"))
defineProperty("elv", globalPropertyf("ecam/elv_trim"))
defineProperty("brk", globalPropertyf("ecam/brk_trim"))
defineProperty("nw", globalPropertyf("ecam/nw_trim"))
defineProperty("pt", globalPropertyf("ecam/pitch_trim"))
defineProperty("rl", globalPropertyf("ecam/roll_trim"))


defineProperty("A_trim", globalPropertyf("sim/flightmodel2/controls/aileron_trim"))
defineProperty("E_trim", globalPropertyf("sim/flightmodel2/controls/elevator_trim"))
defineProperty("stab_position", globalPropertyf("sim/flightmodel2/controls/stabilizer_deflection_degrees"))
defineProperty("stab_fractional", createGlobalPropertyi("SWS/stab_fractional", 0))
-- The ECAM shows actual spoiler deflection, not the SPEED BRAKE lever.
-- These are the 19 physical speedbrake surfaces commanded by FBW.brakes().
local speedbrakePanels = {}
for _, wingIndex in ipairs({0, 1, 8, 9, 10, 11, 12, 13, 14, 15, 19, 21, 22, 23, 24, 25, 29, 30, 31}) do
	speedbrakePanels[#speedbrakePanels+1] = globalPropertyf(
		"sim/flightmodel2/wing/speedbrake1_deg[" .. wingIndex .. "]")
end
defineProperty("NW_trim", globalPropertyf("xap/steering_angle"))
defineProperty("pitch", globalPropertyf("sim/cockpit2/gauges/indicators/pitch_AHARS_deg_pilot"))
defineProperty("roll", globalPropertyf("sim/cockpit2/gauges/indicators/roll_AHARS_deg_pilot"))

defineProperty("ff0", globalPropertyf("ecam/ff0"))
defineProperty("ff1", globalPropertyf("ecam/ff1"))
defineProperty("FF0", globalPropertyf("sim/flightmodel/engine/ENGN_FF_[0]"))
defineProperty("FF1", globalPropertyf("sim/flightmodel/engine/ENGN_FF_[1]"))


defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))



function update()


	--set(mode, 8)
	--set(submode, 1)

	set(alr, 0.5+get(A_trim))
	set(elv, 0.5+get(E_trim))
	set(stab_fractional, math.abs(get(stab_position)) < 1 and 1 or 0)
	local totalSpeedbrakeAngle = 0
	for i=1,#speedbrakePanels do
		-- Ignore negative angles and clamp to FBW's 35-degree full deployment.
		totalSpeedbrakeAngle = totalSpeedbrakeAngle + math.max(0, math.min(35, get(speedbrakePanels[i])))
	end
	set(brk, totalSpeedbrakeAngle / (35 * #speedbrakePanels))
	set(nw, 0.5-get(NW_trim)*0.03)
	set(pt, math.max(math.min(0.5+get(pitch)*0.01, 0.75),0.27))
	set(rl, math.max(math.min(0.5+get(roll)*0.01,0.75),0.27))

	set(ff0, get(FF0)*3600)
	set(ff1, get(FF1)*3600)

	--set(dsp1, get(mode))
	--set(dsp2, get(submode))
	--set(dsp2, SFD)
end

E0 = findCommand("ecam/MODE0")
function E0_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release

	if 0 == phase then
		if get(sfd)==0 then set(mode, 0) set(submode, 0)
		else set(Smode, 0) set(Ssubmode, 0) end
	end
return 0
end
registerCommandHandler(E0, 0, E0_handler)

E1 = findCommand("ecam/MODE1")
function E1_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then
		set(mode, 0)
		set(submode, 1)
		else
		set(Smode, 0)
		set(Ssubmode, 1)
		end
	end
return 0
end
registerCommandHandler(E1, 0, E1_handler)

E2 = findCommand("ecam/MODE2")
function E2_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 1)
		else set(Smode, 1) end
	end
return 0
end
registerCommandHandler(E2, 0, E2_handler)

E3 = findCommand("ecam/MODE3")
function E3_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 2)
		else set(Smode, 2) end
	end
return 0
end
registerCommandHandler(E3, 0, E3_handler)

E4 = findCommand("ecam/MODE4")
function E4_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 3)
		else set(Smode, 3) end
	end
return 0
end
registerCommandHandler(E4, 0, E4_handler)

E5 = findCommand("ecam/MODE5")
function E5_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 4)  set(submode, 0)
		else set(Smode, 4)  set(Ssubmode, 0) end
	end
return 0
end
registerCommandHandler(E5, 0, E5_handler)

E6 = findCommand("ecam/MODE6")
function E6_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 4)  set(submode, 1)
		else set(Smode, 4)  set(Ssubmode, 1) end
	end
return 0
end
registerCommandHandler(E6, 0, E6_handler)

E7 = findCommand("ecam/MODE7")
function E7_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 5)
		else set(Smode, 5)   end
	end
return 0
end
registerCommandHandler(E7, 0, E7_handler)

E8 = findCommand("ecam/MODE8")
function E8_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 6)
		else set(Smode, 6)   end
	end
return 0
end
registerCommandHandler(E8, 0, E8_handler)

E9 = findCommand("ecam/MODE9")
function E9_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 7)
		else set(Smode, 7)   end
	end
return 0
end
registerCommandHandler(E9, 0, E9_handler)

E10 = findCommand("ecam/MODE10")
function E10_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 8)
		else set(Smode, 8)   end
	end
return 0
end
registerCommandHandler(E10, 0, E10_handler)

E11 = findCommand("ecam/MODE11")
function E11_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, 9)
		else set(Smode, 9)   end
	end
return 0
end
registerCommandHandler(E11, 0, E11_handler)

E12 = findCommand("ecam/MODE12")
function E12_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(sfd)==0 then set(mode, math.mod(get(mode)+1, 10))
		else  set(Smode, math.mod(get(Smode)+1, 10))   end
	end
return 0
end
registerCommandHandler(E12, 0, E12_handler)

E13 = findCommand("ecam/MODE13")
function E13_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		local page=get(mode)
		if get(sfd)==0 then page=page-1 if page<0 then page=8-page end set(mode, page)
		else  set(Smode, math.mod(get(Smode)-1, 10))   end
	end
return 0
end
registerCommandHandler(E13, 0, E13_handler)

E14 = findCommand("ecam/MODE14")
function E14_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(sfd, 0)
	end
return 0
end
registerCommandHandler(E14, 0, E14_handler)

E15 = findCommand("ecam/MODE15")
function E15_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(sfd, 1)
	end
return 0
end
registerCommandHandler(E15, 0, E15_handler)

defineProperty("load", globalPropertyf("elec/fuel/load"))

defineProperty("apu_status", globalPropertyf("sim/cockpit2/electrical/APU_running"))
defineProperty("apu_N1", globalPropertyf("sim/cockpit2/electrical/APU_N1_percent"))
defineProperty("APU_FF", globalPropertyf("apu_FF"))


defineProperty("fuelC", globalPropertyf("sim/flightmodel/weight/m_fuel[0]"))
defineProperty("fuelL", globalPropertyf("sim/flightmodel/weight/m_fuel[1]"))
defineProperty("fuelLt", globalPropertyf("sim/flightmodel/weight/m_fuel[3]"))
defineProperty("fuelR", globalPropertyf("sim/flightmodel/weight/m_fuel[2]"))
defineProperty("fuelRt", globalPropertyf("sim/flightmodel/weight/m_fuel[4]"))

defineProperty("fuelLeft", globalPropertyf("fuel/fuelLeft"))
defineProperty("fuelRight", globalPropertyf("fuel/fuelRight"))


defineProperty("left", globalPropertyf("sim/cockpit2/fuel/fuel_tank_selector_left"))
defineProperty("right", globalPropertyf("sim/cockpit2/fuel/fuel_tank_selector_right"))

defineProperty("pumpC", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[0]"))
defineProperty("pumpR", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[1]"))
defineProperty("pumpL", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[2]"))
defineProperty("pumpLt", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[3]"))
defineProperty("pumpRt", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[4]"))

local pump={pumpC, pumpR, pumpL, pumpLt, pumpRt}

defineProperty("LM", globalPropertyf("fuel/LM"))
defineProperty("RM", globalPropertyf("fuel/RM"))
defineProperty("LL", globalPropertyf("fuel/LL"))
defineProperty("RR", globalPropertyf("fuel/RR"))
defineProperty("Lt", globalPropertyf("fuel/Lt"))
defineProperty("Rt", globalPropertyf("fuel/Rt"))

defineProperty("R1", globalPropertyf("fuel/butR1"))
defineProperty("R2", globalPropertyf("fuel/butR2"))
defineProperty("L1", globalPropertyf("fuel/butL1"))
defineProperty("L2", globalPropertyf("fuel/butL2"))

defineProperty("pLt", globalPropertyf("fuel/pumpLt"))
defineProperty("pRt", globalPropertyf("fuel/pumpRt"))

defineProperty("cross", globalPropertyf("fuel/cross"))

defineProperty("jettisonARM", globalPropertyf("fuel/jettisonARM"))
defineProperty("jettisonACT", globalPropertyf("fuel/jettisonACT"))
defineProperty("bjettisonACT", globalPropertyf("but/fuel/jettisonACT"))
defineProperty("jettison", globalPropertyf("sim/cockpit2/switches/dump_fuel"))
defineProperty("cap1", globalPropertyf("fuel/cap1"))
defineProperty("cap2", globalPropertyf("fuel/cap2"))


defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))
defineProperty("fueltotals", globalPropertyf("sim/flightmodel/weight/m_fuel_total"))
defineProperty("warntotal", globalPropertyf("fuel/warntotal"))

defineProperty("frame_time", globalPropertyf("frame_time"))
local timer=100
function update()


	if get(fueltotals) < 801 then
	set(warntotal, 1)
	else
	set(warntotal, 0)
	end


	local FT=get(frame_time)


	if get(R1)==1 then set(right, 3) else set(right, 0) end
	if get(R2)==1 then set(right, 4) end

	if get(L1)==1 then set(left, 1) else set(left, 0) end
	if get(L2)==1 then set(left, 4) end

	if get(cross)==1 and get(left)~=0 then set(left, 4)
	elseif get(cross)==1 and get(left)==0 then set(left, 3) end
	if get(cross)==1 and get(right)~=0 then set(right, 4)
	elseif get(cross)==1 and get(right)==0 then set(right, 1) end

	if get(pLt)==0 then set(pumpLt, 0) end
	if get(pRt)==0 then set(pumpRt, 0) end


	local L=get(left)
	local R=get(right)


	if L==2 or L==4 then set(LM, 1) else set(LM, 0) end
	if R==2 or R==4 then set(RM, 1) else set(RM, 0) end

	if L==1 or L==4 then set(LL, 1) else set(LL, 0) end
	if R==3 or R==4 then set(RR, 1) else set(RR, 0) end

	if get(pumpLt)==0 or L==0 then set(Lt, 0) else set(Lt, 1) end
	if get(pumpRt)==0 or R==0 then set(Rt, 0) else set(Rt, 1) end


	if get(jettisonARM)==0 then set(jettisonACT, 0) set(bjettisonACT, 0)
	elseif get(jettisonARM)==1 and get(jettisonACT)==1 and timer==100 then timer=10
	elseif get(jettisonARM)==1 and get(jettisonACT)==1 and timer>0 then timer=timer-FT
	elseif timer<=0 then set(jettison, 1) end

	if get(cap1)==0 then set(jettisonARM, 0) end
	if get(cap2)==0 then set(jettisonACT, 0) end

	if get(jettisonACT)==0 then set(jettison, 0) timer=100 end


	set(fuelLeft, get(fuelL)+get(fuelLt))
	set(fuelRight, get(fuelR)+get(fuelRt))

	TL=0
	for i=1,5 do TL=TL+get(pump[i])*20 end
	set(load, TL)

	--set(dsp1, get(load))
	--set(dsp2, get(jettison))
	--set(dsp2, L)


end

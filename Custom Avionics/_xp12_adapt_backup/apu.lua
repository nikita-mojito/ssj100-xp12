defineProperty("apu_status", globalPropertyf("sim/cockpit2/electrical/APU_running"))
defineProperty("apu_N1", globalPropertyf("sim/cockpit2/electrical/APU_N1_percent"))
defineProperty("APU_FF", globalPropertyf("apu_FF"))
defineProperty("load", globalPropertyf("elec/apu/load"))

defineProperty("fuel1", globalPropertyf("sim/flightmodel/weight/m_fuel[0]"))

defineProperty("noneF", globalPropertyf("sim/flightmodel/engine/ENGN_FF_[2]"))
defineProperty("noneM", globalPropertyf("sim/flightmodel/engine/ENGN_mixt[2]"))
defineProperty("ign", globalPropertyf("sim/cockpit2/engine/actuators/igniter_on[2]"))
defineProperty("noneN", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[2]"))

defineProperty("frame_time", globalPropertyf("frame_time"))

defineProperty("override", globalPropertyf("sim/operation/override/override_throttles"))
defineProperty("use0", globalPropertyf("sim/flightmodel/engine/ENGN_thro_use[0]"))
defineProperty("use1", globalPropertyf("sim/flightmodel/engine/ENGN_thro_use[1]"))
defineProperty("use3", globalPropertyf("sim/flightmodel/engine/ENGN_thro_use[2]"))
defineProperty("throttle0", globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[0]"))
defineProperty("throttle1", globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[1]"))
defineProperty("hasAPU", globalPropertyf("sim/aircraft/overflow/acf_has_APU_switch"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

local FF=0
set(hasAPU, 1)

local e=findCommand("sim/starters/engage_start_run_3")



function update()
	local quantity1=get(fuel1)
	local frame=get(frame_time)

	FF=get(apu_N1)/100*0.4

	if get(apu_status)==1 then
		set(override, 1)
		set(fuel1, quantity1-FF*frame)
		if get(apu_N1)<90 then set(ign, 2) commandBegin(e) else set(ign, 1) commandEnd(e) end
		set(noneM, 0.5)
		set(noneN, math.min(10, get(noneN)))
		set(use0, get(throttle0))
		set(use1, get(throttle1))
		set(use3, 0.1)
	else
		set(override, 0)
		set(noneM, 0)
		set(ign, 0)
		commandEnd(e)
	end
	set(APU_FF, FF)

	set(noneF, 0)

	if get(ign)==2 then	set(load, 740) else set(load, 0) end



	--set(dsp1, get(apu_N1))
	--set(dsp2, get(noneM))
	--set(dsp3, get(noneN))
	--set(dsp4, get(noneF))
end

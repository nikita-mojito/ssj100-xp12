-- SSJ v23 APU: native main-engine throttle authority.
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
defineProperty("hasAPU", globalPropertyf("but/apu/hasAPU"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

local FF=0
set(hasAPU, 1)

local e=findCommand("sim/starters/engage_starter_3")

-- Synchronize once on load, then send Begin/End only at a state transition.
-- commandBegin holds the command; repeating it each frame floods DRT history.
local starterHeld = nil
local function setStarter(wanted)
    if starterHeld == wanted then return end
    if wanted then commandBegin(e) else commandEnd(e) end
    starterHeld = wanted
end

local function setIfDifferent(property, value)
    if get(property) ~= value then set(property, value) end
end



function update()
	local quantity1=get(fuel1)
	local frame=get(frame_time)

	FF=get(apu_N1)/100*0.4

	local running = get(apu_status)==1
	local cranking = running and get(apu_N1)<90
	if running then
		set(fuel1, quantity1-FF*frame)
		-- igniter_on is boolean: writing 2 can be clamped back to 1 by
		-- X-Plane and retrigger command/dataref callbacks every frame.
		setIfDifferent(ign, 1)
		setStarter(cranking)
		setIfDifferent(noneM, 0.5)
		setIfDifferent(noneN, math.min(10, get(noneN)))
	else
		setIfDifferent(noneM, 0)
		setIfDifferent(ign, 0)
		setStarter(false)
	end
	setIfDifferent(APU_FF, FF)

	setIfDifferent(noneF, 0)

	setIfDifferent(load, cranking and 740 or 0)



	--set(dsp1, get(apu_N1))
	--set(dsp2, get(noneM))
	--set(dsp3, get(noneN))
	--set(dsp4, get(noneF))
end

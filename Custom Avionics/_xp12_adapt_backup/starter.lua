defineProperty("apu_N1", globalPropertyf("sim/cockpit2/electrical/APU_N1_percent"))



--defineProperty("noneM", globalPropertyf("sim/flightmodel/engine/ENGN_mixt[2]"))
defineProperty("ignL", globalPropertyf("sim/cockpit2/engine/actuators/igniter_on[0]"))
defineProperty("ignR", globalPropertyf("sim/cockpit2/engine/actuators/igniter_on[1]"))
defineProperty("bleedair", globalPropertyf("sim/cockpit/pressure/bleed_air_mode")) -- bleed air mode

defineProperty("frame_time", globalPropertyf("frame_time")) 

defineProperty("override", globalPropertyf("sim/operation/override/override_throttles")) 
defineProperty("use0", globalPropertyf("sim/flightmodel/engine/ENGN_thro_use[0]")) 
defineProperty("use1", globalPropertyf("sim/flightmodel/engine/ENGN_thro_use[1]")) 
defineProperty("use3", globalPropertyf("sim/flightmodel/engine/ENGN_thro_use[2]")) 
defineProperty("throttle0", globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[0]")) 
defineProperty("throttle1", globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[1]")) 

defineProperty("idleL", globalPropertyf("eng/idleL")) 
defineProperty("idleR", globalPropertyf("eng/idleR")) 
defineProperty("starter", globalPropertyf("eng/starter")) 
defineProperty("startL", globalPropertyf("startL")) 
defineProperty("startR", globalPropertyf("startR")) 

defineProperty("bstartL", globalPropertyf("but/startL")) 
defineProperty("bstartR", globalPropertyf("but/startR")) 

defineProperty("NL", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("NR", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]"))

defineProperty("gpu", globalPropertyf("elec/gpu1"))

defineProperty("FFL", globalPropertyf("sim/flightmodel/engine/ENGN_FF_[0]"))
defineProperty("FFR", globalPropertyf("sim/flightmodel/engine/ENGN_FF_[1]"))

defineProperty("fail0", globalPropertyf("sim/operation/failures/rel_fuelfl0")) 
defineProperty("fail1", globalPropertyf("sim/operation/failures/rel_fuelfl1")) 


defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))


local eL=findCommand("sim/starters/engage_start_run_1")
local eR=findCommand("sim/starters/engage_start_run_2")

function update()
	local FT=get(frame_time)
	local B=get(bleedair)
	local S=get(starter)
	local A=get(apu_N1)
	
	
	if A>90 and B==4 and S==1 and get(startL)==1 then
		if get(NL)<20 then	set(ignL, 2) commandBegin(eL) --set(FFL, 3*get(FFL))
		else set(ignL, 1) commandEnd(eL) set(startL, 0) set(bstartL, 0)
		end
	end
	
	if ((A>90 and B==4) or (get(NL)>30 and (B==2 or B==1))) and get(startR)==1 and S==1 then
		if get(NR)<20 then	set(ignR, 2) commandBegin(eR) --set(FFR, 3*get(FFR))
		else set(ignR, 1) commandEnd(eR) set(startR, 0) set(bstartR, 0)
		end
	end

	if get(gpu)==1 and A<1 and get(startL)==1 then
		if get(NL)<20 then	set(ignL, 2) commandBegin(eL)
		else set(ignL, 1) commandEnd(eL) set(startL, 0) set(bstartL, 0)
		end
	end
	
	if get(NL)>20 then set(startL, 0) end
	if get(NR)>20 then set(startR, 0) end
	
	if get(bstartL)==1 and get(startL)==0 then set(idleL, 1) end
	if get(bstartR)==1 and get(startR)==0 then set(idleR, 1) end
	
	if get(idleL)==1 and get(idleR)==0 then
		set(override, 1)
		set(use0, math.min(get(throttle0),0.01))
		set(use1, get(throttle1))
		set(use3, 0.01)
		if get(bstartL)==0 then set(idleL, 0) end
	end
	
	if get(idleR)==1 and get(idleL)==0 then
		set(override, 1)
		set(use1, math.min(get(throttle1),0.01))
		set(use0, get(throttle0))
		set(use3, 0.01)
		if get(bstartR)==0 then set(idleR, 0) end
	end
	
	if get(idleR)==1 and get(idleL)==1 then
		set(override, 1)
		set(use1, math.min(get(throttle1),0.01))
		set(use0, math.min(get(throttle0),0.01))
		set(use3, 0.01)
		if get(bstartR)==0 then set(idleR, 0) end
		if get(bstartL)==0 then set(idleL, 0) end
	end
	
	if get(idleL)==0 and get(idleR)==0 then set(override, 0) end
	
	if S==1 and get(NL)>80 then set(fail0, 6) end
	if S==1 and get(NR)>80 then set(fail1, 6) end
	
	--set(dsp1, get(override)+10)
	--set(dsp2, get(NR))
--	set(dsp3, S)
	--set(dsp4, get(bstartR))
end










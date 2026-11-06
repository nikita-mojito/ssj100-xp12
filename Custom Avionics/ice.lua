defineProperty("amount", globalPropertyf("ice/ice")) 
defineProperty("glass", globalPropertyf("ice/glass")) 
defineProperty("temp", globalPropertyf("sim/weather/temperature_ambient_c")) 
defineProperty("rain", globalPropertyf("sim/weather/aircraft/precipitation_on_aircraft_ratio")) 
defineProperty("detected", globalPropertyf("sim/cockpit/warnings/annunciators/ice")) 
defineProperty("heat", globalPropertyf("sim/cockpit2/ice/ice_surfce_heat_on")) 

defineProperty("iceR1", globalPropertyf("ice/small0")) 
defineProperty("iceR2", globalPropertyf("ice/small1")) 
defineProperty("iceR3", globalPropertyf("ice/small2")) 
defineProperty("iceR4", globalPropertyf("ice/small3")) 
defineProperty("iceL1", globalPropertyf("ice/small4")) 
defineProperty("iceL2", globalPropertyf("ice/small5")) 
defineProperty("iceL3", globalPropertyf("ice/small6")) 
defineProperty("iceL4", globalPropertyf("ice/small7")) 

defineProperty("frame_time", globalPropertyf("frame_time")) 

defineProperty("fail2", globalPropertyf("sim/flightmodel/controls/flaprqst"))
defineProperty("fail4", globalPropertyf("sim/flightmodel2/controls/speedbrake_ratio")) 

defineProperty("ENGN1", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("ENGN2", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]"))
defineProperty("bleed", globalPropertyf("sim/cockpit/pressure/bleed_air_mode")) -- bleed air mode

defineProperty("ign0", globalPropertyf("ice/ignite0"))
defineProperty("ign1", globalPropertyf("ice/ignite1"))
defineProperty("win", globalPropertyf("ice/window"))
defineProperty("aoa", globalPropertyf("ice/aoa"))
defineProperty("pitot", globalPropertyf("ice/pitot"))
defineProperty("wing", globalPropertyf("ice/wing"))
defineProperty("inlet", globalPropertyf("ice/inlet"))

defineProperty("inletH", globalPropertyf("sim/cockpit2/ice/ice_inlet_heat_on"))
defineProperty("winH", globalPropertyf("sim/cockpit2/ice/ice_window_heat_on"))
defineProperty("pitotH", globalPropertyf("sim/cockpit2/ice/ice_pitot_heat_on_pilot"))
defineProperty("aoaH", globalPropertyf("sim/cockpit2/ice/ice_AOA_heat_on"))
defineProperty("ign0H", globalPropertyf("sim/cockpit2/ice/ice_auto_ignite_on[0]"))
defineProperty("ign1H", globalPropertyf("sim/cockpit2/ice/ice_auto_ignite_on[1]"))


defineProperty("windowICE", globalPropertyf("sim/flightmodel/failures/window_ice"))
defineProperty("FRM", globalPropertyf("sim/flightmodel/failures/frm_ice"))
defineProperty("deice", globalPropertyf("prep/ice"))







defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

local ic=0.005

local rand=0
local SP=0.00005
--local SP=0.001

local ice={iceR1, iceR2, iceR3, iceR4, iceL1, iceL2, iceL3, iceL4}
local A_old=0
function update()

	
	
	set(ign0H, get(ign0))
	set(ign1H, get(ign1))
	set(aoaH, get(aoa))
	set(pitotH, get(pitot))
	set(winH, get(win))
	set(inletH, get(inlet))
	set(heat, get(wing))
	
	
	
	local T=get(temp)
	local FT=get(frame_time)
	
	local BA=get(bleed)
	local E1=get(ENGN1)
	local E2=get(ENGN2)
	

	------------- Change in ice
	
	if (T<0 and get(rain)>0 and get(FRM)>0 and get(deice)==0) or (get(detected)==1 and get(deice)==0) then
		set(amount, math.min(get(amount)-FT*ic*T,1))
		--set(glass, math.min(get(glass)-FT*ic*T,1))
	elseif T>0 then
		set(amount, math.max(math.min(get(amount)-FT*ic*T,1),0))
		--set(glass, math.max(math.min(get(glass)-FT*ic*T,1),0))
	end
	
	if (BA==1 or BA==2 or BA==5) and E1>0.01 and get(heat)==1 then set(amount, math.max(get(amount)-FT*ic*50,0)) end
	if (BA==3 or BA==2 or BA==5) and E2>0.01 and get(heat)==1 then set(amount, math.max(get(amount)-FT*ic*50,0)) end
	--if get(winH)==1 then set(glass, math.max(get(glass)-FT*ic*140,0)) end
	
	set(glass, math.min(1, 5*get(windowICE)))
	
	
	set(amount, (get(amount)+get(FRM))/2)
	local A=get(amount)
	if get(deice)==1 then set(FRM, A) end
	
	------ Effect
	
	if A-A_old>0 and get(FRM)>0 then
		if A<0.01 then
			for i=1,8 do set(ice[i], 0) end
		elseif A<0.1 then
			for i=1,8 do 
				rand=math.random()
				if rand<SP then set(ice[i], 1)  end
			end
		elseif A<0.5 then
			for i=1,8 do 
				rand=math.random()
				if rand<2*SP then set(ice[i], 1)  end			
			end
		elseif A<0.8 then
			for i=1,8 do 
				rand=math.random()
				if rand<4*SP then set(ice[i], 1)  end			
			end
		elseif A<=1 then
			for i=1,8 do 
				rand=math.random()
				if rand<2*SP then set(ice[i], 2)  end		
			end
		end
	else
		if A==0 then
			for i=1,8 do set(ice[i], 0) end
		elseif A<0.1 then
			for i=1,8 do 
				rand=math.random()
				if rand<SP then set(ice[i], 0)  end
			end
		elseif A<0.5 then
			for i=1,8 do 
				rand=math.random()
				if rand<2*SP then set(ice[i], 0)  end			
			end
		elseif A<0.8 then
			for i=1,8 do 
				rand=math.random()
				if rand<4*SP then set(ice[i], 0)  end			
			end
		elseif A<1 then
			for i=1,8 do 
				rand=math.random()
				if rand<2*SP then set(ice[i], 1)  end			
			end
		end
	end
	-------- Failures
	
	if get(ice[1])>0 then set(fail2,0) end 
	if get(ice[2])>0 then set(fail2,0) end 
	if get(ice[3])>1 then set(fail2,0) end 
	if get(ice[4])>0 then set(fail4,0) end 
	if get(ice[5])>0 then set(fail4,0) end 
	if get(ice[6])>1 then set(fail2,0) end 
	if get(ice[7])>0 then set(fail2,0) end 
	if get(ice[8])>1 then set(fail2,0) end 
	if get(ice[4])==2 then set(fail2,0) end 
	if get(ice[5])==2 then set(fail2,0) end 

	

	--set(dsp2, get(amount))
	--set(dsp3, get(deice))
	
	
	
	A_old=A
	
	
	

end
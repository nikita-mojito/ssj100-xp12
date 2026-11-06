defineProperty("frame_time", globalPropertyf("frame_time"))
--USER ID=CHRISTIAN STORZER
defineProperty("pause", globalPropertyf("sim/time/paused"))
defineProperty("power", globalPropertyf("power"))
defineProperty("load", globalPropertyf("elec/hyd/load")) 
defineProperty("flight_time", globalPropertyf("flight_time")) -- flight time

defineProperty("flow1", globalPropertyf("hyd/flow1"))
defineProperty("flow2", globalPropertyf("hyd/flow2"))

defineProperty("quan1", globalPropertyf("hyd/quan1"))
defineProperty("quan2", globalPropertyf("hyd/quan2"))
defineProperty("HQ1", globalPropertyf("sim/cockpit/misc/hydraulic_quantity"))
defineProperty("HQ2", globalPropertyf("sim/cockpit/misc/hydraulic_quantity2"))

defineProperty("press1", globalPropertyf("hyd/press1"))
defineProperty("press2", globalPropertyf("hyd/press2"))
defineProperty("press3", globalPropertyf("hyd/press3"))
defineProperty("press4", globalPropertyf("hyd/press4"))
local pressDSP={press1, press2, press3, press4}

defineProperty("ENGN", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("ENGN1", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]"))
defineProperty("aux", globalPropertyf("hyd/aux"))

defineProperty("sys1", globalPropertyf("hyd/sys1"))
defineProperty("sys2", globalPropertyf("hyd/sys2"))
defineProperty("sys3", globalPropertyf("hyd/sys3"))
defineProperty("sys4", globalPropertyf("hyd/sys4"))

defineProperty("HP1", globalPropertyf("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_1"))
defineProperty("HP2", globalPropertyf("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_2"))
defineProperty("ON", globalPropertyf("sim/cockpit2/switches/electric_hydraulic_pump_on"))

------ Gear
defineProperty("gear1", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[0]"))
defineProperty("gear2", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[2]"))
defineProperty("gear3", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[6]"))
local gear={gear1, gear2, gear3}

defineProperty("flap1", globalPropertyf("sim/flightmodel2/controls/flap1_deploy_ratio"))
defineProperty("speedbrake1", globalPropertyf("sim/flightmodel2/controls/speedbrake_ratio"))
defineProperty("steering_angle", globalPropertyf("xap/steering_angle")) 
defineProperty("RightB", globalPropertyf("sim/cockpit2/controls/right_brake_ratio"))
defineProperty("LeftB", globalPropertyf("sim/cockpit2/controls/left_brake_ratio"))
defineProperty("ParkB", globalPropertyf("sim/cockpit2/controls/parking_brake_ratio"))

local var={flap1, speedbrake1, steering_angle, RightB, LeftB, ParkB}

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

defineProperty("fail", globalPropertyf("sim/operation/failures/rel_hydpmp"))

defineProperty("fai1", globalPropertys("hyd/war5"))
defineProperty("fai2", globalPropertys("hyd/war6"))

local s={0, 0, 0, 0}

local old={0,0,0,0,0,0,0,0,0,0}
local new={0,0,0,0,0,0,0,0,0,0}
local press={0,0,0,0}

function update ()
	local f={round(get(sys1)), round(get(sys2)), round(get(sys3)), round(get(sys4))}
	
	local FT=get(frame_time)
	local change=0
	
	
	if get(flight_time)<0.1 then for i=1,4 do press[i]=get(HP1) end end 
		
	if get(ENGN)<5 and get(ENGN1)<5 then 
		for i=1,4 do 
			if f[i]==1 then s[i]=0 
			elseif f[i]==2 then s[i]=1
			else s[i]=0	end 
		end
	else
		
		
		if f[1]>0 and f[2]<=1 then s[1]=1 s[2]=0
		elseif f[1]>0 and f[2]==2 then s[1]=1 s[2]=1
		elseif f[1]==0 and f[2]>0 then s[1]=0 s[2]=1
		else s[1]=0 s[2]=0
		end
	
		if f[4]>0 and f[3]<=1 then s[4]=1 s[3]=0
		elseif f[4]>0 and f[3]==2 then s[4]=1 s[3]=1
		elseif f[4]==0 and f[3]>0 then s[4]=0 s[3]=1
		else s[4]=0 s[3]=0
		end
		
		if f[1]==1 and f[2]>0 and press[1]>4000 then s[1]=0 s[2]=1 end
		if f[4]==1 and f[3]>0 and press[3]>4000 then s[4]=0 s[3]=1 end
	end
	
	if s[1]+s[2]+s[3]+s[4]==0 then set(ON, 0) 
	else
		set(ON, 1) 
		
		--- gear
		for i=1,3 do if get(gear[i])>0.1 and get(gear[i])<0.95 then change=change+10*FT end end
		
		--- flaps, steering, speebrake...
		for i=1,6 do new[i]=get(var[i]) end
					
		for i=1,6 do
			if math.abs(old[i]-new[i])>0 and i==3 then change=change+10*FT*math.abs(old[i]-new[i]) 
			elseif math.abs(old[i]-new[i])>0 then change=change+1000*FT*math.abs(old[i]-new[i]) end
			old[i]=new[i]
		end
		
	end
		
	if math.max(press[1], press[2], press[3], press[4])>8000 then set(fail, 6) set(fai1, "main") set(fai2, "failure") else set(fail, 0) set(fai1, "") set(fai2, "") end
		
	
	if change<0.01 then
		press[1]=(get(HP1)+4999*press[1])/5000 
		press[2]=(get(HP1)+4999*press[2])/5000
		
		press[3]=(get(HP2)+4999*press[3])/5000 
		press[4]=(get(HP2)+4999*press[4])/5000 
		
		if s[1]==1 then set(pressDSP[1], press[1]) else set(pressDSP[1], 0) end
		if s[4]==1 then set(pressDSP[3], press[3])  else set(pressDSP[3], 0) end
		if s[1]==0 and s[2]==1 then set(pressDSP[2], press[2]) else set(pressDSP[2], 0) end
		if s[4]==0 and s[3]==1 then set(pressDSP[4], press[4]) else set(pressDSP[4], 0) end				
	else
		if s[1]==1 then press[1]=press[1]+change  set(pressDSP[1], press[1])  else set(pressDSP[1], 0) end
		if s[4]==1 then press[3]=press[3]+change  set(pressDSP[3], press[3]) else set(pressDSP[3], 0) end
		if s[1]==0 and s[2]==1 then press[2]=press[2]+change  set(pressDSP[2], press[2]) else set(pressDSP[2], 0) end
		if s[4]==0 and s[3]==1 then press[4]=press[4]+change  set(pressDSP[4], press[4]) else set(pressDSP[4], 0) end
	end

	-- press[] is only ever INCREMENTED while something moves: `change` is added
	-- every frame in the branch above and never subtracted, and the lag back toward
	-- the indicated pressure only runs in the other branch. So it RUNS AWAY - one
	-- approach moves the flaps to 40, the gear, the spoilers and both brake pedals,
	-- and all of those sit in var[] with a x1000 gain, which adds thousands of psi.
	-- Two things then happen on their own: past 4000 the pump swap above fires, and
	-- past 8000 the test further up writes rel_hydpmp=6, i.e. it FAILS X-Plane's
	-- hydraulic pumps for real. Cap it below the failure threshold - the "pressure
	-- rises while something moves" cue is kept, the self-inflicted failure is not.
	for i=1,4 do press[i]=math.max(0, math.min(press[i], 5000)) end

	set(flow1, get(pressDSP[1])+get(pressDSP[2]))
	set(flow2, get(pressDSP[4])+get(pressDSP[3]))
	
	set(quan1, get(HQ1)*30)
	set(quan2, get(HQ2)*30)
	
	TL=0
	for i=1,4 do TL=TL+s[i]*50 end
	set(load, TL)
		
		
		
		
		
	--set(dsp1, press[1])
	--set(dsp2, press[2])
	--set(dsp3, get(HP1))
	--set(dsp4, s[2])
end

function round(num)
	return math.floor(num + 0.5)
end



	
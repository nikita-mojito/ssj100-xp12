defineProperty("veh0", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh[0]"))
defineProperty("veh1", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh[2]"))
defineProperty("veh2", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh[6]"))
defineProperty("DoorAng0", globalPropertyf("sim/flightmodel2/doors/angle_now_deg[0]"))
defineProperty("DoorAng5", globalPropertyf("sim/flightmodel2/doors/angle_now_deg[5]"))
defineProperty("g", globalPropertyf("sim/flightmodel/forces/g_nrml")) -- g force
defineProperty("TotalWeight", globalPropertyf("sim/flightmodel/weight/m_total")) -- total weight
defineProperty("deployR", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[2]")) 
defineProperty("deployL", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[6]")) 
defineProperty("groundspeed", globalPropertyf("sim/flightmodel/position/groundspeed"))
defineProperty("frame_time", globalPropertyf("frame_time")) -- frame time
defineProperty("precip", globalPropertyf("sim/weather/rain_percent")) 
defineProperty("replay", globalPropertyf("sim/operation/prefs/replay_mode")) 

defineProperty("def0", globalPropertyf("anim/deflection0"))
defineProperty("def1", globalPropertyf("anim/deflection1"))
defineProperty("def2", globalPropertyf("anim/deflection2"))
defineProperty("doorF", globalPropertyf("anim/doorF"))
defineProperty("doorBR", globalPropertyf("anim/doorBR"))
defineProperty("Rflag", globalPropertyf("anim/gearRflag"))
defineProperty("Lflag", globalPropertyf("anim/gearLflag"))

defineProperty("WP1R", globalPropertyf("anim/WingPress1R"))
defineProperty("WP2R", globalPropertyf("anim/WingPress2R"))
defineProperty("WP3R", globalPropertyf("anim/WingPress3R"))
defineProperty("WP1L", globalPropertyf("anim/WingPress1L"))
defineProperty("WP2L", globalPropertyf("anim/WingPress2L"))
defineProperty("WP3L", globalPropertyf("anim/WingPress3L"))
defineProperty("ER", globalPropertyf("anim/EngRPress"))

defineProperty("tireF", globalPropertyf("sim/flightmodel2/gear/tire_rotation_angle_deg[0]")) 
defineProperty("tireR", globalPropertyf("sim/flightmodel2/gear/tire_rotation_angle_deg[2]")) 
defineProperty("tireL", globalPropertyf("sim/flightmodel2/gear/tire_rotation_angle_deg[6]")) 

defineProperty("TR", globalPropertyf("anim/tireR")) 
defineProperty("TL", globalPropertyf("anim/tireL")) 
defineProperty("TF", globalPropertyf("anim/tireF")) 
defineProperty("pushing", globalPropertyf("prep/pushing"))


--defineProperty("smudge1", globalPropertyf("rain/smudge1"))
--defineProperty("smudge2", globalPropertyf("rain/smudge2"))
--defineProperty("smudge3", globalPropertyf("rain/smudge3"))
--defineProperty("smudge4", globalPropertyf("rain/smudge4"))
--defineProperty("smudge5", globalPropertyf("rain/smudge5"))
--defineProperty("smudge6", globalPropertyf("rain/smudge6"))
--defineProperty("smudge7", globalPropertyf("rain/smudge7"))
--defineProperty("smudge8", globalPropertyf("rain/smudge8"))

--local smudge={smudge1, smudge2, smudge3, smudge4, smudge5, smudge6, smudge7, smudge8}

Jroll=globalPropertyf("1-sim/joy_roll")
Jpitch=globalPropertyf("1-sim/joy_pitch")

JpitchXP=globalPropertyf("sim/joystick/yoke_pitch_ratio")
JrollXP=globalPropertyf("sim/joystick/yoke_roll_ratio")



defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))



local rain_speed1=0.2

local drop1_time={0, 0, 0, 0, 0, 0, 0, 0, 0}
local drop1_timer={0, 0, 0, 0, 0, 0, 0, 0, 0}
local dr1={0, 0, 0, 0, 0, 0, 0, 0, 0}

local TW=get(TotalWeight)/1000
local MaxPres=1
local DF1old=get(veh1)
local DF2old=get(veh2)

function update()
	
	local FT=get(frame_time)	
	local prec=get(precip)
	
	rain_speed1=0
	
	-- Joystick
	set(Jroll, -0.8*get(JrollXP))
	set(Jpitch, 0.8*get(JpitchXP))
	
	----- Smudge
		
	
	local speed=get(groundspeed)
		
	--local rand={math.random(), math.random(), math.random(), math.random(), math.random(), math.random(), math.random(), math.random()}
	
		
	--if prec>0.1 then
		--if speed>10 then 		
			--for i=1,1 do
				--dr1[i]=get(smudge[i])
				--if dr1[i]==0 and rand[i]<1-rain_speed1 then
					--set(smudge[i], 1)
					--drop1_time[i]=rain_speed1
					--drop1_timer[i]=0
				--elseif dr1[i]>0 and dr1[i]<15 then
					--if drop1_timer[i]>drop1_time[i] then	
						--set(smudge[i], dr1[i]+1)
						--drop1_time[i]=rain_speed1
						--drop1_timer[i]=0
					--else
						--drop1_timer[i]=drop1_timer[i]+FT
					--end
				--elseif dr1[i]==15 and rand[i]<1-rain_speed1 then set(smudge[i], 0) 
				--end
			--end
		--end
	--end

	

	-- Tires
	
	if get(pushing)==0 then
		set(TR, get(tireR))
		set(TL, get(tireL))
		set(TF, get(tireF))
	end
	
	------- Wingflex
	local DF1=get(veh1)
	local DF2=get(veh2)
	
			
	TW=get(TotalWeight)/1000
	MaxPres=0.0086*TW-0.0186

	set(def0, get(veh0)/0.2+0.07)
	set(def1, -5.56*DF1+2.4)
	if get(replay)==0 then 	set(def2, -5.56*DF2+2.4) else set(def2, -5.56*DF1+2.4) end
	set(doorF, -(get(DoorAng0)-83)/82)
	set(doorBR, (get(DoorAng5)+90)/90)
	
	if get(deployR) > 0.15 then	set(Rflag, 0)
	else set(Rflag, 1)
	end
	
	if get(deployL) > 0.15 then	set(Lflag, 0)
	else set(Lflag, 1)
	end
	
	
	local G=get(g)

	local temp=2*(1-G)+(DF1+DF1old)/(2*MaxPres)
	local temp1=2*(1-G)+(DF2+DF2old)/(2*MaxPres)
	
	set(WP1R, 2*(1-G))
	set(WP2R, temp)
	set(WP3R, temp)
	set(ER, 2*(1-G))
	
	set(WP1L, 2*(1-G))
	set(WP2L, temp1)
	set(WP3L, temp1)

	
	DF1old=DF1
	DF2old=DF2
end










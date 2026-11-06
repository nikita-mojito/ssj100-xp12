defineProperty("groundspeed", globalPropertyf("sim/flightmodel/position/groundspeed"))

defineProperty("frame_time", globalPropertyf("frame_time")) -- frame time
defineProperty("precip", globalPropertyf("sim/weather/rain_percent")) 
defineProperty("drop_brt", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[15]")) 

defineProperty("wiper_angle", globalPropertyf("sim/flightmodel2/misc/wiper_angle_deg[0]"))
defineProperty("wiper_speed", globalPropertyf("sim/cockpit2/switches/wiper_speed"))
defineProperty("wiper", globalPropertyf("anim/wiper"))

defineProperty("rain", globalPropertyf("rain/glass"))
defineProperty("rain0", globalPropertyf("rain/glass0"))
defineProperty("rain1", globalPropertyf("rain/glass1"))
defineProperty("rain2", globalPropertyf("rain/glass2"))
defineProperty("rain3", globalPropertyf("rain/glass3"))
defineProperty("rain4", globalPropertyf("rain/glass4"))
defineProperty("rain5", globalPropertyf("rain/glass5"))
defineProperty("rain6", globalPropertyf("rain/glass6"))
defineProperty("rain7", globalPropertyf("rain/glass7"))
defineProperty("rain8", globalPropertyf("rain/glass8"))
defineProperty("rain9", globalPropertyf("rain/glass9"))
defineProperty("rain10", globalPropertyf("rain/glass10"))
defineProperty("rain11", globalPropertyf("rain/glass11"))
defineProperty("rain12", globalPropertyf("rain/glass12"))
defineProperty("rain13", globalPropertyf("rain/glass13"))
defineProperty("rain14", globalPropertyf("rain/glass14"))
defineProperty("rain15", globalPropertyf("rain/glass15"))
defineProperty("rain16", globalPropertyf("rain/glass16"))

defineProperty("rain01", globalPropertyf("rain/glass01"))
defineProperty("rain011", globalPropertyf("rain/glass011"))
defineProperty("rain21", globalPropertyf("rain/glass21"))
defineProperty("rain31", globalPropertyf("rain/glass31"))
defineProperty("rain41", globalPropertyf("rain/glass41"))
defineProperty("rain51", globalPropertyf("rain/glass51"))
defineProperty("rain61", globalPropertyf("rain/glass61"))
defineProperty("rain71", globalPropertyf("rain/glass71"))
defineProperty("rain81", globalPropertyf("rain/glass81"))
defineProperty("rain91", globalPropertyf("rain/glass91"))
defineProperty("rain101", globalPropertyf("rain/glass101"))
defineProperty("rain111", globalPropertyf("rain/glass111"))
defineProperty("rain121", globalPropertyf("rain/glass121"))
defineProperty("rain131", globalPropertyf("rain/glass131"))
defineProperty("rain141", globalPropertyf("rain/glass141"))
defineProperty("rain151", globalPropertyf("rain/glass151"))
defineProperty("rain161", globalPropertyf("rain/glass161"))

defineProperty("mud0", globalPropertyf("rain/mud0"))
defineProperty("mud1", globalPropertyf("rain/mud1"))
defineProperty("mud2", globalPropertyf("rain/mud2"))
defineProperty("mud3", globalPropertyf("rain/mud3"))
defineProperty("mud4", globalPropertyf("rain/mud4"))
defineProperty("mud5", globalPropertyf("rain/mud5"))
defineProperty("mud6", globalPropertyf("rain/mud6"))
defineProperty("mud7", globalPropertyf("rain/mud7"))
defineProperty("mud8", globalPropertyf("rain/mud8"))
defineProperty("mud9", globalPropertyf("rain/mud9"))
defineProperty("mud10", globalPropertyf("rain/mud10"))
defineProperty("mud11", globalPropertyf("rain/mud11"))
defineProperty("mud12", globalPropertyf("rain/mud12"))
defineProperty("mud13", globalPropertyf("rain/mud13"))
defineProperty("mud14", globalPropertyf("rain/mud14"))
defineProperty("mud15", globalPropertyf("rain/mud15"))
defineProperty("mud16", globalPropertyf("rain/mud16"))

defineProperty("drop1", globalPropertyf("rain/drop1"))
defineProperty("drop2", globalPropertyf("rain/drop2"))
defineProperty("drop3", globalPropertyf("rain/drop3"))
defineProperty("drop4", globalPropertyf("rain/drop4"))
defineProperty("drop5", globalPropertyf("rain/drop5"))
defineProperty("drop6", globalPropertyf("rain/drop6"))
defineProperty("drop7", globalPropertyf("rain/drop7"))
defineProperty("drop8", globalPropertyf("rain/drop8"))

defineProperty("smudge", globalPropertyf("rain/smudge"))


local glass={rain, rain16, rain15, rain14, rain13, rain12, rain11, rain10, rain9, rain8, rain7, rain6, rain5, rain4, rain3, rain2, rain1, rain0}
local glass1={rain, rain161, rain151, rain141, rain131, rain121, rain111, rain101, rain91, rain81, rain71, rain61, rain51, rain41, rain31, rain21, rain011, rain01}
local glass2={mud16, mud15, mud14, mud13, mud12, mud11, mud10, mud9, mud8, mud7, mud6, mud5, mud4, mud3, mud2, mud1, mud0}

--defineProperty("cloud1", globalPropertyf("sim/weather/cloud_tops_msl_m1"))
--defineProperty("cloud2", globalPropertyf("sim/weather/cloud_tops_msl_m[1]"))
--defineProperty("cloud3", globalPropertyf("sim/weather/cloud_tops_msl_m[2]"))
--defineProperty("cloudt1", globalPropertyf("sim/weather/cloud_type[0]"))
--defineProperty("cloudt2", globalPropertyf("sim/weather/cloud_type[1]"))
--defineProperty("cloudt3", globalPropertyf("sim/weather/cloud_type[2]"))


defineProperty("ALT", globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")) 


defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

local flag=0
local timer={0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
local timer1={0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
local rain_speed=0.2
local rain_speed1=0.2
local rain_time=1
local angle_old=0

local drop1_time={0, 0, 0, 0, 0, 0, 0, 0, 0}
local drop1_timer={0, 0, 0, 0, 0, 0, 0, 0, 0}
local dr1={0, 0, 0, 0, 0, 0, 0, 0, 0}
local MAX=1
local W=-1
local W_old=0
function update()
	local prec=get(precip)
	local FT=get(frame_time)	
	
	local cloud=0
	--if get(cloudt1)~=0 then cloud=math.max(cloud, get(cloud1)) end
	--if get(cloudt2)~=0 then cloud=math.max(cloud, get(cloud2)) end
	--if get(cloudt3)~=0 then cloud=math.max(cloud, get(cloud3)) end
	
	
	
	
	MAX=1-get(groundspeed)/20
	
	if cloud>get(ALT)*0.3048 then set(smudge, prec*get(groundspeed)/15)
	else set(smudge, 0) end
	
	set(smudge, 0)
	set(drop_brt, MAX)
	
	--set(precip, 0)
		
	
	rain_speed=0.2*prec/0.12
	rain_time=2-(prec/0.12)^(1/3)
	rain_speed1=-19*prec/48+0.01+0.6*19/54
	
	------- Wipers
	local angle=get(wiper_angle)
	
	
	if get(wiper_speed)>0 then flag=1 else if angle<2 then flag=0 end end
	set(wiper, angle/120*flag) 
	local inc=angle-angle_old
	----- Rain
	
	if prec>0.05 then       ------ Rain 
		W=math.floor((angle/120*flag-angle/180*(1-flag))*17)+2
		test=0
		set(glass[1], MAX)
		--if get(wiper_speed)==0 then 
		--	for i=2,18 do set(glass[i],MAX) set(glass1[i],MAX) set(glass2[i-1], 0) end 
		--else	
			for i=2,18 do
				if W==i then set(glass[i],0) timer[i-1]=0 set(glass1[i],0) timer1[i-1]=0
				elseif W==i+1 and W-W_old>1 then set(glass[i],0) timer[i-1]=0 set(glass1[i],0) timer1[i-1]=0
				elseif W==i-1 and W-W_old<-1 then set(glass[i],0) timer[i-1]=0 set(glass1[i],0) timer1[i-1]=0
				else
					if timer[i-1]>rain_time then set(glass[i], math.min(timer[i-1]*rain_speed, MAX)) end		
					if timer1[i-1]>rain_time then set(glass1[i], math.min(timer1[i-1]*rain_speed, MAX)) end		
				end		
						
				if i>2 then
					if inc>0 and W>i-1 then	set(glass2[i-2],1-(W-(i-1))/10)
					elseif inc>0 and W<=i-1 then set(glass2[i-2],0.2)
					elseif inc<0 and W<i-1 then	set(glass2[i-2],1+(W-(i-1))/10)
					elseif inc<0 and W>=i-1 then set(glass2[i-2],0.2)
					end
				end
			end

			for i=1,17 do
				timer[i]=timer[i]+3*FT*math.random()
				timer1[i]=timer1[i]+3*FT*math.random()
			end
		--end
	elseif flag==1 then     ---- No rain but wipers
		set(glass[1], 0)
		for i=2,18 do set(glass[i],0) set(glass1[i], 0) set(glass2[i-1], 0) end 
		W=math.floor((angle/120*flag-angle/180*(1-flag))*17)+2
		
		if get(wiper_speed)==0 then 
			for i=2,18 do set(glass2[i-1], 0) end 
		else	
			for i=3,19 do
				if inc>0 and W>i-1 then	set(glass2[i-2],math.max(1-(W-(i-1))/10,0.2))
				elseif inc>=0 and W<=i-1 then set(glass2[i-2],0.2)
				elseif inc<0 and W<i-1 then	set(glass2[i-2],math.max(1+(W-(i-1))/10 ,0.2))
				elseif inc<=0 and W>=i-1 then set(glass2[i-2],0.2)
				end
			end
		end
	else   ---- No rain and no wipers
		set(glass[1], 0)
		for i=2,18 do set(glass[i],0) set(glass1[i], 0) set(glass2[i-1], 0) end 
		test=1
	end
	
	W_old=W
	
	----- Drops
	local drop={drop1, drop2, drop3, drop4, drop5, drop6, drop7, drop8}
	if get(precip)>0.04 and get(groundspeed)<10 then
		local rand={math.random(), math.random(), math.random(), math.random(), math.random(), math.random(), math.random(), math.random()}
	
		for i=1,8 do
			dr1[i]=get(drop[i])
			if dr1[i]==0 and rand[i]<1-rain_speed1 then
				set(drop[i], 1)
				drop1_time[i]=rand[i]*rain_speed1*20
				drop1_timer[i]=0
			elseif dr1[i]>0 and dr1[i]<9 then
				if drop1_timer[i]>drop1_time[i] then	
					set(drop[i], dr1[i]+1)
					drop1_time[i]=rand[i]*rain_speed1*20
					drop1_timer[i]=0
				else
					drop1_timer[i]=drop1_timer[i]+FT
				end
			elseif dr1[i]==9 and rand[i]<1-rain_speed1 then set(drop[i], 0) 
			end
		end
	else
		for i=1,8 do set(drop[i], 0) end
	end
	
	
	angle_old=angle
	
	
	
	--set(dsp3, get(cloud1)+100)
	--set(dsp4, get(ALT))
	
	
end










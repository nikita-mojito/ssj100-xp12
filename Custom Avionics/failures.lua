defineProperty("frame_time", globalPropertyf("frame_time"))

defineProperty("door1", globalPropertyf("sim/cockpit2/switches/custom_slider_on[0]"))
defineProperty("door2", globalPropertyf("sim/cockpit2/switches/custom_slider_on[1]"))
defineProperty("door3", globalPropertyf("sim/cockpit2/switches/custom_slider_on[2]"))
defineProperty("door4", globalPropertyf("sim/cockpit2/switches/custom_slider_on[3]"))
defineProperty("door5", globalPropertyf("sim/cockpit2/switches/custom_slider_on[4]"))
defineProperty("door6", globalPropertyf("sim/cockpit2/switches/custom_slider_on[5]"))
local door={door1, door2, door3, door4, door5, door6}

defineProperty("door1f", globalPropertyf("fai/door0"))
defineProperty("door2f", globalPropertyf("fai/door1"))
defineProperty("door3f", globalPropertyf("fai/door2"))
defineProperty("door4f", globalPropertyf("fai/door3"))
defineProperty("door5f", globalPropertyf("fai/door4"))
defineProperty("door6f", globalPropertyf("fai/door5"))
local doorf={door1f, door2f, door3f, door4f, door5f, door6f}


defineProperty("d0", globalPropertyf("fire/disch0"))
defineProperty("d1", globalPropertyf("fire/disch1"))
defineProperty("d2", globalPropertyf("fire/disch2"))
defineProperty("d3", globalPropertyf("fire/disch3"))
defineProperty("d4", globalPropertyf("fire/disch4"))

defineProperty("bd0", globalPropertyf("but/fire/disch0"))
defineProperty("bd1", globalPropertyf("but/fire/disch1"))
defineProperty("bd2", globalPropertyf("but/fire/disch2"))
defineProperty("bd3", globalPropertyf("but/fire/disch3"))
defineProperty("bd4", globalPropertyf("but/fire/disch4"))

defineProperty("ext0", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[0]"))
defineProperty("ext1", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[1]"))
defineProperty("ext2", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[2]"))

defineProperty("ext3", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[3]"))
defineProperty("ext4", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[4]"))


defineProperty("fireL", globalPropertyf("fire/fireL"))
defineProperty("fireA", globalPropertyf("fire/fireA"))
defineProperty("fireR", globalPropertyf("fire/fireR"))

local fireBUT={fireL, fireR, fireA}

defineProperty("bfireL", globalPropertyf("but/fire/fireL"))
defineProperty("bfireA", globalPropertyf("but/fire/fireA"))
defineProperty("bfireR", globalPropertyf("but/fire/fireR"))

local fireBUTb={bfireL, bfireR, bfireA}
defineProperty("Llight", globalPropertyf("fireLlight"))
defineProperty("Alight", globalPropertyf("fireAlight"))
defineProperty("Rlight", globalPropertyf("fireRlight"))

local fireIND={Llight, Rlight, Alight}

defineProperty("squid0", globalPropertyf("fire/squid0"))
defineProperty("squid1", globalPropertyf("fire/squid1"))
defineProperty("squid2", globalPropertyf("fire/squid2"))

local squid={squid0, squid1, squid2}

defineProperty("fire0", globalPropertyf("sim/operation/failures/rel_engfir0"))
defineProperty("fire1", globalPropertyf("sim/operation/failures/rel_engfir1"))
defineProperty("fire2", globalPropertyf("sim/operation/failures/rel_engfir2"))

defineProperty("war1", globalPropertys("ice/war1"))
defineProperty("ice", globalPropertyf("ice/ice"))


defineProperty("wingR", globalPropertyf("sim/operation/failures/rel_hstbR"))
defineProperty("wingL", globalPropertyf("sim/operation/failures/rel_hstbL"))
defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed")) 


defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))
defineProperty("firetest", globalPropertyf("firetest")) 
defineProperty("firetest1", globalPropertyf("firetest1")) 
defineProperty("firetest2", globalPropertyf("firetest2")) 

local fire={fire0, fire1, fire2}

local timer={100, 100, 100}
local timer1={5, 5, 5}
local fire1 = loadSample('sounds/alert/fire1.wav')
function update()
	local FT=get(frame_time)
	
	for i=1,3 do 
		if get(fire[i])==6 then set(fireIND[i], 1) else set(fireIND[i], 0)  end
		
		if get(fireBUT[i])==1 and timer[i]==100 then timer[i]=3 
		elseif get(fireBUT[i])==1 and timer[i]>0 then timer[i]=timer[i]-FT
		elseif get(fireBUT[i])==1 and timer[i]<0 then set(squid[i], 1) 
		end
		
		if timer1[i]<5 and timer1[i]>0 then timer1[i]=timer1[i]-FT 
		elseif timer1[i]<0 then 
			set(fire[i], 0) 
			timer1[i]=5 
			set(squid[i], 0)
			timer[i]=100
			set(fireBUT[i], 0)
			set(fireBUTb[i], 0)			
			if i==1 then set(ext0, 0) set(ext3, 0) set(d0, 0) set(d1,0) set(bd0, 0) bset(d1,0) 
			elseif i==2 then set(ext1, 0) set(ext4, 0) set(d3, 0) set(d4,0) set(bd3, 0) bset(d4,0)
			else set(ext2, 0) set(d2, 0) set(bd2, 0) 
			end
		end
	end
	
	if get(squid[1])==0 then set(bd0, 0) set(bd1, 0) else timer[1]=100 end
	if get(squid[2])==0 then set(bd3, 0) set(bd4, 0) else timer[2]=100 end
	if get(squid[3])==0 then set(bd2, 0) else timer[3]=100 end
	
	if (get(d0)==1 or get(d1)==1) and get(ext0)==0 then timer1[1]=5-FT end
	if (get(d3)==1 or get(d4)==1) and get(ext1)==0 then timer1[2]=5-FT end
	if get(d2)==1 and get(ext2)==0 then timer1[3]=5-FT end
	
	if get(squid[1])==1 and get(d0)==1 and get(d1)==0 then set(ext0 ,1) 
	elseif get(squid[1])==1 and get(d0)==0 and get(d1)==1 then set(ext0 ,1) 
	elseif get(squid[1])==1 and get(d0)==1 and get(d1)==1 then set(ext3 ,0) 
	end
	
	if get(squid[2])==1 and get(d3)==1 and get(d4)==0 then set(ext1 ,1) 
	elseif get(squid[2])==1 and get(d3)==0 and get(d4)==1 then set(ext1 ,1) 
	elseif get(squid[2])==1 and get(d3)==1 and get(d4)==1 then set(ext4 ,1) 
	end
	
	if get(squid[3])==1 and get(d2)==1 then set(ext2 ,1) end
	
	
	---------------- ICE
	
	if get(ice)>0.2 then set(war1, "ICE detected") else set(war1, "") end
	
	--------------- Open doors
	if get(speed)>80 then
		if get(door1)+get(door3)+get(door5)+get(door2)+get(door4)+get(door6)>0 then set(wingL, 6) end
		for i=1,6 do if get(door[i])>0 then set(doorf[i], 1) end end
	elseif get(speed)<80 and get(speed)>30 then
		if get(door1)+get(door3)+get(door5)+get(door2)+get(door4)+get(door6)>0 then set(wingL, 6) else set(wingL, 0) end
	end
	
	 
	--set(dsp1, get(speed))
	--set(dsp1, get(door1f))
	--set(dsp2, timer[3])
	--set(dsp3, get(squid[3]))
	--set(dsp4, get(fireBUT[3]))
	
	 if get(firetest)==1 then set(Llight, 1) set(squid0, 1) 
	 end
	 if get(firetest1)==1 then set(Alight, 1) set(squid2, 1) 
	 end
	 if get(firetest2)==1 then set(Rlight, 1) set(squid1, 1) 
	 end
	 
	 if get(firetest)==1 and flag9<1 then playSample(fire1)
	 flag9=flag9+1
	 end
	 
	 if get(firetest)==0 then
	 flag9=0 end
	 
	if get(firetest1)==1 and flag8<1 then playSample(fire1)
	 flag8=flag8+1
	end
	if get(firetest2)==1 and flag7<1 then playSample(fire1)
	flag7=flag7+1
	end
	 
	 if get(firetest1)==0 then
	 flag8=0 end
	 if get(firetest2)==0 then
	 flag7=0 end
	 
	 
	 if get(firetest)==0 and get(squid0)==1 and get(fire0)==0 then
	set(squid0, 0) 
	 end
	 if get(firetest1)==0 and get(squid2)==1 and get(fire2)==0 then
	 set(squid2, 0) 
	 end
	 if get(firetest2)==0 and get(squid1)==1 and get(fireR)==0 then
	set(squid1, 0) 
	end
	
end



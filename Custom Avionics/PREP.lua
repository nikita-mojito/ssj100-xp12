pos= {globalPropertyf("sim/flightmodel/position/local_x"),
globalPropertyf("sim/flightmodel/position/local_y"),
globalPropertyf("sim/flightmodel/position/local_z")}
defineProperty("pause", globalPropertyf("sim/time/paused"))
defineProperty("frame_time", globalPropertyf("frame_time"))
defineProperty("ENGN", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("ZTS", globalPropertyf("sim/time/zulu_time_sec"))
defineProperty("brake", globalPropertyf("sim/cockpit2/controls/parking_brake_ratio"))
defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed"))
defineProperty("onground", globalPropertyf("sim/flightmodel/failures/onground_any"))
defineProperty("def", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh[1]"))

defineProperty("COMP", globalPropertyf("screens/COMP"))
defineProperty("PA", globalPropertyf("screens/PA"))
defineProperty("LINE", globalPropertyf("screens/LINE"))

defineProperty("push_dir", globalPropertyf("prep/push_dir"))
defineProperty("push_dst", globalPropertyf("prep/push_dst"))
defineProperty("pushing", globalPropertyf("prep/pushing"))
defineProperty("pointer", globalPropertyf("WF/loadingN"))

defineProperty("push_long", globalPropertyf("prep/pushT_long"))
defineProperty("push_lat", globalPropertyf("prep/pushT_lat"))
defineProperty("push_angle", globalPropertyf("prep/pushT_angle"))
defineProperty("IS", globalPropertyf("prep/pushT_is"))
defineProperty("tire", globalPropertyf("prep/pushT_tire"))
defineProperty("tire_rot", globalPropertyf("prep/pushT_tire_rot"))

defineProperty("door1", globalPropertyf("sim/cockpit2/switches/custom_slider_on[0]"))
defineProperty("door2", globalPropertyf("sim/cockpit2/switches/custom_slider_on[1]"))
defineProperty("door3", globalPropertyf("sim/cockpit2/switches/custom_slider_on[2]"))
defineProperty("door4", globalPropertyf("sim/cockpit2/switches/custom_slider_on[3]"))
defineProperty("door5", globalPropertyf("sim/cockpit2/switches/custom_slider_on[4]"))
defineProperty("door6", globalPropertyf("sim/cockpit2/switches/custom_slider_on[5]"))
defineProperty("door7", globalPropertyf("sim/cockpit2/switches/custom_slider_on[11]"))
defineProperty("door8", globalPropertyf("sim/cockpit2/switches/custom_slider_on[10]"))
defineProperty("door9", globalPropertyf("sim/cockpit2/switches/custom_slider_on[9]"))
defineProperty("door10", globalPropertyf("sim/cockpit2/switches/custom_slider_on[8]"))

defineProperty("lock1", globalPropertyf("prep/lock1"))
defineProperty("lock2", globalPropertyf("prep/lock2"))
defineProperty("lock3", globalPropertyf("prep/lock3"))
defineProperty("lock4", globalPropertyf("prep/lock4"))
defineProperty("lock5", globalPropertyf("prep/lock5"))
defineProperty("lock6", globalPropertyf("prep/lock6"))
defineProperty("amount", globalPropertyf("ice/ice"))
defineProperty("ice_angle", globalPropertyf("prep/ice_angle"))

defineProperty("ice", globalPropertyf("prep/ice"))
defineProperty("gpu1", globalPropertyf("elec/gpu1"))
defineProperty("gpu2", globalPropertyf("elec/gpu2"))
defineProperty("rem", globalPropertyf("gpu/remove"))
defineProperty("rot", globalPropertyf("gpu/rot"))

defineProperty("X", globalPropertyf("sim/flightmodel/position/local_x"))
defineProperty("Y", globalPropertyf("sim/flightmodel/position/local_y"))
defineProperty("Z", globalPropertyf("sim/flightmodel/position/local_z"))
defineProperty("vX", globalPropertyf("sim/flightmodel/position/local_vx"))
defineProperty("vY", globalPropertyf("sim/flightmodel/position/local_vy"))
defineProperty("vZ", globalPropertyf("sim/flightmodel/position/local_vz"))
defineProperty("acf_hdg", globalPropertyf("sim/flightmodel/position/psi"))
defineProperty("theta", globalPropertyf("sim/flightmodel/position/theta"))
defineProperty("R", globalPropertyf("sim/flightmodel/position/R"))

defineProperty("TR", globalPropertyf("anim/tireR"))
defineProperty("TL", globalPropertyf("anim/tireL"))
defineProperty("TF", globalPropertyf("anim/tireF"))

defineProperty("load", globalPropertyf("WF/LOAD"))

bus=0
busL = globalPropertyi("misc/busON")
busF=0
busT=0

local DL=100
local v=1
local flag=0
local angle=110
local timer=100
function update()
	local pa=get(PA)
	local line=get(LINE)
	local comp=get(COMP)
	local PD=get(push_dst)
	FT=get(frame_time)
	local HDG=(get(acf_hdg)-5.6)*3.141592/180
	p=get(acf_hdg)/180*3.141592

	if get(onground)==1 then set(busL, 1) else set(busL, 0) end

	bus, busF, busT=loadObj(bus, "../objects/misc.obj", get(busL), busF, busT)
	if get(busL) and get(speed)<1 then drawObj(bus, 0, 0, 5.45,0) end

	------- GPU
	if get(gpu1)==1 then set(rot, math.mod(get(ZTS)*200,360)) set(rem, 0) end


	-------- Pushback
	local push_loc=get(push_long)


		--set(push_dst, 2)
		--flag=1
		--set(pushing, 1)


	if get(pushing)==1 and DL==100 and push_loc>-7 then
		set(pointer, 0.5*(PD-DL)-math.floor((PD-DL)*0.5))
		set(push_long, push_loc-1*FT)
		set(pointer, push_loc+7-math.floor(push_loc+7))
		set(tire, get(tire)+2*FT)
		set(tire_rot, 0)
	elseif get(pushing)==1 and DL==100 and push_loc<-7  then
		set(rem, 1)
		if timer==100 then	timer=2
		elseif timer>0 then timer=timer-FT set(pointer, timer-math.floor(timer))
		else
			flag=4-get(push_dir) if flag==4 then flag=1 end
			DL=PD
			timer=100
		end
		set(tire_rot, 0)
	elseif get(pushing)==1 and DL>0 then
		set(X, get(X)-v*math.sin(HDG)*FT)
		set(Z, get(Z)+v*math.cos(HDG)*FT)
		DL=DL-v*FT
		set(pointer, 0.5*(PD-DL)-math.floor((PD-DL)*0.5))
		set(TR, math.mod(get(TR)-110*v*FT,360))
		set(TL, math.mod(get(TL)-110*v*FT,360))
		set(TF, math.mod(get(TF)-190*v*FT,360))
		set(tire, get(tire)+2*FT)
		set(tire_rot, 0)
	elseif get(pushing)==1 and DL<0 then
		if flag~=0 then
			set(tire_rot, 0)
			if angle>0 then
				set(vX, -v*math.sin(HDG)/100)
				set(vZ, v*math.cos(HDG)/100)
				set(R,2*flag)
				angle=angle-2*FT
				set(X, get(X)-v*math.sin(HDG)*FT)
				set(Z, get(Z)+v*math.cos(HDG)*FT)
				set(pointer, 0.5*angle-math.floor(angle*0.5))
				set(TR, math.mod(get(TR)-110*v*FT,360))
				set(TL, math.mod(get(TL)-110*v*FT,360))
				set(TF, math.mod(get(TF)-190*v*FT,360))
				set(push_angle, -0.25*flag*math.min(110-angle, 5)/5)
				set(tire, get(tire)+2*FT)
			else
				set(vX, 0)
				set(vZ, 0)
				set(R,0)
				flag=0
			end
		elseif timer==100 then timer=40
		elseif timer>0 then
			timer=timer-FT
			set(push_long, push_loc+1.5*FT*math.cos(get(push_angle)*45*3.141592/180))
			set(push_lat, get(push_lat)+1.5*FT*math.sin(get(push_angle)*45*3.141592/180))
			set(push_angle, get(push_angle)+5/45*FT)
			set(tire, get(tire)-2*FT)
			set(tire_rot, 0.7)
		else
			timer=100
			set(pushing, 0)
			DL=100
			set(push_angle, 0)
			set(push_lat, 0)
			set(push_long, 10)
			angle=110
			set(IS, 0)
		end
	end

	--set(amount,1)



	-------- Ice
	if get(ice)==1 and get(amount)>0.001 then
		set(amount, math.max(get(amount)-0.03*FT,0))
		set(ice_angle, math.mod(get(ZTS)*10,40)-20)
	else set(ice, 0)
	end

	if get(speed)>2 then set(gpu1, 0) set(gpu2, 0) set(ice, 0) end


	if get(ENGN)>5 then
		set(rem, 1)
		set(lock1, 0)
		set(lock2, 0)
		set(lock4, 0)
		set(lock5, 0)
		set(lock6, 0)
	end

	--set(dsp1, get(amount))
	--set(dsp4, get(ice_angle))


end

PLUS_prep = findCommand("PLUS_prep")
function PLUS_prep_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	local line=get(LINE)
	if 0 == phase and get(speed)<2 then
		if line==0 then set(push_dir, math.max(math.mod(get(push_dir)+1,3), 0)+3+math.min(math.mod(get(push_dir)+1,3), 0))
		elseif line==1 then set(push_dst, math.min(get(push_dst)+5,50))
		elseif line==2 then set(lock4, 1-get(lock4))
		elseif line==3 then set(gpu1, 1-get(gpu1))
		elseif line==4 then set(door1, 1-get(door1))
		elseif line==5 then set(door8, 1-get(door8))
		elseif line==6 then set(lock1, 1-get(lock1))
		elseif line==7 then set(ice, 1-get(ice))
		elseif line==8 then set(door10, 1-get(door10))
		elseif line==9 then set(lock5, 1-get(lock5))
		elseif line==10 then set(door5, 1-get(door5))
		elseif line==11 then set(gpu2, 1-get(gpu2))
		elseif line==12 then set(door2, 1-get(door2))
		elseif line==13 then set(door7, 1-get(door7))
		elseif line==14 then set(lock2, 1-get(lock2))
		elseif line==15 then set(door9, 1-get(door9))
		elseif line==16 then set(lock6, 1-get(lock6))
		elseif line==17 then set(door6, 1-get(door6))
		elseif line==18 then set(lock3, 1-get(lock3))
		elseif line==19 then set(door4, 1-get(door4))
		elseif line==20 then set(door3, 1-get(door3))
		end
	end
return 0
end
registerCommandHandler(PLUS_prep, 0, PLUS_prep_handler)

MINUS_prep = findCommand("MINUS_prep")
function MINUS_prep_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	local line=get(LINE)
	if 0 == phase and get(speed)<2 then
		if line==0 then
			set(push_dir, math.max(math.mod(get(push_dir)-1,3), 0)+3+math.min(math.mod(get(push_dir)-1,3), 0))
			if get(push_dir)==2 then set(push_dir, 5) end
		elseif line==1 then set(push_dst, math.max(get(push_dst)-5,0))
		elseif line==2 then set(lock4, 1-get(lock4))
		elseif line==3 then set(gpu1, 1-get(gpu1))
		elseif line==4 then set(door1, 1-get(door1))
		elseif line==5 then set(door8, 1-get(door8))
		elseif line==6 then set(lock1, 1-get(lock1))
		elseif line==7 then set(ice, 1-get(ice))
		elseif line==8 then set(door10, 1-get(door10))
		elseif line==9 then set(lock5, 1-get(lock5))
		elseif line==10 then set(door5, 1-get(door5))
		elseif line==11 then set(gpu2, 1-get(gpu2))
		elseif line==12 then set(door2, 1-get(door2))
		elseif line==13 then set(door7, 1-get(door7))
		elseif line==14 then set(lock2, 1-get(lock2))
		elseif line==15 then set(door9, 1-get(door9))
		elseif line==16 then set(lock6, 1-get(lock6))
		elseif line==17 then set(door6, 1-get(door6))
		elseif line==18 then set(lock3, 1-get(lock3))
		elseif line==19 then set(door4, 1-get(door4))
		elseif line==20 then set(door3, 1-get(door3))
		end
	end
return 0
end
registerCommandHandler(MINUS_prep, 0, MINUS_prep_handler)

PUSHBACK = findCommand("PUSHBACK")
function PUSHBACK_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	local line=get(LINE)
	if 0 == phase and get(speed)<2 and get(ice)==0 then
		if get(push_dst)>0 and get(ice)==0 and (get(door1)+get(door2)+get(door3)+get(door4)+get(door5)+get(door6)+get(door7)+get(door8)+get(door9)+get(door10)==0) and (get(lock1)+get(lock2)+get(lock3)+get(lock4)+get(lock5)+get(lock6)==0) and (get(gpu1)+get(gpu2)==0) and get(brake)==0 and get(load)==1.5 then
		set(pushing,1) set(IS,1) end
	end
return 0
end
registerCommandHandler(PUSHBACK, 0, PUSHBACK_handler)

function drawObj(obj, X,Y,Z,P)
	x=X*math.cos(p+P)-Y*math.sin(p+P)
	y=X*math.sin(p+P)+Y*math.cos(p+P)
	drawObject(obj, get(pos[1])+x,get(pos[2])+(Z-5.43),get(pos[3])+y,get(theta),(p+P)*180/3.141592,0,0,0)

end

function loadObj(obj, path, L, F, T)
	if get(speed)>1 then L=0 end
	if L==1 and F==0 then obj = loadObject(path) F=1 T=20
	elseif L==1 and F==1 then T=20
	elseif L==0 and F==1 and T<=20 and T>0 then T=T-FT
	elseif L==0 and F==1 and T<=0 then unloadObject(obj) obj=0 F=0 T=0 end
	return obj, F, T;
end

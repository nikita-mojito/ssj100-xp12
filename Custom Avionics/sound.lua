defineProperty("pause", globalPropertyf("sim/time/paused"))
defineProperty("ZTS", globalPropertyf("sim/time/zulu_time_sec"))
defineProperty("view", globalPropertyf("sim/graphics/view/view_is_external"))
defineProperty("flight_time", globalPropertyf("flight_time"))
defineProperty("wind", globalPropertyf("sim/weather/wind_speed_kt"))
defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed"))
defineProperty("rain", globalPropertyf("sim/weather/aircraft/precipitation_on_aircraft_ratio"))
defineProperty("turbic", globalPropertyf("sim/weather/wind_turbulence_percent"))
defineProperty("gload", globalPropertyf("sim/flightmodel/forces/g_nrml"))
defineProperty("load", globalPropertyf("WF/LOAD"))
defineProperty("flight_time", globalPropertyf("flight_time")) -- flight time
defineProperty("steering_status", globalPropertyf("xap/steering_status")) 
defineProperty("hotair1", globalPropertyf("hotair1"))
defineProperty("hotair2", globalPropertyf("hotair2"))
defineProperty("hotairGPU", globalPropertyf("hotairGPU"))
defineProperty("temp_fan0", globalPropertyf("temp/fan0"))

defineProperty("door1", globalPropertyf("sim/cockpit2/switches/custom_slider_on[0]"))
defineProperty("door1rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[0]"))
defineProperty("door2", globalPropertyf("sim/cockpit2/switches/custom_slider_on[1]"))
defineProperty("door2rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[1]"))
defineProperty("door3", globalPropertyf("sim/cockpit2/switches/custom_slider_on[2]"))
defineProperty("door3rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[2]"))
defineProperty("door4", globalPropertyf("sim/cockpit2/switches/custom_slider_on[3]"))
defineProperty("door4rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[3]"))
defineProperty("door5", globalPropertyf("sim/cockpit2/switches/custom_slider_on[4]"))
defineProperty("door5rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[4]"))
defineProperty("door6", globalPropertyf("sim/cockpit2/switches/custom_slider_on[5]"))
defineProperty("door6rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[5]"))

defineProperty("door7", globalPropertyf("sim/cockpit2/switches/custom_slider_on[11]"))
defineProperty("door7rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[11]"))
defineProperty("door8", globalPropertyf("sim/cockpit2/switches/custom_slider_on[10]"))
defineProperty("door8rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[10]"))
defineProperty("door9", globalPropertyf("sim/cockpit2/switches/custom_slider_on[9]"))
defineProperty("door9rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[9]"))
defineProperty("door10", globalPropertyf("sim/cockpit2/switches/custom_slider_on[8]"))
defineProperty("door10rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[8]"))
defineProperty("gpu1", globalPropertyf("elec/gpu1"))


defineProperty("wipers", globalPropertyf("sim/cockpit2/switches/wiper_speed"))
defineProperty("wiper_ang", globalPropertyf("anim/wiper"))
defineProperty("wipers_right", globalPropertyi("sim/cockpit2/switches/wiper_speed_switch[1]"))
local wiperAngleRight -- bind after all SASL components have registered their datarefs

defineProperty("ENGN1", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("veh0", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh[0]"))

defineProperty("viewX", globalPropertyf("sim/graphics/view/view_x"))
defineProperty("viewY", globalPropertyf("sim/graphics/view/view_y"))
defineProperty("viewZ", globalPropertyf("sim/graphics/view/view_z"))
defineProperty("acfposX", globalPropertyf("sim/flightmodel/position/local_x"))
defineProperty("acfposY", globalPropertyf("sim/flightmodel/position/local_y"))
defineProperty("acfposZ", globalPropertyf("sim/flightmodel/position/local_z"))

defineProperty("temperature", globalPropertyf("temp/act0"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))
defineProperty("dsp5", globalPropertyf("DSP5"))
defineProperty("dsp6", globalPropertyf("DSP6"))

defineProperty("wingL", globalPropertyf("sim/operation/failures/rel_hstbL"))

defineProperty("volumeX", globalPropertyf("volumeX"))


defineProperty("GSDEV",globalPropertyi("sim/cockpit/warnings/annunciators/glideslope"))


local doorS = loadSample('sounds/airport/door.wav')
local beforeSample0 = loadSample('sounds/airport/before.wav')
local beforeSample1 = loadSample('sounds/airport/before1.wav')
local beforeSample2 = loadSample('sounds/airport/before2.wav')
local beforeGeneral0 = loadSample('sounds/airport/generalairport.wav')
local beforeGeneral2 = loadSample('sounds/airport/generalairport2.wav')
local plane1 = loadSample('sounds/airport/plane1.wav')
local plane2 = loadSample('sounds/airport/plane2.wav')
local plane3 = loadSample('sounds/airport/plane3.wav')
local plane4 = loadSample('sounds/airport/plane4.wav')
local plane5 = loadSample('sounds/airport/plane5.wav')
local plane6 = loadSample('sounds/airport/plane6.wav')
local windgroundS = loadSample('sounds/airport/windground.wav')
local dooroff = loadSample('sounds/airport/dooroff.wav')
local rainS = loadSample('sounds/weather/groundrain.wav')
local acondS = loadSample('sounds/systems/acond.wav')

local turbicS = loadSample('sounds/weather/turbulence.wav')
local fearS = loadSample('sounds/weather/fear.wav')
local boardingS = loadSample('sounds/airport/people.wav')
local loadingS = loadSample('sounds/airport/loading.wav')

local wiper1S = loadSample('sounds/systems/wipers1.wav')
local wiper2S = loadSample('sounds/systems/wipers2.wav')
local wiper3S = loadSample('sounds/systems/wipers3.wav')

local gpuS = loadSample('sounds/airport/gpu.wav')
local steer = loadSample('sounds/alert/steering.wav')

local coldS = loadSample('sounds/weather/cold.wav')

local gsdevS = loadSample('sounds/alert/glideslope.wav')

local wiperS=0
local beforeS=0
local beforeGeneral=0
local planeS=0
local MaxSoundBefore=200
local temp=1
local temp2=1
local temp3=1


function update()
	local e=get(ENGN1)
	local v=get(view)


	
	-- Open hatches
	
	if (get(door1)==1 or get(door2)==1 or get(door3)==1 or get(door4)==1 or get(door5)==1 or get(door6)==1) and v==0 then
		SM=200*get(volumeX)
	else
		SM=100*get(volumeX)
	end
	
	local Ox=get(acfposX)
	local Oy=get(acfposZ)
	local Oz=get(acfposY)

	local X=get(viewX)
	local Y=get(viewZ)
	local Z=get(viewY)
	
	if v==1 then
		cam_pos = {X - Ox, Y-Oy, Z-Oz}
		SM = (200*get(volumeX)*math.exp(-((cam_pos[1])^2 + (cam_pos[2])^2 + (cam_pos[3])^2)/100000))
	end
	
	setSampleGain(doorS, SM*(v+0.8*(1-v)))
	if (get(door1)==1 and get(door1rat)<0.01) or (get(door1)==0 and get(door1rat)>0.99) then  playSample(doorS, 0) end
	if (get(door2)==1 and get(door2rat)<0.01) or (get(door2)==0 and get(door2rat)>0.99) then  playSample(doorS, 0) end
	if (get(door3)==1 and get(door3rat)<0.01) or (get(door3)==0 and get(door3rat)>0.99) then  playSample(doorS, 0) end
	if (get(door4)==1 and get(door4rat)<0.01) or (get(door4)==0 and get(door4rat)>0.99) then  playSample(doorS, 0) end
	if (get(door5)==1 and get(door5rat)<0.01) or (get(door5)==0 and get(door5rat)>0.99) then  playSample(doorS, 0) end
	if (get(door6)==1 and get(door6rat)<0.01) or (get(door6)==0 and get(door6rat)>0.99) then  playSample(doorS, 0) end
	if (get(door7)==1 and get(door7rat)<0.01) or (get(door7)==0 and get(door7rat)>0.99) then  playSample(doorS, 0) end
	if (get(door8)==1 and get(door8rat)<0.01) or (get(door8)==0 and get(door8rat)>0.99) then  playSample(doorS, 0) end
	if (get(door9)==1 and get(door9rat)<0.01) or (get(door9)==0 and get(door9rat)>0.99) then  playSample(doorS, 0) end
	if (get(door10)==1 and get(door10rat)<0.01) or (get(door10)==0 and get(door10rat)>0.99) then  playSample(doorS, 0) end
	
	
	if get(veh0)>0 then
		------- People
		if  e<20 and isSamplePlaying(beforeS)==false then  
			temp=math.mod(math.floor(100*get(ZTS)),3)+1
			if temp==1 then beforeS=beforeSample0
			elseif temp==2 then beforeS=beforeSample1 
			elseif temp==3 then beforeS=beforeSample2
			end
			playSample(beforeS, 0) 		
		elseif e>20 then
			stopSample(beforeS) 
		end
		
		
	
		-------- General noise
		if  e<20 and isSamplePlaying(beforeGeneral)==false then  
			temp2=math.mod(math.floor(100*get(ZTS)),2)+1
			if temp2==1 then beforeGeneral=beforeGeneral0
			elseif temp2==2 then beforeGeneral=beforeGeneral2 
			end
			 playSample(beforeGeneral, 0) 		
		elseif e>20 then
			stopSample(beforeGeneral) 
		end
		
		if v==1 then MaxSoundBefore=SM else  MaxSoundBefore=SM*0.5 end
		
		setSampleGain(beforeS, math.max(MaxSoundBefore-MaxSoundBefore/20*e,0))		
		setSampleGain(beforeGeneral, math.max(1.8*MaxSoundBefore-1.8*MaxSoundBefore/20*e,0))		
		
		----------- Flyby planes
		
		if math.mod(math.floor(get(flight_time)),90)==0 and isSamplePlaying(planeS)==false then
			temp3=math.mod(math.floor(100*get(ZTS)),6)+1
			if temp3==1 then planeS=plane1
			elseif temp3==2 then planeS=plane2 
			elseif temp3==3 then planeS=plane3
			elseif temp3==4 then planeS=plane4 
			elseif temp3==5 then planeS=plane5 
			elseif temp3==6 then planeS=plane6 
			end
			playSample(planeS, 0) 	
		end
		if v==1 then setSampleGain(planeS, SM*0.8) else setSampleGain(planeS, SM*0.4) end
		
		------------- Cold
		setSampleGain(coldS, (1-v)*4*SM*math.min(math.max((10-get(temperature))/10,0),1))		
		if get(temperature)<5 and isSamplePlaying(coldS)==false then
			playSample(coldS,0)
		end
	
		
		----------- Wind 
		if get(wind)>5 and isSamplePlaying(windgroundS)==false then
			playSample(windgroundS, 0) 	
		end
		setSampleGain(windgroundS, get(wind)*SM*(0.1*v+0.05*(1-v))*0.5)
		
		-------- Rain
		if get(rain)>0.1 and isSamplePlaying(rainS)==false then
			playSample(rainS, 0) 	
		end
		setSampleGain(rainS, get(rain)*SM*(v+0.5*(1-v))*1)
		
		---------- People, Loading, Fueling
		setSampleGain(boardingS, (1-v)*SM*2)
		setSampleGain(loadingS, SM*4)
		if get(load)==1 then
			if isSamplePlaying(boardingS)==false then playSample(boardingS, 0) end
			if isSamplePlaying(loadingS)==false then playSample(loadingS, 0) end
		elseif get(load)~=1 then 
			stopSample(boardingS) 
			stopSample(loadingS) 
		end
	end
		
	
	--------Door Failure
	
	setSampleGain(dooroff, get(speed)*8*(1-v))
	if (get(door1)==1 or get(door2)==1 or get(door3)==1 or get(door4)==1 or get(door5)==1 or get(door6)==1 or get(wingL)==6) and get(veh0)==0 and isSamplePlaying(dooroff)==false then
		playSample(dooroff, 0) 			
	elseif get(door1)+get(door2)+get(door3)+get(door4)+get(door5)+get(door6)==0 and isSamplePlaying(dooroff)==true then stopSample(dooroff) 
	end
	
	-- Wipers
	if wiperAngleRight==nil then wiperAngleRight=globalPropertyf("anim/wiper_right") end
	local WS=math.max(get(wipers),get(wipers_right))
	local WA=math.min(get(wipers)>0 and get(wiper_ang)*120 or 120,
		get(wipers_right)>0 and get(wiperAngleRight)*120 or 120)	
	
	if WS==1 then wiperS=wiper1S
	elseif WS==2 then wiperS=wiper2S
	elseif WS==3 then wiperS=wiper3S
	end
	
	setSampleGain(wiperS, SM*(0.2*v+(1-v))*5)
	if WA<10 then 
		playSample(wiperS, 0) 	
	end
	
	------------ Turbulence
	
	if  get(flight_time)>5 then
		local turb=get(turbic)
		local G=math.abs(get(gload)-1)
		if G<0.6 then setSampleGain(turbicS, SM*(1-v)*turb*12) else setSampleGain(turbicS, 2*SM*(G-0.6)*(1-v)) end
		if (turb>0.1 or G>0.6) and isSamplePlaying(turbicS)==false and get(veh0)==0 then playSample(turbicS, 0) end
		
		setSampleGain(fearS, 5*SM*G)
		if G>1.5 and isSamplePlaying(fearS)==false then playSample(fearS, 0) end
	end
				
	-- Steeer
	setSampleGain(steer, 2*SM*(1-v))
	if get(steering_status)==1 and get(speed)>100 and isSamplePlaying(steer)==false then 
		playSample(steer, 0)
	end
	
	-- air-cond
	setSampleGain(acondS, 3*SM*(1+get(temp_fan0)/100)*(1-v))
	local temp=get(hotair1)+get(hotair2)+get(hotairGPU)
	if temp>=1 and isSamplePlaying(acondS)==false then 
		playSample(acondS, 0)
	elseif temp==0 then stopSample(acondS)
	end
	
	
	-- GPU
	
	setSampleGain(gpuS, 2*SM)
	if get(gpu1)==1 and isSamplePlaying(gpuS)==false then
		playSample(gpuS, 0)
	end
	
	
	--GS
	

	if get(GSDEV) == 1 and isSamplePlaying(gsdevS) == false then
		playSample(gsdevS, 0)
	end
  

	
	

	
	if get(pause)==1 then 
			stopSample(beforeS) 
			stopSample(doorS) 
			stopSample(beforeGeneral) 		
			stopSample(planeS)
			stopSample(windgroundS)
			stopSample(dooroff)
			stopSample(rainS)		
			stopSample(wiperS)		
			stopSample(turbicS)
			stopSample(boardingS)
			stopSample(loadingS)
			stopSample(gpuS)
			stopSample(steer)
			stopSample(acondS)
			stopSample(gsdevS)
		end
	
	--set(dsp6, temp)
	--set(dsp5,  3*SM*(1+get(temp_fan0)/100))

end






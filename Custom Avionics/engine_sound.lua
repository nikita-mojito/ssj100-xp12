defineProperty("locX")
defineProperty("locY")
defineProperty("locZ")
defineProperty("engn_num")

LOCATION = {get(locX), get(locY), get(locZ)}
num = get(engn_num)


defineProperty("pause", globalPropertyf("sim/time/paused"))
defineProperty("frame_time", globalPropertyf("frame_time"))
defineProperty("SoS", globalPropertyf("sim/weather/speed_sound_ms"))
model = globalPropertyi("MODEL/MODEL")

defineProperty("view", globalPropertyf("sim/graphics/view/view_is_external"))
defineProperty("view_type", globalPropertyf("sim/graphics/view/view_type"))

defineProperty("viewX", globalPropertyf("sim/graphics/view/view_x"))
defineProperty("viewY", globalPropertyf("sim/graphics/view/view_y"))
defineProperty("viewZ", globalPropertyf("sim/graphics/view/view_z"))
defineProperty("acfposX", globalPropertyf("sim/flightmodel/position/local_x"))
defineProperty("acfposY", globalPropertyf("sim/flightmodel/position/local_y"))
defineProperty("acfposZ", globalPropertyf("sim/flightmodel/position/local_z"))
defineProperty("acfpitch", globalPropertyf("sim/flightmodel/position/theta"))
defineProperty("acfyaw", globalPropertyf("sim/flightmodel/position/beta"))
defineProperty("acfroll", globalPropertyf("sim/flightmodel/position/phi"))

defineProperty("door1", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[0]"))
defineProperty("door2", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[1]"))
defineProperty("door3", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[2]"))
defineProperty("door4", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[3]"))
defineProperty("door5", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[6]"))
defineProperty("door6", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[7]"))

defineProperty("TAS", globalPropertyf("sim/flightmodel/position/true_airspeed"))
defineProperty("acf_hdg", globalPropertyf("sim/flightmodel/position/psi"))
defineProperty("view_hdg", globalPropertyf("sim/graphics/view/view_heading"))


N1 = {globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"), globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]")}
N2 = {globalPropertyf("sim/flightmodel/engine/ENGN_N2_[1]"), globalPropertyf("sim/flightmodel/engine/ENGN_N2_[1]")}
-- N1 = {globalPropertyf("test/n1"), globalPropertyf("test/n1")}
-- N2 = {globalPropertyf("test/n2"), globalPropertyf("test/n2")}
defineProperty("reverse", globalPropertyf("sim/flightmodel2/engines/thrust_reverser_deploy_ratio[0]"))

function tarate(x, ref)
	local k=1
	
	if x>=ref[1][#ref[1]] then	return ref[2][#ref[1]]
	elseif x<=ref[1][1] then return ref[2][1] end
	
	while x >= ref[1][k] and k <= #ref[1] do
		k=k+1
	end
		
	local a=(ref[2][k-1]-ref[2][k])/(ref[1][k-1]-ref[1][k])
	local b=ref[2][k]-a*ref[1][k]			
	
	return a*x+b
end

local backBellowIdleL = loadSample('sounds/engine/SAM/backBellowIdleL.wav')
local backBellowIdleR = loadSample('sounds/engine/SAM/backBellowIdleR.wav')
local backIdleL = loadSample('sounds/engine/SAM/backIdleL.wav')
local backIdleR = loadSample('sounds/engine/SAM/backIdleR.wav')
local backAboveIdleL = loadSample('sounds/engine/SAM/backAboveidleL.wav')
local backAboveIdleR = loadSample('sounds/engine/SAM/backAboveidleR.wav')
local backHighL = loadSample('sounds/engine/SAM/backHighL.wav')
local backHighR = loadSample('sounds/engine/SAM/backHighR.wav')
-- ilizaz: front1L.wav / front1R.wav do not exist in sounds/engine/SAM/.
-- These two calls only produced "[SASL ERROR] Can't find sound" on every
-- load and two nil handles. The layer that used them is disabled below.
-- local front1L = loadSample('sounds/engine/SAM/front1L.wav')
-- local front1R = loadSample('sounds/engine/SAM/front1R.wav')
local front2L = loadSample('sounds/engine/SAM/front2L.wav')
local front2R = loadSample('sounds/engine/SAM/front2R.wav')
local front3L = loadSample('sounds/engine/SAM/front3L.wav')
local front3R = loadSample('sounds/engine/SAM/front3R.wav')
local front4L = loadSample('sounds/engine/SAM/front4L.wav')
local front4R = loadSample('sounds/engine/SAM/front4R.wav')
local groanL = loadSample('sounds/engine/SAM/groanL.wav')
local groanR = loadSample('sounds/engine/SAM/groanR.wav')



local alpha = 0
local alphaP = 0
local zeta=0

local LR=1.6 -- left/right damping
local UD=1.2 -- up/down damping

local backgain = 300
local backgainR = 300
local backgainL = 300

local frontgain = 300
local frontgainR = 300
local frontgainL = 300

local midgain = 300
local midgainR = 300
local midgainL = 300

local startgain = 300
local startgainR = 300
local startgainL = 300

local temp=0
local temp1=0
local t=0

local pitchb=1000
local pitchf=1000
local pitchm=1000
local pitchs=1000

local DIS_old=0

local idle = {21, 57}
local doppler=1
local speed=0
local ta=1
local e_old={0,0}
local timer=100
SHIFT={0,0,0}
prec=10^6
Params={}
Data={}
Gain={}
--------------sound file L -sound file R -N1 or N2?  - pitches  -dir -rev --power
idx=1
--xengine11-------sound file L -sound file R -N?  - pitches  -dir -rev --power
Params[idx] = {backBellowIdleL, backBellowIdleR,   1,   500, 1217, -0.5, 0.8, 8000000, 1} Gain[idx]={}
Gain[idx][1] = {0,  6,  15, 26, 35}
Gain[idx][2] = {0,408,432,440, 0}
idx=idx+1
--xengine12-------sound file L -sound file R -N?  - pitches  -dir -rev --power
Params[idx] = {backIdleL, backIdleR,                1,   574, 1366, -0.5, 0.1, 8000000, 1} Gain[idx]={}
Gain[idx][1] = {14, 25,  32,  50,  54,  76}
Gain[idx][2] = {0,  120, 480, 576, 200, 0}
idx=idx+1
--xengine13-------sound file L -sound file R -N?  - pitches  -dir -rev --power
Params[idx] = {backAboveIdleL, backAboveIdleR,                1,   512, 1335, -0.5, 0.1, 8000000, 1} Gain[idx]={}
Gain[idx][1] = {40, 50,  55,  71,  79,  85,  91}
Gain[idx][2] = {0,  200, 624, 720, 240, 120, 0}
idx=idx+1
--xengine14-------sound file L -sound file R -N?  - pitches  -dir -rev --power
Params[idx] = {backHighL, backHighR,                1,   667, 1335, -0.5, 0.1, 8000000, 1} Gain[idx]={}
Gain[idx][1] = {0, 66, 73,  81,  100}
Gain[idx][2] = {0, 0,  160, 800, 984}
idx=idx+1
--xturbine11-------sound file L -sound file R -N?  - pitches  -dir -rev --power
-- ilizaz: DISABLED - front1L/R.wav are not shipped, so this layer only fed
-- nil handles into setSampleGain/setSamplePitch/playSample every frame.
-- It was already inaudible; nothing changes by ear. front2 (below) already
-- covers the same N1 range. Re-enable only together with the missing WAVs.
-- Params[idx] = {front1L, front1R,                1,   500, 1551, 0.5, 0.8, 8000000, 0.3} Gain[idx]={}
-- Gain[idx][1] = {0, 13, 20,  24,  34,  40,  59}
-- Gain[idx][2] = {0, 32, 168, 768, 784, 184, 0}
-- idx=idx+1
--xturbine12-------sound file L -sound file R -N?  - pitches  -dir -rev --power
Params[idx] = {front2L, front2R,                1,   667, 1260, 0.5, 1, 8000000, 0.5} Gain[idx]={}
Gain[idx][1] = {0, 12, 30,  39,  50,  60, 73}
Gain[idx][2] = {0, 0,  144, 768, 792, 184, 0}
idx=idx+1
--xturbine13-------sound file L -sound file R -N?  - pitches  -dir -rev --power
Params[idx] = {front3L, front3R,                1,   1035, 1721, 0.5, 1, 8000000, 0.5} Gain[idx]={}
Gain[idx][1] = {33, 37, 50, 58,  78,  83,  96}
Gain[idx][2] = {0,  0,  24, 168, 784, 808, 224}
idx=idx+1
--xturbine14-------sound file L -sound file R -N?  - pitches  -dir -rev --power
Params[idx] = {front4L, front4R,                1,   891, 1533, 0.5, 1, 8000000, 0.5} Gain[idx]={}
Gain[idx][1] = {61, 77,  86,  100}
Gain[idx][2] = {0,  216, 824, 904}
idx=idx+1
--groan-------sound file L -sound file R -N?  - pitches  -dir -rev --power
Params[idx] = {groanL, groanR,            1,   900, 1100, 1.5, 0.8, 8000000, 1} Gain[idx]={}
Gain[idx][1] = {85,  90,  100}
Gain[idx][2] = {0,  150,  200}
idx=idx+1


eng_dir = {}
for i=1, #Params do
	eng_dir[i] = 0
	--------- basegain - pitch - gain
	Data[i] = {0,         0,       0}   
end	

NFTable={}
NFTable[1]={0, 33, 100}
NFTable[2]={0, 26, 100}

NFRTable={}
NFRTable[1]={0, 33, 100}
NFRTable[2]={0, 26, 70}
function update ()

	-- ilizaz: removed two dead debug lines that called setSampleGain() with a
	-- FILE PATH instead of a sample handle, every frame, and were overwritten
	-- by the real per-handle gain later in the same frame anyway.

	volume = 0.8
	LOC = LOCATION
		
	local FT=get(frame_time)
	local rev=get(reverse)
	
	local W=math.floor(-get(acfpitch)*3.141592/180*prec)/prec
	local U=math.floor(-get(acfroll)*3.141592/180*prec)/prec
	
	
	-- Camera and source direction
	local beta=get(view_hdg)
	local gamma=get(acf_hdg)
	
	if gamma<0 then gamma=360+gamma end
	local V=-math.floor(gamma*3.141592/180*prec)/prec
	
	local v=get(view)
	local e={get(N1[num]), get(N2[num])}
		
	-- Engine location	
	SHIFT={LOC[1]*math.cos(U)-LOC[3]*math.sin(U), LOC[2], LOC[3]*math.cos(U)+LOC[1]*math.sin(U)}	
	LOC=SHIFT
	SHIFT={LOC[1], LOC[2]*math.cos(W)-LOC[3]*math.sin(W), LOC[3]*math.cos(W)+LOC[2]*math.sin(W)}	
	LOC=SHIFT
	SHIFT={LOC[1]*math.cos(V)-LOC[2]*math.sin(V), LOC[2]*math.cos(V)+LOC[1]*math.sin(V), LOC[3]}
	
	--- Sound source position ---------------------------------------------
	local Ox=get(acfposX)+SHIFT[1]
	local Oy=get(acfposZ)+SHIFT[2]
	local Oz=get(acfposY)+SHIFT[3]

	--- Camera position ---------------------------------------------
	local X=get(viewX)
	local Y=get(viewZ)
	local Z=get(viewY)
	
	--- Distance
	cam_pos = {X - Ox, Y-Oy, Z-Oz}
	local DIS=(cam_pos[1])^2 + (cam_pos[2])^2 + (cam_pos[3])^2
	
	local lDIS=math.sqrt((X-get(acfposX))^2+(Y-get(acfposZ))^2+(Z-get(acfposY))^2)
	
	--- Doppler 
	if FT>0 then
				
		if get(view_type)==1020 then speed=((lDIS-DIS_old)/FT)/4000
		else speed=((lDIS-DIS_old)/FT)/40000 end
		
		if speed~=0 then
			-- ilizaz: clamp the camera speed before the Doppler formula.
			-- Above |speed| ~= 3.01 the term (1.27-0.14*speed^2) turns
			-- negative, math.exp() overflows and math.sqrt() is handed a
			-- negative argument -> doppler becomes NaN. It is never
			-- recomputed from a clean value, so it STAYS NaN: from that
			-- frame on every setSamplePitch()/setSampleGain() call feeds
			-- FMOD a NaN ("FMOD error 29") and the engine samples go
			-- silent for the rest of the flight. One camera jump was
			-- enough to trigger it.
			local s = math.max(-2.5, math.min(2.5, speed))
			local arg = 1-math.exp(-(s)^2*(1.27-0.14*s^2)/(1+0.14*s^2))
			if arg < 0 then arg = 0 end
			doppler = 1-0.8*math.abs(s)/s*math.sqrt(arg)
		end

		-- Last-resort guard: never let a non-finite or absurd value reach FMOD.
		-- (doppler ~= doppler is the NaN test in Lua)
		if doppler ~= doppler or doppler < 0.1 or doppler > 3 then doppler = 1 end
			
		pitchs=1000*doppler
		
		DIS_old=lDIS
	end
	
	--- Throttle ---------------------------------	
	for i=1,#Params do		
		Mp = Params[i][5]          -- pitch at max
		mp = Params[i][4]		   -- pitch at min
		if rev<0.01 then
			N = tarate(e[Params[i][3]], NFTable)  -- controler
		else
			N = tarate(e[Params[i][3]], NFTable)*(1-rev)+rev*tarate(e[Params[i][3]], NFRTable)  -- controler
		end
		Mb = Gain[i][1][#Gain[i][1]]  -- top
		mb = Gain[i][1][1]            -- bottom
				
		-- Gain		
		Data[i][1] = volume * tarate(N, Gain[i])			
			
		-- Pitch			
		Data[i][2] = (Mp - ((Mp-mp)/(Mb-mb)) * (Mb-N)) * doppler				
	
	end
	
	
	--- Camera ---------------------------------
	if (Ox-X)<0 then
		alpha = 180/3.141592*math.atan((Oy-Y)/(Ox-X))+270
	else
		alpha = 180/3.141592*math.atan((Oy-Y)/(Ox-X))+90
	end	
	
	if beta>alpha then 
		temp=(beta-alpha)/180-1
	else
		temp=-(alpha-beta)/180+1
	end
	
	if temp>0.5 then v_cor=1-temp
	elseif temp<-0.5 then v_cor=-temp-1
	else v_cor=temp
	end
	
	--- Engine direction ---------------------------------
	alphaP=math.mod(180+alpha, 360)
	
	if gamma>alphaP then
		temp1=(gamma-alphaP)/180-1
	else
		temp1=-(alphaP-gamma)/180+1
	end
	
	for i=1,#Params do
		if Params[i][6] > 0 then
			eng_dir[i] = (math.abs(temp1)+Params[i][6])/(1+Params[i][6])
		elseif Params[i][6] < 0 then
			eng_dir[i] = (1-math.abs(temp1)*(1-rev)-Params[i][6])/(1-Params[i][6])			
		end
	end	
	
	--- Cabin volume ---------------------------------
	-- Cockpit volume of the SASL positional engine sound.
	--   1.0  -> as loud as outside
	--   0.35 -> quiet bed under the FMOD cockpit engine sound  <-- current
	--   0    -> SASL fully silent inside; the cockpit engine sound then comes
	--           ONLY from FMOD (fmod/ssj-100.snd -> /Engine (2), /Engine (3)).
	-- Kept non-zero on purpose: if the FMOD interior bus stays inaudible the
	-- cockpit must not end up with no engine sound at all.
	inn_factor = 0.35;
	
	--- Vertical
	-- ilizaz: DIS is the SQUARED distance. If the camera sits exactly on the
	-- emitter (DIS==0) this was 0/0 -> NaN -> z_cor NaN -> gain NaN ->
	-- another "FMOD error 29". Floor the distance.
	local dist = math.sqrt(DIS)
	if dist < 0.05 then dist = 0.05 end
	zeta = -180/3.141592*math.sin((Oz-Z)/dist)
	z_cor=math.abs(zeta+W*180/3.141592)/45*v
	
	
	
	--- Sound Power ---------------------------------
	const=8000000
	for i=1, #Params do
		Data[i][3] = (Data[i][1]*(1-rev*Params[i][7])*math.exp(-DIS/Params[i][8]))*(1-z_cor*UD/2)*eng_dir[i]
	end
	

	--- Implement gain and pitch ---------------------------------	    
	-- (inn_factor is defined above: cabin volume multiplier)
	
	for i=1, #Params do
		-- vgain blends views: v=1 (external) -> full, v=0 (cabin) -> inn_factor
		vgain = v + inn_factor*(1-v)

		local gL = Data[i][3] * (1-LR*v_cor) * vgain
		local gR = Data[i][3] * (1+LR*v_cor) * vgain
		local pt = Data[i][2]

		-- ilizaz: final NaN/range filter. Anything non-finite reaching FMOD
		-- raises "FMOD error 29" and kills the sample, so scrub it here
		-- instead of trusting every upstream division.
		if gL ~= gL or gL < 0 then gL = 0 end
		if gR ~= gR or gR < 0 then gR = 0 end
		if pt ~= pt or pt <= 0 then pt = Params[i][4] end

		setSampleGain(Params[i][1],  gL)
		setSampleGain(Params[i][2],  gR)

		setSamplePitch(Params[i][1], pt)
		setSamplePitch(Params[i][2], pt)
	
	-- Play the samples
		if isSamplePlaying(Params[i][1]) == false and isSamplePlaying(Params[i][2]) == false then
			playSample(Params[i][1], 1)
			playSample(Params[i][2], 1)		
		end
	end
	

	
	if get(pause)==1 then 
		for i=1, #Params do
			stopSample(Params[i][1]) 
			stopSample(Params[i][2]) 
		end
		
		-- stopSample(ENGNsound_sl) 		-- stopSample(ENGNsound_sr) 
	end
	
	e_old = {e[1], e[2]}

	
	
	

	
end



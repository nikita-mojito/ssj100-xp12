defineProperty("pause", globalPropertyf("sim/time/paused"))
defineProperty("frame_time", globalPropertyf("frame_time"))
defineProperty("ZTS", globalPropertyf("sim/time/zulu_time_sec"))
defineProperty("view", globalPropertyf("sim/graphics/view/view_is_external"))
defineProperty("veh0", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh[0]"))

defineProperty("reverse", globalPropertyf("sim/cockpit2/annunciators/reverser_on[0]"))

defineProperty("COMP", globalPropertyf("screens/COMP"))
defineProperty("PA", globalPropertyf("screens/PA"))
defineProperty("LINE", globalPropertyf("screens/LINE"))

defineProperty("S11", globalPropertyf("sound/S11"))
defineProperty("S12", globalPropertyf("sound/S12"))
defineProperty("S13", globalPropertyf("sound/S13"))
defineProperty("S14", globalPropertyf("sound/S14"))
defineProperty("S15", globalPropertyf("sound/S15"))
defineProperty("S16", globalPropertyf("sound/S16"))
defineProperty("S17", globalPropertyf("sound/S17"))

defineProperty("S21", globalPropertyf("sound/S21"))
defineProperty("S22", globalPropertyf("sound/S22"))
defineProperty("S23", globalPropertyf("sound/S23"))
defineProperty("S24", globalPropertyf("sound/S24"))
defineProperty("S25", globalPropertyf("sound/S25"))
defineProperty("S26", globalPropertyf("sound/S26"))
defineProperty("S27", globalPropertyf("sound/S27"))
defineProperty("S28", globalPropertyf("sound/S28"))

defineProperty("S31", globalPropertyf("sound/S31"))
defineProperty("S32", globalPropertyf("sound/S32"))
defineProperty("S33", globalPropertyf("sound/S33"))
defineProperty("S34", globalPropertyf("sound/S34"))
defineProperty("S35", globalPropertyf("sound/S35"))
defineProperty("S36", globalPropertyf("sound/S36"))
defineProperty("S37", globalPropertyf("sound/S37"))

defineProperty("volume", globalPropertyf("volumeX"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

local applause = loadSample('sounds/PA/applause.wav')

local P11 = loadSample('sounds/PA/11welcomeonboard.wav')
local P12 = loadSample('sounds/PA/12allpsg_aboard.wav')
local P13 = loadSample('sounds/PA/13safetyaboard.wav')
local P14 = loadSample('sounds/PA/14preparetakeoff.wav')
local P15 = loadSample('sounds/PA/15climbingdevice.wav')
local P16 = loadSample('sounds/PA/16levelautobelt.wav')
local P17 = loadSample('sounds/PA/19aborttakeoff.wav')

local P21 = loadSample('sounds/PA/21servehotfood.wav')
local P22 = loadSample('sounds/PA/22playmovie.wav')
local P23 = loadSample('sounds/PA/23fastdescent.wav')
local P24 = loadSample('sounds/PA/24destcancelled.wav')
local P25 = loadSample('sounds/PA/25landclosest.wav')
local P26 = loadSample('sounds/PA/29fastenseatbelt.wav')
local P27 = loadSample('sounds/PA/29fastenwind.wav')
local P28 = loadSample('sounds/PA/29unfastenseatbelt.wav')

local P31 = loadSample('sounds/PA/31descentautobelt.wav')
local P32 = loadSample('sounds/PA/32descent.wav')
local P33 = loadSample('sounds/PA/33beforeland.wav')
local P34 = loadSample('sounds/PA/34aftland.wav')
local P35 = loadSample('sounds/PA/35unboarding.wav')
local P36 = loadSample('sounds/PA/36opendoors.wav')
local P37 = loadSample('sounds/PA/39abortlanding.wav')

local Ps={P11, P12, P13, P14, P15, P16, P17, P21, P22, P23, P24, P25, P26, P27, P28, P31, P32, P33, P34, P35, P36, P37}

local SM=100
local timer=100

function update()
	local v=get(view)
	local pa=get(PA)
	local line=get(LINE)
	local comp=get(COMP)
	
	local vl=get(volume)
	for i=1,22 do setSampleGain(Ps[i], 800*vl) end
	
	setSampleGain(applause, 700*(1-v))
	if get(reverse)==1 and get(veh0)>0 and timer==100 then timer=5 end
	if timer<=5 then timer=timer-get(frame_time) end
	if timer<0 then playSample(applause, 0) timer=90 end
	if get(veh0)==0 and timer==90 then timer=100 end
	
	
	
	if get(pause)==1 then setMasterGain(0)
	else setMasterGain(1000)
	end
	
	if comp==1 then
		if pa==0 then
			if line==0 then	set(S11, 1) P=P11 else set(S11, 0) end
			if line==1 then	set(S12, 1) P=P12 else set(S12, 0) end
			if line==2 then	set(S13, 1) P=P13 else set(S13, 0) end
			if line==3 then	set(S14, 1) P=P14 else set(S14, 0) end
			if line==4 then	set(S15, 1) P=P15 else set(S15, 0) end
			if line==5 then	set(S16, 1) P=P16 else set(S16, 0) end
			if line==6 then	set(S17, 1) P=P17 else set(S17, 0) end
		elseif pa==1 then
			if line==0 then	set(S21, 1) P=P21 else set(S21, 0) end
			if line==1 then	set(S22, 1) P=P22 else set(S22, 0) end
			if line==2 then	set(S23, 1) P=P23 else set(S23, 0) end
			if line==3 then	set(S24, 1) P=P24 else set(S24, 0) end
			if line==4 then	set(S25, 1) P=P25 else set(S25, 0) end
			if line==5 then	set(S26, 1) P=P26 else set(S26, 0) end
			if line==6 then	set(S27, 1) P=P27 else set(S27, 0) end
			if line==7 then	set(S28, 1) P=P28 else set(S28, 0) end
		elseif pa==2 then
			if line==0 then	set(S31, 1) P=P31 else set(S31, 0) end
			if line==1 then	set(S32, 1) P=P32 else set(S32, 0) end
			if line==2 then	set(S33, 1) P=P33 else set(S33, 0) end
			if line==3 then	set(S34, 1) P=P34 else set(S34, 0) end
			if line==4 then	set(S35, 1) P=P35 else set(S35, 0) end
			if line==5 then	set(S36, 1) P=P36 else set(S36, 0) end
			if line==6 then	set(S37, 1) P=P37 else set(S37, 0) end			
		end
		
		if isSamplePlaying(P11)==true then set(S11, 2) end
		if isSamplePlaying(P12)==true then set(S12, 2) end
		if isSamplePlaying(P13)==true then set(S13, 2) end
		if isSamplePlaying(P14)==true then set(S14, 2) end
		if isSamplePlaying(P15)==true then set(S15, 2) end
		if isSamplePlaying(P16)==true then set(S16, 2) end
		if isSamplePlaying(P17)==true then set(S17, 2) end
		if isSamplePlaying(P21)==true then set(S21, 2) end
		if isSamplePlaying(P22)==true then set(S22, 2) end
		if isSamplePlaying(P23)==true then set(S23, 2) end
		if isSamplePlaying(P24)==true then set(S24, 2) end
		if isSamplePlaying(P25)==true then set(S25, 2) end
		if isSamplePlaying(P26)==true then set(S26, 2) end
		if isSamplePlaying(P27)==true then set(S27, 2) end
		if isSamplePlaying(P28)==true then set(S28, 2) end
		if isSamplePlaying(P31)==true then set(S31, 2) end
		if isSamplePlaying(P32)==true then set(S32, 2) end
		if isSamplePlaying(P33)==true then set(S33, 2) end
		if isSamplePlaying(P34)==true then set(S34, 2) end
		if isSamplePlaying(P35)==true then set(S35, 2) end
		if isSamplePlaying(P36)==true then set(S36, 2) end
		if isSamplePlaying(P37)==true then set(S37, 2) end

	end
	
	
end

PLAY = findCommand("PLAY")
function PLAY_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(COMP)==1 then
			stopSample(P11) 
			stopSample(P12) 
			stopSample(P13) 
			stopSample(P14) 
			stopSample(P15) 
			stopSample(P16) 
			stopSample(P17) 
			stopSample(P21) 
			stopSample(P22) 
			stopSample(P23) 
			stopSample(P24) 
			stopSample(P25) 
			stopSample(P26) 
			stopSample(P27) 
			stopSample(P28) 
			stopSample(P31) 
			stopSample(P32) 
			stopSample(P33) 
			stopSample(P34) 
			stopSample(P35) 
			stopSample(P36) 
			stopSample(P37) 
			playSample(P, 0)			
		end
		
	end
return 0
end
registerCommandHandler(PLAY, 0, PLAY_handler)	






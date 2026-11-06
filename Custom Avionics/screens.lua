defineProperty("IBR1", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[1]"))
defineProperty("COMP", globalPropertyf("screens/COMP"))
defineProperty("PA", globalPropertyf("screens/PA"))
defineProperty("LINE", globalPropertyf("screens/LINE"))

defineProperty("mapson", globalPropertyf("misc/mapson"))
defineProperty("volume", globalPropertyf("volumeX"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))


local page=0
local line=0
local Lm=7

function update()
	
	local comp=get(COMP)
	local pa=get(PA)
	
	if comp==1 then 
		page=math.max(math.mod(page,3), 0)+3+math.min(math.mod(page,3), 0)
		if pa==0 then Lm=7 end
		if pa==1 then Lm=8 end
		if pa==2 then Lm=7 end
				
	elseif comp==2 then
		Lm=7
		
	elseif comp==3 then
		Lm=21
	end
	
	
	line=math.max(math.mod(line,Lm), 0)+Lm+math.min(math.mod(line,Lm), 0)
	
	set(LINE, line-Lm)
	set(PA, page-3)
	
	--set(dsp1, comp)
	--set(dsp2, page)
	
end

COMP1 = findCommand("COMP1")
function COMP1_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(COMP, 1)
		set(mapson, 0)
		line=0
		set(LINE, 0)
	end
return 0
end
registerCommandHandler(COMP1, 0, COMP1_handler)	

COMP2 = findCommand("COMP2")
function COMP2_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(COMP, 2)
		line=0
		set(mapson, 0)
	end
return 0
end
registerCommandHandler(COMP2, 0, COMP2_handler)	

COMP3 = findCommand("COMP3")
function COMP3_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(COMP, 3)
		line=0
		set(mapson, 0)
	end
return 0
end
registerCommandHandler(COMP3, 0, COMP3_handler)	

COMP4 = findCommand("COMP4")
function COMP4_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(COMP, 4)
		set(mapson, 0)
	end
return 0
end
registerCommandHandler(COMP4, 0, COMP4_handler)	

COMP5 = findCommand("COMP5")
function COMP5_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(COMP, 5)
		set(mapson, 0)
	end
return 0
end
registerCommandHandler(COMP5, 0, COMP5_handler)	

COMP6 = findCommand("COMP6")
function COMP6_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(COMP, 6)
		set(mapson, 0)
	end
return 0
end
registerCommandHandler(COMP6, 0, COMP6_handler)	

COMPup = findCommand("COMPup")
function COMPup_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(COMP, math.mod(get(COMP), 6)+1)
		set(mapson, 0)
	end
return 0
end
registerCommandHandler(COMPup, 0, COMPup_handler)	

COMPdn = findCommand("COMPdn")
function COMPdn_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		local a=get(COMP)-1
		if a>0 then a=math.mod(a,6)
		else a=6-a end
		set(COMP, a)
		set(mapson, 0)
	end
return 0
end
registerCommandHandler(COMPdn, 0, COMPdn_handler)	

RIGHT = findCommand("RIGHT")
function RIGHT_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(COMP)==1 then
			page=page+1 
			page=math.max(math.mod(page,3), 0)+3+math.min(math.mod(page,3), 0)
			set(PA, page-3)
			line=0
		end
	end
return 0
end
registerCommandHandler(RIGHT, 0, RIGHT_handler)	

LEFT = findCommand("LEFT")
function LEFT_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		if get(COMP)==1 then
			page=page-1
			page=math.max(math.mod(page,3), 0)+3+math.min(math.mod(page,3), 0)
			set(PA, page-3)
			line=0
		end
	end
return 0
end
registerCommandHandler(LEFT, 0, LEFT_handler)	

UP = findCommand("UP")
function UP_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		line=line-1
	end
return 0
end
registerCommandHandler(UP, 0, UP_handler)	

DOWN = findCommand("DOWN")
function DOWN_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		line=line+1
	end
return 0
end
registerCommandHandler(DOWN, 0, DOWN_handler)	

ENGAGE = findCommand("ENGAGE")
function ENGAGE_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	PLAY = findCommand("PLAY")
	LOAD = findCommand("LOAD")
	PUSHBACK = findCommand("PUSHBACK")
	if 0 == phase then
		if get(COMP)==1 then commandBegin(PLAY) 
		elseif get(COMP)==2 then commandBegin(LOAD) 
		elseif get(COMP)==3 then commandBegin(PUSHBACK) end
	end
return 0
end
registerCommandHandler(ENGAGE, 0, ENGAGE_handler)	

PLUS = findCommand("PLUS")
function PLUS_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	PLUS_fw = findCommand("PLUS_fw")
	PLUS_prep = findCommand("PLUS_prep")
	PLUS_pd = findCommand("PLUS_pd")
	PLUS_wl = findCommand("PLUS_wl")
	if 0 == phase then
		if get(COMP)==2 then commandBegin(PLUS_fw) 
		elseif get(COMP)==3 then commandBegin(PLUS_prep) 
		elseif get(COMP)==4 then commandBegin(PLUS_pd) 
		elseif get(COMP)==5 then commandBegin(PLUS_wl) 
		end				
	end
return 0
end
registerCommandHandler(PLUS , 0, PLUS_handler)	

MINUS = findCommand("MINUS")
function MINUS_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	MINUS_fw = findCommand("MINUS_fw")
	MINUS_prep = findCommand("MINUS_prep")
	MINUS_pd = findCommand("MINUS_pd")
	MINUS_wl = findCommand("MINUS_wl")
	if 0 == phase then
		if get(COMP)==2 then commandBegin(MINUS_fw) 
		elseif get(COMP)==3 then commandBegin(MINUS_prep) 
		elseif get(COMP)==4 then commandBegin(MINUS_pd) 
		elseif get(COMP)==5 then commandBegin(MINUS_wl) 
		end
	end
return 0
end
registerCommandHandler(MINUS , 0, MINUS_handler)	

PPLUS = findCommand("PPLUS")
function PPLUS_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	PPLUS_fw = findCommand("PPLUS_fw")
	PPLUS_prep = findCommand("PLUS_prep")
	PPLUS_pd = findCommand("PPLUS_pd")
	PPLUS_wl = findCommand("PPLUS_wl")
	if 0 == phase then
		if get(COMP)==2 then commandBegin(PPLUS_fw) 
		elseif get(COMP)==3 then commandBegin(PPLUS_prep) 
		elseif get(COMP)==4 then commandBegin(PPLUS_pd) 
		elseif get(COMP)==5 then commandBegin(PPLUS_wl) 		
		end				
	end
return 0
end
registerCommandHandler(PPLUS , 0, PPLUS_handler)	

MMINUS = findCommand("MMINUS")
function MMINUS_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	MMINUS_fw = findCommand("MMINUS_fw")
	MMINUS_prep = findCommand("MINUS_prep")
	MMINUS_pd = findCommand("MMINUS_pd")
	MMINUS_wl = findCommand("MMINUS_wl")
	if 0 == phase then
		if get(COMP)==2 then commandBegin(MMINUS_fw) 
		elseif get(COMP)==3 then commandBegin(MMINUS_prep) 
		elseif get(COMP)==4 then commandBegin(MMINUS_pd) 
		elseif get(COMP)==5 then commandBegin(MMINUS_wl) 
		end
	end
return 0
end
registerCommandHandler(MMINUS , 0, MMINUS_handler)	


----------------------

PPLUS_wl = findCommand("PPLUS_wl")
function PPLUS_wl_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
			set(volume, math.min(get(volume)+0.1, 1.3))
	end
return 0
end
registerCommandHandler(PPLUS_wl, 0, PPLUS_wl_handler)

MMINUS_wl = findCommand("MMINUS_wl")
function MMINUS_wl_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
			set(volume, math.max(get(volume)-0.1, 0))
	end
return 0
end
registerCommandHandler(MMINUS_wl, 0, MMINUS_wl_handler)


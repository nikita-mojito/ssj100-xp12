defineProperty("frame_time", globalPropertyf("frame_time"))
defineProperty("pause", globalPropertyf("sim/time/paused"))
defineProperty("gload", globalPropertyf("sim/flightmodel/forces/g_nrml"))
defineProperty("power", globalPropertyf("power")) -- is power on

defineProperty("view", globalPropertyf("sim/graphics/view/view_is_external"))
defineProperty("onground", globalPropertyf("sim/flightmodel/failures/onground_any"))
defineProperty("reverse", globalPropertyf("sim/cockpit/warnings/annunciators/reverser_on"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

defineProperty("X", globalPropertyf("sim/graphics/view/pilots_head_x"))
defineProperty("Y", globalPropertyf("sim/graphics/view/pilots_head_y"))
defineProperty("Z", globalPropertyf("sim/graphics/view/pilots_head_z"))
defineProperty("turbic", globalPropertyf("sim/weather/wind_turbulence_percent"))

defineProperty("wiper_speed", globalPropertyf("sim/cockpit2/switches/wiper_speed"))
defineProperty("wiper", globalPropertyf("misc/wiper"))
defineProperty("rain", globalPropertyf("sim/weather/rain_percent"))

defineProperty("mapson", globalPropertyf("misc/mapson"))
defineProperty("map1", globalPropertyf("misc/map1"))
defineProperty("map2", globalPropertyf("misc/map2"))
defineProperty("map3", globalPropertyf("misc/map3"))
defineProperty("map4", globalPropertyf("misc/map4"))
defineProperty("map5", globalPropertyf("misc/map5"))
defineProperty("map6", globalPropertyf("misc/map6"))
defineProperty("map7", globalPropertyf("misc/map7"))
defineProperty("map8", globalPropertyf("misc/map8"))
defineProperty("map9", globalPropertyf("misc/map9"))
defineProperty("map10", globalPropertyf("misc/map10"))
defineProperty("map11", globalPropertyf("misc/map11"))
defineProperty("map12", globalPropertyf("misc/map12"))
defineProperty("map13", globalPropertyf("misc/map13"))
defineProperty("map14", globalPropertyf("misc/map14"))
defineProperty("map15", globalPropertyf("misc/map15"))
local map={map1, map2, map3, map4, map5, map6, map7, map8, map9, map10, map11, map12, map13, map14, map15}

defineProperty("ins1", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[1]"))

defineProperty("throttle", globalPropertyf("misc/throttle"))
defineProperty("req", globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[0]"))

defineProperty("lock", globalPropertyf("door/lock"))
defineProperty("angle", globalPropertyf("door/angle"))

defineProperty("regime", globalPropertys("misc/regime"))
defineProperty("vol", globalPropertys("misc/volume"))
defineProperty("version", globalPropertys("misc/version"))
defineProperty("easy", globalPropertyf("easy"))

defineProperty("lock1", globalPropertyf("prep/lock1"))
defineProperty("lock2", globalPropertyf("prep/lock2"))
defineProperty("lock3", globalPropertyf("prep/lock3"))
defineProperty("lock4", globalPropertyf("prep/lock4"))
defineProperty("lock5", globalPropertyf("prep/lock5"))
defineProperty("lock6", globalPropertyf("prep/lock6"))
local lock={lock1, lock2, lock3, lock4, lock5, lock6}

defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed"))

defineProperty("chair1", globalPropertyf("animations/chair1"))
defineProperty("chair2", globalPropertyf("animations/chair2"))
defineProperty("blade1", globalPropertyf("animations/blade1"))
defineProperty("blade2", globalPropertyf("animations/blade2"))

defineProperty("volume", globalPropertyf("volumeX"))
--defineProperty("snow", globalPropertyf("misc/snow"))
--defineProperty("temperature", globalPropertyf("sim/weather/temperature_ambient_c"))




local m=0
timer=100
set(version, "v06.22 dev")
function update ()
	--set(blade1, 2) set(blade2 ,1)
	if get(easy)==1 then set(regime,"archade") else set(regime, "real") end

	local vl=math.floor(10*get(volume))/10
	if vl==1 then set(vol, "default")
	else
		set(vol, (vl-1)*10)
	end




	--if get(temperature)<0 then set(snow, 1) else set(snow, 0) end


	if get(chair1)>=1 then set(chair2, math.min(0.3, get(chair2))) end

	local FT=get(frame_time)
	--------- Retter

	local LOC={X,Y,Z}
	local tur=get(turbic)
	local G=math.abs(get(gload)-1)

	if (tur>0.05 or G>0.6) and get(pause)==0 and get(onground)==0 then set(LOC[2], get(LOC[2])+0.006*tur*(math.random()-0.5)) end

	--------- Wipers
	local w=get(wiper)
	if get(power)==1 then
		if w==2 then set(wiper_speed, 0)
		elseif w==3 then set(wiper_speed, 1)
		elseif w==4 then set(wiper_speed, 2)
		elseif w==4 and get(rain)>0.1 then set(wiper_speed, 1)
		elseif w==1 and get(rain)>0.1 and get(rain)<0.4 then set(wiper_speed, 1)
		elseif w==0 and get(rain)>0.4 then set(wiper_speed, 2)
		elseif w==0 or w==1 and get(rain)<0.1 then set(wiper_speed, 0)
		end
	end

	---------- Maps
	if get(mapson)==1 then
		for i=1,15 do if m==i then set(map[i], get(ins1)) else set(map[i], 0) end end
	end


	--- Throttle

	set(throttle, get(req)*(1-get(reverse))-get(req)*get(reverse))

	--- Door lock

	if get(lock)==1 then set(angle, 0) end


	-- Reverse
	REV=findCommand("sim/engines/thrust_reverse_hold")

	--if get(onground)==1 and get(reverse)==1 and timer==100 then timer=5
	--elseif get(onground)==1 and timer>0 and timer<100 then timer=timer-FT commandBegin(REV)
	--elseif get(reverse)==0 then timer=110 commanEND(REV) end


	--if timer<5 and timer>0 then commandBegin(REV) else commanEND(REV)end

--	set(dsp1, get(timer))
	--set(dsp2, get(reverse))

end

M1 = findCommand("misc/M1")
function M1_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=1
	end
return 0
end
registerCommandHandler(M1, 0, M1_handler)

M2 = findCommand("misc/M2")
function M2_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=2
	end
return 0
end
registerCommandHandler(M2, 0, M2_handler)

M3 = findCommand("misc/M3")
function M3_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=3
	end
return 0
end
registerCommandHandler(M3, 0, M3_handler)

M4 = findCommand("misc/M4")
function M4_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=4
	end
return 0
end
registerCommandHandler(M4, 0, M4_handler)

M5 = findCommand("misc/M5")
function M5_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=5
	end
return 0
end
registerCommandHandler(M5, 0, M5_handler)

M6 = findCommand("misc/M6")
function M6_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=6
	end
return 0
end
registerCommandHandler(M6, 0, M6_handler)

M7 = findCommand("misc/M7")
function M7_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=7
	end
return 0
end
registerCommandHandler(M7, 0, M7_handler)

M8 = findCommand("misc/M8")
function M8_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=8
	end
return 0
end
registerCommandHandler(M8, 0, M8_handler)

M9 = findCommand("misc/M9")
function M9_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=9
	end
return 0
end
registerCommandHandler(M9, 0, M9_handler)

M10 = findCommand("misc/M10")
function M10_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=10
	end
return 0
end
registerCommandHandler(M10, 0, M10_handler)

M11 = findCommand("misc/M11")
function M11_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=11
	end
return 0
end
registerCommandHandler(M11, 0, M11_handler)

M12 = findCommand("misc/M12")
function M12_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=12
	end
return 0
end
registerCommandHandler(M12, 0, M12_handler)

M13 = findCommand("misc/M13")
function M13_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=13
	end
return 0
end
registerCommandHandler(M13, 0, M13_handler)

M14 = findCommand("misc/M14")
function M14_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=14
	end
return 0
end
registerCommandHandler(M14, 0, M14_handler)

M15 = findCommand("misc/M15")
function M15_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(mapson, 1)
		m=15
	end
return 0
end
registerCommandHandler(M15, 0, M15_handler)

PLUS_wl = findCommand("PLUS_wl")
function PLUS_wl_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(easy, 1-get(easy))
		if get(easy)==0 and get(speed)<3 then for i=1,6 do set(lock[i], 1) end 	end
	end
return 0
end
registerCommandHandler(PLUS_wl, 0, PLUS_wl_handler)

MINUS_wl = findCommand("MINUS_wl")
function MINUS_wl_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		set(easy, 1-get(easy))
	end
return 0
end
registerCommandHandler(MINUS_wl, 0, MINUS_wl_handler)

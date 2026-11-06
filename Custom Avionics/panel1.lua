size = {600, 600}


local font1 = loadFont('font_2.fnt')

C={}
function draw()
	for i=1,15 do
		if get(dspc[i])=='r' then C={1,0,0} 
		elseif get(dspc[i])=='w' then C={1,1,1} 
		else C={0,1,0} end
		drawText(font1, 0, 30*16-30*i, get(dspd[i]),  C[1], C[2], C[3], 1.75)
	end


	
end
createProp("test/n1", "float", 0);
createProp("test/n2", "float", 0);

test = {globalPropertyf("test/n1"), globalPropertyf("test/n2")}
mem = globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[10]")

plus = findCommand("testPLUS")
minus = findCommand("testMINUS")
defineProperty("frame_time", globalPropertyf("frame_time")) -- frame time

timer=0
speed=0.2
function plus_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase  then
		set(test[1], get(test[1])+speed) 		
	elseif 1 == phase then
		if timer>0.5 then set(test[1], get(test[1])+speed) 	 end
		timer=timer+get(frame_time)
	elseif 2 == phase then
		timer=0	
	end
return 0
end
registerCommandHandler(plus, 0, plus_handler)	
function minus_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase  then
		set(test[1], get(test[1])-speed)
	elseif 1 == phase then
		if timer>0.5 then set(test[1], get(test[1])-speed) 	 end
		timer=timer+get(frame_time)
	elseif 2 == phase then
		timer=0	
	end			
return 0
end
registerCommandHandler(minus, 0, minus_handler)	

set(test[1], get(mem))
function update()
	set(test[1], math.max(0, get(test[1])))
	set(mem, get(test[1]))

	dsp(1, "n1:"..string.format('%d',get(test[1])).." n2:"..string.format('%d', get(test[2])))

end

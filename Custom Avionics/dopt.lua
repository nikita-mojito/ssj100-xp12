defineProperty("frame_time", globalPropertyf("frame_time")) 

defineProperty("X", globalPropertyf("sim/graphics/view/pilots_head_x")) 
defineProperty("Y", globalPropertyf("sim/graphics/view/pilots_head_y")) 
defineProperty("Z", globalPropertyf("sim/graphics/view/pilots_head_z")) 
defineProperty("psi", globalPropertyf("sim/graphics/view/pilots_head_psi")) 
defineProperty("theta", globalPropertyf("sim/graphics/view/pilots_head_the")) 

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

defineProperty("view", globalPropertyf("sim/graphics/view/view_is_external"))


defineProperty("rem0", globalPropertyf("3d/rem1"))
defineProperty("rem1", globalPropertyf("3d/rem1"))
defineProperty("rem2", globalPropertyf("3d/rem2"))
defineProperty("rem3", globalPropertyf("3d/rem3"))
defineProperty("rem4", globalPropertyf("3d/rem4"))
defineProperty("rem5", globalPropertyf("3d/rem5"))
local rem={rem1, rem0, rem2, rem3, rem4, rem5}


local C={X,Y,Z}


function update()
	local x=get(X) y=get(Y) z=get(Z) 
	local v=get(view)
	
	if v==0 and z<-9 and z>-11.34 and y<1.4 and y>-0.527 and x<0.88 and x>-0.88 then
		for i=1,6 do set(rem[i], 1) end
	elseif v==0 and z<10.55 and z>-11.34 and y<1.4 and y>-0.527 and x<0.88 and x>-0.88 then
		for i=2,5 do set(rem[i], 1) end set(rem[1], 0) set(rem[5], 0)
	else for i=1,6 do set(rem[i], 0) end
	end
	
	
	--set(dsp1, x)
	--set(dsp2, y)
	--set(dsp3, z)
	--set(dsp4, get(rem[5]))
	
	
	
end


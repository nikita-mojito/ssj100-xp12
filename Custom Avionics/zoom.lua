defineProperty("frame_time", globalPropertyf("frame_time")) 
defineProperty("frame_number", globalPropertyf("frame_number")) 

defineProperty("X", globalPropertyf("sim/graphics/view/pilots_head_x")) 
defineProperty("Y", globalPropertyf("sim/graphics/view/pilots_head_y")) 
defineProperty("Z", globalPropertyf("sim/graphics/view/pilots_head_z")) 
defineProperty("psi", globalPropertyf("sim/graphics/view/pilots_head_psi")) 
defineProperty("theta", globalPropertyf("sim/graphics/view/pilots_head_the")) 
defineProperty("FoV", globalPropertyf("sim/graphics/view/field_of_view_deg")) 

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))
defineProperty("dsp5", globalPropertyf("DSP5"))
defineProperty("dsp6", globalPropertyf("DSP6"))
defineProperty("dsp7", globalPropertyf("DSP7"))

defineProperty("DCT", globalPropertyf("zoom/DCT"))


local S={X,Y,Z,psi,theta, FoV}
local ThreeD=findCommand("sim/view/3d_cockpit")

local zoom=2
local flag=0
local s=20

local E={0,0,0,0,0,0}
local C={0,0,0,0,0,0}
						--set(FoV,65)
FoV_default = get(FoV)
FoV_old = FoV_default
OO={get(X),get(Y),get(Z),	180,	0, FoV_default}
func = 0
function update()
	if get(frame_number)<10 then
		OO={get(X),get(Y),get(Z),	180,	0, FoV_default}
	else
		if s==0 then s=20 end
		C={get(X),get(Y),get(Z),math.mod(get(psi)+180,360), get(theta), get(FoV)}
		
		DISTe=(get(X)-E[1])^2+(get(Y)-E[2])^2+(get(Z)-E[3])^2+(get(theta)-E[5])^2
		set(DCT, DISTe)
		
		
		if zoom==1 and DISTe>0.01 then
			for i=1,6 do
				C[i]=((s-1)*C[i]+E[i])/s			
			end
			for i=1,6 do if i~=4 then set(S[i], C[i]) else set(S[i],C[i]-180) end end		
		elseif zoom==1 and DISTe<0.01 then
			zoom=2
			E={0,0,0,0,0,0}
		end
		
		
		
		
		--set(FoV, 65)
		--set(X, 0)
		--set(theta, 0)
		--set(psi, 180-32)
		
		
		--set(dsp1, zoom)
		--set(dsp2, func)

		if math.abs(get(FoV)-FoV_old)>3 then FoV_default = get(FoV) OO[6]=FoV_default end
		
		
		FoV_old = get(FoV)
	end
	
	--print(get(OO[1]).." "..get(OO[2]))
		
end

ZOOM1 = findCommand("ZOOM1")
function ZOOM1_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then				
		E={-0.1238019540906,	0.28193828463554,	-11.354429244995,	9.8975591659546+180,	-15.144991874695, FoV_default}
		if get(DCT)>0.01 and func~=1 then
			zoom=1		
			func=1		
		else
			zoom=1		
			func=0		
			E=OO
		end	
	end
return 0
end
registerCommandHandler(ZOOM1, 0, ZOOM1_handler)	

ZOOM2 = findCommand("ZOOM2")
function ZOOM2_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
		E={-0.42778480052948,	0.29802143573761,	-11.314189910889, 180,	-15.777678489685, FoV_default}	
		if get(DCT)>0.01 and func~=2 then
			zoom=1
			func=2
		else
			zoom=1		
			func=0	
			E=OO		
		end
	end
return 0
end
registerCommandHandler(ZOOM2, 0, ZOOM2_handler)	

ZOOM3 = findCommand("ZOOM3")
function ZOOM3_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then		
		E={-0.67350971698761,	0.2974841594696,	-11.330948829651,	1.1589453220367+180,	-17.675750732422, FoV_default}
		if get(DCT)>0.01 and func~=3 then
			zoom=1
			func=3
		else
			zoom=1		
			func=0		
			E=OO		
		end
	end
return 0
end
registerCommandHandler(ZOOM3, 0, ZOOM3_handler)	

ZOOM4 = findCommand("ZOOM4")
function ZOOM4_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then				
		E={-0.46024805307388,	0.52120798826218,	-10.850881576538,	58.355751037598+180,	41.164318084717, FoV_default}
		if get(DCT)>0.01 and func~=4 then
			zoom=1
			func=4
		else
			zoom=1		
			func=0		
			E=OO		
		end	
	end
return 0
end
registerCommandHandler(ZOOM4, 0, ZOOM4_handler)	

ZOOM5 = findCommand("ZOOM5")
function ZOOM5_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then				
		E={-0.30309787392616,	0.35657727718353,	-11.237217903137,	19.50297164917+180,	-24.002634048462, FoV_default}
		if get(DCT)>0.01 and func~=5 then
			zoom=1
			func=5
		else
			zoom=1		
			func=0		
			E=OO
		end
	end
return 0
end
registerCommandHandler(ZOOM5, 0, ZOOM5_handler)	

ZOOM6 = findCommand("ZOOM6")
function ZOOM6_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then				
		E={-0.19288556277752,	0.40443494915962,	-11.265803337097,	1.6323026418686+180,	-53.422664642334, FoV_default}
		if get(DCT)>0.01 and func~=6 then
			zoom=1
			func=6
		else
			zoom=1		
			func=0		
			E=OO
		end
	end
return 0
end
registerCommandHandler(ZOOM6, 0, ZOOM6_handler)	

ZOOM7 = findCommand("ZOOM7")
function ZOOM7_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then		
		E={-0.1939559429884,	0.39053836464882,	-11.228240966797,	1.6323026418686+180,	-69.704566955566, FoV_default}
		if get(DCT)>0.01 and func~=7 then
			zoom=1
			func=7
		else
			zoom=1		
			func=0		
			E=OO
		end	
	end
return 0
end
registerCommandHandler(ZOOM7, 0, ZOOM7_handler)	

ZOOM8 = findCommand("ZOOM8")
function ZOOM8_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then		
		E={-0.263002, 0.47861564759, -11.20721244, 25.652654647+180, -5.9710011482, FoV_default}
		if get(DCT)>0.01 and func~=8 then
			zoom=1
			func=8
		else
			zoom=1		
			func=0		
			E=OO
		end
	end
return 0
end
registerCommandHandler(ZOOM8, 0, ZOOM8_handler)	

ZOOM10 = findCommand("ZOOM10")
function ZOOM10_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then		
		E=OO		
		if get(DCT)>0.01 then
			zoom=1
			func=0
		end	
	end
return 0
end
registerCommandHandler(ZOOM10, 0, ZOOM10_handler)	



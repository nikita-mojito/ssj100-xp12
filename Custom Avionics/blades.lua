defineProperty("ENGN1", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]"))
defineProperty("ENGN2", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))

defineProperty("frame_time", globalPropertyf("frame_time"))

defineProperty("angle1", globalPropertyf("blades/angle1"))
defineProperty("angle2", globalPropertyf("blades/angle2"))




local coef=11

function update()
	local FT=get(frame_time)
	local a1=get(angle1)
	local a2=get(angle2)
	local E1=get(ENGN1)
	local E2=get(ENGN2)
	
		
	if FT>0 then
		if E1<3 then 
			set(angle1, a1+5*E1/3)
		elseif E1<80 then
			set(angle1, a1+100+math.mod(E1,8)/10)
		else
			set(angle1, a1+100.14)
		end
		
				
	------------------------------------------
		if E2<3 then 
			set(angle2, a2+5*E2/3)
		elseif E2<80 then
			set(angle2, a2+100+math.mod(E2,8)/10)
		else
			set(angle2, a2+100.14)
		end
	
	end
	
end


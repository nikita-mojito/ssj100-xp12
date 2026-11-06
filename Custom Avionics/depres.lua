defineProperty("depres", globalPropertyf("sim/operation/failures/rel_depres_fast"))

defineProperty("door1", globalPropertyf("sim/cockpit2/switches/custom_slider_on[0]"))
defineProperty("door2", globalPropertyf("sim/cockpit2/switches/custom_slider_on[1]"))
defineProperty("door3", globalPropertyf("sim/cockpit2/switches/custom_slider_on[2]"))
defineProperty("door4", globalPropertyf("sim/cockpit2/switches/custom_slider_on[3]"))
defineProperty("door5", globalPropertyf("sim/cockpit2/switches/custom_slider_on[4]"))
defineProperty("door6", globalPropertyf("sim/cockpit2/switches/custom_slider_on[5]"))
--defineProperty("door7", globalPropertyf("sim/cockpit2/switches/custom_slider_on[6]"))
--defineProperty("door8", globalPropertyf("sim/cockpit2/switches/custom_slider_on[7]"))
--defineProperty("door9", globalPropertyf("sim/cockpit2/switches/custom_slider_on[8]"))
--defineProperty("door10", globalPropertyf("sim/cockpit2/switches/custom_slider_on[9]"))
--defineProperty("door11", globalPropertyf("sim/cockpit2/switches/custom_slider_on[10]"))
--defineProperty("door12", globalPropertyf("sim/cockpit2/switches/custom_slider_on[11]"))

function update()
	if get(door1)==1 or get(door2)==1 or get(door3)==1 or get(door4)==1 or get(door5)==1  or  get(door6)==1 
		then  set(depres, 6) else set(depres, 0) end
	
end










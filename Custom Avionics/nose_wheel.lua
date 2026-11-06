defineProperty("steering_status", globalPropertyf("xap/steering_status")) -- nose wheel status
defineProperty("steering_angle", globalPropertyf("xap/steering_angle")) -- nose wheel angle
defineProperty("rudder", globalPropertyf("sim/flightmodel/controls/ldruddef")) -- rudder
defineProperty("lockdown", globalPropertyf("sim/operation/failures/rel_lagear1")) -- failure
defineProperty("frame_time", globalPropertyf("frame_time")) -- frame time
defineProperty("auto_brake", globalPropertyf("sim/cockpit2/switches/auto_brake_level"))

defineProperty("wheel_angle1", globalPropertyf("sim/aircraft/gear/acf_nw_steerdeg1"))
defineProperty("wheel_angle2", globalPropertyf("sim/aircraft/gear/acf_nw_steerdeg2"))

defineProperty("auto1", globalPropertyf("gear/autoL"))
defineProperty("auto2", globalPropertyf("gear/autoR"))
defineProperty("auto3", globalPropertyf("gear/autoF"))
defineProperty("bauto2", globalPropertyf("but/gear/autoR"))

defineProperty("emer", globalPropertyf("gear/emer"))
defineProperty("emer_cover", globalPropertyf("gear/emer_cover"))

defineProperty("brake_temp1", globalPropertyf("brake_temp1"))
defineProperty("brake_temp2", globalPropertyf("brake_temp2"))
defineProperty("brake_temp3", globalPropertyf("brake_temp3"))

defineProperty("gear1", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[0]"))
defineProperty("gear2", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[2]"))
defineProperty("gear3", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[6]"))

defineProperty("brakeheat1", globalPropertyf("brakeheat1"))
defineProperty("brakeheat2", globalPropertyf("brakeheat2"))
defineProperty("brakeheat3", globalPropertyf("brakeheat3"))

defineProperty("coolant", globalPropertyf("gear/coolant"))

defineProperty("left_brake_fail", globalPropertyf("sim/operation/failures/rel_lbrakes"))
defineProperty("right_brake_fail", globalPropertyf("sim/operation/failures/rel_rbrakes"))

defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed"))
defineProperty("onground", globalPropertyf("sim/flightmodel/failures/onground_any"))
defineProperty("temp", globalPropertyf("sim/weather/temperature_ambient_c"))
defineProperty("RightB", globalPropertyf("sim/cockpit2/controls/right_brake_ratio"))
defineProperty("LeftB", globalPropertyf("sim/cockpit2/controls/left_brake_ratio"))
defineProperty("ParkB", globalPropertyf("sim/cockpit2/controls/parking_brake_ratio"))


defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

local deg1=45
local deg2=10
local flag=0
local S=0.003
local cover_old=0
function update()

	-- Auto Brake. auto_brake_level: 0 is RTO (Rejected Take-Off), 1 is off,
	-- 2..5 are increasing levels. auto1/gear/autoL is the MED button (info.lua) and
	-- it used to write 0, i.e. RTO - which X-Plane arms on the ground and fires at
	-- full brake pressure the moment the throttles come back. That is why selecting
	-- MED made the aircraft brake itself hard at idle instead of rolling. Map the
	-- three positions onto the normal levels instead and leave RTO unselectable.
	if get(auto1)==1 then set(auto_brake, 3)
	elseif get(auto3)==1 then set(auto_brake, 5) set(auto2, 0) set(bauto2, 0)
	elseif get(auto2)==1 then set(auto_brake, 2)
	else set(auto_brake, 1)
	end

	-- Front wheel steering

	if get(steering_status)==0 then
		set(wheel_angle1, deg2)
		set(wheel_angle2, deg2)

	else
		set(wheel_angle1, deg1)
		set(wheel_angle2, deg2)
		set(steering_angle, get(rudder)/2)
	end


	-- Gear emergiency pump

	if get(emer_cover)<0.2 and cover_old~=get(emer) then set(emer, cover_old) end
	cover_old=get(emer)

	if get(emer)==1 and flag==0 then
		set(gear1, 1)
		set(gear2, 1)
		set(gear3, 1)
		flag=1
	end



	-- heat logic
	local c=0.8

	local BT1=get(brake_temp1)
	local BT2=get(brake_temp2)
	local BT3=get(brake_temp3)


	local FT=get(frame_time)

	local OT=get(temp)
	local PB=get(ParkB)
	local LB=get(LeftB)
	local RB=get(RightB)
	local gr=get(onground)

	BT1=BT1+S*FT*(OT-BT1)+PB*c*FT*get(speed)*gr
	BT2=BT2+S*FT*(OT-BT2)+(PB+LB)*c*FT*get(speed)*gr
	BT3=BT3+S*FT*(OT-BT3)+(PB+RB)*c*FT*get(speed)*gr


	if get(coolant)==1 then
		if BT1> OT then BT1=BT1+50*S*FT*(OT-BT1) end
		if BT2> OT then BT2=BT2+50*S*FT*(OT-BT2) end
		if BT3> OT then BT3=BT3+50*S*FT*(OT-BT3) end
	end



	set(brake_temp1, BT1)
	set(brake_temp2, BT2)
	set(brake_temp3, BT3)



	-- warning logic

	if BT1>700 then	set(brakeheat1, 2)
	elseif BT1>232 then set(brakeheat1, 1)
	else set(brakeheat1, 0)
	end

	if BT2>700 then	set(brakeheat2, 2)
	elseif BT2>232 then set(brakeheat2, 1)
	else set(brakeheat2, 0)
	end

	if BT3>700 then	set(brakeheat3, 2)
	elseif BT3>232 then set(brakeheat3, 1)
	else set(brakeheat3, 0)
	end





	-- Failures

	if BT2>750 then set(left_brake_fail, 6)
	elseif BT2>550 then set(LeftB, math.min(LB, 0.1))
	elseif BT2>232 then set(LeftB, math.min(LB, 0.3))
	end

	if BT1>800 or BT2>800 or BT3> 800 then set(ParkB, math.min(PB, 0.1))
	elseif  BT1>600 or BT2>600 or BT3> 600 then set(ParkB, math.min(PB, 0.3))
	elseif  BT1>450 or BT2>450 or BT3> 450 then set(ParkB, math.min(PB, 0.5))
	end

	if BT3>750 then set(right_brake_fail, 6)
	elseif BT3>550 then set(RightB, math.min(RB, 0.1))
	elseif BT3>232 then set(RightB, math.min(RB, 0.3))
	end
end

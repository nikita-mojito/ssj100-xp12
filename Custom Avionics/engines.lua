defineProperty("frame_time", globalPropertyf("frame_time")) -- frame time

defineProperty("apu", globalPropertyf("sim/cockpit2/electrical/APU_running"))
defineProperty("gpu", globalPropertyf("sim/cockpit/electrical/gpu_on"))

defineProperty("tank1", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[0]")) 
defineProperty("tank2", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[1]")) 
defineProperty("tank3", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[2]")) 

defineProperty("pump1", globalPropertyf("pump1")) 
defineProperty("pump2", globalPropertyf("pump2")) 
defineProperty("pump3", globalPropertyf("pump3")) 

defineProperty("ENGNcold0", globalPropertyf("ENGNcold0")) 
defineProperty("ENGNcold1", globalPropertyf("ENGNcold1")) 
defineProperty("ENGNcold2", globalPropertyf("ENGNcold3")) 
defineProperty("ENGNcold3", globalPropertyf("ENGNcold4")) 

defineProperty("mix0", globalPropertyf("sim/flightmodel/engine/ENGN_mixt[0]")) 
defineProperty("mix1", globalPropertyf("sim/flightmodel/engine/ENGN_mixt[1]")) 
defineProperty("mix2", globalPropertyf("sim/flightmodel/engine/ENGN_mixt[2]")) 
defineProperty("mix3", globalPropertyf("sim/flightmodel/engine/ENGN_mixt[3]")) 

defineProperty("N10", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]")) 
defineProperty("N11", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]")) 
defineProperty("N12", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[2]")) 
defineProperty("N13", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[3]")) 

defineProperty("fail0", globalPropertyf("sim/operation/failures/rel_fuelfl0")) 
defineProperty("fail1", globalPropertyf("sim/operation/failures/rel_fuelfl1")) 
defineProperty("fail2", globalPropertyf("sim/operation/failures/rel_fuelfl2")) 
defineProperty("fail3", globalPropertyf("sim/operation/failures/rel_fuelfl3")) 

defineProperty("prim0", globalPropertyf("sim/cockpit2/engine/actuators/primer_on[0]")) 
defineProperty("prim1", globalPropertyf("sim/cockpit2/engine/actuators/primer_on[1]")) 
defineProperty("prim2", globalPropertyf("sim/cockpit2/engine/actuators/primer_on[2]")) 
defineProperty("prim3", globalPropertyf("sim/cockpit2/engine/actuators/primer_on[3]")) 

defineProperty("oil_temp0", globalPropertyf("sim/flightmodel/engine/ENGN_oil_temp[0]")) 
defineProperty("oil_temp1", globalPropertyf("sim/flightmodel/engine/ENGN_oil_temp[1]")) 
defineProperty("oil_temp2", globalPropertyf("sim/flightmodel/engine/ENGN_oil_temp[2]")) 
defineProperty("oil_temp3", globalPropertyf("sim/flightmodel/engine/ENGN_oil_temp[3]")) 

defineProperty("temp", globalPropertyf("sim/weather/temperature_ambient_c"))

defineProperty("ON0", globalPropertyf("sim/flightmodel2/engines/engine_is_burning_fuel[0]"))
defineProperty("ON1", globalPropertyf("sim/flightmodel2/engines/engine_is_burning_fuel[1]"))
defineProperty("ON2", globalPropertyf("sim/flightmodel2/engines/engine_is_burning_fuel[2]"))
defineProperty("ON3", globalPropertyf("sim/flightmodel2/engines/engine_is_burning_fuel[3]"))

defineProperty("ign0", globalPropertyf("sim/cockpit/engine/igniters_on[0]"))
defineProperty("ign1", globalPropertyf("sim/cockpit/engine/igniters_on[1]"))
defineProperty("ign2", globalPropertyf("sim/cockpit/engine/igniters_on[2]"))
defineProperty("ign3", globalPropertyf("sim/cockpit/engine/igniters_on[3]"))

defineProperty("fire0", globalPropertyf("sim/operation/failures/rel_engfir0")) -- egnine 1 fire
defineProperty("fire1", globalPropertyf("sim/operation/failures/rel_engfir1")) -- engine 2 fire
defineProperty("fire2", globalPropertyf("sim/operation/failures/rel_engfir2")) -- egnine 1 fire
defineProperty("fire3", globalPropertyf("sim/operation/failures/rel_engfir3")) -- engine 2 fire

defineProperty("failX0", globalPropertyf("sim/operation/failures/rel_engfai0")) -- engine fail
defineProperty("failX1", globalPropertyf("sim/operation/failures/rel_engfai1")) -- engine fail
defineProperty("failX2", globalPropertyf("sim/operation/failures/rel_engfai2")) -- engine fail
defineProperty("failX3", globalPropertyf("sim/operation/failures/rel_engfai3")) -- engine fail




local R0=0 R1=0 R2=0 R3=0
local S=0.6
local Q=6
local W=0.01
local flag0=0 flag1=0 flag2=0 flag3=0 

function update()
	
	local FT=get(frame_time)
	local T=get(temp)
	local P0=get(prim0) P1=get(prim1) P2=get(prim2) P3=get(prim3) 
	local on0=get(ON0) on1=get(ON1) on2=get(ON2) on3=get(ON3)
	local oil0=get(oil_temp0) oil1=get(oil_temp1) oil2=get(oil_temp2) oil3=get(oil_temp3)
	
	set(tank1, get(pump1))
	set(tank2, get(pump2))
	set(tank3, get(pump3))
	
	if get(apu)+get(gpu)==0 then P0=0 P1=0 P2=0 P3=0 end
	
	if P0==1 then set(oil_temp0, oil0+FT*S/244) 
	elseif on0==0 then	set(oil_temp0, oil0+(T-oil0*244)/244*FT*W) 
	end
	
	if oil0<0.32 then R0=0 else R0=1+on0 end	
	
		
	--------------------------------------------------------
	
	if P1==1 then set(oil_temp1, oil1+FT*S/244) 
	elseif on1==0 then	set(oil_temp1, oil1+(T-oil1*244)/244*FT*W) 
	end
	
	if oil1<0.32 then R1=0 else R1=1+on1 end	
	
	--------------------------------------------------------
	
	if P2==1 then set(oil_temp2, oil2+FT*S/244) 
	elseif on2==0 then	set(oil_temp2, oil2+(T-oil2*244)/244*FT*W) 
	end
	
	if oil2<0.32 then R2=0 else R2=1+on2 end	
	
	--------------------------------------------------------
	
	if P3==1 then set(oil_temp3, oil3+FT*S/244) 
	elseif on3==0 then	set(oil_temp3, oil3+(T-oil3*244)/244*FT*W) 
	end
	
	if oil3<0.32 then R3=0 else R3=1+on3 end	
	
	--------------------------------------------------------
	
	set(ENGNcold0, R0)
	set(ENGNcold1, R1)
	set(ENGNcold2, R2)
	set(ENGNcold3, R3)
	
	if on0==0 and get(ign0)==0 then set(mix0, math.min(get(mix0),0.2)) end
	if on1==0 and get(ign1)==0 then set(mix1, math.min(get(mix1),0.2)) end
	if on2==0 and get(ign2)==0 then set(mix2, math.min(get(mix2),0.2)) end
	if on3==0 and get(ign3)==0 then set(mix3, math.min(get(mix3),0.2)) end
	
	------------- Failures
	
	if get(N10)>70 and R0==0 then set(fail0, 6) flag0=math.random() end
	if get(N11)>70 and R1==0 then set(fail1, 6) flag1=math.random() end
	if get(N12)>70 and R2==0 then set(fail2, 6) flag2=math.random() end
	if get(N13)>70 and R3==0 then set(fail3, 6) flag3=math.random() end
	 
	if oil0>1.1 then set(fire0, 6) end
	if oil1>1.1 then set(fire1, 6) end
	if oil2>1.1 then set(fire2, 6) end
	if oil3>1.1 then set(fire3, 6) end
	
	if get(N10>95) and flag0>0.7 then set(failX0, 6) end
	if get(N11>95) and flag1>0.7 then set(failX0, 6) end
	if get(N12>95) and flag2>0.7 then set(failX0, 6) end
	if get(N13>95) and flag3>0.7 then set(failX0, 6) end
end



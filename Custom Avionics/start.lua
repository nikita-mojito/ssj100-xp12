defineProperty("time_p", globalPropertyf("sim/time/total_flight_time_sec"))
defineProperty("ENGN", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("ENGN2", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]"))
defineProperty("startupRunning", globalPropertyi("sim/operation/prefs/startup_running"))
defineProperty("flight_time", globalPropertyf("flight_time")) -- flight time
defineProperty("wiper_speed", globalPropertyf("sim/cockpit2/switches/wiper_speed"))
defineProperty("auto_reverse", globalPropertyf("sim/cockpit2/switches/auto_reverse_on"))
defineProperty("rem", globalPropertyf("gpu/remove")) 
defineProperty("load", globalPropertyf("WF/LOAD")) 
defineProperty("APU", globalPropertyf("sim/cockpit/engine/APU_switch")) 
defineProperty("apu_N1", globalPropertyf("sim/cockpit/engine/APU_N1"))
defineProperty("avionics", globalPropertyf("sim/cockpit2/switches/avionics_power_on")) 
defineProperty("rmpLeftSwitch", globalPropertyf("radio/left/switch")) -- 0 = OFF; 1 = ON.
defineProperty("bleed", globalPropertyf("sim/cockpit/pressure/bleed_air_mode")) -- bleed air mode
defineProperty("apuW", globalPropertyf("apu/sw"))
defineProperty("starter", globalPropertyf("eng/starter")) 
defineProperty("frame_time", globalPropertyf("frame_time")) 

defineProperty("left_brake_fail", globalPropertyf("sim/operation/failures/rel_lbrakes"))
defineProperty("right_brake_fail", globalPropertyf("sim/operation/failures/rel_rbrakes"))
defineProperty("lockdown", globalPropertyf("sim/operation/failures/rel_lagear1")) -- failure

defineProperty("fuelC", globalPropertyf("sim/flightmodel/weight/m_fuel[0]"))
defineProperty("fuelR", globalPropertyf("sim/flightmodel/weight/m_fuel[1]"))
defineProperty("fuelL", globalPropertyf("sim/flightmodel/weight/m_fuel[2]"))
defineProperty("fuelLt", globalPropertyf("sim/flightmodel/weight/m_fuel[3]"))
defineProperty("fuelRt", globalPropertyf("sim/flightmodel/weight/m_fuel[4]"))
defineProperty("fuelTOT", globalPropertyf("sim/flightmodel/weight/m_fuel_total"))

defineProperty("startF", globalPropertyf("fuel/start"))

defineProperty("cross", globalPropertyf("fuel/cross"))

FADEC1 = findCommand("sim/fadec/fadec_1_off")
FADEC2 = findCommand("sim/fadec/fadec_2_off")
FADEC3 = findCommand("sim/fadec/fadec_3_off")
FADEC4 = findCommand("sim/fadec/fadec_4_off")

defineProperty("fuelC", globalPropertyf("sim/flightmodel/weight/m_fuel[0]"))
defineProperty("fuelR", globalPropertyf("sim/flightmodel/weight/m_fuel[1]"))
defineProperty("fuelL", globalPropertyf("sim/flightmodel/weight/m_fuel[2]"))
defineProperty("cargo", globalPropertyf("sim/flightmodel/weight/m_fixed"))

defineProperty("pumpC", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[0]"))
defineProperty("pumpR", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[1]"))
defineProperty("pumpL", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[2]"))
defineProperty("pumpLt", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[3]"))
defineProperty("pumpRt", globalPropertyf("sim/cockpit2/fuel/fuel_tank_pump_on[4]"))
defineProperty("R1", globalPropertyf("fuel/butR1"))
defineProperty("R2", globalPropertyf("fuel/butR2"))
defineProperty("L1", globalPropertyf("fuel/butL1"))
defineProperty("L2", globalPropertyf("fuel/butL2"))
defineProperty("pLt", globalPropertyf("fuel/pumpLt"))
defineProperty("pRt", globalPropertyf("fuel/pumpRt"))

defineProperty("jettison", globalPropertyf("sim/cockpit2/switches/dump_fuel"))

defineProperty("airL", globalPropertyf("temp/airL"))
defineProperty("airR", globalPropertyf("temp/airR"))
defineProperty("airLButton", globalPropertyf("but/temp/airL"))
defineProperty("airRButton", globalPropertyf("but/temp/airR"))
defineProperty("airG", globalPropertyf("temp/airG"))
defineProperty("airbleed", globalPropertyf("air/bleed"))
defineProperty("recirc", globalPropertyf("air/recirc")) -- 0 = OFF; 1 = ON.
defineProperty("heater", globalPropertyf("temp/heater"))

defineProperty("temp_act0", globalPropertyf("temp/act0"))
defineProperty("temp_act1", globalPropertyf("temp/act1"))
defineProperty("temp_act2", globalPropertyf("temp/act2"))
defineProperty("temp_act3", globalPropertyf("temp/act3"))
defineProperty("temp_avio", globalPropertyf("temp/avio"))

defineProperty("auto_alt", globalPropertyf("air/auto_alt")) 
defineProperty("auto_vvi", globalPropertyf("air/auto_vvi"))
defineProperty("cabPressureMode", globalPropertyf("man1")) -- 1 = AUTO/blank; 0 = MAN
defineProperty("inverter", globalPropertyf("sim/cockpit2/electrical/inverter_on[0]"))
defineProperty("irs1", globalPropertyf("irs1"))
defineProperty("irs2", globalPropertyf("irs2"))
defineProperty("irs3", globalPropertyf("irs3"))
defineProperty("adr1", globalPropertyf("adr1"))
defineProperty("adr2", globalPropertyf("adr2"))
defineProperty("adr3", globalPropertyf("adr3"))
defineProperty("cabin_alt", globalPropertyf("sim/cockpit2/pressurization/actuators/cabin_altitude_ft")) 
defineProperty("cabin_vvi", globalPropertyf("sim/cockpit2/pressurization/actuators/cabin_vvi_fpm")) 

defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed")) 
defineProperty("FBW", globalPropertyf("FBW"))

defineProperty("lock1", globalPropertyf("prep/lock1")) 
defineProperty("lock2", globalPropertyf("prep/lock2")) 
defineProperty("lock3", globalPropertyf("prep/lock3")) 
defineProperty("lock4", globalPropertyf("prep/lock4")) 
defineProperty("lock5", globalPropertyf("prep/lock5")) 
defineProperty("lock6", globalPropertyf("prep/lock6")) 
local lock={lock1, lock2, lock3, lock4, lock5, lock6}

defineProperty("ext0", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[0]"))
defineProperty("ext1", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[1]"))
defineProperty("ext2", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[2]"))
defineProperty("ext3", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[3]"))
defineProperty("ext4", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[4]"))

local ext={ext0, ext1, ext2, ext3, ext4}

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

defineProperty("easy", globalPropertyf("easy"))

defineProperty("squid0", globalPropertyf("fire/squid0"))
defineProperty("squid1", globalPropertyf("fire/squid1"))
defineProperty("squid2", globalPropertyf("fire/squid2"))

local squid={squid0, squid1, squid2}

defineProperty("sys1", globalPropertyf("hyd/sys1"))
defineProperty("sys2", globalPropertyf("hyd/sys2"))
defineProperty("sys3", globalPropertyf("hyd/sys3"))
defineProperty("sys4", globalPropertyf("hyd/sys4"))

local hyd={sys1, sys2, sys3, sys4}

defineProperty("e3",globalPropertyf("elec/bat1"))
defineProperty("e4",globalPropertyf("elec/bat2"))
defineProperty("e5",globalPropertyf("elec/bat3"))
defineProperty("e6",globalPropertyf("elec/bat4"))
defineProperty("e7",globalPropertyf("elec/genL"))
defineProperty("e8",globalPropertyf("elec/genR"))
defineProperty("genA",globalPropertyf("elec/genA"))
defineProperty("extconnect",globalPropertyf("elec/ext"))
defineProperty("e10",globalPropertyf("elec/galley"))
defineProperty("e11",globalPropertyf("elec/ext"))


local elec={e3, e4, e5, e6, e7, e8, e10, e11}

defineProperty("override", globalPropertyf("sim/operation/override/override_throttles")) 
defineProperty("FF", globalPropertyf("sim/flightmodel/engine/ENGN_FF_[0]")) 

defineProperty("parkbrake", globalPropertyf("sim/flightmodel/controls/parkbrake")) 

defineProperty("wingR", globalPropertyf("sim/operation/failures/rel_hstbR"))
defineProperty("wingL", globalPropertyf("sim/operation/failures/rel_hstbL"))

defineProperty("total", globalPropertyf("sim/flightmodel/weight/m_total"))

defineProperty("fan1", globalPropertyf("xap/fan_handle0"))
defineProperty("fan2", globalPropertyf("xap/fan_handle1"))
defineProperty("fan3", globalPropertyf("xap/fan_handle2"))
defineProperty("fan4", globalPropertyf("xap/fan_handle3"))
local fan={fan1, fan2, fan3, fan4}

-- ANTI ICE rotary selectors: 0 = OFF, 1 = AUTO, 2 = ON.
local ANTI_ICE_COLD_DEFAULT = 1
local ANTI_ICE_HOT_DEFAULT = 1
local antiIceSelectors = {
    {globalPropertyf("ice/wing"), globalPropertyf("but/ice/wing")},
    {globalPropertyf("ice/ignite0"), globalPropertyf("but/ice/ignite0")},
    {globalPropertyf("ice/ignite1"), globalPropertyf("but/ice/ignite1")}
}



local flag=0
-- Apply startup choices once, not every frame of the first second.
-- Other components use the epoch when X-Plane restarts the same flight.
local startupEpoch = createGlobalPropertyf("startup/state_epoch", 0)
local startupHot = createGlobalPropertyf("startup/engines_running", 0)
local startupApplied = false
local previousFlightTime = nil
local flag1=0
local rr=0
local flag2=0
function update()
	
    -- ON starup
	local e=get(ENGN)
	local t=get(flight_time)
	local nativeFlightTime = get(time_p)
	if previousFlightTime and previousFlightTime > 2 and nativeFlightTime < 0.5 then
		startupApplied = false
	end
	previousFlightTime = nativeFlightTime
	local applyStartup = not startupApplied
	local hotStart = get(startupRunning) == 1 or e > 5 or get(ENGN2) > 5
	if applyStartup then
		startupApplied = true
		set(startupHot, hotStart and 1 or 0)
		set(startupEpoch, get(startupEpoch) + 1)
		set(inverter, 1)
		-- The overhead MODE control uses man1, independently of air/auto_alt and air/auto_vvi.
		-- Select AUTO once at startup; subsequent pilot selections are preserved.
		set(cabPressureMode, 1)
		set(recirc, hotStart and 1 or 0) -- Apply once; retain subsequent manual selection.
		-- Mechanical selectors retain their position with electrical power OFF.
		local antiIcePosition = hotStart and ANTI_ICE_HOT_DEFAULT or ANTI_ICE_COLD_DEFAULT
		for i = 1, #antiIceSelectors do
			set(antiIceSelectors[i][1], antiIcePosition)
			set(antiIceSelectors[i][2], antiIcePosition)
		end
		-- IRS and ADS are selected ON once for both startup presets.
		-- Existing buttonOFF images: 0 = ON/blank, 1 = OFF.
		set(irs1, 0)
		set(irs2, 0)
		set(irs3, 0)
		set(adr1, 0) set(adr2, 0) set(adr3, 0)
	end
	
	
	if applyStartup and not hotStart then
--		commandBegin(FADEC1) commandBegin(FADEC2) commandBegin(FADEC3)	commandBegin(FADEC4)
		
		set(wingL, 0) set(wingR, 0)
		for i=1,5 do set(ext[i], 0) end
		for i=1,8 do set(elec[i], 1) end
		set(e7, 1) set(e8, 1) -- Cold-and-dark: GEN L/R selected OFF; 1 = OFF.
		set(extconnect, 0) set(genA, 0)
		set(load, 0)
		for i=1,3 do set(squid[i], 0) end
		for i=1,4 do set(hyd[i], 1) end
		set(lock1, 0)
		set(lock2, 0)
		set(lock3, 0)
		set(lock4, 1)
		set(lock5, 0)
		set(lock6, 0)
		set(override, 0)
		set(fuelC, 2000*0.4)
		set(fuelL, 2000*0.225)
		set(fuelR, 2000*0.225)
		set(fuelLt, 2000*0.075)
		set(fuelRt, 2000*0.075)
		set(cargo, 0)
		set(auto_reverse, 0)
		set(rem, 0)
		set(APU, 0) set(apu_N1, 0)
		set(avionics, 0)
		set(left_brake_fail, 0)
		set(right_brake_fail, 0)
		set(lockdown, 0)
		set(load, 0)
		set(apuW, 0)
		set(starter, 0)
		
		set(pumpC, 0)
		set(pumpR, 0)
		set(pumpL, 0)
		set(pumpRt, 0)
		set(pumpLt, 0)
		set(cross, 0)
		set(R1, 0)
		set(R2, 0)
		set(L1, 0)
		set(L2, 0)
		set(pLt, 0)
		set(pRt, 0)
		set(jettison, 0)
		
		set(airL, 1)
		set(airR, 1)
		set(airG, 0)
		set(airbleed, 0)
		set(heater, 1)
		set(temp_act0, 20) set(temp_act1, 20) set(temp_act2, 20) set(temp_act3, 20)  set(temp_avio, 30) 
		
		
		
		set(cabin_alt, 0) set(cabin_vvi, 0)
		set(auto_alt, 0) set(auto_vvi, 0) 
		
		set(bleed, 0)
		flag1=1
		set(FF,0)
		
		set(parkbrake,1)
		set(FBW,1)
	end
		
	if t>0.5 and t<1.5 then set(auto_reverse, 1) end
		
		--else commandEnd(FADEC1) commandEnd(FADEC2) commandEnd(FADEC3) commandEnd(FADEC4) 
	if applyStartup and hotStart then
		-- A running aircraft starts with electrical controls available.
		set(avionics, 1)
		set(rmpLeftSwitch, 1) -- Engines-running startup only; retain subsequent manual selection.
	
		set(wingL, 0) set(wingR, 0)
		for i=1,5 do set(ext[i], 0) end
		for i=1,6 do set(lock[i], 0) end
		for i=1,3 do set(squid[i], 0) end
		for i=1,4 do set(hyd[i], 1) end
		for i=1,7 do set(elec[i], 0) end
		-- Hot start: all three IRS and ADR/ADS switches are ON.
		set(irs1, 0) set(irs2, 0) set(irs3, 0)
		set(adr1, 0) set(adr2, 0) set(adr3, 0)
		set(override, 0)
		set(auto_reverse, 0)
		set(rem, 1)
		set(load, 1.5)
		set(APU, 0)
		set(left_brake_fail, 0)
		set(right_brake_fail, 0)
		set(lockdown, 0)
		set(apuW, 0)
		set(starter, 0)
	
		set(cross, 0)
		
		set(apu_N1, 0)
		set(startF, get(fuelTOT))
		
		set(pumpC, 1)
		set(pumpR, 1)
		set(pumpL, 1)
		set(pumpRt, 0)
		set(pumpLt, 0)
		set(R1, 1)
		set(R2, 1)
		set(L1, 1)
		set(L2, 1)
		set(pLt, 0)
		set(pRt, 0)
		set(bleed, 2)
				
		set(airL, 0)
		set(airR, 0)
		-- 0 = ON/blank. Synchronize both buttons once for this hot startup.
		set(airLButton, 0)
		set(airRButton, 0)
		set(airG, 0)
		set(airbleed, 0)
		set(heater, 0)
		set(temp_act0, 20) set(temp_act1, 20) set(temp_act2, 20) set(temp_act3, 20) set(temp_avio, 90) 
		
		set(jettison, 0)
		
		set(auto_alt, 1) set(auto_vvi, 1) 
		
		
		-----------------------
		--local w=2000
		--set(fuelC, w*0.4)
		--set(fuelL, w*0.225)
		--set(fuelR, w*0.225)
		--set(fuelLt, w*0.075)
		--set(fuelRt, w*0.075)
		--set(cargo, 0)
		
		set(parkbrake,1)
		set(FBW,1)
		------------------
	end
		
		--rr=rr+get(frame_time)*get(speed)
		--set(dsp1, get(total))
		--set(dsp2, get(speed)*3.6*0.54)
		--set(dsp3, rr)
		
		
		
	if get(easy)==1 and flag2==0 then 
		flag2=1
		for i=1,4 do set(fan[i], 0.8) end
	end
	
	if get(easy)==0 then flag2=0 end
	
	if get(speed)>3 or get(easy)==1 then 
		for i=1,6 do set(lock[i], 0) end 
	end
	
	-- FW.lua confirms loading from native mass; taxiing must not complete it.
	
	
--	set(dsp4, flag)
	--set(dsp4, get(easy))
	
end


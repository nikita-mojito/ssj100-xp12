--[[RRJ-95/SSJ-100
  Program Script Name	:	info.lua
  Editing Author Name :	Andrey Bogomolov
  Revisions:
  DATE       REV NO        DESCRIPTION
  2022-04-21	0.01a				Start of Dev
--]]
defineProperty("APU_FF", globalPropertyf("APU_FF"))

defineProperty("fuel_use", globalPropertyf("fuel_use"))
defineProperty("fuel_used", globalPropertyf("fuel_used"))

defineProperty("fuel", globalPropertyf("sim/flightmodel/weight/m_fuel_total"))
defineProperty("weight", globalPropertyf("sim/flightmodel/weight/m_total"))
defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed")) -- m/s
defineProperty("ff1", globalPropertyf("sim/cockpit2/engine/indicators/fuel_flow_kg_sec[0]"))
defineProperty("ff2", globalPropertyf("sim/cockpit2/engine/indicators/fuel_flow_kg_sec[1]"))

defineProperty("frame_time", globalPropertyf("frame_time"))
defineProperty("total_time", globalPropertyf("sim/time/total_flight_time_sec")) -- flight sim time

defineProperty("r0", globalPropertyf("sim/cockpit/warnings/annunciators/reverser_on[0]"))
defineProperty("r1", globalPropertyf("sim/cockpit/warnings/annunciators/reverser_on[1]"))
defineProperty("abrkl", globalPropertyf("but/gear/autoR"))
defineProperty("abrkm", globalPropertyf("but/gear/autoL"))
defineProperty("abrkf", globalPropertyf("but/gear/autoF"))

defineProperty("time_tot_h", globalPropertyf("time_tot_h"))
defineProperty("time_tot_m", globalPropertyf("time_tot_m"))
defineProperty("time_tot_s", globalPropertyf("time_tot_s"))

defineProperty("endurence_lin_h", globalPropertyf("endurence_lin_h"))
defineProperty("endurence_lin_m", globalPropertyf("endurence_lin_m"))
defineProperty("endurence_avg_h", globalPropertyf("endurence_avg_h"))
defineProperty("endurence_avg_m", globalPropertyf("endurence_avg_m"))
defineProperty("distance_lin", globalPropertyf("distance_lin"))
defineProperty("distance_avg", globalPropertyf("distance_avg"))
defineProperty("nm_flown", globalPropertyf("nm_flown"))
defineProperty("time_dst_h", globalPropertyf("time_dst_h"))
defineProperty("time_dst_m", globalPropertyf("time_dst_m"))
defineProperty("dist_dst", globalPropertyf("dist_dst"))

defineProperty("submode", globalPropertyf("ecam/submode"))

defineProperty("onground", globalPropertyf("sim/flightmodel/failures/onground_any"))
defineProperty("apuelect", globalPropertyf("sim/cockpit/engine/APU_N1"))
------------------- Text Info

defineProperty("takeoff_ok", globalPropertyi("info/takeoff_ok"))
defineProperty("takeoff_check", globalPropertyi("info/takeoff_check"))
defineProperty("elecapu", globalPropertyi("info/elecapu"))
defineProperty("seatbelts", globalPropertyi("info/seatbelts"))
defineProperty("nosmoke", globalPropertyi("info/nosmoke"))
defineProperty("doorop", globalPropertyi("info/doorop"))
defineProperty("extpwr", globalPropertyi("info/extpwr"))
defineProperty("parkbrk", globalPropertyi("info/parkbrk"))
defineProperty("irsok", globalPropertyi("info/irsok"))
defineProperty("apubleedok", globalPropertyi("info/apubleedok"))
defineProperty("landing_check", globalPropertyi("info/landing_check"))
defineProperty("landing_ok", globalPropertyi("info/landing_ok"))


defineProperty("door0", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[0]"))
defineProperty("door1", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[1]"))
defineProperty("door2", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[2]"))
defineProperty("door3", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[3]"))
defineProperty("door4", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[4]"))
defineProperty("door5", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[5]"))
local doors={door0, door1, door2, door3, door4, door5}

defineProperty("n0", globalPropertys("ecam/n0"))
defineProperty("n1", globalPropertys("ecam/n1"))
defineProperty("ENGN0", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("ENGN1", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]"))

defineProperty("load", globalPropertyf("WF/LOAD"))
defineProperty("apu_gen", globalPropertyf("sim/cockpit/electrical/generator_apu_on"))
defineProperty("APU", globalPropertyf("sim/cockpit/engine/APU_running"))
defineProperty("APU_N1", globalPropertyf("sim/cockpit2/electrical/APU_N1_percent"))
defineProperty("gen0", globalPropertyf("sim/cockpit/warnings/annunciators/generator_off[0]"))
defineProperty("gen1", globalPropertyf("sim/cockpit/warnings/annunciators/generator_off[1]"))
defineProperty("bleed", globalPropertyf("sim/cockpit2/pressurization/actuators/bleed_air_mode"))
defineProperty("auto_alt", globalPropertyf("air/auto_alt"))
defineProperty("differ", globalPropertyf("sim/cockpit2/pressurization/indicators/pressure_diffential_psi"))
defineProperty("amount", globalPropertyf("ice/ice"))
defineProperty("temp0", globalPropertyf("temp/act0"))
defineProperty("oxy", globalPropertyf("air/oxygen"))

defineProperty("beltSelector", globalPropertyf("sim/cockpit2/switches/belts"))
defineProperty("belts", globalPropertyf("sim/cockpit2/switches/fasten_seat_belts"))
defineProperty("smoking", globalPropertyf("sim/cockpit2/switches/no_smoking"))
defineProperty("AP", globalPropertyf("sim/cockpit/autopilot/autopilot_mode"))
defineProperty("hotair1", globalPropertyf("hotair1"))
defineProperty("hotair2", globalPropertyf("hotair2"))
defineProperty("hotairGPU", globalPropertyf("hotairGPU"))
defineProperty("gpu", globalPropertyf("elec/gpu1"))
defineProperty("depres", globalPropertyf("sim/operation/failures/rel_depres_fast"))
defineProperty("pbrake", globalPropertyf("sim/flightmodel/controls/parkbrake"))
defineProperty("sdoors", globalPropertyf("sim/cockpit2/switches/custom_slider_on"))

defineProperty("fire0", globalPropertyf("sim/operation/failures/rel_engfir0"))
defineProperty("fire1", globalPropertyf("sim/operation/failures/rel_engfir1"))
defineProperty("fire2", globalPropertyf("sim/operation/failures/rel_engfir2"))

defineProperty("sys1", globalPropertyf("hyd/sys1"))
defineProperty("sys2", globalPropertyf("hyd/sys2"))
defineProperty("sys3", globalPropertyf("hyd/sys3"))
defineProperty("sys4", globalPropertyf("hyd/sys4"))


defineProperty("war1", globalPropertys("hyd/war1"))
defineProperty("war2", globalPropertys("hyd/war2"))
defineProperty("war3", globalPropertys("hyd/war3"))
defineProperty("war4", globalPropertys("hyd/war4"))
local war={war1, war2, war3, war4}


defineProperty("ALT", globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot"))

defineProperty("dsp1", globalPropertys("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))
defineProperty("spdbrk", globalPropertyf("sim/cockpit2/controls/speedbrake_ratio"))
defineProperty("flaps", globalPropertyf("sim/cockpit2/controls/flap_ratio"))
defineProperty("height", globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot"))
defineProperty("gear", globalPropertyf("sim/flightmodel2/gear/deploy_ratio"))
defineProperty("enginerun", globalPropertyf("sim/cockpit2/engine/indicators/N1_percent"))
defineProperty("motor", globalPropertyf("erunig"))
defineProperty("radalt", globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot"))
defineProperty("spid", globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot"))
defineProperty("starton", globalPropertyi("fma/sogon"))
defineProperty("irsReady", globalPropertyf("adirs/irs_ready"))
defineProperty("apubleeds", globalPropertyi("sim/cockpit2/bleedair/actuators/apu_bleed"))


local flag=1
local flag1=1
local gearflag=0
local belts1 = loadSample('sounds/alert/seatbelt.wav')
local belts2 = loadSample('sounds/alert/seatbelt1.wav')

function update()
    -- One maintained switch controls both cabin signs and their ECAM states.
    local signsOn = get(beltSelector) == 1
    local signState = signsOn and 1 or 0
    set(belts, signState)
    set(smoking, signState)
    set(seatbelts, signState)
    set(nosmoke, signState)

local f={round(get(sys1)), round(get(sys2)), round(get(sys3)), round(get(sys4))}
	if get(belts)==1 and flag < 1 then
	playSample(belts1)
	flag=flag+1
	end

	if get(belts)==0 then
	flag=0
	end

	if get(belts)==0 and flag1 < 1 then
	playSample(belts2)
	flag1=flag+1
	end

	if get(belts)==1 then
	flag1=0
	end

	if get(gear)==0 then
	gearflag=1
	end



    --TAKEOFF TEST
    if get(abrkm)==1 and get(spdbrk)<0 and signsOn and get(flaps)>0.15 then
    set(takeoff_ok, 1)
		else set(takeoff_ok, 0)
		end

    if get(takeoff_ok) == 0 then
    set(takeoff_check, 1)
    else set(takeoff_check, 0)
    end

    --LANDING TEST
    if get(gear)==1 and get(ALT)<3000 and get(flaps)==1 and get(abrkl)==1 and signsOn then
    set(landing_ok, 1)
		else set(landing_ok, 0)
    end

    if get(landing_ok) == 0  then
    set(landing_check, 1)
    else set(landing_check, 0)
    end


    --ELEC APU
		if get(apuelect) > 90 then
    set(elecapu, 1)
		else set(elecapu, 0)
		end


		--DOOR
		if get(sdoors) == 1 then
    set(doorop, 1)
		else set(doorop, 0)
		end

		--EXT PWR
		if get(gpu) == 1 then
    set(extpwr, 1)
		else set(extpwr, 0)
		end

		--PARK
		if get(pbrake) == 1 then
    set(parkbrk, 1)
		else set(parkbrk, 0)
		end

    --IRS
		if get(irsReady) == 1 then
    set(irsok, 1)
		else set(irsok, 0)
		end

    --APU BLEED
		if get(apubleeds) == 1 then
    set(apubleedok, 1)
		else set(apubleedok, 0)
		end



    for i=1,4 do
  		if f[i]==0 then set(war[i], "off")
  		elseif f[i]==1 then set(war[i], "auto")
  		else set(war[i], "on")
  		end
  	end

  	local N0=get(ENGN0)
  	if N0<35 then set(n0, "IDLE")
  	elseif N0>35 and N0<70 then set(n0, "")
  	elseif N0>88 and N0<95 and get(ALT)<1500 then set(n0, "TOGA")
    elseif N0>95 and get(ALT)<1500 then set(n0, "MAX")
  	elseif N0>70 and N0<88 and get(ALT)>2500 then set(n0, "CLB")
  	end

  	local N1=get(ENGN1)
  	if N1<35 then set(n1, "IDLE")
  	elseif N1>35 and N1<70 then set(n1, "")
  	elseif N0>88 and N0<95 and get(ALT)<1500 then set(n1, "TOGA")
    elseif N0>95 and get(ALT)<1500 then set(n1, "MAX")
  	elseif N0>70 and N0<88 and get(ALT)>1500 then set(n1, "CLB")
  	end

  	if get(r0)==1 then set(n0, "REV")  end
  	if get(r1)==1 then set(n1, "REV")  end
  	------------ Info

  	local F=(get(ff1)+get(ff2)+get(APU_FF))
  	local OF=get(fuel)
  	local W=get(weight)-24948

  	-- No fuel flow in cold-and-dark: do not write infinity/NaN to datarefs.
  	endure_L=F>0 and OF/F/60 or 0
  	set(distance_lin, get(speed)*3.6/1.852*endure_L/60)


  	if get(onground)==1 then
  		endure_A=((0.6+OF-2800)/1990)*60
  		set(distance_avg, 300+270*3.6/1.852*(endure_A/60-0.6))
  	else
  		endure_A=((0.3+OF-1000)/1990)*60
  		set(distance_avg, 150+270*3.6/1.852*(endure_A/60-0.3))
  	end

  	local t=get(total_time)
  	set(time_tot_h, math.floor(t/3600))
  	set(time_tot_m, math.floor(t/60)-math.floor(t/3600)*60)
  	set(time_tot_s, math.mod(t,60))

  	set(endurence_lin_h, math.floor(endure_L/60))
  	set(endurence_lin_m, math.mod(endure_L,60))

  	set(endurence_avg_h, math.floor(endure_A/60))
  	set(endurence_avg_m, math.mod(endure_A,60))

  	set(fuel_use, F*3600)
  	set(fuel_used, F*get(frame_time)+get(fuel_used))

  	set(nm_flown, (get(speed)/1852)*get(frame_time)+get(nm_flown))

  	--set(dsp1, get(oxy))
  	--set(dsp2, get(fuel))
  	--set(dsp3, (get(fuel)-2800)/(F*3600))
  	--set(dsp4, get(distance_lin))
  end

  function round(num)
     return math.floor(num + 0.5)
end

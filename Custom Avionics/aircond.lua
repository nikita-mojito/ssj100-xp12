defineProperty("night", globalPropertyf("sim/graphics/scenery/percent_lights_on")) -- how dark it is
defineProperty("load", globalPropertyf("elec/aircond/load"))  -- total electric load Amps

defineProperty("temp_set1", globalPropertyf("temp/set1"))
defineProperty("temp_set2", globalPropertyf("temp/set2"))
defineProperty("temp_set3", globalPropertyf("temp/set3"))
defineProperty("temp_set0", globalPropertyf("temp/set0"))

defineProperty("temp_act0", globalPropertyf("temp/act0"))
defineProperty("temp_act1", globalPropertyf("temp/act1"))
defineProperty("temp_act2", globalPropertyf("temp/act2"))
defineProperty("temp_act3", globalPropertyf("temp/act3"))
defineProperty("temp_avio", globalPropertyf("temp/avio"))

defineProperty("bleed_failR", globalPropertyf("sim/cockpit/warnings/annunciators/bleed_air_fail[1]"))


defineProperty("temp_fan0", globalPropertyf("temp/fan0"))
defineProperty("temp_fan1", globalPropertyf("temp/fan1"))
defineProperty("temp_fan2", globalPropertyf("temp/fan2"))
defineProperty("temp_fan3", globalPropertyf("temp/fan3"))

defineProperty("hotair1", globalPropertyf("hotair1"))
defineProperty("hotair2", globalPropertyf("hotair2"))
defineProperty("hotairGPU", globalPropertyf("hotairGPU"))


defineProperty("temp_handle0", globalPropertyf("xap/temp_handle0"))
defineProperty("temp_handle1", globalPropertyf("xap/temp_handle1"))
defineProperty("temp_handle2", globalPropertyf("xap/temp_handle2"))
defineProperty("temp_handle3", globalPropertyf("xap/temp_handle3"))

defineProperty("fan_handle0", globalPropertyf("xap/fan_handle0"))
defineProperty("fan_handle1", globalPropertyf("xap/fan_handle1"))
defineProperty("fan_handle2", globalPropertyf("xap/fan_handle2"))
defineProperty("fan_handle3", globalPropertyf("xap/fan_handle3"))

defineProperty("fan_avio", globalPropertyf("temp/fan_avio"))
defineProperty("cooling", globalPropertyf("temp/cooling"))

defineProperty("temp", globalPropertyf("sim/weather/temperature_ambient_c"))
defineProperty("gpu", globalPropertyf("elec/gpu1"))
defineProperty("apu", globalPropertyf("sim/cockpit/engine/APU_running"))
defineProperty("power", globalPropertyf("power")) -- is power on
defineProperty("frame_time", globalPropertyf("frame_time")) -- frame time
defineProperty("bleed", globalPropertyf("sim/cockpit/pressure/bleed_air_mode")) -- bleed air mode
defineProperty("airbleed", globalPropertyf("air/bleed")) -- bleed air mode

defineProperty("ENGN1", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("ENGN2", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]"))

defineProperty("doorLF", globalPropertyf("sim/cockpit2/switches/custom_slider_on[0]"))
defineProperty("doorRF", globalPropertyf("sim/cockpit2/switches/custom_slider_on[1]"))
defineProperty("doorRE", globalPropertyf("sim/cockpit2/switches/custom_slider_on[2]"))
defineProperty("doorLE", globalPropertyf("sim/cockpit2/switches/custom_slider_on[3]"))
defineProperty("doorLB", globalPropertyf("sim/cockpit2/switches/custom_slider_on[4]"))
defineProperty("doorRB", globalPropertyf("sim/cockpit2/switches/custom_slider_on[5]"))
defineProperty("doorRC", globalPropertyf("sim/cockpit2/switches/custom_slider_on[10]"))
defineProperty("doorLC", globalPropertyf("sim/cockpit2/switches/custom_slider_on[11]"))
local doors={doorLF, doorRF, doorRE, doorLE, doorRB, doorLB}

defineProperty("airL", globalPropertyf("temp/airL"))
defineProperty("airR", globalPropertyf("temp/airR"))
defineProperty("airG", globalPropertyf("temp/airG"))

defineProperty("heater", globalPropertyf("temp/heater"))

defineProperty("ins0", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[0]"))
defineProperty("ins1", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[1]"))
defineProperty("ins2", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[2]"))
defineProperty("ins3", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[3]"))
defineProperty("ins4", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[4]"))
defineProperty("panel0", globalPropertyf("sim/cockpit2/switches/panel_brightness_ratio[0]"))
defineProperty("panel1", globalPropertyf("sim/cockpit2/switches/panel_brightness_ratio[1]"))

defineProperty("cab", globalPropertyf("lights/cabin"))
defineProperty("door0", globalPropertyf("lights/door0"))
defineProperty("door1", globalPropertyf("lights/door1"))
defineProperty("door2", globalPropertyf("lights/door2"))
defineProperty("door3", globalPropertyf("lights/door3"))
defineProperty("door4", globalPropertyf("lights/door4"))
defineProperty("door5", globalPropertyf("lights/door5"))

local door={door0, door1, door3, door2, door4, door5}
local ins={ins0, ins1, ins2, ins3, ins4}
local panel={panel0, panel1}

defineProperty("ramair", globalPropertyf("sim/cockpit2/switches/ram_air_turbine_on"))

defineProperty("inpsi0", globalPropertyf("air/inpsi0"))
defineProperty("inpsi1", globalPropertyf("air/inpsi1"))
defineProperty("out0", globalPropertyf("air/out0"))
defineProperty("out1", globalPropertyf("air/out1"))
defineProperty("oil0", globalPropertyf("sim/flightmodel/engine/ENGN_oil_temp_c[0]"))
defineProperty("oil1", globalPropertyf("sim/flightmodel/engine/ENGN_oil_temp_c[1]"))
defineProperty("psi0", globalPropertyf("sim/flightmodel/engine/ENGN_oil_press_psi[0]"))
defineProperty("psi1", globalPropertyf("sim/flightmodel/engine/ENGN_oil_press_psi[1]"))

defineProperty("FogLevelCockpit", globalPropertyf("FogLevelCockpit")) -- fog in the cockpit
defineProperty("FrostLevel", globalPropertyf("FrostLevel")) -- frost level of instruments

defineProperty("ALT", globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot"))
defineProperty("cabin_alt", globalPropertyf("sim/cockpit2/pressurization/actuators/cabin_altitude_ft"))
defineProperty("cabin_vvi", globalPropertyf("sim/cockpit2/pressurization/actuators/cabin_vvi_fpm"))
defineProperty("cabin_alt_ACT", globalPropertyf("sim/cockpit2/pressurization/indicators/cabin_altitude_ft"))
defineProperty("cabin_vvi_ACT", globalPropertyf("sim/cockpit2/pressurization/indicators/cabin_vvi_fpm"))
defineProperty("auto_alt", globalPropertyf("air/auto_alt"))
defineProperty("auto_vvi", globalPropertyf("air/auto_vvi"))
defineProperty("vent", globalPropertyf("air/vent"))
defineProperty("extract", globalPropertyf("air/extract"))
defineProperty("test", globalPropertyf("air/test"))

defineProperty("alt_handle", globalPropertyf("air/alt_handle"))
defineProperty("vvi_handle", globalPropertyf("air/vvi_handle"))

defineProperty("dump_to_alt", globalPropertyf("sim/cockpit/pressure/dump_to_alt"))
defineProperty("dump_all", globalPropertyf("sim/cockpit/pressure/dump_all"))

defineProperty("war1", globalPropertys("temp/war1"))
defineProperty("war2", globalPropertys("temp/war2"))

defineProperty("oxy", globalPropertyf("air/oxygen"))
defineProperty("depres", globalPropertyf("sim/operation/failures/rel_depres_fast"))
defineProperty("oxy_off", globalPropertyf("air/oxy_off"))
defineProperty("mask_on", globalPropertyf("air/mask_on"))
defineProperty("recirc", globalPropertyf("air/recirc"))
defineProperty("ENGINERPM", globalPropertyf("sim/flightmodel/engine/ENGN_N1_"))


local S=0.01




function update()

	local TL=0

	set(fan_handle2, get(fan_handle1))

	local F0=get(fan_handle0)
	local F1=get(fan_handle1)
	local F2=get(fan_handle2)
	local F3=get(fan_handle3)



	local FT=get(frame_time)

	local BA=get(bleed)
	local E1=get(ENGN1)
	local E2=get(ENGN2)

	set(temp_set0, 10+get(temp_handle0)*26) set(temp_set1, 10+get(temp_handle1)*26) set(temp_set2, 10+get(temp_handle2)*26) set(temp_set3, 10+get(temp_handle3)*26)

	if get(power)==1 then
		if get(ramair)==1 then F0=1 F1=1 F2=1 F3=1 end
		set(temp_fan0, F0*100)
		set(temp_fan1, F1*100)
		set(temp_fan2, F2*100)
		set(temp_fan3, F3*100)
		TL=TL+(F1+F2+F0)/4*296+296*F3*(1-get(heater))
	else
		set(temp_fan0, 0) set(temp_fan1, 0) set(temp_fan2, 0) set(temp_fan3, 0)
		set(ramair, 0)
	end

	if (BA==1 or BA==2) and E1>0.01 then set(hotair1, 1) else set(hotair1, 0) end
	if (BA==3 or BA==2) and E2>0.01 then set(hotair2 ,1) else set(hotair2, 0)  end
	if get(airbleed)==1 and get(gpu)==1 then set(hotairGPU ,1) else set(hotairGPU, 0)  end
	if BA==4 and get(apu)==1 then set(hotairGPU ,1) end

	local set0=get(temp_set0)
	local set1=get(temp_set1)
	local set2=get(temp_set2)
	local set3=get(temp_set3)

	local T0=get(temp_act0)
	local T1=get(temp_act1)
	local T2=get(temp_act2)
	local T3=get(temp_act3)
	local TA=get(temp_avio)


	local T=get(temp)

	local c0=0
	local c1=0
	local c2=0
	local c3=0
	local cA=0


	if math.abs(set0-T0)<0.05 then c0=0 else c0=(set0-T0)/math.abs(set0-T0) end
	if math.abs(set1-T1)<0.05 then c1=0 else c1=(set1-T1)/math.abs(set1-T1) end
	if math.abs(set2-T2)<0.05 then c2=0 else c2=(set2-T2)/math.abs(set2-T2) end
	if math.abs(set3-T3)<0.05 then c3=0 else c3=(set3-T3)/math.abs(set3-T3) end
	if math.abs(90-TA)<0.05 then cA=0 else cA=(90-TA)/math.abs(90-TA) end

	T0=T0+(T-T0)*S*FT/10*(1+2*get(doorRF)+2*get(doorLF))+3*(T1-T0)*S*FT
	T1=T1+(T-T1)*S*FT/10*(1+6*get(doorRF)+6*get(doorLF)+6*get(doorRE)+6*get(doorLE))+3*(T0-T1)*S*FT+3*(T2-T1)*S*FT
	T2=T2+(T-T2)*S*FT/10*(1+6*get(doorRB)+6*get(doorLB)+6*get(doorRE)+6*get(doorLE))+3*(T1-T2)*S*FT
	T3=T3+(T-T3)*S*FT/5*(1+8*get(doorRC)+8*get(doorLC))
	TA=TA+(get(oil0)-TA)*S*FT/20

	if get(hotairGPU)+get(hotair1)+get(hotair2)>0 and get(power)==1 then
		-- The pack has to beat the hull loss applied just above before it can move a
		-- zone at all.  That loss is (T-Tn)*S*FT/10, about 0.08 C/s at cruise, while
		-- the authority here was only 20*S*F = 0.02 C/s at the default fan handle of
		-- 0.1 - so the packs could never hold and every zone settled at OAT+200*F,
		-- i.e. -34 C at FL350.  Cover the hull loss first, then let the fan handle set
		-- the authority on top of it: any fan setting now holds the selected
		-- temperature and a high setting changes it quickly.
		T0=T0+(math.abs(T-set0)*S/10+20*S*F0)*FT*c0
		T1=T1+(math.abs(T-set1)*S/10+20*S*F1)*FT*c1
		T2=T2+(math.abs(T-set2)*S/10+20*S*F2)*FT*c2
		T3=T3+(math.abs(T-set3)*S/5+20*S*F3)*FT*c3*(1-get(heater))
	end

	if get(power)==1 and get(fan_avio)==0 and get(bleed_failR)<6 then
		TA=TA+3.5*S*FT*cA
	end

	set(temp_act0, T0)
	set(temp_act1, T1)
	set(temp_act2, T2)
	set(temp_act3, T3)
	set(temp_avio, TA)

	-- Bleed Air
	if get(airL)==1 and get(airR)==1 then set(bleed, 0)
	elseif get(airL)==1 and get(airR)==0 then set(bleed, 3)
	elseif get(airL)==0 and get(airR)==1 then set(bleed, 1)
	elseif get(airL)==0 and get(airR)==0 then set(bleed, 2)
	end
	if get(airG)==1 then set(bleed, 4) end

	
	-- Failures------------------------------
	-- Deep cold soak.  These bands used to sit at +2 / 0 / -2 C of FLIGHT DECK
	-- temperature, which any flight above FL190 reaches 7-9 min after levelling off,
	-- so the screens jittered and then the avionics dropped out in ordinary cruise.
	-- It only showed at night because the glass instruments are LIGHT_MODE
	-- GLASS_*_AUTO and ignore instrument_brightness_ratio in daylight.  Avionics are
	-- qualified far below freezing, so the bands now sit where only a genuine pack or
	-- bleed failure can put them, and cabin temperature no longer touches the avionics
	-- at all - that write went to sim/cockpit/electrical/avionics_on, which is the
	-- sim's "is there power" state and not a switch, so it fought X-Plane's own
	-- electrical model every frame instead of producing a defined failure.
	-- Brightness is scaled rather than overwritten, so a mild cold soak dims and
	-- jitters the screens instead of blanking them.
	if T0<-30 then
		for i=1,2 do set(panel[i], 0) end
		for i=1,5 do set(ins[i], 0) end
	elseif T0<-25 then
		for i=1,2 do set(panel[i], get(panel[i])*(0.4+0.6*math.random())) end
		for i=1,5 do set(ins[i], get(ins[i])*(0.4+0.6*math.random())) end
	elseif T0<-20 then
		for i=1,5 do set(ins[i], get(ins[i])*(0.7+0.3*math.random())) end
	end

	if T1<-20 or T2<-20 then
		set(cab, get(cab)*(0.6+0.4*math.random()))
		local cabin=get(cab)
		for i=1,6 do set(door[i], cabin) end
	end

	if T1+T2 <-60 then set(cab, 0) for i=1,6 do set(door[i], 0) end end

	-- Avionics overheat failures are temporarily removed.
	-- Keep the temperature indication, without smoke, brightness changes,
	-- automatic switch control or HOT/SMOKE warnings.
	set(war1, "")


	-- Fog and Frost
	local Dark=get(night)
	local Flood=get(panel0)

	set(FogLevelCockpit, math.max(math.min((1-T0/9),1)*(1-Dark/1.4*(1-0.5*math.min(1, Flood))),0))

	local temp=math.max(math.min((1-(T0+1)/9),1)*(1-Dark/1.4*(1-5/3*math.min(0.6, Flood))),0)
	set(FrostLevel, temp*(0.6*(1-0.2*Dark)+0.4*Flood*(1+0.5*Dark)))

	--set(FogLevelCockpit, 0.1)

	-- Air ------------------------
	set(out0, (get(oil0)+T0)/2)
	set(out1, (get(oil1)+T1)/2)
	set(inpsi0, get(psi0)/2)
	set(inpsi1, get(psi1)/2)



	if get(auto_alt)==1 then set(cabin_alt, get(ALT))
	elseif get(ALT)>1000 then set(cabin_alt, get(alt_handle))
	elseif get(ALT)<1000 then set(cabin_alt, 0)
	end
	if get(auto_vvi)==1 then set(cabin_vvi, 5000)  else set(cabin_vvi, get(vvi_handle)) end

	if get(vent)==1 then set(dump_to_alt, 1) else set(dump_to_alt, 0) end
	if get(extract)==1 then set(dump_all, 1) set(cabin_vvi, 5000) else set(dump_all, 0) end



	local DOT=0
	for i=1,6 do DOT=DOT+get(doors[i]) end
	if DOT>0 then set(depres, 6) else set(depres, 0) end

	if get(depres)==6 then set(war2, "Decomp") else set(war2, "") end

	if get(oxy_off)==1 then set(oxy, 14.696*2.72^(-0.00003612*get(ALT)))
	else set(oxy, 14.696*2.72^(-0.00003612*get(cabin_alt_ACT)))
	end

	if get(mask_on)==1 then set(oxy, 14.7) end


	TL=TL+20*(get(mask_on)+get(vent)+get(extract))

	set(load, TL)

	if get(auto_alt)==0 then set(alt_handle, 8500)
	end


end

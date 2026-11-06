defineProperty("power", globalPropertyf("power"))  -- is power on
defineProperty("load", globalPropertyf("elec/lighting/load")) -- electrical total load
defineProperty("frame_time", globalPropertyf("frame_time")) -- frame time
defineProperty("night", globalPropertyf("sim/graphics/scenery/percent_lights_on")) -- how dark it is
defineProperty("avionics", globalPropertyf("sim/cockpit/electrical/avionics_on"))

defineProperty("navlightR", globalPropertyf("lights/navR"))
defineProperty("navlightL", globalPropertyf("lights/navL"))
defineProperty("navlightRg", globalPropertyf("lights/navRglass"))
defineProperty("navlightLg", globalPropertyf("lights/navLglass"))
defineProperty("tail", globalPropertyf("lights/tail"))
defineProperty("btail", globalPropertyf("but/lights/tail"))
defineProperty("landing", globalPropertyf("lights/landing"))
defineProperty("taxi", globalPropertyf("sim/cockpit/electrical/taxi_light_on"))
-- Pilot switch is independent of the actual lamp circuit. Never force the
-- cockpit switch OFF during gear retraction or back ON during extension.
local taxiSwitch = createGlobalPropertyf("lights/taxi_switch", get(taxi))
local taxiGearHandle = globalPropertyi("sim/cockpit2/controls/gear_handle_down")
-- Use the exact deployment dataref driving nosegear.obj's lamp animation.
local taxiNoseGearPosition = globalPropertyf("sim/aircraft/parts/acf_gear_deploy[0]")
local function updateTaxiLights()
	local enabled = get(taxiSwitch)>0.5 and get(taxiGearHandle)==1
		and get(taxiNoseGearPosition)>=1
	set(taxi, enabled and 1 or 0)
end
defineProperty("landingDR", globalPropertyf("lights/landingDR"))
defineProperty("landingDL", globalPropertyf("lights/landingDL"))
defineProperty("landingglass", globalPropertyf("lights/landingglass"))
defineProperty("navlight", globalPropertyf("sim/cockpit/electrical/nav_lights_on"))
defineProperty("lanlight", globalPropertyf("sim/flightmodel2/lights/landing_lights_brightness_ratio[0]"))

defineProperty("wingbeacon", globalPropertyf("lights/wing_beacon"))
defineProperty("fusbeacon", globalPropertyf("lights/fusbeacon"))
defineProperty("beacon", globalPropertyf("sim/flightmodel2/lights/beacon_brightness_ratio[0]"))

defineProperty("door0", globalPropertyf("lights/door0"))
defineProperty("door1", globalPropertyf("lights/door1"))
defineProperty("door2", globalPropertyf("lights/door2"))
defineProperty("door3", globalPropertyf("lights/door3"))
defineProperty("door4", globalPropertyf("lights/door4"))
defineProperty("door5", globalPropertyf("lights/door5"))
local door={door0, door1, door3, door2, door4, door5}

defineProperty("door0rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[0]"))
defineProperty("door1rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[1]"))
defineProperty("door2rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[2]"))
defineProperty("door3rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[3]"))
defineProperty("door4rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[4]"))
defineProperty("door5rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[5]"))
local doorrat={door0rat, door1rat, door2rat, door3rat, door4rat, door5rat}

defineProperty("flood", globalPropertyf("lights/flood"))
defineProperty("brt", globalPropertyf("lights/brt"))
defineProperty("knob0", globalPropertyf("lights/knob0"))
defineProperty("knob1", globalPropertyf("lights/knob1"))
defineProperty("knob2", globalPropertyf("lights/knob2"))
defineProperty("knob3", globalPropertyf("lights/knob3"))
defineProperty("knob4", globalPropertyf("lights/knob4"))


defineProperty("angle", globalPropertyf("door/angle"))
defineProperty("ckpt", globalPropertyf("lighting/CKPTdoor"))
defineProperty("cab", globalPropertyf("lights/cabin"))
defineProperty("bcab", globalPropertyf("but/lights/cabin"))
defineProperty("signs", globalPropertyf("lights/signs"))
defineProperty("emer", globalPropertyf("lights/emer"))
defineProperty("ref", globalPropertyf("lights/ref"))

defineProperty("ins0", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[0]"))
defineProperty("ins1", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[1]"))
defineProperty("ins2", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[2]"))
defineProperty("ins3", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[3]"))
defineProperty("ins4", globalPropertyf("sim/cockpit2/switches/instrument_brightness_ratio[4]"))
defineProperty("panel0", globalPropertyf("sim/cockpit2/switches/panel_brightness_ratio[0]"))
defineProperty("panel1", globalPropertyf("sim/cockpit2/switches/panel_brightness_ratio[1]"))


defineProperty("pilot", globalPropertyf("lights/pilot"))
defineProperty("bpilot", globalPropertyf("but/lights/pilot"))
defineProperty("LN", globalPropertyf("lights/night"))
defineProperty("start", globalPropertyf("lights/start"))

local lights={ins0, ins1, ins2, ins3, ins4}
local knobs={knob0, knob1, knob2, knob3, knob4}

local lights1={panel0, panel1}
local knobs1={flood, brt}

defineProperty("door7rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[11]"))
defineProperty("door8rat", globalPropertyf("sim/flightmodel2/misc/custom_slider_ratio[10]"))

defineProperty("view", globalPropertyf("sim/graphics/view/view_is_external"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

defineProperty("GPU", globalPropertyf("elec/gpu1"))


local Ntimer=10
local Nll=0
local max_ll={1, get(knob1), get(knob2), get(knob3), get(knob4)}
local max_ll1={get(knobs1[1]), get(knobs1[2])}
local timer={100, 100, 100, 100, 100}
local timer1={100, 100}
local ll={get(ins0), get(ins1), get(ins2), get(ins3), get(ins4)}
local ll1={get(panel0), get(panel1)}
local GPUtimer=90
local temp={0, 0, 0, 0, 0}
function update()
	-- GEAR UP cuts light immediately, before the animated gear retracts.
	-- GEAR DOWN waits for completion of the physical lamp/gear extension.
	updateTaxiLights()
	local p=get(power)
	local a=get(avionics)
	local Dark=get(night)
	local FT=get(frame_time)

	local TL=0

	---- Interior
	-- screens
	for i=1,5 do
		if p*a==0 then
			max_ll[i]=get(knobs[i]) ll[i]=0 timer[i]=100
		elseif p*a==1 and timer[i]==100 then
			timer[i]=10
			ll[i]=0
		elseif p*a==1 and timer[i]>0 and ll[i]<max_ll[i] then
			timer[i]=timer[i]-FT
			ll[i]=ll[i]+0.02/5
		elseif p*a==1 then
			ll[i]=get(knobs[i])
			timer[i]=-1
		end
	end

	for i=1,5 do set(lights[i], ll[i]) TL=TL+5.9*ll[i] end

	-- flood
	for i=1,2 do
		if p==0 then
			max_ll1[i]=get(knobs1[i]) ll1[i]=0 timer1[i]=100
		elseif p==1 and timer1[i]==100 then
			timer1[i]=7
			ll1[i]=0
		elseif p==1 and timer1[i]>0 and ll1[i]<max_ll1[i] then
			timer1[i]=timer1[i]-FT
			ll1[i]=ll1[i]+0.02
		elseif p==1 then
			ll1[i]=get(knobs1[i])
			timer1[i]=-1
		end
		set(lights1[i], (0.8*ll1[i]+0.2*Dark)*p)
	end

	TL=TL+ll1[1]*18.5+ll1[2]*10

	local gpu=get(GPU)
	if gpu==1 then GPUtimer=100
	elseif gpu==0 and GPUtimer==100 then GPUtimer=1 for i=1,5 do temp[i]=get(lights[i]) end
	elseif gpu==0 and GPUtimer>0 and GPUtimer<90 then
		GPUtimer=GPUtimer-FT
		for i=1,4 do set(lights[i], math.random()*(1-GPUtimer)) end
	elseif GPUtimer<0 then for i=1,4 do set(lights[i], temp[i]) end GPUtimer=90
	end

	---- Cabin


	if p==0 then set(tail, 0) set(cab, 0) else set(tail, get(btail)*Dark*0.8+get(btail)*(1-Dark)*0.5) set(cab, get(bcab)*Dark+0.5*get(bcab)*(1-Dark)) end

	for i=1,6 do set(door[i], get(cab)*(1-get(doorrat[i]))) end

	if get(emer)==0 then set(signs, get(cab)) else set(signs, 1) end


	---- Pilot light
	if p==0 and Dark>0.5 and get(pilot)==0 then set(LN, 1) else set(LN,0) end

	local s=get(start)
	if p==0 and s==1 and get(pilot)==0 then set(bpilot, 0.5) set(pilot, 0.5)
	elseif p==0 and s==1 then set(pilot, get(bpilot))
	elseif p==0 and s==0 then  set(pilot, 0)
	elseif p==1 and s==1 then set(start, 0) set(bpilot, 0) set(pilot, 0)
	elseif p==1 and s==0 then set(pilot, get(bpilot))
	end

	set(ref, get(cab)*get(lights[1]))

	TL=TL+get(cab)*666+get(tail)*185+get(signs)*50


	--- Cokckpit door
	set(ckpt, get(angle)/75*get(cab))

	--set(dsp1, get(ckpt))
	--set(dsp2, get(bpilot))
	--set(dsp3, get(pilot))

	if get(view)==1 and p==1 then set(panel1, Dark) end









	---- Exterior
	local Nlight=get(navlight)
	local Dark=get(night)

	if Nlight==0 then
		Nll=0
		Ntimer=10
	elseif Ntimer==10 then
		Ntimer=5
		Nll=0
	elseif Ntimer>0 then
		Ntimer=Ntimer-0.02
		Nll=math.min(Nll+0.02,0.7)
	end

	set(navlightR, Nll)	set(navlightL, Nll)
	set(navlightRg, Nll*(0.1+Dark*0.6)) set(navlightLg, Nll*(0.1+Dark*0.6))
	set(landingglass, get(lanlight)-0.7)
	set(landing, get(lanlight))
	set(landingDR, get(lanlight)*(1-get(door7rat)))
	set(landingDL, get(lanlight)*(1-get(door8rat)))



	set(fusbeacon, 0.5*get(beacon)*Dark+0.1*get(beacon)*(1-Dark))
	set(wingbeacon, 0.07*get(beacon)*Dark+0.02*get(beacon)*(1-Dark))

	TL=TL+Nll*27+(get(landing)+get(taxi))*55
	set(load, TL)



	--set(brt, 0)
	--set(flood, 1)
	--set(dsp1, math.random())
	--set(dsp2, GPUtimer)
end

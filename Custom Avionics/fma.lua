--[[RRJ-95/SSJ-100
  Program Script Name	:	AP.lua
  Editing Author Name :	Sergey Mironov "Mins", Andrey Bogomolov, Nikita K.
  Revisions:
  DATE       REV NO        DESCRIPTION
  2022-05-20	0.01a				Start of Dev
sim/cockpit2/autopilot/altitude_hold_status Autopilot Altitude hold status. 0=off,1=armed,2=captured
sim/cockpit/autopilot/autopilot_mode The autopilot master mode (off=0, flight director=1, on=2)

--]]

defineProperty("ATHR", globalPropertyi("sim/cockpit2/autopilot/autothrottle_enabled"))
defineProperty("FD", globalPropertyi("sim/cockpit/autopilot/autopilot_mode"))
defineProperty("MACHA", globalPropertyi("sim/cockpit/autopilot/airspeed_is_mach"))
defineProperty("SPEEDKT", globalPropertyi("sim/cockpit/autopilot/airspeed"))
defineProperty("APPH", globalPropertyi("sim/cockpit2/autopilot/approach_status"))
defineProperty("ALTA", globalPropertyi("sim/cockpit2/autopilot/altitude_hold_status"))
defineProperty("AUTOP", globalPropertyi("sim/cockpit/autopilot/autopilot_mode"))
defineProperty("HDGON", globalPropertyi("sim/cockpit2/autopilot/heading_status"))
defineProperty("GSSTAR", globalPropertyi("sim/cockpit2/autopilot/glideslope_status"))
defineProperty("GSON", globalPropertyi("sim/cockpit2/autopilot/glideslope_status"))
defineProperty("VSON", globalPropertyi("sim/cockpit2/autopilot/vvi_status"))
defineProperty("vsmodes", globalPropertyi("fma/vsamodes"))
defineProperty("gsonl", globalPropertyi("fma/gsonla"))
defineProperty("gsstarrec", globalPropertyi("fma/gsstarreca"))
defineProperty("hdgrec", globalPropertyi("fma/hdgreca"))
defineProperty("alth", globalPropertyi("fma/altah"))
defineProperty("autop", globalPropertyi("fma/autopa"))
defineProperty("appmodes", globalPropertyi("fma/appamodes"))
defineProperty("autopmodes", globalPropertyi("fma/autopamodes"))
defineProperty("trmodes", globalPropertyi("fma/thramodes"))
defineProperty("fdmodes", globalPropertyi("fma/fdamodes"))
defineProperty("machmodes", globalPropertyi("fma/machamodes"))
defineProperty("flight_time", globalPropertyf("sim/time/total_running_time_sec"))
defineProperty("TOGALT", globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot"))
defineProperty("TOGAT", globalPropertyf("sim/cockpit2/autopilot/autothrottle_enabled"))
defineProperty("TOGAN1", globalPropertyf("sim/flightmodel/engine/ENGN_N1_"))
defineProperty("thrust", globalPropertyi("fma/thrusta"))
defineProperty("thrustto", globalPropertyi("fma/thrusttoa"))
defineProperty("climbs", globalPropertyi("fma/climba"))
defineProperty("desdcs", globalPropertyi("fma/desca"))
defineProperty("CLBUPS", globalPropertyf("AP/clbup"))
defineProperty("DESPS", globalPropertyf("AP/clbdown"))
defineProperty("desLatch", globalPropertyf("AP/clbdown"))
defineProperty("altHold", globalPropertyf("sim/cockpit2/autopilot/altitude_hold_status"))
defineProperty("ALTAP", globalPropertyf("AP/altitude"))
defineProperty("altCur", globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot"))
defineProperty("vviCmd", globalPropertyf("sim/cockpit2/autopilot/vvi_dial_fpm"))
defineProperty("AP", globalPropertyi("sim/cockpit2/autopilot/autopilot_mode"))
defineProperty("activeVertMode", globalPropertyf("AP/active_vert_mode"))
defineProperty("starton", globalPropertyi("fma/sogon"))
defineProperty("startnd", globalPropertyi("fma/sogonnd"))
defineProperty("STARTUP", globalPropertyi("fma/sogsup"))
defineProperty("adirsPfdReady", globalPropertyf("adirs/pfd_ready"))
defineProperty("adirsNdReady", globalPropertyf("adirs/irs_ready"))
defineProperty("RAALT", globalPropertyi("disp/alt"))
defineProperty("TAKEOK", globalPropertyi("info/takeoff_ok"))
defineProperty("takeoffon", globalPropertyi("fma/takeoff_on"))
defineProperty("LANDOK", globalPropertyi("info/landing_ok"))
defineProperty("landon", globalPropertyi("fma/landing_on"))
defineProperty("IRSON", globalPropertyi("info/irsok"))
defineProperty("irsona", globalPropertyi("fma/irsona"))
defineProperty("NOSMOK", globalPropertyi("info/nosmoke"))
defineProperty("nosmoking", globalPropertyi("fma/nosmoking"))
defineProperty("SEAT", globalPropertyi("info/seatbelts"))
defineProperty("seatbelta", globalPropertyi("fma/seatbelta"))
defineProperty("ELAPU", globalPropertyi("info/elecapu"))
defineProperty("elecapus", globalPropertyi("fma/elecapus"))
defineProperty("APUB", globalPropertyi("info/apubleedok"))
defineProperty("apubleedoks", globalPropertyi("fma/apubleedoks"))
defineProperty("PARKB", globalPropertyi("info/parkbrk"))
defineProperty("parkbrks", globalPropertyi("fma/parkbrks"))
defineProperty("EXTPOW", globalPropertyi("info/extpwr"))
defineProperty("extpwrs", globalPropertyi("fma/extpwrs"))
defineProperty("DOOROK", globalPropertyi("info/doorop"))
defineProperty("doorops", globalPropertyi("fma/doorops"))
defineProperty("GATRAK", globalPropertyf("AP/gatrk"))
defineProperty("gatrks", globalPropertyf("fma/gatrks"))
defineProperty("LNAVAP", globalPropertyi("AP/lnav"))
defineProperty("lnavrec", globalPropertyi("fma/lnavreca"))
defineProperty("GOTOV", globalPropertyf("AP/podgot"))
defineProperty("podg", globalPropertyf("fma/podg"))
defineProperty("LOFF", globalPropertyf("AP/podoff"))
defineProperty("SPEEDDEG", globalPropertyf("AP/speeddeg"))
defineProperty("speeddegs", globalPropertyf("fma/speeddegs"))
defineProperty("ATGOT", globalPropertyf("AP/atgotovka"))
defineProperty("atgotovks", globalPropertyf("fma/atgotovks"))
defineProperty("BRAKETEMP", globalPropertyf("brake_temp1"))
defineProperty("brakehots", globalPropertyf("fma/brakehots"))
defineProperty("brakehotson", globalPropertyf("fma/brakehotson"))
defineProperty("RETARDON", globalPropertyf("AP/retards"))
defineProperty("retardson", globalPropertyf("fma/retardson"))
defineProperty("flaps", globalPropertyf("sim/cockpit2/controls/flap_ratio"))
defineProperty("FOFF", globalPropertyf("AP/flapsoff"))
defineProperty("flapsoffs", globalPropertyf("fma/flapsoffs"))



local time_now = get(flight_time)
local time_last = time_now
local time_start = 0
local time_start_fd = 0
local time_start_macha = 0
local time_start_apph = 0
local time_start_alth = 0
local time_start_autop = 0
local time_start_hdgrec = 0
local time_start_lnavrec = 0
local time_start_gsstarrec = 0
local time_start_gsonl = 0
local time_start_thrust = 0
local time_start_thrustto = 0
local time_start_vsmodes = 0
local managedVerticalLast = false
local altCaptureIndication = false
local time_start_climbs = 0
local time_start_desdcs = 0
local time_start_takeoffon = 0
local time_start_landon = 0
local time_start_nosmoking = 0
local time_start_seatbelta = 0
local time_start_elecapus = 0
local time_start_apubleedoks = 0
local time_start_parkbrks = 0
local time_start_extpwrs = 0
local time_start_doorops = 0
local time_start_gatrks = 0
local time_start_podg = 0
local time_start_speeddegs = 0
local time_start_atgotovks = 0
local time_start_brakehots = 0
local time_start_retardson = 0
local time_start_flapsoffs = 0

function update()
time_now = get(flight_time)
passed = time_now - time_last
time_start = time_start + passed
time_start_fd = time_start_fd + passed
time_start_macha = time_start_macha + passed
time_start_apph = time_start_apph + passed
time_start_alth = time_start_alth + passed
time_start_autop = time_start_autop + passed
time_start_hdgrec = time_start_hdgrec + passed
time_start_lnavrec = time_start_lnavrec + passed
time_start_gsstarrec = time_start_gsstarrec + passed
time_start_gsonl = time_start_gsonl + passed
time_start_thrust = time_start_thrust + passed
time_start_thrustto = time_start_thrustto + passed
time_start_vsmodes = time_start_vsmodes + passed
time_start_climbs = time_start_climbs + passed
time_start_desdcs = time_start_desdcs + passed
time_start_takeoffon = time_start_takeoffon + passed
time_start_landon = time_start_landon + passed
time_start_nosmoking = time_start_nosmoking + passed
time_start_seatbelta = time_start_seatbelta + passed
time_start_elecapus = time_start_elecapus + passed
time_start_apubleedoks = time_start_apubleedoks + passed
time_start_parkbrks = time_start_parkbrks + passed
time_start_extpwrs = time_start_extpwrs + passed
time_start_doorops = time_start_doorops + passed
time_start_gatrks = time_start_gatrks + passed
time_start_podg = time_start_podg + passed
time_start_speeddegs = time_start_speeddegs + passed
time_start_atgotovks = time_start_atgotovks + passed
time_start_brakehots = time_start_brakehots + passed
time_start_retardson = time_start_retardson + passed
time_start_flapsoffs = time_start_flapsoffs + passed


--TOFLAPS
  if get(FOFF) == 0 then
  time_start_flapsoffs = 0
  end
  if time_start_flapsoffs > 11 then
  time_start_flapsoffs = 11
  end
  if time_start_flapsoffs > 0 and time_start_flapsoffs < 10 then
  set(flapsoffs, 1)
  else set(flapsoffs, 0)
  end

--RETARD
  if get(RETARDON) == 0 then
  time_start_retardson = 0
  end
  if time_start_retardson > 11 then
  time_start_retardson = 11
  end
  if time_start_retardson > 0 and time_start_retardson < 10 then
  set(retardson, 1)
  else set(retardson, 0)
  end


--BRAKEHOT
if get(BRAKETEMP) > 300 then
set(brakehots, 1)
else
set(brakehots, 0)
end

if get(brakehots) == 0 then
time_start_brakehots = 0
end
if time_start_brakehots > 11 then
time_start_brakehots = 11
end
if time_start_brakehots > 0 and time_start_brakehots < 10 then
set(brakehotson, 1)
else set(brakehotson, 0)
end



--ATGOTOV
  if get(ATGOT) == 0 then
  time_start_atgotovks = 0
  end
  if time_start_atgotovks > 11 then
  time_start_atgotovks = 11
  end
  if time_start_atgotovks > 0 and time_start_atgotovks < 10 then
  set(atgotovks, 1)
  else set(atgotovks, 0)
  end


--SPEEDDEG
  if get(SPEEDDEG) == 0 then
  time_start_speeddegs = 0
  end
  if time_start_speeddegs > 11 then
  time_start_speeddegs = 11
  end
  if time_start_speeddegs > 0 and time_start_speeddegs < 10 then
  set(speeddegs, 1)
  else set(speeddegs, 0)
  end


--LNAV
  if get(LNAVAP) == 0 then
  time_start_lnavrec = 0
  end
  if time_start_lnavrec > 11 then
  time_start_lnavrec = 11
  end
  if time_start_lnavrec > 0 and time_start_lnavrec < 10 then
  set(lnavrec, 1)
  else set(lnavrec, 0)
  end

--LNAV-PODG
  if get(GOTOV) == 0 then
  time_start_podg = 0
  end
  if time_start_podg > 11 then
  time_start_podg = 11
  end
  if time_start_podg > 0 and time_start_podg < 10 then
  set(podg, 1)
  else set(podg, 0)
  end


--GATRK
  if get(GATRAK) < 2 then
  time_start_gatrks = 0
  end
  if time_start_gatrks > 16 then
  time_start_gatrks = 16
  end
  if time_start_gatrks > 0 and time_start_gatrks < 15 then
  set(gatrks, 1)
  else set(gatrks, 0)
  end

--DOOR
  if get(DOOROK) == 0 then
  time_start_doorops = 0
  end
  if time_start_doorops > 11 then
  time_start_doorops = 11
  end
  if time_start_doorops > 0 and time_start_doorops < 10 then
  set(doorops, 1)
  else set(doorops, 0)
  end

--EXT POWER
  if get(EXTPOW) == 0 then
  time_start_extpwrs = 0
  end
  if time_start_extpwrs > 11 then
  time_start_extpwrs = 11
  end
  if time_start_extpwrs > 0 and time_start_extpwrs < 10 then
  set(extpwrs, 1)
  else set(extpwrs, 0)
  end

--PARK BRK
  if get(PARKB) == 0 then
  time_start_parkbrks = 0
  end
  if time_start_parkbrks > 11 then
  time_start_parkbrks = 11
  end
  if time_start_parkbrks > 0 and time_start_parkbrks < 10 then
  set(parkbrks, 1)
  else set(parkbrks, 0)
  end

--APU BLEED
  if get(APUB) == 0 then
  time_start_apubleedoks = 0
  end
  if time_start_apubleedoks > 11 then
  time_start_apubleedoks = 11
  end
  if time_start_apubleedoks > 0 and time_start_apubleedoks < 10 then
  set(apubleedoks, 1)
  else set(apubleedoks, 0)
  end

--ELEC APU
  if get(ELAPU) == 0 then
  time_start_elecapus = 0
  end
  if time_start_elecapus > 11 then
  time_start_elecapus = 11
  end
  if time_start_elecapus > 0 and time_start_elecapus < 10 then
  set(elecapus, 1)
  else set(elecapus, 0)
  end

--SEAT BELTS
  if get(SEAT) == 0 then
  time_start_seatbelta = 0
  end
  if time_start_seatbelta > 11 then
  time_start_seatbelta = 11
  end
  if time_start_seatbelta > 0 and time_start_seatbelta < 10 then
  set(seatbelta, 1)
  else set(seatbelta, 0)
  end

--NO SMOKING
  if get(NOSMOK) == 0 then
  time_start_nosmoking = 0
  end
  if time_start_nosmoking > 11 then
  time_start_nosmoking = 11
  end
  if time_start_nosmoking > 0 and time_start_nosmoking < 10 then
  set(nosmoking, 1)
  else set(nosmoking, 0)
  end

-- IRS IN ALIGN is driven only by adirs/irs_aligning in the panel.
-- Readiness is not an alignment memo; there is no completion banner.
  set(irsona, 0)

--TAKEOFF-TEST
  if get(TAKEOK) == 0 then
  time_start_takeoffon = 0
  end
  if time_start_takeoffon > 11 then
  time_start_takeoffon = 11
  end
  if time_start_takeoffon > 0 and time_start_takeoffon < 10 then
  set(takeoffon, 1)
  else set(takeoffon, 0)
  end

--LANDING-TEST
  if get(LANDOK) == 0 then
  time_start_landon = 0
  end
  if time_start_landon > 11 then
  time_start_landon = 11
  end
  if time_start_landon > 0 and time_start_landon < 10 then
  set(landon, 1)
  else set(landon, 0)
  end

-- Only the powered IRS/ADS channels in power.lua establish readiness.
-- No independent timer may bypass their switches or loss of supply.
  set(starton, get(adirsPfdReady))
  set(startnd, get(adirsNdReady))


--AT
  if get(ATHR) == 0 then
  time_start = 0
  end
  if time_start > 11 then
  time_start = 11
  end
  if time_start > 0 and time_start < 10 then
  set(trmodes, 1)
  else set(trmodes, 0)
  end

--DES (driven by shared dataref from FBW.lua)
  local des_active = get(activeVertMode) == 2
  if not des_active then
  time_start_desdcs = 0
  end
  if time_start_desdcs > 11 then
  time_start_desdcs = 11
  end
  if time_start_desdcs > 0 and time_start_desdcs < 10 then
  set(desdcs, 1)
  else set(desdcs, 0)
  end

--CLB (driven by shared dataref from FBW.lua)
  local clb_active = get(activeVertMode) == 1
  if not clb_active then
  time_start_climbs = 0
  end
  if time_start_climbs > 11 then
  time_start_climbs = 11
  end
  if time_start_climbs > 0 and time_start_climbs < 10 then
  set(climbs, 1)
  else set(climbs, 0)
  end

--FD
  if get(FD) == 0 then
  time_start_fd = 0
  end
  if time_start_fd > 11 then
  time_start_fd = 11
  end
  if time_start_fd > 0 and time_start_fd < 10 then
  set(fdmodes, 1)
  else set(fdmodes, 0)
  end

--MACH
  if get(MACHA) == 0 then
  time_start_macha = 0
  end
  if time_start_macha > 11 then
  time_start_macha = 11
  end
  if time_start_macha > 0 and time_start_macha < 10 then
  set(machmodes, 1)
  else set(machmodes, 0)
  end

--APP
  if get(APPH) == 0 then
  time_start_apph = 0
  end
  if time_start_apph > 11 then
  time_start_apph = 11
  end
  if time_start_apph > 0 and time_start_apph < 10 then
  set(appmodes, 1)
  else set(appmodes, 0)
  end

--ALT (FMA-only capture indication; AP control remains unchanged)
  local managed = get(activeVertMode) > 0
  if managed then
  managedVerticalLast = true
  altCaptureIndication = false
  elseif managedVerticalLast then
  altCaptureIndication = math.abs(get(ALTAP)-get(altCur)) <= 100
  managedVerticalLast = false
  end
  if get(VSON) < 2 or math.abs(get(vviCmd)) > 50
  or (not managed and math.abs(get(ALTAP)-get(altCur)) > 250) then
  altCaptureIndication = false
  end
  local alt_mode = get(activeVertMode) == 0 and (get(ALTA) >= 2 or altCaptureIndication)
  if not alt_mode then
  time_start_alth = 0
  end
  if time_start_alth > 11 then
  time_start_alth = 11
  end
  if time_start_alth > 0 and time_start_alth < 10 then
  set(alth, 1)
  else set(alth, 0)
  end

--AP
  if get(AUTOP) < 2 then
  time_start_autop = 0
  end
  if time_start_autop > 11 then
  time_start_autop = 11
  end
  if time_start_autop > 0 and time_start_autop < 10 then
  set(autop, 1)
  else set(autop, 0)
  end

--HDG
  if get(HDGON) < 2 then
  time_start_hdgrec = 0
  end
  if time_start_hdgrec > 11 then
  time_start_hdgrec = 11
  end
  if time_start_hdgrec > 0 and time_start_hdgrec < 10 then
  set(hdgrec, 1)
  else set(hdgrec, 0)
  end


--GS*
  if get(GSSTAR) < 1 then
  time_start_gsstarrec = 0
  end
  if time_start_gsstarrec > 11 then
  time_start_gsstarrec = 11
  end
  if time_start_gsstarrec > 0 and time_start_gsstarrec < 10 then
  set(gsstarrec, 1)
  else set(gsstarrec, 0)
  end

--GS
  if get(GSON) < 2 then
  time_start_gsonl = 0
  end
  if time_start_gsonl > 11 then
  time_start_gsonl = 11
  end
  if time_start_gsonl > 0 and time_start_gsonl < 10 then
  set(gsonl, 1)
  else set(gsonl, 0)
  end

--VS (manual V/S only; captured ALT indication has priority)
  local manual_vs = get(VSON) >= 2 and get(activeVertMode) == 0 and not altCaptureIndication and get(ALTA) < 2

  if not manual_vs then
  time_start_vsmodes = 0
  end
  if time_start_vsmodes > 11 then
  time_start_vsmodes = 11
  end
  if time_start_vsmodes > 0 and time_start_vsmodes < 10 then
  set(vsmodes, 1)
  else set(vsmodes, 0)
  end

--THRUST

  if get(RAALT) < 1000 and get(TOGAT) == 0 and get(TOGAN1) > 85 then
  set(thrust, 1)
  end
  if get(thrust) == 0 then
  time_start_thrust = 0
  end
  if time_start_thrust > 11 then
  time_start_thrust = 11
  end
  if time_start_thrust > 0 and time_start_thrust < 10 then
  set(thrust, 1)
  else set(thrust, 0)
  end

--TO

  if get(RAALT) < 1000 and get(TOGAT) == 0 and get(TOGAN1) > 89 then
  set(thrustto, 1)
  end
  if get(thrustto) == 0 then
  time_start_thrustto = 0
  end
  if time_start_thrustto > 11 then
  time_start_thrustto = 11
  end
  if time_start_thrustto > 0 and time_start_thrustto < 10 then
  set(thrustto, 1)
  else set(thrustto, 0)
  end







time_last = time_now
end

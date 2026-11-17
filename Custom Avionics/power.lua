defineProperty("frame_time", globalPropertyf("frame_time")) -- frame time
defineProperty("apu_status", globalPropertyf("sim/cockpit2/electrical/APU_running"))
defineProperty("gpu", globalPropertyf("elec/gpu1"))
defineProperty("gpu2", globalPropertyf("elec/gpu2"))
defineProperty("GPU", globalPropertyf("sim/cockpit/electrical/gpu_on"))
defineProperty("batt", globalPropertyf("sim/cockpit/electrical/battery_on"))
defineProperty("ENGNL", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("ENGNR", globalPropertyf("sim/flightmodel/engine/ENGN_N1_[1]"))
defineProperty("ENGNA", globalPropertyf("sim/cockpit2/electrical/APU_N1_percent"))
ENGN={ENGNL, ENGNR, ENGNA}

-- Engine generators are driven by the core/accessory gearbox (N2).
-- Ground idle N1 is about 24.3 percent and must not disconnect them.
local engineN2 = {
    globalPropertyf("sim/flightmodel/engine/ENGN_N2_[0]"),
    globalPropertyf("sim/flightmodel/engine/ENGN_N2_[1]")
}
local generatorRpm = {engineN2[1], engineN2[2], ENGNA}
local ENGINE_GENERATOR_MIN_N2 = 50.0

defineProperty("power", globalPropertyf("power"))
defineProperty("load0", globalPropertyf("elec/load"))
defineProperty("load1", globalPropertyf("elec/lighting/load"))
defineProperty("load2", globalPropertyf("elec/aircond/load"))
defineProperty("load3", globalPropertyf("elec/AP/load"))
defineProperty("load4", globalPropertyf("elec/apu/load"))
defineProperty("load5", globalPropertyf("elec/fuel/load"))
defineProperty("load6", globalPropertyf("elec/hyd/load"))
local load={load2, load3, load4, load5, load6}

defineProperty("AClV", globalPropertyf("elec/AClV"))
defineProperty("ACrV", globalPropertyf("elec/ACrV"))
defineProperty("DClV", globalPropertyf("elec/DClV"))
defineProperty("DCrV", globalPropertyf("elec/DCrV"))


defineProperty("AClA", globalPropertyf("elec/AClA"))
defineProperty("ACrA", globalPropertyf("elec/ACrA"))
defineProperty("DClA", globalPropertyf("elec/DClA"))
defineProperty("DCrA", globalPropertyf("elec/DCrA"))

defineProperty("apuS", globalPropertyf("apu/start"))
defineProperty("bapuS", globalPropertyf("but/apu/start"))
defineProperty("apuW", globalPropertyf("apu/sw"))
defineProperty("R2", globalPropertyf("fuel/butR2"))
defineProperty("L2", globalPropertyf("fuel/butL2"))
defineProperty("cross", globalPropertyf("fuel/cross"))
defineProperty("apu_switch", globalPropertyf("sim/cockpit/engine/APU_switch"))
defineProperty("ext2", globalPropertyf("sim/cockpit2/engine/actuators/fire_extinguisher_on[2]"))

defineProperty("bat1",globalPropertyf("elec/bat1"))
defineProperty("bat2",globalPropertyf("elec/bat2"))
defineProperty("bat3",globalPropertyf("elec/bat3"))
defineProperty("bat4",globalPropertyf("elec/bat4"))
defineProperty("genL",globalPropertyf("elec/genL"))
defineProperty("genR",globalPropertyf("elec/genR"))
defineProperty("genA",globalPropertyf("elec/genA"))
defineProperty("galley",globalPropertyf("elec/galley"))
defineProperty("ext",globalPropertyf("elec/ext"))
defineProperty("disc1",globalPropertyf("elec/disc1"))
defineProperty("disc2",globalPropertyf("elec/disc2"))
defineProperty("disc3",globalPropertyf("elec/disc3"))
local bat={bat1, bat2, bat3, bat4}
local gen={genL, genR, genA}
local genDisc={disc1, disc2, disc3}

defineProperty("B1",globalPropertyf("sim/cockpit2/electrical/battery_on[0]"))
defineProperty("B2",globalPropertyf("sim/cockpit2/electrical/battery_on[1]"))
defineProperty("B3",globalPropertyf("sim/cockpit2/electrical/battery_on[2]"))
defineProperty("B4",globalPropertyf("sim/cockpit2/electrical/battery_on[3]"))
local B={B1, B2, B3, B4}

defineProperty("avionics", globalPropertyf("sim/cockpit2/switches/avionics_power_on"))
defineProperty("tie", globalPropertyf("sim/cockpit2/electrical/cross_tie"))

defineProperty("biv1", globalPropertyf("elec/bat1v"))
defineProperty("biv2", globalPropertyf("elec/bat2v"))
defineProperty("biv3", globalPropertyf("elec/bat3v"))
defineProperty("biv4", globalPropertyf("elec/bat4v"))
local BV={biv1, biv2, biv3, biv4}

defineProperty("ba1", globalPropertyf("elec/bat1load"))
defineProperty("ba2", globalPropertyf("elec/bat2load"))
defineProperty("ba3", globalPropertyf("elec/bat3load"))
defineProperty("ba4", globalPropertyf("elec/bat4load"))
local BA={ba1, ba2, ba3, ba4}

defineProperty("bc1", globalPropertyf("elec/batcap1"))
defineProperty("bc2", globalPropertyf("elec/batcap2"))
defineProperty("bc3", globalPropertyf("elec/batcap3"))
defineProperty("bc4", globalPropertyf("elec/batcap4"))

local BC={bc1, bc2, bc3, bc4}

defineProperty("BL0", globalPropertyf("sim/cockpit2/electrical/bus_load_amps[0]"))
defineProperty("BL1", globalPropertyf("sim/cockpit2/electrical/bus_load_amps[1]"))
local BL={BL0, BL1}

defineProperty("fail1", globalPropertyf("sim/operation/failures/rel_esys"))
defineProperty("fail2", globalPropertyf("sim/operation/failures/rel_esys2"))

defineProperty("GA", globalPropertyf("sim/cockpit/electrical/generator_apu_on"))
defineProperty("GL", globalPropertyf("sim/cockpit/electrical/generator_on[0]"))
defineProperty("GR", globalPropertyf("sim/cockpit/electrical/generator_on[1]"))
local generators={GL, GR, GA}

defineProperty("failL", globalPropertyf("elec/genfailL"))
defineProperty("failR", globalPropertyf("elec/genfailR"))
defineProperty("failA", globalPropertyf("elec/genfailA"))
local genfail={failL, failR, failA}

defineProperty("rfailL", globalPropertyf("sim/operation/failures/rel_genera0"))
defineProperty("rfailR", globalPropertyf("sim/operation/failures/rel_genera1"))
defineProperty("rfailA", globalPropertyf("sim/operation/failures/rel_genera2"))
local rfail={rfailL, rfailR, rfailA}

defineProperty("genlV", globalPropertyf("elec/genlV"))
defineProperty("genrV", globalPropertyf("elec/genrV"))
defineProperty("genaV", globalPropertyf("elec/genaV"))
local genV={genlV, genrV, genaV}

defineProperty("genlP", globalPropertyf("elec/genlP"))
defineProperty("genrP", globalPropertyf("elec/genrP"))
defineProperty("genaP", globalPropertyf("elec/genaP"))
local genPer={genlP, genrP, genaP}

defineProperty("genlF", globalPropertyf("elec/genlF"))
defineProperty("genrF", globalPropertyf("elec/genrF"))
defineProperty("genaF", globalPropertyf("elec/genaF"))
local genHz={genlF, genrF, genaF}

defineProperty("voltmeter", globalPropertyf("misc/voltmeter"))
defineProperty("volt", globalPropertyf("misc/volt"))

defineProperty("genE", globalPropertyf("elec/genE"))
defineProperty("geneV", globalPropertyf("elec/geneV"))
defineProperty("geneP", globalPropertyf("elec/geneP"))

defineProperty("inverter", globalPropertyf("sim/cockpit2/electrical/inverter_on[0]"))
defineProperty("invButton", globalPropertyf("but/elec/avio"))
defineProperty("invFailure", globalPropertyf("sim/operation/failures/rel_invert0"))
defineProperty("leftBusVolts", globalPropertyf("sim/cockpit2/electrical/bus_volts[0]"))
defineProperty("rightBusVolts", globalPropertyf("sim/cockpit2/electrical/bus_volts[1]"))
defineProperty("gpuSupplyVolts", globalPropertyf("sim/cockpit2/electrical/GPU_generator_volts"))

-- RRJ-95B RLE 2.24.10 p.5/13 and 2.24.20 p.2; ATA 24 Electrical L1:
-- ST INV: L DC ESS 1 -> 115 V / 400 Hz AC ESS INV, alternate R AC ESS 2.
-- This ACF has two native DC buses, not a separate native AC ESS INV bus.
-- Keep selection, converter output and the essential-bus supply distinct.
local invInputV = createGlobalPropertyf("elec/inv/input_volts", 0)
local invOutputV = createGlobalPropertyf("elec/inv/output_volts", 0)
local invOutputHz = createGlobalPropertyf("elec/inv/output_hz", 0)
local invFault = createGlobalPropertyf("elec/inv/fault", 0)
local invEssV = createGlobalPropertyf("elec/ac_ess_inv/volts", 0)
local invEssHz = createGlobalPropertyf("elec/ac_ess_inv/hz", 0)
local invEssSource = createGlobalPropertyf("elec/ac_ess_inv/source", 0)
-- Source: 0 = unpowered; 1 = ST INV; 2 = R AC ESS 2.

local invInitialized = false
local avionicsSupplyWasPresent = nil
local startupEpoch = globalPropertyf("startup/state_epoch")
local startupHot = globalPropertyf("startup/engines_running")
local paused = globalPropertyi("sim/time/paused")
local adirsOnGround = globalPropertyi("sim/flightmodel/failures/onground_any")
local adirsGroundSpeed = globalPropertyf("sim/flightmodel/position/groundspeed")
local adirsLatitude = globalPropertyd("sim/flightmodel/position/latitude", 0)
local powerStartupEpoch = nil

-- RLE 2.34.20: switch selection is independent of electrical availability.
-- 0 = selected ON (blank button), 1 = selected OFF. Do not write selections
-- when power is lost. Initial alignment requires uninterrupted power.
-- RLE: 5-10 minutes at latitudes up to 70 degrees; 17 minutes above 70.
-- Keep the requested seven-minute duration within the normal-latitude range.
-- Capture the duration for each alignment; latitude changes must not invalidate
-- a completed NAV channel. Repeat alignment requires 1, 2, 3 in order, each
-- OFF for at least three seconds, with no two channels OFF simultaneously.
local ALIGN_NORMAL_SECONDS = 420
local ALIGN_HIGH_LAT_SECONDS = 1020
local REALIGN_OFF_SECONDS = 3
local function alignmentSecondsAtPosition()
    return math.abs(get(adirsLatitude)) > 70
        and ALIGN_HIGH_LAT_SECONDS or ALIGN_NORMAL_SECONDS
end
local realignStep = 0
local realignOffSeconds = 0
local realignArmed = false
-- Simulator initialization only, not an IRU power-loss tolerance. Native bus
-- voltages can briefly disappear after the initial engines-running snapshot.
-- Hand that preset over to normal power-loss logic after one stable powered
-- second, or after three simulated seconds at most. IRS OFF or removal of all
-- selected electrical sources cancels the preset immediately.
local STARTUP_STABLE_SECONDS = 1
local STARTUP_MAX_SECONDS = 3
-- Simulator standstill tolerance in m/s, not an aircraft certification value.
local STANDSTILL_SPEED = 0.05
local adirsPowered = createGlobalPropertyf("adirs/powered", 0)
local irsReady = createGlobalPropertyf("adirs/irs_ready", 0)
-- RLE 2.34.85 p.5: at least one powered IRS is still in alignment. This may
-- coexist with usable navigation from another, already aligned channel.
local irsAligning = createGlobalPropertyf("adirs/irs_aligning", 0)
local adsReady = createGlobalPropertyf("adirs/ads_ready", 0)
local pfdReady = createGlobalPropertyf("adirs/pfd_ready", 0)
local channels = {}
for i = 1, 3 do
    channels[i] = {
        irsSwitch = globalPropertyf("irs" .. i),
        adsSwitch = globalPropertyf("adr" .. i),
        elapsed = 0,
        requiredSeconds = ALIGN_NORMAL_SECONDS,
        startupPreset = false,
        startupSeconds = 0,
        startupStableSeconds = 0,
        aligned = createGlobalPropertyf("adirs/irs" .. i .. "/aligned", 0),
        aligning = createGlobalPropertyf("adirs/irs" .. i .. "/aligning", 0),
        seconds = createGlobalPropertyf("adirs/irs" .. i .. "/alignment_seconds", 0),
        adsValid = createGlobalPropertyf("adirs/ads" .. i .. "/valid", 0),
        irsOff = createGlobalPropertyf("adirs/irs" .. i .. "/off_light", 0),
        adsOff = createGlobalPropertyf("adirs/ads" .. i .. "/off_light", 0)
    }
end

local function setIfChanged(property, value)
    if get(property) ~= value then set(property, value) end
end

local function finiteVoltage(property)
    local v = get(property)
    if v ~= v or v == math.huge or v == -math.huge or v < 0 then return 0 end
    return v
end

local function updateInverterAndAvionics()
    if not invInitialized then
        invInitialized = true
        set(invButton, 0) -- ON exactly once per component/aircraft load.
    end

    local selected = get(invButton) < 0.5
    setIfChanged(inverter, selected and 1 or 0)

    -- In this two-bus ACF, bus 0 is the left DC supply; bus 1 is the right.
    -- No battery-switch condition is used: a generator/TRU or GPU may feed DC.
    local leftV = finiteVoltage(DClV)
    local rightV = finiteVoltage(DCrV)
    local failed = get(invFailure) == 6
    -- >1 V is only an energized-bus test, not a claimed SSJ undervoltage limit.
    local supplying = selected and not failed and leftV > 1
    local acSourcePresent = get(GL) == 1 or get(GR) == 1 or get(GA) == 1
        or get(genE) == 1 or (get(GPU) == 1 and finiteVoltage(gpuSupplyVolts) > 1)
    local backupAvailable = acSourcePresent and rightV > 1
    local source = supplying and 1 or (backupAvailable and 2 or 0)

    setIfChanged(invInputV, leftV)
    setIfChanged(invOutputV, supplying and 115 or 0)
    setIfChanged(invOutputHz, supplying and 400 or 0)
    setIfChanged(invFault, failed and 1 or 0)
    setIfChanged(invEssSource, source)
    setIfChanged(invEssV, source > 0 and 115 or 0)
    setIfChanged(invEssHz, source > 0 and 400 or 0)

    -- Compatibility for existing instruments: electrical supply, not INV,
    -- controls the native avionics master.  Write on supply transitions only,
    -- leaving e.g. aircond.lua's avionics-overheat trip effective between them.
    local hasSupply = get(power) == 1 and (leftV > 1 or rightV > 1)
    if avionicsSupplyWasPresent ~= hasSupply then
        avionicsSupplyWasPresent = hasSupply
        setIfChanged(avionics, hasSupply and 1 or 0)
    end
    -- No source means no avionics, even if another component sets the master.
    if not hasSupply then setIfChanged(avionics, 0) end
end

local function updateAdirs(sourcePresent)
    local supplied = get(power) == 1
    local dt = get(frame_time)
    if dt ~= dt or dt < 0 or dt == math.huge or get(paused) == 1 then dt = 0 end
    local speed = get(adirsGroundSpeed)
    local stationary = get(adirsOnGround) > 0.5 and speed == speed
        and math.abs(speed) <= STANDSTILL_SPEED
    local restartAlignment = false
    local offCount = 0
    for i = 1, 3 do
        if get(channels[i].irsSwitch) >= 0.5 then offCount = offCount + 1 end
    end
    if not sourcePresent or not supplied then
        realignStep = 0
        realignOffSeconds = 0
        realignArmed = false
    elseif offCount > 1 then
        realignStep = 0
        realignOffSeconds = 0
    elseif realignArmed and realignStep % 2 == 1 then
        realignOffSeconds = math.min(REALIGN_OFF_SECONDS, realignOffSeconds + dt)
    end
    -- Process switch edges before updating any channel, so the final IRS 3 ON
    -- resets the entire system in the same frame. Wrong-order edges cancel it.
    for i = 1, 3 do
        local c = channels[i]
        local selected = get(c.irsSwitch) < 0.5
        if c.previousSelected ~= nil and selected ~= c.previousSelected
            and supplied and realignArmed and offCount <= 1 then
            local expectedChannel = math.floor(realignStep / 2) + 1
            local expectedOn = realignStep % 2 == 1
            if i == expectedChannel and selected == expectedOn
                -- Allow only floating-point rounding at the three-second edge.
                and (not expectedOn or realignOffSeconds + 0.000001 >= REALIGN_OFF_SECONDS) then
                realignStep = realignStep + 1
                realignOffSeconds = 0
                if realignStep == 6 then
                    restartAlignment = true
                    realignStep = 0
                    realignArmed = false
                    local requiredSeconds = alignmentSecondsAtPosition()
                    for j = 1, 3 do
                        channels[j].elapsed = 0
                        channels[j].requiredSeconds = requiredSeconds
                        channels[j].startupPreset = false
                    end
                end
            else
                realignStep = (i == 1 and not selected) and 1 or 0
                realignOffSeconds = 0
            end
        end
        c.previousSelected = selected
    end
    local anyIrs, anyAds, anyAligning = false, false, false
    setIfChanged(adirsPowered, supplied and 1 or 0)
    for i = 1, 3 do
        local c = channels[i]
        local selected = get(c.irsSwitch) < 0.5
        local enabled = supplied and selected
        if c.startupPreset then
            c.startupSeconds = c.startupSeconds + dt
            c.startupStableSeconds = supplied and (c.startupStableSeconds + dt) or 0
            if not selected or not sourcePresent
                or c.startupStableSeconds >= STARTUP_STABLE_SECONDS
                or c.startupSeconds >= STARTUP_MAX_SECONDS then
                c.startupPreset = false
            end
        end
        if not sourcePresent or (not supplied and not c.startupPreset) then
            c.elapsed = 0
        elseif not selected then
            -- OFF removes channel validity. A completed alignment is retained
            -- until the complete ordered reset; unfinished alignment is lost.
            if c.elapsed < c.requiredSeconds then c.elapsed = 0 end
        elseif enabled and c.elapsed < c.requiredSeconds and not restartAlignment then
            if stationary then
                if c.elapsed == 0 then c.requiredSeconds = alignmentSecondsAtPosition() end
                c.elapsed = math.min(c.requiredSeconds, c.elapsed + dt)
            else
                -- An interrupted ground alignment must start again at rest.
                -- Already aligned NAV channels continue to operate in motion.
                c.elapsed = 0
            end
        end
        local aligned = enabled and c.elapsed >= c.requiredSeconds
        local aligning = enabled and not aligned
        local adc = supplied and get(c.adsSwitch) < 0.5
        setIfChanged(c.aligned, aligned and 1 or 0)
        setIfChanged(c.aligning, aligning and 1 or 0)
        setIfChanged(c.seconds, c.elapsed)
        setIfChanged(c.adsValid, adc and 1 or 0)
        setIfChanged(c.irsOff, supplied and not selected and 1 or 0)
        setIfChanged(c.adsOff, supplied and not adc and 1 or 0)
        anyIrs = anyIrs or aligned
        anyAds = anyAds or adc
        anyAligning = anyAligning or aligning
    end
    if supplied and not realignArmed and not restartAlignment then
        local allComplete = true
        for i = 1, 3 do
            allComplete = allComplete and channels[i].elapsed >= channels[i].requiredSeconds
        end
        if allComplete then realignArmed = true; realignStep = 0 end
    end
    setIfChanged(irsReady, anyIrs and 1 or 0)
    setIfChanged(irsAligning, anyAligning and 1 or 0)
    setIfChanged(adsReady, anyAds and 1 or 0)
    setIfChanged(pfdReady, anyIrs and anyAds and 1 or 0)
end



defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))
defineProperty("dsp5", globalPropertyf("DSP5"))
defineProperty("dsp6", globalPropertyf("DSP6"))
defineProperty("lock3", globalPropertyf("prep/lock3"))

-- SSJ temperature model v23; fixed native idle base + separate throttle floor v26.
-- N1/N2, fuel flow, thrust, controls and the reverse axis remain native.
-- 24.3/69/570 and 12+40 seconds are model targets, not certified schedules.
local IDLE_N1, IDLE_N2, IDLE_EGT_C = 24.3, 69.0, 570.0
-- Normal TOGA thermal target, independent of the native 1450 F reference
-- and of the published 972 C maximum. This is model calibration.
local TOGA_EGT_C = 850.0
local idleClock = globalPropertyf("sim/time/total_flight_time_sec")
local idlePreviousClock = get(idleClock)
local idleAmbient = globalPropertyf("sim/weather/temperature_ambient_c")
local idleEgtIsC = globalPropertyi("sim/aircraft/engine/acf_EGT_is_C")
local idleIttIsC = globalPropertyi("sim/aircraft/engine/acf_ITT_is_C")
local idleEgtReference = globalPropertyf("sim/aircraft/engine/acf_max_EGT")
local idleIttReference = globalPropertyf("sim/aircraft/engine/acf_max_ITT")
local idleLow = globalPropertyf("sim/aircraft2/engine/low_idle_ratio")
local idleHigh = globalPropertyf("sim/aircraft2/engine/high_idle_ratio")
local idleGovernorMinimum = globalPropertyf("sim/aircraft/engine/min_N2_jet_governor")
local idleThrottleOverride = globalPropertyi("sim/operation/override/override_throttles")
local temperatureOverride = globalPropertyi("sim/operation/override/override_itt_egt")
local thermalPreviousOverride = createGlobalPropertyi("eng/thermal_previous_override", get(temperatureOverride))
local thermalOwner = createGlobalPropertyi("eng/thermal_override_owned", 0)
local idleModelVersion = createGlobalPropertyi("eng/idle_model_version", 26)
local idleChannels = {}
for i = 0, 1 do
    local index = "[" .. i .. "]"
    idleChannels[i + 1] = {
        n1 = globalPropertyf("sim/flightmodel/engine/ENGN_N1_" .. index),
        n2 = globalPropertyf("sim/flightmodel/engine/ENGN_N2_" .. index),
        ff = globalPropertyf("sim/flightmodel/engine/ENGN_FF_" .. index),
        egt = globalPropertyf("sim/flightmodel/engine/ENGN_EGT_c" .. index),
        itt = globalPropertyf("sim/flightmodel/engine/ENGN_ITT_c" .. index),
        burning = globalPropertyi("sim/flightmodel2/engines/engine_is_burning_fuel" .. index),
        starter = globalPropertyi("sim/cockpit2/engine/actuators/starter_hit" .. index),
        throttle = globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio" .. index),
        throttleUse = globalPropertyf("sim/flightmodel/engine/ENGN_thro_use" .. index),
        jetLever = globalPropertyf("sim/cockpit2/engine/actuators/throttle_jet_rev_ratio" .. index),
        mixture = globalPropertyf("sim/cockpit2/engine/actuators/mixture_ratio" .. index),
        igniter = globalPropertyi("sim/cockpit2/engine/actuators/igniter_on" .. index),
        mode = globalPropertyi("sim/cockpit2/engine/actuators/prop_mode" .. index),
        starting = globalPropertyf(i == 0 and "eng/idleL" or "eng/idleR"),
        selector = globalPropertyf("sim/cockpit2/engine/actuators/idle_speed_ratio" .. index),
        hotFailure = globalPropertyi("sim/operation/failures/rel_hotsta" .. i),
        fireFailure = globalPropertyi("sim/operation/failures/rel_engfir" .. i),
        nextDiagnostic = 0,
        temperatureC = nil, startEpoch = nil, startBaseC = nil, startFinished = false,
        lastRawC = nil, faultTemperatureC = nil
    }
end

local function idleFinite(value)
    return type(value) == "number" and value == value
        and value ~= math.huge and value ~= -math.huge
end

local function idleClamp(value, low, high)
    return math.max(low, math.min(high, value))
end

local function idleSmooth(value)
    local x = idleClamp(value, 0, 1)
    return x * x * x * (x * (6 * x - 15) + 10)
end

local function idleC(raw, units)
    return get(units) == 1 and raw or (raw - 32) * 5 / 9
end

local function idleRaw(celsius, units)
    return get(units) == 1 and celsius or celsius * 9 / 5 + 32
end

local function idleApproach(current, target, dt, timeConstant, maxRate)
    local change = (target - current) * (1 - math.exp(-dt / timeConstant))
    return current + idleClamp(change, -maxRate * dt, maxRate * dt)
end

-- Native jet idle calibration from the user's working v23 log:
-- LO=HI=.6181 gave N1=24.29 / N2=68.99 at zero applied throttle.
-- Equal, fixed LO/HI prevent a native reset of idle_speed_ratio to 1 from
-- selecting the v25 HIGH=2.5 that drove N1 to 43. Never feed N1 into LO/HI.
local IDLE_FIXED_FUEL = 0.6167
local idleOriginalLow = createGlobalPropertyf("eng/idle_original_low", get(idleLow))
local idleOriginalHigh = createGlobalPropertyf("eng/idle_original_high", get(idleHigh))
local idleTrimOwner = createGlobalPropertyi("eng/idle_trim_owned", 0)
local idleTrimActive = createGlobalPropertyi("eng/idle_trim_active", 0)
local idleCoefficient = createGlobalPropertyf("eng/idle_coefficient", IDLE_FIXED_FUEL)
local idleCoreFloor = createGlobalPropertyi("eng/idle_core_floor", 0)
local idleTrimBlock = createGlobalPropertyi("eng/idle_trim_block", 5)
local idleReplay = globalPropertyi("sim/time/is_in_replay")
local idleBaseOwned = false
local idleFeedback = {}
for i = 1, 2 do
    local side = i == 1 and "L" or "R"
    idleFeedback[i] = {
        trim = createGlobalPropertyf("eng/idle_throttle_trim" .. side, 0),
        active = createGlobalPropertyi("eng/idle_floor_active" .. side, 0),
        block = createGlobalPropertyi("eng/idle_trim_block" .. side, 3),
        applied = createGlobalPropertyf("eng/idle_throttle_command" .. side, 0)
    }
end
-- Fuel-flow calibration v28: jet_SFC_takeoff is the native SI coefficient
-- (kg fuel / N thrust / second), NOT the Plane Maker/ACF lb/(lbf*hour) value.
-- Runtime v27 evidence: ACF .55 is read as about .0000155923 by this dataref.
-- Native full flow is TMAX_N * SFC_SI in kg/s. Convert ONLY the 340 kg/h target
-- to kg/s. Do not divide thrust by gravity or treat the native SFC as hourly.
-- Each engine's idle capacity remains 17000 N in culculations.lua v25.
-- This fixed SFC parameter contains no RUD/RPM/FF feedback from either engine.
-- X-Plane continues calculating native FF, start fuel and tank consumption.
local IDLE_FF_KGH, IDLE_CAPACITY_N = 340.0, 17000.0
local IDLE_FF_ORIGINAL_FALLBACK = 0.04 -- current ACF, used only to repair v27 corruption
local fuelIdleFraction = globalPropertyf("sim/aircraft/overflow/ff_rat_idle_JET")
local fuelTakeoffSfc = globalPropertyf("sim/aircraft/overflow/jet_SFC_takeoff")
local fuelIdleOriginal, fuelIdleCalibrated = nil, nil
local fuelIdleWarning = false
local function validFuelFraction(value)
    return idleFinite(value) and value > 0 and value <= 1
end
local function saveIdleFuelFactor()
    if fuelIdleOriginal ~= nil then return end
    local original = get(fuelIdleFraction)
    fuelIdleOriginal = validFuelFraction(original) and original or IDLE_FF_ORIGINAL_FALLBACK
end
local function updateIdleFuelFactor()
    if not fuelIdleCalibrated then
        local sfc = get(fuelTakeoffSfc)
        local fraction = nil
        -- This aircraft's native jet SFC is about 1.56e-5 kg/(N*s). Reject an
        -- uninitialized value or a Plane Maker-scale value such as .55.
        if idleFinite(sfc) and sfc >= 1e-7 and sfc <= 1e-3 then
            fraction = (IDLE_FF_KGH / 3600) / (IDLE_CAPACITY_N * sfc)
        end
        if not validFuelFraction(fraction) then
            if not validFuelFraction(get(fuelIdleFraction)) then
                saveIdleFuelFactor()
                setIfChanged(fuelIdleFraction, IDLE_FF_ORIGINAL_FALLBACK)
            end
            if not fuelIdleWarning then
                print(string.format("[SSJ FF v28] CALIBRATION_PENDING SFC_SI=%.12g; valid native idle fraction retained; no FF/control overrides", sfc))
                fuelIdleWarning = true
            end
            return
        end
        saveIdleFuelFactor()
        fuelIdleCalibrated = fraction
        fuelIdleWarning = false
        print(string.format("[SSJ FF v28] IDLE=%.0fkg/h per engine; FACTOR=%.7f SFC_KG_NS=%.12g FULL_FF_KGH=%.2f IDLE_TMAX=%.0fN; native FF/burn, v26 RPM control",
            IDLE_FF_KGH, fuelIdleCalibrated, sfc, IDLE_CAPACITY_N * sfc * 3600, IDLE_CAPACITY_N))
    end
    setIfChanged(fuelIdleFraction, fuelIdleCalibrated)
end
local function restoreIdleFuelFactor()
    if fuelIdleOriginal == nil then return end
    set(fuelIdleFraction, fuelIdleOriginal)
    fuelIdleOriginal, fuelIdleCalibrated = nil, nil
end
-- Repair the aircraft parameter during component loading, before the first
-- physics update. A SASL reload must not retain v27's 12578 or restore it later.
updateIdleFuelFactor()

local function updateNativeIdle(dt)
    if dt <= 0 or get(paused) ~= 0 or get(idleReplay) ~= 0 then return end
    updateIdleFuelFactor()
    if not idleBaseOwned then
        set(idleOriginalLow, get(idleLow))
        set(idleOriginalHigh, get(idleHigh))
        idleBaseOwned = true
        set(idleTrimOwner, 1)
    end
    -- Reassert constants if initialization code changes them; there is no
    -- average, minimum or state from either engine in these two assignments.
    -- OAT schedule: real engines idle at a higher fan speed on hot days and
    -- lower on cold days / at altitude (the RLE gives no idle table; the
    -- schedule follows the documented flat-rate behaviour, about +0.2 N1% per
    -- C above ISA, clamped so a hot day can never reach the v25 HIGH=2.5
    -- failure mode with N1 43 again).
    local oatC = get(idleAmbient)
    local oatDelta = 0
    if idleFinite(oatC) then
        oatDelta = math.max(-30, math.min(30, oatC - 15))
    end
    local idleFuel = math.max(0.55, math.min(0.72,
        IDLE_FIXED_FUEL + 0.002 * oatDelta))
    setIfChanged(idleLow, idleFuel)
    setIfChanged(idleHigh, idleFuel)
    setIfChanged(idleCoefficient, IDLE_FIXED_FUEL)
    setIfChanged(idleTrimActive, math.max(get(idleFeedback[1].active), get(idleFeedback[2].active)))
    setIfChanged(idleCoreFloor, 0)
    setIfChanged(idleTrimBlock, 5)
end
local function restoreIdleBase()
    if not idleBaseOwned then return end
    set(idleLow, get(idleOriginalLow))
    set(idleHigh, get(idleOriginalHigh))
    set(idleTrimOwner, 0)
    idleBaseOwned = false
end
function onAvionicsDone() restoreIdleFuelFactor(); restoreIdleBase() end
function onModuleDone() restoreIdleFuelFactor(); restoreIdleBase() end



-- SSJ v23 EGT ownership fix 1.
-- The SDK flag disables native EGT/ITT calculation; it does not identify a
-- temperature writer. An already enabled flag (hot load / SASL reload) must
-- not leave the SSJ thermal model inactive with TEMP_OWNER=0.
-- This aircraft owns EGT/ITT for its two main engines; the APU is separate.
-- Restore native temperature calculation on unload through the existing
-- avionics.lua cleanup. Do not preserve an orphaned enabled override.
set(thermalPreviousOverride, 0)
set(temperatureOverride, 1)
set(thermalOwner, 1)
print("[SSJ IDLE v27] LO=HI=.6181 base +0.002/C OAT schedule; N1 target=24.3 at ISA; own ENGN_thro_use floor applied last by starter.lua; no selector writes")

-- Operational limits from RRJ RLE 1.02.70 / 2.70.75 and EASA IM.A.176.
-- These are exceedance monitors, not invented in-flight engine cutoffs.
-- The existing aircraft has no MCT/TOGA/MAX rating selector. AUTO maps its
-- upper forward detent (>=.95) to TO/GA; ratingL/R can explicitly select
-- 0=MCT, 1=TO/GA, 2=MAX, -1=AUTO. This mapping is model calibration.
local samGround = globalPropertyi("sim/flightmodel/failures/onground_any")
local samOilIsC = globalPropertyi("sim/aircraft/engine/acf_oilT_is_C")
local samAirSpeed = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
local samFuelFreeze = createGlobalPropertyf("sam146/fuel_freeze_c", -47)
local samLimits = {}
for i, channel in ipairs(idleChannels) do
    local side, index = i == 1 and "L" or "R", "[" .. (i - 1) .. "]"
    local status = {channel = channel, ratingSeconds = 0, oilSeconds = 0, reverseSeconds = 0,
        lastFlags = nil, everRan = false, wasBurning = false, idleSeconds = 0,
        warmupSeconds = 300, stoppedAt = nil}
    status.rating = createGlobalPropertyi("sam146/rating" .. side, -1)
    status.oil = globalPropertyf("sim/flightmodel/engine/ENGN_oil_temp_c" .. index)
    status.oilPressure = globalPropertyf("sim/cockpit2/engine/indicators/oil_pressure_psi" .. index)
    status.oilQuantity = globalPropertyf("sim/cockpit2/engine/indicators/oil_quantity_ratio" .. index)
    status.fuelTemperature = globalPropertyf("sim/cockpit2/fuel/fuel_temp_at_oil_cooler" .. index)
    status.reverseEmergency = createGlobalPropertyi("sam146/reverse_emergency" .. side, 0)
    for _, name in ipairs({"n1_exceed", "n2_exceed", "egt_exceed", "rating_time_exceed",
        "oil_hot", "oil_overheat", "oil_pressure_low", "oil_quantity_low",
        "oil_too_cold_takeoff", "reverse_limit", "warmup_required", "fuel_temperature_limit"}) do
        status[name] = createGlobalPropertyi("sam146/" .. name .. side, 0)
    end
    status.ratingElapsed = createGlobalPropertyf("sam146/rating_seconds" .. side, 0)
    status.oilElapsed = createGlobalPropertyf("sam146/oil_hot_seconds" .. side, 0)
    status.egtLimit = createGlobalPropertyf("sam146/egt_limit" .. side, 928)
    samLimits[i] = status
end

local function updateSam146Limits(dt)
    local ground = get(samGround) == 1
    for i, s in ipairs(samLimits) do
        local c = s.channel
        local n1, n2 = get(c.n1), get(c.n2)
        local running = get(c.burning) == 1
        local starting = get(c.starting) > 0.5
        local lever = get(c.jetLever)
        local reverse = get(c.mode) == 3 or lever < -0.001
        local rating = get(s.rating)
        if rating < 0 then rating = lever >= 0.95 and 1 or 0 end
        local other = samLimits[i == 1 and 2 or 1].channel
        local engineOut = get(other.burning) ~= 1 and get(other.starting) <= 0.5
        local duration = rating == 2 and 300 or (engineOut and 600 or 300)
        if running and not starting and not reverse and rating > 0 then
            s.ratingSeconds = s.ratingSeconds + dt
        else s.ratingSeconds = 0 end
        local limit = starting and 830 or (rating > 0 and 972 or 928)
        local oilC = idleC(get(s.oil), samOilIsC)
        if running and oilC > 140 then s.oilSeconds = s.oilSeconds + dt
        else s.oilSeconds = 0 end
        if running and reverse then s.reverseSeconds = s.reverseSeconds + dt
        else s.reverseSeconds = 0 end

        if running and not s.wasBurning then
            -- Do not impose a fictitious cold warm-up on an engines-running
            -- spawn; a newly completed ground start uses the cold 5 min rule.
            s.idleSeconds = not s.everRan and not starting and 300 or 0
            s.warmupSeconds = s.stoppedAt and get(idleClock) - s.stoppedAt <= 9000 and 180 or 300
            s.everRan = true
        elseif not running and s.wasBurning then
            s.stoppedAt = get(idleClock)
        end
        if running and not starting and not reverse and math.abs(lever) <= 0.15 then
            s.idleSeconds = s.idleSeconds + dt
        end
        s.wasBurning = running
        local flags = {
            n1_exceed = running and n1 > 105,
            n2_exceed = running and n2 > 110,
            egt_exceed = running and idleC(get(c.egt), idleEgtIsC) > limit,
            rating_time_exceed = s.ratingSeconds > duration,
            oil_hot = running and oilC >= 140,
            oil_overheat = running and (oilC > 155 or s.oilSeconds > 900),
            oil_pressure_low = running and not starting and n2 >= 62.5 and get(s.oilPressure) < 13,
            oil_quantity_low = running and not ground and get(s.oilQuantity) < 0.60,
            oil_too_cold_takeoff = running and not starting and rating > 0 and oilC < 10,
            reverse_limit = reverse and (not ground or get(samAirSpeed) > 170 or s.reverseSeconds > 30
                or lever <= -0.95 and get(samAirSpeed) < 80 and get(s.reverseEmergency) ~= 1),
            warmup_required = running and not starting and ground and rating > 0 and s.idleSeconds < s.warmupSeconds,
            fuel_temperature_limit = running and (get(s.fuelTemperature) > 55
                or get(s.fuelTemperature) < math.max(-45, get(samFuelFreeze))),
        }
        local active = {}
        for name, condition in pairs(flags) do
            setIfChanged(s[name], condition and 1 or 0)
            if condition then active[#active + 1] = name end
        end
        table.sort(active)
        local description = table.concat(active, ",")
        if s.lastFlags ~= description then
            if description ~= "" or s.lastFlags and s.lastFlags ~= "" then
                print(string.format("[SSJ LIMIT v23] ENG%d %s N1=%.2f N2=%.2f EGT_LIMIT=%.0fC RATING=%d TIME=%.1fs OIL=%.1fC OIL_TIME=%.1fs",
                    i, description ~= "" and description or "CLEAR", n1, n2, limit, rating, s.ratingSeconds, oilC, s.oilSeconds))
            end
            s.lastFlags = description
        end
        setIfChanged(s.ratingElapsed, s.ratingSeconds)
        setIfChanged(s.oilElapsed, s.oilSeconds)
        setIfChanged(s.egtLimit, limit)
    end
end


local function updateEngineIdle(frameSeconds)
    local now = get(idleClock)
    local clockDt = now - idlePreviousClock
    idlePreviousClock = now
    if get(paused) == 1 then return end
    local elapsed = idleFinite(clockDt) and clockDt > 0 and clockDt or frameSeconds
    if not idleFinite(elapsed) or elapsed <= 0 then return end
    local dt = math.min(elapsed, 0.1)
    local ambient = get(idleAmbient)
    if not idleFinite(ambient) then ambient = 15 end

    updateNativeIdle(dt)

    for i, channel in ipairs(idleChannels) do
        local n1, n2 = get(channel.n1), get(channel.n2)
        local throttle, lever = get(channel.throttle), get(channel.jetLever)
        local mixture = get(channel.mixture)
        local starting = get(channel.starting) > 0.5
        local motoring = get(channel.starter) ~= 0
        local burning = get(channel.burning) == 1
        local validRpm = idleFinite(n1) and idleFinite(n2)
        local reverse = get(channel.mode) == 3 or (idleFinite(lever) and lever < -0.001)
        -- The combined jet lever is authoritative for the common REV/FWD axis.
        -- Read its IDLE detent; do not remap or write either throttle axis.
        local handleIdle = idleFinite(lever) and math.abs(lever) <= 0.015
        local selectedIdle = not reverse and (starting or handleIdle)
        local canHoldIdle = validRpm and selectedIdle and (starting or burning and n2 >= 51)

        if get(thermalOwner) == 1 then
            setIfChanged(temperatureOverride, 1)
            local rawC = idleC(get(channel.egt), idleEgtIsC)
            if not channel.temperatureC then
                channel.temperatureC = idleFinite(rawC) and rawC or ambient
            end
            -- Preserve an externally injected over-temperature. Never cap or
            -- filter away a real selected hot-start/fire failure.
            if channel.lastRawC and idleFinite(rawC) and rawC >= 830
                and math.abs(rawC - channel.lastRawC) > 2 then
                channel.faultTemperatureC = rawC
                channel.temperatureC = rawC
            end
            local fueledStart = starting and idleFinite(mixture) and mixture > 0
                and get(channel.igniter) == 1
            if fueledStart and not channel.startEpoch and not channel.startFinished then
                channel.startEpoch = now - dt
                channel.startBaseC = channel.temperatureC
            elseif not fueledStart and not burning then
                channel.startEpoch = nil
                channel.startBaseC = nil
                channel.startFinished = false
            end

            local selectedFault = get(channel.hotFailure) == 6 or get(channel.fireFailure) == 6
            local targetC
            if selectedFault then
                targetC = 1000
                channel.temperatureC = idleApproach(channel.temperatureC, targetC, dt, 2, 100)
            elseif burning and channel.faultTemperatureC then
                channel.temperatureC = math.max(channel.temperatureC, channel.faultTemperatureC)
            elseif burning and channel.startEpoch and now - channel.startEpoch <= 40 then
                -- The requested warm-up is a continuous 40 s thermal curve.
                -- It is applied only after native combustion is confirmed.
                -- No single-frame light-off jump to the native 787 C peak.
                local seconds = now - channel.startEpoch
                local lightoffC = channel.startBaseC + (IDLE_EGT_C - channel.startBaseC) * 0.33
                if seconds < 6 then
                    targetC = channel.startBaseC + (lightoffC - channel.startBaseC)
                        * idleSmooth(seconds / 6)
                else
                    targetC = lightoffC + (IDLE_EGT_C - lightoffC)
                        * idleSmooth((seconds - 6) / 34)
                end
                channel.temperatureC = channel.temperatureC
                    + idleClamp(targetC - channel.temperatureC, -55 * dt, 55 * dt)
            elseif burning and validRpm then
                if channel.startEpoch then channel.startFinished = true end
                channel.startEpoch = nil
                channel.startBaseC = nil
                local referenceC = TOGA_EGT_C
                -- Above idle, follow actual native core speed with thermal lag.
                -- Reverser position, throttle axes and native RPM/FF are read only.
                local power = idleClamp((n2 - IDLE_N2) / (100 - IDLE_N2), 0, 1)
                targetC = IDLE_EGT_C + (referenceC - IDLE_EGT_C) * idleSmooth(power)
                if n2 > 100 then targetC = targetC + (n2 - 100) * 25 end
                channel.temperatureC = idleApproach(channel.temperatureC, targetC, dt, 8, 35)
            else
                channel.faultTemperatureC = nil
                local coolingSeconds = validRpm and n2 > 5 and 25 or 120
                channel.temperatureC = idleApproach(channel.temperatureC, ambient, dt, coolingSeconds, 35)
            end
            channel.lastRawC = channel.temperatureC
            setIfChanged(channel.egt, idleRaw(channel.temperatureC, idleEgtIsC))
            -- Keep ITT alive under the shared SDK override, using its existing
            -- model reference and its own C/F units (different from EGT here).
            local egtReferenceC = idleC(get(idleEgtReference), idleEgtIsC)
            local ittReferenceC = idleC(get(idleIttReference), idleIttIsC)
            local ittScale = 1
            if idleFinite(egtReferenceC) and idleFinite(ittReferenceC)
                and egtReferenceC > ambient + 1 and ittReferenceC > ambient then
                ittScale = (ittReferenceC - ambient) / (egtReferenceC - ambient)
            end
            local ittC = ambient + (channel.temperatureC - ambient) * ittScale
            setIfChanged(channel.itt, idleRaw(ittC, idleIttIsC))
        end

        if canHoldIdle and burning and not motoring and now >= channel.nextDiagnostic then
            local egtC = idleC(get(channel.egt), idleEgtIsC)
            local s = idleFeedback[i]
            print(string.format("[SSJ IDLE v26] ENG%d OAT=%.1f N1=%.2f N2=%.2f EGT=%.1fC RUD=%.4f USE=%.5f LAST_USE=%.5f TRIM=%.5f ACTIVE=%d BLOCK=%d LO=%.4f HI=%.4f SEL=%.4f START=%d THRO_OVERRIDE=%d FF_KGH=%.1f FF_FACTOR=%.7f",
                i, get(idleAmbient), n1, n2, egtC, throttle, get(channel.throttleUse), get(s.applied),
                get(s.trim), get(s.active), get(s.block), get(idleLow), get(idleHigh),
                get(channel.selector), starting and 1 or 0, get(idleThrottleOverride),
                3600 * get(channel.ff), get(fuelIdleFraction)))
            local nearTarget = math.abs(n1 - IDLE_N1) < 0.3
                and math.abs(n2 - IDLE_N2) < 0.3 and math.abs(egtC - IDLE_EGT_C) < 10
            channel.nextDiagnostic = now + (nearTarget and 60 or 5)
        end
    end
    updateSam146Limits(elapsed)
end

function update()
	local gennON=0
	local FT=get(frame_time)
	local a=get(apu_status)
	local g=get(gpu)
	updateEngineIdle(FT)
	if powerStartupEpoch ~= get(startupEpoch) then
		powerStartupEpoch = get(startupEpoch)
		invInitialized = false
		avionicsSupplyWasPresent = nil
		realignStep = 0
		realignOffSeconds = 0
		realignArmed = false
		for i = 1, 3 do
			channels[i].previousSelected = get(channels[i].irsSwitch) < 0.5
			channels[i].requiredSeconds = alignmentSecondsAtPosition()
			channels[i].elapsed = get(startupHot) == 1 and channels[i].requiredSeconds or 0
			channels[i].startupPreset = get(startupHot) == 1
			channels[i].startupSeconds = 0
			channels[i].startupStableSeconds = 0
		end
	end

	if get(ext)==0 then set(gpu, 0) end
	set(GPU, get(gpu))


	-- Batteries

	for i=1,4 do
		if get(BC[i])>0.5 then set(B[i], 1-get(bat[i]))
		else set(B[i], 0) set(BC[i], 0) end
	end
	-- The current two-bus model uses a common network for cockpit consumers.
	-- Any of BAT 1-4 can energize it; switches remain usable before power-up.
	if get(B[1])+get(B[2])+get(B[3])+get(B[4])>0 then set(tie, 1) end

	local TL=0
	local ac=0
	local dc=0
	for i=1,5 do TL=TL+get(load[i]) end
	set(load0, TL+get(BL[1])+get(BL[2])+(1-get(galley))*37)

	--- Bus load in Watt
	ac=get(load0)*27 --- AC load Watt
	dc=get(load1)*27--- DC load Watt


	--- Generation

	do -- generators can establish supply without batteries already ON
		
		for i=1,2 do
			if get(rfail[i])==0 and get(engineN2[i])>=ENGINE_GENERATOR_MIN_N2 then set(generators[i], 1-get(gen[i])) else set(generators[i], 0) end
			-- FAULT remains on below generator operating N2, including GEN OFF.
			-- OFF and FAULT are independent; existing panel power gates hide both when unpowered.
			if get(rfail[i])==6 or get(engineN2[i])<ENGINE_GENERATOR_MIN_N2 then set(genfail[i], 1) else set(genfail[i], 0) end
		end
		if get(rfail[3])==0 and get(ENGN[3])>30 then set(generators[3], get(gen[3])) else set(generators[3], 0) end
		if get(rfail[3])==6 or (get(ENGN[3])<30 and get(gen[3])==1) then set(genfail[3], 1) else set(genfail[3], 0) end

		gennON=get(generators[1])+get(generators[2])+get(generators[3])
		for i=1,3 do
			if get(generators[i])==1 then
				set(genV[i], 120*(1-2.73^(-0.15*get(generatorRpm[i]))))
				set(genPer[i], ((ac+dc)/gennON)/400)
				set(genHz[i], 400*(1-2.73^(-0.15*get(generatorRpm[i]))))
			else set(genV[i], 0) set(genHz[i], 0) 	set(genPer[i], 0)
			end
		end
	end

	-- Emergiency generator
	if get(rfail[1])==6 and get(rfail[2])==6 and get(generators[3])==0 and get(disc2)==0 and get(ENGN[1])>30 then
		set(genE, 1)
		set(geneP, (ac+dc)/200)
		set(geneV, 120*(1-2.73^(-0.15*get(ENGN[1]))))
	else set(genE, 0) set(geneP, 0) set(geneV, 0)
	end


	local genON=math.min(gennON,1)
	-- A spinning engine is not itself an electrical source. Require an
	-- enabled generator, charged connected battery, RAT, or connected GPU.
	local sourcePresent = gennON > 0 or get(genE)==1
		or (get(GPU)==1 and finiteVoltage(gpuSupplyVolts)>1)
		or get(B[1])+get(B[2])+get(B[3])+get(B[4])>0
	local leftDC = sourcePresent and finiteVoltage(leftBusVolts) or 0
	local rightDC = sourcePresent and finiteVoltage(rightBusVolts) or 0
	setIfChanged(power, (leftDC > 1 or rightDC > 1) and 1 or 0)
	--- Battery load in Watt
	local BloadWt={0, 0, 0, 0}
	local numbat=0
	for i=1,4 do numbat=numbat+get(B[i]) end
	for i=1,4 do if get(B[i])==1 then BloadWt[i]=(ac+dc)/numbat end end

	--- Battery voltage
	for i=1,4 do if get(B[i])==1 then set(BV[i], 27*(1-2.73^(-0.4*get(BC[i])))) else set(BV[i], 0) end end

	--- APU: L AUX, or R AUX with X FEED open.
	-- Check after battery contactors/voltages have been updated this frame.
	local apuFuelAvailable = get(L2)==1 or (get(R2)==1 and get(cross)==1)
	local apuStartPower = true
	for i=1,4 do
		apuStartPower = apuStartPower and get(B[i])==1 and finiteVoltage(BV[i])>24
	end
	-- The >24 V limit is a start condition. Do not stop an established APU
	-- just because batteries are disconnected or their voltage later drops.
	-- Requiring the previous RUN/START command excludes a coasting shutdown.
	local apuRunning = get(apu_status)==1 and get(ENGNA)>=90 and get(apu_switch)>0
	if get(apuW)==0 or not apuFuelAvailable or get(lock3)==1 or get(ext2)==1
		or (not apuRunning and not apuStartPower) then
		setIfChanged(apu_switch, 0)
		-- Cancel both copies: an inhibited/aborted request must not restart
		-- automatically when fuel or battery power becomes available again.
		setIfChanged(apuS, 0)
		setIfChanged(bapuS, 0)
	else
		setIfChanged(apu_switch, math.max(get(apuS)+1, 1))
	end

	--- Battery amperage
	if genON+get(genE)+get(gpu)==0 then
		for i=1,4 do if get(B[i])==1 then set(BA[i], -BloadWt[i]/get(BV[i])) else set(BA[i], 0) end end

		--- Battery capacity (minus)
		for i=1,4 do set(BC[i], math.min(get(BC[i])+(get(BA[i])+2*get(genE)*get(ENGN[1]))*FT/3600, 35)) end
	else
		for i=1,4 do if get(B[i])==1 then set(BA[i], BloadWt[i]/get(BV[i])) else set(BA[i], 0) end end
		--- Battery capacity (minus)
		for i=1,4 do set(BC[i], math.min(get(BC[i])+(-get(BA[i])+2*get(genE)*get(ENGN[1])+200*gennON+150*get(gpu))*FT/3600, 35)) end
	end



	-- Read actual DC supply: batteries OFF must not hide generator/GPU power.
	set(DClV, leftDC)
	set(DCrV, rightDC)
	local mainAcAvailable = gennON > 0 or get(genE)==1
		or (get(GPU)==1 and finiteVoltage(gpuSupplyVolts)>1)
	-- Batteries/ST INV supply AC ESS INV, not the main L/R AC buses.
	set(AClV, mainAcAvailable and get(DClV)>1 and 115 or 0)
	set(ACrV, mainAcAvailable and get(DCrV)>1 and 115 or 0)

	-- No division by an unpowered bus voltage (cold-and-dark / all BAT OFF).
	local totalACV = get(AClV)+get(ACrV)
	local totalDCV = get(DClV)+get(DCrV)
	set(AClA, get(AClV)>0 and ac/totalACV or 0)
	set(ACrA, get(ACrV)>0 and ac/totalACV or 0)
	set(DClA, get(DClV)>0 and dc/totalDCV or 0)
	set(DCrA, get(DCrV)>0 and dc/totalDCV or 0)

	updateInverterAndAvionics()
	updateAdirs(sourcePresent)

	-- Failures

	if get(BC[1])+get(BC[2])<0.1 then set(fail1, 6) else set(fail1, 0) end
	if get(BC[3])+get(BC[4])<0.1 then set(fail2, 6) else set(fail2, 0)end

	-- Voltmeter

	local V=get(voltmeter)
	for i=1,4 do if V==i then set(volt, get(BV[i])) end end


	--set(dsp1, dc/27)
	--set(dsp2, get(BC[1]))
	--set(dsp3, get(load3))
	--set(dsp4, get(load4))
	--set(dsp5, get(load5))
	--set(dsp6, get(load6))


	--if
	--get(GPU)==1 or get(GA)==1 then set(bc1, 35) set(bc2, 35)  set(bc3, 35)  set(bc4, 35)
	--end

	set(bc1, 35) set(bc2, 35)  set(bc3, 35)  set(bc4, 35)

	if get(gpu)==1 then
	gpu2=1
	end








end

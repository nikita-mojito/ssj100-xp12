-- SSJ-100 v3.2.2 / XP12: SaM146 start controller v28.
-- RLE: ground SAV cutout 51 N2, in-flight 55; EGT 830 C on ground.
-- Starter duty: 2 min continuously, 10 s between engagements, four cycles,
-- then 5 min cooling. AUTO light-off timeout 20 s; AUTO start timeout 5 min.
-- These automatic ground aborts do not shut down an in-flight relight.
-- Fuel at 24 N2 or maximum motoring >=18 (rise <1 in 5 s), without a timer.
-- Model calibration: 24 N2 in about 12 s; a light-off dose + 40 s ramp, with actual
-- fan/core/EGT feedback limiting early acceleration. No RPM/FF writes.
-- 24.3 N1 / 69 N2 / 570 C are requested targets, not universal real idle.
-- The program waits for native combustion and full fuel before handing
-- throttle control back; idle trim is separate and cannot trap the RUDs.
-- ENG MASTER selection stays binary, animated OFF/ON in one second.
-- Custom switch/valve/fire interlocks and the APU's fuel actuator are retained.

local STARTER_CUTOUT_N2 = 51.0
local IDLE_MIN_N2 = 62.5
local AUTO_FUEL_N2 = 24.0
local MIN_FUEL_N2 = 18.0
local MOTORING_WINDOW_SECONDS, MOTORING_MAX_INCREASE = 5.0, 1.0
-- Calibration: this small admission clears the native light-off threshold
-- immediately. It is not a published SaM146 fuel-flow percentage.
local PILOT_FUEL_COMMAND = 0.06
local START_EGT_LIMIT = 830.0
local TARGET_FF_KGH = 340.0
local CRANK_SECONDS = 12.0
local FUEL_RAMP_SECONDS = 40.0
local TARGET_IDLE_N1, TARGET_IDLE_N2, TARGET_IDLE_EGT = 24.3, 69.0, 570.0
local FUEL_COMMAND_RATE = 0.05
local STARTER_INTERVAL, STARTER_CYCLES, STARTER_COOLDOWN = 10.0, 4, 300.0
local LIGHTOFF_TIMEOUT = 20.0
local TARGET_START_SECONDS = CRANK_SECONDS + FUEL_RAMP_SECONDS
local NATIVE_FUEL_INTRO_SECONDS = 1.0
local STABLE_SECONDS = 3.0
local START_TIMEOUT = 300.0
local STARTER_TIMEOUT = 120.0
local PURGE_SECONDS = 30.0
local MASTER_TRAVEL_SECONDS = 1.0

local apu = globalPropertyf("sim/cockpit2/electrical/APU_N1_percent")
local bleed = globalPropertyf("sim/cockpit/pressure/bleed_air_mode")
local gpu = globalPropertyf("elec/gpu1")
local mode = globalPropertyf("eng/starter")
local clock = globalPropertyf("sim/time/total_flight_time_sec")
local onGround = globalPropertyi("sim/flightmodel/failures/onground_any")
local oilIsC = globalPropertyi("sim/aircraft/engine/acf_oilT_is_C")
local overrideThrottle = globalPropertyi("sim/operation/override/override_throttles")
local overrideMixture = globalPropertyi("sim/operation/override/override_mixture")
local nativeStarterTorque = globalPropertyf("sim/aircraft/engine/acf_starter_torque_ratio")
local torqueOriginal = createGlobalPropertyf("sam146/starter_torque_original", get(nativeStarterTorque))
local torqueOwner = createGlobalPropertyi("sam146/starter_torque_owned", 0)
local starterTorqueSaved = nil
local starterTorqueCommand = nil
local nativeFuelIntro = globalPropertyf("sim/aircraft/engine/fuel_intro_time_jet")
local fuelIntroOriginal = createGlobalPropertyf("sam146/fuel_intro_original", get(nativeFuelIntro))
local fuelIntroOwner = createGlobalPropertyi("sam146/fuel_intro_owned", 0)
local fuelIntroSaved = nil
local egtIsC = globalPropertyi("sim/aircraft/engine/acf_EGT_is_C")
local modelEgtReference = globalPropertyf("sim/aircraft/engine/acf_max_EGT")
local previousTime = get(clock)
local engines = {}

for i = 1, 2 do
    local index = "[" .. (i - 1) .. "]"
    local side = i == 1 and "L" or "R"
    local nativeMaster = globalPropertyf("sim/cockpit2/engine/actuators/mixture_ratio" .. index)
    local initialMaster = get(nativeMaster) > 0.5 and 1 or 0
    engines[i] = {
        n1 = globalPropertyf("sim/flightmodel/engine/ENGN_N1_" .. index),
        n2 = globalPropertyf("sim/flightmodel/engine/ENGN_N2_" .. index),
        egt = globalPropertyf("sim/flightmodel/engine/ENGN_EGT_c" .. index),
        burning = globalPropertyi("sim/flightmodel2/engines/engine_is_burning_fuel" .. index),
        ff = globalPropertyf("sim/flightmodel/engine/ENGN_FF_" .. index),
        mixture = globalPropertyf("sim/flightmodel/engine/ENGN_mixt" .. index),
        nativeMaster = nativeMaster,
        master = createGlobalPropertyf("eng/master" .. side, initialMaster),
        masterAnim = createGlobalPropertyf("anim/eng/master" .. side, initialMaster),
        fuelValve = globalPropertyi("sim/cockpit2/fuel/firewall_closed_" ..
            (i == 1 and "left" or "right")),
        fireHandle = globalPropertyf("fire/fire" .. side),
        fireButton = globalPropertyf("but/fire/fire" .. side),
        ign = globalPropertyi("sim/cockpit2/engine/actuators/igniter_on" .. index),
        starterHit = globalPropertyi("sim/cockpit2/engine/actuators/starter_hit" .. index),
        oilTemperature = globalPropertyf("sim/flightmodel/engine/ENGN_oil_temp_c" .. index),
        compressorStall = globalPropertyi("sim/operation/failures/rel_comsta" .. (i - 1)),
        startFault = createGlobalPropertyi("sam146/start_fault" .. side, 0),
        starterCycles = createGlobalPropertyi("sam146/starter_cycles" .. side, 0),
        starterWait = createGlobalPropertyf("sam146/starter_wait" .. side, 0),
        fanTarget = createGlobalPropertyf("sam146/start_n1_target" .. side, 0),
        fuelProgress = createGlobalPropertyf("sam146/start_fuel_time" .. side, 0),
        throttle = globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio" .. index),
        throttleUse = globalPropertyf("sim/flightmodel/engine/ENGN_thro_use" .. index),
        request = globalPropertyf("start" .. side),
        button = globalPropertyf("but/start" .. side),
        idle = globalPropertyf("eng/idle" .. side),
        command = findCommand("sim/starters/engage_starter_" .. i),
        state = "off", startMode = "NONE", held = false, lastMaster = false,
        initialized = false,
        masterSeen = false, masterTime = 0, totalTime = 0,
        starterTime = 0, fuelTime = 0, fuelCommand = 0, fuelBeginTime = 0,
        crankIntegral = 0,
        motoringWindow = {},
        stableTime = 0, lowIdleStableTime = 0, noRiseTime = 0, declineTime = 0,
        purgeTime = 0,
        lastN2 = 0, nextLog = 0, faultReason = "",
        lightoffReported = false, egtAtFuel = 0,
        nextFuelCheck = 0, appliedState = "",
        fuelGateActive = false,
        targetWindowReported = false,
        masterReassertPending = false, throttleHandoffPending = false,
        selectedMaster = initialMaster == 1, lastNativeMaster = get(nativeMaster),
        animTarget = initialMaster, animFrom = initialMaster,
        animElapsed = 0, animDuration = 0,
        cycles = 0, starterStoppedAt = nil, heldSeconds = 0,
        targetN1 = 0, targetN2 = 0,
    }
end

local egtC

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

local function smoothstep(value)
    local x = clamp(value, 0, 1)
    return x * x * (3 - 2 * x)
end

local function smootherstep(value)
    local x = clamp(value, 0, 1)
    return x * x * x * (x * (6 * x - 15) + 10)
end

local function fuelProfile(seconds)
    -- Keep a small light-off dose, then build fuel earlier than the previous
    -- quintic curve. This helps a changed ACF spool model remain self-sustaining
    -- after light-off while retaining the configured overall ramp duration.
    return PILOT_FUEL_COMMAND + (1 - PILOT_FUEL_COMMAND)
        * smoothstep(seconds / FUEL_RAMP_SECONDS)
end

local function updateStartFuel(e, dt)
    local ground = get(onGround) == 1
    local nominal = ground and fuelProfile(e.fuelTime) or
        PILOT_FUEL_COMMAND + (1 - PILOT_FUEL_COMMAND) * smoothstep(e.fuelTime / 6)
    local progress = ground and smoothstep(e.fuelTime / FUEL_RAMP_SECONDS) or 1
    local temperatureProgress = clamp((egtC(e) - e.egtAtFuel)
        / math.max(50, TARGET_IDLE_EGT - e.egtAtFuel), 0, 1)
    e.targetN1 = 0.2 + (TARGET_IDLE_N1 - 0.2) * math.min(progress, temperatureProgress)
    e.targetN2 = AUTO_FUEL_N2 + (TARGET_IDLE_N2 - AUTO_FUEL_N2) * progress
    -- Limit actual acceleration through fuel, without writing RPM outputs.
    -- The time-based limit fades out over the last ten seconds so a model
    -- mismatch cannot permanently trap a running engine in start control.
    local feedback = ground and 1 - smootherstep((e.fuelTime - 30) / 10) or 0
    local excessFan = math.max(0, get(e.n1) - e.targetN1 - 0.75)
    local excessCore = math.max(0, get(e.n2) - e.targetN2 - 3)
    -- Keep this correction deliberately mild: N1/EGT can lag the schedule
    -- after the ACF spool parameters change. Strong early reduction can starve
    -- a lit engine just as the starter is approaching its 51% N2 cutout.
    local reduction = get(e.burning) == 1 and
        math.min(0.10, excessFan * 0.02 + excessCore * 0.004) * feedback or 0
    -- Never withdraw the light-off dose in response to transient RPM/EGT.
    local desired = math.max(PILOT_FUEL_COMMAND, nominal - reduction)
    local rate = ground and FUEL_COMMAND_RATE or 0.25
    e.fuelCommand = clamp(desired, math.max(0, e.fuelCommand - rate * dt),
        math.min(1, e.fuelCommand + rate * dt))
    set(e.fanTarget, e.targetN1)
    set(e.fuelProgress, e.fuelTime)
end

local function maximumMotoringReady(e, n2)
    local samples = e.motoringWindow
    if #samples == 0 or samples[#samples].time < e.totalTime then
        samples[#samples + 1] = {time = e.totalTime, n2 = n2}
    end
    local cutoff = e.totalTime - MOTORING_WINDOW_SECONDS
    while #samples > 2 and samples[2].time <= cutoff + 0.000001 do
        table.remove(samples, 1)
    end
    local first = samples[1]
    local span = first and e.totalTime - first.time or 0
    local increase = first and n2 - first.n2 or math.huge
    local peak = n2
    for _, sample in ipairs(samples) do peak = math.max(peak, sample.n2) end
    -- A real five-second observation window is required. A single low
    -- derivative, a stale sample, or a decaying spool does not qualify.
    return n2 >= MIN_FUEL_N2 and span >= MOTORING_WINDOW_SECONDS - 0.000001
        and increase >= -0.1 and increase < MOTORING_MAX_INCREASE - 0.000001
        and peak - n2 <= 0.1
end

local function updateStarterTorque(dt)
    local desired = nil
    for _, e in ipairs(engines) do
        -- ACF starter cutoff is N2=51%. Keep boosted starter torque after
        -- light-off as well as during dry cranking, until the controller
        -- actually releases the starter. Never boost torque during a purge.
        local starterPhase = e.state == "crank" or e.state == "fuel" or e.state == "accelerate"
        if starterPhase and e.held then
            if starterTorqueSaved == nil then
                starterTorqueSaved = get(nativeStarterTorque)
                starterTorqueCommand = starterTorqueSaved
                set(torqueOriginal, starterTorqueSaved)
                set(torqueOwner, 1)
            end
            -- The supplied ACF has starter torque ratio 0.035 and cuts the
            -- starter at N2=51%. Feed-forward plus bounded PI feedback adapts
            -- to the current engine inertia and keeps the starter assisting
            -- the post-light-off acceleration instead of dropping to 0.035
            -- at the N2=24 fuel-admission transition.
            local baseline = starterTorqueSaved > 0 and starterTorqueSaved or 0.035
            local feedForward = baseline * 22 / CRANK_SECONDS
            local cutoutTargetN2 = get(onGround) == 1 and STARTER_CUTOUT_N2 or 55.0
            local targetN2 = AUTO_FUEL_N2 * math.min((e.totalTime + dt) / CRANK_SECONDS, 1)
            if e.totalTime > CRANK_SECONDS then
                targetN2 = math.min(cutoutTargetN2 - 1.0,
                    AUTO_FUEL_N2 + (e.totalTime - CRANK_SECONDS) * 2)
            end
            local errorN2 = targetN2 - get(e.n2)
            e.crankIntegral = clamp(e.crankIntegral + errorN2 * dt, -20, 20)
            local request = feedForward * (1 + 0.16 * errorN2 + 0.035 * e.crankIntegral)
            request = clamp(request, 0.005, 0.20)
            -- The native torque parameter is aircraft-wide. With simultaneous
            -- motoring, satisfy the slower engine; each engine retains its own
            -- N2 fuel interlock and starter command.
            desired = desired and math.max(desired, request) or request
        end
    end
    if desired then
        if starterTorqueCommand <= 0 then starterTorqueCommand = desired end
        local step = 0.08 * dt
        starterTorqueCommand = clamp(desired, starterTorqueCommand - step, starterTorqueCommand + step)
        set(nativeStarterTorque, starterTorqueCommand)
    elseif starterTorqueSaved ~= nil then
        -- Restore the original ACF torque after starter release/cutout, purge,
        -- abort or shutdown. Never leave the temporary boost latched.
        set(nativeStarterTorque, starterTorqueSaved)
        starterTorqueSaved = nil
        starterTorqueCommand = nil
        set(torqueOwner, 0)
    end
end

local function updateMasterAnimation(e, target, dt)
    if target ~= e.animTarget then
        -- A reversal starts at the displayed position; it never jumps to a
        -- detent. A complete OFF <-> ON movement takes exactly one second.
        e.animFrom = get(e.masterAnim)
        e.animTarget = target
        e.animElapsed = 0
        e.animDuration = MASTER_TRAVEL_SECONDS * math.abs(target - e.animFrom)
    end
    if e.animDuration > 0 and e.animElapsed < e.animDuration then
        e.animElapsed = math.min(e.animDuration, e.animElapsed + dt)
        local progress = smoothstep(e.animElapsed / e.animDuration)
        set(e.masterAnim, e.animFrom + (target - e.animFrom) * progress)
    else
        set(e.masterAnim, target)
    end
end

local function isActive(e)
    return e.state ~= "off" and e.state ~= "running"
end

local function followsFuelSchedule(e)
    return e.state == "fuel" or e.state == "accelerate"
end

local function ownNativeFuelIntro()
    if fuelIntroSaved == nil then
        fuelIntroSaved = get(nativeFuelIntro)
        set(fuelIntroOriginal, fuelIntroSaved)
        set(fuelIntroOwner, 1)
    end
    if get(nativeFuelIntro) ~= NATIVE_FUEL_INTRO_SECONDS then
        set(nativeFuelIntro, NATIVE_FUEL_INTRO_SECONDS)
    end
end

local function releaseNativeFuelIntro()
    if fuelIntroSaved ~= nil then
        set(nativeFuelIntro, fuelIntroSaved)
        fuelIntroSaved = nil
        set(fuelIntroOwner, 0)
    end
end

-- ENGN_EGT_c is a legacy dataref: its units follow acf_EGT_is_C,
-- despite its suffix. The supplied ACF uses Fahrenheit. Do not alter the ACF
-- or instrument scaling; convert only the controller's temperature input.
egtC = function(e)
    local raw = get(e.egt)
    if get(egtIsC) == 1 then return raw end
    return (raw - 32) * 5 / 9
end

local function fireShutoffSelected(e)
    -- buttons.lua can run after starter.lua in this aircraft. Read the raw
    -- cockpit selector too, so a fire shutoff never waits for reconciliation.
    return get(e.fireHandle) > 0.5 or get(e.fireButton) > 0.5
end

local function report(i, e, event)
    print(string.format(
        "[SSJ START v27] ENG%d mode=%s %s total=%.1fs master=%.1fs N1=%.2f N2=%.2f EGT=%.1fC FF=%.1fkg/h FUELCMD=%.3f EGT_RAW=%.1f EGT_UNIT=%s VALVE_CLOSED=%d STATE=%s MIX=%.3f IGN=%d STARTER=%d MIX_OVERRIDE=%d INTRO=%.1fs EGT_REF=%.1f AIR=%.0f APU=%.1f FIRE_SHUTOFF=%d STARTER_TORQUE=%.4f FUEL_TIME=%.1fs",
        i, e.startMode, event, e.totalTime, e.masterTime,
        get(e.n1), get(e.n2), egtC(e),
        get(e.ff) * 3600, e.fuelCommand, get(e.egt),
        get(egtIsC) == 1 and "C" or "F", get(e.fuelValve), e.state,
        get(e.nativeMaster), get(e.ign), get(e.starterHit),
        get(overrideMixture), get(nativeFuelIntro), get(modelEgtReference),
        get(bleed), get(apu), fireShutoffSelected(e) and 1 or 0,
        get(nativeStarterTorque), e.fuelTime))
end

local function starterWaitSeconds(e)
    if e.starterStoppedAt == nil then return 0 end
    local elapsed = math.max(0, get(clock) - e.starterStoppedAt)
    if elapsed >= STARTER_COOLDOWN then e.cycles = 0 end
    local required = e.cycles >= STARTER_CYCLES and STARTER_COOLDOWN or STARTER_INTERVAL
    return math.max(0, required - elapsed)
end

local function holdStarter(e)
    if not e.held then
        local wait = starterWaitSeconds(e)
        set(e.starterWait, wait)
        if wait > 0 then return false end
        commandBegin(e.command)
        e.held = true
        e.heldSeconds = 0
        e.cycles = e.cycles + 1
        set(e.starterCycles, e.cycles)
    end
    return true
end

local function releaseStarter(e)
    if e.held then
        commandEnd(e.command)
        e.held = false
        e.starterStoppedAt = get(clock)
        e.heldSeconds = 0
    end
end

local function clearRequest(e)
    set(e.request, 0)
    set(e.button, 0)
end

local function closeFuelGate(e)
    e.fuelGateActive = true
    -- Actual fuel shutoff, independent of the clickable mixture actuator.
    set(e.fuelValve, 1)
end

local function openFuelGate(e)
    if e.fuelGateActive then
        -- MASTER ON at the permitted N2 commands an OPEN valve, regardless
        -- of the closed position present before cranking or a previous fault.
        if fireShutoffSelected(e) then return end
        set(e.fuelValve, 0)
        e.fuelGateActive = false
    end
end

local function resetEngine(e)
    releaseStarter(e)
    clearRequest(e)
    closeFuelGate(e)
    set(e.idle, 0)
    e.state = "off"
    e.startMode = "NONE"
    e.fuelCommand = 0
    e.fuelBeginTime = 0
    e.crankIntegral = 0
    e.faultReason = ""
    e.masterReassertPending = false
    set(e.fuelProgress, 0)
    set(e.fanTarget, 0)
    set(e.startFault, 0)
end

local function sourceAvailable(i)
    local apuN1 = get(apu)
    local bleedMode = get(bleed)
    if apuN1 > 90 and bleedMode == 4 then return true end
    if i == 1 then return get(gpu) == 1 and apuN1 < 1 end
    -- RLE crossbleed procedure requires at least 40 percent N1 on the donor engine.
    return get(engines[1].n1) >= 40 and (bleedMode == 1 or bleedMode == 2)
end

local function beginStart(i, e, startMode, master)
    local oilC = get(e.oilTemperature)
    if get(oilIsC) ~= 1 then oilC = (oilC - 32) * 5 / 9 end
    local wait = starterWaitSeconds(e)
    local windmill = get(onGround) ~= 1 and get(e.n2) > 16
    if not windmill and wait > 0 or get(onGround) == 1 and oilC < -40 then
        e.startMode = startMode
        set(e.starterWait, wait)
        report(i, e, wait > 0 and string.format("REJECTED: STARTER COOLING %.1fs", wait)
            or "REJECTED: OIL BELOW -40C")
        clearRequest(e)
        closeFuelGate(e)
        e.startMode = "NONE"
        return
    end
    ownNativeFuelIntro()
    e.state = "crank"
    e.startMode = startMode
    e.masterSeen = master
    e.masterTime = 0
    e.totalTime = 0
    e.starterTime = 0
    e.fuelTime = 0
    e.fuelCommand = 0
    e.fuelBeginTime = 0
    e.crankIntegral = 0
    e.motoringWindow = {{time = 0, n2 = get(e.n2)}}
    e.stableTime = 0
    e.lowIdleStableTime = 0
    e.noRiseTime = 0
    e.declineTime = 0
    e.purgeTime = 0
    e.lastN2 = get(e.n2)
    e.nextLog = 5
    e.faultReason = ""
    e.lightoffReported = false
    e.nextFuelCheck = 0
    e.targetWindowReported = false
    e.masterReassertPending = false
    set(e.startFault, 0)
    set(e.fuelProgress, 0)
    -- AUTO must not operate the MAN STARTER pushbutton. In MANUAL the
    -- existing pushbutton state is left visible until the sequence ends.
    closeFuelGate(e)
    set(e.ign, 0)
    set(e.idle, 1)
    if not windmill then holdStarter(e) end
    report(i, e, "BEGIN")
end

local function rejectManualSequence(i, e)
    e.startMode = "MANUAL"
    e.totalTime = 0
    e.masterTime = 0
    e.fuelCommand = 0
    report(i, e, "REJECTED: MAN STARTER MUST PRECEDE MASTER")
    clearRequest(e)
    e.startMode = "NONE"
end

local beginFault

local function beginFuel(i, e, reason)
    if fireShutoffSelected(e) then
        beginFault(i, e, "FIRE SHUTOFF SELECTED", false)
        return
    end
    e.state = "fuel"
    e.fuelTime = 0
    e.fuelCommand = PILOT_FUEL_COMMAND
    e.fuelBeginTime = e.totalTime
    -- A late MASTER selection still receives the entire 40 s profile.
    e.egtAtFuel = egtC(e)
    e.noRiseTime = 0
    e.stableTime = 0
    e.lowIdleStableTime = 0
    set(e.ign, 1)
    openFuelGate(e)
    report(i, e, "FUEL ON: " .. reason)
end

local function userAbort(i, e, reason)
    e.fuelCommand = 0
    set(e.ign, 0)
    report(i, e, "ABORT: " .. reason)
    resetEngine(e)
end

beginFault = function(i, e, reason, purge)
    e.faultReason = reason
    e.fuelCommand = 0
    e.stableTime = 0
    closeFuelGate(e)
    set(e.ign, 0)
    clearRequest(e)
    set(e.startFault, 1)
    report(i, e, "START FAULT: " .. reason)
    if purge and get(e.n2) < STARTER_CUTOUT_N2 then
        e.state = holdStarter(e) and "purge" or "purge_wait"
        e.purgeTime = 0
    elseif purge then
        releaseStarter(e)
        e.state = "purge_wait"
    else
        releaseStarter(e)
        e.state = "fault"
    end
end

local function completeStart(i, e)
    releaseStarter(e)
    clearRequest(e)
    openFuelGate(e)
    set(e.idle, 0)
    -- RLE: ground-start ignition is automatically switched off at idle.
    set(e.ign, 0)
    e.fuelCommand = 1
    -- Return full-rich fuel control after completing the calibrated ramp.
    -- The cockpit master remains ON; its animation never reads this actuator.
    set(e.master, 1)
    set(e.nativeMaster, 1)
    e.masterReassertPending = true
    e.throttleHandoffPending = true
    set(e.mixture, 1)
    if get(e.n2) < IDLE_MIN_N2 then
        report(i, e, "MODEL IDLE BELOW RLE 62.5; THROTTLE RELEASED")
    end
    local ffError = get(e.ff) * 3600 - TARGET_FF_KGH
    report(i, e, string.format("START COMPLETE; FF ERROR=%+.1fkg/h; THROTTLE HANDOFF", ffError))
    -- Subsequent custom MASTER OFF aborts or shuts down immediately.
    e.state = "running"
    e.startMode = "NONE"
end

local function updateFault(i, e, dt, master)
    if e.state == "purge_wait" then
        if get(e.n2) <= 48 and holdStarter(e) then
            e.state = "purge"
            report(i, e, "DRY PURGE BEGIN")
        end
    elseif e.state == "purge" then
        if e.heldSeconds >= STARTER_TIMEOUT then
            releaseStarter(e)
            e.state = "purge_wait"
            report(i, e, "STARTER 2 MIN LIMIT; PURGE WAITS FOR COOLING")
        else
            e.purgeTime = e.purgeTime + dt
        end
        if e.purgeTime >= PURGE_SECONDS then
            releaseStarter(e)
            e.state = "fault"
            report(i, e, "DRY PURGE COMPLETE; SET MASTER OFF")
        end
    elseif e.state == "fault" and not master then
        report(i, e, "FAULT RESET")
        resetEngine(e)
    end
end

-- Per-engine N1 floor is applied by starter.lua after all start/fuel writes.
-- During fuel/acceleration it follows the existing start N1 schedule; while
-- running at idle it keeps N1 at or above 24.32 using throttle only.
-- ENGN_thro_use is the documented actuator with override_throttles. No direct
-- N1, N2, fuel-flow, EGT, or maximum-thrust feedback writes.
local IDLE_FAN_TARGET = 24.32 -- Control target; shown as 24.3 on the one-decimal indicator.
local IDLE_N1_RELEASE_MARGIN = 0.12
-- OAT schedule for the running-idle floor (as real): fan speed rises with
-- ambient temperature because lower air density needs more N1 for the same
-- idle thrust. Slope ~0.10 N1% per C is typical for high-bypass turbofans;
-- anchor per 2026-11-17 calibration: 24.3 at +23 C. Clamped to the real
-- idle envelope (roughly 19..30 % on the ground).
local IDLE_FLOOR_ANCHOR_OAT = 23.0
local IDLE_FLOOR_PER_C = 0.10
local idleFloorOAT = globalPropertyf("sim/weather/temperature_ambient_c")
-- Cockpit lever -> native throttle-use schedule. The real CLB detent (75% of
-- lever travel) commands the climb rating; in the native model actual thrust
-- is TMAX x thro_use, so without this map the detent only gets 0.75 x TMAX
-- and N1 sits at ~71 instead of the real ~89. Above the detent the lever is
-- already at full native demand. This aircraft owns ENGN_thro_use whenever
-- the autothrottle is not driving it.
local IDLE_DETENT = 0.75
-- Native N1 follows ENGN_thro_use almost alone (verified 2026-11-17 from
-- flight data: TMAX +11% at equal use moved N1 by ~1 only). The real CLB
-- detent commands N1 ~89 at ISA; native use = 1.0 would give ~94.8 there,
-- so the detent maps to 0.96 of native demand. Thrust stays TMAX x use, so
-- culculations.lua pairs this with the 74.48 kN CLB rating: 74479 x 0.96
-- = 71.5 kN, the real SaM146 climb rating.
local IDLE_DETENT_USE = 0.96
local idleAtThrustMode = globalPropertyf("ssj100/at/thrust_mode")
local idleFinite -- forward declaration; defined after idleThrottleStates below
local function idleLeverToUse(rud)
    if not idleFinite(rud) then return 0 end
    if rud < 0 then return rud end
    if rud <= IDLE_DETENT then
        return rud * (IDLE_DETENT_USE / IDLE_DETENT)
    end
    return IDLE_DETENT_USE + (1 - IDLE_DETENT_USE) * (rud - IDLE_DETENT)
end
local idleOverrideOwned = false
local idlePaused = globalPropertyi("sim/time/paused")
local idleReplay = globalPropertyi("sim/time/is_in_replay")
local nativeAutothrottleMode = globalPropertyi("sim/cockpit2/autopilot/autothrottle_enabled")
local idleThrottleStates = {}
for i = 1, 2 do
    local side, index = i == 1 and "L" or "R", "[" .. (i - 1) .. "]"
    idleThrottleStates[i] = {
        trim = 0, fan = nil, lastApplied = nil,
        engineFailure = globalPropertyi("sim/operation/failures/rel_engfai" .. (i - 1)),
        fireFailure = globalPropertyi("sim/operation/failures/rel_engfir" .. (i - 1)),
        hotFailure = globalPropertyi("sim/operation/failures/rel_hotsta" .. (i - 1)),
        trimProperty = createGlobalPropertyf("eng/idle_throttle_trim" .. side, 0),
        activeProperty = createGlobalPropertyi("eng/idle_floor_active" .. side, 0),
        blockProperty = createGlobalPropertyi("eng/idle_trim_block" .. side, 1),
        appliedProperty = createGlobalPropertyf("eng/idle_throttle_command" .. side, 0)
    }
end
function idleFinite(value) -- binds the forward declaration above
    return type(value) == "number" and value == value
        and value ~= math.huge and value ~= -math.huge
end
local function updateIndependentIdleThrottle(dt)
    if dt <= 0 or get(idlePaused) ~= 0 or get(idleReplay) ~= 0 then return end
    local outputs, anyControllerActive = {}, false
    for i, e in ipairs(engines) do
        local s = idleThrottleStates[i]
        local n1, n2, rud = get(e.n1), get(e.n2), get(e.throttle)
        local running = e.state == "running"
            and get(e.master) > 0.5 and get(e.nativeMaster) >= 0.999
            and get(e.burning) == 1 and get(e.starterHit) == 0
            and not fireShutoffSelected(e)
        local startPhase = e.state == "fuel" or e.state == "accelerate"
        local starting = startPhase and get(e.master) > 0.5
            and get(e.burning) == 1 and get(e.starterHit) == 0
            and get(e.n2) >= MIN_FUEL_N2 and not fireShutoffSelected(e)
        local healthy = get(s.engineFailure) ~= 6 and get(s.fireFailure) ~= 6
            and get(s.hotFailure) ~= 6 and get(e.compressorStall) ~= 6
        local atMode = get(nativeAutothrottleMode)
        local nativeAutothrottleActive = atMode == 1 or atMode == 2 or atMode == 3
        -- Use the cockpit throttle ratio as the idle gate. The separate jet/
        -- reverse ratio and prop_mode datarefs are not required for this jet
        -- controller and could falsely block the floor on some ACF configurations.
        -- ENGN_thro_use is our actuator output, not an idle-detection input.
        local atIdle = idleFinite(rud) and math.abs(rud) <= 0.10
            and not nativeAutothrottleActive
        local valid = idleFinite(n1) and idleFinite(n2) and n2 >= MIN_FUEL_N2
        local runningFloor = running and healthy and valid and atIdle
        local startFloor = starting and healthy and valid
        local eligible = runningFloor or startFloor

        if not healthy or (not running and not startPhase) then
            s.trim, s.fan = 0, nil
        elseif eligible then
            local previous = s.fan or n1
            s.fan = previous + (n1 - previous) * (1 - math.exp(-dt / 0.15))
            local fanRate = (s.fan - previous) / dt
            local predicted = n1 + clamp(fanRate * 0.25, -0.5, 0.5)
            -- During start, follow the programmed N1 ramp. Once running, hold
            -- the idle floor: 24.32% at +23 C, rising ~0.10 per C with OAT
            -- like the real engine (hot day -> higher idle, cold day -> lower).
            -- Only throttle is commanded; N1, N2, fuel flow, and EGT remain
            -- native X-Plane physics outputs.
            local oatC = get(idleFloorOAT)
            local oatDelta = idleFinite(oatC)
                and math.max(-40, math.min(40, oatC - IDLE_FLOOR_ANCHOR_OAT)) or 0
            local runningTarget = math.max(18.5, math.min(29.5,
                IDLE_FAN_TARGET + IDLE_FLOOR_PER_C * oatDelta))
            -- Adding a touch of lever inside the floor zone must RAISE the
            -- target, never let N1 sag below idle: +30 N1% per unit of lever
            -- across the 0..0.10 floor band (at most +3 at the band edge).
            local target = startFloor and clamp(e.targetN1, 0.2, IDLE_FAN_TARGET)
                or runningTarget + 30 * math.max(0, math.min(0.10, rud))
            local rate = 0
            if startFloor then
                -- Preserve the start-up ramp that already gives the correct
                -- light-off and acceleration behavior. This branch is separate
                -- from the post-start controller to avoid altering start timing.
                if n1 < target then
                    rate = clamp((target - n1) * 0.045, 0.015, 0.18)
                elseif predicted > target + IDLE_N1_RELEASE_MARGIN
                    or n1 > target + IDLE_N1_RELEASE_MARGIN + 0.15 then
                    local excess = math.max(predicted, n1) - (target + 0.04)
                    rate = -clamp(excess * 0.035, 0.01, 0.10)
                end
            else
                -- RUNNING IDLE: use a wide asymmetric deadband. Never reduce
                -- the stored command just because N1 is briefly above target
                -- while decaying from TOGA; that is the main source of hunting.
                -- Predict modestly ahead when N1 is falling, so correction can
                -- begin before the measured fan speed crosses the floor.
                local lowSignal = math.min(n1, predicted)
                if lowSignal < target - 0.04 then
                    local deficit = target - lowSignal
                    rate = clamp(deficit * 0.020, 0.003, 0.065)
                    if predicted > target - 0.30 then
                        -- Arriving at the floor: ease in so spool-up inertia
                        -- cannot carry N1 past the band and freeze the trim
                        -- high (that is what parked N1 at 25.2 over 24.4).
                        rate = math.min(rate, 0.004)
                    end
                elseif n1 > target + 0.30 and predicted > target + 0.20
                    and fanRate > -0.10 then
                    -- Trim down slowly once N1 has settled above the band.
                    -- The fanRate gate keeps us from chasing normal spool-down
                    -- inertia right after TOGA is removed.
                    local excess = math.min(n1, predicted) - (target + 0.20)
                    rate = -clamp(excess * 0.010, 0.002, 0.022)
                end
            end
            s.trim = clamp(s.trim + rate * dt, 0, 1.0)
            outputs[i] = s.trim
            anyControllerActive = true
        else
            -- On a running engine, keep the last stable idle command while
            -- the pilot advances the lever or A/T takes control. Reusing that
            -- command gives a bumpless return to IDLE instead of restarting
            -- the actuator from zero and causing a long N1 recovery oscillation.
            -- Clear only the derivative filter; never erase the learned command
            -- unless the engine stops or a fault invalidates the controller.
            s.fan = nil
        end
        set(s.trimProperty, s.trim)
        set(s.activeProperty, eligible and 1 or 0)
        set(s.blockProperty, eligible and 0 or not healthy and 3
            or (not running and not startPhase) and 1
            or not atIdle and not startPhase and 2 or 4)
    end
    -- Own ENGN_thro_use on the cockpit-lever schedule (CLB detent at 75%
    -- travel = full native demand, see idleLeverToUse) whenever the
    -- autothrottle is not driving the engines. Release the axis untouched
    -- while autothrottle (native SPEED or FBW CLB/DES) or reverse thrust is
    -- active. The override is global: each engine always gets its own lever
    -- schedule or its own floor trim, never the other engine's value.
    -- Freeze only while an autothrottle actually drives the engines: the FBW
    -- thrust-mode feedback (1 SPEED, 2 CLB, 3 DES) or a natively engaged one.
    -- autothrottle_enabled alone is not sufficient - XP12 keeps it non-zero
    -- in states that still leave the axis to the pilot.
    local atModeNow = get(nativeAutothrottleMode)
    local atThrustMode = get(idleAtThrustMode)
    local atActive = (atModeNow == 2 or atModeNow == 3)
        or (idleFinite(atThrustMode) and atThrustMode > 0)
    local anyReverse = false
    for _, e in ipairs(engines) do
        local r = get(e.throttle)
        if idleFinite(r) and r < 0 then anyReverse = true end
    end
    if atActive or anyReverse then
        if idleOverrideOwned then
            set(overrideThrottle, 0)
            idleOverrideOwned = false
        end
    else
        if get(overrideThrottle) == 0 then
            set(overrideThrottle, 1)
            idleOverrideOwned = true
        end
        for i, e in ipairs(engines) do
            if outputs[i] ~= nil then
                set(e.throttleUse, outputs[i])
            else
                set(e.throttleUse, idleLeverToUse(get(e.throttle)))
            end
        end
    end
    for i, e in ipairs(engines) do
        local s = idleThrottleStates[i]
        s.lastApplied = get(e.throttleUse)
        set(s.appliedProperty, s.lastApplied)
    end
end

function update()
    local now = get(clock)
    local dt = clamp(now - previousTime, 0, 1)
    previousTime = now
    local enabled = get(mode) == 1
    local ground = get(onGround) == 1

    for i, e in ipairs(engines) do
        if e.held then e.heldSeconds = e.heldSeconds + dt end
        set(e.starterWait, starterWaitSeconds(e))
        set(e.starterCycles, e.cycles)
        local master = get(e.master) > 0.5
        local nativeValue = get(e.nativeMaster)
        if master == e.selectedMaster and not isActive(e) and
            not e.masterReassertPending and
            nativeValue ~= e.lastNativeMaster then
            -- Stock fuel cutoff/full-rich commands outside the start sequence
            -- still select the corresponding master detent. While the start
            -- controller owns fuel, native mixture values are ONLY fuel flow.
            if nativeValue <= 0.001 then master = false
            elseif nativeValue >= 0.999 then master = true end
        end
        local masterValue = master and 1 or 0
        if get(e.master) ~= masterValue then set(e.master, masterValue) end
        e.selectedMaster = master
        e.masterReassertPending = false
        -- Apply physical fuel only after the state machine has chosen this
        -- frame's command, keeping dry cranking and fault/purge fuel-free.
        updateMasterAnimation(e, masterValue, dt)
        local request = get(e.request) == 1 or get(e.button) == 1
        local n2 = get(e.n2)
        if not e.initialized then
            -- Preserve an aircraft loaded with its engine already running.
            -- A stopped engine with MASTER ON still selects AUTO on frame one.
            if master and get(e.burning) == 1 and n2 >= STARTER_CUTOUT_N2 then
                set(e.master, 1)
                master = true
                e.masterSeen = true
                e.state = "running"
                e.lastMaster = true
                clearRequest(e)
            else
                e.lastMaster = false
            end
            e.lastN2 = n2
            e.initialized = true
        end
        local slope = dt > 0 and (n2 - e.lastN2) / dt or 0

        if e.state == "running" then
            set(e.idle, 0)
            clearRequest(e)
            if not master then
                -- Real shutdown: MASTER OFF closes HPSOV. Do not force the
                -- lever back ON and do not interfere with X-Plane spool-down.
                set(e.ign, 0)
                closeFuelGate(e)
                e.state = "off"
                e.fuelCommand = 0
            end
        elseif e.state == "off" then
            if n2 >= STARTER_CUTOUT_N2 then
                clearRequest(e)
            elseif enabled and request then
                -- MANUAL is selected by the engine's MAN STARTER button.
                -- Enforce the requested order: MAN STARTER, then MASTER.
                if n2 > 47.5 then
                    e.startMode = "MANUAL"
                    report(i, e, "REJECTED: MAN STARTER ABOVE N2 47.5")
                    clearRequest(e)
                    e.startMode = "NONE"
                elseif master then
                    rejectManualSequence(i, e)
                elseif sourceAvailable(i) or not ground and n2 > 16 then
                    beginStart(i, e, "MANUAL", false)
                end
            elseif enabled and master and not e.lastMaster and
                (sourceAvailable(i) or not ground and n2 > 16) then
                -- With MAN STARTER released, a MASTER edge selects AUTO.
                beginStart(i, e, "AUTO", true)
            end
        elseif e.state == "fault" or e.state == "purge" or e.state == "purge_wait" then
            e.totalTime = e.totalTime + dt
            if master and e.masterSeen then e.masterTime = e.masterTime + dt end
            updateFault(i, e, dt, master)
        else
            e.totalTime = e.totalTime + dt
            if e.held then e.starterTime = e.starterTime + dt end
            if master then
                if e.masterSeen then e.masterTime = e.masterTime + dt
                else
                    e.masterSeen = true
                    e.masterTime = 0
                    report(i, e, "MASTER ON; FUEL HELD UNTIL N2")
                end
            end

            if e.masterSeen and not master then
                userAbort(i, e, "MASTER OFF")
            elseif e.startMode == "MANUAL" and e.held and not request then
                userAbort(i, e, "MAN STARTER OFF")
            elseif not enabled then
                beginFault(i, e, "START SELECTOR OFF", false)
            elseif fireShutoffSelected(e) then
                beginFault(i, e, "FIRE SHUTOFF SELECTED", false)
            elseif followsFuelSchedule(e) and get(e.fuelValve) ~= 0 then
                -- An external shutoff AFTER light-off is distinct from the
                -- normal closed position before starting. Never reopen it.
                beginFault(i, e, "FUEL VALVE CLOSED AFTER FUEL ON", false)
            elseif ground and e.startMode == "AUTO" and e.totalTime >= START_TIMEOUT then
                beginFault(i, e, "5 MIN TIME LIMIT", true)
            elseif e.heldSeconds >= STARTER_TIMEOUT then
                releaseStarter(e)
                if ground then beginFault(i, e, "2 MIN STARTER LIMIT", true)
                else report(i, e, "2 MIN STARTER LIMIT; IN-FLIGHT FUEL RETAINED") end
            elseif e.held and not sourceAvailable(i) then
                beginFault(i, e, "START AIR SOURCE LOST", false)
            elseif e.state == "crank" and not request and not master then
                userAbort(i, e, "START REQUEST CANCELLED")
            else
                if e.held and n2 >= (ground and STARTER_CUTOUT_N2 or 55) then
                    releaseStarter(e)
                    if e.state == "crank" then
                        beginFault(i, e, "SAV CUTOUT BEFORE FUEL", false)
                    else
                        e.state = "accelerate"
                        report(i, e, ground and "SAV CLOSED AT N2=51" or "SAV CLOSED AT N2=55")
                    end
                end

                if e.state == "crank" then
                    local maxMotoring = maximumMotoringReady(e, n2)
                    if slope < -0.2 then
                        e.declineTime = e.declineTime + dt
                    else
                        e.declineTime = 0
                    end
                    if slope < 0.05 and n2 < MIN_FUEL_N2 and e.totalTime > 2 then
                        e.noRiseTime = e.noRiseTime + dt
                    else
                        e.noRiseTime = 0
                    end

                    if ground and e.declineTime >= 1 then
                        beginFault(i, e, "N2 DECREASING BEFORE FF", false)
                    elseif ground and e.noRiseTime >= 5 then
                        beginFault(i, e, "NO N2 INCREASE BEFORE FF", false)
                    elseif master and ((ground and (n2 >= AUTO_FUEL_N2 or maxMotoring))
                        or (not ground and n2 >= MIN_FUEL_N2)) then
                        local reason = not ground and "IN-FLIGHT N2>=18" or
                            (n2 >= AUTO_FUEL_N2 and "N2>=24" or "MAX MOTORING: N2>=18; RISE<1 IN 5S")
                        beginFuel(i, e, reason)
                    end
                end

                if e.state == "fuel" or e.state == "accelerate" then
                    e.fuelTime = math.max(0, e.totalTime - e.fuelBeginTime)
                    updateStartFuel(e, dt)

                    if not e.lightoffReported and get(e.burning) == 1 and get(e.ff) > 0 then
                        e.lightoffReported = true
                        report(i, e, "LIGHT-OFF")
                    end
                    if ground and egtC(e) >= START_EGT_LIMIT then
                        beginFault(i, e, "EGT LIMIT 830C", true)
                    elseif ground and get(e.compressorStall) == 6 then
                        beginFault(i, e, "COMPRESSOR STALL", true)
                    elseif ground and e.startMode == "AUTO" and e.fuelTime >= LIGHTOFF_TIMEOUT
                        and (get(e.burning) ~= 1 or get(e.ff) <= 0) then
                        beginFault(i, e, "NO LIGHT-OFF WITHIN 20S", true)
                    else
                        if slope < -0.3 and n2 < IDLE_MIN_N2 then
                            e.declineTime = e.declineTime + dt
                        else
                            e.declineTime = 0
                        end
                        if ground and e.declineTime >= 2 then
                            beginFault(i, e, "N2 DECREASING AFTER FF", true)
                        end
                    end

                    if e.state == "fuel" or e.state == "accelerate" then
                        -- Require a sustained self-running idle regime, not
                        -- a near-zero frame derivative. The changing fuel
                        -- flow and normal N2 ripple can prevent that
                        -- derivative test from ever releasing the IDLE lock.
                        -- Release after the full fuel program and sustained
                        -- native combustion. Idle calibration is independent:
                        -- the native idle governor needs throttle authority,
                        -- so waiting for its RPM while overriding throttle at
                        -- zero creates a permanent lock (v19 log: 36.8/76.94).
                        -- The 830 C fault check above still protects the start.
                        local runningWithFuel = master and not e.held
                            and get(e.burning) == 1 and get(e.ff) > 0
                        local fuelProgramComplete = e.fuelTime >= (ground and FUEL_RAMP_SECONDS or 6)
                            and e.fuelCommand >= 1 - 0.0000001
                        if runningWithFuel and n2 >= IDLE_MIN_N2 then
                            e.stableTime = e.stableTime + dt
                        else
                            e.stableTime = 0
                        end
                        -- If the edited ACF settles below the old 62.5% N2
                        -- handoff point, don't trap a lit engine at zero
                        -- throttle forever. Once the starter has cut out at
                        -- N2=51, full fuel is admitted and N2 is stable, hand
                        -- control to the idle controller, which still targets
                        -- N1=24.3%. Normal models use the standard N2 path.
                        if runningWithFuel and fuelProgramComplete
                            and n2 >= STARTER_CUTOUT_N2 and n2 < IDLE_MIN_N2
                            and math.abs(slope) <= 1.5 then
                            e.lowIdleStableTime = e.lowIdleStableTime + dt
                        else
                            e.lowIdleStableTime = 0
                        end
                        if fuelProgramComplete and runningWithFuel and
                            (e.stableTime >= STABLE_SECONDS or
                             e.lowIdleStableTime >= STABLE_SECONDS + 2) then
                            completeStart(i, e)
                        elseif e.totalTime >= TARGET_START_SECONDS and
                            not e.targetWindowReported then
                            e.targetWindowReported = true
                            report(i, e, "52 S TARGET; WAITING FOR SUSTAINED COMBUSTION")
                        elseif e.masterSeen and e.masterTime >= e.nextLog then
                            report(i, e, "RUNUP")
                            e.nextLog = e.masterTime + 5
                        end
                    end
                end
            end
        end

        -- Reassert only a valve owned by this sequence. Fuel is held closed
        -- throughout dry crank and fault/purge, including when the other
        -- engine is running and override_mixture is released.
        if e.fuelGateActive then set(e.fuelValve, 1) end
        e.lastN2 = n2
        e.lastMaster = master
    end

    -- avionics.lua starts each frame with native throttle authority. APU/FBW
    -- may request their own override before this final component runs. Preserve
    -- that request when start control no longer owns an engine.
    local upstreamOverride = get(overrideThrottle)
    local anyActive = isActive(engines[1]) or isActive(engines[2])
    if anyActive then
        if upstreamOverride == 0 then
            for _, e in ipairs(engines) do set(e.throttleUse, get(e.throttle)) end
        end
        set(overrideThrottle, 1)
        for _, e in ipairs(engines) do
            if isActive(e) then
                set(e.throttleUse, 0)
                set(e.idle, 1)
            else
                set(e.idle, 0)
                -- A newly completed engine must not inherit yesterday's zero.
                if e.throttleHandoffPending then
                    set(e.throttleUse, get(e.throttle))
                end
            end
            e.throttleHandoffPending = false
        end
    else
        -- Flush the final start-imposed zero once, then leave native throttle
        -- / FADEC / A/T computation alone. Never force the override every frame.
        for _, e in ipairs(engines) do
            set(e.idle, 0)
            if e.throttleHandoffPending and upstreamOverride == 0 then
                set(overrideThrottle, 1)
                set(e.throttleUse, get(e.throttle))
                set(overrideThrottle, 0)
            end
            e.throttleHandoffPending = false
        end
    end

    -- Apply exactly one fuel command after the sequence chooses its state.
    -- Custom MASTER remains binary; only the native fuel actuator is ramped.
    -- This avoids a full-rich frame on the way to the calibrated 0.25 command.
    -- Global mixture override is needed only while either engine uses the
    -- fractional schedule. Keep the other main engine's selected fuel and
    -- leave the APU's independent actuator untouched.
    updateStarterTorque(dt)
    if anyActive then ownNativeFuelIntro() else releaseNativeFuelIntro() end
    local anyFuelSchedule = followsFuelSchedule(engines[1]) or
        followsFuelSchedule(engines[2])
    set(overrideMixture, anyFuelSchedule and 1 or 0)
    for i, e in ipairs(engines) do
        local fuel = followsFuelSchedule(e) and e.fuelCommand or
            (isActive(e) and 0 or get(e.master))
        if get(e.nativeMaster) ~= fuel then set(e.nativeMaster, fuel) end
        if anyFuelSchedule then set(e.mixture, fuel) end
        if isActive(e) then
            local ignition = followsFuelSchedule(e) and 1 or 0
            if get(e.ign) ~= ignition then set(e.ign, ignition) end
        end
        -- Capture commands AFTER this frame's fuel/ignition writes. These
        -- sparse diagnostics distinguish a native light-off failure from a
        -- script abort without flooding Log.txt during normal operation.
        local changed = e.appliedState ~= e.state
        if changed and e.startMode ~= "NONE" then
            report(i, e, "APPLIED " .. e.state)
        elseif followsFuelSchedule(e) and e.fuelTime <= 5 and
            e.fuelTime >= e.nextFuelCheck then
            report(i, e, "FUEL CHECK")
        end
        if followsFuelSchedule(e) and e.fuelTime >= e.nextFuelCheck then
            e.nextFuelCheck = e.fuelTime + 1
        end
        e.appliedState = e.state
    end
    -- Record our final native writes, not the actuator value before fuel enable.
    for _, e in ipairs(engines) do
        e.lastNativeMaster = get(e.nativeMaster)
    end
    -- Final throttle-floor writes follow start, fuel, and upstream control.
    updateIndependentIdleThrottle(dt)
end

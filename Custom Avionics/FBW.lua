-- SSJ-100 FBWCS, X-Plane 12 / SASL. Replacement for the supplied FBW.lua.
-- The numerical gains and the alpha thresholds are simulation tuning values:
-- the RLE specifies the control laws and limits, not the gain schedule.

local function ref(name) return globalPropertyf(name) end
local function iref(name) return globalPropertyi(name) end
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function move(x, target, step) return x+clamp(target-x, -step, step) end
local function mix(a, b, t) return a+(b-a)*t end

local wing = "sim/flightmodel2/wing/"
local function wingRefs(surface, indices)
    local result = {}
    for _, index in ipairs(indices) do
        result[#result+1] = ref(wing..surface.."["..index.."]")
    end
    return result
end
local function writeAll(refs, value)
    for _, dataref in ipairs(refs) do set(dataref, value) end
end

-- Preserve the supplied wing geometry. Per RLE 2.27.10 p.2:
-- the two INBOARD panels are GS (ground spoilers); the three OUTBOARD
-- panels are MFS (flight/roll spoilers). GS uses speedbrake2 (0deg in flight
-- in Plane Maker); MFS retains speedbrake1 and the existing roll law.
local aileronL = wingRefs("aileron1_deg", {0,8,22,23,24,25,29,30,31})
local aileronR = wingRefs("aileron1_deg", {1,9,10,11,12,13,14,15,19,21})
local elevatorL = wingRefs("elevator1_deg", {8})
local elevatorR = wingRefs("elevator1_deg", {9})
local rudderL = wingRefs("rudder1_deg", {0,8,12,13,24,25,29,30,31})
local rudderR = wingRefs("rudder1_deg", {1,9,10,11,14,15,19,21,22,23})
local flaps = wingRefs("flap1_deg", {0,1,8,9,10,11,12,13,14,15,19,21,22,23,24,25,29,30,31})
local spoilers = wingRefs("speedbrake1_deg", {0,1,8,9,10,11,12,13,15,19,21,22,23,25,29,30,31})
local spoilerPanelsR = {ref(wing.."speedbrake2_deg[14]"), ref(wing.."speedbrake1_deg[15]")}
local spoilerPanelsL = {ref(wing.."speedbrake2_deg[24]"), ref(wing.."speedbrake1_deg[25]")}

-- FCTL feedback is sampled immediately after the physical surface writes.
-- Publish scalar datarefs so the panel retains the completed actuator state,
-- including the roll contribution, independently of X-Plane's next refresh.
-- Both manual speedbrakes and roll spoilers use this SAME feedback path.
local spoilerFeedbackR = {
    createGlobalPropertyf("ssj100/fctl/spoiler_r_inner_deg", 0),
    createGlobalPropertyf("ssj100/fctl/spoiler_r_outer_deg", 0)
}
local spoilerFeedbackL = {
    createGlobalPropertyf("ssj100/fctl/spoiler_l_inner_deg", 0),
    createGlobalPropertyf("ssj100/fctl/spoiler_l_outer_deg", 0)
}
local function publishSpoilerFeedback()
    for section=1,2 do
        set(spoilerFeedbackR[section], clamp(get(spoilerPanelsR[section]),0,50))
        set(spoilerFeedbackL[section], clamp(get(spoilerPanelsL[section]),0,50))
    end
end

local dtRef = ref("frame_time")
local replay = ref("sim/operation/prefs/replay_mode")
local fbw = ref("FBW")
local hyd = ref("elec/hyd/load")
local galley = ref("elec/galley")
local galleyButton = ref("but/elec/galley")
local battery = ref("elec/bat1")
local ap = ref("sim/cockpit/autopilot/autopilot_mode")
local overrideSurfaces = iref("sim/operation/override/override_control_surfaces")
local overrideThrottles = iref("sim/operation/override/override_throttles")
local annotation1 = globalPropertys("fbw/war1")
local annotation2 = globalPropertys("fbw/war2")
local joystickRoll = ref("sim/joystick/yoke_roll_ratio")
local joystickPitch = ref("sim/joystick/yoke_pitch_ratio")
local joystickYaw = ref("sim/joystick/yoke_heading_ratio")
local phi = ref("sim/flightmodel/position/phi")
local theta = ref("sim/flightmodel/position/theta")
local alpha = ref("sim/flightmodel/position/alpha")
local p = ref("sim/flightmodel/position/P")
local q = ref("sim/flightmodel/position/Q")
local loadFactor = ref("sim/flightmodel/forces/g_nrml")
local slip = ref("sim/flightmodel/misc/slip")
local ias = ref("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
local tas = ref("sim/flightmodel/position/true_airspeed")
local radioAlt = ref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
local mach = ref("sim/flightmodel/misc/machno")
local onGround = iref("sim/flightmodel/failures/onground_any")
-- Plane Maker gear 0 is the nose; 2 and 6 are the two main struts.
local leftMainGround = iref("sim/flightmodel2/gear/on_ground[2]")
local rightMainGround = iref("sim/flightmodel2/gear/on_ground[6]")
local groundSpeed = ref("sim/flightmodel/position/groundspeed")
local reverseMode0 = iref("sim/cockpit2/engine/actuators/prop_mode[0]")
local reverseMode1 = iref("sim/cockpit2/engine/actuators/prop_mode[1]")
local rollMoment = ref("sim/flightmodel/forces/L_plug_acf")
local mass = ref("sim/flightmodel/weight/m_total")
local cgOffset = ref("sim/flightmodel/weight/cgz_ref_to_default")
local flapRequest = ref("flaps/req")
local flapActual = ref("sim/flightmodel2/controls/flap1_deploy_ratio")
-- Read the physical flap surfaces, not the handle or a commanded ratio.
local rudderFlapL = ref(wing.."flap1_deg[24]")
local rudderFlapR = ref(wing.."flap1_deg[14]")
local nativeFlapAngles = {
    ref("sim/aircraft/controls/acf_flap_dn[1]"),
    ref("sim/aircraft/controls/acf_flap_dn[2]"),
    ref("sim/aircraft/controls/acf_flap_dn[3]"),
    ref("sim/aircraft/controls/acf_flap_dn[4]")
}
local nativeRudderLeft = ref("sim/aircraft/controls/acf_rudd_lr")
local nativeRudderRight = ref("sim/aircraft/controls/acf_rudd_rr")
local rudderLimitFeedback = createGlobalPropertyf("ssj100/fctl/rudder_limit_deg",27)
local brakeRequest = ref("sim/cockpit2/controls/speedbrake_ratio")
local brakeActual = ref("sim/flightmodel2/controls/speedbrake_ratio")
local throttle0 = ref("sim/cockpit2/engine/actuators/throttle_ratio[0]")
local throttle1 = ref("sim/cockpit2/engine/actuators/throttle_ratio[1]")
local throttleUse0 = ref("sim/flightmodel/engine/ENGN_thro_use[0]")
local throttleUse1 = ref("sim/flightmodel/engine/ENGN_thro_use[1]")
local stab = ref("sim/flightmodel2/controls/stabilizer_deflection_degrees")
local pitchTrimInput = ref("sim/cockpit2/controls/elevator_trim")
local nativePitchTrimTime = ref("sim/aircraft/controls/acf_elev_trim_time")
local autoThrottle = ref("sim/cockpit2/autopilot/autothrottle_enabled")
-- X-Plane's native AP still owns its servo/trim calculations. Surface
-- override is global, however: leaving it off for AP also erases the custom
-- MFS roll contribution. Pass the native TOTAL inputs through to the existing
-- surface geometry while AP is engaged; do not run the manual FBW hold laws
-- on top of AP, filter its servo demand, or freeze its last surface positions.
-- DRT feedback for AP's roll channel; no per-frame log output.
local apRollFeedback={
    input=createGlobalPropertyf("ssj100/fctl/ap_roll_input",0),
    target=createGlobalPropertyf("ssj100/fctl/ap_roll_spoiler_target_deg",0)
}
if type(logInfo)=="function" then
    logInfo("[SSJ MFS AP v2] servo roll input; AP deadband=0.01, manual=1/3, max=15deg")
end
local updateApSurfaces
do
    local input={
        -- TEST 2026-12-22: bypass our FD-error pitch servo and pass X-Plane's
        -- native TOTAL pitch demand directly to the elevator actuators.
        nativePitch=true,
        servoRoll=ref("sim/joystick/servo_roll_ratio"),
        servoPitch=ref("sim/joystick/servo_pitch_ratio"),
        targetVvi=ref("sim/cockpit/autopilot/vertical_velocity"),
        actualVvi=ref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot"),
        altitudeHold=iref("sim/cockpit2/autopilot/altitude_hold_status"),
        vviStatus=iref("sim/cockpit2/autopilot/vvi_status"),
        activeVert=ref("AP/active_vert_mode"),
        alt=ref("sim/cockpit2/gauges/indicators/altitude_ft_pilot"),
        altDial=ref("sim/cockpit/autopilot/altitude"),
        fdPitch=ref("sim/cockpit2/autopilot/flight_director_pitch_deg"),
        theta=ref("sim/flightmodel/position/theta"),
        q=ref("sim/flightmodel/position/Q"),
        fdServo=0,
        logTime=0,
        pitch=0,
        rollL=ref("sim/cockpit2/controls/total_roll_ratio"),
        rollR=ref("sim/cockpit2/controls/total_roll_ratio_copilot"),
        pitchL=ref("sim/cockpit2/controls/total_pitch_ratio"),
        pitchR=ref("sim/cockpit2/controls/total_pitch_ratio_copilot"),
        radioAlt=ref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot"),
        onGround=iref("sim/flightmodel/failures/onground_any"),
        yaw=ref("sim/cockpit2/controls/total_heading_ratio"),
        aileronUp=ref("sim/aircraft/controls/acf_ail1_up"),
        aileronDown=ref("sim/aircraft/controls/acf_ail1_dn"),
        elevatorUp=ref("sim/aircraft/controls/acf_elev_up"),
        elevatorDown=ref("sim/aircraft/controls/acf_elev_dn")
    }
    local lastTrim,trimPosition,trimTarget
    local function degrees(ratio,negativeTravel,positiveTravel)
        ratio=clamp(ratio,-1,1)
        return ratio*(ratio<0 and negativeTravel or positiveTravel)
    end
    updateApSurfaces=function(enabled,dt,trimMin,trimMax,trimRate,ownPitch)
        if not enabled then
            lastTrim,trimPosition,trimTarget=nil,nil,nil
            input.fdServo=0
            set(apRollFeedback.input,0)
            set(apRollFeedback.target,0)
            return 0
        end
        local rollL=clamp(get(input.rollL),-1,1)
        local rollR=clamp(get(input.rollR),-1,1)
        writeAll(aileronL,degrees(rollL,get(input.aileronUp),get(input.aileronDown)))
        writeAll(aileronR,degrees(-rollR,get(input.aileronUp),get(input.aileronDown)))
        if ownPitch then
            -- The virtual sidestick law owns the elevators and the
            -- stabilizer (HSCS autotrim); skip the native servo path.
            lastTrim,trimPosition,trimTarget=nil,nil,nil
            input.fdServo=0
        else
        if input.nativePitch then
            -- Native X-Plane pitch only: no FD-error correction or damping from
            -- this component. TOTAL includes the simulator's AP servo demand.
            local pitchL=degrees(-get(input.pitchL),get(input.elevatorUp),get(input.elevatorDown))
            local pitchR=degrees(-get(input.pitchR),get(input.elevatorUp),get(input.elevatorDown))
            -- Native TOTAL channels already have the cockpit sign convention;
            -- both mirrored tail halves need the same physical deflection.
            set(elevatorL[1],pitchL)
            set(elevatorR[1],pitchR)
            input.fdServo=0
            input.pitch=pitchL
        else
        -- Native AP still owns the modes and the flight director. Convert its
        -- pitch-bar error directly into a damped elevator servo command: the
        -- native servo_pitch_ratio was too weak and lagged behind the FD.
        -- Positive servo means nose-up here; positive Q opposes that command.
        local error=clamp(get(input.fdPitch)-get(input.theta),-15,15)
        local target=clamp(0.06*error-0.04*get(input.q),-0.45,0.45)
        input.fdServo=move(input.fdServo,target,2.0*dt)
        local servo=input.fdServo
        local pitch=degrees(-servo,get(input.elevatorUp),get(input.elevatorDown))
        input.pitch=pitch
        -- Wing 9 is a mirrored (positive-area) copy of wing 8 since the tail
        -- patch: like ailerons and rudders, the right elevator takes the
        -- opposite sign. Equal signs made the halves fight each other and
        -- cancelled pitch authority with flaps out.
        set(elevatorL[1],pitch)
        set(elevatorR[1],-pitch)
        end
        end
        local yaw=degrees(get(input.yaw),get(nativeRudderLeft),get(nativeRudderRight))
        writeAll(rudderL,-yaw)
        writeAll(rudderR,yaw)

        if not ownPitch then
        -- Native electric trim continues to move elevator_trim with AP. With
        -- surface override, its THS motion must be applied here. Use deltas,
        -- preserving the actual incidence on engagement and the existing
        -- 14-degree travel/rate; the manual FBW autotrim stays separate.
        local trim=clamp(get(pitchTrimInput),-1,1)
        if get(input.onGround)~=0 or get(input.radioAlt)<=50 then
            -- RLE HSCS: freeze automatic stabilizer movement at/below 50 ft.
            -- Native X-Plane trim can otherwise bypass updateStabilizer while
            -- its AP is engaged, so this interlock must exist in both paths.
            -- Sample the cockpit input to prevent a queued delta on climb-out.
            trimPosition=clamp(get(stab),trimMin,trimMax)
            trimTarget=trimPosition
            lastTrim=trim
        else
        if lastTrim==nil then
            trimPosition=clamp(get(stab),trimMin,trimMax)
            trimTarget=trimPosition
        else
            local trimDelta=trim-lastTrim
            trimTarget=clamp(trimTarget-(trimMax-trimMin)/2*trimDelta,trimMin,trimMax)
        end
        lastTrim=trim
        end
        trimPosition=move(trimPosition,trimTarget,trimRate*dt)
        set(stab,trimPosition)
        input.logTime=input.logTime+dt
        if input.logTime>=0.5 and type(logInfo)=="function" then
            input.logTime=0
            logInfo(string.format("[SSJ AP SERVO] ALT=%.0f DIAL=%.0f VVI=%.0f CMD=%.0f AH=%d VS=%d VM=%d FD=%.2f THETA=%.2f SERVO=%.3f ELEV=%.2f TRIM=%.3f STAB=%.2f",
                get(input.alt),get(input.altDial),get(input.actualVvi),get(input.targetVvi),
                get(input.altitudeHold),get(input.vviStatus),get(input.activeVert),
                get(input.fdPitch),get(input.theta),input.fdServo,input.pitch,
                get(pitchTrimInput),trimPosition))
        end
        end
        -- Read AP's own actuator demand. Averaging pilot/copilot TOTAL
        -- inputs can dilute it and includes manual trim/CWS contributions.
        local apRoll=clamp(get(input.servoRoll),-1,1)
        set(apRollFeedback.input,apRoll)
        return apRoll
    end
end

local updateApAtState, finishApAtFrame
do
    local autoThrottleArm = iref("sim/cockpit2/autopilot/autothrottle_arm")
    local avionicsPower = iref("sim/cockpit/electrical/avionics_on")
    local atPreviousAP, atPreviousMode, atPreviousPower
    local atExplicitDisconnect = false
    local atWasAirborne = false
    local atLandingInhibit = false
    local apDisconnectDepth = 0
    local apDisconnectRecords = {}
    local atPendingMode, atPendingPower, atPendingCommand
    local atPendingFrames = 0
    local function apAtLog(message)
        if type(logInfo)=="function" then logInfo("[SSJ AP/AT v4] "..message) end
    end
    local function cancelAtKeep()
        atExplicitDisconnect=true
        atPendingMode,atPendingFrames=nil,0
        for _, record in ipairs(apDisconnectRecords) do record.mode=nil end
    end
    local function restoreAtMode(mode, power, allowDisarmed, source)
        if mode==nil or mode<=0 or atExplicitDisconnect or atLandingInhibit or get(replay)~=0
            or (power>0 and get(avionicsPower)<=0) then return false end
        local actual=get(autoThrottle)
        if actual>0 or (actual<0 and not allowDisarmed) then return false end
        -- A native AP disconnect can disarm A/T (-1), not just disengage it (0).
        -- Re-arm first; restore only the previously engaged A/T mode. Never write
        -- the AP state bitfield, trim, yaw damper, speed target or throttle levers.
        if get(autoThrottleArm)==0 then set(autoThrottleArm,1) end
        set(autoThrottle,mode)
        apAtLog(string.format("RESTORE=%s AT=%g->%g WANT=%g ARM=%g",
            source,actual,get(autoThrottle),mode,get(autoThrottleArm)))
        return true
    end
    -- Snapshot BEFORE the simulator handles AP DISC, and repair AFTER every
    -- phase, including a held physical button and its release. Return 1 so the
    -- native AP/trim/yaw-disconnect behaviour still runs normally.
    for _, name in ipairs({
        "sim/autopilot/ap_disc_trim_interrupt",
        "sim/autopilot/servos_off_any", "sim/autopilot/servos_toggle",
        "sim/autopilot/servos_yawd_off_any", "sim/autopilot/servos_yawd_trim_off_any",
        "sim/autopilot/servos_fdir_off", "sim/autopilot/servos2_toggle",
        "sim/autopilot/servos_fdir2_off", "sim/autopilot/servos3_toggle",
        "sim/autopilot/servos_fdir3_off", "sim/autopilot/fdir_servos_down_one",
        "sim/autopilot/fdir2_servos_down_one"
    }) do
        local command=findCommand(name)
        if command~=nil then
            local commandName=name
            local record={}
            apDisconnectRecords[#apDisconnectRecords+1]=record
            registerCommandHandler(command,1,function(phase)
                apDisconnectDepth=apDisconnectDepth+1
                record.ap,record.at,record.arm=get(ap),get(autoThrottle),get(autoThrottleArm)
                if phase==0 then
                    record.mode=nil
                    record.power=get(avionicsPower)
                    if record.ap==2 and record.at>0 and not atExplicitDisconnect
                        and get(replay)==0 then record.mode=record.at end
                end
                return 1
            end)
            registerCommandHandler(command,0,function(phase)
                local restored=false
                if get(ap)<2 then
                    restored=restoreAtMode(record.mode,record.power or 0,true,commandName)
                    -- Some writers apply the native reset in the next flight loop.
                    -- Limit this repair to two frames after a known AP command;
                    -- a separate A/T command cancels it immediately.
                    if record.mode~=nil and not atExplicitDisconnect then
                        atPendingMode,atPendingPower,atPendingCommand=
                            record.mode,record.power,commandName
                        atPendingFrames=2
                    end
                end
                if phase==0 or restored then
                    apAtLog(string.format("CMD=%s PHASE=%d AP=%g->%g AT=%g->%g ARM=%g->%g KEEP=%s",
                        commandName,phase,record.ap or -1,get(ap),record.at or -1,
                        get(autoThrottle),record.arm or -1,get(autoThrottleArm),tostring(record.mode)))
                end
                if phase==2 then record.mode=nil end
                apDisconnectDepth=math.max(0,apDisconnectDepth-1)
                return 1
            end)
        end
    end
    -- Observe explicit A/T requests BEFORE they run. An A/T-off command called
    -- internally by AP DISC is part of that AP operation, not a second pilot
    -- request. An independent A/T button always takes priority, even while an
    -- AP-disconnect button is held or both buttons are pressed in one frame.
    for _, name in ipairs({"sim/autopilot/autothrottle_off",
        "sim/autopilot/autothrottle_hard_off", "sim/autopilot/autothrottle_toggle",
        "sim/autopilot/autothrottle_n1epr_toggle", "sim/autopilot/autothrottle_arm"}) do
        local command=findCommand(name)
        if command~=nil then
            local commandName=name
            registerCommandHandler(command,1,function(phase)
                if phase~=2 and apDisconnectDepth==0 then
                    cancelAtKeep()
                    if phase==0 then apAtLog("EXPLICIT_AT="..commandName) end
                end
                return 1
            end)
        end
    end
    -- A/T ON is an engagement request, not an arm request. Consume the native
    -- command so its AP/FD-dependent fallback cannot leave A/T merely armed.
    local atOnCommand=findCommand("sim/autopilot/autothrottle_on")
    if atOnCommand~=nil then
        registerCommandHandler(atOnCommand,1,function(phase)
            if phase==0 then
                cancelAtKeep()
                set(autoThrottleArm,1)
                set(autoThrottle,1) -- SPEED/MACH
                apAtLog("AT_ON_ENGAGED")
            end
            return 0
        end)
    end
    apAtLog("LOADED; command-phase AP DISC guard active")
    updateApAtState=function(apState)
        if get(replay)==0 then
            if get(onGround)==0 then
                atWasAirborne=true
                atLandingInhibit=false
            elseif atWasAirborne then
                -- First touchdown after an airborne segment: cancel any pending
                -- AP-disconnect restoration before it can resurrect A/T on rollout.
                cancelAtKeep()
                set(autoThrottle,0)
                set(autoThrottleArm,0)
                atWasAirborne=false
                atLandingInhibit=true
                apAtLog("LANDING_AT_OFF")
            end
        end
        -- Also cover cockpit controls that write the AP-mode dataref directly.
        -- An actual power loss invalidates the snapshot; a custom aircraft with
        -- avionics_on already zero does not veto an explicit AP-only disconnect.
        if get(replay)==0 and not atExplicitDisconnect and apState<2 then
            if atPendingFrames>0 then
                restoreAtMode(atPendingMode,atPendingPower or 0,true,atPendingCommand)
                atPendingFrames=atPendingFrames-1
            elseif atPreviousAP==2 then
                restoreAtMode(atPreviousMode,atPreviousPower or 0,true,"AP_MODE_EDGE")
            end
        else
            atPendingFrames=0
        end
    end
    finishApAtFrame=function()
        if get(replay)==0 then
            atPreviousAP,atPreviousMode,atPreviousPower=get(ap),get(autoThrottle),get(avionicsPower)
        else
            atPreviousAP,atPreviousMode,atPreviousPower=nil,nil,nil
        end
        atExplicitDisconnect=false
    end
end
local engineButton = ref("but/startL")
local activeVertMode = ref("AP/active_vert_mode")
local speedTarget = ref("sim/cockpit/autopilot/airspeed")
local vviCommand = ref("sim/cockpit/autopilot/vertical_velocity")
local vviAuto = ref("AP/vvi_auto")
local glideslopeStatus = iref("sim/cockpit2/autopilot/glideslope_status")

-- A/T thrust limits are local to this component; no Plane Maker engine,
-- fuel-flow, RPM, FADEC notch, or flight-control parameters are changed.
local updateAtThrust, releaseAtThrust
do
    local MCL_N1, MCT_N1, LIMIT_AGL = 91.4, 94, 1500
    local KP, KI, KD = 0.020, 0.008, 0.020
    local KI_CLB = 0.025 -- faster removal of the steady CLB N1 shortfall
    local paused = iref("sim/time/paused")
    local afloor = ref("AP/afloors")
    local vnav = ref("AP/vnav")
    local nativeToga = iref("sim/cockpit2/autopilot/TOGA_status")
    local altitudeHold = iref("sim/cockpit2/autopilot/altitude_hold_status")
    local gaButton = ref("AP/gatrk")
    local gaSelected = false
    local ownedOverride = false
    local previousMode, previousLimit, logTimer = 0, 0, 0
    local modeFeedback = createGlobalPropertyf("ssj100/at/thrust_mode",0)
    local limitFeedback = createGlobalPropertyf("ssj100/at/n1_limit",0)
    local channels = {}
    for i=1,2 do
        local index, side = "["..(i-1).."]", i==1 and "L" or "R"
        channels[i] = {
            lever = i==1 and throttle0 or throttle1,
            applied = i==1 and throttleUse0 or throttleUse1,
            fan = ref("sim/flightmodel/engine/ENGN_N1_"..index),
            core = ref("sim/flightmodel/engine/ENGN_N2_"..index),
            burning = iref("sim/flightmodel2/engines/engine_is_burning_fuel"..index),
            master = ref("sim/cockpit2/engine/actuators/mixture_ratio"..index),
            starter = iref("sim/cockpit2/engine/actuators/starter_hit"..index),
            failure = iref("sim/operation/failures/rel_engfai"..(i-1)),
            fire = iref("sim/operation/failures/rel_engfir"..(i-1)),
            reverse = i==1 and reverseMode0 or reverseMode1,
            bucket = ref("sim/flightmodel2/engines/thrust_reverser_deploy_ratio"..index),
            idleTrim = ref("eng/idle_throttle_trim"..side),
            idleActive = ref("eng/idle_floor_active"..side),
            commandFeedback = createGlobalPropertyf("ssj100/at/throttle_command"..side,0)
        }
    end
    local function finite(x)
        return type(x)=="number" and x==x and math.abs(x)<math.huge
    end
    local function clearChannel(s)
        s.filtered, s.integral, s.command = nil, nil, nil
    end
    -- Observe the existing GA button without consuming its command. Its
    -- released value (AP/gatrk=2) is a button event, not a permanent thrust mode.
    local gaCommand=findCommand("APGA")
    if gaCommand~=nil then
        registerCommandHandler(gaCommand,1,function(phase)
            if phase==0 then gaSelected=true end
            return 1
        end)
    end
    for _,name in ipairs({"CLB","ALTHOLD","VNAV",
        "sim/autopilot/vertical_speed", "sim/autopilot/altitude_hold",
        "sim/autopilot/flight_level_change", "sim/autopilot/glideslope",
        "sim/autopilot/autothrottle_on"}) do
        local command=findCommand(name)
        if command~=nil then
            registerCommandHandler(command,1,function(phase)
                if phase==0 then gaSelected=false end
                return 1
            end)
        end
    end
    local function idleCommand(s)
        -- Keep starter.lua's own learned 24.3-N1 idle floor. Never replace
        -- its fuel/start logic or raise a cockpit lever above the IDLE stop.
        if s.idleTrim~=nil and s.idleActive~=nil and get(s.idleActive)==1 then
            local trim=get(s.idleTrim)
            if finite(trim) then return clamp(trim,0,0.10) end
        end
        return 0
    end
    local function n1Command(s,dt,limit,request,climb)
        local fan=get(s.fan)
        local prior=s.filtered or fan
        s.filtered=prior+(fan-prior)*(1-math.exp(-dt/0.25))
        local rate=clamp((s.filtered-prior)/dt,-20,20)
        local measuredError=limit-s.filtered
        local error=measuredError-clamp(3*rate,-15,25)
        -- SPEED/MACH is a ceiling, not a fixed thrust request: below the
        -- approaching N1 limit the native speed servo passes through unchanged.
        if s.integral==nil then
            if not climb and s.filtered+2.5*math.max(rate,0)<limit-0.5 then
                return request
            end
            local actual=get(s.applied)
            if not finite(actual) then actual=request end
            s.integral=clamp(actual,0,1)-KP*measuredError
            s.command=clamp(actual,0,1)
        end
        local raw=s.integral+KP*error-KD*rate
        local cap=clamp(raw,0,1)
        -- Anti-windup covers both physical stops and a lower native speed
        -- request. Each channel uses only its OWN N1, actuator and integrator.
        local positive=error>0 and raw<1 and (climb or request>=cap-0.001)
        local negative=error<0 and raw>0
        if positive or negative then
            local integralGain=climb and KI_CLB or KI
            s.integral=clamp(s.integral+integralGain*error*dt,-2,2)
        end
        cap=clamp(s.integral+KP*error-KD*rate,0,1)
        -- Limit increases smoothly; decreases must remain free to enforce the
        -- ceiling immediately and to follow an IDLE/overspeed request.
        cap=math.min(cap,s.command+0.08*dt)
        s.command=cap
        return climb and cap or math.min(request,cap)
    end
    updateAtThrust=function(dt,upstreamOverride)
        if get(paused)~=0 then return end
        local vertical=get(ap)==2 and get(activeVertMode) or 0
        if vertical>0 or get(onGround)~=0 then gaSelected=false end
        local running, count = {}, 0
        local reverse=false
        for i,s in ipairs(channels) do
            local fan, core=get(s.fan), get(s.core)
            running[i]=get(s.burning)==1 and get(s.master)>0.5
                and get(s.starter)==0 and get(s.failure)~=6 and get(s.fire)~=6
                and finite(fan) and finite(core) and core>=51
            if running[i] then count=count+1 end
            reverse=reverse or get(s.reverse)==3 or get(s.bucket)>0.001 or get(s.lever)<0
        end
        local mode, limit = 0, count==1 and MCT_N1 or MCL_N1
        local at=get(autoThrottle)
        if at<=0 or (get(nativeToga)~=2 and get(altitudeHold)==2) then
            gaSelected=false
        end
        local eligible=get(replay)==0 and get(onGround)==0 and count>0
            and not reverse and get(afloor)==0 and get(vnav)==0
            and get(nativeToga)~=2 and get(gaButton)~=1 and not gaSelected
        if eligible and at>0 and vertical==2 then
            mode=3 -- DES IDLE; preserve the pre-existing descent below 1500 ft
        elseif eligible and get(radioAlt)>LIMIT_AGL then
            if at>0 and vertical==1 then mode=2 -- CLB THRUST
            elseif at==1 then mode=1 end       -- native SPEED / MACH
        end
        set(modeFeedback,mode) set(limitFeedback,mode>0 and limit or 0)
        if mode==0 then
            for _,s in ipairs(channels) do clearChannel(s) end
            ownedOverride=false
            previousMode,previousLimit=0,0
            return
        end
        local outputs, anyOverride = {}, mode~=1
        for i,s in ipairs(channels) do
            if running[i] then
                local request=get(s.lever)
                if finite(request) then
                    request=clamp(request,0,1)
                    local output
                    if mode==3 then
                        -- DES starts from the actual current command and retards
                        -- each lever smoothly instead of stepping directly to IDLE.
                        s.filtered,s.integral=nil,nil
                        if not finite(s.command) then
                            local actual=get(s.applied)
                            s.command=finite(actual) and clamp(actual,0,1) or request
                        end
                        s.command=math.max(0,s.command-0.08*dt)
                        output=s.command
                    else
                        output=n1Command(s,dt,limit,request,mode==2)
                    end
                    outputs[i]=output
                    anyOverride=anyOverride or output<request-0.000001
                    set(s.commandFeedback,output)
                end
            else
                clearChannel(s) -- stopped/starting engine retains its own owner
            end
        end
        if anyOverride then
            -- The override is global, but its actuators are separate. Preserve
            -- an upstream starter/idle actuator; otherwise pass each own lever
            -- through before writing ONLY the running engines' A/T outputs.
            if upstreamOverride==0 then
                for _,s in ipairs(channels) do set(s.applied,get(s.lever)) end
            end
            set(overrideThrottles,1)
            ownedOverride=true
            for i,s in ipairs(channels) do
                if outputs[i]~=nil then
                    set(s.lever,outputs[i])
                    set(s.applied,outputs[i]<=0.0015 and idleCommand(s) or outputs[i])
                end
            end
        else
            ownedOverride=false
        end
        logTimer=logTimer+dt
        if type(logInfo)=="function" and
            (previousMode~=mode or previousLimit~=limit or logTimer>=5) then
            local names={"SPEED/MACH","CLB THRUST","DES IDLE"}
            logInfo(string.format("[SSJ AT v1] %s AGL=%.0f RUN=%d LIMIT_N1=%.1f N1=%.2f/%.2f CMD=%.4f/%.4f",
                names[mode],get(radioAlt),count,limit,get(channels[1].fan),get(channels[2].fan),
                outputs[1] or -1,outputs[2] or -1))
            logTimer=0
        end
        previousMode,previousLimit=mode,limit
    end
    releaseAtThrust=function()
        if ownedOverride then set(overrideThrottles,0) end
        ownedOverride=false
    end
end


local manualAirbrakeFailures = {
    iref("sim/operation/failures/rel_elv_L_jam"),
    iref("sim/operation/failures/rel_elv_R_jam"),
    iref("sim/operation/failures/rel_hstbL"),
    iref("sim/operation/failures/rel_hstbR")
}
local rollSpoilerFailures = {{}, {}}
for _, surface in ipairs({"elev", "sbrk"}) do
    for number=1,2 do
        for _, side in ipairs({"lft", "rgt"}) do
            for _, failure in ipairs({"lock", "mxdn", "mxup", "cntr", "gone"}) do
                local dr = iref("sim/operation/failures/rel_fcon_"..surface.."_"..number.."_"..side.."_"..failure)
                manualAirbrakeFailures[#manualAirbrakeFailures+1] = dr
                if surface == "sbrk" then
                    rollSpoilerFailures[number][#rollSpoilerFailures[number]+1] = dr
                end
            end
        end
    end
end
local function failed(references)
    for _, dataref in ipairs(references) do
        if get(dataref) == 6 then return true end
    end
    return false
end

-- Protections from the RLE. Alpha values are aircraft tuning points from
-- the preceding FBW script; they are not certified SSJ-100 alpha schedules.
-- RLE (HSCS/FBWCS): alpha protections depend on flap configuration. With
-- flaps out the aircraft flies slower and closer to the aero stall, so the
-- protection band sits earlier (8/9 deg); with a clean wing normal-law
-- authority is kept to a higher alpha (clean alpha-max is well above 13 deg
-- on the SSJ), so the band moves to 11/12.5 deg.
local function alphaProt() return get(flapActual)>0.05 and 8 or 11 end
local function alphaLimit() return get(flapActual)>0.05 and 9 or 12.5 end


-- RLE 2.27.10 p.11: disconnect AP after two continuous seconds above alpha PROT.
-- Use the existing AP-only command path so the independent A/T mode is retained.
local updateAlphaProtDisconnect
do
    local aboveProtTime = 0
    local paused = iref("sim/time/paused")
    local disconnect = findCommand("sim/autopilot/servos_off_any")
    updateAlphaProtDisconnect = function(dt, direct)
        if direct or get(replay)~=0 or get(onGround)~=0 or get(ap)~=2
            or get(alpha)<=alphaProt() then
            aboveProtTime=0
            return
        end
        if get(paused)~=0 then return end
        aboveProtTime=aboveProtTime+dt
        if aboveProtTime>=2-1e-9 then
            aboveProtTime=0
            if disconnect~=nil then commandOnce(disconnect) end
            if get(ap)==2 then set(ap,1) end
        end
    end
end
local MAX_G = 2.5
local MIN_G = -1.0
-- Load-factor limits follow configuration (RLE): clean wing -1..+2.5 g,
-- with high-lift devices out 0..+2.0 g.
local function maxGProt() return get(flapActual)>0.05 and 2.0 or MAX_G end
local function minGProt() return get(flapActual)>0.05 and 0.0 or MIN_G end
local STAB_MIN, STAB_MAX = -12, 2
-- SAE AIR6052A (2022), section 4.17, table 17A, p.38: SSJ100 HSTA
-- constant speed 0.58 deg/s with both motors; half speed with one motor.
-- RRJ-95 RLE 2.27.20 p.7: deployed high-lift doubles the clean rate.
-- CONFIGURATION ASSUMPTION: SAE does not identify the flap configuration.
-- TUNED (2026-11-03): the certified-rate trims (0.58/0.29) made the
-- end-to-end trim time 24/48 s and the AP's pitch response felt far too
-- sluggish. Raised per pilot request to 0.80/0.40 deg/s (trim time 17.5/35 s).
local STAB_RATE_DEPLOYED = 0.80
local STAB_RATE_CLEAN = 0.40
local originalNativePitchTrimTime
local function stabilizerRate()
    return get(flapActual)>0.02 and STAB_RATE_DEPLOYED or STAB_RATE_CLEAN
end
local function restoreNativeStabilizerRate()
    if originalNativePitchTrimTime~=nil
        and math.abs(get(nativePitchTrimTime)-originalNativePitchTrimTime)>0.000001 then
        set(nativePitchTrimTime,originalNativePitchTrimTime)
    end
end
local function updateNativeStabilizerRate()
    if originalNativePitchTrimTime==nil then
        originalNativePitchTrimTime=get(nativePitchTrimTime)
    end
    if get(replay)~=0 then
        restoreNativeStabilizerRate()
        return
    end
    -- Native trim time is end-to-end (ratio -1..+1). The manual STAB
    -- delta below maps that input span onto the same 14-degree travel.
    -- Set the native command rate too: do not leave a faster input
    -- accumulating a queued target behind a slower physical actuator.
    -- X-Plane/AP also uses this setting while FBW releases the surfaces.
    local seconds=(STAB_MAX-STAB_MIN)/stabilizerRate()
    if math.abs(get(nativePitchTrimTime)-seconds)>0.000001 then
        set(nativePitchTrimTime,seconds)
    end
end
local DEG = math.pi/180
-- RLE gives the endpoints, but no IAS breakpoints for the 61 -> 54 deg
-- schedule. Retain the existing aircraft's 100..330 kt tuning interval.
local BANK_SPEED_LOW, BANK_SPEED_HIGH = 100, 330
-- Roll-control actuator: approximately 0.7 s neutral-to-full travel.
-- Filter removes frame-to-frame FBW command noise before the rate limit.
local AILERON_RATE, AILERON_FILTER_TAU, BANK_RATE_FILTER_TAU = 45, 0.10, 0.12
-- Damp slip noise and move the physical rudder at an actuator-limited rate.
-- The exterior rudder animation reads rudder1_deg[0], written below.
local RUDDER_RATE, RUDDER_FILTER_TAU, SLIP_FILTER_TAU = 55, 0.10, 0.12
-- Supplied rudder-travel graph, mapped to cockpit detents 0 / 1 / 2 / 3 / FULL.
-- The pilot specifies BOTH 3 and FULL as landing configurations: use +/-27
-- below 162 kt for both, then reduce linearly to +/-8 at 243 kt. This also
-- applies to FULL instead of the graph's earlier FULL reduction below 162.
-- Clean NORMAL low-speed travel is approximately 19.5 deg on the plot;
-- flap 1/2 use 24 deg. High-speed travel is 7 deg clean, 8 deg with flaps.
-- DIRECT: approximately 8.3 deg clean on the plot, 21 deg at flap 1 or more,
-- independent of IAS. Interpolate actual flap travel between detents; keep
-- the aircraft's existing physical flap angles and animation unchanged.
local RUDDER_SPEED_LOW, RUDDER_SPEED_HIGH = 162, 243
local RUDDER_LOW_SPEED_LIMITS = {19.5,24,24,27,27}
local RUDDER_HIGH_SPEED_LIMITS = {7,8,8,8,8}
-- Existing FBW actuator angles for the same five cockpit detents. This
-- limiter translates configurations without changing flap aerodynamics.
local FBW_FLAP_ANGLES = {0,5,15,25,36}
local rudderTravelLimit = 27
local originalNativeRudderLeft, originalNativeRudderRight

local function rudderFlapConfiguration(direct)
    local actual = math.max(0,0.5*(get(rudderFlapL)+get(rudderFlapR)))
    local previous = 0
    for detent=1,4 do
        -- In DIRECT, X-Plane owns the flaps and uses its Plane Maker table.
        -- NORMAL (including AP) uses updateFlaps() and its existing angles.
        local nextAngle = direct and get(nativeFlapAngles[detent])
            or FBW_FLAP_ANGLES[detent+1]
        nextAngle = math.max(previous+0.001,nextAngle)
        if actual<=nextAngle then
            return detent-1+clamp((actual-previous)/(nextAngle-previous),0,1)
        end
        previous = nextAngle
    end
    return 4
end

local function rudderEnvelope(speed, configuration, direct)
    configuration = clamp(configuration,0,4)
    if direct then return mix(8.3,21,clamp(configuration,0,1)) end
    local index = math.min(math.floor(configuration)+1,4)
    local fraction = configuration-(index-1)
    local low = mix(RUDDER_LOW_SPEED_LIMITS[index],
        RUDDER_LOW_SPEED_LIMITS[index+1],fraction)
    local high = mix(RUDDER_HIGH_SPEED_LIMITS[index],
        RUDDER_HIGH_SPEED_LIMITS[index+1],fraction)
    return mix(low,high,clamp((speed-RUDDER_SPEED_LOW)/
        (RUDDER_SPEED_HIGH-RUDDER_SPEED_LOW),0,1))
end

local function setRudderTravel(dataref, value)
    if math.abs(get(dataref)-value)>0.000001 then set(dataref,value) end
end

local function restoreNativeRudderTravel()
    if originalNativeRudderLeft~=nil then
        setRudderTravel(nativeRudderLeft,originalNativeRudderLeft)
        setRudderTravel(nativeRudderRight,originalNativeRudderRight)
    end
end

local function updateRudderTravel(direct)
    if originalNativeRudderLeft==nil then
        originalNativeRudderLeft=get(nativeRudderLeft)
        originalNativeRudderRight=get(nativeRudderRight)
    end
    rudderTravelLimit=rudderEnvelope(get(ias),rudderFlapConfiguration(direct),direct)
    set(rudderLimitFeedback,rudderTravelLimit)
    if get(replay)~=0 then
        -- Replay owns the recorded surfaces; do not alter its rudder motion.
        restoreNativeRudderTravel()
    else
        -- Limit simulator-owned rudders too, including AP and DIRECT.
        -- No surface override or joystick write is needed in either mode.
        setRudderTravel(nativeRudderLeft,rudderTravelLimit)
        setRudderTravel(nativeRudderRight,rudderTravelLimit)
    end
end
-- The RLE specifies 19.5 deg and the >1/3 stick threshold for roll spoilers,
-- but no actuator travel time in roll control. 0.75 s is a simulator tuning
-- value; the RLE's 1.5-2 s is for INHIBITED manual airbrake retraction.
local ROLL_SPOILER_RATE = 19.5/1
local function bankEnvelope(aoa, speed)
    local aoaMix = clamp((aoa-alphaProt())/(alphaLimit()-alphaProt()),0,1)
    local speedMix = clamp((speed-BANK_SPEED_LOW)/
        (BANK_SPEED_HIGH-BANK_SPEED_LOW),0,1)
    -- At alpha PROT: 35 hold / 61..54 maximum. At alpha LIMIT:
    -- 27 hold / 52..45 maximum. Both limits interpolate continuously.
    return mix(35,27,aoaMix),
        mix(mix(61,54,speedMix),mix(52,45,speedMix),aoaMix)
end

local bankTarget
local wasRollNeutral, wasPitchNeutral = false, false
local wasPitchRecovery = false
local neutralRollTime, captureRollDirection = 0, 0
-- Soften only angular-rate feedback for 0.30 s after stick release.
-- Attitude targets, hold gains and protection commands stay active.
local RELEASE_BLEND_TIME, RELEASE_RATE_WEIGHT = 0.30, 0.70
local neutralPitchTime = 1
local bankIntegral, rollTrim, lastBank = 0, 0, nil
local bankRateFiltered, aileronTargetFiltered, aileronPosition
local pitchRateIntegral, pitchGIntegral, rollRateIntegral = 0, 0, 0
-- RLE HSCS: in alpha protection automatic stabilizer trim re-engages only
-- when the INTEGRAL of the nose-down elevator command reaches 15 deg·s.
-- Kept in one table: SASL caps the main chunk at 200 local variables.
local trimGuard = {int=0, afloor=false, elev=nil} -- elev: pitch actuator filter
local pitchLoadFiltered
local yawIntegral = 0
local slipFiltered, rudderTargetFiltered, rudderPosition
local stabPosition, stabTarget, previousTrimInput
local stabilizerAutoActive=false
local flapPosition, brakePosition = nil, 0
local rollSpoilerPositionL, rollSpoilerPositionR = 0, 0
local groundSpoilerPosition = 0
local brakeBlocked, blockStart, blockTime = false, 0, 0
local groundBrakeAirTime, groundBrakeLandingPending = 0, false
local groundBrakeDeployed = false
local hydraulicLoss, lastControl = 0, false
local lastBell, lastPtu, lastMode = false, false, false
local manualFbwOff = false
local modeSound = loadSample("sounds/alert/directmode.wav")
local bellSound = loadSample("sounds/alert/bell.wav")
local ptuSound = loadSample("sounds/alert/PTU.wav")

local function resetControl()
    bankTarget, lastBank = nil, nil
    bankRateFiltered, aileronTargetFiltered, aileronPosition = nil, nil, nil
    wasRollNeutral, wasPitchNeutral = false, false
    wasPitchRecovery = false
    neutralRollTime, captureRollDirection = 0, 0
    neutralPitchTime = 1
    bankIntegral, rollTrim, rollRateIntegral = 0, 0, 0
    pitchRateIntegral, pitchGIntegral = 0, 0
    trimGuard.int, trimGuard.afloor = 0, false
    pitchLoadFiltered=nil
    yawIntegral = 0
    slipFiltered, rudderTargetFiltered, rudderPosition = nil, nil, nil
    trimGuard.elev=nil
    stabPosition, stabTarget, previousTrimInput = nil, nil, nil
    stabilizerAutoActive=false
end

local function writeAilerons(command, dt)
    local target=clamp(command,-27,27)
    if aileronPosition==nil then
        -- On AP/FBW takeover, start from the actual surface positions.
        -- The two wings have opposite signs in this aircraft's mapping.
        aileronPosition=clamp((get(aileronL[6])-get(aileronR[8]))/2,-27,27)
        aileronTargetFiltered=aileronPosition
    end
    local fraction=1-math.exp(-dt/AILERON_FILTER_TAU)
    aileronTargetFiltered=aileronTargetFiltered+
        fraction*(target-aileronTargetFiltered)
    aileronPosition=move(aileronPosition,aileronTargetFiltered,AILERON_RATE*dt)
    writeAll(aileronL,clamp(aileronPosition,-15,27))
    writeAll(aileronR,clamp(-aileronPosition,-15,27))
end
local function writeElevators(noseUp, dt)
    -- Existing airframe uses the opposite sign on the right stabilizer strip.
    -- Pitch actuator: filter the frame-to-frame FBW command noise (tau 0.08 s)
    -- and move the surface at an 80 deg/s actuator-limited rate (EHS class),
    -- like the roll and yaw channels.
    local command = clamp(noseUp, -22, 27)
    if trimGuard.elev==nil then
        -- On FBW takeover start from the commanded deflection; the raw loop
        -- output before this point already drives the surfaces every frame.
        trimGuard.elev={target=command,pos=command}
    end
    local fraction=1-math.exp(-dt/0.08)
    trimGuard.elev.target=trimGuard.elev.target+
        fraction*(command-trimGuard.elev.target)
    trimGuard.elev.pos=move(trimGuard.elev.pos,trimGuard.elev.target,80*dt)
    writeAll(elevatorL, -trimGuard.elev.pos)
    writeAll(elevatorR, -trimGuard.elev.pos)
    -- Return the actually applied (smoothed) deflection so the automatic
    -- stabilizer trim integrates a clean signal instead of frame noise.
    return trimGuard.elev.pos
end
local function writeRudder(command, dt)
    local target = clamp(command, -rudderTravelLimit, rudderTravelLimit)
    if rudderPosition==nil then
        -- Start from the actual surface angle when FBW takes control.
        rudderPosition=clamp((get(rudderR[8])-get(rudderL[6]))/2,
            -rudderTravelLimit,rudderTravelLimit)
        rudderTargetFiltered=rudderPosition
    end
    local fraction=1-math.exp(-dt/RUDDER_FILTER_TAU)
    rudderTargetFiltered=rudderTargetFiltered+
        fraction*(target-rudderTargetFiltered)
    -- The filter must not preserve an old, larger limit after acceleration
    -- or a configuration change. Normal pedal movement keeps the same rate
    -- and smoothing; the final PHYSICAL deflection respects both signs.
    rudderTargetFiltered=clamp(rudderTargetFiltered,-rudderTravelLimit,rudderTravelLimit)
    rudderPosition=clamp(move(rudderPosition,rudderTargetFiltered,RUDDER_RATE*dt),
        -rudderTravelLimit,rudderTravelLimit)
    writeAll(rudderL,-rudderPosition)
    writeAll(rudderR,rudderPosition)
end

local function updateFlaps(dt)
    local selected = clamp(get(flapRequest), 0, 1)
    if flapPosition==nil then
        -- Preserve deployed surfaces when loading an approach situation.
        flapPosition=clamp(get(flaps[1]),0,36)
    end
    local target = selected <= 0.25 and 20*selected
        or selected <= 0.5 and (5+40*(selected-0.25))
        or selected <= 0.75 and (15+40*(selected-0.5))
        or (25+44*(selected-0.75)) -- RLE 2.27.50 p.6: FULL = 36 deg
    flapPosition = move(flapPosition, target, 3*dt)
    writeAll(flaps, flapPosition)
    set(flapActual, flapPosition/36)
end

local function updateGroundSpeedbrakes(dt, airborne)
    local left = get(leftMainGround)==1
    local right = get(rightMainGround)==1
    local both = left and right
    local request = get(brakeRequest)
    local armed = request<0
    local reversing0 = get(reverseMode0)==3
    local reversing1 = get(reverseMode1)==3

    -- Confirm flight without depending on total_flight_time or nose contact.
    if airborne and not left and not right then
        groundBrakeAirTime = groundBrakeAirTime+dt
        if groundBrakeAirTime>=0.5 then groundBrakeLandingPending=true end
    else
        groundBrakeAirTime=0
    end
    local touchdown = both and groundBrakeLandingPending
    if touchdown then groundBrakeLandingPending=false end
    local idle = get(throttle0)<=0.03 and get(throttle1)<=0.03
    local rejectedTakeoff = both and get(groundSpeed)>40*0.514444444
        and get(radioAlt)<5 and (idle or reversing0 or reversing1)
    if armed and (touchdown or rejectedTakeoff) then
        -- One write per event. The usual surface actuator below owns motion;
        -- the handle and other systems see the same deployed request.
        set(brakeRequest,1)
        groundBrakeDeployed=true
    elseif groundBrakeDeployed then
        if request<=0 then
            groundBrakeDeployed=false -- pilot stow/re-arm
        elseif (get(throttle0)>0.85 and not reversing0)
            or (get(throttle1)>0.85 and not reversing1) then
            set(brakeRequest,0) -- one stow on go-around, never during reverse
            groundBrakeDeployed=false
        elseif not left and not right and get(radioAlt)>5 then
            groundBrakeDeployed=false
        end
    end
    return left or right
end

local function updateSpeedbrakes(dt, rollInput, airborne, apEngaged)
    local mainContact=updateGroundSpeedbrakes(dt,airborne)
    airborne=airborne and not mainContact
    local requested = 35*clamp(get(brakeRequest), 0, 1) -- -0.5 = ARMED
    -- A short landing bounce must not apply FULL-flap airbrake inhibition
    -- to an already triggered ground deployment below five feet.
    local inhibited = airborne and not groundBrakeDeployed and
        (get(throttle0)>0.85 or get(throttle1)>0.85
         or get(flapActual)>=0.98 or failed(manualAirbrakeFailures))
    if inhibited then
        if not brakeBlocked then
            blockStart, blockTime, brakeBlocked = brakePosition, 0, true
        end
        blockTime = math.min(1.75, blockTime+dt)
        brakePosition = blockStart*(1-blockTime/1.75)
    else
        brakeBlocked = false
        brakePosition = move(brakePosition, requested, 25*dt)
    end

    local rollExtension = 0
    local rollSide = 0
    -- A/P servo demand is a control-surface ratio, not a sidestick rate
    -- request. Do not discard its small corrections with the manual 1/3
    -- stick threshold. 1% is only an AP noise deadband; both paths retain
    -- the 15-degree maximum and the existing actuator rate/envelope below.
    local rollDeadband=apEngaged and 0.01 or 1/3
    local rollSpan=apEngaged and (1-rollDeadband) or 2/3
    if airborne and math.abs(rollInput)>rollDeadband then
        rollExtension = 15*clamp((math.abs(rollInput)-rollDeadband)/rollSpan, 0, 1)
        -- Roll spoilers are roll actuators. They must retract as the allowed
        -- bank is reached, otherwise their continuous rolling moment defeats
        -- the aileron limit and carries the aircraft beyond the envelope.
        local holdLimit,maxLimit=bankEnvelope(get(alpha),get(ias))
        local heldLimit=mix(holdLimit,maxLimit,math.abs(rollInput))
        local towardBank=(rollInput>0 and 1 or -1)*get(phi)
        local headroom=heldLimit-towardBank
        rollExtension=rollExtension*clamp((headroom-2)/12,0,1)
        rollSide=rollInput>0 and 1 or -1
    end
    -- Only the three OUTBOARD MFS panels on each wing receive roll input.
    -- Stow the old wing before deploying the opposite wing, as before.
    local step=ROLL_SPOILER_RATE*dt
    local mfsFailed=failed(rollSpoilerFailures[2])
    set(apRollFeedback.target,apEngaged and not mfsFailed and rollSide*rollExtension or 0)
    if rollSide~=1 or mfsFailed then
        rollSpoilerPositionR=move(rollSpoilerPositionR,0,step)
    end
    if rollSide~=-1 or mfsFailed then
        rollSpoilerPositionL=move(rollSpoilerPositionL,0,step)
    end
    if rollSide==1 and rollSpoilerPositionL<0.001 and not mfsFailed then
        rollSpoilerPositionR=move(rollSpoilerPositionR,rollExtension,step)
    elseif rollSide==-1 and rollSpoilerPositionR<0.001 and not mfsFailed then
        rollSpoilerPositionL=move(rollSpoilerPositionL,rollExtension,step)
    end

    -- GS has its own actuator and no roll contribution. A request can extend
    -- GS only while a main strut is on the runway. Away from ground contact,
    -- only retraction is possible. The existing landing/RTO arming logic
    -- above supplies the automatic request; manual ground release also works.
    local groundRequested=mainContact and requested or 0
    if failed(rollSpoilerFailures[1]) then groundRequested=0 end
    groundSpoilerPosition=move(groundSpoilerPosition,groundRequested,25*dt)
    writeAll(spoilers,brakePosition)
    set(spoilerPanelsR[1],groundSpoilerPosition)
    set(spoilerPanelsL[1],groundSpoilerPosition)
    set(spoilerPanelsR[2],clamp(brakePosition+rollSpoilerPositionR,0,50))
    set(spoilerPanelsL[2],clamp(brakePosition+rollSpoilerPositionL,0,50))
    publishSpoilerFeedback()
    -- This is a symmetric SPEED BRAKE ratio. Roll spoiler deflection lives in
    -- the individual wing datarefs above; adding it here would command both
    -- sides in animations that read this shared dataref.
    set(brakeActual, clamp(brakePosition/35, 0, 1))
end

local function updateBank(dt, rollInput, bank, aoa, speed, airborne)
    local neutral = math.abs(rollInput)<=0.06
    local holdLimit,maxLimit=bankEnvelope(aoa,speed)
    local measuredRate = lastBank and clamp((bank-lastBank)/dt,-40,40) or get(p)
    if bankRateFiltered==nil then bankRateFiltered=measuredRate
    else
        bankRateFiltered=bankRateFiltered+
            (1-math.exp(-dt/BANK_RATE_FILTER_TAU))*(measuredRate-bankRateFiltered)
    end
    local bankRate=bankRateFiltered
    lastBank = bank

    if not airborne or speed<45 then
        bankTarget, wasRollNeutral = nil, false
        neutralRollTime, captureRollDirection = 0, 0
        bankIntegral, rollTrim, rollRateIntegral = 0, 0, 0
        writeAilerons(27*clamp(rollInput, -1, 1),dt)
        return
    end

    local demand
    if neutral then
        if not wasRollNeutral or bankTarget==nil then
            -- Capture the actual bank at release, then follow only the
            -- remaining forward motion while the roll comes to rest.
            bankTarget = clamp(bank, -holdLimit, holdLimit)
            bankIntegral, rollTrim, rollRateIntegral = 0, 0, 0
            neutralRollTime=0
            captureRollDirection=math.abs(bankRate)>0.7
                and math.abs(bank)<holdLimit and (bankRate>0 and 1 or -1) or 0
        end
        neutralRollTime=math.min(neutralRollTime+dt,1)
        -- Let the aircraft complete its forward roll after stick release.
        -- Follow that motion once, then hold the angle where it settles.
        if captureRollDirection~=0 then
            if captureRollDirection*bankRate>0.45
                and math.abs(bank)<holdLimit then
                bankTarget=clamp(captureRollDirection*math.max(
                    captureRollDirection*bankTarget,
                    captureRollDirection*bank),-holdLimit,holdLimit)
            else
                captureRollDirection=0
            end
        end
        bankTarget = clamp(bankTarget, -holdLimit, holdLimit)
        local error = bankTarget-bank
        local nextIntegral = clamp(bankIntegral+error*dt, -18, 18)
        -- Build up roll damping instead of applying the full counter-command
        -- in the first frame after release. The hold gain remains 1.4.
        local damping=clamp(neutralRollTime/2,0,1)
        local rateWeight=1
        if math.abs(bank)<holdLimit and aoa<alphaProt() then
            rateWeight=mix(RELEASE_RATE_WEIGHT,1,
                clamp(neutralRollTime/RELEASE_BLEND_TIME,0,1))
        end
        demand = clamp(0.9*error-(0.5+1.3*damping)*rateWeight*bankRate
            +0.6*nextIntegral, -27, 27)
        if math.abs(demand)<26.8 or demand*error<0 then
            bankIntegral=nextIntegral
        end
        -- The present .acf's aileron strips alone may not balance its dihedral.
        -- X-Plane accepts an additive roll moment; this supplies the missing
        -- authority without assigning attitude or angular rate directly.
        if speed>65 and dt<0.2 then
            local nextTrim = clamp(rollTrim+0.4*error*dt, -6, 6)
            local accelerationTarget=clamp(0.85*error-1.6*rateWeight*bankRate+nextTrim, -12, 12)
            local acceleration=damping*accelerationTarget
            if math.abs(accelerationTarget)<11.9
                or accelerationTarget*error<0 then
                rollTrim=nextTrim
            end
            local moment=clamp(acceleration*DEG*clamp(get(mass),15000,50000)*55,
                -400000, 400000)
            set(rollMoment, get(rollMoment)+moment)
        end
    else
        bankTarget=nil
        neutralRollTime, captureRollDirection = 0, 0
        bankIntegral, rollTrim=0,0
        -- An intentional held input may exceed the free-hold angle. The
        -- additional travel grows with stick deflection; only full stick
        -- reaches the scheduled maximum. A smaller held input cannot slowly
        -- drift all the way to the full-stick bank limit.
        local heldLimit = mix(holdLimit,maxLimit,math.abs(rollInput))
        local maxRate=19*clamp(rollInput,-1,1)
        if maxRate>0 then maxRate=math.min(maxRate, 2.5*(heldLimit-bank))
        else maxRate=math.max(maxRate, 2.5*(-heldLimit-bank)) end
        local rateError=maxRate-bankRate
        local nextIntegral=clamp(rollRateIntegral+rateError*dt, -5,5)
        demand=clamp(2.2*rateError+0.65*nextIntegral,-27,27)
        if math.abs(demand)<26.8 or demand*rateError<0 then
            rollRateIntegral=nextIntegral
        end
        -- With a held sidestick the rate loop can reach zero error and
        -- withdraw the ailerons long before the bank limit. Keep a modest
        -- pilot surface command while there is room to roll. Fade it out
        -- with stopping distance and if the aircraft already rolls faster
        -- than the requested rate, so the envelope protection retains
        -- authority to arrest the roll.
        local direction=rollInput>0 and 1 or -1
        local remaining=heldLimit-direction*bank
        local towardRate=direction*bankRate
        local stoppingDistance=math.max(towardRate,0)^2/(2*18)
        local room=clamp((remaining-stoppingDistance-4)/12,0,1)
        local rateRoom=clamp(direction*maxRate+1-towardRate,0,1)
        local pilotMinimum=6*math.abs(rollInput)*room*rateRoom
        if pilotMinimum>0 then
            demand=direction*math.max(direction*demand,pilotMinimum)
        end
        if rollInput>0 and bank>=heldLimit then demand=math.min(demand,0) end
        if rollInput<0 and bank<=-heldLimit then demand=math.max(demand,0) end

        -- Control-surface saturation and roll inertia can otherwise carry
        -- the aircraft through the limit while the stick stays deflected.
        -- Begin damping when the stopping distance enters the remaining bank.
        -- This adds an X-Plane roll moment, never writes phi or P directly.
        if speed>=45 and dt<0.2
            and remaining<math.max(12,stoppingDistance+3) then
            local acceleration=clamp(1.1*remaining-2.5*towardRate,-20,20)
            if remaining<=0 then acceleration=math.min(acceleration,0) end
            local moment=clamp(direction*acceleration*DEG*
                clamp(get(mass),15000,50000)*55,-800000,800000)
            set(rollMoment,get(rollMoment)+moment)
        end
    end
    wasRollNeutral=neutral
    -- No direct-stick blend in neutral: it used to wash out bank-hold below
    -- 100 kt and turn every release into wings-level flight.
    writeAilerons(demand,dt)
end

-- Transport-aircraft elevator slew limit: the surface cannot whip
-- rail-to-rail, which is what fed the pitch limit cycle.
local pitchCmdPrev = 0
local function pitchSlew(target,dt)
    local maxStep=40*dt
    pitchCmdPrev=pitchCmdPrev+clamp(target-pitchCmdPrev,-maxStep,maxStep)
    return pitchCmdPrev
end

local pitchLogTime = 0
local pitchMomentAero = ref("sim/flightmodel/forces/M_aero")
local pitchMomentTotal = ref("sim/flightmodel/forces/M_total")
local pitchMomentPlugin = ref("sim/flightmodel/forces/M_plug_acf")
local actualElevatorL = ref(wing.."elevator1_deg[8]")
local actualElevatorR = ref(wing.."elevator1_deg[9]")
local function logPitchState(dt, stick, attitude, aoa, speed, ra, airborne, rateCommand, elevator, bank)
    local apState=get(ap)
    -- rawget avoids SASL treating an absent debug global as a component name.
    local apCmd=(type(_G)=="table" and rawget(_G,"FBW_AP_STICK")) or 0
    pitchLogTime = pitchLogTime+dt
    -- Hands-off oscillation hunt: with the stick neutral, any sustained
    -- pitch rate or load-factor deviation is abnormal - log it densely at
    -- any speed. This is the case the old condition could never see.
    local handsOff = airborne and math.abs(stick)<=0.035
        and (math.abs(get(q))>0.6 or math.abs(get(loadFactor)-1)>0.12)
    local relevant = handsOff
        or (not airborne and speed>40 and math.abs(stick)>0.10)
        or (airborne and speed<220 and (math.abs(stick)>0.12 or aoa>alphaProt()-1))
    local interval = handsOff and 0.25 or 0.5
    if not relevant then
        pitchLogTime = 0
    elseif pitchLogTime>=interval and type(logInfo)=="function" then
        logInfo(string.format("[SSJ PITCH DEBUG] IAS=%.1f RA=%.1f THETA=%.2f ALPHA=%.2f Q=%.2f G=%.2f STICK=%.3f BANK=%.1f AP=%d APCMD=%.2f RATE_CMD=%.2f ELEV=%.2f EL=%.2f ER=%.2f STAB=%.2f FLAP=%.2f M_AERO=%.0f M_TOTAL=%.0f M_PLUG=%.0f",
            speed,ra,attitude,aoa,get(q),get(loadFactor),stick,bank,apState,apCmd,rateCommand,elevator,
            get(actualElevatorL),get(actualElevatorR),get(stab),36*get(flapActual),
            get(pitchMomentAero),get(pitchMomentTotal),get(pitchMomentPlugin)))
        pitchLogTime = 0
    end
end

local function updatePitch(dt, stick, attitude, aoa, bank, speed, ra, airborne, apMode)
    local neutral = math.abs(stick)<=0.035
    local aProt, aLim = alphaProt(), alphaLimit()
    local maxG, minG = maxGProt(), minGProt()
    local pitchRecovery = airborne and ra>30 and aoa>aProt
	if not airborne then
		pitchRateIntegral, pitchGIntegral = 0, 0
    end
    local rateCommand
    local rateWeight=1
    -- RLE (HSCS/FBWCS): a neutral sidestick commands 1 g (C*-type law),
    -- not attitude hold. After release the aircraft keeps its angular
    -- momentum; rotation dies out naturally as the load loop returns to 1 g
    -- while HSCS re-trims the stabilizer. The 50 ft boundary freezes trim.
    if airborne and ra>5 and neutral then
        neutralPitchTime=math.min(neutralPitchTime+dt,1)
        -- Light pitch damper only: the aircraft keeps its angular momentum
        -- and rotation decays naturally over a few seconds, not instantly.
        rateWeight=mix(0.10,1,
            clamp(neutralPitchTime/RELEASE_BLEND_TIME,0,1))
        rateCommand=0
    else
        neutralPitchTime=1
        rateWeight=1
        rateCommand=8*clamp(stick,-1,1)
    end
    wasPitchNeutral=neutral
    wasPitchRecovery=pitchRecovery

    -- Full stick can reach +28/-20. Releasing above +20/below -10
    -- automatically returns the aircraft to the applicable hold boundary.
    -- Pitch-attitude limits: gentle proportional return to the boundary,
    -- capped at 2 deg/s. The previous uncapped gain (2 deg/s per degree)
    -- demanded a full elevator reversal at the limit and limit-cycled
    -- against the stick demand in a dive (ELEV rail-to-rail, G swinging).
    if attitude>=28 then rateCommand=math.min(rateCommand,
        clamp(0.6*(28-attitude),-2,2)) end
    if attitude<=-20 then rateCommand=math.max(rateCommand,
        clamp(0.6*(-20-attitude),-2,2)) end

    -- Alpha, load factor and high pitch are independent protections.
    -- Nose-down recovery always remains available.
    if airborne and ra>30 and aoa>aProt then
        if rateCommand>0 then
            rateCommand=rateCommand*clamp((aLim-aoa)/(aLim-aProt),0,1)
        end
        if aoa>aLim then
            rateCommand=math.min(rateCommand,1.5*(aLim-aoa))
        end
    end
    local g=get(loadFactor)
    if pitchLoadFiltered==nil then pitchLoadFiltered=g end
    pitchLoadFiltered=pitchLoadFiltered+
        (1-math.exp(-dt/0.08))*(g-pitchLoadFiltered)
    -- G-limiting on the rate command, made sluggish: the soft window now
    -- opens 0.6 g before the limit (was 0.35) and the post-limit recovery
    -- slope is gentler (1.2 deg/s per g, was 2.0), so the surface eases
    -- off instead of being cut at the limit.
    if rateCommand>0 then
        rateCommand=rateCommand*clamp((maxG-g)/0.6,0,1)
    elseif rateCommand<0 then
        rateCommand=rateCommand*clamp((g-minG)/0.6,0,1)
    end
    if g>maxG then rateCommand=math.min(rateCommand,-1.2*(g-maxG)) end
    if g<minG then rateCommand=math.max(rateCommand,1.2*(minG-g)) end

    local v=math.max(get(tas),35)
    local turnComp=9.81/v*math.tan(bank*DEG)*math.sin(bank*DEG)
        *math.cos(attitude*DEG)/DEG
    local rateError=clamp(rateCommand+turnComp-rateWeight*get(q),-12,12)
    local normalWeight=airborne and clamp((speed-65)/45,0,1) or 0
    -- Close the rate/load loop at flight speeds. Near stall and during the
    -- takeoff roll, keep a direct protected-stick path for elevator authority.
    -- gCommand is relative to 1 g: -2 requests the MIN_G=-1 g limit.
    -- The old -0.8 bound stopped a full forward-stick input at +0.2 g.
    local rawGCommand=0.52*rateError+0.18*pitchRateIntegral
    local gCommand=clamp(rawGCommand,minG-1,maxG-1)
    -- Damper on UNCOMMANDED pitch rate only (C* practice): oppose the
-- difference between actual and commanded rotation, not the rotation
-- itself. Commanding q=-8 deg/s no longer fights 2.8 g of damping, so
-- full-stick authority is restored; releasing the stick (command 0)
-- damps the residual rate fully.
    -- TEST BUILD: no feedback at all. Pure stick feedforward through the
    -- rate command (incl. protections). Binary airframe-vs-FBW diagnostic:
    -- if it still oscillates hands-off now, the oscillation is in the
    -- airframe physics, not the control loop.
    local elevator=rateCommand>=0 and 27*clamp(rateCommand/8,0,1)
        or 22*clamp(rateCommand/8,-1,0)
    local gainScale=1 -- kept for the (disabled) g-limit terms below
    -- Each integrator checks its OWN error and asymmetric output limits.
    -- Do not accumulate a persistent nose-down demand during saturation.
    local protectionLimited=(g>=maxG and rateError>0)
        or (g<=minG and rateError<0)
    if not protectionLimited and
        ((rawGCommand>minG-1 and rawGCommand<maxG-1)
         or (rawGCommand>=maxG-1 and rateError<0)
         or (rawGCommand<=minG-1 and rateError>0)) then
        pitchRateIntegral=clamp(pitchRateIntegral+0*rateError*dt,-7,7) -- TEST: I disabled
    end
    -- TEST: integrator windup guards removed with the feedback path
    -- Smooth load-factor limiting. The old hard clamp (elevator<=0 the
    -- instant g crossed the limit) switched the loop structure
    -- discontinuously and limit-cycled the surface while the protection
    -- was active. A continuous proportional term keeps the same authority
    -- with no switching.
    -- TEST: g-limit smooth feedback disabled
    --elevator=elevator-25*gainScale*clamp(g-maxG,0,0.6)
    --elevator=elevator+25*gainScale*clamp(minG-g,0,0.6)
    if not airborne and speed>40 and attitude+0.5*math.max(get(q),0)>=12 then
        elevator=math.min(elevator,0) -- takeoff tailstrike anticipation
    end
    -- RLE C* law: with the stick neutral the pilot commands 1 g, the elevator
    -- eases back to neutral and HSCS re-trims the stabilizer to carry the
    -- load. Fading the command out of the load loop also removes the
    -- limit-cycle hunting that the actuator lag would otherwise excite.
    -- Protections (alpha, load factor, tailstrike) stay in force above.
    -- Not for the AP: its virtual stick hovers around neutral by design, so
    -- the fade would fight the load loop and pump the pitch axis.
    if neutral and airborne and normalWeight>=1 and not pitchRecovery
        and g>minG and g<maxG and not apMode then
        local fade=math.exp(-dt/1.5)
        elevator=elevator*fade
        pitchRateIntegral=pitchRateIntegral*fade
        pitchGIntegral=pitchGIntegral*fade
    end
    -- RLE HSCS: during alpha protection, automatic stabilizer trim unlocks
    -- only when the integral of the nose-down elevator command reaches 15
    -- deg·s while alpha stays above the alpha-limit (alphaFLOOR).
    if pitchRecovery and elevator<0 then
        trimGuard.int=trimGuard.int-elevator*dt
    elseif not pitchRecovery then
        trimGuard.int=0
    end
    trimGuard.afloor=pitchRecovery and trimGuard.int>=15
    elevator=pitchSlew(elevator,dt)
    logPitchState(dt,stick,attitude,aoa,speed,ra,airborne,rateCommand,elevator,bank)
    elevator=writeElevators(elevator,dt)
    -- HSCS checks absolute normal load (0.8..1.2 g), not excess above 1 g.
    return elevator,1+gCommand,aoa>=aProt or attitude>20 or attitude< -10
        or speed>=350 or get(mach)>=0.84
end

local function updateYaw(dt, stick, speed)
    local maxSlip=mix(20,3,clamp((speed-160)/220,0,1))
    if slipFiltered==nil then slipFiltered=get(slip) end
    slipFiltered=slipFiltered+
        (1-math.exp(-dt/SLIP_FILTER_TAU))*(get(slip)-slipFiltered)
    local error=maxSlip*clamp(stick,-1,1)-slipFiltered
    if math.abs(stick)<0.04 then
        -- A released pedal must not retain the integral built up while held.
        yawIntegral=yawIntegral*math.exp(-dt/0.35)
    else
        yawIntegral=clamp(yawIntegral+error*dt,-12,12)
    end
    local gain=clamp(0.3-0.0005*speed,0.05,0.3)
    local output=gain*(error+yawIntegral)
    writeRudder(output,dt)
end

local function updateStabilizer(dt, elevator, commandedG, protected, ra, airborne, apMode)
    if stabPosition==nil then
        -- The dataref is positive for leading-edge up, which produces a
        -- nose-down moment on an aft tail. Use the RLE +2..-12 incidence
        -- directly; Plane Maker's trim travel magnitudes do not invert it.
        stabPosition=clamp(get(stab),STAB_MIN,STAB_MAX)
        stabTarget=stabPosition
        previousTrimInput=get(pitchTrimInput)
    end
    local trimInput=get(pitchTrimInput)
    if not airborne or ra<=50 then
        -- The STAB switch is represented by the simulator's elevator trim
        -- input. Incremental changes only; no jump when this script starts.
        -- Discard automatic motion, but allow a manual STAB command to finish.
        if stabilizerAutoActive then stabTarget=stabPosition end
        stabilizerAutoActive=false
        stabTarget=clamp(stabTarget-7*clamp(trimInput-previousTrimInput,-0.2,0.2),
            STAB_MIN,STAB_MAX)
    elseif (not protected and commandedG>=0.8 and commandedG<=1.2)
        or trimGuard.afloor
        or (apMode and not protected) then
        -- RLE HSCS: automatic balancing above 50 ft holds the elevator near
        -- neutral by re-trimming the stabilizer; blocked during protections
        -- and when the normal-load command leaves 0.8..1.2 g. The 0.8..1.2
        -- window is the PILOT command test: it reads the stick-derived
        -- load signal, which decays to ~0 in steady AP flight and would
        -- freeze the trim forever. Under AP the FBWCS command signal is the
        -- autopilot's own elevator demand, so the window is replaced by
        -- the protection interlock alone - same RLE logic, AP's signal.
        -- Alpha-protection exception: re-enabled above alphaFLOOR once the
        -- nose-down elevator command integral reaches 15 deg*s (see updatePitch).
        stabilizerAutoActive=true
        stabTarget=clamp(stabTarget-0.018*elevator*dt,STAB_MIN,STAB_MAX)
    else
        stabTarget=stabPosition
        stabilizerAutoActive=false
    end
    previousTrimInput=trimInput
    local speed=stabilizerRate()
    stabPosition=move(stabPosition,stabTarget,speed*dt)
    set(stab,stabPosition)
end

-- Shared vertical-guidance state and datarefs. Keeping them in one table also
-- avoids SASL/Lua's limit of 200 local variables in the main chunk.
local apV={
    enabled=false, -- TEST 2026-12-10: virtual pitch stick off, native X-Plane servo drives the elevators
    stick=0,
    holdVs=nil,
    vsInt=0,
    altInt=0,
    gsInt=0,
    lastMode=0,
    vsi=ref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot"),
    alt=ref("sim/cockpit2/gauges/indicators/altitude_ft_pilot"),
    altDial=ref("sim/cockpit/autopilot/altitude"),
    altStatus=iref("sim/cockpit2/autopilot/altitude_hold_status"),
    vviStatus=iref("sim/cockpit2/autopilot/vvi_status"),
    gs=ref("sim/cockpit/radios/nav1_vdef_dot")
}

local function updateVerticalMode()
    -- The vertical speed/pitch law is unchanged. A/T alone owns thrust below;
    -- disengaging A/T must also release DES's automatic IDLE command.
    set(overrideThrottles,0)
    if get(ap)==2 and get(activeVertMode)>0 and get(glideslopeStatus)~=2 then
        local target=get(speedTarget)
        local speedError=0
        if target>=10 then speedError=get(ias)-target
        elseif target>0.05 then
            speedError=(get(mach)-target)*get(ias)/math.max(get(mach),0.05)
        end
        speedError=clamp(speedError,-40,40)
        local remaining=get(apV.altDial)-get(apV.alt)
        local vvi
        if get(activeVertMode)==2 then
            local base=clamp(-2500+80*speedError,-4000,-300)
            -- Reduce DES before the selected altitude instead of holding full
            -- descent until the last 50 ft. At 100 ft remaining: -800 fpm.
            vvi=math.max(base,math.min(0,8*remaining))
        else
            local base=clamp(2500+80*speedError,500,4000)
            -- The normal 500 fpm CLB floor applies away from the target. Near
            -- it, command a smooth flare: 800 fpm at 100 ft, zero on capture.
            vvi=math.min(base,math.max(0,8*remaining))
        end
        set(vviCommand,math.floor(vvi/100+0.5)*100)
        set(vviAuto,get(vviCommand))
    end
end

-- Virtual sidestick for the AP pitch channel. Instead of X-Plane's generic
-- servo driving the surfaces directly, the autopilot commands a pitch stick
-- position and flies the same C* law as the pilot (Airbus/SSJ practice).
-- Set apV.enabled=false to fall back to the native servo passthrough in
-- updateApSurfaces. Vertical channel only; roll stays on the native servo.

local function updateApVertical(dt)
    -- Cascaded AFCS structure, like the real SSJ AP: the outer loop computes
    -- a TARGET PITCH ATTITUDE for the active mode; the inner loop flies the
    -- C* law to that attitude. Attitude feedback makes the loop a damped
    -- second-order system by construction, instead of the ringing P-on-V/S
    -- loop a direct stick command produces over a double integrator.
    -- Each mode carries a SLOW integrator: without it a pure P loop settles
    -- short of the target (climbs slower than the selected V/S, holds a
    -- residual altitude error). Integrators reset on every mode change so
    -- no stale trim crosses a capture.
    local vvi=get(apV.vsi)
    local theta=get(theta)
    local thetaCmd
    local mode
    if get(glideslopeStatus)==2 then
        mode=3
        -- G/S capture: beam error in dots -> pitch correction, absolute
        -- attitude target (vdef > 0 = beam above the aircraft -> pitch up).
        apV.gsInt=clamp(apV.gsInt-get(apV.gs)*dt*2,-3,3)
        thetaCmd=clamp(-get(apV.gs)*2.5+apV.gsInt*0.6,-5,5)
    elseif get(apV.altStatus)==2 then
        mode=2
        -- ALT capture/hold: proportional on altitude error, with V/S
        -- anticipation so the stored climb/descent rate does not balloon
        -- through the target (the -vvi term starts easing off early).
        local altErr=get(apV.altDial)-get(apV.alt)
        apV.altInt=clamp(apV.altInt+altErr*dt*0.5,-1500,1500)
        thetaCmd=clamp(altErr*0.006-vvi*0.0012+apV.altInt*0.002,-8,8)
    else
        mode=1
        local desired
        if get(apV.vviStatus)==2 or get(activeVertMode)>0 then
            -- Selected V/S, or CLB/DES managed by updateVerticalMode.
            desired=get(vviCommand)
            apV.holdVs=desired
        else
            -- No vertical mode: hold the V/S current when the mode dropped out.
            if apV.holdVs==nil then apV.holdVs=vvi end
            desired=apV.holdVs
        end
        -- VS mode: attitude target proportional to the V/S error plus the
        -- slow integrator that removes the steady shortfall.
        local err=desired-vvi
        apV.vsInt=clamp(apV.vsInt+err*dt*0.5,-6000,6000)
        thetaCmd=clamp(err*0.004+apV.vsInt*0.0012,-6,6)
    end
    if mode~=apV.lastMode then
        apV.vsInt, apV.altInt, apV.gsInt = 0, 0, 0
        apV.lastMode=mode
    end
    -- The attitude TARGET itself slews at 2 deg/s: a step change of the
    -- selected vertical speed or a mode switch no longer jerks the nose;
    -- the aircraft eases onto the new profile like the real AFCS.
    if apV.thetaCmdSm==nil then apV.thetaCmdSm=thetaCmd end
    apV.thetaCmdSm=move(apV.thetaCmdSm,thetaCmd,2*dt)
    local thetaErr=clamp(apV.thetaCmdSm-theta,-10,10)
    local target=clamp(thetaErr/6-0.06*get(q),-1,1)
    apV.stick=move(apV.stick,target,0.8*dt)
    _G.FBW_AP_STICK=apV.stick -- debug value, without SASL component lookup
    return apV.stick
end

function update()
    local dt=get(dtRef)
    if dt<=0 then return end
    if not (type(_G)=="table" and rawget(_G,"FBW_STAMP_SHOWN")) then
        _G.FBW_STAMP_SHOWN=true
        if type(logInfo)=="function" then
            logInfo("[SSJ FBW] build 2026-11-18: HSCS autotrim under AP follows the AP elevator signal "..
                "(RLE: balancing by FBWCS signals, 0.8-1.2g window is the pilot-command test)")
        end
    end
    local protectionDt=dt -- elapsed time, before the control-loop timestep cap
    dt=math.min(dt,0.1) -- prevent time jumps from winding up controllers

    if get(battery)==1 then
        set(galley,0)
        if lastMode then stopSample(modeSound) stopSample(bellSound) end
    end
    local direct=get(galley)==1 or manualFbwOff
    if direct and not lastMode then playSample(modeSound) playSample(bellSound) end
    lastMode=direct
    if get(hyd)<=0 then hydraulicLoss=hydraulicLoss+dt
    else hydraulicLoss=0 end
    if hydraulicLoss>1 then
        set(galley,1) set(galleyButton,0)
        direct=true
    end
    set(fbw,direct and 0 or 1)

    updateAlphaProtDisconnect(protectionDt,direct)
    local apState=get(ap)
    if direct and apState==0 then set(ap,1) apState=1 end
    local active=get(replay)==0 and not direct
    updateApAtState(apState)
    local controlling=active and apState~=2
    local apVirtualPitch=active and apState==2 and apV.enabled
        and get(onGround)==0
    if not apVirtualPitch then
        -- Re-arm the vertical law: next engagement latches the current V/S
        -- and the virtual stick starts from neutral.
        apV.stick, apV.holdVs, apV.thetaCmdSm = 0, nil, nil
        apV.vsInt, apV.altInt, apV.gsInt, apV.lastMode = 0, 0, 0, 0
    end
    -- FBW owns the actuators in NORMAL, including AP-driven MFS. Native AP
    -- commands are passed through below; DIRECT/replay releases the override.
    set(overrideSurfaces,active and 1 or 0)
    if active then
        updateFlaps(dt)
    else
        -- Direct mode or replay: use simulator-owned actual surfaces.
        publishSpoilerFeedback()
    end
    updateRudderTravel(direct)
    updateNativeStabilizerRate()
    if controlling then
        local bank=get(phi)
        local pitch=get(theta)
        local speed=get(ias)
        local ra=get(radioAlt)
        local airborne=get(onGround)==0
        updateBank(dt,clamp(get(joystickRoll),-1,1),bank,get(alpha),speed,airborne)
        local elevator,gCommand,protection=updatePitch(dt,get(joystickPitch),
            pitch,get(alpha),bank,speed,ra,airborne)
        updateYaw(dt,get(joystickYaw),speed)
        updateStabilizer(dt,elevator,gCommand,protection,ra,airborne,false)
    elseif apVirtualPitch then
        -- AP vertical channel flies the C* law through a virtual sidestick;
        -- elevators and stabilizer are driven exactly like manual flight.
        local bank=get(phi)
        local pitch=get(theta)
        local speed=get(ias)
        local ra=get(radioAlt)
        local airborne=get(onGround)==0
        local stick=updateApVertical(dt)
        local elevator,gCommand,protection=updatePitch(dt,stick,
            pitch,get(alpha),bank,speed,ra,airborne,true)
        updateStabilizer(dt,elevator,gCommand,protection,ra,airborne,true)
    elseif lastControl then
        -- Discard manual-law memory when handing control to AP or DIRECT.
        resetControl()
    end
    lastControl=controlling or apVirtualPitch
    local apRoll=updateApSurfaces(active and apState==2,dt,
        STAB_MIN,STAB_MAX,stabilizerRate(),apVirtualPitch)
    if active then
        local rollInput=apState==2 and apRoll or clamp(get(joystickRoll),-1,1)
        updateSpeedbrakes(dt,rollInput,get(onGround)==0,apState==2)
    end

    if controlling then set(annotation1,"FBW")
    else set(annotation1,"") end
    if apState==2 then set(annotation2,"AP")
    elseif apState==1 then set(annotation2,"FD")
    else set(annotation2,"") end
    if hydraulicLoss>1 then set(annotation1,"HYD FAIL") end

    local atDisconnected=get(autoThrottle)==0
    if atDisconnected and not lastBell then playSample(bellSound) end
    lastBell=atDisconnected
    local ptuActive=get(engineButton)==1
    if ptuActive and not lastPtu then playSample(ptuSound) end
    lastPtu=ptuActive
    local upstreamThrottleOverride=get(overrideThrottles)
    updateVerticalMode()
    updateAtThrust(dt,upstreamThrottleOverride)
    -- Axis availability is not a pilot A/T disconnect request.
    finishApAtFrame()
end

local fbwCommand=findCommand("shortcuts/FBW")
function fbw_handler(phase)
    if phase==0 then manualFbwOff=not manualFbwOff end
    return 0
end
registerCommandHandler(fbwCommand,0,fbw_handler)

-- Release the temporary Plane Maker travel changes on SASL unload/reload.
function onAvionicsDone()
    set(overrideSurfaces,0)
    releaseAtThrust()
    restoreNativeRudderTravel()
    restoreNativeStabilizerRate()
end
function onModuleDone()
    set(overrideSurfaces,0)
    releaseAtThrust()
    restoreNativeRudderTravel()
    restoreNativeStabilizerRate()
end

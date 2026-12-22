-- SSJ-100 FBWCS component include: AP DISC / A/T keep-alive guard.
-- An AP disconnect must not silently drop the independently armed A/T.
-- Snapshot BEFORE the simulator handles AP DISC, repair AFTER every phase.

local function ref(name) return globalPropertyf(name) end
local function iref(name) return globalPropertyi(name) end

local replayRef = ref("sim/operation/prefs/replay_mode")
local apRef = ref("sim/cockpit/autopilot/autopilot_mode")
local autoThrottleRef = ref("sim/cockpit2/autopilot/autothrottle_enabled")
local onGroundRef = iref("sim/flightmodel/failures/onground_any")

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
        if mode==nil or mode<=0 or atExplicitDisconnect or atLandingInhibit or get(replayRef)~=0
            or (power>0 and get(avionicsPower)<=0) then return false end
        local actual=get(autoThrottleRef)
        if actual>0 or (actual<0 and not allowDisarmed) then return false end
        -- A native AP disconnect can disarm A/T (-1), not just disengage it (0).
        -- Re-arm first; restore only the previously engaged A/T mode. Never write
        -- the AP state bitfield, trim, yaw damper, speed target or throttle levers.
        if get(autoThrottleArm)==0 then set(autoThrottleArm,1) end
        set(autoThrottleRef,mode)
        apAtLog(string.format("RESTORE=%s AT=%g->%g WANT=%g ARM=%g",
            source,actual,get(autoThrottleRef),mode,get(autoThrottleArm)))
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
                record.ap,record.at,record.arm=get(apRef),get(autoThrottleRef),get(autoThrottleArm)
                if phase==0 then
                    record.mode=nil
                    record.power=get(avionicsPower)
                    if record.ap==2 and record.at>0 and not atExplicitDisconnect
                        and get(replayRef)==0 then record.mode=record.at end
                end
                return 1
            end)
            registerCommandHandler(command,0,function(phase)
                local restored=false
                if get(apRef)<2 then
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
                        commandName,phase,record.ap or -1,get(apRef),record.at or -1,
                        get(autoThrottleRef),record.arm or -1,get(autoThrottleArm),tostring(record.mode)))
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
                set(autoThrottleRef,1) -- SPEED/MACH
                apAtLog("AT_ON_ENGAGED")
            end
            return 0
        end)
    end
    apAtLog("LOADED; command-phase AP DISC guard active")
    updateApAtState=function(apState)
        if get(replayRef)==0 then
            if get(onGroundRef)==0 then
                atWasAirborne=true
                atLandingInhibit=false
            elseif atWasAirborne then
                -- First touchdown after an airborne segment: cancel any pending
                -- AP-disconnect restoration before it can resurrect A/T on rollout.
                cancelAtKeep()
                set(autoThrottleRef,0)
                set(autoThrottleArm,0)
                atWasAirborne=false
                atLandingInhibit=true
                apAtLog("LANDING_AT_OFF")
            end
        end
        -- Also cover cockpit controls that write the AP-mode dataref directly.
        -- An actual power loss invalidates the snapshot; a custom aircraft with
        -- avionics_on already zero does not veto an explicit AP-only disconnect.
        if get(replayRef)==0 and not atExplicitDisconnect and apState<2 then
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
        if get(replayRef)==0 then
            atPreviousAP,atPreviousMode,atPreviousPower=get(apRef),get(autoThrottleRef),get(avionicsPower)
        else
            atPreviousAP,atPreviousMode,atPreviousPower=nil,nil,nil
        end
        atExplicitDisconnect=false
    end
end

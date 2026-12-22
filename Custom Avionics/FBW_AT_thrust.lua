-- SSJ-100 FBWCS component include: A/T thrust control.
-- Owns the autothrottle modes and the override_throttles actuator while A/T
-- drives it. Modes (ssj100/at/thrust_mode feedback):
--   0 off, 1 SPEED/MACH (own PI speed servo), 2 CLB THRUST (N1 -> MCL/MCT),
--   3 DES IDLE, 4 GA (TOGA 100%), 5 RETARD (idle), 6 A.FLOOR (100%).
-- The RLE range for the SPEED mode on the thrust levers is IDLE..MCL: the
-- native n1Command ceiling enforces it. A/T thrust limits are local to this
-- component; no Plane Maker engine parameters are changed.

local function ref(name) return globalPropertyf(name) end
local function iref(name) return globalPropertyi(name) end
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end

local ap = ref("sim/cockpit/autopilot/autopilot_mode")
local activeVertMode = ref("AP/active_vert_mode")
local speedTargetRef = ref("sim/cockpit/autopilot/airspeed")
local autoThrottle = ref("sim/cockpit2/autopilot/autothrottle_enabled")
local overrideThrottles = iref("sim/operation/override/override_throttles")
local onGround = iref("sim/flightmodel/failures/onground_any")
local radioAlt = ref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
local replayRef = ref("sim/operation/prefs/replay_mode")
local throttle0 = ref("sim/cockpit2/engine/actuators/throttle_ratio[0]")
local throttle1 = ref("sim/cockpit2/engine/actuators/throttle_ratio[1]")
local throttleUse0 = ref("sim/flightmodel/engine/ENGN_thro_use[0]")
local throttleUse1 = ref("sim/flightmodel/engine/ENGN_thro_use[1]")
local reverseMode0 = iref("sim/cockpit2/engine/actuators/prop_mode[0]")
local reverseMode1 = iref("sim/cockpit2/engine/actuators/prop_mode[1]")
local afloorRef = ref("AP/afloors")
local retardsRef = ref("AP/retards")
local gaRef = ref("AP/gatrk")
local iasRef = ref("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
local machRef = ref("sim/flightmodel/misc/machno")
local iasMachSel = iref("sim/cockpit2/autopilot/airspeed_is_mach")
local flapsRef = ref("sim/cockpit2/controls/flap_ratio")

local updateAtThrust, releaseAtThrust
do
    local MCL_N1, MCT_N1 = 91.4, 94
    local KP, KI, KD = 0.020, 0.008, 0.020
    local KI_CLB = 0.025 -- faster removal of the steady CLB N1 shortfall
    local SP_KP, SP_KI, SP_KD = 0.004, 0.0015, 0.008
    local SP_SLEW = 0.35 -- lever per second, like the real A/T servo
    local paused = iref("sim/time/paused")
    local ownedOverride = false
    local previousMode, logTimer = 0, 0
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
        s.spInt, s.spCmd, s.spErrLast = 0, nil, nil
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
    local function targetSpeed()
        local t=get(speedTargetRef)
        if get(iasMachSel)==1 then return t>0.05 and t or 0.25 end
        return t
    end
    -- Own SPEED/MACH servo: position PI on the speed error with derivative
    -- on the error rate and a slew limit on the lever command.
    local function speedCommand(s, dt)
        local target=targetSpeed()
        local err
        if get(iasMachSel)==1 then
            err=clamp((get(machRef)-target)*400,-60,60)
        else
            err=clamp(get(iasRef)-target,-60,60)
        end
        local dErr=0
        if s.spErrLast~=nil and dt>0 then
            dErr=clamp((err-s.spErrLast)/dt,-50,50)
        end
        s.spErrLast=err
        local cmd=(SP_KP*err)+(SP_KI*(s.spInt or 0))+(SP_KD*dErr)
        if s.spCmd==nil then
            local actual=get(s.lever)
            s.spCmd=finite(actual) and clamp(actual,0,1) or 0
        end
        local step=clamp(cmd-s.spCmd,-SP_SLEW*dt,SP_SLEW*dt)
        local nextCmd=s.spCmd+step
        -- Anti-windup: integrate only while the lever is not saturated in the
        -- direction of the error, and bleed the integral on a sign change.
        if err*s.spInt<0 then s.spInt=0 end
        if (nextCmd>0 and nextCmd<1) or (nextCmd<=0 and err>0) or (nextCmd>=1 and err<0) then
            s.spInt=clamp((s.spInt or 0)+err*dt,-4000,4000)
        end
        s.spCmd=clamp(nextCmd,0,1)
        return s.spCmd
    end
    local function n1Command(s,dt,limit,request,climb)
        local fan=get(s.fan)
        local prior=s.filtered or fan
        s.filtered=prior+(fan-prior)*(1-math.exp(-dt/0.25))
        local rate=clamp((s.filtered-prior)/dt,-20,20)
        local measuredError=limit-s.filtered
        local error=measuredError-clamp(3*rate,-15,25)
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
        -- Anti-windup covers both physical stops and a lower speed request.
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
        local at=get(autoThrottle)
        local limit = count==1 and MCT_N1 or MCL_N1
        local eligible=get(replayRef)==0 and get(onGround)==0 and count>0
            and not reverse
        local mode=0
        if eligible and at>0 then
            if get(afloorRef)==1 then mode=6
            elseif get(gaRef)==1 then mode=4
            elseif get(retardsRef)==1
                or (get(radioAlt)<50 and get(flapsRef)>0.15) then mode=5
            elseif vertical==2 then mode=3
            elseif vertical==1 then mode=2
            else mode=1 end
        end
        set(modeFeedback,mode) set(limitFeedback,mode>0 and limit or 0)
        if mode~=previousMode then
            for _,s in ipairs(channels) do clearChannel(s) end
        end
        if mode==0 then
            ownedOverride=false
            previousMode=0
            return
        end
        local outputs, anyOverride = {}, mode~=1
        for i,s in ipairs(channels) do
            if running[i] then
                local request=get(s.lever)
                if finite(request) then
                    request=clamp(request,0,1)
                    local output
                    if mode==6 or mode==4 then
                        -- A.FLOOR / GA: full TOGA thrust.
                        s.filtered,s.integral,s.spInt=nil,nil,0
                        s.command=1
                        output=1
                    elseif mode==5 then
                        -- RETARD: both levers smoothly to the IDLE stop.
                        s.filtered,s.integral=nil,nil
                        if not finite(s.command) then
                            local actual=get(s.applied)
                            s.command=finite(actual) and clamp(actual,0,1) or request
                        end
                        s.command=math.max(0,s.command-0.15*dt)
                        output=s.command
                    elseif mode==3 then
                        -- DES IDLE: start from the actual command and retard
                        -- smoothly instead of stepping directly to IDLE.
                        s.filtered,s.integral=nil,nil
                        if not finite(s.command) then
                            local actual=get(s.applied)
                            s.command=finite(actual) and clamp(actual,0,1) or request
                        end
                        s.command=math.max(0,s.command-0.08*dt)
                        output=s.command
                    elseif mode==2 then
                        output=n1Command(s,dt,limit,request,true)
                    else
                        -- SPEED/MACH: own speed servo under the MCL N1 ceiling.
                        output=n1Command(s,dt,limit,speedCommand(s,dt),false)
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
            (previousMode~=mode or logTimer>=5) then
            local names={"OFF","SPEED/MACH","CLB THRUST","DES IDLE","GA","RETARD","A.FLOOR"}
            logInfo(string.format("[SSJ AT v2] %s AGL=%.0f RUN=%d LIMIT_N1=%.1f N1=%.2f/%.2f CMD=%.4f/%.4f",
                names[mode+1],get(radioAlt),count,limit,get(channels[1].fan),get(channels[2].fan),
                outputs[1] or -1,outputs[2] or -1))
            logTimer=0
        end
        previousMode=mode
    end
    releaseAtThrust=function()
        if ownedOverride then set(overrideThrottles,0) end
        ownedOverride=false
    end
end

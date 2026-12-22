-- SSJ-100 FBWCS component include: AP surface path (FBW.lua include).
-- Passes the native AP servo demand through to the physical surface geometry
-- while FBW owns the actuators, and mirrors the native THS trim command.
-- Runs inside the FBW component env; shared state lives in the component
-- table (apRollFeedback, updateApSurfaces).

local function ref(name) return globalPropertyf(name) end
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function move(x, target, step) return x+clamp(target-x, -step, step) end

local wing = "sim/flightmodel2/wing/"
local aileronL = {
    ref(wing.."aileron1_deg[0]"), ref(wing.."aileron1_deg[8]"),
    ref(wing.."aileron1_deg[22]"), ref(wing.."aileron1_deg[23]"),
    ref(wing.."aileron1_deg[24]"), ref(wing.."aileron1_deg[25]"),
    ref(wing.."aileron1_deg[29]"), ref(wing.."aileron1_deg[30]"),
    ref(wing.."aileron1_deg[31]")
}
local aileronR = {
    ref(wing.."aileron1_deg[1]"), ref(wing.."aileron1_deg[9]"),
    ref(wing.."aileron1_deg[10]"), ref(wing.."aileron1_deg[11]"),
    ref(wing.."aileron1_deg[12]"), ref(wing.."aileron1_deg[13]"),
    ref(wing.."aileron1_deg[14]"), ref(wing.."aileron1_deg[15]"),
    ref(wing.."aileron1_deg[19]"), ref(wing.."aileron1_deg[21]")
}
local elevatorL = {ref(wing.."elevator1_deg[8]")}
local elevatorR = {ref(wing.."elevator1_deg[9]")}
local rudderL = {
    ref(wing.."rudder1_deg[0]"), ref(wing.."rudder1_deg[8]"),
    ref(wing.."rudder1_deg[12]"), ref(wing.."rudder1_deg[13]"),
    ref(wing.."rudder1_deg[24]"), ref(wing.."rudder1_deg[25]"),
    ref(wing.."rudder1_deg[29]"), ref(wing.."rudder1_deg[30]"),
    ref(wing.."rudder1_deg[31]")
}
local rudderR = {
    ref(wing.."rudder1_deg[1]"), ref(wing.."rudder1_deg[9]"),
    ref(wing.."rudder1_deg[10]"), ref(wing.."rudder1_deg[11]"),
    ref(wing.."rudder1_deg[14]"), ref(wing.."rudder1_deg[15]"),
    ref(wing.."rudder1_deg[19]"), ref(wing.."rudder1_deg[21]"),
    ref(wing.."rudder1_deg[22]"), ref(wing.."rudder1_deg[23]")
}
local function writeAll(refs, value)
    for _, dataref in ipairs(refs) do set(dataref, value) end
end

local stab = ref("sim/flightmodel2/controls/stabilizer_deflection_degrees")
local pitchTrimInput = ref("sim/cockpit2/controls/elevator_trim")
local nativeRudderLeft = ref("sim/aircraft/controls/acf_rudd_lr")
local nativeRudderRight = ref("sim/aircraft/controls/acf_rudd_rr")

-- DRT feedback for AP's roll channel; no per-frame log output.
apRollFeedback={
    input=createGlobalPropertyf("ssj100/fctl/ap_roll_input",0),
    target=createGlobalPropertyf("ssj100/fctl/ap_roll_spoiler_target_deg",0)
}
if type(logInfo)=="function" then
    logInfo("[SSJ MFS AP v2] servo roll input; AP deadband=0.01, manual=1/3, max=15deg")
end

do
    local input={
        servoRoll=ref("sim/joystick/servo_roll_ratio"),
        rollL=ref("sim/cockpit2/controls/total_roll_ratio"),
        rollR=ref("sim/cockpit2/controls/total_roll_ratio_copilot"),
        pitchL=ref("sim/cockpit2/controls/total_pitch_ratio"),
        pitchR=ref("sim/cockpit2/controls/total_pitch_ratio_copilot"),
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
    updateApSurfaces=function(enabled,dt,trimMin,trimMax,trimRate,ownPitch,ownRoll)
        if not enabled then
            lastTrim,trimPosition,trimTarget=nil,nil,nil
            set(apRollFeedback.input,0)
            set(apRollFeedback.target,0)
            return 0
        end
        if not ownRoll then
        local rollL=clamp(get(input.rollL),-1,1)
        local rollR=clamp(get(input.rollR),-1,1)
        writeAll(aileronL,degrees(rollL,get(input.aileronUp),get(input.aileronDown)))
        writeAll(aileronR,degrees(-rollR,get(input.aileronUp),get(input.aileronDown)))
        end
        if ownPitch then
            -- The virtual sidestick law owns the elevators and the
            -- stabilizer (HSCS autotrim); skip the native servo path.
            lastTrim,trimPosition,trimTarget=nil,nil,nil
        else
        local pitchL=degrees(-get(input.pitchL),get(input.elevatorUp),get(input.elevatorDown))
        local pitchR=degrees(-get(input.pitchR),get(input.elevatorUp),get(input.elevatorDown))
        -- Wing 9 is a mirrored (positive-area) copy of wing 8 since the tail
        -- patch: like ailerons and rudders, the right elevator takes the
        -- opposite sign. Equal signs made the halves fight each other and
        -- cancelled pitch authority with flaps out.
        set(elevatorL[1],pitchL)
        set(elevatorR[1],-pitchR)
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
        if lastTrim==nil then
            trimPosition=clamp(get(stab),trimMin,trimMax)
            trimTarget=trimPosition
        else
            trimTarget=clamp(trimTarget-(trimMax-trimMin)/2*(trim-lastTrim),trimMin,trimMax)
        end
        lastTrim=trim
        trimPosition=move(trimPosition,trimTarget,trimRate*dt)
        set(stab,trimPosition)
        end
        -- Read AP's own actuator demand. Averaging pilot/copilot TOTAL
        -- inputs can dilute it and includes manual trim/CWS contributions.
        local apRoll=clamp(get(input.servoRoll),-1,1)
        set(apRollFeedback.input,apRoll)
        return apRoll
    end
end

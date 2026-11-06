--Editing Author Name: Nikita K.
--v1
local leftMain = globalPropertyi("sim/flightmodel2/gear/on_ground[2]")
local rightMain = globalPropertyi("sim/flightmodel2/gear/on_ground[6]")
local request = globalPropertyf("sim/cockpit2/controls/speedbrake_ratio")
local speed = globalPropertyf("sim/flightmodel/position/groundspeed")
local clock = globalPropertyf("sim/time/total_flight_time_sec")
local radioAlt = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
local throttleL = globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[0]")
local throttleR = globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio[1]")
local reverseModeL = globalPropertyi("sim/cockpit2/engine/actuators/prop_mode[0]")
local reverseModeR = globalPropertyi("sim/cockpit2/engine/actuators/prop_mode[1]")
local reverseL = globalPropertyf("sim/flightmodel2/engines/thrust_reverser_deploy_ratio[0]")
local reverseR = globalPropertyf("sim/flightmodel2/engines/thrust_reverser_deploy_ratio[1]")


local AIRBORNE_CONFIRM_SECONDS = 0.5
local RTO_MIN_SPEED_KTS = 40
local KTS_TO_MPS = 0.514444444
local RTO_MAX_RADIO_ALT_FT = 5
local IDLE_MAX_THROTTLE_RATIO = 0.03
local MIN_REVERSE_DEPLOY = 0.05

local previousTime = nil
local airTime = 0
local landingPending = false

function update()
    local now = get(clock)
    local left, right = get(leftMain) == 1, get(rightMain) == 1
    local both = left and right
    local armed = get(request) < 0
    local dt = previousTime and now - previousTime or 0
    previousTime = now

    -- Pauses cannot confirm flight. Reset tracking after a time discontinuity.
    if dt < 0 or dt > 1 then
        airTime, landingPending = 0, false
        return
    end
    if dt <= 0 then return end

    if not left and not right then
        airTime = airTime + dt
        if airTime >= AIRBORNE_CONFIRM_SECONDS then landingPending = true end
    else
        airTime = 0
    end

    if both and landingPending then
        -- Consume touchdown even if not armed: arming later on the ground is
        -- not a new touchdown. One-main contact does not consume the event.
        landingPending = false
        if armed then set(request, 1) end
        return
    end

    -- Rejected takeoff: both mains grounded, indicated radio height below 5
    -- feet, groundspeed above 40 knots and either both levers at IDLE or a
    -- working reverser. No deceleration requirement: pilot may select idle or
    -- reverse before the groundspeed begins dropping. The pilot's amended
    -- requirements list these inputs as the complete ground trigger.
    local reversing = (get(reverseModeL) == 3 and get(reverseL) > MIN_REVERSE_DEPLOY)
        or (get(reverseModeR) == 3 and get(reverseR) > MIN_REVERSE_DEPLOY)
    local idle = get(throttleL) <= IDLE_MAX_THROTTLE_RATIO
        and get(throttleR) <= IDLE_MAX_THROTTLE_RATIO
    if armed and both and get(speed) > RTO_MIN_SPEED_KTS * KTS_TO_MPS
        and get(radioAlt) < RTO_MAX_RADIO_ALT_FT
        and (idle or reversing) then
        set(request, 1)
    end
    -- No repeated deployment writes, no automatic retraction, no commands.
    -- Manual lever operation and existing FBW surface rates remain in charge.
end

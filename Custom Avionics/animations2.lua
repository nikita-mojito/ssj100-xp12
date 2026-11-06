defineProperty("veh0", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh[0]"))
defineProperty("veh1", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh[2]"))
defineProperty("veh2", globalPropertyf("sim/flightmodel/parts/tire_vrt_def_veh[6]"))
defineProperty("DoorAng0", globalPropertyf("sim/flightmodel2/misc/door_open_ratio[0]"))
defineProperty("DoorAng5", globalPropertyf("sim/flightmodel2/misc/door_open_ratio[5]"))
defineProperty("g", globalPropertyf("sim/flightmodel/forces/g_nrml")) -- g force
defineProperty("TotalWeight", globalPropertyf("sim/flightmodel/weight/m_total")) -- total weight
defineProperty("deployN", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[0]"))
defineProperty("deployR", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[2]")) 
defineProperty("deployL", globalPropertyf("sim/aircraft/parts/acf_gear_deploy[6]")) 
defineProperty("noseGearHandle", globalPropertyi("sim/cockpit2/controls/gear_handle_down"))
defineProperty("gearOverride", globalPropertyi("sim/operation/override/override_gearbrake"))
defineProperty("gearOnGround", globalPropertyi("sim/flightmodel/failures/onground_any"))
defineProperty("groundspeed", globalPropertyf("sim/flightmodel/position/groundspeed"))
defineProperty("frame_time", globalPropertyf("frame_time")) -- frame time
defineProperty("precip", globalPropertyf("sim/weather/aircraft/precipitation_on_aircraft_ratio")) 
defineProperty("replay", globalPropertyf("sim/operation/prefs/replay_mode")) 

defineProperty("def0", globalPropertyf("anim/deflection0"))
defineProperty("def1", globalPropertyf("anim/deflection1"))
defineProperty("def2", globalPropertyf("anim/deflection2"))
defineProperty("doorF", globalPropertyf("anim/doorF"))
defineProperty("doorBR", globalPropertyf("anim/doorBR"))
noseDoorSeq = createGlobalPropertyf("anim/noseDoorSeq", 0.0)
noseSideDoorSeq = createGlobalPropertyf("anim/noseSideDoorSeq", 0.0)
noseGearSeq = createGlobalPropertyf("anim/noseGearSeq", 0.0)
rearGearSeq = createGlobalPropertyf("anim/rearGearSeq", 0.0)
rearDoorSeq = createGlobalPropertyf("anim/rearDoorSeq", 0.0)

-- Cockpit gear indication. These refs are updated from the FINAL physical
-- X-Plane gear positions after our synchronization write each frame.
-- This prevents the panel from seeing X-Plane's tiny one-leg permission
-- probe before the custom retraction sequence takes control.
gearLampN = createGlobalPropertyf("anim/gearLampN", 1.0)
gearLampL = createGlobalPropertyf("anim/gearLampL", 1.0)
gearLampR = createGlobalPropertyf("anim/gearLampR", 1.0)
defineProperty("Rflag", globalPropertyf("anim/gearRflag"))
defineProperty("Lflag", globalPropertyf("anim/gearLflag"))

defineProperty("WP1R", globalPropertyf("anim/WingPress1R"))
defineProperty("WP2R", globalPropertyf("anim/WingPress2R"))
defineProperty("WP3R", globalPropertyf("anim/WingPress3R"))
defineProperty("WP1L", globalPropertyf("anim/WingPress1L"))
defineProperty("WP2L", globalPropertyf("anim/WingPress2L"))
defineProperty("WP3L", globalPropertyf("anim/WingPress3L"))
defineProperty("ER", globalPropertyf("anim/EngRPress"))

defineProperty("tireF", globalPropertyf("sim/flightmodel2/gear/tire_rotation_angle_deg[0]")) 
defineProperty("tireR", globalPropertyf("sim/flightmodel2/gear/tire_rotation_angle_deg[2]")) 
defineProperty("tireL", globalPropertyf("sim/flightmodel2/gear/tire_rotation_angle_deg[6]")) 

defineProperty("TR", globalPropertyf("anim/tireR")) 
defineProperty("TL", globalPropertyf("anim/tireL")) 
defineProperty("TF", globalPropertyf("anim/tireF")) 
defineProperty("pushing", globalPropertyf("prep/pushing"))


--defineProperty("smudge1", globalPropertyf("rain/smudge1"))
--defineProperty("smudge2", globalPropertyf("rain/smudge2"))
--defineProperty("smudge3", globalPropertyf("rain/smudge3"))
--defineProperty("smudge4", globalPropertyf("rain/smudge4"))
--defineProperty("smudge5", globalPropertyf("rain/smudge5"))
--defineProperty("smudge6", globalPropertyf("rain/smudge6"))
--defineProperty("smudge7", globalPropertyf("rain/smudge7"))
--defineProperty("smudge8", globalPropertyf("rain/smudge8"))

--local smudge={smudge1, smudge2, smudge3, smudge4, smudge5, smudge6, smudge7, smudge8}

Jroll=globalPropertyf("1-sim/joy_roll")
Jpitch=globalPropertyf("1-sim/joy_pitch")

JpitchXP=globalPropertyf("sim/joystick/yoke_pitch_ratio")
JrollXP=globalPropertyf("sim/joystick/yoke_roll_ratio")



defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))



local rain_speed1=0.2

local drop1_time={0, 0, 0, 0, 0, 0, 0, 0, 0}
local drop1_timer={0, 0, 0, 0, 0, 0, 0, 0, 0}
local dr1={0, 0, 0, 0, 0, 0, 0, 0, 0}

local TW=get(TotalWeight)/1000
local MaxPres=1
local DF1old=get(veh1)
local DF2old=get(veh2)

-- =====================================================================
-- Gear animation + physical synchronization WITH X-PLANE GROUND LOCK
--
-- IMPORTANT:
--   * X-Plane decides whether retraction is allowed.
--   * When GEAR UP is selected, this script does NOT retract anything yet.
--   * It waits until X-Plane's real acf_gear_deploy[] actually starts moving.
--     On the ground the squat/ground logic keeps the real gear at 1.0, so
--     the custom animation also stays fully DOWN.
--   * As soon as X-Plane starts real retraction in flight, the script takes
--     over the gear position and runs the timed visual/physical sequence.
--
-- Therefore the OBJ animation, the original cockpit LDG GEAR indications
-- (which already read acf_gear_deploy[]), and the physical gear all match.
-- =====================================================================

local gearHandlePrev = get(noseGearHandle)
local noseRealPrev = get(deployN)
local rearRealPrev = math.min(get(deployR), get(deployL))

local noseSeqActive = false
local noseSeqDirection = 0
local noseSeqTime = 0.0
local noseReversal = nil

local rearSeqActive = false
local rearSeqDirection = 0
local rearSeqTime = 0.0

-- GEAR UP has been selected, but X-Plane has not yet authorised actual
-- retraction. This is deliberately one common pending flag: once any real
-- gear begins to move, X-Plane has released the ground/squat lock and both
-- custom sequences may start together.
local retractPending = false

-- We only release override_gearbrake if this script was the code that set it.
local gearOverrideOwned = false

local NOSE_DOOR_OPEN_TIME = 1.0
local NOSE_GEAR_TIME = 7.0
local NOSE_FRONT_CLOSE_TIME = 1.0
local NOSE_SIDE_CLOSE_TIME = 1.0
local NOSE_RETRACT_SIDE_CLOSE_START = 6.5
local NOSE_RETRACT_FRONT_CLOSE_START = 7.5
local NOSE_RETRACT_TOTAL_TIME = 8.5
local NOSE_EXT_TOTAL_TIME = 9.0

local MAIN_DOOR_TIME = 2.0
local MAIN_GEAR_TIME = 8.0
local MAIN_TOTAL_TIME = 12.0

local function clamp01(v)
    return math.max(0.0, math.min(1.0, v))
end

local function takeGearControl()
    if not gearOverrideOwned then
        set(gearOverride, 1)
        gearOverrideOwned = true
    end
end

local function releaseGearControl()
    if gearOverrideOwned then
        set(gearOverride, 0)
        gearOverrideOwned = false
    end
end

local function startGearSequence(direction)
    noseReversal = nil
    noseSeqActive = true
    noseSeqDirection = direction
    noseSeqTime = 0.0

    rearSeqActive = true
    rearSeqDirection = direction
    rearSeqTime = 0.0

    retractPending = false
    takeGearControl()
end

-- SSJ GEAR REVERSAL v1: redirect an already active cycle from the
-- displayed stance. Normal complete cycles and native UP permission stay
-- on their existing paths; no full-up/full-down reset is used on reversal.
local function reverseGearSequence(direction)
    local target = direction == 1 and 1.0 or 0.0
    local nose = clamp01(get(noseGearSeq))
    local front = clamp01(get(noseDoorSeq))
    local side = clamp01(get(noseSideDoorSeq))
    noseSeqDirection = direction
    noseSeqActive = math.abs(nose - target) > 0.0000001
        or front > 0.0000001 or (direction == -1 and side > 0.0000001)
    noseReversal = noseSeqActive and {gear = nose, front = front, side = side} or nil

    if rearSeqActive then
        if rearSeqDirection ~= direction then
            -- Main-gear doors and travel are symmetric (2/8/2 s).
            -- Reflecting the clock keeps both the leg and door positions.
            rearSeqTime = math.max(0.0, math.min(MAIN_TOTAL_TIME,
                MAIN_TOTAL_TIME - rearSeqTime))
        end
    else
        local rear = clamp01(get(rearGearSeq))
        local door = clamp01(get(rearDoorSeq))
        rearSeqActive = math.abs(rear - target) > 0.0000001 or door > 0.0000001
        if math.abs(rear - target) <= 0.0000001 then
            rearSeqTime = MAIN_DOOR_TIME + MAIN_GEAR_TIME
                + MAIN_DOOR_TIME * (1.0 - door)
        elseif rear <= 0.0000001 or rear >= 0.9999999 then
            rearSeqTime = 0.0
        else
            local progress = direction == 1 and rear or (1.0 - rear)
            rearSeqTime = MAIN_DOOR_TIME + MAIN_GEAR_TIME * progress
        end
    end
    rearSeqDirection = direction
    retractPending = false
    takeGearControl()
end

local function updateReversedNose(FT)
    local state = noseReversal
    local remaining = math.max(0.0, FT)
    while remaining > 0.0 and noseSeqActive do
        local used
        local atTarget = noseSeqDirection == 1 and state.gear >= 0.9999999
            or noseSeqDirection == -1 and state.gear <= 0.0000001
        if atTarget then
            state.gear = noseSeqDirection == 1 and 1.0 or 0.0
            if noseSeqDirection == 1 then
                -- Down: front doors close, side doors remain open.
                used = math.min(remaining, state.front * NOSE_FRONT_CLOSE_TIME)
                state.front = math.max(0.0, state.front - used / NOSE_FRONT_CLOSE_TIME)
                if state.front <= 0.0000001 then
                    state.front = 0.0
                    noseSeqActive = false
                end
            else
                -- Up: close both doors from their current angles.
                local closeTime = math.max(state.front * NOSE_FRONT_CLOSE_TIME,
                    state.side * NOSE_SIDE_CLOSE_TIME)
                used = math.min(remaining, closeTime)
                state.front = math.max(0.0, state.front - used / NOSE_FRONT_CLOSE_TIME)
                state.side = math.max(0.0, state.side - used / NOSE_SIDE_CLOSE_TIME)
                if state.front <= 0.0000001 and state.side <= 0.0000001 then
                    state.front, state.side = 0.0, 0.0
                    noseSeqActive = false
                end
            end
        elseif state.front < 1.0 or state.side < 1.0 then
            -- A reversal during door closing first reopens the doors from
            -- their current position, then moves the leg through them.
            local openTime = math.max(1.0 - state.front, 1.0 - state.side)
                * NOSE_DOOR_OPEN_TIME
            used = math.min(remaining, openTime)
            state.front = math.min(1.0, state.front + used / NOSE_DOOR_OPEN_TIME)
            state.side = math.min(1.0, state.side + used / NOSE_DOOR_OPEN_TIME)
        else
            local distance = noseSeqDirection == 1 and 1.0 - state.gear or state.gear
            used = math.min(remaining, distance * NOSE_GEAR_TIME)
            state.gear = clamp01(state.gear + noseSeqDirection * used / NOSE_GEAR_TIME)
        end
        remaining = remaining - used
    end
    set(noseDoorSeq, state.front)
    set(noseSideDoorSeq, state.side)
    set(noseGearSeq, state.gear)
    if not noseSeqActive then noseReversal = nil end
end

local function syncGearLampRefs()
    -- While GEAR UP is only pending, X-Plane is being allowed to test its
    -- normal ground/squat lock. A single leg can move a tiny amount first.
    -- Do not expose that permission probe to the cockpit indications.
    if retractPending and not noseSeqActive and not rearSeqActive then
        set(gearLampN, 1.0)
        set(gearLampL, 1.0)
        set(gearLampR, 1.0)
        return
    end

    -- Read the actual physical positions AFTER syncPhysicalGear() has written
    -- them. Index mapping in this aircraft: nose=0, left main=2, right main=6.
    set(gearLampN, clamp01(get(deployN)))
    set(gearLampL, clamp01(get(deployR)))  -- acf_gear_deploy[2] = left main
    set(gearLampR, clamp01(get(deployL)))  -- acf_gear_deploy[6] = right main
end

local function syncPhysicalGear()
    if noseSeqActive or rearSeqActive then
        takeGearControl()

        -- Physical X-Plane gear follows the exact same ratios as the OBJ.
        set(deployN, clamp01(get(noseGearSeq)))
        set(deployR, clamp01(get(rearGearSeq)))
        set(deployL, clamp01(get(rearGearSeq)))
    elseif gearOverrideOwned then
        -- Write the final state once, then give the normal X-Plane gear
        -- system full control again.
        set(deployN, clamp01(get(noseGearSeq)))
        set(deployR, clamp01(get(rearGearSeq)))
        set(deployL, clamp01(get(rearGearSeq)))
        releaseGearControl()
    end
end

function updateGearVisuals(FT)
    local handleDown = get(noseGearHandle) > 0.5

    -- Read the REAL X-Plane positions BEFORE this frame's custom writes.
    -- While retractPending is true, override is OFF, so these values are
    -- controlled entirely by X-Plane and preserve its ground lock logic.
    local realNose = get(deployN)
    local realRear = math.min(get(deployR), get(deployL))

    -- Detect gear-handle movement.
    if handleDown ~= (gearHandlePrev > 0.5) then
        if handleDown then
            -- Cancel an unapproved UP request immediately.
            retractPending = false

            -- If X-Plane already has the gear fully down (typical case after
            -- moving the handle back DOWN on the ground), there is nothing
            -- to animate. Otherwise run the normal timed extension.
            if noseSeqActive or rearSeqActive then
                if (noseSeqActive and noseSeqDirection == -1)
                    or (rearSeqActive and rearSeqDirection == -1) then
                    reverseGearSequence(1)
                end
            elseif realNose < 0.999 or realRear < 0.999 then
                startGearSequence(1)
            end
        else
            if (noseSeqActive or rearSeqActive) and get(gearOnGround) == 0 then
                -- Airborne reversal of the current cycle: retain positions
                -- and ownership instead of waiting for extension to finish.
                reverseGearSequence(-1)
            else
                -- Idle UP requests, and UP while on the ground, retain the
                -- native permission/ground-lock path.
                if realNose > 0.01 or realRear > 0.01 then
                    retractPending = true
                    releaseGearControl()
                else
                    retractPending = false
                end
            end
        end
    end
    gearHandlePrev = get(noseGearHandle)

    -- X-Plane permission detector.
    -- On the ground acf_gear_deploy remains at 1.0, so this never fires.
    -- In flight X-Plane begins retraction; the first real decrease authorises
    -- our custom timed cycle. One moving leg is sufficient because the normal
    -- X-Plane squat lock applies to the gear system, not to our animation.
    if retractPending and not handleDown and not noseSeqActive and not rearSeqActive then
        local noseStarted = realNose < noseRealPrev - 0.0005
        local rearStarted = realRear < rearRealPrev - 0.0005

        if noseStarted or rearStarted then
            -- Reset visual/physical gear to the fully-down start of our timed
            -- sequence. X-Plane normally moved only a tiny fraction by now.
            set(noseGearSeq, 1.0)
            set(rearGearSeq, 1.0)
            startGearSequence(-1)
        end
    end

    -- ===================================================================
    -- NOSE GEAR
    -- RETRACT: gear moves for 7 s immediately; side doors close at 6.5 s,
    --          front doors close at 7.5 s, total 8.5 s.
    -- EXTEND : doors open 1 s -> gear moves 7 s -> front door closes 1 s.
    -- ===================================================================
    if noseSeqActive and noseReversal then
        updateReversedNose(FT)
    elseif noseSeqActive then
        noseSeqTime = noseSeqTime + FT
        local t = noseSeqTime
        local frontDoorPhase = 0.0
        local sideDoorPhase = 0.0
        local gearPhase = 0.0

        if noseSeqDirection == -1 then
            gearPhase = 1.0 - math.min(t / NOSE_GEAR_TIME, 1.0)
            frontDoorPhase = 1.0
            sideDoorPhase = 1.0

            if t >= NOSE_RETRACT_SIDE_CLOSE_START then
                sideDoorPhase = 1.0 - math.min((t - NOSE_RETRACT_SIDE_CLOSE_START) / NOSE_SIDE_CLOSE_TIME, 1.0)
            end
            if t >= NOSE_RETRACT_FRONT_CLOSE_START then
                frontDoorPhase = 1.0 - math.min((t - NOSE_RETRACT_FRONT_CLOSE_START) / NOSE_FRONT_CLOSE_TIME, 1.0)
            end
            if t >= NOSE_RETRACT_TOTAL_TIME then
                frontDoorPhase = 0.0
                sideDoorPhase = 0.0
                gearPhase = 0.0
                noseSeqActive = false
            end
        else
            if t < NOSE_DOOR_OPEN_TIME then
                frontDoorPhase = t / NOSE_DOOR_OPEN_TIME
                sideDoorPhase = t / NOSE_DOOR_OPEN_TIME
                gearPhase = 0.0
            elseif t < NOSE_DOOR_OPEN_TIME + NOSE_GEAR_TIME then
                frontDoorPhase = 1.0
                sideDoorPhase = 1.0
                gearPhase = (t - NOSE_DOOR_OPEN_TIME) / NOSE_GEAR_TIME
            elseif t < NOSE_EXT_TOTAL_TIME then
                frontDoorPhase = 1.0 - (t - NOSE_DOOR_OPEN_TIME - NOSE_GEAR_TIME) / NOSE_FRONT_CLOSE_TIME
                sideDoorPhase = 1.0
                gearPhase = 1.0
            else
                frontDoorPhase = 0.0
                sideDoorPhase = 1.0
                gearPhase = 1.0
                noseSeqActive = false
            end
        end

        set(noseDoorSeq, clamp01(frontDoorPhase))
        set(noseSideDoorSeq, clamp01(sideDoorPhase))
        set(noseGearSeq, clamp01(gearPhase))
    else
        -- With no custom cycle active, FOLLOW THE REAL X-PLANE GEAR.
        -- This is the crucial ground-lock behavior: if the handle is UP on
        -- the ground but X-Plane holds the gear at 1.0, the OBJ also remains
        -- fully down instead of disappearing/retracting.
        local stableNose = clamp01(realNose)
        set(noseGearSeq, stableNose)
        set(noseDoorSeq, 0.0)

        if stableNose > 0.99 then
            set(noseSideDoorSeq, 1.0)
        elseif stableNose < 0.01 then
            set(noseSideDoorSeq, 0.0)
        end
    end

    -- ===================================================================
    -- MAIN GEAR
    -- 2 s doors open -> 8 s physical+visual gear motion -> 2 s doors close.
    -- ===================================================================
    if rearSeqActive then
        rearSeqTime = rearSeqTime + FT
        local t = rearSeqTime
        local doorPhase = 0.0
        local gearPhase = 0.0

        if t < MAIN_DOOR_TIME then
            doorPhase = t / MAIN_DOOR_TIME
            gearPhase = rearSeqDirection == 1 and 0.0 or 1.0
        elseif t < MAIN_DOOR_TIME + MAIN_GEAR_TIME then
            doorPhase = 1.0
            local p = (t - MAIN_DOOR_TIME) / MAIN_GEAR_TIME
            gearPhase = rearSeqDirection == 1 and p or (1.0 - p)
        elseif t < MAIN_TOTAL_TIME then
            local p = (t - MAIN_DOOR_TIME - MAIN_GEAR_TIME) / MAIN_DOOR_TIME
            doorPhase = 1.0 - p
            gearPhase = rearSeqDirection == 1 and 1.0 or 0.0
        else
            doorPhase = 0.0
            gearPhase = rearSeqDirection == 1 and 1.0 or 0.0
            rearSeqActive = false
        end

        set(rearDoorSeq, clamp01(doorPhase))
        set(rearGearSeq, clamp01(gearPhase))
    else
        -- Same rule for the mains: outside a custom cycle, the visual state
        -- follows X-Plane's real state exactly.
        set(rearGearSeq, clamp01(realRear))
        set(rearDoorSeq, 0.0)
    end

    -- Existing main-gear hide convention:
    -- 0 = visible/down, 1 = hidden/up. Keep visible during transit/pending.
    if get(rearGearSeq) <= 0.0001 and not rearSeqActive and not retractPending then
        set(Rflag, 1)
        set(Lflag, 1)
    else
        set(Rflag, 0)
        set(Lflag, 0)
    end

    -- Only after X-Plane has authorised retraction do we write the physical
    -- gear from the custom animation.
    syncPhysicalGear()

    -- Cockpit indication follows the FINAL physical gear positions of this
    -- frame, not the pre-sync X-Plane values read at the top of update.
    syncGearLampRefs()

    -- Keep previous REAL values for the next frame's X-Plane-motion detector.
    -- While our override is active these are our own values, but the detector
    -- is used only while retractPending=true and override is released.
    noseRealPrev = realNose
    rearRealPrev = realRear
end

function update()
	
	local FT=get(frame_time)
	updateGearVisuals(FT)
	local prec=get(precip)
	
	rain_speed1=0
	
	-- Joystick
	set(Jroll, -0.8*get(JrollXP))
	set(Jpitch, 0.8*get(JpitchXP))
	
	----- Smudge
		
	
	local speed=get(groundspeed)
		
	--local rand={math.random(), math.random(), math.random(), math.random(), math.random(), math.random(), math.random(), math.random()}
	
		
	--if prec>0.1 then
		--if speed>10 then 		
			--for i=1,1 do
				--dr1[i]=get(smudge[i])
				--if dr1[i]==0 and rand[i]<1-rain_speed1 then
					--set(smudge[i], 1)
					--drop1_time[i]=rain_speed1
					--drop1_timer[i]=0
				--elseif dr1[i]>0 and dr1[i]<15 then
					--if drop1_timer[i]>drop1_time[i] then	
						--set(smudge[i], dr1[i]+1)
						--drop1_time[i]=rain_speed1
						--drop1_timer[i]=0
					--else
						--drop1_timer[i]=drop1_timer[i]+FT
					--end
				--elseif dr1[i]==15 and rand[i]<1-rain_speed1 then set(smudge[i], 0) 
				--end
			--end
		--end
	--end

	

	-- Tires
	
	if get(pushing)==0 then
		set(TR, get(tireR))
		set(TL, get(tireL))
		set(TF, get(tireF))
	end
	
	------- Wingflex
	local DF1=get(veh1)
	local DF2=get(veh2)
	
			
	TW=get(TotalWeight)/1000
	MaxPres=0.0086*TW-0.0186

	set(def0, get(veh0)/0.2+0.07)
	set(def1, -5.56*DF1+2.4)
	if get(replay)==0 then 	set(def2, -5.56*DF2+2.4) else set(def2, -5.56*DF1+2.4) end
	set(doorF, get(DoorAng0))
	set(doorBR, get(DoorAng5))
	
	local G=get(g)

	local temp=2*(1-G)+(DF1+DF1old)/(2*MaxPres)
	local temp1=2*(1-G)+(DF2+DF2old)/(2*MaxPres)
	
	set(WP1R, 2*(1-G))
	set(WP2R, temp)
	set(WP3R, temp)
	set(ER, 2*(1-G))
	
	set(WP1L, 2*(1-G))
	set(WP2L, temp1)
	set(WP3L, temp1)

	
	DF1old=DF1
	DF2old=DF2
end










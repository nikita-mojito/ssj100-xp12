-- SSJ-100 FBWCS component include: AP vertical modes + virtual sidestick.
-- Cascaded AFCS structure, like the real SSJ autopilot: the outer loop
-- (computeVerticalGuidance) computes a TARGET PITCH ATTITUDE for the active
-- mode; the inner loop flies the C* law to that attitude through a virtual
-- sidestick. The same guidance drives the FD bars when only the flight
-- director is engaged.

local function ref(name) return globalPropertyf(name) end
local function iref(name) return globalPropertyi(name) end
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function move(x, target, step) return x+clamp(target-x, -step, step) end

local ap = ref("sim/cockpit/autopilot/autopilot_mode")
local activeVertMode = ref("AP/active_vert_mode")
local speedTarget = ref("sim/cockpit/autopilot/airspeed")
local vviCommand = ref("sim/cockpit/autopilot/vertical_velocity")
local vviAuto = ref("AP/vvi_auto")
local glideslopeStatus = iref("sim/cockpit2/autopilot/glideslope_status") -- 0 off, 1 GS*, 2 GS
local ias = ref("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
local mach = ref("sim/flightmodel/misc/machno")
local theta = ref("sim/flightmodel/position/theta")
local q = ref("sim/flightmodel/position/Q")
local overrideThrottles = iref("sim/operation/override/override_throttles")
local gaVert = ref("AP/gatrk") -- 1 = go-around active
local onGround = iref("sim/flightmodel/failures/onground_any")
local ra = ref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")

-- Pitch debug hook (read by FBW.lua logPitchState).
FBW_AP_STICK_DBG = createGlobalPropertyf("ssj100/fbw/ap_stick_debug", 0)

function updateVerticalMode()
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
        local vvi
        if get(activeVertMode)==2 then
            -- RLE-style: DES pitches for the selected speed, never shallower
            -- than -300 fpm and never steeper than -4000 fpm.
            vvi=clamp(-2500+80*speedError,-4000,-300)
        else
            -- RLE-style floor: even while accelerating toward the selected
            -- speed, CLB never commands less than 500 fpm climb.
            vvi=clamp(2500+80*speedError,500,4000)
        end
        set(vviCommand,math.floor(vvi/100+0.5)*100)
        set(vviAuto,get(vviCommand))
    end
end

-- Virtual sidestick + guidance state for the AP pitch channel.
apV={
    enabled=true,
    stick=0,
    holdVs=nil,
    vsInt=0,
    altInt=0,
    gsInt=0,
    lastMode=0,
    thetaCmdSm=nil,
    fdPitch=0,  -- FD bar output, deg
    vsi=ref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot"),
    alt=ref("sim/cockpit2/gauges/indicators/altitude_ft_pilot"),
    altDial=ref("sim/cockpit/autopilot/altitude"),
    altStatus=iref("sim/cockpit2/autopilot/altitude_hold_status"), -- 0 off, 1 ALT*, 2 ALT
    vviStatus=iref("sim/cockpit2/autopilot/vvi_status"),
    gs=ref("sim/cockpit/radios/nav1_vdef_dot_pilot")
}

-- Outer loop: returns the target pitch attitude (deg) for the active
-- vertical mode. Modes:
--   0 none (hold present V/S), 1 VS/CLB/DES (fly the V/S selector),
--   2 ALT hold, 3 GS, 4 ALT* capture, 5 GA, 6 TO, 7 GS* capture.
function computeVerticalGuidance(dt)
    local vvi=get(apV.vsi)
    local thetaCmd
    local mode
    local gsStat=get(glideslopeStatus)
    local altStat=get(apV.altStatus)
    if gsStat>=1 then
        if gsStat==2 then
            mode=3 -- GS: beam error in dots -> pitch correction (vdef > 0 =
                   -- aircraft above the beam -> pitch down).
            apV.gsInt=clamp(apV.gsInt-get(apV.gs)*dt*2,-3,3)
            thetaCmd=clamp(-get(apV.gs)*2.5+apV.gsInt*0.6,-5,5)
        else
            mode=7 -- GS*: crisp two-dot intercept, rate-limited below so the
                   -- capture cannot jerk the nose.
            thetaCmd=clamp(-get(apV.gs)*3.5,-3,3)
        end
    elseif altStat==1 then
        -- ALT*: capture. Proportional on altitude error with strong V/S
        -- anticipation, so the stored climb/descent rate dies out exactly at
        -- the target altitude.
        mode=4
        local altErr=get(apV.altDial)-get(apV.alt)
        apV.altInt=clamp(apV.altInt+altErr*dt*0.5,-1500,1500)
        thetaCmd=clamp(altErr*0.010-vvi*0.0025+apV.altInt*0.002,-7,7)
    elseif altStat==2 then
        -- ALT hold: fine correction around the captured altitude.
        mode=2
        local altErr=get(apV.altDial)-get(apV.alt)
        apV.altInt=clamp(apV.altInt+altErr*dt*0.5,-1500,1500)
        thetaCmd=clamp(altErr*0.006-vvi*0.0012+apV.altInt*0.002,-8,8)
    elseif get(gaVert)==1 then
        -- GA: fly the V/S selector (the GA button preset +2500 fpm) with
        -- takeoff-style pitch authority.
        mode=5
        local err=get(vviCommand)-vvi
        apV.vsInt=clamp(apV.vsInt+err*dt*0.5,-6000,6000)
        thetaCmd=clamp(err*0.004+apV.vsInt*0.0012,-10,12)
    elseif get(onGround)==1 and get(ra)<35 and get(ap)>=1
        and get(activeVertMode)==0 and altStat==0 then
        -- TO: fixed 12 deg pitch command while on the runway, until 35 ft RA.
        mode=6
        thetaCmd=12
    elseif get(apV.vviStatus)==2 or get(activeVertMode)>0 then
        -- Selected V/S, or CLB/DES managed by updateVerticalMode.
        mode=1
        local desired=get(vviCommand)
        apV.holdVs=desired
        local err=desired-vvi
        apV.vsInt=clamp(apV.vsInt+err*dt*0.5,-6000,6000)
        thetaCmd=clamp(err*0.004+apV.vsInt*0.0012,-6,6)
    else
        -- No vertical mode: hold the V/S current when the mode dropped out.
        mode=0
        if apV.holdVs==nil then apV.holdVs=vvi end
        local err=apV.holdVs-vvi
        apV.vsInt=clamp(apV.vsInt+err*dt*0.5,-6000,6000)
        thetaCmd=clamp(err*0.004+apV.vsInt*0.0012,-6,6)
    end
    if mode~=apV.lastMode then
        apV.vsInt, apV.altInt, apV.gsInt = 0, 0, 0
        apV.lastMode=mode
    end
    -- The attitude target slews: a step change of the selected vertical
    -- speed or a mode switch eases the nose onto the new profile. GS* and
    -- TO slew slower still, matching the real capture behaviour.
    local slew=2
    if mode==7 then slew=1.5
    elseif mode==6 then slew=3 end
    if apV.thetaCmdSm==nil then apV.thetaCmdSm=thetaCmd end
    apV.thetaCmdSm=move(apV.thetaCmdSm,thetaCmd,slew*dt)
    apV.fdPitch=apV.thetaCmdSm
    return apV.thetaCmdSm, mode
end

-- Inner loop: flies the C* law to the guidance target through a virtual stick.
function updateApVertical(dt)
    local thetaCmd=computeVerticalGuidance(dt)
    local thetaErr=clamp(thetaCmd-get(theta),-10,10)
    local target=clamp(thetaErr/6-0.06*get(q),-1,1)
    apV.stick=move(apV.stick,target,0.8*dt)
    set(FBW_AP_STICK_DBG,apV.stick)
    return apV.stick
end

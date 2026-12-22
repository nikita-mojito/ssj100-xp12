-- SSJ-100 FBWCS component include: AP lateral modes + virtual sidestick.
-- Mirror of the vertical channel: an outer loop computes a TARGET BANK for
-- the active lateral mode (HDG/TRK, LOC, GA TRK); the target is fed to the
-- pilot roll law (updateBank) as a virtual sidestick deflection. AP and pilot
-- therefore share one control law and the bank-envelope protection stays in
-- force with the autopilot engaged.

local function ref(name) return globalPropertyf(name) end
local function iref(name) return globalPropertyi(name) end
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function move(x, target, step) return x+clamp(target-x, -step, step) end

local headingStatus = iref("sim/cockpit2/autopilot/heading_status") -- 0 off, 2 HDG/TRK
local hdgDial   = ref("sim/cockpit2/autopilot/heading_dial_deg_mag_pilot")
local hdgInd    = ref("sim/cockpit2/gauges/indicators/heading_electric_deg_mag_pilot")
local trkInd    = ref("sim/cockpit2/gauges/indicators/ground_track_mag_pilot")
local latTrk    = ref("AP/lat_trk")               -- 1 = TRK selector, 0 = HDG
local locStatus = ref("sim/cockpit/autopilot/mode_hnav") -- 0 off, 2 LOC captured
local hdef      = ref("sim/cockpit2/radios/indicators/nav1_hdef_dot_pilot")
local gaLat     = ref("AP/gatrk")                 -- 1 = GA TRK active
local phiRef    = ref("sim/flightmodel/position/phi")

apL={
    bankCmd=0,    -- slewed target bank, deg
    int=0,        -- slow centring integrator
    lastMode=0,
    gaHdg=0,      -- heading captured at GA engagement
    fdRoll=0      -- FD bar output, deg
}

local function hdgError(want, have)
    local e=want-have
    while e>180 do e=e-360 end
    while e<-180 do e=e+360 end
    return e
end

-- Lateral guidance: computes apL.bankCmd (target bank, deg) and returns it
-- together with the active lateral mode (0 none, 1 HDG/TRK, 3 LOC, 4 GA TRK).
function computeLateralGuidance(dt)
    local mode, target
    if get(locStatus)==2 then
        -- RLE 2.22.30: LOC captures the course with a bank up to 25 deg.
        -- hdef > 0 = aircraft right of the localizer course -> bank left.
        local dev=get(hdef)
        target=clamp(-dev*10-apL.int*0.5,-22,22)
        apL.int=clamp(apL.int+(-dev)*dt*0.8,-10,10)
        mode=3
    elseif get(headingStatus)==2 then
        -- HDG/TRK: bank proportional to the course error, limited to 25 deg.
        local refInd=get(latTrk)==1 and get(trkInd) or get(hdgInd)
        local e=hdgError(get(hdgDial),refInd)
        apL.int=clamp(apL.int+e*dt*0.15,-10,10)
        target=clamp(1.05*e+0.45*apL.int,-25,25)
        mode=1
    elseif get(gaLat)==1 then
        -- GA TRK: hold the heading that existed when GA was pressed.
        if apL.lastMode~=4 then apL.gaHdg=get(hdgInd) end
        local e=hdgError(apL.gaHdg,get(hdgInd))
        target=clamp(1.05*e,-20,20)
        apL.int=0
        mode=4
    else
        -- No lateral mode: the pilot law's bank-hold keeps the present bank.
        target=get(phiRef)
        apL.int=0
        mode=0
    end
    if mode~=apL.lastMode then apL.int=0 end
    apL.lastMode=mode
    -- The bank command slews at 12 deg/s like the real AFCS roll channel.
    apL.bankCmd=move(apL.bankCmd,target,12*dt)
    apL.fdRoll=apL.bankCmd
    return apL.bankCmd, mode
end

-- Virtual sidestick for the AP roll channel.
function updateApLateral(dt)
    local bankCmd=computeLateralGuidance(dt)
    local bank=get(phiRef)
    -- As the aircraft closes on the target bank the input fades to neutral
    -- and the roll law's bank-hold latches the captured angle.
    return clamp((bankCmd-bank)/7,-1,1)
end

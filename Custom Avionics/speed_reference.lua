-- RRJ-95B PFD characteristic speeds: documented reconstruction, not the
-- proprietary SWS/FE algorithm. Values are independent of the current IAS.
-- Sources (documents are in this aircraft folder):
--   RLE 1.03.70 p.1: GREEN DOT VCAS, two-engine failure, FLAPS 0.
--   RLE 1.02.20 p.3: VMCL and VFE (R57 values, including VFE 1+F = 230 kt).
--   RLE 1.02.20 p.5-7: VSR mass/pressure-altitude charts.
--   RLE 1.03.10 p.1-2: operational definitions and flight-phase usage.
--   RLE 2.31.60 p.23: PFD visibility from the FLAPS handle and 20,000 ft.
-- The approximate 1.21 / 1.18 relationships and VMCL/VFE margins are applied
-- as operational reconstruction only; no certified SWS formula is claimed.

local mass = globalPropertyf("sim/flightmodel/weight/m_total")
local indicatedAirspeed = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
local pressureAltitude = globalPropertyd("sim/flightmodel2/position/pressure_altitude")
local flapHandle = globalPropertyf("sim/cockpit2/controls/flap_ratio[0]")
local flapActual = globalPropertyf("sim/flightmodel2/controls/flap1_deploy_ratio")
local leftMainGround = globalPropertyi("sim/flightmodel2/gear/on_ground[2]")
local rightMainGround = globalPropertyi("sim/flightmodel2/gear/on_ground[6]")
local radioAltitude = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
local verticalSpeed = globalPropertyf("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
local approachStatus = globalPropertyi("sim/cockpit2/autopilot/approach_status")
local togaStatus = globalPropertyi("sim/cockpit2/autopilot/TOGA_status")
local goAroundTrack = globalPropertyf("AP/gatrk")

local greenDot = createGlobalPropertyf("SWS/green_dot", 215)
local sSpeed = createGlobalPropertyf("SWS/s_speed", 180)
local fSpeed = createGlobalPropertyf("SWS/f_speed", 145)
local greenDotDelta = createGlobalPropertyf("SWS/green_dot_delta", 0)
local sSpeedDelta = createGlobalPropertyf("SWS/s_speed_delta", 0)
local fSpeedDelta = createGlobalPropertyf("SWS/f_speed_delta", 0)
local greenDotVisible = createGlobalPropertyi("SWS/green_dot_visible", 0)
local sSpeedVisible = createGlobalPropertyi("SWS/s_speed_visible", 0)
local fSpeedVisible = createGlobalPropertyi("SWS/f_speed_visible", 0)
local speedPhase = createGlobalPropertyi("SWS/speed_phase", 0) -- 0 takeoff/climb, 1 approach, 2 go-around
local cleanVsrOut = createGlobalPropertyf("SWS/vsr_clean", 0)
local onePlusFVsrOut = createGlobalPropertyf("SWS/vsr_1_plus_f", 0)

local GD_MASS = {28000, 32000, 36000, 40000, 44000}
local GD_KT = {215, 215, 215, 218, 225}
local VSR20_BASE = {130, 140, 150, 160, 170, 180}
local VSR20_VALUE = {132, 142, 152, 170, 172, 182}

local function clamp(x, lo, hi)
    return math.max(lo, math.min(hi, x))
end

local function interpolate(x, xs, ys)
    if x <= xs[1] then return ys[1] end
    for i = 2, #xs do
        if x <= xs[i] then
            local ratio = (x - xs[i - 1]) / (xs[i] - xs[i - 1])
            return ys[i - 1] + ratio * (ys[i] - ys[i - 1])
        end
    end
    return ys[#ys]
end

local function vsrClean(kg, altitudeFt)
    -- Digitized endpoints of RLE 1.02.20 p.6, <=11,000 ft reference line.
    local low = interpolate(kg, {27000, 50000}, {127, 179})
    if altitudeFt <= 11000 then return low end
    -- At 20,000 ft the chart gives these CAS values for each reference curve.
    -- Between 11,000 and 20,000 ft interpolation is explicit reconstruction.
    local at20 = interpolate(low, VSR20_BASE, VSR20_VALUE)
    local result = low + (at20 - low) * clamp((altitudeFt - 11000) / 9000, 0, 1)
    -- S/F are not displayed above 20,000 ft; do not extrapolate the chart.
    return result
end

local function vsrOnePlusF(kg)
    -- RLE 1.02.20 p.5, FLAPS 1+F reference line, <=11,000 ft.
    -- No public 1+F altitude-correction chart was found; no correction is invented.
    return interpolate(kg, {30000, 50000}, {105, 136})
end

function update()
    local kg = get(mass)
    local altitudeFt = get(pressureAltitude)
    local handle = clamp(get(flapHandle), 0, 1)
    local airborne = get(leftMainGround) == 0 and get(rightMainGround) == 0
    local goAround = get(togaStatus) == 2 or get(goAroundTrack) == 1
    local approach = get(approachStatus) > 0 or
        (airborne and get(radioAltitude) < 5000 and get(verticalSpeed) < -300)

    local phase = 0
    if goAround then phase = 2 elseif approach then phase = 1 end

    local gd = interpolate(kg, GD_MASS, GD_KT)
    local cleanVsr = vsrClean(kg, altitudeFt)
    local onePlusFVsr = vsrOnePlusF(kg)
    local ss = math.min(1.21 * cleanVsr, 250 - 2)

    local vmclMargin = 5
    if phase == 1 then
        if handle >= 0.625 then vmclMargin = 10 else vmclMargin = 15 end
    end
    local vmcl = handle >= 0.625 and 112 or 115
    local nextVfe = handle >= 0.625 and 180 or 190
    local fs = math.max(1.18 * onePlusFVsr, vmcl + vmclMargin)
    if phase == 1 then fs = math.min(fs, nextVfe - 2) end

    local ias = get(indicatedAirspeed)
    set(greenDot, gd)
    set(sSpeed, ss)
    set(fSpeed, fs)
    set(cleanVsrOut, cleanVsr)
    set(onePlusFVsrOut, onePlusFVsr)
    set(speedPhase, phase)
    set(greenDotDelta, gd - ias)
    set(sSpeedDelta, ss - ias)
    set(fSpeedDelta, fs - ias)

    -- RLE 2.31.60 p.23 uses the handle, not actual surface travel. Read the
    -- actual ratio as a validity/failure guard without treating it as slats.
    local configurationValid = get(flapActual) >= 0 and get(flapActual) <= 1.001
    set(greenDotVisible, airborne and configurationValid and handle < 0.125 and 1 or 0)
    set(sSpeedVisible, configurationValid and altitudeFt <= 20000 and
        math.abs(handle - 0.25) < 0.125 and 1 or 0)
    set(fSpeedVisible, configurationValid and altitudeFt <= 20000 and
        handle >= 0.375 and handle < 0.875 and 1 or 0)
end

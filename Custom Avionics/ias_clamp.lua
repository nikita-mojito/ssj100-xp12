-- IAS clamp (FCOM: PFD airspeed tape range is 30..450 kt; the real ADS never
-- outputs IAS below the tape floor). XP12 feeds indicators raw pitot dynamic
-- pressure, so a strong tailwind on stand drives airspeed_kts_pilot below zero
-- and makes the PFD tape jitter around zero. With override_ias the sim no
-- longer copies calibrated airspeed into the indicator datarefs, so we copy
-- it ourselves, clamped at IAS_FLOOR_KT (0 = only negatives are removed).
-- override_ias also freezes the native ASI trend datarefs, so we recompute
-- the speed-trend derivative here or the PFD trend arrow disappears.

local IAS_FLOOR_KT = 0.0 -- tape floor; 30.0 pins the tape to the FCOM minimum

local overrideIas = globalPropertyi("sim/operation/override/override_ias")
local iasPilot   = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
local iasCopilot = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_copilot")
local iasStby    = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_stby")
local casPilot   = globalPropertyf("sim/cockpit2/gauges/indicators/calibrated_airspeed_kts_pilot")
local casCopilot = globalPropertyf("sim/cockpit2/gauges/indicators/calibrated_airspeed_kts_copilot")
local casStby    = globalPropertyf("sim/cockpit2/gauges/indicators/calibrated_airspeed_kts_stby")
local trendPilot   = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_acceleration_kts_sec_pilot")
local trendCopilot = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_acceleration_kts_sec_copilot")
local frameTime = globalPropertyf("frame_time")

local function pinned(source)
	local v = get(source)
	if v ~= v or v < IAS_FLOOR_KT then return IAS_FLOOR_KT end -- NaN guard plus floor
	return v
end

local prevPilot, prevCopilot = nil, nil
local smPilot, smCopilot = 0, 0
local TREND_TAU_SEC = 0.7 -- smoothing time constant; real ASI trend is filtered too

-- Raw per-frame derivative, then exponential smoothing to kill frame-time jitter.
local function derivative(prev, smoothed, v, dt)
	if prev == nil or dt <= 0 then return v, smoothed end
	local raw = (v-prev)/dt
	local k = dt/(TREND_TAU_SEC+dt)
	return v, smoothed+(raw-smoothed)*k
end

set(overrideIas, 1)

function update()
	set(overrideIas, 1) -- other plugins may clear it; keep ours authoritative
	local dt = get(frameTime)
	local vP = pinned(casPilot)
	local vC = pinned(casCopilot)
	set(iasPilot, vP)
	set(iasCopilot, vC)
	set(iasStby, pinned(casStby))
	prevPilot, smPilot = derivative(prevPilot, smPilot, vP, dt)
	prevCopilot, smCopilot = derivative(prevCopilot, smCopilot, vC, dt)
	set(trendPilot, smPilot)
	set(trendCopilot, smCopilot)
end

defineProperty("speed", globalPropertyf("sim/flightmodel/position/groundspeed")) -- m/s
defineProperty("ALT", globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")) 
defineProperty("altitude", globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot")) -- currect altitude
defineProperty("set_altitude", globalPropertyf("sim/cockpit2/autopilot/altitude_dial_ft")) -- set altitude
defineProperty("vvi", globalPropertyf("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")) -- ACTUAL vvi
defineProperty("sel_vvi", globalPropertyf("sim/cockpit/autopilot/vertical_velocity")) -- MCP selected VVI
defineProperty("ap_mode", globalPropertyi("sim/cockpit/autopilot/autopilot_mode")) -- 2 = AP engaged
defineProperty("range", globalPropertyf("sim/cockpit2/EFIS/map_range"))
defineProperty("range_nm", globalPropertyf("sim/cockpit2/EFIS/map_range_nm")) -- ND range in NM
defineProperty("DTD", globalPropertyf("DTD"))
defineProperty("DTDpointer", globalPropertyf("DTDpointer"))

defineProperty("flch", globalPropertys("text/flch"))
defineProperty("ra", globalPropertys("text/ra"))
defineProperty("rah", globalPropertyf("misc/ra"))

defineProperty("RG", globalPropertyf("misc/range"))

defineProperty("frame_time", globalPropertyf("frame_time"))

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

local TTD = 0
local Vf  = 0   -- filtered vertical speed, fpm

-- Настройки
local TAU_VVI         = 0.5 -- Быстрый фильтр, так как данные стабильны
local VVI_MIN_FPM     = 50  -- Порог скрытия
local ALT_MIN_FT      = 50
local POINTER_MIN_NM  = 0.01

local function effectiveRange()
	local r = get(range_nm)
	if r == nil or r ~= r or r <= 0.1 then
		r = 2 ^ math.max(0, math.min(7, get(range))) * 5
	end
	return r
end

function update()
	local TA = get(set_altitude)
	local CA = get(altitude)
	local MapRange = effectiveRange()

	-- Выбираем источник VVI:
	-- Если АП в режиме V/S (ap_mode == 2) и заданная VVI значима, берем её (стабильна).
	-- Иначе берем фактическую VVI (для ручного полета).
	local raw_vvi = get(vvi)
	if get(ap_mode) == 2 and math.abs(get(sel_vvi)) >= 100 then
		raw_vvi = get(sel_vvi)
	end

	local dt = get(frame_time)
	if dt <= 0 or dt > 1 then dt = 1 / 60 end
	local alpha = 1 - math.exp(-dt / TAU_VVI)
	
	-- Фильтруем
	Vf = Vf + (raw_vvi - Vf) * alpha

	local dh = TA - CA		-- футы до цели

	if math.abs(Vf) < VVI_MIN_FPM or math.abs(dh) < ALT_MIN_FT or dh * Vf <= 0 then
		TTD = 0
	else
		TTD = dh / Vf		-- минуты
	end
	if TTD < 0 then TTD = 0 end

	-- Переводим в морские мили
	local groundSpeedKts = get(speed) * 1.94384
	local D = TTD * groundSpeedKts / 60

	set(DTD, D)

	local pointer = (D / MapRange) * 1.36 - 0.04
	if pointer < 0 then pointer = 0 end
	if pointer > 1 then pointer = 1 end
	set(DTDpointer, pointer)

	if D > POINTER_MIN_NM then set(flch, "flch") else set(flch, "") end

	if get(ALT) < 2500 then
		set(ra, "rra")
		set(rah, get(ALT))
	else
		set(ra, "")
		set(rah, 0)
	end

	set(RG, get(range) * 7.5)
end
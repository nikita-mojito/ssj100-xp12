-- Временный стенд для теста кабрирующего момента закрылков.
-- Команда FLAPCM_TOGGLE  : в полёте переключает sim/aircraft/controls/acf_flap_cm
--                          между исходным значением из .acf и 0 (A/B без перезагрузки).
-- Команда FLAPTEST_LOG   : включает/выключает запись CSV (1 Гц) в flap_test_log.csv
--                          рядом с папкой самолёта. Каждое включение добавляет MARKER.
-- Удаление: убрать flap_test{} из components в avionics.lua и удалить этот файл.

defineProperty("flapRatio",  globalPropertyf("sim/flightmodel2/controls/flap1_deploy_ratio"))
defineProperty("flapDegAct", globalPropertyf("sim/flightmodel2/wing/flap1_deg[14]"))
defineProperty("flapCm",     globalPropertyf("sim/aircraft/controls/acf_flap_cm"))
defineProperty("ias",        globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot"))
defineProperty("altFt",      globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot"))
defineProperty("alpha",      globalPropertyf("sim/flightmodel/position/alpha"))
defineProperty("theta",      globalPropertyf("sim/flightmodel/position/theta"))
defineProperty("elevL",      globalPropertyf("sim/flightmodel2/wing/elevator1_deg[8]"))
defineProperty("elevR",      globalPropertyf("sim/flightmodel2/wing/elevator1_deg[9]"))
defineProperty("stabDeg",    globalPropertyf("sim/flightmodel2/controls/stabilizer_deflection_degrees"))
defineProperty("n1L",        globalPropertyf("sim/flightmodel/engine/ENGN_N1_[0]"))
defineProperty("cgOffset",   globalPropertyf("sim/flightmodel/weight/cgz_ref_to_default"))
defineProperty("cmZeroed",   createGlobalPropertyf("flaptest/cm_zeroed", 0))

local LOG_PATH = "D:/SteamLibrary/steamapps/common/X-Plane 12/Aircraft/SSJ-100 v3.3 by iLabs/flap_test_log.csv"

local baseCm = nil        -- исходный _flap1_cm из .acf, читается один раз
local logFile = nil
local nextLog = 0

local function writeLogLine()
	if logFile == nil then return end
	logFile:write(string.format(
		"%.1f;%.1f;%.2f;%d;%.5f;%.0f;%.0f;%.2f;%.2f;%.2f;%.2f;%.2f;%.1f;%.3f\n",
		os.clock(), get(flapDegAct), get(flapRatio), get(cmZeroed), get(flapCm),
		get(ias), get(altFt), get(alpha), get(theta),
		get(elevL), get(elevR), get(stabDeg), get(n1L), get(cgOffset)))
	logFile:flush()
end

function update()
	if baseCm == nil then
		baseCm = get(flapCm)
		print(string.format("[FLAP TEST] base acf_flap_cm = %.6f", baseCm))
	end
	if logFile ~= nil and os.clock() >= nextLog then
		nextLog = os.clock() + 1
		writeLogLine()
	end
end

-- A/B переключатель момента закрылков
createCommand("FLAPCM_TOGGLE", "flap cm A/B toggle")
FLAPCM_TOGGLE = findCommand("FLAPCM_TOGGLE")
function FLAPCM_TOGGLE_handler(phase)
	if phase == 0 and baseCm ~= nil then
		if get(cmZeroed) == 0 then
			set(flapCm, 0)
			set(cmZeroed, 1)
			print("[FLAP TEST] acf_flap_cm -> 0")
		else
			set(flapCm, baseCm)
			set(cmZeroed, 0)
			print(string.format("[FLAP TEST] acf_flap_cm -> %.6f", baseCm))
		end
		if logFile ~= nil then
			logFile:write(string.format("MARKER;cm_zeroed=%d;flap_deg=%.1f\n",
				get(cmZeroed), get(flapDegAct)))
			logFile:flush()
		end
	end
	return 0
end
registerCommandHandler(FLAPCM_TOGGLE, 0, FLAPCM_TOGGLE_handler)

-- Включение/выключение записи
createCommand("FLAPTEST_LOG", "flap test log toggle")
FLAPTEST_LOG = findCommand("FLAPTEST_LOG")
function FLAPTEST_LOG_handler(phase)
	if phase == 0 then
		if logFile == nil then
			logFile = io.open(LOG_PATH, "a")
			if logFile ~= nil then
				logFile:write("t_sec;flap_deg;flap_ratio;cm_zeroed;acf_flap_cm;ias_kt;alt_ft;alpha_deg;theta_deg;elevL_deg;elevR_deg;stab_deg;n1L;cg_offset\n")
				logFile:write("MARKER;log_on\n")
				logFile:flush()
				nextLog = os.clock() + 1
				print("[FLAP TEST] logging ON -> " .. LOG_PATH)
			else
				print("[FLAP TEST] FAILED to open " .. LOG_PATH)
			end
		else
			logFile:write("MARKER;log_off\n")
			logFile:close()
			logFile = nil
			print("[FLAP TEST] logging OFF")
		end
	end
	return 0
end
registerCommandHandler(FLAPTEST_LOG, 0, FLAPTEST_LOG_handler)

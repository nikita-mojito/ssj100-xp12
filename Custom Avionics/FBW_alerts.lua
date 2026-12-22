-- SSJ-100 FBWCS component include: aural alerts for flight controls.
-- DIRECT-mode horn+bell, A/T disconnect bell and PTU whine. Called once per
-- frame from FBW.lua update().

local function ref(name) return globalPropertyf(name) end

local engineButton = ref("but/startL")
local modeSound = loadSample("sounds/alert/directmode.wav")
local bellSound = loadSample("sounds/alert/bell.wav")
local ptuSound = loadSample("sounds/alert/PTU.wav")

local lastMode, lastBell, lastPtu = false, false, false

-- direct: DIRECT law active; atDisconnected: A/T is off; batteryOn: ship bat.
function updateFbWAlerts(direct, atDisconnected, batteryOn)
    if batteryOn then
        if lastMode then
            stopSample(modeSound)
            stopSample(bellSound)
            lastMode = false
        end
    else
        if direct and not lastMode then
            playSample(modeSound)
            playSample(bellSound)
        end
        lastMode = direct
    end
    if atDisconnected and not lastBell then playSample(bellSound) end
    lastBell = atDisconnected
    local ptuActive = get(engineButton) == 1
    if ptuActive and not lastPtu then playSample(ptuSound) end
    lastPtu = ptuActive
end

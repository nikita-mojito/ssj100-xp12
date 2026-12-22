-- Controls visibility of the EFB subpanel window.
defineProperty('windowVisible',globalPropertyf('efb/window_visible'))
defineProperty('window')

local toggleCommand=createCommand('SSJ100_EFB_TOGGLE','Show or hide the SSJ-100 EFB window')
local function toggleHandler(phase)
    if phase==0 then
        set(windowVisible,get(windowVisible)>0.5 and 0 or 1)
    end
    return 0
end
registerCommandHandler(toggleCommand,0,toggleHandler)

-- plugins/SSJ100-95/64/win.xpl binds Plugins > SSJ100-95 to this command.
-- The bundled SASL version predates the Lua menu API, so no menu call belongs here.

function update()
    local panel=get(window)
    if panel~=nil then
        set(panel.visible,get(windowVisible)>0.5)
    end
end

-- Controls visibility of the EFB subpanel window.
defineProperty('windowVisible', globalPropertyf('efb/window_visible'))
defineProperty('window', '')

function update()
    local panel = get(window)
    if panel ~= nil then
        set(panel.visible, get(windowVisible) > 0.5)
    end
end

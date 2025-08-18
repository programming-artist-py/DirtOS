return function (paint)
    local colours = {
    titleBar = colors.gray,
    titleText = colors.white,
    windowBg = colors.black,
    closeButton = colors.red
    }

    local winID = "DTT.terminal"
    local winID_background = "DTT.terminal.back"

    local function open()
        
        paint.openWindow(winID, "DTerminal", 20, 20, 1, 1, true, false, colours)

        paint.processes[".DIRTOS.BAR"].pin_app(winID, "DT", "0DirtOS/files/installed_apps/terminal.lua")

    end

    local function lifetime()
    end

    return {open = open, lifetime = lifetime, windowID = winID}
end
local paint = {}
paint.processes = {}  -- Window registry
paint.background = colors.white

function string.starts(str, start)
    return string.sub(str, 1, #start) == start
end

paint.defaultColors = {
    titleBar = colors.gray,
    titleText = colors.white,
    windowBg = colors.lightGray,
    closeButton = colors.red
}

paint.winut = {} -- Window Utilities

function paint.winut.changename(windowID, newtitle)
    local win = paint.processes[windowID]
    if win then
        win.title = newtitle
        win.needsRedraw = true
        paint.drawWindow(win)
        paint.windowworker.renderWindowElements(win)
    end
end

function paint.winut.changenamecolour(windowID, newcolour)
    local win = paint.processes[windowID]
    if win then
        win.colours.titleText = newcolour
        win.needsRedraw = true
        paint.drawWindow(win)
        paint.windowworker.renderWindowElements(win)
    end
end

function paint.winut.setwidth(windowID, newwidth)
    local win = paint.processes[windowID]
    if win then
        win.width = newwidth
        win.needsRedraw = true
        paint.drawWindow(win)
        paint.windowworker.renderWindowElements(win)
    end
end
function paint.winut.setheight(windowID, newheight)
    local win = paint.processes[windowID]
    if win then
        win.height = newheight
        win.needsRedraw = true
        paint.drawWindow(win)
        paint.windowworker.renderWindowElements(win)
    end
end
function paint.winut.getwidth(windowID)
    local win = paint.processes[windowID]
    if win then
        return win.width
    end
end
function paint.winut.getheight(windowID)
    local win = paint.processes[windowID]
    if win then
        return win.height
    end
end

function paint.winut.removesizeable(windowID)
    local win = paint.processes[windowID]
    if win then
        win.sizeable = false
        win.needsRedraw = true
        paint.drawWindow(win)
        paint.windowworker.renderWindowElements(win)
    end
end

function paint.winut.addsizeable(windowID)
    local win = paint.processes[windowID]
    if win then
        win.sizeable = true
        win.needsRedraw = true
        paint.drawWindow(win)
        paint.windowworker.renderWindowElements(win)
    end
end


paint.windowworker = {
    buttons = {},
    texts = {},
    inputLayers = {},
    scripts = {}
}
paint.windowworker.hooks = {
    on_lmb = {}, -- left mouse button
    on_rmb = {}, -- right mouse button
    on_drag = {}, -- dragging
    on_close = {}, -- closing window
    on_enter = {},
}
paint.windowworker.focusedInput = nil
paint.windowworker.ctrlDown = false

function paint.windowworker.renderWindowElements(win)
    local windowID
    if type(win) == "table" and win.title then
        windowID = win.id or nil
    else
        return
    end

    -- Draw Buttons
    for id, btn in pairs(paint.windowworker.buttons) do
        if btn.windowID == windowID then
            term.setBackgroundColor(colors.gray)
            term.setTextColor(colors.white)
            for by = 0, btn.height - 1 do
                term.setCursorPos(win.x + btn.x, win.y + btn.y + by)
                term.write(string.rep(" ", btn.width))
            end
            term.setCursorPos(win.x + btn.x, win.y + btn.y)
            term.write(btn.label:sub(1, btn.width))
        end
    end

    -- Draw Texts
    for id, txt in pairs(paint.windowworker.texts) do
        if txt.windowID == windowID then
            term.setBackgroundColor(win.colours.windowBg)
            term.setTextColor(colors.black)
            term.setCursorPos(win.x + txt.x, win.y + txt.y)
            term.write(txt.content)
        end
    end

    -- Draw Input Layers
    for id, inp in pairs(paint.windowworker.inputLayers) do
        if inp.windowID == windowID then
            term.setBackgroundColor(colors.white)
            term.setTextColor(colors.black)
            term.setCursorPos(win.x + inp.x, win.y + inp.y)
            local displayValue = inp.value or ""
            displayValue = displayValue:sub(1, inp.width)
            term.write(displayValue .. string.rep(" ", inp.width - #displayValue))
        end
    end
end

-- BUTTONS
function paint.windowworker.addbutton(windowID, elementID, x, y, width, height, label, callback)
    paint.windowworker.buttons[elementID] = {
        windowID = windowID,
        x = x, y = y, width = width, height = height,
        label = label,
        callback = callback
    }
end

function paint.windowworker.removebutton(elementID)
    paint.windowworker.buttons[elementID] = nil
end

function paint.windowworker.getbutton(elementID)
    return paint.windowworker.buttons[elementID]
end

function paint.windowworker.changebutton(elementID, changes)
    local btn = paint.windowworker.buttons[elementID]
    if btn then
        for k,v in pairs(changes) do
            btn[k] = v
        end
    end
end

-- TEXT
function paint.windowworker.addtext(windowID, elementID, x, y, content)
    paint.windowworker.texts[elementID] = {
        windowID = windowID,
        x = x, y = y,
        content = content
    }
end

function paint.windowworker.removetext(elementID)
    paint.windowworker.texts[elementID] = nil
end

function paint.windowworker.gettext(elementID)
    return paint.windowworker.texts[elementID]
end

function paint.windowworker.changetext(elementID, changes)
    local txt = paint.windowworker.texts[elementID]
    if txt then
        for k,v in pairs(changes) do
            txt[k] = v
        end
    end
end

function paint.windowworker.isalive(elementID, elementtype)
    if elementtype == "text" then
        return paint.windowworker.texts[elementID] ~= nil
    elseif elementtype == "button" then
        return paint.windowworker.buttons[elementID] ~= nil
    elseif elementtype == "input" then
        return paint.windowworker.inputLayers[elementID] ~= nil
    end
end

-- INPUT LAYERS

function paint.windowworker.renderInput(inp, win)
    local x, y = win.x + inp.x, win.y + inp.y
    local w = inp.width
    paintutils.drawFilledBox(x, y, x + w - 1, y, colors.white)
    term.setCursorPos(x, y)
    term.write(inp.value or "")
end

function paint.windowworker.addinputlayer(windowID, elementID, x, y, width, value)
    paint.windowworker.inputLayers[elementID] = {
        windowID = windowID,
        x = x, y = y,
        width = width,
        value = value
    }
end

function paint.windowworker.removeinputlayer(elementID)
    paint.windowworker.inputLayers[elementID] = nil
end

function paint.windowworker.getinputlayer(elementID)
    return paint.windowworker.inputLayers[elementID]
end

function paint.windowworker.changeinputlayer(elementID, changes)
    local inp = paint.windowworker.inputLayers[elementID]
    if inp then
        for k,v in pairs(changes) do
            inp[k] = v
        end
    end
end
-- SCRIPTS
function paint.windowworker.addScript(windowID, elementID, instant, scriptcontent)
    paint.windowworker.scripts[elementID] = {
        windowID = windowID,
        instant = instant,
        script = scriptcontent
    }
    
end
function paint.windowworker.runScript(elementID)
    local scriptData = paint.windowworker.scripts[elementID]
    if not scriptData then return end
    
    local func, err = load(scriptData.script)
    if not func then
        -- syntax error in script
        print("Error in script " .. elementID .. ": " .. err)
        return
    end

    local ok, res = pcall(func)
    if not ok then
        print("Runtime error in script " .. elementID .. ": " .. res)
    end
end


function paint.windowworker.addHook(eventType, windowID, callback)
    if not paint.windowworker.hooks[eventType] then
        error("Unknown hook type: " .. tostring(eventType))
    end
    paint.windowworker.hooks[eventType][windowID] = callback
end

function paint.windowworker.removeHook(eventType, windowID)
    if paint.windowworker.hooks[eventType] then
        paint.windowworker.hooks[eventType][windowID] = nil
    end
end

-- Fire hooks (to be called inside paint.present() where events are processed)
local function fireHook(eventType, win, x, y)
    local cb = paint.windowworker.hooks[eventType][win.id]
    if cb then cb(win, x, y) end
end

-- Open a new window
function paint.openWindow(windowID, title, width, height, x, y, sizeable, minimized, colours)
    if not windowID then error("Window must have a unique ID!") end
    draggable = string.starts(windowID, ".__")
    paint.processes[windowID] = {
        id = windowID,
        title = title,
        width = width,
        height = height,
        x = x,
        y = y,
        sizeable = sizeable,
        internal = draggable,
        minimized = minimized,
        colours = colours or paint.defaultColors,
        needsRedraw = true,
        dragging = false,
        resizing = false,
        dragOffsetX = 0,
        dragOffsetY = 0
    }
end
local function draw_image_as_background(image)
    if not image then return end
    local width, height = term.getSize()
    
    for y = 1, math.min(#image, height) do
        for x = 1, math.min(#image[y], width) do
            paintutils.drawPixel(x, y, image[y][x])
        end
    end
end

function paint.setBackground(colour, image)
    if image == nil then
        paint.background = colour
        local width, height = term.getSize()
        for y = 1, height do
            for x = 1, width do
                paintutils.drawPixel(x, y, paint.background)
            end
        end
    else
        draw_image_as_background(image)
    end
end



function paint.isWindowAlive(windowID)
    return paint.processes[windowID] ~= nil
end

function paint.killWindow(windowID)
    local win = paint.processes[windowID]
    if not win then return end  -- safety check
    paintutils.drawFilledBox(win.x, win.y, win.x + win.width - 1, win.y + win.height - 1, paint.background)
    paint.processes[windowID] = nil
    win.minimized = true
    win.needsRedraw = false
end

-- Draw a single window
function paint.drawWindow(win)
    -- Draw background
    term.setBackgroundColor(win.colours.windowBg)
    paintutils.drawFilledBox(win.x, win.y, win.x + win.width - 1, win.y + win.height - 1, win.colours.windowBg)

    if string.starts(win.title, ".__") or win.internal then
        return
    end

    -- Title bar
    term.setBackgroundColor(win.colours.titleBar)
    paintutils.drawFilledBox(win.x, win.y, win.x + win.width - 1, win.y, win.colours.titleBar)
    term.setCursorPos(win.x, win.y)
    term.setTextColor(win.colours.titleText)
    local maxTitle = win.width - 4
    term.write(win.title:sub(1, maxTitle))

    -- Resize marker
    if win.sizeable then
        term.setBackgroundColor(win.colours.titleBar)
        term.setCursorPos(win.x + win.width - 1, win.y + win.height - 1)
        term.write("+")
    end

    -- Close button
    term.setBackgroundColor(win.colours.closeButton)
    term.setTextColor(colors.white)
    term.setCursorPos(win.x + win.width - 3, win.y)
    term.write(" X ")
end

function paint.redrawAll()
    for _, win in pairs(paint.processes) do
        win.needsRedraw = true -- force it to refresh
        paint.drawWindow(win)
        paint.windowworker.renderWindowElements(win)
    end
end


-- Main frame-based update
function paint.present()
    local w, h = term.getSize()
    -- term.setBackgroundColor(paint.background)
    local events = {}
    local timer = os.startTimer(0)

    paint.clickCounter = paint.clickCounter or 0

    while true do
        local ok, e, a1, a2, a3 = pcall(os.pullEventRaw)
        if not ok then break end
        if e == "terminate" then print("") end
        if e ~= "timer" then
            table.insert(events, {e, a1, a2, a3})
        end
        if e == "timer" and a1 == timer then break end
        if e == "char" then
            local inp = paint.windowworker.focusedInput
            if inp then
                local win = paint.processes[inp.windowID]
                if win then
                    inp.value = (inp.value or "") .. a1
                    paint.windowworker.renderInput(inp, win)
                else
                    paint.windowworker.focusedInput = nil
                end
            end
        elseif e == "key" then
            local inp = paint.windowworker.focusedInput
            if inp then
                local win = paint.processes[inp.windowID]
                if win then
                    if a1 == keys.leftCtrl or a1 == keys.rightCtrl then
                        paint.windowworker.ctrlDown = true
                    elseif a1 == keys.backspace then
                        inp.value = (inp.value or ""):sub(1, -2)
                        paint.windowworker.renderInput(inp, win)
                    elseif a1 == keys.enter then
                        fireHook("on_enter", win, 0, 0)
                    end
                else
                    paint.windowworker.focusedInput = nil
                end
            end
        elseif evType == "key_up" then
            if a1 == keys.leftCtrl or a1 == keys.rightCtrl then
                paint.windowworker.ctrlDown = false
            end
        end
        -- gather and sort windows by lastClicked
        local windowList = {}
        for id, win in pairs(paint.processes) do
            table.insert(windowList, {id=id, win=win})
        end
        table.sort(windowList, function(a, b)
            return (a.win.lastClicked or 0) < (b.win.lastClicked or 0)
        end)

        for _, item in ipairs(windowList) do
            local id, win = item.id, item.win

            win.dragging = win.dragging or false
            win.resizing = win.resizing or false
            win.dragOffsetX = win.dragOffsetX or 0
            win.dragOffsetY = win.dragOffsetY or 0
            win.minimized = win.minimized or false

            for _, ev in ipairs(events) do
                local evType, a1, a2, a3 = ev[1], ev[2], ev[3], ev[4]
                local mx, my = a2, a3
                local b = a1 -- mouse button if relevant
                local protected = string.starts(win.title, ".__")

                if evType == "mouse_click" then
                    -- trigger hooks for all windows
                    if paint.windowworker.hooks["on_lmb"] or paint.windowworker.hooks["on_rmb"] then
                        if b == 1 and paint.windowworker.hooks["on_lmb"] then
                            for _, hook in ipairs(paint.windowworker.hooks["on_lmb"] or {}) do
                                pcall(hook.callback, win, mx, my)
                            end
                        elseif b == 2 and paint.windowworker.hooks["on_rmb"] then
                            for _, hook in ipairs(paint.windowworker.hooks["on_rmb"] or {}) do
                                pcall(hook.callback, win, mx, my)
                            end
                        end
                    end

                    if not protected then
                        -- close button
                        if my == win.y and mx >= (win.x + win.width - 3) and mx <= (win.x + win.width - 1) then
                            fireHook("on_close", win, win.x, win.y)
                            paintutils.drawFilledBox(win.x, win.y, win.x + win.width - 1, win.y + win.height - 1, paint.background)
                            paint.processes[id] = nil
                            win.minimized = true
                            goto continue
                        else
                            -- update lastClicked
                            paint.clickCounter = paint.clickCounter + 1
                            win.lastClicked = paint.clickCounter

                            -- dragging / resizing
                            if win.sizeable and mx == (win.x + win.width - 1) and my == (win.y + win.height - 1) and not win.internal and not protected and not string.starts(win.title, ".__") then
                                win.resizing = true
                            elseif my == win.y and mx >= win.x and mx < (win.x + win.width - 3) and not win.internal and not protected and not string.starts(win.title, ".__") then
                                win.dragging = true
                                win.dragOffsetX = mx - win.x
                                win.dragOffsetY = my - win.y
                            end
                        end
                    end

                    -- buttons
                    for elementID, btn in pairs(paint.windowworker.buttons) do
                        if btn.windowID == id then
                            local bx, by, bw, bh = win.x + btn.x, win.y + btn.y, btn.width, btn.height
                            if mx >= bx and mx < bx + bw and my >= by and my < by + bh then
                                if btn.callback then pcall(btn.callback) end
                                win.needsRedraw = true
                            end
                        end
                    end
                    -- input layers
                    for elementID, inp in pairs(paint.windowworker.inputLayers) do
                        if inp.windowID == id then
                            local lx, ly, lw, lh = win.x + inp.x, win.y + inp.y, inp.width, 1
                            if mx >= lx and mx < lx + lw and my >= ly and my < ly + lh then
                                paint.windowworker.focusedInput = inp
                            end
                        end
                    end
                    -- scripts
                    for elementID, script in pairs(paint.windowworker.scripts) do
                        if script.windowID == id and script.instant then
                            paint.windowworker.runScript(elementID)
                        end
                    end

                elseif evType == "mouse_drag" and not protected then
                    fireHook("on_drag", win, mx, my)
                    if win.dragging then
                        paintutils.drawFilledBox(win.x, win.y, win.x + win.width - 1, win.y + win.height - 1, paint.background)
                        win.x = mx - win.dragOffsetX
                        win.y = my - win.dragOffsetY
                        win.needsRedraw = true
                    elseif win.resizing then
                        paintutils.drawFilledBox(win.x, win.y, win.x + win.width - 1, win.y + win.height - 1, paint.background)
                        win.width = math.max(7, mx - win.x + 1)
                        win.height = math.max(2, my - win.y + 1)
                        win.needsRedraw = true
                    end

                elseif evType == "mouse_up" then
                    win.dragging = false
                    win.resizing = false
                end
                ::continue::
            end

            if not win.minimized then
                paint.drawWindow(win)
                paint.windowworker.renderWindowElements(win)
            end
        end

        events = {} -- clear events after processing
    end
end

local pinnedApps = {}
local pinFile = "/0DirtOS/files/pinned.json"
if fs.exists(pinFile) then
    local f = fs.open(pinFile, "r")
    local data = f.readAll()
    f:close()
    pinnedApps = textutils.unserialize(data) or {}
else
    local f = fs.open(pinFile, "w+")
    f.write("{}")
    f.close()
end

paint.bar = {pinnedapps = pinnedApps}

-- NON API STUFF AFTER THIS POINT

-- globally create DirtOS.PROC and BAR
pincounter = pincounter or 0
w, h = term.getSize()
paint.openWindow(".__DIRTOS.PROC", "PROC", 0, 0, 255, 255, false, true, paint.defaultColors)
paint.openWindow(".__DIRTOS.BAR", "", w, 2, 1, 18, false, false, paint.defaultColors)

for _, pin in ipairs(pinnedApps) do
    paint.windowworker.addbutton(".__DIRTOS.BAR", pin.id, 5*pin.index, 1, 1, 1, pin.label, function()
        local fn, err = loadfile(pin.path)
        if not fn then
            print("Error loading pinned app:", err)
            paint.openWindow("FAILEDPIN" .. pin.path, "Error loading pinned app", 40, 10, 5, 5, false, false, paint.defaultColors)
            paint.windowworker.addtext("FAILEDPIN" .. pin.path, tostring(err), 1, 1, tostring(err))
            return
        end

        local ok, app_or_factory = pcall(fn, paint)
        if not ok then
            print("Error running pinned app:", app_or_factory)
            paint.openWindow("FAILEDPIN" .. pin.path, "Error running pinned app", 40, 10, 5, 5, false, false, paint.defaultColors)
            paint.windowworker.addtext("FAILEDPIN" .. pin.path, tostring(app_or_factory), 1, 1, tostring(app_or_factory))
            return
        end

        -- If the file returned a function, call it to get the app table
        local app = type(app_or_factory) == "function" and app_or_factory(paint) or app_or_factory

        if type(app) == "table" and app.open then
            app.open()
        else
            print("Pinned app did not return a table with .open():", pin.path)
            paint.openWindow("FAILEDNOOPEN".. pin.path, "app " .. pin.id .. " doesn't have an .open() function", 40, 10, 5, 5, false, false, paint.defaultColors)
        end
    end)
end

-- Pin function now stores app file path
paint.processes[".__DIRTOS.BAR"].pin_app = function(windowID, label, appPath)
    -- Create button in BAR
    paint.windowworker.addbutton(".__DIRTOS.BAR", pincounter, 5*pincounter+1, 1, 1, 1, label, function ()
        local fn, err = loadfile(appPath)
        if fn then
            local ok, app = pcall(fn, paint)
            if ok and type(app) == "table" and app.open then
                app.open()
            end
        end
    end)

    -- Save pinned app info (store path instead of full window state)
    table.insert(pinnedApps, {
        id = windowID,
        label = label,
        index = pincounter,
        path = appPath
    })

    local f = fs.open(pinFile, "w")
    f.write(textutils.serialize(pinnedApps))
    f:close()

    pincounter = pincounter + 1
end

paint.processes[".__DIRTOS.BAR"].unpin_app = function(windowID)
    local indexToRemove = nil
    for i, app in ipairs(pinnedApps) do
        if app.id == windowID then
            indexToRemove = i
            break
        end
    end

    if not indexToRemove then return false end

    paint.windowworker.removebutton(windowID)
    table.remove(pinnedApps, indexToRemove)

    local f = fs.open(pinFile, "w")
    f.write(textutils.serialize(pinnedApps))
    f:close()

    return true
end

paint.processes[".__DIRTOS.BAR"].check_if_pinned = function(windowID)
    for _, app in ipairs(pinnedApps) do
        if app.id == windowID then return true end
    end
    return false
end

paint.windowworker.addHook("on_rmb", ".__DIRTOS.BAR", function()
    local searchWinID = ".DIRTOS.AppSearch"
    local title = "App Launcher"
    local w, h = 40, 20
    local x, y = 5, 5

    paint.openWindow(searchWinID, title, x, y, w, h, true, false, paint.defaultColors)

    -- Merge startup and installed apps
    local dirs = { "/0DirtOS/files/startup_apps/", "/0DirtOS/files/installed_apps/" }
    local apps = {}

    for _, dir in ipairs(dirs) do
        local files = fs.list(dir)
        for _, file in ipairs(files) do
            local path = fs.combine(dir, file)
            if not fs.isDir(path) then
                table.insert(apps, {name = file, path = path})
            end
        end
    end

    local yOffset = 1
    for i, appInfo in ipairs(apps) do
        paint.windowworker.addbutton(searchWinID, searchWinID.."_btn"..i, 2, yOffset, w-4, 1, appInfo.name, function()
            local fn, err = loadfile(appInfo.path)
            if not fn then
                print("Error loading app:", err)
                paint.openWindow("errorloadingapp" .. appInfo.path, err, 40, 10, 5, 5, false, false, paint.defaultColors)
                return
            end

            local ok, app_or_factory = pcall(fn, paint)
            if not ok then
                print("Error running app:", app_or_factory)
                paint.openWindow("errorrunningapp" .. app_or_factory, tostring(app_or_factory), 40, 10, 5, 5, false, false, paint.defaultColors)
                return
            end

            local app = type(app_or_factory) == "function" and app_or_factory(paint) or app_or_factory
            if type(app) == "table" and app.open then
                app.open()
            else
                print("App doesn't have .open():", appInfo.name)
                paint.openWindow("errorNoOPEN" .. appInfo.name, tostring("App doesn't have .open(): " .. appInfo.name), 40, 10, 5, 5, false, false, paint.defaultColors)
            end
        end)
        yOffset = yOffset + 2
    end
end)

paint.setBackground(paint.background)
return paint
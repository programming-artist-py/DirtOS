local paint = require("/0DirtOS/utils/paint")

local passpath = "/0DirtOS/files/._/pass.txt"
local userpath = "/0DirtOS/files/._/user.txt"

function LockScreen(isfirsttime)
    if isfirsttime then -- installation
        local loopone = true
        local looptwo = false

        fs.makeDir(fs.getDir(passpath))
        local file = fs.open(passpath, "w+") -- create the password txt file
        file.write("")
        file.close()
        local file = fs.open(userpath, "w+") -- create the username txt file
        file.write("")
        file.close()

        local w, h = term.getSize()

        local middle_w = w / 2 -- to calculate the middle of the screen with text, just do middle_w - (length of text / 2)
        local middle_h = h / 2 -- to calculate the middle of the screen with text, just do middle_h

        paint.openWindow(".__Helloscreen", "", w, h, 1, 1, false, false, paint.defaultColors)
        paint.windowworker.addtext(".__Helloscreen", ".__Helloscreen.insttext", middle_w - 10, 2, "DirtOS installation")
        paint.windowworker.addtext(".__Helloscreen", ".__Helloscreen.passwordInput", middle_w - 9, 4, "Create a Password!")
        paint.windowworker.addinputlayer(".__Helloscreen", ".__Helloscreen.passwordInputLayer", middle_w - 6, 5, 12, "")
        paint.windowworker.addHook("on_enter", ".__Helloscreen", function ()
            if paint.windowworker.focusedInput.windowID == ".__Helloscreen" then
                loopone = false
            end
        end)

        local password = ""
        while loopone do
            local il = paint.windowworker.getinputlayer(".__Helloscreen.passwordInputLayer")

            if il ~= nil then
                password = il.value
            end

            paint.present()
        end

        local f = fs.open(passpath, "w+")
        f.write(password)
        f.close()

        looptwo = true

        paint.killWindow(".__Helloscreen")

        local secondscreen = ".__Helloscreen2"
        paint.openWindow(secondscreen, "", w, h, 1, 1, false, false, paint.defaultColors)
        paint.windowworker.addtext(secondscreen, secondscreen .. ".insttext", middle_w - 10, 2, "DirtOS installation")
        paint.windowworker.addtext(secondscreen, secondscreen .. ".parttext", middle_w - 3, 3, "Part 2")

        paint.windowworker.addHook("on_enter", secondscreen, function ()
            if paint.windowworker.focusedInput.windowID == secondscreen then
                looptwo = false
            end
        end)

        paint.windowworker.addtext(secondscreen, secondscreen .. ".usertext", middle_w - 9, 5, "Create a username")
        paint.windowworker.addinputlayer(secondscreen, secondscreen .. ".input", middle_w - 6, 6, 12, "")
        local username = ""

        while looptwo do
            local il = paint.windowworker.getinputlayer(secondscreen .. ".input")

            if il ~= nil then
                username = il.value
            end
            paint.present()
        end

        local f = fs.open(userpath, "w+")
        f.write(username)
        f.close()   
        
        paint.killWindow(secondscreen)

    else -- normal lockscreen
        local loop = true
        local inputted = ""
        local file = fs.open(passpath, "r")
        local pass = file.readAll()
        file.close()
        local w, h = term.getSize()
        paint.openWindow(".__LOCK", "", w, h, 1, 1, false, false, paint.defaultColors)
        local ilw = 10
        paint.windowworker.addtext(".__LOCK", ".__LOCK.passwordText", (w / 2) - 10, 3, "Enter your password")
        paint.windowworker.addinputlayer(".__LOCK", ".__LOCK.passwordInput", (w / 2) - (ilw / 2), 5, ilw)

        paint.windowworker.addHook("on_enter", ".__LOCK", function ()
            if inputted == tostring(pass) then
                loop = false
            end
        end)

        while loop do
            local il = paint.windowworker.getinputlayer(".__LOCK.passwordInput")
            if il ~= nil then
                inputted = il.value
            end
            paint.present()
        end

        paint.killWindow(".__LOCK")
    end
end

LockScreen(not fs.exists("/0DirtOS/files/._/"))

local dir = "/0DirtOS/files/startup_apps/"
local files = fs.list(dir)

_G.startupApps = {} -- keep track of loaded apps

for _, file in ipairs(files) do
    local path = fs.combine(dir, file)
    if not fs.isDir(path) then
        local fn = dofile(path) -- returns a function expecting paint
        local ok, app = pcall(fn, paint)
        if ok and type(app) == "table" then
            table.insert(startupApps, app)
            if app.open then app.open() end
        end
    end
end

local dir = "/0DirtOS/files/installed_apps/"
local files = fs.list(dir)

_G.installedApps = {} -- keep track of loaded apps

for _, file in ipairs(files) do
    local path = fs.combine(dir, file)
    if not fs.isDir(path) then
        local fn = dofile(path) -- returns a function expecting paint
        local ok, app = pcall(fn, paint)
        if ok and type(app) == "table" then
            table.insert(installedApps, app)
        end
    end
end

tick = tick or 0

-- main loop
while paint.isWindowAlive(".__DIRTOS.PROC") do

    tick = tick + 1

    if tick == 1 then
        term.clear()
        paint.setBackground(paint.background)
        paint.redrawAll()
        paint.present()
    end
    -- run lifetimes for each startup app
    for _, app in ipairs(startupApps) do
        if app.lifetime then
            app.lifetime()
        end
    end
    for _, app in ipairs(installedApps) do
        if paint.processes[app.windowID] ~= nil then
            if app.lifetime then
                app.lifetime()
            end
        end
    end

    -- if paint.windowworker.focusedInput ~= nil then
    --     paint.windowworker.changetext("TESTE", {content=tostring(paint.windowworker.focusedInput.value)})
    --     paint.winut.changename("TEST", tostring(paint.windowworker.focusedInput.windowID))
    -- end

    paint.present()
    tick = tick % 50
end
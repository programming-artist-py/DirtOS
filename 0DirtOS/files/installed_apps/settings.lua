local configDir = "0DirtOS/files/config"
local configFile = configDir .. "/settings.lson"
local function savetoConfig(configFile, configcontents)
    local dir = fs.getDir(configFile)
    if not fs.exists(dir) then
        fs.makeDir(dir)
    end

    local f = fs.open(configFile, "w")
    if f then
        f.write(textutils.serialize(configcontents))
        f.close()
    else
        print("ERROR: Could not open file for writing!")
    end
end
local function loadfromConfig(configFile)
    if not fs.exists(configDir) then
        fs.makeDir(configDir)
    end
    local configcontents = {}

    if fs.exists(configFile) then
        local f = fs.open(configFile, "r")
        if f then
            local data = f.readAll()
            f.close()
            configcontents = textutils.unserialize(data) or {}
        end
    else
        local f = fs.open(configFile, "w+")
        if f then
            configcontents = {
                bg = {
                    colourorimage = "colour",
                    colour = 1,
                    image = dofile("0DirtOs/files/home/pictures/smile.bg")
                }
            }
            f.write(textutils.serialize(configcontents))
            f.close()
        else 
            configcontents = {
                bg = {
                    colourorimage = "colour",
                    colour = 1
                }
            }
        end
    end
    return configcontents
end

local winID = ".DIRTOS.settings"
local backgroundwinID = ".__" .. winID .. ".background"
return function(paint)
    local function open()
        local title = "Settings"
        local colours = paint.defaultColors
        colours.closeButton = 2000
        paint.openWindow(winID, title, 22, 10, 5, 5, true, false, colours)
        paint.openWindow(backgroundwinID, "", 0, 0, 200, 200, false, true, colours)

paint.windowworker.addtext(winID, winID .. ".bgmanualtext", 2, 2, "set manually (int):")
        paint.windowworker.addinputlayer(winID, winID .. ".bgmanual", 4 + 11, 3, 6, "")

        paint.windowworker.addHook("on_enter", winID, function ()
            if paint.windowworker.focusedInput.windowID == winID then
                local il = paint.windowworker.getinputlayer(winID .. ".bgmanual")
                if il ~= nil then
                    local data = loadfromConfig(configFile)
                    if tonumber(il.value) and tonumber(il.value) < 0 then
                        il.value = "1"
                    end

                    local ilvalue = tonumber(il.value)
                    if ilvalue ~= nil then
                        if ilvalue < 1 then 
                            ilvalue = 1 
                            paint.windowworker.changeinputlayer(winID .. ".bgmanual", {value=ilvalue})
                        end
                        if ilvalue > 9999 then 
                            ilvalue = 9999 
                            paint.windowworker.changeinputlayer(winID .. ".bgmanual", {value=ilvalue})
                        end
                        data.bg.colour = ilvalue
                        data.bg.colourorimage = "colour"
                        savetoConfig(configFile, data)
                    else
                        ilvalue = ""
                        paint.windowworker.changeinputlayer(winID .. ".bgmanual", {value=ilvalue})
                    end
                end
            end
        end)

        paint.windowworker.addtext(winID, winID .. ".bgtext", 2, 1, "Background:")
        paint.windowworker.addbutton(winID, winID .. ".bgleft", 2 + 11 + 1, 1, 1, 1, "<", function ()
            paint.background = (paint.background - 2) 
            if paint.background < 1 then paint.background = 1 end
            local config = loadfromConfig(configFile)
            config.bg.colour = paint.background
            config.bg.colourorimage = "colour"
            paint.windowworker.changeinputlayer(winID .. ".bgmanual", {value=tostring(config.bg.colour)})
            savetoConfig(configFile, config)
        end)
        paint.windowworker.addbutton(winID, winID .. ".bgright", 2 + 11 + 1 + 2, 1, 1, 1, ">", function ()
            paint.background = (paint.background + 2)
            local config = loadfromConfig(configFile)
            config.bg.colour = paint.background
            config.bg.colourorimage = "colour"
            paint.windowworker.changeinputlayer(winID .. ".bgmanual", {value=tostring(config.bg.colour)})
            savetoConfig(configFile, config)
        end)
    end

    local function lifetime()
        if paint.processes[".DIRTOS.settings"] ~= nil then
            if not fs.exists(configFile) then
                local configcontents = {
                    bg = {
                        colourorimage = "colour",
                        colour = 1,
                        image = dofile("0DirtOs/files/home/pictures/smile.bg")
                    }
                }
                local f = fs.open(configFile)
                f.write(configcontents)
                f.close()
            end
            -- Ensure config directory exists
            if not fs.exists(configDir) then fs.makeDir(configDir) end

            local configcontents = loadfromConfig(configFile)

            -- Initialize config only if completely empty
            if next(configcontents) == nil then
                configcontents = {
                    bg = {
                        colourorimage = "colour",
                        colour = colors.red,
                        image = ""
                    }
                }
                savetoConfig(configFile, configcontents) -- Use your proper save function
            end

            -- Pin app if needed
            if not paint.processes[".__DIRTOS.BAR"].check_if_pinned(".DIRTOS.settings") then
                paint.processes[".__DIRTOS.BAR"].pin_app(".DIRTOS.settings", "S", "/0DirtOS/files/installed_apps/settings.lua")
            end

            -- Force minimum width
            local w = paint.winut.getwidth(winID)
            if w and w < 22 then
                paint.winut.setwidth(winID, 22)
            end
        end
    end

    return { open = open, lifetime = lifetime, windowID = winID}
end
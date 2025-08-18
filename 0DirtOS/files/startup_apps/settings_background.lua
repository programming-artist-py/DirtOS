local tick = tick or 0

local configDir = "0DirtOS/files/config"
local configFile = configDir .. "/settings.lson"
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
                    image = dofile("/0DirtOS/files/home/pictures/smile.bg")
                }
            }
            f.write(textutils.serialize(configcontents))
            f.close()
        end
    end
    return configcontents
end

return function (paint)
    
    local function open()
        if not paint.processes[".__DIRTOS.BAR"].check_if_pinned(".DIRTOS.settings") then
            paint.processes[".__DIRTOS.BAR"].pin_app(".DIRTOS.settings", "S", "/0DirtOS/files/installed_apps/settings.lua")
        end
    end

    local function lifetime()
        tick = (tick + 1) or 0
        local config = loadfromConfig(configFile)
        if next(config) ~= nil then
            if tick == 1 then
                if config.bg.colourorimage == "colour" then
                    paint.background = config.bg.colour
                else
                    paint.setBackground(nil, config.bg.image)
                    paint.redrawAll()
                end
            end
        end
        tick = tick % 20
    end

    return {open = open, lifetime = lifetime}
end
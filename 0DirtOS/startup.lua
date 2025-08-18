local function main()
    local ok, err = pcall(function()
        shell.run("0DirtOS/graphics.lua")
    end)
    if not ok then
        term.setTextColor(colors.red)
        print("graphics.lua crashed: " .. tostring(err))
        term.setTextColor(colors.white)
    end
end

main()

os.pullEvent = os.pullEventRaw

function string.starts(str, start)
    return string.sub(str, 1, #start) == start
end

local discovered = {}
for _, file in ipairs(fs.list("/")) do
    if string.starts(file, "0") and fs.exists(fs.combine(file, "startup.lua")) then
        table.insert(discovered, string.sub(file, 2))
    end
end

local function draw(curselected, gap)
    term.clear()
    if gap ~= 0 then
        term.setCursorPos(20, 1)
        term.write("Penguinboot")
    end
    term.setCursorPos(1, 1)
    for i = 1, #discovered do
        term.setCursorPos(1, i+gap)
        if i == curselected then
            term.write("> ~:" .. discovered[i])
        else
            term.write(">  :" .. discovered[i])
        end
    end
end

local function selection()
    local selected = false
    local curselected = 1
    local timer = os.startTimer(0.05)

    while not selected do
        local event, arg = os.pullEvent()
        if event == "timer" and arg == timer then
            draw(curselected, 2)
            timer = os.startTimer(0.05)
        
        elseif event == "key_up" then
            local name = keys.getName(arg)
            
            if name == "w" and curselected > 1 then
                curselected = curselected - 1
            elseif name == "s" and curselected < #discovered then
                curselected = curselected + 1
            elseif name == "enter" then
                selected = true
                local path = "0" .. discovered[curselected]
                term.clear()
                term.setCursorPos(1, 1)
                shell.run(fs.combine(path, "startup.lua"))
                break
            end

            draw(curselected, 2)
        end
    end
end

pcall(selection)
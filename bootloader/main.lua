os.pullEvent = os.pullEventRaw
function tablelength(T)
  local count = 0
  for _ in pairs(T) do count = count + 1 end
  return count
end

function string.starts(String,Start)
   return string.sub(String,1,string.len(Start))==Start
end

local discovered = {}

local files = fs.list("/")
for i=1, #files do
    if string.starts(files[i], "0") then
        -- directory
        if fs.exists(fs.combine(files[i], "startup.lua")) then
            discovered[tablelength(discovered)+1] = string.sub(files[i], 2, -1)
        end
    end
end

local function selection()
    local selected = false

    local curselected = 1

    while not selected do
        local event, key = os.pullEvent("key_up")
        term.clear()

        term.setCursorPos(1, curselected)
        local name = keys.getName(key) or "unknown key"

        if name == "enter" then
            selected = true
        end
        term.clear()
    end
end

pcall(selection)
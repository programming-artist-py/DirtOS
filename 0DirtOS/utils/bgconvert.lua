local bgfile = {}

function bgfile.loadBGfile(path)
    if not fs.exists(path) then
        error("File not found: " .. path)
    end

    local f = fs.open(path, "r")
    local content = f.readAll()
    f.close()

    -- Wrap content in curly braces so it becomes a proper table
    content = "return {" .. content .. "}"

    local bgTable = load(content)()  -- execute string as Lua code
    return bgTable
end

function bgfile.saveBGFile(path, bgTable)
    local f = fs.open(path, "w")
    if not f then
        error("Cannot open file for writing: " .. path)
    end

    for y = 1, #bgTable do
        local row = bgTable[y]
        f.write("{")
        for x = 1, #row do
            f.write(tostring(row[x]))
            if x < #row then
                f.write(",")
            end
        end
        f.write("}")
        if y < #bgTable then
            f.write(",\n")
        end
    end

    f.close()
end

return bgfile
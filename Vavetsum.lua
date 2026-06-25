if game:GetService("CoreGui"):FindFirstChild("TsumCleanGui") then
    game:GetService("CoreGui").TsumCleanGui:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "TsumCleanGui"
Gui.Parent = game:GetService("CoreGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 220, 0, 260)
Frame.Position = UDim2.new(0.1, 0, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true 
Frame.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Title.Text = "  TSUM - Russian ESP"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

local ESP_Objects = {}
local Config = { Master = false, Legendary = false, Epic = false, Rare = false, Common = false }

-- Простой и быстрый словарь для перевода названий шмоток на лету
local translationDictionary = {
    ["hoodie"] = "Худи", ["t-shirt"] = "Футболка", ["shirt"] = "Рубашка",
    ["pants"] = "Штаны", ["jeans"] = "Джинсы", ["cap"] = "Кепка",
    ["hat"] = "Шляпа", ["shoes"] = "Обувь", ["sneakers"] = "Кроссовки",
    ["jacket"] = "Куртка", ["coat"] = "Пальто", ["black"] = "Черный",
    ["white"] = "Белый", ["red"] = "Красный", ["blue"] = "Синий",
    ["green"] = "Зеленый", ["yellow"] = "Желтый", ["pink"] = "Розовый",
    ["purple"] = "Фиолетовый", ["gold"] = "Золотой", ["bag"] = "Сумка",
    ["glasses"] = "Очки", ["mask"] = "Маска", ["hair"] = "Волосы"
}

local function translateToRussian(engText)
    local clean = string.lower(engText)
    -- Убираем из названия упоминания редкостей, оставляем только имя шмотки
    clean = clean:gsub("legendary", ""):gsub("epic", ""):gsub("rare", ""):gsub("common", ""):gsub("leg", "")
    clean = clean:gsub("%[", ""):gsub("%]", ""):gsub("%(", ""):gsub("%)", ""):gsub("%-", ""):gsub("_", " ")
    
    -- Убираем лишние пробелы
    clean = clean:match("^%s*(.-)%s*$")
    
    if clean == "" or clean == " " then return "Одежда" end
    
    -- Переводим слова по словарю
    for eng, rus in pairs(translationDictionary) do
        clean = clean:gsub(eng, rus)
    end
    
    -- Делаем первую букву заглавной
    return clean:sub(1,1):upper() .. clean:sub(2)
end

local function getRarityDetails(name)
    local l = string.lower(name)
    -- Жестко отсекаем части тела игроков и манекенов, чтобы не было бага со скриншота
    if string.find(l, "arm") or string.find(l, "leg") and not string.find(l, "legend") then return nil end
    if string.find(l, "torso") or string.find(l, "head") or string.find(l, "humanoid") then return nil end

    if string.find(l, "legend") or string.find(l, "легенд") then 
        return "Legendary", Color3.fromRGB(255, 215, 0), "[ЛЕГЕНДАРНОЕ]" 
    end
    if string.find(l, "epic") or string.find(l, "эпик") then 
        return "Epic", Color3.fromRGB(160, 32, 240), "[ЭПИЧЕСКОЕ]" 
    end
    if string.find(l, "rare") or string.find(l, "редк") then 
        return "Rare", Color3.fromRGB(0, 191, 255), "[РЕДКОЕ]" 
    end
    if string.find(l, "common") or string.find(l, "обыч") then 
        return "Common", Color3.fromRGB(200, 200, 200), "[ОБЫЧНОЕ]" 
    end
    
    return nil
end

local function updateESP()
    for _, item in pairs(ESP_Objects) do
        if item.Gui then
            item.Gui.Enabled = (Config.Master and Config[item.Rarity])
        end
    end
end

local function scan()
    local players = game:GetService("Players")
    
    for _, obj in pairs(workspace:GetDescendants()) do
        -- ЗАЩИТА: Скрипт полностью игнорирует игроков, их персонажей и инвентари
        local isPlayerStuff = false
        for _, p in pairs(players:GetPlayers()) do
            if p.Character and obj:IsDescendantOf(p.Character) then
                isPlayerStuff = true
                break
            end
        end
        
        if not isPlayerStuff and obj:IsA("BasePart") and obj.Name ~= "" then
            local rarity, color, prefix = getRarityDetails(obj.Name)
            
            -- Если это не часть тела манекена, а реальный эвент/стенд с вещью
            if rarity and not ESP_Objects[obj] then
                local russianName = translateToRussian(obj.Name)
                
                local bGui = Instance.new("BillboardGui")
                bGui.AlwaysOnTop = true -- Видно через любые стены и текстуры издалека!
                bGui.Size = UDim2.new(0, 180, 0, 45)
                bGui.StudsOffset = Vector3.new(0, 4, 0) -- Высоко над стендом
                bGui.Adornee = obj
                bGui.Enabled = false
                
                local txt = Instance.new("TextLabel")
                txt.Parent = bGui
                txt.Size = UDim2.new(1, 0, 1, 0)
                txt.BackgroundTransparency = 1
                txt.Text = prefix .. "\n" .. russianName -- Сверху редкость, снизу имя на русском
                txt.TextColor3 = color
                txt.TextStrokeTransparency = 0
                txt.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                txt.Font = Enum.Font.SourceSansBold
                txt.TextSize = 14
                txt.TextScaled = true
                
                bGui.Parent = obj
                ESP_Objects[obj] = {Gui = bGui, Rarity = rarity}
            end
        end
    end
    updateESP()
end

-- Создание интерфейса меню
local buttonY = 40
local function createToggle(name, configKey, btnColor)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 200, 0, 32)
    btn.Position = UDim2.new(0, 10, 0, buttonY)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.Text = name .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 13
    btn.Parent = Frame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn

    btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        if Config[configKey] then
            btn.BackgroundColor3 = btnColor
            btn.Text = name .. ": ON"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            btn.Text = name .. ": OFF"
            btn.TextColor3 = Color3.fromRGB(200, 200, 200)
        end
        updateESP()
    end)
    buttonY = buttonY + 36
end

createToggle("Master Switch", "Master", Color3.fromRGB(0, 150, 0))
createToggle("Легендарное (Yellow)", "Legendary", Color3.fromRGB(215, 165, 0))
createToggle("Эпическое (Purple)", "Epic", Color3.fromRGB(130, 30, 180))
createToggle("Редкое (Blue)", "Rare", Color3.fromRGB(0, 130, 200))
createToggle("Обычное (White)", "Common", Color3.fromRGB(120, 120, 120))

task.spawn(function()
    while true do
        scan()
        task.wait(4.0) -- Оптимальный интервал, чтобы мобилка не фризила
    end
end)

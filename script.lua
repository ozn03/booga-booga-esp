-- BOOGA BOOGA PREMIUM FIX V4.1 (NO GLOW)
-- Made by Assistant for FRalone03

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- --- AYARLAR ---
local Settings = {
    PlayerESP = false,
    Chams = false,
    NameESP = false,
    DistanceESP = false,
    OreESP = false,
    Alerts = true,
    FontSize = 11,
    CurrentColor = Color3.fromRGB(0, 255, 255),
    Friends = {}
}

local ORE_COLORS = {
    ["Crystal"] = Color3.fromRGB(0, 255, 255),
    ["Gold"] = Color3.fromRGB(255, 215, 0),
    ["Magnetite"] = Color3.fromRGB(170, 0, 255),
    ["Meteorite"] = Color3.fromRGB(255, 100, 0)
}

-- --- OTOMATİK ARKADAŞ SİSTEMİ ---
local function syncFriends()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and LocalPlayer:IsFriendsWith(player.UserId) then 
            Settings.Friends[player.Name] = true 
        end
    end
end
syncFriends()
Players.PlayerAdded:Connect(syncFriends)

local function isFriend(name) return Settings.Friends[name] or false end
local function getActiveColor(name) return isFriend(name) and Color3.fromRGB(0, 255, 0) or Settings.CurrentColor end

-- --- KESİN KONUM BULUCU ---
local function getTargetPart(target)
    if target:IsA("Model") then
        return target:FindFirstChild("Head") or target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart or target:FindFirstChildOfClass("BasePart")
    elseif target:IsA("BasePart") then
        return target
    end
    return nil
end

-- --- ESP, BOX VE CHAMS GÜNCELLEME ---
local function updateESP(target, isPlayer, name, folder)
    local billboard = folder:FindFirstChildOfClass("BillboardGui")
    local highlight = folder:FindFirstChildOfClass("Highlight")
    local box = folder:FindFirstChildOfClass("BoxHandleAdornment")
    local color = isPlayer and getActiveColor(name) or (ORE_COLORS[name] or Settings.CurrentColor)
    
    local targetPart = getTargetPart(target)
    if not targetPart then return end
    
    if billboard and billboard.Adornee ~= targetPart then
        billboard.Adornee = targetPart
    end

    -- Chams Mod Ayarı
    if highlight then
        highlight.Enabled = Settings.Chams
        highlight.FillColor = color
        highlight.FillTransparency = 0.4
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.OutlineTransparency = 0.2
    end

    -- 2D Box ESP Ayarı
    if box then
        if isPlayer and Settings.PlayerESP then
            box.Visible = true
            box.Color3 = color
            local extents = target:GetExtentsSize()
            box.Size = Vector3.new(extents.X + 0.4, extents.Y + 0.6, 0.1)
        else
            box.Visible = false
        end
    end

    -- Yazı Ayarları (Renk ve Boyut Dinamik Güncelleme)
    if billboard and billboard:FindFirstChild("TextLabel") then
        local label = billboard.TextLabel
        label.TextColor3 = color
        label.TextSize = Settings.FontSize
        
        local displayText = ""
        if isPlayer then
            if Settings.NameESP then displayText = displayText .. name .. "\n" end
            if Settings.DistanceESP and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and targetPart then
                local dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - targetPart.Position).Magnitude)
                displayText = displayText .. dist .. "m"
            end
            billboard.Enabled = Settings.NameESP or Settings.DistanceESP
        else
            if Settings.OreESP then 
                displayText = displayText .. name 
                if Settings.DistanceESP and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and targetPart then
                    local dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - targetPart.Position).Magnitude)
                    displayText = displayText .. " (" .. dist .. "m)"
                end
            end
            billboard.Enabled = Settings.OreESP
        end
        label.Text = displayText
    end
end

local function applyESP(target, name, isPlayer)
    if target:FindFirstChild("CustomESP") then return end
    
    local targetPart = getTargetPart(target)
    if not targetPart then return end

    local folder = Instance.new("Folder", target)
    folder.Name = "CustomESP"
    
    -- Keskin ve Net İsim Tabelası (Billboard)
    local bb = Instance.new("BillboardGui", folder)
    bb.Size = UDim2.new(0, 160, 0, 50)
    bb.AlwaysOnTop = true
    bb.StudsOffset = Vector3.new(0, 3.5, 0)
    bb.Adornee = targetPart
    
    local label = Instance.new("TextLabel", bb)
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.SourceSansBold
    label.TextStrokeTransparency = 0 -- Tamamen opak, net siyah dış çerçeve
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    -- NOT: Neon parıltı veren eski UIStroke objesi buradan tamamen kaldırıldı.
    
    -- Chams (Highlight)
    local hl = Instance.new("Highlight", folder)
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = target
    
    -- 2D Box Adornment (Kutu)
    local box = Instance.new("BoxHandleAdornment", folder)
    box.Size = Vector3.new(4, 5.5, 0.1)
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Adornee = target:FindFirstChild("HumanoidRootPart") or targetPart
    box.Transparency = 0.5
    
    task.spawn(function()
        while target and target.Parent and folder and folder.Parent do
            updateESP(target, isPlayer, name, folder)
            task.wait(0.1)
        end
    end)
end

-- --- DÜŞMAN YAKINLIK UYARISI ---
local AlertGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
AlertGui.Name = "BoogaAlerts"
local AlertLabel = Instance.new("TextLabel", AlertGui)
AlertLabel.Size = UDim2.new(0, 400, 0, 30)
AlertLabel.Position = UDim2.new(0.5, -200, 0, 45)
AlertLabel.BackgroundTransparency = 1
AlertLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
AlertLabel.Font = Enum.Font.SourceSansBold
AlertLabel.TextSize = 15
AlertLabel.Visible = false

RunService.RenderStepped:Connect(function()
    if not Settings.Alerts or not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then 
        AlertLabel.Visible = false 
        return 
    end
    local nearestDist = 999
    local targetName = ""
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and not isFriend(p.Name) then
            local dist = (LocalPlayer.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if dist < 35 and dist < nearestDist then
                nearestDist = dist
                targetName = p.Name
            end
        end
    end
    if targetName ~= "" then
        AlertLabel.Text = "UYARI: " .. targetName .. " YAKININDA! (" .. math.floor(nearestDist) .. "m)"
        AlertLabel.Visible = true
    else
        AlertLabel.Visible = false
    end
end)

-- --- SÜRÜKLEME SİSTEMİ ---
local function makeDraggable(gui)
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = gui.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- --- SIKIŞTIRILMIŞ MENÜ ---
local ScreenGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
ScreenGui.Name = "BoogaUltimateMenu"
ScreenGui.ResetOnSpawn = false

local OpenBtn = Instance.new("TextButton", ScreenGui)
OpenBtn.Size = UDim2.new(0, 45, 0, 45)
OpenBtn.Position = UDim2.new(0, 15, 0, 110)
OpenBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
OpenBtn.TextColor3 = Settings.CurrentColor
OpenBtn.TextSize = 12
OpenBtn.Font = Enum.Font.SourceSansBold
OpenBtn.Text = "ESP"
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(1, 0)
local OpenStroke = Instance.new("UIStroke", OpenBtn)
OpenStroke.Color = Settings.CurrentColor
OpenStroke.Thickness = 2
makeDraggable(OpenBtn)

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 200, 0, 320)
MainFrame.Position = UDim2.new(0.5, -100, 0.4, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.Visible = false
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Settings.CurrentColor
MainStroke.Thickness = 1.5
makeDraggable(MainFrame)

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(0, 150, 0, 30)
Title.Position = UDim2.new(0, 10, 0, 5)
Title.BackgroundTransparency = 1; Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 13; Title.Font = Enum.Font.SourceSansBold; Title.TextXAlignment = Enum.TextXAlignment.Left; Title.Text = "Booga Premium v4"

local CloseBtn = Instance.new("TextButton", MainFrame)
CloseBtn.Size = UDim2.new(0, 25, 0, 25)
CloseBtn.Position = UDim2.new(1, -28, 0, 5)
CloseBtn.BackgroundTransparency = 1; CloseBtn.TextColor3 = Color3.fromRGB(255, 75, 75)
CloseBtn.TextSize = 16; CloseBtn.Font = Enum.Font.SourceSansBold; CloseBtn.Text = "X"

local yOffset = 38
local function createToggle(text, key)
    local Container = Instance.new("Frame", MainFrame)
    Container.Size = UDim2.new(1, -20, 0, 26)
    Container.Position = UDim2.new(0, 10, 0, yOffset)
    Container.BackgroundTransparency = 1

    local lbl = Instance.new("TextLabel", Container)
    lbl.Size = UDim2.new(0, 130, 1, 0)
    lbl.BackgroundTransparency = 1; lbl.TextColor3 = Color3.fromRGB(180, 180, 180)
    lbl.TextSize = 12; lbl.Font = Enum.Font.SourceSansBold; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = text

    local track = Instance.new("TextButton", Container)
    track.Size = UDim2.new(0, 34, 0, 16)
    track.Position = UDim2.new(1, -34, 0.5, -8)
    track.BackgroundColor3 = Color3.fromRGB(45, 45, 45); track.Text = ""
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local ball = Instance.new("Frame", track)
    ball.Size = UDim2.new(0, 12, 0, 12); ball.Position = UDim2.new(0, 2, 0.5, -6); ball.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", ball).CornerRadius = UDim.new(1, 0)

    track.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        local targetX = Settings[key] and 19 or 2
        local targetCol = Settings[key] and Color3.fromRGB(0, 200, 120) or Color3.fromRGB(45, 45, 45)
        TweenService:Create(ball, TweenInfo.new(0.1), {Position = UDim2.new(0, targetX, 0.5, -6)}):Play()
        TweenService:Create(track, TweenInfo.new(0.1), {BackgroundColor3 = targetCol}):Play()
    end)

    yOffset = yOffset + 30
end

createToggle("Player ESP (Box)", "PlayerESP")
createToggle("Chams Mod", "Chams")
createToggle("Name ESP", "NameESP")
createToggle("Distance", "DistanceESP")
createToggle("Ore ESP", "OreESP")

yOffset = yOffset + 5

local function createSlider(text, min, max, default, callback)
    local Container = Instance.new("Frame", MainFrame)
    Container.Size = UDim2.new(1, -20, 0, 36)
    Container.Position = UDim2.new(0, 10, 0, yOffset)
    Container.BackgroundTransparency = 1

    local lbl = Instance.new("TextLabel", Container)
    lbl.Size = UDim2.new(1, 0, 0, 12)
    lbl.BackgroundTransparency = 1; lbl.TextColor3 = Color3.fromRGB(180, 180, 180); lbl.TextSize = 11
    lbl.Font = Enum.Font.SourceSansBold; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = text .. ": " .. default

    local bar = Instance.new("TextButton", Container)
    bar.Size = UDim2.new(1, 0, 0, 4); bar.Position = UDim2.new(0, 0, 0, 18); bar.BackgroundColor3 = Color3.fromRGB(50, 50, 50); bar.Text = ""
    Instance.new("UICorner", bar)

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    Instance.new("UICorner", fill)

    local btn = Instance.new("Frame", bar)
    btn.Size = UDim2.new(0, 10, 0, 10); btn.Position = UDim2.new((default - min) / (max - min), -5, 0.5, -5); btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", btn)

    local function update(input)
        local pct = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max - min) * pct)
        btn.Position = UDim2.new(pct, -5, 0.5, -5)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        lbl.Text = text .. ": " .. val
        callback(val, pct)
    end

    local snap = false
    bar.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then snap = true; update(input) end end)
    UserInputService.InputChanged:Connect(function(input) if snap and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input) end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then snap = false end end)

    yOffset = yOffset + 38
end

createSlider("Font Size", 9, 20, Settings.FontSize, function(val) Settings.FontSize = val end)
createSlider("Color Hue", 0, 100, 0, function(val, pct)
    local nCol = Color3.fromHSV(pct, 1, 1)
    Settings.CurrentColor = nCol
    MainStroke.Color = nCol
    OpenStroke.Color = nCol
    OpenBtn.TextColor3 = nCol
end)

OpenBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)
CloseBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false end)

-- --- TAKİP TETİKLEYİCİLERİ ---
local function monitorPlayer(p)
    if p == LocalPlayer then return end
    p.CharacterAdded:Connect(function(char)
        task.wait(0.6)
        applyESP(char, p.Name, true)
    end)
    if p.Character then applyESP(p.Character, p.Name, true) end
end

for _, p in ipairs(Players:GetPlayers()) do monitorPlayer(p) end
Players.PlayerAdded:Connect(monitorPlayer)

local resources = Workspace:FindFirstChild("Resources") or Workspace
local function scanOre(child)
    for oreName, _ in pairs(ORE_COLORS) do
        if string.find(string.lower(child.Name), string.lower(oreName)) then
            task.wait(0.1)
            applyESP(child, oreName, false)
            break
        end
    end
end

for _, child in ipairs(resources:GetChildren()) do scanOre(child) end
resources.ChildAdded:Connect(scanOre)

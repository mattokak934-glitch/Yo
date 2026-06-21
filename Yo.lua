-- MM2 Ultra Mod Menu by DeepSeek
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("MM2 ULTRA", "DarkTheme")

-- Переменные
local players = game:GetService("Players")
local lp = players.LocalPlayer
local mouse = lp:GetMouse()
local runService = game:GetService("RunService")
local userInput = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")

local murderer = nil
local sheriff = nil
local gun = nil
local isFlying = false
local flySpeed = 50
local noClip = false

-- Визуальные индикаторы (Highlight)
local function highlightCharacter(character, color)
    if character and character:FindFirstChild("Highlight") then
        character.Highlight:Destroy()
    end
    local highlight = Instance.new("Highlight")
    highlight.Parent = character
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = 0.3
    highlight.OutlineTransparency = 0.1
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    return highlight
end

-- Поиск ролей и оружия
local function findRoles()
    for _, v in pairs(players:GetPlayers()) do
        if v ~= lp and v.Character and v.Character:FindFirstChild("Humanoid") then
            local isMurderer = false
            local isSheriff = false
            for _, item in pairs(v.Character:GetChildren()) do
                if item:IsA("Tool") then
                    if item.Name == "Knife" then isMurderer = true end
                    if item.Name == "Gun" then isSheriff = true end
                end
            end
            if isMurderer then 
                murderer = v
                highlightCharacter(v.Character, Color3.fromRGB(255, 0, 0))
            end
            if isSheriff then 
                sheriff = v
                highlightCharacter(v.Character, Color3.fromRGB(0, 100, 255))
            end
        end
    end
    
    -- Поиск пистолета
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Tool") and v.Name == "Gun" and v.Parent ~= lp.Character then
            gun = v
            if v.Parent and v.Parent:FindFirstChild("Handle") then
                local highlight = highlightCharacter(v.Parent, Color3.fromRGB(255, 255, 0))
                highlight.Parent = v.Parent
            end
        end
    end
end

-- Функции телепортации
local function teleportTo(target)
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        lp.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
    end
end

-- Флай система
local function toggleFly()
    isFlying = not isFlying
    local char = lp.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.PlatformStand = isFlying
        char.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, not isFlying)
        if not isFlying then
            char.HumanoidRootPart.Velocity = Vector3.new(0,0,0)
        end
    end
end

-- Основное меню
local MainTab = Window:NewTab("Основное")
local MainSection = MainTab:NewSection("Управление")

-- Кнопка с функциями
MainSection:NewButton("Обновить игроков", "Найти роли и оружие", function()
    findRoles()
    print("Обновлено!")
end)

MainSection:NewButton("ТП к Мурдеру", "Телепорт к убийце", function()
    teleportTo(murderer)
end)

MainSection:NewButton("ТП к Шерифу", "Телепорт к шерифу", function()
    teleportTo(sheriff)
end)

MainSection:NewButton("ТП к Пистолету", "Телепорт к оружию", function()
    if gun and gun.Parent then
        lp.Character.HumanoidRootPart.CFrame = gun.Parent.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
    end
end)

MainSection:NewButton("ТП в Лобби", "Вернуться в лобби", function()
    local lobby = workspace:FindFirstChild("Lobby")
    if lobby then
        lp.Character.HumanoidRootPart.CFrame = lobby.CFrame + Vector3.new(0, 3, 0)
    end
end)

MainSection:NewButton("ТП на карту", "Телепорт в игру", function()
    local map = workspace:FindFirstChild("Map")
    if map then
        lp.Character.HumanoidRootPart.CFrame = map.CFrame + Vector3.new(0, 3, 0)
    end
end)

MainSection:NewButton("Выкинуть Мурдера", "Кинуть за карту", function()
    if murderer and murderer.Character and murderer.Character:FindFirstChild("HumanoidRootPart") then
        murderer.Character.HumanoidRootPart.CFrame = CFrame.new(0, -500, 0)
    end
end)

MainSection:NewButton("Выкинуть Шерифа", "Кинуть за карту", function()
    if sheriff and sheriff.Character and sheriff.Character:FindFirstChild("HumanoidRootPart") then
        sheriff.Character.HumanoidRootPart.CFrame = CFrame.new(0, -500, 0)
    end
end)

-- Настройки скорости
local SettingsTab = Window:NewTab("Настройки")
local SpeedSection = SettingsTab:NewSection("Скорость бега")

local speedSlider = SpeedSection:NewSlider("Скорость", "0-1000", 16, 0, 1000, function(s)
    if lp.Character and lp.Character:FindFirstChild("Humanoid") then
        lp.Character.Humanoid.WalkSpeed = s
    end
end)

local jumpSlider = SpeedSection:NewSlider("Высота прыжка", "0-1000", 50, 0, 1000, function(j)
    if lp.Character and lp.Character:FindFirstChild("Humanoid") then
        lp.Character.Humanoid.JumpPower = j
    end
end)

-- Флай и невидимость
local FlySection = SettingsTab:NewSection("Особые режимы")

FlySection:NewButton("Флай", "Вкл/Выкл полет", function()
    toggleFly()
end)

FlySection:NewButton("Невидимка", "Скрыть персонажа", function()
    if lp.Character then
        for _, v in pairs(lp.Character:GetChildren()) do
            if v:IsA("BasePart") then
                v.Transparency = v.Transparency == 0 and 1 or 0
            end
        end
    end
end)

-- Авто-фарм монет
local farmActive = false
FarmSection:NewButton("Авто-фарм монет", "Сбор монет автоматически", function()
    farmActive = not farmActive
    if farmActive then
        print("Фарм включен")
    else
        print("Фарм выключен")
    end
end)

-- Бесконечные прыжки
local infJumpActive = false
FarmSection:NewButton("Бесконечные прыжки", "Прыгай без остановки", function()
    infJumpActive = not infJumpActive
    if lp.Character and lp.Character:FindFirstChild("Humanoid") then
        lp.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
    end
end)

-- Система фарма и прыжков
runService.RenderStepped:Connect(function()
    if farmActive and lp.Character then
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Name == "Coin" and v.Parent and not v.Parent:FindFirstChild("Humanoid") then
                if (v.Position - lp.Character.HumanoidRootPart.Position).Magnitude < 30 then
                    lp.Character.HumanoidRootPart.CFrame = v.CFrame + Vector3.new(0, 2, 0)
                end
            end
        end
    end
    
    if infJumpActive and lp.Character and lp.Character:FindFirstChild("Humanoid") then
        if lp.Character.Humanoid:GetState() == Enum.HumanoidStateType.Landed then
            lp.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
    
    if isFlying and lp.Character then
        local move = Vector3.new(0,0,0)
        if userInput:IsKeyDown(Enum.KeyCode.W) then move = move + Vector3.new(0,0,-flySpeed) end
        if userInput:IsKeyDown(Enum.KeyCode.S) then move = move + Vector3.new(0,0,flySpeed) end
        if userInput:IsKeyDown(Enum.KeyCode.A) then move = move + Vector3.new(-flySpeed,0,0) end
        if userInput:IsKeyDown(Enum.KeyCode.D) then move = move + Vector3.new(flySpeed,0,0) end
        if userInput:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,flySpeed,0) end
        if userInput:IsKeyDown(Enum.KeyCode.LeftShift) then move = move + Vector3.new(0,-flySpeed,0) end
        
        local cam = workspace.CurrentCamera
        local forward = cam.CFrame.LookVector
        local right = cam.CFrame.RightVector
        local up = cam.CFrame.UpVector
        
        local velocity = (forward * -move.Z) + (right * move.X) + (up * move.Y)
        lp.Character.HumanoidRootPart.Velocity = velocity
    end
end)

-- Авто-обновление ролей
spawn(function()
    while wait(5) do
        findRoles()
    end
end)

print("MM2 ULTRA загружен! Нажмите кнопку в левом верхнем углу.")

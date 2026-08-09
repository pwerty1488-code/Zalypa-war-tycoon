-- War Tycoon Rage Menu [Right Shift]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Створення GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WTRageMenu"
ScreenGui.Parent = game.CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 190, 0, 180)
MainFrame.Position = UDim2.new(0.02, 0, 0.1, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "War Tycoon RAGE [RShift]"
Title.TextColor3 = Color3.fromRGB(255, 60, 60)
Title.TextSize = 12
Title.Font = Enum.Font.SourceSansBold
Title.Parent = MainFrame

-- Функція для швидкого створення кнопок
local function createButton(text, posy)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 30)
    btn.Position = UDim2.new(0.05, 0, 0, posy)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.Text = text .. ": Викл"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.SourceSans
    btn.Parent = MainFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn
    return btn
end

local AimBtn = createButton("Rage Aimbot", 35)
local FlyBtn = createButton("Fly (Політ)", 70)
local GunBtn = createButton("Rage RPG/Weapons", 105)
local EspBtn = createButton("ESP (Гравці)", 140)

-- Стани читів
local aimEnabled = false
local flyEnabled = false
local gunModsEnabled = false
local espEnabled = false

-- 1. ЛОГІКА RAGE AIMBOT (Наведення на найближчого ворога)
AimBtn.MouseButton1Click:Connect(function()
    aimEnabled = not aimEnabled
    AimBtn.Text = "Rage Aimbot: " .. (aimEnabled and "Вкл" or "Выкл")
    AimBtn.BackgroundColor3 = aimEnabled and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(45, 45, 45)
end)

RunService.RenderStepped:Connect(function()
    if aimEnabled then
        local target = nil
        local maxDist = math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                -- Перевірка чи гравець не в твоїй команді (якщо в грі є команди)
                if p.Team ~= LocalPlayer.Team or LocalPlayer.Team == nil then
                    local hrp = p.Character.HumanoidRootPart
                    local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                    if onScreen then
                        local mouseDist = (Vector2.new(screenPos.X, screenPos.Y) - UserInputService:GetMouseLocation()).Magnitude
                        if mouseDist < maxDist then
                            maxDist = mouseDist
                            target = hrp
                        end
                    end
                end
            end
        end
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

-- 2. ЛОГІКА ПОЛЬОТУ (Fly)
FlyBtn.MouseButton1Click:Connect(function()
    flyEnabled = not flyEnabled
    FlyBtn.Text = "Fly (Політ): " .. (flyEnabled and "Вкл" or "Выкл")
    FlyBtn.BackgroundColor3 = flyEnabled and Color3.fromRGB(0, 120, 150) or Color3.fromRGB(45, 45, 45)
    
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local hrp = char.HumanoidRootPart
        if flyEnabled then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "RageFly"
            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bv.Velocity = Vector3.new(0, 0, 0)
            bv.Parent = hrp
        else
            if hrp:FindFirstChild("RageFly") then hrp.RageFly:Destroy() end
        end
    end
end)

-- Керування польотом через циклічне оновлення сили
RunService.Heartbeat:Connect(function()
    if flyEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LocalPlayer.Character.HumanoidRootPart
        local bv = hrp:FindFirstChild("RageFly")
        if bv then
            local moveDir = Vector3.new(0, 0, 0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0, 1, 0) end
            
            bv.Velocity = moveDir.Unit * 80 -- Швидкість польоту (можна збільшити)
            if moveDir == Vector3.new(0,0,0) then bv.Velocity = Vector3.new(0,0,0) end
        end
    end
end)

-- 3. ЛОГІКА МОДФІКАЦІЇ ЗБРОЇ (Насипати з РПГ)
GunBtn.MouseButton1Click:Connect(function()
    gunModsEnabled = not gunModsEnabled
    GunBtn.Text = "Rage RPG/Weapons: " .. (gunModsEnabled and "Вкл" or "Выкл")
    GunBtn.BackgroundColor3 = gunModsEnabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(45, 45, 45)
end)

-- Сканування інвентарю для прибирання віддачі та перезарядки
task.spawn(function()
    while task.wait(0.5) do
        if gunModsEnabled then
            pcall(function()
                -- Перевірка зброї в руках або інвентарі
                local tools = {}
                if LocalPlayer.Character then
                    for _, t in ipairs(LocalPlayer.Character:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end
                end
                if LocalPlayer:FindFirstChild("Backpack") then
                    for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end
                end
                
                for _, tool in ipairs(tools) do
                    -- Намагаємося залізти в налаштування конфігурації зброї всередині Tool
                    local ac = tool:FindFirstChild("ACS_Settings") or tool:FindFirstChild("Settings") or tool:FindFirstChild("Config")
                    if ac and ac:IsA("ModuleScript") then
                        local req = require(ac)
                        if type(req) == "table" then
                            if req.Recoil then req.Recoil = 0 end
                            if req.FireRate then req.FireRate = 0.01 end -- Максимальна швидкість стрільби
                            if req.Mode then req.Mode = "Auto" end -- Автоматичний режим для всього
                            if req.ReloadTime then req.ReloadTime = 0 end -- Миттєва перезарядка РПГ
                        end
                    end
                end
            end)
        end
    end
end)

-- 4. ПРОСТИЙ ESP
EspBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    EspBtn.Text = "ESP (Гравці): " .. (espEnabled and "Вкл" or "Выкл")
    EspBtn.BackgroundColor3 = espEnabled and Color3.fromRGB(130, 0, 130) or Color3.fromRGB(45, 45, 45)
end)

RunService.RenderStepped:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hl = p.Character:FindFirstChild("RageHighlight")
            if espEnabled and p.Character:FindFirstChild("HumanoidRootPart") then
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "RageHighlight"
                    hl.FillColor = Color3.fromRGB(255, 0, 0)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.Adornee = p.Character
                    hl.Parent = p.Character
                end
            else
                if hl then hl:Destroy() end
            end
        end
    end
end)

-- Сховати / показати меню на Right Shift
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

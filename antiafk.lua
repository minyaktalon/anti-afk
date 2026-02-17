local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer

local interval = 300 -- default 5 menit
local enabled = false
local antiAFKMode = false
local timeLeft = interval

-- ================= GUI =================
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 220)
frame.Position = UDim2.new(0.5, -140, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "Auto Click / Anti AFK"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.Parent = frame

-- Status
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 25)
statusLabel.Position = UDim2.new(0, 0, 0, 35)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: OFF"
statusLabel.TextColor3 = Color3.fromRGB(255,0,0)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextScaled = true
statusLabel.Parent = frame

-- Timer Display
local timerLabel = Instance.new("TextLabel")
timerLabel.Size = UDim2.new(1, 0, 0, 25)
timerLabel.Position = UDim2.new(0, 0, 0, 60)
timerLabel.BackgroundTransparency = 1
timerLabel.Text = "Timer: 300"
timerLabel.TextColor3 = Color3.fromRGB(200,200,200)
timerLabel.Font = Enum.Font.Gotham
timerLabel.TextScaled = true
timerLabel.Parent = frame

-- Mode Label
local modeLabel = Instance.new("TextLabel")
modeLabel.Size = UDim2.new(1, 0, 0, 25)
modeLabel.Position = UDim2.new(0, 0, 0, 85)
modeLabel.BackgroundTransparency = 1
modeLabel.Text = "Mode: Auto Click"
modeLabel.TextColor3 = Color3.fromRGB(0,170,255)
modeLabel.Font = Enum.Font.Gotham
modeLabel.TextScaled = true
modeLabel.Parent = frame

-- Input Box (Menit)
local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(0.6, 0, 0, 30)
inputBox.Position = UDim2.new(0.05, 0, 0, 115)
inputBox.PlaceholderText = "Masukkan menit (contoh: 5)"
inputBox.Text = ""
inputBox.BackgroundColor3 = Color3.fromRGB(45,45,45)
inputBox.TextColor3 = Color3.new(1,1,1)
inputBox.Font = Enum.Font.Gotham
inputBox.TextScaled = true
inputBox.Parent = frame
Instance.new("UICorner", inputBox)

-- Set Timer Button
local setButton = Instance.new("TextButton")
setButton.Size = UDim2.new(0.3, 0, 0, 30)
setButton.Position = UDim2.new(0.68, 0, 0, 115)
setButton.Text = "SET"
setButton.BackgroundColor3 = Color3.fromRGB(60,60,60)
setButton.TextColor3 = Color3.new(1,1,1)
setButton.Font = Enum.Font.GothamBold
setButton.TextScaled = true
setButton.Parent = frame
Instance.new("UICorner", setButton)

-- Toggle Button
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0.45, 0, 0, 30)
toggleButton.Position = UDim2.new(0.05, 0, 1, -40)
toggleButton.Text = "ON / OFF"
toggleButton.BackgroundColor3 = Color3.fromRGB(50,50,50)
toggleButton.TextColor3 = Color3.new(1,1,1)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextScaled = true
toggleButton.Parent = frame
Instance.new("UICorner", toggleButton)

-- Mode Button
local modeButton = Instance.new("TextButton")
modeButton.Size = UDim2.new(0.45, 0, 0, 30)
modeButton.Position = UDim2.new(0.5, 0, 1, -40)
modeButton.Text = "Ganti Mode"
modeButton.BackgroundColor3 = Color3.fromRGB(50,50,50)
modeButton.TextColor3 = Color3.new(1,1,1)
modeButton.Font = Enum.Font.GothamBold
modeButton.TextScaled = true
modeButton.Parent = frame
Instance.new("UICorner", modeButton)

-- ================= BUTTON LOGIC =================

-- Set Timer
setButton.MouseButton1Click:Connect(function()
    local minutes = tonumber(inputBox.Text)
    if minutes and minutes > 0 then
        interval = math.floor(minutes * 60)
        timeLeft = interval
        print("Timer diatur ke", minutes, "menit")
    else
        print("Masukkan angka menit yang valid!")
    end
end)

-- Toggle ON/OFF
toggleButton.MouseButton1Click:Connect(function()
    enabled = not enabled
    timeLeft = interval
    statusLabel.Text = "Status: " .. (enabled and "ON" or "OFF")
    statusLabel.TextColor3 = enabled and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
end)

-- Ganti Mode
modeButton.MouseButton1Click:Connect(function()
    antiAFKMode = not antiAFKMode
    modeLabel.Text = "Mode: " .. (antiAFKMode and "Anti AFK Kamera" or "Auto Click")
end)

-- ================= LOOP =================
task.spawn(function()
    while true do
        if enabled then
            timerLabel.Text = "Timer: " .. timeLeft
            
            if timeLeft <= 0 then
                if antiAFKMode then
                    local cam = workspace.CurrentCamera
                    if cam then
                        cam.CFrame = cam.CFrame * CFrame.Angles(0, math.rad(1), 0)
                    end
                else
                    VirtualUser:Button1Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                    task.wait(0.1)
                    VirtualUser:Button1Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                end
                
                timeLeft = interval
            else
                timeLeft -= 1
            end
        end
        
        task.wait(1)
    end
end)

-- Extra Anti Idle
player.Idled:Connect(function()
    if enabled then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

-- POWERS NATURAL FISICS v3
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

local guiParent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local old = guiParent:FindFirstChild("PowersNaturalFisics")
if old then old:Destroy() end

-- Ampliar el radio de simulación: así tu cliente controla bloques lejanos
-- y su movimiento se replica a los demás jugadores
local function boostSimulation()
	pcall(function()
		if sethiddenproperty then
			sethiddenproperty(player, "SimulationRadius", math.huge)
			sethiddenproperty(player, "MaxSimulationRadius", math.huge)
		end
	end)
end
boostSimulation()

----------------------------------------------------------------
-- ESTADO
----------------------------------------------------------------
local active = false
local power = 50
local controlled = {}
local connection
local rescanTimer = 0

----------------------------------------------------------------
-- GUI
----------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "PowersNaturalFisics"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 250)
frame.Position = UDim2.new(0.5, -140, 0.35, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(0, 200, 255)
stroke.Thickness = 2

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 10, 0, 4)
title.BackgroundTransparency = 1
title.Text = "POWERS NATURAL FISICS"
title.TextColor3 = Color3.fromRGB(0, 220, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local attractBtn = Instance.new("TextButton")
attractBtn.Size = UDim2.new(1, -30, 0, 46)
attractBtn.Position = UDim2.new(0, 15, 0, 48)
attractBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 220)
attractBtn.Text = "Atraer bloques"
attractBtn.TextColor3 = Color3.new(1, 1, 1)
attractBtn.Font = Enum.Font.GothamBold
attractBtn.TextSize = 18
attractBtn.Parent = frame
Instance.new("UICorner", attractBtn).CornerRadius = UDim.new(0, 10)

local unanchorBtn = Instance.new("TextButton")
unanchorBtn.Size = UDim2.new(1, -30, 0, 46)
unanchorBtn.Position = UDim2.new(0, 15, 0, 104)
unanchorBtn.BackgroundColor3 = Color3.fromRGB(230, 140, 20)
unanchorBtn.Text = "Desanclar bloques"
unanchorBtn.TextColor3 = Color3.new(1, 1, 1)
unanchorBtn.Font = Enum.Font.GothamBold
unanchorBtn.TextSize = 18
unanchorBtn.Parent = frame
Instance.new("UICorner", unanchorBtn).CornerRadius = UDim.new(0, 10)

local powerLabel = Instance.new("TextLabel")
powerLabel.Size = UDim2.new(1, -30, 0, 24)
powerLabel.Position = UDim2.new(0, 15, 0, 164)
powerLabel.BackgroundTransparency = 1
powerLabel.Text = "Potencia: 50%"
powerLabel.TextColor3 = Color3.new(1, 1, 1)
powerLabel.Font = Enum.Font.GothamBold
powerLabel.TextSize = 15
powerLabel.TextXAlignment = Enum.TextXAlignment.Left
powerLabel.Parent = frame

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, -30, 0, 14)
bar.Position = UDim2.new(0, 15, 0, 196)
bar.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
bar.BorderSizePixel = 0
bar.Parent = frame
Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0.5, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
fill.BorderSizePixel = 0
fill.Parent = bar
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local knob = Instance.new("Frame")
knob.Size = UDim2.new(0, 22, 0, 22)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Position = UDim2.new(0.5, 0, 0.5, 0)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.BorderSizePixel = 0
knob.Parent = bar
Instance.new("UICorner", knob).CornerRadius = UDim.new(1,

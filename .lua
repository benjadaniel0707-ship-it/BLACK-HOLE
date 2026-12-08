local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local AssetService = game:GetService("AssetService")

local lp = Players.LocalPlayer

-- Lista de Emotes (Nombre en el botón y su ID de catálogo)
local EmotesList = {
	{Name = "Quad Punch", Id = 94235564114426},
	{Name = "Raiden Punch Loop", Id = 115203580644128},
	{Name = "Weiland Punch", Id = 130039654202566},
	{Name = "Kickboxing Emote", Id = 105872229257735},
	{Name = "Punching Boxing", Id = 76710893141393},
	{Name = "Punching Bag", Id = 124156828662955},
	{Name = "Luffy Gatling V3", Id = 97595934454918},
	{Name = "Drop Kick", Id = 132101801631355},
	{Name = "Deltarune Tenna Kick", Id = 111434734435321}
}

-- Lista de Packs de Animaciones (Bundles)
local PacksList = {
	{Name = "Pack: Fighter", BundleId = 200575855514325},
	{Name = "Pack: Street Fighter", BundleId = 69741434336769},
	{Name = "Pack: Fighter Anim", BundleId = 128509543354949}
}

-- ==========================================
-- CREACIÓN DE LA INTERFAZ (GUI)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CombatAndFlingGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = lp:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.05, 0, 0.25, 0)
MainFrame.Size = UDim2.new(0, 220, 0, 340)
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(255, 255, 255)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

-- Barra Superior (Título y Minimizar)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 10)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.Size = UDim2.new(0.7, 0, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "Fling & Animaciones"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local MinButton = Instance.new("TextButton")
MinButton.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
MinButton.Position = UDim2.new(1, -32, 0.5, -12)
MinButton.Size = UDim2.new(0, 24, 0, 24)
MinButton.Font = Enum.Font.GothamBold
MinButton.Text = "-"
MinButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinButton.TextSize = 16
MinButton.Parent = TopBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinButton

-- Contenedor Desplazable (ScrollingFrame)
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Name = "ScrollFrame"
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.Position = UDim2.new(0, 8, 0, 44)
ScrollFrame.Size = UDim2.new(1, -16, 1, -52)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(150, 150, 150)
ScrollFrame.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 6)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = ScrollFrame

-- Función auxiliar para crear etiquetas de sección
local function createSectionTitle(text, order)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 22)
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = Color3.fromRGB(170, 170, 190)
	label.TextSize = 12
	label.LayoutOrder = order
	label.Parent = ScrollFrame
end

-- Función auxiliar para crear botones
local function createButton(text, color, order)
	local btn = Instance.new("TextButton")
	btn.BackgroundColor3 = color
	btn.Size = UDim2.new(1, -6, 0, 32)
	btn.Font = Enum.Font.GothamSemibold
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 13
	btn.LayoutOrder = order
	btn.Parent = ScrollFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = btn

	return btn
end

-- ==========================================
-- SECCIÓN 1: TOUCH FLING
-- ==========================================
createSectionTitle("--- MODO FLING ---", 1)
local FlingButton = createButton("Touch Fling: OFF", Color3.fromRGB(180, 45, 45), 2)

local hiddenfling = false
local movel = 0.1

FlingButton.MouseButton1Click:Connect(function()
	hiddenfling = not hiddenfling
	if hiddenfling then
		FlingButton.Text = "Touch Fling: ON"
		FlingButton.BackgroundColor3 = Color3.fromRGB(45, 170, 75)
	else
		FlingButton.Text = "Touch Fling: OFF"
		FlingButton.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
	end
end)

RunService.Heartbeat:Connect(function()
	if not hiddenfling then return end
	local character = lp.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if hrp then
		local vel = hrp.AssemblyLinearVelocity
		hrp.AssemblyLinearVelocity = vel * 10000 + Vector3.new(0, 10000, 0)
		RunService.RenderStepped:Wait()
		if hrp and hrp.Parent then hrp.AssemblyLinearVelocity = vel end
		RunService.Stepped:Wait()
		if hrp and hrp.Parent then
			hrp.AssemblyLinearVelocity = vel + Vector3.new(0, movel, 0)
			movel = -movel
		end
	end
end)

-- ==========================================
-- SECCIÓN 2: EMOTES DE COMBATE
-- ==========================================
createSectionTitle("--- EMOTES / GOLPES ---", 3)

local currentActiveEmoteBtn = nil
local currentEmoteName = nil

local function stopCurrentEmote()
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
			track:Stop()
		end
	end
	if currentActiveEmoteBtn then
		currentActiveEmoteBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 175)
		currentActiveEmoteBtn = nil
		currentEmoteName = nil
	end
end

for i, emoteData in ipairs(EmotesList) do
	local btn = createButton(emoteData.Name, Color3.fromRGB(45, 95, 175), 3 + i)
	
	btn.MouseButton1Click:Connect(function()
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end

		-- Si presionas el mismo botón activo, lo detiene
		if currentActiveEmoteBtn == btn then
			stopCurrentEmote()
			return
		end

		stopCurrentEmote()
		
		-- Cargar y reproducir el Emote desde el catálogo
		local success, err = pcall(function()
			local desc = hum:GetAppliedDescription()
			desc:AddEmote(emoteData.Name, emoteData.Id)
			hum:ApplyDescription(desc)
			hum:PlayEmote(emoteData.Name)
		end)

		if success then
			btn.BackgroundColor3 = Color3.fromRGB(35, 150, 110)
			currentActiveEmoteBtn = btn
			currentEmoteName = emoteData.Name
		else
			warn("No se pudo cargar el emote: " .. tostring(err))
		end
	end)
end

-- ==========================================
-- SECCIÓN 3: PACKS DE ANIMACIONES (BUNDLES)
-- ==========================================
createSectionTitle("--- PACKS DE ANIMACIÓN ---", 20)

local currentActivePackBtn = nil

for i, packData in ipairs(PacksList) do
	local btn = createButton(packData.Name, Color3.fromRGB(115, 55, 165), 20 + i)
	
	btn.MouseButton1Click:Connect(function()
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end

		btn.Text = "Cargando..."
		
		task.spawn(function()
			local success, bundleDetails = pcall(function()
				return AssetService:GetBundleDetailsAsync(packData.BundleId)
			end)

			if success and bundleDetails and bundleDetails.Items then
				local desc = hum:GetAppliedDescription()
				
				-- Extraer todas las animaciones del bundle (Walk, Run, Idle, Jump, etc.)
				for _, item in ipairs(bundleDetails.Items) do
					if item.Type == "Asset" then
						local nameLower = string.lower(item.Name)
						if string.find(nameLower, "idle") then desc.IdleAnimation = item.Id
						elseif string.find(nameLower, "walk") then desc.WalkAnimation = item.Id
						elseif string.find(nameLower, "run") then desc.RunAnimation = item.Id
						elseif string.find(nameLower, "jump") then desc.JumpAnimation = item.Id
						elseif string.find(nameLower, "fall") then desc.FallAnimation = item.Id
						elseif string.find(nameLower, "climb") then desc.ClimbAnimation = item.Id
						elseif string.find(nameLower, "swim") then desc.SwimAnimation = item.Id
						end
					end
				end

				hum:ApplyDescription(desc)
				
				if currentActivePackBtn then
					currentActivePackBtn.BackgroundColor3 = Color3.fromRGB(115, 55, 165)
				end
				btn.BackgroundColor3 = Color3.fromRGB(35, 150, 110)
				currentActivePackBtn = btn
			else
				warn("Error al cargar el Bundle ID: " .. tostring(packData.BundleId))
			end
			
			btn.Text = packData.Name
		end)
	end)
end

-- ==========================================
-- SISTEMA DE ARRASTRE Y MINIMIZADO
-- ==========================================
local minimized = false
MinButton.MouseButton1Click:Connect(function()
	minimized = not minimized
	ScrollFrame.Visible = not minimized
	if minimized then
		MainFrame.Size = UDim2.new(0, 220, 0, 38)
		MinButton.Text = "+"
	else
		MainFrame.Size = UDim2.new(0, 220, 0, 340)
		MinButton.Text = "-"
	end
end)

local dragging, dragInput, dragStart, startPos

TopBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

TopBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

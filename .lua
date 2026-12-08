local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local AssetService = game:GetService("AssetService")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- Listas de IDs del Catálogo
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

local PacksList = {
	{Name = "Pack: Fighter", BundleId = 200575855514325},
	{Name = "Pack: Street Fighter", BundleId = 69741434336769},
	{Name = "Pack: Fighter Anim", BundleId = 128509543354949}
}

-- ==========================================
-- INTERFAZ GRÁFICA (GUI)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UltimateAdminMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = lp:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.04, 0, 0.2, 0)
MainFrame.Size = UDim2.new(0, 240, 0, 390)
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(110, 110, 255)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

-- Barra Superior
local TopBar = Instance.new("Frame")
TopBar.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 10)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.Size = UDim2.new(0.75, 0, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "Menú de Poderes & Anim"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local MinButton = Instance.new("TextButton")
MinButton.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
MinButton.Position = UDim2.new(1, -32, 0.5, -12)
MinButton.Size = UDim2.new(0, 24, 0, 24)
MinButton.Font = Enum.Font.GothamBold
MinButton.Text = "-"
MinButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinButton.TextSize = 16
MinButton.Parent = TopBar
Instance.new("UICorner", MinButton).CornerRadius = UDim.new(0, 6)

-- Contenedor con Scroll
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.Position = UDim2.new(0, 8, 0, 44)
ScrollFrame.Size = UDim2.new(1, -16, 1, -52)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 6)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = ScrollFrame

local function createSectionTitle(text, order)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 22)
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = Color3.fromRGB(160, 170, 210)
	label.TextSize = 12
	label.LayoutOrder = order
	label.Parent = ScrollFrame
end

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
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	return btn
end

-- ==========================================
-- 1. PODERES: FLING, FLY & BLACK HOLE
-- ==========================================
createSectionTitle("--- PODERES ESPECIALES ---", 1)

-- BOTÓN TOUCH FLING
local FlingButton = createButton("Touch Fling: OFF", Color3.fromRGB(170, 45, 45), 2)
local hiddenfling = false
local movel = 0.1

FlingButton.MouseButton1Click:Connect(function()
	hiddenfling = not hiddenfling
	FlingButton.Text = hiddenfling and "Touch Fling: ON" or "Touch Fling: OFF"
	FlingButton.BackgroundColor3 = hiddenfling and Color3.fromRGB(45, 170, 75) or Color3.fromRGB(170, 45, 45)
end)

RunService.Heartbeat:Connect(function()
	if not hiddenfling then return end
	local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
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

-- BOTÓN FLY (VOLAR LIBREMENTE)
local FlyButton = createButton("Fly (Volar): OFF", Color3.fromRGB(170, 45, 45), 3)
local flying = false
local flySpeed = 60
local bodyGyro, bodyVelocity

local function toggleFly()
	flying = not flying
	FlyButton.Text = flying and "Fly (Volar): ON" or "Fly (Volar): OFF"
	FlyButton.BackgroundColor3 = flying and Color3.fromRGB(45, 170, 75) or Color3.fromRGB(170, 45, 45)

	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if flying and hrp and hum then
		hum.PlatformStand = true
		bodyGyro = Instance.new("BodyGyro")
		bodyGyro.P = 9e4
		bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		bodyGyro.CFrame = hrp.CFrame
		bodyGyro.Parent = hrp

		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Velocity = Vector3.zero
		bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		bodyVelocity.Parent = hrp
	else
		if hum then hum.PlatformStand = false end
		if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
		if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
	end
end

FlyButton.MouseButton1Click:Connect(toggleFly)

RunService.RenderStepped:Connect(function()
	if not flying then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or not bodyGyro or not bodyVelocity then return end

	bodyGyro.CFrame = camera.CFrame
	local moveDir = Vector3.zero

	-- Movimiento horizontal (funciona en PC y Móvil)
	if hum.MoveDirection.Magnitude > 0 then
		local camLook = camera.CFrame.LookVector
		local camRight = camera.CFrame.RightVector
		local flatLook = Vector3.new(camLook.X, 0, camLook.Z).Unit
		local flatRight = Vector3.new(camRight.X, 0, camRight.Z).Unit
		
		local forwardAmount = hum.MoveDirection:Dot(flatLook)
		local rightAmount = hum.MoveDirection:Dot(flatRight)
		moveDir = (camLook * forwardAmount) + (camRight * rightAmount)
	end

	-- Subir y bajar en PC
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		moveDir = moveDir + Vector3.new(0, 1, 0)
	elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		moveDir = moveDir - Vector3.new(0, 1, 0)
	end

	if moveDir.Magnitude > 0 then
		bodyVelocity.Velocity = moveDir.Unit * flySpeed
	else
		bodyVelocity.Velocity = Vector3.zero
	end
end)

-- BOTÓN BLACK HOLE + BARRA DE DISTANCIA (AURA)
local BlackHoleButton = createButton("Black Hole Aura: OFF", Color3.fromRGB(170, 45, 45), 4)
local blackHoleActive = false
local auraRadius = 15 -- Distancia inicial
local orbitAngle = 0

-- Interfaz de la Barra Deslizante (Slider)
local SliderContainer = Instance.new("Frame")
SliderContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
SliderContainer.Size = UDim2.new(1, -6, 0, 44)
SliderContainer.LayoutOrder = 5
SliderContainer.Parent = ScrollFrame
Instance.new("UICorner", SliderContainer).CornerRadius = UDim.new(0, 6)

local RadiusLabel = Instance.new("TextLabel")
RadiusLabel.BackgroundTransparency = 1
RadiusLabel.Position = UDim2.new(0, 8, 0, 2)
RadiusLabel.Size = UDim2.new(1, -16, 0, 18)
RadiusLabel.Font = Enum.Font.Gotham
RadiusLabel.Text = "Distancia del Aura: 15 studs"
RadiusLabel.TextColor3 = Color3.fromRGB(220, 220, 255)
RadiusLabel.TextSize = 12
RadiusLabel.TextXAlignment = Enum.TextXAlignment.Left
RadiusLabel.Parent = SliderContainer

local SliderBar = Instance.new("Frame")
SliderBar.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
SliderBar.Position = UDim2.new(0, 10, 0, 26)
SliderBar.Size = UDim2.new(1, -20, 0, 8)
SliderBar.Parent = SliderContainer
Instance.new("UICorner", SliderBar).CornerRadius = UDim.new(1, 0)

local SliderFill = Instance.new("Frame")
SliderFill.BackgroundColor3 = Color3.fromRGB(110, 110, 255)
SliderFill.Size = UDim2.new(0.2, 0, 1, 0)
SliderFill.Parent = SliderBar
Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)

local draggingSlider = false
local function updateSlider(input)
	local pos = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
	SliderFill.Size = UDim2.new(pos, 0, 1, 0)
	auraRadius = math.floor(5 + (pos * 55)) -- Rango de 5 a 60 studs
	RadiusLabel.Text = "Distancia del Aura: " .. auraRadius .. " studs"
end

SliderBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = true
		updateSlider(input)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		updateSlider(input)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = false
	end
end)

BlackHoleButton.MouseButton1Click:Connect(function()
	blackHoleActive = not blackHoleActive
	BlackHoleButton.Text = blackHoleActive and "Black Hole Aura: ON" or "Black Hole Aura: OFF"
	BlackHoleButton.BackgroundColor3 = blackHoleActive and Color3.fromRGB(130, 50, 220) or Color3.fromRGB(170, 45, 45)
end)

-- Lógica física del Black Hole en órbita
RunService.Heartbeat:Connect(function(dt)
	if not blackHoleActive then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	orbitAngle = orbitAngle + (dt * 2.5) -- Velocidad de giro alrededor del jugador
	local unanchoredParts = {}

	-- Buscar objetos desanclados en todo el mapa
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") and not obj.Anchored and not obj:IsDescendantOf(char) then
			-- Ignorar piezas de otros jugadores
			local model = obj:FindFirstAncestorOfClass("Model")
			if not (model and Players:GetPlayerFromCharacter(model)) then
				table.insert(unanchoredParts, obj)
			end
		end
	end

	local total = #unanchoredParts
	if total == 0 then return end

	for i, part in ipairs(unanchoredParts) do
		part.CanCollide = false
		-- Distribuir objetos equitativamente en círculo alrededor del jugador
		local angle = orbitAngle + ((i / total) * math.pi * 2)
		local heightOffset = math.sin(orbitAngle * 2 + i) * 2 -- Efecto flotante vertical
		local targetPos = hrp.Position + Vector3.new(math.cos(angle) * auraRadius, heightOffset, math.sin(angle) * auraRadius)
		
		local direction = (targetPos - part.Position)
		part.AssemblyLinearVelocity = direction * 12
		part.AssemblyAngularVelocity = Vector3.new(5, 5, 5)
	end
end)

-- ==========================================
-- 2. CONTROL DE ANIMACIONES (ON / STOP)
-- ==========================================
createSectionTitle("--- CONTROL DE ANIMACIÓN ---", 10)

local StatusAnimLabel = Instance.new("TextLabel")
StatusAnimLabel.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
StatusAnimLabel.Size = UDim2.new(1, -6, 0, 24)
StatusAnimLabel.Font = Enum.Font.GothamBold
StatusAnimLabel.Text = "Estado: OFF (Sin animación)"
StatusAnimLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusAnimLabel.TextSize = 12
StatusAnimLabel.LayoutOrder = 11
StatusAnimLabel.Parent = ScrollFrame
Instance.new("UICorner", StatusAnimLabel).CornerRadius = UDim.new(0, 6)

local StopAnimButton = createButton("STOP ANIMACIÓN", Color3.fromRGB(200, 40, 40), 12)

local currentTrack = nil
local activeEmoteButton = nil
local activePackButton = nil
local originalAnimIds = {}

-- Guardar animaciones originales del script Animate
local function saveOriginalAnimations(char)
	local animate = char:FindFirstChild("Animate")
	if not animate or next(originalAnimIds) ~= nil then return end
	for _, folder in ipairs(animate:GetChildren()) do
		if folder:IsA("StringValue") then
			originalAnimIds[folder.Name] = {}
			for _, anim in ipairs(folder:GetChildren()) do
				if anim:IsA("Animation") then
					originalAnimIds[folder.Name][anim.Name] = anim.AnimationId
				end
			end
		end
	end
end

local function stopAllAnimations()
	if currentTrack then
		currentTrack:Stop()
		currentTrack:Destroy()
		currentTrack = nil
	end

	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
			if track.Priority == Enum.AnimationPriority.Action4 then
				track:Stop()
			end
		end
	end

	if activeEmoteButton then
		activeEmoteButton.BackgroundColor3 = Color3.fromRGB(45, 95, 175)
		activeEmoteButton = nil
	end

	StatusAnimLabel.Text = "Estado: OFF (Detenida)"
	StatusAnimLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
end

StopAnimButton.MouseButton1Click:Connect(function()
	stopAllAnimations()
	-- También restaurar el pack original si había uno activo
	local char = lp.Character
	local animate = char and char:FindFirstChild("Animate")
	if animate and next(originalAnimIds) ~= nil then
		for folderName, anims in pairs(originalAnimIds) do
			local folder = animate:FindFirstChild(folderName)
			if folder then
				for animName, id in pairs(anims) do
					local animObj = folder:FindFirstChild(animName)
					if animObj then animObj.AnimationId = id end
				end
			end
		end
	end
	if activePackButton then
		activePackButton.BackgroundColor3 = Color3.fromRGB(115, 55, 165)
		activePackButton = nil
	end
end)

-- ==========================================
-- 3. EMOTES / GOLPES INSTANTÁNEOS
-- ==========================================
createSectionTitle("--- GOLPES Y EMOTES ---", 15)

local cachedAnimations = {}

local function getRealAnimationFromAsset(assetId)
	if cachedAnimations[assetId] then
		return cachedAnimations[assetId]
	end
	
	local success, objects = pcall(function()
		return game:GetObjects("rbxassetid://" .. tostring(assetId))
	end)

	if success and objects and #objects > 0 then
		local rootObj = objects[1]
		if rootObj:IsA("Animation") then
			cachedAnimations[assetId] = rootObj
			return rootObj
		end
		local foundAnim = rootObj:FindFirstChildWhichIsA("Animation", true)
		if foundAnim then
			cachedAnimations[assetId] = foundAnim
			return foundAnim
		end
	end

	-- Fallback directo si ya es un ID de animación
	local fallbackAnim = Instance.new("Animation")
	fallbackAnim.AnimationId = "rbxassetid://" .. tostring(assetId)
	return fallbackAnim
end

for i, emoteData in ipairs(EmotesList) do
	local btn = createButton(emoteData.Name, Color3.fromRGB(45, 95, 175), 15 + i)
	
	btn.MouseButton1Click:Connect(function()
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if not animator then return end

		stopAllAnimations()

		local animObj = getRealAnimationFromAsset(emoteData.Id)
		if animObj then
			local ok, track = pcall(function()
				return animator:LoadAnimation(animObj)
			end)
			if ok and track then
				track.Priority = Enum.AnimationPriority.Action4
				track.Looped = true
				track:Play()
				currentTrack = track
				
				btn.BackgroundColor3 = Color3.fromRGB(40, 175, 90)
				activeEmoteButton = btn
				StatusAnimLabel.Text = "Estado: ON (" .. emoteData.Name .. ")"
				StatusAnimLabel.TextColor3 = Color3.fromRGB(100, 255, 130)
			end
		end
	end)
end

-- ==========================================
-- 4. PACKS DE ANIMACIÓN (BUNDLES)
-- ==========================================
createSectionTitle("--- PACKS DE ANIMACIÓN ---", 30)

for i, packData in ipairs(PacksList) do
	local btn = createButton(packData.Name, Color3.fromRGB(115, 55, 165), 30 + i)
	
	btn.MouseButton1Click:Connect(function()
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local animate = char and char:FindFirstChild("Animate")
		if not hum or not animate then return end

		saveOriginalAnimations(char)
		btn.Text = "Aplicando..."

		task.spawn(function()
			local success, bundleDetails = pcall(function()
				return AssetService:GetBundleDetailsAsync(packData.BundleId)
			end)

			if success and bundleDetails and bundleDetails.Items then
				for _, item in ipairs(bundleDetails.Items) do
					if item.Type == "Asset" then
						local animObj = getRealAnimationFromAsset(item.Id)
						if animObj then
							local nameLower = string.lower(item.Name)
							local targetFolder = nil
							if string.find(nameLower, "idle") then targetFolder = animate:FindFirstChild("idle")
							elseif string.find(nameLower, "walk") then targetFolder = animate:FindFirstChild("walk")
							elseif string.find(nameLower, "run") then targetFolder = animate:FindFirstChild("run")
							elseif string.find(nameLower, "jump") then targetFolder = animate:FindFirstChild("jump")
							elseif string.find(nameLower, "fall") then targetFolder = animate:FindFirstChild("fall")
							elseif string.find(nameLower, "climb") then targetFolder = animate:FindFirstChild("climb")
							elseif string.find(nameLower, "swim") then targetFolder = animate:FindFirstChild("swim")
							end

							if targetFolder then
								for _, child in ipairs(targetFolder:GetChildren()) do
									if child:IsA("Animation") then
										child.AnimationId = animObj.AnimationId
									end
								end
							end
						end
					end
				end

				-- Forzar reinicio de postura para que tome la nueva animación Idle al momento
				hum:ChangeState(Enum.HumanoidStateType.Landed)

				if activePackButton then
					activePackButton.BackgroundColor3 = Color3.fromRGB(115, 55, 165)
				end
				btn.BackgroundColor3 = Color3.fromRGB(40, 175, 90)
				activePackButton = btn
				StatusAnimLabel.Text = "Estado: ON (" .. packData.Name .. ")"
				StatusAnimLabel.TextColor3 = Color3.fromRGB(100, 255, 130)
			end
			btn.Text = packData.Name
		end)
	end)
end

-- ==========================================
-- ARRASTRE Y MINIMIZADO DEL MENÚ
-- ==========================================
local minimized = false
MinButton.MouseButton1Click:Connect(function()
	minimized = not minimized
	ScrollFrame.Visible = not minimized
	MainFrame.Size = minimized and UDim2.new(0, 240, 0, 38) or UDim2.new(0, 240, 0, 390)
	MinButton.Text = minimized and "+" or "-"
end)

local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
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

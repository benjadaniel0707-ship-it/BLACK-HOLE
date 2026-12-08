if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local AssetService = game:GetService("AssetService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local lp = Players.LocalPlayer
local playerGui = lp:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera

local FLY_SPEED = 60
local AURA_MIN, AURA_MAX = 5, 60
local AURA_RANGE_STUDS = 220
local MAX_PARTS = 300
local RESCAN_INTERVAL = 0.35
local SAVE_FILE = "VeniceAdmin_savedPlayers.json"

local WHITE = Color3.fromRGB(255, 255, 255)
local hasFileIO = typeof(writefile) == "function" and typeof(readfile) == "function"

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	camera = Workspace.CurrentCamera
end)

local oldGui = playerGui:FindFirstChild("UltimateAdminMenu")
if oldGui then oldGui:Destroy() end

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
-- INTERFAZ
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UltimateAdminMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = playerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Active = true
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.04, 0, 0.15, 0)
MainFrame.Size = UDim2.new(0, 240, 0, 400)
MainFrame.Parent = ScreenGui

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

corner(MainFrame, 10)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(110, 110, 255)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.Parent = MainFrame
corner(TopBar, 10)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.Size = UDim2.new(0.72, 0, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "Menú de Poderes & Anim"
TitleLabel.TextColor3 = WHITE
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local MinButton = Instance.new("TextButton")
MinButton.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
MinButton.Position = UDim2.new(1, -34, 0.5, -12)
MinButton.Size = UDim2.new(0, 26, 0, 26)
MinButton.Font = Enum.Font.GothamBold
MinButton.Text = "-"
MinButton.TextColor3 = WHITE
MinButton.TextSize = 16
MinButton.Parent = TopBar
corner(MinButton, 6)

local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.Position = UDim2.new(0, 8, 0, 46)
ScrollFrame.Size = UDim2.new(1, -16, 1, -54)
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
	btn.Active = true
	btn.BackgroundColor3 = color
	btn.Size = UDim2.new(1, -6, 0, 36)
	btn.Font = Enum.Font.GothamSemibold
	btn.Text = text
	btn.TextColor3 = WHITE
	btn.TextSize = 13
	btn.LayoutOrder = order
	btn.Parent = ScrollFrame
	corner(btn, 6)
	return btn
end

-- ==========================================
-- ESTADO DE ANIMACIÓN
-- ==========================================
local StatusAnimLabel = Instance.new("TextLabel")
StatusAnimLabel.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
StatusAnimLabel.Size = UDim2.new(1, -6, 0, 26)
StatusAnimLabel.Font = Enum.Font.GothamBold
StatusAnimLabel.Text = "Estado: OFF (Sin animación)"
StatusAnimLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusAnimLabel.TextSize = 12
StatusAnimLabel.LayoutOrder = 11
StatusAnimLabel.Parent = ScrollFrame
corner(StatusAnimLabel, 6)

local function setStatus(text, color)
	StatusAnimLabel.Text = text
	StatusAnimLabel.TextColor3 = color
end

local currentTrack = nil
local activeEmoteButton = nil
local activePackButton = nil
local originalCache = {}

local function saveOriginalAnimations(char)
	if originalCache[char] then return end
	local animate = char:FindFirstChild("Animate")
	if not animate then return end
	local data = {}
	for _, folder in ipairs(animate:GetChildren()) do
		if folder:IsA("StringValue") then
			data[folder.Name] = {}
			for _, anim in ipairs(folder:GetChildren()) do
				if anim:IsA("Animation") then
					data[folder.Name][anim.Name] = anim.AnimationId
				end
			end
		end
	end
	originalCache[char] = data
end

local function restoreOriginalAnimations(char)
	local data = char and originalCache[char]
	local animate = char and char:FindFirstChild("Animate")
	if not data or not animate then return end
	for folderName, anims in pairs(data) do
		local folder = animate:FindFirstChild(folderName)
		if folder then
			for animName, id in pairs(anims) do
				local obj = folder:FindFirstChild(animName)
				if obj then obj.AnimationId = id end
			end
		end
	end
end

local function stopAllAnimations(restorePack)
	if currentTrack then
		pcall(function() currentTrack:Stop() end)
		currentTrack:Destroy()
		currentTrack = nil
	end

	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
			local p = track.Priority
			if p == Enum.AnimationPriority.Action or p == Enum.AnimationPriority.Action2
				or p == Enum.AnimationPriority.Action3 or p == Enum.AnimationPriority.Action4 then
				pcall(function() track:Stop() end)
			end
		end
	end

	if activeEmoteButton then
		activeEmoteButton.BackgroundColor3 = Color3.fromRGB(45, 95, 175)
		activeEmoteButton = nil
	end

	if restorePack then
		restoreOriginalAnimations(char)
		if activePackButton then
			activePackButton.BackgroundColor3 = Color3.fromRGB(115, 55, 165)
			activePackButton = nil
		end
	end

	setStatus("Estado: OFF (Detenida)", Color3.fromRGB(255, 100, 100))
end

-- ==========================================
-- PODERES: FLING (panel negro original)
-- ==========================================
createSectionTitle("--- PODERES ESPECIALES ---", 1)

local FlingPanel = Instance.new("Frame")
FlingPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
FlingPanel.BorderColor3 = WHITE
FlingPanel.BorderSizePixel = 2
FlingPanel.Size = UDim2.new(1, -6, 0, 96)
FlingPanel.LayoutOrder = 2
FlingPanel.Parent = ScrollFrame

local FlingTitle = Instance.new("TextLabel")
FlingTitle.BackgroundTransparency = 1
FlingTitle.Position = UDim2.new(0, 8, 0, 2)
FlingTitle.Size = UDim2.new(1, -16, 0, 34)
FlingTitle.Font = Enum.Font.SourceSans
FlingTitle.Text = "Touch Fling"
FlingTitle.TextColor3 = WHITE
FlingTitle.TextSize = 24
FlingTitle.TextXAlignment = Enum.TextXAlignment.Left
FlingTitle.Parent = FlingPanel

local FlingToggle = Instance.new("TextButton")
FlingToggle.Active = true
FlingToggle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
FlingToggle.BorderColor3 = WHITE
FlingToggle.BorderSizePixel = 2
FlingToggle.Position = UDim2.new(0, 8, 0, 46)
FlingToggle.Size = UDim2.new(1, -16, 0, 40)
FlingToggle.Font = Enum.Font.SourceSans
FlingToggle.Text = "OFF"
FlingToggle.TextColor3 = WHITE
FlingToggle.TextSize = 26
FlingToggle.Parent = FlingPanel

local hiddenfling = false

FlingToggle.MouseButton1Click:Connect(function()
	hiddenfling = not hiddenfling
	FlingToggle.Text = hiddenfling and "ON" or "OFF"
	FlingToggle.TextColor3 = hiddenfling and Color3.fromRGB(120, 255, 140) or WHITE
end)

task.spawn(function()
	local hrp, c, vel, movel = nil, nil, nil, 0.1

	while true do
		RunService.Heartbeat:Wait()
		if hiddenfling then
			while hiddenfling and not (c and c.Parent and hrp and hrp.Parent) do
				RunService.Heartbeat:Wait()
				c = lp.Character
				hrp = c and c:FindFirstChild("HumanoidRootPart")
			end

			if hiddenfling and hrp then
				vel = hrp.AssemblyLinearVelocity
				hrp.AssemblyLinearVelocity = vel * 10000 + Vector3.new(0, 10000, 0)
				RunService.RenderStepped:Wait()
				if c and c.Parent and hrp and hrp.Parent then
					hrp.AssemblyLinearVelocity = vel
				end
				RunService.Stepped:Wait()
				if c and c.Parent and hrp and hrp.Parent then
					hrp.AssemblyLinearVelocity = vel + Vector3.new(0, movel, 0)
					movel = movel * -1
				end
			end
		end
	end
end)

-- ==========================================
-- PODERES: FLY
-- ==========================================
local FlyButton = createButton("Fly (Volar): OFF", Color3.fromRGB(170, 45, 45), 3)
local flying = false
local bodyGyro, bodyVelocity
local flyUp, flyDown = false, false

local UpButton = createButton("▲ SUBIR (mantener)", Color3.fromRGB(55, 75, 130), 4)
local DownButton = createButton("▼ BAJAR (mantener)", Color3.fromRGB(55, 75, 130), 5)
UpButton.Visible = false
DownButton.Visible = false

local function bindHold(btn, setter)
	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			setter(true)
		end
	end)
	btn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			setter(false)
		end
	end)
	btn.MouseLeave:Connect(function() setter(false) end)
end

bindHold(UpButton, function(v) flyUp = v end)
bindHold(DownButton, function(v) flyDown = v end)

local function stopFly()
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
	if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
	if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
end

local function setFlying(state)
	if flying == state then return end
	flying = state
	FlyButton.Text = flying and "Fly (Volar): ON" or "Fly (Volar): OFF"
	FlyButton.BackgroundColor3 = flying and Color3.fromRGB(45, 170, 75) or Color3.fromRGB(170, 45, 45)
	UpButton.Visible = flying
	DownButton.Visible = flying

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
		stopFly()
		flyUp, flyDown = false, false
	end
end

FlyButton.MouseButton1Click:Connect(function()
	setFlying(not flying)
end)

RunService.RenderStepped:Connect(function()
	if not flying then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or not bodyGyro or not bodyVelocity then return end

	if camera then bodyGyro.CFrame = camera.CFrame end

	local moveDir = Vector3.zero

	if hum.MoveDirection.Magnitude > 0 and camera then
		local look = camera.CFrame.LookVector
		local right = camera.CFrame.RightVector
		moveDir = look * hum.MoveDirection:Dot(look) + right * hum.MoveDirection:Dot(right)
	end

	if flyUp then moveDir += Vector3.yAxis end
	if flyDown then moveDir -= Vector3.yAxis end

	if UserInputService.KeyboardEnabled then
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir -= Vector3.yAxis end
	end

	if moveDir.Magnitude > 0 then
		bodyVelocity.Velocity = moveDir.Unit * FLY_SPEED
	else
		bodyVelocity.Velocity = Vector3.zero
	end
end)

-- ==========================================
-- PODERES: BLACK HOLE + SLIDER
-- ==========================================
local BlackHoleButton = createButton("Black Hole Aura: OFF", Color3.fromRGB(170, 45, 45), 6)
local blackHoleOn = false
local auraRadius = 15
local orbitAngle = 0
local partCache = {}
local originalCollide = {}
local rescanTimer = 0

local SliderContainer = Instance.new("Frame")
SliderContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
SliderContainer.Size = UDim2.new(1, -6, 0, 52)
SliderContainer.LayoutOrder = 7
SliderContainer.Parent = ScrollFrame
corner(SliderContainer, 6)

local RadiusLabel = Instance.new("TextLabel")
RadiusLabel.BackgroundTransparency = 1
RadiusLabel.Position = UDim2.new(0, 8, 0, 2)
RadiusLabel.Size = UDim2.new(1, -16, 0, 20)
RadiusLabel.Font = Enum.Font.Gotham
RadiusLabel.Text = "Distancia del Aura: 15 studs"
RadiusLabel.TextColor3 = Color3.fromRGB(220, 220, 255)
RadiusLabel.TextSize = 12
RadiusLabel.TextXAlignment = Enum.TextXAlignment.Left
RadiusLabel.Parent = SliderContainer

local SliderBar = Instance.new("Frame")
SliderBar.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
SliderBar.Position = UDim2.new(0, 12, 0, 32)
SliderBar.Size = UDim2.new(1, -24, 0, 10)
SliderBar.Parent = SliderContainer
corner(SliderBar, 5)

local SliderFill = Instance.new("Frame")
SliderFill.BackgroundColor3 = Color3.fromRGB(110, 110, 255)
SliderFill.Size = UDim2.new(0.18, 0, 1, 0)
SliderFill.Parent = SliderBar
corner(SliderFill, 5)

local Knob = Instance.new("Frame")
Knob.AnchorPoint = Vector2.new(0.5, 0.5)
Knob.BackgroundColor3 = Color3.fromRGB(235, 235, 255)
Knob.Position = UDim2.new(0.18, 0, 0.5, 0)
Knob.Size = UDim2.fromOffset(18, 18)
Knob.Parent = SliderBar
corner(Knob, 9)

local draggingSlider = false

local function updateSlider(input)
	local x = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / math.max(SliderBar.AbsoluteSize.X, 1), 0, 1)
	SliderFill.Size = UDim2.new(x, 0, 1, 0)
	Knob.Position = UDim2.new(x, 0, 0.5, 0)
	auraRadius = math.floor(AURA_MIN + (x * (AURA_MAX - AURA_MIN)))
	RadiusLabel.Text = "Distancia del Aura: " .. auraRadius .. " studs"
end

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

SliderContainer.InputBegan:Connect(function(input)
	if isPointer(input) then
		draggingSlider = true
		ScrollFrame.ScrollingEnabled = false
		updateSlider(input)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		updateSlider(input)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if isPointer(input) then
		draggingSlider = false
		ScrollFrame.ScrollingEnabled = true
	end
end)

local function restoreCollisions()
	for part, value in pairs(originalCollide) do
		if part and part.Parent then
			pcall(function() part.CanCollide = value end)
		end
	end
	table.clear(originalCollide)
	partCache = {}
end

BlackHoleButton.MouseButton1Click:Connect(function()
	blackHoleOn = not blackHoleOn
	BlackHoleButton.Text = blackHoleOn and "Black Hole Aura: ON" or "Black Hole Aura: OFF"
	BlackHoleButton.BackgroundColor3 = blackHoleOn and Color3.fromRGB(130, 50, 220) or Color3.fromRGB(170, 45, 45)
	if not blackHoleOn then
		restoreCollisions()
	end
end)

local function refreshPartCache(origin)
	local list = {}
	if origin then
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if #list >= MAX_PARTS then break end
			if obj:IsA("BasePart") and not obj.Anchored then
				local model = obj:FindFirstAncestorOfClass("Model")
				local isPlayerChar = model and Players:GetPlayerFromCharacter(model)
				if not isPlayerChar and not obj:IsDescendantOf(lp.Character) then
					if (obj.Position - origin).Magnitude <= AURA_RANGE_STUDS then
						list[#list + 1] = obj
					end
				end
			end
		end
	end
	partCache = list
end

RunService.Heartbeat:Connect(function(dt)
	if not blackHoleOn then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	rescanTimer += dt
	if rescanTimer >= RESCAN_INTERVAL then
		rescanTimer = 0
		refreshPartCache(hrp.Position)
	end

	orbitAngle += dt * 2.5
	local total = #partCache
	if total == 0 then return end

	for i = total, 1, -1 do
		local part = partCache[i]
		if not part or not part.Parent then
			table.remove(partCache, i)
			continue
		end

		if originalCollide[part] == nil then
			originalCollide[part] = part.CanCollide
		end
		part.CanCollide = false

		local angle = orbitAngle + ((i / total) * math.pi * 2)
		local heightOffset = math.sin(orbitAngle * 2 + i) * 2
		local target = hrp.Position + Vector3.new(math.cos(angle) * auraRadius, heightOffset, math.sin(angle) * auraRadius)

		pcall(function()
			part.AssemblyLinearVelocity = (target - part.Position) * 12
			part.AssemblyAngularVelocity = Vector3.new(5, 5, 5)
		end)
	end
end)

-- ==========================================
-- CONTROL DE ANIMACIÓN
-- ==========================================
createSectionTitle("--- CONTROL DE ANIMACIÓN ---", 10)

local StopAnimButton = createButton("STOP ANIMACIÓN", Color3.fromRGB(200, 40, 40), 12)

StopAnimButton.MouseButton1Click:Connect(function()
	stopAllAnimations(true)
end)

-- ==========================================
-- EMOTES
-- ==========================================
createSectionTitle("--- GOLPES Y EMOTES ---", 15)

local animCache = {}

local function resolveAnimation(assetId)
	if animCache[assetId] then return animCache[assetId] end

	local ok, objects = pcall(function()
		return game:GetObjects("rbxassetid://" .. tostring(assetId))
	end)

	if ok and objects and #objects > 0 then
		local root = objects[1]
		if root:IsA("Animation") then
			animCache[assetId] = root
			return root
		end
		local found = root:FindFirstChildWhichIsA("Animation", true)
		if found then
			animCache[assetId] = found
			return found
		end
	end

	local fallback = Instance.new("Animation")
	fallback.AnimationId = "rbxassetid://" .. tostring(assetId)
	animCache[assetId] = fallback
	return fallback
end

for i, emote in ipairs(EmotesList) do
	local btn = createButton(emote.Name, Color3.fromRGB(45, 95, 175), 15 + i)

	btn.MouseButton1Click:Connect(function()
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if not animator then return end

		stopAllAnimations(false)

		local animObj = resolveAnimation(emote.Id)
		local ok, track = pcall(function()
			return animator:LoadAnimation(animObj)
		end)

		if ok and track then
			track.Priority = Enum.AnimationPriority.Action4
			track.Looped = true
			track:Play()
			currentTrack = track

			if activeEmoteButton then
				activeEmoteButton.BackgroundColor3 = Color3.fromRGB(45, 95, 175)
			end
			btn.BackgroundColor3 = Color3.fromRGB(40, 175, 90)
			activeEmoteButton = btn
			setStatus("Estado: ON (" .. emote.Name .. ")", Color3.fromRGB(100, 255, 130))
		end
	end)
end

-- ==========================================
-- PACKS
-- ==========================================
createSectionTitle("--- PACKS DE ANIMACIÓN ---", 30)

local folderMap = {
	idle = "idle", walk = "walk", run = "run", jump = "jump",
	fall = "fall", climb = "climb", swim = "swim"
}

for i, pack in ipairs(PacksList) do
	local btn = createButton(pack.Name, Color3.fromRGB(115, 55, 165), 30 + i)

	btn.MouseButton1Click:Connect(function()
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local animate = char and char:FindFirstChild("Animate")
		if not hum or not animate then
			setStatus("Estado: sin carpeta Animate", Color3.fromRGB(255, 170, 90))
			return
		end

		saveOriginalAnimations(char)
		btn.Text = "Aplicando..."

		task.spawn(function()
			local ok, details = pcall(function()
				return AssetService:GetBundleDetailsAsync(pack.BundleId)
			end)

			if ok and details and details.Items then
				for _, item in ipairs(details.Items) do
					if item.Type == "Asset" then
						local lower = string.lower(item.Name)
						local targetName = nil
						for key in pairs(folderMap) do
							if string.find(lower, key, 1, true) then
								targetName = key
								break
							end
						end

						if targetName then
							local folder = animate:FindFirstChild(targetName)
							if folder then
								local animObj = resolveAnimation(item.Id)
								for _, child in ipairs(folder:GetChildren()) do
									if child:IsA("Animation") then
										child.AnimationId = animObj.AnimationId
									end
								end
							end
						end
					end
				end

				pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)

				if activePackButton then
					activePackButton.BackgroundColor3 = Color3.fromRGB(115, 55, 165)
				end
				btn.BackgroundColor3 = Color3.fromRGB(40, 175, 90)
				activePackButton = btn
				setStatus("Estado: ON (" .. pack.Name .. ")", Color3.fromRGB(100, 255, 130))
			else
				setStatus("Estado: fallo al cargar pack", Color3.fromRGB(255, 170, 90))
			end

			btn.Text = pack.Name
		end)
	end)
end

-- ==========================================
-- JUGADORES: TP + GUARDADO
-- ==========================================
createSectionTitle("--- JUGADORES (TP) ---", 40)

local PlayerCountLabel = Instance.new("TextLabel")
PlayerCountLabel.BackgroundTransparency = 1
PlayerCountLabel.Size = UDim2.new(1, -6, 0, 18)
PlayerCountLabel.Font = Enum.Font.Gotham
PlayerCountLabel.Text = "Jugadores: 0"
PlayerCountLabel.TextColor3 = Color3.fromRGB(150, 160, 190)
PlayerCountLabel.TextSize = 11
PlayerCountLabel.TextXAlignment = Enum.TextXAlignment.Left
PlayerCountLabel.LayoutOrder = 41
PlayerCountLabel.Parent = ScrollFrame

local PlayerListHolder = Instance.new("Frame")
PlayerListHolder.BackgroundTransparency = 1
PlayerListHolder.Size = UDim2.new(1, -6, 0, 0)
PlayerListHolder.AutomaticSize = Enum.AutomaticSize.Y
PlayerListHolder.LayoutOrder = 42
PlayerListHolder.Parent = ScrollFrame

local PlayerListLayout = Instance.new("UIListLayout")
PlayerListLayout.Padding = UDim.new(0, 5)
PlayerListLayout.SortOrder = Enum.SortOrder.LayoutOrder
PlayerListLayout.Parent = PlayerListHolder

local SavedPlayers = {}

local function isSaved(name)
	for _, n in ipairs(SavedPlayers) do
		if n == name then return true end
	end
	return false
end

local function persistSaved()
	if not hasFileIO then return end
	pcall(function()
		writefile(SAVE_FILE, HttpService:JSONEncode(SavedPlayers))
	end)
end

local function loadSaved()
	if not hasFileIO then return end
	local ok, raw = pcall(function()
		if isfile and isfile(SAVE_FILE) then
			return readfile(SAVE_FILE)
		end
	end)
	if not ok or not raw or raw == "" then return end
	local ok2, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if ok2 and type(decoded) == "table" then
		for _, n in ipairs(decoded) do
			if type(n) == "string" and not isSaved(n) then
				SavedPlayers[#SavedPlayers + 1] = n
			end
		end
	end
end

local function toggleSaved(name)
	if isSaved(name) then
		for i = #SavedPlayers, 1, -1 do
			if SavedPlayers[i] == name then
				table.remove(SavedPlayers, i)
			end
		end
	else
		SavedPlayers[#SavedPlayers + 1] = name
	end
	persistSaved()
end

local rebuildPlayers
local rebuildSaved

local function teleportTo(player)
	if not player then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local tchar = player.Character
	local thrp = tchar and tchar:FindFirstChild("HumanoidRootPart")
	if not hrp or not thrp then
		setStatus("TP: objetivo sin personaje", Color3.fromRGB(255, 170, 90))
		return
	end
	if player == lp then return end

	setFlying(false)
	pcall(function()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		char:PivotTo(thrp.CFrame * CFrame.new(0, 0, 3))
		hrp.AssemblyLinearVelocity = Vector3.zero
	end)
	setStatus("TP → " .. player.Name, Color3.fromRGB(100, 255, 130))
end

local function createRow(holder, order, name, isLocal, online, onTp, onStar, starred)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 32)
	row.LayoutOrder = order
	row.Parent = holder

	local tp = Instance.new("TextButton")
	tp.Active = true
	tp.BackgroundColor3 = online
		and (isLocal and Color3.fromRGB(70, 70, 95) or Color3.fromRGB(45, 75, 130))
		or Color3.fromRGB(50, 50, 60)
	tp.Size = UDim2.new(1, -34, 1, 0)
	tp.Font = Enum.Font.GothamSemibold
	tp.Text = (isLocal and "• " or "→ ") .. name
	tp.TextColor3 = online and WHITE or Color3.fromRGB(150, 150, 160)
	tp.TextSize = 12
	tp.TextXAlignment = Enum.TextXAlignment.Left
	tp.Parent = row
	corner(tp, 6)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.Parent = tp

	tp.MouseButton1Click:Connect(function()
		onTp()
	end)

	local star = Instance.new("TextButton")
	star.Active = true
	star.AnchorPoint = Vector2.new(1, 0)
	star.BackgroundColor3 = starred and Color3.fromRGB(150, 120, 20) or Color3.fromRGB(45, 45, 55)
	star.Position = UDim2.new(1, 0, 0, 0)
	star.Size = UDim2.new(0, 30, 1, 0)
	star.Font = Enum.Font.GothamBold
	star.Text = starred and "★" or "☆"
	star.TextColor3 = starred and Color3.fromRGB(255, 230, 120) or Color3.fromRGB(200, 200, 210)
	star.TextSize = 16
	star.Parent = row
	corner(star, 6)

	star.MouseButton1Click:Connect(function()
		onStar()
	end)
end

rebuildPlayers = function()
	for _, child in ipairs(PlayerListHolder:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	local list = Players:GetPlayers()
	table.sort(list, function(a, b)
		if a == lp then return true end
		if b == lp then return false end
		return a.Name:lower() < b.Name:lower()
	end)

	PlayerCountLabel.Text = "Jugadores: " .. #list

	for index, plr in ipairs(list) do
		createRow(
			PlayerListHolder,
			index,
			plr.Name,
			plr == lp,
			true,
			function() teleportTo(plr) end,
			function()
				toggleSaved(plr.Name)
				rebuildPlayers()
				rebuildSaved()
			end,
			isSaved(plr.Name)
		)
	end
end

createSectionTitle("--- GUARDADOS ---", 50)

local SavedCountLabel = Instance.new("TextLabel")
SavedCountLabel.BackgroundTransparency = 1
SavedCountLabel.Size = UDim2.new(1, -6, 0, 18)
SavedCountLabel.Font = Enum.Font.Gotham
SavedCountLabel.Text = hasFileIO and "Guardados: 0 (persistente)" or "Guardados: 0 (solo sesión)"
SavedCountLabel.TextColor3 = Color3.fromRGB(150, 160, 190)
SavedCountLabel.TextSize = 11
SavedCountLabel.TextXAlignment = Enum.TextXAlignment.Left
SavedCountLabel.LayoutOrder = 51
SavedCountLabel.Parent = ScrollFrame

local SavedListHolder = Instance.new("Frame")
SavedListHolder.BackgroundTransparency = 1
SavedListHolder.Size = UDim2.new(1, -6, 0, 0)
SavedListHolder.AutomaticSize = Enum.AutomaticSize.Y
SavedListHolder.LayoutOrder = 52
SavedListHolder.Parent = ScrollFrame

local SavedListLayout = Instance.new("UIListLayout")
SavedListLayout.Padding = UDim.new(0, 5)
SavedListLayout.SortOrder = Enum.SortOrder.LayoutOrder
SavedListLayout.Parent = SavedListHolder

rebuildSaved = function()
	for _, child in ipairs(SavedListHolder:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	SavedCountLabel.Text = (hasFileIO and "Guardados: " or "Guardados: ") .. #SavedPlayers
		.. (hasFileIO and " (persistente)" or " (solo sesión)")

	if #SavedPlayers == 0 then
		local empty = Instance.new("TextLabel")
		empty.BackgroundTransparency = 1
		empty.Size = UDim2.new(1, 0, 0, 24)
		empty.Font = Enum.Font.Gotham
		empty.Text = "  Sin usuarios guardados"
		empty.TextColor3 = Color3.fromRGB(120, 125, 140)
		empty.TextSize = 11
		empty.TextXAlignment = Enum.TextXAlignment.Left
		empty.LayoutOrder = 1
		empty.Parent = SavedListHolder
		return
	end

	for index, name in ipairs(SavedPlayers) do
		local online = Players:FindFirstChild(name)
		createRow(
			SavedListHolder,
			index,
			name,
			false,
			online ~= nil,
			function()
				if online then
					teleportTo(online)
				else
					setStatus("TP: " .. name .. " no está en el servidor", Color3.fromRGB(255, 170, 90))
				end
			end,
			function()
				toggleSaved(name)
				rebuildSaved()
				rebuildPlayers()
			end,
			true
		)
	end
end

loadSaved()
rebuildPlayers()
rebuildSaved()

Players.PlayerAdded:Connect(function(plr)
	task.wait(0.6)
	if not plr.Parent then return end
	rebuildPlayers()
	rebuildSaved()
end)

Players.PlayerRemoving:Connect(function(plr)
	task.defer(function()
		rebuildPlayers()
		rebuildSaved()
	end)
end)

-- ==========================================
-- REAPARICIÓN
-- ==========================================
lp.CharacterAdded:Connect(function()
	flying = false
	flyUp, flyDown = false, false
	stopFly()
	FlyButton.Text = "Fly (Volar): OFF"
	FlyButton.BackgroundColor3 = Color3.fromRGB(170, 45, 45)
	UpButton.Visible = false
	DownButton.Visible = false
	currentTrack = nil
	setStatus("Estado: OFF (Respawn)", Color3.fromRGB(200, 200, 200))
end)

lp.CharacterRemoving:Connect(function(char)
	originalCache[char] = nil
end)

-- ==========================================
-- MINIMIZAR Y ARRASTRAR
-- ==========================================
local minimized = false
MinButton.MouseButton1Click:Connect(function()
	minimized = not minimized
	ScrollFrame.Visible = not minimized
	MainFrame.Size = minimized and UDim2.new(0, 240, 0, 40) or UDim2.new(0, 240, 0, 400)
	MinButton.Text = minimized and "+" or "-"
end)

local dragging, dragInput, dragStart, startPos

TopBar.InputBegan:Connect(function(input)
	if isPointer(input) then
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
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local newX = math.clamp(startPos.X.Offset + delta.X, 0, vp.X - MainFrame.AbsoluteSize.X)
		local newY = math.clamp(startPos.Y.Offset + delta.Y, 0, vp.Y - MainFrame.AbsoluteSize.Y)
		MainFrame.Position = UDim2.new(startPos.X.Scale, newX, startPos.Y.Scale, newY)
	end
end)

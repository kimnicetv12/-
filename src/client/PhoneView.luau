--!strict
-- The phone in the player's right hand: the 3D hand and phone drawn in front of the
-- camera, its screen, the flashlight, and the controls (keys on PC, taps on mobile).
-- The rules (what a press does) live in Shared/PhoneState; this file only shows them.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local PhoneState = require(ReplicatedStorage.Shared.PhoneState)

local V = Config.Viewmodel
local P = Config.Phone

local PhoneView = {}

-- the only two UI colours: the phone's own screen colours
local SCREEN_BG = Color3.fromRGB(12, 14, 18)
local SCREEN_FG = Color3.fromRGB(236, 236, 240)
local SCREEN_DIM = Color3.fromRGB(120, 124, 134)

local function localPart(parent: Instance, name: string, size: Vector3, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function corner(parent: Instance, radius: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = radius
	c.Parent = parent
end

local function text(parent: Instance, name: string, value: string, color: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamMedium
	t.Text = value
	t.TextScaled = true
	t.TextColor3 = color
	t.Parent = parent
	return t
end

local function smooth(x: number): number
	return x * x * (3 - 2 * x)
end

function PhoneView.start()
	local player = Players.LocalPlayer
	local camera = workspace.CurrentCamera
	local state = PhoneState.new()
	local keyboard = UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled
	local touch = UserInputService.TouchEnabled

	-- 3D parts ---------------------------------------------------------------------
	local folder = Instance.new("Folder")
	folder.Name = "LocalPhone"
	folder.Parent = workspace

	local phone = localPart(folder, "Phone", Vector3.new(V.PhoneWidth, V.PhoneHeight, V.PhoneThickness), Color3.fromRGB(20, 20, 22), Enum.Material.SmoothPlastic)
	local hand = localPart(folder, "Hand", Vector3.new(0.36, 0.42, 0.2), Color3.fromRGB(240, 200, 160), Enum.Material.SmoothPlastic)
	local arm = localPart(folder, "Arm", Vector3.new(0.34, 0.34, 1), Color3.fromRGB(240, 200, 160), Enum.Material.SmoothPlastic)

	local glow = Instance.new("PointLight")
	glow.Brightness = P.ScreenGlowBrightness
	glow.Range = P.ScreenGlowRange
	glow.Color = Color3.fromRGB(190, 200, 230)
	glow.Shadows = false
	glow.Enabled = false
	glow.Parent = phone

	local torch = localPart(folder, "Torch", Vector3.new(0.05, 0.05, 0.05), Color3.new(), Enum.Material.SmoothPlastic)
	torch.Transparency = 1
	local flashlight = Instance.new("SpotLight")
	flashlight.Face = Enum.NormalId.Front
	flashlight.Brightness = P.FlashlightBrightness
	flashlight.Range = P.FlashlightRange
	flashlight.Angle = P.FlashlightAngle
	flashlight.Shadows = true
	flashlight.Color = Color3.fromRGB(255, 248, 235)
	flashlight.Enabled = false
	flashlight.Parent = torch

	-- the arm and hand take the avatar's skin colour
	local function applyBodyColors(character: Model)
		local colors = character:WaitForChild("Body Colors", 5) :: BodyColors?
		if colors then
			arm.Color = colors.RightArmColor3
			hand.Color = colors.RightArmColor3
		end
	end
	if player.Character then
		task.spawn(applyBodyColors, player.Character)
	end
	player.CharacterAdded:Connect(applyBodyColors)

	-- phone screen -----------------------------------------------------------------
	local screen = Instance.new("SurfaceGui")
	screen.Name = "Screen"
	screen.Face = Enum.NormalId.Front -- the phone's front is turned towards the camera
	screen.CanvasSize = Vector2.new(230, 460)
	screen.LightInfluence = 0 -- a screen makes its own light
	screen.Brightness = 1.2
	screen.Enabled = false
	screen.Parent = phone

	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, -16, 1, -16)
	bg.Position = UDim2.fromOffset(8, 8)
	bg.BackgroundColor3 = SCREEN_BG
	bg.Parent = screen
	corner(bg, UDim.new(0, 22))

	local clock = text(bg, "Clock", "2:13", SCREEN_FG)
	clock.Size = UDim2.new(0.4, 0, 0, 22)
	clock.Position = UDim2.fromOffset(18, 12)
	clock.TextXAlignment = Enum.TextXAlignment.Left

	local batteryText = text(bg, "Battery", "100%", SCREEN_FG)
	batteryText.Size = UDim2.new(0.4, 0, 0, 22)
	batteryText.Position = UDim2.new(0.6, -18, 0, 12)
	batteryText.TextXAlignment = Enum.TextXAlignment.Right

	-- flashlight button: an outlined circle, filled while the light is on
	local lightButton = Instance.new("Frame")
	lightButton.Name = "LightButton"
	lightButton.AnchorPoint = Vector2.new(0.5, 0.5)
	lightButton.Position = UDim2.fromScale(0.5, 0.62)
	lightButton.Size = UDim2.fromOffset(96, 96)
	lightButton.BackgroundColor3 = SCREEN_FG
	lightButton.BackgroundTransparency = 1
	lightButton.Parent = bg
	corner(lightButton, UDim.new(0.5, 0))
	local ring = Instance.new("UIStroke")
	ring.Color = SCREEN_FG
	ring.Thickness = 4
	ring.Parent = lightButton

	if keyboard then
		local key = text(bg, "KeyHint", "R", SCREEN_DIM)
		key.AnchorPoint = Vector2.new(0.5, 0)
		key.Size = UDim2.fromOffset(60, 22)
		key.Position = UDim2.fromScale(0.5, 0.78)
	end

	local homeBar = Instance.new("Frame")
	homeBar.AnchorPoint = Vector2.new(0.5, 1)
	homeBar.Position = UDim2.new(0.5, 0, 1, -12)
	homeBar.Size = UDim2.fromOffset(90, 6)
	homeBar.BackgroundColor3 = SCREEN_FG
	homeBar.Parent = bg
	corner(homeBar, UDim.new(0.5, 0))

	-- 2D controls --------------------------------------------------------------------
	-- Invisible tap areas laid over the 3D phone every frame (mobile), and one key hint
	-- next to the lowered phone (PC). No other on-screen UI.
	local gui = Instance.new("ScreenGui")
	gui.Name = "PhoneControls"
	gui.IgnoreGuiInset = true -- so pixel positions match the camera's viewport
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local function tapArea(name: string): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.Text = ""
		b.BackgroundTransparency = 1
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Visible = touch
		b.Parent = gui
		return b
	end
	local raiseArea = tapArea("Raise") -- the peeking phone, while lowered
	local lightArea = tapArea("Light") -- the circle on the screen, while raised
	local lowerArea = tapArea("Lower") -- the home bar, while raised

	local raiseKey = Instance.new("TextLabel")
	raiseKey.Name = "RaiseKeyHint"
	raiseKey.BackgroundColor3 = SCREEN_BG
	raiseKey.BackgroundTransparency = 0.3
	raiseKey.TextColor3 = SCREEN_FG
	raiseKey.Font = Enum.Font.GothamMedium
	raiseKey.Text = "F"
	raiseKey.TextSize = 16
	raiseKey.Size = UDim2.fromOffset(26, 26)
	raiseKey.AnchorPoint = Vector2.new(0.5, 1)
	raiseKey.Visible = false
	raiseKey.Parent = gui
	corner(raiseKey, UDim.new(0, 6))

	-- actions --------------------------------------------------------------------------
	local function toggleRaised()
		PhoneState.toggleRaised(state)
	end
	local function pressLight()
		PhoneState.pressLight(state)
	end

	raiseArea.Activated:Connect(toggleRaised)
	lowerArea.Activated:Connect(toggleRaised)
	lightArea.Activated:Connect(pressLight)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.F then
			toggleRaised()
		elseif input.KeyCode == Enum.KeyCode.R or (input.UserInputType == Enum.UserInputType.MouseButton1 and not touch) then
			pressLight()
		end
	end)

	-- every frame ------------------------------------------------------------------------
	local raise = 0 -- 0 = lowered, 1 = raised
	local startTime = os.clock()

	RunService:BindToRenderStep("PhoneView", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local target = if state.raised then 1 else 0
		local step = dt / P.RaiseTime
		raise = if raise < target then math.min(target, raise + step) else math.max(target, raise - step)
		local t = smooth(raise)

		local size = camera.ViewportSize
		local camCF = camera.CFrame
		local vx = V.RaisedX * size.X
		local vy = (V.LoweredY + (V.RaisedY - V.LoweredY) * t) * size.Y

		-- phone: a fixed spot on screen, whatever the screen's shape
		local ray = camera:ViewportPointToRay(vx, vy)
		local pos = ray.Origin + ray.Direction * V.Depth
		local phoneCF = CFrame.new(pos) * camCF.Rotation * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(6), math.rad(10), math.rad(-4))
		phone.CFrame = phoneCF

		-- hand behind the lower half of the phone; arm runs off the bottom-right edge
		local handCF = phoneCF * CFrame.new(-0.04, -0.26, 0.12)
		hand.CFrame = handCF
		local elbowRay = camera:ViewportPointToRay(size.X * 1.05, size.Y * 1.6)
		local elbow = elbowRay.Origin + elbowRay.Direction * (V.Depth + 0.6)
		local armLength = (handCF.Position - elbow).Magnitude
		arm.Size = Vector3.new(0.34, 0.34, armLength)
		arm.CFrame = CFrame.lookAt((handCF.Position + elbow) / 2, handCF.Position)

		-- the flashlight shines from the phone, straight ahead of the camera
		torch.CFrame = CFrame.new(pos) * camCF.Rotation

		screen.Enabled = state.raised
		glow.Enabled = state.raised and t > 0.5
		flashlight.Enabled = state.light
		lightButton.BackgroundTransparency = if state.light then 0 else 1
		batteryText.Text = string.format("%d%%", math.ceil(state.battery))
		local minutes = 13 + math.floor((os.clock() - startTime) / 60)
		clock.Text = string.format("2:%02d", minutes % 60)

		-- tap areas follow the phone; its size on screen depends on the field of view
		local pixelH = V.PhoneHeight / (2 * V.Depth * math.tan(math.rad(camera.FieldOfView) / 2)) * size.Y
		local pixelW = pixelH * V.PhoneWidth / V.PhoneHeight
		local minTap = 48
		raiseArea.Visible = touch and not state.raised
		raiseArea.Position = UDim2.fromOffset(vx, size.Y - minTap / 2)
		raiseArea.Size = UDim2.fromOffset(math.max(pixelW * 1.4, minTap * 2), minTap)
		lightArea.Visible = touch and state.raised
		lightArea.Position = UDim2.fromOffset(vx, vy + pixelH * 0.12)
		lightArea.Size = UDim2.fromOffset(math.max(pixelW * 0.6, minTap), math.max(pixelW * 0.6, minTap))
		lowerArea.Visible = touch and state.raised
		lowerArea.Position = UDim2.fromOffset(vx, vy + pixelH * 0.42)
		lowerArea.Size = UDim2.fromOffset(math.max(pixelW * 0.8, minTap), minTap)

		raiseKey.Visible = keyboard and not state.raised and raise == 0
		raiseKey.Position = UDim2.fromOffset(vx, size.Y - 18)
	end)
end

return PhoneView

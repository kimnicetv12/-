--!strict
-- Builds one floor of the stairwell as a Model. The layout (top view, +Z is "front"):
--
--        front wall (window above ground)
--   +------------------------------+  z = +Depth/2
--   |        half landing          |
--   +---------------+--+-----------+  z = +Depth/2 - LandingDepth
--   | flight 2      |  | flight 1  |
--   | (going -Z,    |##| (going +Z,|   ## = centre wall
--   |  second half) |##|  first)   |
--   +---------------+--+-----------+  z = -Depth/2 + LandingDepth
--   |        floor landing         |
--   +-------------[door]-----------+  z = -Depth/2
--        back wall (door, floor number)
--     x = -Width/2              x = +Width/2
--
-- Every number comes from Config.Building; every floor is built the same way, so the
-- same index always produces the same floor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Floors = require(ReplicatedStorage.Shared.Floors)

local B = Config.Building

local Building = {}

-- Palette. Kept to a few colours on purpose: concrete, painted band, metal, door.
local COLORS = {
	concrete = Color3.fromRGB(158, 156, 150),
	stairs = Color3.fromRGB(132, 130, 125),
	band = Color3.fromRGB(88, 104, 96),
	metal = Color3.fromRGB(70, 72, 76),
	door = Color3.fromRGB(96, 84, 72),
	paint = Color3.fromRGB(214, 210, 196),
	glass = Color3.fromRGB(70, 88, 120),
	moon = Color3.fromRGB(150, 172, 214),
}

local function part(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or Enum.Material.Concrete
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function decor(p: Part): Part
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	return p
end

-- One flight of stairs from `top` to `bottom` (both points on the walking line, at the
-- flight's centre in X). Collision is one invisible ramp so walking is smooth; the
-- visible steps and the underside slab do not collide.
local function flight(model: Model, name: string, xCenter: number, top: Vector3, bottom: Vector3)
	local width = B.Width / 2 - 0.5
	local run = bottom - top
	local length = run.Magnitude
	local mid = (top + bottom) / 2
	local look = CFrame.lookAt(mid, mid + run)

	-- walking surface, slightly below the step nosings so feet meet the treads
	local ramp = part(model, name .. "Ramp", Vector3.new(width, 0.4, length), look * CFrame.new(0, -0.4, 0), COLORS.stairs)
	ramp.Transparency = 1

	-- underside seen from the flight below
	decor(part(model, name .. "Soffit", Vector3.new(width, 0.6, length), look * CFrame.new(0, -1.3, 0), COLORS.concrete))

	local steps = B.StepsPerFlight
	local dz = run.Z / steps
	local dy = run.Y / steps -- negative
	for k = 0, steps - 1 do
		local topY = top.Y + (k + 1) * dy
		local z = top.Z + (k + 0.5) * dz
		decor(part(model, name .. "Step", Vector3.new(width, 1, math.abs(dz)), CFrame.new(xCenter, topY - 0.5, z), COLORS.stairs))
	end

	-- handrail along the outer wall
	local railSide = math.sign(xCenter) * (B.Width / 2 - 0.25)
	local railTop = Vector3.new(railSide, top.Y + 3, top.Z)
	local railBottom = Vector3.new(railSide, bottom.Y + 3, bottom.Z)
	local railMid = (railTop + railBottom) / 2
	decor(part(model, name .. "Rail", Vector3.new(0.2, 0.2, (railBottom - railTop).Magnitude), CFrame.lookAt(railMid, railBottom), COLORS.metal, Enum.Material.Metal))
end

local function sign(model: Model, text: string, cframe: CFrame)
	local board = decor(part(model, "FloorNumber", Vector3.new(4, 3, 0.05), cframe, COLORS.concrete))
	board.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(400, 300)
	gui.LightInfluence = 1 -- painted on the wall: only visible when something lights it
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = COLORS.paint
	label.Parent = gui
end

function Building.buildFloor(index: number): Model
	local model = Instance.new("Model")
	model.Name = "Floor_" .. index

	local H = B.FloorHeight
	local W = B.Width
	local D = B.Depth
	local L = B.LandingDepth
	local T = B.WallThickness
	local y = Floors.landingY(index) -- top of this floor's landing
	local halfY = y - H / 2
	local bandBottom = y - H -- this floor owns the space from y down to the next landing
	local wallCenterY = y - H / 2
	local flightStartZ = -D / 2 + L
	local flightEndZ = D / 2 - L

	-- landings
	part(model, "FloorLanding", Vector3.new(W, 1, L), CFrame.new(0, y - 0.5, -D / 2 + L / 2), COLORS.concrete)
	part(model, "HalfLanding", Vector3.new(W, 1, L), CFrame.new(0, halfY - 0.5, D / 2 - L / 2), COLORS.concrete)

	-- flights: first down the right side towards the front, then down the left side back
	local rightX = W / 4 + 0.25
	local leftX = -rightX
	flight(model, "Flight1", rightX, Vector3.new(rightX, y, flightStartZ), Vector3.new(rightX, halfY, flightEndZ))
	flight(model, "Flight2", leftX, Vector3.new(leftX, halfY, flightEndZ), Vector3.new(leftX, bandBottom, flightStartZ))

	-- walls (the top floor also gets a storey of wall above it and a ceiling)
	local wallH = H
	local wallY = wallCenterY
	if index == 0 then
		wallH = 2 * H
		wallY = y
		part(model, "Ceiling", Vector3.new(W + 2 * T, 1, D + 2 * T), CFrame.new(0, y + H + 0.5, 0), COLORS.concrete)
	end
	part(model, "WallLeft", Vector3.new(T, wallH, D + 2 * T), CFrame.new(-W / 2 - T / 2, wallY, 0), COLORS.concrete)
	part(model, "WallRight", Vector3.new(T, wallH, D + 2 * T), CFrame.new(W / 2 + T / 2, wallY, 0), COLORS.concrete)
	part(model, "WallBack", Vector3.new(W, wallH, T), CFrame.new(0, wallY, -D / 2 - T / 2), COLORS.concrete)
	part(model, "WallFront", Vector3.new(W, wallH, T), CFrame.new(0, wallY, D / 2 + T / 2), COLORS.concrete)
	part(model, "WallCentre", Vector3.new(1, wallH, flightEndZ - flightStartZ), CFrame.new(0, wallY, 0), COLORS.concrete)

	-- painted lower band on the landing walls, like most stairwells
	decor(part(model, "BandBack", Vector3.new(W, 3.5, 0.1), CFrame.new(0, y + 1.75, -D / 2 + 0.05), COLORS.band, Enum.Material.SmoothPlastic))
	decor(part(model, "BandFront", Vector3.new(W, 3.5, 0.1), CFrame.new(0, halfY + 1.75, D / 2 - 0.05), COLORS.band, Enum.Material.SmoothPlastic))

	-- door and floor number on the back wall, facing whoever comes down flight 2
	decor(part(model, "Door", Vector3.new(4, 7, 0.2), CFrame.new(-2.5, y + 3.5, -D / 2 + 0.1), COLORS.door, Enum.Material.Metal))
	-- turned half a circle so its front face (and the text) faces +Z, into the stairwell
	sign(model, Floors.label(index), CFrame.new(3, y + 5, -D / 2 + 0.06) * CFrame.Angles(0, math.pi, 0))

	-- moonlit window above the half landing, above ground only
	if Floors.isAboveGround(index) then
		local window = decor(part(model, "Window", Vector3.new(4, 3, 0.1), CFrame.new(0, halfY + 5, D / 2 - 0.06), COLORS.glass, Enum.Material.Glass))
		window.Reflectance = 0.1
		local moon = Instance.new("SurfaceLight")
		moon.Face = Enum.NormalId.Front -- an unrotated part's front faces -Z: into the stairwell
		moon.Color = COLORS.moon
		moon.Brightness = 0.7
		moon.Range = 18
		moon.Angle = 75
		moon.Shadows = true
		moon.Parent = window
	end

	return model
end

return Building

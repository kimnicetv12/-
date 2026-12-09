--!strict
-- Server: keeps the stairwell built around every player and sets up characters.
-- The stairwell is endless, so floors are built ahead of players and removed once
-- nobody is near them. The same index always builds the same floor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Config = require(ReplicatedStorage.Shared.Config)
local Floors = require(ReplicatedStorage.Shared.Floors)
local Building = require(script.Parent.Building)

local B = Config.Building

StarterPlayer.CharacterWalkSpeed = Config.Character.WalkSpeed
StarterPlayer.CharacterUseJumpPower = true
StarterPlayer.CharacterJumpPower = Config.Character.JumpPower

local stairwell = Instance.new("Folder")
stairwell.Name = "Stairwell"
stairwell.Parent = workspace

local built: { [number]: Model } = {}

local function ensureFloor(index: number)
	if built[index] then
		return
	end
	local model = Building.buildFloor(index)
	model.Parent = stairwell
	built[index] = model
end

-- Spawn on the top floor landing, facing the first flight.
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Spawn"
spawn.Anchored = true
spawn.CanCollide = false
spawn.Transparency = 1
spawn.Neutral = true
spawn.Duration = 0
spawn.Size = Vector3.new(4, 1, 2)
spawn.CFrame = CFrame.new(B.Width / 4, Floors.landingY(0) - 0.5, -B.Depth / 2 + B.LandingDepth / 2)
	* CFrame.Angles(0, math.pi, 0)
local decal = spawn:FindFirstChildOfClass("Decal")
if decal then
	decal:Destroy()
end
spawn.Parent = workspace

-- The top floors exist before anyone arrives.
for index in Floors.needed({ 0 }) do
	ensureFloor(index)
end

local function playerFloors(): { number }
	local result = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			table.insert(result, Floors.indexAtY(root.Position.Y))
		end
	end
	if #result == 0 then
		table.insert(result, 0)
	end
	return result
end

while true do
	local needed = Floors.needed(playerFloors())
	for index in needed do
		ensureFloor(index)
	end
	for index, model in built do
		if not needed[index] then
			model:Destroy()
			built[index] = nil
		end
	end
	task.wait(0.25)
end

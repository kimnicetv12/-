--!strict
-- Floor numbering and the vertical layout of the stairwell. Pure math, no Roblox APIs.
--
-- Floor index 0 is the top floor where players spawn. Index grows going down.
-- With 4 floors above ground: index 0..3 are "4".."1", index 4 is "B1", 5 is "B2", ...

local Config = require(script.Parent.Config)

local Floors = {}

local B = Config.Building

function Floors.isAboveGround(index: number): boolean
	return index < B.AboveGroundFloors
end

-- The number painted on the wall. Plain numbers and "B" for basement read the same
-- in most countries, so there is nothing to translate.
function Floors.label(index: number): string
	if Floors.isAboveGround(index) then
		return tostring(B.AboveGroundFloors - index)
	end
	return "B" .. tostring(index - B.AboveGroundFloors + 1)
end

-- Basement depth used for records: 0 above ground, 1 at B1, 2 at B2, ...
function Floors.depth(index: number): number
	return math.max(0, index - B.AboveGroundFloors + 1)
end

-- Y of the top surface of a floor landing.
function Floors.landingY(index: number): number
	return -index * B.FloorHeight
end

-- Which floor a point at height y belongs to. A floor owns the space from its own
-- landing down to (but not including) the next landing.
function Floors.indexAtY(y: number): number
	return math.max(0, math.floor(-y / B.FloorHeight + 1e-6))
end

-- The set of floor indices that should exist, given the floors players stand on.
function Floors.needed(playerFloors: { number }): { [number]: boolean }
	local set = {}
	for _, f in playerFloors do
		for i = math.max(0, f - B.KeepAbove), f + B.KeepBelow do
			set[i] = true
		end
	end
	return set
end

return Floors

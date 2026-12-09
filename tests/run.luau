-- Tests for the rules that do not need Roblox (Config, Floors, PhoneState).
-- Run from the repo root:
--   tools/luaurun/target/release/luaurun --run tests/run.luau
--
-- Shared modules call require(script.Parent.X); here a tiny loader gives them that.

local loaded = {}
local function loadShared(name)
	if loaded[name] then
		return loaded[name]
	end
	local env = setmetatable({}, { __index = _G })
	env.script = { Parent = setmetatable({}, {
		__index = function(_, child)
			return child
		end,
	}) }
	env.require = function(child)
		return loadShared(child)
	end
	local fn = __load(__readfile("src/shared/" .. name .. ".luau"), name, env)
	loaded[name] = fn()
	return loaded[name]
end

local Config = loadShared("Config")
local Floors = loadShared("Floors")
local PhoneState = loadShared("PhoneState")

local passed, failed = 0, 0
local function check(cond, msg)
	if cond then
		passed += 1
	else
		failed += 1
		print("  FAIL: " .. msg)
	end
end
local function section(name)
	print("== " .. name)
end

section("floor labels")
local above = Config.Building.AboveGroundFloors
check(Floors.label(0) == tostring(above), "top floor is the highest number")
check(Floors.label(above - 1) == "1", "last floor above ground is 1")
check(Floors.label(above) == "B1", "first floor below ground is B1")
check(Floors.label(above + 9) == "B10", "ten floors down is B10")
check(Floors.isAboveGround(above - 1) and not Floors.isAboveGround(above), "ground line")
check(Floors.depth(0) == 0 and Floors.depth(above) == 1 and Floors.depth(above + 4) == 5, "basement depth")

section("floor heights")
local H = Config.Building.FloorHeight
for i = 0, 60 do
	local y = Floors.landingY(i)
	check(Floors.indexAtY(y + 3) == math.max(0, i - 1) or i == 0, "standing above landing " .. i .. " is the floor above (unless top)")
	check(Floors.indexAtY(y) == i, "landing " .. i .. " belongs to its floor")
	check(Floors.indexAtY(y - H / 2) == i, "half landing below " .. i .. " belongs to it")
	check(Floors.indexAtY(y - H + 0.01) == i, "just above the next landing is still floor " .. i)
end
check(Floors.indexAtY(50) == 0, "above the building clamps to the top floor")

section("floors kept around players")
local needed = Floors.needed({ 0 })
check(needed[0] and needed[Config.Building.KeepBelow] and not needed[Config.Building.KeepBelow + 1], "top player")
check(not needed[-1], "no floors above the top")
needed = Floors.needed({ 10, 30 })
check(needed[10 - Config.Building.KeepAbove] and needed[10 + Config.Building.KeepBelow], "first player's range")
check(needed[30] and not needed[20], "second player's range, nothing in between")

section("phone")
local s = PhoneState.new()
check(not s.raised and not s.light and s.battery == Config.Phone.StartBattery, "starts lowered and off")
check(PhoneState.pressLight(s) == false and not s.light, "light does nothing while the phone is down")
PhoneState.toggleRaised(s)
check(s.raised and not s.light, "raising turns the screen on, not the light")
check(PhoneState.pressLight(s) == true and s.light, "light turns on with the phone up")
check(PhoneState.pressLight(s) == true and not s.light, "pressing again turns it off")
PhoneState.pressLight(s)
PhoneState.toggleRaised(s)
check(not s.raised and not s.light, "lowering the phone turns the light off")
PhoneState.toggleRaised(s)
check(s.raised and not s.light, "raising again does not bring the light back")
s.battery = 0
check(PhoneState.pressLight(s) == false and not s.light, "no light on an empty battery")

print(string.format("\n%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

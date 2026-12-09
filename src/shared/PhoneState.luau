--!strict
-- The phone's rules, with no Roblox APIs so they can be tested on their own.
--
--   down            -> nothing visible, light off
--   up (screen on)  -> phone in hand, screen glows faintly, light button usable
--   up + light      -> flashlight on
--
-- Putting the phone down always turns the light off.

local Config = require(script.Parent.Config)

export type State = {
	raised: boolean,
	light: boolean,
	battery: number,
}

local PhoneState = {}

function PhoneState.new(): State
	return { raised = false, light = false, battery = Config.Phone.StartBattery }
end

function PhoneState.toggleRaised(s: State)
	s.raised = not s.raised
	if not s.raised then
		s.light = false
	end
end

-- Returns false when the press did nothing (phone down, or battery empty).
function PhoneState.pressLight(s: State): boolean
	if not s.raised or s.battery <= 0 then
		return false
	end
	s.light = not s.light
	return true
end

return PhoneState

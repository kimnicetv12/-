--!strict
-- Every tunable number in the game lives here. Nothing else hard-codes gameplay values.
-- Pure data: no Roblox services, so tests can load it directly.

local Config = {}

-- Building ----------------------------------------------------------------------
-- The stairwell is a switchback: each floor has a floor landing (with the door and
-- floor number), a flight down to a half landing (with the window above ground),
-- and a second flight down to the next floor landing.
Config.Building = {
	FloorHeight = 12, -- studs between two floor landings
	AboveGroundFloors = 4, -- floors 4,3,2,1 are the moonlit tutorial; then B1, B2, ...
	Width = 12, -- inner size along X (two flights side by side)
	Depth = 22, -- inner size along Z (landing, flight, landing)
	LandingDepth = 5, -- each landing's size along Z
	StepsPerFlight = 12,
	WallThickness = 1,

	-- floors kept built around each player, relative to the floor they stand on
	KeepAbove = 1,
	KeepBelow = 3,
}

-- Character ---------------------------------------------------------------------
Config.Character = {
	WalkSpeed = 12,
	-- Jumping is off: it would let players skip steps, and it frees the bottom-right
	-- corner of mobile screens, where the phone is held.
	JumpPower = 0,
}

-- Phone ---------------------------------------------------------------------------
Config.Phone = {
	-- Battery drain arrives in stage 2. The phone already tracks battery so the
	-- status bar has something true to show.
	StartBattery = 100,

	RaiseTime = 0.25, -- seconds to bring the phone up or put it down

	ScreenGlowBrightness = 0.25, -- the screen lights almost nothing on purpose
	ScreenGlowRange = 3,

	FlashlightBrightness = 2.2,
	FlashlightRange = 42,
	FlashlightAngle = 50,
}

-- Where the phone sits on screen, as fractions of the viewport (0..1),
-- and how far in front of the camera it is drawn.
Config.Viewmodel = {
	RaisedX = 0.8,
	RaisedY = 0.74,
	LoweredY = 1.12, -- below the bottom edge: only the top of the phone peeks in
	Depth = 2.2,
	PhoneWidth = 0.46,
	PhoneHeight = 0.92,
	PhoneThickness = 0.05,
}

return Config

--!strict
-- Client entry point. Keeps the screen clear: no backpack, no health bar.
-- The phone is the only thing the game puts on screen.

local StarterGui = game:GetService("StarterGui")

local PhoneView = require(script.Parent.PhoneView)

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)

PhoneView.start()

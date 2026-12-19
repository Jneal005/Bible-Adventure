--!strict
-- The colour of the day, on this player's screen only: cooler after GEN 3:7,
-- "the cool of the day" (GEN 3:8), and the sunset over the first tilled ground.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Mood = {}

local DAY = Lighting.ClockTime
local MOODS = {
	day = { clock = DAY, tint = Color3.new(1, 1, 1), strength = 0 },
	cool = { clock = DAY, tint = Color3.fromRGB(218, 230, 255), strength = -0.14, gust = 1.7 },
	evening = { clock = 17.1, tint = Color3.fromRGB(255, 232, 206), strength = -0.08, gust = 2.1 },
	sunset = { clock = 17.75, tint = Color3.fromRGB(255, 208, 168), strength = 0.05, gust = 1.3 },
} :: { [string]: { clock: number, tint: Color3, strength: number, gust: number? } }

local colours = Instance.new("ColorCorrectionEffect")
colours.Name = "StoryMood"
colours.Parent = Lighting

function Mood.set(name: string?, seconds: number)
	local mood = MOODS[name or "day"]
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenService:Create(colours, info, { TintColor = mood.tint, Saturation = mood.strength }):Play()
	TweenService:Create(Lighting, info, { ClockTime = mood.clock }):Play()
	Players.LocalPlayer:SetAttribute("Gust", mood.gust)
	Players.LocalPlayer:SetAttribute("Mood", name)
end

return Mood

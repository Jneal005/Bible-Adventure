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
	dim = { clock = DAY, tint = Color3.fromRGB(206, 208, 218), strength = -0.42, gust = 1.2 }, -- Cain's anger (GEN 4:5)
	dawn = { clock = 6.7, tint = Color3.fromRGB(255, 226, 208), strength = -0.04, gust = 0.8 },
	night = { clock = 20.5, tint = Color3.fromRGB(190, 205, 255), strength = -0.2, gust = 0.6 },
	dream = { clock = 21.5, tint = Color3.fromRGB(255, 240, 214), strength = 0.05, gust = 0.1 }, -- GEN 28:12
	storm = { clock = 16.9, tint = Color3.fromRGB(176, 190, 206), strength = -0.5, gust = 2.6 },
	inside = { clock = 12, tint = Color3.fromRGB(246, 232, 214), strength = -0.22, gust = 0.2 }, -- lamplight in the ark
	bright = { clock = 12.6, tint = Color3.fromRGB(255, 247, 222), strength = 0.1, gust = 0.4 }, -- GEN 12:7, from far off
	shadow = { clock = DAY, tint = Color3.fromRGB(202, 212, 228), strength = -0.2, gust = 0.2 }, -- over the city (GEN 11:5)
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

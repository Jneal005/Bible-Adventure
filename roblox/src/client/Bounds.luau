--!strict
-- A boundary on this player's own screen: unseen walls along the line, and the
-- blackness past it where the story has one (EXO 10:23). The server keeps the
-- rule itself (StoryRun).

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("Bounds"))

local S = Layout.STUDS_PER_METRE
local HIGH = 40 -- metres
local player = Players.LocalPlayer
local walls: Model? = nil
local watching: RBXScriptConnection? = nil
local black: ColorCorrectionEffect? = nil

return function(bound: Rules.Bound?)
	if walls then
		walls:Destroy()
		walls = nil
	end
	if watching then
		watching:Disconnect()
		watching = nil
	end
	if black then
		black:Destroy()
		black = nil
	end
	if not bound then
		return
	end
	local it = Lands.ALL[bound.land]
	local function point(at: { number }, y: number): Vector3
		return Vector3.new(it.ORIGIN[1] + at[1], y, it.ORIGIN[2] + at[2]) * S
	end
	local model = Instance.new("Model")
	model.Name = "Bound"
	local a = bound.ring[#bound.ring]
	for _, b in bound.ring do
		local y = it.height(a[1], a[2])
		local from, to = point(a, y), point(b, y)
		local wall = Instance.new("Part")
		wall.Anchored, wall.CanQuery, wall.CanTouch, wall.CastShadow = true, false, false, false
		wall.Transparency = 1
		wall.Size = Vector3.new(1, HIGH * S, (to - from).Magnitude + 1)
		wall.CFrame = CFrame.lookAt((from + to) / 2, to)
		wall.Parent = model
		a = b
	end
	model.Parent = workspace
	walls = model
	if bound.dark then
		local effect = Instance.new("ColorCorrectionEffect")
		effect.Name = "Darkness"
		effect.Parent = Lighting
		black = effect
		watching = RunService.PreRender:Connect(function()
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				effect.Brightness = -Rules.black(bound, root.Position.X / S - it.ORIGIN[1], root.Position.Z / S - it.ORIGIN[2])
			end
		end)
	end
end

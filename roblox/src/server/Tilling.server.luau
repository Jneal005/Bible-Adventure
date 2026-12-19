--!strict
-- The work of GEN 3:17-19: clearing thorns and breaking hard ground. What each
-- player has done is their own, so the ground is only changed on their screen
-- (Tilling.client).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Effort = require(Shared:WaitForChild("Effort"))
local Field = require(Shared:WaitForChild("Field"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))
local Signals = require(script.Parent:WaitForChild("Signals"))

local remote = Remotes.event("Tilling")
local showMessage = Remotes.event("ShowMessage")

type Work = { strokes: { number }, effort: Effort.State }
local works: { [Player]: Work } = setmetatable({}, { __mode = "k" }) :: any

Signals.on("fresh:field", function(player: Player)
	works[player] = { strokes = table.create(#Field.SPOTS, 0), effort = Effort.new(os.clock()) }
	remote:FireClient(player, { kind = "begin" })
end)

local function strike(player: Player, i: number)
	local work, spot = works[player], Field.SPOTS[i]
	if not work or work.strokes[i] >= spot.strokes then
		return
	end
	local now = os.clock()
	if not Effort.spend(work.effort, now) then
		showMessage:FireClient(player, "You are worn out", "Stand still and rest a while.")
		return
	end
	work.strokes[i] += 1
	local done = work.strokes[i] >= spot.strokes
	remote:FireClient(player, { kind = "stroke", spot = i, done = done, left = work.effort.left })
	if done then
		Session.record(player, "field:" .. i)
	end
end

local barriers = workspace:WaitForChild("FieldBarriers", 60)
for i, spot in Field.SPOTS do
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = if spot.kind == "thorn" then "Thorns" else "Hard ground"
	prompt.ActionText = if spot.kind == "thorn" then "Hold to clear" else "Hold to dig"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0.8
	prompt.MaxActivationDistance = 2 * Layout.STUDS_PER_METRE
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Triggered:Connect(function(player)
		strike(player, i)
	end)
	prompt.Parent = barriers:WaitForChild("Work" .. i)
end

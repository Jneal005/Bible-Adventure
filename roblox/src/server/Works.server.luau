--!strict
-- Work done by hand in the story (WorkRules): the "hold E" signs on each land's
-- spots, and whose work is how far. What a player has done is only seen on
-- their own screen (Works.client).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Effort = require(Shared:WaitForChild("Effort"))
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("WorkRules"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))
local Signals = require(script.Parent:WaitForChild("Signals"))

local S = Layout.STUDS_PER_METRE
local remote = Remotes.event("Works")
local showMessage = Remotes.event("ShowMessage")

type Work = { state: Rules.State, effort: Effort.State }
local works: { [Player]: Work } = setmetatable({}, { __mode = "k" }) :: any

-- A goal opens some groups of work; nothing closes them all.
Signals.on("work", function(player: Player, groups: { string }?)
	if groups then
		works[player] = { state = Rules.new(groups), effort = Effort.new(os.clock()) }
		remote:FireClient(player, { kind = "begin", groups = groups })
	elseif works[player] then
		works[player] = nil
		remote:FireClient(player, { kind = "end" })
	end
end)

local function use(player: Player, spot: Rules.Spot)
	local work = works[player]
	if not work or not Rules.open(work.state, spot) then
		return
	end
	local ready = Rules.ready(work.state, spot)
	if ready and spot.tires and not Effort.spend(work.effort, os.clock()) then
		showMessage:FireClient(player, "You are worn out", "Stand still and rest a while.")
		return
	end
	local what = Rules.use(work.state, spot)
	if what == "empty" then
		showMessage:FireClient(player, spot.object, "You need " .. (Rules.BURDENS[spot.takes :: string] or "something to give") .. " for this.")
	elseif what == "full" then
		showMessage:FireClient(player, spot.object, "Your arms are full already.")
	elseif what == "early" then
		showMessage:FireClient(player, spot.object, (spot.early :: any).text)
	elseif what ~= "closed" then
		remote:FireClient(player, { kind = what, id = spot.id, carry = work.state.carry, left = if spot.tires then work.effort.left else nil })
		if what == "took" then
			Session.record(player, "do:" .. spot.id) -- a goal may ask for the taking itself
		end
		if what == "done" then
			if spot.says then
				showMessage:FireClient(player, spot.object, spot.says.text)
			end
			Session.record(player, "do:" .. spot.id)
		end
	end
end

local folder = Instance.new("Folder")
folder.Name = "WorkSpots"
for _, it in Lands.built() do
	for _, spot in it.land.SPOTS do
		local x, y, z = Lands.point(it.name, spot.at)
		y += spot.high or 0 -- on a roof
		local anchor = Instance.new("Part")
		anchor.Name = spot.id
		anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
		anchor.Transparency, anchor.Size = 1, Vector3.one
		anchor.Position = Vector3.new(x, y + 0.6, z) * S
		anchor:SetAttribute("Group", spot.group)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText = spot.object, spot.action
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = spot.hold or 0
		prompt.MaxActivationDistance = (spot.reach or 2.4) * S
		prompt.RequiresLineOfSight = false
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.Triggered:Connect(function(player)
			use(player, spot)
		end)
		prompt.Parent = anchor
		anchor.Parent = folder
	end
end
folder.Parent = workspace

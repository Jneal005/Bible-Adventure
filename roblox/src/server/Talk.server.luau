--!strict
-- Lets players talk to people. The server keeps each player's place in the
-- conversation and checks every choice; the client only shows the words.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Dialogues = require(Shared:WaitForChild("Dialogues"))
local Rules = require(Shared:WaitForChild("DialogueRules"))
local Verses = require(Shared:WaitForChild("Verses"))

local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))
local remote = Remotes.event("Dialogue") -- server: a view or nil to close; client: a choice number

local LEAVE_MARGIN = 1.5 -- metres past the prompt range before the talk ends
type Talk = { dialogue: Dialogues.Dialogue, node: string, part: BasePart }
local talks: { [Player]: Talk } = {}

local function stop(player: Player)
	if talks[player] then
		talks[player] = nil
		remote:FireClient(player, nil)
	end
end

local function show(player: Player)
	local talk = talks[player]
	remote:FireClient(player, Rules.view(talk.dialogue, talk.node, Session.has(player), Verses))
	local ref = talk.dialogue.nodes[talk.node].ref
	if ref then
		Session.met(player, { ref })
	end
end

local function nearEnough(player: Player, talk: Talk): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return false
	end
	local limit = (talk.dialogue.range + LEAVE_MARGIN) * Layout.STUDS_PER_METRE
	return (root.Position - talk.part.Position).Magnitude <= limit
end

remote.OnServerEvent:Connect(function(player, choice)
	local talk = talks[player]
	if not talk or not nearEnough(player, talk) then
		return
	end
	local picked = Rules.choose(talk.dialogue, talk.node, choice, Session.has(player))
	if not picked or (picked.takes and not Session.take(player, picked.takes)) then
		return
	end
	if picked.gives then
		Session.give(player, picked.gives)
	end
	if picked.event then
		Session.record(player, picked.event)
	end
	if picked.next then
		talk.node = picked.next
		show(player)
	else
		stop(player)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	talks[player] = nil
end)

-- Walking away (or a respawn) ends the talk.
task.spawn(function()
	while true do
		task.wait(0.25)
		for player, talk in table.clone(talks) do
			if not nearEnough(player, talk) then
				stop(player)
			end
		end
	end
end)

local area = workspace:WaitForChild("TestArea")
for _, part in area:GetDescendants() do
	if part:IsA("BasePart") then
		for id, dialogue in Dialogues do
			if string.find(part.Name, dialogue.part) then
				local prompt = Instance.new("ProximityPrompt")
				prompt.ObjectText = dialogue.speaker
				prompt.ActionText = "Talk"
				prompt.KeyboardKeyCode = Enum.KeyCode.E
				prompt.MaxActivationDistance = dialogue.range * Layout.STUDS_PER_METRE
				prompt.RequiresLineOfSight = false
				prompt.Style = Enum.ProximityPromptStyle.Custom
				prompt.Triggered:Connect(function(player)
					if not talks[player] then
						talks[player] = { dialogue = dialogue, node = dialogue.start, part = part }
						show(player)
						Session.record(player, "talk:" .. id)
					end
				end)
				prompt.Parent = part
			end
		end
	end
end

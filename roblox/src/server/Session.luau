--!strict
-- Each player's progress while they play. Other server scripts read and change
-- it here, and the player's screen is told whenever it changes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Goals = require(Shared:WaitForChild("Goals"))
local GoalRules = require(Shared:WaitForChild("GoalRules"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))

local progressChanged = Remotes.event("Progress")

export type Data = {
	goals: { [string]: boolean }, -- finished step ids
	used: { [string]: number }, -- times each thing was used
}

local Session = {}
local sessions: { [Player]: Data } = {}

function Session.get(player: Player): Data
	local data = sessions[player]
	if not data then
		data = { goals = {}, used = {} }
		sessions[player] = data
	end
	return data
end

-- Tell the player's screen what to show.
function Session.push(player: Player)
	local data = Session.get(player)
	progressChanged:FireClient(player, { goals = GoalRules.view(Goals, data.goals) })
end

-- Something happened, such as "use:well". Ticks off any goal waiting for it.
function Session.record(player: Player, event: string)
	if GoalRules.record(Goals, Session.get(player).goals, event) then
		Session.push(player)
	end
end

Players.PlayerAdded:Connect(Session.push)
for _, player in Players:GetPlayers() do
	Session.push(player)
end
Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
end)

return Session

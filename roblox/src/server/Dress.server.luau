--!strict
-- Dresses every character when it appears, and takes players' own choices from
-- the character maker (see Appearance).

local Players = game:GetService("Players")

local Appearance = require(script.Parent:WaitForChild("Appearance"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))

-- Quick clicks are gathered up: only the newest choice is put on, a few times a
-- second at most.
local GAP_SECONDS = 0.15
local waiting: { [Player]: any } = {}
Remotes.event("Look").OnServerEvent:Connect(function(player, raw)
	if type(raw) ~= "table" then
		return
	end
	local busy = waiting[player] ~= nil
	waiting[player] = raw
	if not busy then
		task.delay(GAP_SECONDS, function()
			local newest = waiting[player]
			waiting[player] = nil
			if player.Parent then
				Appearance.choose(player, newest)
			end
		end)
	end
end)

local function watch(player: Player)
	player.CharacterAdded:Connect(function()
		Appearance.refresh(player)
	end)
	Appearance.refresh(player)
	Appearance.push(player)
end
Players.PlayerAdded:Connect(watch)
for _, player in Players:GetPlayers() do
	task.spawn(watch, player)
end

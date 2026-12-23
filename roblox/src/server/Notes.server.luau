--!strict
-- Takes a player's own note on a verse in their journal, has Roblox filter it,
-- and keeps it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local NoteRules = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NoteRules"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))

local busy: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any

Remotes.event("Note").OnServerEvent:Connect(function(player, ref, raw)
	local text = NoteRules.clean(raw)
	if busy[player] or type(ref) ~= "string" or not text or not Session.get(player).verses[ref] then
		return
	end
	busy[player] = true
	local ok, checked = pcall(function()
		if text == "" then
			return ""
		end
		return TextService:FilterStringAsync(text, player.UserId):GetNonChatStringForUserAsync(player.UserId)
	end)
	if ok then
		Session.note(player, ref, checked)
	else
		warn("A note could not be checked, so it was not kept: " .. tostring(checked))
		Session.push(player) -- shows the old note again
	end
	busy[player] = nil
end)

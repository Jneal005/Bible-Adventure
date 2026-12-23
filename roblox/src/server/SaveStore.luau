--!strict
-- Where saves are kept. Anything with these two functions will do; both may
-- wait, and both raise an error when they fail:
--   load(key) -> the saved table, or nil for a new player
--   save(key, table)
--
-- A published game uses Roblox DataStores, which last. A place that is only a
-- file on a computer has none, so there saves live in memory until it stops.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SaveRules = require(Shared:WaitForChild("SaveRules"))

export type Store = { load: (string) -> any, save: (string, any) -> (), lasting: boolean }

local TRIES = 3
local WAIT_SECONDS = 1

local saved: { [string]: string } = {}

-- Kept as text, like a real store, so nothing unsaveable slips through.
local Memory: Store = {
	lasting = false,
	load = function(key)
		local text = saved[key]
		return if text then HttpService:JSONDecode(text) else nil
	end,
	save = function(key, value)
		saved[key] = HttpService:JSONEncode(value)
	end,
}

-- Test runs in Studio use their own saves, so they never touch real progress.
local STORE_NAME = if RunService:IsStudio() then "ProgressStudioTest" else "Progress"

local function attempt(action: (DataStore) -> any): any
	return SaveRules.retry(TRIES, function()
		return action(DataStoreService:GetDataStore(STORE_NAME))
	end, function()
		task.wait(WAIT_SECONDS)
	end)
end

local Lasting: Store = {
	lasting = true,
	load = function(key)
		return attempt(function(store)
			return (store:GetAsync(key))
		end)
	end,
	save = function(key, value)
		attempt(function(store)
			store:SetAsync(key, value)
			return nil
		end)
	end,
}

return if game.GameId ~= 0 then Lasting else Memory

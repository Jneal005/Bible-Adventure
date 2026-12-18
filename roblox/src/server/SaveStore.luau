--!strict
-- Where saves are kept. Anything with these two functions will do; both may
-- wait, and both raise an error when they fail:
--   load(key) -> the saved table, or nil for a new player
--   save(key, table)
--
-- For now saves live in the server's memory: they last while the server runs,
-- and are gone when a Studio test stops. Lasting saves need Roblox DataStores,
-- which need a published place, so they wait for J's approval to publish.

local HttpService = game:GetService("HttpService")

export type Store = { load: (string) -> any, save: (string, any) -> (), lasting: boolean }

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

return Memory

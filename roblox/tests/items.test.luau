-- Plain Luau tests for items and checkpoints (no Roblox needed).
-- Run from the repo root: luau roblox/tests/items.test.luau
local Items = require("../src/shared/Items")
local Rules = require("../src/shared/ItemRules")
local Checkpoints = require("../src/shared/CheckpointRules")
local Layout = require("../src/shared/TestAreaLayout")

local passed, failed = 0, 0
local function test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		passed += 1
		print("PASS " .. name)
	else
		failed += 1
		print("FAIL " .. name .. ": " .. tostring(err))
	end
end

local SAMPLE = { a = { name = "A", order = 2, max = 2 }, b = { name = "B", order = 1, max = 1 } }

test("items add up to their limit", function()
	local carried = {}
	assert(Rules.add(SAMPLE, carried, "a") and Rules.add(SAMPLE, carried, "a"))
	assert(not Rules.add(SAMPLE, carried, "a") and carried.a == 2)
	assert(not Rules.add(SAMPLE, carried, "unknown"))
end)

test("items can only be taken when carried", function()
	local carried = { a = 2 }
	assert(Rules.remove(carried, "a") and carried.a == 1)
	assert(Rules.remove(carried, "a") and carried.a == nil)
	assert(not Rules.remove(carried, "a"))
end)

test("the list has a steady order and skips unknown items", function()
	local view = Rules.view(SAMPLE, { a = 2, b = 1, gone = 5 })
	assert(#view == 2 and view[1].name == "B" and view[2].count == 2)
end)

test("real items have a name, a limit and a label", function()
	for id, item in Items do
		assert(item.name ~= "" and item.max >= 1 and item.label ~= "", id)
	end
end)

test("a checkpoint is reached by standing on it, not under it", function()
	local platform = Checkpoints.find(Layout.CHECKPOINTS, "platform")
	local x, y, z = platform.at[1], platform.at[2], platform.at[3]
	assert(Checkpoints.reached(Layout.CHECKPOINTS, x, y, z) == platform)
	assert(Checkpoints.reached(Layout.CHECKPOINTS, x + 1, y + 1, z) == platform, "a jump still counts")
	assert(Checkpoints.reached(Layout.CHECKPOINTS, x, 0, z) == nil, "under it")
	assert(Checkpoints.reached(Layout.CHECKPOINTS, 0, 0, 0) == nil)
	assert(Checkpoints.find(Layout.CHECKPOINTS, nil) == nil)
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

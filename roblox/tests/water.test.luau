-- Plain Luau tests for the watering puzzle (no Roblox needed).
-- Run from the repo root: luau roblox/tests/water.test.luau
local Puzzle = require("../src/shared/WaterPuzzle")
local Content = require("../src/shared/ContentRules")
local Eden = require("../src/shared/Eden")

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

test("no water runs until the mouth is opened", function()
	local state = Puzzle.new()
	assert(next(Puzzle.flow(state)) == nil)
	local line, bed = Puzzle.act(state, "fork1")
	assert(line == "dry" and bed == nil)
	assert(next(Puzzle.flow(state)) == nil)
end)

test("the plain way through waters all three beds", function()
	local state = Puzzle.new()
	local _, a = Puzzle.act(state, "mouth")
	assert(a == "first" and not Puzzle.solved(state))
	local line, none = Puzzle.act(state, "fork1")
	assert(line == "fork" and none == nil, "the third bed still has earth in the way")
	local _, c = Puzzle.act(state, "dig")
	assert(c == "third")
	local _, b = Puzzle.act(state, "fork2")
	assert(b == "second" and Puzzle.solved(state))
	assert(Puzzle.act(state, "dig") == nil, "cannot dig twice")
	assert(Puzzle.act(state, "nothing") == nil)
end)

test("it can be finished from anywhere, and a watered bed stays watered", function()
	local acts = { "mouth", "fork1", "fork2", "dig" }
	for start = 0, 15 do
		local state = Puzzle.new()
		for i, id in acts do -- every mix of things already done
			if start // 2 ^ (i - 1) % 2 == 1 then
				Puzzle.act(state, id)
			end
		end
		local before = table.clone(state.watered)
		for _ = 1, 3 do
			for _, id in acts do
				if not (id == "mouth" and state.mouth) then
					Puzzle.act(state, id)
				end
			end
			Puzzle.act(state, "fork1")
		end
		assert(Puzzle.solved(state), "stuck from " .. start)
		for id in before do
			assert(state.watered[id])
		end
	end
end)

test("water only ever runs on from water", function()
	local from = { toFirst = "in", on = "in", toSecond = "on", side = "on", toThird = "side" }
	for bits = 0, 15 do
		local wet = Puzzle.flow({ mouth = bits % 2 == 1, fork1 = if bits // 2 % 2 == 1 then "on" else "side", fork2 = if bits // 4 % 2 == 1 then "on" else "side", dug = bits // 8 == 1, watered = {} })
		for id in wet do
			assert(id == "in" or wet[from[id]], id)
		end
	end
end)

test("channels join up, start in the river, and end at their beds", function()
	local ends = {}
	for _, channel in Puzzle.CHANNELS do
		ends[channel.id] = channel.path[#channel.path]
	end
	local first = Puzzle.CHANNELS[1].path[1]
	assert(Eden.height(first[1], first[2]) < 0, "the mouth is dry")
	for _, bed in Puzzle.BEDS do
		assert(not Eden.sandy(bed.at[1], bed.at[2]), "beds stand in grass")
		local tip = ends[bed.by]
		assert(tip[1] == bed.at[1] and math.abs(tip[2] - (bed.at[2] - Puzzle.BED[2] / 2)) < 0.05, bed.id)
		for dx = -1, 1, 2 do
			for dz = -1, 1, 2 do
				local h = Eden.height(bed.at[1] + dx * Puzzle.BED[1] / 2, bed.at[2] + dz * Puzzle.BED[2] / 2)
				assert(math.abs(h - Puzzle.GROUND) < 0.02, bed.id .. " is not level")
			end
		end
	end
end)

test("every line has a label and quotes nothing unmarked", function()
	for id, line in Puzzle.LINES do
		local problem = Content.line(line)
		assert(not problem, id .. ": " .. tostring(problem))
	end
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

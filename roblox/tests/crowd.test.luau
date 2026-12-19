-- Plain Luau tests for great companies, the pillar and boundaries (no Roblox needed).
-- Run from the repo root: luau roblox/tests/crowd.test.luau
local Bounds = require("../src/shared/Bounds")
local Crowd = require("../src/shared/Crowd")
local Palette = require("../src/shared/Palette")
local Pillar = require("../src/shared/Pillar")
local RedSea = require("../src/shared/RedSea")
local Sea = require("../src/shared/Sea")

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

test("a company is the same each time, light enough, and has families and herds", function()
	local spec = { count = 100, herds = 0.3, wide = 8, torches = true, seed = 2 }
	local a, b = Crowd.members(spec), Crowd.members(spec)
	assert(#a == 100)
	local kinds, shapes, torches = {}, 0, 0
	for i, member in a do
		kinds[member.kind] = (kinds[member.kind] or 0) + 1
		shapes += #member.shapes
		assert(member.tall == b[i].tall and member.kind == b[i].kind and member.side == b[i].side)
		assert(#member.shapes <= 14)
		for _, it in member.shapes do
			Palette.rgb(it.color)
			torches += if it.color == "flameLight" then 1 else 0
			for axis = 1, 3 do
				assert(it.size[axis] > 0 and it.at[axis] == it.at[axis])
			end
			assert(it.shape ~= "Ball" or (it.size[1] == it.size[2] and it.size[2] == it.size[3]), "Roblox's balls are round")
		end
	end
	assert(shapes <= 1250, tostring(shapes))
	assert((kinds.child or 0) > 5 and (kinds.sheep or 0) > 5 and kinds.person > 35 and torches > 8)
	assert(a[1].kind ~= "sheep" and a[100].kind ~= "person", "the herds come last")
	assert(#Crowd.members({ count = 5000 }) == Crowd.MOST)
end)

test("nobody stands in another", function()
	local list = Crowd.members({ count = 80, wide = 8 })
	for i, one in list do
		for j = i + 1, #list do
			local d = math.sqrt((one.spot[1] - list[j].spot[1]) ^ 2 + (one.spot[2] - list[j].spot[2]) ^ 2)
			assert(d > 0.7, i .. " and " .. j .. ": " .. d)
		end
	end
end)

test("a march goes forward along its path and stops in order at the end", function()
	local path = { { 0, 0 }, { 40, 0 }, { 40, 40 } }
	assert(Crowd.length(path) == 80)
	local list = Crowd.members({ count = 40, wide = 5 })
	for _, member in list do
		local before = nil
		for front = 0, 200, 2 do
			local x, z, dx, dz = Crowd.place(member, path, front, false, 20)
			assert(x and math.abs(dx * dx + dz * dz - 1) < 0.01)
			local way = (x :: number) + z
			assert(not before or way >= before - 2.6, "it goes back")
			before = way
		end
		local x, z = Crowd.place(member, path, 500, false, 20)
		assert(math.abs((x :: number) - 40) < 4 or member.row * Crowd.ROW > 36)
		assert(z <= 42)
	end
	assert(math.abs(Crowd.nearest(path, 41, 10) - 50) < 0.01 and Crowd.nearest(path, -5, 1) == 0)
end)

test("an endless march keeps the land full", function()
	local path = { { 0, 0 }, { 60, 0 } }
	local list = Crowd.members({ count = 100, wide = 6 })
	local rows = list[100].row + 1
	for front = 0, 400, 37 do
		local here = 0
		for _, member in list do
			here += if Crowd.place(member, path, front, true, rows) then 1 else 0
		end
		assert(here >= 70, tostring(here))
	end
end)

test("the pillar rises from the ground and is only as big as it should be", function()
	for now = 0, 300, 7 do
		for i = 1, Pillar.PUFFS do
			local x, y, z, wide = Pillar.puff(i, now)
			assert(y >= 0 and y <= Pillar.HIGH and wide > 0 and wide < 8)
			assert(math.sqrt(x * x + z * z) < 3)
		end
	end
end)

test("a boundary keeps the player on their side", function()
	local ring = { { 0, 0 }, { 20, 0 }, { 20, 20 }, { 0, 20 } }
	local bound = { id = "mount", land = "midian", ring = ring, keep = "out", title = "t", text = "x", label = "l" }
	assert(Bounds.validate(bound) == nil)
	assert(Bounds.inside(ring, 10, 10) and not Bounds.inside(ring, 30, 10) and not Bounds.inside(ring, -1, 10))
	assert(Bounds.allowed(bound, 30, 10) and not Bounds.allowed(bound, 10, 10))
	assert(math.abs(Bounds.gap(ring, 25, 10) - 5) < 0.01 and math.abs(Bounds.gap(ring, 18, 10) - 2) < 0.01)
	assert(Bounds.black(bound, 10, 10) == 0, "only a dark one is dark")
	local dark = table.clone(bound)
	dark.dark, dark.keep = true, "in"
	assert(Bounds.black(dark, 10, 10) == 0 and Bounds.black(dark, 19.5, 10) == 1 and Bounds.black(dark, 25, 10) == 1)
	assert(Bounds.validate({ id = "a", land = "b", ring = {}, keep = "in" }))
end)

test("the sea stands whole, opens from the west, and leaves dry ground between two walls", function()
	for x = Sea.FROM, Sea.TO, 3 do
		local shut, level = Sea.section(x, 0)
		local half, top = Sea.section(x, 1)
		assert(shut < 0 and level == Sea.LEVEL, "there is no way through it yet")
		assert(half == Sea.HALF and top == Sea.HIGH)
		if x > Sea.FROM + 12 and x < Sea.TO - 12 then
			assert(RedSea.height(x, Sea.mid(x)) < Sea.LEVEL - 2, "deep at " .. x)
		end
		for _, at in { 0.2, 0.5, 0.8 } do
			assert(Sea.share(x, at) >= Sea.share(x + 3, at), "the west opens first")
		end
	end
	for _, at in RedSea.CROSS do
		assert(at[1] < Sea.FROM or at[1] > Sea.TO or math.abs(at[2] - Sea.mid(at[1])) < 0.01, "the march keeps to the middle")
	end
end)

test("the chariots have room, and are light", function()
	local list = Crowd.members({ who = "chariot", count = 44, wide = 5 })
	for i, one in list do
		assert(one.kind == "chariot" and #one.shapes <= 22)
		for _, it in one.shapes do
			Palette.rgb(it.color)
		end
		for j = i + 1, #list do
			local other = list[j]
			assert(math.abs(one.row - other.row) * Crowd.ROW > 3 or math.abs(one.side - other.side) > 1.8, i .. " and " .. j)
		end
	end
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

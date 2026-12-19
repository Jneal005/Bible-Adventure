-- Plain Luau tests for the Garden of Eden (no Roblox needed).
-- Run from the repo root: luau roblox/tests/eden.test.luau
local Eden = require("../src/shared/Eden")

local EdenPlants = require("../src/shared/EdenPlants")
local Interactions = require("../src/shared/Interactions")
local Animals = require("../src/shared/Animals")
local Palette = require("../src/shared/Palette")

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

test("one river comes in, parts once, and becomes four (GEN 2:10)", function()
	assert(#Eden.RIVERS == 5)
	local last = Eden.RIVERS[1].points[#Eden.RIVERS[1].points]
	assert(last[1] == Eden.PARTING[1] and last[2] == Eden.PARTING[2])
	for i = 2, 5 do
		local first = Eden.RIVERS[i].points[1]
		assert(first[1] == Eden.PARTING[1] and first[2] == Eden.PARTING[2], Eden.RIVERS[i].name)
	end
	assert(Eden.RIVERS[2].name == "Pison" and Eden.RIVERS[3].name == "Gihon" and Eden.RIVERS[4].name == "Hiddekel" and Eden.RIVERS[5].name == "Euphrates")
end)

test("every river runs unbroken from its start to the edge", function()
	for _, river in Eden.RIVERS do
		for _, p in river.points do
			assert(Eden.height(p[1], p[2]) <= Eden.BED + 0.01, river.name)
		end
	end
	for i = 2, 5 do
		local last = Eden.RIVERS[i].points[#Eden.RIVERS[i].points]
		assert(math.max(math.abs(last[1]), math.abs(last[2])) > Eden.HALF, Eden.RIVERS[i].name)
	end
end)

test("the four stay apart after they part", function()
	for x = -Eden.HALF, Eden.HALF, 2 do
		for z = -Eden.HALF, Eden.HALF, 2 do
			local far = math.sqrt((x - Eden.PARTING[1]) ^ 2 + (z - Eden.PARTING[2]) ^ 2)
			local shore, which = Eden.shore(x, z)
			if shore < 0 and far > 20 and x > Eden.PARTING[1] then
				assert(which > 1, "the first river goes on past the parting")
			end
		end
	end
end)

test("land is above the water, and dry land has no hidden pools", function()
	for x = -Eden.HALF, Eden.HALF, 2 do
		for z = -Eden.HALF, Eden.HALF, 2 do
			if Eden.shore(x, z) > 2.4 then
				assert(Eden.height(x, z) > 0.2, x .. "," .. z)
			end
		end
	end
end)

test("the banks are sand and the lawns are green", function()
	for _, river in Eden.RIVERS do
		local p = river.points[3]
		assert(Eden.sandy(p[1], p[2]), river.name)
	end
	assert(not Eden.sandy(Eden.MIDST[1], Eden.MIDST[2]) and not Eden.sandy(Eden.SPAWN[1], Eden.SPAWN[2]))
end)

test("the two trees stand in the midst, apart, on level ground", function()
	for _, tree in { Eden.LIFE, Eden.KNOWLEDGE } do
		assert(math.abs(tree[1]) < 12 and math.abs(tree[2]) < 12)
		assert(math.abs(Eden.height(tree[1], tree[2]) - 1.3) < 0.1)
		assert(Eden.shore(tree[1], tree[2]) > 6)
	end
	assert(math.abs(Eden.LIFE[1] - Eden.KNOWLEDGE[1]) > 8)
end)

test("every kind of fruit tree grows, on dry land, with room to walk", function()
	local count, plants = {}, Eden.plants()
	for i, p in plants do
		count[p.kind] = (count[p.kind] or 0) + 1
		assert(Eden.shore(p.at[1], p.at[2]) >= 3)
		for j = i + 1, #plants do
			local q = plants[j]
			assert(math.sqrt((p.at[1] - q.at[1]) ^ 2 + (p.at[2] - q.at[2]) ^ 2) > 5)
		end
	end
	for _, kind in Eden.FRUIT do
		assert((count[kind] or 0) >= 2, kind)
	end
	assert(#plants >= 50 and #plants <= 84, tostring(#plants))
	assert(#Eden.undergrowth() >= 80)
	assert(#Eden.reeds() >= 12, tostring(#Eden.reeds()))
end)

-- Walk over a 1 m grid from the start, on land no steeper than people can climb,
-- and on the stepping stones.
test("every lookout and both trees can be reached on foot, dry", function()
	local half, stones = 72, Eden.stones()
	local height: { [number]: number } = {}
	local function key(x, z)
		return (x + half) * 1000 + z + half
	end
	for x = -half, half do
		for z = -half, half do
			height[key(x, z)] = Eden.height(x, z)
		end
	end
	for _, s in stones do -- a stone top is a hand above the water
		for dx = -1, 1 do
			for dz = -1, 1 do
				local x, z = math.round(s[1]) + dx, math.round(s[2]) + dz
				if math.sqrt((x - s[1]) ^ 2 + (z - s[2]) ^ 2) < 1 then
					height[key(x, z)] = math.max(height[key(x, z)] or -9, 0.25)
				end
			end
		end
	end
	local start = { math.round(Eden.SPAWN[1]), math.round(Eden.SPAWN[2]) }
	local seen, queue = { [key(start[1], start[2])] = true }, { start }
	while #queue > 0 do
		local at = table.remove(queue) :: any
		local h = height[key(at[1], at[2])]
		for dx = -1, 1 do
			for dz = -1, 1 do
				local x, z = at[1] + dx, at[2] + dz
				if math.abs(x) <= half and math.abs(z) <= half then
					local k = key(x, z)
					if not seen[k] and height[k] > 0.1 and math.abs(height[k] - h) < 1 then
						seen[k] = true
						table.insert(queue, { x, z })
					end
				end
			end
		end
	end
	local function reached(at, what)
		local found = false
		for dx = -2, 2 do
			for dz = -2, 2 do
				found = found or seen[key(math.round(at[1]) + dx, math.round(at[2]) + dz)] == true
			end
		end
		assert(found, "cannot walk to " .. what)
	end
	reached(Eden.LIFE, "the tree of life")
	reached(Eden.KNOWLEDGE, "the tree of knowledge")
	for _, lookout in Eden.LOOKOUTS do
		reached(lookout.at, lookout.name)
	end
end)

test("everything drawn is well formed, and stands in the garden", function()
	local names = {}
	for _, s in EdenPlants.build() do
		Palette.rgb(s.color)
		assert(table.find(EdenPlants.GROUPS, s.group) or s.group == EdenPlants.SOFT or s.hidden, s.group)
		for i = 1, 3 do
			assert(s.size[i] > 0 and s.position[i] == s.position[i], s.name)
		end
		assert(math.abs(s.position[1] - Eden.ORIGIN[1]) <= Eden.HALF and math.abs(s.position[3] - Eden.ORIGIN[2]) <= Eden.HALF, s.name)
		if s.ghost or s.hidden then
			assert(not names[s.name], "duplicate " .. s.name)
			names[s.name] = true
		end
	end
	for side = 0, 3 do
		assert(names["EdenWall" .. side])
	end
end)

test("no one eats from the tree of knowledge: it only opens its verse", function()
	for _, it in Interactions do
		if string.find("EdenTreeOfKnowledge", it.part) or string.find("EdenTreeOfLife", it.part) then
			assert(it.reads and not it.gives and it.action == "Read", it.id)
		end
	end
end)

test("the water is heard all along the rivers", function()
	local places = Eden.sounds()
	assert(#places >= 8 and #places <= 24, tostring(#places))
end)

test("every kind of animal is here", function()
	local count = {}
	for _, animal in Animals.HERD do
		count[animal.kind] = (count[animal.kind] or 0) + 1
	end
	for kind in Animals.KINDS do -- the raven and the dove on the wing come only in GEN 8
		assert((count[kind] or 0) >= 1 or kind == "raven" or kind == "dovewing" or kind == "doveleaf", "no " .. kind)
	end
	assert(count.sheep == 5 and count.lion == 2, "missing some of the herd")
end)

test("animals walk smoothly on dry ground, and never into each other", function()
	local last = {}
	for step = 0, 600 do
		local t, at = step * 0.25, {}
		for i, animal in Animals.HERD do
			local kind, p = Animals.KINDS[animal.kind], Animals.pose(i, t)
			at[i] = p
			local q = last[i]
			if q then
				local moved = math.sqrt((p.x - q.x) ^ 2 + (p.z - q.z) ^ 2)
				assert(moved <= kind.speed * 0.25 + 1e-6, animal.kind .. " jumped")
				local turned = math.abs((p.yaw - q.yaw + math.pi) % (math.pi * 2) - math.pi)
				assert(turned < 0.75, animal.kind .. " spun " .. turned)
			end
			if not animal.middle then
				assert(Eden.shore(p.x, p.z) > 1, animal.kind .. " is in the water")
				assert(math.abs(p.y - Eden.height(p.x, p.z)) < 0.08, animal.kind .. " is off the ground")
			end
		end
		if step % 4 == 0 then
			for i = 1, #at do
				for j = i + 1, #at do
					local gap = math.sqrt((at[i].x - at[j].x) ^ 2 + (at[i].z - at[j].z) ^ 2)
					assert(Animals.HERD[i].middle or Animals.HERD[j].middle or gap > 0.3, "two animals meet")
				end
			end
		end
		last = at
	end
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

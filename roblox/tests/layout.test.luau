-- Plain Luau tests for the pure modules (no Roblox needed).
-- Run from the repo root: luau roblox/tests/layout.test.luau
local Palette = require("../src/shared/Palette")
local Layout = require("../src/shared/TestAreaLayout")
local EdenPlants = require("../src/shared/EdenPlants")
local StyleSample = require("../src/shared/StyleSample")
local Scenery = require("../src/shared/Scenery")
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

test("palette sand converts to RGB", function()
	local r, g, b = Palette.rgb("ground")
	assert(r == 0xef and g == 0xd9 and b == 0xa7)
end)

test("unknown palette key errors", function()
	assert(not pcall(Palette.rgb, "neon"))
end)

test("every layout colour is in the palette", function()
	for _, s in Layout.build() do
		Palette.rgb(s.color)
	end
end)

test("layout has ground, 4 walls, 6 steps, 3 ledges, 6 trees, well", function()
	local count = {}
	for _, s in Layout.build() do
		local kind = string.gsub(s.name, "%d+$", "")
		count[kind] = (count[kind] or 0) + 1
	end
	assert(count.Ground == 1 and count.Boundary == 4 and count.Step == 6)
	assert(count.Ledge == 3 and count.Trunk == 6 and count.Well == 1)
end)

test("ledges stay jumpable (max 1.4 m)", function()
	for _, s in Layout.build() do
		if string.find(s.name, "^Ledge") then
			assert(s.size[2] <= 1.4)
		end
	end
end)

test("all solids sit inside the boundary", function()
	local half = Layout.AREA_SIZE / 2
	for _, s in Layout.build() do
		assert(math.abs(s.position[1]) <= half and math.abs(s.position[3]) <= half, s.name)
	end
end)

test("a hidden barrier continues above every boundary wall", function()
	local byName = {}
	for _, s in Layout.build() do
		byName[s.name] = s
	end
	for i = 1, 4 do
		local wall, barrier = byName["Boundary" .. i], byName["Barrier" .. i]
		assert(barrier and barrier.hidden and barrier.collide and not wall.hidden)
		for _, axis in { 1, 3 } do
			assert(barrier.size[axis] == wall.size[axis] and barrier.position[axis] == wall.position[axis])
		end
		local wallTop = wall.position[2] + wall.size[2] / 2
		assert(math.abs(barrier.position[2] - barrier.size[2] / 2 - wallTop) < 1e-6, "gap above wall")
		assert(barrier.size[2] >= 6, "barrier too low")
	end
end)

test("outline groups stay well under Roblox's Highlight limit", function()
	local groups, count = {}, 0
	for _, s in Layout.build() do
		local group = Layout.outlineGroup(s.name)
		if not s.hidden and not groups[group] then
			groups[group] = true
			count += 1
		end
	end
	for _, list in { StyleSample.GROUPS, Scenery.GROUPS } do
		for _, group in list do
			if not groups[group] then
				groups[group] = true
				count += 1
			end
		end
	end
	assert(count == 24, "expected 24 outlines, got " .. count)
	assert(count <= Layout.MAX_OUTLINES - 5, "leave room for characters and props")
	assert(count + #EdenPlants.GROUPS <= Layout.MAX_OUTLINES, "both places together")
	assert(Layout.outlineGroup("Trunk3") == Layout.outlineGroup("Trunk4"))
	assert(Layout.outlineGroup("Step1") ~= Layout.outlineGroup("Step2"))
end)

test("the scroll and the way to the garden stand clear of everything else", function()
	local specs = Layout.build()
	for _, at in { Layout.SCROLL, Layout.EDEN_WAY, Layout.STORY_STONE } do
		for _, s in specs do
			if s.collide and not s.hidden and s.size[1] < 30 and s.size[3] < 30 then
				local dx, dz = math.abs(s.position[1] - at[1]), math.abs(s.position[3] - at[2])
				local own = dx < 0.1 and dz < 0.1
				assert(own or dx > s.size[1] / 2 + 1 or dz > s.size[3] / 2 + 1, s.name .. " is too close")
			end
		end
	end
end)

local function wellFormed(specs: any, groups: { string })
	local names, half = {}, Layout.AREA_SIZE / 2
	for _, s in specs do
		assert(not names[s.name], "duplicate " .. s.name)
		names[s.name] = true
		assert(table.find(groups, s.group) or s.group == StyleSample.SOFT, s.name)
		Palette.rgb(s.color)
		for i = 1, 3 do
			assert(s.size[i] > 0 and s.position[i] == s.position[i], s.name)
		end
		assert(math.abs(s.position[1]) < half and math.abs(s.position[3]) < half, s.name)
		if s.axis then
			local a = s.axis
			assert(math.abs(a[1] ^ 2 + a[2] ^ 2 + a[3] ^ 2 - 1) < 1e-6, s.name)
		end
	end
end

test("the style sample and the scenery are inside the area and well formed", function()
	wellFormed(StyleSample.build(), StyleSample.GROUPS)
	wellFormed(Scenery.build(), Scenery.GROUPS)
end)

test("every ghost has scenery over it, and villagers stand where they are drawn", function()
	local at = {}
	for _, s in Scenery.build() do
		at[s.group] = at[s.group] or {}
		table.insert(at[s.group], s.position)
	end
	for _, s in Layout.build() do
		if s.ghost then
			local covered = false
			for _, p in at[Layout.outlineGroup(s.name)] do
				covered = covered or (math.abs(p[1] - s.position[1]) < 0.3 and math.abs(p[3] - s.position[3]) < 0.3)
			end
			assert(covered, s.name)
		end
	end
end)

test("each jar has one stone, the only one that is just its size", function()
	assert(#Layout.JARS == #Layout.JAR_STONES)
	for _, jar in Layout.JARS do
		local best, gap = nil, math.huge
		for _, stone in Layout.JAR_STONES do
			local extra = stone.width - jar.width
			if extra > 0 and extra < gap then
				best, gap = stone, extra
			end
		end
		assert(best and best.fits == jar.id, jar.id)
	end
end)

test("checkpoints are in the area, stand on something, and do not overlap", function()
	local half, seen = Layout.AREA_SIZE / 2, {}
	for _, c in Layout.CHECKPOINTS do
		assert(not seen[c.id], "duplicate " .. c.id)
		seen[c.id] = true
		local x, y, z = c.at[1], c.at[2], c.at[3]
		assert(math.abs(x) < half and math.abs(z) < half)
		local supported = false
		for _, s in Layout.build() do
			local over = s.shape == "Block" and not s.tiltX and math.abs(s.position[1] - x) < s.size[1] / 2 and math.abs(s.position[3] - z) < s.size[3] / 2
			supported = supported or (over and math.abs(s.position[2] + s.size[2] / 2 - y) < 1e-6)
		end
		assert(supported, c.id .. " floats")
		for _, o in Layout.CHECKPOINTS do
			local dx, dz = o.at[1] - x, o.at[3] - z
			assert(o == c or math.sqrt(dx * dx + dz * dz) > o.radius + c.radius)
		end
	end
end)

test("spawn point is inside the area", function()
	local half = Layout.AREA_SIZE / 2
	assert(math.abs(Layout.SPAWN[1]) < half and math.abs(Layout.SPAWN[3]) < half)
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

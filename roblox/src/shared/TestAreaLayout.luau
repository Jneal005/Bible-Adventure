--!strict
-- Phase 1 test area (Gameplay addition, not a biblical location).
-- Pure data: a list of block and cylinder specs in metres, matching
-- src/world/testArea.ts. The server script turns these into Parts.

export type Spec = {
	name: string,
	shape: "Block" | "Cylinder" | "Ball",
	size: { number }, -- width, height, depth in metres
	position: { number }, -- centre x, y, z in metres
	tiltX: number?, -- rotation about X in radians
	axis: { number }?, -- for cylinders: the direction they run, up if left out
	move: string?, -- how it moves, for Motion.client
	pivot: { number }?, -- the point it moves around
	group: string?, -- outline group, when it is not worked out from the name
	color: string, -- palette key
	collide: boolean,
	hidden: boolean?, -- solid but never drawn
	ghost: boolean?, -- solid, but Scenery draws something nicer over it
	person: number?, -- whose body it is, from StyleSample.PEOPLE
}

local Layout = {}

Layout.AREA_SIZE = 80
Layout.WALL_HEIGHT = 3
-- Roblox characters jump 2 m and then step up, which clears a 3 m wall,
-- so an invisible barrier carries on above each wall.
Layout.BARRIER_HEIGHT = 12
Layout.SPAWN = { 0, 2, -6 }
-- Roblox measures in studs. Roblox's own guidance: 1 stud = 0.28 m.
Layout.STUDS_PER_METRE = 1 / 0.28

-- Roblox draws at most 31 Highlights at once, so outlines are a budget.
Layout.MAX_OUTLINES = 31

-- Parts in the same group share one outline, such as the walls, or the trees. Things that stand apart still each show their own edge.
function Layout.outlineGroup(name: string): string
	if string.find(name, "^Trunk") then
		return "Trees"
	elseif string.find(name, "^Boundary") then
		return "Walls"
	elseif string.find(name, "^Villager") then
		return "Villager"
	end
	if string.find(name, "^Scroll") or string.find(name, "^EdenWay") or string.find(name, "^Story") then
		return "Scroll"
	elseif string.find(name, "^Ledge") then
		return "Ledges"
	elseif string.find(name, "^JarStone") then
		return "JarStones"
	end
	local jar = string.match(name, "^Jar(%d+)")
	if jar then
		return "Jar" .. jar
	end
	local cairn = string.match(name, "^Cairn(%d+)")
	if cairn then
		return "Cairn" .. cairn
	end
	return name
end

Layout.TREES = { { -18, -12 }, { -14, 18 }, { 18, -16 }, { 22, 14 }, { -24, 4 }, { 4, -20 } } -- x, z
Layout.WELL = { -6, -10 } -- x, z
Layout.SCROLL = { 3, -1.5 } -- x, z
Layout.EDEN_WAY = { 5.6, -3.5 } -- x, z; a standing stone that leads to the garden

Layout.STORY_STONE = { -1.6, -1.8 } -- x, z; where the story begins, in sight of the spawn point

-- Places to come back to after a fall. "at" is where the player stands, in
-- metres; the marker is a small pile of stones beside it.
Layout.CHECKPOINTS = {
	{ id = "well", name = "By the well", at = { -9, 0, -10 }, marker = { -10.3, 0, -10 }, radius = 2.2 },
	{ id = "platform", name = "On the high platform", at = { 10, 2, 8 }, marker = { 12.2, 2, 10.2 }, radius = 2.2 },
}

-- The jar puzzle. Each jar starts at its home and belongs on the stone that is
-- a little wider than it is. Sizes and places are in metres.
Layout.JAR_STONE_HEIGHT = 0.12
Layout.JARS = {
	{ id = "middle", width = 0.56, height = 0.72, home = { 4.5, 0, -10 } },
	{ id = "large", width = 0.8, height = 1.02, home = { 7, 0, -9.4 } },
	{ id = "small", width = 0.36, height = 0.46, home = { 9.5, 0, -10 } },
}
Layout.JAR_STONES = {
	{ fits = "large", width = 1.1, at = { 4.5, -14 } },
	{ fits = "small", width = 0.5, at = { 7, -14.4 } },
	{ fits = "middle", width = 0.8, at = { 9.5, -14 } },
}

function Layout.build(): { Spec }
	local specs: { Spec } = {}
	local function add(s: Spec)
		table.insert(specs, s)
	end

	local size = Layout.AREA_SIZE
	local half = size / 2
	add({ name = "Ground", shape = "Block", size = { size, 1, size }, position = { 0, -0.5, 0 }, color = "ground", collide = true })

	local walls = { { 0, half, size, 1 }, { 0, -half, size, 1 }, { half, 0, 1, size }, { -half, 0, 1, size } }
	for i, w in walls do
		add({ name = "Boundary" .. i, shape = "Block", size = { w[3], Layout.WALL_HEIGHT, w[4] }, position = { w[1], Layout.WALL_HEIGHT / 2, w[2] }, color = "brick", collide = true })
		add({
			name = "Barrier" .. i,
			shape = "Block",
			size = { w[3], Layout.BARRIER_HEIGHT, w[4] },
			position = { w[1], Layout.WALL_HEIGHT + Layout.BARRIER_HEIGHT / 2, w[2] },
			color = "brick",
			collide = true,
			hidden = true,
		})
	end

	add({ name = "Platform", shape = "Block", size = { 6, 2, 6 }, position = { 10, 1, 8 }, color = "stone", collide = true })
	add({
		name = "Ramp",
		shape = "Block",
		size = { 3, 0.3, 7 },
		position = { 10, 0.9, 1.9 },
		tiltX = -math.atan2(2, 6.6),
		color = "stone",
		collide = true,
	})

	for i = 0, 5 do
		local h = 0.3 * (i + 1)
		add({ name = "Step" .. i, shape = "Block", size = { 3, h, 1 }, position = { -10, h / 2, 2 + i }, color = "stone", collide = true })
	end

	for i, h in { 0.6, 1.0, 1.4 } do
		add({ name = "Ledge" .. i, shape = "Block", size = { 2.5, h, 2.5 }, position = { -4 + (i - 1) * 4, h / 2, 14 }, color = "brick", collide = true })
	end

	for i, t in Layout.TREES do
		add({ name = "Trunk" .. i, shape = "Cylinder", size = { 0.5, 2.4, 0.5 }, position = { t[1], 1.2, t[2] }, color = "wood", collide = true, ghost = true })
	end

	add({ name = "Well", shape = "Cylinder", size = { 2.2, 0.9, 2.2 }, position = { Layout.WELL[1], 0.45, Layout.WELL[2] }, color = "stone", collide = true })

	for i, c in Layout.CHECKPOINTS do
		local x, y, z = c.marker[1], c.marker[2], c.marker[3]
		add({ name = "Cairn" .. i .. "Low", shape = "Ball", size = { 0.8, 0.4, 0.7 }, position = { x, y + 0.18, z }, color = "stone", collide = true })
		add({ name = "Cairn" .. i .. "Mid", shape = "Ball", size = { 0.56, 0.34, 0.5 }, position = { x + 0.03, y + 0.5, z }, color = "brick", collide = false })
		add({ name = "Cairn" .. i .. "Top", shape = "Ball", size = { 0.36, 0.28, 0.34 }, position = { x - 0.02, y + 0.77, z }, color = "stone", collide = false })
	end

	for i, jar in Layout.JARS do
		local x, y, z = jar.home[1], jar.home[2], jar.home[3]
		local w, h = jar.width, jar.height
		add({ name = "Jar" .. i .. "Body", shape = "Ball", size = { w, h * 0.86, w }, position = { x, y + h * 0.42, z }, color = "brick", collide = true })
		add({ name = "Jar" .. i .. "Neck", shape = "Cylinder", size = { w * 0.42, h * 0.22, w * 0.42 }, position = { x, y + h * 0.85, z }, color = "brick", collide = false })
		add({ name = "Jar" .. i .. "Rim", shape = "Cylinder", size = { w * 0.58, h * 0.07, w * 0.58 }, position = { x, y + h * 0.965, z }, color = "leather", collide = false })
	end
	for i, stone in Layout.JAR_STONES do
		local h = Layout.JAR_STONE_HEIGHT
		add({ name = "JarStone" .. i, shape = "Cylinder", size = { stone.width, h, stone.width }, position = { stone.at[1], h / 2, stone.at[2] }, color = "stone", collide = true })
	end

	-- An open scroll on a low stone: two rolled ends and the sheet between them.
	local sx, sz = Layout.SCROLL[1], Layout.SCROLL[2]
	add({ name = "ScrollStone", shape = "Block", size = { 1.1, 0.7, 0.6 }, position = { sx, 0.35, sz }, color = "stone", collide = true })
	add({ name = "ScrollSheet", shape = "Block", size = { 0.6, 0.02, 0.36 }, position = { sx, 0.72, sz }, color = "cloth", collide = false })
	for i, side in { -1, 1 } do
		add({ name = "ScrollRoll" .. i, shape = "Cylinder", size = { 0.1, 0.42, 0.1 }, position = { sx + side * 0.33, 0.75, sz }, axis = { 0, 0, 1 }, color = "woolTan", collide = false })
	end

	local wx, wz = Layout.EDEN_WAY[1], Layout.EDEN_WAY[2]
	add({ name = "EdenWay", shape = "Block", size = { 0.8, 1.1, 0.4 }, position = { wx, 0.55, wz }, color = "stone", collide = true })
	add({ name = "EdenWayFoot", shape = "Cylinder", size = { 1.2, 0.12, 1.2 }, position = { wx, 0.06, wz }, color = "stoneDark", collide = false })

	-- The story stone: tall, with a red band and a small open scroll on it.
	local tx, tz = Layout.STORY_STONE[1], Layout.STORY_STONE[2]
	add({ name = "StoryStone", shape = "Block", size = { 0.9, 1.5, 0.45 }, position = { tx, 0.75, tz }, color = "stone", collide = true })
	add({ name = "StoryFoot", shape = "Cylinder", size = { 1.4, 0.12, 1.4 }, position = { tx, 0.06, tz }, color = "stoneDark", collide = false })
	add({ name = "StoryBand", shape = "Block", size = { 0.94, 0.1, 0.49 }, position = { tx, 1.32, tz }, color = "red", collide = false })
	add({ name = "StorySheet", shape = "Block", size = { 0.44, 0.56, 0.03 }, position = { tx, 0.92, tz - 0.235 }, color = "cloth", collide = false })

	-- The villager you talk to, facing the spawn point (-Z). Scenery draws him.
	add({ name = "VillagerRobe", shape = "Cylinder", size = { 0.5, 1.5, 0.5 }, position = { -4, 0.75, 1 }, color = "cloth", collide = true, ghost = true })

	return specs
end

return Layout

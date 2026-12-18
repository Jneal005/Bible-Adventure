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
	color: string, -- palette key
	collide: boolean,
	hidden: boolean?, -- solid but never drawn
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

-- Parts in the same group share one outline: the walls together, and each
-- tree's trunk with its crown. Everything else gets its own.
function Layout.outlineGroup(name: string): string
	local tree = string.match(name, "^Trunk(%d+)$") or string.match(name, "^Crown(%d+)$")
	if tree then
		return "Tree" .. tree
	elseif string.find(name, "^Boundary") then
		return "Walls"
	elseif string.find(name, "^Villager") then
		return "Villager"
	end
	return name
end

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

	local trees = { { -18, -12 }, { -14, 18 }, { 18, -16 }, { 22, 14 }, { -24, 4 }, { 4, -20 } }
	for i, t in trees do
		add({ name = "Trunk" .. i, shape = "Cylinder", size = { 0.5, 2.4, 0.5 }, position = { t[1], 1.2, t[2] }, color = "wood", collide = true })
		add({ name = "Crown" .. i, shape = "Ball", size = { 3.2, 2.4, 3.2 }, position = { t[1], 3.3, t[2] }, color = "leaf", collide = false })
	end

	add({ name = "Well", shape = "Cylinder", size = { 2.2, 0.9, 2.2 }, position = { -6, 0.45, -10 }, color = "stone", collide = true })

	-- A placeholder villager made of simple shapes, facing the spawn point (-Z).
	-- Robe, belt, sleeves, hands, head, head cloth and eyes; a real model comes in Phase 3.
	local vx, vz = -4, 1
	add({ name = "VillagerRobe", shape = "Cylinder", size = { 0.46, 1.05, 0.46 }, position = { vx, 0.525, vz }, color = "indigo", collide = true })
	add({ name = "VillagerBelt", shape = "Cylinder", size = { 0.5, 0.06, 0.5 }, position = { vx, 0.62, vz }, color = "leather", collide = false })
	add({ name = "VillagerHead", shape = "Ball", size = { 0.42, 0.44, 0.42 }, position = { vx, 1.22, vz }, color = "skin", collide = false })
	add({ name = "VillagerCloth", shape = "Ball", size = { 0.52, 0.5, 0.48 }, position = { vx, 1.28, vz + 0.07 }, color = "cloth", collide = false })
	for i, dx in { -0.29, 0.29 } do
		add({ name = "VillagerSleeve" .. i, shape = "Ball", size = { 0.2, 0.62, 0.24 }, position = { vx + dx, 0.74, vz }, color = "indigo", collide = false })
		add({ name = "VillagerHand" .. i, shape = "Ball", size = { 0.12, 0.14, 0.12 }, position = { vx + dx, 0.42, vz }, color = "skin", collide = false })
	end
	for i, dx in { -0.08, 0.08 } do
		add({ name = "VillagerEye" .. i, shape = "Ball", size = { 0.05, 0.07, 0.04 }, position = { vx + dx, 1.22, vz - 0.2 }, color = "outline", collide = false })
	end

	return specs
end

return Layout

--!strict
-- Phase 3 style sample for J to approve: one villager, one house, one olive
-- tree, set in a corner of the test area. Pure data, in metres.
-- Setting: a village in Judah, about 700 BC. Sources and labels: STYLE_SAMPLE.md.
-- No named person is shown.

local StyleSample = {}

StyleSample.ORIGIN = { 28, -29 } -- x, z of the house's middle; the front faces +Z
StyleSample.GROUPS = { "SampleHouse", "SamplePerson", "SampleTree" }
StyleSample.SOFT = "SampleGrass" -- grass has no outline, so it stays light
local PERSON = { 2.1, 4.1 } -- from the origin
local function onPerson(x: number, y: number, z: number): { number }
	return { StyleSample.ORIGIN[1] + PERSON[1] + x, y, StyleSample.ORIGIN[2] + PERSON[2] + z }
end
-- Where the villager turns his head and bends his waving arm (world metres).
StyleSample.NECK = onPerson(0, 1.42, 0)
StyleSample.ELBOW = onPerson(0.37, 1.11, 0.06)

type Point = { number }

function StyleSample.build(): { any }
	local specs: { any } = {}
	local count = 0
	local group, gx, gz = "", 0, 0
	local move: string? = nil -- how the parts being added move (see Motion.client)
	local pivot: Point? = nil

	local function start(name: string, x: number, z: number)
		group, gx, gz = name, StyleSample.ORIGIN[1] + x, StyleSample.ORIGIN[2] + z
	end
	local function add(shape: string, size: Point, at: Point, color: string, extra: any?): any
		count += 1
		local spec = {
			name = group .. count,
			group = group,
			shape = shape,
			size = size,
			position = { gx + at[1], at[2], gz + at[3] },
			color = color,
			collide = false,
			move = move,
			pivot = pivot,
		}
		for key, value in extra or {} do
			(spec :: any)[key] = value
		end
		table.insert(specs, spec)
		return spec
	end
	local function ball(size: Point, at: Point, color: string)
		add("Ball", size, at, color)
	end
	-- A round rod from one point to another, with rounded ends.
	local function rod(a: Point, b: Point, radius: number, color: string, plain: boolean?)
		local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
		local length = math.sqrt(dx * dx + dy * dy + dz * dz)
		add("Cylinder", { radius * 2, length, radius * 2 }, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }, color, { axis = { dx / length, dy / length, dz / length } })
		if not plain then
			local d = radius * 2
			ball({ d, d, d }, a, color)
			ball({ d, d, d }, b, color)
		end
	end
	-- A smooth round shape from thin discs. Profile: { height, radius } pairs.
	local function turned(profile: { Point }, color: string, step: number)
		for i = 1, #profile - 1 do
			local y0, r0, y1, r1 = profile[i][1], profile[i][2], profile[i + 1][1], profile[i + 1][2]
			local n = math.max(1, math.ceil((y1 - y0) / step))
			for k = 1, n do
				local r = r0 + (r1 - r0) * (k - 0.5) / n
				local h = (y1 - y0) / n
				add("Cylinder", { r * 2, h, r * 2 }, { 0, y0 + h * (k - 0.5), 0 }, color)
			end
		end
	end
	-- Repeatable unevenness, from -1 to 1.
	local function uneven(n: number): number
		local v = math.sin(n * 12.9898) * 43758.5453
		return (v - math.floor(v)) * 2 - 1
	end

	-- The house -----------------------------------------------------------------
	start("SampleHouse", 0, 0)
	local W, D, H = 5.2, 4.2, 2.55
	local front = D / 2
	add("Block", { W, H, D }, { 0, H / 2, 0 }, "plaster", { collide = true })
	-- Fieldstones along the foot of the walls.
	for side = 1, 3 do
		local length = if side == 1 then W else D
		local n = math.floor(length / 0.42)
		for row = 0, 1 do
			for i = 1, n do
				local seed = side * 100 + row * 40 + i
				local along = -length / 2 + (i - 0.5 + (row * 0.5 - 0.25)) * length / n
				local w, h = length / n * (1.04 + 0.1 * uneven(seed)), 0.3 + 0.05 * uneven(seed + 7)
				local color = if uneven(seed + 3) > 0.35 then "stoneDark" else "stone"
				local y = 0.13 + row * 0.25
				if side == 1 then
					if math.abs(along) > 0.62 then
						ball({ w, h, 0.26 }, { along, y, front }, color)
					end
				else
					ball({ 0.26, h, w }, { (if side == 2 then -1 else 1) * W / 2, y, along }, color)
				end
			end
		end
	end
	-- Places where the plaster has worn off and the mud bricks show.
	for _, patch in { { -1.75, 1.5, 3 }, { 1.95, 0.95, 2 }, { 1.25, 2.1, 2 } } do
		for row = 0, patch[3] - 1 do
			for i = 0, 1 + row % 2 do
				add("Block", { 0.34, 0.13, 0.04 }, { patch[1] + (i - 0.5 - (row % 2) * 0.5) * 0.37, patch[2] + row * 0.16, front + 0.005 }, "brick")
			end
		end
	end
	-- Doorway: dark opening, wooden posts and beam, a woven hanging tied aside.
	add("Block", { 0.96, 1.86, 0.04 }, { 0, 0.93, front + 0.01 }, "shade")
	add("Block", { 0.13, 1.9, 0.16 }, { -0.53, 0.95, front + 0.03 }, "wood")
	add("Block", { 0.13, 1.9, 0.16 }, { 0.53, 0.95, front + 0.03 }, "wood")
	add("Block", { 1.5, 0.17, 0.2 }, { 0, 1.96, front + 0.03 }, "wood")
	add("Block", { 1.16, 0.1, 0.42 }, { 0, 0.05, front + 0.16 }, "stone", { collide = true })
	for i = 0, 3 do
		rod({ -0.42 + i * 0.1, 1.84, front + 0.07 }, { -0.43 + i * 0.045, 0.95, front + 0.09 }, 0.055, if i % 2 == 0 then "red" else "cloth")
		rod({ -0.43 + i * 0.045, 0.95, front + 0.09 }, { -0.46 + i * 0.085, 0.3, front + 0.08 }, 0.055, if i % 2 == 0 then "red" else "cloth")
	end
	rod({ -0.47, 0.96, front + 0.15 }, { -0.25, 0.96, front + 0.15 }, 0.025, "leather")
	-- A small high window.
	add("Block", { 0.42, 0.42, 0.04 }, { 1.65, 1.72, front + 0.01 }, "shade")
	add("Block", { 0.62, 0.09, 0.12 }, { 1.65, 1.98, front + 0.02 }, "wood")
	for i = -1, 1 do
		rod({ 1.65 + i * 0.12, 1.5, front + 0.04 }, { 1.65 + i * 0.12, 1.94, front + 0.04 }, 0.016, "wood", true)
	end
	-- Roof: beam ends, a layer of branches, packed mud, and a low wall around it.
	for i = -5, 5 do
		rod({ i * 0.47, H + 0.02, front - 0.2 }, { i * 0.47, H + 0.02 + 0.012 * uneven(i + 20), front + 0.24 }, 0.07, "wood", true)
	end
	add("Block", { W + 0.22, 0.07, D + 0.22 }, { 0, H + 0.12, 0 }, "straw")
	add("Block", { W + 0.14, 0.16, D + 0.14 }, { 0, H + 0.23, 0 }, "plaster", { collide = true })
	for _, wall in { { 0, D / 2 - 0.02, W + 0.14, 0.2 }, { 0, -D / 2 + 0.02, W + 0.14, 0.2 }, { -W / 2 + 0.02, 0, 0.2, D }, { W / 2 - 0.02, 0, 0.2, D } } do
		add("Block", { wall[3], 0.5, wall[4] }, { wall[1], H + 0.55, wall[2] }, "plaster", { collide = true })
		add("Cylinder", { 0.22, math.max(wall[3], wall[4]), 0.22 }, { wall[1], H + 0.8, wall[2] }, "plaster", { axis = if wall[3] > wall[4] then { 1, 0, 0 } else { 0, 0, 1 } })
	end
	-- A ladder to the roof, a mud bench, and a jar with its stone.
	for _, x in { -2.42, -1.98 } do
		rod({ x, 0, front + 0.85 }, { x, H + 1.0, front + 0.12 }, 0.035, "wood")
	end
	for i = 1, 9 do
		local t = i / 10
		rod({ -2.47, (H + 1) * t, front + 0.85 - 0.73 * t }, { -1.93, (H + 1) * t, front + 0.85 - 0.73 * t }, 0.025, "wood")
	end
	add("Block", { 1.3, 0.36, 0.42 }, { 1.62, 0.18, front + 0.2 }, "plaster", { collide = true })
	ball({ 0.42, 0.5, 0.42 }, { 0.83, 0.3, front + 0.42 }, "brick")
	start("SampleHouse", 0.83, front + 0.42)
	turned({ { 0.5, 0.09 }, { 0.6, 0.08 }, { 0.64, 0.12 } }, "brick", 0.03)

	-- The olive tree --------------------------------------------------------------
	start("SampleTree", -4.9, 2.4)
	-- An old trunk, wide at the foot and twisted, parting in three.
	local trunk = { { 0, 0, 0, 0.36 }, { 0.05, 0.35, 0.02, 0.27 }, { -0.04, 0.7, 0.05, 0.24 }, { 0.03, 1.05, 0, 0.23 } }
	for i = 1, #trunk - 1 do
		local a, b = trunk[i], trunk[i + 1]
		for k = 0, 4 do
			local t = k / 4
			local r = a[4] + (b[4] - a[4]) * t
			ball({ r * 2, 0.3, r * 1.8 }, { a[1] + (b[1] - a[1]) * t, math.max(0.1, a[2] + (b[2] - a[2]) * t), a[3] + (b[3] - a[3]) * t }, "bark")
		end
	end
	for i = 0, 4 do
		local angle = i * 1.257 + 0.4
		rod({ math.cos(angle) * 0.46, 0.02, math.sin(angle) * 0.42 }, { math.cos(angle + 0.5) * 0.2, 0.75, math.sin(angle + 0.5) * 0.18 }, 0.07, if i % 2 == 0 then "bark" else "barkDark")
	end
	for _, limb in { { -0.75, 1.95, 0.15 }, { 0.7, 2.0, -0.1 }, { 0.05, 2.15, -0.4 }, { 0.1, 1.85, 0.6 } } do
		local mid = { limb[1] * 0.45, 1.5, limb[3] * 0.4 }
		rod({ 0.02, 1.0, 0 }, mid, 0.13, "bark")
		rod(mid, limb, 0.085, "bark")
	end
	move = "leaves"
	-- Leaves in soft clumps: shaded below, silver-green above.
	local clumps = {
		{ -1.0, 2.2, 0.2, 1.5 }, { 1.0, 2.25, -0.05, 1.5 }, { 0, 2.3, 0.75, 1.4 }, { 0, 2.35, -0.8, 1.45 },
		{ -0.55, 2.8, -0.1, 1.5 }, { 0.6, 2.85, 0.15, 1.45 }, { 0.05, 3.15, 0, 1.25 },
	}
	for i, c in clumps do
		pivot = { gx + c[1], c[2], gz + c[3] }
		ball({ c[4], c[4] * 0.62, c[4] }, { c[1], c[2] - 0.1, c[3] }, "oliveShade")
		ball({ c[4] * 0.98, c[4] * 0.6, c[4] * 0.98 }, { c[1], c[2], c[3] }, "olive")
		for k = 0, 3 do
			local angle = i * 2.1 + k * 1.6
			ball({ 0.5, 0.26, 0.5 }, { c[1] + math.cos(angle) * c[4] * 0.26, c[2] + c[4] * 0.235, c[3] + math.sin(angle) * c[4] * 0.26 }, "oliveLight")
		end
		for k = 0, 4 do
			local angle = i * 1.3 + k * 1.257
			ball({ 0.07, 0.095, 0.07 }, { c[1] + math.cos(angle) * c[4] * 0.475, c[2] - 0.12, c[3] + math.sin(angle) * c[4] * 0.475 }, "fruit")
		end
	end

	move, pivot = nil, nil

	-- The villager ------------------------------------------------------------------
	start("SamplePerson", PERSON[1], PERSON[2])
	for _, side in { -1, 1 } do
		local x = side * 0.1
		rod({ x, 0.12, 0 }, { x, 0.5, 0 }, 0.055, "skin")
		ball({ 0.12, 0.1, 0.25 }, { x, 0.07, 0.05 }, "skin")
		add("Block", { 0.13, 0.025, 0.27 }, { x, 0.0125, 0.05 }, "leather")
		ball({ 0.13, 0.05, 0.05 }, { x, 0.105, 0.07 }, "leather")
		add("Cylinder", { 0.125, 0.03, 0.125 }, { x, 0.17, 0 }, "leather")
	end
	-- Long belted tunic of undyed wool, with woven bands at the hem.
	turned({ { 0.36, 0.255 }, { 0.44, 0.258 }, { 0.96, 0.185 }, { 1.04, 0.182 }, { 1.22, 0.198 } }, "cloth", 0.035)
	turned({ { 1.22, 0.198 }, { 1.3, 0.185 }, { 1.35, 0.15 }, { 1.39, 0.085 } }, "cloth", 0.008)
	turned({ { 0.4, 0.264 }, { 0.44, 0.263 } }, "red", 0.02)
	turned({ { 0.47, 0.26 }, { 0.495, 0.257 } }, "indigo", 0.02)
	turned({ { 0.96, 0.196 }, { 1.03, 0.194 } }, "leather", 0.035)
	for i = -1, 1 do
		rod({ 0.05 + i * 0.016, 0.97, 0.195 }, { 0.055 + i * 0.026, 0.72, 0.225 }, 0.011, "leather")
	end
	move = "chest"
	ball({ 0.5, 0.19, 0.29 }, { 0, 1.285, 0 }, "cloth")
	-- Mantle: over one shoulder, across the chest, and down the back.
	for i = 0, 2 do
		local path = { { -0.24, 1.31, 0.09 }, { -0.14, 1.255, 0.175 }, { -0.02, 1.17, 0.21 }, { 0.1, 1.08, 0.185 }, { 0.19, 1.0, 0.09 }, { 0.2, 0.97, -0.04 } }
		for k = 1, #path - 1 do
			local a, b = path[k], path[k + 1]
			rod({ a[1] + i * 0.03, a[2] + i * 0.045, a[3] - i * 0.012 }, { b[1] + i * 0.03, b[2] + i * 0.045, b[3] - i * 0.012 }, 0.036, if i == 1 then "indigoLight" else "indigo")
		end
	end
	ball({ 0.25, 0.17, 0.32 }, { -0.19, 1.325, -0.02 }, "indigo")
	ball({ 0.5, 0.98, 0.17 }, { -0.01, 0.9, -0.155 }, "indigo")
	-- One arm at rest, one raised in greeting.
	rod({ -0.25, 1.28, 0 }, { -0.32, 1.06, 0.01 }, 0.05, "skin")
	rod({ -0.32, 1.06, 0.01 }, { -0.28, 0.85, 0.11 }, 0.043, "skin")
	ball({ 0.095, 0.12, 0.1 }, { -0.275, 0.8, 0.13 }, "skin")
	rod({ 0.25, 1.28, 0 }, { 0.37, 1.11, 0.06 }, 0.05, "skin")
	move = "forearm"
	rod({ 0.37, 1.11, 0.06 }, { 0.43, 1.36, 0.16 }, 0.043, "skin")
	ball({ 0.1, 0.11, 0.06 }, { 0.44, 1.43, 0.18 }, "skin")
	for i = -1, 2 do
		rod({ 0.43 + i * 0.022, 1.46, 0.18 }, { 0.43 + i * 0.03, 1.53, 0.185 }, 0.0125, "skin")
	end
	rod({ 0.4, 1.42, 0.19 }, { 0.372, 1.465, 0.2 }, 0.0125, "skin")
	move = "chest"
	for _, side in { -1, 1 } do
		ball({ 0.16, 0.17, 0.17 }, { side * 0.255, 1.255, 0.005 }, "cloth")
	end
	-- Head: a little large, with a short beard.
	rod({ 0, 1.34, 0 }, { 0, 1.46, 0 }, 0.06, "skin", true)
	move = "head"
	ball({ 0.34, 0.37, 0.33 }, { 0, 1.58, 0 }, "skin")
	ball({ 0.28, 0.17, 0.24 }, { 0, 1.45, 0.045 }, "hair")
	ball({ 0.15, 0.1, 0.06 }, { 0, 1.425, 0.145 }, "hairLight")
	for _, side in { -1, 1 } do
		ball({ 0.05, 0.09, 0.06 }, { side * 0.17, 1.57, 0 }, "skin")
		ball({ 0.05, 0.17, 0.12 }, { side * 0.15, 1.52, 0.03 }, "hair")
		move = "eye"
		ball({ 0.076, 0.092, 0.03 }, { side * 0.066, 1.59, 0.15 }, "white")
		ball({ 0.046, 0.064, 0.026 }, { side * 0.062, 1.587, 0.162 }, "hair")
		ball({ 0.016, 0.018, 0.012 }, { side * 0.062 + 0.01, 1.602, 0.175 }, "white")
		move = "head"
		rod({ side * 0.036, 1.664, 0.153 }, { side * 0.075, 1.67, 0.146 }, 0.009, "hair")
		rod({ side * 0.075, 1.67, 0.146 }, { side * 0.11, 1.655, 0.132 }, 0.009, "hair")
		rod({ side * 0.008, 1.508, 0.172 }, { side * 0.066, 1.493, 0.155 }, 0.012, "hair")
	end
	ball({ 0.055, 0.08, 0.07 }, { 0, 1.545, 0.17 }, "skin")
	rod({ -0.034, 1.484, 0.168 }, { 0, 1.474, 0.175 }, 0.009, "lip")
	rod({ 0, 1.474, 0.175 }, { 0.034, 1.484, 0.168 }, 0.009, "lip")
	-- Head scarf, wound round, with its fringed end by the ear.
	ball({ 0.385, 0.25, 0.38 }, { 0, 1.712, -0.02 }, "cloth")
	ball({ 0.31, 0.3, 0.14 }, { 0, 1.52, -0.13 }, "cloth")
	for i = 0, 11 do
		local a, b = i * math.pi / 6, (i + 1) * math.pi / 6
		rod({ math.cos(a) * 0.176, 1.7 + 0.012 * math.cos(a), math.sin(a) * 0.174 - 0.01 }, { math.cos(b) * 0.176, 1.7 + 0.012 * math.cos(b), math.sin(b) * 0.174 - 0.01 }, 0.03, if i % 2 == 0 then "red" else "cloth")
	end
	ball({ 0.055, 0.26, 0.11 }, { 0.185, 1.555, -0.05 }, "cloth")
	for i = -1, 1 do
		rod({ 0.19, 1.45, -0.05 + i * 0.03 }, { 0.195, 1.385, -0.05 + i * 0.036 }, 0.009, "red")
	end

	-- Dry grass in tufts, thicker by the walls and the tree -------------------------
	start(StyleSample.SOFT, 0, 0)
	move = "grass"
	local tufts = {
		{ -3.2, 2.4 }, { -2.9, 1.2 }, { 2.9, 2.7 }, { 3.2, 1.5 }, { 3.0, -0.4 }, { -5.8, 2.9 }, { -4.2, 3.3 }, { -5.3, 1.5 }, { -4.0, 1.7 },
		{ -6.6, 4.6 }, { -2.4, 5.6 }, { 4.4, 4.0 }, { 5.6, 6.2 }, { -7.6, 2.2 }, { 1.0, 7.4 }, { -4.6, 7.2 }, { 3.6, 8.4 }, { -8.4, 5.8 }, { 6.6, 3.0 }, { -1.6, 9.2 },
	}
	for i, tuft in tufts do
		pivot = { gx + tuft[1], 0, gz + tuft[2] }
		local n = 8 + i % 4
		for k = 1, n do
			local angle = k * 2.4 + i
			local lean = 0.08 + 0.1 * math.abs(uneven(i * 10 + k))
			local tall = 0.2 + 0.2 * math.abs(uneven(i * 20 + k))
			local foot = { tuft[1] + math.cos(angle) * 0.05, 0, tuft[2] + math.sin(angle) * 0.05 }
			rod(foot, { foot[1] + math.cos(angle) * lean, tall, foot[3] + math.sin(angle) * lean }, 0.0065, if k % 3 == 0 then "straw" else "grass", true)
		end
	end
	-- A few small stones.
	move, pivot = nil, nil
	for i = 1, 14 do
		local w = 0.09 + 0.06 * math.abs(uneven(i + 60))
		ball({ w * 1.4, w * 0.7, w }, { uneven(i) * 7, w * 0.2, 5.5 + uneven(i + 30) * 3 }, if i % 2 == 0 then "stone" else "stoneDark")
	end

	return specs
end

return StyleSample

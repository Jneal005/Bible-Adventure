--!strict
-- Phase 3 style sample, whose look J approved: one villager, one house, one
-- olive tree, set in a corner of the test area. Pure data, in metres.
-- Setting: a village in Judah, about 700 BC. Sources and labels: STYLE_SAMPLE.md.
-- No named person is shown.

local Shapes = require("./Shapes")
local Person = require("./Person")

local StyleSample = {}

StyleSample.ORIGIN = { 28, -29 } -- x, z of the house's middle; the front faces +Z
StyleSample.GROUPS = { "SampleHouse", "SamplePerson", "SampleTree" }
StyleSample.SOFT = "Grass" -- grass has no outline, so it stays light
-- Villagers: where they stand (x, z), and whether they face -Z instead of +Z.
StyleSample.PEOPLE = {
	{ group = "SamplePerson", at = { 30.1, -24.9 }, turned = false },
	{ group = "Villager", at = { -4, 1 }, turned = true },
}

type Point = { number }

function StyleSample.build(): { any }
	local kit = Shapes()
	local start, add, ball, rod, turned, uneven = kit.start, kit.add, kit.ball, kit.rod, kit.turned, kit.uneven
	local ox, oz = StyleSample.ORIGIN[1], StyleSample.ORIGIN[2]

	-- The house -----------------------------------------------------------------
	start("SampleHouse", ox, oz)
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
	start("SampleTree", ox + -4.9, oz + 2.4)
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
	kit.move = "leaves"
	-- Leaves in soft clumps: shaded below, silver-green above.
	local clumps = {
		{ -1.0, 2.2, 0.2, 1.5 }, { 1.0, 2.25, -0.05, 1.5 }, { 0, 2.3, 0.75, 1.4 }, { 0, 2.35, -0.8, 1.45 },
		{ -0.55, 2.8, -0.1, 1.5 }, { 0.6, 2.85, 0.15, 1.45 }, { 0.05, 3.15, 0, 1.25 },
	}
	local tx, tz = ox - 4.9, oz + 2.4 -- the tree
	for i, c in clumps do
		kit.pivot = { tx + c[1], c[2], tz + c[3] }
		-- The shaded underside stays still and casts the shadow for the moving leaves.
		add("Ball", { c[4], c[4] * 0.62, c[4] }, { c[1], c[2] - 0.1, c[3] }, "leafDark", { move = false })
		ball({ c[4] * 0.98, c[4] * 0.6, c[4] * 0.98 }, { c[1], c[2], c[3] }, "leaf")
		for k = 0, 3 do
			local angle = i * 2.1 + k * 1.6
			ball({ 0.5, 0.26, 0.5 }, { c[1] + math.cos(angle) * c[4] * 0.26, c[2] + c[4] * 0.235, c[3] + math.sin(angle) * c[4] * 0.26 }, "leafLight")
		end
		for k = 0, 4 do
			local angle = i * 1.3 + k * 1.257
			ball({ 0.07, 0.095, 0.07 }, { c[1] + math.cos(angle) * c[4] * 0.475, c[2] - 0.12, c[3] + math.sin(angle) * c[4] * 0.475 }, "fruit")
		end
	end

	kit.move, kit.pivot = nil, nil

	-- The villager ------------------------------------------------------------------
	local who = StyleSample.PEOPLE[1]
	start(who.group, who.at[1], who.at[2], who.turned)
	kit.person = 1
	Person.draw(kit, "indigo", "indigoLight")
	kit.person = nil

	-- Dry grass in tufts, thicker by the walls and the tree -------------------------
	local tufts = {
		{ -3.2, 2.4 }, { -2.9, 1.2 }, { 2.9, 2.7 }, { 3.2, 1.5 }, { 3.0, -0.4 }, { -5.8, 2.9 }, { -4.2, 3.3 }, { -5.3, 1.5 }, { -4.0, 1.7 },
		{ -6.6, 4.6 }, { -2.4, 5.6 }, { 4.4, 4.0 }, { 5.6, 6.2 }, { -7.6, 2.2 }, { 1.0, 7.4 }, { -4.6, 7.2 }, { 3.6, 8.4 }, { -8.4, 5.8 }, { 6.6, 3.0 }, { -1.6, 9.2 },
	}
	for i, tuft in tufts do
		kit.tuft(ox + tuft[1], oz + tuft[2], i)
	end
	-- A few small stones.
	start(StyleSample.SOFT, ox, oz)
	for i = 1, 14 do
		local w = 0.09 + 0.06 * math.abs(uneven(i + 60))
		ball({ w * 1.4, w * 0.7, w }, { uneven(i) * 7, w * 0.2, 5.5 + uneven(i + 30) * 3 }, if i % 2 == 0 then "stone" else "stoneDark")
	end

	return kit.specs
end

return StyleSample

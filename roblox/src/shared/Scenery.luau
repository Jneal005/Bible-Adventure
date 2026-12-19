--!strict
-- How the rest of the test area looks: olive trees, a stone-ringed well, the
-- villager you talk to, and dry grass. Pure data, in metres. These shapes cover
-- the simple solid ones in TestAreaLayout, which still do the bumping.
-- All of it is Creative reconstruction (STYLE_SAMPLE.md).

local Shapes = require("./Shapes")
local Person = require("./Person")
local Layout = require("./TestAreaLayout")
local StyleSample = require("./StyleSample")

local Scenery = {}

Scenery.GROUPS = { "Trees", "Villager", "Well" }

-- A plain olive tree: fewer shapes than the one in the style sample.
local function tree(kit: any, x: number, z: number, seed: number)
	local ball, rod = kit.ball, kit.rod
	kit.start("Trees", x, z)
	local lean = 0.08 * kit.uneven(seed)
	rod({ 0, 0, 0 }, { lean, 1.35, 0 }, 0.21, "bark")
	for k = 0, 4 do -- old roots, wide at the foot
		local angle = k * 1.257 + seed
		rod({ math.cos(angle) * 0.42, 0.02, math.sin(angle) * 0.4 }, { math.cos(angle + 0.5) * 0.14 + lean * 0.6, 0.85, math.sin(angle + 0.5) * 0.14 }, 0.1, if k % 2 == 0 then "bark" else "barkDark")
	end
	local clumps = { { 0, 3.1, 0, 2.0 } }
	for k = 0, 3 do
		local angle = seed * 1.7 + k * math.pi / 2
		local out = 0.95 + 0.12 * kit.uneven(seed * 5 + k)
		local cx, cz = math.cos(angle) * out, math.sin(angle) * out
		rod({ 0, 1.25, 0 }, { cx * 0.8, 2.05, cz * 0.8 }, 0.1, "bark", true)
		table.insert(clumps, { cx, 2.45 + 0.15 * kit.uneven(seed * 3 + k), cz, 1.75 + 0.15 * kit.uneven(seed + k * 4) })
	end
	for k, c in clumps do
		local w = c[4]
		kit.move, kit.pivot = nil, nil
		ball({ w, w * 0.62, w }, { c[1], c[2] - 0.1, c[3] }, "leafDark")
		kit.move, kit.pivot = "leaves", { x + c[1], c[2], z + c[3] }
		ball({ w * 0.98, w * 0.6, w * 0.98 }, { c[1], c[2], c[3] }, "leaf")
		for j = 0, 1 do
			local angle = seed + k * 2.1 + j * 2.6
			ball({ 0.65, 0.3, 0.65 }, { c[1] + math.cos(angle) * w * 0.22, c[2] + w * 0.23, c[3] + math.sin(angle) * w * 0.22 }, "leafLight")
		end
	end
	kit.move, kit.pivot = nil, nil
end

function Scenery.build(): { any }
	local kit = Shapes()

	for i, at in Layout.TREES do
		tree(kit, at[1], at[2], i)
	end

	-- The well: two rings of fieldstones and a dark mouth.
	kit.start("Well", Layout.WELL[1], Layout.WELL[2])
	for row = 0, 1 do
		for i = 1, 15 do
			local angle = (i + row * 0.5) * math.pi * 2 / 15
			local seed = row * 20 + i
			local color = if kit.uneven(seed) > 0.3 then "stoneDark" else "stone"
			kit.ball({ 0.46, 0.44 + 0.05 * kit.uneven(seed + 5), 0.46 }, { math.cos(angle) * 0.98, 0.22 + row * 0.42, math.sin(angle) * 0.98 }, color)
		end
	end
	kit.add("Cylinder", { 1.5, 0.02, 1.5 }, { 0, 0.9, 0 }, "shade")

	local who = StyleSample.PEOPLE[2]
	kit.start(who.group, who.at[1], who.at[2], who.turned)
	kit.person = 2
	Person.draw(kit, "wool", "woolLight")
	kit.person = nil

	for i, at in Scenery.TUFTS do
		kit.tuft(at[1], at[2], i + 40)
	end
	return kit.specs
end

-- Where grass grows: round the trees, the well, and here and there.
Scenery.TUFTS = {
	{ -17.2, -11.4 }, { -18.9, -12.7 }, { -13.2, 18.8 }, { -14.8, 17.3 }, { 18.9, -15.4 }, { 17.2, -16.8 }, { 22.8, 14.9 }, { 21.1, 13.5 },
	{ -23.2, 4.8 }, { -24.9, 3.3 }, { 4.9, -19.3 }, { 3.1, -20.7 }, { -7.6, -11.2 }, { -4.6, -11.4 }, { -11.2, -9.2 }, { 1.8, 5.2 },
	{ -7.4, 6.4 }, { 14.6, 4.2 }, { 6.2, 11.6 }, { -2.2, 17.2 }, { 12.4, -6.8 }, { 1.6, -15.2 }, { -14.2, -3.4 }, { 15.8, -24.6 },
}

return Scenery

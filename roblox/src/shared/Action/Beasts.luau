--!strict
-- How the practice ground's animals and posts look: simple rounded shapes, our
-- own designs, facing +Z. Pure, in metres. The lion is the garden's own.

type Kit = any
type At = { number }
type Part = (string, At?) -> ()

local Beasts = {}
local draw: { [string]: (Kit, Part) -> () } = {}

local function legs(kit: Kit, part: Part, high: number, w: number, l: number, r: number, color: string)
	for i, side in { -1, 1 } do
		for j, fore in { -1, 1 } do
			local x, z = side * w, fore * l
			part(if i == j then "legA" else "legB", { x, high, z })
			kit.rod({ x, high, z }, { x, r, z }, r, color, true)
			kit.ball({ r * 2.4, r * 1.8, r * 3 }, { x, r * 0.9, z + r * 0.4 }, color)
		end
	end
end
local function pair(kit: Kit, size: At, at: At, color: string)
	for _, side in { -1, 1 } do
		kit.ball({ size[1], size[2], size[3] }, { side * at[1], at[2], at[3] }, color)
	end
end

function draw.wolf(kit, part)
	legs(kit, part, 0.52, 0.13, 0.36, 0.05, "wolf")
	part("body")
	kit.ball({ 0.38, 0.44, 1.15 }, { 0, 0.64, 0 }, "wolf")
	kit.ball({ 0.42, 0.48, 0.5 }, { 0, 0.68, 0.3 }, "wolfLight") -- ruff
	kit.ball({ 0.16, 0.18, 0.62 }, { 0, 0.58, -0.74 }, "wolf")
	part("head", { 0, 0.78, 0.5 })
	kit.ball({ 0.28, 0.27, 0.34 }, { 0, 0.88, 0.62 }, "wolf")
	kit.ball({ 0.14, 0.13, 0.32 }, { 0, 0.83, 0.83 }, "wolfLight")
	kit.ball({ 0.06, 0.05, 0.06 }, { 0, 0.86, 0.99 }, "hoof")
	pair(kit, { 0.08, 0.2, 0.06 }, { 0.09, 1.04, 0.56 }, "wolf")
	pair(kit, { 0.04, 0.05, 0.04 }, { 0.08, 0.92, 0.77 }, "hoof")
end

function draw.boar(kit, part)
	legs(kit, part, 0.36, 0.15, 0.34, 0.055, "boar")
	part("body")
	kit.ball({ 0.52, 0.6, 1.2 }, { 0, 0.58, 0 }, "boar")
	kit.ball({ 0.12, 0.34, 0.8 }, { 0, 0.82, 0.1 }, "oxDark") -- bristles along the back
	kit.rod({ 0, 0.62, -0.58 }, { 0.05, 0.46, -0.7 }, 0.02, "boar")
	part("head", { 0, 0.6, 0.5 })
	kit.ball({ 0.38, 0.42, 0.5 }, { 0, 0.58, 0.66 }, "boar")
	kit.ball({ 0.2, 0.2, 0.36 }, { 0, 0.48, 0.93 }, "boar")
	kit.ball({ 0.17, 0.17, 0.06 }, { 0, 0.48, 1.1 }, "wool")
	pair(kit, { 0.1, 0.17, 0.06 }, { 0.15, 0.82, 0.6 }, "boar")
	pair(kit, { 0.04, 0.05, 0.04 }, { 0.12, 0.66, 0.86 }, "hoof")
	for _, side in { -1, 1 } do
		kit.chain({ { side * 0.09, 0.42, 0.98 }, { side * 0.15, 0.47, 1.02 }, { side * 0.15, 0.56, 1 } }, 0.02, { "horn" })
	end
end

function draw.bear(kit, part)
	legs(kit, part, 0.6, 0.24, 0.5, 0.13, "bear")
	part("body")
	kit.ball({ 0.95, 1, 1.75 }, { 0, 0.98, 0 }, "bear")
	kit.ball({ 0.85, 0.85, 0.8 }, { 0, 1.18, 0.4 }, "bear") -- shoulders
	kit.ball({ 0.16, 0.14, 0.14 }, { 0, 1.12, -0.88 }, "bear")
	part("head", { 0, 1.2, 0.75 })
	kit.ball({ 0.56, 0.52, 0.58 }, { 0, 1.3, 1.02 }, "bear")
	kit.ball({ 0.27, 0.23, 0.34 }, { 0, 1.2, 1.33 }, "wool")
	kit.ball({ 0.11, 0.08, 0.07 }, { 0, 1.26, 1.5 }, "hoof")
	pair(kit, { 0.17, 0.17, 0.09 }, { 0.21, 1.55, 0.94 }, "bear")
	pair(kit, { 0.05, 0.06, 0.05 }, { 0.12, 1.37, 1.27 }, "hoof")
end

-- A bundle of straw on a post, to practise on.
function draw.target(kit, part)
	part("body")
	kit.rod({ 0, 0, 0 }, { 0, 1.9, 0 }, 0.07, "bark")
	kit.add("Cylinder", { 0.55, 1.05, 0.55 }, { 0, 1.2, 0 }, "straw")
	for _, y in { 0.86, 1.2, 1.54 } do
		kit.add("Cylinder", { 0.59, 0.06, 0.59 }, { 0, y, 0 }, "bark")
	end
end

Beasts.KINDS = { "wolf", "boar", "bear", "target" }

-- Draws one at 0, 0, with each part tied to how it moves.
function Beasts.draw(kit: Kit, kind: string)
	draw[kind](kit, function(move: string, pivot: At?)
		kit.move, kit.pivot = move, pivot or { 0, 0, 0 }
	end)
	kit.move, kit.pivot = nil, nil
end

return Beasts

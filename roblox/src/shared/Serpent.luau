--!strict
-- The serpent of GEN 3, an original design. The text does not say how it looked
-- before GEN 3:14 and readers differ, so until then only its head and neck are
-- seen among leaves; after that verse it goes on its belly. Metres, facing +Z.

local Serpent = {}

local BACK, BELLY = "serpent", "serpentLight"

local function head(kit: any, x: number, y: number, z: number)
	local ball = kit.ball
	ball({ 0.19, 0.13, 0.27 }, { x, y, z }, BACK)
	ball({ 0.15, 0.07, 0.24 }, { x, y - 0.035, z + 0.01 }, BELLY)
	for _, side in { -1, 1 } do
		ball({ 0.05, 0.055, 0.06 }, { x + side * 0.072, y + 0.035, z + 0.05 }, "lifeFruit")
		ball({ 0.022, 0.05, 0.03 }, { x + side * 0.088, y + 0.037, z + 0.064 }, "hoof")
	end
end

-- A smooth neck from a to b, sagging out through m.
local function neck(kit: any, a: { number }, m: { number }, b: { number }, thick: number)
	for k = 0, 11 do
		local t = k / 11
		local at = {}
		for axis = 1, 3 do
			at[axis] = (1 - t) ^ 2 * a[axis] + 2 * t * (1 - t) * m[axis] + t * t * b[axis]
		end
		local d = thick * (1 - 0.3 * t)
		kit.ball({ d, d * 1.15, d }, at, BACK)
		kit.ball({ d * 0.72, d * 0.9, d * 0.8 }, { at[1], at[2] - d * 0.16, at[3] + d * 0.12 }, if k % 2 == 0 then BELLY else BACK)
	end
end

-- Coming out of the crown of the tree of knowledge (EdenPlants). Drawn from the
-- foot of that tree.
Serpent.TREE_HEAD = { 0.35, 2.4, 2.2 }
function Serpent.tree(kit: any)
	local h = Serpent.TREE_HEAD
	kit.move, kit.pivot = "head", { 0, 3.2, 1.7 }
	neck(kit, { -0.25, 3.25, 1.5 }, { 0.2, 2.9, 2.35 }, { h[1], h[2], h[3] - 0.1 }, 0.17)
	head(kit, h[1], h[2], h[3])
	kit.move, kit.pivot = nil, nil
	for k = 0, 2 do -- leaves in front of where it comes out
		kit.ball({ 0.75, 0.5, 0.6 }, { -0.5 + k * 0.5, 3.15 + 0.06 * kit.uneven(k), 1.75 - 0.15 * k }, if k % 2 == 0 then "knowLeaf" else "knowLeafLight")
	end
end

-- In a low bush, while the LORD God speaks.
function Serpent.bush(kit: any)
	kit.move, kit.pivot = "head", { 0, 0.7, 0 }
	neck(kit, { 0, 0.6, -0.05 }, { 0, 1.1, -0.1 }, { 0, 1.12, 0.12 }, 0.16)
	head(kit, 0, 1.13, 0.24)
	kit.move, kit.pivot = nil, nil
	kit.ball({ 1.4, 0.95, 1.1 }, { 0, 0.4, 0 }, "leafDark")
	for row = 0, 1 do
		for k = 0, 8 do
			local a = math.pi * 2 * (k + row * 0.5) / 9
			local w = 0.4 + 0.08 * kit.uneven(row * 9 + k)
			local out = 0.68 - row * 0.2
			kit.ball({ w, w * 0.8, w }, { math.sin(a) * out, 0.25 + row * 0.38, math.cos(a) * out * 0.8 }, ({ "leaf", "figLeaf", "leafDark" })[(k + row) % 3 + 1])
		end
	end
end

-- On its belly (GEN 3:14): one link after another, moved by Cast.
Serpent.LINKS = 18
Serpent.SPACING = 0.1
function Serpent.belly(kit: any)
	for k = 1, Serpent.LINKS do
		local t = (k - 1) / (Serpent.LINKS - 1)
		local thick = 0.15 * math.min(1, 0.75 + t * 2) * (1 - 0.85 * t ^ 3)
		kit.move, kit.pivot = "link" .. k, { 0, 0, -(k - 1) * Serpent.SPACING }
		if k == 1 then
			head(kit, 0, 0.08, 0.08)
		end
		kit.ball({ thick, thick, Serpent.SPACING * 1.9 }, { 0, thick / 2, -(k - 1) * Serpent.SPACING }, if k % 4 == 0 then BELLY else BACK)
	end
	kit.move, kit.pivot = nil, nil
end

return Serpent

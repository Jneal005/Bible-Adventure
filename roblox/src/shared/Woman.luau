--!strict
-- The woman as Adam first sees her (GEN 2:22-25). Modest framing is our choice
-- (Gameplay addition, J to confirm): she stands behind flowering bushes, so only
-- her face and long hair are drawn. There is nothing else behind the leaves.
-- How she looks is Creative reconstruction. Drawn facing +Z, in metres.

local Woman = {}

Woman.AT = { 0, -4.7 } -- where she stands, in front of Naming.STAND
Woman.NECK = { 0, 1.36, 0 }

local SKIN, HAIR, LIGHT = "skin3", "hair", "hairLight"

function Woman.draw(kit: any)
	local ball, rod, chain = kit.ball, kit.rod, kit.chain
	-- Long hair, down the back and over both shoulders to below the leaves.
	for _, side in { -1, 1 } do
		ball({ 0.3, 0.62, 0.34 }, { side * 0.17, 1.12, 0.02 }, HAIR)
		ball({ 0.15, 0.6, 0.12 }, { side * 0.1, 1.14, 0.15 }, LIGHT)
	end
	ball({ 0.52, 0.8, 0.26 }, { 0, 1.15, -0.1 }, HAIR)
	rod({ 0, 1.3, 0.02 }, { 0, 1.44, 0.01 }, 0.052, SKIN, true)
	kit.move = "head"
	ball({ 0.32, 0.36, 0.31 }, { 0, 1.57, 0 }, SKIN)
	ball({ 0.39, 0.3, 0.36 }, { 0, 1.68, -0.045 }, HAIR)
	ball({ 0.36, 0.46, 0.2 }, { 0, 1.5, -0.12 }, HAIR)
	for _, side in { -1, 1 } do
		ball({ 0.17, 0.13, 0.12 }, { side * 0.085, 1.725, 0.105 }, LIGHT) -- parted in the middle
		ball({ 0.09, 0.42, 0.18 }, { side * 0.165, 1.5, 0.01 }, HAIR)
		ball({ 0.074, 0.09, 0.03 }, { side * 0.064, 1.58, 0.141 }, "white")
		ball({ 0.046, 0.064, 0.026 }, { side * 0.061, 1.577, 0.153 }, "hair")
		ball({ 0.016, 0.018, 0.012 }, { side * 0.061 + 0.01, 1.592, 0.166 }, "white")
		chain({ { side * 0.036, 1.648, 0.145 }, { side * 0.072, 1.655, 0.138 }, { side * 0.104, 1.641, 0.125 } }, 0.007, { "hair" })
	end
	ball({ 0.045, 0.062, 0.055 }, { 0, 1.537, 0.157 }, SKIN)
	chain({ { -0.038, 1.482, 0.14 }, { 0, 1.468, 0.146 }, { 0.038, 1.482, 0.14 } }, 0.009, { "lip" })
	kit.move = nil
	-- The bushes: close round her and higher than her shoulders.
	for k = 0, 8 do
		local a = math.pi * 2 * k / 9
		local x, z = math.sin(a) * 0.72, math.cos(a) * 0.6 + 0.08
		ball({ 0.95, 1.25 + 0.06 * kit.uneven(k), 0.8 }, { x, 0.62, z }, if k % 2 == 0 then "leafDark" else "leaf")
		ball({ 0.6, 0.5, 0.5 }, { x * 1.12, 0.98 + 0.05 * kit.uneven(k + 20), z * 1.1 }, if k % 2 == 0 then "leaf" else "figLeaf")
	end
	for k = 0, 16 do
		local a = math.pi * 2 * k / 17
		ball({ 0.11, 0.1, 0.11 }, { math.sin(a) * 1.12, 0.72 + 0.36 * math.abs(kit.uneven(k * 3)), math.cos(a) * 0.95 + 0.08 }, ({ "white", "redPale", "lifeFruit" })[k % 3 + 1])
	end
end

return Woman

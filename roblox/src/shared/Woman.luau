--!strict
-- The woman as Adam first sees her (GEN 2:22-25). Modest framing is our choice
-- (Gameplay addition, J to confirm): she stands behind flowering bushes, so only
-- her face and long hair are drawn. There is nothing else behind the leaves.
-- How she looks is Creative reconstruction. Drawn facing +Z, in metres.

local Woman = {}

Woman.AT = { 0, -4.7 } -- where she stands, in front of Naming.STAND
Woman.NECK = { 0, 1.36, 0 } -- the point her head turns about

local SKIN, HAIR, LIGHT = "skin3", "hair", "hairLight"

local function head(kit: any)
	local ball, rod, chain = kit.ball, kit.rod, kit.chain
	-- Long hair, down the back and over both shoulders to below the leaves.
	for _, side in { -1, 1 } do
		ball({ 0.3, 0.62, 0.34 }, { side * 0.17, 1.12, 0.02 }, HAIR)
		ball({ 0.15, 0.6, 0.12 }, { side * 0.1, 1.14, 0.15 }, LIGHT)
	end
	ball({ 0.52, 0.8, 0.26 }, { 0, 1.15, -0.1 }, HAIR)
	rod({ 0, 1.3, 0.02 }, { 0, 1.44, 0.01 }, 0.052, SKIN, true)
	kit.move, kit.pivot = "head", Woman.NECK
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
	kit.move, kit.pivot = nil, nil
end

-- Among the leaves: until GEN 3:21 she is only seen this way.
function Woman.draw(kit: any)
	local ball = kit.ball
	head(kit)
	-- The bushes: close round her and higher than her shoulders.
	for k = 0, 8 do
		local a = math.pi * 2 * k / 9
		ball({ 0.9, 1.22 + 0.05 * kit.uneven(k), 0.75 }, { math.sin(a) * 0.62, 0.6, math.cos(a) * 0.5 + 0.06 }, "leafDark")
	end
	for row = 0, 2 do -- small leafy clumps over it
		for k = 0, 10 do
			local a = math.pi * 2 * (k + row * 0.5) / 11
			local out = 1.02 - row * 0.1
			local w = 0.46 + 0.1 * kit.uneven(row * 11 + k)
			ball({ w, w * 0.8, w }, { math.sin(a) * out, 0.28 + row * 0.36 + 0.06 * kit.uneven(k * 2 + row), math.cos(a) * out * 0.82 + 0.06 }, ({ "leaf", "figLeaf", "leafDark" })[(k + row) % 3 + 1])
		end
	end
	for k = 0, 16 do
		local a = math.pi * 2 * k / 17
		ball({ 0.11, 0.1, 0.11 }, { math.sin(a) * 1.08, 0.72 + 0.36 * math.abs(kit.uneven(k * 3)), math.cos(a) * 0.9 + 0.06 }, ({ "white", "redPale", "lifeFruit" })[k % 3 + 1])
	end
end

-- Her hand, held out with the fruit (GEN 3:6). It comes out of the leaves.
function Woman.hand(kit: any)
	kit.rod({ 0.16, 1.0, 0.2 }, { 0.1, 1.1, 0.78 }, 0.04, SKIN, true)
	kit.ball({ 0.11, 0.07, 0.14 }, { 0.09, 1.12, 0.86 }, SKIN)
	for i = -1, 2 do
		kit.rod({ 0.085 + i * 0.026, 1.12, 0.9 }, { 0.09 + i * 0.03, 1.155, 0.97 }, 0.013, SKIN)
	end
	kit.ball({ 0.17, 0.18, 0.17 }, { 0.095, 1.22, 0.9 }, "knowFruit")
	kit.ball({ 0.09, 0.15, 0.09 }, { 0.095, 1.32, 0.9 }, "knowFruit")
end

-- Eve, as Adam has now named her (GEN 3:20), in a coat of skins (GEN 3:21). The
-- cut of the coat is Creative reconstruction.
function Woman.clothed(kit: any)
	local ball, rod, turned = kit.ball, kit.rod, kit.turned
	head(kit)
	turned({ { 0.3, 0.3 }, { 0.5, 0.29 }, { 0.95, 0.2 }, { 1.2, 0.205 } }, "coat", 0.06)
	turned({ { 1.2, 0.205 }, { 1.3, 0.185 }, { 1.38, 0.085 } }, "coat", 0.015)
	ball({ 0.5, 0.2, 0.3 }, { 0, 1.27, 0 }, "coat")
	for k = 0, 13 do -- rough wool at the hem
		local a = math.pi * 2 * k / 14
		ball({ 0.16, 0.13, 0.1 }, { math.sin(a) * 0.29, 0.32 + 0.02 * kit.uneven(k), math.cos(a) * 0.29 }, "coatLight")
	end
	turned({ { 0.97, 0.208 }, { 1.02, 0.208 } }, "leather", 0.03)
	for _, side in { -1, 1 } do
		ball({ 0.18, 0.19, 0.2 }, { side * 0.235, 1.24, 0 }, "coat")
		rod({ side * 0.25, 1.24, 0 }, { side * 0.31, 1.02, 0.02 }, 0.075, "coat")
		rod({ side * 0.31, 1.02, 0.02 }, { side * 0.22, 0.86, 0.17 }, 0.04, SKIN)
		ball({ 0.09, 0.09, 0.12 }, { side * 0.17, 0.84, 0.22 }, SKIN)
		rod({ side * 0.1, 0.1, 0 }, { side * 0.1, 0.35, 0 }, 0.05, SKIN)
		ball({ 0.11, 0.1, 0.24 }, { side * 0.1, 0.05, 0.05 }, SKIN)
	end
end

return Woman

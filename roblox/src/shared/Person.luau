--!strict
-- A villager in clothing of the time, drawn with the Shapes tools at the place
-- last given to kit.start. Sources and labels: STYLE_SAMPLE.md.

local Person = {}

-- Where the head turns and the waving arm bends, from the feet (metres).
Person.NECK = { 0, 1.42, 0 }
Person.ELBOW = { 0.37, 1.11, 0.06 }

function Person.draw(kit: any, mantle: string, mantleLight: string)
	local add, ball, rod, chain, turned = kit.add, kit.ball, kit.rod, kit.chain, kit.turned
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
	kit.move = "chest"
	ball({ 0.5, 0.19, 0.29 }, { 0, 1.285, 0 }, "cloth")
	-- Mantle: over one shoulder, across the chest, and down the back.
	for i = 0, 2 do
		local path = { { -0.24, 1.31, 0.09 }, { -0.14, 1.255, 0.175 }, { -0.02, 1.17, 0.21 }, { 0.1, 1.08, 0.185 }, { 0.19, 1.0, 0.09 }, { 0.2, 0.97, -0.04 } }
		for k, at in path do
			path[k] = { at[1] + i * 0.03, at[2] + i * 0.045, at[3] - i * 0.012 }
		end
		chain(path, 0.036, { if i == 1 then mantleLight else mantle })
	end
	ball({ 0.25, 0.17, 0.32 }, { -0.19, 1.325, -0.02 }, mantle)
	ball({ 0.5, 0.98, 0.17 }, { -0.01, 0.9, -0.155 }, mantle)
	-- One arm at rest, one raised in greeting.
	rod({ -0.25, 1.28, 0 }, { -0.32, 1.06, 0.01 }, 0.05, "skin")
	rod({ -0.32, 1.06, 0.01 }, { -0.28, 0.85, 0.11 }, 0.043, "skin")
	ball({ 0.095, 0.12, 0.1 }, { -0.275, 0.8, 0.13 }, "skin")
	rod({ 0.25, 1.28, 0 }, { 0.37, 1.11, 0.06 }, 0.05, "skin")
	kit.move = "forearm"
	rod({ 0.37, 1.11, 0.06 }, { 0.43, 1.36, 0.16 }, 0.043, "skin")
	ball({ 0.1, 0.11, 0.06 }, { 0.44, 1.43, 0.18 }, "skin")
	for i = -1, 2 do
		rod({ 0.43 + i * 0.022, 1.46, 0.18 }, { 0.43 + i * 0.03, 1.53, 0.185 }, 0.0125, "skin")
	end
	rod({ 0.4, 1.42, 0.19 }, { 0.372, 1.465, 0.2 }, 0.0125, "skin")
	kit.move = "chest"
	for _, side in { -1, 1 } do
		ball({ 0.16, 0.17, 0.17 }, { side * 0.255, 1.255, 0.005 }, "cloth")
	end
	-- Head: a little large, with a short beard.
	rod({ 0, 1.34, 0 }, { 0, 1.46, 0 }, 0.06, "skin", true)
	kit.move = "head"
	ball({ 0.34, 0.37, 0.33 }, { 0, 1.58, 0 }, "skin")
	ball({ 0.28, 0.17, 0.24 }, { 0, 1.45, 0.045 }, "hair")
	ball({ 0.15, 0.1, 0.06 }, { 0, 1.425, 0.145 }, "hairLight")
	for _, side in { -1, 1 } do
		ball({ 0.05, 0.09, 0.06 }, { side * 0.17, 1.57, 0 }, "skin")
		ball({ 0.05, 0.17, 0.12 }, { side * 0.15, 1.52, 0.03 }, "hair")
		kit.move = "eye"
		ball({ 0.076, 0.092, 0.03 }, { side * 0.066, 1.59, 0.15 }, "white")
		ball({ 0.046, 0.064, 0.026 }, { side * 0.062, 1.587, 0.162 }, "hair")
		ball({ 0.016, 0.018, 0.012 }, { side * 0.062 + 0.01, 1.602, 0.175 }, "white")
		kit.move = "head"
		chain({ { side * 0.036, 1.664, 0.153 }, { side * 0.075, 1.67, 0.146 }, { side * 0.11, 1.655, 0.132 } }, 0.009, { "hair" })
		rod({ side * 0.008, 1.508, 0.172 }, { side * 0.066, 1.493, 0.155 }, 0.012, "hair")
	end
	ball({ 0.055, 0.08, 0.07 }, { 0, 1.545, 0.17 }, "skin")
	chain({ { -0.034, 1.484, 0.168 }, { 0, 1.474, 0.175 }, { 0.034, 1.484, 0.168 } }, 0.009, { "lip" })
	-- Head scarf, wound round, with its fringed end by the ear.
	ball({ 0.385, 0.25, 0.38 }, { 0, 1.712, -0.02 }, "cloth")
	ball({ 0.31, 0.3, 0.14 }, { 0, 1.52, -0.13 }, "cloth")
	local ring = {}
	for i = 0, 12 do
		local a = i * math.pi / 6
		ring[i + 1] = { math.cos(a) * 0.176, 1.7 + 0.012 * math.cos(a), math.sin(a) * 0.174 - 0.01 }
	end
	chain(ring, 0.03, { "red", "cloth" }, true)
	ball({ 0.055, 0.26, 0.11 }, { 0.185, 1.555, -0.05 }, "cloth")
	for i = -1, 1 do
		rod({ 0.19, 1.45, -0.05 + i * 0.03 }, { 0.195, 1.385, -0.05 + i * 0.036 }, 0.009, "red")
	end
	kit.move = nil
end

return Person

--!strict
-- Homes and jars shared by several lands, drawn from simple shapes (Shapes).
-- Historical context: period guide.

local Houses = {}

-- A flat-roofed mud-brick house, drawn round its own middle; the door is to +Z.
function Houses.house(kit: any, wide: number, deep: number, tall: number, door: string, seed: number)
	local wall = if seed % 3 == 0 then "plaster" elseif seed % 3 == 1 then "brick" else "brickDark"
	kit.add("Block", { wide, tall, deep }, { 0, tall / 2, 0 }, wall, { collide = true })
	kit.add("Block", { wide + 0.3, 0.22, deep + 0.3 }, { 0, tall + 0.05, 0 }, "roofTan")
	for _, side in { -1, 1 } do -- a low wall round the roof
		kit.add("Block", { wide + 0.3, 0.4, 0.2 }, { 0, tall + 0.3, side * (deep / 2 + 0.05) }, wall)
		kit.add("Block", { 0.2, 0.4, deep + 0.3 }, { side * (wide / 2 + 0.05), tall + 0.3, 0 }, wall)
	end
	kit.add("Block", { 1.15, 2.0, 0.12 }, { 0, 1.0, deep / 2 + 0.03 }, "bark")
	kit.add("Block", { 1.5, 0.22, 0.18 }, { 0, 2.08, deep / 2 + 0.05 }, door)
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.2, 2.0, 0.18 }, { side * 0.66, 1.0, deep / 2 + 0.05 }, door)
	end
	for k = 1, 3 do -- beam ends
		kit.rod({ (k - 2) * wide * 0.3, tall - 0.25, deep / 2 }, { (k - 2) * wide * 0.3, tall - 0.25, deep / 2 + 0.35 }, 0.07, "wood", true)
	end
	if seed % 2 == 0 then
		kit.add("Block", { 0.5, 0.4, 0.1 }, { wide * 0.32, tall * 0.68, deep / 2 + 0.02 }, "lurk")
	end
end

-- A clay jar, standing. "inside" is the colour of what is in it.
function Houses.pot(kit: any, x: number, z: number, high: number, inside: string, size: number)
	kit.ball({ 0.6 * size, 0.7 * size, 0.6 * size }, { x, high + 0.33 * size, z }, "brickDark")
	kit.add("Cylinder", { 0.36 * size, 0.24 * size, 0.36 * size }, { x, high + 0.68 * size, z }, "brickDark")
	kit.add("Cylinder", { 0.3 * size, 0.03, 0.3 * size }, { x, high + 0.8 * size, z }, inside)
end

return Houses

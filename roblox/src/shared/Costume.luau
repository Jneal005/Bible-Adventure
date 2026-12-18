--!strict
-- What the player's own character wears: clothing of the time, in place of the
-- player's Roblox avatar, in the same style as the sample villager.
-- Pure data, in metres. Each piece belongs to one limb of the standard R15 body
-- and is placed from that limb's middle: +X to the character's left, +Y up,
-- +Z forward. Sources and labels: STYLE_SAMPLE.md.

local Costume = {}

-- Heights of the limbs' middles when standing, so shapes can be written as they
-- look on a standing person.
local HEIGHT = { Head = 1.562, UpperTorso = 1.17, LowerTorso = 0.89 }

type Point = { number }
export type Piece = { limb: string, shape: string, size: Point, at: Point, axis: Point?, color: string }

function Costume.build(): { Piece }
	local pieces: { Piece } = {}
	local limb = "Head"

	local function add(shape: string, size: Point, at: Point, color: string, axis: Point?)
		local y = at[2] - (HEIGHT[limb] or 0)
		table.insert(pieces, { limb = limb, shape = shape, size = size, at = { at[1], y, at[3] }, axis = axis, color = color })
	end
	local function ball(size: Point, at: Point, color: string)
		add("Ball", size, at, color)
	end
	local function rod(a: Point, b: Point, radius: number, color: string)
		local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
		local length = math.sqrt(dx * dx + dy * dy + dz * dz)
		add("Cylinder", { radius * 2, length, radius * 2 }, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }, color, { dx / length, dy / length, dz / length })
	end
	local function chain(path: { Point }, radius: number, color: string)
		local d = radius * 2
		for i, at in path do
			ball({ d, d, d }, at, color)
			if i > 1 then
				rod(path[i - 1], at, radius, color)
			end
		end
	end
	local function turned(y0: number, r0: number, y1: number, r1: number, count: number, color: string)
		local h = (y1 - y0) / count
		for k = 1, count do
			local r = r0 + (r1 - r0) * (k - 0.5) / count
			add("Cylinder", { r * 2, h, r * 2 }, { 0, y0 + h * (k - 0.5), 0 }, color)
		end
	end

	-- Head: a friendly face with a wound scarf and no beard, so it suits anyone.
	limb = "Head"
	ball({ 0.34, 0.37, 0.33 }, { 0, 1.58, 0 }, "skin")
	for _, side in { -1, 1 } do
		ball({ 0.05, 0.09, 0.06 }, { side * 0.17, 1.57, 0 }, "skin")
		ball({ 0.05, 0.13, 0.12 }, { side * 0.152, 1.62, 0.02 }, "hair")
		ball({ 0.076, 0.092, 0.03 }, { side * 0.066, 1.59, 0.15 }, "white")
		ball({ 0.046, 0.064, 0.026 }, { side * 0.062, 1.587, 0.162 }, "hair")
		ball({ 0.016, 0.018, 0.012 }, { side * 0.062 + 0.01, 1.602, 0.175 }, "white")
		chain({ { side * 0.036, 1.664, 0.153 }, { side * 0.075, 1.67, 0.146 }, { side * 0.11, 1.655, 0.132 } }, 0.008, "hair")
	end
	ball({ 0.05, 0.07, 0.06 }, { 0, 1.545, 0.165 }, "skin")
	chain({ { -0.045, 1.487, 0.145 }, { 0, 1.474, 0.152 }, { 0.045, 1.487, 0.145 } }, 0.008, "lip")
	ball({ 0.385, 0.25, 0.38 }, { 0, 1.712, -0.02 }, "cloth")
	ball({ 0.31, 0.34, 0.14 }, { 0, 1.51, -0.13 }, "cloth")
	for i = 0, 11 do
		local a, b = i * math.pi / 6, (i + 1) * math.pi / 6
		local from = { math.cos(a) * 0.176, 1.7, math.sin(a) * 0.174 - 0.01 }
		local color = if i % 3 == 0 then "cloth" else "indigo"
		rod(from, { math.cos(b) * 0.176, 1.7, math.sin(b) * 0.174 - 0.01 }, 0.028, color)
		ball({ 0.056, 0.056, 0.056 }, from, color)
	end

	-- Chest: the tunic's top and a mantle over the left shoulder, down the back.
	limb = "UpperTorso"
	rod({ 0, 1.33, 0 }, { 0, 1.47, 0 }, 0.06, "skin")
	turned(0.94, 0.188, 1.22, 0.198, 4, "cloth")
	turned(1.22, 0.198, 1.3, 0.18, 4, "cloth")
	turned(1.3, 0.18, 1.39, 0.085, 10, "cloth")
	ball({ 0.52, 0.19, 0.29 }, { 0, 1.285, 0 }, "cloth")
	for i = 0, 2 do
		local path = { { 0.23, 1.31, 0.09 }, { 0.13, 1.25, 0.18 }, { 0.0, 1.16, 0.212 }, { -0.11, 1.07, 0.185 }, { -0.19, 0.99, 0.09 }, { -0.2, 0.96, -0.04 } }
		for _, at in path do
			at[1] -= i * 0.03
			at[2] += i * 0.045
			at[3] -= i * 0.012
		end
		chain(path, 0.036, "red")
	end
	ball({ 0.25, 0.17, 0.32 }, { 0.19, 1.325, -0.02 }, "red")
	ball({ 0.46, 0.62, 0.15 }, { 0.01, 1.09, -0.155 }, "red")

	-- Skirt of the tunic, to the knee, with a leather belt and a woven band.
	limb = "LowerTorso"
	turned(0.5, 0.275, 0.96, 0.19, 11, "cloth")
	turned(0.54, 0.275, 0.575, 0.27, 2, "indigo")
	turned(0.95, 0.2, 1.01, 0.2, 2, "leather")
	for i = -1, 1 do
		rod({ 0.05 + i * 0.016, 0.96, 0.2 }, { 0.055 + i * 0.026, 0.73, 0.242 }, 0.011, "leather")
	end

	for _, name in { "Left", "Right" } do
		local out = if name == "Left" then 1 else -1
		-- Sleeves and arms sit a little inside the avatar's wide limbs.
		local x = -out * 0.155
		limb = name .. "UpperArm"
		ball({ 0.18, 0.18, 0.19 }, { x, 0.085, 0 }, "cloth")
		rod({ x, 0.08, 0 }, { x, -0.04, 0 }, 0.082, "cloth")
		rod({ x, 0.06, 0 }, { x, -0.16, 0 }, 0.05, "skin")
		limb = name .. "LowerArm"
		ball({ 0.1, 0.1, 0.1 }, { x, 0.12, 0 }, "skin")
		rod({ x, 0.13, 0 }, { x, -0.15, 0 }, 0.045, "skin")
		limb = name .. "Hand"
		ball({ 0.095, 0.13, 0.11 }, { x, -0.01, 0 }, "skin")
		ball({ 0.035, 0.07, 0.04 }, { x - out * 0.03, 0.005, 0.045 }, "skin")
		-- Legs and sandals.
		x = -out * 0.03
		limb = name .. "UpperLeg"
		rod({ x, 0.12, 0 }, { x, -0.1, 0 }, 0.085, "cloth")
		rod({ x, 0, 0 }, { x, -0.17, 0 }, 0.06, "skin")
		limb = name .. "LowerLeg"
		ball({ 0.12, 0.12, 0.12 }, { x, 0.165, 0 }, "skin")
		rod({ x, 0.165, 0 }, { x, -0.2, 0 }, 0.055, "skin")
		rod({ x, -0.12, 0 }, { x, -0.09, 0 }, 0.063, "leather")
		limb = name .. "Foot"
		ball({ 0.125, 0.1, 0.25 }, { x, 0.01, 0.045 }, "skin")
		add("Block", { 0.135, 0.025, 0.27 }, { x, -0.03, 0.045 }, "leather")
		ball({ 0.135, 0.05, 0.05 }, { x, 0.045, 0.075 }, "leather")
	end
	return pieces
end

-- Roblox's standard limb heights (studs). Other avatars' limbs can be longer or
-- shorter; their joints are at the top, so clothing is placed from there.
Costume.LIMB_HEIGHT = { UpperArm = 1.17, LowerArm = 1.05, Hand = 0.3, UpperLeg = 1.22, LowerLeg = 1.19 }

return Costume

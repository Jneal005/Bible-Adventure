--!strict
-- What the player's own character wears: clothing of the time, in place of the
-- player's Roblox avatar, in the same style as the sample villager.
-- Pure data, in metres. Each piece belongs to one limb of the standard R15 body
-- and is placed from that limb's middle: +X to the character's left, +Y up,
-- +Z forward. Sources and labels: STYLE_SAMPLE.md.

local Looks = require("./Looks")

local Costume = {}

-- Heights of the limbs' middles, so shapes can be written as they look on a
-- person. Roblox's body stands with its legs tucked up, so in the game the
-- waist and hems are about 0.27 m nearer the ground than written here.
local HEIGHT = { Head = 1.562, UpperTorso = 1.17, LowerTorso = 0.89 }

type Point = { number }
export type Piece = { limb: string, shape: string, size: Point, at: Point, axis: Point?, color: string }

-- What a story puts on the player instead of the villager's clothes. "unseen"
-- draws nobody: before GEN 3:7 the player looks through Adam's own eyes. "own"
-- is the clothing the player chose, for the families of GEN 6 onward.
Costume.OUTFITS = { unseen = true, apron = true, coat = true, own = true, plain = true, colours = true, linen = true, garment = true, scribe = true, scribeold = true, lot = true, caleb = true }
-- Clothing a story gives in the villager's own cut, whatever the player chose.
-- GEN 37:3 says only "a coat of many colours"; Egypt's servants wear linen.
-- "stripes" run round the cloth; "bare" leaves off the scarf.
local DRESSED = {
	plain = { tunic = "cloth", band = "indigo", bare = true },
	colours = { tunic = "red", band = "yellow", bare = true, stripes = { "red", "yellow", "indigo", "cloth", "redPale", "turquoise" } },
	linen = { tunic = "linen", band = "linenShade", bare = true },
	garment = { tunic = "linen", band = "linenShade", mantle = "bluePale", bare = true }, -- GEN 39:12, until he leaves it
	scribe = { tunic = "linen", band = "red", mantle = "linenShade", bare = true, either = true }, -- an added clerk, man or woman
	lot = { tunic = "woolTan", band = "indigo", mantle = "indigo", bare = true }, -- as he is drawn in GEN 12-14
	caleb = { tunic = "yellow", band = "red", mantle = "woolDark", bare = true }, -- NUM 13:6, drawn the same when others play (Folk)
	scribeold = { tunic = "linenShade", band = "turquoise", mantle = "linen", bare = true, either = true },
} :: { [string]: { tunic: string, band: string, mantle: string?, bare: boolean?, either: boolean?, stripes: { string }? } }

function Costume.build(look: Looks.Look, outfit: string?): { Piece }
	if outfit == "unseen" then
		return {}
	end
	local woman = look.figure == "woman"
	local skin, tunic, mantle, band = Looks.color(look, "skin"), Looks.color(look, "tunic"), Looks.color(look, "mantle"), Looks.color(look, "band")
	local given = if outfit then DRESSED[outfit] else nil
	local wrapped, bare = true, outfit ~= nil
	if given then
		woman, outfit = given.either == true and woman, nil
		tunic, band, mantle, wrapped = given.tunic, given.band, given.mantle or mantle, given.mantle ~= nil
	end
	local stripes = if given then given.stripes else nil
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
			local shown = if stripes and color == tunic then stripes[math.floor((y0 + h * (k - 0.5)) * 17) % #stripes + 1] else color
			add("Cylinder", { r * 2, h, r * 2 }, { 0, y0 + h * (k - 0.5), 0 }, shown)
		end
	end

	-- Head: a friendly face.
	limb = "Head"
	ball({ 0.34, 0.37, 0.33 }, { 0, 1.58, 0 }, skin)
	for _, side in { -1, 1 } do
		ball({ 0.05, 0.09, 0.06 }, { side * 0.17, 1.57, 0 }, skin)
		ball({ 0.05, 0.13, 0.12 }, { side * 0.152, 1.62, 0.02 }, "hair")
		ball({ 0.076, 0.092, 0.03 }, { side * 0.066, 1.59, 0.15 }, "white")
		ball({ 0.046, 0.064, 0.026 }, { side * 0.062, 1.587, 0.162 }, "hair")
		ball({ 0.016, 0.018, 0.012 }, { side * 0.062 + 0.01, 1.602, 0.175 }, "white")
		chain({ { side * 0.036, 1.664, 0.153 }, { side * 0.075, 1.67, 0.146 }, { side * 0.11, 1.655, 0.132 } }, 0.008, "hair")
	end
	ball({ 0.05, 0.07, 0.06 }, { 0, 1.545, 0.165 }, skin)
	local beard = not woman and look.beard == "short"
	local mouth = if beard then 0.02 else 0 -- in front of the beard
	chain({ { -0.04, 1.487, 0.147 + mouth }, { 0, 1.474, 0.152 + mouth }, { 0.04, 1.487, 0.147 + mouth } }, 0.008, "lip")
	if woman then
		-- A long shawl over the head, with a little hair showing.
		ball({ 0.31, 0.15, 0.22 }, { 0, 1.71, 0.065 }, "hair")
		ball({ 0.41, 0.43, 0.37 }, { 0, 1.62, -0.055 }, mantle)
		for _, side in { -1, 1 } do
			ball({ 0.1, 0.36, 0.2 }, { side * 0.165, 1.47, -0.01 }, mantle)
		end
		ball({ 0.36, 0.42, 0.16 }, { 0, 1.45, -0.15 }, mantle)
		-- Its woven edge, so a dark shawl is not taken for hair.
		local edge = {}
		for k = 0, 8 do
			local a = math.pi * k / 8
			edge[k + 1] = { math.cos(a) * 0.19, 1.6 + math.sin(a) * 0.205, 0.045 }
		end
		table.insert(edge, 1, { 0.2, 1.44, 0.07 })
		table.insert(edge, { -0.2, 1.44, 0.07 })
		chain(edge, 0.016, band)
	else
		if look.beard == "short" then
			ball({ 0.28, 0.17, 0.24 }, { 0, 1.45, 0.045 }, "hair")
			ball({ 0.15, 0.1, 0.06 }, { 0, 1.425, 0.145 }, "hairLight")
			for _, side in { -1, 1 } do
				ball({ 0.05, 0.17, 0.12 }, { side * 0.15, 1.52, 0.03 }, "hair")
				rod({ side * 0.008, 1.508, 0.172 }, { side * 0.066, 1.493, 0.155 }, 0.012, "hair")
			end
		end
		if bare then
			-- Bare-headed, with thick hair.
			ball({ 0.39, 0.28, 0.38 }, { 0, 1.695, -0.035 }, "hair")
			ball({ 0.35, 0.4, 0.2 }, { 0, 1.54, -0.11 }, "hair")
			for k = -2, 2 do
				ball({ 0.13, 0.09, 0.1 }, { k * 0.062, 1.745 - 0.008 * k * k, 0.115 }, if k % 2 == 0 then "hairLight" else "hair")
			end
		else
			-- A wound scarf.
			ball({ 0.385, 0.25, 0.38 }, { 0, 1.712, -0.02 }, "cloth")
			ball({ 0.31, 0.34, 0.14 }, { 0, 1.51, -0.13 }, "cloth")
			for i = 0, 11 do
				local a, b = i * math.pi / 6, (i + 1) * math.pi / 6
				local from = { math.cos(a) * 0.176, 1.7, math.sin(a) * 0.174 - 0.01 }
				local color = if i % 3 == 0 then "cloth" else band
				rod(from, { math.cos(b) * 0.176, 1.7, math.sin(b) * 0.174 - 0.01 }, 0.028, color)
				ball({ 0.056, 0.056, 0.056 }, from, color)
			end
		end
	end

	if outfit then
		-- An apron of fig leaves (GEN 3:7), or a coat of skins (GEN 3:21). How they
		-- were cut is Creative reconstruction.
		local coat = outfit == "coat"
		limb = "UpperTorso"
		rod({ 0, 1.33, 0 }, { 0, 1.47, 0 }, 0.06, skin)
		local top = if coat then "coat" else skin
		turned(0.94, 0.18, 1.22, 0.192, 4, top)
		turned(1.22, 0.192, 1.3, 0.175, 4, top)
		turned(1.3, 0.175, 1.39, 0.085, 10, top)
		ball({ 0.52, 0.2, 0.28 }, { 0, 1.28, 0 }, top)
		for _, side in { -1, 1 } do
			ball({ 0.26, 0.2, 0.22 }, { side * 0.19, 1.3, 0 }, top)
		end
		if coat then
			chain({ { -0.1, 1.39, 0.05 }, { -0.04, 1.31, 0.15 }, { 0.04, 1.22, 0.2 }, { 0.08, 1.08, 0.205 } }, 0.032, "coatLight")
		end
		limb = "LowerTorso"
		if coat then
			turned(0.56, 0.275, 0.97, 0.195, 9, "coat")
			turned(0.95, 0.2, 1.0, 0.2, 2, "leather")
			for k = 0, 13 do
				local a = math.pi * 2 * k / 14
				ball({ 0.15, 0.12, 0.09 }, { math.sin(a) * 0.265, 0.57 + 0.012 * (k % 3), math.cos(a) * 0.265 }, "coatLight")
			end
		else
			turned(0.6, 0.26, 0.97, 0.19, 9, "leafDark")
			for row = 0, 2 do -- broad leaves, each row over the one below
				local count, y = 13 - row, 0.63 + row * 0.13
				for k = 0, count - 1 do
					local a = math.pi * 2 * (k + row * 0.5) / count
					local out = 0.265 - row * 0.025
					ball({ 0.15, 0.2, 0.07 }, { math.sin(a) * out, y, math.cos(a) * out }, if (k + row) % 2 == 0 then "figLeaf" else "leaf")
				end
			end
			turned(0.95, 0.196, 0.985, 0.196, 2, "bark")
		end
		for _, name in { "Left", "Right" } do
			local out = if name == "Left" then 1 else -1
			local x = -out * 0.155
			limb = name .. "UpperArm"
			ball({ 0.18, 0.18, 0.19 }, { x, 0.085, 0 }, top)
			if coat then
				rod({ x, 0.08, 0 }, { x, -0.04, 0 }, 0.084, "coat")
			end
			rod({ x, 0.06, 0 }, { x, -0.16, 0 }, 0.053, skin)
			limb = name .. "LowerArm"
			ball({ 0.1, 0.1, 0.1 }, { x, 0.12, 0 }, skin)
			rod({ x, 0.13, 0 }, { x, -0.15, 0 }, 0.045, skin)
			limb = name .. "Hand"
			ball({ 0.095, 0.13, 0.11 }, { x, -0.01, 0 }, skin)
			ball({ 0.035, 0.07, 0.04 }, { x - out * 0.03, 0.005, 0.045 }, skin)
			x = -out * 0.03
			limb = name .. "UpperLeg"
			rod({ x, 0.12, 0 }, { x, -0.1, 0 }, 0.082, if coat then "coat" else "leafDark")
			rod({ x, 0, 0 }, { x, -0.17, 0 }, 0.062, skin)
			limb = name .. "LowerLeg"
			ball({ 0.12, 0.12, 0.12 }, { x, 0.165, 0 }, skin)
			rod({ x, 0.165, 0 }, { x, -0.2, 0 }, 0.055, skin)
			limb = name .. "Foot"
			ball({ 0.125, 0.1, 0.25 }, { x, 0.0, 0.045 }, skin)
		end
		return pieces
	end

	-- Chest: the tunic's top and a mantle over the left shoulder, down the back.
	limb = "UpperTorso"
	rod({ 0, 1.33, 0 }, { 0, 1.47, 0 }, 0.06, skin)
	turned(0.94, 0.188, 1.22, 0.198, 4, tunic)
	turned(1.22, 0.198, 1.3, 0.18, 4, tunic)
	turned(1.3, 0.18, 1.39, 0.085, 10, tunic)
	ball({ 0.52, 0.19, 0.29 }, { 0, 1.285, 0 }, tunic)
	if woman then
		-- The shawl falls over both shoulders and down the back.
		for _, side in { -1, 1 } do
			ball({ 0.24, 0.19, 0.33 }, { side * 0.17, 1.315, -0.02 }, mantle)
			chain({ { side * 0.17, 1.33, 0.1 }, { side * 0.15, 1.2, 0.165 }, { side * 0.165, 1.02, 0.165 } }, 0.045, mantle)
		end
		ball({ 0.5, 0.72, 0.2 }, { 0, 1.1, -0.13 }, mantle)
	elseif wrapped then
		for i = 0, 2 do
			local path = { { 0.23, 1.31, 0.09 }, { 0.13, 1.25, 0.18 }, { 0.0, 1.16, 0.212 }, { -0.11, 1.07, 0.185 }, { -0.19, 0.99, 0.09 }, { -0.2, 0.96, -0.04 } }
			for _, at in path do
				at[1] -= i * 0.03
				at[2] += i * 0.045
				at[3] -= i * 0.012
			end
			chain(path, 0.036, mantle)
		end
		ball({ 0.25, 0.17, 0.32 }, { 0.19, 1.325, -0.02 }, mantle)
		ball({ 0.46, 0.62, 0.15 }, { 0.01, 1.09, -0.155 }, mantle)
	end

	-- Skirt of the tunic: to the knee for a man, near the ankle for a woman.
	limb = "LowerTorso"
	if woman then
		turned(0.4, 0.3, 0.96, 0.19, 12, tunic)
		turned(0.43, 0.302, 0.475, 0.295, 2, band)
		turned(0.95, 0.2, 0.995, 0.2, 2, band)
		ball({ 0.5, 0.8, 0.2 }, { 0, 0.82, -0.2 }, mantle)
	else
		turned(0.58, 0.27, 0.96, 0.19, 9, tunic)
		turned(0.61, 0.271, 0.645, 0.266, 2, band)
		turned(0.95, 0.2, 1.01, 0.2, 2, "leather")
		for i = -1, 1 do
			rod({ 0.05 + i * 0.016, 0.96, 0.2 }, { 0.055 + i * 0.026, 0.73, 0.242 }, 0.011, "leather")
		end
	end

	for _, name in { "Left", "Right" } do
		local out = if name == "Left" then 1 else -1
		-- Sleeves and arms sit a little inside the avatar's wide limbs.
		local x = -out * 0.155
		limb = name .. "UpperArm"
		ball({ 0.18, 0.18, 0.19 }, { x, 0.085, 0 }, tunic)
		rod({ x, 0.08, 0 }, { x, if woman then -0.13 else -0.04, 0 }, 0.082, tunic)
		if stripes then
			for k = 1, 3 do
				add("Cylinder", { 0.172, 0.028, 0.172 }, { x, 0.08 - k * 0.035, 0 }, stripes[k + 1])
			end
		end
		rod({ x, 0.06, 0 }, { x, -0.16, 0 }, 0.05, skin)
		limb = name .. "LowerArm"
		ball({ 0.1, 0.1, 0.1 }, { x, 0.12, 0 }, skin)
		rod({ x, 0.13, 0 }, { x, -0.15, 0 }, 0.045, skin)
		limb = name .. "Hand"
		local palm = if name == "Right" then (look :: any).hand or skin else skin -- EXO 4:6
		ball({ 0.095, 0.13, 0.11 }, { x, -0.01, 0 }, palm)
		ball({ 0.035, 0.07, 0.04 }, { x - out * 0.03, 0.005, 0.045 }, palm)
		-- Legs and sandals.
		x = -out * 0.03
		limb = name .. "UpperLeg"
		rod({ x, 0.12, 0 }, { x, if woman then -0.17 else -0.1, 0 }, if woman then 0.07 else 0.085, tunic)
		rod({ x, 0, 0 }, { x, -0.17, 0 }, 0.06, skin)
		limb = name .. "LowerLeg"
		ball({ 0.12, 0.12, 0.12 }, { x, 0.165, 0 }, skin)
		rod({ x, 0.165, 0 }, { x, -0.2, 0 }, 0.055, skin)
		if not (look :: any).unshod then
			rod({ x, -0.12, 0 }, { x, -0.09, 0 }, 0.063, "leather")
		end
		if woman then -- cloth that is kicked out by a long step
			rod({ x, 0.17, 0 }, { x, -0.03, 0 }, 0.07, tunic)
		end
		limb = name .. "Foot"
		ball({ 0.125, 0.1, 0.25 }, { x, 0.01, 0.045 }, skin)
		if not (look :: any).unshod then -- "put off thy shoes" (EXO 3:5)
			add("Block", { 0.135, 0.025, 0.27 }, { x, -0.03, 0.045 }, "leather")
			ball({ 0.135, 0.05, 0.05 }, { x, 0.045, 0.075 }, "leather")
		end
	end
	return pieces
end

-- How far the legs swing, against Roblox's usual step. A long tunic allows only
-- a shorter one; a full step would push the leg out through the cloth.
function Costume.stride(look: Looks.Look): number
	return if look.figure == "woman" then 0.4 else 1
end

return Costume

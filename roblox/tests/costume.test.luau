-- Plain Luau tests for the player's clothing (no Roblox needed).
-- Run from the repo root: luau roblox/tests/costume.test.luau
local Costume = require("../src/shared/Costume")
local Looks = require("../src/shared/Looks")
local Palette = require("../src/shared/Palette")

local passed, failed = 0, 0
local function test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		passed += 1
		print("PASS " .. name)
	else
		failed += 1
		print("FAIL " .. name .. ": " .. tostring(err))
	end
end

local LIMBS = { "Head", "UpperTorso", "LowerTorso" }
for _, side in { "Left", "Right" } do
	for _, part in { "UpperArm", "LowerArm", "Hand", "UpperLeg", "LowerLeg", "Foot" } do
		table.insert(LIMBS, side .. part)
	end
end

-- Every figure, then every colour on each.
local function each(check: (any, any) -> ())
	for _, figure in { "man", "woman" } do
		for _, beard in { "short", "none" } do
			for _, row in Looks.ROWS do
				for _, option in row.options do
					local look: any = Looks.clean({ figure = figure, beard = beard })
					if row.id ~= "figure" and row.id ~= "beard" then
						look[row.id] = option.id
					end
					check(look, Costume.build(look))
				end
			end
		end
	end
end

test("every limb is covered, and only real limbs are used", function()
	each(function(_, pieces)
		local seen = {}
		for _, piece in pieces do
			assert(table.find(LIMBS, piece.limb), piece.limb)
			seen[piece.limb] = true
		end
		for _, limb in LIMBS do
			assert(seen[limb], "nothing on " .. limb)
		end
	end)
end)

test("pieces have real colours and sizes, and stay near their limb", function()
	each(function(_, pieces)
		for _, piece in pieces do
			Palette.rgb(piece.color)
			for i = 1, 3 do
				assert(piece.size[i] > 0 and piece.size[i] <= 1, piece.limb)
				assert(math.abs(piece.at[i]) < 0.75, piece.limb)
			end
		end
	end)
end)

test("a story's clothes cover what they should, on real limbs", function()
	local look: any = Looks.clean({})
	assert(#Costume.build(look, "unseen") == 0)
	for _, outfit in { "apron", "coat" } do
		local pieces = Costume.build(look, outfit)
		assert(#pieces < 190)
		local seen, hips, hem = {}, 0, 0
		for _, piece in pieces do
			Palette.rgb(piece.color)
			assert(table.find(LIMBS, piece.limb), piece.limb)
			seen[piece.limb] = true
			if piece.limb == "LowerTorso" then
				assert(piece.color ~= "skin4", "no bare hips")
				if piece.shape == "Cylinder" then
					hips = math.max(hips, piece.size[1])
					hem = math.min(hem, piece.at[2] - piece.size[2] / 2)
				end
			end
		end
		for _, limb in LIMBS do
			assert(seen[limb], outfit .. " has nothing on " .. limb)
		end
		assert(hips > 0.5 and hem < -0.27, "from the waist to the knee")
	end
end)

test("light enough for several players", function()
	each(function(_, pieces)
		assert(#pieces < 190, tostring(#pieces))
	end)
end)

test("chosen colours are really worn", function()
	each(function(look, pieces)
		for _, row in { "skin", "tunic", "mantle", "band" } do
			local found = false
			for _, piece in pieces do
				found = found or piece.color == Looks.color(look, row)
			end
			assert(found, row)
		end
	end)
end)

test("bad choices become the usual ones", function()
	assert(Looks.clean(nil) == nil and Looks.clean("man") == nil)
	local look: any = Looks.clean({ figure = "king", skin = 5, tunic = "undyed", mantle = { 1 }, extra = "x" })
	assert(look.figure == Looks.DEFAULT.figure and look.skin == Looks.DEFAULT.skin and look.mantle == Looks.DEFAULT.mantle)
	assert(look.extra == nil)
end)

test("shoes come off and a hand turns white only when a story asks", function()
	local look: any = table.clone(Looks.DEFAULT)
	local function leather(made: any): number
		local n = 0
		for _, piece in Costume.build(made) do
			n += if string.find(piece.limb, "Foot") and piece.color == "leather" then 1 else 0
		end
		return n
	end
	assert(leather(look) > 0)
	look.unshod, look.hand = true, "white"
	assert(leather(look) == 0)
	assert(Looks.clean(look) and (Looks.clean(look) :: any).unshod == nil, "a player cannot ask for it")
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

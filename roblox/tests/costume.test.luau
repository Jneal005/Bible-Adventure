-- Plain Luau tests for the player's clothing (no Roblox needed).
-- Run from the repo root: luau roblox/tests/costume.test.luau
local Costume = require("../src/shared/Costume")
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

test("every limb is covered, and only real limbs are used", function()
	local seen = {}
	for _, piece in Costume.build() do
		assert(table.find(LIMBS, piece.limb), piece.limb)
		seen[piece.limb] = true
	end
	for _, limb in LIMBS do
		assert(seen[limb], "nothing on " .. limb)
	end
end)

test("pieces have real colours and sizes, and stay near their limb", function()
	for _, piece in Costume.build() do
		Palette.rgb(piece.color)
		for i = 1, 3 do
			assert(piece.size[i] > 0 and piece.size[i] < 1, piece.limb)
			assert(math.abs(piece.at[i]) < 0.5, piece.limb)
		end
	end
end)

test("light enough for several players", function()
	assert(#Costume.build() < 180, tostring(#Costume.build()))
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

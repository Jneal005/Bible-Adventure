--!strict
-- "Joppa" (JON 1:3): a small harbour on a rocky coast, a wooden merchant ship with
-- one square sail, oars and a steering oar, and the open sea. A second hull lies
-- far out on the water for the storm (1:4), so the player can stand on a deck with
-- no shore near. The ships follow what is known of ships of the time, at a smaller
-- scale. Creative reconstruction. Pure, in metres; +X is east (out to sea), +Z south.

local Camp = require("./Camp")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Joppa"
Land.ORIGIN = { 2900, 10900 }
Land.GROUND = 112
Land.BLOCKS = 10
Land.SHORE = 0 -- the water begins at x = 0
Land.QUAY = { -4, 0 }
Land.SHIP = { 10, 0 } -- the ship at the quay
Land.SEA = { 54, 0 } -- the ship out at sea
Land.DECK = 2.6 -- the deck, above the land's ground
Land.WATER = 1.2

Land.PLACES = {
	jopquay = { at = { -10, 4 }, face = Land.SHIP },
	jopdeck = { at = { Land.SEA[1] - 3, Land.SEA[2] + 0.6 }, face = { Land.SEA[1] + 6, Land.SEA[2] } },
	joprail = { at = { Land.SEA[1], Land.SEA[2] + 1.4 }, face = { Land.SEA[1], Land.SEA[2] + 20 } },
	jopstern = { at = { Land.SEA[1] - 6, Land.SEA[2] }, face = { Land.SEA[1] + 6, Land.SEA[2] } },
	jophill = { at = { -8, -16 }, face = { -14, -20 } }, -- a hillside above the sea
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function onDeck(x: number, z: number): boolean -- the decks and the quay are raised ground
	if math.abs(z) > 1.9 then
		return false
	end
	return (x > -8 and x < Land.SHIP[1] + 7) or math.abs(x - Land.SEA[1]) < 7
end
function Land.height(x: number, z: number): number
	if onDeck(x, z) then
		return Land.DECK
	elseif x > Land.SHORE + 2 then
		return 0.6 -- the sea floor, under the water
	end
	local hill = 7 * smooth((-x - 10) / 30)
	local rough = 0.5 * math.sin(z * 0.13) * math.cos(x * 0.11)
	return math.clamp(2 + hill + rough * smooth((-x - 4) / 6), 0.6, 9)
end
function Land.kind(x: number, z: number, height: number): string
	if onDeck(x, z) then
		return if x < 2 then "Cobblestone" else "WoodPlanks"
	elseif x > -6 then
		return if x > 2 then "Sand" else "Rock"
	end
	return if height > 6 then "Rock" else "Sand"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local S, Q = Land.SEA, Land.QUAY
local function jar(i: number): any
	local first = { id = "jopjar" .. i, group = "cargo", at = { Q[1] - 6, Q[2] + 2 + i * 1.4 }, object = "A cargo jar on the quay", action = "Lift it", hold = 0.6, reach = 2.6, sound = "tap", gives = "water" }
	if i > 1 then
		first.after = "jophold" .. (i - 1)
	end
	return first
end
local function hold(i: number): any
	return { id = "jophold" .. i, group = "cargo", takes = "water", at = { Q[1] - 0.4, Q[2] + 1 }, object = "The ship's hold", action = "Hand it down", hold = 0.6, reach = 3, sound = "tap" }
end
local function throw(i: number): any
	return { id = "jopthrow" .. i, group = "lighten", at = { S[1] - 4 + i * 2.6, S[2] + 1.4 }, object = "A cargo jar, lashed down", action = "Cut it loose and heave it over", hold = 0.8, reach = 2.6, sound = "groan" }
end
Land.SPOTS = {
	jar(1), hold(1), jar(2), hold(2), jar(3), hold(3),
	{ id = "jopfare", group = "fare", at = { Q[1] - 3, Q[2] - 2 }, object = "A quiet passenger", action = "Take his fare", hold = 1, reach = 3, sound = "tap", says = line("He pays without haggling and does not look you in the eye.") },
	{ id = "jopcast", group = "fare", after = "jopfare", at = { Q[1] - 1, Q[2] - 3 }, object = "The mooring rope", action = "Cast off", strokes = 3, reach = 3, sound = "rustle" },
	{ id = "joplines", group = "lighten", at = { S[1] - 1, S[2] - 1.4 }, object = "The sail lines, snapping", action = "Hold them", strokes = 5, reach = 3, sound = "breath" },
	throw(1), throw(2), throw(3),
	{ id = "joprow", group = "row", at = { S[1] - 2, S[2] + 1.2 }, object = "An oar", action = "Row for land", strokes = 12, beat = 0.9, reach = 3, sound = "breath", says = line("Every stroke, and the shore is no nearer.") },
	-- episode 63: the grain ship (ACT 27-28)
	{ id = "jopspring", group = "learn", at = { -12, 6 }, object = "A spring by the harbour", action = "Fill a water skin", hold = 0.8, reach = 3, sound = "rustle", gives = "water" },
	{ id = "jopcask", group = "learn", takes = "water", at = { 6, 1 }, object = "The water casks on deck", action = "Pour it in", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "jopcoil", group = "learn", at = { 9, -1 }, object = "A loose rope on deck", action = "Coil it", strokes = 4, reach = 2.6, sound = "rustle" },
	{ id = "joptrim", group = "learn", at = { 13, -1.2 }, object = "The mainsail sheet", action = "Trim the sail", strokes = 5, reach = 2.6, sound = "groan" },
	{ id = "jopsteer", group = "learn", at = { 3, 1 }, object = "The steering oars", action = "Take a turn at them", hold = 2, reach = 2.6, sound = "groan", says = line("Two great oars, one on each side. The ship answers slowly.") },
	{ id = "jopboat", group = "storm", at = { S[1] - 6, S[2] - 1 }, object = "The ship's boat, towing behind", action = "Haul it in", strokes = 8, beat = 0.9, reach = 2.6, sound = "groan" },
	{ id = "jopgird", group = "storm", after = "jopboat", at = { S[1] - 2, S[2] + 1.4 }, object = "Cables", action = "Pass them under the hull", strokes = 8, beat = 0.9, reach = 2.6, sound = "groan" },
	{ id = "jopstrike", group = "storm", after = "jopgird", at = { S[1] + 2, S[2] - 1.4 }, object = "The sail", action = "Strike it", strokes = 6, beat = 0.9, reach = 2.6, sound = "groan" },
	{ id = "jopsound1", group = "sound", at = { S[1] + 5, S[2] - 1 }, object = "The lead line", action = "Cast it and read the depth", strokes = 4, reach = 2.6, sound = "rustle", says = line("Twenty fathoms.") },
	{ id = "jopsound2", group = "sound", after = "jopsound1", at = { S[1] + 5, S[2] + 1 }, object = "The lead line", action = "Cast it again", strokes = 4, reach = 2.6, sound = "rustle", says = line("Fifteen fathoms. Land is close, and you cannot see it.") },
	{ id = "jopanchor1", group = "anchors", at = { S[1] - 6, S[2] + 1.2 }, object = "An anchor at the stern", action = "Heave it over", hold = 1, reach = 2.6, sound = "groan" },
	{ id = "jopanchor2", group = "anchors", after = "jopanchor1", at = { S[1] - 4.4, S[2] - 1.2 }, object = "The second anchor", action = "Heave it over", hold = 1, reach = 2.6, sound = "groan" },
	{ id = "jopanchor3", group = "anchors", after = "jopanchor2", at = { S[1] - 6, S[2] - 1.2 }, object = "The third anchor", action = "Heave it over", hold = 1, reach = 2.6, sound = "groan" },
	{ id = "jopanchor4", group = "anchors", after = "jopanchor3", at = { S[1] - 4.4, S[2] + 1.2 }, object = "The fourth anchor", action = "Heave it over", hold = 1, reach = 2.6, sound = "groan", says = line("All four anchors are down at the back of the ship. Now there is nothing to do but wait for the day.") },
	{ id = "jopbread", group = "dawn", at = { S[1], S[2] + 0.6 }, object = "Bread, broken for everyone", action = "Eat", hold = 1.4, reach = 3, sound = "rustle" },
	{ id = "jopwheat", group = "dawn", after = "jopbread", at = { S[1] + 3, S[2] - 1.2 }, object = "The wheat in the hold", action = "Throw it into the sea", strokes = 6, beat = 0.9, reach = 2.6, sound = "rustle" },
	{ id = "jopsticks", group = "fire", at = { -8, 10 }, object = "Driftwood and sticks", action = "Gather an armful", hold = 0.8, reach = 3, sound = "rustle", gives = "wood" },
	{ id = "jopfire", group = "fire", takes = "wood", at = { -3, 8 }, object = "The fire on the beach", action = "Lay the sticks on", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "jopmend", group = "winter", at = { -2, -6 }, object = "An islander's torn net", action = "Help mend it", strokes = 6, reach = 3, sound = "rustle" },
	{ id = "jopgift", group = "winter", at = { -14, -8 }, object = "Food the islanders bring for the voyage", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "bags" },
	{ id = "jopstow", group = "winter", takes = "bags", at = { 6, -1.2 }, object = "The hold of the next ship", action = "Stow it", hold = 0.8, reach = 3, sound = "tap" },
} :: { any }

local function hull(kit: any, y: number, mast: boolean)
	kit.add("Block", { 14, 1.6, 4.2 }, { 0, y - 0.9, 0 }, "timberDark")
	for _, s in { -1, 1 } do -- the gunwales, low enough to step over at the middle
		kit.add("Block", { 14, 0.5, 0.2 }, { 0, y + 0.25, s * 2.15 }, "timberDark")
	end
	kit.ball({ 2, 1.8, 2.2 }, { 7.4, y - 0.4, 0 }, "timberDark") -- the bow
	kit.ball({ 2, 1.8, 2.2 }, { -7.4, y - 0.4, 0 }, "timberDark")
	kit.rod({ -7.6, y + 1.2, 1 }, { -8.6, y - 1.6, 1.6 }, 0.12, "timber") -- the steering oar
	for k = -2, 2 do -- the oars
		kit.rod({ k * 2.4, y + 0.3, 2.2 }, { k * 2.4 - 0.8, y - 1.6, 4.4 }, 0.06, "timber")
		kit.rod({ k * 2.4, y + 0.3, -2.2 }, { k * 2.4 - 0.8, y - 1.6, -4.4 }, 0.06, "timber")
	end
	if mast then
		kit.rod({ 0, y, 0 }, { 0, y + 8, 0 }, 0.16, "timberDark")
		kit.add("Block", { 0.1, 4.4, 6 }, { 0.2, y + 5.4, 0 }, "tent")
		kit.rod({ 0.2, y + 7.6, -3.2 }, { 0.2, y + 7.6, 3.2 }, 0.08, "timber")
	end
	for k = 0, 3 do -- cargo jars lashed amidships
		Camp.jar(kit, -4 + k * 2.6, 1.4, 1)
	end
end

Land.SETS = {
	-- the ship's sail, torn loose in the storm
	lampstands = { at = { -14, -21 }, draw = function(kit: any) -- "seven golden candlesticks" (REV 1:12), in a half circle
		for k = 0, 6 do
			local a = math.pi * (k / 6)
			local x, z = math.cos(a) * 3, -math.sin(a) * 2.4
			kit.rod({ x, 0, z }, { x, 1.4, z }, 0.06, "gold")
			kit.ball({ 0.16, 0.24, 0.16 }, { x, 1.56, z }, "flame")
		end
	end },
	glory = { at = { -14, -21 }, draw = function(kit: any) -- the light John saw, with no figure drawn
		kit.ball({ 3, 4, 3 }, { 0, 2.4, -1 }, "glory")
	end },
	beachfire = { at = { -3, 8 }, draw = function(kit: any) -- "they kindled a fire" (ACT 28:2)
		kit.ball({ 0.7, 0.4, 0.7 }, { 0, 0.3, 0 }, "flame")
		kit.ball({ 0.4, 0.6, 0.4 }, { 0, 0.6, 0 }, "flameLight")
	end },
	torn = { at = S, draw = function(kit: any)
		kit.add("Block", { 0.1, 2, 4 }, { 1.4, 3.4, 1 }, "tent")
	end },
	fire = { at = { S[1] + 4, S[2] }, draw = function(kit: any) -- "offered a sacrifice" (1:16): a small fire on deck
		kit.add("Block", { 1, 0.2, 1 }, { 0, 0.1, 0 }, "stoneDark")
		kit.ball({ 0.5, 0.7, 0.5 }, { 0, 0.5, 0 }, "flame")
		kit.ball({ 0.6, 1.2, 0.6 }, { 0, 1.4, 0 }, "smoke")
	end },
	fish = { at = { S[1] + 2, S[2] + 14 }, draw = function(kit: any) -- "a great fish" (1:17): a dark shape under the water
		kit.ball({ 12, 0.6, 4 }, { 0, Land.WATER - 0.2, 0 }, "abyss") -- the sea floor is at 0.6, the water's top at 1.5
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	kit.start("Sea", ox + 42, oz, false, 0) -- the Great Sea
	kit.add("Block", { 80, 0.6, 140 }, { 0, Land.WATER, 0 }, "water")
	kit.start("Quay", ox + Q[1], oz + Q[2], false, 0) -- a stone quay out into the water
	kit.add("Block", { 8, Land.DECK - 0.1, 4 }, { 0, Land.DECK / 2 - 0.1, 0 }, "stone")
	kit.start("Ship", ox + Land.SHIP[1], oz + Land.SHIP[2], false, 0)
	hull(kit, Land.DECK, true)
	kit.start("ShipAtSea", ox + S[1], oz + S[2], false, 0)
	hull(kit, Land.DECK, true)
	for k = 0, 9 do -- the town on the rock above the harbour
		local x, z = -20 - (k % 3) * 7, -24 + (k // 3) * 12
		start("Town" .. k % 3, x, z, 0.2)
		Houses.house(kit, 4.4, 4, 2.6, if k % 2 == 0 then "doorBlue" else "bark", 130 + k)
	end
	for k = 0, 11 do -- rocks along the shore
		start("Rocks", 1, -50 + k * 9, 0.4)
		kit.ball({ 2.6, 1.6, 2.2 }, { 0, 0.6, 0 }, if k % 2 == 0 then "rock" else "rockDark")
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(-240, 0, 0, 150, 16, 5, { "grass", "rock" })

	start("Return", -12, 6)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -48, 0, 1, 120 }, { 80, 0, 1, 120 }, { 16, 60, 128, 1 }, { 16, -60, 128, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land

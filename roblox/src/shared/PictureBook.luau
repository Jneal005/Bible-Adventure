--!strict
-- The picture book of Genesis 1-3: what is seen while each verse is read. Each
-- entry says in words what the picture is (for J to review: docs/picture-book-
-- genesis-1-3.md is made from these), and lists the cues that play it. Every
-- picture is Creative reconstruction of what the verse itself says; nothing is
-- added to the text. God is never drawn: only light, breath and wind. StoryStage
-- adds these to each scene's "when", after what is already there.
--
-- Places are metres in a land: "newland" (Genesis 1), "eden", "field". "near"
-- puts a picture that many metres in front of the eyes, wherever they are.

local Eden = require("./Eden")
local Field = require("./Field")
local Naming = require("./Naming")
local NewLand = require("./NewLand")

local LABEL = "Creative reconstruction"

local function pic(kind: string, view: { [string]: any }): any
	local made: { [string]: any } = { kind = "cue", cue = "picture", picture = kind, label = LABEL }
	for key, value in view do
		made[key] = value
	end
	return made
end
local function look(at: { number }, high: number, seconds: number?, land: string?): any
	return { kind = "cue", cue = "look", at = at, high = high, seconds = seconds or 2.5, land = land }
end
local function hear(sound: string): any
	return { kind = "cue", cue = "hear", sound = sound }
end

-- Genesis 1 is seen from above the waters and the land.
local N = "newland"
local SEA = 26.05 -- the waters before they are gathered (GEN 1:9)
local AHEAD = { 4, -8 } -- in front of where the witness begins
local HORIZON = { 4, -70 }
local MAN = { 47, -20 }

local Book = {}

Book.PAGES = {
	-- Genesis 1: the first day
	["GEN 1:1"] = { about = "Black screen; only the low sound of deep water. Nothing has been made to see yet.", cues = {} },
	["GEN 1:2"] = {
		about = "The darkness lifts just enough to see the dark deep. A slow ring of movement spreads over the face of the waters, with a breath of wind. No shape or light is shown for the Spirit.",
		cues = {
			{ kind = "cue", cue = "world", state = "deep", seconds = 0 },
			{ kind = "cue", cue = "around", around = "gale" },
			pic("ripple", { land = N, at = AHEAD, y = SEA, wide = 50, color = "riverFoam", seconds = 14 }),
			pic("motes", { land = N, at = AHEAD, y = SEA, wide = 30, color = "white", rise = 0.15, spread = 80, thin = 0.75, rate = 25, seconds = 14 }),
		},
	},
	["GEN 1:3"] = { about = "Light fills the world (already there). Beams of light come down onto the water in front of you.", cues = {
		pic("rays", { land = N, at = AHEAD, y = SEA, long = 40, count = 6, wait = 2, seconds = 10 }),
	} },
	["GEN 1:4"] = { about = "A warm light rises far off over the waters: the light, seen to be good, apart from the darkness.", cues = {
		pic("glow", { land = N, at = HORIZON, y = 34, size = 7, color = "flameLight", turn = true, seconds = 10 }),
	} },
	["GEN 1:5"] = { about = "Soft motes of light drift over the water as the first evening and morning go by.", cues = {
		pic("motes", { land = N, at = { 4, 4 }, y = SEA + 1, wide = 20, color = "gold", rise = 0.2, spread = 60, rate = 20, seconds = 12 }),
	} },
	-- the second day
	["GEN 1:6"] = { about = "A wide pale ring opens across the middle of the waters, where the firmament will part them.", cues = {
		pic("ripple", { land = N, at = AHEAD, y = 32, wide = 70, color = "sky", seconds = 12 }),
	} },
	["GEN 1:7"] = { about = "The sky opens (already there) as mist rises from the waters below to the waters above.", cues = {
		pic("motes", { land = N, at = AHEAD, y = SEA, wide = 24, color = "white", soft = true, rise = 3, spread = 10, rate = 40, thin = 0.6, mote = 0.6, seconds = 12 }),
	} },
	["GEN 1:8"] = { about = "A soft blue light high in the open sky: the firmament called Heaven.", cues = {
		pic("glow", { land = N, at = { 4, -24 }, y = 44, size = 5, color = "sky", turn = true, seconds = 10 }),
	} },
	-- the third day
	["GEN 1:9"] = { about = "The eyes turn north as a great ring draws back across the water, before the dry land appears (already there).", cues = {
		pic("ripple", { land = N, at = { 4, -20 }, y = SEA, wide = 80, color = "riverFoam", turn = true, seconds = 12 }),
	} },
	["GEN 1:10"] = { about = "Dust drifts off the new dry land, called Earth, beside the gathered Seas.", cues = {
		pic("motes", { land = N, at = NewLand.CATTLE, high = 0.3, wide = 14, color = "leather", dim = true, rise = 0.5, spread = 50, rate = 25, turn = true, seconds = 10 }),
	} },
	["GEN 1:11"] = { about = "Little green motes rise from the bare ground where the grass is about to spring up.", cues = {
		pic("motes", { land = N, at = NewLand.GRASS, high = 0.2, wide = 8, color = "lime", rise = 0.8, rate = 35, turn = true, seconds = 10 }),
	} },
	["GEN 1:12"] = { about = "Grass, herbs and fruit trees grow (already there); seed-like motes drift round the herb.", cues = {
		pic("motes", { land = N, at = NewLand.HERB, high = 0.4, wide = 5, color = "grass", rise = 0.4, rate = 25, seconds = 12 }),
	} },
	["GEN 1:13"] = { about = "A low warm glow on the far horizon: the evening and the morning of the third day.", cues = {
		pic("glow", { land = N, at = HORIZON, y = 6, size = 9, color = "flameLight", seconds = 9 }),
	} },
	-- the fourth day
	["GEN 1:14"] = { about = "Small points of light come out high in the firmament, for signs, seasons, days and years.", cues = {
		pic("motes", { land = N, at = { 4, -30 }, y = 46, wide = 50, color = "white", rise = 0.05, spread = 180, rate = 18, mote = 0.35, seconds = 12 }),
	} },
	["GEN 1:15"] = { about = "Beams of light reach down onto the earth.", cues = {
		pic("rays", { land = N, at = NewLand.GRASS, high = 0, long = 40, count = 5, wide = 2, turn = true, seconds = 10 }),
	} },
	["GEN 1:16"] = { about = "The sun, moon and stars are made (already there); more stars shine out high above.", cues = {
		pic("motes", { land = N, at = { 4, -40 }, y = 55, wide = 70, color = "white", rise = 0.05, spread = 180, rate = 30, mote = 0.4, seconds = 14 }),
	} },
	["GEN 1:17"] = { about = "Light falls on the high hill.", cues = {
		pic("rays", { land = N, at = NewLand.LOOKOUT, high = 1, long = 40, count = 4, wide = 2, turn = true, seconds = 10 }),
	} },
	["GEN 1:18"] = { about = "A warm light low on the horizon, between the day and the night.", cues = {
		pic("glow", { land = N, at = HORIZON, y = 8, size = 8, color = "gold", seconds = 9 }),
	} },
	["GEN 1:19"] = { about = "A gentle glow: the evening and the morning of the fourth day.", cues = {
		pic("glow", { land = N, at = HORIZON, y = 5, size = 9, color = "flameLight", seconds = 8 }),
	} },
	-- the fifth day
	["GEN 1:20"] = { about = "The sea stirs: rings spread and bubbles rise from the water, before the creatures come.", cues = {
		pic("ripple", { land = N, at = { 4, 8 }, y = 0.05, wide = 30, color = "riverFoam", turn = true, seconds = 12 }),
		pic("motes", { land = N, at = { 4, 8 }, y = 0.05, wide = 16, color = "white", rise = 0.6, rate = 40, seconds = 12 }),
	} },
	["GEN 1:21"] = { about = "The great whales, fish, the creatures that go in and out of the water, and the birds appear (already there).", cues = {} },
	["GEN 1:22"] = { about = "A soft light over the sea, and spray in the air where the creatures fill the waters and the birds fly.", cues = {
		pic("glow", { land = N, at = { 4, 14 }, y = 6, size = 3, color = "glory", seconds = 9 }),
		pic("motes", { land = N, at = { 4, 10 }, y = 0.1, wide = 24, color = "white", rise = 1.5, rate = 30, thin = 0.6, seconds = 10 }),
	} },
	["GEN 1:23"] = { about = "A gentle glow: the evening and the morning of the fifth day.", cues = {
		pic("glow", { land = N, at = HORIZON, y = 5, size = 9, color = "flameLight", seconds = 8 }),
	} },
	-- the sixth day
	["GEN 1:24"] = { about = "Dust lifts from the earth where the cattle, creeping things and beasts will come.", cues = {
		pic("motes", { land = N, at = NewLand.CATTLE, high = 0.2, wide = 10, color = "leather", dim = true, rise = 0.8, rate = 35, turn = true, seconds = 10 }),
	} },
	["GEN 1:25"] = { about = "The beasts appear (already there); dust settles round them.", cues = {
		pic("motes", { land = N, at = NewLand.BEASTS, high = 0.2, wide = 10, color = "leather", dim = true, rise = 0.4, rate = 20, seconds = 10 }),
	} },
	["GEN 1:26"] = { about = "The eyes turn to an open place among the living things, where a soft light gathers.", cues = {
		pic("glow", { land = N, at = MAN, high = 1.4, size = 1.6, color = "glory", turn = true, come = 9, seconds = 12 }),
	} },
	["GEN 1:27"] = { about = "From the light a man is formed, and then a woman beside him: two shapes of soft light on the open earth among the animals; the view drifts a little nearer to see them (not in the garden, which comes in Genesis 2:8). They stay through the end of the sixth day.", cues = {
		pic("motes", { land = N, at = MAN, high = 0.1, wide = 3, color = "glory", rise = 1, rate = 40, seconds = 8 }),
		pic("figure", { land = N, at = MAN, high = 0, turn = true, come = 9, seconds = 90, fade = 4, also = { { woman = true, beside = 1.3, after = 3.5, turn = false } } }),
	} },
	["GEN 1:28"] = { about = "A warm light rests over the man and the woman as they are blessed.", cues = {
		pic("glow", { land = N, at = { 47.8, -20.4 }, high = 3.2, size = 2.4, color = "gold", seconds = 10 }),
	} },
	["GEN 1:29"] = { about = "Seeds and green motes drift near them: every herb bearing seed and every fruit tree, given for meat.", cues = {
		pic("motes", { land = N, at = { 45, -17 }, high = 0.4, wide = 6, color = "lime", rise = 0.5, rate = 25, seconds = 10 }),
	} },
	["GEN 1:30"] = { about = "The eyes go to the cattle, with green motes over the grass they are given to eat.", cues = {
		pic("motes", { land = N, at = NewLand.CATTLE, high = 0.2, wide = 10, color = "grass", rise = 0.4, rate = 25, turn = true, seconds = 10 }),
	} },
	["GEN 1:31"] = { about = "Broad golden light falls over the whole land: every thing that was made, very good.", cues = {
		pic("rays", { land = N, at = { 20, -16 }, high = 0, long = 45, count = 8, wide = 7, color = "gold", seconds = 12 }),
	} },
	-- the seventh day
	["GEN 2:1"] = { about = "Stars over the finished heavens and earth, and all the host of them.", cues = {
		pic("motes", { land = N, at = { 4, -30 }, y = 50, wide = 70, color = "white", rise = 0.05, spread = 180, rate = 25, mote = 0.35, seconds = 12 }),
	} },
	["GEN 2:2"] = { about = "Everything grows still. A calm light lies on the horizon.", cues = {
		{ kind = "cue", cue = "around", around = "hush" },
		pic("glow", { land = N, at = HORIZON, y = 8, size = 9, color = "linen", seconds = 12 }),
	} },
	["GEN 2:3"] = { about = "Gentle golden light over all: the seventh day blessed and sanctified.", cues = {
		pic("rays", { land = N, at = { 10, -14 }, high = 0, long = 45, count = 7, wide = 6, color = "gold", seconds = 14 }),
	} },

	-- Genesis 2: before the garden, on the bare land of Genesis 1
	["GEN 2:4"] = { about = "The bare land and the sky, with a few stars: the generations of the heavens and the earth.", cues = {
		pic("motes", { land = N, at = { 4, -30 }, y = 46, wide = 60, color = "white", rise = 0.05, spread = 180, rate = 15, mote = 0.3, seconds = 12 }),
	} },
	["GEN 2:5"] = { about = "Dry dust blows low over the bare ground: no plant yet, no rain, and no man to till it.", cues = {
		pic("motes", { land = N, at = NewLand.CATTLE, high = 0.2, wide = 16, color = "leather", dim = true, rise = 0.2, spread = 70, rate = 20, turn = true, seconds = 12 }),
	} },
	["GEN 2:6"] = { about = "A mist rises from the earth and spreads over the whole face of the ground.", cues = {
		pic("motes", { land = N, at = NewLand.CATTLE, high = 0, wide = 30, color = "white", soft = true, rise = 0.4, spread = 40, rate = 50, thin = 0.7, mote = 1.2, seconds = 14 }),
	} },
	["GEN 2:7"] = { about = "Dust of the ground lifts in front of the eyes, then a breath of light, and you wake as the man (the waking is already there).", cues = {
		pic("motes", { near = 3, high = -1, wide = 2.5, color = "leather", dim = true, rise = 0.7, rate = 18, mote = 0.2, seconds = 12 }),
		pic("motes", { near = 2.5, high = 0, wide = 1.5, color = "glory", rise = 0.4, rate = 25, wait = 3, seconds = 9 }),
	} },
	["GEN 2:8"] = { about = "Light falls on the garden all round you, newly planted eastward in Eden, and green motes drift among the plants.", cues = {
		pic("rays", { near = 6, high = -1.5, long = 30, count = 5, wide = 2, color = "gold", seconds = 10 }),
		pic("motes", { near = 4, high = -1, wide = 6, color = "lime", rise = 0.5, rate = 25, seconds = 10 }),
	} },
	["GEN 2:9"] = { about = "The eyes go to the midst of the garden, where a soft light shows the tree of life and the tree of knowledge of good and evil.", cues = {
		look(Eden.MIDST, 2.2, 2.5),
		pic("glow", { land = "eden", at = Eden.LIFE, high = 6, size = 1.6, color = "lifeFruit", seconds = 10 }),
		pic("glow", { land = "eden", at = Eden.KNOWLEDGE, high = 6, size = 1.6, color = "gold", seconds = 10 }),
	} },
	["GEN 2:10"] = { about = "Light ripples on the river that waters the garden and parts into four heads.", cues = {
		pic("ripple", { near = 5, high = -1.5, wide = 8, color = "riverFoam", seconds = 10 }),
	} },
	["GEN 2:11"] = { about = "Read at the stone over the river's head (you are there).", cues = {} },
	["GEN 2:12"] = { about = "Read at the stone over the river's head (you are there).", cues = {} },
	["GEN 2:13"] = { about = "Read at the stone over the river's head (you are there).", cues = {} },
	["GEN 2:14"] = { about = "Read at the stone over the river's head (you are there).", cues = {} },
	["GEN 2:15"] = { about = "Green motes in front of you: the garden, to dress it and to keep it.", cues = {
		pic("motes", { near = 3, high = -1, wide = 3, color = "grass", rise = 0.4, rate = 25, seconds = 10 }),
	} },
	["GEN 2:16"] = { about = "Warm light round the fruit trees: of every tree you may freely eat.", cues = {
		pic("glow", { near = 4, high = 0.6, size = 1.4, color = "gold", seconds = 9 }),
	} },
	["GEN 2:17"] = { about = "The eyes go to the tree of knowledge of good and evil, its fruit shown by a small light; it is not to be eaten.", cues = {
		look(Eden.KNOWLEDGE, 2.4, 2.5),
		pic("glow", { land = "eden", at = Eden.KNOWLEDGE, high = 2.4, size = 0.7, color = "redPale", seconds = 10 }),
	} },
	["GEN 2:18"] = { about = "A small warm light in front of you: it is not good that the man should be alone.", cues = {
		pic("glow", { near = 3, high = 0, size = 0.8, color = "flameLight", seconds = 9 }),
	} },
	["GEN 2:19"] = { about = "Dust lifts from the ground before the animals are brought to you to be named (the naming is already there).", cues = {
		pic("motes", { near = 5, high = -1, wide = 5, color = "leather", dim = true, rise = 0.6, rate = 35, seconds = 10 }),
	} },
	["GEN 2:20"] = { about = "Each animal comes to you and goes to its mate (already there).", cues = {} },
	["GEN 2:21"] = { about = "A soft light as the deep sleep falls (the sleep is already there). Nothing of the rib is shown.", cues = {
		pic("glow", { near = 2.5, high = -0.3, size = 0.9, color = "glory", seconds = 6 }),
	} },
	["GEN 2:22"] = { about = "The woman is brought to you (already there); a gentle light round where she stands.", cues = {
		pic("glow", { land = "eden", at = { 0, -4.7 }, high = 1.6, size = 1.6, color = "glory", wait = 3, seconds = 9 }),
	} },
	["GEN 2:23"] = { about = "Your eyes rest on her as you speak.", cues = {
		look({ 0, -4.7 }, 1.6, 2),
	} },
	["GEN 2:24"] = { about = "A warm light between the two of you.", cues = {
		pic("glow", { land = "eden", at = { 0, -2.9 }, high = 1.2, size = 1.1, color = "flameLight", seconds = 9 }),
	} },
	["GEN 2:25"] = { about = "Golden motes in the air: the two of them, and not ashamed. (She stands behind the flowering bushes, as before.)", cues = {
		pic("motes", { land = "eden", at = { 0, -3.5 }, high = 0.6, wide = 4, color = "gold", rise = 0.3, rate = 18, seconds = 10 }),
	} },

	-- Genesis 3
	["GEN 3:1"] = { about = "The eyes go to the serpent's head in the tree (already there).", cues = {} },
	["GEN 3:2"] = { about = "The eyes turn to the woman as she answers.", cues = {
		look({ 7.5, -6.6 }, 1.6, 2),
	} },
	["GEN 3:3"] = { about = "A small light on the fruit of the tree in the midst of the garden.", cues = {
		pic("glow", { land = "eden", at = Eden.KNOWLEDGE, high = 2.2, size = 0.5, color = "redPale", seconds = 9 }),
	} },
	["GEN 3:4"] = { about = "The eyes go back to the serpent.", cues = {
		look({ 6.1, -7.3 }, 2.1, 2),
	} },
	["GEN 3:5"] = { about = "The small light on the fruit glows, then fades.", cues = {
		pic("glow", { land = "eden", at = Eden.KNOWLEDGE, high = 2.2, size = 0.6, color = "gold", seconds = 7 }),
	} },
	["GEN 3:6"] = { about = "Her hand holds out the fruit, the eyes go down, and it is dark (already there). The eating is not shown.", cues = {} },
	["GEN 3:7"] = { about = "Fig leaves drift down in front of you as the screen lightens (the gathering and sewing are yours to do).", cues = {
		pic("leaves", { near = 2.2, high = -0.4, count = 8, seconds = 12 }),
	} },
	["GEN 3:8"] = { about = "The trees stir and leaves rustle in the cool of the day; a soft light moves far off among the trees. No figure is drawn.", cues = {
		hear("rustle"),
		pic("motes", { near = 6, high = 0.5, wide = 8, color = "leafLight", rise = 0.2, spread = 80, rate = 20, seconds = 10 }),
		pic("glow", { near = 16, aside = 4, high = 0.8, size = 1.4, color = "glory", wait = 3, seconds = 9 }),
	} },
	["GEN 3:9"] = { about = "The soft light among the trees, nearer, as the LORD God calls.", cues = {
		pic("glow", { near = 11, aside = -2, high = 0.8, size = 1.6, color = "glory", seconds = 10 }),
	} },
	["GEN 3:10"] = { about = "The eyes go down; a sigh.", cues = {
		hear("sigh"),
	} },
	["GEN 3:11"] = { about = "A soft light over the open lawn.", cues = {
		pic("glow", { land = "eden", at = { 0, -1 }, high = 3, size = 1.5, color = "glory", seconds = 9 }),
	} },
	["GEN 3:12"] = { about = "The eyes turn to the woman.", cues = {
		look({ 2.4, -5 }, 1.6, 2),
	} },
	["GEN 3:13"] = { about = "The eyes turn to the serpent in the bush.", cues = {
		look({ -2.2, -5 }, 0.6, 2),
	} },
	["GEN 3:14"] = { about = "The serpent goes on its belly, and dust lifts behind it (the going is already there).", cues = {
		pic("motes", { land = "eden", at = { -4, -4.4 }, high = 0, wide = 3, color = "leather", dim = true, rise = 0.3, rate = 30, wait = 2, seconds = 9 }),
	} },
	["GEN 3:15"] = { about = "A small, steady light near the woman: the promise about her seed.", cues = {
		pic("glow", { land = "eden", at = { 2.4, -5 }, high = 0.6, size = 0.7, color = "gold", seconds = 10 }),
	} },
	["GEN 3:16"] = { about = "The eyes rest on the woman.", cues = {
		look({ 2.4, -5 }, 1.5, 2),
	} },
	["GEN 3:17"] = { about = "Dry dust blows over the ground at your feet: cursed is the ground for thy sake.", cues = {
		pic("motes", { near = 3, high = -1.2, wide = 4, color = "leather", dim = true, rise = 0.3, spread = 70, rate = 30, seconds = 10 }),
	} },
	["GEN 3:18"] = { about = "Dark specks drift low over the ground: thorns and thistles.", cues = {
		pic("motes", { near = 3, high = -1.2, wide = 4, color = "stoneDark", dim = true, rise = 0.15, rate = 20, seconds = 9 }),
	} },
	["GEN 3:19"] = { about = "Dust falls slowly in front of the eyes: dust thou art, and unto dust shalt thou return.", cues = {
		pic("motes", { near = 2.5, high = 1.2, wide = 2.5, color = "leather", dim = true, rise = -0.4, rate = 30, seconds = 10 }),
	} },
	["GEN 3:20"] = { about = "A warm light round Eve: the mother of all living.", cues = {
		pic("glow", { land = "eden", at = { 1.9, -3.2 }, high = 1.5, size = 1.4, color = "flameLight", seconds = 9 }),
	} },
	["GEN 3:21"] = { about = "A soft light as the coats of skins are given (being clothed is already there). Nothing else is shown.", cues = {
		pic("glow", { near = 2.5, high = -0.3, size = 1, color = "glory", seconds = 7 }),
	} },
	["GEN 3:22"] = { about = "The screen lightens east of the garden; far off, a small light where the tree of life is kept.", cues = {
		{ kind = "cue", cue = "wake", seconds = 3 },
		pic("glow", { land = "field", at = { Field.GATE[1] - 6, Field.GATE[2] }, high = 3, size = 1, color = "lifeFruit", seconds = 12 }),
	} },
	["GEN 3:23"] = { about = "Dust lifts from the bare ground you are sent to till.", cues = {
		pic("motes", { land = "field", at = Field.ROW, high = 0.1, wide = 8, color = "leather", dim = true, rise = 0.5, rate = 30, seconds = 10 }),
	} },
	["GEN 3:24"] = { about = "At the east of the garden, the cherubims as tall shapes of light with wide wings, and a flaming sword between them turning every way. They stay while you work the field.", cues = {
		look(Field.GATE, 2, 2.5, "field"),
		pic("guard", { land = "field", at = Field.GATE, face = Field.ROW, seconds = 240 }),
	} },
}

-- The beats the story already acts out are kept as they are; these come after.
Book.EPISODES = { "ep01_let_there_be_light", "ep02_the_garden", "ep03_the_fall" }
Book.LABEL = LABEL
Book.STAND = Naming.STAND

return Book

--!strict
-- How episode 4 (GEN 4:1-16) is acted out. See StoryStage for the pieces. The
-- killing is never shown or played; no altar is drawn, for the text names none;
-- and how the LORD showed his respect is left to the verse.

local Home = require("../Homestead")
local Nod = require("../Nod")

local ADDED = "Gameplay addition"
local LAND = "homestead"

local function flock(count: number, follow: boolean, at: { number }): { any }
	local list = {}
	for i = 1, count do
		local a, out = i * 2.4, 1.6 + 1.3 * math.sqrt(i)
		table.insert(list, {
			who = "sheep",
			id = "ewe" .. i,
			land = LAND,
			graze = true,
			at = { at[1] + math.cos(a) * out, at[2] + math.sin(a) * out },
			follow = if follow then i else nil,
		})
	end
	return list
end
local function with(list: { any }, ...: any): { any }
	local all = table.clone(list)
	for _, one in { ... } do
		table.insert(all, one)
	end
	return all
end
local function near(at: { number }, r: number, land: string?): any
	return { x = at[1], z = at[2], r = r, land = land or LAND }
end
local function lamb(id: string, at: { number }): any
	return { who = "sheep", id = id, land = LAND, at = at, scale = 0.62, graze = true }
end

local ADAM = { who = "Adam", land = LAND, at = { 2.6, 4 }, face = { 1, 5 } }
local EVE = { who = "EveWalking", land = LAND, at = { -0.6, 4 }, face = { 1, 5 } }
local TILLING = { { 12, 4.9 }, { 20, 4.9 } }

return {
	s1_family = {
		place = "homewatch",
		hold = true,
		land = LAND,
		dark = true,
		around = "work",
		cast = { ADAM, EVE },
		when = {
			-- GEN 4:1 tells of Cain only; Abel comes with GEN 4:2.
			["GEN 4:1"] = {
				{ cue = "walk", dark = true, who = "BoyCain", id = "boy", land = LAND, at = { -2.6, 0.6 }, path = { { -0.6, 2.4 }, { 3.6, 2.4 }, { 4.4, 5.4 }, { 1.2, 7.2 }, { -1.8, 5.2 } }, loop = true, pace = 1.7 },
			},
			["GEN 4:2"] = {
				{
					cue = "people",
					dark = true,
					cast = {
						ADAM,
						EVE,
						{ who = "BoyCain", id = "boy", land = LAND, at = { 3, 2.6 }, path = { { 3.6, 2.4 }, { 4.4, 5.4 }, { 1.2, 7.2 }, { -1.8, 5.2 }, { -0.6, 2.4 } }, loop = true, pace = 1.8 },
						{ who = "BoyAbel", id = "little", land = LAND, at = { 1.4, 2 }, path = { { 2.2, 2.2 }, { 3.9, 4 }, { 2.4, 7 }, { -0.8, 6.4 }, { -1.6, 3 } }, loop = true, pace = 1.5 },
					},
				},
				{
					cue = "people",
					wait = 5.5,
					dark = true,
					cast = with(flock(5, false, { 8, -5 }), ADAM, EVE, { who = "YouthCain", id = "cain", land = LAND, at = TILLING[1], path = { TILLING[2], TILLING[1] }, loop = true, pace = 0.6 }, { who = "YouthAbel", id = "abel", land = LAND, at = { 4, -3 }, path = { { 10, -3.4 }, { 4, -3 } }, loop = true, pace = 0.7 }),
				},
				{ cue = "look", wait = 7, at = { 10, 1 }, high = 1, land = LAND, seconds = 2.5 },
			},
		},
		beats = {
			[1] = {
				{ kind = "cue", cue = "look", at = { 0, 4 }, high = 1, land = LAND, seconds = 0.5 },
				{ kind = "cue", cue = "wake", seconds = 3 },
				{ kind = "pause", seconds = 3 },
			},
		},
	},

	s2_abel = {
		place = "homestead",
		as = "Abel",
		wear = "coat",
		tool = "staff",
		land = LAND,
		dark = true,
		around = "flock",
		done = {},
		cast = with(flock(8, true, { 2, -3 }), lamb("stray", { Home.ROCKS[1] - 1, Home.ROCKS[2] + 1 }), { who = "Cain", id = "cain", land = LAND, at = TILLING[1], path = { TILLING[2], TILLING[1] }, loop = true, pace = 0.6 }),
		beats = {
			[1] = {
				{ kind = "cue", cue = "wake", seconds = 3 },
				{ kind = "message", title = "You are Abel", text = "The flock goes where you go. Walk gently and they will keep together.", label = ADDED },
			},
			[2] = {
				{
					kind = "goal",
					title = "Keep the sheep",
					label = ADDED,
					parts = {
						{ text = "Lead the flock to the green grass, north-east", label = ADDED, events = { "near:pasture" }, near = near(Home.PASTURE, 8) },
						{ text = "Bring them to the spring to drink", label = ADDED, events = { "near:spring" }, near = near(Home.SPRING, 6.5) },
					},
				},
				{ kind = "message", title = "One is missing", text = "You count the flock, and one lamb is not there. A thin bleat comes from the rocks, east of the grass.", label = ADDED },
				{ kind = "cue", cue = "hear", sound = "bleat", seconds = 0.5 },
				{
					kind = "goal",
					title = "The stray lamb",
					label = ADDED,
					work = { "lamb" },
					parts = {
						{ text = "Find the lamb among the rocks", label = ADDED, events = { "do:lamb" } },
					},
				},
				{ kind = "cue", cue = "light", light = "evening", seconds = 0.5 },
				{
					kind = "goal",
					title = "Evening",
					label = ADDED,
					parts = {
						{ text = "Lead them all home to the fold, south of the shelter", label = ADDED, events = { "near:fold" }, near = near(Home.FOLD, 5) },
					},
				},
				{ kind = "cue", cue = "settle", at = Home.FOLD, room = 4.4, seconds = 1 },
				{ kind = "message", title = "The fold", text = "You count them in, one by one: eight, and the lamb that strayed. All are here.", label = ADDED },
				{ kind = "pause", seconds = 5 },
				{ -- "in process of time" (GEN 4:3)
					kind = "cue",
					cue = "people",
					dark = true,
					seconds = 1.5,
					cast = with(flock(6, false, { -12, 21 }), lamb("first1", { -15.5, 16.5 }), lamb("first2", { -13, 15.6 }), lamb("first3", { -10.5, 16.4 }), { who = "CainWithFruit", id = "cain", land = LAND, at = { 14, 14 }, path = { { 38.4, 14 } }, pace = 1.3 }),
				},
				{ kind = "cue", cue = "light", seconds = 0.5 },
			},
			[4] = {
				{
					kind = "goal",
					title = "The firstlings",
					label = ADDED,
					work = { "firstling" },
					parts = {
						{ text = "Choose one of the first-born lambs at the fold", label = ADDED, events = { "do:firstling1", "do:firstling2", "do:firstling3" }, need = 1 },
					},
				},
				{ kind = "cue", cue = "show", set = "homestead_produce", seconds = 0 },
				{
					kind = "goal",
					title = "An offering",
					label = ADDED,
					parts = {
						{ text = "Walk with it to the open place in the east, across from Cain", label = ADDED, events = { "near:abels" }, near = near(Home.ABELS, 3) },
					},
				},
				{ kind = "cue", cue = "look", at = Home.CAINS, high = 1, land = LAND, seconds = 2.5 },
			},
		},
	},

	s3_cain = {
		place = "cainsfield",
		as = "Cain",
		wear = "coat",
		tool = "stick",
		land = LAND,
		dark = true,
		light = "dim",
		close = true,
		around = "hush",
		done = {},
		show = { "homestead_lurk" },
		lurk = { set = "homestead_lurk", land = LAND, door = Home.DOOR, flock = Home.PASTURE },
		cast = with(flock(7, false, Home.PASTURE), { who = "Abel", id = "abel", land = LAND, at = { 33, -20 }, face = { 30, -28 } }),
		when = {
			["GEN 4:7"] = { { cue = "look", at = { Home.DOOR[1], Home.DOOR[2] - 4 }, -- past the door, or Cain would stand before it
				 high = 0.7, land = LAND, seconds = 2.5 } },
		},
		beats = {
			[2] = {
				{ kind = "cue", cue = "wake", seconds = 3 },
				{ kind = "message", title = "You are Cain", text = "The field is the same field, but the colour has gone out of it.", label = ADDED },
				{ kind = "pause", seconds = 4 },
			},
			[6] = {
				{
					kind = "goal",
					title = "Your field",
					label = ADDED,
					work = { "rows" },
					parts = {
						{ text = "Break the hard ground", label = ADDED, need = 5, events = { "do:row1", "do:row2", "do:row3", "do:row4", "do:row5", "do:row6" } },
					},
				},
			},
		},
	},

	s4_field = {
		place = "farview",
		as = "Cain",
		hold = true,
		land = LAND,
		dark = true,
		light = "dim",
		around = "hush",
		see = { 26, 12 },
		cast = {
			{ who = "Cain", id = "pair1", land = LAND, at = { 24, 11 }, face = { 24, 13 } } :: any,
			{ who = "Abel", id = "pair2", land = LAND, at = { 24, 13 }, face = { 24, 11 } },
		},
		when = { -- they go out into the field, far away
			["GEN 4:8"] = { { cue = "go", wait = 0.2, dark = true, id = "pair", group = true, apart = 0.2, path = { { 60, 14 } }, pace = 1.1 } },
		},
		beats = {
			[2] = { -- it is dark before anything happens, and silent
				{ kind = "cue", cue = "around", around = "none", seconds = 0 },
				{ kind = "cue", cue = "sleep", seconds = 3 },
				{ kind = "cue", cue = "people", cast = {}, seconds = 0 },
				{ kind = "pause", seconds = 5 },
			},
		},
	},

	s5_question = {
		place = "cainsfield",
		as = "Cain",
		wear = "coat",
		land = LAND,
		dark = true,
		light = "dim",
		close = true,
		around = "hush",
		done = { "rows" },
		cast = flock(7, false, Home.PASTURE), -- nobody is with them
		replies = { ["GEN 4:9"] = 15 },
		beats = {
			[1] = {
				{ kind = "cue", cue = "look", at = Home.PASTURE, high = 1, land = LAND, seconds = 0.2 },
				{ kind = "cue", cue = "wake", seconds = 4 },
				{ kind = "message", title = "The flock", text = "Abel's sheep stand and look about them. There is no one with them.", label = ADDED },
				{ kind = "pause", seconds = 5 },
			},
			[7] = {
				{ kind = "cue", cue = "show", set = "homestead_withered", fade = 4, seconds = 3 },
				{
					kind = "goal",
					title = "The ground",
					label = ADDED,
					work = { "wither" },
					parts = {
						{ text = "Touch the barley at the edge of the field", label = ADDED, need = 3, events = { "do:wither1", "do:wither2", "do:wither3", "do:wither4" } },
					},
				},
			},
		},
	},

	s6_mark = {
		place = "cainsfield",
		stay = true,
		as = "Cain",
		wear = "coat",
		land = LAND,
		light = "dim",
		close = true,
		around = "hush",
		done = { "rows", "wither" },
		show = { "homestead_withered" },
		cast = flock(7, false, Home.PASTURE),
		replies = { ["GEN 4:13"] = 7 },
		beats = {
			[6] = {
				{ kind = "cue", cue = "alone", seconds = 0 },
				{ kind = "travel", place = "nodway" },
				{ kind = "cue", cue = "light", light = "evening", seconds = 1 },
				{
					kind = "goal",
					title = "Away",
					label = ADDED,
					parts = {
						{ text = "Walk east, away from home", label = ADDED, events = { "near:halfway" }, near = near({ 0, 0 }, 18, "nod") },
						{ text = "Come to the edge of the land ahead", label = ADDED, events = { "near:nod" }, near = near(Nod.EDGE, 7, "nod") },
					},
				},
				{ kind = "cue", cue = "light", light = "sunset", fade = 4, seconds = 4 },
				{ kind = "cue", cue = "sleep", seconds = 4 },
			},
		},
	},
} :: { [string]: any }

-- Plain Luau tests for the lands, people and hand work of Genesis 4 onward (no
-- Roblox needed). Run from the repo root: luau roblox/tests/lands.test.luau
local Lands = require("../src/shared/Lands")
local Rules = require("../src/shared/StoryRules")
local Stage = require("../src/shared/StoryStage")
local Work = require("../src/shared/WorkRules")
local Burdens = require("../src/shared/Burdens")
local Folk = require("../src/shared/Folk")
local Babel = require("../src/shared/Babel")
local Animals = require("../src/shared/Animals")
local Bounds = require("../src/shared/Bounds")
local Pillar = require("../src/shared/Pillar")
local Content = require("../src/shared/ContentRules")
local Palette = require("../src/shared/Palette")
local Shapes = require("../src/shared/Shapes")
local Sounds = require("../src/shared/Sounds")
local Costume = require("../src/shared/Costume")
local Verses = require("../src/shared/Verses")
local KJV = require("../src/shared/Scripture/KJV")
local Naming = require("../src/shared/Naming")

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

-- Every set of a land, by the name a scene uses.
local SETS = {}
for _, it in Lands.built() do
	for name, set in it.land.SETS do
		SETS[it.name .. "_" .. name] = set
	end
end
-- Every step and cue of every staged scene.
local function each(fn: (any, string, any) -> ())
	for id, scenes in Stage.SCENES do
		for name, scene in scenes do
			for _, steps in scene.beats do
				for _, step in steps do
					fn(step, id .. " " .. name, scene)
				end
			end
			for _, steps in scene.before or {} do
				for _, step in steps do
					fn(step, id .. " " .. name, scene)
				end
			end
			for _, after in scene.when or {} do
				for _, cue in after[1] and after or {} do
					fn(cue, id .. " " .. name, scene)
				end
			end
		end
	end
end

test("no two lands lie on each other", function()
	local list = {}
	for name, land in Lands.ALL do
		table.insert(list, { name = name, at = land.ORIGIN, size = land.GROUND or 0 })
	end
	for i, a in list do
		for k = i + 1, #list do
			local b = list[k]
			local apart = math.max(math.abs(a.at[1] - b.at[1]), math.abs(a.at[2] - b.at[2]))
			assert(apart > a.size + b.size + 200, a.name .. " and " .. b.name)
		end
	end
	local x, y, z = Lands.point("nod", { 1, 2, 7 })
	assert(x == Lands.ALL.nod.ORIGIN[1] + 1 and y == 7 and z == Lands.ALL.nod.ORIGIN[2] + 2)
end)

test("each land can be drawn, is not too heavy, and its ground fits", function()
	for _, it in Lands.built() do
		local land = it.land
		local specs = land.build()
		assert(#specs < 4200, it.name .. " has " .. #specs .. " shapes")
		local light = { Before = {}, After = {} }
		for _, s in specs do
			Palette.rgb(s.color)
			for axis = 1, 3 do
				assert(s.size[axis] > 0 and s.size[axis] == s.size[axis] and s.position[axis] == s.position[axis], it.name .. " " .. s.name)
			end
			local kind, id = string.match(s.name, "^(%a+)_(%w+)$")
			if kind == "Before" or kind == "After" then
				light[kind][id] = true
			end
		end
		for kind, ids in light do
			for id in ids do
				local found = false
				for _, spot in land.SPOTS do
					found = found or spot.id == id
				end
				assert(found, it.name .. ": " .. kind .. "_" .. id .. " belongs to no work")
			end
		end
		if land.GROUND then
			for x = -land.GROUND, land.GROUND, 6 do
				for z = -land.GROUND, land.GROUND, 6 do
					local h = land.height(x, z)
					assert(h > -4 and h < (land.BLOCKS or 12) * 4 * 0.28, it.name .. " is " .. h .. " high at " .. x .. "," .. z)
					assert(type(land.kind(x, z, h)) == "string")
				end
			end
			for name, place in land.PLACES do
				local h = land.height(place.at[1], place.at[2])
				assert(place.at[3] or not land.WATER or h > 0.2, name .. " is under water")
			end
		end
	end
end)

test("everything that comes and goes can be drawn", function()
	for name, set in SETS do
		local kit = Shapes()
		kit.start(name, 0, 0)
		set.draw(kit)
		assert(#kit.specs > 0 and #kit.specs < 1500, name .. " has " .. #kit.specs)
		for _, s in kit.specs do
			Palette.rgb(s.color)
			assert(s.size[1] > 0 and s.size[2] > 0 and s.size[3] > 0, name)
		end
	end
end)

test("people are drawn whole, dressed, and can walk", function()
	for who in Folk.WHO do
		local kit = Shapes()
		kit.start(who, 0, 0)
		Folk.draw(kit, who)
		local moves, low, high = {}, 9, 0
		for _, s in kit.specs do
			Palette.rgb(s.color)
			assert(s.move and s.pivot, who)
			moves[s.move] = true
			low = math.min(low, s.position[2] - s.size[2] / 2)
			high = math.max(high, s.position[2] + s.size[2] / 2)
		end
		assert(moves.legA and moves.legB and moves.head and moves.body, who)
		assert(low > -0.05 and low < 0.06 and high > 0.8 and high < (if Folk.WHO[who].giant then 3.8 elseif Folk.WHO[who].arms then 2.6 else 2), who .. " " .. low .. " to " .. high)
		assert(#kit.specs < 130, who .. " has " .. #kit.specs)
	end
end)

test("hand work: carrying, strokes, order and finishing", function()
	for _, it in Lands.built() do
		local problems = Work.validate(it.land.SPOTS)
		assert(#problems == 0, it.name .. ": " .. table.concat(problems, "; "))
		for _, spot in it.land.SPOTS do
			assert(not spot.sound or Sounds.ONCE[spot.sound], spot.id)
			for _, line in { spot.says, { text = spot.object, label = "Gameplay addition" }, { text = spot.action, label = "Gameplay addition" } } do
				local problem = Content.line(line)
				assert(not problem, spot.id .. ": " .. tostring(problem))
			end
		end
	end
	for item in Work.BURDENS do
		local kit = Shapes()
		kit.start(item, 0, 0)
		Burdens.draw[item](kit)
		assert(#kit.specs > 0 and #kit.specs < 12, item)
		for _, s in kit.specs do
			Palette.rgb(s.color)
		end
	end
	local whose = {}
	for _, it in Lands.built() do
		for _, spot in it.land.SPOTS do
			assert(not whose[spot.id], spot.id .. " is in " .. it.name .. " and " .. tostring(whose[spot.id]))
			whose[spot.id] = it.name
		end
	end
	local pile = { id = "pile", group = "g", at = { 0, 0 }, object = "", action = "", gives = "beam" }
	local rib = { id = "rib", group = "g", at = { 0, 0 }, object = "", action = "", takes = "beam", strokes = 2 }
	local last = { id = "last", group = "g", at = { 0, 0 }, object = "", action = "", after = "rib" }
	local state = Work.new({ "g" })
	assert(Work.use(state, rib) == "empty" and Work.use(state, last) == "closed")
	assert(Work.use(state, pile) == "took" and Work.use(state, pile) == "full")
	assert(Work.use(state, rib) == "stroke" and state.carry == "beam")
	assert(Work.use(state, rib) == "done" and state.carry == nil and Work.use(state, rib) == "closed")
	assert(Work.use(state, pile) == "took", "a pile never runs out")
	assert(Work.use(state, last) == "done")
	assert(Work.use(Work.new({ "other" }), pile) == "closed")
	assert(#Work.validate({ rib }) == 1, "nothing gives a beam")
end)

test("every goal's work is there, and nothing else is asked for", function()
	local groups = {}
	for _, it in Lands.built() do
		for _, spot in it.land.SPOTS do
			groups["do:" .. spot.id] = spot.group
		end
	end
	local opened = {}
	each(function(step, where)
		for _, group in step.work or {} do
			opened[group] = true
		end
		for _, part in step.parts or {} do
			local near = part.near
			assert(not near or (near.x and near.z and near.r), where .. " asks for nowhere: " .. tostring(part.text))
			for _, event in part.events or {} do
				if groups[event] then
					assert(step.work and table.find(step.work, groups[event]), where .. " never opens " .. event)
				end
			end
		end
	end)
	for event, group in groups do
		assert(opened[group], event .. " is never asked for")
	end
end)

test("every scene asks only for things that exist", function()
	local function crowd(view: any, where: string)
		assert(type(view.id) == "string", where)
		assert(not view.count or (Lands.ALL[view.land] and (view.at or view.path)), where)
		assert(not view.path or #view.path >= 2, where)
		assert(not view.act or table.find({ "bow", "shout", "sing", "dance", "fight", "halt", "stand", "gone" }, view.act), where)
	end
	local function pillar(view: any, where: string)
		assert(not view.by or Pillar.KINDS[view.by], where)
		assert(not view.land or Lands.ALL[view.land], where)
		assert(not view.path or #view.path >= 2, where)
	end
	for id, scenes in Stage.SCENES do
		for name, scene in scenes do
			local where = id .. " " .. name
			for _, set in scene.show or {} do
				assert(SETS[set], where .. ": " .. set)
			end
			assert(not scene.around or Sounds.AROUND[scene.around], where)
			assert(not scene.lurk or (SETS[scene.lurk.set] and table.find(scene.show, scene.lurk.set)), where)
			assert(not scene.land or Lands.ALL[scene.land], where)
			assert(not scene.wear or Costume.OUTFITS[scene.wear], where)
			for _, company in scene.crowds or {} do
				assert(company.count, where)
				crowd(company, where)
			end
			if scene.pillar then
				pillar(scene.pillar, where)
			end
			if scene.bound then
				assert(not Bounds.validate(scene.bound) and Lands.ALL[scene.bound.land], where)
			end
		end
	end
	local function someone(one: any, where: string)
		assert(Folk.WHO[one.who] or Animals.KINDS[one.who], where .. ": " .. tostring(one.who))
		if not Folk.WHO[one.who] then
			local made = one.who == "flying" or table.find(Animals.STORY, one.who) ~= nil
			for _, creature in Naming.CREATURES do
				made = made or creature.kind == one.who
			end
			assert(made, where .. ": nobody makes a " .. one.who .. " (Animals.STORY)")
		end
		assert(one.at and Lands.ALL[one.land], where)
		for _, line in one.says or {} do
			local problem = Content.line(line)
			assert(not problem, where .. ": " .. tostring(problem))
		end
	end
	each(function(step, where)
		if step.cue then
			assert(Stage.CUES[step.cue], where .. ": " .. step.cue)
			if step.cue == "crowd" then
				crowd(step, where)
			elseif step.cue == "pillar" then
				pillar(step, where)
			end
		end
		for _, key in { "set", "from" } do
			assert(not step[key] or step.cue == "thirst" or SETS[step[key]], where .. ": " .. tostring(step[key]))
		end
		assert(not step.sound or Sounds.ONCE[step.sound], where .. ": " .. tostring(step.sound))
		assert(not step.around or Sounds.AROUND[step.around], where)
		if step.cue == "walk" then
			someone(step, where)
		elseif step.cue == "people" then
			for _, one in step.cast do
				someone(one, where)
			end
		end
	end)
end)

test("what changes looks, waits a turn or fills the map makes sense", function()
	local function says(text: string, label: string, where: string)
		local problem = Content.line({ text = text, label = label })
		assert(not problem, where .. ": " .. tostring(problem))
	end
	local named = {}
	for _, text in KJV do
		for word in string.gmatch(text, "%u[%w%-]+") do
			named[word] = true
		end
	end
	local maps, turns = 0, 0
	local function cue(step: any, where: string)
		if step.cue == "change" then
			assert(Folk.WHO[step.who] or Animals.KINDS[step.who], where)
		elseif step.cue == "map" then
			maps += 1
			for _, mark in step.marks do
				assert(named[mark[1]], where .. ": no verse names " .. mark[1])
				assert(mark[2] >= 0 and mark[2] <= 1 and mark[3] >= 0 and mark[3] <= 0.88, mark[1])
			end
		end
	end
	each(function(step, where)
		cue(step, where)
		if step.kind == "goal" and step.turn and step.turn.spoil then
			turns += 1
			says(step.turn.title, step.turn.label, where)
			says(step.turn.text, step.turn.label, where)
			local opened = false
			for _, it in Lands.built() do
				for _, spot in it.land.SPOTS do
					opened = opened or ("do:" .. spot.id == step.turn.spoil and table.find(step.work, spot.group) ~= nil)
				end
			end
			assert(opened, where .. ": nothing can spoil the turn")
		end
	end)
	for _, it in Lands.built() do
		for _, spot in it.land.SPOTS do
			if spot.sends then
				cue(spot.sends, spot.id)
				assert(Stage.CUES[spot.sends.cue], spot.id)
				for _, key in { "set", "from" } do
					assert(not spot.sends[key] or SETS[spot.sends[key]], spot.id .. ": " .. tostring(spot.sends[key]))
				end
			end
		end
	end
	assert(maps >= 4 and turns >= 1)
end)

test("no scene stays in the dark", function()
	for id, scenes in Stage.SCENES do
		for name, scene in scenes do
			local lifts = not scene.dark or scene.rise or scene.hold
			for _, list in { scene.beats, scene.before or {} } :: { any } do
				for _, steps in list do
					for _, step in steps do
						lifts = lifts or step.cue == "wake"
					end
				end
			end
			assert(lifts, id .. " " .. name .. " never grows light")
		end
	end
end)

test("the player's own words are cut from the verse in the right place", function()
	local count = 0
	for id, scenes in Stage.SCENES do
		for name, scene in scenes do
			for ref, from in scene.replies or {} do
				count += 1
				local words = string.split(Verses.find(ref), " ")
				assert(from >= 1 and from <= #words, ref)
				assert(from == 1 or string.find(words[from - 1], "[,:;]$") and string.find(words[from], "^%u"), id .. " " .. name .. " " .. ref .. " begins with " .. words[from])
			end
		end
	end
	assert(count >= 2)
end)

test("Cain's killing of Abel is neither played nor shown", function()
	local scene = Stage.SCENES.ep04_two_brothers.s4_field
	assert(scene.hold and not scene.wear, "the player can only watch, from far off")
	local dark = false
	for _, step in scene.beats[2] do
		assert(step.kind == "cue" or step.kind == "pause")
		dark = dark or step.cue == "sleep"
		if step.cue == "people" then
			assert(dark and #step.cast == 0)
		end
	end
	assert(dark)
	for _, one in Stage.SCENES.ep04_two_brothers.s5_question.cast do
		assert(one.who == "sheep")
	end
end)

test("confused speech is made of shapes, not letters, and families differ", function()
	local said = Babel.say("Hand me the next brick, quickly", 3)
	assert(not string.find(said, "%w") and said == Babel.say("Hand me the next brick, quickly", 3))
	assert(said ~= Babel.say("Hand me the next brick, quickly", 4))
	assert(Rules.episode("ep06_the_tower") ~= nil)
end)

test("what is never shown from Balaam to Jericho is not there", function()
	local function everyone(id: string): { [string]: { [string]: boolean } }
		local seen: { [string]: { [string]: boolean } } = {}
		for name, scene in Stage.SCENES[id] do
			seen[name] = {}
			local function add(cast: { any }?)
				for _, one in cast or {} do
					seen[name][one.who] = true
				end
			end
			add(scene.cast)
			for _, group in { scene.beats or {}, scene.before or {}, scene.when or {} } do
				for _, steps in group :: any do
					for _, step in steps do
						add(step.cast)
						if step.who then
							seen[name][step.who] = true
						end
						assert(step.kind ~= "raid" and step.act ~= "fight" and step.cue ~= "pillar" or id == "ep24_the_donkey_that_spoke", id .. " " .. name)
					end
				end
			end
		end
		return seen
	end
	for _, seen in everyone("ep24_the_donkey_that_spoke") do
		assert(not seen.angel, "NUM 22:23: the ass saw him")
	end
	local deu = everyone("ep25_choose_life")
	for name, seen in deu do -- he goes up, and after that he is only read of
		assert(name ~= "s5_nebo" or #Stage.SCENES.ep25_choose_life.s5_nebo.before["DEU 34:1"] > 0)
	end
	for ref, steps in Stage.SCENES.ep25_choose_life.s5_nebo.before do
		for _, step in steps do
			for _, one in step.cast or {} do
				assert(not string.find(one.who, "^Moses"), ref)
			end
		end
	end
	local jos = everyone("ep26_the_scarlet_line")
	assert(Folk.WHO.HostCaptain.dark and jos.s4_gilgal.HostCaptain and not jos.s5_jericho.HostCaptain)
	local after = Stage.SCENES.ep26_the_scarlet_line.s5_jericho.before["JOS 6:21"]
	assert(#after > 0)
end)

test("what is never shown in Numbers is not there, and only looking heals", function()
	local scenes = Stage.SCENES.ep23_spies_in_the_land
	local looked = false
	for name, scene in scenes do
		assert(not scene.pillar or scene.pillar.by == "cloud")
		local all = {}
		for _, steps in scene.beats do
			for _, step in steps do
				table.insert(all, step)
			end
		end
		for _, steps in scene.before or {} do
			for _, step in steps do
				table.insert(all, step)
			end
		end
		for _, step in all do
			assert(not (step.kind == "raid" and step.part and step.part ~= "creep"), "nobody fights in " .. name)
			assert(step.act ~= "fight", name)
			for _, part in step.parts or {} do
				if table.find(part.events, "look:brass") then
					looked = true
					for _, other in step.parts do
						assert(other == part or other.need == 0, "nothing else is asked for, or helps")
					end
				end
			end
		end
	end
	assert(looked and scenes.s2_search.as == "Caleb" and scenes.s3_report.as ~= "Caleb")
	local bitten = 0
	for _, step in scenes.s6_serpent.beats[2] do
		if step.cue == "people" then
			for _, one in step.cast do
				bitten += if one.lies then 1 else 0
			end
		end
	end
	local raised = 0
	for _, spot in Lands.ALL.edomway.SPOTS do
		raised += if spot.sends and spot.sends.cue == "fall" and spot.sends.way == 0 then 1 else 0
	end
	assert(bitten == 4 and raised == bitten, "everyone who lies down gets up again")
end)

test("gathering that gives something takes its strokes, and then counts as done", function()
	local spot = { id = "ears", group = "g", at = { 0, 0 }, object = "Barley", action = "Gather", gives = "sheaf", strokes = 3 } :: any
	local state = { groups = { g = true }, strokes = {}, done = {}, carry = nil } :: any
	assert(Work.use(state, spot) == "stroke" and Work.use(state, spot) == "stroke")
	assert(Work.use(state, spot) == "took" and state.carry == "sheaf")
	assert(Work.use(state, spot) == "full")
	local jar = { id = "jar", group = "g", at = { 0, 0 }, object = "Jar", action = "Take", gives = "water" } :: any
	assert(Work.use(state, jar) == "took" and state.carry == "water", "one stroke when none are given")
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

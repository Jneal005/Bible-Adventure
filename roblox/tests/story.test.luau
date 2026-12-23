-- Plain Luau tests for playing the story (no Roblox needed).
-- Run from the repo root: luau roblox/tests/story.test.luau
local Rules = require("../src/shared/StoryRules")
local Stage = require("../src/shared/StoryStage")
local Naming = require("../src/shared/Naming")
local Content = require("../src/shared/ContentRules")
local Interactions = require("../src/shared/Interactions")
local Scrolls = require("../src/shared/Scrolls")
local Verses = require("../src/shared/Verses")
local SaveRules = require("../src/shared/SaveRules")
local Goals = require("../src/shared/Goals")
local Animals = require("../src/shared/Animals")
local Eden = require("../src/shared/Eden")
local EdenPlants = require("../src/shared/EdenPlants")
local Field = require("../src/shared/Field")
local Folk = require("../src/shared/Folk")
local Lands = require("../src/shared/Lands")
local NewLand = require("../src/shared/NewLand")
local Sounds = require("../src/shared/Sounds")
local Effort = require("../src/shared/Effort")
local Costume = require("../src/shared/Costume")
local Serpent = require("../src/shared/Serpent")
local Woman = require("../src/shared/Woman")
local Shapes = require("../src/shared/Shapes")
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

local PLACES = { eden = true, lawn = true, tree = true, open = true, field = true, newland = true }
local EVENTS = { ["puzzle:water"] = true }
for _, it in Interactions do
	EVENTS["use:" .. it.id] = true
end
for i, plant in Eden.plants() do
	EVENTS["hide:" .. i] = true
	EVENTS["at:" .. EdenPlants.trunkName(plant.kind, i)] = true
end
for event in NewLand.EVENTS do
	EVENTS[event] = true
end
for i in Field.SPOTS do
	EVENTS["field:" .. i] = true
end
for n = 1, 10 do -- waiting a turn (a goal's "turn")
	EVENTS["turn:" .. n] = true
end
for name in Lands.places() do
	PLACES[name] = true
end
for _, it in Lands.built() do
	for _, spot in it.land.SPOTS do
		EVENTS["do:" .. spot.id] = true
	end
end

test("every beat of every staged episode is acted out, and every goal can be done", function()
	assert(#Rules.playable() >= 1)
	for _, episode in Rules.playable() do
		local problems = Rules.validate(episode, PLACES, EVENTS)
		assert(#problems == 0, table.concat(problems, "; "))
	end
end)

-- Where an episode's plan goes back on purpose: episode 43 shows the water works'
-- summary (2KI 20:20) with the tunnel, before the siege of 2KI 18.
local STEP_BACK = { ["2KI 18:13"] = true, ["JHN 3:16"] = true } -- JHN 3:16 closes episode 56 as words spoken earlier
test("each verse is shown once, in order, or read out in the world", function()
	for _, episode in Rules.playable() do
		local shown = {}
		for _, step in Rules.steps(episode) do
			if step.ref then
				table.insert(shown, step.ref)
			end
		end
		for i = 2, #shown do
			-- in order within each book; a parallel account (1CH 15 inside 2SA 6) may step aside
			local same = shown[i - 1]:match("^(%d? ?%a+)") == shown[i]:match("^(%d? ?%a+)")
			assert(not same or Verses.before(shown[i - 1], shown[i]) or STEP_BACK[shown[i]], shown[i])
		end
		for id, scene in Stage.SCENES[episode.id] do
			local goalReads = {}
			for _, steps in scene.beats do
				for _, step in steps do
					for _, part in step.parts or {} do
						assert(part.like or part.need == nil or part.need <= #part.events)
						for _, event in part.events or {} do
							for _, it in Interactions do
								if "use:" .. it.id == event and it.reads and (part.need or 1) == #part.events then
									for _, ref in Verses.passage(Scrolls[it.reads].from, Scrolls[it.reads].to) do
										goalReads[ref] = true
									end
								end
							end
						end
					end
				end
			end
			for _, ref in scene.found or {} do
				assert(goalReads[ref], id .. " never reads out " .. ref)
				assert(not table.find(shown, ref), ref .. " is shown twice")
				table.insert(shown, ref)
			end
		end
		local count = 0
		for _, scene in episode.scenes do
			for _, beat in scene.beats do
				if beat.type == "scripture" then
					for _, ref in Rules.verses(beat) do
						count += 1
						assert(table.find(shown, ref), ref .. " is missing")
					end
				end
			end
		end
		assert(count == #shown)
	end
end)

test("a passage is read one verse at a time, by the same speaker", function()
	local episode: any = { id = "test", scenes = { { id = "s", title = "T", beats = {
		{ type = "scripture", refs = "GEN 12:1-3", verses = { "GEN 12:1", "GEN 12:2", "GEN 12:3" }, speaker = "The LORD" },
		{ type = "action", label = "Gameplay addition", text = "Walk." },
		{ type = "scripture", ref = "GEN 12:4" },
	} } } }
	local staged: any = { beats = { [2] = { { kind = "pause", seconds = 1 } } }, when = { ["GEN 12:2"] = { kind = "cue", cue = "hear" } }, found = {} }
	Stage.SCENES.test = { s = staged }
	local said = {}
	for _, step in Rules.steps(episode) do
		table.insert(said, (step.ref or step.kind) .. (if step.speaker then "/" .. step.speaker else ""))
	end
	local problems = Rules.validate(episode, PLACES, EVENTS)
	staged.found = { "GEN 12:2" }
	local fewer = #Rules.steps(episode)
	staged.when = { ["GEN 12:9"] = {} }
	local wrong = Rules.validate(episode, PLACES, EVENTS)
	Stage.SCENES.test = nil
	assert(table.concat(said, " ") == "GEN 12:1/The LORD GEN 12:2/The LORD GEN 12:3/The LORD pause GEN 12:4 reflection", table.concat(said, " "))
	assert(#problems == 0 and #wrong == 1, table.concat(problems, "; "))
	assert(fewer == #said - 1, "one verse of a passage can be read out in the world")
end)

test("every word the staging adds has a label and quotes no verse", function()
	for id, scenes in Stage.SCENES do
		for name, scene in scenes do
			for _, steps in scene.beats do
				for _, step in steps do
					local lines = table.clone(step.parts or {})
					if step.title then
						table.insert(lines, { text = step.title, label = step.label })
						if step.text then
							table.insert(lines, step)
						end
					elseif step.text then
						table.insert(lines, step)
					end
					for _, line in step.says or {} do
						table.insert(lines, line)
					end
					for _, line in lines do
						local problem = Content.line({ text = line.text, label = line.label })
						assert(not problem, id .. " " .. name .. ": " .. tostring(problem))
					end
				end
			end
		end
	end
	assert(not Content.line({ text = Naming.ABOUT, label = Naming.LABEL }))
end)

test("a story goes step by step, and counts what was done early", function()
	local episode = Rules.episode("ep02_the_garden")
	local run = Rules.start(episode, "s3_trees")
	assert(Rules.current(run).ref == "GEN 2:8")
	run.at += 2
	local goal = Rules.current(run)
	assert(goal.kind == "goal" and not Rules.goalDone(run, goal))
	assert(Rules.saw(run, "use:edenFig") and not Rules.saw(run, "use:edenFig"), "the same tree twice counts once")
	Rules.saw(run, "use:edenPalm")
	assert(Rules.goalView(run, goal).steps[1].text:find("2 of 3"))
	Rules.saw(run, "use:edenVine")
	Rules.saw(run, "use:edenLife")
	Rules.saw(run, "use:edenParting") -- belongs to the next scene
	assert(not Rules.goalDone(run, goal))
	Rules.saw(run, "use:edenKnowledge")
	assert(Rules.goalDone(run, goal) and Rules.goalView(run, goal).allDone)
	run.at += 2
	assert(Rules.goalView(run, Rules.current(run)).steps[1].done, "already found")
	assert(Rules.steps(episode)[#Rules.steps(episode)].kind == "reflection")
	assert(Rules.start(episode, nil).at == 1 and Rules.start(episode, "nowhere").at == 1)
end)

test("the tree of knowledge does not tell the command before it is given", function()
	local run = Rules.start(Rules.episode("ep02_the_garden"), "s3_trees")
	assert(Rules.reads(run, "edenKnowledge", "command") == "life")
	assert(Rules.reads(run, "edenPison", "pison") == "pison")
	assert(Rules.reads(nil, "edenKnowledge", "command") == "command", "outside the story")
	while Rules.current(run).ref ~= "GEN 2:17" do
		run.at += 1
	end
	assert(Rules.reads(run, "edenKnowledge", "command") == "life")
	run.at += 1
	assert(Rules.reads(run, "edenKnowledge", "command") == "command")
end)

test("the story goes on where it was left, then to the next part", function()
	local ready = Rules.playable()
	assert(Rules.next(nil, {}).id == ready[1].id)
	local episode, scene = Rules.next({ episode = "ep02_the_garden", scene = "s5_keep" }, {})
	assert(episode.id == "ep02_the_garden" and scene == "s5_keep")
	local all = {}
	for _, one in ready do
		all[one.id] = true
	end
	assert(Rules.next(nil, all).id == ready[1].id, "play it again")
	local done = {} -- every part so far, one after another
	for i, one in ready do
		assert(Rules.next(nil, done).id == one.id)
		done[one.id] = true
		local words = Rules.farewell(done)
		assert(if ready[i + 1] then string.find(words, ready[i + 1].title, 1, true) ~= nil else string.find(words, "so far") ~= nil)
	end
	assert(#ready == 67) -- episodes 1-67
	assert(Rules.next({ episode = "ep02_the_garden", scene = "gone" }, {}).id == ready[1].id)
end)

test("a place in the story and the animals' names are saved and checked", function()
	local known = { goals = Goals, items = {}, used = {}, checkpoints = {}, scene = Rules.scene, episode = Rules.episode, animals = { sheep = true, ox = true } }
	local data = SaveRules.fresh()
	data.story = { episode = "ep02_the_garden", scene = "s6_naming" }
	data.names.sheep = "Woolly"
	data.finished.ep02_the_garden = true
	local back = SaveRules.decode(SaveRules.encode(data), known)
	assert(back.story.scene == "s6_naming" and back.names.sheep == "Woolly" and back.finished.ep02_the_garden)
	local bad = SaveRules.decode({ version = 1, story = { episode = 5, scene = {} }, names = { sheep = 7, ox = string.rep("a", 60), dragon = "Smoke" }, finished = { ep99 = true, [3] = true } }, known)
	assert(bad.story == nil and next(bad.names) == nil and next(bad.finished) == nil)
	local old = SaveRules.decode({ version = 1 }, known)
	assert(old and old.story == nil and next(old.names) == nil, "saves from before the story still load")
end)

test("names are tidy and short, and the suggestions are good names", function()
	assert(Naming.clean("  Curly \n") == "Curly" and not Naming.clean("   ") and not Naming.clean(5))
	assert(not Naming.clean(string.rep("a", Naming.MAX + 1)))
	for _, creature in Naming.CREATURES do
		assert(Animals.KINDS[creature.kind] and #creature.names == 3, creature.kind)
		for _, name in creature.names do
			assert(Naming.clean(name) == name and Naming.suggested(creature.kind, name))
		end
	end
	assert(not Naming.suggested("sheep", "Ox") and not Naming.suggested("dragon", "Ox"))
end)

test("there is room for every animal to come, and to wait with its mate", function()
	local function apart(a, b)
		return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
	end
	for i, creature in Naming.CREATURES do
		local long, home = Animals.KINDS[creature.kind].long, Naming.home(i)
		assert(home, creature.kind .. " has no place")
		assert(apart(home, Eden.LIFE) > 1.5 + long and apart(home, Eden.KNOWLEDGE) > 1.5 + long and Eden.shore(home[1], home[2]) > 1.5 + long / 2, creature.kind)
		assert(apart(home, Naming.STAND) > 4 and home[2] < Naming.STAND[2], creature.kind .. " is not in front")
		assert(apart(Naming.front(i), Naming.STAND) > 1 + long / 2, creature.kind .. " comes too close")
		for k = i + 1, #Naming.CREATURES do
			assert(apart(home, Naming.home(k)) > 0.5 + (long + Animals.KINDS[Naming.CREATURES[k].kind].long) / 2, creature.kind .. " and " .. Naming.CREATURES[k].kind)
		end
	end
	assert(Eden.shore(Naming.STAND[1], Naming.STAND[2]) > 4)
end)

test("the woman is framed: hair and leaves reach above the shoulders", function()
	local kit = Shapes()
	kit.start("Woman", 0, 0)
	Woman.draw(kit)
	local leavesTop = math.huge
	for _, s in kit.specs do
		Palette.rgb(s.color)
		if string.find(s.color, "^skin") then
			assert(s.position[2] - s.size[2] / 2 > 1.25, "only her face and neck are drawn")
		elseif s.color == "leaf" or s.color == "leafDark" then
			if s.size[2] > 1 then
				leavesTop = math.min(leavesTop, s.position[2] + s.size[2] / 2)
			end
		end
	end
	assert(leavesTop > 1.15 and leavesTop < 1.35, tostring(leavesTop))
end)

test("gathering leaves and hiding count different trees", function()
	local run = Rules.start(Rules.episode("ep03_the_fall"), "s3_aprons")
	while Rules.current(run).kind ~= "goal" do
		run.at += 1
	end
	local goal = Rules.current(run)
	assert(Rules.says(run, "edenFig").text and not Rules.says(run, "edenPalm") and not Rules.says(nil, "edenFig"))
	Rules.saw(run, "at:EdenFig1")
	Rules.saw(run, "at:EdenFig1")
	assert(not Rules.goalDone(run, goal))
	Rules.saw(run, "at:EdenFig9")
	assert(Rules.goalDone(run, goal))
	local tree = Eden.plants()[1]
	assert(Eden.cover(tree.at[1] + 1, tree.at[2]) == 1 and not Eden.cover(Stage.OPEN[1], Stage.OPEN[2]))
end)

test("the player never presses a button to eat of the tree of knowledge", function()
	for _, scene in { "s1_serpent", "s2_eat" } do
		for _, steps in Stage.SCENES.ep03_the_fall[scene].beats do
			for _, step in steps do
				assert(step.kind == "cue", scene)
			end
		end
	end
end)

test("everyone a scene names has been drawn, and every outfit exists", function()
	local drawn = { Woman = true, Eve = true, SerpentTree = true, SerpentBush = true }
	for _, scenes in Stage.SCENES do
		for name, scene in scenes do
			assert(not scene.wear or Costume.OUTFITS[scene.wear], name)
			for _, one in scene.cast or {} do
				assert(one == "pairs" or drawn[one.who] or Folk.WHO[one.who] or (one.land and Animals.KINDS[one.who]), name)
			end
		end
	end
	for _, draw in { Woman.draw, Woman.hand, Woman.clothed, Serpent.tree, Serpent.bush, Serpent.belly } do
		local kit = Shapes()
		kit.start("X", 0, 0)
		draw(kit)
		assert(#kit.specs > 0 and #kit.specs < 130, tostring(#kit.specs))
		for _, s in kit.specs do
			Palette.rgb(s.color)
		end
	end
end)

test("work tires you, and rest brings strength back", function()
	local e = Effort.new(0)
	local strokes = 0
	while Effort.spend(e, 0) do
		strokes += 1
	end
	assert(strokes == 4, tostring(strokes))
	assert(not Effort.spend(e, 1) and Effort.spend(e, 4))
	assert(Effort.left(e, 1000) == Effort.FULL)
end)

test("the field has level work, a way in, and what keeps the way out of reach", function()
	assert(Field.KEPT - Field.GATE[1] > 6 and Field.SPAWN[1] > Field.KEPT + 2)
	for i, spot in Field.SPOTS do
		assert(math.abs(Field.height(spot.at[1], spot.at[2]) - 1.2) < 0.1, tostring(i))
		for k = i + 1, #Field.SPOTS do
			local other = Field.SPOTS[k].at
			assert((spot.at[1] - other[1]) ^ 2 + (spot.at[2] - other[2]) ^ 2 > 2.2)
		end
	end
	assert(Field.height(Field.GATE[1], 0) < 2 and Field.height(-38, 12) > 5)
	local count = { Before = 0, After = 0, Sword = 0, Cherub = 0 }
	local specs = Field.build()
	for _, s in specs do
		Palette.rgb(s.color)
		local kind = string.match(s.name, "^%a+")
		if count[kind] then
			count[kind] += 1
		end
	end
	assert(#specs < 1600 and count.Before > 20 and count.After == 15 and count.Sword > 0 and count.Cherub > 0, tostring(#specs))
end)

test("in Genesis 1 nothing changes before the verse that tells it", function()
	local TOLD = { light = "GEN 1:3", firmament = "GEN 1:7", land = "GEN 1:9", green = "GEN 1:12", lights = "GEN 1:16", life = "GEN 1:21", beasts = "GEN 1:25" }
	local run = Rules.start(Rules.episode("ep01_let_there_be_light"), nil)
	local world, last, came = "deep", nil, 0
	local function to(state: string)
		assert(NewLand.order(state) == NewLand.order(world) + 1, state)
		assert(last == TOLD[state], state .. " after " .. tostring(last))
		world = state
		came += 1
	end
	for _, step in run.steps do
		assert(Rules.scene(run.episode.id, step.scene).witness, step.scene)
		if step.ref then
			last = step.ref
			local after = Rules.after(run)
			if after and after.state then
				to(after.state)
			elseif after and after[1] then -- a list (the picture book): any change of state in it
				for _, one in after do
					if one.state and one.state ~= world then
						to(one.state)
					end
				end
			end
		elseif step.cue == "world" then
			to(step.state)
		end
		run.at += 1
		local coming = Rules.current(run)
		if coming and coming.scene ~= step.scene then
			assert(Rules.scene(run.episode.id, coming.scene).world == world, coming.scene .. " begins as " .. world)
		end
	end
	assert(came == #NewLand.STATES - 1 and last == "GEN 2:3")
end)

test("the new land lies under the first sea, and stands above the second", function()
	for x = -80, 80, 8 do
		for z = -80, 80, 8 do
			local h = NewLand.height(x, z)
			assert(h >= NewLand.DEEP - 0.01 and h < NewLand.FIRST_SEA - 10, x .. "," .. z)
		end
	end
	for _, at in { NewLand.GRASS, NewLand.HERB, NewLand.TREE, NewLand.SEED, NewLand.CATTLE, NewLand.CREEPING, NewLand.BEASTS } do
		assert(NewLand.height(at[1], at[2]) > 0.4, at[1] .. "," .. at[2])
	end
	assert(NewLand.height(NewLand.LOOKOUT[1], NewLand.LOOKOUT[2]) > 6)
	for _, sight in NewLand.SIGHTS do
		assert(NewLand.order(sight.after) > 0 and math.sqrt(sight.at[1] ^ 2 + sight.at[2] ^ 2) < NewLand.REACH)
	end
	for t = 0, 120, 3 do
		for i = 1, 2 do
			local x, y, z = NewLand.whale(i, t)
			assert(y - 1 > NewLand.height(x, z) and y + 1.1 < 0, "whale " .. i .. " at " .. t)
		end
		for i = 0, 17 do
			local x, y, z = NewLand.fish(i, t)
			assert(y > NewLand.height(x, z) + 0.2, "fish " .. i .. " at " .. t)
		end
	end
end)

test("the creatures of the waters come up on the shore and go back; birds fly above the land", function()
	for _, wader in NewLand.WADERS do
		local wet, dry = false, false
		for t = 0, NewLand.WADE, 0.5 do
			local x, y, z = NewLand.wade(wader, t)
			local ground = NewLand.height(x, z)
			assert(y >= ground - 0.01 and y < 2, wader.kind .. " at " .. t)
			assert(math.sqrt(x * x + z * z) < NewLand.REACH)
			wet = wet or NewLand.shore(x, z) > 2
			dry = dry or NewLand.shore(x, z) < -1
			local x2, _, z2 = NewLand.wade(wader, t + 0.1)
			assert(math.sqrt((x2 - x) ^ 2 + (z2 - z) ^ 2) < 0.5, "no jumps: " .. wader.kind .. " at " .. t)
		end
		assert(wet and dry, wader.kind .. " goes into the water and out onto the land")
	end
	for i = 1, NewLand.BIRDS do
		for t = 0, 120, 4 do
			local x, y, z = NewLand.bird(i, t)
			assert(y > NewLand.height(x, z) + 2 and y < NewLand.CLOUDS, "bird " .. i)
		end
	end
end)

test("what grows is light enough, and each creature can be drawn", function()
	local total, kinds = 0, {}
	for _, plant in NewLand.growth() do
		local kit = Shapes()
		kit.start("X", 0, 0)
		plant.draw(kit)
		total += #kit.specs
		kinds[plant.kind] = (kinds[plant.kind] or 0) + 1
		for _, s in kit.specs do
			Palette.rgb(s.color)
		end
	end
	assert(total > 400 and total < 2600, tostring(total))
	assert(kinds.Grass > 10 and kinds.Herb > 8 and kinds.Tree > 8 and kinds.Seed == 1)
	assert(#NewLand.clouds() > 80)
	for _, draw in { NewLand.drawWhale, NewLand.drawFish, NewLand.drawLizard, NewLand.drawTurtle, NewLand.drawCrab } do
		local kit = Shapes()
		kit.start("X", 0, 0)
		draw(kit)
		for _, s in kit.specs do
			Palette.rgb(s.color)
			assert(s.move and s.pivot)
		end
	end
	for _, beast in NewLand.HERD do
		assert(Animals.KINDS[beast.kind] or beast.kind == "Lizard")
	end
end)

test("a verse cut into phrases is still the whole verse", function()
	local orders = 0
	for _, scenes in Stage.SCENES do
		for _, scene in scenes do
			for _, steps in scene.beats or {} do
				for _, step in steps do
					if step.kind == "order" then
						orders += 1
						local whole = {}
						for i, ref in step.refs do
							whole[i] = Verses.find(ref)
						end
						local parts = Verses.phrases(step.refs)
						assert(table.concat(parts, " ") == table.concat(whole, " "), "words were changed")
						assert(#parts >= 3 and #parts <= 8, #parts)
						for i, a in parts do
							for k, b in parts do
								assert(i == k or a ~= b, "two phrases are the same: " .. a)
							end
						end
					end
				end
			end
		end
	end
	assert(orders == 1)
	for count = 2, 8 do
		local mixed, seen = Verses.mixed(count), {}
		assert(#mixed == count and mixed[1] ~= 1)
		for _, k in mixed do
			assert(not seen[k] and k >= 1 and k <= count)
			seen[k] = true
		end
	end
end)

test("outside the story there is always something to do next", function()
	local finished = {}
	local ready = Rules.playable()
	local first = Rules.ahead(nil, finished)
	assert(first.offers[1].go == "story" and string.find(first.steps[1], ready[1].title, 1, true), "a newcomer is shown the first part")
	for i, episode in ready do
		local scene = episode.scenes[1].id
		local kept = Rules.ahead({ episode = episode.id, scene = scene }, finished)
		assert(string.find(kept.steps[1], episode.title, 1, true) and kept.offers[1].go == "story", "a kept place is offered: " .. episode.id)
		finished[episode.id] = true
		local ahead = Rules.ahead(nil, finished)
		assert(#ahead.steps > 0 and ahead.title ~= "" and ahead.text ~= "", "nothing to do after " .. episode.id)
		assert(#ahead.offers >= 2 and ahead.offers[#ahead.offers].go == nil, "it can be turned down")
		assert(ahead.offers[1].go ~= nil, "no way on after " .. episode.id)
		if ready[i + 1] then
			assert(string.find(ahead.offers[1].text, ready[i + 1].title, 1, true), "the next part is offered")
		end
		for _, offer in ahead.offers do
			assert(offer.go == nil or offer.go == "story" or offer.go == "eden", "unknown way")
		end
	end
end)

test("nothing living is heard in Genesis 1 before the fifth day", function()
	for _, state in NewLand.STATES do
		for _, high in { -6, 0, 10, 45 } do
			local any = false
			for name, volume in Sounds.mix({ world = state, high = high, mood = "evening", field = true }) do
				assert(Sounds.LOOPS[name], name)
				assert(volume >= 0 and volume <= 0.5, name)
				any = any or volume > 0
				if volume > 0 and Sounds.LOOPS[name].alive then
					assert(NewLand.order(state) >= NewLand.order("life"), name .. " in " .. state)
				end
			end
			assert(any, state)
		end
	end
	assert(Sounds.mix({}).birds and not Sounds.mix({}).waves)
	for _, at in { { mood = "cool" }, { mood = "evening" }, { mood = "sunset", field = true }, { field = true } } do
		for name in Sounds.mix(at) do
			assert(Sounds.LOOPS[name], name)
		end
	end
	for _, episode in Rules.playable() do
		for _, step in Rules.start(episode, nil).steps do
			assert(not step.sound or Sounds.ONCE[step.sound], tostring(step.sound))
		end
	end
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

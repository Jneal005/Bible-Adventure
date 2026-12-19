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

local PLACES = { eden = true, lawn = true }
local EVENTS = { ["puzzle:water"] = true }
for _, it in Interactions do
	EVENTS["use:" .. it.id] = true
end

test("every beat of every staged episode is acted out, and every goal can be done", function()
	assert(#Rules.playable() >= 1)
	for _, episode in Rules.playable() do
		local problems = Rules.validate(episode, PLACES, EVENTS)
		assert(#problems == 0, table.concat(problems, "; "))
	end
end)

test("each verse is shown once, in order, or read out in the world", function()
	for _, episode in Rules.playable() do
		local shown = {}
		for _, step in Rules.steps(episode) do
			if step.ref then
				table.insert(shown, step.ref)
			end
		end
		for i = 2, #shown do
			assert(Verses.before(shown[i - 1], shown[i]), shown[i])
		end
		for id, scene in Stage.SCENES[episode.id] do
			local goalReads = {}
			for _, steps in scene.beats do
				for _, step in steps do
					for _, part in step.parts or {} do
						assert(part.need == nil or part.need <= #part.events)
						for _, event in part.events do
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
					count += 1
					assert(table.find(shown, beat.ref), beat.ref .. " is missing")
				end
			end
		end
		assert(count == #shown)
	end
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

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end

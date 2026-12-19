--!strict
-- Keys, gamepad and touch: nothing used twice, nothing left unnamed.

local Dialogues = require("../src/shared/Dialogues")
local Keys = require("../src/shared/Keys")
local Sounds = require("../src/shared/Sounds")
local StoryStage = require("../src/shared/StoryStage")

local passed, failed = 0, 0
local function test(name: string, run: () -> ())
	local ok, problem = pcall(run)
	if ok then
		passed += 1
		print("PASS " .. name)
	else
		failed += 1
		print("FAIL " .. name .. ": " .. tostring(problem))
	end
end
local KINDS: { Keys.Kind } = { "keys", "pad", "touch" }

test("no key or gamepad button does two things", function()
	local raid = table.clone(Keys.ACTIONS) :: any
	for _, it in Keys.RAID do
		raid[it.act] = it
	end
	for _, actions in { Keys.ACTIONS, Keys.WITNESS, raid } :: { any } do
		local used = { One = true, Two = true, Three = true, Four = true, Return = true, W = true, A = true, S = true, D = true }
		used.ButtonR3 = true -- zoom
		used[Keys.BACK] = actions == Keys.ACTIONS -- in the raid it rolls, since no window is open; in GEN 1 it also takes you down
		for action, key in actions do
			for _, code in { key.pad, table.unpack(key.keys) } do
				assert(not used[code], action .. " uses " .. code .. " again")
				used[code] = true
			end
		end
	end
end)
test("help and labels have words for every device", function()
	for _, kind in KINDS do
		local rows = Keys.help(kind)
		assert(#rows == #Keys.HELP)
		for _, row in rows do
			assert(row[1] ~= "" and row[2] ~= "", kind)
		end
		for name, words in Keys.WORDS do
			assert(words[kind], name .. " " .. kind)
		end
	end
	assert(Keys.label("use", "Go on", "keys") == "E   Go on")
	assert(Keys.label("use", "Go on", "pad") == "X   Go on")
	assert(Keys.label("use", "Go on", "touch") == "Go on")
	assert(Keys.words("{Journal} now.", "touch") == "Tap Journal now.")
end)
test("a PlayStation names its buttons its own way", function()
	Keys.sony = true
	local go, run = Keys.label("use", "Go on", "pad"), Keys.help("pad")[2][2]
	local note, look = Keys.words("{Journal} now.", "pad"), Keys.label("look", "Look", "pad")
	Keys.sony = false
	assert(go == "Square   Go on", go)
	assert(run == "Hold L2", run)
	assert(note == "Press Triangle now.", note)
	assert(look == "D-pad left   Look", look)
end)
test("the last answer in every talk takes leave, so B can choose it", function()
	for name, talk in Dialogues :: any do
		for id, node in talk.nodes do
			local last = node.choices[#node.choices]
			assert(last.next == nil and last.gives == nil and last.takes == nil, name .. " " .. id)
		end
	end
end)
test("every {word} in the story and in talks is known", function()
	local function look(thing: any, where: string)
		if type(thing) == "string" then
			for _, kind in KINDS do
				local said = Keys.words(thing, kind)
				assert(not string.find(said, "[{}]"), where .. ": " .. thing)
			end
			assert(not string.find(thing, "[Pp]ress [EJRHC]%f[%A]"), where .. " names a key: " .. thing)
		elseif type(thing) == "table" then
			for key, inside in thing do
				look(inside, where .. "." .. tostring(key))
			end
		end
	end
	look(Dialogues, "Dialogues")
	look(StoryStage, "StoryStage")
end)
test("sounds are played within Roblox's limits, and about as loud as meant", function()
	for name, heard in Sounds.LOOPS do
		assert(heard.level > 0, name)
		local volume = Sounds.loopVolume(name, 0.5)
		assert(volume > 0 and volume <= 10, name)
	end
	for name, heard in Sounds.ONCE do
		assert(#heard.tops == #heard.ids, name)
		for n in heard.ids do
			assert(math.abs(Sounds.onceVolume(name, n) * heard.tops[n] / 150 - heard.volume) < 0.01, name .. " is too quiet a recording")
		end
	end
	for around, mix in Sounds.AROUND do
		for name, share in mix do
			assert(Sounds.loopVolume(name, share) < 10, around .. " " .. name)
		end
	end
end)

print(passed .. " passed, " .. failed .. " failed")
if failed > 0 then
	error("tests failed")
end

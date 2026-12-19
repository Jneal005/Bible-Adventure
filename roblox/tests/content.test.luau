-- Plain Luau test (no Roblox needed): luau roblox/tests/content.test.luau
-- Checks that the generated scripture and episode data load and fit together.
local KJV = require("../src/shared/Scripture/KJV")
local episodes = {
	require("../src/shared/Episodes/Ep01"),
	require("../src/shared/Episodes/Ep02"),
	require("../src/shared/Episodes/Ep03"),
	require("../src/shared/Episodes/Ep04"),
	require("../src/shared/Episodes/Ep05"),
	require("../src/shared/Episodes/Ep06"),
}

local count = 0
for _ in KJV do
	count += 1
end
assert(count == 186, "expected the 186 verses episodes 1-6 use, got " .. count)
assert(KJV["GEN 1:1"] == "In the beginning God created the heaven and the earth.", "GEN 1:1 text")
assert(KJV["GEN 11:3"] == "And they said one to another, Go to, let us make brick, and burn them throughly. And they had brick for stone, and slime had they for morter.", "GEN 11:3 keeps the KJV spelling throughly")
assert(KJV["GEN 3:9"] == "And the LORD God called unto Adam, and said unto him, Where art thou?", "GEN 3:9 text")

local used = {}
for _, ep in episodes do
	assert(ep.reflection and ep.reflection.text, ep.id .. " has no reflection")
	for _, scene in ep.scenes do
		for _, beat in scene.beats do
			if beat.type == "scripture" then
				assert(KJV[beat.ref], ep.id .. ": unknown ref " .. tostring(beat.ref))
				assert(beat.text == nil, ep.id .. ": scripture beat carries its own text")
				used[beat.ref] = true
			else
				assert(beat.label, ep.id .. "/" .. scene.id .. ": beat without a label")
			end
		end
	end
end
for ref in KJV do
	assert(used[ref], "verse not used by any episode: " .. ref)
end
print("content tests passed: " .. count .. " verses, " .. #episodes .. " episodes")

--!strict
-- The animals come to Adam to be named (GEN 2:19-20). The text does not list the
-- names he gave, so the player's names are a Gameplay addition and are never
-- shown as scripture. Pure: places are in metres from the garden's middle.

local NoteRules = require("./NoteRules")
local Eden = require("./Eden")
local Animals = require("./Animals")

local Naming = {}

Naming.LABEL = "Gameplay addition"
Naming.ABOUT = "The names you gave. The Bible does not list the names Adam chose."
Naming.MAX = 20 -- letters in a name
Naming.STAND = { 0, -1 } -- where the man stands, looking between the two trees
Naming.FACE = { 0, -9 }

export type Creature = { kind: string, names: { string } }
Naming.CREATURES = {
	{ kind = "sheep", names = { "Sheep", "Woolly", "Fleece" } },
	{ kind = "ox", names = { "Ox", "Strongback", "Broadhorn" } },
	{ kind = "dove", names = { "Dove", "Softwing", "Coo" } },
	{ kind = "goat", names = { "Goat", "Climber", "Beard" } },
	{ kind = "lion", names = { "Lion", "Mane", "Roarer" } },
	{ kind = "hare", names = { "Hare", "Longears", "Leaper" } },
	{ kind = "gazelle", names = { "Gazelle", "Swift", "Lightfoot" } },
	{ kind = "tortoise", names = { "Tortoise", "Slowstep", "Shellback" } },
	{ kind = "leopard", names = { "Leopard", "Spots", "Dapple" } },
	{ kind = "stork", names = { "Stork", "Longleg", "Whitewing" } },
	{ kind = "fox", names = { "Fox", "Redtail", "Brush" } },
	{ kind = "ibex", names = { "Ibex", "Curlhorn", "Cragfoot" } },
} :: { Creature }

-- A tidy name, or nil when it cannot be one.
function Naming.clean(raw: any): string?
	local text = NoteRules.clean(raw)
	if not text or text == "" or (utf8.len(text) :: number) > Naming.MAX then
		return nil
	end
	return text
end

function Naming.suggested(kind: string, name: string): boolean
	for _, creature in Naming.CREATURES do
		if creature.kind == kind then
			return table.find(creature.names, name) ~= nil
		end
	end
	return false
end

-- Where the next animal stands to be looked at: nearer for the small ones.
function Naming.front(i: number): { number }
	local long = Animals.KINDS[Naming.CREATURES[i].kind].long
	return { Naming.STAND[1], Naming.STAND[2] - (1.5 + long * 0.75) }
end

-- They come in from either side.
function Naming.from(i: number): { number }
	return { if i % 2 == 0 then 13 else -13, -4.5 }
end

-- Where each kind waits afterwards with its mate, in a half circle in front.
local function apart(a: { number }, b: { number }): number
	return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
end
local homes: { { number } } = {}
for i, creature in Naming.CREATURES do
	local long = Animals.KINDS[creature.kind].long
	for try = 0, 400 do
		local side = if (i + try) % 2 == 0 then 1 else -1
		local angle = side * (0.5 + (try * 0.37) % 0.95)
		local out = 5 + (try * 0.83) % 7
		local at = { Naming.STAND[1] + math.sin(angle) * out, Naming.STAND[2] - math.cos(angle) * out }
		local good = apart(at, Eden.LIFE) > 1.6 + long and apart(at, Eden.KNOWLEDGE) > 1.6 + long and Eden.shore(at[1], at[2]) > 2 + long
		for k, other in homes do
			good = good and apart(at, other) > 0.6 + long + Animals.KINDS[Naming.CREATURES[k].kind].long
		end
		if good then
			homes[i] = at
			break
		end
	end
end
function Naming.home(i: number): { number }
	return homes[i]
end

return Naming

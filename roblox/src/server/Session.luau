--!strict
-- Each player's progress while they play. Other server scripts read and change
-- it here, and the player's screen is told whenever it changes. Progress is
-- loaded when a player arrives, and saved now and then and when they leave.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Goals = require(Shared:WaitForChild("Goals"))
local GoalRules = require(Shared:WaitForChild("GoalRules"))
local Items = require(Shared:WaitForChild("Items"))
local ItemRules = require(Shared:WaitForChild("ItemRules"))
local Interactions = require(Shared:WaitForChild("Interactions"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Looks = require(Shared:WaitForChild("Looks"))
local SaveRules = require(Shared:WaitForChild("SaveRules"))
local Voice = require(Shared:WaitForChild("Voice"))
local Verses = require(Shared:WaitForChild("Verses"))
local Naming = require(Shared:WaitForChild("Naming"))
local StoryRules = require(Shared:WaitForChild("StoryRules"))
local SaveStore = require(script.Parent:WaitForChild("SaveStore"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))

local progressChanged = Remotes.event("Progress")
local AUTOSAVE_SECONDS = 60

export type Data = {
	goals: { [string]: boolean }, -- finished step ids
	used: { [string]: number }, -- times each thing was used
	items: { [string]: number }, -- how many of each item is carried
	equipped: { [string]: string }, -- item in use, by slot
	checkpoint: string?, -- id of the last one reached
	look: Looks.Look?, -- how they chose to look; nil until they choose
	verses: { [string]: boolean }, -- references they have met, kept in the journal
	notes: { [string]: string }, -- their own words about a verse
	names: { [string]: string }, -- what they called each kind of animal
	story: { episode: string, scene: string }?, -- the scene they have reached
	finished: { [string]: boolean }, -- episodes played to the end
	voice: any?, -- reading aloud: { on, id } (shared/Voice); nil until they choose
}

local Session = {}
local sessions: { [Player]: Data } = {}
local canSave: { [Player]: boolean } = {}
local loading: { [Player]: boolean } = {}
local saving = 0 -- saves on their way

local known: SaveRules.Known = { goals = Goals, items = Items, used = {}, checkpoints = Layout.CHECKPOINTS, look = Looks.clean, verse = Verses.find, animals = {}, scene = StoryRules.scene, episode = StoryRules.episode, voice = Voice.clean }
for _, creature in Naming.CREATURES do
	known.animals[creature.kind] = true
end
for _, interaction in Interactions do
	known.used[interaction.id] = true
end

local function key(player: Player): string
	return "player_" .. player.UserId
end

-- The player's progress. The first call loads it, and others wait for that.
function Session.get(player: Player): Data
	while loading[player] do
		task.wait()
	end
	local data = sessions[player]
	if not data then
		loading[player] = true
		local loaded, safe, problem = SaveRules.load(SaveStore, key(player), known)
		if problem then
			warn("Progress for " .. player.Name .. " will not be saved: " .. problem)
		end
		data = loaded
		if player.Parent then -- they may have left while it loaded
			sessions[player], canSave[player] = loaded, safe
		end
		loading[player] = nil
	end
	return data
end

function Session.save(player: Player)
	local data = sessions[player]
	if data and canSave[player] then
		saving += 1
		local _, problem = SaveRules.save(SaveStore, key(player), data)
		saving -= 1
		if problem then
			warn("Progress for " .. player.Name .. ": " .. problem)
		end
	end
end

-- Saves and lets go of a player who is leaving.
function Session.close(player: Player)
	Session.save(player)
	sessions[player], canSave[player] = nil, nil
end

-- A story shows its own goals in place of the usual ones; nil puts them back.
local storyGoals: { [Player]: any } = setmetatable({}, { __mode = "k" }) :: any
local listeners: { (Player, string) -> () } = {}

-- The first tasks, and after them the way on to the story.
local function usualGoals(data: Data): any
	local view = GoalRules.view(Goals, data.goals)
	if view.allDone then
		local ahead, steps = StoryRules.ahead(data.story, data.finished), {}
		for i, text in ahead.steps do
			steps[i] = { text = text, done = false }
		end
		view = { title = ahead.title, steps = steps, allDone = false }
	end
	view.stone = true -- a sign stands over the story stone
	return view
end
function Session.ready(player: Player): boolean -- the first tasks are over
	return GoalRules.view(Goals, Session.get(player).goals).allDone
end
local doneWith: { (Player) -> () } = {}
function Session.onReady(fn: (Player) -> ())
	table.insert(doneWith, fn)
end

-- Tell the player's screen what to show.
function Session.push(player: Player)
	local data = Session.get(player)
	progressChanged:FireClient(player, {
		goals = storyGoals[player] or usualGoals(data),
		items = if storyGoals[player] then {} else ItemRules.view(Items, data.items, data.equipped), -- not in the story
		verses = Verses.sorted(data.verses), -- references only; the words are on every computer
		notes = data.notes,
		names = data.names,
	})
end

function Session.showGoals(player: Player, view: any)
	storyGoals[player] = view
	Session.push(player)
end

-- Calls fn whenever a player does something, such as "use:well".
function Session.onEvent(fn: (Player, string) -> ())
	table.insert(listeners, fn)
end

-- Roblox gives a message sent early to the first script that listens, and to no
-- other, so each panel asks again once it is ready. Asks close together share
-- one answer.
local asked: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any
progressChanged.OnServerEvent:Connect(function(player)
	if not asked[player] then
		asked[player] = true
		task.wait(0.3)
		asked[player] = nil
		if player.Parent then
			Session.push(player)
		end
	end
end)

-- Something happened, such as "use:well". Ticks off any goal waiting for it.
function Session.record(player: Player, event: string)
	for _, fn in listeners do
		fn(player, event)
	end
	if GoalRules.record(Goals, Session.get(player).goals, event) then
		Session.push(player)
		if Session.ready(player) then
			for _, fn in doneWith do
				task.spawn(fn, player)
			end
		end
	end
end

-- The player has been shown these verses, so their journal keeps them.
function Session.met(player: Player, refs: { string })
	local verses, new = Session.get(player).verses, false
	for _, ref in refs do
		if Verses.find(ref) and not verses[ref] then
			verses[ref], new = true, true
		end
	end
	if new then
		Session.push(player)
	end
end

-- "text" has been tidied and filtered. Empty removes the note.
function Session.note(player: Player, ref: string, text: string)
	Session.get(player).notes[ref] = if text ~= "" then text else nil
	Session.push(player)
end

function Session.give(player: Player, item: string): boolean
	local given = ItemRules.add(Items, Session.get(player).items, item)
	if given then
		Session.push(player)
	end
	return given
end

function Session.take(player: Player, item: string): boolean
	local taken = ItemRules.remove(Session.get(player).items, item)
	if taken then
		Session.push(player)
	end
	return taken
end

-- A check the pure rules can call without knowing about players.
function Session.has(player: Player): (string) -> boolean
	return function(item: string)
		return (Session.get(player).items[item] or 0) > 0
	end
end

Players.PlayerAdded:Connect(Session.push)
for _, player in Players:GetPlayers() do
	Session.push(player)
end
Players.PlayerRemoving:Connect(Session.close)
game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		task.spawn(Session.save, player)
	end
	while saving > 0 do -- Roblox allows 30 seconds
		task.wait()
	end
end)
task.spawn(function()
	while true do
		task.wait(AUTOSAVE_SECONDS)
		for _, player in Players:GetPlayers() do
			Session.save(player)
		end
	end
end)

return Session

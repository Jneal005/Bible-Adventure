--!strict
-- Plays the story for each player. The server keeps their place and decides when
-- a step is done; their own screen shows the words, the light and the people
-- (Story.client). Verses are sent as references only.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Naming = require(Shared:WaitForChild("Naming"))
local Rules = require(Shared:WaitForChild("StoryRules"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))
local Signals = require(script.Parent:WaitForChild("Signals"))
local Travel = require(script.Parent:WaitForChild("Travel"))

local remote = Remotes.event("Story")
local showMessage = Remotes.event("ShowMessage")

type Live = { run: Rules.Run, ended: boolean, acked: number, place: string?, hold: boolean, animal: number, busy: boolean }
local lives: { [Player]: Live } = {}

local StoryRun = {}

local function going(player: Player, live: Live): boolean
	return not live.ended and player.Parent ~= nil
end

-- Waits, but gives up at once if the story stops. Returns whether it goes on.
local function wait(player: Player, live: Live, ready: () -> boolean): boolean
	while going(player, live) and not ready() do
		task.wait(0.1)
	end
	return going(player, live)
end
local function pause(player: Player, live: Live, seconds: number): boolean
	local began = os.clock()
	return wait(player, live, function()
		return os.clock() - began >= seconds
	end)
end

local function hold(player: Player, still: boolean)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		root.Anchored = still
	end
end

-- With no goal, the panel shows only which episode this is.
local function quiet(player: Player, live: Live)
	Session.showGoals(player, { title = live.run.episode.title, steps = {}, allDone = false })
end

local act: { [string]: (Player, Live, any) -> () } = {}

function act.verse(player, live, step)
	local n = live.run.at
	Session.met(player, { step.ref })
	remote:FireClient(player, { kind = "verse", n = n, ref = step.ref, speaker = step.speaker, title = step.title })
	wait(player, live, function()
		return live.acked == n
	end)
end

function act.goal(player, live, step)
	if step.fresh and not Rules.goalDone(live.run, step) then
		Signals.fire("fresh:" .. step.fresh)
	end
	local seen = -1
	local finished = wait(player, live, function()
		local count = 0
		for _ in live.run.seen do
			count += 1
		end
		if count ~= seen then
			seen = count
			Session.showGoals(player, Rules.goalView(live.run, step))
		end
		return Rules.goalDone(live.run, step)
	end)
	if finished and pause(player, live, 2.5) then -- time to see it ticked
		quiet(player, live)
	end
end

function act.cue(player, live, step)
	remote:FireClient(player, { kind = "cue", cue = step.cue, seconds = step.seconds })
	pause(player, live, step.seconds)
end

function act.message(player, _, step)
	showMessage:FireClient(player, step.title, step.text)
end

function act.pause(player, live, step)
	pause(player, live, step.seconds)
end

function act.naming(player, live, _)
	live.animal = 1
	remote:FireClient(player, { kind = "naming" })
	local shown = 0
	wait(player, live, function()
		if live.animal ~= shown then
			shown = live.animal
			Session.showGoals(player, {
				title = live.run.episode.title,
				steps = { { text = "Name each living creature (" .. shown - 1 .. " of " .. #Naming.CREATURES .. ")", done = shown > #Naming.CREATURES } },
				allDone = false,
			})
		end
		return live.animal > #Naming.CREATURES
	end)
	live.animal = 0
	if pause(player, live, 5) then -- the last one walks to its mate
		quiet(player, live)
	end
end

function act.reflection(player, live, _)
	local n = live.run.at
	remote:FireClient(player, { kind = "reflection", n = n, episode = live.run.episode.id })
	wait(player, live, function()
		return live.acked == n
	end)
end

local function enter(player: Player, live: Live, sceneId: string, first: boolean)
	local episode = live.run.episode
	local scene = Rules.scene(episode.id, sceneId)
	Session.get(player).story = { episode = episode.id, scene = sceneId }
	remote:FireClient(player, { kind = "scene", dark = scene.dark == true, cast = scene.cast or {} })
	if scene.place and (first or scene.place ~= live.place) then
		hold(player, false)
		pause(player, live, 0.6) -- let the screen go dark first
		if going(player, live) then
			Travel.go(player, scene.place)
		end
		live.place = scene.place
	end
	live.hold = scene.hold == true
	if going(player, live) then
		hold(player, live.hold)
	end
end

local function finish(player: Player, live: Live)
	lives[player] = nil
	live.ended = true
	hold(player, false)
	remote:FireClient(player, { kind = "over" })
	Session.showGoals(player, nil)
end

local function play(player: Player, live: Live)
	local sceneId: string? = nil
	quiet(player, live)
	while going(player, live) do
		local step = Rules.current(live.run)
		if not step then
			local data = Session.get(player)
			data.finished[live.run.episode.id] = true
			data.story = nil
			finish(player, live)
			Session.save(player)
			Travel.go(player, "home")
			showMessage:FireClient(player, live.run.episode.title, "You have come to the end of this part. Your verses are kept in your journal.")
			return
		end
		if step.scene ~= sceneId then
			enter(player, live, step.scene, sceneId == nil)
			sceneId = step.scene
		end
		if going(player, live) then
			act[step.kind](player, live, step)
			live.run.at += 1
		end
	end
end

-- Begins the story, or goes on from the scene they had reached.
function StoryRun.begin(player: Player)
	if lives[player] then
		return
	end
	local data = Session.get(player)
	local episode, scene = Rules.next(data.story, data.finished)
	local live: Live = { run = Rules.start(episode, scene), ended = false, acked = 0, place = nil, hold = false, animal = 0, busy = false }
	lives[player] = live
	task.spawn(play, player, live)
end

-- Leaves the story. Their place in it is kept.
function StoryRun.leave(player: Player)
	local live = lives[player]
	if live then
		finish(player, live)
		showMessage:FireClient(player, "The story", "Your place is kept. Press E at the story stone to go on.")
	end
end

-- Which scroll a thing opens for this player.
function StoryRun.reads(player: Player, id: string, usual: string): string
	local live = lives[player]
	return Rules.reads(if live then live.run else nil, id, usual)
end

Session.onEvent(function(player, event)
	local live = lives[player]
	if live then
		Rules.saw(live.run, event)
	end
end)

remote.OnServerEvent:Connect(function(player, kind, a, b)
	local live = lives[player]
	if not live then
		return
	elseif kind == "next" and a == live.run.at then
		live.acked = a
	elseif kind == "name" and a == live.animal and Naming.CREATURES[a] and not live.busy then
		local animal = Naming.CREATURES[a].kind
		local name = Naming.clean(b)
		if name and not Naming.suggested(animal, name) then -- typed, so Roblox checks it
			live.busy = true
			local ok, checked = pcall(function()
				return TextService:FilterStringAsync(name :: string, player.UserId):GetNonChatStringForUserAsync(player.UserId)
			end)
			live.busy = false
			name = if ok and checked == name then name else nil
		end
		if live.ended then
			return
		elseif name then
			live.animal += 1
			Session.get(player).names[animal] = name
			Session.push(player)
			remote:FireClient(player, { kind = "named", animal = a, name = name })
		else
			remote:FireClient(player, { kind = "unnamed", animal = a })
		end
	end
end)

-- A new life in the middle of the story goes back to the scene.
local function watch(player: Player)
	player.CharacterAdded:Connect(function(character)
		local live = lives[player]
		if live and live.place then
			character:WaitForChild("HumanoidRootPart", 20)
			task.wait(1) -- after Checkpoints has placed them
			if lives[player] == live then
				Travel.go(player, live.place :: string)
				hold(player, live.hold)
			end
		end
	end)
end
Players.PlayerAdded:Connect(watch)
for _, player in Players:GetPlayers() do
	watch(player)
end
Players.PlayerRemoving:Connect(function(player)
	local live = lives[player]
	if live then
		live.ended = true
		lives[player] = nil
	end
end)

return StoryRun

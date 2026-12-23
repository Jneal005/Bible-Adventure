--!strict
-- Plays the story for each player. The server keeps their place and decides when
-- a step is done; their own screen shows the words, the light and the people
-- (Story.client). Verses are sent as references only.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bounds = require(Shared:WaitForChild("Bounds"))
local Eden = require(Shared:WaitForChild("Eden"))
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Looks = require(Shared:WaitForChild("Looks"))
local Naming = require(Shared:WaitForChild("Naming"))
local NewLand = require(Shared:WaitForChild("NewLand"))
local Rules = require(Shared:WaitForChild("StoryRules"))
local Appearance = require(script.Parent:WaitForChild("Appearance"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))
local Signals = require(script.Parent:WaitForChild("Signals"))
local Travel = require(script.Parent:WaitForChild("Travel"))

local remote = Remotes.event("Story")
local showMessage = Remotes.event("ShowMessage")

type Live = { run: Rules.Run, ended: boolean, acked: number, chose: number, place: string?, hold: boolean, animal: number, busy: boolean, bound: any }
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

-- The person the story has made the player (a scene's "as", or Adam): the
-- player's own face and colouring, in what the story gives them. "own" is their
-- own clothing. While nothing is worn nobody is drawn, and the player looks
-- through their own eyes. A named man is a man; someone added, whose "as" begins
-- with "the", may be either.
local function wear(player: Player, as: string?, outfit: string?, witness: boolean?, small: number?, change: { [string]: any }?)
	local body = player.Character
	if body and body:GetScale() ~= 1 then
		body:ScaleTo(1) -- clothes are cut for a grown body
	end
	local look = table.clone(Session.get(player).look or Looks.DEFAULT)
	if not as or not string.find(as, "^the ") then
		look.figure = "man"
	end
	if small then
		look.beard = "none" -- a child
	end
	local worn: string? = outfit or "unseen"
	if worn == "own" then
		worn = nil
	end
	Appearance.cast(player, as or "Adam", look, worn, change)
	if body and small and outfit then
		body:ScaleTo(small)
	end
	Travel.view(player, not witness and (outfit == nil or outfit == "unseen"))
end

-- Where the player is, in metres from the middle of a land (the garden, when
-- none is named), and how high their feet are.
local function whereIs(player: Player, land: string?): (number, number, number)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return math.huge, math.huge, 0
	end
	local origin, at = Lands.ALL[land or "eden"].ORIGIN, root.Position / Layout.STUDS_PER_METRE
	return at.X - origin[1], at.Z - origin[2], at.Y - 0.85
end

-- Notices when the player has come somewhere a goal asks for, or has stood a
-- moment behind a tree.
local HIDDEN_SECONDS = 1.5
local function watchPlace(player: Player, live: Live, step: any, hiding: { tree: number?, since: number })
	for _, part in step.parts do
		local near = part.near
		if near then
			local x, z, y = whereIs(player, near.land)
			if (x - near.x) ^ 2 + (z - near.z) ^ 2 < near.r ^ 2 and (near.y == nil or math.abs(y - near.y) < 1.6) then
				Rules.saw(live.run, part.events[1])
			end
		end
	end
	if step.hide then
		local x, z = whereIs(player)
		local tree = Eden.cover(x, z)
		if tree ~= hiding.tree then
			hiding.tree, hiding.since = tree, os.clock()
		elseif tree and os.clock() - hiding.since > HIDDEN_SECONDS then
			Rules.saw(live.run, "hide:" .. tree)
		end
	end
end

-- A turn to wait for, as at a crowded well: the goal's parts are ticked while the
-- player stands in the waiting place. Pushing in makes it begin again.
type Waiting = { waited: number, last: number, scolded: boolean }
local function keepTurn(player: Player, live: Live, turn: any, state: Waiting)
	local x, z = whereIs(player, turn.land)
	local now, seen = os.clock(), live.run.seen
	if turn.spoil and seen[turn.spoil] and not state.scolded then
		state.scolded, state.waited = true, 0
		for n = 1, turn.need do
			seen[turn.event .. n] = nil
		end
		showMessage:FireClient(player, turn.title, turn.text)
		remote:FireClient(player, { kind = "cue", cue = "face", at = turn.at })
	elseif (x - turn.x) ^ 2 + (z - turn.z) ^ 2 < turn.r ^ 2 then
		state.waited += now - state.last
	end
	state.last = now
	for n = 1, turn.need do
		if state.waited >= n * turn.every then
			Rules.saw(live.run, turn.event .. n)
		end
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
	remote:FireClient(player, { kind = "verse", n = n, ref = step.ref, speaker = step.speaker, title = step.title, after = Rules.after(live.run), own = Rules.own(live.run), as = Rules.scene(live.run.episode.id, step.scene).as })
	wait(player, live, function()
		return live.acked == n
	end)
end

function act.goal(player, live, step)
	-- A goal that needs the player to walk somewhere frees them, even after a
	-- scene that was only to be watched.
	if live.hold then
		for _, part in step.parts or {} do
			for _, event in part.events or {} do
				if string.sub(event, 1, 3) == "do:" or string.sub(event, 1, 5) == "near:" then
					live.hold = false
				end
			end
		end
		if not live.hold then
			hold(player, false)
		end
	end
	if step.fresh and not Rules.goalDone(live.run, step) then
		Signals.fire("fresh:" .. step.fresh, player)
	end
	if step.work then
		Signals.fire("work", player, step.work)
	end
	local seen = -1
	local hiding = { tree = nil :: number?, since = 0 }
	local waiting: Waiting = { waited = 0, last = os.clock(), scolded = false }
	local finished = wait(player, live, function()
		watchPlace(player, live, step, hiding)
		if step.turn then
			keepTurn(player, live, step.turn, waiting)
		end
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
	if step.work then
		Signals.fire("work", player, nil)
	end
	if finished and pause(player, live, 2.5) then -- time to see it ticked
		quiet(player, live)
	end
end

function act.cue(player, live, step)
	remote:FireClient(player, step) -- its kind is "cue"
	pause(player, live, step.seconds or 0)
end

-- On to another place in the same scene.
function act.travel(player, live, step)
	hold(player, false)
	Travel.go(player, step.place)
	live.place = step.place
	if going(player, live) then
		hold(player, live.hold)
	end
end

function act.choice(player, live, step)
	local n = live.run.at
	remote:FireClient(player, { kind = "choice", n = n, text = step.text, title = step.title, options = step.options })
	live.chose = 1
	local told = wait(player, live, function()
		return live.acked == n
	end)
	if told and step.sets then -- how they want to play, kept for this visit
		player:SetAttribute(step.sets, step.options[live.chose].value)
	end
end

-- The phrases of a verse, to be put in order (shown by the player's own screen).
function act.order(player, live, step)
	local n = live.run.at
	remote:FireClient(player, { kind = "order", n = n, title = step.title, text = step.text, refs = step.refs })
	wait(player, live, function()
		return live.acked == n
	end)
end

function act.wear(player, live, step)
	local scene = Rules.scene(live.run.episode.id, step.scene)
	local small = if step.small == false then nil else step.small or scene.small -- false: grown
	wear(player, scene.as, step.wear, nil, small, step.change)
	if step.tool then
		player:SetAttribute("Tool", step.tool)
	end
end

function act.hold(player, live, step)
	live.hold = step.on == true
	hold(player, live.hold)
end

function act.bound(player, live, step)
	live.bound = step.bound
	remote:FireClient(player, { kind = "bound", bound = step.bound })
end

function act.message(player, _, step)
	showMessage:FireClient(player, step.title, step.text)
end

function act.raid(player, _, step) -- GEN 14:15 (Raid.server)
	Signals.fire("raid", player, step.part, step.land)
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
	Signals.fire("raid", player, nil)
	remote:FireClient(player, { kind = "scene", dark = scene.dark == true, cast = scene.cast or {}, light = scene.light, witness = scene.witness, world = scene.world, land = scene.land, show = scene.show, done = scene.done, weather = scene.weather, close = scene.close, lurk = scene.lurk, confused = scene.confused, around = scene.around, crowds = scene.crowds, pillar = scene.pillar, sea = scene.sea, thirst = scene.thirst, bound = scene.bound, plain = scene.plain })
	player:SetAttribute("Tool", scene.tool or "none")
	local away = scene.place ~= live.place or scene.rise -- a new morning finds the player back at their place
	if scene.place and (first or (away and not scene.stay)) then
		hold(player, false)
		pause(player, live, 0.6) -- let the screen go dark first
		if going(player, live) then
			Travel.go(player, scene.place)
		end
	end
	if scene.rise then
		pause(player, live, 0.8) -- dark first, whether or not anyone was moved
	end
	live.place = scene.place
	live.bound = scene.bound
	if going(player, live) then
		wear(player, scene.as, scene.wear, scene.witness ~= nil, scene.small, scene.change)
	end
	live.hold = scene.hold == true
	if going(player, live) then
		hold(player, live.hold)
		if scene.see then -- only once they have arrived, or it would be reckoned from the old place
			remote:FireClient(player, { kind = "cue", cue = "look", at = scene.see, high = 1, land = scene.land, seconds = if scene.dark then 0.1 else 1.5 })
		end
		if scene.rise then
			remote:FireClient(player, { kind = "cue", cue = "wake", seconds = 2 })
		end
	end
end

local function finish(player: Player, live: Live)
	lives[player] = nil
	live.ended = true
	hold(player, false)
	Signals.fire("work", player, nil)
	Signals.fire("raid", player, nil)
	player:SetAttribute("Tool", nil)
	if player.Character and player.Character:GetScale() ~= 1 then
		player.Character:ScaleTo(1)
	end
	Appearance.cast(player, nil)
	remote:FireClient(player, { kind = "over" })
	Session.showGoals(player, nil)
end

-- Outside the story, a window offers what can be done next, so that the player is
-- never left wondering. Closing it costs nothing: the corner says the same.
local offered: { [Player]: any } = setmetatable({}, { __mode = "k" }) :: any
local function offer(player: Player, title: string?)
	if lives[player] or not player.Parent or not Session.ready(player) then
		return
	end
	local data = Session.get(player)
	local ahead = Rules.ahead(data.story, data.finished)
	offered[player] = ahead.offers
	local options = {}
	for i, it in ahead.offers do
		options[i] = it.text
	end
	remote:FireClient(player, { kind = "offer", title = title or ahead.title, text = ahead.text, options = options })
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
			Travel.go(player, "stone") -- one key from the next part
			if Session.ready(player) then
				offer(player, live.run.episode.title)
			else -- they came to the story before the first tasks
				showMessage:FireClient(player, live.run.episode.title, Rules.farewell(data.finished))
			end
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

-- Keeps each player on their own side of a boundary. Their screen has walls there;
-- this is for whoever gets past them. Coming up to the line sends "edge:" and its
-- id, and says why they can go no farther.
local AT_EDGE, AGAIN, OVER = 1.3, 12, 1
local function keepBounds(player: Player, live: Live)
	local good: CFrame? = nil
	local said, last = -AGAIN, nil
	while not live.ended and player.Parent do
		local bound = live.bound
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if bound ~= last then
			last, good = bound, nil
		end
		if bound and root and root:IsA("BasePart") and not root.Anchored then
			local x, z = whereIs(player, bound.land)
			local gap, allowed = Bounds.gap(bound.ring, x, z), Bounds.allowed(bound, x, z)
			if gap < 60 and (gap < AT_EDGE or not allowed) then
				Rules.saw(live.run, "edge:" .. bound.id)
				if os.clock() - said > AGAIN then
					said = os.clock()
					showMessage:FireClient(player, bound.title, bound.text)
				end
			end
			if allowed and gap > AT_EDGE then
				good = root.CFrame
			elseif not allowed and gap > OVER and good then
				(player.Character :: Model):PivotTo(good)
			end
		end
		task.wait(0.2)
	end
end

-- Begins the story, or goes on from the scene they had reached.
function StoryRun.begin(player: Player)
	if lives[player] then
		return
	end
	local data = Session.get(player)
	local episode, scene = Rules.next(data.story, data.finished)
	local live: Live = { run = Rules.start(episode, scene), ended = false, acked = 0, chose = 1, place = nil, hold = false, animal = 0, busy = false }
	lives[player] = live
	task.spawn(play, player, live)
	task.spawn(keepBounds, player, live)
end

-- Begins again from a chapter they have already reached (the journal's "Play
-- from here"). A chapter not yet reached stays locked.
function StoryRun.from(player: Player, book: string, chapter: number)
	local episodeId, sceneId = Rules.chapterStart(book, chapter)
	if not episodeId then
		return
	end
	local data = Session.get(player)
	local prefix = book .. " " .. chapter .. ":"
	local reached = false
	for ref in data.verses do
		if string.sub(ref, 1, #prefix) == prefix then
			reached = true
			break
		end
	end
	if not reached then
		return
	end
	local old = lives[player]
	if old then
		finish(player, old)
		task.wait(0.5) -- the screen closes the old scene first
	end
	if lives[player] then
		return
	end
	local live: Live = { run = Rules.start(Rules.episode(episodeId), sceneId), ended = false, acked = 0, chose = 1, place = nil, hold = false, animal = 0, busy = false }
	lives[player] = live
	task.spawn(play, player, live)
	task.spawn(keepBounds, player, live)
end

-- Leaves the story. Their place in it is kept.
function StoryRun.leave(player: Player)
	local live = lives[player]
	if live then
		finish(player, live)
		showMessage:FireClient(player, "The story", "Your place is kept. At the story stone, {use} to go on.")
	end
end

-- Which scroll a thing opens for this player.
function StoryRun.reads(player: Player, id: string, usual: string): string
	local live = lives[player]
	return Rules.reads(if live then live.run else nil, id, usual)
end

-- What a thing says to this player now, if the story changes it.
function StoryRun.says(player: Player, id: string): any
	local live = lives[player]
	return Rules.says(if live then live.run else nil, id)
end

Session.onEvent(function(player, event)
	local live = lives[player]
	if live then
		Rules.saw(live.run, event)
	end
end)

Session.onReady(function(player)
	task.wait(4) -- time to read what the last task said
	offer(player)
end)

remote.OnServerEvent:Connect(function(player, kind, a, b)
	local live = lives[player]
	if kind == "ready" then -- their screen has started: someone coming back is shown the way on
		offer(player)
		return
	elseif kind == "from" then -- a chapter chosen in the journal
		if type(a) == "string" and type(b) == "number" and #a <= 3 and b >= 1 and b <= 150 and b % 1 == 0 then
			task.spawn(StoryRun.from, player, a, b)
		end
		return
	elseif kind == "offer" then
		local chosen = offered[player] and offered[player][a]
		offered[player] = nil
		if chosen and chosen.go == "story" then
			StoryRun.begin(player)
		elseif chosen and chosen.go and not live then
			task.spawn(Travel.go, player, chosen.go)
		end
		return
	end
	if not live then
		return
	elseif kind == "next" and a == live.run.at then
		live.acked = a
		local step = Rules.current(live.run)
		if type(b) == "number" and step.options and step.options[b] then
			live.chose = b
		end
	elseif kind == "found" and type(a) == "string" and NewLand.EVENTS[a] then
		-- The witness's place is only on their own screen. It touches nothing but
		-- their own story, so their word is enough.
		if live.run.episode.id == Rules.EPISODES[1].id then
			Rules.saw(live.run, a)
		end
	elseif kind == "beheld" and type(a) == "string" and string.sub(a, 1, 5) == "look:" then
		-- Where the eyes are turned is only known on their own screen (NUM 21:8).
		local step = Rules.current(live.run)
		for _, part in step.parts or {} do
			if table.find(part.events, a) then
				Rules.saw(live.run, a)
			end
		end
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

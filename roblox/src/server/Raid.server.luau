--!strict
-- Runs the night raid of GEN 14:15 and the battle of EXO 17 (shared/Action/RaidSim) for each player by
-- themself, as the rest of the story is. The server decides who is seen and
-- which blows land; a player's computer only asks.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Dan = require(Shared:WaitForChild("Dan"))
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Raid = require(Shared:WaitForChild("Action"):WaitForChild("RaidSim"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))
local Signals = require(script.Parent:WaitForChild("Signals"))

local S = Layout.STUDS_PER_METRE
local FEET = 3 -- studs from the middle of a standing character to the ground
local STEP, TELL = 1 / 30, 1 / 12
local ASKS = 20 -- requests a second from one player; more are ignored
local FAR = 110 -- metres; farther than this they are in another place
local ask, tell = Remotes.event("RaidAsk"), Remotes.event("RaidTell")

type Here = { land: string, sim: Raid.Sim, place: Raid.Place, last: Vector3?, asks: number, resting: boolean, news: { Raid.Event } }
local here: { [Player]: Here } = {}

local function leave(player: Player)
	if here[player] then
		here[player] = nil
		tell:FireClient(player, nil)
	end
end

-- The story opens a part of the raid, or ends it.
Signals.on("raid", function(player: Player, part: string?, land: string?)
	local it = here[player]
	if not part then
		leave(player)
	elseif part == "rout" then
		if it then
			Raid.rout(it.sim, workspace:GetServerTimeNow())
		end
	else
		local name = land or "dan"
		here[player] = {
			land = name,
			sim = Raid.new((Lands.ALL[name] :: any).RAID, part, player:GetAttribute("RaidLevel") :: any or "gentle", workspace:GetServerTimeNow()),
			place = { x = 999, z = 999, faceX = 0, faceZ = -1, speed = 0 },
			last = nil, asks = 0, resting = false, news = {},
		}
	end
end)
Players.PlayerRemoving:Connect(leave)

-- Throwing a stone is ordinary work in the story; the watchmen hear it land.
Session.onEvent(function(player, event)
	local it = here[player]
	local at = it and Dan.STONES[event]
	if it and at then
		Raid.noise(it.sim, at[1], at[2], workspace:GetServerTimeNow())
	end
end)

ask.OnServerEvent:Connect(function(player, what, value)
	local it = here[player]
	if not it or it.asks >= ASKS then
		return
	end
	it.asks += 1
	if what == "rest" then -- reading the journal: the night waits
		it.resting = value == true
	elseif not it.resting then
		Raid.ask(it.sim, what, value, workspace:GetServerTimeNow())
	end
end)

local function look(it: Here, root: BasePart, dt: number)
	local at, face = root.Position, root.CFrame.LookVector
	local moved = (at - (it.last or at)) * Vector3.new(1, 0, 1)
	it.last = at
	it.place.x, it.place.z = at.X / S - Lands.ALL[it.land].ORIGIN[1], at.Z / S - Lands.ALL[it.land].ORIGIN[2]
	it.place.faceX, it.place.faceZ = face.X, face.Z
	it.place.speed += (moved.Magnitude / S / dt - it.place.speed) * 0.3
end

-- Back to the last hiding place, behind a moment of darkness on their screen.
local function back(it: Here, root: BasePart)
	local to = Raid.back(it.sim, it.place.x, it.place.z)
	task.delay(0.45, function()
		if root.Parent then
			local x, y, z = Lands.point(it.land, to)
			local at = Vector3.new(x, y, z) * S + Vector3.yAxis * (FEET + 0.3)
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = CFrame.lookAt(at, at + (if it.sim.part == "line" then Vector3.xAxis else -Vector3.zAxis))
			it.last = at
		end
	end)
end

local function send(player: Player, it: Here, now: number)
	local sim = it.sim
	local men, f = {}, sim.fighter
	for i, man in sim.men do
		men[i] = { man.x, man.z, man.yaw, man.beast.mood, man.beast.since, man.notice, man.lure ~= nil }
	end
	local news = {}
	for i, event in it.news do
		news[i] = { event.kind, event.man or 0 }
	end
	table.clear(it.news)
	tell:FireClient(player, {
		land = it.land, front = sim.front, up = sim.up, part = sim.part, men = men, events = news, now = now,
		me = { health = f.health, strength = f.strength, doing = f.doing or "", began = f.began, guard = f.guard, crouched = sim.crouched, slow = Raid.slow(sim), notice = Raid.notice(sim), hidden = Raid.inCover(sim.plan, it.place.x, it.place.z) and sim.crouched },
	})
end

local since, told, second = 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
	if next(here) == nil then
		return
	end
	since += dt
	told += dt
	second += dt
	if second >= 1 then
		second = 0
		for _, it in here do
			it.asks = 0
		end
	end
	if since < STEP then
		return
	end
	local step = math.min(since, 0.1)
	since = 0
	local now = workspace:GetServerTimeNow()
	local speak = told >= TELL
	if speak then
		told = 0
	end
	for player, it in here do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			look(it, root, step)
			if math.max(math.abs(it.place.x), math.abs(it.place.z)) < FAR and not it.resting then
				for _, event in Raid.step(it.sim, it.place, now, step) do
					table.insert(it.news, event)
					if event.kind == "caught" or event.kind == "spent" then
						back(it, root)
					elseif event.kind == "won" then
						Session.record(player, "line:held")
					end
				end
			end
			if speak then
				send(player, it, now)
			end
		end
	end
end)

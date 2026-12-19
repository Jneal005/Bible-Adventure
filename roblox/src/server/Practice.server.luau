--!strict
-- Builds and runs the practice ground (Gameplay addition). The server decides
-- everything that counts: strength, health, blows, animals. A player's computer
-- only asks. While PracticeGround.ON is false this script does nothing.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Folder = Shared:WaitForChild("Action")
local Ground = require(Folder:WaitForChild("PracticeGround"))
if not Ground.ON then
	return
end
local Animals = require(Shared:WaitForChild("Animals"))
local Beasts = require(Folder:WaitForChild("Beasts"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Person = require(Shared:WaitForChild("Person"))
local Scene = require(Folder:WaitForChild("PracticeScene"))
local Shapes = require(Shared:WaitForChild("Shapes"))
local Sim = require(Folder:WaitForChild("PracticeSim"))
local assemble = require(script.Parent:WaitForChild("Assemble"))
local fillGround = require(script.Parent:WaitForChild("FillGround"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Travel = require(script.Parent:WaitForChild("Travel"))

local S = Layout.STUDS_PER_METRE
local FEET = 3 -- studs from the middle of a standing character to the ground
local STEP, TELL = 1 / 30, 1 / 12
local ASKS = 20 -- requests a second from one player; more are ignored
local ask, tell = Remotes.event("PracticeAsk"), Remotes.event("PracticeTell")

local function point(x: number, z: number, up: number?): Vector3
	return Vector3.new(Ground.ORIGIN[1] + x, Ground.height(x, z) + (up or 0), Ground.ORIGIN[2] + z) * S
end

-- The place itself.
fillGround(Ground.ORIGIN, Ground.HALF + 8, Ground.height, function(x, z)
	return if Ground.depth(x, z) > 0.2 then Enum.Material.Sand else Enum.Material.Grass
end, false)
do -- water in the pool: only where there is air below height 0, so the ground stays dry
	local pool = Ground.POOL
	local middle, r = point(pool.at[1], pool.at[2]) * Vector3.new(1, 0, 1), pool.r * S
	local region = Region3.new(middle - Vector3.new(r, 16, r), middle + Vector3.new(r, 0, r)):ExpandToGrid(4)
	workspace.Terrain:ReplaceMaterial(region, 4, Enum.Material.Air, Enum.Material.Water)
end
local area, barriers = Instance.new("Model"), Instance.new("Model")
area.Name, barriers.Name = "Practice", "PracticeBarriers"
assemble(Scene.build(Ground.ORIGIN[1], Ground.ORIGIN[2]), area, barriers)
barriers.Parent, area.Parent = workspace, workspace

-- Shapes of the animals and the companion, for each screen to copy and move.
local cast = Instance.new("Folder")
cast.Name = "PracticeCast"
local function make(name: string, draw: (any) -> ())
	local kit = Shapes()
	draw(kit)
	local built, model = Instance.new("Model"), Instance.new("Model")
	model.Name = name
	assemble(kit.specs, built, built)
	for _, part in built:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
			part.Parent = model
		end
	end
	built:Destroy()
	model.Parent = cast
end
for _, kind in Beasts.KINDS do
	make(kind, function(kit)
		kit.start(kind, 0, 0)
		Beasts.draw(kit, kind)
	end)
end
make("lion", function(kit)
	Animals.drawOne(kit, "lion", 0, 0, 0, 1)
end)
make("friend", function(kit)
	kit.start("friend", 0, 0)
	Person.draw(kit, "red", "redPale")
end)
cast.Parent = ReplicatedStorage

-- The ways in and out.
Travel.PLACES.practice = { at = point(Ground.SPAWN[1], Ground.SPAWN[2]), facing = point(0, 0), ownEyes = false }
local function way(part: BasePart, action: string, object: string, used: (Player) -> ())
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = action, object
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 2.6 * S, false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Parent = part
	prompt.Triggered:Connect(used)
end
local stone = Instance.new("Part")
stone.Name, stone.Anchored = "PracticeWay", true
stone.Size = Vector3.new(0.7, 1.3, 0.4) * S
stone.Position = Vector3.new(8, 0.65, -3.5) * S
stone.Color, stone.Material = Color3.fromRGB(176, 160, 134), Enum.Material.Limestone
stone.Parent = workspace

-- Who is here --------------------------------------------------------------

local sim = Sim.new(workspace:GetServerTimeNow())
type Here = { player: Player, place: Sim.Place, last: Vector3, asks: number, root: BasePart, humanoid: Humanoid, wall: number? }
local here: { [Player]: Here } = {}

local function flat(v: Vector3): (number, number)
	return v.X / S - Ground.ORIGIN[1], v.Z / S - Ground.ORIGIN[2]
end

local function leave(player: Player)
	local it = here[player]
	if it then
		here[player] = nil
		Sim.leave(sim, player)
		if it.root.Parent then
			it.root.Anchored = false
		end
		player:SetAttribute("Tool", nil)
		player:SetAttribute("Practice", nil)
		tell:FireClient(player, nil)
	end
end

local function enter(player: Player)
	Travel.go(player, "practice")
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not here[player] and root and root:IsA("BasePart") and humanoid and (root.Position - Travel.PLACES.practice.at).Magnitude < 20 * S then
		local x, z = flat(root.Position)
		here[player] = { player = player, place = { x = x, z = z, faceX = 0, faceZ = -1, speed = 0 }, last = root.Position, asks = 0, root = root, humanoid = humanoid }
		Sim.join(sim, player, nil, workspace:GetServerTimeNow())
		player:SetAttribute("Tool", "staff")
		player:SetAttribute("Practice", true)
	end
end
way(stone, "Go and learn", "Practice ground", enter)
way(barriers:WaitForChild("SpringPrompt") :: BasePart, "Go back", "The spring", function(player)
	leave(player)
	Travel.go(player, "home")
end)
Players.PlayerRemoving:Connect(leave)

ask.OnServerEvent:Connect(function(player, what, value)
	local it = here[player]
	if it and it.asks < ASKS then
		it.asks += 1
		local granted = Sim.ask(sim, player, what, value, it.place, workspace:GetServerTimeNow())
		if granted and what == "climb" and sim.players[player].climb and not it.wall then
			it.wall = it.place.x
		end
	end
end)

-- Puts a character somewhere and lets their own computer carry on from there.
local function put(it: Here, at: Vector3, facing: Vector3)
	it.root.Anchored = false
	it.root.AssemblyLinearVelocity = Vector3.zero
	it.root.CFrame = CFrame.lookAt(at, Vector3.new(facing.X, at.Y, facing.Z))
	it.last = at
end

local function ashore(it: Here)
	local pool = Ground.POOL
	local x, z = it.place.x - pool.at[1], it.place.z - pool.at[2]
	local long = math.max(0.1, math.sqrt(x * x + z * z))
	local out = pool.r + 1.2
	put(it, point(pool.at[1] + x / long * out, pool.at[2] + z / long * out) + Vector3.yAxis * FEET, point(0, 0))
end

-- Holds a climber to the rock, where the rules say they are.
local function hold(it: Here)
	local climb = sim.players[it.player].climb
	if climb then
		local at = point(it.wall or it.place.x, Ground.WALL.z + 0.35, climb) + Vector3.yAxis * FEET
		it.root.Anchored = true
		it.root.CFrame = CFrame.lookAt(at, at - Vector3.zAxis)
		it.last = at
	elseif it.wall then
		it.wall = nil
		it.root.Anchored = false
	end
end

local function happened(event: Sim.Event)
	local it = here[event.who]
	if not it then
		return
	elseif event.kind == "spent" then
		it.wall = nil
		put(it, Travel.PLACES.practice.at + Vector3.yAxis * FEET, point(0, 0))
	elseif event.kind == "carried" then
		ashore(it)
	elseif event.kind == "top" then
		local x = it.wall or it.place.x
		it.wall = nil
		put(it, point(x, Ground.WALL.z - 1, Ground.WALL.high) + Vector3.yAxis * (FEET + 0.2), point(x, Ground.WALL.z - 9))
	end
end

local function look(it: Here, dt: number)
	local at, face = it.root.Position, it.root.CFrame.LookVector
	local moved = (at - it.last) * Vector3.new(1, 0, 1)
	it.last = at
	it.place.x, it.place.z = flat(at)
	it.place.faceX, it.place.faceZ = face.X, face.Z
	it.place.speed += (moved.Magnitude / S / dt - it.place.speed) * 0.3
end

local function state(now: number): any
	local beasts, friends = {}, {}
	for i, c in sim.beasts do
		beasts[i] = { c.x, c.z, c.yaw, c.beast.mood, c.beast.since }
	end
	for who, friend in sim.friends do
		friends[tostring(who.UserId)] = { friend.x, friend.z, friend.yaw, friend.mind.mood }
	end
	return { now = now, beasts = beasts, friends = friends }
end

local since, told, second = 0, 0, 0
local happenings: { Sim.Event } = {}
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
	local places = {}
	for player, it in here do
		if not it.root.Parent or it.humanoid.Health <= 0 then
			leave(player)
		else
			look(it, step)
			if math.max(math.abs(it.place.x), math.abs(it.place.z)) > Ground.HALF + 6 then
				leave(player) -- taken elsewhere, such as by a story
			else
				places[player] = it.place
			end
		end
	end
	for _, event in Sim.step(sim, places, now, step) do
		happened(event)
		table.insert(happenings, event)
	end
	for _, it in here do
		hold(it)
	end
	if told >= TELL then
		told = 0
		local all = state(now)
		for player in here do
			local p = sim.players[player]
			local f = p.fighter
			local mine = {}
			for _, event in happenings do
				if event.who == player or event.beast then
					table.insert(mine, { event.kind, event.beast or 0, event.text or "", event.who == player })
				end
			end
			all.me = { health = f.health, strength = f.strength, doing = f.doing or "", began = f.began, guard = f.guard, crouched = p.crouched, climb = p.climb or -1, danger = p.danger or "", slow = Sim.slow(sim, player), order = sim.friends[player].mind.order }
			all.events = mine
			tell:FireClient(player, all)
		end
		table.clear(happenings)
	end
end)

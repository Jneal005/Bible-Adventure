--!strict
-- The days of GEN 1 on this player's own screen: the sea, the clouds, the sky,
-- and everything that comes after, each once its verse is shown. God is not
-- drawn: only what changes when he speaks.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("MotionRules"))
local NewLand = require(Shared:WaitForChild("NewLand"))
local hear = require(script.Parent:WaitForChild("Hear"))
local Creature = require(script.Parent:WaitForChild("Creature"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Witness = require(script.Parent:WaitForChild("Witness"))
local Device = require(script.Parent:WaitForChild("Device"))
local Keys = require(Shared:WaitForChild("Keys"))

local S = Layout.STUDS_PER_METRE
local CENTRE = Vector3.new(NewLand.ORIGIN[1], 0, NewLand.ORIGIN[2])
local MIDDAY = 12
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Story") :: RemoteEvent

local player = Players.LocalPlayer

local World = {}

type Change = { from: number, to: number, began: number, seconds: number }
local function change(from: number, to: number, seconds: number): Change
	return { from = from, to = to, began = os.clock(), seconds = math.max(seconds, 0.01) }
end
local function now(it: Change): number
	return it.from + (it.to - it.from) * Rules.ease((os.clock() - it.began) / it.seconds)
end

local made = 0 -- how far the world has come (NewLand.order)
local folder: Folder? = nil
local sea: { { part: BasePart, at: Vector3 } } = {}
local TILE = 560 -- metres; as large as one part can be
local ripples: { { part: BasePart, x: number, z: number, n: number } } = {}
local clouds: { { part: BasePart, place: Vector3, n: number } } = {}
local level = change(NewLand.FIRST_SEA, NewLand.FIRST_SEA, 0)
local dark = change(1, 1, 0) -- 1 is the darkness of GEN 1:2
local cover = change(0, 0, 0) -- how much of the clouds is there
local thin = change(0, 0, 0) -- 1 when most clouds have drifted off, so the sky shows
local green = change(0, 0, 0)
local lights = false
local clock, hours = MIDDAY, 0 -- the time of day, and hours passing each second
local till: number? = nil -- stop the clock after this many hours more
local drawing: RBXScriptConnection? = nil
local tint: ColorCorrectionEffect
local sky: Sky
local before: { [string]: any } = {} -- the light as it was outside the story

type Animal = { creature: Creature.Creature, move: (number) -> (number, number, number, number), swing: number, pace: number, graze: number, flap: boolean, seed: number }
local animals: { Animal } = {}
local sent: { [string]: boolean } = {}
local sang = 0 -- when a whale was last heard
local near = 0 -- seconds spent close to the flock
-- The second day: after a while, a word telling how to rise, until the
-- witness is above the clouds.
local secondDay: number? = nil -- when the second day began
local HINT_AFTER = 20 -- seconds
local pointer = Instance.new("ScreenGui")
pointer.Name = "RiseHint"
pointer.ResetOnSpawn = false
pointer.Enabled = false
local pointing = Instance.new("TextLabel")
pointing.Font = Enum.Font.GothamBold
pointing.TextSize = 20
pointing.TextColor3 = Ui.color("red")
pointing.AutomaticSize = Enum.AutomaticSize.XY
pointing.AnchorPoint = Vector2.new(0.5, 0.5)
pointing.Position = UDim2.fromScale(0.5, 0.3)
Ui.style(pointing, 10)
pointing.Parent = pointer
pointer.Parent = player:WaitForChild("PlayerGui")

local function found(event: string)
	if not sent[event] then
		sent[event] = true
		remote:FireServer("found", event)
	end
end

local function plain(shape: Enum.PartType?, size: Vector3, key: string): Part
	local part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Ui.color(key)
	part.Size = size * S
	if shape == Enum.PartType.Ball then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	part.Parent = folder
	return part
end

local function bounds(): (number, number)
	local at = Witness.at
	local surface = now(level)
	local ground = NewLand.height(at.X, at.Z)
	if made >= NewLand.order("life") and NewLand.shore(at.X, at.Z) > 4 then
		return ground + 0.8, 34 -- the waves can be entered once there is life in them
	end
	return math.max(surface, ground) + 0.9, if made >= NewLand.order("land") then 34 else NewLand.CLOUDS + 9
end

-- The things the goals ask for, noticed by where the witness is or looks.
-- After a while, the name of the nearest thing still to find, over it, or at the
-- edge of the screen on the side to turn to.
local NAMES = { ["see:grass"] = "Grass", ["see:herb"] = "Herb yielding seed", ["see:tree"] = "Fruit tree", ["see:seed"] = "Fallen fruit", ["see:hill"] = "The high hill", ["see:cattle"] = "Cattle", ["see:creeping"] = "Creeping things", ["see:beasts"] = "Beasts of the earth" }
local shownSince: { [number]: number } = {}
local function rising(at: Vector3)
	local day2 = made == NewLand.order("firmament") and not sent["see:above"]
	secondDay = if day2 then secondDay or os.clock() else nil
	if day2 then
		pointer.Enabled = os.clock() - (secondDay :: number) > HINT_AFTER
		if pointer.Enabled then
			local kind = Device.kind()
			local button = if kind == "pad" then (if Keys.sony then "Cross" else Keys.WITNESS.rise.padName) elseif kind == "touch" then "Rise" else Keys.WITNESS.rise.name
			pointing.Text = "Hold " .. button .. " to rise up through the clouds"
			pointing.Position = UDim2.fromScale(0.5, 0.3)
		end
		return
	end
	local best: Vector3?, name, far = nil, "", math.huge
	for _, sight in NewLand.SIGHTS do
		if not sent[sight.event] and NAMES[sight.event] and made == NewLand.order(sight.after) then
			local spot = Vector3.new(sight.at[1], NewLand.height(sight.at[1], sight.at[2]) + sight.high, sight.at[2])
			local apart = (spot - at).Magnitude
			if apart < far then
				best, name, far = spot, NAMES[sight.event], apart
			end
		end
	end
	shownSince[made] = shownSince[made] or os.clock()
	pointer.Enabled = best ~= nil and os.clock() - shownSince[made] > HINT_AFTER
	if not pointer.Enabled then
		return
	end
	local camera = workspace.CurrentCamera
	local place = (CENTRE + (best :: Vector3) + Vector3.new(0, 1.5, 0)) * S
	local screen = camera:WorldToViewportPoint(place)
	local wide, high = pointer.AbsoluteSize.X, pointer.AbsoluteSize.Y
	if screen.Z > 0 and screen.X > 120 and screen.X < wide - 120 and screen.Y > 60 and screen.Y < high - 60 then
		pointing.Text = name
		pointing.Position = UDim2.fromOffset(screen.X, screen.Y)
	else
		local right = camera.CFrame:PointToObjectSpace(place).X > 0
		pointing.Text = if right then name .. "  >" else "<  " .. name
		pointing.Position = UDim2.fromOffset(if right then wide - 160 else 160, high * 0.4)
	end
end

local function notice(dt: number, t: number)
	if not Witness.free then
		pointer.Enabled = false
		return
	end
	local at = Witness.at
	for _, sight in NewLand.SIGHTS do
		if not sent[sight.event] and made >= NewLand.order(sight.after) then
			local foot = if sight.high > 20 then 0 else NewLand.height(sight.at[1], sight.at[2])
			local spot = Vector3.new(sight.at[1], foot + sight.high, sight.at[2])
			if sight.high > 20 then -- the cloud openings are no longer a goal
				continue
			elseif Vector3.new(spot.X - at.X, 0, spot.Z - at.Z).Magnitude < sight.r * 1.5 and math.abs(spot.Y - at.Y) < sight.r + 4 then
				found(sight.event) -- near enough from above or beside it
			end
		end
	end
	if made >= NewLand.order("firmament") and at.Y > NewLand.ABOVE then
		found("see:above")
	end
	rising(at)
	if lights then
		local eye = Witness.look()
		local sun, moon = Lighting:GetSunDirection(), Lighting:GetMoonDirection()
		if sun.Y > 0.3 and eye:Dot(sun) > 0.93 then
			found("see:sun")
		elseif sun.Y < -0.15 then
			if moon.Y > 0.1 and eye:Dot(moon) > 0.93 then
				found("see:moon")
			elseif eye.Y > 0.5 then
				found("see:stars")
			end
		end
	end
	if made >= NewLand.order("life") then
		local x, y, z = NewLand.flock(t)
		near = if (Vector3.new(x, y, z) - at).Magnitude < 15 then near + dt else math.max(0, near - dt)
		if near > 5 then
			found("see:flock")
		end
		for i = 1, 2 do
			local wx, wy, wz = NewLand.whale(i, t)
			if at.Y < 0 and t - sang > 9 then
				sang = t
				hear("whale")
			end
			if at.Y < 0 and (Vector3.new(wx, wy, wz) - at).Magnitude < 9 then
				found("see:whale")
			end
		end
	end
end

local parts: { BasePart }, frames: { CFrame } = {}, {}
local turn = 0
local function draw(dt: number)
	local t = os.clock()
	turn += 1
	-- The time of day.
	if hours > 0 then
		local passed = hours * dt
		if till then
			passed = math.min(passed, till)
			till -= passed
			if till <= 0 then
				till, hours = nil, 0
			end
		end
		clock = (clock + passed) % 24
	end
	Lighting.ClockTime = clock
	local night = now(dark)
	local under = Witness.at.Y < now(level) - 0.1
	local evening = math.clamp(0.25 - Lighting:GetSunDirection().Y * 3, 0, 1) -- 1 at night
	tint.Brightness = -0.62 * night
	tint.Saturation = -0.6 * night
	for _, name in { "Ambient", "OutdoorAmbient" } do
		(Lighting :: any)[name] = before[name]:Lerp(Ui.color("nightAir"), evening)
	end
	tint.TintColor = if under then Color3.fromRGB(150, 205, 225) else Color3.new(1, 1, 1)
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	if air then
		before.Density = before.Density or air.Density
		before.Haze = before.Haze or air.Color
		air.Density = if under then 0.62 else before.Density
		air.Color = if under then Ui.color("sea") else before.Haze
	end
	Lighting.FogEnd = if under then 30 * S else (if night > 0.3 then 110 * S else before.FogEnd)
	Lighting.FogStart = if under then 0 else before.FogStart
	Lighting.FogColor = if under then Ui.color("sea") else (if night > 0.3 then Ui.color("abyss") else before.FogColor)

	for _, name in { "Growing", "Flying" } do -- their outlines do not show through the water
		local group = (folder :: Folder):FindFirstChild(name)
		local outline = group and group:FindFirstChildOfClass("Highlight")
		if outline then
			outline.Enabled = not under
		end
	end

	-- The sea, with slow movement over it (GEN 1:2).
	local height = now(level)
	table.clear(parts)
	table.clear(frames)
	for _, tile in sea do
		table.insert(parts, tile.part)
		table.insert(frames, CFrame.new((CENTRE + tile.at + Vector3.new(0, height - 0.15, 0)) * S))
		tile.part.Color = Ui.color("sea"):Lerp(Ui.color("abyss"), night)
		tile.part.Transparency = if under then 0.4 else 0 -- what lies beneath is not seen from above
	end
	-- As the waters are gathered, the view comes down with them.
	if made >= NewLand.order("land") and os.clock() < level.began + level.seconds and Witness.at.Y > 11 then
		Witness.at -= Vector3.yAxis * (Witness.at.Y - 11) * (1 - math.exp(-0.35 * dt))
	end
	for _, ripple in ripples do
		local x = (ripple.x + t * 0.9) % 150 - 75
		table.insert(parts, ripple.part)
		table.insert(frames, CFrame.new((CENTRE + Vector3.new(x, height - 0.02 + 0.05 * math.sin(t * 0.7 + ripple.n), ripple.z + 2 * math.sin(t * 0.2 + ripple.n))) * S) * CFrame.Angles(0, 1.35 + 0.1 * math.sin(ripple.n), 0))
	end
	if cover.to > 0 then
		local here = now(cover)
		for i, cloud in clouds do
			if i % 3 == turn % 3 then
				table.insert(parts, cloud.part)
				table.insert(frames, CFrame.new((CENTRE + cloud.place + Vector3.new(1.2 * math.sin(t * 0.07 + cloud.n), 0, 0)) * S))
				cloud.part.Transparency = 1 - here * (if i % 4 == 0 then 1 else 1 - now(thin))
				cloud.part.Color = Ui.color("white"):Lerp(Ui.color("nightCloud"), evening)
			end
		end
	end
	for i, animal in animals do
		if animal.pace > 0 or i % 4 == turn % 4 then
			local x, y, z, yaw = animal.move(t)
			Creature.frames(animal.creature, CFrame.new((CENTRE + Vector3.new(x, y, z)) * S) * CFrame.Angles(0, yaw, 0), {
				stride = t * animal.pace + animal.seed,
				swing = animal.swing,
				graze = animal.graze * (0.5 + 0.5 * math.sin(t * 0.35 + animal.seed * 2)),
				flap = if animal.flap then 0.12 + 0.5 * math.sin(t * 5 + animal.seed) else 0,
				breathAt = t + animal.seed,
			}, parts, frames)
		end
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	if green.to > 0 and turn % 4 == 0 then
		workspace.Terrain:SetMaterialColor(Enum.Material.Slate, Ui.color("dry"):Lerp(Ui.color("lawn"), now(green)))
	end
	if turn % 10 == 0 then
		player:SetAttribute("World", NewLand.STATES[made])
		player:SetAttribute("High", Witness.at.Y - height)
	end
	notice(dt, t)
end

-- A creature that is made comes into sight gently, whole, after the verse.
local function appear(model: Model, after: number)
	local parts = {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			parts[part] = part.Transparency
			part.Transparency = 1
		end
	end
	task.delay(after, function()
		for part, was in parts do
			if part.Parent then
				TweenService:Create(part, TweenInfo.new(1.4, Enum.EasingStyle.Sine), { Transparency = was }):Play()
			end
		end
	end)
end

local function animal(kind: string, move: (number) -> (number, number, number, number), how: { swing: number?, pace: number?, graze: number?, flap: boolean?, after: number? })
	local model = ReplicatedStorage:WaitForChild("Cast"):WaitForChild(kind):Clone() :: Model
	local creature = Creature.new(CFrame.new())
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			Creature.track(creature, part)
		end
	end
	table.insert(animals, { creature = creature, move = move, swing = how.swing or 0, pace = how.pace or 0, graze = how.graze or 0, flap = how.flap == true, seed = #animals * 1.3 })
	if how.after then
		appear(model, how.after)
	end
	model.Parent = (folder :: Folder):FindFirstChild(if kind == "flying" then "Flying" else "Living")
end

-- Plants spring up one after another.
local function grow(seconds: number)
	for i, plant in ReplicatedStorage:WaitForChild("Growth"):GetChildren() do
		local model = plant:Clone() :: Model
		task.spawn(function()
			task.wait(if seconds == 0 then 0 else ((i * 0.618) % 1) * seconds * 0.7)
			local home = folder and folder:FindFirstChild(if plant.Name:match("^Tree") or plant.Name:match("^Seed") then "Growing" else "Low")
			if not home then
				return
			end
			if seconds > 0 then
				model:ScaleTo(0.05)
			end
			model.Parent = home
			local began = os.clock()
			while seconds > 0 and model.Parent do
				local t = (os.clock() - began) / 1.8
				model:ScaleTo(math.max(0.05, Rules.ease(t)))
				if t >= 1 then
					break
				end
				RunService.PreRender:Wait()
			end
		end)
	end
end

-- What each state brings. "seconds" is 0 when a scene begins already there.
local become: { [string]: (number) -> () } = {}
function become.light(seconds)
	clock = MIDDAY
	dark = change(now(dark), 0, seconds)
end
function become.firmament(seconds)
	cover = change(0, 1, seconds)
end
function become.land(seconds)
	level = change(now(level), 0, seconds)
	thin = change(0, 1, seconds)
end
function become.green(seconds)
	green = change(0, 1, seconds)
	grow(seconds)
end
function become.lights()
	lights = true
	sky.CelestialBodiesShown = true
	sky.StarCount = 4000
end
function become.life(seconds)
	-- After GEN 1:21 the waters fill first, then the shore, then the sky; all at
	-- once when a scene begins already there.
	local function at(n: number): number?
		return if seconds > 0 then n else nil
	end
	for i = 0, 17 do
		animal("Fish", function(t)
			return NewLand.fish(i, t)
		end, { pace = 1, after = at(i * 0.12) })
	end
	for i = 1, 2 do
		animal("Whale", function(t)
			return NewLand.whale(i, t)
		end, { swing = 0.6, pace = 1.6, after = at(1 + i) })
	end
	for i, wader in NewLand.WADERS do
		animal(wader.kind, function(t)
			return NewLand.wade(wader, t)
		end, { swing = if wader.kind == "Crab" then 0.5 else 0.4, pace = if wader.kind == "Crab" then 5 else 2, after = at(2.5 + i * 0.3) })
	end
	for i = 1, 9 do
		animal("flying", function(t)
			local x, y, z, yaw = NewLand.flock(t - math.abs(i - 5) * 0.32)
			return x + math.cos(yaw) * (i - 5) * 1.3, y + 0.2 * math.sin(t + i), z - math.sin(yaw) * (i - 5) * 1.3, yaw
		end, { flap = true, pace = 1, after = at(4 + i * 0.15) })
	end
	for i = 1, NewLand.BIRDS do
		animal("flying", function(t)
			return NewLand.bird(i, t)
		end, { flap = true, pace = 1, after = at(5 + i * 0.3) })
	end
end
function become.beasts(seconds)
	for n, beast in NewLand.HERD do
		local x, z = beast.at[1], beast.at[2]
		local y = NewLand.height(x, z)
		animal(beast.kind, function()
			return x, y, z, beast.yaw
		end, { graze = if beast.kind == "Lizard" then 0 else 0.7, after = if seconds > 0 then n * 0.25 else nil })
	end
end

local KEEP = { "ClockTime", "FogEnd", "FogStart", "FogColor", "Ambient", "OutdoorAmbient" }
local function begin()
	for _, name in KEEP do
		before[name] = (Lighting :: any)[name]
	end
	local home = Instance.new("Folder")
	home.Name = "World"
	folder = home
	for _, name in { "Growing", "Flying", "Living" } do
		local group = Instance.new("Model") -- one outline for each
		group.Name = name
		local outline = Instance.new("Highlight")
		outline.FillTransparency = 1
		outline.OutlineColor = Ui.color("outline")
		outline.OutlineTransparency = 0.2
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Parent = group
		group.Parent = home
	end
	local low = Instance.new("Folder") -- grass and herbs have no outline
	low.Name = "Low"
	low.Parent = home
	home.Parent = workspace
	made, lights, clock, hours, till, near = 1, false, 0, 0, nil, 0
	level = change(NewLand.FIRST_SEA, NewLand.FIRST_SEA, 0)
	dark, cover, green, thin = change(1, 1, 0), change(0, 0, 0), change(0, 0, 0), change(0, 0, 0)
	table.clear(sent)
	table.clear(animals)
	table.clear(ripples)
	table.clear(clouds)
	table.clear(sea)
	for ix = -1, 1 do
		for iz = -1, 1 do
			table.insert(sea, { part = plain(nil, Vector3.new(TILE, 0.3, TILE), "sea"), at = Vector3.new(ix * TILE, 0, iz * TILE) })
		end
	end
	for n = 1, 90 do
		local wide = 5 + 4 * ((n * 0.618) % 1)
		local part = plain(Enum.PartType.Ball, Vector3.new(wide, 0.09, 0.5), "white")
		part.Transparency = 0.6
		ripples[n] = { part = part, x = (n * 47) % 150, z = (n * 31) % 130 - 65, n = n }
	end
	for n, cloud in NewLand.clouds() do
		local part = plain(Enum.PartType.Ball, Vector3.new(cloud.size[1], cloud.size[2], cloud.size[3]), "white")
		part.Transparency = 1
		clouds[n] = { part = part, place = Vector3.new(cloud.at[1], cloud.high, cloud.at[2]), n = n }
	end
	tint = Instance.new("ColorCorrectionEffect")
	tint.Parent = Lighting
	sky = Instance.new("Sky") -- no sun, moon or stars before the fourth day
	sky.CelestialBodiesShown = false
	sky.StarCount = 0
	sky.Parent = Lighting
	workspace.Terrain:SetMaterialColor(Enum.Material.Slate, Ui.color("dry"))
	Witness.at = Vector3.new(NewLand.START[1], NewLand.FIRST_SEA + 1.6, NewLand.START[2])
	Witness.start(bounds)
	drawing = RunService.PreRender:Connect(draw)
end

-- Brings the world to a state, through every one before it.
function World.set(state: string, seconds: number)
	if not folder then
		begin()
		if NewLand.order(state) >= NewLand.order("land") then -- coming back part way
			Witness.at = Vector3.new(NewLand.START[1], 11, NewLand.START[2])
		end
	end
	local goal = NewLand.order(state)
	while made < goal do
		made += 1
		become[NewLand.STATES[made]](if made == goal then seconds else 0)
	end
end

-- One evening and morning; or days going round, with no end.
function World.day(seconds: number?)
	if seconds then
		hours, till = 24 / seconds, 24
	else
		hours, till = 24 / 44, nil
	end
end
function World.midday()
	if hours > 0 then -- let this day run on to its middle
		hours, till = 6, (MIDDAY - clock) % 24
	end
end

function World.stop()
	if folder then
		pointer.Enabled = false
		secondDay = nil
		table.clear(shownSince);
		(drawing :: RBXScriptConnection):Disconnect()
		Witness.stop()
		player:SetAttribute("World", nil)
		folder:Destroy()
		folder = nil
		tint:Destroy()
		sky:Destroy()
		for _, name in KEEP do
			(Lighting :: any)[name] = before[name]
		end
		local air = Lighting:FindFirstChildOfClass("Atmosphere")
		if air and before.Density then
			air.Density, air.Color = before.Density, before.Haze
		end
		table.clear(before)
		table.clear(animals)
	end
end

-- Whether there is light yet (GEN 1:3).
function World.dark(): boolean
	return folder ~= nil and made < NewLand.order("light")
end

-- Whether more has been made than a state: going back to the bare land
-- (GEN 2:5) needs the world begun again.
function World.past(state: string): boolean
	return folder ~= nil and made > NewLand.order(state)
end

function World.running(): boolean
	return folder ~= nil
end

return World

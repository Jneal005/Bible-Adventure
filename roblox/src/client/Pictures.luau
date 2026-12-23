--!strict
-- The picture book: something gentle to see while each verse of Genesis 1-3 is
-- read (StoryStage "when" lists, cue "picture"). Each picture fades in, stays a
-- while and fades away, on this player's own screen only. God is never drawn:
-- where he acts there is only light, breath or wind. How each picture looks is
-- Creative reconstruction; what it shows is only what the verse says.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lands = require(Shared:WaitForChild("Lands"))
local NewLand = require(Shared:WaitForChild("NewLand"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Palette = require(Shared:WaitForChild("Palette"))
local Witness = require(script.Parent:WaitForChild("Witness"))

local S = Layout.STUDS_PER_METRE

local Pictures = {}

local holder: Folder? = nil
local made = 0 -- goes up with every clear, so late fades leave new pictures alone

local function folder(): Folder
	local now = holder
	if not now or not now.Parent then
		local new = Instance.new("Folder")
		new.Name = "StoryPictures"
		new.Parent = workspace
		holder = new
		now = new
	end
	return now :: Folder
end

local function color(key: string?): Color3
	return Color3.fromRGB(Palette.rgb(key or "glory"))
end

-- Metres in a land to a place in the world. "y" is a height above the land's
-- middle level instead of above the ground.
function Pictures.point(land: string?, at: { number }, high: number?, y: number?): Vector3
	if land == "newland" then
		local ground = if y then 0 else math.max(NewLand.height(at[1], at[2]), 0)
		return Vector3.new(NewLand.ORIGIN[1] + at[1], ground + (y or 0) + (high or 0), NewLand.ORIGIN[2] + at[2]) * S
	end
	local x, ground, z = Lands.point(land, at)
	return Vector3.new(x, (if y then y else ground) + (high or 0), z) * S
end

local function part(shape: Enum.PartType, size: Vector3, at: CFrame, key: string?, glow: boolean?): Part
	local made = Instance.new("Part")
	if shape == Enum.PartType.Ball and (size.X ~= size.Y or size.Y ~= size.Z) then
		-- a ball is always round, so a long round shape is a block drawn as a sphere
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = made
		shape = Enum.PartType.Block
	end
	made.Shape = shape
	made.Anchored, made.CanCollide, made.CanQuery, made.CanTouch, made.CastShadow = true, false, false, false, false
	made.Size = size * S
	made.CFrame = at
	made.Color = color(key)
	made.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	made.Transparency = 1
	made.Parent = folder()
	return made
end

-- Brings parts in to their own transparency, keeps them, then takes them away.
local function life(parts: { BasePart }, full: { number }, seconds: number, fadeIn: number?)
	local mine = made
	local fade = fadeIn or 1.5
	for i, p in parts do
		TweenService:Create(p, TweenInfo.new(fade), { Transparency = full[i] }):Play()
	end
	task.delay(math.max(seconds - 1.5, fade), function()
		if made ~= mine then
			return
		end
		for _, p in parts do
			if p.Parent then
				TweenService:Create(p, TweenInfo.new(1.5), { Transparency = 1 }):Play()
			end
		end
		task.delay(1.6, function()
			for _, p in parts do
				p:Destroy()
			end
		end)
	end)
end

-- Motes that drift: dust, mist, light, seed. A soft particle cloud.
local function motes(where: Vector3, view: any, seconds: number)
	local anchor = part(Enum.PartType.Block, Vector3.new(view.wide or 3, 0.2, view.wide or 3), CFrame.new(where), nil, false)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(color(view.color or "white"))
	-- Dust and mist are soft puffs; light is small sparkles.
	emitter.Texture = if view.dim or view.soft then "rbxasset://textures/particles/smoke_main.dds" else "rbxasset://textures/particles/sparkles_main.dds"
	emitter.LightEmission = if view.dim then 0 else 0.6
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, (view.mote or (if view.dim or view.soft then 0.35 else 0.15)) * S), NumberSequenceKeypoint.new(1, 0) })
	emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, view.thin or 0.35), NumberSequenceKeypoint.new(1, 1) })
	emitter.Lifetime = NumberRange.new(2.5, 4)
	emitter.Rate = view.rate or 30
	emitter.Speed = NumberRange.new((view.rise or 0.6) * S * 0.5, (view.rise or 0.6) * S)
	emitter.SpreadAngle = Vector2.new(view.spread or 25, view.spread or 25)
	emitter.EmissionDirection = if (view.rise or 0.6) < 0 then Enum.NormalId.Bottom else Enum.NormalId.Top
	emitter.Acceleration = Vector3.new(0, 0, 0)
	emitter.Parent = anchor
	local mine = made
	task.delay(math.max(1, seconds - 3), function()
		emitter.Enabled = false
		task.delay(4.5, function()
			anchor:Destroy()
		end)
	end)
	if made ~= mine then
		anchor:Destroy()
	end
end

-- A soft light, where God's word is at work (never a shape of him).
local function glow(where: Vector3, view: any, seconds: number)
	local size = view.size or 1.4
	local ball = part(Enum.PartType.Ball, Vector3.one * size, CFrame.new(where), view.color, true)
	local halo = part(Enum.PartType.Ball, Vector3.one * size * 2.6, CFrame.new(where), view.color, true)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = color(view.color), size * S * 4, 0
	light.Parent = ball
	TweenService:Create(light, TweenInfo.new(1.5), { Brightness = 1.6 }):Play()
	life({ ball, halo }, { 0.35, 0.88 }, seconds)
	local began = os.clock()
	local beat: RBXScriptConnection
	beat = RunService.Heartbeat:Connect(function()
		if not halo.Parent then
			beat:Disconnect()
			return
		end
		local pulse = 1 + 0.08 * math.sin((os.clock() - began) * 2)
		halo.Size = Vector3.one * size * 2.6 * S * pulse
	end)
end

-- Beams of light coming down onto a place.
local function rays(where: Vector3, view: any, seconds: number)
	local parts, full = {}, {}
	for k = 1, view.count or 5 do
		local a = k * 2.4
		local foot = where + Vector3.new(math.cos(a) * 2, 0, math.sin(a) * 2) * S * (view.wide or 1)
		local long = (view.long or 30) * S
		local beam = part(Enum.PartType.Block, Vector3.new(0.5, 0.5, 1), CFrame.new(foot + Vector3.new(0, long / 2, 0)) * CFrame.Angles(0, a, 0.12), view.color or "flameLight", true)
		beam.Size = Vector3.new(0.5 * S, long, 0.5 * S)
		table.insert(parts, beam)
		table.insert(full, 0.82)
	end
	life(parts, full, seconds, 2.5)
end

-- A ring that spreads out slowly over water or ground.
local function ripple(where: Vector3, view: any, seconds: number)
	local ring = part(Enum.PartType.Cylinder, Vector3.new(0.05, 1, 1), CFrame.new(where) * CFrame.Angles(0, 0, math.rad(90)), view.color or "riverFoam", true)
	local full = (view.wide or 30) * S
	TweenService:Create(ring, TweenInfo.new(seconds, Enum.EasingStyle.Sine), { Size = Vector3.new(0.05 * S, full, full) }):Play()
	life({ ring }, { 0.75 }, seconds, 2)
end

-- Drifting nearer to see something (GEN 1:27), and back again: the eyes go down
-- to it for a short while, then return to the height they were at, so the wide
-- view over the land and the sea is kept for the rest of the day.
local NEAR_FOR = 14 -- seconds spent near before going back
local away: { home: Vector3, began: number, from: Vector3, stop: Vector3, target: Vector3 }? = nil
local drifting: RBXScriptConnection? = nil
local function nearer(target: Vector3, distance: number)
	local here = Witness.at
	local home = if away then away.home else here
	local flat = Vector3.new(home.X - target.X, 0, home.Z - target.Z)
	local stop = target + (if flat.Magnitude > 0.1 then flat.Unit else Vector3.new(0, 0, 1)) * distance + Vector3.new(0, distance * 0.5, 0)
	away = { home = home, began = os.clock(), from = here, stop = stop, target = target }
	if drifting then
		return
	end
	drifting = RunService.Heartbeat:Connect(function()
		local now = away
		if not now or not Witness.running() then
			if drifting then
				drifting:Disconnect()
				drifting = nil
			end
			away = nil
			return
		end
		local since = os.clock() - now.began
		local function ease(t: number): number
			t = math.clamp(t, 0, 1)
			return t * t * (3 - 2 * t)
		end
		if since < 4 then
			Witness.at = now.from:Lerp(now.stop, ease(since / 4))
			Witness.turn(now.target, 0.2)
		elseif since < NEAR_FOR then
			Witness.at = now.stop
		else
			local t = ease((since - NEAR_FOR) / 5)
			Witness.at = now.stop:Lerp(now.home, t)
			if t >= 1 then
				(drifting :: RBXScriptConnection):Disconnect()
				drifting = nil
				away = nil
				local ahead = Vector3.new(now.target.X - now.home.X, 0, now.target.Z - now.home.Z)
				if ahead.Magnitude > 0.1 then -- level again, the sea's edge across the middle
					Witness.turn(now.home + ahead.Unit * 400, 2)
				end
			end
		end
	end)
end

-- A person seen far off as a shape of soft light, the man taller and the woman
-- with long hair (GEN 1:27). Nothing more is drawn: a soft form, a head, arms.
-- They face the eyes that see them; "beside" stands one that far to the right.
local function figure(where: Vector3, view: any, seconds: number)
	local camera = workspace.CurrentCamera.CFrame
	if view.beside then
		local right = Vector3.new(camera.RightVector.X, 0, camera.RightVector.Z)
		if right.Magnitude > 0.01 then
			where += right.Unit * view.beside * S
		end
	end
	local eye = if view.face then Pictures.point(view.land, view.face) else camera.Position
	local turn = CFrame.lookAt(where, Vector3.new(eye.X, where.Y, eye.Z))
	local tall = if view.woman then 1.62 else 1.75
	local key = view.color or "linen"
	local function at(x: number, y: number, z: number): CFrame
		return turn * CFrame.new(x * S, y * S, z * S)
	end
	local parts, full = {}, {}
	local function add(size: Vector3, place: CFrame, see: number)
		table.insert(parts, part(Enum.PartType.Ball, size, place, key, true))
		table.insert(full, see)
	end
	add(Vector3.new(0.44, tall * 0.62, 0.32), at(0, tall * 0.31, 0), 0.32) -- a soft form to the ground
	add(Vector3.new(if view.woman then 0.42 else 0.5, tall * 0.34, 0.3), at(0, tall * 0.66, 0), 0.32)
	add(Vector3.one * 0.25, at(0, tall - 0.14, 0), 0.25)
	for _, side in { -1, 1 } do
		add(Vector3.new(0.11, tall * 0.36, 0.11), at(side * (if view.woman then 0.25 else 0.3), tall * 0.58, 0) * CFrame.Angles(0, 0, side * 0.12), 0.4)
	end
	if view.woman then
		add(Vector3.new(0.3, 0.62, 0.2), at(0, tall - 0.36, 0.08), 0.3) -- long hair
	end
	table.insert(parts, part(Enum.PartType.Ball, Vector3.new(1.3, tall * 1.3, 1.3), at(0, tall * 0.5, 0), "glory", true))
	table.insert(full, 0.9)
	life(parts, full, seconds, view.fade or 3)
end

-- Fig leaves, drifting down (GEN 3:7).
local function leaves(where: Vector3, view: any, seconds: number)
	local parts, full = {}, {}
	for k = 1, view.count or 7 do
		local start = where + Vector3.new(math.cos(k * 1.7) * 1.2, 2.2 + k * 0.15, math.sin(k * 1.7) * 1.2) * S
		local leaf = part(Enum.PartType.Block, Vector3.new(0.34, 0.02, 0.3), CFrame.new(start) * CFrame.Angles(0.3, k, 0.2), "leafLight", false)
		table.insert(parts, leaf)
		table.insert(full, 0)
		TweenService:Create(leaf, TweenInfo.new(seconds, Enum.EasingStyle.Sine), { CFrame = CFrame.new(start - Vector3.new(0, 1.9 * S, 0)) * CFrame.Angles(-0.2, k + 2, -0.3) }):Play()
	end
	life(parts, full, seconds, 1)
end

-- The cherubims and the flaming sword which turned every way (GEN 3:24): tall
-- shapes of light with wide wings, and a turning blade of flame between them.
local function guard(where: Vector3, view: any, seconds: number)
	local face = view.face and Pictures.point(view.land, view.face) or where + Vector3.new(S, 0, 0)
	local turn = CFrame.lookAt(where, Vector3.new(face.X, where.Y, face.Z))
	local parts, full = {}, {}
	for _, side in { -1, 1 } do
		local at = turn * CFrame.new(side * 2.2 * S, 0, 0)
		local body = part(Enum.PartType.Ball, Vector3.new(0.9, 2.6, 0.9), at * CFrame.new(0, 1.5 * S, 0), "white", true)
		local wing = part(Enum.PartType.Block, Vector3.new(2.6, 1.6, 0.05), at * CFrame.new(-side * 0.6 * S, 2.1 * S, 0) * CFrame.Angles(0, 0, side * 0.5), "glory", true)
		table.insert(parts, body)
		table.insert(full, 0.45)
		table.insert(parts, wing)
		table.insert(full, 0.7)
	end
	local blade = part(Enum.PartType.Block, Vector3.new(0.26, 2.4, 0.08), turn * CFrame.new(0, 2.2 * S, 0), "flame", true)
	local fire = Instance.new("Fire")
	fire.Size, fire.Heat, fire.Color, fire.SecondaryColor = 5, 6, color("flame"), color("flameLight")
	fire.Parent = blade
	table.insert(parts, blade)
	table.insert(full, 0.1)
	life(parts, full, seconds, 2)
	local began = os.clock()
	local beat: RBXScriptConnection
	beat = RunService.Heartbeat:Connect(function()
		if not blade.Parent then
			beat:Disconnect()
			return
		end
		local t = os.clock() - began
		blade.CFrame = turn * CFrame.new(0, 2.2 * S, 0) * CFrame.Angles(0, t * 2.2, math.sin(t * 1.3) * 0.6)
	end)
end

local DRAW = {
	glow = glow,
	rays = rays,
	motes = motes,
	ripple = ripple,
	figure = figure,
	leaves = leaves,
	guard = guard,
}
Pictures.KINDS = DRAW

-- One picture: view.picture names the kind; land, at, high and y say where;
-- seconds how long; turn = true also turns the witness's eyes to it.
function Pictures.play(view: any)
	if view.state then -- what has been made changes (World), as a verse's "when" always did
		local World = require(script.Parent:WaitForChild("World")) :: any
		if World.running() then
			World.set(view.state, view.seconds)
		end
		return
	end
	local draw = DRAW[view.picture]
	local where
	if view.near then -- a little way in front of the eyes, wherever they are
		local camera = workspace.CurrentCamera.CFrame
		local ahead = Vector3.new(camera.LookVector.X, 0, camera.LookVector.Z)
		ahead = if ahead.Magnitude > 0.01 then ahead.Unit else Vector3.new(0, 0, -1)
		where = camera.Position + (ahead * view.near + Vector3.new(view.aside or 0, view.high or -0.9, 0)) * S
	else
		where = Pictures.point(view.land, view.at or { 0, 0 }, view.high, view.y)
	end
	local seconds = view.seconds or 9
	if view.turn and Witness.running() then
		local target = where / S - Vector3.new(NewLand.ORIGIN[1], 0, NewLand.ORIGIN[2])
		if view.come then -- the witness drifts nearer for a while, then back up to where it was
			nearer(target, view.come)
		end
		Witness.turn(target, 3)
	end
	if not draw then
		return -- only a turn of the eyes
	end
	if view.also then -- a second figure, as the woman beside the man
		for _, other in view.also do
			local more = table.clone(view)
			more.also = nil
			for key, value in other do
				more[key] = value
			end
			task.delay(other.after or 0, function()
				Pictures.play(more)
			end)
		end
	end
	draw(where, view, seconds)
end

-- Everything on show goes, as a new scene begins.
function Pictures.clear()
	made += 1
	away = nil -- a new scene puts the eyes where it wants them
	local now = holder
	if now then
		now:Destroy()
		holder = nil
	end
end

return Pictures

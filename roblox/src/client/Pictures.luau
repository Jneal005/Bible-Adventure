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
	emitter.LightEmission = if view.color == "dust" or view.dim then 0 else 0.6
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, (view.mote or 0.25) * S), NumberSequenceKeypoint.new(1, 0) })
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

-- A person seen far off as a shape of soft light, the man taller and the woman
-- with long hair (GEN 1:27, 2:7, 2:22). Nothing more is drawn.
local function figure(where: Vector3, view: any, seconds: number)
	local face = view.face and Pictures.point(view.land, view.face) or where + Vector3.new(0, 0, -S)
	local turn = CFrame.lookAt(where, Vector3.new(face.X, where.Y, face.Z))
	local tall = if view.woman then 1.62 else 1.75
	local key = view.color or "linen"
	local body = part(Enum.PartType.Cylinder, Vector3.new(tall * 0.62, 0.42, 0.42), turn * CFrame.new(0, tall * 0.42 * S, 0) * CFrame.Angles(0, 0, math.rad(90)), key, true)
	local head = part(Enum.PartType.Ball, Vector3.one * 0.26, turn * CFrame.new(0, (tall - 0.13) * S, 0), key, true)
	local parts, full = { body, head }, { 0.3, 0.3 }
	if view.woman then
		local hair = part(Enum.PartType.Block, Vector3.new(0.34, 0.55, 0.12), turn * CFrame.new(0, (tall - 0.35) * S, 0.12 * S), key, true)
		table.insert(parts, hair)
		table.insert(full, 0.4)
	end
	local halo = part(Enum.PartType.Ball, Vector3.new(1.4, tall * 1.4, 1.4), turn * CFrame.new(0, tall * 0.55 * S, 0), "glory", true)
	table.insert(parts, halo)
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
	local blade = part(Enum.PartType.Block, Vector3.new(0.14, 1.7, 0.05), turn * CFrame.new(0, 1.6 * S, 0), "flame", true)
	local fire = Instance.new("Fire")
	fire.Size, fire.Heat, fire.Color, fire.SecondaryColor = 3, 4, color("flame"), color("flameLight")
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
		blade.CFrame = turn * CFrame.new(0, 1.6 * S, 0) * CFrame.Angles(0, t * 2.2, math.sin(t * 1.3) * 0.6)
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
		Witness.turn(where / S - Vector3.new(NewLand.ORIGIN[1], 0, NewLand.ORIGIN[2]), 3)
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
	local now = holder
	if now then
		now:Destroy()
		holder = nil
	end
end

return Pictures

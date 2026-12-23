--!strict
-- Draws the great companies of shared/Crowd on this player's own screen. Those
-- near move on every frame, and those far off take turns. If the screen grows
-- slow, the last of them are left out.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crowd = require(Shared:WaitForChild("Crowd"))
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Palette = require(Shared:WaitForChild("Palette"))

local S = Layout.STUDS_PER_METRE
local NEAR, FAR = 22 * S, 70 * S
local LIGHTS = 6 -- torches that truly give light
local GATHER = 5 -- seconds to walk from where they stood to their new places
local AWAY = CFrame.new(0, -400, 0)
local FLAT = Vector3.new(1, 0, 1)

type Figure = {
	member: Crowd.Member,
	parts: { { part: Part, base: CFrame, joint: string?, small: boolean } },
	at: Vector3?, -- metres in the land; nothing while they are out of it
	from: Vector3?,
	yaw: number,
	plain: boolean,
	aside: boolean,
	stride: number,
	drawn: number,
	out: boolean,
}
type Company = { shift: number?, view: any, figures: { Figure }, model: Model, rows: number, began: number, act: string, acted: number }

local Crowds = {}
local companies: { [string]: Company } = {}
local drawing: RBXScriptConnection? = nil
local frame, slow, thin = 0, 0, 1 -- "thin" is the share of each company that is shown

local function build(member: Crowd.Member, model: Model, torches: { n: number }): Figure
	local figure: Figure = { member = member, parts = {}, yaw = 0, plain = false, aside = false, stride = member.phase, drawn = 0, out = true }
	for _, it in member.shapes do
		local part = Instance.new("Part")
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
		part.CastShadow = it.size[1] > 0.4
		part.Material = Enum.Material.SmoothPlastic
		part.Color = Color3.fromRGB(Palette.rgb(it.color))
		local size = it.size
		local base = CFrame.new(Vector3.new(it.at[1], it.at[2], it.at[3]) * S * member.tall)
		if it.shape == "Cylinder" then -- Roblox's run along X
			part.Shape = Enum.PartType.Cylinder
			part.Size = Vector3.new(size[2], size[1], size[3]) * S * member.tall
			base *= CFrame.Angles(0, 0, math.pi / 2)
		elseif it.shape == "Wheel" then -- along X already
			part.Shape = Enum.PartType.Cylinder
			part.Size = Vector3.new(size[1], size[2], size[3]) * S
		else
			part.Shape = if it.shape == "Ball" then Enum.PartType.Ball else Enum.PartType.Block
			part.Size = Vector3.new(size[1], size[2], size[3]) * S * member.tall
		end
		if it.color == "flameLight" then
			part.Material, part.CastShadow = Enum.Material.Neon, false
			torches.n += 1
			if torches.n % 4 == 1 and torches.n < LIGHTS * 4 then
				local light = Instance.new("PointLight")
				light.Color, light.Range, light.Brightness, light.Shadows = part.Color, 9 * S, 1, false
				light.Parent = part
			end
		end
		part.CFrame = AWAY
		part.Parent = model
		table.insert(figure.parts, { part = part, base = base, joint = it.joint, small = it.small == true })
	end
	return figure
end

local parts: { BasePart }, frames: { CFrame } = {}, {}

-- Where they belong now, and the way they face there.
local function belongs(company: Company, member: Crowd.Member, now: number): (number?, number, number, number)
	local view = company.view
	if view.path then
		return Crowd.place(member, view.path, math.max(0, now - company.began) * (view.pace or 1.2), view.loop, company.rows)
	end
	local x, z = view.at[1] + member.spot[1] + (company.shift or 0), view.at[2] + member.spot[2]
	local face = view.face or view.at
	return x, z, face[1] - x, face[2] - z
end

local function draw(company: Company, figure: Figure, n: number, now: number, camera: Vector3)
	local member = figure.member
	local it = Lands.ALL[company.view.land]
	local x, z, dx, dz = belongs(company, member, now)
	if not x or n > #company.figures * thin then
		if not figure.out then
			figure.out, figure.at = true, nil
			for _, one in figure.parts do
				table.insert(parts, one.part)
				table.insert(frames, AWAY)
			end
		end
		return
	end
	local from = figure.from
	if from then -- still coming from where they stood
		local t = math.min(1, (now - company.began) / GATHER)
		x, z = from.X + (x - from.X) * t, from.Z + (z - from.Z) * t
		if t >= 1 then
			figure.from = nil
		end
	end
	local at = Vector3.new(x :: number, it.height(x :: number, z), z)
	local gone = now - figure.drawn
	local step = if figure.at then (at - figure.at) * FLAT else Vector3.zero
	local walking = step.Magnitude > 0.15 * gone and gone < 1
	local want = if walking then math.atan2(step.X, step.Z) elseif dx * dx + dz * dz > 0.01 then math.atan2(dx, dz) else figure.yaw
	local turn = (want - figure.yaw + math.pi) % (math.pi * 2) - math.pi
	figure.yaw += turn * (if figure.out then 1 else math.min(1, gone * 5))
	figure.at, figure.drawn, figure.out = at, now, false
	if walking then
		figure.stride += step.Magnitude * 4.6 / member.tall
	end

	local person = member.kind == "person" or member.kind == "child"
	local swing = if walking then 0.5 * math.sin(figure.stride) else 0.04 * math.sin(now * 1.3 + member.phase)
	local rise = if walking then 0.03 * math.abs(math.cos(figure.stride)) else 0
	local lean, lift, roll, clap = 0, 0, 0, false
	local since = now - company.acted - member.phase * 0.08
	if person and company.act == "bow" then -- down on the knees, the face to the ground
		local t = math.clamp(since / 1.4, 0, 1)
		t = t * t * (3 - 2 * t)
		lean, rise = 1.1 * t, -0.42 * t * member.tall
	elseif person and company.act == "shout" then
		lift = math.clamp(since * 3, 0, 1)
		rise += 0.1 * lift * math.abs(math.sin(now * 5 + member.phase))
	end
	if person and (company.act == "sing" or company.act == "dance") and not walking then
		clap = true
		roll = 0.07 * math.sin(now * 3.5 + member.phase * 0.2)
		if company.act == "dance" then
			rise += 0.14 * math.abs(math.sin(now * 3.5 + member.phase * 0.2))
			figure.yaw += gone * 1.2 * (if member.phase > math.pi then 1 else -1)
		end
	elseif person and company.act == "fight" then -- shoving and thrusting; nobody falls
		lean = 0.16 + 0.16 * math.sin(now * 4 + member.phase)
	elseif member.kind == "chariot" and company.act == "halt" then -- EXO 14:25
		roll = if member.phase > math.pi then 0.24 else -0.24
	end
	local root = CFrame.new((at + Vector3.new(it.ORIGIN[1], rise, it.ORIGIN[2])) * S) * CFrame.Angles(0, figure.yaw, 0)
	if roll ~= 0 then
		root *= CFrame.Angles(0, 0, roll)
	end
	if lean > 0 then
		root *= CFrame.new(0, 0.4 * S, 0) * CFrame.Angles(lean, 0, 0) * CFrame.new(0, -0.4 * S, 0)
	end
	local function joint(high: number, angle: number): CFrame
		local up = high * member.tall * S
		return root * CFrame.new(0, up, 0) * CFrame.Angles(angle, 0, 0) * CFrame.new(0, -up, 0)
	end
	local leg = if person then Crowd.LEG elseif member.kind == "chariot" then 0.8 else 0.5
	local raised = -2.7 * lift + 0.2 * lift * math.sin(now * 9 + member.phase)
	local where: { [string]: CFrame } = { legA = joint(leg, swing), legB = joint(leg, -swing) }
	if person then
		where.armA = joint(Crowd.ARM, if lift > 0 then raised else -swing)
		where.armB = joint(Crowd.ARM, if lift > 0 then raised else swing)
		if company.act == "fight" then
			where.armA = joint(Crowd.ARM, -0.9 + 0.5 * math.sin(now * 5 + member.phase))
			where.armB = joint(Crowd.ARM, -0.7 + 0.5 * math.sin(now * 4 + member.phase))
		end
		if clap then
			local beat = 0.3 * math.sin(now * 7 + member.phase * 0.2)
			where.armA, where.armB = joint(Crowd.ARM, -1.5 + beat), joint(Crowd.ARM, -1.5 - beat)
		end
		where.armUp = joint(Crowd.ARM, -2.5 + 0.05 * math.sin(now * 2 + member.phase))
	end
	local away = root.Position - camera
	local aside = false -- the eye is inside them, or they stand between it and the player
	if away.Magnitude < 8 * S and math.abs(away.Y) < 2.6 * S then
		local mine = Players.LocalPlayer.Character
		local me = mine and mine:FindFirstChild("HumanoidRootPart") :: BasePart?
		local line = (if me then me.Position - camera else Vector3.zero) * Vector3.new(1, 0, 1)
		local t = math.clamp((away * Vector3.new(1, 0, 1)):Dot(line) / math.max(line:Dot(line), 0.01), 0, 0.85)
		aside = ((away - line * t) * Vector3.new(1, 0, 1)).Magnitude < (if t < 0.5 then 1 else 0.7) * S
	end
	if aside ~= figure.aside then
		figure.aside = aside
		for _, one in figure.parts do
			one.part.LocalTransparencyModifier = if aside then 1 else 0
		end
	end
	local plain = away.Magnitude > FAR
	if plain ~= figure.plain then
		figure.plain = plain
		for _, one in figure.parts do
			if one.small then
				one.part.Transparency = if plain then 1 else 0
			end
		end
	end
	for _, one in figure.parts do
		table.insert(parts, one.part)
		table.insert(frames, (if one.joint then where[one.joint] else root) * one.base)
	end
end

local function every(dt: number)
	frame += 1
	slow += (dt - slow) * 0.02
	if slow > 1 / 27 and thin > 0.4 and frame > 240 then -- too much for this machine
		thin, frame = thin - 0.2, 0
	end
	table.clear(parts)
	table.clear(frames)
	local now, camera = os.clock(), workspace.CurrentCamera.CFrame.Position
	for _, company in companies do
		local origin = Lands.ALL[company.view.land].ORIGIN
		for n, figure in company.figures do
			local turns = 4
			if figure.at then
				local far = ((figure.at + Vector3.new(origin[1], 0, origin[2])) * S - camera).Magnitude
				turns = if far < NEAR then 1 elseif far < FAR then 2 else 5
			end
			if (frame + n) % turns == 0 then
				draw(company, figure, n, now, camera)
			end
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function drop(id: string)
	local company = companies[id]
	if company then
		companies[id] = nil
		company.model:Destroy()
	end
	if drawing and next(companies) == nil then
		drawing:Disconnect()
		drawing = nil
	end
end

local function come(view: any): Company
	local model = Instance.new("Model")
	model.Name = "Crowd_" .. view.id
	local company: Company = { view = view, figures = {}, model = model, rows = 0, began = os.clock() - (view.begun or 0), act = "stand", acted = 0 }
	local torches = { n = 0 }
	for i, member in Crowd.members(view) do
		company.figures[i] = build(member, model, torches)
		company.rows = math.max(company.rows, member.row + 1)
	end
	model.Parent = workspace
	companies[view.id] = company
	if not drawing then
		frame, slow = 0, 0
		drawing = RunService.PreRender:Connect(every)
	end
	return company
end

-- A company comes ("count"), is given somewhere new to stand or walk, is told to
-- bow, shout or stand, or is gone.
function Crowds.tell(view: any)
	local company = companies[view.id]
	if view.act == "gone" then
		drop(view.id)
		return
	elseif not company then
		if not view.count then
			return -- they were never here: there is nobody to tell
		end
		company = come(view)
	elseif view.at or view.path then
		for _, figure in company.figures do
			figure.from = figure.at
		end
		local old = company.view
		company.view = { id = old.id, land = old.land, at = view.at, path = view.path, face = view.face, pace = view.pace or old.pace, loop = view.loop }
		company.began, company.act = os.clock(), "stand"
	end
	if view.act then
		company.act, company.acted = view.act, os.clock()
	end
end

-- A line of battle is pushed along the valley: so many metres east.
function Crowds.push(id: string, metres: number)
	local company = companies[id]
	if company then
		company.shift = metres
	end
end

-- Exactly these, as a scene begins.
function Crowds.set(list: { any })
	for id in table.clone(companies) do
		drop(id)
	end
	thin = 1
	for _, view in list do
		Crowds.tell(view)
	end
end

return Crowds

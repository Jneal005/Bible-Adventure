--!strict
-- Draws the sea of shared/Sea on this player's own screen: whole, opening, as two
-- walls with fish in them, and whole again.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Palette = require(Shared:WaitForChild("Palette"))
local Rules = require(Shared:WaitForChild("Sea"))

local S = Layout.STUDS_PER_METRE
local FAR = 190 -- how far it goes on to north and south
local FISH = { "flameGlow", "turquoise", "red", "yellow", "snow", "indigoLight" }
local WHOLE = Color3.fromRGB(Palette.rgb("sea"))
local CLEAR = Color3.fromRGB(Palette.rgb("water"))
local Sea = {}

type Reach = { side: number, x: number, sheet: Part, body: Part, back: Part, far: Part }
type Foam = { part: Part, reach: Reach, dx: number, out: number, seed: number, size: number }
type Fish = { body: Part, tail: Part, reach: Reach, y: number, seed: number }

local model: Model? = nil
local drawing: RBXScriptConnection? = nil
local reaches: { Reach }, foams: { Foam }, shoal: { Fish } = {}, {}, {}
local open, from, to, began, seconds = 0, 0, 0, 0, 0
local origin = { 0, 0 }

local function block(color: string, into: Instance, round: boolean?): Part
	local part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Color3.fromRGB(Palette.rgb(color))
	if round then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	part.Parent = into
	return part
end

-- A slab of water from "near" to "near + deep" metres out from the middle.
local function slab(part: Part, reach: Reach, turn: number, near: number, deep: number, top: number)
	local long = (Rules.TO - Rules.FROM) / Rules.STEPS / math.cos(turn) + 0.6
	local low = Rules.BED - 0.8
	part.Size = Vector3.new(long, top - low, deep) * S
	local middle = CFrame.new(Vector3.new(origin[1] + reach.x, (top + low) / 2, origin[2] + Rules.mid(reach.x)) * S)
	part.CFrame = middle * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, reach.side * (near + deep / 2) * S)
end

local function bend(x: number): number
	return -math.atan((Rules.mid(x + 1) - Rules.mid(x - 1)) / 2)
end

local function shape()
	for _, reach in reaches do
		local half, top = Rules.section(reach.x, open)
		local share, turn = Rules.share(reach.x, open), bend(reach.x)
		slab(reach.sheet, reach, turn, half, 2.4, top)
		slab(reach.body, reach, turn, half + 2.3, 8, top - 0.12)
		slab(reach.back, reach, turn, half + 10, 9, Rules.LEVEL - 0.02 + (top - Rules.LEVEL) * 0.5)
		if share < 0.02 then -- whole: one smooth sheet, with no seams
			slab(reach.far, reach, 0, -0.4, FAR, Rules.LEVEL + 0.06)
		else
			slab(reach.far, reach, 0, half + 4, FAR, Rules.LEVEL - 0.05)
		end
		reach.sheet.Transparency = 0.5 * share
		reach.sheet.Color = WHOLE:Lerp(CLEAR, share)
		reach.sheet.CanCollide = share > 0.4
		reach.body.CanCollide = share > 0.4
	end
end

local function every()
	local t = os.clock()
	if seconds > 0 then
		local done = math.min(1, (t - began) / seconds)
		open = from + (to - from) * done
		if done >= 1 then
			seconds = 0
		end
		shape()
	end
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	for _, foam in foams do
		local reach = foam.reach
		local x = reach.x + foam.dx
		local half, top = Rules.section(x, open)
		if Rules.share(x, open) < 0.02 then -- whole: nothing shows where the way will be
			top = Rules.BED - 2
		end
		local rush = if seconds > 0 then 0.5 else 0.12
		local z = Rules.mid(x) + reach.side * (half + foam.out)
		table.insert(parts, foam.part)
		table.insert(frames, CFrame.new(Vector3.new(origin[1] + x, top - 0.1 + rush * math.sin(t * (1.6 + rush * 4) + foam.seed), origin[2] + z) * S))
	end
	for _, fish in shoal do
		local reach = fish.reach
		local share = Rules.share(reach.x, open)
		local way = t * 0.35 + fish.seed
		local x = math.clamp(reach.x + 2.6 * math.sin(way), Rules.FROM + 4, Rules.TO - 4)
		local half = Rules.section(x, open)
		local ahead = if math.cos(way) > 0 then 1 else -1
		local y = if share > 0.9 then fish.y + 0.2 * math.sin(t + fish.seed) else -30
		local at = CFrame.new(Vector3.new(origin[1] + x, y, origin[2] + Rules.mid(x) + reach.side * (half + 1)) * S)
			* CFrame.Angles(0, bend(x) + (if ahead > 0 then 0 else math.pi) + 0.16 * math.sin(t * 5 + fish.seed), 0)
		table.insert(parts, fish.body)
		table.insert(frames, at)
		table.insert(parts, fish.tail)
		table.insert(frames, at * CFrame.new(-0.42 * S, 0, 0) * CFrame.Angles(0, 0.5 * math.sin(t * 7 + fish.seed), 0))
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function raise(land: string)
	origin = Lands.ALL[land].ORIGIN
	local made = Instance.new("Model")
	made.Name = "Sea"
	for i = 0, Rules.STEPS - 1 do
		for _, side in { -1, 1 } do
			local reach: Reach = {
				side = side, x = Rules.FROM + (Rules.TO - Rules.FROM) * (i + 0.5) / Rules.STEPS,
				sheet = block("water", made), body = block("sea", made), back = block("sea", made), far = block("sea", made),
			}
			table.insert(reaches, reach)
			for k = 0, 4 do
				local size = 1 + 0.5 * math.sin(i * 3.1 + k * 1.9 + side)
				local foam = block(if k % 2 == 0 then "snow" else "white", made, true)
				foam.Size = Vector3.new(1.9, 0.6, 1.2) * size * S
				table.insert(foams, { part = foam, reach = reach, dx = -2.4 + k * 1.2, out = 0.3 + k % 2 * 1.3, seed = i * 1.7 + k * 2.1, size = size })
			end
			local n = i * 2 + (side + 1) / 2
			local body, tail = block(FISH[n % #FISH + 1], made, true), block(FISH[(n + 1) % #FISH + 1], made, true)
			local big = 0.8 + 0.5 * math.sin(n * 2.3) ^ 2
			local y = 0.4 + 4.4 * ((n * 0.618) % 1)
			if i == 11 and side == 1 then -- the one by the spot "seafish"
				big, y = 1.6, -0.9
				body.Color, tail.Color = Color3.fromRGB(Palette.rgb("flameGlow")), Color3.fromRGB(Palette.rgb("yellow"))
			end
			body.Size, tail.Size = Vector3.new(0.9, 0.46, 0.22) * big * S, Vector3.new(0.34, 0.5, 0.08) * big * S
			table.insert(shoal, { body = body, tail = tail, reach = reach, y = y, seed = n * 1.9 })
		end
	end
	model = made
	shape()
	made.Parent = workspace
	drawing = RunService.PreRender:Connect(every)
end

-- { land, open (0 to 1), seconds }. Nothing at all takes the sea away.
function Sea.set(view: any?)
	if not view then
		if drawing then
			drawing:Disconnect()
			drawing = nil
		end
		if model then
			model:Destroy()
			model = nil
		end
		table.clear(reaches)
		table.clear(foams)
		table.clear(shoal)
		open, seconds = 0, 0
		return
	end
	if not model then
		open = if view.seconds then 1 - view.open else view.open
		raise(view.land)
	end
	from, to, began, seconds = open, view.open, os.clock(), view.seconds or 0
	if seconds == 0 then
		open = to
		shape()
	end
end

return Sea

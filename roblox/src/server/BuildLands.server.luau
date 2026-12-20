--!strict
-- Builds the newer lands (Lands.built) when the game starts, one after another.
-- What comes and goes in a story waits in ReplicatedStorage.Sets; each player's
-- own screen brings it on (Sets.client side).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Palette = require(Shared:WaitForChild("Palette"))
local Shapes = require(Shared:WaitForChild("Shapes"))
local assemble = require(script.Parent:WaitForChild("Assemble"))
local fillGround = require(script.Parent:WaitForChild("FillGround"))

local S = Layout.STUDS_PER_METRE

local GLOWS = { Fire = 14, Lamp = 12, Kiln = 16 } -- how far each throws light, in metres
-- Unseen boxes that swarms, hail and fire come from (Plagues).
local FROM_AIR = {
	Swarm = { rate = 260, size = 0.34, life = 2.4, speed = 9, spread = 180 },
	Locusts = { rate = 500, size = 1.1, life = 4, speed = 14, spread = 180 },
	Dust = { rate = 14, size = 8, life = 3.5, speed = 3, spread = 180, clear = 0.72 },
	Spray = { rate = 110, size = 0.45, life = 1.5, speed = 60, spread = 8, clear = 0.3, side = Enum.NormalId.Left },
	Hailfall = { rate = 420, size = 0.55, life = 1.1, speed = 70, spread = 4, bright = 0.4 },
	Firefall = { rate = 150, size = 2.4, life = 1.1, speed = 70, spread = 6, bright = 1 },
}
local function finish(model: Instance)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local glow = GLOWS[part.Name]
			local air = FROM_AIR[part.Name]
			if air then
				part.Transparency, part.CanCollide, part.CastShadow = 1, false, false
				local emitter = Instance.new("ParticleEmitter")
				emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
				emitter.Color = ColorSequence.new(part.Color)
				emitter.Rate, emitter.Speed, emitter.Lifetime = air.rate, NumberRange.new(air.speed * 0.6, air.speed), NumberRange.new(air.life)
				emitter.Size, emitter.Transparency = NumberSequence.new(air.size), NumberSequence.new(air.clear or 0)
				emitter.SpreadAngle = Vector2.new(air.spread, air.spread)
				emitter.EmissionDirection = air.side or Enum.NormalId.Bottom
				emitter.LightEmission, emitter.LightInfluence = air.bright or 0, if air.bright then 0 else 1
				emitter.Parent = part
			elseif glow then
				part.Material, part.CastShadow = Enum.Material.SmoothPlastic, false
				if part:GetAttribute("Light") == nil and not (part.Parent :: Instance):FindFirstChild("Glow") then
					local light = Instance.new("PointLight")
					light.Color = if part.Name == "Lamp" then Color3.fromRGB(255, 244, 228) else Color3.fromRGB(Palette.rgb("flameLight"))
					light.Range, light.Brightness, light.Shadows = glow * S, if part.Name == "Lamp" then 0.5 else 0.9, false
					light.Parent = part
					local mark = Instance.new("BoolValue") -- one light for each group of flames
					mark.Name = "Glow"
					mark.Parent = part.Parent
				end
			elseif string.find(part.Name, "^Haze") then
				part.Material, part.Transparency, part.CastShadow = Enum.Material.SmoothPlastic, 0.55, false
			elseif part.Name == "Cloud" then
				part.Material, part.CastShadow = Enum.Material.SmoothPlastic, false
			elseif string.find(part.Name, "^Flame") then
				part.Material, part.Transparency, part.CastShadow = Enum.Material.Neon, 0.12, false
			elseif part.Name == "Halo" then
				part.Material, part.Transparency, part.CastShadow = Enum.Material.Neon, 0.88, false
			elseif part.Name == "Glory" then
				part.Material, part.Transparency, part.CastShadow = Enum.Material.Neon, 0.15, false
			elseif string.find(part.Name, "^Bow") then
				part.Material, part.Transparency, part.CastShadow = Enum.Material.Neon, 0.6, false
			elseif part.Name == "Ladder" then
				-- Roblox climbs its own lattice parts, so one stands unseen in the drawn ladder.
				local climb = Instance.new("TrussPart")
				climb.Name = "Climb"
				climb.Anchored, climb.Transparency = true, 1
				climb.Size = Vector3.new(2, math.max(2, math.round(part.Size.Y / 2) * 2), 2)
				climb.CFrame = part.CFrame
				climb.Parent = part.Parent
				part:Destroy()
			end
		end
	end
end

local sets = Instance.new("Folder")
sets.Name = "Sets"
for _, it in Lands.built() do
	for name, set in it.land.SETS do
		local x, y, z = Lands.point(it.name, set.at)
		local kit = Shapes()
		kit.start(name, x, z, set.turned, y)
		set.draw(kit)
		local model = Instance.new("Model")
		model.Name = it.name .. "_" .. name
		assemble(kit.specs, model, model)
		finish(model)
		model.Parent = sets
	end
	task.wait()
end
sets.Parent = ReplicatedStorage

for _, it in Lands.built() do
	local land = it.land
	if land.GROUND then
		fillGround(land.ORIGIN, land.GROUND, land.height, function(x, z, height)
			return (Enum.Material :: any)[land.kind(x, z, height)]
		end, land.WATER == true, nil, land.BLOCKS)
	end
	local area, barriers = Instance.new("Model"), Instance.new("Model")
	area.Name, barriers.Name = land.NAME, land.NAME .. "Barriers"
	assemble(land.build(), area, barriers)
	finish(area)
	for _, part in area:GetDescendants() do
		if part:IsA("BasePart") and string.find(part.Name, "^After_") then
			part.Transparency = 1 -- each player's own screen shows what they have done
		end
	end
	barriers.Parent = workspace
	area.Parent = workspace
end

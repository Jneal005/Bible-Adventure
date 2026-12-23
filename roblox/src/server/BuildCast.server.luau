--!strict
-- Makes the animals and people a story brings on, kept out of sight in
-- ReplicatedStorage. Each player's own screen copies and moves them (Cast), so
-- one player's story never gets in the way of another's.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Animals"))
local Burdens = require(Shared:WaitForChild("Burdens"))
local Folk = require(Shared:WaitForChild("Folk"))
local Naming = require(Shared:WaitForChild("Naming"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local NewLand = require(Shared:WaitForChild("NewLand"))
local Serpent = require(Shared:WaitForChild("Serpent"))
local Shapes = require(Shared:WaitForChild("Shapes"))
local Woman = require(Shared:WaitForChild("Woman"))
local assemble = require(script.Parent:WaitForChild("Assemble"))

local S = Layout.STUDS_PER_METRE
local SHADOW = 0.45 -- metres

local cast = Instance.new("Folder")
cast.Name = "Cast"

local made = 0
local function make(name: string, draw: (any) -> (), where: Instance?): Model
	made += 1
	if made % 12 == 0 then
		task.wait() -- a breath now and then, or a busy server stops the script halfway
	end
	local kit = Shapes()
	draw(kit)
	local built, model = Instance.new("Model"), Instance.new("Model")
	model.Name = name
	assemble(kit.specs, built, built)
	for _, part in built:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
			-- Shadows of things that move are drawn anew each frame: the body and
			-- the head make the shape, and the rest cannot be told apart.
			part.CastShadow = part.CastShadow and math.max(part.Size.X, part.Size.Y, part.Size.Z) > SHADOW * S
			if part.Name == "Glory" then
				part.Material, part.Transparency, part.CastShadow = Enum.Material.Neon, 0.25, false
			end
			part.Parent = model
		end
	end
	built:Destroy()
	model.Parent = where or cast
	return model
end

for i, creature in Naming.CREATURES do
	make(creature.kind, function(kit)
		Animals.drawOne(kit, creature.kind, 0, 0, 0, i)
	end)
end
for name, draw in {
	Woman = Woman.draw,
	WomanHand = Woman.hand,
	Eve = Woman.clothed,
	SerpentTree = Serpent.tree,
	SerpentBush = Serpent.bush,
	SerpentBelly = Serpent.belly,
	Whale = NewLand.drawWhale,
	Fish = NewLand.drawFish,
	Lizard = NewLand.drawLizard,
	SeaTurtle = NewLand.drawTurtle,
	Crab = NewLand.drawCrab,
} do
	make(name, function(kit)
		kit.start(name, 0, 0)
		draw(kit)
	end)
end
local others = table.clone(Animals.STORY)
table.insert(others, "flying")
for _, kind in others do
	make(kind, function(kit)
		Animals.drawOne(kit, kind, 0, 0, 0, 1)
	end)
end
for who in Folk.WHO do
	make(who, function(kit)
		kit.start(who, 0, 0)
		Folk.draw(kit, who)
	end)
end
for item, draw in Burdens.draw do
	make("Carry_" .. item, function(kit)
		kit.start(item, 0, 0)
		draw(kit)
	end)
end
cast.Parent = ReplicatedStorage

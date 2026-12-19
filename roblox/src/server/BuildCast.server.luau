--!strict
-- Makes the animals and people a story brings on, kept out of sight in
-- ReplicatedStorage. Each player's own screen copies and moves them (Cast), so
-- one player's story never gets in the way of another's.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Animals"))
local Naming = require(Shared:WaitForChild("Naming"))
local Shapes = require(Shared:WaitForChild("Shapes"))
local Woman = require(Shared:WaitForChild("Woman"))
local assemble = require(script.Parent:WaitForChild("Assemble"))

local cast = Instance.new("Folder")
cast.Name = "Cast"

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

for i, creature in Naming.CREATURES do
	make(creature.kind, function(kit)
		Animals.drawOne(kit, creature.kind, 0, 0, 0, i)
	end)
end
make("Woman", function(kit)
	kit.start("Woman", 0, 0)
	Woman.draw(kit)
end)
cast.Parent = ReplicatedStorage

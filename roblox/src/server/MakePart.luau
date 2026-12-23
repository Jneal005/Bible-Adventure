--!strict
-- Makes one plain part from shape data: size and place in metres, colour by
-- palette name, and one of Roblox's own surfaces when "painted" is set.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Palette = require(Shared:WaitForChild("Palette"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Materials = require(Shared:WaitForChild("Materials"))

local S = Layout.STUDS_PER_METRE

return function(shape: string, size: { number }, at: { number }, color: string, axis: { number }?, painted: boolean?): Part
	local part = Instance.new("Part")
	part.Color = Color3.fromRGB(Palette.rgb(color))
	part.Material = if painted and Materials[color] then (Enum.Material :: any)[Materials[color]] else Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	local w, h, d = size[1] * S, size[2] * S, size[3] * S
	local pos = Vector3.new(at[1], at[2], at[3]) * S
	local along = if axis then Vector3.new(axis[1], axis[2], axis[3]) else Vector3.yAxis
	if shape == "Cylinder" then
		-- Roblox cylinders run along X; turn that to the way they should run.
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(h, w, d)
		local side = if math.abs(along.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis
		part.CFrame = CFrame.fromMatrix(pos, along, side:Cross(along).Unit)
	elseif shape == "Corner" then
		-- One quarter of a pyramid; the axis points from its middle to the top.
		part.Shape = Enum.PartType.CornerWedge
		part.Size = Vector3.new(w, h, d)
		part.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.atan2(along.X, along.Z) - math.atan2(1, -1), 0)
	else
		part.Size = Vector3.new(w, h, d)
		part.CFrame = if axis then CFrame.fromMatrix(pos, along:Cross(Vector3.zAxis).Unit, along) else CFrame.new(pos)
		if shape == "Ball" then
			-- A squashed sphere: Ball parts must be round, so use a sphere mesh instead.
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		end
	end
	return part
end

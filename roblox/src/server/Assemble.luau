--!strict
-- Turns part specs (metres, see Shapes) into Parts inside a model, with one
-- cartoon outline per group.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Palette = require(Shared:WaitForChild("Palette"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local StyleSample = require(Shared:WaitForChild("StyleSample"))
local makePart = require(script.Parent:WaitForChild("MakePart"))

local S = Layout.STUDS_PER_METRE

-- Parts marked "hidden" go in "barriers", which is never outlined.
return function(specs: { any }, area: Model, barriers: Model)
	-- Thin warm-brown cartoon outline, one Highlight per group. A Highlight only
	-- outlines the silhouette of what it covers, so one for the whole area would
	-- leave objects with no edge against the ground.
	local groups: { [string]: Model } = {}
	local function outlined(groupName: string): Model
		local group = groups[groupName]
		if not group then
			group = Instance.new("Model")
			group.Name = groupName
			group.Parent = area
			groups[groupName] = group
			if groupName == StyleSample.SOFT or groupName == "Plain" then -- far ground would show its cut edge
				return group
			end
			local outline = Instance.new("Highlight")
			outline.FillTransparency = 1
			outline.OutlineColor = Color3.fromRGB(Palette.rgb("outline"))
			outline.DepthMode = Enum.HighlightDepthMode.Occluded
			outline.Parent = group
		end
		return group
	end

	for _, spec in specs do
		local part = makePart(spec.shape, spec.size, spec.position, spec.color, spec.axis, true)
		part.Name = spec.name
		part.Anchored = true
		part.CanCollide = spec.collide
		if spec.tiltX then
			part.CFrame *= CFrame.Angles(spec.tiltX, 0, 0)
		end
		if spec.move then
			part:SetAttribute("Move", spec.move)
			part:SetAttribute("Person", spec.person)
			part:SetAttribute("Animal", spec.animal)
			part.CanQuery, part.CanTouch = false, false -- cheaper to move
			if spec.pivot then
				part:SetAttribute("Pivot", Vector3.new(spec.pivot[1], spec.pivot[2], spec.pivot[3]) * S)
			end
		end
		-- Shadows are redrawn whenever something casting one moves, and tiny shadows
		-- cannot be seen, so leaves, grass and small details cast none.
		local widest = math.max(spec.size[1], spec.size[2], spec.size[3])
		if spec.move == "leaves" or spec.move == "grass" or widest < 0.35 then
			part.CastShadow = false
		end
		if spec.hidden or spec.ghost then
			part.Transparency = 1
			part.CastShadow = false
		end
		part.Parent = if spec.hidden then barriers else outlined(spec.group or Layout.outlineGroup(spec.name))
	end
end

--!strict
-- Great fires that a story shows: each tongue ("Flame" in a land's SETS) leaps
-- and sinks by itself, on this player's own screen, until the set is gone.

local RunService = game:GetService("RunService")

return function(model: Model)
	local tongues: { { part: BasePart, size: Vector3, base: CFrame } } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and string.find(part.Name, "^Flame") then
			table.insert(tongues, { part = part, size = part.Size, base = part.CFrame })
		end
	end
	if #tongues == 0 then
		return
	end
	local going: RBXScriptConnection
	going = RunService.PreRender:Connect(function()
		if not model.Parent then
			going:Disconnect()
			return
		end
		local t = os.clock()
		for i, tongue in tongues do
			local leap = 1 + 0.16 * math.sin(t * (3.1 + i % 5 * 0.4) + i * 2.4) + 0.08 * math.sin(t * 8.3 + i)
			local size = tongue.size
			tongue.part.Size = Vector3.new(size.X, size.Y * leap, size.Z)
			tongue.part.CFrame = tongue.base * CFrame.new(0, size.Y * (leap - 1) * 0.5, 0) * CFrame.Angles(0, 0, 0.1 * math.sin(t * 2.2 + i))
		end
	end)
end

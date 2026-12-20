--!strict
-- Scenery that is only there for part of a story (a land's SETS), on this
-- player's own screen: the ark as it is built, the tower as it rises, a bow in
-- the cloud.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local flames = require(script.Parent:WaitForChild("Flames"))
local source = ReplicatedStorage:WaitForChild("Sets", 120) :: Instance

local Sets = {}
local shown: { [string]: Model } = {}
local listeners: { (Model) -> () } = {}

function Sets.onShown(fn: (Model) -> ())
	table.insert(listeners, fn)
end

local function eachPart(model: Instance, fn: (BasePart) -> ())
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "Climb" then
			fn(part)
		end
	end
end

-- "seconds" fades it in; without it, it is simply there.
function Sets.show(name: string, seconds: number?)
	if shown[name] then
		return
	end
	local model = source:WaitForChild(name):Clone() :: Model
	shown[name] = model
	if seconds and seconds > 0 then
		eachPart(model, function(part)
			local full = part.Transparency
			part.Transparency = 1
			TweenService:Create(part, TweenInfo.new(seconds), { Transparency = full }):Play()
		end)
	end
	model.Parent = workspace
	flames(model)
	if string.find(name, "_whirl$") then -- JOB 38:1: it turns while it is there
		local middle, turned, beat = model:GetPivot(), 0, nil :: RBXScriptConnection?
		beat = RunService.Heartbeat:Connect(function(dt)
			if not model.Parent then
				(beat :: RBXScriptConnection):Disconnect()
				return
			end
			turned += dt * 0.5
			model:PivotTo(middle * CFrame.Angles(0, turned, 0))
		end)
	end
	for _, fn in listeners do
		fn(model)
	end
end

function Sets.hide(name: string, seconds: number?)
	local model = shown[name]
	if not model then
		return
	end
	shown[name] = nil
	if seconds and seconds > 0 then
		eachPart(model, function(part)
			part.CanCollide = false
			TweenService:Create(part, TweenInfo.new(seconds), { Transparency = 1 }):Play()
		end)
		task.delay(seconds, model.Destroy, model)
	else
		model:Destroy()
	end
end

-- Exactly these and no others.
function Sets.only(names: { string })
	for name in table.clone(shown) do
		if not table.find(names, name) then
			Sets.hide(name)
		end
	end
	for _, name in names do
		Sets.show(name)
	end
end

function Sets.find(name: string): Model?
	return shown[name]
end

return Sets

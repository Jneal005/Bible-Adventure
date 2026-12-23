--!strict
-- Shows this player's own work in the story (Works.server): which spots are
-- open, what is done, what is in the arms, and the body bending to it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("WorkRules"))
local Act = require(script.Parent:WaitForChild("Act"))
local Beat = require(script.Parent:WaitForChild("Beat"))
local Bar = require(script.Parent:WaitForChild("StrengthBar"))
local Sets = require(script.Parent:WaitForChild("Sets"))
local Troupe = require(script.Parent:WaitForChild("Troupe"))
local hear = require(script.Parent:WaitForChild("Hear"))

local S = Layout.STUDS_PER_METRE
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local remote = remotes:WaitForChild("Works") :: RemoteEvent
local story = remotes:WaitForChild("Story") :: RemoteEvent
local cast = ReplicatedStorage:WaitForChild("Cast", 120) :: Instance

local spots: { [string]: Rules.Spot } = {}
for _, it in Lands.built() do
	for _, spot in it.land.SPOTS do
		spots[spot.id] = spot
	end
end

local state: Rules.State? = nil
local finished: { [string]: boolean } = {} -- spots whose work shows as done
local looks: { [string]: { before: { [BasePart]: number }, after: { [BasePart]: number } } } = {}

local function paint(id: string)
	local look = looks[id]
	if look then
		for part, full in look.before do
			part.Transparency = if finished[id] then 1 else full
		end
		for part, full in look.after do
			part.Transparency = if finished[id] then full else 1
		end
	end
end
local function track(part: Instance)
	if not part:IsA("BasePart") then
		return
	end
	local kind, id = string.match(part.Name, "^(%a+)_(%w+)$")
	if id and spots[id] and (kind == "Before" or kind == "After") then
		looks[id] = looks[id] or { before = {}, after = {} }
		local list = if kind == "Before" then looks[id].before else looks[id].after
		list[part] = if kind == "After" or part.Transparency == 1 then 0 else part.Transparency
		part.Transparency = if (kind == "Before") == (finished[id] == true) then 1 else list[part]
	end
end
local function untrack(part: Instance)
	local _, id = string.match(part.Name, "^(%a+)_(%w+)$")
	local look = id and looks[id]
	if look then
		look.before[part :: any], look.after[part :: any] = nil, nil
	end
end
local function watch(model: Instance)
	model.DescendantAdded:Connect(track)
	model.DescendantRemoving:Connect(untrack)
	for _, part in model:GetDescendants() do
		track(part)
	end
end
for _, it in Lands.built() do
	task.spawn(function()
		watch(workspace:WaitForChild(it.land.NAME, 180) :: Instance)
	end)
end
Sets.onShown(watch)

-- Only the work asked for now has a sign.
local folder = workspace:WaitForChild("WorkSpots", 180) :: Instance
local function sign(anchor: Instance)
	local prompt = anchor:WaitForChild("ProximityPrompt", 10) :: ProximityPrompt?
	local spot = spots[anchor.Name]
	if prompt and spot then
		prompt.Enabled = Rules.open(state, spot)
	end
end
local function signs()
	for _, anchor in folder:GetChildren() do
		task.spawn(sign, anchor)
	end
end
folder.ChildAdded:Connect(sign)
signs()

-- What is in the arms.
local held: { model: Model, parts: { [BasePart]: CFrame }, two: boolean }? = nil
local function carry(item: string?)
	if held and held.two then
		Troupe.bear(false)
		player:SetAttribute("Slow", nil)
	end
	if held then
		held.model:Destroy()
		held = nil
	end
	if item then
		local model = cast:WaitForChild("Carry_" .. item):Clone() :: Model
		local parts = {}
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				parts[part] = part.CFrame
				part.Anchored = true
			end
		end
		model.Parent = workspace
		held = { model = model, parts = parts, two = item == "cluster" }
		if item == "cluster" then -- NUM 13:23, "between two upon a staff"
			Troupe.bear(true)
			player:SetAttribute("Slow", 0.8)
		end
	end
end
local bentAt = -10
RunService.PreRender:Connect(function()
	local torso = player.Character and player.Character:FindFirstChild("UpperTorso") :: BasePart?
	if held and torso then
		local at = torso.CFrame * CFrame.new(0, -0.05 * S, -0.42 * S)
		local other = if held.two then Troupe.hands() else nil
		if held.two then
			local mine = torso.Position + Vector3.yAxis * 0.24 * S
			local theirs = other or mine - torso.CFrame.LookVector * Troupe.STAFF * S
			at = CFrame.lookAt((mine + theirs) / 2, mine)
		end
		for part, base in held.parts do
			part.CFrame = at * base
		end
	end
end)
RunService.PreSimulation:Connect(function()
	local character = player.Character
	local torso = character and character:FindFirstChild("UpperTorso")
	if not torso or not character then
		return
	end
	local since = os.clock() - bentAt
	local waist = torso:FindFirstChild("Waist") :: any
	if since < 0.7 and waist then
		waist.Transform *= CFrame.Angles(-0.6 * math.sin(since / 0.7 * math.pi), 0, 0)
	end
	if held then -- both arms round it
		for _, side in { "Left", "Right" } do
			local upper = character:FindFirstChild(side .. "UpperArm")
			local lower = character:FindFirstChild(side .. "LowerArm")
			local shoulder = upper and upper:FindFirstChild(side .. "Shoulder") :: any
			local elbow = lower and lower:FindFirstChild(side .. "Elbow") :: any
			if shoulder and elbow then
				local up = held.two
				shoulder.Transform = CFrame.Angles(if up then 1.1 else 0.75, 0, 0)
				elbow.Transform = CFrame.Angles(if up then 1.9 else 0.75, 0, 0)
			end
		end
	end
end)

local function reset(groups: { string }, done: boolean)
	for id, spot in spots do
		if table.find(groups, spot.group) then
			finished[id] = if done then true else nil
			paint(id)
		end
	end
end

remote.OnClientEvent:Connect(function(view: any)
	if view.kind == "begin" then
		state = Rules.new(view.groups)
		reset(view.groups, false)
		carry(nil)
		local hard, beat = false, nil :: number?
		for _, spot in spots do
			if spot.beat and table.find(view.groups, spot.group) then
				beat = spot.beat
			end
			hard = hard or (spot.tires == true and table.find(view.groups, spot.group) ~= nil)
		end
		Bar.show(hard)
		Beat.begin(beat)
		signs()
	elseif view.kind == "end" then
		state = nil
		carry(nil)
		Bar.show(false)
		Beat.begin(nil)
		signs()
	elseif state then
		local spot = spots[view.id]
		if view.left then
			Bar.left(view.left)
		end
		if state.carry ~= view.carry then
			state.carry = view.carry
			carry(view.carry)
		end
		if spot.beat then
			Beat.hit()
		else
			bentAt = os.clock()
		end
		hear(spot.sound or (if spot.gives or spot.takes then "rustle" else "tap"))
		if view.kind == "took" and spot.sends then -- it is in the arms now, not where it was
			Act.cue(spot.sends)
		elseif view.kind == "done" then
			state.done[view.id] = true
			finished[view.id] = true
			paint(view.id)
			if spot.sends then
				Act.cue(spot.sends)
			end
			signs()
		end
	end
end)

-- A scene can begin with some work already behind you, or not yet begun.
story.OnClientEvent:Connect(function(view: any)
	if view.kind == "scene" or view.kind == "over" then
		local all = {}
		for _, spot in spots do
			if not table.find(all, spot.group) then
				table.insert(all, spot.group)
			end
		end
		if view.kind == "over" or view.done then
			reset(all, false)
			reset(view.done or {}, true)
		end
	end
end)

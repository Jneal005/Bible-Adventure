--!strict
-- Everything a story can make happen on this player's screen besides words, for
-- the newer episodes: people walking, scenery that comes and goes, weather and
-- the colour of the day. Used by the story and by the player's own work.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Ahead = require(script.Parent:WaitForChild("Ahead"))
local Bounds = require(script.Parent:WaitForChild("Bounds"))
local Crowds = require(script.Parent:WaitForChild("Crowds"))
local MapCard = require(script.Parent:WaitForChild("MapCard"))
local Mood = require(script.Parent:WaitForChild("Mood"))
local Pillar = require(script.Parent:WaitForChild("Pillar"))
local Sea = require(script.Parent:WaitForChild("Sea"))
local Sets = require(script.Parent:WaitForChild("Sets"))
local Pictures = require(script.Parent:WaitForChild("Pictures"))
local Thirst = require(script.Parent:WaitForChild("Thirst"))
local Bite = require(script.Parent:WaitForChild("Bite"))
local Troupe = require(script.Parent:WaitForChild("Troupe"))
local Weather = require(script.Parent:WaitForChild("Weather"))
local hear = require(script.Parent:WaitForChild("Hear"))

local S = Layout.STUDS_PER_METRE
local player = Players.LocalPlayer
local Act = {}

local act: { [string]: (any) -> () } = {}
function act.walk(view) -- someone comes, or is told what to do now
	Troupe.bring(view)
end
act.go = Troupe.go
function act.still(view) -- everyone stops for a breath
	Troupe.still = view.on == true
end
function act.follow(view)
	Troupe.follow(view.id, view.group)
end
function act.change(view) -- the same one, looking different: a donkey with its load on
	Troupe.change(view.id, view.who)
end
act.map = MapCard.show
act.crowd = Crowds.tell
act.pillar = Pillar.set
act.sea = Sea.set
act.thirst = Thirst
function act.bite(view)
	Bite(if view.on == false then nil else view)
end
function act.fall(view) -- NUM 14:5, "fell on their faces"
	Troupe.fall(view.id, view.way or 1)
end
function act.ahead(view) -- GEN 19:17: no looking back
	Ahead.watch(if view.on == false then nil else view)
end
act.tally = Ahead.tally
function act.settle(view)
	Troupe.settle(view.at, view.room)
end
function act.bow(view)
	Troupe.bow(view.id, view.times)
end
function act.face(view)
	Troupe.face(view.at)
end
function act.people(view) -- "afresh": time has passed, and all are at their own places
	if view.add then -- these join whoever is here
		for _, one in view.cast do
			Troupe.bring(one)
		end
		return
	end
	Troupe.set(view.cast, view.afresh)
end
function act.confuse()
	Troupe.confused = true
end
function act.show(view)
	Sets.show(view.set, view.fade)
end
function act.hide(view)
	Sets.hide(view.set, view.fade)
end
function act.swap(view)
	Sets.hide(view.from)
	Sets.show(view.set)
end
function act.light(view)
	Mood.set(view.light, view.fade or 3)
end
function act.weather(view)
	Weather.set(view.weather)
end
function act.shake(view)
	Weather.shake(view.fade or 2, view.size or 1)
end
function act.around(view) -- what is heard all round from now on
	player:SetAttribute("Around", view.around)
end
function act.hear() end -- only its sound
function act.wither() end -- the work itself shows it (Before_, After_)

-- A set moves from where it is, as a door that closes or a shadow that passes:
-- "by" metres, or turning about a hinge ("turn": land, at, x in radians).
function act.move(view)
	local model = Sets.find(view.set)
	if not model then
		return
	end
	local start = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			start[part] = part.CFrame
		end
	end
	local by = view.by or { 0, 0, 0 }
	local turn = view.turn
	local hinge = if turn then CFrame.new(Vector3.new(Lands.point(turn.land, turn.at)) * S) else CFrame.identity
	local angle = if turn then turn.x else 0
	local began = os.clock()
	local going: RBXScriptConnection
	going = RunService.PreRender:Connect(function()
		local t = math.min(1, (os.clock() - began) / view.fade)
		local eased = t * t * (3 - 2 * t)
		local move = CFrame.new(Vector3.new(by[1], by[2], by[3]) * S * eased) * hinge * CFrame.Angles(angle * eased, 0, 0) * hinge:Inverse()
		for part, base in start do
			part.CFrame = move * base
		end
		if t >= 1 or not model.Parent then
			going:Disconnect()
		end
	end)
end

function act.picture(view) -- the picture book of GEN 1-3 (Pictures)
	Pictures.play(view)
end

Act.KNOWN = act
Act.bound = Bounds

function Act.cue(view: any)
	if view.sound then
		hear(view.sound)
	end
	act[view.cue](view)
end

-- GEN 4:7, "sin lieth at the door": a dark shape by the doorway that grows
-- whenever the player's eyes go to Abel's flock. Never a creature; it cannot be
-- touched or fought.
local watching: RBXScriptConnection? = nil
local function lurk(view: any?)
	if watching then
		watching:Disconnect()
		watching = nil
	end
	local model = view and Sets.find(view.set)
	if not view or not model then
		return
	end
	local door = Vector3.new(Lands.point(view.land, view.door)) * S
	local flock = Vector3.new(Lands.point(view.land, view.flock)) * S
	local start = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			start[part] = { size = part.Size, at = part.Position - door }
		end
	end
	local size = 0.7
	watching = RunService.PreRender:Connect(function(dt)
		local eye = workspace.CurrentCamera.CFrame
		local flat = Vector3.new(1, 0, 1)
		local toFlock = ((flock - eye.Position) * flat).Unit
		if (eye.LookVector * flat).Unit:Dot(toFlock) > 0.9 then
			size = math.min(1.9, size + dt * 0.12)
		end
		local breath = 1 + 0.03 * math.sin(os.clock() * 1.3)
		for part, base in start do
			part.Size = base.size * size * breath
			part.Position = door + base.at * size
		end
	end)
end

-- The view comes lower and closer, for Cain.
local near = false
local function close(on: boolean)
	if on == near then
		return
	end
	near = on
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		TweenService:Create(humanoid, TweenInfo.new(1), { CameraOffset = if on then Vector3.new(0, -1.1, 0) else Vector3.zero }):Play()
	end
	player.CameraMaxZoomDistance = if on then 9 else StarterPlayer.CameraMaxZoomDistance
end

-- Everything a scene begins with.
function Act.scene(view: any)
	Pictures.clear()
	lurk(nil)
	Ahead.over()
	Sets.only(view.show or {})
	MapCard.hide()
	Troupe.confused = view.confused == true
	Troupe.still = false
	Troupe.set(view.cast, view.dark)
	Crowds.set(view.crowds or {})
	Pillar.set(nil)
	Pillar.set(view.pillar)
	Sea.set(nil)
	Sea.set(view.sea)
	Thirst(view.thirst)
	Bite(nil)
	Bounds(view.bound)
	Weather.set(view.weather)
	close(view.close == true)
	lurk(view.lurk)
	player:SetAttribute("Around", view.around)
end

function Act.over()
	Pictures.clear()
	lurk(nil)
	Ahead.over()
	MapCard.hide()
	Sets.only({})
	Troupe.clear()
	Crowds.set({})
	Pillar.set(nil)
	Sea.set(nil)
	Thirst(nil)
	Bite(nil)
	Bounds(nil)
	Weather.set(nil)
	close(false)
	player:SetAttribute("Around", nil)
end

return Act

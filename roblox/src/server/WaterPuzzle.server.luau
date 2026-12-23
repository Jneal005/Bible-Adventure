--!strict
-- Runs the watering puzzle in the garden. Everyone in the game shares it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Eden = require(Shared:WaitForChild("Eden"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Palette = require(Shared:WaitForChild("Palette"))
local Puzzle = require(Shared:WaitForChild("WaterPuzzle"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))
local Signals = require(script.Parent:WaitForChild("Signals"))

local S = Layout.STUDS_PER_METRE
local NEAR = 30 * S -- how close a player must be to share in the work
local showMessage = Remotes.event("ShowMessage")
local state = Puzzle.new()

local area = workspace:WaitForChild("Eden", 120) :: Instance
local function part(name: string): BasePart
	return area:FindFirstChild(name, true) :: BasePart
end
local function glide(thing: Instance, seconds: number, goal: { [string]: any }, delay: number?)
	TweenService:Create(thing, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, delay or 0), goal):Play()
end

-- Water in the channels, hidden until it runs. Each channel may have several pieces.
local water: { [string]: { BasePart } } = {}
local beds: { [string]: { { part: BasePart, size: Vector3, at: Vector3, foot: number } } } = {}
local soil: { [string]: BasePart } = {}
for _, channel in Puzzle.CHANNELS do
	water[channel.id] = {}
end
for _, bed in Puzzle.BEDS do
	beds[bed.id] = {}
	soil[bed.id] = part("BedSoil_" .. bed.id)
end
for _, thing in area:GetDescendants() do
	if thing:IsA("BasePart") then
		local channel = string.match(thing.Name, "^ChannelWater_(%a+)")
		local bed = string.match(thing.Name, "^BedPlant_(%a+)")
		if channel then
			thing.Transparency = 1
			table.insert(water[channel], thing)
		elseif bed then -- young: a third of the size it will be
			local foot = soil[bed].Position.Y + soil[bed].Size.Y / 2
			table.insert(beds[bed], { part = thing, size = thing.Size, at = thing.Position, foot = foot })
			thing.Size *= 0.35
			thing.Position = Vector3.new(thing.Position.X, foot + (thing.Position.Y - foot) * 0.35, thing.Position.Z)
		end
	end
end

local DEPTH = { ["in"] = 0, toFirst = 1, on = 1, toSecond = 2, side = 2, toThird = 3 }
local function showWater()
	local wet = Puzzle.flow(state)
	for id, pieces in water do
		for _, piece in pieces do
			local shown = if wet[id] then 0.15 else 1
			if piece.Transparency ~= shown then
				glide(piece, 0.7, { Transparency = shown }, if wet[id] then DEPTH[id] * 0.45 else 0)
			end
		end
	end
end

local function grow(id: string)
	glide(soil[id], 2, { Color = Color3.fromRGB(Palette.rgb("soilWet")) })
	for i, plant in beds[id] do
		glide(plant.part, 2.2, { Size = plant.size, Position = plant.at }, i % 5 * 0.2)
	end
end

local function nearby(): { Player }
	local here = {}
	local middle = soil.second.Position
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and (root.Position - middle).Magnitude < NEAR then
			table.insert(here, player)
		end
	end
	return here
end

local prompts: { [string]: ProximityPrompt } = {}
local busy = false
local function act(player: Player, id: string)
	if busy then
		return
	end
	local line, watered = Puzzle.act(state, id)
	if not line then
		return
	end
	busy = true
	for _, stone in Puzzle.STONES do
		if stone.id == id then
			local to = if id == "mouth" then (if state.mouth then stone.open else stone.shut) else stone[(state :: any)[id]]
			local moving = part("WaterStone_" .. id)
			glide(moving, 0.6, { Position = Vector3.new((Eden.ORIGIN[1] + to[1]) * S, moving.Position.Y, (Eden.ORIGIN[2] + to[2]) * S) })
		end
	end
	if id == "dig" then
		prompts.dig.Enabled = false
		local plug = part("EarthPlug")
		plug.CanCollide = false
		glide(plug, 0.6, { Transparency = 1 })
	end
	showWater()
	showMessage:FireClient(player, "The channel", Puzzle.LINES[line].text)
	task.wait(0.7)
	busy = false
	if watered then
		task.wait(1.2) -- the water has to get there
		grow(watered)
		task.wait(1.2)
		local done = Puzzle.solved(state)
		local words = if done then Puzzle.LINES.solved else Puzzle.LINES.grown
		local helpers = nearby()
		if done then -- also anyone whose story is at the garden goal, wherever they stand
			for _, player in Players:GetPlayers() do
				local story = Session.get(player) and Session.get(player).story
				if story and story.scene == "s5_keep" and not table.find(helpers, player) then
					table.insert(helpers, player)
				end
			end
		end
		for _, helper in helpers do
			showMessage:FireClient(helper, "The garden", words.text)
			if done then
				Session.met(helper, { "GEN 2:15" })
				Session.record(helper, "puzzle:water")
			end
		end
	end
end

local function addPrompt(id: string, name: string, object: string, action: string)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = object
	prompt.ActionText = action
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance = 2.6 * S
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Triggered:Connect(function(player)
		act(player, id)
	end)
	prompt.Parent = part(name)
	prompts[id] = prompt
end
for _, stone in Puzzle.STONES do
	addPrompt(stone.id, "WaterStone_" .. stone.id, "Stone", "Move")
end
addPrompt("dig", "EarthPlug", "Soft earth", "Dig")

-- Someone's story has come to this work and the beds are already green: make
-- them dry and young again. Work half done is left as it is.
Signals.on("fresh:water", function()
	while busy do
		task.wait()
	end
	if not Puzzle.solved(state) then
		return
	end
	state = Puzzle.new()
	for _, stone in Puzzle.STONES do
		local to = if stone.id == "mouth" then stone.shut else stone[(state :: any)[stone.id]]
		local moving = part("WaterStone_" .. stone.id)
		moving.Position = Vector3.new((Eden.ORIGIN[1] + to[1]) * S, moving.Position.Y, (Eden.ORIGIN[2] + to[2]) * S)
	end
	local plug = part("EarthPlug")
	plug.CanCollide, plug.Transparency = true, 0
	prompts.dig.Enabled = true
	for id, plants in beds do
		soil[id].Color = Color3.fromRGB(Palette.rgb("soil"))
		for _, plant in plants do
			plant.part.Size = plant.size * 0.35
			plant.part.Position = Vector3.new(plant.at.X, plant.foot + (plant.at.Y - plant.foot) * 0.35, plant.at.Z)
		end
	end
	showWater()
end)

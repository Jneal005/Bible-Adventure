--!strict
-- The jar puzzle: lift a jar, carry it, and set it on the stone that fits.
-- The jars are shared by everyone in the game.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Puzzle = require(Shared:WaitForChild("JarPuzzle"))
local Rules = require(Shared:WaitForChild("CarryRules"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))

local S = Layout.STUDS_PER_METRE
local FALLEN = -10 -- studs; below this the carrier is falling out of the world
local showMessage = Remotes.event("ShowMessage")

type Jar = { model: Model, body: BasePart, parts: { BasePart }, height: number, width: number, prompt: ProximityPrompt, upright: CFrame }

local spots: { [string]: Vector3 } = {} -- where the bottom of a jar rests
local spotNames: { string } = {}
local homes: { [string]: string } = {}
local wanted: { [string]: string } = {}
local jars: { [string]: Jar } = {}
local stonePrompts: { [string]: ProximityPrompt } = {}
local carriers: { [Player]: Model } = {} -- the character that lifted the jar
local helpers: { [Player]: boolean } = {}

local area = workspace:WaitForChild("TestArea")

local function addPrompt(part: BasePart, object: string, action: string): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = object
	prompt.ActionText = action
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance = 1.9 * S
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Parent = part
	return prompt
end

local function addSpot(name: string, at: { number })
	spots[name] = Vector3.new(at[1], at[2], at[3]) * S
	table.insert(spotNames, name)
end

for i, spec in Layout.JARS do
	addSpot("home" .. i, spec.home)
	homes[spec.id] = "home" .. i
	local body = area:WaitForChild("Jar" .. i):WaitForChild("Jar" .. i .. "Body") :: BasePart
	local model = body.Parent :: Model
	local parts = {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end
	model.PrimaryPart = body
	jars[spec.id] = {
		model = model,
		body = body,
		parts = parts,
		height = body.Position.Y - spec.home[2] * S,
		width = spec.width * S,
		prompt = addPrompt(body, "Clay jar", "Lift jar"),
		upright = body.CFrame.Rotation,
	}
end
for i, stone in Layout.JAR_STONES do
	addSpot("stone" .. i, { stone.at[1], Layout.JAR_STONE_HEIGHT, stone.at[2] })
	wanted[stone.fits] = "stone" .. i
	local part = area:WaitForChild("JarStones"):WaitForChild("JarStone" .. i) :: BasePart
	stonePrompts["stone" .. i] = addPrompt(part, "Flat stone", "Use stone")
end

local state = Rules.new(homes, spotNames)

local function refreshPrompts()
	for id, jar in jars do
		jar.prompt.Enabled = state.at[id] ~= nil
	end
	for spot, prompt in stonePrompts do
		prompt.Enabled = Rules.thingAt(state, spot) == nil
	end
end

local function setDown(id: string)
	local jar = jars[id]
	for _, part in jar.parts do
		local weld = part:FindFirstChild("Carry")
		if weld then
			weld:Destroy()
		end
		part.Anchored = true
	end
	jar.body.CanCollide = true
	jar.model:PivotTo(CFrame.new(spots[state.at[id]] + Vector3.new(0, jar.height, 0)) * jar.upright)
end

local function pickUp(id: string, root: BasePart)
	local jar = jars[id]
	jar.body.CanCollide = false
	jar.model:PivotTo(root.CFrame * CFrame.new(0, 0, -(1 + jar.width / 2)) * jar.upright)
	for _, part in jar.parts do
		local weld = Instance.new("WeldConstraint")
		weld.Name = "Carry"
		weld.Part0 = root
		weld.Part1 = part
		weld.Parent = part
		part.Massless = true
		part.Anchored = false
	end
end

-- The living character's root, or nil.
local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function say(player: Player, title: string, line: string)
	showMessage:FireClient(player, title, Puzzle.lines[line].text)
end

local function putBack(player: Player)
	local id = Rules.putBack(state, player)
	carriers[player] = nil
	player:SetAttribute("ArmsFull", nil)
	if id then
		setDown(id)
		refreshPrompts()
	end
end

for id, jar in jars do
	jar.prompt.Triggered:Connect(function(player)
		local root = rootOf(player)
		if not root then
			return
		end
		local lifted, swapped = Rules.lift(state, player, id)
		if not lifted then
			return
		end
		if swapped then
			setDown(swapped)
		end
		pickUp(id, root)
		carriers[player] = player.Character :: Model
		player:SetAttribute("ArmsFull", true)
		helpers[player] = true
		refreshPrompts()
		say(player, "Clay jar", "lift")
	end)
end

for spot, prompt in stonePrompts do
	prompt.Triggered:Connect(function(player)
		local id = Rules.place(state, player, spot)
		if not id then
			say(player, "Flat stone", "look")
			return
		end
		carriers[player] = nil
		player:SetAttribute("ArmsFull", nil)
		setDown(id)
		refreshPrompts()
		if Rules.solved(state, wanted) then
			say(player, "Clay jars", "solved")
			-- Everyone who carried a jar has helped.
			for helper in helpers do
				if helper.Parent then
					Session.record(helper, "puzzle:" .. Puzzle.id)
				end
			end
			table.clear(helpers)
		else
			say(player, "Clay jar", if wanted[id] == spot then "right" else "wrong")
		end
	end)
end

refreshPrompts()

-- A jar goes back when its carrier falls, starts again or leaves.
while true do
	task.wait(0.2)
	for player, character in carriers do
		local root = rootOf(player)
		if not player.Parent or player.Character ~= character or not root or root.Position.Y < FALLEN then
			putBack(player)
		end
	end
end

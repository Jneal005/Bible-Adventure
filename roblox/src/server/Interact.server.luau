--!strict
-- Puts "press E" prompts on things in the world and answers when they are used.
-- The server decides what happens; the client only shows it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Interactions = require(Shared:WaitForChild("Interactions"))
local Lands = require(Shared:WaitForChild("Lands"))
local Rules = require(Shared:WaitForChild("InteractionRules"))
local Scrolls = require(Shared:WaitForChild("Scrolls"))
local Verses = require(Shared:WaitForChild("Verses"))

local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))
local StoryRun = require(script.Parent:WaitForChild("StoryRun"))
local Travel = require(script.Parent:WaitForChild("Travel"))
local showMessage = Remotes.event("ShowMessage")
local openScroll = Remotes.event("Scroll")

local lastUse: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

local function use(player: Player, interaction: Interactions.Interaction, part: BasePart)
	local now = os.clock()
	if not Rules.ready(lastUse[player], now) then
		return
	end
	lastUse[player] = now
	local used = Session.get(player).used
	local times = used[interaction.id] or 0
	used[interaction.id] = times + 1
	if interaction.reads then
		local reads = StoryRun.reads(player, interaction.id, interaction.reads)
		local scroll = Scrolls[reads]
		Session.met(player, Verses.passage(scroll.from, scroll.to))
		openScroll:FireClient(player, reads)
	elseif interaction.starts then
		StoryRun.begin(player)
	elseif interaction.goes then
		StoryRun.leave(player)
		task.spawn(Travel.go, player, interaction.goes)
	else
		local line = StoryRun.says(player, interaction.id) or Rules.lineFor(interaction, times)
		showMessage:FireClient(player, interaction.object, line.text)
	end
	if interaction.gives then
		Session.give(player, interaction.gives)
	end
	Session.record(player, "use:" .. interaction.id)
	Session.record(player, "at:" .. part.Name) -- this one, where there are many
end

local function addPrompt(part: BasePart, interaction: Interactions.Interaction)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = interaction.object
	prompt.ActionText = interaction.action
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance = interaction.range * Layout.STUDS_PER_METRE
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom -- drawn by Hud in our own look
	prompt.Triggered:Connect(function(player)
		use(player, interaction, part)
	end)
	prompt.Parent = part
end

local places = { "TestArea", "Eden", "Field" }
for _, it in Lands.built() do
	table.insert(places, it.land.NAME)
end
for _, place in places do
	for _, part in workspace:WaitForChild(place, 120):GetDescendants() do
		if part:IsA("BasePart") then
			for _, interaction in Interactions do
				if string.find(part.Name, interaction.part) then
					addPrompt(part, interaction)
				end
			end
		end
	end
end

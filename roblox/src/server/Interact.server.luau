--!strict
-- Puts "press E" prompts on things in the world and answers when they are used.
-- The server decides what happens; the client only shows it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Interactions = require(Shared:WaitForChild("Interactions"))
local Rules = require(Shared:WaitForChild("InteractionRules"))

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local showMessage = Instance.new("RemoteEvent")
showMessage.Name = "ShowMessage"
showMessage.Parent = remotes
remotes.Parent = ReplicatedStorage

type Progress = { used: { [string]: number }, last: number? }
local progress: { [Player]: Progress } = {}
Players.PlayerRemoving:Connect(function(player)
	progress[player] = nil
end)

local function use(player: Player, interaction: Interactions.Interaction)
	local mine: Progress = progress[player] or { used = {} }
	progress[player] = mine
	local now = os.clock()
	if not Rules.ready(mine.last, now) then
		return
	end
	mine.last = now
	local times = mine.used[interaction.id] or 0
	mine.used[interaction.id] = times + 1
	showMessage:FireClient(player, interaction.object, Rules.lineFor(interaction, times).text)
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
		use(player, interaction)
	end)
	prompt.Parent = part
end

local area = workspace:WaitForChild("TestArea")
for _, part in area:GetDescendants() do
	if part:IsA("BasePart") then
		for _, interaction in Interactions do
			if string.find(part.Name, interaction.part) then
				addPrompt(part, interaction)
			end
		end
	end
end

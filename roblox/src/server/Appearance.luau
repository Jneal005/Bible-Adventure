--!strict
-- How each player's character looks: their own choice, or the person a story
-- has cast them as. The Roblox avatar underneath still walks, runs and jumps,
-- but is not seen. Everyone has Roblox's standard one (StarterPlayer's
-- LoadCharacterAppearance is off), so the clothing fits every player alike.
--
-- For episodes: Appearance.cast(player, "Name", look, outfit) makes the player look like
-- that person until Appearance.cast(player, nil). It is never saved, and the
-- player's own look comes back afterwards.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Looks = require(Shared:WaitForChild("Looks"))
local Costume = require(Shared:WaitForChild("Costume"))
local makePart = require(script.Parent:WaitForChild("MakePart"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))

local TURN = CFrame.Angles(0, math.pi, 0) -- Roblox characters face -Z; the data faces +Z
local remote = Remotes.event("Look")

local Appearance = {}

type Role = { name: string, look: Looks.Look, outfit: string? }
local roles: { [Player]: Role } = {}
Players.PlayerRemoving:Connect(function(player)
	roles[player] = nil
end)

type Pattern = { [string]: { Part } } -- finished pieces to copy from, by limb
local patterns: { [Model]: Pattern } = setmetatable({}, { __mode = "k" }) :: any

local function patternFor(look: Looks.Look, outfit: string?): Pattern
	local pattern: Pattern = {}
	for _, piece in Costume.build(look, outfit) do
		local part = makePart(piece.shape, piece.size, piece.at, piece.color, piece.axis, true)
		part.Name = "Clothing"
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Massless = true
		part.CastShadow = math.max(part.Size.X, part.Size.Y, part.Size.Z) > 0.7
		pattern[piece.limb] = pattern[piece.limb] or {}
		table.insert(pattern[piece.limb], part)
	end
	return pattern
end

local function clothe(character: Model, limb: BasePart)
	local pattern, costume = patterns[character], character:FindFirstChild("Costume")
	local pieces = pattern and pattern[limb.Name]
	if not pattern or not costume or limb.Name == "InHand" then
		return
	end
	limb.Transparency = 1
	for _, piece in pieces or {} do
		local part = piece:Clone()
		part.CFrame = limb.CFrame * TURN * piece.CFrame
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = limb, part
		weld.Parent = part
		part.Parent = costume
	end
end

-- Hides what belongs to the Roblox avatar, which may still be arriving.
local function cover(character: Model, thing: Instance)
	if thing:IsA("Accessory") then
		task.defer(thing.Destroy, thing)
	elseif thing:IsA("Decal") and thing.Parent and thing.Parent.Name == "Head" then
		thing.Transparency = 1
	elseif thing:IsA("BasePart") and thing.Parent == character then
		clothe(character, thing)
	end
end

local function dress(character: Model, look: Looks.Look, outfit: string?)
	local first = patterns[character] == nil
	patterns[character] = patternFor(look, outfit)
	character:SetAttribute("Stride", Costume.stride(look)) -- used by the Stride script
	local old = character:FindFirstChild("Costume")
	if old then
		old:Destroy()
	end
	local costume = Instance.new("Model")
	costume.Name = "Costume"
	costume.Parent = character
	for _, thing in character:GetDescendants() do
		cover(character, thing)
	end
	if first then
		character.DescendantAdded:Connect(function(thing)
			cover(character, thing)
		end)
	end
end

function Appearance.lookOf(player: Player): Looks.Look
	local role = roles[player]
	return if role then role.look else Session.get(player).look or Looks.DEFAULT
end

function Appearance.refresh(player: Player)
	local role = roles[player]
	if player.Character then
		dress(player.Character, Appearance.lookOf(player), role and role.outfit)
	end
end

-- Tells the player's screen. "choose" opens the maker for someone new.
function Appearance.push(player: Player)
	local role, own = roles[player], Session.get(player).look
	remote:FireClient(player, { look = own or Looks.DEFAULT, choose = own == nil and role == nil, role = role and role.name })
end

-- The player's own choice. Kept even while cast as someone, but not shown then.
function Appearance.choose(player: Player, raw: any)
	local look = Looks.clean(raw)
	if look then
		Session.get(player).look = look
		if not roles[player] then
			Appearance.refresh(player)
		end
	end
end

-- "change" is what a story does to the look for a while (EXO 3:5, EXO 4:6);
-- players can never send it.
function Appearance.cast(player: Player, name: string?, look: any, outfit: string?, change: { [string]: any }?)
	local clean = if name then assert(Looks.clean(look), "a role needs a look") else nil
	if clean then
		for key, value in change or {} do
			(clean :: any)[key] = value
		end
	end
	roles[player] = if name and clean then { name = name, look = clean, outfit = outfit } else nil
	Appearance.refresh(player)
	Appearance.push(player)
end

return Appearance

--!strict
-- "Look not behind thee" (GEN 19:17). While it is on, turning the view back the
-- way you came brings darkness and the verse itself, and the eyes are led
-- forward again. Nothing is lost by it. Also the small card that counts down in
-- GEN 18:24-32.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Verses = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Verses"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local Ahead = {}
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local veil = Instance.new("ScreenGui")
veil.Name, veil.ResetOnSpawn, veil.IgnoreGuiInset, veil.DisplayOrder = "Ahead", false, true, 9
veil.Parent = playerGui
local dark = Instance.new("Frame")
dark.Size, dark.BorderSizePixel, dark.BackgroundColor3, dark.BackgroundTransparency = UDim2.fromScale(1, 1), 0, Color3.new(), 1
dark.Parent = veil
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "AheadWords", false, 10
gui.Parent = playerGui
Ui.safe(gui)
local card = Ui.bottomPanel(gui)
card.AnchorPoint, card.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local words, source = Ui.text(card, 1, 19, false, "outline"), Ui.text(card, 2, 14, true, "indigo")

local GIVES, TURNS = 0.35, 0.9 -- seconds of looking back before the verse shows, and before the eyes are led on
local watching: RBXScriptConnection? = nil
function Ahead.watch(view: any?)
	if watching then
		watching:Disconnect()
		watching = nil
	end
	dark.BackgroundTransparency = 1
	if card.Visible then
		Ui.fade(card, false)
	end
	if not view then
		return
	end
	words.Text = Verses.find(view.verse) :: string
	source.Text = Verses.cite(view.verse) .. ", " .. Verses.translation
	local way = Vector3.new(view.way[1], 0, view.way[2]).Unit
	local back, shown, leading = 0, false, false
	watching = RunService.PreRender:Connect(function(dt)
		local camera = workspace.CurrentCamera
		local eye = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
		local behind = eye.Magnitude > 0.1 and eye.Unit:Dot(way) < -0.25
		back = math.clamp(back + (if behind then dt else -dt * 1.5), 0, TURNS + 0.1)
		dark.BackgroundTransparency = 1 - 0.9 * math.clamp(back / TURNS, 0, 1)
		if (back > GIVES) ~= shown and (behind or back <= 0) then
			shown = back > GIVES
			Ui.fade(card, shown, 0.3)
		end
		leading = if back >= TURNS then true elseif not behind and eye.Magnitude > 0.1 and eye.Unit:Dot(way) > 0.8 then false else leading
		if leading then
			local side = way:Cross(Vector3.yAxis)
			local turn = if eye:Dot(side) < 0 then -1 else 1
			-- About the player, so that they stay in the picture.
			local centre = camera.Focus.Position
			camera.CFrame = CFrame.new(centre) * CFrame.Angles(0, turn * 3.4 * dt, 0) * CFrame.new(-centre) * camera.CFrame
		end
	end)
end

-- One number in the corner, until the next.
local tally = Instance.new("Frame")
tally.AnchorPoint, tally.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 14)
tally.Size, tally.AutomaticSize, tally.Visible = UDim2.fromOffset(190, 0), Enum.AutomaticSize.Y, false
Ui.style(tally, 8)
local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = tally
tally.Parent = gui
Ui.fit(tally)
local title, number = Ui.text(tally, 1, 14, true, "red"), Ui.text(tally, 2, 30, true, "outline")
title.TextXAlignment, number.TextXAlignment = Enum.TextXAlignment.Center, Enum.TextXAlignment.Center
function Ahead.tally(view: any?)
	if view and view.number then
		title.Text, number.Text = view.title, tostring(view.number)
		Ui.fade(tally, true, 0.5)
	elseif tally.Visible then
		Ui.fade(tally, false, 0.5)
	end
end

function Ahead.over()
	Ahead.watch(nil)
	Ahead.tally(nil)
end

return Ahead

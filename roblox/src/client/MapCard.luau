--!strict
-- A hand-drawn map that fills in as the story moves. It shows the places the
-- verses name, in order, and no real road: the text gives no distances.

local Players = game:GetService("Players")

local Ui = require(script.Parent:WaitForChild("Ui"))

local WIDE, TALL = 360, 190
local gui = Instance.new("ScreenGui")
gui.Name = "MapCard"
gui.ResetOnSpawn = false
gui.DisplayOrder = 4
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
Ui.safe(gui)
local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint = Vector2.new(0.5, 0)
card.Position = UDim2.new(0.5, 0, 0, 12)
card.Size = UDim2.fromOffset(WIDE + 24, 0)
card.AutomaticSize = Enum.AutomaticSize.Y
card.Visible = false
Ui.style(card, 8)
Ui.fit(card)
local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 4)
list.Parent = card
card.Parent = gui
local title = Ui.text(card, 1, 16, true, "red")
local sheet = Instance.new("Frame")
sheet.LayoutOrder = 2
sheet.Size = UDim2.fromOffset(WIDE, TALL)
sheet.BackgroundColor3 = Ui.color("plaster")
sheet.BorderSizePixel = 0
sheet.Parent = card
local note = Ui.text(card, 3, 13, false, "leather")

local function dot(at: Vector2, size: number, color: string): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromOffset(at.X, at.Y)
	frame.Size = UDim2.fromOffset(size, size)
	frame.BackgroundColor3 = Ui.color(color)
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame
	frame.Parent = sheet
	return frame
end

local turn = 0
local Map = {}
-- view: title, text, marks = { { name, x, y } } with x and y from 0 to 1, seconds.
function Map.show(view: any)
	turn += 1
	local mine = turn
	sheet:ClearAllChildren()
	title.Text, note.Text = view.title, view.text
	local last: Vector2? = nil
	for i, mark in view.marks do
		local at = Vector2.new(mark[2] * WIDE, mark[3] * TALL)
		if last then -- a dotted way from the place before
			local far = (at - last).Magnitude
			for k = 1, math.floor(far / 11) - 1 do
				dot(last:Lerp(at, k * 11 / far), 4, "wood")
			end
		end
		local newest = i == #view.marks
		dot(at, if newest then 15 else 11, if newest then "red" else "leather")
		local name = Instance.new("TextLabel")
		name.BackgroundTransparency = 1
		name.AnchorPoint = Vector2.new(if mark[2] > 0.75 then 1 elseif mark[2] < 0.25 then 0 else 0.5, 0)
		name.Position = UDim2.fromOffset(at.X, at.Y + 8)
		name.Size = UDim2.fromOffset(110, 18)
		name.TextXAlignment = if mark[2] > 0.75 then Enum.TextXAlignment.Right elseif mark[2] < 0.25 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
		name.Font, name.TextSize, name.TextColor3 = Enum.Font.GothamBold, Ui.size(14), Ui.color("outline")
		name.Text = mark[1]
		name.Parent = sheet
		last = at
	end
	Ui.fade(card, true, 0.6)
	task.delay(view.stays or 6, function()
		if turn == mine then
			Ui.fade(card, false, 0.8)
		end
	end)
end
function Map.hide()
	turn += 1
	if card.Visible then
		Ui.fade(card, false, 0.2)
	end
end

return Map

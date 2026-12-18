--!strict
-- Goals and carried items in the top right corner. A goal's box fills when done.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ui = require(script.Parent:WaitForChild("Ui"))

local gui = Instance.new("ScreenGui")
gui.Name = "Goals"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -16, 0, 80) -- below Roblox's own player list
panel.Size = UDim2.fromOffset(230, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.Visible = false
Ui.style(panel, 8)
Ui.fit(panel)
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 4)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = panel
panel.Parent = gui
local title = Ui.text(panel, 0, 16, true, "red")

local carried = Ui.text(panel, 100, 15, true, "indigo")
carried.Name = "Carried"

local rows: { Frame } = {}
local progress = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Progress") :: RemoteEvent
progress.OnClientEvent:Connect(function(view: any)
	for _, row in rows do
		row:Destroy()
	end
	table.clear(rows)
	title.Text = view.goals.title .. (if view.goals.allDone then ": all done" else "")
	for i, step in view.goals.steps do
		local row = Instance.new("Frame")
		row.Name = "Step" .. i
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 0)
		row.AutomaticSize = Enum.AutomaticSize.Y
		row.LayoutOrder = i
		local box = Instance.new("Frame")
		box.Name = "Box"
		box.Size = UDim2.fromOffset(12, 12)
		box.Position = UDim2.fromOffset(2, 3)
		box.BackgroundColor3 = Ui.color(if step.done then "leaf" else "cloth")
		local edge = Instance.new("UIStroke")
		edge.Color = Ui.color("outline")
		edge.Thickness = 2
		edge.Parent = box
		box.Parent = row
		local label = Ui.text(row, 1, 15, false, "outline")
		label.Position = UDim2.fromOffset(24, 0)
		label.Size = UDim2.new(1, -24, 0, 0)
		label.TextTransparency = if step.done then 0.4 else 0
		label.Text = step.text
		row.Parent = panel
		rows[i] = row
	end
	local names = {}
	for i, item in view.items do
		names[i] = item.name .. (if item.count > 1 then " x" .. item.count else "")
			.. (if item.inUse then " (in hand)" elseif item.slot then " (R to hold)" else "")
	end
	carried.Text = "Carrying: " .. table.concat(names, ", ")
	carried.Visible = #names > 0
	panel.Visible = true
end)

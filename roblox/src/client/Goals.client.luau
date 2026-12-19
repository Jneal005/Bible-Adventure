--!strict
-- Goals and carried items in the top right corner. A goal's box fills when done.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Ui = require(script.Parent:WaitForChild("Ui"))
local Device = require(script.Parent:WaitForChild("Device"))
local Keys = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Keys"))

local gui = Instance.new("ScreenGui")
gui.Name = "Goals"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
Ui.safe(gui)

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(1, 0)
Device.watch(function(kind)
	-- Below Roblox's own player list, which phones keep shut.
	panel.Position = UDim2.new(1, -16, 0, if kind == "touch" then 8 else 80)
end)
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
local known: { [number]: boolean } = {} -- which steps were done last time
local SOFT = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local BOUNCE = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local progress = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Progress") :: RemoteEvent
progress.OnClientEvent:Connect(function(view: any)
	for _, row in rows do
		row:Destroy()
	end
	table.clear(rows)
	title.Text = view.goals.title .. (if view.goals.allDone then ": all done" else "")
	local newly = false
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
		if step.done and known[i] == false then -- just finished: fill the box gently
			newly = true
			box.BackgroundColor3 = Ui.color("cloth")
			label.TextTransparency = 0
			local grow = Instance.new("UIScale")
			grow.Scale = 1.7
			grow.Parent = box
			TweenService:Create(grow, BOUNCE, { Scale = 1 }):Play()
			TweenService:Create(box, SOFT, { BackgroundColor3 = Ui.color("leaf") }):Play()
			TweenService:Create(label, SOFT, { TextTransparency = 0.4 }):Play()
		end
		known[i] = step.done
		row.Parent = panel
		rows[i] = row
	end
	if newly then
		Device.buzz()
	end
	local names = {}
	for i, item in view.items do
		names[i] = item.name .. (if item.count > 1 then " x" .. item.count else "")
			.. (if item.inUse then " (in hand)" elseif item.slot then Keys.words(" ({Hold} to hold)", Device.kind()) else "")
	end
	carried.Text = "Carrying: " .. table.concat(names, ", ")
	carried.Visible = #names > 0
	if not panel.Visible then
		panel.Visible = true
	end
end)
progress:FireServer() -- ask, in case the first message went to another script

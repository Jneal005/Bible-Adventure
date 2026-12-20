--!strict
-- Goals and carried items in the top right corner. A goal's box fills when done.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Ui = require(script.Parent:WaitForChild("Ui"))
local Device = require(script.Parent:WaitForChild("Device"))
local Keys = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Keys"))
local Layout = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TestAreaLayout"))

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

-- A sign over the story stone. When the stone is out of sight the sign waits at
-- the edge of the screen, on the side to turn to.
local signs = Instance.new("ScreenGui")
signs.Name = "StorySign"
signs.ResetOnSpawn = false
signs.Enabled = false
local sign = Instance.new("TextLabel")
sign.Font = Enum.Font.GothamBold
sign.TextSize = 18
sign.TextColor3 = Ui.color("red")
sign.AutomaticSize = Enum.AutomaticSize.XY
sign.AnchorPoint = Vector2.new(0.5, 1)
Ui.style(sign, 8)
sign.Parent = signs
signs.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local STONE = Vector3.new(Layout.STORY_STONE[1], 2.1, Layout.STORY_STONE[2]) * Layout.STUDS_PER_METRE
local VILLAGE = 60 * Layout.STUDS_PER_METRE -- farther than this, the player is somewhere else
local EDGE = 110 -- pixels kept free at the sides
RunService.RenderStepped:Connect(function()
	if not signs.Enabled then
		return
	end
	local camera = workspace.CurrentCamera
	sign.Visible = (camera.CFrame.Position - STONE).Magnitude < VILLAGE
	if not sign.Visible then
		return
	end
	local wide, high = signs.AbsoluteSize.X, signs.AbsoluteSize.Y
	local at = camera:WorldToScreenPoint(STONE)
	if at.Z > 0 and at.X > EDGE and at.X < wide - EDGE then
		sign.Text = "The story"
		sign.Position = UDim2.fromOffset(at.X, math.clamp(at.Y, 60, high - 60))
	else
		local right = camera.CFrame:PointToObjectSpace(STONE).X > 0
		sign.Text = if right then "The story  >" else "<  The story"
		sign.Position = UDim2.fromOffset(if right then wide - EDGE else EDGE, high * 0.5)
	end
end)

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
	signs.Enabled = view.goals.stone == true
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

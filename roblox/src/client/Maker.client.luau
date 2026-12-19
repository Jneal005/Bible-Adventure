--!strict
-- The character maker: choose how you look. Opens by itself the first time you
-- play, and again with C or its button. The character in the world is the
-- preview, so you see exactly what others will see.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Looks = require(Shared:WaitForChild("Looks"))
local Rules = require(Shared:WaitForChild("MotionRules"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Device = require(script.Parent:WaitForChild("Device"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Look") :: RemoteEvent

local look: any = table.clone(Looks.DEFAULT)
local open = false
local role: string? = nil -- the person a story has cast you as

local gui = Instance.new("ScreenGui")
gui.Name = "Maker"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
Ui.safe(gui)

local function button(parent: Instance, text: string, width: number, height: number): TextButton
	local made = Instance.new("TextButton")
	made.Size = UDim2.fromOffset(width, height)
	made.AutoButtonColor = true
	made.Font = Enum.Font.GothamBold
	made.TextSize = Ui.size(16)
	made.TextColor3 = Ui.color("outline")
	made.Text = text
	made.BackgroundColor3 = Ui.color("cloth")
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = made
	local edge = Instance.new("UIStroke")
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Color = Ui.color("outline")
	edge.Thickness = 1.5
	edge.Parent = made
	made.Parent = parent
	return made
end

local reopen = button(gui, "", 0, 32)
reopen.Name = "Reopen"
reopen.AutomaticSize = Enum.AutomaticSize.X
Device.watch(function(kind)
	local touch = kind == "touch"
	reopen.AnchorPoint = Vector2.new(0, if touch then 0 else 1)
	reopen.Position = if touch then UDim2.new(0, 16, 0, 92) else UDim2.new(0, 16, 1, -16)
end)
reopen.TextSize = Ui.size(15)
reopen.Visible = false
local pad = Instance.new("UIPadding")
pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
pad.Parent = reopen
Device.name(reopen, "look", "Change your look")
Ui.fit(reopen)

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0, 0.5)
panel.Position = UDim2.new(0, 24, 0.5, 0)
panel.Size = UDim2.fromOffset(340, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.Visible = false
Ui.style(panel, 12)
-- It is tall, so on a small screen it shrinks until all of it shows.
local size = Instance.new("UIScale")
size.Parent = panel
local function fit()
	local tall = panel.AbsoluteSize.Y / size.Scale
	local view = gui.AbsoluteSize
	if tall > 0 and view.Y > 0 then
		size.Scale = math.clamp(math.min((view.Y * (if Ui.tv() then 0.92 else 1) - 12) / tall, view.X / 900), 0.45, Ui.grow())
	end
end
panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 5)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = panel
panel.Parent = gui
Ui.text(panel, 0, 20, true, "red").Text = "Who walks here?"
Ui.text(panel, 1, 14, false, "outline").Text = "Choose how you look, in clothing of the time. You can change it whenever you like."

local function strip(order: number, height: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, height)
	frame.LayoutOrder = order
	local across = Instance.new("UIListLayout")
	across.FillDirection = Enum.FillDirection.Horizontal
	across.VerticalAlignment = Enum.VerticalAlignment.Center
	across.Padding = UDim.new(0, 7)
	across.SortOrder = Enum.SortOrder.LayoutOrder
	across.Parent = frame
	frame.Parent = panel
	return frame
end

-- One line of choices for each row: words for figures, squares for colours.
local lines: { { row: Looks.Row, label: TextLabel, holder: Frame, buttons: { [string]: TextButton } } } = {}
local bottom: Frame
-- With a controller, up and down go row by row and never skip one that shows.
local function link(bottomRow: Frame)
	local rows: { Frame } = {}
	for _, line in lines do
		if line.holder.Visible then
			table.insert(rows, line.holder)
		end
	end
	table.insert(rows, bottomRow)
	local function choices(row: Frame): { GuiButton }
		local found = {}
		for _, child in row:GetChildren() do
			if child:IsA("GuiButton") then
				table.insert(found, child)
			end
		end
		table.sort(found, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		return found
	end
	local function near(row: Frame?, n: number): GuiButton?
		local all = if row then choices(row) else {}
		return all[math.min(n, #all)]
	end
	for at, row in rows do
		local all = choices(row)
		for n, choice in all do
			choice.NextSelectionUp = near(rows[at - 1], n) or choice
			choice.NextSelectionDown = near(rows[at + 1], n) or choice
			choice.NextSelectionLeft = all[n - 1] or choice
			choice.NextSelectionRight = all[n + 1] or choice
		end
	end
end
local function show()
	for _, line in lines do
		local row = line.row
		local shown = row.only == nil or row.only == look.figure
		line.label.Visible, line.holder.Visible = shown, shown
		local chosen = Looks.option(row.id, look[row.id])
		line.label.Text = row.name .. ": " .. (if chosen then chosen.name else "")
		for id, choice in line.buttons do
			local edge = choice:FindFirstChildOfClass("UIStroke") :: UIStroke
			local on = id == look[row.id]
			edge.Thickness = if on then 4 else 1.5
			edge.Color = Ui.color(if on then "red" else "outline")
		end
	end
	link(bottom)
end
for i, row in Looks.ROWS do
	local label = Ui.text(panel, i * 2 + 1, 15, true, "outline")
	local holder = strip(i * 2 + 2, 34)
	holder.Name = row.id
	local buttons = {}
	for n, option in row.options do
		local choice = if option.color then button(holder, "", 26, 26) else button(holder, option.name, 90, 28)
		choice.Name = option.id
		choice.LayoutOrder = n
		if option.color then
			choice.BackgroundColor3 = Ui.color(option.color)
		end
		choice.Activated:Connect(function()
			look[row.id] = option.id
			show()
			remote:FireServer(look)
		end)
		buttons[option.id] = choice
	end
	lines[i] = { row = row, label = label, holder = holder, buttons = buttons }
end
bottom = strip(100, 42)
local left = button(bottom, "Turn left", 92, 34)
local right = button(bottom, "Turn right", 92, 34)
bottom.Name, left.Name, right.Name = "Bottom", "TurnLeft", "TurnRight"
local done = button(bottom, "Done", 108, 34)
done.Name = "Done"
done.BackgroundColor3 = Ui.color("leaf")
left.LayoutOrder, right.LayoutOrder, done.LayoutOrder = 1, 2, 3

-- While choosing, the view swings round to the character's face, and walking,
-- signs and the other panels wait.
local angle, wantAngle, near = 0, 0, 0
left.Activated:Connect(function()
	wantAngle += math.pi / 4
end)
right.Activated:Connect(function()
	wantAngle -= math.pi / 4
end)

local function quiet(on: boolean)
	ProximityPromptService.Enabled = not on
	for _, name in { "Goals", "Help", "Hud", "Signs", "Journal", "Touch" } do
		local other = playerGui:FindFirstChild(name)
		if other and other:IsA("ScreenGui") then
			other.Enabled = not on
		end
	end
	Device.walking(not on)
end

local function rootPart(): BasePart?
	local character = player.Character
	return (character and character:FindFirstChild("HumanoidRootPart")) :: BasePart?
end

local function frameFor(root: BasePart): CFrame
	local camera = workspace.CurrentCamera
	local facing = root.CFrame.Rotation * CFrame.Angles(0, angle, 0)
	local focus = root.Position + Vector3.new(0, 0.3, 0)
	local from = focus + facing:VectorToWorldSpace(Vector3.new(0, 0.6, -9.5))
	local straight = CFrame.lookAt(from, focus)
	-- Slide the view so the character stands in the space beside the panel.
	local size = camera.ViewportSize
	local covered = math.min(0.6, (panel.AbsolutePosition.X + panel.AbsoluteSize.X) / math.max(size.X, 1))
	local half = 9.5 * math.tan(math.rad(camera.FieldOfView) / 2) * size.X / math.max(size.Y, 1)
	return straight * CFrame.new(-covered * half, 0, 0)
end

local returning: CFrame? = nil
local function setOpen(on: boolean)
	if on == open then
		return
	end
	local camera = workspace.CurrentCamera
	open = on
	quiet(on)
	Ui.fade(panel, on)
	Device.focus(if on then done else nil)
	if on then
		returning = camera.CFrame
		angle, wantAngle, near = 0, 0, 0
		camera.CameraType = Enum.CameraType.Scriptable
		reopen.Visible = false
		show()
	else
		camera.CameraType = Enum.CameraType.Custom
		local root = rootPart()
		if root then -- back behind the character
			local target = root.Position + Vector3.new(0, 1.5, 0)
			camera.CFrame = CFrame.lookAt(target - root.CFrame.LookVector * 12 + Vector3.new(0, 4, 0), target)
		end
		reopen.Visible = role == nil
	end
end

RunService:BindToRenderStep("Maker", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not open then
		return
	end
	local root = rootPart()
	if root and returning then
		angle = Rules.follow(angle, wantAngle, 7, dt)
		near = math.min(1, near + dt / 0.9)
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable -- a new life sets it back
		camera.CFrame = returning:Lerp(frameFor(root), Rules.ease(near))
	end
end)

local function talking(): boolean
	local dialogue = playerGui:FindFirstChild("Dialogue")
	local box = dialogue and dialogue:FindFirstChildOfClass("Frame")
	return box ~= nil and box.Visible
end
local function ask()
	if open then
		remote:FireServer(look) -- "Done" counts as a choice, even unchanged
		setOpen(false)
	elseif role == nil and not talking() and rootPart() then
		setOpen(true)
	end
end
done.Activated:Connect(ask)
reopen.Activated:Connect(ask)
Device.on("look", function()
	if not (open and Device.kind() == "pad") then -- there the D-pad moves between the choices
		ask()
	end
end)
Device.on("back", function()
	if open then
		ask()
	end
end)

gui.Parent = playerGui
remote.OnClientEvent:Connect(function(view: any)
	look, role = table.clone(view.look), view.role
	if role then
		setOpen(false)
	elseif view.choose and not open then
		local character = player.Character or player.CharacterAdded:Wait()
		character:WaitForChild("HumanoidRootPart")
		task.wait(1) -- let the world fade in and the first camera settle
		if role == nil then -- a story may have begun meanwhile
			setOpen(true)
		end
	end
	reopen.Visible = role == nil and not open
	show()
end)

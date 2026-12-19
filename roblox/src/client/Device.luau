--!strict
-- What the player is using now: keys and mouse, a gamepad, or touch. Scripts ask
-- here for a press, a held button or the way to move, and never name a key.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local Keys = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Keys"))
local Palette = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Palette"))
local player = Players.LocalPlayer

local Device = {}

local held: { [string]: boolean } = {} -- touch buttons held down
local watchers: { (Keys.Kind) -> () } = {}

function Device.kind(): Keys.Kind
	-- In Studio a test may pretend to hold something else.
	local pretend = RunService:IsStudio() and player:GetAttribute("Pretend")
	if pretend then
		return pretend :: Keys.Kind
	end
	local using = UserInputService.PreferredInput
	return if using == Enum.PreferredInput.Gamepad then "pad" elseif using == Enum.PreferredInput.Touch then "touch" else "keys"
end

-- Calls back now, and again whenever the player picks up something else.
function Device.watch(changed: (Keys.Kind) -> ())
	table.insert(watchers, changed)
	changed(Device.kind())
end
local function tell()
	for _, changed in watchers do
		changed(Device.kind())
	end
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(tell)
player:GetAttributeChangedSignal("Pretend"):Connect(tell)

-- A PlayStation names its buttons differently.
pcall(function()
	Keys.sony = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonX) == "ButtonSquare"
end)

-- On a gamepad a button shows the picture of what to press, as that controller
-- has it, in the space left of its words.
local PICTURE = 26
function Device.picture(button: TextLabel | TextButton, action: string?): boolean
	local old = button:FindFirstChild("Picture")
	local inside = button:FindFirstChildOfClass("UIPadding")
	if old and inside then
		old:Destroy()
		inside.PaddingLeft -= UDim.new(0, PICTURE + 8)
	end
	local key = action and (Keys.ACTIONS[action] or Keys.WITNESS[action])
	if not key or not inside or Device.kind() ~= "pad" then
		return false
	end
	local ok, image = pcall(function()
		return UserInputService:GetImageForKeyCode((Enum.KeyCode :: any)[key.pad])
	end)
	if not ok or image == "" then
		return false
	end
	inside.PaddingLeft += UDim.new(0, PICTURE + 8)
	local picture = Instance.new("ImageLabel")
	picture.Name = "Picture"
	picture.BackgroundColor3 = Color3.fromRGB(Palette.rgb("outline")) -- the pictures are white
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 8)
	round.Parent = picture
	picture.AnchorPoint = Vector2.new(0, 0.5)
	picture.Position = UDim2.new(0, -PICTURE - 8, 0.5, 0)
	picture.Size = UDim2.fromOffset(PICTURE, PICTURE)
	picture.Image = image
	picture.ImageTransparency = button.TextTransparency
	button:GetPropertyChangedSignal("TextTransparency"):Connect(function() -- fades with the words
		picture.ImageTransparency = button.TextTransparency
	end)
	picture.Parent = button
	return true
end

-- Keeps a button's words right for the device, until it is destroyed.
function Device.name(button: TextLabel | TextButton, action: string, words: string)
	local function write()
		button.Text = if Device.picture(button, action) then words else Keys.label(action, words, Device.kind())
	end
	write()
	local a = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(write)
	local b = player:GetAttributeChangedSignal("Pretend"):Connect(write)
	button.Destroying:Once(function()
		a:Disconnect()
		b:Disconnect()
	end)
end

local pressed: { [string]: { () -> () } } = {}
function Device.on(action: string, act: () -> ())
	pressed[action] = pressed[action] or {}
	table.insert(pressed[action], act)
end
function Device.press(action: string) -- also from the touch buttons
	for _, act in pressed[action] or {} do
		task.spawn(act)
	end
end
local buttons: { [string]: boolean } = {} -- gamepad buttons held down
UserInputService.InputBegan:Connect(function(input, processed)
	buttons[input.KeyCode.Name] = true
	if processed then
		return
	end
	local code = input.KeyCode.Name
	for action, key in Keys.ACTIONS do
		if key.pad == code or table.find(key.keys, code) then
			Device.press(action)
		end
	end
	if code == Keys.BACK then
		Device.press("back")
	end
end)

UserInputService.InputEnded:Connect(function(input)
	local code = input.KeyCode.Name
	buttons[code] = nil
	for action, key in Keys.ACTIONS do
		if key.pad == code or table.find(key.keys, code) then
			Device.press(action .. " ended")
		end
	end
end)

function Device.hold(action: string, on: boolean)
	held[action] = on
end
function Device.held(action: string): boolean
	return held[action] == true
end
function Device.down(action: string): boolean
	local key = Keys.ACTIONS[action] or Keys.WITNESS[action]
	if held[action] then
		return true
	end
	for _, code in key.keys do
		if UserInputService:IsKeyDown((Enum.KeyCode :: any)[code]) then
			return true
		end
	end
	return buttons[key.pad] == true
end

-- Stops or allows walking. Newer versions of Roblox keep their controls in
-- StarterPlayer with a plain switch; older ones among the player's scripts.
function Device.walking(on: boolean)
	local module = player:WaitForChild("PlayerScripts"):FindFirstChild("PlayerModule") or StarterPlayer:FindFirstChild("PlayerModule")
	local ok, its = pcall(function()
		return require(module :: any) :: any
	end)
	if ok and its.ControlModule then
		its.ControlModule.Enabled = on
	elseif ok and its.GetControls then
		local controls = its:GetControls()
		if on then
			controls:Enable()
		else
			controls:Disable()
		end
	end
end
-- The way the player is pushing, level with the ground and as the camera sees
-- it: the same for keys, sticks and thumbs, and for every version of Roblox.
function Device.way(): Vector3
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if humanoid then humanoid.MoveDirection else Vector3.zero
end
-- How far a stick is pushed; small pushes count as none.
function Device.stick(code: Enum.KeyCode): Vector2
	for _, input in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
		if input.KeyCode == code then
			local at = Vector2.new(input.Position.X, input.Position.Y)
			return if at.Magnitude < 0.15 then Vector2.zero else at
		end
	end
	return Vector2.zero
end

-- With a gamepad one button is always chosen while a window is open; A presses
-- it, and the sticks and the D-pad move to the others. The choice never leaves
-- the window and is never lost, even when a controller is picked up midway.
local home: GuiObject? = nil -- where the choice returns to
local function windowOf(thing: Instance): Instance
	local at = thing
	while at.Parent and not at.Parent:IsA("ScreenGui") do
		at = at.Parent
	end
	return at
end
function Device.focus(button: GuiObject?)
	home = button
	if button == nil then
		GuiService.SelectedObject = nil
	elseif Device.kind() == "pad" then
		GuiService.SelectedObject = button
	end
end
RunService.Heartbeat:Connect(function()
	if not home or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then
		return
	end
	local at = GuiService.SelectedObject
	if not home.Parent then
		home = nil
	elseif Device.kind() ~= "pad" then
		if at then
			GuiService.SelectedObject = nil
		end
	elseif not at or not at:IsDescendantOf(windowOf(home)) then
		GuiService.SelectedObject = home
	end
end)

-- A thick edge round the chosen button, easy to see from across a room.
local edge = Instance.new("Frame")
edge.Name = "Chosen"
edge.BackgroundTransparency = 1
edge.Size = UDim2.fromScale(1, 1) -- flush, so that it never covers the line above
local round = Instance.new("UICorner")
round.CornerRadius = UDim.new(0, 10)
round.Parent = edge
local line = Instance.new("UIStroke")
line.Thickness = 5
line.Color = Color3.fromRGB(Palette.rgb("turquoise")) -- red already marks what is picked
line.Parent = edge;
(player:WaitForChild("PlayerGui") :: PlayerGui).SelectionImageObject = edge

-- A light touch in the hands, for something finished.
function Device.buzz()
	if Device.kind() == "pad" then
		pcall(function()
			local touch = Instance.new("HapticEffect")
			touch.Type = Enum.HapticEffectType.UINotification
			touch.Parent = workspace
			touch:Play()
			task.delay(1, touch.Destroy, touch)
		end)
	end
end

return Device

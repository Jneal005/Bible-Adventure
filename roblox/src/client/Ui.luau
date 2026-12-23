--!strict
-- Small helpers so every panel shares one look: cloth, brown edge, flat colour.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Palette = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Palette"))

local Ui = {}

function Ui.color(key: string): Color3
	local r, g, b = Palette.rgb(key)
	return Color3.fromRGB(r, g, b)
end

-- A television, seen from a sofa: everything is bigger, and nothing important is
-- near the edge, which some televisions cut off.
local EDGE = 0.05
function Ui.tv(): boolean
	if RunService:IsStudio() and Players.LocalPlayer:GetAttribute("PretendTV") then
		return true
	end
	return GuiService:IsTenFootInterface()
end
function Ui.grow(): number
	local tall = workspace.CurrentCamera.ViewportSize.Y
	return if Ui.tv() then math.clamp(tall / 720, 1, 3) else math.clamp(tall / 1200, 1, 2)
end
function Ui.size(size: number): number
	return if Ui.tv() then math.max(size, 16) else size
end
function Ui.safe(gui: ScreenGui)
	if Ui.tv() then
		local inside = Instance.new("UIPadding")
		inside.PaddingTop, inside.PaddingBottom = UDim.new(EDGE * 0.5, 0), UDim.new(EDGE, 0) -- Roblox keeps a strip free at the top
		inside.PaddingLeft, inside.PaddingRight = UDim.new(EDGE, 0), UDim.new(EDGE, 0)
		inside.Parent = gui
	end
end

-- Rounded, outlined look for any frame or button.
function Ui.style(target: GuiObject, padding: number)
	target.BackgroundColor3 = Ui.color("cloth")
	target.BackgroundTransparency = 0.05
	if Ui.tv() and target:IsA("GuiButton") then
		target.AutoButtonColor = false -- the chosen one has a thick edge instead of turning grey
	end
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = target
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Ui.color("outline")
	stroke.Thickness = 2
	stroke.Parent = target
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, padding), UDim.new(0, padding)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, padding + 4), UDim.new(0, padding + 4)
	pad.Parent = target
end

-- Fades a panel and everything in it in or out, instead of it popping. Calling
-- it again takes over from wherever the last fade had got to.
local FADES = { BackgroundTransparency = "GuiObject", TextTransparency = "TextLabel", Transparency = "UIStroke" }
local function fades(thing: Instance, property: string): boolean
	return thing:IsA(FADES[property]) or (property == "TextTransparency" and (thing:IsA("TextButton") or thing:IsA("TextBox")))
end
function Ui.fade(target: GuiObject, show: boolean, seconds: number?, after: (() -> ())?)
	local turn = (target:GetAttribute("FadeTurn") or 0) + 1
	target:SetAttribute("FadeTurn", turn)
	local info = TweenInfo.new(seconds or 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local hidden = not target.Visible
	local things = target:GetDescendants()
	table.insert(things, target)
	for _, thing in things do
		for property in FADES do
			if fades(thing, property) then
				local key = "Full" .. property
				local full = thing:GetAttribute(key)
				if full == nil then
					full = (thing :: any)[property]
					thing:SetAttribute(key, full)
					if show then -- new in this panel
						(thing :: any)[property] = 1
					end
				elseif show and hidden then
					(thing :: any)[property] = 1
				end
				TweenService:Create(thing, info, { [property] = if show then full else 1 } :: any):Play()
			end
		end
	end
	if show then
		target.Visible = true
	end
	task.delay(info.Time, function()
		if target:GetAttribute("FadeTurn") == turn then
			if not show then
				target.Visible = false
			end
			if after then
				after()
			end
		end
	end)
end

-- Shrinks a corner panel on small windows so it does not cover the world, and
-- makes it bigger on a television. "whole": never smaller than drawn.
function Ui.fit(target: GuiObject, whole: boolean?)
	local scale = Instance.new("UIScale")
	scale.Parent = target
	local camera = workspace.CurrentCamera
	local function update()
		local view = camera.ViewportSize
		local small = math.clamp(math.min(view.X / 900, view.Y / 600), if UserInputService.TouchEnabled then 0.8 else 0.6, 1) -- a finger needs room
		scale.Scale = if small < 1 and not whole then small else Ui.grow()
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
	update()
end

-- A bottom-centre panel that grows upward with its contents.
function Ui.bottomPanel(parent: Instance): Frame
	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 1)
	panel.Position = UDim2.new(0.5, 0, 1, -28)
	panel.Size = UDim2.new(0.9, 0, 0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Visible = false
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(560, math.huge)
	limit.Parent = panel
	Ui.style(panel, 12)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = panel
	panel.Parent = parent
	Ui.fit(panel, true)
	return panel
end

-- Keeps a label or button at least as tall as its words. Roblox's own automatic
-- size now and then stays a line short, and a verse must never be cut off.
local function scaleOf(thing: Instance): number
	local scale = 1
	local at: Instance? = thing
	while at and not at:IsA("PlayerGui") do
		local one = at:FindFirstChildOfClass("UIScale")
		scale *= if one then one.Scale else 1
		at = at.Parent
	end
	return math.max(scale, 0.1)
end
function Ui.whole(label: TextLabel | TextButton)
	local function measure()
		local pad = label:FindFirstChildOfClass("UIPadding")
		local across = if pad then pad.PaddingLeft.Offset + pad.PaddingRight.Offset else 0
		local down = if pad then pad.PaddingTop.Offset + pad.PaddingBottom.Offset else 0
		-- Measured at the size it is drawn, as letters don't grow evenly.
		local scale = scaleOf(label)
		local wide = label.AbsoluteSize.X - across * scale
		if wide > 20 then
			local room = Vector2.new(math.ceil(wide) + 1, 5000)
			local tall = if label.Text == ""
				then 0
				else math.ceil(TextService:GetTextSize(label.Text, math.round(label.TextSize * scale), label.Font, room).Y / scale) + down
			label.Size = UDim2.new(label.Size.X, UDim.new(0, tall))
		end
	end
	label:GetPropertyChangedSignal("Text"):Connect(measure)
	label:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
	measure()
end

function Ui.text(parent: Instance, order: number, size: number, bold: boolean, key: string): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.Font = if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium
	label.TextSize = Ui.size(size)
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextColor3 = Ui.color(key)
	label.LayoutOrder = order
	label.Text = ""
	label.Parent = parent
	Ui.whole(label)
	return label
end

return Ui

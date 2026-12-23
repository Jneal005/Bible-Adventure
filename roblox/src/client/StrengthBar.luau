--!strict
-- The bar that shows strength for hard work (Effort), on this player's screen.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Effort = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Effort"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local Bar = {}

local gui = Instance.new("ScreenGui")
gui.Name = "WorkStrength"
gui.ResetOnSpawn = false
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 14)
panel.Size = UDim2.fromOffset(240, 48)
panel.Visible = false
Ui.style(panel, 6)
Ui.fit(panel)
Ui.safe(gui)
panel.Parent = gui
Ui.text(panel, 1, 14, true, "outline").Text = "Strength"
local track = Instance.new("Frame")
track.Position = UDim2.new(0, 0, 1, -10)
track.Size = UDim2.new(1, 0, 0, 10)
track.BackgroundColor3 = Ui.color("stoneDark")
track.BorderSizePixel = 0
track.Parent = panel
local fill = Instance.new("Frame")
fill.BackgroundColor3 = Ui.color("leaf")
fill.BorderSizePixel = 0
fill.Size = UDim2.fromScale(1, 1)
fill.Parent = track
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local effort = Effort.new(0)

function Bar.show(on: boolean)
	if on then
		effort = Effort.new(os.clock())
	end
	if on ~= panel.Visible then
		Ui.fade(panel, on)
	end
end
function Bar.left(left: number)
	effort = { left = left, at = os.clock() }
end

RunService.PreRender:Connect(function()
	if panel.Visible then
		local share = Effort.left(effort, os.clock()) / Effort.FULL
		fill.Size = UDim2.fromScale(share, 1)
		fill.BackgroundColor3 = Ui.color(if share * Effort.FULL < Effort.STROKE then "red" else "leaf")
	end
end)

return Bar

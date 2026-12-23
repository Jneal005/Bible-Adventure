--!strict
-- How thirsty the player is, on their own screen (EXO 15:22, "they went three
-- days in the wilderness, and found no water"). It only shows: nobody faints.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Ui = require(script.Parent:WaitForChild("Ui"))

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "Thirst", false
local panel = Instance.new("Frame")
panel.AnchorPoint, panel.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 14)
panel.Size, panel.Visible = UDim2.fromOffset(240, 48), false
Ui.style(panel, 6)
Ui.fit(panel)
Ui.safe(gui)
panel.Parent = gui
local name = Ui.text(panel, 1, 14, true, "outline")
local track = Instance.new("Frame")
track.Position, track.Size = UDim2.new(0, 0, 1, -10), UDim2.new(1, 0, 0, 10)
track.BackgroundColor3, track.BorderSizePixel = Ui.color("stoneDark"), 0
track.Parent = panel
local fill = Instance.new("Frame")
fill.Size, fill.BorderSizePixel = UDim2.fromScale(1, 1), 0
fill.Parent = track
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local from, to, began, seconds = 1, 1, 0, 1

RunService.PreRender:Connect(function()
	if panel.Visible then
		local share = from + (to - from) * math.clamp((os.clock() - began) / seconds, 0, 1)
		fill.Size = UDim2.fromScale(share, 1)
		fill.BackgroundColor3 = Ui.color(if share < 0.3 then "red" else "turquoise")
		local words = if share < 0.3 then "Water: your mouth is dry" else "Water"
		if name.Text ~= words then
			name.Text = words
		end
	end
end)

-- { to = 0 to 1, seconds }, or nothing to take it away.
return function(view: any?)
	if not view or not view.to then
		if panel.Visible then
			Ui.fade(panel, false, 0.8)
		end
		return
	end
	local now = os.clock()
	if panel.Visible then
		from += (to - from) * math.clamp((now - began) / seconds, 0, 1)
	else
		from = view.from or 1
		Ui.fade(panel, true)
	end
	to, began, seconds = view.to, now, math.max(0.1, view.seconds or 1)
end

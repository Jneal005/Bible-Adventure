--!strict
-- A ring that closes on each beat of a song, for clapping and the timbrel (EXO
-- 15:20). Every press counts, on the beat or not; on the beat it shines.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Ui = require(script.Parent:WaitForChild("Ui"))

local Beat = {}
local gui: ScreenGui? = nil
local going: RBXScriptConnection? = nil
local ring: Frame, drum: Frame, word: TextLabel
local every, began, shone = 1, 0, -10
local SIZE = 74

local function circle(parent: Instance, size: number): (Frame, UIStroke)
	local made = Instance.new("Frame")
	made.AnchorPoint, made.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	made.Size, made.BackgroundTransparency = UDim2.fromOffset(size, size), 1
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = made
	local stroke = Instance.new("UIStroke")
	stroke.Thickness, stroke.Color = 4, Ui.color("outline")
	stroke.Parent = made
	made.Parent = parent
	return made, stroke
end

function Beat.begin(seconds: number?)
	if going then
		going:Disconnect()
		going = nil
	end
	if gui then
		gui:Destroy()
		gui = nil
	end
	if not seconds then
		return
	end
	every, began, shone = seconds, os.clock(), -10
	local made = Instance.new("ScreenGui")
	made.Name, made.ResetOnSpawn = "Beat", false
	local place = Instance.new("Frame")
	place.AnchorPoint, place.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.78)
	place.Size, place.BackgroundTransparency = UDim2.fromOffset(SIZE * 2, SIZE * 2), 1
	local scale = Instance.new("UIScale")
	scale.Scale = Ui.grow()
	scale.Parent = place
	place.Parent = made
	drum = circle(place, SIZE)
	drum.BackgroundColor3, drum.BackgroundTransparency = Ui.color("cloth"), 0.1
	local stroke: UIStroke
	ring, stroke = circle(place, SIZE * 2)
	stroke.Color = Ui.color("yellow")
	word = Instance.new("TextLabel")
	word.BackgroundTransparency, word.Size = 1, UDim2.fromScale(1, 1)
	word.Font, word.TextSize, word.TextColor3 = Enum.Font.GothamBold, Ui.size(15), Ui.color("outline")
	word.Text = ""
	word.Parent = drum
	made.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = made
	going = RunService.PreRender:Connect(function()
		local now = os.clock()
		local t = ((now - began) / every) % 1
		ring.Size = UDim2.fromOffset(SIZE * (2 - t), SIZE * (2 - t))
		local shine = math.max(0, 1 - (now - shone) * 3)
		drum.BackgroundColor3 = Ui.color("cloth"):Lerp(Ui.color("yellow"), shine)
		drum.Size = UDim2.fromOffset(SIZE * (1 + 0.14 * shine), SIZE * (1 + 0.14 * shine))
		if shine == 0 then
			word.Text = ""
		end
	end)
end

function Beat.hit()
	if not going then
		return
	end
	local t = ((os.clock() - began) / every) % 1
	if math.min(t, 1 - t) < 0.24 then
		shone = os.clock()
		word.Text = "Yes!"
	end
end

return Beat

--!strict
-- Seeing through your own eyes locks the mouse to the middle of the screen.
-- While you read or talk this holds the view still, which frees the mouse, so
-- the window's buttons can be clicked. The character maker has its own camera.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local WINDOWS = { "Journal", "Dialogue", "Story" }

local function windowOpen(): boolean
	for _, name in WINDOWS do
		local gui = playerGui:FindFirstChild(name)
		local window = gui and (gui:FindFirstChild("Window") or gui:FindFirstChildOfClass("Frame")) :: Frame?
		if window and window.Visible then
			return true
		end
	end
	return false
end

local left: CFrame? = nil -- as it was left a frame ago
local held: CFrame? = nil -- the view, measured from the body, while a window is open
RunService:BindToRenderStep("FreePointer", Enum.RenderPriority.Camera.Value + 1, function()
	local camera = workspace.CurrentCamera
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root and player.CameraMode == Enum.CameraMode.LockFirstPerson and windowOpen() then
		if not held and camera.CameraType == Enum.CameraType.Custom then
			held = camera.CFrame - root.Position
			left = camera.CFrame
			camera.CameraType = Enum.CameraType.Scriptable
		end
		if held then
			if camera.CFrame ~= left then -- the story has turned the eyes to something
				held = camera.CFrame - root.Position
			end
			camera.CFrame = held + root.Position
			left = camera.CFrame
		end
	elseif held then
		held = nil
		camera.CameraType = Enum.CameraType.Custom
	end
end)

--!strict
-- The view in GEN 1: an unseen witness with no body, no light and no power. It
-- can only move and look.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local MotionRules = require(Shared:WaitForChild("MotionRules"))
local NewLand = require(Shared:WaitForChild("NewLand"))

local Device = require(script.Parent:WaitForChild("Device"))

local S = Layout.STUDS_PER_METRE
local PACE, FAST = 6, 13 -- metres a second
local TURN = 0.0045 -- radians for each step of the mouse
local THUMB = 0.008 -- radians for each step of a thumb
local STICK = 2.2 -- radians a second with a gamepad
local ARROWS = 1.3 -- radians a second with the arrow keys
local CENTRE = Vector3.new(NewLand.ORIGIN[1], 0, NewLand.ORIGIN[2])

local Witness = {}

Witness.at = Vector3.new(NewLand.START[1], NewLand.FIRST_SEA + 1.6, NewLand.START[2]) -- metres from the land's middle
Witness.free = false
local yaw, pitch = 0, -0.04
local speed = Vector3.zero
local running = false
local turning: { yaw: number, pitch: number, began: number, seconds: number, fromYaw: number, fromPitch: number }? = nil
local limits: () -> (number, number) = function()
	return -100, 100
end

local function windowOpen(): boolean
	local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, name in { "Story", "Journal" } do
		local its = gui:FindFirstChild(name)
		local window = its and (its:FindFirstChild("Window") or its:FindFirstChild("Panel")) :: Frame?
		if window and window.Visible then
			return true
		end
	end
	return false
end

-- A finger that comes down on the right of the screen looks round.
local dragged = Vector2.zero
local looking: InputObject? = nil
UserInputService.TouchStarted:Connect(function(touch, processed)
	if not processed and touch.Position.X > workspace.CurrentCamera.ViewportSize.X * 0.4 then
		looking = touch
	elseif looking == touch then
		looking = nil
	end
end)
UserInputService.TouchMoved:Connect(function(touch)
	if touch == looking then
		dragged += Vector2.new(touch.Delta.X, touch.Delta.Y)
	end
end)
UserInputService.TouchEnded:Connect(function(touch)
	if touch == looking then
		looking = nil
	end
end)

local function down(key: Enum.KeyCode): number
	return if UserInputService:IsKeyDown(key) then 1 else 0
end

function Witness.look(): Vector3
	return CFrame.fromOrientation(pitch, yaw, 0).LookVector
end

local function step(dt: number)
	local typing = UserInputService:GetFocusedTextBox() ~= nil
	local reading = windowOpen()
	UserInputService.MouseBehavior = if reading then Enum.MouseBehavior.Default else Enum.MouseBehavior.LockCenter
	if turning then
		local t = MotionRules.ease((os.clock() - turning.began) / turning.seconds)
		yaw = turning.fromYaw + ((turning.yaw - turning.fromYaw + math.pi) % (math.pi * 2) - math.pi) * t
		pitch = turning.fromPitch + (turning.pitch - turning.fromPitch) * t
		if t >= 1 then
			turning = nil
		end
	elseif not reading then
		-- A finger is also told to the game as a mouse: count it once.
		local delta = if Device.kind() == "touch" then Vector2.zero else UserInputService:GetMouseDelta()
		yaw -= delta.X * TURN
		local stick = Device.stick(Enum.KeyCode.Thumbstick2) * STICK * dt
		yaw -= stick.X + dragged.X * THUMB
		pitch += stick.Y - dragged.Y * THUMB
		yaw += (down(Enum.KeyCode.Left) - down(Enum.KeyCode.Right)) * ARROWS * dt
		pitch = math.clamp(pitch - delta.Y * TURN + (down(Enum.KeyCode.Up) - down(Enum.KeyCode.Down)) * ARROWS * dt, -1.45, 1.45)
	end
	dragged = Vector2.zero
	local want = Vector3.zero
	if Witness.free and not typing then
		want = Device.way()
		want += Vector3.yAxis * ((if Device.down("rise") then 1 else 0) - (if Device.down("sink") then 1 else 0))
		if want.Magnitude > 0.05 then
			want = want.Unit * math.min(1, want.Magnitude) * (if Device.down("run") then FAST else PACE)
		end
	end
	speed = speed:Lerp(want, 1 - math.exp(-4 * dt)) -- a soft start and stop
	local at = Witness.at + speed * dt
	local out = Vector3.new(at.X, 0, at.Z)
	if out.Magnitude > NewLand.REACH then
		out = out.Unit * NewLand.REACH
	end
	Witness.at = Vector3.new(out.X, at.Y, out.Z)
	local low, high = limits()
	Witness.at = Vector3.new(out.X, math.clamp(at.Y, low, high), out.Z)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.new((CENTRE + Witness.at) * S) * CFrame.fromOrientation(pitch, yaw, 0)
end

-- "bounds" gives the lowest and highest the witness can be where it is now.
function Witness.start(bounds: () -> (number, number))
	limits = bounds
	if not running then
		running = true
		Witness.at = Vector3.new(NewLand.START[1], Witness.at.Y, NewLand.START[2])
		yaw, pitch = 0, -0.04
		RunService:BindToRenderStep("Witness", Enum.RenderPriority.Camera.Value + 2, step)
	end
end

function Witness.stop()
	if running then
		running = false
		RunService:UnbindFromRenderStep("Witness")
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end
end

function Witness.running(): boolean
	return running
end

-- Turns toward a point (metres from the land's middle).
function Witness.turn(to: Vector3, seconds: number)
	local way = (to - Witness.at).Unit
	turning = { yaw = math.atan2(-way.X, -way.Z), pitch = math.asin(way.Y), began = os.clock(), seconds = seconds, fromYaw = yaw, fromPitch = pitch }
end

return Witness

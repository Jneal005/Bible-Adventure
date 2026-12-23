--!strict
-- The bite of NUM 21:6 on the player's own screen: the world swims and the walk is
-- slow. Only one thing helps: turning the eyes to the serpent of brass on its
-- pole (NUM 21:8, "when he looketh upon it, shall live"). Nobody dies of it here.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))

local S = Layout.STUDS_PER_METRE
local SLOW = 0.5 -- how fast one walks, beside well people
local BLUR, NEAR = 15, 45 -- NEAR: metres from which the pole can be beheld
local FULL, EDGE = math.cos(math.rad(13)), math.cos(math.rad(50)) -- how straight one must look
local LOOKS = 1.6 -- seconds of looking

local player = Players.LocalPlayer
local blur, tint = Instance.new("BlurEffect"), Instance.new("ColorCorrectionEffect")
blur.Name, blur.Size, blur.Enabled = "Bite", 0, false
tint.Name, tint.Enabled = "BiteTint", false
blur.Parent, tint.Parent = Lighting, Lighting

local going: RBXScriptConnection? = nil

-- { land, at = { x, z }, high, event }: "at" is where the pole stands, once it is
-- there to be looked at. Nothing takes the bite away.
return function(view: any?)
	if going then
		going:Disconnect()
		going = nil
	end
	blur.Enabled, tint.Enabled = view ~= nil, view ~= nil
	if not view then
		if player:GetAttribute("Slow") == SLOW then
			player:SetAttribute("Slow", nil)
		end
		return
	end
	player:SetAttribute("Slow", SLOW)
	local began, looked, told = os.clock(), 0, false
	local target: Vector3? = nil
	if view.at then
		local x, y, z = Lands.point(view.land, { view.at[1], view.at[2] })
		target = Vector3.new(x, y + (view.high or 5), z) * S
	end
	going = RunService.PreRender:Connect(function(dt)
		local now = os.clock() - began
		local clear = 0
		if target and not told then
			local camera = workspace.CurrentCamera
			local to = target - camera.CFrame.Position
			local straight = if to.Magnitude < NEAR * S then camera.CFrame.LookVector:Dot(to.Unit) else -1
			clear = math.clamp((straight - EDGE) / (FULL - EDGE), 0, 1) -- it grows clearer as the eyes come round
			looked = if straight > FULL then looked + dt else math.max(0, looked - dt)
			if looked > LOOKS then
				told = true;
				(ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Story") :: RemoteEvent):FireServer("beheld", view.event)
			end
		end
		local left = if told then 0 else 1 - 0.65 * clear - 0.3 * math.clamp(looked / LOOKS, 0, 1)
		local swim = math.clamp(now / 2, 0, 1) * left
		blur.Size += (BLUR * swim * (0.85 + 0.15 * math.sin(now * 2.1)) - blur.Size) * math.min(1, dt * 5)
		tint.Saturation = -0.45 * swim
		tint.Brightness = -0.05 * swim
	end)
end

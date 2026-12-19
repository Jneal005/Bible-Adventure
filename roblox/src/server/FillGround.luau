--!strict
-- Turns a height function (metres) into Roblox terrain around a place, a little
-- at a time. Used by the garden and the field outside it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Layout = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TestAreaLayout"))

local S = Layout.STUDS_PER_METRE
local CELL = 4 -- studs; the size of Roblox's terrain blocks
local RISE = 2 -- Roblox draws sloping ground this many studs above what it is given (measured)
local STRIP = 16

type Kind = (x: number, z: number, height: number) -> Enum.Material

return function(origin: { number }, size: number, heightAt: (number, number) -> number, kindAt: Kind, river: boolean, low: number?, high: number?)
	local LOW, HIGH = low or -4, high or 12 -- cells below and above height 0
	-- The middle, on the edge between two blocks.
	local midX = math.round(origin[1] * S / CELL) * CELL
	local midZ = math.round(origin[2] * S / CELL) * CELL
	local shiftX, shiftZ = midX - origin[1] * S, midZ - origin[2] * S
	local reach = math.ceil(size * S / CELL) -- blocks from the middle to the edge
	for first = -reach, reach - 1, STRIP do
		local wide = math.min(STRIP, reach - first)
		local material, solid, water = {}, {}, {}
		for i = 1, wide do
			material[i], solid[i], water[i] = {}, {}, {}
			for j = 1, HIGH - LOW do
				material[i][j], solid[i][j], water[i][j] = table.create(reach * 2), table.create(reach * 2), table.create(reach * 2)
			end
			for k = 1, reach * 2 do
				local x = ((first + i - 1 + 0.5) * CELL + shiftX) / S
				local z = ((k - 0.5 - reach) * CELL + shiftZ) / S
				local height = heightAt(x, z)
				local kind = kindAt(x, z, height)
				for j = 1, HIGH - LOW do
					local floor = (LOW + j - 1) * CELL
					local full = math.clamp((height * S - RISE - floor) / CELL, 0, 1)
					material[i][j][k] = if full > 0 then kind else Enum.Material.Air
					solid[i][j][k] = full
					water[i][j][k] = if river and floor < 0 and full < 1 then 1 else 0
				end
			end
		end
		local from = Vector3.new(midX + first * CELL, LOW * CELL, midZ - reach * CELL)
		workspace.Terrain:WriteVoxelChannels(
			Region3.new(from, from + Vector3.new(wide, HIGH - LOW, reach * 2) * CELL),
			CELL,
			{ SolidMaterial = material, SolidOccupancy = solid, LiquidOccupancy = water }
		)
		task.wait() -- so nobody already playing feels it
	end
end

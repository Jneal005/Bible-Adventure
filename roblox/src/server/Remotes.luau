--!strict
-- The one place that makes RemoteEvents, so scripts can start in any order.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = Instance.new("Folder")
folder.Name = "Remotes"
folder.Parent = ReplicatedStorage

local Remotes = {}

function Remotes.event(name: string): RemoteEvent
	local found = folder:FindFirstChild(name)
	if found then
		return found :: RemoteEvent
	end
	local event = Instance.new("RemoteEvent")
	event.Name = name
	event.Parent = folder
	return event
end

return Remotes

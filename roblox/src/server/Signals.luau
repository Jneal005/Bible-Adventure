--!strict
-- Lets one server script ask another for something without depending on it.

local heard: { [string]: { (...any) -> () } } = {}
local Signals = {}

function Signals.on(name: string, fn: (...any) -> ())
	heard[name] = heard[name] or {}
	table.insert(heard[name], fn)
end

function Signals.fire(name: string, ...: any)
	for _, fn in heard[name] or {} do
		task.spawn(fn, ...)
	end
end

return Signals

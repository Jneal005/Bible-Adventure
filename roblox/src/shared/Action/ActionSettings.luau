--!strict
-- How hard the action is, and the choices that let more people play it. Pure.
-- None of this is used in Genesis 1-3, where there is no conflict.

export type Level = { name: string, hurt: number, beastSpeed: number, notice: number, window: number, regen: number }
export type Choices = {
	level: string,
	toggleGuard: boolean, -- press once to guard, instead of holding
	toggleCrouch: boolean,
	wideTiming: boolean, -- more time to roll or turn a blow
	easyAim: boolean, -- turn to face the nearest danger when striking
	calmCamera: boolean, -- no shaking
	signs: boolean, -- a shape and a word over each danger, never colour alone
}

local Settings = {}

Settings.ORDER = { "story", "gentle", "steady", "bold" }
Settings.LEVELS = {
	story = { name = "Story: nothing can hurt you", hurt = 0, beastSpeed = 0.8, notice = 0.6, window = 1.8, regen = 1.5 },
	gentle = { name = "Gentle", hurt = 0.5, beastSpeed = 0.88, notice = 0.8, window = 1.4, regen = 1.2 },
	steady = { name = "Steady", hurt = 1, beastSpeed = 1, notice = 1, window = 1, regen = 1 },
	bold = { name = "Bold", hurt = 1.5, beastSpeed = 1.12, notice = 1.25, window = 0.8, regen = 0.9 },
} :: { [string]: Level }

function Settings.fresh(): Choices
	return { level = "gentle", toggleGuard = false, toggleCrouch = true, wideTiming = false, easyAim = true, calmCamera = false, signs = true }
end

-- Anything a player's computer sends: only known choices, of the right kind.
function Settings.clean(raw: any): Choices
	local choices: any = Settings.fresh()
	if type(raw) == "table" then
		for key, usual in choices do
			if type(raw[key]) == type(usual) then
				choices[key] = raw[key]
			end
		end
	end
	if not Settings.LEVELS[choices.level] then
		choices.level = Settings.fresh().level
	end
	return choices
end

-- The numbers the rules use.
function Settings.numbers(choices: Choices): Level
	local level = table.clone(Settings.LEVELS[choices.level])
	if choices.wideTiming then
		level.window *= 1.5
	end
	return level
end

return Settings

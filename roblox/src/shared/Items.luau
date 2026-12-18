--!strict
-- Things the player can carry, as plain data.

export type Item = { name: string, order: number, max: number, label: string }

local Items: { [string]: Item } = {
	-- Water was carried in animal skins (for example Genesis 21:14, "a bottle of
	-- water" in the KJV). This one is an ordinary object, not one from scripture.
	water = { name = "Skin of water", order = 1, max = 1, label = "Creative reconstruction" },
}

return Items

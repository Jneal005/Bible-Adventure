--!strict
-- The people a story brings on, who can walk. One drawing with different faces,
-- ages and clothes. How anyone looked is Creative reconstruction; the text does
-- not describe them. Metres, facing +Z, between the feet. Legs, arms and head
-- move the way an animal's do (Creature), so one walk serves all.

local Folk = {}

export type Person = {
	tunic: string,
	mantle: string?,
	skin: string?,
	hair: string?,
	beard: string?, -- its colour; nothing means none
	woman: boolean?,
	scale: number?, -- children are smaller, with a larger head
	holds: string?, -- "staff", "stick", "basket", "baby", "wood" (on the back), "firepot" or "pitcher" (on the shoulder)
	vail: any?, -- GEN 24:65; "face" hides all of it (EXO 34:33)
	shines: boolean?, -- "the skin of his face shone" (EXO 34:30)
	holy: boolean?, -- the ephod, breastplate and golden plate (EXO 39:2-31)
	limp: boolean?, -- "he halted upon his thigh" (GEN 32:31)
	dark: boolean?, -- only a shape at night (GEN 32:24)
	fleece: boolean?, -- "the skins of the kids" on hands and neck (GEN 27:16)
	skins: boolean?, -- a coat of skins, with wool at the hem (GEN 3:21)
	scarf: string?,
	arms: any?, -- "up", or 1 or -1 for one of them
	hood: boolean?,
	wig: boolean?, -- an Egyptian cut of black hair, with no scarf or shawl
	nemes: boolean?, -- the striped head-cloth of a king of Egypt
	shaven: boolean?, -- a bare head, as Egyptian priests had
	locks: boolean?, -- "the seven locks of my head" (JDG 16:13), never cut (JDG 13:5)
	giant: boolean?, -- "six cubits and a span" (1SA 17:4), about three metres
	blindfold: boolean?, -- a cloth over the eyes; what was done to them is never drawn (JDG 16:21)
	collar: { string }?, -- rows of beads round the neck
	bands: { string }?, -- woven round the hem, as in the Beni Hasan painting (period guide)
}

Folk.STRIDE = 0.75
Folk.PACE = 1.5 -- metres a second, an easy walk
Folk.WHO = {
	-- Genesis 4. The family wears skins, as GEN 3:21 left them.
	Adam = { tunic = "coat", skins = true, skin = "skin3", hair = "hair", beard = "hairLight", holds = "stick" },
	EveWalking = { tunic = "coat", skins = true, skin = "skin3", woman = true },
	BoyCain = { tunic = "coat", skins = true, skin = "skin4", scale = 0.6 },
	BoyAbel = { tunic = "coatLight", skins = true, skin = "skin3", scale = 0.52 },
	YouthCain = { tunic = "coat", skins = true, skin = "skin4", scale = 0.82, holds = "stick" },
	YouthAbel = { tunic = "coatLight", skins = true, skin = "skin3", scale = 0.76, holds = "staff" },
	Cain = { tunic = "coat", skins = true, skin = "skin4", beard = "hair" },
	CainWithFruit = { tunic = "coat", skins = true, skin = "skin4", beard = "hair", holds = "basket" },
	Abel = { tunic = "coatLight", skins = true, skin = "skin3", holds = "staff" },
	-- Genesis 6-9. Eight went in; the player is Japheth (GEN 7:13).
	Noah = { tunic = "cloth", mantle = "wool", skin = "skin4", hair = "dove", beard = "white", holds = "staff" },
	NoahsWife = { tunic = "woolTan", mantle = "redPale", skin = "skin4", hair = "doveDark", woman = true },
	Shem = { tunic = "woolTan", mantle = "indigo", skin = "skin4", beard = "hair" },
	Ham = { tunic = "woolLight", mantle = "red", skin = "skin5", beard = "hair" },
	ShemsWife = { tunic = "cloth", mantle = "bluePale", skin = "skin5", woman = true },
	HamsWife = { tunic = "redPale", mantle = "wool", skin = "skin6", woman = true },
	JaphethsWife = { tunic = "cloth", mantle = "yellow", skin = "skin3", woman = true },
	-- Genesis 11. All added; none is named and none is told anything by God.
	Parent = { tunic = "cloth", mantle = "doorBlue", skin = "skin4", woman = true },
	Sibling = { tunic = "cloth", mantle = "doorBlue", skin = "skin4", scale = 0.6 },
	Builder1 = { tunic = "woolTan", skin = "skin5", beard = "hair", scarf = "cloth" },
	Builder2 = { tunic = "cloth", skin = "skin4", scarf = "red" },
	Builder3 = { tunic = "wool", skin = "skin6", beard = "hair" },
	Builder4 = { tunic = "bluePale", skin = "skin3", scarf = "cloth" },
	Builder5 = { tunic = "redPale", skin = "skin5", beard = "hairLight" },
	Trader = { tunic = "yellow", mantle = "indigo", skin = "skin4", beard = "hair", scarf = "indigo", holds = "basket" },
	Weaver = { tunic = "indigo", mantle = "cloth", skin = "skin5", woman = true },
	Potter = { tunic = "wool", mantle = "redPale", skin = "skin6", woman = true },
	Child1 = { tunic = "yellow", skin = "skin5", scale = 0.58 },
	Child2 = { tunic = "bluePale", skin = "skin4", scale = 0.62 },
	-- Genesis 12 onward. The named say only their KJV words. The rest are added:
	-- herdmen and "the souls that they had gotten in Haran" (GEN 12:5).
	Abram = { tunic = "cloth", mantle = "red", skin = "skin4", hair = "dove", beard = "doveDark", holds = "staff", bands = { "red", "indigo", "red" }, scarf = "cloth" },
	Sarai = { tunic = "redPale", mantle = "bluePale", skin = "skin3", woman = true, bands = { "cloth", "red", "yellow" } },
	Lot = { tunic = "woolTan", mantle = "indigo", skin = "skin4", beard = "hair", bands = { "indigo", "cloth", "indigo" }, scarf = "yellow" },
	HerdA1 = { tunic = "wool", mantle = "red", skin = "skin5", beard = "hair", holds = "staff", bands = { "cloth", "red" }, scarf = "cloth" },
	HerdA2 = { tunic = "woolLight", skin = "skin6", scarf = "red", holds = "staff", bands = { "red", "cloth" } },
	HerdL1 = { tunic = "woolTan", mantle = "indigo", skin = "skin4", beard = "hairLight", holds = "staff", bands = { "indigo", "yellow" }, scarf = "indigo" },
	HerdL2 = { tunic = "wool", skin = "skin5", beard = "hair", scarf = "yellow", holds = "staff", bands = { "yellow", "indigo" } },
	HerdL3 = { tunic = "woolDark", mantle = "yellow", skin = "skin6", beard = "hair", scarf = "indigo", bands = { "yellow", "indigo" } },
	CampWoman = { tunic = "yellow", mantle = "redPale", skin = "skin5", woman = true, bands = { "red", "cloth", "indigo" } },
	CampWoman2 = { tunic = "bluePale", mantle = "cloth", skin = "skin6", woman = true, bands = { "indigo", "yellow", "indigo" } },
	CampGirl = { tunic = "redPale", skin = "skin5", scale = 0.6, bands = { "yellow", "red" } },
	-- Genesis 14 to 19. The kings' men are added; so are the captives besides Lot.
	KingMan1 = { tunic = "woolDark", mantle = "red", skin = "skin5", beard = "hair", holds = "spear", bands = { "yellow", "red", "yellow" }, scarf = "leather" },
	KingMan2 = { tunic = "red", skin = "skin4", beard = "hair", holds = "spear", bands = { "indigo", "yellow" }, scarf = "woolDark" },
	Captive1 = { tunic = "bluePale", mantle = "woolTan", skin = "skin5", woman = true, bands = { "cloth", "indigo" } },
	Captive2 = { tunic = "woolLight", mantle = "yellow", skin = "skin6", woman = true, bands = { "red" } },
	Captive3 = { tunic = "wool", skin = "skin4", hair = "white", beard = "white", bands = { "cloth" } },
	-- "three men" (GEN 18:2) and "two angels" whom the text also calls "the men"
	-- (GEN 19:1, 12): travellers with covered heads, alike, and nothing more.
	Stranger = { tunic = "woolLight", mantle = "cloth", skin = "skin5", beard = "hair", holds = "staff", bands = { "woolTan" }, scarf = "cloth", hood = true },
	LotsWife = { tunic = "woolTan", mantle = "redPale", skin = "skin4", woman = true, bands = { "cloth", "red", "cloth" } },
	LotsDaughter1 = { tunic = "yellow", mantle = "indigo", skin = "skin4", woman = true, scale = 0.94, bands = { "red", "cloth" } },
	LotsDaughter2 = { tunic = "bluePale", mantle = "yellow", skin = "skin4", woman = true, scale = 0.9, bands = { "indigo" } },
	SonInLaw1 = { tunic = "indigo", mantle = "yellow", skin = "skin4", beard = "hair", bands = { "red", "yellow", "red" }, scarf = "red" },
	SonInLaw2 = { tunic = "redPale", mantle = "doorBlue", skin = "skin5", beard = "hairLight", bands = { "cloth", "indigo" } },
	-- Genesis 21-22. Nothing says how old Isaac was on the mountain; "the lad" is
	-- drawn as a youth, smaller than his father.
	Abraham = { tunic = "cloth", mantle = "red", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "red", "indigo", "red" }, scarf = "cloth" },
	AbrahamFire = { tunic = "cloth", mantle = "red", skin = "skin4", hair = "white", beard = "white", holds = "firepot", bands = { "red", "indigo", "red" }, scarf = "cloth" },
	Sarah = { tunic = "redPale", mantle = "bluePale", skin = "skin3", hair = "dove", woman = true, bands = { "cloth", "red", "yellow" } },
	SarahBaby = { tunic = "redPale", mantle = "bluePale", skin = "skin3", hair = "dove", woman = true, holds = "baby", bands = { "cloth", "red", "yellow" } },
	IsaacSmall = { tunic = "bluePale", skin = "skin3", scale = 0.48, bands = { "red" } },
	IsaacBoy = { tunic = "bluePale", skin = "skin3", scale = 0.64, bands = { "red", "cloth" } },
	Isaac = { tunic = "bluePale", mantle = "cloth", skin = "skin3", scale = 0.86, bands = { "red", "cloth" } },
	IsaacWood = { tunic = "bluePale", skin = "skin3", scale = 0.86, holds = "wood", bands = { "red", "cloth" } },
	YoungMan = { tunic = "woolLight", mantle = "yellow", skin = "skin5", hair = "hairLight", holds = "staff", bands = { "indigo", "cloth" } },
	-- Genesis 24. The servant has no name in the chapter, so he has none here.
	Servant = { tunic = "woolTan", mantle = "indigo", skin = "skin5", hair = "dove", beard = "dove", holds = "staff", bands = { "red", "cloth", "red" }, scarf = "woolLight" },
	IsaacMan = { tunic = "bluePale", mantle = "cloth", skin = "skin3", beard = "hair", bands = { "red", "cloth" }, scarf = "cloth" },
	Rebekah = { tunic = "yellow", mantle = "doorBlue", skin = "skin3", woman = true, bands = { "red", "cloth", "red" } },
	RebekahPitcher = { tunic = "yellow", mantle = "doorBlue", skin = "skin3", woman = true, holds = "pitcher", bands = { "red", "cloth", "red" } },
	RebekahVail = { tunic = "yellow", mantle = "doorBlue", skin = "skin3", woman = true, vail = true, bands = { "red", "cloth", "red" } },
	Laban = { tunic = "cloth", mantle = "doorBlue", skin = "skin4", beard = "hair", bands = { "yellow", "red", "yellow" }, scarf = "red" },
	Bethuel = { tunic = "woolLight", mantle = "red", skin = "skin4", hair = "white", beard = "dove", holds = "staff", bands = { "indigo", "red" } },
	HerMother = { tunic = "bluePale", mantle = "woolTan", skin = "skin4", hair = "dove", woman = true, bands = { "red", "yellow" } },
	-- Genesis 25 to 28.
	IsaacOld = { tunic = "bluePale", mantle = "cloth", skin = "skin3", hair = "white", beard = "white", bands = { "red", "cloth" } },
	RebekahOlder = { tunic = "yellow", mantle = "doorBlue", skin = "skin3", hair = "dove", woman = true, bands = { "red", "cloth", "red" } },
	Esau = { tunic = "red", mantle = "woolDark", skin = "skin4", hair = "hairRed", beard = "hairRed", holds = "stick", bands = { "yellow", "indigo" } },
	EsauVenison = { tunic = "red", mantle = "woolDark", skin = "skin4", hair = "hairRed", beard = "hairRed", holds = "basket", bands = { "yellow", "indigo" } },
	Jacob = { tunic = "cloth", mantle = "indigo", skin = "skin3", bands = { "indigo", "red" } },
	JacobEsau = { tunic = "red", mantle = "woolDark", skin = "skin3", fleece = true, holds = "basket", bands = { "yellow", "indigo" } },
	JacobGoing = { tunic = "cloth", mantle = "indigo", skin = "skin3", holds = "staff", bands = { "indigo", "red" }, scarf = "cloth" },
	-- Genesis 29 to 33.
	JacobMan = { tunic = "cloth", mantle = "indigo", skin = "skin3", beard = "hair", holds = "staff", bands = { "indigo", "red" }, scarf = "cloth" },
	JacobLimp = { tunic = "cloth", mantle = "indigo", skin = "skin3", beard = "hair", holds = "staff", bands = { "indigo", "red" }, scarf = "cloth", limp = true },
	Rachel = { tunic = "bluePale", mantle = "red", skin = "skin3", woman = true, holds = "staff", bands = { "yellow", "cloth" } },
	Leah = { tunic = "woolTan", mantle = "indigo", skin = "skin4", woman = true, bands = { "cloth", "yellow", "cloth" } },
	Handmaid1 = { tunic = "cloth", mantle = "redPale", skin = "skin5", woman = true, bands = { "indigo" } }, -- Zilpah
	Handmaid2 = { tunic = "yellow", mantle = "woolTan", skin = "skin6", woman = true, bands = { "red" } }, -- Bilhah
	LabanSon1 = { tunic = "cloth", mantle = "red", skin = "skin4", beard = "hair", holds = "staff", bands = { "yellow", "red" }, scarf = "red" },
	LabanSon2 = { tunic = "woolLight", mantle = "doorBlue", skin = "skin4", holds = "staff", bands = { "red", "yellow" }, scarf = "doorBlue" },
	Son1 = { tunic = "woolTan", skin = "skin4", scale = 0.74, bands = { "indigo", "red" } },
	Son2 = { tunic = "cloth", mantle = "bluePale", skin = "skin3", scale = 0.68, bands = { "red" } },
	Son3 = { tunic = "woolLight", skin = "skin5", scale = 0.62, bands = { "cloth", "yellow" } },
	Son4 = { tunic = "redPale", skin = "skin4", scale = 0.56, bands = { "indigo" } },
	JosephSmall = { tunic = "yellow", skin = "skin3", scale = 0.5, bands = { "red", "indigo" } },
	EsauMan1 = { tunic = "woolDark", mantle = "red", skin = "skin5", beard = "hair", holds = "staff", bands = { "yellow" }, scarf = "red" },
	EsauMan2 = { tunic = "red", mantle = "wool", skin = "skin4", beard = "hairRed", holds = "staff", bands = { "cloth" }, scarf = "woolTan" },
	NightShape = { tunic = "abyss", mantle = "abyss", skin = "abyss", dark = true },
	Nurse = { tunic = "woolTan", mantle = "wool", skin = "skin5", hair = "doveDark", woman = true, bands = { "cloth" } },
	Damsel = { tunic = "redPale", mantle = "cloth", skin = "skin4", woman = true, bands = { "indigo", "yellow" } },
	Damsel2 = { tunic = "cloth", mantle = "yellow", skin = "skin6", woman = true, holds = "pitcher", bands = { "red", "indigo" } },
	Driver = { tunic = "wool", skin = "skin6", beard = "hair", scarf = "yellow", holds = "stick", bands = { "red", "cloth" } },
	Driver2 = { tunic = "woolLight", mantle = "woolTan", skin = "skin5", scarf = "cloth", holds = "stick", bands = { "cloth", "red" } },
	CampBoy = { tunic = "woolLight", skin = "skin4", scale = 0.66, holds = "stick", bands = { "red", "cloth" } },
	-- Genesis 37 to 40. The player is Joseph, seen only in others' dreams of him.
	JacobOld = { tunic = "cloth", mantle = "indigo", skin = "skin3", hair = "white", beard = "white", holds = "staff", bands = { "indigo", "red" }, scarf = "cloth", limp = true },
	Reuben = { tunic = "woolTan", mantle = "red", skin = "skin4", beard = "hair", holds = "staff", bands = { "red", "indigo" }, scarf = "red" },
	Judah = { tunic = "cloth", mantle = "yellow", skin = "skin4", beard = "hair", holds = "staff", bands = { "yellow", "red" }, scarf = "indigo" },
	Brother1 = { tunic = "red", skin = "skin4", beard = "hair", bands = { "red", "cloth" }, scarf = "woolLight" },
	Brother2 = { tunic = "woolTan", mantle = "indigo", skin = "skin5", beard = "hair", bands = { "cloth", "red" }, scarf = "cloth" },
	Brother3 = { tunic = "wool", mantle = "yellow", skin = "skin4", beard = "hairLight", holds = "staff", bands = { "indigo", "yellow" }, scarf = "red" },
	Brother4 = { tunic = "cloth", mantle = "woolDark", skin = "skin5", beard = "hair", bands = { "red", "cloth" }, scarf = "indigo" },
	Brother5 = { tunic = "bluePale", mantle = "woolTan", skin = "skin3", bands = { "cloth", "red" } },
	Brother6 = { tunic = "woolLight", mantle = "red", skin = "skin6", beard = "hair", holds = "staff", bands = { "indigo", "yellow" }, scarf = "yellow" },
	Brother7 = { tunic = "yellow", mantle = "wool", skin = "skin4", bands = { "red", "cloth" }, scarf = "cloth" },
	Brother8 = { tunic = "redPale", mantle = "indigo", skin = "skin5", beard = "hairLight", bands = { "cloth", "red" } },
	BrotherCoat = { tunic = "wool", mantle = "yellow", skin = "skin4", beard = "hairLight", holds = "coat", bands = { "cloth", "red" }, scarf = "red" },
	Benjamin = { tunic = "bluePale", skin = "skin3", scale = 0.55, bands = { "red" } },
	CertainMan = { tunic = "woolLight", mantle = "bluePale", skin = "skin5", hair = "dove", beard = "dove", holds = "stick", bands = { "cloth", "indigo" }, scarf = "woolTan" },
	Ishmeelite1 = { tunic = "indigo", mantle = "woolTan", skin = "skin5", beard = "hair", holds = "stick", bands = { "yellow", "cloth", "yellow" }, scarf = "cloth" },
	Ishmeelite2 = { tunic = "yellow", mantle = "woolDark", skin = "skin6", beard = "hair", holds = "stick", bands = { "red", "indigo" }, scarf = "red" },
	Midianite1 = { tunic = "redPale", mantle = "indigo", skin = "skin5", beard = "hair", bands = { "cloth", "yellow" }, scarf = "yellow" },
	Midianite2 = { tunic = "woolLight", mantle = "red", skin = "skin4", beard = "hairLight", holds = "staff", bands = { "indigo", "cloth" }, scarf = "indigo" },
	-- Egypt: white linen, and wigs for people of rank.
	Potiphar = { tunic = "linen", skin = "skin5", wig = true, collar = { "turquoise", "gold", "indigo" }, holds = "stick", bands = { "gold" } },
	PotipharsWife = { tunic = "linen", skin = "skin4", wig = true, woman = true, collar = { "red", "turquoise", "gold" } },
	EgServant1 = { tunic = "linen", skin = "skin5", wig = true },
	EgServant2 = { tunic = "linenShade", skin = "skin6", wig = true, holds = "basket" },
	EgServant3 = { tunic = "linen", skin = "skin4", wig = true, holds = "pitcher" },
	EgMaid1 = { tunic = "linen", skin = "skin5", wig = true, woman = true, collar = { "turquoise" } },
	EgMaid2 = { tunic = "linenShade", skin = "skin6", wig = true, woman = true, holds = "basket" },
	EgGuard = { tunic = "linenShade", skin = "skin6", wig = true, holds = "staff", collar = { "leather" } },
	EgGuard2 = { tunic = "linen", skin = "skin5", wig = true, holds = "staff", collar = { "leather" } },
	EgReaper1 = { tunic = "linenShade", skin = "skin6", wig = true, holds = "stick" },
	EgReaper2 = { tunic = "linen", skin = "skin5", wig = true, holds = "basket" },
	PrisonKeeper = { tunic = "linen", skin = "skin6", wig = true, beard = "wig", holds = "stick", collar = { "indigo", "leather" } },
	Butler = { tunic = "linen", skin = "skin5", wig = true, collar = { "gold", "red", "gold" }, bands = { "red" } },
	Baker = { tunic = "linen", skin = "skin4", wig = true, collar = { "gold", "indigo" }, bands = { "yellow" } },
	Prisoner1 = { tunic = "woolLight", skin = "skin5", beard = "hair" },
	Prisoner2 = { tunic = "woolTan", skin = "skin6" },
	Prisoner4 = { tunic = "woolDark", skin = "skin5", beard = "hairLight" },
	Prisoner5 = { tunic = "linenShade", skin = "skin6", wig = true },
	Prisoner3 = { tunic = "wool", skin = "skin4", hair = "dove", beard = "dove" },
	-- Genesis 41 to 50. The player is an added scribe, and Joseph is seen from outside.
	Pharaoh = { tunic = "linen", skin = "skin5", nemes = true, collar = { "gold", "indigo", "red", "gold" }, holds = "stick", bands = { "gold", "turquoise" } },
	JosephCalled = { tunic = "linen", skin = "skin3" }, -- "he shaved himself, and changed his raiment" (GEN 41:14)
	JosephLord = { tunic = "linen", skin = "skin3", wig = true, collar = { "gold", "gold", "turquoise", "gold" }, bands = { "gold", "turquoise" } }, -- GEN 41:42
	Asenath = { tunic = "linen", skin = "skin4", wig = true, woman = true, collar = { "turquoise", "gold", "red" }, bands = { "turquoise" } },
	JosephsSon1 = { tunic = "linen", skin = "skin4", scale = 0.56, wig = true },
	JosephsSon2 = { tunic = "linenShade", skin = "skin4", scale = 0.46, wig = true },
	Magician1 = { tunic = "linen", skin = "skin5", shaven = true, collar = { "turquoise" } },
	Magician2 = { tunic = "linenShade", skin = "skin4", shaven = true, holds = "stick", collar = { "indigo" } },
	Steward = { tunic = "linen", skin = "skin6", wig = true, holds = "stick", collar = { "turquoise", "red", "turquoise" }, bands = { "turquoise" } },
	Interpreter = { tunic = "linenShade", skin = "skin4", wig = true, collar = { "indigo", "cloth" } },
	EgScribe = { tunic = "linen", skin = "skin5", wig = true, collar = { "red" } },
	EgFarmer1 = { tunic = "linenShade", skin = "skin6", shaven = true },
	EgFarmer2 = { tunic = "linen", skin = "skin5", wig = true, holds = "stick" },
	EgFarmer3 = { tunic = "linenShade", skin = "skin5", wig = true, holds = "basket" },
	EgBoy = { tunic = "linen", skin = "skin6", shaven = true, scale = 0.6 },
	BenjaminLad = { tunic = "bluePale", mantle = "cloth", skin = "skin3", scale = 0.9, bands = { "red", "cloth" } }, -- Benjamin, grown: "the lad" (GEN 44:30)
	-- Exodus 1 and 2. Wool worn thin, with one woven band; white linen for Egypt.
	HebMan1 = { tunic = "woolTan", skin = "skin4", beard = "hair", bands = { "red" }, scarf = "cloth" },
	HebMan2 = { tunic = "wool", skin = "skin5", beard = "hair", bands = { "cloth" } },
	HebMan3 = { tunic = "woolLight", skin = "skin4", hair = "dove", beard = "dove", bands = { "indigo" }, scarf = "woolTan" },
	HebMan4 = { tunic = "cloth", skin = "skin5", beard = "hairLight", bands = { "woolTan", "red" }, scarf = "red" },
	HebWoman1 = { tunic = "woolTan", mantle = "bluePale", skin = "skin4", woman = true, bands = { "red", "cloth" } },
	HebWoman2 = { tunic = "cloth", mantle = "redPale", skin = "skin5", woman = true, holds = "pitcher", bands = { "indigo" } },
	HebBoy = { tunic = "woolLight", skin = "skin4", scale = 0.6, bands = { "red" } },
	HebElder = { tunic = "wool", mantle = "woolDark", skin = "skin5", hair = "white", beard = "white", holds = "stick", bands = { "woolTan" }, scarf = "woolLight" },
	HebGirl = { tunic = "bluePale", skin = "skin5", scale = 0.56, bands = { "cloth" } },
	Taskmaster1 = { tunic = "linen", skin = "skin4", wig = true, holds = "stick", collar = { "leather", "red" } },
	Taskmaster2 = { tunic = "linenShade", skin = "skin5", wig = true, holds = "stick", collar = { "leather" } },
	Shiphrah = { tunic = "cloth", mantle = "indigo", skin = "skin4", hair = "dove", woman = true, bands = { "red", "indigo" } },
	Puah = { tunic = "yellow", mantle = "woolTan", skin = "skin5", woman = true, holds = "firepot", bands = { "indigo" } },
	MiriamOld = { tunic = "yellow", mantle = "red", skin = "skin4", woman = true, holds = "timbrel", bands = { "red", "cloth", "red" } }, -- "Miriam the prophetess" (EXO 15:20)
	Timbrel1 = { tunic = "bluePale", mantle = "cloth", skin = "skin5", woman = true, holds = "timbrel", bands = { "indigo", "cloth" } },
	Timbrel2 = { tunic = "redPale", mantle = "woolLight", skin = "skin4", woman = true, holds = "timbrel", bands = { "red" } },
	Timbrel3 = { tunic = "woolLight", mantle = "indigoLight", skin = "skin3", woman = true, holds = "timbrel", bands = { "yellow", "indigo" } },
	HebOld = { tunic = "woolLight", mantle = "indigo", skin = "skin4", hair = "dove", beard = "dove", holds = "staff", bands = { "cloth", "red" }, scarf = "cloth" },
	Miriam = { tunic = "yellow", skin = "skin4", scale = 0.66, bands = { "red", "cloth", "red" } }, -- "his sister" (EXO 2:4)
	MosesMother = { tunic = "woolTan", mantle = "red", skin = "skin4", woman = true, bands = { "yellow", "cloth" } },
	MosesMotherArk = { tunic = "woolTan", mantle = "red", skin = "skin4", woman = true, holds = "ark", bands = { "yellow", "cloth" } },
	MosesMotherBabe = { tunic = "woolTan", mantle = "red", skin = "skin4", woman = true, holds = "baby", bands = { "yellow", "cloth" } },
	PharaohsDaughter = { tunic = "linen", skin = "skin5", wig = true, woman = true, collar = { "gold", "turquoise", "red", "gold" }, bands = { "gold", "turquoise" } },
	PharaohsDaughterBabe = { tunic = "linen", skin = "skin5", wig = true, woman = true, holds = "baby", collar = { "gold", "turquoise", "red", "gold" }, bands = { "gold", "turquoise" } },
	MosesSmall = { tunic = "woolLight", skin = "skin4", scale = 0.5, bands = { "yellow", "red" } },
	MosesPrince = { tunic = "linen", skin = "skin4", wig = true, collar = { "gold", "turquoise" }, bands = { "turquoise" } }, -- "An Egyptian", the sisters thought (EXO 2:19)
	MosesMidian = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", beard = "hair", holds = "staff", bands = { "red", "cloth" }, scarf = "cloth" },
	Reuel = { tunic = "cloth", mantle = "yellow", skin = "skin5", hair = "white", beard = "white", holds = "staff", bands = { "red", "indigo", "red" }, scarf = "woolLight" }, -- also called Jethro (EXO 3:1)
	MosesOld = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "dove", beard = "dove", holds = "staff", bands = { "red", "cloth" }, scarf = "cloth" }, -- fourscore years old (EXO 7:7)
	MosesUp = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "dove", beard = "dove", holds = "staff", arms = "up", bands = { "red", "cloth" }, scarf = "cloth" },
	AaronHold = { tunic = "cloth", mantle = "doorBlue", skin = "skin4", hair = "dove", beard = "dove", arms = 1, bands = { "yellow", "red" }, scarf = "woolLight" }, -- EXO 17:12, "the one on the one side"
	Hur = { tunic = "linenShade", mantle = "red", skin = "skin5", hair = "dove", beard = "dove", bands = { "indigo", "red" }, scarf = "yellow" },
	HurHold = { tunic = "linenShade", mantle = "red", skin = "skin5", hair = "dove", beard = "dove", arms = -1, bands = { "indigo", "red" }, scarf = "yellow" }, -- "and the other on the other side"
	Joshua = { tunic = "red", mantle = "woolLight", skin = "skin4", beard = "hair", holds = "spear", bands = { "cloth", "indigo", "cloth" }, scarf = "indigo" }, -- EXO 17:9, "a young man" (EXO 33:11)
	AmalekMan1 = { tunic = "woolDark", mantle = "coat", skin = "skin5", beard = "hair", holds = "spear", bands = { "flameDeep" }, scarf = "coat" },
	AmalekMan2 = { tunic = "coat", skin = "skin6", beard = "hair", holds = "spear", bands = { "wool", "flameDeep" }, scarf = "woolDark" },
	AaronRod = { tunic = "cloth", mantle = "doorBlue", skin = "skin4", hair = "dove", beard = "dove", holds = "staff", bands = { "yellow", "red" }, scarf = "woolLight" },
	PharaohExodus = { tunic = "linen", skin = "skin6", nemes = true, collar = { "red", "gold", "turquoise", "gold" }, holds = "stick", bands = { "red", "gold" } }, -- another king than Joseph's (EXO 1:8)
	-- Exodus 32 to 40, and Leviticus 16.
	MosesTables = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "dove", beard = "dove", holds = "tables", bands = { "red", "cloth" }, scarf = "cloth" },
	MosesPlain = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "dove", beard = "dove", bands = { "red", "cloth" }, scarf = "cloth" },
	MosesShines = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "dove", beard = "dove", holds = "tables", shines = true, bands = { "red", "cloth" }, scarf = "cloth" },
	MosesVail = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "dove", vail = "face", bands = { "red", "cloth" }, scarf = "cloth" },
	Bezaleel = { tunic = "cloth", mantle = "red", skin = "skin5", beard = "hair", holds = "stick", bands = { "yellow", "indigo", "yellow" }, scarf = "red" }, -- EXO 31:2; 35:30
	Aholiab = { tunic = "bluePale", mantle = "grapeFruit", skin = "skin4", beard = "hairLight", bands = { "indigo", "red", "indigo" }, scarf = "yellow" }, -- EXO 35:34
	AaronHoly = { tunic = "doorBlue", skin = "skin4", hair = "dove", beard = "dove", holy = true, bands = { "gold", "red" }, scarf = "linen" },
	AaronLinen = { tunic = "linen", skin = "skin4", hair = "dove", beard = "dove", scarf = "white" }, -- "the holy linen coat" (LEV 16:4)
	AaronCenser = { tunic = "linen", skin = "skin4", hair = "dove", beard = "dove", holds = "firepot", scarf = "white" }, -- LEV 16:12
	AaronsSon = { tunic = "linen", skin = "skin5", beard = "hair", bands = { "indigo" }, scarf = "linen" },
	Aaron = { tunic = "cloth", mantle = "doorBlue", skin = "skin4", hair = "dove", beard = "dove", bands = { "yellow", "red" }, scarf = "woolLight" },
	Zipporah = { tunic = "redPale", mantle = "indigo", skin = "skin5", woman = true, bands = { "yellow", "indigo", "yellow" } },
	ZipporahBabe = { tunic = "redPale", mantle = "indigo", skin = "skin5", woman = true, holds = "baby", bands = { "yellow", "indigo", "yellow" } },
	MidDaughter1 = { tunic = "indigo", mantle = "yellow", skin = "skin5", woman = true, bands = { "red", "yellow" } },
	MidDaughter2 = { tunic = "yellow", mantle = "red", skin = "skin6", woman = true, bands = { "indigo" } },
	MidDaughter3 = { tunic = "cloth", mantle = "doorBlue", skin = "skin5", woman = true, bands = { "red" } },
	MidDaughter4 = { tunic = "woolTan", mantle = "bluePale", skin = "skin4", woman = true, scale = 0.94, bands = { "red", "cloth" } },
	MidDaughter5 = { tunic = "red", mantle = "woolLight", skin = "skin5", woman = true, scale = 0.9, bands = { "yellow" } },
	MidDaughter6 = { tunic = "bluePale", mantle = "redPale", skin = "skin6", woman = true, scale = 0.84, bands = { "cloth", "indigo" } },
	MidShepherd1 = { tunic = "woolDark", mantle = "wool", skin = "skin6", beard = "hair", holds = "staff", bands = { "red" }, scarf = "leather" },
	MidShepherd2 = { tunic = "wool", skin = "skin5", beard = "hair", holds = "staff", bands = { "yellow" }, scarf = "woolDark" },
	MidShepherd3 = { tunic = "red", mantle = "woolDark", skin = "skin5", beard = "hairLight", holds = "staff", bands = { "indigo" }, scarf = "wool" },
	-- Numbers 13 to 21. The twelve men are named in NUM 13:4-15; how they looked is ours.
	Caleb = { tunic = "yellow", mantle = "woolDark", skin = "skin4", beard = "hair", bands = { "red", "cloth", "red" }, scarf = "red" },
	Oshea = { tunic = "red", mantle = "woolLight", skin = "skin4", beard = "hair", bands = { "cloth", "indigo", "cloth" }, scarf = "indigo" }, -- Jehoshua, NUM 13:16; Joshua without his spear
	Shammua = { tunic = "woolTan", mantle = "indigo", skin = "skin5", beard = "hair", bands = { "red", "cloth" }, scarf = "cloth" },
	Shaphat = { tunic = "cloth", mantle = "red", skin = "skin4", beard = "hairLight", bands = { "indigo", "yellow" }, scarf = "yellow" },
	Igal = { tunic = "bluePale", mantle = "wool", skin = "skin5", beard = "hair", bands = { "yellow", "red" }, scarf = "red" },
	Palti = { tunic = "redPale", mantle = "indigoLight", skin = "skin4", beard = "hair", bands = { "cloth", "woolTan" }, scarf = "woolTan" },
	Gaddiel = { tunic = "woolLight", mantle = "doorBlue", skin = "skin5", hair = "dove", beard = "dove", bands = { "red", "indigo" }, scarf = "indigo" },
	Gaddi = { tunic = "wool", mantle = "yellow", skin = "skin4", beard = "hair", bands = { "red", "cloth" }, scarf = "cloth" },
	Ammiel = { tunic = "linenShade", mantle = "grapeFruit", skin = "skin6", beard = "hair", bands = { "yellow", "red" }, scarf = "red" },
	Sethur = { tunic = "red", mantle = "woolDark", skin = "skin5", beard = "hairLight", bands = { "cloth", "woolLight" }, scarf = "woolLight" },
	Nahbi = { tunic = "indigoLight", mantle = "cloth", skin = "skin4", beard = "hair", bands = { "red", "yellow" }, scarf = "yellow" },
	Geuel = { tunic = "woolTan", mantle = "leafDark", skin = "skin5", beard = "hair", bands = { "yellow", "indigo" }, scarf = "indigo" },
	SpyMan = { tunic = "woolLight", mantle = "doorBlue", skin = "skin5", beard = "hairLight", bands = { "red", "cloth" }, scarf = "cloth" }, -- one of the twelve; the text does not say who bore the grapes
	SpyManBear = { tunic = "woolLight", mantle = "doorBlue", skin = "skin5", beard = "hairLight", arms = 1, bands = { "red", "cloth" }, scarf = "cloth" }, -- one arm up to the staff
	CanaanMan1 = { tunic = "redPale", mantle = "grapeFruit", skin = "skin5", beard = "hair", holds = "spear", bands = { "yellow", "grapeFruit", "yellow" }, scarf = "cloth" },
	CanaanMan2 = { tunic = "cloth", mantle = "leafDark", skin = "skin6", beard = "hair", holds = "spear", bands = { "red", "leafDark" }, scarf = "yellow" },
	CanaanWoman = { tunic = "yellow", mantle = "grapeFruit", skin = "skin5", woman = true, holds = "basket", bands = { "red" } },
	AnakSon1 = { tunic = "grapeFruit", mantle = "flameDeep", skin = "skin5", beard = "hair", holds = "spear", bands = { "gold", "red", "gold" }, collar = { "gold", "red" } }, -- NUM 13:22, 33; drawn at their size by the scene
	AnakSon2 = { tunic = "leafDark", mantle = "red", skin = "skin6", beard = "hair", holds = "stick", bands = { "gold", "cloth" }, collar = { "gold" } },
	MosesAged = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "red", "cloth" }, scarf = "cloth" }, -- near the end of the forty years
	MosesAgedUp = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "white", beard = "white", holds = "staff", arms = "up", bands = { "red", "cloth" }, scarf = "cloth" },
	AaronAged = { tunic = "cloth", mantle = "doorBlue", skin = "skin4", hair = "white", beard = "white", bands = { "yellow", "red" }, scarf = "woolLight" },
	-- Numbers 22 to 24.
	-- Joshua 2 to 6.
	JoshuaAged = { tunic = "red", mantle = "woolLight", skin = "skin4", hair = "dove", beard = "dove", holds = "spear", bands = { "cloth", "indigo", "cloth" }, scarf = "indigo" },
	-- Job. How any of them looked is not told; his sores are not drawn (JOB 2:7).
	Job = { tunic = "cloth", mantle = "indigo", skin = "skin4", hair = "doveDark", beard = "dove", holds = "staff", bands = { "red", "yellow", "red" }, scarf = "yellow" },
	JobMourning = { tunic = "woolTan", skin = "skin4", shaven = true }, -- "rent his mantle, and shaved his head" (JOB 1:20)
	JobAged = { tunic = "cloth", mantle = "indigo", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "yellow", "red", "yellow" }, scarf = "red" },
	JobWife = { tunic = "bluePale", mantle = "woolTan", skin = "skin5", hair = "doveDark", woman = true, bands = { "cloth" } },
	JobSon1 = { tunic = "red", skin = "skin4", beard = "hair", bands = { "yellow" }, scarf = "cloth" },
	JobSon2 = { tunic = "yellow", skin = "skin5", beard = "hair", bands = { "indigo" }, scarf = "red" },
	JobDaughter1 = { tunic = "redPale", mantle = "yellow", skin = "skin4", woman = true, bands = { "red", "cloth" } }, -- "so fair" (JOB 42:15)
	JobDaughter2 = { tunic = "cloth", mantle = "indigoLight", skin = "skin5", woman = true, bands = { "indigo", "yellow" } },
	JobDaughter3 = { tunic = "yellow", mantle = "leaf", skin = "skin4", woman = true, bands = { "cloth", "red" } },
	Eliphaz = { tunic = "woolLight", skin = "skin5", hair = "white", beard = "white", bands = { "indigo" } }, -- "rent every one his mantle" (JOB 2:12)
	Bildad = { tunic = "redPale", skin = "skin4", hair = "dove", beard = "dove", bands = { "woolDark" } },
	Zophar = { tunic = "leafDark", skin = "skin6", beard = "hair", bands = { "cloth" } },
	UzMan1 = { tunic = "woolDark", skin = "skin5", beard = "hair", holds = "stick", scarf = "cloth" },
	UzMan2 = { tunic = "wool", skin = "skin6", beard = "hair", bands = { "red" }, scarf = "woolTan" },
	UzMan3 = { tunic = "woolTan", skin = "skin4", beard = "hairLight", scarf = "red" },
	JoshuaOld = { tunic = "red", mantle = "woolLight", skin = "skin4", hair = "white", beard = "white", holds = "stick", bands = { "cloth", "indigo", "cloth" }, scarf = "indigo" }, -- JOS 24
	CalebAged = { tunic = "indigoLight", mantle = "woolTan", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "red", "cloth", "red" }, scarf = "red" }, -- "fourscore and five years old" (JOS 14:10)
	GibeonMan1 = { tunic = "leafDark", skin = "skin5", beard = "hair", holds = "stick", bands = { "yellow" }, scarf = "woolLight" },
	GibeonMan2 = { tunic = "cloth", mantle = "leafDark", skin = "skin6", beard = "dove", hair = "dove", bands = { "red" }, scarf = "redPale" },
	AmoriteMan1 = { tunic = "flameDeep", mantle = "woolDark", skin = "skin5", beard = "hair", holds = "spear", bands = { "indigo" }, scarf = "woolDark" },
	AmoriteMan2 = { tunic = "woolDark", mantle = "flameDeep", skin = "skin6", beard = "hair", holds = "spear", bands = { "yellow" }, scarf = "flameDeep" },
	Rahab = { tunic = "doorBlue", mantle = "redPale", skin = "skin5", woman = true, bands = { "red", "yellow", "red" } },
	RahabFather = { tunic = "cloth", mantle = "woolDark", skin = "skin6", hair = "dove", beard = "dove", holds = "stick", bands = { "yellow" }, scarf = "redPale" },
	RahabMother = { tunic = "woolTan", mantle = "indigoLight", skin = "skin5", woman = true, bands = { "yellow", "red" } },
	RahabBrother = { tunic = "yellow", skin = "skin5", beard = "hair", bands = { "red", "indigo" }, scarf = "woolLight" },
	KingsMan = { tunic = "grapeFruit", skin = "skin6", beard = "hair", holds = "spear", bands = { "yellow" }, scarf = "red" }, -- "the king of Jericho sent" (JOS 2:3)
	PriestHorn = { tunic = "linen", skin = "skin4", beard = "hair", holds = "horn", bands = { "indigo" }, scarf = "white" },
	StoneMan1 = { tunic = "woolTan", skin = "skin4", beard = "hair", holds = "rock", bands = { "red" }, scarf = "cloth" },
	StoneMan2 = { tunic = "indigoLight", skin = "skin5", beard = "hair", holds = "rock", bands = { "cloth" }, scarf = "redPale" },
	StoneMan3 = { tunic = "woolLight", skin = "skin4", beard = "hairLight", holds = "rock", bands = { "indigo" }, scarf = "woolTan" },
	HostCaptain = { tunic = "white", skin = "skin4", holds = "sword", scale = 1.08, dark = true }, -- JOS 5:14; only a shape, and no face
	Balaam = { tunic = "doorBlue", mantle = "yellow", skin = "skin5", hair = "dove", beard = "dove", holds = "staff", bands = { "yellow", "red", "yellow" }, scarf = "red" },
	Balak = { tunic = "red", mantle = "grapeFruit", skin = "skin5", beard = "hair", holds = "stick", bands = { "gold", "yellow", "gold" }, collar = { "gold", "yellow" }, scarf = "gold" },
	MoabPrince1 = { tunic = "grapeFruit", mantle = "yellow", skin = "skin5", beard = "hair", bands = { "gold", "red" }, collar = { "gold" }, scarf = "red" },
	MoabPrince2 = { tunic = "flameDeep", mantle = "woolLight", skin = "skin6", beard = "hairLight", bands = { "yellow", "indigo" }, collar = { "gold" }, scarf = "cloth" },
	MidianElder = { tunic = "indigo", mantle = "woolDark", skin = "skin6", hair = "white", beard = "white", holds = "staff", bands = { "yellow" }, scarf = "woolLight" },
	BalaamMan = { tunic = "woolTan", skin = "skin5", beard = "hair", bands = { "doorBlue", "yellow" }, scarf = "doorBlue" }, -- the other of "his two servants" (NUM 22:22)
	-- Ruth. How any of them looked is not told.
	Naomi = { tunic = "woolTan", mantle = "woolDark", skin = "skin5", hair = "dove", woman = true, bands = { "cloth" } }, -- "call me Mara" (RUT 1:20)
	NaomiBaby = { tunic = "woolTan", mantle = "bluePale", skin = "skin5", hair = "dove", woman = true, holds = "baby", bands = { "red", "cloth" } }, -- RUT 4:16
	Ruth = { tunic = "redPale", mantle = "indigoLight", skin = "skin6", woman = true, bands = { "yellow", "red" } }, -- "Ruth the Moabitess" (RUT 2:2)
	RuthGleaning = { tunic = "redPale", mantle = "indigoLight", skin = "skin6", woman = true, holds = "basket", bands = { "yellow", "red" } },
	Orpah = { tunic = "doorBlue", mantle = "woolLight", skin = "skin6", woman = true, bands = { "red" } },
	Boaz = { tunic = "cloth", mantle = "indigo", skin = "skin4", hair = "dove", beard = "dove", holds = "staff", bands = { "yellow", "red", "yellow" }, scarf = "yellow" }, -- "a mighty man of wealth" (RUT 2:1)
	Kinsman = { tunic = "woolLight", mantle = "grapeFruit", skin = "skin5", beard = "hair", bands = { "indigo" }, scarf = "woolTan" }, -- "such a one" (RUT 4:1); his name is not told
	Overseer = { tunic = "woolTan", mantle = "woolDark", skin = "skin4", beard = "hairLight", holds = "stick", bands = { "red" }, scarf = "cloth" }, -- RUT 2:5
	Reaper1 = { tunic = "cloth", skin = "skin5", beard = "hair", holds = "sickle", bands = { "red" }, scarf = "woolLight" },
	Reaper2 = { tunic = "woolTan", skin = "skin4", beard = "hair", holds = "sickle", bands = { "indigo" }, scarf = "cloth" },
	Reaper3 = { tunic = "woolLight", skin = "skin5", holds = "sickle", bands = { "yellow" }, scarf = "redPale" },
	Maiden1 = { tunic = "bluePale", mantle = "cloth", skin = "skin4", woman = true, holds = "basket", bands = { "red" } }, -- "my maidens" (RUT 2:8)
	Maiden2 = { tunic = "yellow", mantle = "woolLight", skin = "skin5", woman = true, bands = { "indigo" } },
	Elder1 = { tunic = "wool", mantle = "indigoLight", skin = "skin4", hair = "white", beard = "white", holds = "stick", bands = { "woolTan" }, scarf = "woolLight" }, -- "ten men of the elders" (RUT 4:2)
	Elder2 = { tunic = "woolLight", mantle = "woolDark", skin = "skin5", hair = "dove", beard = "white", bands = { "red" }, scarf = "cloth" },
	-- Judges 4-5 (episode 28). Sisera and Jael are only ever seen from far off.
	Deborah = { tunic = "indigo", mantle = "woolLight", skin = "skin4", hair = "hair", woman = true, bands = { "yellow", "red", "yellow" }, scarf = "yellow" }, -- "a prophetess" (JDG 4:4)
	DeborahSong = { tunic = "indigo", mantle = "woolLight", skin = "skin4", hair = "hair", woman = true, holds = "timbrel", bands = { "yellow", "red", "yellow" }, scarf = "yellow" }, -- JDG 5:1
	Barak = { tunic = "red", mantle = "woolDark", skin = "skin5", beard = "hair", bands = { "cloth", "indigo", "cloth" }, scarf = "indigo" }, -- "the son of Abinoam out of Kedeshnaphtali" (JDG 4:6)
	BarakSpear = { tunic = "red", mantle = "woolDark", skin = "skin5", beard = "hair", holds = "spear", bands = { "cloth", "indigo", "cloth" }, scarf = "indigo" },
	Sisera = { tunic = "flameDeep", mantle = "gold", skin = "skin4", beard = "hair", bands = { "gold" }, scarf = "gold" }, -- seen far off, on foot (JDG 4:15)
	Jael = { tunic = "woolTan", mantle = "doorBlue", skin = "skin5", hair = "hair", woman = true, bands = { "red" } }, -- at her tent door, far off (JDG 4:18, 22)
	NaphMan1 = { tunic = "woolTan", skin = "skin5", beard = "hair", holds = "spear", bands = { "indigo" }, scarf = "woolLight" },
	NaphMan2 = { tunic = "cloth", mantle = "woolDark", skin = "skin4", beard = "dove", holds = "staff", bands = { "red" } },
	ZebMan1 = { tunic = "doorBlue", skin = "skin5", beard = "hair", holds = "spear", bands = { "yellow" } },
	ZebMan2 = { tunic = "woolLight", skin = "skin4", hair = "hair", scale = 0.92, bands = { "indigo" } },
	Traveller = { tunic = "woolDark", mantle = "woolTan", skin = "skin4", beard = "dove", holds = "staff", bands = { "cloth" } },
	Petitioner = { tunic = "woolTan", mantle = "woolDark", skin = "skin5", hair = "dove", woman = true, bands = { "cloth" } },
	-- Judges 6-8 (episode 29).
	Gideon = { tunic = "woolTan", mantle = "woolDark", skin = "skin5", beard = "hair", bands = { "red", "cloth" }, scarf = "red" }, -- "the son of Joash the Abi-ezrite" (JDG 6:11)
	GideonHorn = { tunic = "woolTan", mantle = "woolDark", skin = "skin5", beard = "hair", holds = "horn", bands = { "red", "cloth" }, scarf = "red" }, -- JDG 6:34, 7:18
	GideonTorch = { tunic = "woolTan", mantle = "woolDark", skin = "skin5", beard = "hair", holds = "firepot", bands = { "red", "cloth" }, scarf = "red" }, -- JDG 7:20
	Joash = { tunic = "cloth", mantle = "woolLight", skin = "skin5", hair = "dove", beard = "dove", holds = "staff", bands = { "red" } }, -- JDG 6:29-31
	Phurah = { tunic = "cloth", skin = "skin4", beard = "hair", bands = { "indigo" } }, -- "his servant" (JDG 7:10)
	OakStranger = { tunic = "white", skin = "skin4", holds = "staff", scale = 1.04, dark = true }, -- JDG 6:11; only a shape, and no face
	AbiMan1 = { tunic = "woolTan", skin = "skin5", beard = "hair", holds = "horn", bands = { "red" } },
	AbiMan2 = { tunic = "cloth", skin = "skin4", beard = "hair", holds = "pitcher", bands = { "indigo" } },
	AbiMan3 = { tunic = "woolDark", skin = "skin5", hair = "hair", holds = "firepot", bands = { "yellow" } },
	OphWoman = { tunic = "woolTan", mantle = "redPale", skin = "skin5", hair = "hair", woman = true, bands = { "cloth" } },
	OphMan = { tunic = "cloth", mantle = "woolDark", skin = "skin4", beard = "hair", holds = "stick", bands = { "red" } },
	-- Judges 13-16 (episode 30). Samson's hair is never cut until JDG 16:19.
	Manoah = { tunic = "cloth", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", holds = "staff", bands = { "red", "cloth" } }, -- JDG 13:2
	ManoahsWife = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "hair", woman = true, bands = { "red" } }, -- JDG 13:3
	ManoahsWifeBaby = { tunic = "woolTan", mantle = "indigoLight", skin = "skin4", hair = "hair", woman = true, holds = "baby", bands = { "red" } }, -- JDG 13:24
	SamsonBoy = { tunic = "woolLight", skin = "skin4", hair = "hair", locks = true, scale = 0.78, bands = { "red" } },
	Samson = { tunic = "woolTan", mantle = "red", skin = "skin4", hair = "hair", beard = "hair", locks = true, scale = 1.06, bands = { "red", "yellow", "red" } },
	SamsonShorn = { tunic = "woolTan", skin = "skin4", hair = "hair", beard = "hair", scale = 1.06, bands = { "red", "yellow", "red" } }, -- JDG 16:19
	SamsonMill = { tunic = "woolDark", skin = "skin4", hair = "hair", beard = "hair", blindfold = true, scale = 1.06, bands = { "cloth" } }, -- at the mill, JDG 16:21-22
	Delilah = { tunic = "turquoise", mantle = "redPale", skin = "skin4", hair = "hair", woman = true, bands = { "gold", "red", "gold" } }, -- seen far off, JDG 16:4
	PhilLord1 = { tunic = "flameDeep", mantle = "gold", skin = "skin3", beard = "hair", bands = { "gold" }, scarf = "gold" }, -- "the lords of the Philistines" (JDG 16:5)
	PhilLord2 = { tunic = "indigo", mantle = "gold", skin = "skin3", beard = "hair", bands = { "gold" }, scarf = "red" },
	PhilMan1 = { tunic = "red", skin = "skin3", hair = "hair", holds = "spear", bands = { "yellow" }, scarf = "yellow" },
	PhilMan2 = { tunic = "yellow", skin = "skin3", beard = "hair", holds = "spear", bands = { "red" }, scarf = "red" },
	TimnathWoman = { tunic = "redPale", mantle = "turquoise", skin = "skin3", hair = "hair", woman = true, bands = { "gold" } }, -- JDG 14:1
	JudahMan = { tunic = "cloth", mantle = "woolDark", skin = "skin5", beard = "hair", holds = "stick", bands = { "indigo" } }, -- JDG 15:11
	DanCousin = { tunic = "woolTan", skin = "skin5", hair = "hair", scale = 0.8, holds = "stick", bands = { "yellow" } },
	-- 1 Samuel 1-3 (episode 32).
	Eli = { tunic = "linen", mantle = "woolLight", skin = "skin4", hair = "dove", beard = "dove", bands = { "indigo", "red" } }, -- "the priest" (1SA 1:9)
	EliOld = { tunic = "linen", mantle = "woolLight", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "indigo", "red" } }, -- "very old" (1SA 2:22), dim eyes (3:2)
	Elkanah = { tunic = "cloth", mantle = "indigo", skin = "skin4", beard = "hair", bands = { "red", "cloth" } }, -- 1SA 1:1
	Hannah = { tunic = "woolLight", mantle = "doorBlue", skin = "skin4", hair = "hair", woman = true, bands = { "yellow", "red" } }, -- 1SA 1:2
	HannahBaby = { tunic = "woolLight", mantle = "doorBlue", skin = "skin4", hair = "hair", woman = true, holds = "baby", bands = { "yellow", "red" } },
	Peninnah = { tunic = "redPale", mantle = "woolDark", skin = "skin4", hair = "hair", woman = true, bands = { "gold" } }, -- 1SA 1:2
	SamuelSmall = { tunic = "woolLight", skin = "skin4", hair = "hair", scale = 0.62, bands = { "red" } }, -- "the child was young" (1SA 1:24)
	SamuelEphod = { tunic = "linen", skin = "skin4", hair = "hair", scale = 0.72, scarf = "white", bands = { "white" } }, -- "girded with a linen ephod" (1SA 2:18)
	SamuelYouth = { tunic = "linen", mantle = "indigoLight", skin = "skin4", hair = "hair", scale = 0.84, bands = { "indigo" } }, -- 1SA 3:1
	Samuel = { tunic = "linen", mantle = "indigo", skin = "skin4", hair = "hair", beard = "hair", bands = { "indigo", "white" } }, -- 1SA 3:19
	PriestServant = { tunic = "cloth", skin = "skin5", hair = "hair", holds = "stick", bands = { "red" } }, -- "the priest's servant" with his fleshhook (1SA 2:13)
	-- 1 Samuel 8-15 (episode 33).
	SamuelOld = { tunic = "linen", mantle = "indigo", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "indigo", "white" } }, -- "Samuel was old" (1SA 8:1)
	SamuelHorn = { tunic = "linen", mantle = "indigo", skin = "skin4", hair = "white", beard = "white", holds = "horn", bands = { "indigo", "white" } }, -- "a vial of oil" (1SA 10:1)
	Saul = { tunic = "woolTan", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", scale = 1.08, bands = { "red" } }, -- "higher than any of the people" (1SA 9:2)
	SaulKing = { tunic = "red", mantle = "indigo", skin = "skin4", hair = "hair", beard = "hair", scale = 1.08, bands = { "gold", "red", "gold" }, scarf = "gold" }, -- 1SA 13, 15
	Kish = { tunic = "cloth", mantle = "woolDark", skin = "skin4", hair = "dove", beard = "dove", holds = "staff", bands = { "red" } }, -- "a mighty man of power" (1SA 9:1)
	SaulsUncle = { tunic = "woolTan", skin = "skin4", hair = "dove", beard = "dove", bands = { "indigo" } }, -- 1SA 10:14
	Prophet1 = { tunic = "woolLight", mantle = "woolDark", skin = "skin4", beard = "hair", holds = "timbrel", bands = { "indigo" } }, -- "a company of prophets" (1SA 10:5)
	Prophet2 = { tunic = "cloth", skin = "skin5", beard = "hair", holds = "timbrel", bands = { "red" } },
	BethelMan1 = { tunic = "woolTan", skin = "skin4", beard = "hair", holds = "basket", bands = { "yellow" } }, -- "three loaves of bread" (1SA 10:3)
	BethelMan2 = { tunic = "cloth", skin = "skin5", beard = "hair", holds = "pitcher", bands = { "red" } }, -- "a bottle of wine"
	BethelMan3 = { tunic = "woolDark", skin = "skin4", hair = "hair", holds = "staff", bands = { "indigo" } }, -- "three kids"
	-- 1 Samuel 16-17 (episode 34). David is "ruddy" (1SA 16:12).
	Jesse = { tunic = "cloth", mantle = "woolDark", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "red", "cloth" } }, -- 1SA 16:1
	Eliab = { tunic = "red", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", holds = "spear", bands = { "yellow" } }, -- 1SA 16:6, 17:28
	Abinadab = { tunic = "doorBlue", skin = "skin4", hair = "hair", beard = "hair", holds = "spear", bands = { "red" } }, -- 1SA 16:8
	Shammah = { tunic = "woolTan", skin = "skin4", hair = "hair", beard = "hair", holds = "spear", bands = { "indigo" } }, -- 1SA 16:9
	JesseSon4 = { tunic = "cloth", skin = "skin4", hair = "hair", beard = "hair", bands = { "red" } },
	JesseSon5 = { tunic = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "yellow" } },
	JesseSon6 = { tunic = "indigoLight", skin = "skin4", hair = "hair", bands = { "cloth" } },
	JesseSon7 = { tunic = "woolTan", skin = "skin4", hair = "hair", bands = { "red" } },
	David = { tunic = "woolTan", skin = "skin3", hair = "hairRed", holds = "staff", scale = 0.92, bands = { "red", "yellow" } }, -- "ruddy, and withal of a beautiful countenance" (1SA 16:12)
	DavidHarp = { tunic = "woolLight", skin = "skin3", hair = "hairRed", holds = "harp", scale = 0.92, bands = { "red", "yellow" } }, -- 1SA 16:23
	DavidSling = { tunic = "woolTan", skin = "skin3", hair = "hairRed", holds = "sling", scale = 0.92, bands = { "red", "yellow" } }, -- 1SA 17:40
	Goliath = { tunic = "silver", skin = "skin3", beard = "hair", hair = "hair", holds = "spear", hood = true, scarf = "gold", giant = true, scale = 1.6, bands = { "gold", "silver", "gold" } }, -- "an helmet of brass", "a coat of mail" (1SA 17:5)
	ShieldBearer = { tunic = "red", skin = "skin3", hair = "hair", holds = "stick", scarf = "yellow", bands = { "yellow" } }, -- "one bearing a shield went before him" (1SA 17:7)
	Keeper = { tunic = "cloth", skin = "skin5", beard = "hair", holds = "staff", bands = { "indigo" } }, -- "a keeper" (1SA 17:20)
	-- 1 Samuel 18-26 (episode 35).
	Jonathan = { tunic = "indigo", mantle = "red", skin = "skin4", hair = "hair", beard = "hair", holds = "bow", bands = { "gold", "red" } }, -- "Saul's son" (1SA 18:1)
	DavidYoung = { tunic = "woolLight", mantle = "red", skin = "skin3", hair = "hairRed", beard = "hairRed", bands = { "red", "yellow" } }, -- in Saul's house (1SA 18:5)
	DavidBand = { tunic = "woolTan", mantle = "woolDark", skin = "skin3", hair = "hairRed", beard = "hairRed", holds = "sword", bands = { "red" } }, -- "about six hundred men" (1SA 23:13)
	Abishai = { tunic = "woolDark", skin = "skin4", hair = "hair", beard = "hair", holds = "spear", bands = { "indigo" } }, -- 1SA 26:6
	Abner = { tunic = "red", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "dove", holds = "spear", bands = { "gold" } }, -- "the captain of his host" (1SA 26:5)
	SaulAsleep = { tunic = "red", mantle = "indigo", skin = "skin4", hair = "hair", beard = "dove", bands = { "gold", "red", "gold" } }, -- 1SA 26:7
	SingingWoman1 = { tunic = "yellow", mantle = "redPale", skin = "skin4", hair = "hair", woman = true, holds = "timbrel", bands = { "red" } }, -- "the women came out" (1SA 18:6)
	SingingWoman2 = { tunic = "turquoise", skin = "skin5", hair = "hair", woman = true, holds = "timbrel", bands = { "gold" } },
	BandMan1 = { tunic = "cloth", skin = "skin5", beard = "hair", holds = "spear", bands = { "red" } }, -- "every one that was in distress" (1SA 22:2)
	BandMan2 = { tunic = "woolDark", skin = "skin4", beard = "hair", holds = "stick", bands = { "yellow" } },
	-- 2 Samuel 5-7 (episode 36).
	DavidCrowned = { tunic = "indigo", mantle = "red", skin = "skin3", hair = "hairRed", beard = "hairRed", scarf = "gold", bands = { "gold", "red", "gold" } }, -- king over Israel (2SA 5:3)
	DavidEphod = { tunic = "linen", skin = "skin3", hair = "hairRed", beard = "hairRed", bands = { "linen", "white" } }, -- "girded with a linen ephod" (2SA 6:14)
	Michal = { tunic = "redPale", mantle = "indigo", skin = "skin4", hair = "hair", woman = true, scarf = "gold", bands = { "gold" } }, -- "Saul's daughter" (2SA 6:16)
	Nathan = { tunic = "woolDark", mantle = "wool", skin = "skin4", hair = "dove", beard = "dove", holds = "staff", bands = { "cloth" } }, -- "Nathan the prophet" (2SA 7:2)
	Uzzah = { tunic = "woolTan", skin = "skin4", hair = "hair", beard = "hair", holds = "stick", bands = { "red" } }, -- 2SA 6:3
	Ahio = { tunic = "cloth", skin = "skin4", hair = "hair", beard = "hair", holds = "stick", bands = { "yellow" } }, -- "went before the ark" (2SA 6:4)
	ObedEdom = { tunic = "wool", mantle = "woolDark", skin = "skin5", hair = "hair", beard = "dove", bands = { "indigo" } }, -- "the Gittite" (2SA 6:10)
	Levite1 = { tunic = "linen", skin = "skin4", hair = "hair", beard = "hair", holds = "harp", bands = { "doorBlue" } }, -- "harps, and on psalteries" (2SA 6:5)
	Levite2 = { tunic = "linen", skin = "skin5", hair = "hair", holds = "timbrel", bands = { "doorBlue" } },
	Levite3 = { tunic = "linen", skin = "skin3", hair = "hair", beard = "hair", holds = "horn", bands = { "doorBlue" } }, -- "with the sound of the trumpet" (2SA 6:15)
	Jebusite = { tunic = "red", mantle = "yellow", skin = "skin3", hair = "hair", beard = "hair", holds = "spear", bands = { "turquoise" } }, -- on the walls of Jebus (2SA 5:6)
	-- 2 Samuel 11-12 (episode 37).
	DavidMourning = { tunic = "woolDark", skin = "skin3", hair = "hairRed", beard = "hairRed", bands = { "woolDark" } }, -- "lay all night upon the earth" (2SA 12:16)
	NathanOld = { tunic = "woolDark", mantle = "wool", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "cloth" } },
	RichMan = { tunic = "red", mantle = "gold", skin = "skin4", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold" } }, -- in Nathan's story (2SA 12:2)
	PoorMan = { tunic = "cloth", skin = "skin5", hair = "hair", beard = "hair", bands = { "woolDark" } }, -- 2SA 12:3
	Elder3 = { tunic = "woolDark", mantle = "wool", skin = "skin5", hair = "white", beard = "white", holds = "staff", bands = { "red" } }, -- "the elders of his house" (2SA 12:17)
	PalaceServant = { tunic = "linen", skin = "skin4", hair = "hair", beard = "hair", bands = { "indigo" } }, -- "his servants" (2SA 12:18)
	-- 1 Kings 3-10 (episode 38).
	Solomon = { tunic = "indigo", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "indigo", "gold" } }, -- 1KI 3:1
	SolomonYoung = { tunic = "woolLight", mantle = "indigo", skin = "skin3", hair = "hair", beard = "hair", bands = { "gold" } }, -- "I am but a little child" (1KI 3:7)
	Mother1 = { tunic = "cloth", mantle = "woolDark", skin = "skin4", hair = "hair", woman = true, holds = "baby", bands = { "red" } }, -- 1KI 3:16
	Mother1Empty = { tunic = "cloth", mantle = "woolDark", skin = "skin4", hair = "hair", woman = true, bands = { "red" } },
	Mother2 = { tunic = "redPale", skin = "skin5", hair = "hair", woman = true, bands = { "yellow" } },
	KingsGuard = { tunic = "red", skin = "skin4", hair = "hair", beard = "hair", holds = "spear", scarf = "gold", bands = { "gold" } },
	Hewer1 = { tunic = "woolTan", skin = "skin5", hair = "hair", beard = "hair", holds = "stick", bands = { "cloth" } }, -- "hewers in the mountains" (1KI 5:15)
	Hewer2 = { tunic = "cloth", skin = "skin4", hair = "hair", beard = "dove", bands = { "woolDark" } },
	TemplePriest = { tunic = "linen", skin = "skin4", hair = "hair", beard = "hair", bands = { "doorBlue", "linen" } }, -- 1KI 8:3
	QueenSheba = { tunic = "turquoise", mantle = "gold", skin = "skin6", hair = "hair", woman = true, scarf = "gold", bands = { "gold", "red", "gold" } }, -- 1KI 10:1
	ShebaServant = { tunic = "yellow", skin = "skin7", hair = "hair", beard = "hair", bands = { "turquoise" } },
	-- 1 Kings 11-12 (episode 39).
	SolomonOld = { tunic = "indigo", mantle = "gold", skin = "skin3", hair = "white", beard = "white", scarf = "gold", bands = { "gold", "indigo", "gold" } }, -- "when Solomon was old" (1KI 11:4)
	Jeroboam = { tunic = "woolTan", mantle = "red", skin = "skin4", hair = "hair", beard = "hair", holds = "stick", bands = { "red", "yellow" } }, -- "a mighty man of valour" (1KI 11:28)
	JeroboamKing = { tunic = "red", mantle = "gold", skin = "skin4", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "red" } }, -- 1KI 12:20
	Ahijah = { tunic = "woolDark", mantle = "turquoise", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "cloth" } }, -- "clad himself with a new garment" (1KI 11:29)
	Rehoboam = { tunic = "gold", mantle = "indigo", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "redPale" } }, -- 1KI 12:1
	OldCounsellor1 = { tunic = "wool", mantle = "woolDark", skin = "skin4", hair = "white", beard = "white", holds = "staff", bands = { "cloth" } }, -- "the old men" (1KI 12:6)
	OldCounsellor2 = { tunic = "woolTan", skin = "skin5", hair = "white", beard = "white", bands = { "woolDark" } },
	YoungCounsellor1 = { tunic = "turquoise", mantle = "gold", skin = "skin3", hair = "hair", scarf = "red", bands = { "gold" } }, -- "the young men that were grown up with him" (1KI 12:8)
	YoungCounsellor2 = { tunic = "redPale", mantle = "indigo", skin = "skin4", hair = "hair", scarf = "yellow", bands = { "gold" } },
	-- 1 Kings 17-19 (episode 40).
	Elijah = { tunic = "woolDark", mantle = "woolTan", skin = "skin5", hair = "hair", beard = "dove", holds = "staff", bands = { "leather" } }, -- "an hairy man, and girt with a girdle of leather" (2KI 1:8)
	Ahab = { tunic = "red", mantle = "indigo", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "red", "gold" } }, -- 1KI 16:30
	Obadiah = { tunic = "turquoise", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "dove", bands = { "gold", "cloth" } }, -- "the governor of his house" (1KI 18:3)
	WidowZarephath = { tunic = "woolDark", skin = "skin4", hair = "hair", woman = true, holds = "stick", bands = { "woolDark" } }, -- "gathering of sticks" (1KI 17:10)
	WidowSon = { tunic = "cloth", skin = "skin4", hair = "hair", scale = 0.7, bands = { "red" } }, -- 1KI 17:17
	BaalProphet1 = { tunic = "yellow", mantle = "red", skin = "skin3", hair = "hair", beard = "hair", scarf = "red", bands = { "red", "yellow" } }, -- "the prophets of Baal" (1KI 18:19)
	BaalProphet2 = { tunic = "red", mantle = "yellow", skin = "skin4", hair = "hair", beard = "hair", scarf = "yellow", bands = { "yellow" } },
	-- 2 Kings 2-5 (episode 41).
	Elisha = { tunic = "woolTan", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", holds = "staff", bands = { "cloth" } }, -- 1KI 19:19
	ProphetSon1 = { tunic = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "doorBlue" } }, -- "the sons of the prophets" (2KI 2:3)
	ProphetSon2 = { tunic = "cloth", skin = "skin5", hair = "hair", beard = "hair", bands = { "woolDark" } },
	ProphetWidow = { tunic = "woolDark", skin = "skin4", hair = "hair", woman = true, bands = { "woolDark" } }, -- 2KI 4:1
	WidowBoy1 = { tunic = "cloth", skin = "skin4", hair = "hair", scale = 0.8, bands = { "red" } },
	WidowBoy2 = { tunic = "woolTan", skin = "skin4", hair = "hair", scale = 0.74, bands = { "yellow" } },
	Shunammite = { tunic = "turquoise", mantle = "woolDark", skin = "skin4", hair = "hair", woman = true, scarf = "gold", bands = { "gold" } }, -- "a great woman" (2KI 4:8)
	Gehazi = { tunic = "cloth", skin = "skin4", hair = "hair", beard = "hair", holds = "staff", bands = { "red" } }, -- 2KI 4:12
	LittleMaid = { tunic = "woolLight", mantle = "redPale", skin = "skin4", hair = "hair", woman = true, scale = 0.82, bands = { "red" } }, -- "a little maid" (2KI 5:2)
	Naaman = { tunic = "red", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", holds = "sword", scarf = "gold", bands = { "gold", "red" } }, -- "captain of the host" (2KI 5:1)
	NaamanWife = { tunic = "indigo", mantle = "gold", skin = "skin3", hair = "hair", woman = true, scarf = "gold", bands = { "gold" } },
	SyrianServant1 = { tunic = "yellow", skin = "skin3", hair = "hair", beard = "hair", bands = { "red" } }, -- "his servants" (2KI 5:13)
	KingOfIsrael = { tunic = "indigo", mantle = "red", skin = "skin4", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "indigo" } }, -- "the king of Israel" (2KI 5:7), not named there
	SyrianServant2 = { tunic = "woolTan", skin = "skin4", hair = "hair", beard = "hair", bands = { "yellow" } },
	-- Jonah (episode 42).
	Jonah = { tunic = "woolTan", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- "the son of Amittai" (JON 1:1)
	Shipmaster = { tunic = "turquoise", mantle = "woolDark", skin = "skin3", hair = "hair", beard = "dove", scarf = "red", bands = { "red" } }, -- JON 1:6
	Mariner1 = { tunic = "cloth", skin = "skin5", hair = "hair", beard = "hair", scarf = "yellow", bands = { "yellow" } }, -- "the mariners" (JON 1:5)
	Mariner2 = { tunic = "woolTan", skin = "skin3", hair = "hair", beard = "hair", scarf = "red", bands = { "red" } },
	Mariner3 = { tunic = "indigoLight", skin = "skin6", hair = "hair", bands = { "cloth" } },
	KingNineveh = { tunic = "red", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "red", "gold" } }, -- JON 3:6
	KingSackcloth = { tunic = "woolDark", skin = "skin3", hair = "hair", beard = "hair", bands = { "woolDark" } }, -- "covered him with sackcloth" (JON 3:6)
	Ninevite1 = { tunic = "yellow", mantle = "red", skin = "skin3", hair = "hair", beard = "hair", bands = { "turquoise" } },
	Ninevite2 = { tunic = "turquoise", skin = "skin4", hair = "hair", woman = true, bands = { "gold" } },
	-- Hezekiah and Isaiah (episode 43).
	Hezekiah = { tunic = "indigo", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "indigo", "gold" } }, -- 2KI 18:1
	HezekiahSackcloth = { tunic = "woolDark", skin = "skin3", hair = "hair", beard = "hair", bands = { "woolDark" } }, -- "covered himself with sackcloth" (2KI 19:1)
	Isaiah = { tunic = "woolLight", mantle = "turquoise", skin = "skin4", hair = "hair", beard = "hair", holds = "staff", bands = { "cloth" } }, -- "the son of Amoz" (ISA 1:1)
	IsaiahYoung = { tunic = "woolLight", mantle = "indigo", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- ISA 6:1
	Rabshakeh = { tunic = "red", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "red" } }, -- 2KI 18:17
	AssyrianSoldier = { tunic = "red", skin = "skin3", hair = "hair", beard = "hair", holds = "spear", hood = true, bands = { "gold" } },
	Eliakim = { tunic = "turquoise", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "dove", bands = { "gold" } }, -- "which was over the household" (2KI 18:18)
	Shebna = { tunic = "woolTan", skin = "skin4", hair = "hair", beard = "hair", bands = { "indigo" } }, -- "the scribe" (2KI 18:18)
	Wallman = { tunic = "cloth", skin = "skin5", hair = "hair", beard = "hair", holds = "spear", bands = { "red" } }, -- "the people that are on the wall" (2KI 18:26)
	-- Josiah and Jeremiah (episodes 44-45).
	Josiah = { tunic = "indigo", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "indigo", "gold" } }, -- 2KI 22:1
	JosiahRent = { tunic = "indigo", mantle = "woolDark", skin = "skin3", hair = "hair", beard = "hair", bands = { "woolDark", "indigo" } }, -- "he rent his clothes" (2KI 22:11)
	Hilkiah = { tunic = "linen", mantle = "doorBlue", skin = "skin4", hair = "white", beard = "white", bands = { "doorBlue", "gold" } }, -- "the high priest" (2KI 22:4)
	Shaphan = { tunic = "woolTan", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "dove", bands = { "indigo" } }, -- "the scribe" (2KI 22:3)
	Huldah = { tunic = "turquoise", mantle = "woolDark", skin = "skin4", hair = "dove", woman = true, bands = { "cloth" } }, -- "the prophetess" (2KI 22:14)
	Jeremiah = { tunic = "woolDark", mantle = "woolTan", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- JER 1:1
	JeremiahYoung = { tunic = "woolTan", skin = "skin4", hair = "hair", bands = { "cloth" } }, -- "I am a child" (JER 1:6)
	Baruch = { tunic = "woolLight", skin = "skin3", hair = "hair", beard = "hair", holds = "roll", bands = { "indigo" } }, -- "the scribe" (JER 36:26)
	Jehoiakim = { tunic = "red", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "red" } }, -- JER 36:22
	Zedekiah = { tunic = "indigo", mantle = "red", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold" } }, -- JER 38:5
	EbedMelech = { tunic = "woolLight", mantle = "turquoise", skin = "skin7", hair = "hair", beard = "hair", bands = { "gold" } }, -- "the Ethiopian" (JER 38:7)
	Chaldean = { tunic = "red", skin = "skin3", hair = "hair", beard = "hair", holds = "spear", hood = true, bands = { "yellow" } }, -- JER 39:9
	OldWoman = { tunic = "woolDark", skin = "skin4", hair = "white", woman = true, holds = "stick", bands = { "woolDark" } },
	-- Daniel (episodes 46-47).
	Daniel = { tunic = "woolLight", mantle = "indigo", skin = "skin4", hair = "hair", bands = { "red", "cloth" } }, -- "children in whom was no blemish" (DAN 1:4)
	Hananiah = { tunic = "woolTan", skin = "skin4", hair = "hair", bands = { "yellow" } }, -- Shadrach (DAN 1:7)
	Mishael = { tunic = "cloth", skin = "skin3", hair = "hair", bands = { "turquoise" } }, -- Meshach
	Azariah = { tunic = "woolLight", skin = "skin5", hair = "hair", bands = { "red" } }, -- Abed-nego
	HananiahCoat = { tunic = "turquoise", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", hood = true, bands = { "yellow" } }, -- "their coats, their hosen, and their hats" (DAN 3:21)
	MishaelCoat = { tunic = "red", mantle = "woolDark", skin = "skin3", hair = "hair", beard = "hair", hood = true, bands = { "turquoise" } },
	AzariahCoat = { tunic = "yellow", mantle = "woolDark", skin = "skin5", hair = "hair", beard = "hair", hood = true, bands = { "red" } },
	Fourth = { tunic = "white", skin = "skin4", dark = true, scale = 1.04 }, -- "the form of the fourth" (DAN 3:25): only a shape in the fire, and no face
	DanielOld = { tunic = "indigo", mantle = "woolLight", skin = "skin4", hair = "white", beard = "white", bands = { "gold", "cloth" } }, -- DAN 5:13, 6:10
	Nebuchadnezzar = { tunic = "red", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", hood = true, bands = { "gold", "red", "gold" } }, -- DAN 1:1
	Ashpenaz = { tunic = "turquoise", mantle = "yellow", skin = "skin3", hair = "hair", scarf = "gold", bands = { "gold" } }, -- "the master of his eunuchs" (DAN 1:3)
	Melzar = { tunic = "woolTan", mantle = "turquoise", skin = "skin3", hair = "hair", beard = "hair", bands = { "yellow" } }, -- DAN 1:11
	Arioch = { tunic = "red", skin = "skin3", hair = "hair", beard = "hair", holds = "sword", hood = true, scarf = "gold", bands = { "gold" } }, -- "the captain of the king's guard" (DAN 2:14)
	WiseMan = { tunic = "indigo", mantle = "yellow", skin = "skin3", hair = "dove", beard = "dove", hood = true, bands = { "gold" } }, -- "the Chaldeans" (DAN 2:2)
	Belshazzar = { tunic = "gold", mantle = "red", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", hood = true, bands = { "gold", "red" } }, -- DAN 5:1
	QueenMother = { tunic = "turquoise", mantle = "gold", skin = "skin3", hair = "white", woman = true, scarf = "gold", bands = { "gold" } }, -- "the queen" (DAN 5:10)
	Darius = { tunic = "doorBlue", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "doorBlue" } }, -- "Darius the Median" (DAN 5:31)
	President = { tunic = "red", mantle = "doorBlue", skin = "skin3", hair = "hair", beard = "hair", scarf = "yellow", bands = { "gold" } }, -- "the presidents and princes" (DAN 6:4)
	-- Esther, Ezra and Nehemiah (episodes 48-49).
	Esther = { tunic = "woolLight", mantle = "turquoise", skin = "skin4", hair = "hair", woman = true, bands = { "turquoise" } }, -- "fair and beautiful" (EST 2:7)
	EstherQueen = { tunic = "turquoise", mantle = "gold", skin = "skin4", hair = "hair", woman = true, scarf = "gold", bands = { "gold", "turquoise" } }, -- "her royal apparel" (EST 5:1)
	Mordecai = { tunic = "woolTan", mantle = "indigo", skin = "skin4", hair = "dove", beard = "dove", bands = { "indigo" } }, -- EST 2:5
	MordecaiSack = { tunic = "woolDark", skin = "skin4", hair = "dove", beard = "dove", bands = { "woolDark" } }, -- "put on sackcloth with ashes" (EST 4:1)
	MordecaiRobed = { tunic = "doorBlue", mantle = "white", skin = "skin4", hair = "dove", beard = "dove", scarf = "gold", bands = { "gold", "doorBlue" } }, -- "royal apparel of blue and white" (EST 8:15)
	Ahasuerus = { tunic = "red", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", hood = true, bands = { "gold", "red", "gold" } }, -- EST 1:1
	Haman = { tunic = "yellow", mantle = "red", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "red" } }, -- "the Agagite" (EST 3:1)
	Hatach = { tunic = "woolLight", mantle = "turquoise", skin = "skin3", hair = "hair", bands = { "yellow" } }, -- EST 4:5
	PersianScribe = { tunic = "woolLight", mantle = "indigo", skin = "skin3", hair = "hair", beard = "hair", bands = { "indigo" } }, -- "the king's scribes" (EST 3:12)
	Rider = { tunic = "red", skin = "skin3", hair = "hair", beard = "hair", hood = true, bands = { "yellow" } }, -- "posts on horseback" (EST 8:10)
	ReturnChild = { tunic = "woolTan", skin = "skin4", hair = "hair", scale = 0.62, bands = { "cloth" } },
	Sheshbazzar = { tunic = "red", mantle = "woolTan", skin = "skin4", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold" } }, -- "the prince of Judah" (EZR 1:8)
	Zerubbabel = { tunic = "indigo", mantle = "woolTan", skin = "skin4", hair = "hair", beard = "hair", bands = { "indigo" } }, -- EZR 3:8
	Jeshua = { tunic = "linen", mantle = "doorBlue", skin = "skin4", hair = "dove", beard = "dove", bands = { "doorBlue" } }, -- EZR 3:8
	Nehemiah = { tunic = "turquoise", mantle = "gold", skin = "skin4", hair = "hair", beard = "hair", bands = { "gold" } }, -- "I was the king's cupbearer" (NEH 1:11)
	Artaxerxes = { tunic = "red", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", hood = true, bands = { "gold", "red" } }, -- NEH 2:1
	Sanballat = { tunic = "yellow", mantle = "woolDark", skin = "skin3", hair = "hair", beard = "hair", bands = { "red" } }, -- "the Horonite" (NEH 2:10)
	Ezra = { tunic = "linen", mantle = "woolLight", skin = "skin4", hair = "white", beard = "white", holds = "roll", bands = { "doorBlue" } }, -- "the scribe" (NEH 8:1)
	BuilderGuard = { tunic = "woolTan", skin = "skin4", hair = "hair", beard = "hair", holds = "spear", bands = { "cloth" } }, -- NEH 4:17
	-- The birth of Jesus (episode 50). The baby is only a bundle in the manger or in Mary's arms.
	Zacharias = { tunic = "linen", mantle = "doorBlue", skin = "skin4", hair = "white", beard = "white", bands = { "doorBlue", "gold" } }, -- "a certain priest" (LUK 1:5)
	Mary = { tunic = "woolLight", mantle = "doorBlue", skin = "skin4", hair = "hair", woman = true, bands = { "cloth" } }, -- LUK 1:27
	MaryBaby = { tunic = "woolLight", mantle = "doorBlue", skin = "skin4", hair = "hair", woman = true, holds = "baby", bands = { "cloth" } }, -- "the young child with Mary his mother" (MAT 2:11)
	JosephCarpenter = { tunic = "woolTan", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- "Joseph her husband" (MAT 1:19)
	ShepherdFather = { tunic = "woolDark", mantle = "woolTan", skin = "skin4", hair = "dove", beard = "dove", holds = "staff", bands = { "cloth" } },
	ShepherdMan = { tunic = "woolTan", skin = "skin5", hair = "hair", beard = "hair", holds = "staff", bands = { "woolDark" } },
	Herod = { tunic = "red", mantle = "gold", skin = "skin3", hair = "hair", beard = "hair", scarf = "gold", bands = { "gold", "red" } }, -- "Herod the king" (MAT 2:1)
	Sage = { tunic = "indigo", mantle = "yellow", skin = "skin5", hair = "dove", beard = "dove", hood = true, scarf = "gold", bands = { "gold" } }, -- "wise men from the east" (MAT 2:1)
	SageYoung = { tunic = "turquoise", mantle = "red", skin = "skin6", hair = "hair", beard = "hair", hood = true, scarf = "gold", bands = { "yellow" } },
	Townswoman = { tunic = "woolLight", skin = "skin4", hair = "hair", woman = true, bands = { "red" } },
	-- Jesus (episodes 51-57) is an ordinary man of Galilee in plain wool; he says only the words of the Gospels.
	JesusBoy = { tunic = "woolLight", mantle = "woolTan", skin = "skin4", hair = "hair", scale = 0.8, bands = { "cloth" } }, -- "twelve years old" (LUK 2:42)
	Jesus = { tunic = "woolLight", mantle = "woolTan", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth", "doorBlue" } }, -- "about thirty years of age" (LUK 3:23)
	JesusWet = { tunic = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- MAT 3:16
	JohnBaptist = { tunic = "woolDark", mantle = "woolTan", skin = "skin5", hair = "hair", beard = "hair", bands = { "bark" } }, -- "raiment of camel's hair, and a leathern girdle" (MAT 3:4)
	Teacher = { tunic = "linen", mantle = "indigo", skin = "skin4", hair = "dove", beard = "dove", hood = true, bands = { "doorBlue" } }, -- "the doctors" (LUK 2:46)
	Pharisee = { tunic = "woolLight", mantle = "indigo", skin = "skin4", hair = "hair", beard = "hair", hood = true, bands = { "doorBlue", "white" } }, -- MAT 3:7
	Pilgrim = { tunic = "woolTan", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", bands = { "red" } },
	-- Galilee (episodes 52-53).
	Simon = { tunic = "woolTan", mantle = "woolDark", skin = "skin5", hair = "hair", beard = "hair", bands = { "red" } }, -- "Simon, which is called Peter" (MAT 4:18)
	Andrew = { tunic = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "yellow" } }, -- MAT 4:18
	James = { tunic = "turquoise", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- "James the son of Zebedee" (MAT 4:21)
	JohnApostle = { tunic = "woolLight", mantle = "turquoise", skin = "skin4", hair = "hair", bands = { "cloth" } }, -- "John his brother" (MAT 4:21)
	Zebedee = { tunic = "woolDark", skin = "skin5", hair = "white", beard = "white", bands = { "turquoise" } }, -- MRK 1:20
	Fisherman = { tunic = "woolTan", skin = "skin5", hair = "hair", beard = "hair", bands = { "woolDark" } }, -- "the hired servants" (MRK 1:20)
	Jairus = { tunic = "woolLight", mantle = "indigo", skin = "skin4", hair = "dove", beard = "dove", bands = { "doorBlue", "gold" } }, -- "one of the rulers of the synagogue" (MRK 5:22)
	WomanHealed = { tunic = "woolDark", mantle = "woolTan", skin = "skin4", hair = "hair", woman = true, hood = true, bands = { "cloth" } }, -- MRK 5:25
	Damsel = { tunic = "woolLight", skin = "skin4", hair = "hair", woman = true, scale = 0.8, bands = { "red" } }, -- "she was of the age of twelve years" (MRK 5:42)
	Mourner = { tunic = "woolDark", skin = "skin4", hair = "hair", woman = true, hood = true, bands = { "woolDark" } }, -- MRK 5:38
	LadMother = { tunic = "woolTan", mantle = "red", skin = "skin4", hair = "hair", woman = true, bands = { "yellow" } },
	Samaritan = { tunic = "yellow", mantle = "woolTan", skin = "skin3", hair = "hair", beard = "hair", hood = true, bands = { "red" } }, -- "a certain Samaritan" (LUK 10:33)
	Traveller = { tunic = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- "a certain man went down" (LUK 10:30)
	Levite = { tunic = "linen", mantle = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "doorBlue" } }, -- LUK 10:32
	ParableFather = { tunic = "woolLight", mantle = "indigo", skin = "skin4", hair = "white", beard = "white", bands = { "gold" } }, -- LUK 15:20
	YoungerSon = { tunic = "woolDark", skin = "skin4", hair = "hair", beard = "hair", bands = { "woolDark" } }, -- LUK 15:13-20
	YoungerSonRobed = { tunic = "woolLight", mantle = "red", skin = "skin4", hair = "hair", beard = "hair", bands = { "gold" } }, -- "the best robe" (LUK 15:22)
	ElderSon = { tunic = "woolTan", skin = "skin4", hair = "hair", beard = "hair", holds = "staff", bands = { "cloth" } }, -- "his elder son was in the field" (LUK 15:25)
	-- Bethany and the last week (episodes 54-55).
	Martha = { tunic = "woolTan", mantle = "red", skin = "skin4", hair = "hair", woman = true, hood = true, bands = { "cloth" } }, -- JHN 11:1
	MaryBethany = { tunic = "woolLight", mantle = "turquoise", skin = "skin4", hair = "hair", woman = true, hood = true, bands = { "cloth" } }, -- JHN 11:2
	LazarusBound = { tunic = "white", mantle = "white", skin = "skin4", hair = "hair", hood = true, bands = { "white" } }, -- "bound hand and foot with graveclothes" (JHN 11:44)
	Lazarus = { tunic = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- JHN 11:44
	Thomas = { tunic = "woolDark", skin = "skin4", hair = "hair", beard = "hair", bands = { "yellow" } }, -- "which is called Didymus" (JHN 11:16)
	Disciple = { tunic = "woolTan", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } },
	Judas = { tunic = "woolTan", mantle = "yellow", skin = "skin4", hair = "hair", beard = "hair", bands = { "red" } }, -- MAT 26:47
	Householder = { tunic = "woolLight", mantle = "woolDark", skin = "skin4", hair = "dove", beard = "dove", bands = { "indigo" } }, -- "such a man" (MAT 26:18)
	Changer = { tunic = "yellow", mantle = "indigo", skin = "skin3", hair = "hair", beard = "hair", bands = { "gold" } }, -- "the moneychangers" (MAT 21:12)
	TempleGuard = { tunic = "woolDark", skin = "skin4", hair = "hair", beard = "hair", holds = "staff", hood = true, bands = { "doorBlue" } }, -- "staves" (MAT 26:47)
	Malchus = { tunic = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "doorBlue" } }, -- "a servant of the high priest" (MAT 26:51)
	Maid = { tunic = "woolTan", skin = "skin4", hair = "hair", woman = true, bands = { "red" } }, -- "a damsel" (MAT 26:69)
	SimonGrief = { tunic = "woolTan", mantle = "woolDark", skin = "skin5", hair = "hair", beard = "hair", hood = true, bands = { "red" } }, -- MAT 26:75
	-- The cross and the empty tomb (episodes 56-57). Jesus is seen only from far off on the hill.
	Pilate = { tunic = "white", mantle = "red", skin = "skin3", hair = "hair", bands = { "red", "gold" } }, -- "the governor" (MAT 27:11)
	Roman = { tunic = "red", skin = "skin3", hair = "hair", holds = "spear", hood = true, bands = { "brass" } }, -- "the soldiers of the governor" (MAT 27:27)
	Centurion = { tunic = "red", mantle = "brass", skin = "skin3", hair = "dove", hood = true, bands = { "brass", "red" } }, -- MAT 27:54
	Cyrenian = { tunic = "woolTan", skin = "skin6", hair = "hair", beard = "hair", bands = { "cloth" } }, -- "one Simon a Cyrenian, coming out of the country" (LUK 23:26)
	CyrenianBeam = { tunic = "woolTan", skin = "skin6", hair = "hair", beard = "hair", holds = "wood", bands = { "cloth" } }, -- "on him they laid the cross" (LUK 23:26)
	JesusBound = { tunic = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- MAT 27:2
	MaryMother = { tunic = "woolLight", mantle = "doorBlue", skin = "skin4", hair = "dove", woman = true, hood = true, bands = { "cloth" } }, -- JHN 19:25
	MaryMagdalene = { tunic = "woolLight", mantle = "red", skin = "skin4", hair = "hair", woman = true, hood = true, bands = { "cloth" } }, -- JHN 19:25
	OtherMary = { tunic = "woolTan", mantle = "indigo", skin = "skin4", hair = "dove", woman = true, hood = true, bands = { "cloth" } }, -- "the other Mary" (MAT 27:61)
	JosephArimathaea = { tunic = "woolLight", mantle = "indigo", skin = "skin4", hair = "dove", beard = "dove", bands = { "gold" } }, -- "a rich man of Arimathaea" (MAT 27:57)
	Cleopas = { tunic = "woolTan", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", holds = "staff", bands = { "cloth" } }, -- LUK 24:18
	Nathanael = { tunic = "woolLight", skin = "skin4", hair = "hair", beard = "hair", bands = { "turquoise" } }, -- "Nathanael of Cana in Galilee" (JHN 21:2)
	-- The first church (episodes 58-59).
	PilgrimCrete = { tunic = "woolLight", mantle = "doorBlue", skin = "skin3", hair = "hair", bands = { "turquoise" } }, -- "Cretes" (ACT 2:11)
	PilgrimEast = { tunic = "indigo", mantle = "gold", skin = "skin5", hair = "hair", beard = "hair", hood = true, bands = { "red", "gold" } }, -- "Parthians, and Medes" (ACT 2:9)
	PilgrimAfric = { tunic = "white", mantle = "red", skin = "skin6", hair = "hair", beard = "hair", bands = { "gold" } }, -- "Libya about Cyrene" (ACT 2:10)
	Widow = { tunic = "woolDark", mantle = "woolDark", skin = "skin4", hair = "dove", woman = true, hood = true, bands = { "cloth" } }, -- ACT 6:1
	LameMan = { tunic = "woolTan", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- "lame from his mother's womb" (ACT 3:2)
	Stephen = { tunic = "woolLight", mantle = "turquoise", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- ACT 6:5
	SaulYoung = { tunic = "linen", mantle = "indigo", skin = "skin4", hair = "hair", bands = { "doorBlue" } }, -- "a young man's feet, whose name was Saul" (ACT 7:58)
	Philip = { tunic = "woolTan", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", holds = "staff", bands = { "cloth" } }, -- ACT 8:5
	Treasurer = { tunic = "white", mantle = "gold", skin = "skin7", hair = "hair", hood = true, holds = "roll", bands = { "gold", "turquoise" } }, -- "a man of Ethiopia, an eunuch of great authority" (ACT 8:27)
	HighPriest = { tunic = "linen", mantle = "doorBlue", skin = "skin4", hair = "dove", beard = "dove", hood = true, bands = { "gold", "red" } }, -- "Annas the high priest" (ACT 4:6)
	-- Saul, Cornelius and Peter (episodes 60-61).
	Saul = { tunic = "linen", mantle = "indigo", skin = "skin4", hair = "hair", beard = "hair", hood = true, bands = { "doorBlue", "gold" } }, -- ACT 9:1
	Ananias = { tunic = "woolLight", mantle = "woolTan", skin = "skin4", hair = "dove", beard = "dove", bands = { "cloth" } }, -- "a certain disciple at Damascus" (ACT 9:10)
	Barnabas = { tunic = "woolLight", mantle = "turquoise", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- ACT 9:27
	Cornelius = { tunic = "red", mantle = "white", skin = "skin3", hair = "dove", bands = { "brass", "red" } }, -- "a centurion of the band called the Italian band" (ACT 10:1)
	Rhoda = { tunic = "woolLight", skin = "skin4", hair = "hair", woman = true, scale = 0.86, bands = { "turquoise" } }, -- "a damsel ... named Rhoda" (ACT 12:13)
	MaryMark = { tunic = "woolLight", mantle = "indigo", skin = "skin4", hair = "dove", woman = true, hood = true, bands = { "gold" } }, -- "Mary the mother of John" (ACT 12:12)
	-- Paul's journeys (episodes 62-63).
	Paul = { tunic = "woolLight", mantle = "woolDark", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- "Saul, (who also is called Paul,)" (ACT 13:9)
	Silas = { tunic = "woolTan", mantle = "doorBlue", skin = "skin4", hair = "hair", beard = "hair", bands = { "cloth" } }, -- ACT 15:40
	Lydia = { tunic = "linen", mantle = "indigo", skin = "skin3", hair = "hair", woman = true, hood = true, bands = { "red", "gold" } }, -- "a seller of purple" (ACT 16:14)
	Damsel = { tunic = "woolLight", skin = "skin4", hair = "hair", woman = true, scale = 0.86, bands = { "red" } }, -- ACT 16:16
	Jailer = { tunic = "woolDark", skin = "skin3", hair = "hair", beard = "hair", bands = { "brass" } }, -- "the keeper of the prison" (ACT 16:27)
	Magistrate = { tunic = "white", mantle = "red", skin = "skin3", hair = "dove", bands = { "red", "gold" } }, -- ACT 16:20
	Philosopher = { tunic = "white", mantle = "woolLight", skin = "skin3", hair = "dove", beard = "dove", bands = { "linen" } }, -- "philosophers of the Epicureans, and of the Stoicks" (ACT 17:18)
	Shipmaster = { tunic = "woolTan", mantle = "woolDark", skin = "skin5", hair = "hair", beard = "dove", hood = true, bands = { "turquoise" } }, -- "the master and the owner of the ship" (ACT 27:11)
	Sailor = { tunic = "woolTan", skin = "skin5", hair = "hair", beard = "hair", bands = { "cloth" } }, -- "the shipmen" (ACT 27:27)
	Islander = { tunic = "woolDark", mantle = "woolTan", skin = "skin5", hair = "hair", beard = "hair", bands = { "red" } }, -- "the barbarous people" (ACT 28:2)
	Publius = { tunic = "white", mantle = "doorBlue", skin = "skin5", hair = "dove", beard = "dove", bands = { "gold" } }, -- "the chief man of the island" (ACT 28:7)
	-- The letters and the seven churches (episodes 64-65).
	Tychicus = { tunic = "woolTan", mantle = "doorBlue", skin = "skin4", hair = "hair", beard = "hair", holds = "staff", bands = { "cloth" } }, -- COL 4:7
	Onesimus = { tunic = "woolTan", skin = "skin5", hair = "hair", bands = { "cloth" } }, -- COL 4:9
	Philemon = { tunic = "white", mantle = "indigo", skin = "skin4", hair = "dove", beard = "dove", bands = { "gold" } }, -- PHM 1:1
	Apphia = { tunic = "woolLight", mantle = "red", skin = "skin4", hair = "hair", woman = true, hood = true, bands = { "gold" } }, -- PHM 1:2
	Bandit = { tunic = "woolDark", mantle = "woolDark", skin = "skin5", hair = "hair", beard = "hair", hood = true, holds = "stick", bands = { "leather" } }, -- the hill roads
	Elder = { tunic = "woolLight", mantle = "indigo", skin = "skin4", hair = "dove", beard = "dove", holds = "roll", bands = { "cloth" } }, -- the one who reads the book to each church (REV 1:3)
	ElderWhite = { tunic = "white", mantle = "white", skin = "skin4", hair = "dove", beard = "dove", bands = { "gold" } }, -- "clothed in white raiment; and they had on their heads crowns of gold" (REV 4:4)
	Robed = { tunic = "white", mantle = "white", skin = "skin5", hair = "hair", bands = { "palmLeaf" } }, -- "clothed with white robes, and palms in their hands" (REV 7:9)
	JohnOld = { tunic = "woolLight", mantle = "woolDark", skin = "skin4", hair = "dove", beard = "dove", bands = { "cloth" } }, -- "I John" (REV 1:9)
	BenjaminRaiment = { tunic = "linen", mantle = "turquoise", skin = "skin3", scale = 0.9, bands = { "gold", "red", "gold" } }, -- GEN 45:22
} :: { [string]: Person }

function Folk.draw(kit: any, who: string)
	local it = Folk.WHO[who]
	local first = #kit.specs + 1
	local add, ball, rod, turned = kit.add, kit.ball, kit.rod, kit.turned
	local skin, hair = it.skin or "skin4", it.hair or "hair"
	local child = (it.scale or 1) < 0.7
	local function part(move: string, pivot: { number }?)
		kit.move, kit.pivot = move, pivot or { 0, 0, 0 }
	end

	for i, side in { -1, 1 } do
		part(if i == 1 then "legA" else "legB", { side * 0.1, 0.78, 0 })
		rod({ side * 0.1, 0.1, 0 }, { side * 0.1, 0.78, 0 }, 0.055, skin, true)
		ball({ 0.12, 0.1, 0.25 }, { side * 0.1, 0.06, 0.05 }, skin)
		add("Block", { 0.13, 0.025, 0.27 }, { side * 0.1, 0.0125, 0.05 }, "leather")
	end

	part("body")
	local hem = if it.woman then 0.2 else 0.46
	turned({ { hem, 0.275 }, { 0.96, 0.19 }, { 1.22, 0.2 } }, it.tunic, 0.085)
	turned({ { 1.22, 0.2 }, { 1.32, 0.17 }, { 1.4, 0.08 } }, it.tunic, 0.03)
	turned({ { 0.95, 0.202 }, { 1.0, 0.202 } }, "leather", 0.05)
	for i, color in it.bands or {} do
		local low = hem + 0.03 + i * 0.075
		local r = 0.279 - 0.085 * (low - hem) / (0.96 - hem)
		turned({ { low, r }, { low + 0.05, r } }, color, 0.06)
	end
	ball({ 0.5, 0.19, 0.29 }, { 0, 1.285, 0 }, it.tunic)
	for k, color in it.collar or {} do
		turned({ { 1.32 + k * 0.022, 0.2 - k * 0.028 }, { 1.348 + k * 0.022, 0.185 - k * 0.028 } }, color, 0.05)
	end
	if it.skins then
		for k = 0, 9 do
			local a = math.pi * 2 * k / 10
			ball({ 0.2, 0.14, 0.11 }, { math.sin(a) * 0.27, hem + 0.02, math.cos(a) * 0.27 }, if it.tunic == "coat" then "coatLight" else "cloth")
		end
	elseif it.mantle then -- over one shoulder and down the back
		kit.chain({ { -0.22, 1.32, 0.1 }, { -0.1, 1.23, 0.19 }, { 0.06, 1.1, 0.2 }, { 0.19, 0.99, 0.08 } }, 0.055, { it.mantle })
		ball({ 0.25, 0.17, 0.32 }, { -0.19, 1.325, -0.02 }, it.mantle)
		ball({ 0.48, 0.86, 0.17 }, { -0.01, 0.94, -0.155 }, it.mantle)
	end
	rod({ 0, 1.33, 0 }, { 0, 1.46, 0 }, 0.058, skin, true)

	for i, side in { -1, 1 } do
		-- An arm swings with the leg on the other side.
		if it.arms == "up" or it.arms == side then -- EXO 17:11, "when Moses held up his hand"
			part("body")
			ball({ 0.18, 0.18, 0.18 }, { side * 0.25, 1.28, 0 }, it.tunic)
			rod({ side * 0.25, 1.28, 0 }, { side * 0.4, 1.52, 0.06 }, 0.07, it.tunic, true)
			rod({ side * 0.4, 1.52, 0.06 }, { side * 0.36, 1.84, 0.12 }, 0.044, skin)
			ball({ 0.1, 0.13, 0.1 }, { side * 0.36, 1.9, 0.12 }, skin)
			if side == 1 and it.holds == "staff" then -- "the rod of God in mine hand" (EXO 17:9)
				rod({ 0.5, 1.78, 0.14 }, { -0.62, 2.12, 0.12 }, 0.026, "wood", true)
			end
			continue
		end
		part(if i == 1 then "legB" else "legA", { side * 0.25, 1.28, 0 })
		ball({ 0.17, 0.18, 0.18 }, { side * 0.25, 1.26, 0 }, it.tunic)
		rod({ side * 0.25, 1.28, 0 }, { side * 0.31, 1.06, 0.02 }, 0.07, it.tunic, true)
		rod({ side * 0.31, 1.06, 0.02 }, { side * 0.3, 0.84, 0.1 }, 0.044, skin)
		ball({ 0.095, 0.12, 0.1 }, { side * 0.3, 0.8, 0.12 }, skin)
		if side == 1 and it.holds == "staff" then
			rod({ 0.3, 0.02, 0.16 }, { 0.3, 1.62, 0.12 }, 0.024, "wood", true)
		elseif side == 1 and it.holds == "spear" then
			rod({ 0.3, 0.1, 0.16 }, { 0.3, 1.74, 0.12 }, 0.02, "wood", true)
			ball({ 0.07, 0.24, 0.03 }, { 0.3, 1.82, 0.12 }, "brickFired") -- a bronze point
		elseif side == 1 and it.holds == "sword" then -- "his sword drawn in his hand" (JOS 5:13)
			rod({ 0.3, 0.78, 0.1 }, { 0.3, 0.8, 0.24 }, 0.024, "wood", true)
			add("Block", { 0.05, 0.03, 0.8 }, { 0.3, 0.82, 0.62 }, "silver")
		elseif side == 1 and it.holds == "stick" then
			rod({ 0.3, 0.3, 0.2 }, { 0.3, 1.2, 0.08 }, 0.026, "bark", true)
		elseif side == 1 and it.holds == "sickle" then -- "the reapers" (RUT 2:3): a short handle and a curved blade
			rod({ 0.3, 0.8, 0.14 }, { 0.3, 0.84, 0.36 }, 0.026, "wood", true)
			kit.chain({ { 0.3, 0.84, 0.36 }, { 0.3, 0.96, 0.46 }, { 0.3, 1.08, 0.42 }, { 0.3, 1.12, 0.3 } }, 0.018, { "silver" })
		end
	end
	if it.fleece then
		part("body")
		ball({ 0.3, 0.2, 0.28 }, { 0, 1.4, -0.03 }, "woolDark")
		for i, side in { -1, 1 } do
			part(if i == 1 then "legB" else "legA", { side * 0.25, 1.28, 0 })
			ball({ 0.15, 0.2, 0.16 }, { side * 0.3, 0.83, 0.1 }, "woolDark")
		end
	end
	if it.holds == "firepot" then
		part("legA", { 0.25, 1.28, 0 })
		ball({ 0.24, 0.22, 0.24 }, { 0.3, 0.66, 0.16 }, "brickDark")
		ball({ 0.13, 0.2, 0.13 }, { 0.3, 0.83, 0.16 }, "flame")
		ball({ 0.07, 0.13, 0.07 }, { 0.3, 0.86, 0.16 }, "flameLight")
	elseif it.holds == "pitcher" then
		part("body")
		ball({ 0.32, 0.4, 0.32 }, { 0.3, 1.5, -0.02 }, "brick")
		add("Cylinder", { 0.16, 0.14, 0.16 }, { 0.3, 1.74, -0.02 }, "brickDark")
		rod({ 0.3, 1.2, 0.06 }, { 0.42, 1.44, 0.12 }, 0.045, skin)
	elseif it.holds == "timbrel" then -- EXO 15:20: a hoop with a skin, struck by hand
		part("legA", { 0.25, 1.28, 0 })
		add("Cylinder", { 0.36, 0.07, 0.36 }, { 0.32, 0.8, 0.22 }, "woolLight", { axis = { 0, 0, 1 } })
		add("Cylinder", { 0.4, 0.05, 0.4 }, { 0.32, 0.8, 0.2 }, "timber", { axis = { 0, 0, 1 } })
		for k = 0, 4 do
			ball({ 0.06, 0.06, 0.04 }, { 0.32 + math.cos(k * 1.26) * 0.19, 0.8 + math.sin(k * 1.26) * 0.19, 0.22 }, "gold")
		end
	elseif it.holds == "harp" then -- "David took an harp, and played with his hand" (1SA 16:23): a small lyre
		part("legA", { 0.25, 1.28, 0 })
		rod({ 0.22, 0.62, 0.22 }, { 0.2, 1.08, 0.26 }, 0.025, "timber")
		rod({ 0.46, 0.62, 0.22 }, { 0.5, 1.08, 0.26 }, 0.025, "timber")
		rod({ 0.18, 1.08, 0.26 }, { 0.52, 1.1, 0.26 }, 0.025, "timberDark")
		add("Block", { 0.3, 0.16, 0.08 }, { 0.34, 0.62, 0.22 }, "timberDark")
		for k = 0, 4 do
			rod({ 0.25 + k * 0.05, 0.68, 0.24 }, { 0.25 + k * 0.05, 1.07, 0.26 }, 0.004, "straw", true)
		end
	elseif it.holds == "roll" then -- "a roll of a book" (JER 36:2), held in both hands
		part("legA", { 0.25, 1.28, 0 })
		add("Cylinder", { 0.46, 0.1, 0.1 }, { 0.16, 0.95, 0.3 }, "woolTan", { axis = { 0, 1, 0 } })
		add("Cylinder", { 0.46, 0.1, 0.1 }, { -0.16, 0.95, 0.3 }, "woolTan", { axis = { 0, 1, 0 } })
		add("Block", { 0.3, 0.42, 0.01 }, { 0, 0.95, 0.32 }, "woolLight")
	elseif it.holds == "bow" then -- Jonathan's bow (1SA 18:4, 20:20)
		part("legA", { 0.25, 1.28, 0 })
		kit.chain({ { 0.3, 0.4, 0.1 }, { 0.36, 0.7, 0.18 }, { 0.36, 1.0, 0.18 }, { 0.3, 1.3, 0.1 } }, 0.022, { "timberDark" })
		rod({ 0.3, 0.4, 0.1 }, { 0.3, 1.3, 0.1 }, 0.005, "straw", true)
	elseif it.holds == "sling" then -- "his sling was in his hand" (1SA 17:40)
		part("legA", { 0.25, 1.28, 0 })
		rod({ 0.3, 1.0, 0.1 }, { 0.32, 0.7, 0.12 }, 0.012, "leather", true)
		ball({ 0.08, 0.05, 0.06 }, { 0.32, 0.68, 0.12 }, "leather")
	elseif it.holds == "horn" then -- "trumpets of rams' horns" (JOS 6:4), blown
		part("body")
		kit.chain({ { 0, 1.49, 0.2 }, { 0.06, 1.46, 0.34 }, { 0.15, 1.5, 0.47 }, { 0.2, 1.62, 0.55 } }, 0.04, { "horn" })
		ball({ 0.13, 0.15, 0.13 }, { 0.22, 1.67, 0.57 }, "horn")
		rod({ 0.28, 1.24, 0.06 }, { 0.12, 1.42, 0.34 }, 0.046, skin)
	elseif it.holds == "rock" then -- "a stone upon his shoulder" (JOS 4:5)
		part("body")
		ball({ 0.46, 0.36, 0.5 }, { 0.26, 1.5, 0 }, "stone")
		rod({ 0.3, 1.2, 0.08 }, { 0.46, 1.46, 0.14 }, 0.046, skin)
	elseif it.holds == "ark" then -- "an ark of bulrushes" (EXO 2:3)
		part("body")
		for k = 0, 2 do
			rod({ -0.36, 0.98 + k * 0.1, 0.36 }, { 0.36, 0.98 + k * 0.1, 0.36 }, 0.15, if k == 2 then "reed" else "pitch")
		end
	elseif it.holds == "baby" then
		part("body")
		rod({ -0.16, 1.02, 0.27 }, { 0.14, 1.08, 0.27 }, 0.11, "white")
		rod({ -0.1, 0.96, 0.28 }, { -0.06, 1.16, 0.28 }, 0.118, "yellow", true)
		ball({ 0.17, 0.18, 0.16 }, { 0.21, 1.13, 0.28 }, skin)
	elseif it.holds == "wood" then
		part("body")
		for k = 0, 5 do
			rod({ -0.5, 1.02 + k // 3 * 0.13, -0.24 - k % 3 * 0.11 }, { 0.5, 1.02 + k // 3 * 0.13, -0.24 - k % 3 * 0.11 }, 0.058, if k % 2 == 0 then "timber" else "bark", true)
		end
		rod({ -0.16, 1.3, 0.12 }, { -0.16, 1.0, -0.4 }, 0.02, "straw", true)
		rod({ 0.16, 1.3, 0.12 }, { 0.16, 1.0, -0.4 }, 0.02, "straw", true)
	end
	if it.holy then
		part("body")
		turned({ { 0.98, 0.215 }, { 1.2, 0.218 } }, "gold", 0.08) -- the ephod, and over it the breastplate of twelve stones
		turned({ { 1.03, 0.222 }, { 1.08, 0.222 } }, "red", 0.06)
		add("Block", { 0.2, 0.2, 0.05 }, { 0, 1.2, 0.21 }, "yellow")
		for k = 0, 11 do
			ball({ 0.04, 0.035, 0.03 }, { (k % 3 - 1) * 0.06, 1.265 - k // 3 * 0.044, 0.24 }, ({ "red", "leafDark", "indigo", "turquoise", "grapeFruit" })[k % 5 + 1])
		end
		part("head", { 0, 1.42, 0 })
		add("Block", { 0.2, 0.05, 0.03 }, { 0, 1.715, 0.16 }, "gold")
	end
	if it.holds == "tables" then -- "the two tables of the testimony" (EXO 32:15)
		part("body")
		for _, side in { -1, 1 } do
			add("Block", { 0.25, 0.4, 0.06 }, { side * 0.135, 1.08, 0.31 }, "stoneDark")
			ball({ 0.25, 0.16, 0.06 }, { side * 0.135, 1.28, 0.31 }, "stoneDark")
			for k = 0, 3 do
				add("Block", { 0.16, 0.015, 0.02 }, { side * 0.135, 1.22 - k * 0.075, 0.34 }, "rockDark")
			end
		end
	end
	if it.holds == "coat" then -- "his coat of many colours" (GEN 37:23), carried over the arms
		part("body")
		for k = 0, 5 do
			kit.add("Block", { 0.12, 0.62, 0.1 }, { -0.3 + k * 0.12, 0.82, 0.36 }, ({ "red", "yellow", "indigo", "cloth", "redPale", "turquoise" })[k + 1])
		end
	elseif it.holds == "basket" then
		part("body")
		kit.add("Cylinder", { 0.42, 0.17, 0.42 }, { 0, 0.93, 0.36 }, "straw")
		for k = 0, 5 do
			local a = k * 1.05
			ball({ 0.13, 0.12, 0.13 }, { math.sin(a) * 0.12, 1.03, 0.36 + math.cos(a) * 0.12 }, ({ "figFruit", "barley", "pomegranateFruit" })[k % 3 + 1])
		end
	end

	part("head", { 0, 1.42, 0 })
	local big = if child then 1.14 else 1
	ball({ 0.33 * big, 0.36 * big, 0.32 * big }, { 0, 1.58, 0 }, skin)
	for _, side in { -1, 1 } do
		ball({ 0.074, 0.09, 0.03 }, { side * 0.065, 1.59, 0.147 * big }, "white")
		ball({ 0.046, 0.064, 0.026 }, { side * 0.062, 1.587, 0.16 * big }, "hair")
		rod({ side * 0.036, 1.662, 0.152 * big }, { side * 0.108, 1.655, 0.134 * big }, 0.009, hair, true)
	end
	ball({ 0.05, 0.07, 0.06 }, { 0, 1.545, 0.163 * big }, skin)
	if it.nemes then
		ball({ 0.4, 0.3, 0.39 }, { 0, 1.7, -0.03 }, "gold")
		for k = 0, 2 do
			ball({ 0.41, 0.05, 0.4 }, { 0, 1.66 + k * 0.07, -0.03 }, "indigo")
		end
		for _, side in { -1, 1 } do
			ball({ 0.14, 0.5, 0.2 }, { side * 0.2, 1.46, 0.02 }, "gold")
			for k = 0, 2 do
				ball({ 0.15, 0.05, 0.2 }, { side * 0.2, 1.34 + k * 0.1, 0.03 }, "indigo")
			end
		end
		rod({ 0, 1.74, 0.16 }, { 0, 1.86, 0.2 }, 0.02, "gold", true)
		rod({ 0, 1.4, 0.15 }, { 0, 1.26, 0.18 }, 0.028, "wig", true) -- a king's false beard
	elseif it.shaven then
		ball({ 0.335 * big, 0.2 * big, 0.33 * big }, { 0, 1.69, -0.02 }, skin)
	elseif it.wig then
		ball({ 0.385 * big, 0.25 * big, 0.375 * big }, { 0, 1.715, -0.03 }, "wig")
		ball({ 0.35, 0.36, 0.2 }, { 0, 1.55, -0.1 }, "wig")
		for _, side in { -1, 1 } do
			ball({ 0.1, if it.woman then 0.42 else 0.28, 0.2 }, { side * 0.175, if it.woman then 1.5 else 1.56, -0.02 }, "wig")
		end
		rod({ -0.12, 1.69, 0.145 }, { 0.12, 1.69, 0.145 }, 0.03, "wig")
	elseif it.woman then
		local shawl = it.mantle or hair
		ball({ 0.31, 0.15, 0.22 }, { 0, 1.71, 0.065 }, hair)
		ball({ 0.41, 0.43, 0.37 }, { 0, 1.62, -0.055 }, shawl)
		ball({ 0.38, 0.5, 0.2 }, { 0, 1.42, -0.13 }, shawl)
		for _, side in { -1, 1 } do
			ball({ 0.1, 0.36, 0.2 }, { side * 0.165, 1.47, -0.01 }, shawl)
		end
	else
		ball({ 0.385 * big, 0.27 * big, 0.375 * big }, { 0, 1.7, -0.035 }, it.scarf or hair)
		ball({ 0.34, 0.36, 0.18 }, { 0, 1.55, -0.11 }, it.scarf or hair)
	end
	if it.hood then -- a mantle drawn over the head, so the face is in its shade
		ball({ 0.44, 0.34, 0.44 }, { 0, 1.72, 0.01 }, it.scarf or "cloth")
		ball({ 0.4, 0.46, 0.22 }, { 0, 1.5, -0.12 }, it.scarf or "cloth")
		for _, side in { -1, 1 } do
			ball({ 0.11, 0.44, 0.28 }, { side * 0.18, 1.52, 0.03 }, it.scarf or "cloth")
		end
	end
	if it.locks then
		for k = 0, 6 do
			local x = (k - 3) * 0.055
			rod({ x, 1.68, -0.15 }, { x * 1.4, 1.18 - math.abs(k - 3) * 0.03, -0.2 }, 0.032, hair)
		end
	end
	if it.blindfold then
		ball({ 0.41, 0.085, 0.4 }, { 0, 1.6, -0.01 }, "cloth")
	end
	if it.shines then
		ball({ 0.39, 0.42, 0.3 }, { 0, 1.57, 0.03 }, "glory")
		kit.specs[#kit.specs].name = "Glory"
	end
	if it.vail == "face" then
		ball({ 0.36, 0.42, 0.16 }, { 0, 1.57, 0.12 }, "cloth")
		ball({ 0.38, 0.4, 0.16 }, { 0, 1.36, 0.13 }, "cloth")
	elseif it.vail then
		ball({ 0.3, 0.26, 0.1 }, { 0, 1.5, 0.15 }, "cloth")
		ball({ 0.36, 0.3, 0.14 }, { 0, 1.36, 0.14 }, "cloth")
	end
	if it.beard then
		ball({ 0.28, 0.19, 0.24 }, { 0, 1.445, 0.045 }, it.beard)
		ball({ 0.16, if it.beard == "white" then 0.22 else 0.11, 0.08 }, { 0, if it.beard == "white" then 1.37 else 1.42, 0.14 }, it.beard)
	end
	rod({ -0.032, 1.482, 0.168 }, { 0.032, 1.482, 0.168 }, 0.009, "lip", true)
	kit.move, kit.pivot = nil, nil

	if it.dark then
		for i = first, #kit.specs do
			kit.specs[i].color = "abyss"
		end
	end
	local scale = it.scale or 1
	if scale ~= 1 then -- drawn at 0, 0, so everything shrinks toward the feet
		for i = first, #kit.specs do
			local spec = kit.specs[i]
			for axis = 1, 3 do
				spec.size[axis] *= scale
				spec.position[axis] *= scale
			end
		end
		local moved = {}
		for i = first, #kit.specs do
			local pivot = kit.specs[i].pivot
			if pivot and not moved[pivot] then -- shared by every shape of one limb
				moved[pivot] = true
				for axis = 1, 3 do
					pivot[axis] *= scale
				end
			end
		end
	end
end

return Folk

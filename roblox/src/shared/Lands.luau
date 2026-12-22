--!strict
-- Every land the story visits, by name, and where a place in it is in the
-- world. Pure, in metres. Newer lands (those with a NAME) are all built by
-- BuildLands: ground from height and kind, shapes from build, things that come
-- and go from SETS, work from SPOTS, and places to arrive from PLACES.

local Lands = {}

Lands.ALL = {
	eden = require("./Eden") :: any,
	field = require("./Field") :: any,
	homestead = require("./Homestead") :: any,
	nod = require("./Nod") :: any,
	shinar = require("./Shinar") :: any,
	valley = require("./Valley") :: any,
	hold = require("./Hold") :: any,
	ararat = require("./Ararat") :: any,
	haran = require("./Haran") :: any,
	canaan = require("./Canaan") :: any,
	beersheba = require("./Beersheba") :: any,
	moriah = require("./Moriah") :: any,
	nahor = require("./Nahor") :: any,
	bethel = require("./Bethel") :: any,
	jabbok = require("./Jabbok") :: any,
	dothan = require("./Dothan") :: any,
	dream = require("./Dream") :: any,
	egypt = require("./Egypt") :: any,
	palace = require("./Palace") :: any,
	city = require("./City") :: any,
	dan = require("./Dan") :: any,
	plain = require("./Plain") :: any,
	goshen = require("./Goshen") :: any,
	bondage = require("./Bondage") :: any,
	midian = require("./Midian") :: any,
	etham = require("./Etham") :: any,
	redsea = require("./RedSea") :: any,
	marah = require("./Marah") :: any,
	rephidim = require("./Rephidim") :: any,
	sinai = require("./Sinai") :: any,
	dwelling = require("./Dwelling") :: any,
	eshcol = require("./Eshcol") :: any,
	kadesh = require("./Kadesh") :: any,
	edomway = require("./Edomway") :: any,
	pethor = require("./Pethor") :: any,
	moabroad = require("./Moabroad") :: any,
	highplaces = require("./Highplaces") :: any,
	plains = require("./Plains") :: any,
	nebo = require("./Nebo") :: any,
	jericho = require("./Jericho") :: any,
	jordan = require("./Jordan") :: any,
	gibeon = require("./Gibeon") :: any,
	shechem = require("./Shechem") :: any,
	inheritance = require("./Inheritance") :: any,
	uz = require("./Uz") :: any,
	wilds = require("./Wilds") :: any,
	ephraim = require("./Ephraim") :: any,
	tabor = require("./Tabor") :: any,
	ophrah = require("./Ophrah") :: any,
	harod = require("./Harod") :: any,
	sorek = require("./Sorek") :: any,
	lehi = require("./Lehi") :: any,
	bethlehem = require("./Bethlehem") :: any,
	shiloh = require("./Shiloh") :: any,
	benjamin = require("./Benjamin") :: any,
	elah = require("./Elah") :: any,
	engedi = require("./Engedi") :: any,
	zion = require("./Zion") :: any,
	solomon = require("./Solomon") :: any,
	samaria = require("./Samaria") :: any,
	carmel = require("./Carmel") :: any,
	damascus = require("./Damascus") :: any,
	joppa = require("./Joppa") :: any,
	nineveh = require("./Nineveh") :: any,
	babylon = require("./Babylon") :: any,
	shushan = require("./Shushan") :: any,
	nazareth = require("./Nazareth") :: any,
	galilee = require("./Galilee") :: any,
	bethany = require("./Bethany") :: any,
	colony = require("./Colony") :: any,
	vision = require("./Vision") :: any,
} :: { [string]: any }

-- The middle of the garden when no land is named.
function Lands.point(land: string?, at: { number }): (number, number, number)
	local it = Lands.ALL[land or "eden"]
	return it.ORIGIN[1] + at[1], at[3] or it.height(at[1], at[2]), it.ORIGIN[2] + at[2]
end

-- Lands built the newer way, in a fixed order.
function Lands.built(): { { name: string, land: any } }
	local list = {}
	for name, land in Lands.ALL do
		if land.NAME then
			table.insert(list, { name = name, land = land })
		end
	end
	table.sort(list, function(a, b)
		return a.name < b.name
	end)
	return list
end

export type Place = { land: string, at: { number }, face: { number }, own: boolean? }
function Lands.places(): { [string]: Place }
	local places = {}
	for _, it in Lands.built() do
		for name, place in it.land.PLACES do
			assert(not places[name], name .. " is there twice")
			places[name] = { land = it.name, at = place.at, face = place.face, own = place.own, high = place.high }
		end
	end
	return places
end

return Lands

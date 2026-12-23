--!strict
-- Tools for drawing things from simple shapes. Pure data, in metres: each tool
-- adds part specs to "specs", which the server turns into Parts.

type Point = { number }

return function(): any
	local specs: { any } = {}
	local count = 0
	local group, gx, gy, gz, flip = "", 0, 0, 0, 1
	local kit: any = { specs = specs }
	-- How the parts being added move, the point they move around, and whose
	-- body they are (see Motion.client).
	kit.move = nil :: string?
	kit.pivot = nil :: Point?
	kit.person = nil :: number?
	kit.animal = nil :: number? -- which animal, from Animals.HERD (see Animals.client)

	-- Begin a thing at x, z (world metres), standing on ground of height y. It
	-- faces +Z, or -Z when turned.
	local function start(name: string, x: number, z: number, turnedRound: boolean?, y: number?)
		group, gx, gy, gz, flip = name, x, y or 0, z, if turnedRound then -1 else 1
	end
	local function add(shape: string, size: Point, at: Point, color: string, extra: any?): any
		count += 1
		local spec = {
			name = group .. count,
			group = group,
			shape = shape,
			size = size,
			position = { gx + at[1] * flip, gy + at[2], gz + at[3] * flip },
			color = color,
			collide = false,
			move = kit.move,
			pivot = kit.pivot,
			person = kit.person,
			animal = kit.animal,
		}
		for key, value in extra or {} do
			(spec :: any)[key] = value
		end
		table.insert(specs, spec)
		return spec
	end
	local function ball(size: Point, at: Point, color: string)
		add("Ball", size, at, color)
	end
	-- A round rod from one point to another, with rounded ends.
	local function rod(a: Point, b: Point, radius: number, color: string, plain: boolean?)
		local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
		local length = math.sqrt(dx * dx + dy * dy + dz * dz)
		add("Cylinder", { radius * 2, length, radius * 2 }, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }, color, { axis = { dx / length * flip, dy / length, dz / length * flip } })
		if not plain then
			local d = radius * 2
			ball({ d, d, d }, a, color)
			ball({ d, d, d }, b, color)
		end
	end
	-- Rods joined end to end: one round joint each, where separate rods have two.
	local function chain(path: { Point }, radius: number, colors: { string }, closed: boolean?)
		local d = radius * 2
		for i = 1, #path - 1 do
			local color = colors[(i - 1) % #colors + 1]
			rod(path[i], path[i + 1], radius, color, true)
			ball({ d, d, d }, path[i], color)
		end
		if not closed then
			ball({ d, d, d }, path[#path], colors[(#path - 2) % #colors + 1])
		end
	end
	-- A smooth round shape from thin discs. Profile: { height, radius } pairs.
	local function turned(profile: { Point }, color: string, step: number)
		for i = 1, #profile - 1 do
			local y0, r0, y1, r1 = profile[i][1], profile[i][2], profile[i + 1][1], profile[i + 1][2]
			local n = math.max(1, math.ceil((y1 - y0) / step))
			for k = 1, n do
				local r = r0 + (r1 - r0) * (k - 0.5) / n
				local h = (y1 - y0) / n
				add("Cylinder", { r * 2, h, r * 2 }, { 0, y0 + h * (k - 0.5), 0 }, color)
			end
		end
	end
	-- Repeatable unevenness, from -1 to 1.
	local function uneven(n: number): number
		local v = math.sin(n * 12.9898) * 43758.5453
		return (v - math.floor(v)) * 2 - 1
	end

	-- A far mountain at x, y, z: a ridge of rough peaks turned every way, with
	-- snow on the higher ones.
	function kit.mountain(x: number, y: number, z: number, wide: number, tall: number, seed: number, bare: { string }?) -- bare: two colours, and no snow
		local function cone(cx: number, cz: number, base: number, w: number, h: number, angle: number, light: string, dark: string)
			for k = 0, 3 do
				local a = angle + (k + 0.5) * math.pi / 2
				local dx, dz = math.sin(a), math.cos(a)
				local far = w / 4 * math.sqrt(2)
				add("Corner", { w / 2, h, w / 2 }, { cx + dx * far, base + h / 2, cz + dz * far }, if k % 2 == 0 then light else dark, { axis = { -dx * flip, 0, -dz * flip } })
			end
		end
		local parts = { { 0, 0, 1, 1 }, { 0.34, 0.07, 0.72, 0.8 }, { -0.36, -0.05, 0.6, 0.78 }, { 0.62, -0.06, 0.4, 0.6 } }
		if bare then -- a worn ridge of many heads, so that it is not taken for a pyramid
			parts = { { 0, 0, 0.9, 0.7 }, { 0.2, 0.06, 1, 0.62 }, { -0.2, -0.04, 0.82, 0.66 }, { 0.42, -0.05, 0.74, 0.6 }, { -0.42, 0.08, 0.6, 0.62 }, { 0.66, 0.05, 0.46, 0.56 }, { -0.66, -0.02, 0.38, 0.5 } }
		end
		for i, part in parts do
			local side = if uneven(seed) > 0 then 1 else -1
			local angle = uneven(seed * 7 + i) * math.pi
			local cx, cz = x + part[1] * wide * side, z + part[2] * wide
			local h, w = tall * part[3] * (1 + 0.1 * uneven(seed + i)), wide * part[4]
			cone(cx, cz, y, w, h, angle, if bare then bare[1] else "rock", if bare then bare[2] else "rockDark")
			if bare then -- more sides to each head, and broken shoulders
				cone(cx, cz, y, w * 0.86, h * 0.97, angle + 0.79, bare[1], bare[2])
				cone(cx + w * 0.2 * math.sin(angle * 3), cz + w * 0.2 * math.cos(angle * 3), y, w * 0.6, h * 0.8, angle + 0.4, bare[2], bare[1])
			elseif part[3] > 0.5 then
				cone(cx, cz, y + h * 0.66, w * 0.37, h * 0.37, angle + 0.5, "snow", "snowShade")
			end
		end
	end
	-- A tuft of half-dry grass at x, z (world metres): soft leaf-shaped blades,
	-- tall in the middle, lower and leaning outside.
	function kit.tuft(x: number, z: number, seed: number)
		start("Grass", x, z)
		kit.move, kit.pivot = "grass", { x, 0, z }
		for k = 1, 6 + seed % 2 do
			local angle = k * 2.4 + seed
			local outer = if k <= 2 then 0.15 else 1
			local lean = outer * (0.14 + 0.06 * math.abs(uneven(seed * 10 + k)))
			local tall = 0.36 - 0.12 * outer + 0.08 * uneven(seed * 20 + k)
			local dx, dz = math.cos(angle) * lean, math.sin(angle) * lean
			local length = math.sqrt(dx * dx + tall * tall + dz * dz)
			local color = if k % 3 == 0 then "straw" elseif k % 3 == 1 then "grass" else "grassLight"
			add("Ball", { 0.047, length * 1.1, 0.047 }, { dx * 0.6, tall * 0.46, dz * 0.6 }, color, { axis = { dx / length, tall / length, dz / length } })
		end
		kit.move, kit.pivot = nil, nil
	end

	kit.start = start
	kit.add = add
	kit.ball = ball
	kit.rod = rod
	kit.chain = chain
	kit.turned = turned
	kit.uneven = uneven
	return kit
end

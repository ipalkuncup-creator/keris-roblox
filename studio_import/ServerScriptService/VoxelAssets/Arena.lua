-- Type: ModuleScript
local Builder = require(script.Parent.VoxelBuilder)
local VOXEL = 0.5
local SIZE, HEIGHT = 96, 48
local box = Builder.box

local function disc(grid, key, x, y, z, radius)
	for dz = -radius, radius do
		local dx = math.floor(math.sqrt(radius * radius - dz * dz))
		box(grid, key, x - dx, y, z + dz, x + dx, y, z + dz)
	end
end

local function streamX(z)
	return 3 + math.floor((z - 64) * 0.99 + math.sin((z - 64) / 3) * 1.6)
end

local function ground(grid, detail)
	box(grid, "grass_base", 0, 0, 0, 95, 0, 95)
	for i = 0, 1 do
		box(grid, "temple_grey", i, 0, i, 95 - i, 1, i)
		box(grid, "temple_grey", i, 0, 95 - i, 95 - i, 1, 95 - i)
		box(grid, "temple_grey", i, 0, i, i, 1, 95 - i)
		box(grid, "temple_grey", 95 - i, 0, i, 95 - i, 1, 95 - i)
	end
	for _, x in {0, 95} do
		for _, z in {0, 95} do
			for y = 2, 7 do
				local reach = 9 - y
				box(grid, "temple_grey", math.max(0, x - reach), y, math.max(0, z - reach),
					math.min(95, x + reach), y, math.min(95, z + reach))
			end
		end
	end

	local function road(ax, az, bx, bz)
		local steps = math.max(math.abs(bx - ax), math.abs(bz - az))
		for i = 0, steps do
			local x = math.round(ax + (bx - ax) * i / steps)
			local z = math.round(az + (bz - az) * i / steps)
			disc(grid, "sand_path", x, 1, z, 2 + math.floor((i % 9) / 6))
		end
	end
	box(grid, "sand_path", 45, 1, 74, 51, 1, 95)
	road(17, 50, 15, 68)
	road(15, 68, 37, 84)
	road(37, 84, 48, 87)
	road(48, 87, 80, 70)
	road(80, 70, 82, 49)
	road(82, 49, 77, 26)
	road(77, 26, 64, 16)
	road(64, 16, 32, 16)
	road(32, 16, 20, 50)
	road(48, 15, 48, 24)
	road(17, 49, 34, 49)
	road(62, 49, 81, 49)
	road(80, 70, 82, 83)

	for z = 53, 76 do
		local half = math.min(21, 14 + math.min(z - 53, 76 - z))
		box(grid, "temple_grey", 48 - half, 1, z, 48 + half, 1, z)
		for x = 48 - half + 1, 48 + half - 1 do
			if x % 4 == 0 or z % 4 == 0 then
				box(grid, "tile_dark", x, 1, z, x, 1, z)
			end
		end
	end

	for z = 64, 95 do
		local x = streamX(z)
		box(grid, nil, x - 2, 0, z, x + 2, 1, z)
		box(detail, "stream_water", x - 2, 0, z, x + 2, 0, z)
	end
	for _, z in {74, 86} do
		local x = streamX(z)
		box(grid, "earth_wood", x - 5, 1, z - 2, x + 5, 1, z + 2)
		box(grid, "roof_trim", x - 5, 2, z - 2, x + 5, 2, z - 2)
		box(grid, "roof_trim", x - 5, 2, z + 2, x + 5, 2, z + 2)
	end
end

local function perimeter(grid)
	for _, edge in {3, 92} do
		box(grid, "terracotta_red", edge, 1, 3, edge, 3, 92)
	end
	box(grid, "terracotta_red", 3, 1, 3, 92, 3, 3)
	box(grid, "terracotta_red", 3, 1, 92, 43, 3, 92)
	box(grid, "terracotta_red", 53, 1, 92, 92, 3, 92)
	for i = 10, 86, 8 do
		if i < 58 or i > 67 then
			box(grid, "temple_grey", 2, 4, i, 4, 4, i + 1)
		end
		box(grid, "temple_grey", 91, 4, i, 93, 4, i + 1)
		box(grid, "temple_grey", i, 4, 2, i + 1, 4, 4)
		if i + 1 < 44 or i > 52 then
			box(grid, "temple_grey", i, 4, 91, i + 1, 4, 93)
		end
	end
	local outlet = streamX(92)
	box(grid, nil, outlet - 2, 1, 92, outlet + 2, 2, 92)
	box(grid, nil, 3, 1, 63, 3, 2, 66)
	for _, x in {43, 53} do
		box(grid, "terracotta_red", x - 1, 1, 90, x + 1, 7, 94)
		box(grid, "temple_grey", x - 2, 8, 89, x + 2, 8, 95)
	end
end

local function stupa(grid, detail)
	local x, z = 48, 36
	for level = 0, 2 do
		local half, y = 13 - level * 3, 2 + level * 3
		box(grid, "temple_grey", x - half, y, z - half, x + half, y + 2, z + half)
		box(grid, "tile_dark", x - half, y, z - half, x + half, y, z + half)
		for step = 0, 2 do
			local reach = half + 3 - step
			box(grid, "temple_grey", x - 2, y, z - reach, x + 2, y + step, z - reach)
			box(grid, "temple_grey", x - 2, y, z + reach, x + 2, y + step, z + reach)
			box(grid, "temple_grey", x - reach, y, z - 2, x - reach, y + step, z + 2)
			box(grid, "temple_grey", x + reach, y, z - 2, x + reach, y + step, z + 2)
		end
		local radius = half - 1
		for i = 0, 11 do
			local angle = (i + 0.5) * math.pi / 6
			local dx, dz = math.round(math.cos(angle) * radius), math.round(math.sin(angle) * radius)
			disc(detail, "temple_grey", x + dx, y + 3, z + dz, 1)
			box(detail, "tile_dark", x + dx, y + 4, z + dz, x + dx, y + 5, z + dz)
		end
	end
	for y = 11, 18 do
		local radius = math.floor(math.sqrt(32 - ((y - 11) * 0.72)^2))
		disc(grid, "temple_grey", x, y, z, radius)
		if y == 13 or y == 16 then
			for dx = -radius + 1, radius - 1, 2 do
				local dz = math.floor(math.sqrt(radius^2 - dx^2))
				box(grid, "tile_dark", x + dx, y, z + dz, x + dx, y, z + dz)
				box(grid, "tile_dark", x + dx, y, z - dz, x + dx, y, z - dz)
			end
		end
	end
	box(grid, "tile_dark", x - 1, 19, z - 1, x + 1, 20, z + 1)
	box(grid, "temple_grey", x, 21, z, x, 26, z)
end

local function joglo(grid, x, z)
	box(grid, "temple_grey", x - 5, 1, z - 4, x + 5, 2, z + 4)
	for _, dx in {-4, 4} do
		for _, dz in {-3, 3} do
			box(grid, "earth_wood", x + dx, 3, z + dz, x + dx, 8, z + dz)
		end
	end
	box(grid, "temple_grey", x - 2, 1, z + 5, x + 2, 1, z + 6)
	box(grid, "earth_wood", x - 4, 4, z - 3, x - 4, 4, z + 3)
	box(grid, "earth_wood", x + 4, 4, z - 3, x + 4, 4, z + 3)
	box(grid, "roof_trim", x - 6, 8, z - 5, x + 6, 8, z + 5)
	for tier = 0, 4 do
		box(grid, "terracotta_red", x - 6 + tier, 9 + tier, z - 5 + tier,
			x + 6 - tier, 9 + tier, z + 5 - tier)
	end
	box(grid, "roof_trim", x - 2, 14, z, x + 2, 14, z)
end

local function banyan(grid, x, z)
	box(grid, "earth_wood", x - 1, 2, z - 1, x + 1, 11, z + 1)
	for _, clump in {{0, 0, 13, 5}, {-4, 1, 11, 3}, {3, -3, 12, 4}, {3, 4, 10, 3}, {-2, -4, 10, 3}} do
		for dy = -2, 2 do
			disc(grid, if dy >= 1 then "bamboo_green" else "banyan_green",
				x + clump[1], clump[3] + dy, z + clump[2], clump[4] - math.abs(dy))
		end
	end
	for i = 0, 7 do
		local angle = i * math.pi / 4
		local rx, rz = x + math.round(math.cos(angle) * 5), z + math.round(math.sin(angle) * 5)
		box(grid, "earth_wood", rx, 3 + i % 4, rz, rx, 9, rz)
	end
end

local function volcano(grid, detail)
	for y = 1, 40 do
		local radius = 14 - math.floor((y - 1) / 4)
		disc(grid, "volcano_black", 17, y, 17, radius)
		if y > 35 then
			disc(grid, nil, 17, y, 17, 2)
		end
		local dx = math.round(math.sin(y / 4) * 2)
		local front = 17 + math.floor(math.sqrt(radius^2 - dx^2))
		box(grid, "volcano_lava", 17 + dx, y, front, 17 + dx, y, front)
		box(grid, "volcano_lava", 17 - radius, y, 17, 17 - radius, y, 17)
	end
	disc(grid, "volcano_lava", 17, 35, 17, 2)
	for y = 41, 46 do
		disc(detail, "smoke_ash", 17 + math.floor((y - 40) / 2), y, 17 - (y % 2), if y % 3 == 0 then 2 else 1)
	end
end

local function spires(grid, detail)
	for y = 1, 5 do
		disc(grid, "temple_grey", 79, y, 15, 10 - y)
	end
	local peaks = {{73, 16, 11}, {79, 20, 8}, {85, 16, 12}, {83, 18, 20}, {75, 15, 21}}
	for _, p in peaks do
		box(grid, "temple_grey", p[1] - 1, 2, p[3] - 1, p[1] + 1, p[2] - 2, p[3] + 1)
		box(grid, "tile_dark", p[1], p[2] - 1, p[3], p[1], p[2], p[3])
	end
	for index, a in peaks do
		local b = peaks[index % #peaks + 1]
		local steps = math.max(math.abs(a[1] - b[1]), math.abs(a[2] - b[2]), math.abs(a[3] - b[3])) * 2
		for i = 0, steps do
			local t = i / steps
			local x = math.round(a[1] + (b[1] - a[1]) * t)
			local y = math.round(a[2] + (b[2] - a[2]) * t + math.abs(math.sin(t * math.pi * 3)) * 2)
			local z = math.round(a[3] + (b[3] - a[3]) * t)
			box(detail, "lightning_blue", x, y, z, x, y, z)
		end
	end
end

local function south(grid, detail)
	for i = 0, 29 do
		local z = 70 + math.floor(i / 6) * 5 + i % 2
		local offset = (i % 3) * 2 + 4
		local x = math.max(5, streamX(z) + (if i % 6 < 3 then -offset else offset))
		local height = 6 + (i * 7) % 9
		box(detail, "bamboo_green", x, 1, z, x, height, z)
		for y = 3, height, 3 do
			box(detail, "banyan_green", x, y, z, x, y, z)
		end
	end
	for z = 75, 92 do
		local half = math.min(7, 3 + math.min(z - 75, 92 - z))
		local x = 81
		box(grid, "temple_grey", x - half, 1, z, x + half, 1, z)
		if z > 78 then
			box(grid, "terracotta_red", x + half, 2, z, x + half, 3 + z % 4, z)
		end
		if z < 84 or z > 88 then
			box(grid, "terracotta_red", x - half, 2, z, x - half, 3 + z % 3, z)
		end
	end
	box(grid, "terracotta_red", 78, 2, 92, 84, 4, 92)
	box(grid, "terracotta_red", 77, 2, 75, 78, 7, 76)
	box(grid, "terracotta_red", 84, 2, 75, 85, 6, 76)
end

return function(origin, options)
	local arena = Instance.new("Model")
	arena.Name = "Arena"
	arena.WorldPivot = origin
	local solid = Builder.grid(SIZE, HEIGHT, SIZE)
	local detail = Builder.grid(SIZE, HEIGHT, SIZE)
	ground(solid, detail)
	perimeter(solid)
	stupa(solid, detail)
	for _, point in {{48, 11}, {16, 48}, {80, 48}, {48, 82}} do
		joglo(solid, point[1], point[2])
	end
	banyan(detail, 38, 63)
	banyan(detail, 58, 63)
	volcano(solid, detail)
	spires(solid, detail)
	south(solid, detail)
	local count = Builder.emit(solid, arena, origin, VOXEL, true)
	count += Builder.emit(detail, arena, origin, VOXEL)
	assert(count < 6000, "Arena exceeds Part budget")
	if not options or options.terrain ~= false then
		local span = SIZE * VOXEL
		workspace.Terrain:FillBlock(origin * CFrame.new(span / 2, -2, span / 2),
			Vector3.new(span, 4, span), Enum.Material.Grass)
	end
	arena:SetAttribute("PartCount", count)
	arena:SetAttribute("VoxelSize", VOXEL)
	arena.Parent = workspace
	return arena
end

-- Type: ModuleScript
local Builder = require(script.Parent.VoxelBuilder)

local VOXEL = 0.12
local WIDTH, HEIGHT, DEPTH = 38, 72, 6
local box = Builder.box

local function pixel(grid, key, x, y, z)
	box(grid, key, x, y, z, x, y, z)
end

-- Paint a one-voxel staircase, including the corner between diagonal steps.
local function trace(grid, key, z, points)
	for index = 2, #points do
		local a, b = points[index - 1], points[index]
		local steps = math.max(math.abs(b[1] - a[1]), math.abs(b[2] - a[2]), 1)
		local previousX = a[1]
		for step = 0, steps do
			local x = math.round(a[1] + (b[1] - a[1]) * step / steps)
			local y = math.round(a[2] + (b[2] - a[2]) * step / steps)
			box(grid, key, math.min(x, previousX), y, z, math.max(x, previousX), y, z)
			previousX = x
		end
	end
end

local function blade(grid, style)
	local previous = 9
	for y = 24, 71 do
		local t = (y - 24) / 47
		local center = 9 + math.round(math.sin(t * math.pi * 6) * 2.2 * (1 - t * 0.5) + t * 1.5)
		local half = math.floor(4.2 * (1 - t) + 0.5)
		box(grid, style.edge, center - half, y, 1, center + half, y, 3)
		if half > 0 then
			box(grid, style.metal, center - half + 1, y, 1, center + half - 1, y, 3)
		end
		if style.ornament == "vine" or style.ornament == "moss" then
			if y % 13 < 4 and half >= 2 then
				pixel(grid, style.accent, center - half + 1, y, 1)
			end
		elseif style.ornament == "fissure" and y % 10 < 3 and half >= 2 then
			local x = center - math.min(half, y % 10 + 1)
			pixel(grid, if style.core == "void" then style.accent else style.vein, x, y, 1)
		end
		if y <= 65 then
			for _, z in {1, 3} do
				box(grid, style.vein, math.max(center - half, math.min(center, previous)), y, z,
					math.min(center + half, math.max(center, previous)), y, z)
			end
		end
		previous = center
	end
end

local function guard(grid, style)
	for x = 0, 19 do
		local wing = math.abs(x - 9.5)
		local top = 23 - math.floor(wing * 0.63)
		local bottom = if x == 19 then 17 else 18
		box(grid, style.edge, x, bottom, 1, x, top, 4)
		box(grid, style.metal, x, bottom, 1, x, bottom, 4)
		if top > bottom then
			pixel(grid, style.metal, x, top, 1)
		end
	end
	for _, points in {
		{{2, 19}, {5, 19}, {5, 20}, {4, 20}},
		{{17, 19}, {14, 19}, {14, 20}, {15, 20}},
	} do
		trace(grid, style.accent, 1, points)
	end
	box(grid, style.edge, 7, 18, 5, 11, 22, 5)
	box(grid, style.metal, 8, 19, 5, 10, 21, 5)
	for y = -3, 3 do
		for x = -4, 4 do
			local radius = x * x + y * y
			local diamond = math.abs(x) + math.abs(y)
			local key
			if style.core == "void" then
				if radius <= 5 then
					key = style.edge
				elseif radius <= 10 then
					key = style.gem
				end
			elseif style.core == "sun" then
				if radius <= 4 then
					key = style.vein
				elseif radius <= 9 then
					key = style.trim
				elseif x == 0 or y == 0 or math.abs(x) == math.abs(y) then
					key = style.gem
				end
			elseif style.core == "blood" and diamond <= 3 then
				key = if diamond < 3 then style.gem else style.vein
			elseif diamond <= 3 then
				key = if diamond < 2 then style.gem else style.vein
			end
			if key then
				pixel(grid, key, 9 + x, 20 + y, 0)
			end
		end
	end
	if style.core == "void" then
		trace(grid, style.gem, 0, {{4, 19}, {7, 19}, {11, 20}, {14, 21}})
	elseif style.core == "blood" or style.core == "lava" then
		trace(grid, style.vein, 1, {{2, 18}, {4, 19}, {6, 19}, {8, 20}})
		trace(grid, style.vein, 1, {{11, 20}, {14, 19}, {16, 19}, {18, 18}})
	elseif style.ornament == "vine" or style.ornament == "moss" then
		for _, x in {3, 15} do
			box(grid, style.accent, x, 16, 0, x, 18, 0)
			pixel(grid, style.flora or style.accent, x + 1, 18, 0)
		end
	end
end

local function hilt(grid, style)
	box(grid, style.edge, 5, 0, 1, 10, 1, 4)
	box(grid, style.grip, 5, 2, 1, 11, 4, 4)
	box(grid, style.metal, 6, 1, 0, 10, 4, 0)
	trace(grid, style.edge, 0, {{6, 1}, {9, 1}, {9, 3}, {7, 3}, {7, 2}, {8, 2}})

	for y = 5, 13 do
		local x = if y < 8 then 7 else 8
		box(grid, style.grip, x, y, 1, x + 3, y, 4)
	end
	for _, z in {1, 4} do
		trace(grid, style.accent, z, {{7, 5}, {10, 5}, {10, 7}, {8, 7}, {8, 6}, {9, 6}})
		trace(grid, style.accent, z, {{8, 9}, {11, 9}, {11, 12}, {9, 12}, {9, 10}, {10, 10}})
	end
	local collar = if style.core == "blood" or style.core == "sun" then style.trim else style.metal
	box(grid, collar, 6, 14, 0, 12, 16, 5)
	box(grid, style.vein, 7, 17, 1, 11, 17, 4)
	box(grid, style.vein, 8, 15, 0, 10, 15, 0)
end

local runes = {
	{{0,0},{2,0},{2,2},{0,2},{0,4}},
	{{0,0},{0,3},{2,3},{2,1}},
	{{0,0},{1,0},{1,4},{2,4}},
	{{0,1},{0,4},{2,4},{2,2},{1,2}},
}

local function scabbard(grid, style)
	for y = 0, 55 do
		local half = if y < 2 then 2 elseif y < 32 then 3 elseif y < 51 then 4 else 5
		local stone = if y < 7 then style.base else style.body
		box(grid, stone, 31 - half, y, 1, 30 + half, y, 5)
		pixel(grid, style.edge, 31 - half, y, 5)
		pixel(grid, style.edge, 30 + half, y, 5)
		if y >= 4 and y <= 53 then
			local frame = if y >= 36 and y <= 47 then 3 else 2
			box(grid, style.edge, 30 - frame, y, 0, 32 + frame, y, 0)
			pixel(grid, style.trim, 30 - frame, y, 0)
			pixel(grid, style.trim, 32 + frame, y, 0)
			pixel(grid, style.trim, 31 - half, y, 1)
			pixel(grid, style.trim, 30 + half, y, 1)
		end
	end
	box(grid, style.trim, 28, 4, 0, 34, 4, 0)
	box(grid, style.trim, 28, 53, 0, 34, 53, 0)
	box(grid, style.trim, 28, 35, 0, 34, 35, 0)
	for i = 0, 3 do
		local points = {}
		local rune = runes[i + 1]
		for _, p in rune do
			table.insert(points, {30 + p[1], 7 + i * 7 + p[2]})
		end
		trace(grid, style.vein, 0, points)
	end
	trace(grid, style.vein, 0, {{29, 41}, {31, 43}, {33, 41}, {31, 39}, {29, 41}})
	trace(grid, style.vein, 0, {{29, 50}, {30, 50}, {30, 49}, {32, 49}, {32, 50}, {33, 50}})

	for x = 24, 37 do
		local rise = math.floor(math.abs(x - 30.5) / 2)
		local top = 61 + rise
		box(grid, style.body, x, 54 + math.max(0, rise - 1), 0, x, top, 5)
		box(grid, if style.ornament == "scroll" then style.trim else style.metal,
			x, top, 0, x, top, 5)
		if x >= 27 and x <= 34 then
			box(grid, nil, x, top, 2, x, top, 3)
		end
	end
	if style.ornament == "wing" or style.ornament == "scroll" then
		for _, points in {
			{{25, 60}, {27, 59}, {29, 58}, {29, 56}, {27, 57}},
			{{36, 60}, {34, 59}, {32, 58}, {32, 56}, {34, 57}},
		} do
			trace(grid, style.trim, 0, points)
		end
		trace(grid, style.accent, 5, {{30, 32}, {31, 35}, {32, 37}, {30, 40}})
	elseif style.ornament == "fissure" then
		trace(grid, style.vein, 0, {{26, 62}, {26, 59}, {28, 57}, {27, 55}})
		trace(grid, style.vein, 0, {{35, 62}, {35, 60}, {33, 58}, {34, 56}})
		for i = 0, 2 do
			local y = 14 + i * 15
			trace(grid, if style.core == "void" then style.accent else style.vein, 5,
				{{29, y}, {31, y + 2}, {31, y + 4}, {33, y + 6}})
		end
	else
		for i = 0, 3 do
			local y = 8 + i * 12
			trace(grid, style.flora or style.accent, 5, {{28, y}, {30, y + 2}, {31, y + 4}, {33, y + 6}})
			pixel(grid, style.accent, 29, y + 3, 5)
			pixel(grid, style.accent, 33, y + 3, 5)
		end
		trace(grid, style.accent, 0, {{24, 64}, {25, 61}, {27, 58}, {27, 56}})
		trace(grid, style.accent, 0, {{37, 64}, {36, 61}, {34, 59}})
	end
end

return function(origin, style)
	local display = Instance.new("Model")
	display.Name = style.name

	local tool = Instance.new("Tool")
	tool.Name = style.name
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.Parent = display

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(3, 9, 3) * VOXEL
	handle.CFrame = origin * CFrame.new(Vector3.new(9.5, 9.5, 3) * VOXEL)
	handle.Transparency = 1
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.CastShadow = false
	handle.Massless = true
	handle.RootPriority = 127
	handle.Parent = tool
	tool.PrimaryPart = handle
	display.PrimaryPart = handle

	local count = 1
	for _, spec in {
		{ parent = tool, name = "Blade", draw = blade },
		{ parent = tool, name = "Ganja", draw = guard },
		{ parent = tool, name = "Hilt", draw = hilt },
		{ parent = display, name = "Warangka", draw = scabbard },
	} do
		local model = Instance.new("Model")
		model.Name = spec.name
		model.Parent = spec.parent
		local grid = Builder.grid(WIDTH, HEIGHT, DEPTH)
		spec.draw(grid, style)
		count += Builder.emit(grid, model, origin, VOXEL)
		if spec.parent == tool then
			for _, part in model:GetChildren() do
				part.Massless = true
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = handle
				weld.Part1 = part
				weld.Parent = part
				part.Anchored = false
			end
		end
	end

	assert(count < 1500, "Keris exceeds Part budget")
	display:SetAttribute("PartCount", count)
	display:SetAttribute("VoxelSize", VOXEL)
	return display, tool
end

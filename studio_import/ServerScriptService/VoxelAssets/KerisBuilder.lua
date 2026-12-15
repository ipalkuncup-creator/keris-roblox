-- Type: ModuleScript
local Builder = require(script.Parent.VoxelBuilder)

local VOXEL = 0.06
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

local function scabbardSide(grid, style, front)
	local z = if front then 0 else 5
	if not front then
		for index = 0, 2 do
			local y = 9 + index * 14
			local x = if index % 2 == 0 then 29 else 32
			trace(grid, style.backCrack, z, {{x, y}, {31, y + 2}, {30, y + 4}, {32, y + 6}})
			trace(grid, style.backCrack, z, {{30, y + 4}, {29, y + 5}})
		end
		trace(grid, style.backCrack, z, {{26, 58}, {27, 60}, {29, 60}})
		return
	end

	for y = 4, 53 do
		local inset = if y >= 36 and y <= 47 then 1 else 0
		local left, right = 29 - inset, 32 + inset
		box(grid, style.edge, left, y, z, right, y, z)
		pixel(grid, style.trim, left, y, z)
		pixel(grid, style.trim, right, y, z)
		if y == 4 or y == 35 or y == 53 then
			box(grid, style.trim, left, y, z, right, y, z)
		elseif y % 7 < 2 then
			box(grid, style.vein, 30, y, z, 31, y, z)
		end
	end
	local ornament = if style.ornament == "wing" then {{24, 61}, {27, 60}, {28, 59}, {29, 57}, {27, 58}}
		else {{24, 63}, {26, 62}, {27, 60}, {29, 59}, {29, 57}}
	local mirror = {}
	for index, point in ornament do
		mirror[index] = {61 - point[1], point[2]}
	end
	trace(grid, style.trim, z, ornament)
	trace(grid, style.trim, z, mirror)
end

local function scabbard(grid, style)
	for y = 0, 55 do
		local half = if y < 2 then 2 elseif y < 32 then 3 elseif y < 51 then 4 else 5
		local frontStone = if y < 7 then style.base else style.body
		box(grid, frontStone, 31 - half, y, 0, 30 + half, y, 4)
		box(grid, style.backStone, 31 - half, y, 5, 30 + half, y, 5)
	end
	for x = 24, 37 do
		local rise = math.floor(math.abs(x - 30.5) / 2)
		local top = 61 + rise
		local bottom = 54 + math.max(0, rise - 1)
		box(grid, style.body, x, bottom, 0, x, top, 4)
		box(grid, style.backStone, x, bottom, 5, x, top, 5)
		if x >= 27 and x <= 34 then
			box(grid, nil, x, top, 2, x, top, 3)
		end
	end
	scabbardSide(grid, style, true)
	scabbardSide(grid, style, false)
end

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SOFT = "rbxasset://textures/particles/smoke_main.dds"
local effects = {
	Lava = {name = "RisingEmbers", rgb = {255, 98, 32}, rate = 10, texture = SPARK, speed = 0.65, rise = 0.9, y = 16, size = 0.10},
	Wind = {name = "CyanSwirl", rgb = {189, 246, 255}, rate = 9, texture = SOFT, speed = 0.25, rise = 0.15, y = 20, size = 0.12, orbit = 2.8},
	Earth = {name = "DriftingLeaves", rgb = {119, 207, 82}, rate = 6, texture = "rbxassetid://98415353865688", speed = 0.22, rise = -0.30, y = 21, size = 0.14},
	Void = {name = "VioletOrbit", rgb = {176, 107, 255}, rate = 12, texture = SOFT, speed = 0, rise = 0, y = 20, size = 0.08, orbit = 3.5},
	Divine = {name = "GoldSparkles", rgb = {255, 218, 127}, rate = 8, texture = SPARK, speed = 0.38, rise = 0.60, y = 21, size = 0.10},
	Blood = {name = "FallingDrips", rgb = {226, 37, 55}, rate = 8, texture = SOFT, speed = 0.50, rise = -1.25, y = 20, size = 0.08},
}

local function effectPoint(x, y, z)
	return Vector3.new(x - 9.5, y - 9.5, z - 3) * VOXEL
end

local function attachment(handle, name, position)
	local point = Instance.new("Attachment")
	point.Name = name
	point.Position = position
	point.Parent = handle
	return point
end

local function luminousBeam(handle, name, color, a, b, width, transparency, curve)
	local beam = Instance.new("Beam")
	beam.Name = name
	beam.Color = ColorSequence.new(color)
	beam.Attachment0 = a
	beam.Attachment1 = b
	beam.Width0 = width
	beam.Width1 = width
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Transparency = NumberSequence.new(transparency)
	beam.CurveSize0 = curve
	beam.CurveSize1 = -curve
	beam.Segments = 16
	beam.Parent = handle
end

local function addEffects(handle, style)
	local spec = effects[style.effect]
	local color = Color3.fromRGB(table.unpack(spec.rgb))
	local point = attachment(handle, spec.name, effectPoint(9.5, spec.y, -0.15))
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = spec.name
	emitter.Texture = spec.texture
	emitter.Color = ColorSequence.new(color)
	emitter.Rate = spec.rate
	emitter.Lifetime = NumberRange.new(1, 2)
	emitter.Speed = NumberRange.new(spec.speed * 0.65, spec.speed)
	emitter.Acceleration = Vector3.new(0, spec.rise, 0)
	emitter.EmissionDirection = if spec.rise < 0 then Enum.NormalId.Bottom else Enum.NormalId.Top
	emitter.SpreadAngle = Vector2.new(17, 17)
	emitter.Rotation = if style.effect == "Blood" then NumberRange.new(0) else NumberRange.new(-180, 180)
	emitter.RotSpeed = if style.effect == "Blood" then NumberRange.new(0) else NumberRange.new(-75, 75)
	emitter.Orientation = if style.effect == "Blood" then Enum.ParticleOrientation.VelocityParallel else Enum.ParticleOrientation.FacingCamera
	emitter.LightEmission = if style.effect == "Earth" then 0.12 else 0.7
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(0.65, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Size = NumberSequence.new(spec.size, spec.size * 0.35)
	emitter.Parent = point

	if spec.orbit then
		point:SetAttribute("OrbitCenter", point.Position)
		point:SetAttribute("OrbitSpeed", spec.orbit)
		point:SetAttribute("OrbitRadius", if style.effect == "Void" then 0.17 else 0.13)
		point:AddTag("KerisHiltOrbit")
	end

	if style.effect == "Wind" then
		local start = attachment(handle, "EdgeStart", effectPoint(14.25, 25.5, 0.92))
		local tip = attachment(handle, "EdgeTip", effectPoint(11.65, 37.5, 0.92))
		luminousBeam(handle, "CyanEdgeGlow", color, start, tip, 0.025, 0.62, 0.13)
		return 0
	elseif style.effect == "Void" or style.effect == "Divine" then
		local radius = if style.effect == "Void" then 3.6 else 3.9
		local tint = if style.effect == "Void" then Color3.fromRGB(255, 108, 202) else color
		local left = attachment(handle, "HaloLeft", effectPoint(9.5 - radius, 20.5, -0.11))
		local right = attachment(handle, "HaloRight", effectPoint(9.5 + radius, 20.5, -0.11))
		left.Axis = Vector3.yAxis
		right.Axis = Vector3.yAxis
		local curve = radius * VOXEL * 4 / 3
		luminousBeam(handle, "HaloTop", tint, left, right, 0.024, 0.18, curve)
		luminousBeam(handle, "HaloBottom", tint, left, right, 0.024, 0.18, -curve)
		return 0
	end

	local glow = Instance.new("Part")
	glow.Name = if style.effect == "Lava" then "CollarGlow" else "CoreGlow"
	glow.Material = Enum.Material.Neon
	glow.Color = color
	glow.Transparency = 0.22
	glow.Size = Vector3.new(1.8, 0.9, 0.35) * VOXEL
	glow.CFrame = handle.CFrame * CFrame.new(effectPoint(9.5, spec.y, -0.12))
	glow.Massless = true
	glow.CanCollide = false
	glow.CanTouch = false
	glow.CanQuery = false
	glow.CastShadow = false
	glow.Parent = handle
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = glow
	weld.Parent = glow
	return 1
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

	local count = 1 + addEffects(handle, style)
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

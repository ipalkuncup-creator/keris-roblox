-- Type: ModuleScript
local Builder = require(script.Parent.VoxelBuilder)

local DISPLAY_VOXEL = 0.06
local HELD_VOXEL = 0.025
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
			box(grid, style.vein, math.max(center - half, math.min(center, previous)), y, 1,
				math.min(center + half, math.max(center, previous)), y, 1)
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
			elseif style.core == "crystal" and diamond <= 3 then
				key = if diamond == 1 then style.metal else style.vein
				if diamond == 0 then
					key = style.gem
				end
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

local function scabbardPanel(grid, style)
	local z = 0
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
		elseif y % 7 < 5 then
			pixel(grid, style.vein, 30 + (math.floor(y / 7) % 2), y, z)
		end
	end
	-- A framed, double-sided seal above the vertical inlay.
	for y = 37, 46 do
		local inset = if y == 37 or y == 46 then 1 else 0
		box(grid, style.trim, 27 + inset, y, z, 34 - inset, y, z)
		if y > 37 and y < 46 then
			box(grid, style.edge, 28 + inset, y, z, 33 - inset, y, z)
		end
	end
	trace(grid, style.vein, z, {{30, 39}, {28, 41}, {30, 44}, {31, 44}, {33, 41}, {31, 39}, {30, 39}})
	box(grid, style.gem, 30, 41, z, 31, 42, z)

	if style.ornament == "vine" then
		for _, x in {25, 35} do
			box(grid, style.accent, x, 60, z, x + 1, 62, z)
			pixel(grid, style.flora, x, 63, z)
			pixel(grid, style.flora, x + 1, 59, z)
		end
		for y = 12, 44, 16 do
			pixel(grid, style.flora, 28, y, z)
			pixel(grid, style.accent, 28, y + 1, z)
			pixel(grid, style.flora, 33, y + 4, z)
		end
	elseif style.ornament == "fissure" then
		trace(grid, style.vein, z, {{26, 60}, {26, 59}, {27, 58}})
		trace(grid, style.vein, z, {{35, 60}, {35, 59}, {34, 58}})
	end
	local ornament = if style.ornament == "wing" then {{24, 61}, {27, 60}, {28, 59}, {29, 57}, {27, 58}}
		else {{24, 63}, {26, 62}, {27, 60}, {29, 59}, {29, 57}}
	local mirror = {}
	for index, point in ornament do
		mirror[index] = {61 - point[1], point[2]}
	end
	trace(grid, style.trim, z, ornament)
	trace(grid, style.trim, z, mirror)
	for _, x in {26, 32} do
		box(grid, style.trim, x, 56, z, x + 3, 56, z)
		pixel(grid, style.trim, x, 57, z)
		pixel(grid, style.trim, x + 3, 57, z)
	end
	for _, y in {5, 34, 48, 52} do
		box(grid, style.trim, 28, y, z, 29, y, z)
		box(grid, style.trim, 32, y, z, 33, y, z)
	end
end

local function scabbard(grid, style)
	for y = 0, 55 do
		local half = if y < 2 then 2 elseif y < 32 then 3 elseif y < 51 then 4 else 5
		local frontStone = if y < 7 then style.base else style.body
		box(grid, frontStone, 31 - half, y, 0, 30 + half, y, 4)
	end
	for x = 24, 37 do
		local rise = math.floor(math.abs(x - 30.5) / 2)
		local top = 61 + rise
		local bottom = 54 + math.max(0, rise - 1)
		box(grid, style.body, x, bottom, 0, x, top, 4)
		if style.core == "sun" then
			box(grid, style.trim, x, top, 0, x, top, 4)
		end
		if x >= 27 and x <= 34 then
			box(grid, nil, x, top, 2, x, top, 3)
		end
	end
	scabbardPanel(grid, style)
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
	beam.Width1 = if name == "Flame" or name == "CrimsonFlare" then 0 else width
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Transparency = NumberSequence.new(transparency)
	beam.CurveSize0 = curve
	beam.CurveSize1 = -curve
	beam.Segments = 16
	beam.Parent = handle
end

local function addEffects(handle, style, voxel)
	local spec = effects[style.effect]
	local color = Color3.fromRGB(table.unpack(spec.rgb))
	local scale = voxel / DISPLAY_VOXEL
	local function point(name, x, y, z)
		return attachment(handle, name, Vector3.new(x - 9.5, y - 9.5, z - 3) * voxel)
	end

	local core = point("KerisCore", 9.5, 20.5, 3)
	local light = Instance.new("PointLight")
	light.Name = "CoreLight"
	light.Color = color
	light.Brightness = 1.4
	light.Range = 4.8 * scale
	light.Shadows = false
	light.Parent = core

	local tip = point("TrailTip", 11, 70, 3)
	local base = point("TrailBase", 9.5, 26, 3)
	local trail = Instance.new("Trail")
	trail.Name = "ElementTrail"
	trail.Attachment0 = tip
	trail.Attachment1 = base
	trail.Color = ColorSequence.new(color, color:Lerp(Color3.new(1, 1, 1), 0.45))
	trail.Transparency = NumberSequence.new(0.58, 1)
	trail.Lifetime = 0.18
	trail.MinLength = 0.035
	trail.LightEmission = 0.85
	trail.Parent = handle

	-- Each face has its own origin. Keep the combined emission under 15 per second.
	for _, side in {-1, 1} do
		local z = 3 + side * 3.5
		local source = point(spec.name, 9.5, spec.y, z)
		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = spec.name
		emitter.Texture = spec.texture
		emitter.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.25), color)
		emitter.Rate = math.min(7, spec.rate * 0.75)
		emitter.Lifetime = NumberRange.new(1, 2)
		emitter.Speed = NumberRange.new(spec.speed * scale, spec.speed * 1.6 * scale)
		emitter.Acceleration = Vector3.new(0, spec.rise * scale, 0)
		emitter.EmissionDirection = if spec.rise < 0 then Enum.NormalId.Bottom else Enum.NormalId.Top
		emitter.SpreadAngle = Vector2.new(27, 27)
		emitter.LockedToPart = false
		if style.effect == "Blood" then
			emitter.Orientation = Enum.ParticleOrientation.VelocityParallel
			emitter.Squash = NumberSequence.new(-0.45)
		else
			emitter.Rotation = NumberRange.new(-180, 180)
			emitter.RotSpeed = NumberRange.new(-90, 90)
		end
		emitter.LightEmission = if style.effect == "Earth" then 0.2 else 0.85
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.08),
			NumberSequenceKeypoint.new(0.6, 0.22),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Size = NumberSequence.new(spec.size * scale * 2.6, spec.size * scale * 0.6)
		emitter.Parent = source

		if spec.orbit then
			source:SetAttribute("OrbitSpeed", spec.orbit)
			source:SetAttribute("OrbitRadius", 7 * voxel)
			source:SetAttribute("OrbitCenter", source.Position)
			source.Position += Vector3.new(7 * voxel, 0, 0)
		end

		if style.effect == "Void" or style.effect == "Blood" or style.effect == "Lava" then
			local last = point("ArcRoot", 9.5, 20.5, z)
			local tint = if style.effect == "Void" then Color3.fromRGB(205, 134, 255) else color
			for i, offset in {4, 1, 5, 2, 6, 1} do
				local nextPoint = point("ArcNode", 9.5 + offset, 20.5 + i * 4, z)
				luminousBeam(handle, "Fissure", tint, last, nextPoint, 0.38 * voxel, 0.25, 0)
				last = nextPoint
			end
		end

		local function arc(name, startX, startY, endX, endY, curve, tint, width, opacity)
			local a = point(name .. "A", startX, startY, z)
			local b = point(name .. "B", endX, endY, z)
			if startY == endY then
				a.Axis = Vector3.yAxis
				b.Axis = Vector3.yAxis
			end
			luminousBeam(handle, name, tint, a, b, width * voxel, 1 - opacity, curve * voxel)
		end

		if style.effect == "Void" or style.effect == "Divine" then
			local tint = if style.effect == "Void" then Color3.fromRGB(255, 103, 202) else color
			for _, sign in {-1, 1} do
				arc("Halo", 2.5, 20.5, 16.5, 20.5, sign * 9.33, tint, 0.62, 0.9)
				if style.effect == "Void" then
					arc("EventHorizon", -1, 20.5, 20, 20.5, sign * 3.2, tint, 0.38, 0.8)
				else
					arc("Corona", 0.5, 20.5, 18.5, 20.5, sign * 12, tint, 0.27, 0.55)
				end
			end
		elseif style.effect == "Wind" then
			arc("WindRibbon", 6, 21, 11, 59, 16, color, 0.95, 0.58)
			arc("WindRibbon", 13, 24, 10, 67, -14, color, 0.55, 0.82)
		else
			for _, sign in {-1, 1} do
				arc("CoreAura", 4.5, 20.5, 14.5, 20.5, sign * 6.7, color, 0.6, 0.68)
				if style.effect == "Earth" then
					arc("ElementWisp", 9.5 + sign * 4, 21, 10, 45, sign * 11, color, 0.58, 0.62)
				elseif style.effect == "Lava" then
					arc("Flame", 9.5 + sign * 4, 20, 9.5 + sign * 6, 36, sign * 5, color, 1.18, 0.58)
				else
					arc("CrimsonFlare", 9.5 + sign * 3, 22, 9.5 + sign * 10, 17, sign * 2, color, 0.86, 0.8)
				end
			end
		end
	end
	handle:SetAttribute("KerisElement", style.effect)
	handle:AddTag("KerisAura")
end

local function makeTool(origin, style, voxel, layers, combat)
	local tool = Instance.new("Tool")
	tool.Name = style.name
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool:SetAttribute("VoxelSize", voxel)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(3, 9, 3) * voxel
	handle.CFrame = origin * CFrame.new(Vector3.new(9.5, 9.5, 3) * voxel)
	handle.Transparency = 1
	if combat then handle.Material = Enum.Material.SmoothPlastic end
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.CastShadow = false
	handle.Massless = true
	handle.RootPriority = 127
	handle.Parent = tool
	tool.PrimaryPart = handle

	local count = 1
	for _, layer in layers do
		local model = Instance.new("Model")
		model.Name = layer.name
		model.Parent = tool
		local offset = (DEPTH - layer.grid.depth) * voxel / 2
		count += Builder.emit(layer.grid, model, origin * CFrame.new(0, 0, offset), voxel)
		for _, part in model:GetChildren() do
			part.Massless = true
			if combat then part.Material = Enum.Material.SmoothPlastic end
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = handle
			weld.Part1 = part
			weld.Parent = part
			part.Anchored = false
		end
	end
	addEffects(handle, style, voxel)
	tool:SetAttribute("PartCount", count)
	return tool
end

return function(origin, style, heldOnly)
	local layers = {
		{name = "Blade", draw = blade},
		{name = "Ganja", draw = guard},
		{name = "Hilt", draw = hilt},
	}
	for _, layer in layers do
		layer.grid = Builder.grid(WIDTH, HEIGHT, if layer.name == "Blade" then 5 else DEPTH)
		layer.draw(layer.grid, style)
		Builder.mirrorDepth(layer.grid)
	end

	if heldOnly then
		local held = makeTool(CFrame.new(), style, HELD_VOXEL, layers, true)
		held.Grip = CFrame.new(0, -0.32, 0)
		return held
	end

	local display = Instance.new("Model")
	display.Name = style.name
	local preview = makeTool(origin, style, DISPLAY_VOXEL, layers)
	preview.Parent = display
	display.PrimaryPart = preview.Handle
	local sheath = Instance.new("Model")
	sheath.Name = "Warangka"
	sheath.Parent = display
	local grid = Builder.grid(WIDTH, HEIGHT, DEPTH)
	scabbard(grid, style)
	Builder.mirrorDepth(grid)
	local count = preview:GetAttribute("PartCount") + Builder.emit(grid, sheath, origin, DISPLAY_VOXEL)
	assert(count < 1500, "Keris exceeds Part budget")
	display:SetAttribute("PartCount", count)
	display:SetAttribute("VoxelSize", DISPLAY_VOXEL)

	local held = makeTool(CFrame.new(), style, HELD_VOXEL, layers)
	-- Offset the collar past the edge of the block-shaped R6 arm.
	held.Grip = CFrame.new(0, -0.32, 0)
	return display, preview, held
end

-- Type: LocalScript
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local active = {}

local function remove(handle)
	local state = active[handle]
	if state then
		for _, entry in state.beams do
			if entry.beam.Parent then
				entry.beam.Width0 = entry.width
				entry.beam.Width1 = entry.tip
			end
		end
		for _, shard in state.shards do
			shard:Destroy()
		end
		active[handle] = nil
	end
end

local function track(handle)
	if active[handle] or not handle:IsA("BasePart") then
		return
	end
	local core = handle:FindFirstChild("KerisCore")
	if not core or not core:FindFirstChild("CoreLight") then
		return
	end
	local state = {
		core = core, element = handle:GetAttribute("KerisElement"),
		voxel = handle.Size.X / 3, orbits = {}, beams = {}, shards = {},
	}
	for _, child in handle:GetChildren() do
		if child:IsA("Attachment") and child:GetAttribute("OrbitCenter") then
			table.insert(state.orbits, child)
		elseif child:IsA("Beam") and child.Attachment0 and child.Attachment1 then
			table.insert(state.beams, {beam = child, width = child.Width0, tip = child.Width1})
		end
	end
	active[handle] = state
end

local function driftFragments(state, time)
	local earth = state.element == "Earth"
	for i = 1, 6 do
		local fragment = state.shards[i]
		if not fragment or not fragment.Parent then
			fragment = Instance.new("Part")
			fragment.Name = "ElementFragment"
			fragment.Anchored = true
			fragment.CanCollide = false
			fragment.CanTouch = false
			fragment.CanQuery = false
			fragment.CastShadow = false
			if earth then
				fragment.Size = Vector3.one * state.voxel * (1.15 + (i % 3) * 0.38)
				fragment.Material = Enum.Material.Slate
				fragment.Color = if i % 2 == 0 then Color3.fromRGB(106, 140, 57) else Color3.fromRGB(136, 93, 61)
			else
				fragment.Size = Vector3.one * state.voxel * (0.5 + (i % 3) * 0.24)
				fragment.Material = Enum.Material.Neon
				fragment.Color = state.core.CoreLight.Color
			end
			fragment.Parent = workspace.CurrentCamera
			state.shards[i] = fragment
		end
		local angle = i * math.pi / 3 + time * 1.2
		local offset = Vector3.new(9 * math.cos(angle), 6 + i * 5 + math.sin(angle * 2) * 3, 7 * math.sin(angle))
		fragment.CFrame = state.core.WorldCFrame * CFrame.new(offset * state.voxel) * CFrame.Angles(time, angle, angle)
	end
end

local function animate(state, time)
	local pulse = (1 + math.sin(time * 3.5)) / 2
	if state.element == "Blood" then
		pulse = pulse ^ 5
	end
	driftFragments(state, time)
	state.core.CoreLight.Brightness = 0.9 + pulse * 1.3
	for _, source in state.orbits do
		local angle = time * source:GetAttribute("OrbitSpeed")
		local center = source:GetAttribute("OrbitCenter")
		local radius = source:GetAttribute("OrbitRadius")
		local lift = if state.element == "Wind" then 9 * (1 + math.sin(angle)) else math.sin(angle) * 6
		source.Position = center + Vector3.new(radius * math.cos(angle), lift * state.voxel, 0)
	end
	for i, entry in state.beams do
		local beam = entry.beam
		if not beam.Parent or not beam.Attachment0 or not beam.Attachment1 then
			continue
		end
		local factor = 0.75 + pulse * 0.6
		if beam.Name == "Fissure" then
			factor *= 0.65 + math.noise(time * 5, i * 0.45) * 0.6
		elseif beam.Name == "WindRibbon" then
			beam.CurveSize0 = math.sign(beam.CurveSize0) * (13 + math.sin(time * 3) * 4) * state.voxel
			beam.CurveSize1 = -beam.CurveSize0
		elseif beam.Name == "EventHorizon" then
			local tilt = math.sin(time * 1.6) * 0.4
			for _, point in {beam.Attachment0, beam.Attachment1} do
				local x = point.Position.X
				point.Position = Vector3.new(x, 11 * state.voxel + x * tilt, point.Position.Z)
			end
		end
		beam.Width0 = entry.width * factor
		beam.Width1 = entry.tip * factor
	end
end

CollectionService:GetInstanceRemovedSignal("KerisAura"):Connect(remove)
local elapsed = 0
local refresh = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	refresh += dt
	local camera = workspace.CurrentCamera
	if elapsed < 1 / 30 or not camera then
		return
	end
	elapsed = 0
	if refresh >= 0.25 then
		refresh = 0
		for _, handle in CollectionService:GetTagged("KerisAura") do
			if handle:IsDescendantOf(workspace) and (camera.CFrame.Position - handle.Position).Magnitude < 90 then
				track(handle)
			end
		end
	end
	local now = os.clock()
	for handle, state in active do
		if not handle:IsDescendantOf(workspace) or not state.core.Parent
			or (camera.CFrame.Position - handle.Position).Magnitude >= 90 then
			remove(handle)
		else
			animate(state, now)
		end
	end
end)

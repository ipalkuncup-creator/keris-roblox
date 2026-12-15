-- Type: Script
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local StarterPack = game:GetService("StarterPack")
local modules = script.Parent:WaitForChild("VoxelAssets")
local builders = {
	require(modules.LavaKeris),
	require(modules.WindKeris),
	require(modules.EarthKeris),
	require(modules.VoidKeris),
	require(modules.DivineKeris),
	require(modules.BloodKeris),
}
local buildArena = require(modules.Arena)

local previews = workspace:FindFirstChild("KerisPreviews") or Instance.new("Folder")
previews.Name = "KerisPreviews"

for index, build in builders do
	local display, tool = build(CFrame.new((index - 1) * 7, 0, 0))
	for _, existing in StarterPack:GetChildren() do
		if existing:IsA("Tool") and existing.Name == tool.Name then
			existing:Destroy()
		end
	end
	for _, existing in previews:GetChildren() do
		if existing:IsA("Model") and existing.Name == display.Name then
			existing:Destroy()
		end
	end
	tool:Clone().Parent = StarterPack
	tool.Handle.Anchored = true
	display.Parent = previews
end

previews.Parent = workspace
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1 / 30 then
		return
	end
	elapsed = 0
	local now = os.clock()
	for _, point in CollectionService:GetTagged("KerisHiltOrbit") do
		if point:IsA("Attachment") and point:IsDescendantOf(workspace) then
			local center = point:GetAttribute("OrbitCenter")
			local speed = point:GetAttribute("OrbitSpeed")
			local radius = point:GetAttribute("OrbitRadius")
			if typeof(center) == "Vector3" and typeof(speed) == "number" and typeof(radius) == "number" then
				local phase = now * speed
				point.Position = center + Vector3.new(math.cos(phase), math.sin(phase), 0) * radius
			end
		end
	end
end)

buildArena(CFrame.new(52, 0, 0))

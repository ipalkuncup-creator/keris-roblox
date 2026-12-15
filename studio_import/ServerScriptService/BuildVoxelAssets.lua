-- Type: Script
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
	local display, tool, held = build(CFrame.new(index * 7, 0, 0))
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
	held.Parent = StarterPack
	tool.Handle.Anchored = true
	display.Parent = previews
end

previews.Parent = workspace
buildArena(CFrame.new(52, 0, 0))

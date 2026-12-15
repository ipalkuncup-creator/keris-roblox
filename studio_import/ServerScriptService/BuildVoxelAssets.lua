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
	require(modules.AncientKeris),
}
local buildArena = require(modules.Arena)

local previews = Instance.new("Folder")
previews.Name = "KerisPreviews"

for index, build in builders do
	local display, tool = build(CFrame.new((index - 1) * 7, 0, 0))
	tool:Clone().Parent = StarterPack
	tool.Handle.Anchored = true
	display.Parent = previews
end

previews.Parent = workspace
buildArena(CFrame.new(52, 0, 0))

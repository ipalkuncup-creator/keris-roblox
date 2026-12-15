-- Type: Script
local buildArena = require(script.Parent:WaitForChild("VoxelAssets"):WaitForChild("Arena"))
if not workspace:FindFirstChild("Arena") then
	buildArena(CFrame.new(52, 0, 0))
end

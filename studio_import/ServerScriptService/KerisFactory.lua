-- Type: ModuleScript
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local config = require(ReplicatedStorage:WaitForChild("KerisCombatStyles"))

local modules = script.Parent:WaitForChild("VoxelAssets")
local builders = {
	Lava = require(modules.LavaKeris), Wind = require(modules.WindKeris),
	Earth = require(modules.EarthKeris), Void = require(modules.VoidKeris),
	Divine = require(modules.DivineKeris), Blood = require(modules.BloodKeris),
}
local build = require(modules.KerisBuilder)
local revision = 4

local function ancient(origin, heldOnly)
	return build(origin, {
		name = "The Ancient Keris", effect = "Divine",
		metal = "light_stone", edge = "dark_stone", body = "stone_grey", trim = "ancient_gold",
		vein = "sacred_amber", gem = "ancient_gold", base = "dark_stone",
		accent = "dirt_brown", grip = "dirt_brown", ornament = "scroll", core = "crystal",
	}, heldOnly)
end

local function toolFor(key)
	local tool = (builders[key] or ancient)(CFrame.new(), true)
	tool.Name = config.styles[key].name
	tool:SetAttribute("KerisStyle", key)
	tool:SetAttribute("KerisRevision", revision)
	return tool
end

local function populate()
	local storage = ReplicatedStorage:FindFirstChild("KerisWeapons")
	if not storage then
		storage = Instance.new("Folder")
		storage.Name = "KerisWeapons"
		storage.Parent = ReplicatedStorage
	end
	local starter = game:GetService("StarterPack")
	for _, key in config.order do
		local name = config.styles[key].name
		local template = storage:FindFirstChild(name)
		if template and template:GetAttribute("KerisRevision") ~= revision then
			template:Destroy()
			template = nil
		end
		if not template then
			template = toolFor(key)
			template.Parent = storage
		end
		local equipped = starter:FindFirstChild(name)
		if equipped and equipped:GetAttribute("KerisRevision") ~= revision then
			equipped:Destroy()
			equipped = nil
		end
		if not equipped then
			template:Clone().Parent = starter
		end
	end
	return storage
end

local function dummy()
	local target = workspace:FindFirstChild("KerisDummy")
	if not target then
		local rig = game:GetService("StarterPlayer"):WaitForChild("StarterCharacter", 5)
		if rig then
			target = rig:Clone()
		else
			local description = Instance.new("HumanoidDescription")
			target = game:GetService("Players"):CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R6)
			description:Destroy()
		end
		target.Name = "KerisDummy"
		for _, child in target:GetDescendants() do
			if child:IsA("BaseScript") then child:Destroy() end
			if child:IsA("BasePart") then child.CastShadow = false end
		end
		target.HumanoidRootPart.Anchored = true
		target.Humanoid.DisplayName = "Dummy Keris"
		target.Humanoid.MaxHealth = 150
		target.Humanoid.Health = 150
		target:PivotTo(CFrame.new(10,3,0) * CFrame.Angles(0,math.pi/2,0))
		target.Parent = workspace
	end
	for _, part in target:GetDescendants() do
		if part:IsA("BasePart") then part.CanCollide = false end
	end
	return target
end

return {populate = populate, dummy = dummy}

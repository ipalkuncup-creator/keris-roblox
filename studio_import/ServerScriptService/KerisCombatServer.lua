-- Type: Script
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local config = require(ReplicatedStorage:WaitForChild("KerisCombatStyles"))
local factory = require(script.Parent:WaitForChild("KerisFactory"))
factory.populate()

local remote = ReplicatedStorage:FindFirstChild("KerisCombatEvent") or Instance.new("RemoteEvent")
remote.Name = "KerisCombatEvent"
remote.Parent = ReplicatedStorage

local function watchDummy(dummy)
	local originalPivot = dummy:GetPivot()
	dummy.Humanoid.Died:Once(function()
		task.delay(2, function()
			dummy:Destroy()
			local replacement = factory.dummy()
			replacement:PivotTo(originalPivot)
			watchDummy(replacement)
		end)
	end)
end
watchDummy(factory.dummy())

local states = {}
Players.PlayerRemoving:Connect(function(player) states[player] = nil end)
local shapes = {
	slash = {5,4,5,2.6}, reverse = {5,4,5,2.6}, pierce = {2.7,3.5,5.8,3},
	reach = {3,4,8,4}, bash = {3.6,4,3.3,1.9}, drain = {3,4,5,2.8},
	slam = {6,4,6,2.6}, spin = {8,4,8,0}, ring = {13,5,13,0},
	wave = {6,4,13,6.5}, crescent = {3.8,5,15,7.5}, beam = {5,11,5,5},
	pull = {4,4,8,4}, warp = {5,4,5,2.7}, rise = {4,6,4,2.4},
	pillar = {3.3,6,3.2,0}, singularity = {13,6,13,3.5},
}

local function victims(character, origin, size)
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = {character}
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Exclude
	ray.FilterDescendantsInstances = {character}
	local result = {}
	local rootPosition = character.HumanoidRootPart.Position
	for _, part in workspace:GetPartBoundsInBox(origin, size, overlap) do
		local target = part:FindFirstAncestorOfClass("Model")
		local humanoid = target and target:FindFirstChildOfClass("Humanoid")
		local targetRoot = target and target:FindFirstChild("HumanoidRootPart")
		if humanoid and targetRoot and humanoid.Health > 0 and not result[humanoid] then
			local obstruction = workspace:Raycast(rootPosition, targetRoot.Position - rootPosition, ray)
			if not obstruction or obstruction.Instance:IsDescendantOf(target) then
				result[humanoid] = targetRoot
			end
		end
	end
	return result
end

local function dash(character, root, distance)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	local direction = root.CFrame.LookVector
	local hit = workspace:Blockcast(root.CFrame, Vector3.new(2,2,1.8), direction * distance, params)
	local safe = if hit then math.max(0, hit.Distance - .2) else distance
	if safe > 0 then character:PivotTo(character:GetPivot() + direction * safe) end
end

local function impact(character, root, humanoid, element, shape, amount, offset, alreadyHit)
	local box = shapes[shape]
	local origin = root.CFrame * CFrame.new(0, 0, -(offset or box[4]))
	local affected = victims(character, origin, Vector3.new(box[1],box[2],box[3]))
	for target, targetRoot in affected do
		if not alreadyHit or not alreadyHit[target] then
			if alreadyHit then alreadyHit[target] = true end
			local before = target.Health
			target:TakeDamage(amount)
			if shape == "drain" then
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + math.min(5,(before-target.Health)*.35))
			end
			if (shape == "pull" or shape == "singularity") and not targetRoot.Anchored then
				local direction = origin.Position - targetRoot.Position
				if shape == "pull" then direction = root.Position - targetRoot.Position end
				if direction.Magnitude > .1 then
					local push = direction.Unit
					targetRoot:ApplyImpulse(push * targetRoot.AssemblyMass * 20)
					if shape == "singularity" then
						task.delay(.19, function()
							if targetRoot:IsDescendantOf(workspace) and target.Health > 0 then
								targetRoot:ApplyImpulse((-push * 35 + Vector3.new(0,8,0))*targetRoot.AssemblyMass)
							end
						end)
					end
				end
			end
		end
	end
	remote:FireAllClients("effect", element, shape, origin)
end

remote.OnServerEvent:Connect(function(player, action)
	if action ~= "basic" and action ~= "special" then return end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local tool = character and character:FindFirstChildOfClass("Tool")
	local key = tool and tool:GetAttribute("KerisStyle")
	local style = config.styles[key]
	if not style or not root or not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R6
		or humanoid.Health <= 0 or humanoid.Sit then return end
	local now = os.clock()
	local state = states[player]
	if not state then
		state = {nextAttack = 0, special = 0, combo = 0}
		states[player] = state
	end
	if now < state.nextAttack or (action == "special" and now < state.special) then return end
	if state.character ~= character or state.tool ~= tool or now > state.nextAttack + 1.2 then state.combo = 0 end
	state.character, state.tool = character, tool
	local index
	if action == "special" then
		state.special = now + config.specialCooldown
		index = 4
	else
		state.combo = state.combo % 3 + 1
		index = state.combo
	end
	local move = style.moves[index]
	local frames = config.motions[move[2]]
	local duration = 0
	for _, frame in frames do duration += frame[1] end
	state.nextAttack = now + duration + (if index == 3 then .18 else .025)
	remote:FireAllClients("pose", character, key, index)
	remote:FireClient(player, "accepted", state.combo % 3 + 1, duration + 1.2)
	if index == 4 then remote:FireClient(player, "cooldown", config.specialCooldown) end
	local elapsed = 0
	local function valid()
		return player.Character == character and tool.Parent == character and humanoid.Health > 0 and root.Parent == character
	end
	for _, frame in frames do
		elapsed += frame[1]
		local shape, distance = frame[3],frame[4]
		if shape then
			task.delay(elapsed, function()
				if not valid() then return end
				if distance then dash(character, root, distance) end
				if shape == "pillars" then
					local hit = {}
					for i = 1, 3 do
						task.delay((i-1)*.085,function()
							if valid() then impact(character, root, humanoid, key, "pillar", move[3], 2.8 * i, hit) end
						end)
					end
				else
					impact(character, root, humanoid, key, shape, move[3])
				end
			end)
		end
	end
end)

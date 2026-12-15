-- Type: LocalScript
if game:GetService("ReplicatedStorage"):FindFirstChild("KerisCombatStyles") then
	return
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- Angles are expressed relative to the torso, in degrees.
-- Attacks use {time, shoulder pitch, yaw, roll, torso pitch, yaw, roll, wrist pitch}.
local styles = {
	Lava = {
		cadence = 1.65, lean = 20, stride = 28, swing = 36, carry = {-30, 5, 19}, impact = 3,
		attack = {
			{0, -23, 6, 27, 0, 0, 0, 90},
			{0.15, -105, 14, 24, -9, -18, 3.36, 25},
			{0.27, 15, -20, 13, 11, 18.72, -4.32, -35},
			{0.39, 24, -27, 22, 11, 27.36, -4.32, -20},
			{0.64, -23, 6, 27, 0, 0, 0, 90},
		},
	},
	Wind = {
		cadence = 2.65, lean = 23, stride = 39, swing = 42, carry = {-30, 5, 19}, impact = 3,
		attack = {
			{0, -28, 12, 20, 0, 0, 0, 112},
			{0.09, -33, 45, 49, 11, -27.36, 6.24, 28},
			{0.18, -67, -65, -13, 11, 36, -8.16, -45},
			{0.25, -69, -48, 5, 2, 20.16, -4.32, -20},
			{0.35, -17, 43, 43, 11, -21.6, 4.32, 35},
			{0.54, -28, 12, 20, 0, 0, 0, 112},
		},
	},
	Earth = {
		cadence = 1.47, lean = 17, stride = 24, swing = 30, carry = {-30, 5, 19}, impact = 3,
		attack = {
			{0, -20, -22, 14, 0, 0, 0, 90},
			{0.19, -98, 38, 57, -9, -20.88, 7.2, 22},
			{0.34, 26, -48, -10, 11, 23.04, -7.2, -32},
			{0.48, 26, -31, 10, 11, 17.28, -4.8, -20},
			{0.74, -20, -22, 14, 0, 0, 0, 90},
		},
	},
	Void = {
		cadence = 1.95, lean = 19, stride = 29, swing = 33, carry = {-30, 5, 19}, impact = 3,
		attack = {
			{0, -23, -37, 9, 0, 0, 0, 96},
			{0.14, -33, -67, -23, -6, 30.24, -6.72, 58},
			{0.25, -79, 51, 52, 11, -43.92, 8.16, -55},
			{0.37, -57, 40, 42, 10, -23.04, 4.8, -25},
			{0.6, -23, -37, 9, 0, 0, 0, 96},
		},
	},
	Divine = {
		cadence = 1.9, lean = 16, stride = 32, swing = 28, carry = {-30, 5, 19}, impact = 4,
		attack = {
			{0, -15, 5, 9, 0, 0, 0, 98},
			{0.13, -105, -13, 20, -9, 6.48, -3.36, 45},
			{0.22, -105, 29, 52, -9, -20.16, 6.72, 15},
			{0.34, -13, -31, -4, 11, 28.08, -6.24, -34},
			{0.65, -15, 5, 9, 0, 0, 0, 98},
		},
	},
	Blood = {
		cadence = 2.16, lean = 22, stride = 35, swing = 38, carry = {-30, 5, 19}, impact = 3,
		attack = {
			{0, -30, 19, 34, 0, 0, 0, 104},
			{0.1, -22, 49, 49, 9, -24.48, 6.72, 25},
			{0.2, -65, -57, -17, 11, 29.52, -7.68, -42},
			{0.31, -91, -23, 15, -9, 17.28, -2.4, 42},
			{0.43, 4, 39, 44, 11, -25.92, 8.16, -25},
			{0.65, -30, 19, 34, 0, 0, 0, 104},
		},
	},
}

local function rotation(pitch, yaw, roll)
	return CFrame.Angles(math.rad(pitch), math.rad(yaw), math.rad(roll))
end

local function jointPose(joint, offset)
	local basis = joint.C0.Rotation
	return basis:Inverse() * offset * basis
end

local function sampleAttack(frames, elapsed)
	for index = 2, #frames do
		local nextFrame = frames[index]
		if elapsed <= nextFrame[1] then
			local previous = frames[index - 1]
			local alpha = (elapsed - previous[1]) / (nextFrame[1] - previous[1])
			local eased = alpha * alpha * (3 - 2 * alpha)
			return rotation(-previous[2], previous[3], previous[4]):Lerp(
				rotation(-nextFrame[2], nextFrame[3], nextFrame[4]), eased),
				rotation(previous[5], previous[6], previous[7]):Lerp(
					rotation(nextFrame[5], nextFrame[6], nextFrame[7]), eased),
				previous[8] + (nextFrame[8] - previous[8]) * eased
		end
	end
	return nil, nil
end

local function equippedStyle(item)
	local handle = item:IsA("Tool") and item:FindFirstChild("Handle")
	return handle and styles[handle:GetAttribute("KerisElement")]
end

local player = Players.LocalPlayer
local stopCharacter
local bindVersion = 0

local function bindCharacter(character)
	bindVersion += 1
	local version = bindVersion
	if stopCharacter then
		stopCharacter()
		stopCharacter = nil
	end
	local humanoid = character:WaitForChild("Humanoid", 5)
	local torso = character:WaitForChild("Torso", 5)
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R6 or not torso or not root or player.Character ~= character or version ~= bindVersion then
		return
	end

	local joints = {
		root:FindFirstChild("RootJoint"),
		torso:FindFirstChild("Right Shoulder"),
		torso:FindFirstChild("Left Shoulder"),
		torso:FindFirstChild("Right Hip"),
		torso:FindFirstChild("Left Hip"),
		torso:FindFirstChild("Neck"),
	}
	for i = 1, 6 do
		if not joints[i] or not joints[i]:IsA("Motor6D") then
			return
		end
	end

	local connections = {}
	local base = {}
	local tool, style, activation, attackStart
	local phase, runWeight = 0, 0
	local grip, originalGrip, impactPlayed
	local attackWeight = 0

	local function resetGrip()
		if grip and grip.Parent then
			grip.C1 = originalGrip
		end
		grip, originalGrip = nil, nil
	end

	local function restore()
		for joint, transform in base do
			if joint.Parent then
				joint.Transform = transform
			end
		end
		table.clear(base)
	end

	local function equip(item)
		local selected = equippedStyle(item)
		if not selected then
			return
		end
		if activation then
			activation:Disconnect()
		end
		resetGrip()
		tool, style, attackStart = item, selected, nil
		activation = tool.Activated:Connect(function()
			if humanoid.Health > 0 and not attackStart then
				attackStart = os.clock()
				impactPlayed = false
			end
		end)
	end

	local function unequip(item)
		if item == tool then
			activation:Disconnect()
			tool, style, activation, attackStart = nil, nil, nil, nil
			phase, runWeight, attackWeight = 0, 0, 0
			resetGrip()
			restore()
		end
	end

	table.insert(connections, character.ChildAdded:Connect(equip))
	table.insert(connections, character.ChildRemoved:Connect(unequip))
	for _, item in character:GetChildren() do
		equip(item)
	end

	-- Remove our previous layer before the stock Animator writes this frame.
	table.insert(connections, RunService.PreAnimation:Connect(restore))
	table.insert(connections, RunService.PreSimulation:Connect(function(dt)
		if not style or humanoid.Health <= 0 or humanoid.Sit then
			resetGrip()
			return
		end

		local velocity = root.AssemblyLinearVelocity
		local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
		local moving = humanoid.FloorMaterial ~= Enum.Material.Air and humanoid.MoveDirection.Magnitude > 0.1
		local target = if moving then math.clamp(speed / 9, 0, 1) else 0
		runWeight += (target - runWeight) * (1 - math.exp(-13 * dt))
		phase = (phase + dt * math.pi * 2 * style.cadence * math.clamp(speed / 16, 0.3, 1.6)) % (2 * math.pi)
		local step = math.sin(phase)
		local carry = style.carry
		local lean = style.lean * runWeight
		local torsoPose = CFrame.new(0, 0.035 * (math.abs(step) - 0.5) * runWeight, 0)
			* rotation(-lean, 4 * step * runWeight, 2.5 * step * runWeight)
		local rightArm = rotation(carry[1] + step * 5 * runWeight, carry[2], carry[3])
		local leftArm = rotation(-17 + step * style.swing * 0.55, 0, -15)
		local wrist = 103 + 9 * runWeight
		local strike, turn, strikeWrist
		if attackStart then
			local elapsed = os.clock() - attackStart
			strike, turn, strikeWrist = sampleAttack(style.attack, elapsed)
			if strike then
				if not impactPlayed and elapsed >= style.attack[style.impact][1] then
					impactPlayed = true
					for _, effect in tool.Handle:GetDescendants() do
						if effect:IsA("ParticleEmitter") then
							effect:Emit(4)
						end
					end
				end
			else
				attackStart = nil
			end
		end
		attackWeight += ((if strike then 1 else 0) - attackWeight) * (1 - math.exp(-22 * dt))
		if strike then
			rightArm = rightArm:Lerp(strike, attackWeight)
			torsoPose = torsoPose:Lerp(turn, attackWeight)
			leftArm = leftArm:Lerp(rotation(19, 0, -23), attackWeight)
			wrist += (strikeWrist - wrist) * attackWeight
		end

		local currentGrip = character["Right Arm"]:FindFirstChild("RightGrip")
		if currentGrip ~= grip then
			resetGrip()
			if currentGrip and currentGrip:IsA("JointInstance") and currentGrip.Part1 == tool:FindFirstChild("Handle") then
				grip, originalGrip = currentGrip, currentGrip.C1
			end
		end
		if grip then
			grip.C1 = originalGrip * rotation(wrist, 0, 0)
		end

		local function layer(index, pose, weight)
			local joint = joints[index]
			base[joint] = joint.Transform
			joint.Transform = joint.Transform:Lerp(jointPose(joint, pose), weight)
		end

		local upperWeight = math.max(runWeight, attackWeight)
		layer(1, torsoPose, 1)
		layer(2, rightArm, 1)
		layer(3, leftArm, upperWeight)
		local legBalance = torsoPose.Rotation:Inverse()
		layer(4, legBalance * rotation(-step * style.stride * runWeight, 0, -4), upperWeight)
		layer(5, legBalance * rotation(step * style.stride * runWeight, 0, 4), upperWeight)
		layer(6, rotation(lean * 0.8, -2 * step * runWeight, 0), upperWeight)
	end))

	stopCharacter = function()
		for _, connection in connections do
			connection:Disconnect()
		end
		if activation then
			activation:Disconnect()
		end
		resetGrip()
		restore()
	end
end

player.CharacterAdded:Connect(bindCharacter)
if player.Character then
	bindCharacter(player.Character)
end

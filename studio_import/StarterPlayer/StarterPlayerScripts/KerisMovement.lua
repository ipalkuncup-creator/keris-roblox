-- Type: LocalScript
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- Angles are expressed relative to the torso, in degrees.
-- Attacks use {time, shoulder pitch, yaw, roll, torso pitch, yaw, roll}.
local styles = {
	Lava = {
		cadence = 1.65, lean = 21, stride = 39, swing = 28, carry = {-28, 6, 27},
		attack = {
			{0.00, -28, 6, 27, 0, 0, 0},
			{0.24, -156, 14, 24, -10, -25, 7},
			{0.42, 38, -20, 13, 23, 26, -9},
			{0.59, 47, -27, 22, 25, 38, -9},
			{0.89, -28, 6, 27, 0, 0, 0},
		},
	},
	Wind = {
		cadence = 2.65, lean = 29, stride = 55, swing = 47, carry = {26, 12, 20},
		attack = {
			{0.00, 26, 12, 20, 0, 0, 0},
			{0.10, -39, 45, 49, 11, -38, 13},
			{0.21, -77, -65, -13, 16, 50, -17},
			{0.31, -91, -48, 5, 2, 28, -9},
			{0.43, 18, 43, 43, 21, -30, 9},
			{0.59, 26, 12, 20, 0, 0, 0},
		},
	},
	Earth = {
		cadence = 1.47, lean = 13, stride = 33, swing = 24, carry = {-48, -22, 14},
		attack = {
			{0.00, -48, -22, 14, 0, 0, 0},
			{0.29, -116, 38, 57, -10, -29, 15},
			{0.48, 54, -48, -10, 32, 32, -15},
			{0.66, 59, -31, 10, 27, 24, -10},
			{0.99, -48, -22, 14, 0, 0, 0},
		},
	},
	Void = {
		cadence = 1.95, lean = 17, stride = 34, swing = 19, carry = {-66, -37, 9},
		attack = {
			{0.00, -66, -37, 9, 0, 0, 0},
			{0.22, -30, -67, -23, -6, 42, -14},
			{0.37, -105, 51, 52, 14, -61, 17},
			{0.50, -64, 40, 42, 10, -32, 10},
			{0.75, -66, -37, 9, 0, 0, 0},
		},
	},
	Divine = {
		cadence = 1.9, lean = 8, stride = 38, swing = 32, carry = {-92, 5, 9},
		attack = {
			{0.00, -92, 5, 9, 0, 0, 0},
			{0.21, -162, -13, 20, -16, 9, -7},
			{0.34, -135, 29, 52, -20, -28, 14},
			{0.52, 8, -31, -4, 12, 39, -13},
			{0.79, -92, 5, 9, 0, 0, 0},
		},
	},
	Blood = {
		cadence = 2.16, lean = 24, stride = 46, swing = 39, carry = {-11, 19, 34},
		attack = {
			{0.00, -11, 19, 34, 0, 0, 0},
			{0.14, -31, 49, 49, 9, -34, 14},
			{0.28, -91, -57, -17, 23, 41, -16},
			{0.41, -143, -23, 15, -9, 24, -5},
			{0.56, 22, 39, 44, 26, -36, 17},
			{0.79, -11, 19, 34, 0, 0, 0},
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
					rotation(nextFrame[5], nextFrame[6], nextFrame[7]), eased)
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
		tool, style, attackStart = item, selected, nil
		activation = tool.Activated:Connect(function()
			if humanoid.Health > 0 and not attackStart then
				attackStart = os.clock()
			end
		end)
	end

	local function unequip(item)
		if item == tool then
			activation:Disconnect()
			tool, style, activation, attackStart = nil, nil, nil, nil
			phase, runWeight = 0, 0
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

		local torsoPose = CFrame.new(0, -0.09 + 0.09 * math.abs(step), 0)
			* rotation(-style.lean, 9 * step, 6 * step)
		local rightArm = rotation(-carry[1] + step * 10 * runWeight, carry[2], carry[3])
		local leftArm = rotation(step * style.swing, 0, -10)
		if attackStart then
			local strike, turn = sampleAttack(style.attack, os.clock() - attackStart)
			if strike then
				rightArm = strike
				torsoPose = turn
				leftArm = rotation(-28, 0, -32)
			else
				attackStart = nil
			end
		end

		local function layer(index, pose, weight)
			local joint = joints[index]
			base[joint] = joint.Transform
			joint.Transform = joint.Transform:Lerp(jointPose(joint, pose), weight)
		end

		local upperWeight = if attackStart then 1 else runWeight
		layer(1, torsoPose, upperWeight)
		layer(2, rightArm, 1)
		layer(3, leftArm, upperWeight)
		layer(4, rotation(-step * style.stride, 0, 0), runWeight)
		layer(5, rotation(step * style.stride, 0, 0), runWeight)
		layer(6, rotation(style.lean / 2, -6 * step, 0), runWeight)
	end))

	stopCharacter = function()
		for _, connection in connections do
			connection:Disconnect()
		end
		if activation then
			activation:Disconnect()
		end
		restore()
	end
end

player.CharacterAdded:Connect(bindCharacter)
if player.Character then
	bindCharacter(player.Character)
end

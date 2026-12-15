-- Type: LocalScript
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local config = require(ReplicatedStorage:WaitForChild("KerisCombatStyles"))
local remote = ReplicatedStorage:WaitForChild("KerisCombatEvent")
local pack = require(ReplicatedStorage:WaitForChild("KerisPackMotion"))
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "KerisControls"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local function button(label, x)
	local control = Instance.new("TextButton")
	control.Text = label
	control.Size = UDim2.fromOffset(140, 52)
	control.TextWrapped = true
	control.AnchorPoint = Vector2.one
	control.Position = UDim2.new(1, x, 1, -118)
	control.BackgroundColor3 = Color3.fromRGB(38,33,31)
	control.TextColor3 = Color3.fromRGB(255,240,215)
	control.Font = Enum.Font.GothamBold
	control.TextSize = 15
	control.Parent = gui
	Instance.new("UICorner", control).CornerRadius = UDim.new(0,9)
	return control
end
local basicButton = button("SERANG", -28)
local specialButton = button("JURUS", -176)
gui.Enabled = false

local function equipped(character)
	local tool = character and character:FindFirstChildOfClass("Tool")
	local key = tool and tool:GetAttribute("KerisStyle")
	return tool, config.styles[key]
end

local characterStates = {}
local localTool, activation
local readyAt = 0
local nextRequest = 0
local nextCombo, comboExpires = 1, 0
local function request(action)
	local now = os.clock()
	if not localTool or now < nextRequest or (action == "special" and now < readyAt) then return end
	nextRequest = now + .10
	remote:FireServer(action)
end
basicButton.Activated:Connect(function() request("basic") end)
specialButton.Activated:Connect(function() request("special") end)

local function rotations(x,y,z)
	return CFrame.Angles(math.rad(x),math.rad(y),math.rad(z))
end

local function rigState(character)
	local existing = characterStates[character]
	if existing then return existing end
	local torso = character:FindFirstChild("Torso")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not torso or not root then return nil end
	local joints = {torso:FindFirstChild("Right Shoulder"), torso:FindFirstChild("Left Shoulder"),
		root:FindFirstChild("RootJoint"), torso:FindFirstChild("Neck")}
	local defaults = {}
	for i = 1, 4 do
		local joint = joints[i]
		if not joint or not joint:IsA("Motor6D") then return nil end
		defaults[i] = joint.C0
	end
	local state = {joints = joints, defaults = defaults, generation = 0, tweens = {}}
	characterStates[character] = state
	return state
end

local function readyPose(style)
	local carry = style.idle
	return {carry[1], carry[2], carry[3], 0, 0, 0, 10}
end

local function tweenPose(state, pose, duration, phase)
	for _, tween in state.tweens do tween:Cancel() end
	table.clear(state.tweens)
	local offsets
	if pose then
		local striking = phase == "strike"
		local yaw = pose[5]
		local shoulderYaw = math.clamp(pose[2] * .46, -28, 28)
		local shoulderRoll = math.clamp(pose[3] * .57, -34, 34)
		local reach = if striking then .16 else 0
		offsets = {
			CFrame.new(0, .015, -reach) * rotations(math.clamp(pose[1], -53, 116), shoulderYaw, shoulderRoll),
			rotations((pose[7] or 14) * .58, -8,-12),
			CFrame.new(0,(pose[8] or 0)*.72,-reach*.48) * rotations(pose[4]*.70,yaw,pose[6]*.48),
			rotations(-pose[4]*.48, -math.sin(math.rad(yaw))*15, -pose[6]*.4),
		}
	end
	for i,joint in state.joints do
		local base = state.defaults[i]
		local target = base
		if offsets then target = CFrame.new(base.Position) * offsets[i] * base.Rotation end
		local tween = TweenService:Create(joint, TweenInfo.new(duration,
			if phase == "strike" then Enum.EasingStyle.Quad else Enum.EasingStyle.Sine,
			if phase == "strike" then Enum.EasingDirection.Out else Enum.EasingDirection.InOut), {C0 = target})
		state.tweens[i] = tween
		tween:Play()
	end
end

local function hideBriefly(character)
	local parts = {}
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			parts[part] = part.LocalTransparencyModifier
			part.LocalTransparencyModifier = math.max(part.LocalTransparencyModifier, .9)
		end
	end
	task.delay(.16,function()
		for part, previous in parts do
			if part.Parent then part.LocalTransparencyModifier = previous end
		end
	end)
end

local slashTrace

local function animate(character, key, index)
	local tool, style = equipped(character)
	if style ~= config.styles[key] or not style then return end
	local state = rigState(character)
	if not state then return end
	state.generation += 1
	local token = state.generation
	local move = style.moves[index]
	state.busy = true
	if key == "Ancient" and index == 1 then
		local progress = 0
		local impactDone = false
		for _, frame in pack.ancientSlash do
			if state.generation ~= token or not character.Parent then return end
			for _, tween in state.tweens do tween:Cancel() end
			table.clear(state.tweens)
			for i, joint in state.joints do
				local tween = TweenService:Create(joint, TweenInfo.new(frame[1], Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{C0 = state.defaults[i] * frame[2][i]})
				state.tweens[i] = tween
				tween:Play()
			end
			progress += frame[1]
			if progress >= .27 and not impactDone then
				impactDone = true
				task.spawn(slashTrace, tool, style.color, .15)
			end
			task.wait(frame[1])
		end
		tweenPose(state, readyPose(style), .13, "transition")
		if state.generation == token then state.busy = false end
		return
	end
	for i, frame in config.motions[move[2]] do
		if state.generation ~= token or not character.Parent then return end
		if move[2] == "warp" and i == 2 then hideBriefly(character) end
		local pose = if frame[2][1] == 0 and frame[2][2] == 0 and frame[2][3] == 0 then readyPose(style) else frame[2]
		tweenPose(state, pose, frame[1], if frame[3] then "strike" else "transition")
		if frame[3] and tool then
			task.spawn(slashTrace, tool, style.color, frame[1])
		end
		task.wait(frame[1])
	end
	if state.generation == token then state.busy = false end
end

local function block(color, start, size, goal, targetSize, duration)
	local part = Instance.new("Part")
	part.Name = "KerisSlash"
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.CastShadow = false
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Transparency = .16
	part.Size, part.CFrame = size, start
	part.Parent = workspace.CurrentCamera
	TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quad), {
		Transparency = 1, Size = targetSize, CFrame = goal,
	}):Play()
	task.delay(duration, function() part:Destroy() end)
end

slashTrace = function(tool, color, duration)
	local camera = workspace.CurrentCamera
	local handle = tool:FindFirstChild("Handle")
	if not camera or not handle or (camera.CFrame.Position - handle.Position).Magnitude > 70 then
		return
	end
	local previous = handle.Position + handle.CFrame.UpVector * 1.38
	for _ = 1, 4 do
		task.wait(duration / 4)
		if not handle:IsDescendantOf(workspace) then return end
		local tip = handle.Position + handle.CFrame.UpVector * 1.38
		local gap = (tip - previous).Magnitude
		if gap > .045 and gap < 3 then
			local mid = (tip + previous) / 2
			local streak = CFrame.lookAt(mid, tip)
			block(color:Lerp(Color3.new(1,1,1),.28),streak,Vector3.new(.12,.32,gap+0.18),
				streak,Vector3.new(.24,.51,gap+0.34),.2)
		end
		previous = tip
	end
end

local function texturedAccent(camera, key, shape, at, color)
	local anchor = Instance.new("Part")
	anchor.Name = "KerisPackAccent"
	anchor.Size = Vector3.one * .15
	anchor.CFrame = at
	anchor.Anchored = true
	anchor.Transparency = 1
	anchor.Material = Enum.Material.SmoothPlastic
	anchor.CastShadow = false
	anchor.CanCollide,anchor.CanTouch,anchor.CanQuery = false,false,false
	anchor.Parent = camera
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(3,3)
	gui.LightInfluence = 0
	gui.Parent = anchor
	local decal = Instance.new("ImageLabel")
	decal.BackgroundTransparency = 1
	decal.Size = UDim2.fromScale(1,1)
	decal.Image = pack.textures[key]
	decal.ImageColor3 = color:Lerp(Color3.new(1,1,1),.57)
	decal.ImageTransparency = .12
	decal.Rotation = if shape == "reverse" then -23 else 17
	decal.Parent = gui
	TweenService:Create(gui,TweenInfo.new(.2,Enum.EasingStyle.Quad),{Size=UDim2.fromScale(5.8,5.8)}):Play()
	TweenService:Create(decal,TweenInfo.new(.2),{ImageTransparency=1,Rotation=decal.Rotation+24}):Play()
	task.delay(.21,function() anchor:Destroy() end)
end

local function effect(key, shape, at)
	local camera = workspace.CurrentCamera
	if not camera or (camera.CFrame.Position - at.Position).Magnitude > 100 then return end
	local color = config.styles[key].color
	local initial = if shape == "wave" or shape == "crescent" then at*CFrame.new(0,0,2.25) else at
	texturedAccent(camera, key, shape, initial, color)
	if shape == "spin" or shape == "ring" then
		for i = 0, 7 do
			local rotation = at * CFrame.Angles(0,i * math.pi/4,0)
			local plane = rotation * CFrame.new(0,if shape == "ring" then -2.6 else -.45,-1.5)
			block(color,plane,Vector3.new(1.4,.10,1),plane*CFrame.new(0,0,-3.6),Vector3.new(4.5,.16,1.8),.2)
		end
	elseif shape == "pillar" or shape == "beam" then
		local beam = shape == "beam"
		local base = at * CFrame.new(0,-2.7,0)
		local height = if beam then 10 else 4.5
		local width = if beam then 2.8 else .85
		block(color,base,Vector3.new(width,.15,width),base*CFrame.new(0,height/2,0),Vector3.new(width,height,width),.2)
		if not beam then
			local top = base*CFrame.new(0,1.6,0)*CFrame.Angles(0,0,math.pi/4)
			block(color,top,Vector3.new(.5,.5,.5),top*CFrame.new(.9,1.5,0),Vector3.new(.7,.7,.7),.2)
		end
	elseif shape == "singularity" then
		local shell = at*CFrame.Angles(math.pi/4,0,math.pi/4)
		block(Color3.fromRGB(24,12,39),at,Vector3.one*.8,at,Vector3.one*4,.2)
		block(color,shell,Vector3.one*1.7,shell,Vector3.one*6,.2)
	elseif shape == "wave" or shape == "crescent" then
		local origin = at*CFrame.new(0,-.15,4.5)
		local vertical = shape == "crescent"
		for i = -1, 1 do
			local line = origin*CFrame.new(i*.8,math.abs(i)*.5,0)*CFrame.Angles(0,0,i*.5)
			block(color,line,Vector3.new(1.1,.16,.32),line*CFrame.new(0,0,-8),
				if vertical then Vector3.new(1.3,3.2,.3) else Vector3.new(2.8,.22,.38),.2)
		end
	elseif shape == "slam" then
		local ground = at*CFrame.new(0,-2.6,0)
		block(color,ground,Vector3.new(1,.14,1),ground,Vector3.new(6,.18,6),.2)
	else
		local vertical = shape == "rise"
		local point = shape == "pierce" or shape == "reach" or shape == "pull" or shape == "drain"
		local roll = if shape == "reverse" then -.55 else .55
		local pose = at*CFrame.Angles(0,0,if vertical then 1.3 elseif point then 0 else roll)
		local pale = color:Lerp(Color3.new(1,1,1),.54)
		if point then
			block(color,pose,Vector3.new(.28,.27,1.2),pose*CFrame.new(0,0,-.55),Vector3.new(.62,.44,4),.2)
			block(pale,pose,Vector3.new(.14,.13,1.1),pose*CFrame.new(0,0,-1),Vector3.new(.24,.20,3.4),.2)
		else
			for i = -1, 1 do
				local edge = pose * CFrame.new(i*.94,0,math.abs(i)*.35) * CFrame.Angles(0,i*.52,0)
				block(color,edge,Vector3.new(1.12,.22,.55),edge*CFrame.new(i*.38,0,-.42),Vector3.new(2.05,.24,.72),.2)
			end
			block(pale,pose,Vector3.new(1.8,.11,.58),pose*CFrame.new(0,0,-.55),Vector3.new(3.1,.11,.72),.2)
		end
		for i = 1, 3 do
			local angle = i * 2.4
			local offset = Vector3.new(math.cos(angle),math.abs(math.sin(angle)),math.sin(angle))*.72
			local chip = at + offset
			block(pale,chip,Vector3.one*.14,chip+offset*.8,Vector3.one*.06,.2)
		end
	end
end

remote.OnClientEvent:Connect(function(kind, a,b,c)
	if kind == "pose" then
		animate(a,b,c)
	elseif kind == "effect" then
		effect(a,b,c)
	elseif kind == "accepted" then
		nextCombo, comboExpires = a, os.clock() + b
	elseif kind == "cooldown" then
		readyAt = os.clock() + a
	end
end)

local previousTransforms = {}
local locomotion = {mode = "idle", time = 0}
local lastGrip, lastGripC1

RunService.PreAnimation:Connect(function()
	for joint, value in previousTransforms do
		if joint.Parent then joint.Transform = value end
	end
	table.clear(previousTransforms)
end)

local function blendChannel(frames, time, index)
	local previous = frames[1]
	for i = 2,#frames do
		local nextFrame = frames[i]
		if time <= nextFrame[1] then
			local a = math.clamp((time - previous[1]) / (nextFrame[1] - previous[1]),0,1)
			return previous[index]+(nextFrame[index]-previous[index])*a
		end
		previous = nextFrame
	end
	return previous[index]
end

RunService.PreSimulation:Connect(function(dt)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local state = character and rigState(character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not state or not root or not humanoid or humanoid.Health <= 0 then return end
	local current = humanoid:GetState()
	local speed = Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude
	local standing = humanoid.FloorMaterial ~= Enum.Material.Air and humanoid.MoveDirection.Magnitude < .1
		and math.abs(root.AssemblyLinearVelocity.Y) < .25
	local mode = if standing then "idle"
		elseif current == Enum.HumanoidStateType.Swimming then "swim"
		elseif current == Enum.HumanoidStateType.Climbing then "climb"
		elseif current == Enum.HumanoidStateType.Jumping or root.AssemblyLinearVelocity.Y > 1 and current == Enum.HumanoidStateType.Freefall then "jump"
		elseif current == Enum.HumanoidStateType.Freefall then "fall"
		elseif humanoid.MoveDirection.Magnitude < .1 then "idle"
		elseif speed < 9 then "walk" else "run"
	if current == Enum.HumanoidStateType.Seated then return end
	if locomotion.mode ~= mode then locomotion.mode,locomotion.time = mode,0 end
	locomotion.time += dt
	local frames = pack.ninja[mode]
	local span = frames[#frames][1]
	local time = if mode == "jump" or mode == "fall" then math.min(locomotion.time,span)
		else (locomotion.time * (if mode == "run" then math.clamp(speed/16,.6,1.4) else 1)) % span
	local running = mode == "run" or mode == "walk"
	local lean = if mode == "idle" then 0 else blendChannel(frames,time,2)
	local isBusy = state.busy
	local function jointPitch(joint, value, weight)
		if not joint then return end
		previousTransforms[joint] = joint.Transform
		local basis = joint.C0.Rotation
		local target = basis:Inverse()*CFrame.Angles(value,0,0)*basis
		joint.Transform = joint.Transform:Lerp(target,weight)
	end
	local weapon = equipped(character)
	if not isBusy then
		jointPitch(state.joints[3], math.clamp(lean * .62,-.38,.25),if mode == "idle" then 1 else .86)
		jointPitch(state.joints[4], if mode == "idle" then 0 else math.clamp(blendChannel(frames,time,3)*.44,-.32,.34),if mode == "idle" then 1 else .84)
		jointPitch(state.joints[2],math.clamp(blendChannel(frames,time,4)*.63,-.56,.55),.82)
		local carry = if weapon and running then math.clamp(blendChannel(frames,time,5)*.56,-.43,-.13) else 0
		jointPitch(state.joints[1],if weapon then carry else blendChannel(frames,time,5)*.62,.85)
	end
	local balance = if isBusy then 0 else -math.clamp(lean*.62,-.38,.25)
	local limb = character:FindFirstChild("Torso")
	local idle = mode == "idle"
	jointPitch(limb and limb:FindFirstChild("Left Hip"),if idle then 0 else math.clamp(blendChannel(frames,time,6),-.66,.66)+balance,if idle then 1 else .87)
	jointPitch(limb and limb:FindFirstChild("Right Hip"),if idle then 0 else math.clamp(blendChannel(frames,time,7),-.66,.66)+balance,if idle then 1 else .87)

	local arm = character:FindFirstChild("Right Arm")
	local grip = arm and arm:FindFirstChild("RightGrip")
	if grip ~= lastGrip then
		if lastGrip and lastGrip.Parent then lastGrip.C1 = lastGripC1 end
		lastGrip, lastGripC1 = nil,nil
		if grip and grip:IsA("JointInstance") and weapon and grip.Part1 == weapon:FindFirstChild("Handle") then
			lastGrip,lastGripC1 = grip,grip.C1
		end
	end
	if lastGrip then
		local angle = if running and not isBusy then 102 else 0
		local target = lastGripC1*CFrame.Angles(math.rad(angle),0,0)
		lastGrip.C1 = lastGrip.C1:Lerp(target,1-math.exp(-20*dt))
	end
end)

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < .1 then return end
	elapsed = 0
	local tool, style = equipped(player.Character)
	if tool ~= localTool then
		if activation then activation:Disconnect() activation = nil end
		localTool = tool
		nextCombo, comboExpires = 1, 0
		if tool and style then activation = tool.Activated:Connect(function() request("basic") end) end
	end
	gui.Enabled = style ~= nil
	local seconds = math.ceil(readyAt - os.clock())
	if style then
		if os.clock() > comboExpires then nextCombo = 1 end
		basicButton.Text = "SERANG " .. nextCombo .. "\n" .. style.moves[nextCombo][1]
		specialButton.Text = if seconds > 0 then "JURUS  ·  " .. seconds .. " dtk" else "JURUS\n" .. style.moves[4][1]
	end
	specialButton.AutoButtonColor = seconds <= 0
	for _, member in Players:GetPlayers() do
		local character = member.Character
		local weapon, selected = equipped(character)
		local state = character and (characterStates[character] or (selected and rigState(character)))
		if state and state.tool ~= weapon then
			if state.tool ~= nil or not state.busy then
				state.generation += 1
				state.busy = false
				tweenPose(state, selected and readyPose(selected), .17, "idle")
			end
			state.tool = weapon
		end
	end
	for character in characterStates do
		if not character.Parent then characterStates[character] = nil end
	end
end)

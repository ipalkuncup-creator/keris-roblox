-- Type: ModuleScript
local styles = {
	Ancient = {
		name = "The Ancient Keris", color = Color3.fromRGB(180, 133, 53), body = Color3.fromRGB(71, 68, 61),
		idle = {-26, 4, 16, -7, 0, 0},
		moves = {{"Ancient Slash", "sweep", 12}, {"Spirit Thrust", "thrust", 12}, {"Ground Slam", "hop", 18}, {"Ethereal Aura", "meditate", 26}},
	},
	Lava = {
		name = "Lava Keris", color = Color3.fromRGB(253, 68, 31), body = Color3.fromRGB(38, 28, 27),
		idle = {-39, 7, 23, -14, -6, 3},
		moves = {{"Magma Cleave", "cleave", 15}, {"Fire Lunge", "crossThrust", 14}, {"Volcanic Slam", "slam", 20}, {"Lava Ring", "ring", 28}},
	},
	Wind = {
		name = "Wind Keris", color = Color3.fromRGB(156, 228, 255), body = Color3.fromRGB(229, 245, 249),
		idle = {-27, 18, 25, -18, -9, 3},
		moves = {{"Swift Double Slash", "double", 7}, {"Tornado Spin", "spin", 13}, {"Air Dash", "dash", 16}, {"Wind Crescent", "crescent", 24}},
	},
	Earth = {
		name = "Tanah Hijau Keris", color = Color3.fromRGB(121, 171, 66), body = Color3.fromRGB(94, 57, 36),
		idle = {-48, -24, 9, -15, 10, -4},
		moves = {{"Heavy Cleave", "low", 16}, {"Vine Thrust", "longThrust", 14}, {"Earth Bash", "bash", 18}, {"Nature Burst", "pillars", 12}},
	},
	Void = {
		name = "Black Hole Keris", color = Color3.fromRGB(119, 52, 185), body = Color3.fromRGB(30, 20, 42),
		idle = {-58, -32, 15, -7, 14, -3},
		moves = {{"Void Slash", "inward", 13}, {"Gravity Thrust", "pull", 14}, {"Dimensional Warp", "warp", 18}, {"Singularity", "singularity", 17}},
	},
	Divine = {
		name = "Cahaya Dewa Keris", color = Color3.fromRGB(247, 193, 63), body = Color3.fromRGB(244, 235, 220),
		idle = {-79, 10, 10, -4, -4, 0},
		moves = {{"Cross Slash", "double", 8}, {"Flash Lunge", "flash", 15}, {"Rising Strike", "rise", 17}, {"Divine Beam", "beam", 28}},
	},
	Blood = {
		name = "Blood Keris", color = Color3.fromRGB(187, 34, 59), body = Color3.fromRGB(71, 19, 37),
		idle = {-32, 16, 31, -16, -8, 5},
		moves = {{"Savage Slash", "claw", 14}, {"Drain Pierce", "drain", 13}, {"Frenzy Combo", "frenzy", 7}, {"Crimson Wave", "wave", 26}},
	},
}

-- Pose is right shoulder pitch/yaw/roll, root pitch/yaw/roll, left shoulder pitch, vertical offset.
-- Each entry is {seconds, pose, optional impact shape, optional dash distance}.
local neutral = {0, 0, 0, 0, 0, 0}
local wide = {16, 26, 37, -5, -33, 5, 18}
local across = {69, -46, -32, 9, 40, -7, -18}
local reverse = {56, 45, 30, 12, -36, 8, -12}
local high = {112, 17, 24, -10, -21, 4, 12}
local down = {24, -14, 5, 24, 15, -6, 30, -0.25}
local thrust = {86, -12, 5, 14, 13, -4, -32}
local ready = {42, 14, 30, -6, -20, 6, 39}
local rest = {.18, neutral}
local function spin(shape)
	return {{.13, wide}, {.10, {70, 40, 40, 7, -120, 0}}, {.10, {65, -20, -36, 7, -240, 0}},
		{.11, {36, 20, 22, 5, -360, 0}, shape}, rest}
end

local motions = {
	sweep = {{.18, wide}, {.12, across, "slash"}, rest},
	thrust = {{.10, ready}, {.09, thrust, "pierce"}, rest},
	hop = {{.16, {132, 16, 23, -9, -18, 4, 15, 0.5}}, {.15, down, "slam"}, rest},
	meditate = {{.38, {24,-35,-18,-5,0,0,24,-.16}}, {.17, thrust, "wave"}, {.26, neutral}},
	cleave = {{.27, high}, {.13, down, "slash"}, {.25, neutral}},
	crossThrust = {{.13, {48,37,37,-4,-32,8}}, {.11, {91,-42,-22,18,33,-8,-25}, "pierce", 2.8}, rest},
	slam = {{.24, high}, {.16, down, "slam"}, {.25, neutral}},
	ring = spin("ring"),
	double = {{.10, wide}, {.09, across, "slash"}, {.11, reverse, "reverse"}, rest},
	spin = spin("spin"),
	dash = {{.10, ready}, {.12, thrust, "pierce", 5}, rest},
	crescent = {{.19, high}, {.13, down, "crescent"}, rest},
	low = {{.20, {-24,27,45,16,-40,8,38,-.28}}, {.15, {55,-35,-28,20,44,-8,12,-.34}, "slash"}, rest},
	longThrust = {{.18, ready}, {.14, {96,-12,8,20,18,0,-35}, "reach"}, rest},
	bash = {{.18, {54,-20,-18,12,-25,8,76,-.14}}, {.14, {63,-37,-18,22,22,-7,39}, "bash"}, rest},
	pillars = {{.24, high}, {.16, down, "pillars"}, {.22, neutral}},
	inward = {{.18, reverse}, {.12, {66,-55,-32,9,42,-13,33}, "reverse"}, rest},
	pull = {{.18, ready}, {.14, thrust, "pull"}, rest},
	warp = {{.14, {27,25,45,-4,-31,8}}, {.14, across, "warp", 4}, rest},
	singularity = {{.35, {151,8,15,-15,14,4,34}}, {.23, {105,0,4,-7,5,-5,22}, "singularity"}, {.25, neutral}},
	flash = {{.06, ready}, {.09, thrust, "pierce", 3}, rest},
	rise = {{.17, {18,34,39,17,-33,3,40,-.2}}, {.13, {151,-35,-24,-13,36,-5,-21,.15}, "rise"}, rest},
	beam = {{.33, {161,8,13,-13,10,0,22}}, {.18, thrust, "beam"}, rest},
	claw = {{.14, {38,33,56,-3,-37,9}}, {.11, across, "slash"}, rest},
	drain = {{.18, ready}, {.13, thrust, "drain"}, {.20, neutral}},
	frenzy = {{.1, wide}, {.1, across, "slash"}, {.105, reverse, "reverse"}, {.115, across, "slash"}, rest},
	wave = {{.18, wide}, {.14, across, "wave"}, {.22, neutral}},
}
return {styles = styles, motions = motions, order = {"Ancient", "Lava", "Wind", "Earth", "Void", "Divine", "Blood"}, specialCooldown = 6}

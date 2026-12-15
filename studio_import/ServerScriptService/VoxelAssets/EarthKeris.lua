-- Type: ModuleScript
local build = require(script.Parent.KerisBuilder)
return function(origin)
	return build(origin, {
		backStone = "clay_stone", backCrack = "earth_back_crack", effect = "Earth",
		name = "The Earth Keris",
		metal = "clay_stone", edge = "dark_soil", trim = "forest_gold", body = "earth_brown",
		vein = "emerald_glow", gem = "emerald_glow", base = "clay_stone", accent = "moss_green",
		grip = "earth_brown", flora = "leaf_green", ornament = "vine", core = "crystal",
	})
end

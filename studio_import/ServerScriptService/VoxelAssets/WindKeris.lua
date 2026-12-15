-- Type: ModuleScript
local build = require(script.Parent.KerisBuilder)
return function(origin)
	return build(origin, {
		backStone = "cloud_stone", backCrack = "wind_back_crack", effect = "Wind",
		name = "The Wind Keris",
		metal = "cloud_stone", edge = "storm_grey", trim = "gale_gold", body = "cloud_stone",
		vein = "sky_blue", gem = "wind_white", base = "cloud_stone", accent = "ancient_jade",
		grip = "tempest_teal", ornament = "wing", core = "crystal",
	})
end

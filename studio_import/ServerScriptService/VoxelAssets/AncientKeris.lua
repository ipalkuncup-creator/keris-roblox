-- Type: ModuleScript
local build = require(script.Parent.KerisBuilder)
return function(origin)
	return build(origin, {
		name = "The Ancient Keris",
		metal = "stone_grey", edge = "dark_stone", trim = "ancient_gold", body = "light_stone",
		vein = "glow_cyan", gem = "glow_cyan", base = "light_stone", accent = "moss_green",
		grip = "dirt_brown", ornament = "moss", core = "crystal",
	})
end

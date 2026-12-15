-- Type: ModuleScript
local build = require(script.Parent.KerisBuilder)
return function(origin)
	return build(origin, {
		backStone = "obsidian_grey", backCrack = "lava_back_crack", effect = "Lava",
		name = "The Lava Keris",
		metal = "obsidian_grey", edge = "volcanic_black", trim = "scorched_brass", body = "obsidian_grey",
		vein = "glow_orange", gem = "fire_yellow", base = "ash_grey", accent = "molten_red",
		grip = "volcanic_black", ornament = "fissure", core = "lava",
	})
end

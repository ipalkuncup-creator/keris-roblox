-- Type: ModuleScript
local build = require(script.Parent.KerisBuilder)
return function(origin, heldOnly)
	return build(origin, {
		effect = "Lava",
		name = "The Lava Keris",
		metal = "obsidian_grey", edge = "volcanic_black", trim = "scorched_brass", body = "obsidian_grey",
		vein = "glow_orange", gem = "fire_yellow", base = "ash_grey", accent = "molten_red",
		grip = "volcanic_black", ornament = "fissure", core = "lava",
	}, heldOnly)
end

-- Type: ModuleScript
local build = require(script.Parent.KerisBuilder)
return function(origin)
	return build(origin, {
		backStone = "ashen_stone", backCrack = "blood_back_crack", effect = "Blood",
		name = "The Blood Keris",
		metal = "blood_crimson", edge = "obsidian_black", trim = "antique_gold", body = "dark_burgundy",
		vein = "scarlet_glow", gem = "ruby_red", base = "ashen_stone", accent = "dark_burgundy",
		grip = "obsidian_black", ornament = "fissure", core = "blood",
	})
end

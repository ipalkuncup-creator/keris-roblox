-- Type: ModuleScript
local build = require(script.Parent.KerisBuilder)
return function(origin)
	return build(origin, {
		backStone = "dark_matter", backCrack = "void_back_crack", effect = "Void",
		name = "The Void Keris",
		metal = "abyssal_purple", edge = "void_black", trim = "stardust_gold", body = "dark_matter",
		vein = "event_horizon", gem = "singularity_pink", base = "abyssal_purple", accent = "cosmic_violet",
		grip = "dark_matter", ornament = "fissure", core = "void",
	})
end

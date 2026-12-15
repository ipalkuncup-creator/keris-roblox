-- Type: ModuleScript
local build = require(script.Parent.KerisBuilder)
return function(origin, heldOnly)
	return build(origin, {
		effect = "Void",
		name = "The Void Keris",
		metal = "abyssal_purple", edge = "void_black", trim = "stardust_gold", body = "dark_matter",
		vein = "event_horizon", gem = "singularity_pink", base = "abyssal_purple", accent = "cosmic_violet",
		grip = "dark_matter", ornament = "fissure", core = "void",
	}, heldOnly)
end

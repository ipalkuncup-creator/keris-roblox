-- Type: ModuleScript
local build = require(script.Parent.KerisBuilder)
return function(origin, heldOnly)
	return build(origin, {
		effect = "Divine",
		name = "The Divine Keris",
		metal = "divine_white", edge = "marble_ivory", trim = "celestial_gold", body = "pearl_stone",
		vein = "halo_glow", gem = "radiant_yellow", base = "marble_ivory", accent = "sacred_amber",
		grip = "divine_white", ornament = "scroll", core = "sun",
	}, heldOnly)
end

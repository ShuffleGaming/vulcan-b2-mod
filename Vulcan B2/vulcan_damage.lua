-- vulcan_damage_dm9b.lua - Vulcan B2 damage table, dm9b (25 Nov 2026): dm9 + RADAR = nose X 13500..14222 (radome, UNMEASURED joint), probe in NOSE_CENTER. Installed in mod source with collision dm9b (MD5 4E761AF1) and Vulcan_B2.edm r9b (MD5 4A30194A).
-- 64 cells = 64 shells in Shapes\vulcan_b2_collision.edm (names 1:1, audit 26 Nov 2026). Spec: PM work\modelling\vdm\dm9\SPEC_dm_split.md.
-- 26 Nov 2026 audit (work\dm_r6\REPORT.md): every arg >= 0 below has geometry in Vulcan_B2.edm r9b (damage faces or visibility node); the (TODO) tags are historical.
-- Cut stations are design partitions of the r2 hulls, not measured structure (tank walls, radome joint, crew bulkhead unmeasured).
VULCAN_DAMAGE = {
	["RADAR"]               = {critical_damage = 2,  args = {260}, droppable = false}, -- radome; deps_cells direction fixed 25 Nov (gate item 6): NOSE_CENTER lists RADAR, not the reverse, so a small radome hit cannot kill the nose; arg 260 on Vulcan_B2 r9b nose faces
	["NOSE_CENTER"]         = {critical_damage = 4,  args = {146}, droppable = false, deps_cells = {"RADAR"}},
	["NOSE_BOTTOM"]         = {critical_damage = 3,  args = {148}, droppable = false},
	["NOSE_TOP"]            = {critical_damage = 3,  args = {147}, droppable = false},
	["NOSE_LEFT_SIDE"]      = {critical_damage = 3,  args = {150}, droppable = false},
	["NOSE_RIGHT_SIDE"]     = {critical_damage = 3,  args = {149}, droppable = false},
	["COCKPIT"]             = {critical_damage = 6,  args = {-1},  droppable = false},                         -- pilots, fore of X 8700
	["CABIN_LEFT_SIDE"]     = {critical_damage = 4,  args = {261}, droppable = false},                         -- new, rear crew L, (TODO) arg
	["CABIN_RIGHT_SIDE"]    = {critical_damage = 4,  args = {262}, droppable = false},                         -- new, rear crew R, (TODO) arg
	["CABIN_BOTTOM"]        = {critical_damage = 4,  args = {263}, droppable = false},                         -- new, below Z 2600, (TODO) arg
	["FUSELAGE_LEFT_SIDE"]  = {critical_damage = 6,  args = {154}, droppable = false},
	["FUSELAGE_RIGHT_SIDE"] = {critical_damage = 6,  args = {153}, droppable = false},
	["FUSELAGE_BOTTOM"]     = {critical_damage = 6,  args = {152}, droppable = false},                         -- now fore of X 1597 only
	["FUSELAGE_TOP"]        = {critical_damage = 5,  args = {151}, droppable = false},
	["BOMB_BAY_L"]          = {critical_damage = 5,  args = {264}, droppable = false},                         -- new, X -7546..1597, (TODO) arg
	["BOMB_BAY_R"]          = {critical_damage = 5,  args = {265}, droppable = false},                         -- new, (TODO) arg
	["FUEL_TANK_F"]         = {critical_damage = 6,  args = {-1},  droppable = false},                         -- fore of X -3000
	["FUEL_TANK_B"]         = {critical_damage = 6,  args = {-1},  droppable = false},                         -- new, aft of X -3000
	["TAIL"]                = {critical_damage = 5,  args = {159}, droppable = false},
	["TAIL_LEFT_SIDE"]      = {critical_damage = 5,  args = {158}, droppable = false},
	["TAIL_RIGHT_SIDE"]     = {critical_damage = 5,  args = {157}, droppable = false},
	["TAIL_BOTTOM"]         = {critical_damage = 5,  args = {156}, droppable = false},                         -- now aft of X -7546
	["TAIL_TOP"]            = {critical_damage = 5,  args = {155}, droppable = false},
	["ENGINE_L_OUT"]        = {critical_damage = 2,  args = {-1},  droppable = false, deps_cells = {"JETPIPE_1"}},
	["ENGINE_L_IN"]         = {critical_damage = 2,  args = {-1},  droppable = false, deps_cells = {"JETPIPE_2"}},
	["ENGINE_R_IN"]         = {critical_damage = 2,  args = {-1},  droppable = false, deps_cells = {"JETPIPE_3"}},
	["ENGINE_R_OUT"]        = {critical_damage = 2,  args = {-1},  droppable = false, deps_cells = {"JETPIPE_4"}},
	["JETPIPE_1"]           = {critical_damage = 2,  args = {273}, droppable = false},                         -- new, aft of X -9796, (TODO) arg
	["JETPIPE_2"]           = {critical_damage = 2,  args = {274}, droppable = false},
	["JETPIPE_3"]           = {critical_damage = 2,  args = {275}, droppable = false},
	["JETPIPE_4"]           = {critical_damage = 2,  args = {276}, droppable = false},
	["MTG_1"]               = {critical_damage = 3,  args = {168}, droppable = false, deps_cells = {"ENGINE_L_OUT"}},
	["MTG_2"]               = {critical_damage = 3,  args = {162}, droppable = false, deps_cells = {"ENGINE_L_IN"}},
	["MTG_3"]               = {critical_damage = 3,  args = {179}, droppable = false, deps_cells = {"ENGINE_R_IN"}},
	["MTG_4"]               = {critical_damage = 3,  args = {173}, droppable = false, deps_cells = {"ENGINE_R_OUT"}},
	["WING_L_PART_IN"]      = {critical_damage = 3,  args = {266}, droppable = false},                         -- new, root LE strip, (TODO) arg
	["WING_L_IN"]           = {critical_damage = 8,  args = {225}, droppable = false, deps_cells = {"FUEL_TANK_WING_L", "WING_L_PART_IN", "MTG_1", "MTG_2", "FLAP_L_IN"}},
	["FUEL_TANK_WING_L"]    = {critical_damage = 6,  args = {270}, droppable = false}, -- no deps_cells: a tank hit must not remove the wing (WING_L_IN already lists the tank); -- new, |Y| 6900..9660, (TODO) arg
	["WING_L_PART_CENTER"]  = {critical_damage = 2,  args = {268}, droppable = false},                         -- new, mid LE strip, (TODO) arg
	["WING_L_CENTER"]       = {critical_damage = 6,  args = {224}, droppable = true,  deps_cells = {"WING_L_PART_CENTER", "WING_L_OUT", "WING_L_PART_OUT", "ELERON_L"}},
	["WING_L_OUT"]          = {critical_damage = 2,  args = {223}, droppable = true,  deps_cells = {"WING_L_PART_OUT"}},
	["WING_L_PART_OUT"]     = {critical_damage = 2,  args = {-1},  droppable = false},
	["WING_R_PART_IN"]      = {critical_damage = 3,  args = {267}, droppable = false},
	["WING_R_IN"]           = {critical_damage = 8,  args = {215}, droppable = false, deps_cells = {"FUEL_TANK_WING_R", "WING_R_PART_IN", "MTG_3", "MTG_4", "FLAP_R_IN"}},
	["FUEL_TANK_WING_R"]    = {critical_damage = 6,  args = {271}, droppable = false}, -- no deps_cells (see FUEL_TANK_WING_L);
	["WING_R_PART_CENTER"]  = {critical_damage = 2,  args = {269}, droppable = false},
	["WING_R_CENTER"]       = {critical_damage = 6,  args = {214}, droppable = true,  deps_cells = {"WING_R_PART_CENTER", "WING_R_OUT", "WING_R_PART_OUT", "ELERON_R"}},
	["WING_R_OUT"]          = {critical_damage = 2,  args = {213}, droppable = true,  deps_cells = {"WING_R_PART_OUT"}},
	["WING_R_PART_OUT"]     = {critical_damage = 2,  args = {-1},  droppable = false},
	["FLAP_L_IN"]           = {critical_damage = 2,  args = {228}, droppable = true},
	["FLAP_R_IN"]           = {critical_damage = 2,  args = {218}, droppable = true},
	["ELERON_L"]            = {critical_damage = 3,  args = {226}, droppable = true},
	["ELERON_R"]            = {critical_damage = 3,  args = {216}, droppable = true},
	["KEEL_R_IN"]           = {critical_damage = 5,  args = {272}, droppable = false, deps_cells = {"KEEL_R_CENTER"}}, -- new, fin root Z<6090, (TODO) arg
	["KEEL_R_CENTER"]       = {critical_damage = 4,  args = {242}, droppable = false, deps_cells = {"RUDDER_L", "KEEL_R_OUT"}},
	["KEEL_R_OUT"]          = {critical_damage = 4,  args = {241}, droppable = true,  deps_cells = {"RUDDER_R"}},
	["RUDDER_L"]            = {critical_damage = 3,  args = {248}, droppable = true,  deps_cells = {"RUDDER_R"}},
	["RUDDER_R"]            = {critical_damage = 1,  args = {-1},  droppable = false},
	["GEAR_F"]              = {critical_damage = 3,  args = {277},  droppable = false, deps_cells = {"WHEEL_F"}},
	["WHEEL_F"]             = {critical_damage = 3,  args = {134},  droppable = false},
	["GEAR_L"]              = {critical_damage = 3,  args = {278},  droppable = false, deps_cells = {"WHEEL_L"}},
	["WHEEL_L"]             = {critical_damage = 3,  args = {281},  droppable = false},
	["GEAR_R"]              = {critical_damage = 3,  args = {279},  droppable = false, deps_cells = {"WHEEL_R"}},
	["WHEEL_R"]             = {critical_damage = 3,  args = {282},  droppable = false},
}
-- Debris keys = 1000 + stock cell index; all keyed cells are stock names, so the new custom names do not shift them.
VULCAN_DAMAGE_PARTS = {
	[1000+23] = "vulcan_b2-oblomok-wing-tip-l",
	[1000+24] = "vulcan_b2-oblomok-wing-tip-r",
	[1000+29] = "vulcan_b2-oblomok-wing-mid-l",
	[1000+30] = "vulcan_b2-oblomok-wing-mid-r",
	[1000+25] = "vulcan_b2-oblomok-elevon-l",
	[1000+26] = "vulcan_b2-oblomok-elevon-r",
	[1000+40] = "vulcan_b2-oblomok-fin",
}

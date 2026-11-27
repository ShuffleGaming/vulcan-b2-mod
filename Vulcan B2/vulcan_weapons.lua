-- Vulcan-only retarded bomb: copy of stock Mk_83AIR (AircraftWeaponPack\common_bombs.lua:502-557, loadout :1743-1754)
-- with control.open_delay 0.3 -> 1.0 s. The stock chute opens 0.3 s after release and drags the bomb aft into the Vulcan's
-- own airframe (self-HIT at 0.5 s, diag run 20261123-232336). Everything else is unchanged.
if declare_weapon and declare_loadout and predefined_fuze and predefined_warhead and specialize_fuze_parameters then
VULCAN_Mk83AIR = {
	category		= CAT_BOMBS,
	name			= "VULCAN_Mk83AIR",
	user_name		= "Mk-83 AIR GP HD (Vulcan, late chute)",
	displayName		= _("Mk-83 AIR (BSU-85) 1000 lb GP Chute Retarded Bomb (Vulcan bay, late chute)"),
	display_name_short = "Mk-83",
	wsTypeOfWeapon	= {wsType_Weapon, wsType_Bomb, wsType_Bomb_A, WSTYPE_PLACEHOLDER},
	class_name		= "wAmmunitionBallute",
	scheme			= "bomb_parachute_v2",
	model			= "mk-83air",
	type			= 1,
	mass			= 476.3,
	hMin			= 25,
	hMax			= 2000,
	VyHold			= -50,
	Ag				= -5,
	Reflection		= 0.035,

	fm = {
		mass		= 476.3,
		caliber		= 0.356,
		cx_coeff	= { 1, 0.29, 0.71, 0.13, 1.28 },
		L			= 2.95,
		I			= 1 / 12 * 476.3 * 2.95 ^ 2,
		Ma			= 0.9,
		Mw			= 3.2,
		wind_time	= 1000,
		wind_sigma	= 4,
		cx_factor	= 300,
	},

	control = {
		open_delay = 1.0,
	},

	SAD = predefined_fuze("Mk8x").SAD,
	TDD = specialize_fuze_parameters(
		predefined_fuze("Mk8x").TDD,
		{ tdd_position = { 1.45, 0, 0 } }
	),

	warhead = predefined_warhead("Mk_83"),

	shape_table_data = {{
		file		= "mk-83air",
		username	= "VULCAN_Mk83AIR",
		index		= WSTYPE_PLACEHOLDER,
	}},

	targeting_data = {
		char_time = 20.3,
		chute_char_time = 53.3,
		chute_open_time = 1.0,
	}
}
declare_weapon(VULCAN_Mk83AIR)

declare_loadout({
	category			= CAT_BOMBS,
	CLSID				= "{VULCAN_Mk83AIR}",
	attribute			= VULCAN_Mk83AIR.wsTypeOfWeapon,
	Count				= 1,
	Cx_pil				= 0.000225,
	Picture				= "mk83.png",
	displayName			= VULCAN_Mk83AIR.displayName,
	Weight				= VULCAN_Mk83AIR.mass,
	Elements			= {{ ShapeName = VULCAN_Mk83AIR.model }},
	settings			= Get_Fuze_GUISettings_Preset and Get_Fuze_GUISettings_Preset("MDRN_B_A_GPHD") or nil,
})
end

-- Vulcan-only Shrike (diagnostic fix 25 Nov): deep copy of stock AGM_45A (AircraftWeaponPack\anti-radiation missiles.lua:71-439) with ONE change,
-- radio_seeker.filter_by_frequency true -> false (as the stock ARM at :1096). In-sim 25 Nov (runs 023139, 030130) stock AGM-45A/B from Vulcan AND
-- stock F-4E fell 1.6-4 nm short of a radiating P-19 (and SA-6 STR on 23 Nov), i.e. the seeker never homed. Loadout = copy of {LAU118_AGM_45A} (:1363-1379).
if declare_weapon and declare_loadout and AGM_45A and AGM_45A.radio_seeker then
	local function vcopy(t)
		if type(t) ~= "table" then return t end
		local r = {}
		for k, v in pairs(t) do r[k] = vcopy(v) end
		return r
	end
	VULCAN_AGM_45A = vcopy(AGM_45A)
	VULCAN_AGM_45A.name = "VULCAN_AGM_45A"
	VULCAN_AGM_45A.user_name = "AGM-45A Shrike ARM"
	VULCAN_AGM_45A.wsTypeOfWeapon = {wsType_Weapon, wsType_Missile, wsType_AS_Missile, WSTYPE_PLACEHOLDER}
	VULCAN_AGM_45A.radio_seeker.filter_by_frequency = false
	VULCAN_AGM_45A.shape_table_data = {{
		name		= "VULCAN_AGM_45A",
		file		= AGM_45A.model,
		life		= 1,
		fire		= { 0, 1},
		username	= "VULCAN_AGM_45A",
		index		= WSTYPE_PLACEHOLDER,
	}}
	declare_weapon(VULCAN_AGM_45A)

	declare_loadout({
		category		= CAT_MISSILES,
		CLSID			= "{VULCAN_LAU118_AGM_45A}",
		attribute		= {wsType_Weapon, wsType_Missile, wsType_Container, WSTYPE_PLACEHOLDER},
		wsTypeOfWeapon	= VULCAN_AGM_45A.wsTypeOfWeapon,
		Count			= 1,
		Cx_pil			= VULCAN_AGM_45A.Cx_pil/4096+0.001,
		Picture			= "agm45.png",
		displayName		= _("LAU-118A - AGM-45A Shrike ARM"),
		Weight			= 177 + 45.4,
		Weight_Empty	= 45.4,
		Elements		= {
			{ ShapeName = "lau-118a", IsAdapter = true },
			{ ShapeName = AGM_45A.model, Position = {0.091, -0.129, 0} },
		},
		settings		= Get_RFGU_GUISettings_Preset and Get_RFGU_GUISettings_Preset("AGM_45") or nil,
	})

	-- 25 Nov G4: twin Shrike per wing pylon (Black Buck fit carried two per pylon). No stock twin-ARM rack shape exists (searched stock loadouts), so this is
	-- the two-element approach: two lau-118a adapters + two missiles, 1.0 m apart (Z -/+0.5, Shrike fin span 0.91 m). Elements follow the single loadout above.
	-- NOT verified in sim: spacing, clearance to wing/fuselage underside, and that both missiles release. Count = 2 so the ME shows 2 rounds.
	declare_loadout({
		category		= CAT_MISSILES,
		CLSID			= "{VULCAN_LAU118_2xAGM_45A}",
		attribute		= {wsType_Weapon, wsType_Missile, wsType_Container, WSTYPE_PLACEHOLDER},
		wsTypeOfWeapon	= VULCAN_AGM_45A.wsTypeOfWeapon,
		Count			= 2,
		Cx_pil			= 2 * (VULCAN_AGM_45A.Cx_pil/4096) + 0.002,
		Picture			= "agm45.png",
		displayName		= _("2 x LAU-118A - AGM-45A Shrike ARM"),
		Weight			= 2 * (177 + 45.4),
		Weight_Empty	= 2 * 45.4,
		Elements		= {
			{ ShapeName = "lau-118a", IsAdapter = true, Position = {0, 0, -0.5} },
			{ ShapeName = "lau-118a", IsAdapter = true, Position = {0, 0,  0.5} },
			{ ShapeName = AGM_45A.model, Position = {0.091, -0.129, -0.5} },
			{ ShapeName = AGM_45A.model, Position = {0.091, -0.129,  0.5} },
		},
		settings		= Get_RFGU_GUISettings_Preset and Get_RFGU_GUISettings_Preset("AGM_45") or nil,
	})
elseif declare_weapon and declare_loadout then
	print("VULCAN B2 WARNING: stock AGM_45A (AircraftWeaponPack anti-radiation missiles.lua) not found or has no radio_seeker; {VULCAN_LAU118_AGM_45A} NOT declared, Vulcan Shrike pylons will be empty. Stock renamed it?")
end

-- Bay racks, stock B-52H pattern (HeavyMetalCore B_52H.lua:26-65 Bay_Elements, :525-573 rack declare_loadout): ONE bay station, each rack loadout
-- holds N bombs, each Element on EDM connector PylonN. Bay (EDM r7a): three 7-store carriers, two tiers each (lower 2930 mm, upper 3310 mm
-- above ground, axes 400 mm apart): Pylon1-7 fore carrier (1-4 lower, 5-7 upper), 8-14 centre (8-10 lower, 11-14 upper), 15-21 aft
-- (15-18 lower, 19-21 upper). 14-store load = fore + aft carriers, 7-store load = centre carrier.
if declare_loadout then
	local VB_ORDERS = {
		[21] = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21},
		[14] = {1,2,3,4,5,6,7,15,16,17,18,19,20,21},
		[7]  = {8,9,10,11,12,13,14},
	}
	local function vb_elements(shape, count)
		local r = {}
		for i = #VB_ORDERS[count], 1, -1 do
			r[#r + 1] = { ShapeName = shape, connector_name = ("Pylon%d"):format(VB_ORDERS[count][i]) }
		end
		return r
	end
	local VB_WEAPONS = {
		{ tag = "MK83",    attr = "weapons.bombs.Mk_83",   name = "Mk-83 - 1000lb GP Bomb LD",         pic = "mk83.png", shape = "mk-83",    mass = 454,   preset = "MDRN_B_A_GPLD" },
	}
	if VULCAN_Mk83AIR then
		VB_WEAPONS[#VB_WEAPONS + 1] = { tag = "MK83AIR", attr = VULCAN_Mk83AIR.wsTypeOfWeapon, name = "Mk-83 AIR GP HD (Vulcan, late chute)", pic = "mk83.png", shape = "mk-83air", mass = 476.3, preset = "MDRN_B_A_GPHD" }
	end
	for _wi, w in ipairs(VB_WEAPONS) do
		for _ci, c in ipairs({21, 14, 7}) do
			declare_loadout({
				category		= CAT_BOMBS,
				CLSID			= "{VULCAN_BAY_" .. w.tag .. "_" .. c .. "}",
				attribute		= w.attr,
				displayName		= c .. " x " .. w.name,
				Picture			= w.pic,
				Count			= c,
				Cx_pil			= 0,
				Cx_item			= 0,
				Weight			= c * w.mass,
				ejectVelocity	= 2,
				Elements		= vb_elements(w.shape, c),
				settings		= Get_Fuze_GUISettings_Preset and Get_Fuze_GUISettings_Preset(w.preset) or nil,
				DistributeOverCarrierDirectly = true,
			})
		end
	end
end
WOLALIGHT_STROBES 		   = 1--must be collection
WOLALIGHT_SPOTS  		   = 2--must be collection
WOLALIGHT_NAVLIGHTS 	   = 3--must be collection
WOLALIGHT_FORMATION_LIGHTS = 4--must be collection
WOLALIGHT_TIPS_LIGHTS      = 5--must be collection

-- Avro Vulcan B2, probe receiver, v1.0. Animated EDM Vulcan_B2.edm (CGTrader model by Stephen Dowdy, 19 Nov, scaled to 33,830 mm span): gear, steering, compression, elevons, rudder, airbrakes, bomb doors on draw args (no crew door part, arg 38 unused).
-- FM base: our Victor K2 Lua turned from tanker into receiver. Every change and every source: prep\B1_REPORT.md.
-- Positions are EDM coordinates (DCS: x forward, y up, z right); the Vulcan EDM origin is at ground level.
-- Weapon stations. Pattern: B_52H.lua:937-939 (pylon(order, type, x, y, z, {connector, use_full_connector_position, arg, arg_value}, loadouts)).
-- The B-52H bay is ONE pylon with connector "disable" and multi-element loadouts (B_52H.lua:938, 57-65); here, as the PM specified, every bay slot is its own
-- pylon with one bomb on connector PylonN. Positions are the CGTrader EDM connector positions (19 Nov modeller report).
-- Connectors Pylon1..Pylon23 exist in Vulcan_B2.edm (19 Nov string check); pylon args 308-330 have no EDM node (no pylon meshes), same `arg` field as B_52H.lua:937-939.
-- Station table: connector = existing EDM names Pylon1..Pylon23 (1-7 R1 port, 8-14 R2 centre, 15-21 R3 stbd, nose to tail; 22 port wing, 23 stbd wing).
-- Positions mm = existing EDM connector positions; args 308-330 as before (no EDM node yet).
local VULCAN_STATIONS = {
	-- station, kind,  connector,         x_mm,   y_mm, z_mm,  arg
	{ 1, "bay",  "disable", -2975, 3578,     0, 308 }, -- ONE bay station like B_52H.lua:938; racks place bombs on connectors Pylon1..Pylon21 (vulcan_weapons.lua)
	{ 2, "wing", "Pylon22", -3685, 2320, -6530, 309 },
	{ 3, "wing", "Pylon23", -3685, 2322,  6530, 310 },
}

----------------------------------------------------------------------
-- SECTION B: loadout option lists (what the ME and AI may hang on each kind of station) and vulcan_pylons().
----------------------------------------------------------------------
local function vulcan_bay_loadout()
	-- rack loadouts declared in vulcan_weapons.lua: {VULCAN_BAY_<weapon>_<count>}
	local t = {}
	for _w, w in ipairs({"MK83", "MK83AIR"}) do
		for _c, c in ipairs({21, 14, 7}) do
			t[#t + 1] = {CLSID = "{VULCAN_BAY_" .. w .. "_" .. c .. "}", Type = 2}
		end
	end
	return t
end
local function vulcan_wing_loadout()
	return {
		{CLSID = "{VULCAN_LAU118_2xAGM_45A}"},      -- 25 Nov G4: Vulcan-only twin Shrike (2 per pylon, Black Buck fit), vulcan_weapons.lua
		{CLSID = "{VULCAN_LAU118_AGM_45A}"},        -- Vulcan-only Shrike, vulcan_weapons.lua (seeker filter off)
		{CLSID = "{6D21ECEA-F85B-4E8D-9D51-31DC9B8AA4EF}"}, -- 305 kg ALQ-131 ECM pod, pods.lua:148 -- 26 Nov G5: ALQ-184 removed, ALQ-131 is the only ECM pod
	}
end
local function vulcan_pylons()
	local t = {}
	for i, s in ipairs(VULCAN_STATIONS) do -- not "_": that is the localisation function in aircraft files
		local is_bay = (s[2] == "bay")
		-- bay slots were pylon type 2 (stock B-52H bay type; mounted nothing here, getAmmo nil); type 0 mounts single bombs like the wing slots
		t[#t + 1] = pylon(s[1], is_bay and 2 or 0, s[4] / 1000, s[5] / 1000, s[6] / 1000,
			{connector = s[3], use_full_connector_position = true, arg = s[7], arg_value = 0},
			is_bay and vulcan_bay_loadout() or vulcan_wing_loadout())
	end
	return t
end

-- AI tasks. Same list for the aircraft entry: Tasks = VULCAN_TASKS, DefaultTask = VULCAN_DEFAULT_TASK.
-- Pattern: B_52H.lua:949-956 (GroundAttack, RunwayAttack, PinpointStrike, AntishipStrike), F-4E.lua:1553 (SEAD).
local VULCAN_TASKS = {
	aircraft_task(GroundAttack),
	aircraft_task(RunwayAttack),
	aircraft_task(PinpointStrike),
	aircraft_task(SEAD),
	aircraft_task(Refueling),
}
local VULCAN_DEFAULT_TASK = aircraft_task(GroundAttack)

VulcanB2 =  {

	Name 				=   'VulcanB2',
	DisplayName			= _('Vulcan B2'),

	Picture 			= "VulcanB2.png", -- mod-root ImagesGUI (XH558 render); no own sounds yet
	Rate 				= 100, -- RewardPoint in Multiplayer (kept from Victor)
	Shape 				= "Vulcan_B2",
	livery_entry		= "Vulcan_B2", -- Liveries\Vulcan_B2 (= EDM name, as the Victor mod does)

    WorldID = WSTYPE_PLACEHOLDER,
	-------------------------
	shape_table_data 	=
	{
		{
			file  	 = 'Vulcan_B2';
			life  	 = 18; -- lifebar (kept from Victor)
			vis   	 = 3; -- visibility gain.
			desrt    = 'vulcan_b2-oblomok'; -- own Vulcan wreck (Shapes\vulcan_b2-oblomok.edm), 27 Nov
			fire  	 = { 300, 2}; -- Fire on the ground after destroyed: 300 s 2 m
			username = 'VulcanB2';
			index    =  WSTYPE_PLACEHOLDER;
			classname = "lLandPlane";
			positioning = "BYNORMAL";
		},
		{
			name  = 'vulcan_b2-oblomok';
			file  = 'vulcan_b2-oblomok';
			fire  = { 240, 2};
		},

	},

	CanopyGeometry = makeAirplaneCanopyGeometry(LOOK_AVERAGE, LOOK_AVERAGE, LOOK_AVERAGE),

	-------------------------
	mapclasskey = "P0091000027", -- 26 Nov gap: bomber map symbol as stock B_52H.lua:867 / B_1B.lua:458 / CHAP_Tu95MS.lua:59 (was 64 = tanker symbol kept from Victor; classifier.lua:1744 titles 64 as tanker, :1595 27 as bomber)
	attribute = {
		wsType_Air,
		wsType_Airplane,
		wsType_Intruder, -- was wsType_Cruiser (Victor tanker class); AI would not attack. B_52H.lua uses Intruder
		WSTYPE_PLACEHOLDER,
		"Bombers",
		"Strategic bombers",
		"Refuelable",
	},

	-- no Categories: stock Su-34.lua sets none; the Victor's Tanker category is removed

	--------- General Characteristics ---------
    singleInFlight				= 	false, -- 25 Nov G6: MissionEditor\modules\me_aircraft.lua:2335-2340 verifySingleInFlight() forces the flight size to 1 when true; stock B_52H.lua:874 and B_1B.lua:517 use false
	country_of_origin			= "UK", -- 25 Nov G7: as stock Spitfire LF IX / Mosquito (country id "UK", db_countries.lua:404)
	InheriteCommonCallnames		= true, -- 27 Nov: Andrew: stock DCS callsigns plus Ascot (pattern of stock F-16C.lua:620)
	-- 25 Nov g2: RAF-style V-force names, pattern of stock B_52H.lua:889-895 ({_('Name'),'Name'} under the country key; "UK" per db_countries.lua:404). 
	SpecificCallnames = { -- 27 Nov: Andrew: Ascot added to the stock list (UK)
		["UK"] = {
			{_('Ascot'),		'Ascot'},
		},
	},
	length	=	30.45, -- real, without the probe
	height	=	8.28,
	wing_area	=	368.3,
	wing_span	=	33.83, -- real; model span 35.05 m
    wing_tip_pos = 	{-12.1, 2.47, 16.9}, -- CGTrader model: half-span 16.915 m (x, y kept from old model, not measured)
    RCS							=	80, -- kept from Victor
    has_speedbrake				=	true, -- kept from Victor (the EDM airbrakes animate on arg 21)
	brakeshute_name	=	"vulcan_b2_dragchute.edm",	-- 24 Nov: Victor K2 chute x1.55 (drop shape); deployed chute in Vulcan_B2.edm on args 35/36/37 at tail-cone housing x -13.9
	net_animation	=	{35, 36, 37},	-- brake chute args as stock F-5E (F-5E.lua:279-281), same as victor_k2.lua:69
    stores_number = 3, -- 1 bay station (21 connectors via rack loadouts) + 2 wing stations (twin Shrike each since 25 Nov)
    bomb_bay_movement = 2, -- as B_52H.lua:1004
    -- probe receiver (replaces the Victor tanker block)
    tanker_type					=	2,	-- 0 = no AAR, 1 = boom, 2 = basket (comment in stock F-4E.lua:1241); stock A-6E.lua:173 uses 2 for its probe
    air_refuel_receptacle_pos	=	{15.725, 3.544, 0.0},	-- probe tip on CGT model (Fuselage mesh forward vertex, 20 Nov)
    is_tanker					=	false,
	HumanCockpit	=	false, -- 26 Nov gap: AI-only aircraft, as stock B_52H.lua:1023 / B_1B.lua:606
	AmmoWeight	=	0, -- as stock B_52H.lua:1024 / B_1B.lua:605 (no gun ammunition)

	crew_members =  -- ESTIMATED from the cockpit panel mesh (x 9.77..10.58, y 4.67..5.11); not measured
	{
		[1] =
		{
			ejection_seat_name	=	0,
			drop_canopy_name	=	0,
			pos = 	{9.3,	4.6,	-0.3},
		}, -- end of [1]
		[2] =
		{
			ejection_seat_name	=	0,
			drop_canopy_name	=	0,
			pos = 	{9.3,	4.6,	0.3},
		}, -- end of [2]
		[3] =
		{
			ejection_seat_name	=	0,
			drop_canopy_name	=	0,
			pos = 	{7.5,	4.2,	-0.4},
		}, -- end of [3]
		[4] =
		{
			ejection_seat_name	=	0,
			drop_canopy_name	=	0,
			pos = 	{7.5,	4.2,	0.0},
		}, -- end of [4]
		[5] =
		{
			ejection_seat_name	=	0,
			drop_canopy_name	=	0,
			pos = 	{7.5,	4.2,	0.4},
		}, -- end of [5]
	}, -- end of crew_members
    -- Bomb bay doors on draw arg 26 (pattern B_52H.lua:1434-1460, BombBay), crew door arg 38 kept but the CGTrader model has no door part. Args 26 and 38 are verified in the A2 EDM (A3 check).
    mechanimations = {
        Door0 = {
            {Transition = {"Close", "Open"}, Sequence = {{C = {{"Sleep", "for", 0.0}}}}},
            {Transition = {"Open", "Close"}, Sequence = {{C = {{"Sleep", "for", 0.0}}}}},
            {Transition = {"Open", "Board"}, Sequence = {{C = {{"Sleep", "for", 50.0}}}, {C = {{"Arg", 38, "to", 1.0, "in", 3.0}}}}},
            {Transition = {"Board", "Open"}, Sequence = {{C = {{"Arg", 38, "to", 0.0, "in", 6.0}}}}},
        },
        Door1 = {DuplicateOf = "Door0"},
        Door2 = {DuplicateOf = "Door0"},
        Door3 = {DuplicateOf = "Door0"},
        Door4 = {DuplicateOf = "Door0"},
        BombBay = {
            {Transition = {"Close", "Open"}, Sequence = {
                {C = {{"Arg", 26, "to", 1.0, "in", 2.0, "sign", 1}}},
            }},
            {Transition = {"Open", "Close"}, Sequence = {
                {C = {{"Arg", 26, "to", 0.0, "in", 4.5, "sign", -1}}},
            }},
        },
    },

	EmptyWeight = 47627, -- 105,000 lb basic (S2: militaryfactory 106,000 lb; pilotweb XH558 ZFW 100,000 lb)
	MaxFuelWeight = 33566, -- 74,000 lb internal (S3: pilotweb "about 74,000 lb"; skytamer 9,260 gal avtur)
	MaxHeight = 17069, -- 56,000 ft service ceiling (S6); = H_max
	MaxSpeed =  1008, -- km/h, M0.95 at 40,000 ft (S5); = V_max_h
	MaxTakeOffWeight = 92534, -- 204,000 lb rated MTOW (S4), unchanged
    WingSpan = 33.83, -- unchanged (111 ft, S13)

	----- Weight & Fuel Characteristics  ------
	M_empty	=	47627, -- 105,000 lb (S2)
	M_nominal	=	92534, -- UNCHANGED: 204,000 lb rated MTOW (S4; PM decision)
	M_max	=	113398, -- UNCHANGED: 250,000 lb overload limit is a standing PM/Andrew decision (Black Buck)
	M_fuel_max	=	33566, -- 74,000 lb (S3)
	H_max	=	17069, -- 56,000 ft (S6); offline service ceiling 54,500-55,400 ft at 150,000 lb (sanity_check.py)
	average_fuel_consumption	=	1.25, -- kg/s = 9,900 lb/h, EST: sanity_check.py cruise 10,600 lb/h at 160,000 lb; S9 average burn 10,000 lb/h
	CAS_min	=	57, -- 111 kt, EST: above the XH558 123 kt low-speed test point at light weight (S8), minus margin

	---------- Flight Parameters -----------
	V_opt	=	254, -- 493 kt TAS = M0.86 at FL450 (S7)
	V_take_off	=	80, -- 155 kt, EST: XH558 rotate 130 kt at 145,000 lb (S8) scaled to about 200,000 lb
	V_land	=	69, -- 134 kt, approach/landing 135 kt and 125 kt threshold at light weight (S8: two XH558 accounts)
	V_max_sea_level	=	213, -- 415 kt low-level dash limit (S10); the airframe could go faster, this caps the AI
	V_max_h         = 280,   -- 544 kt TAS = M0.95 at 40,000 ft (S5)
	Vy_max	=	25, -- 4,900 fpm, sea level typical weight (S11: 5,000-6,000 fpm accounts)
	Mach_max	=	0.95, -- S5: M0.94-0.96 (FAS), M0.93 indicated / 0.92 with 301s (skytamer)
	Ny_min	=	0.5, -- unchanged, no source
	Ny_max	=	2.5, -- unchanged, no source (EST)
	Ny_max_e	=	2.0, -- unchanged, no source (EST)
	AOA_take_off	=	0.19, -- 10.9 deg, EST: CL 0.59 at unstick, 159 kt at 200,000 lb; XH558 initial climb attitude 15 deg (S8)
	bank_angle_max	=	45, -- unchanged
	flaps_maneuver	=	0.5, -- unchanged (Vulcan has no flaps; cy_flap below is an approach-alpha proxy)
	range           = 7400,    -- km = 3,996 nm (S12), unchanged

	-------- Suspension Characteristics -------
    has_differential_stabilizer	=	false,
    tand_gear_max				=	0.577, -- kept from Victor
    -- wheel contact points = wheel bottoms from P2_REPORT (EDM origin at ground, so y is about 0; CG at ground level, checked in-sim)
    nose_gear_pos = 	{6.212,	-0.002,	0.0},
    nose_gear_wheel_diameter	=	0.66, -- ASSUMED equal to the main tyre (P2 gives 0.66 m for the mains)
    main_gear_pos = 	{-4.109,	-0.002,	4.728}, -- CGTrader model: mean of bogie wheels (x -3.685 / -4.533, z 4.728)
    main_gear_wheel_diameter	=	0.66,
    -- strokes kept from Victor (the EDM has gear compression args 1/4/6 (A1))
    nose_gear_amortizer_direct_stroke        =  0,
    nose_gear_amortizer_reversal_stroke      = -0.20,
    nose_gear_amortizer_normal_weight_stroke = -0.08,
    main_gear_amortizer_direct_stroke        =  0,
    main_gear_amortizer_reversal_stroke      = -0.25,
    main_gear_amortizer_normal_weight_stroke = -0.10,
    wheel_steering_angle_max = math.rad(55.0), -- 26 Nov: no Vulcan source found (AP4505C PDFs 404, web search empty); stock B_52H.lua:1016 value per Andrew (B_1B.lua has none)
    bigParkingRamp = true, -- 26 Nov per Andrew, as stock B_52H.lua:1025 / B_1B.lua:608

	---------- Engine Characteristics ---------
    has_afteburner				=	false,
	thrust_sum_max				=	36288, -- kgf: 4 x 20,000 lbf (Olympus 301) = 80,000 lbf = 355.9 kN (Victor file also uses kgf: 37372)
	thrust_sum_ab				=	36288,
    engines_count				=	4,
    IR_emission_coeff			=	4, -- kept from Victor
    IR_emission_coeff_ab		=	0,

	engines_nozzles = -- 4 jetpipes, positions from P2_REPORT (Cylinder.054..057), other fields kept from Victor
	{

		{
			pos = 	{-11.919,	2.222,	-2.233},
			elevation	=	0,
			diameter	=	2.000,
			exhaust_length_ab	=	11.794,
			exhaust_length_ab_K	=	0.76,
			smokiness_level     = 	0.6,
		},
		{
			pos = 	{-11.941,	2.222,	-3.413},
			elevation	=	0,
			diameter	=	2.000,
			exhaust_length_ab	=	11.794,
			exhaust_length_ab_K	=	0.76,
			smokiness_level     = 	0.6,
		},
		{
			pos = 	{-11.921,	2.215,	2.199},
			elevation	=	0,
			diameter	=	2.000,
			exhaust_length_ab	=	11.794,
			exhaust_length_ab_K	=	0.76,
			smokiness_level     = 	0.6,
		},
		{
			pos = 	{-11.930,	2.213,	3.397},
			elevation	=	0,
			diameter	=	2.000,
			exhaust_length_ab	=	11.794,
			exhaust_length_ab_K	=	0.76,
			smokiness_level     = 	0.6,
		},

	}, -- end of engines_nozzles

	--------- Sensors Characteristics ---------
    radar_can_see_ground		= true,
    detection_range_max			= 0,

    -- 25 Nov G8: these two strings are lookups into the DCS sensor database, so they are NOT renamed (a rename would break the load).
    -- Real fit they stand in for: RADAR = H2S Mk 9 navigation/bombing radar; RWR = ARI 18228 passive warning receiver. Red Steer Mk 2 tail warning radar has no DCS equivalent.
    Sensors = {
        RADAR = "B-52H SS radar", -- stock bomb-nav radar stands in for H2S (AI only)
        RWR = "Abstract RWR" -- stands in for ARI 18228 PWR
    },

	---------- Radio Characteristics ----------
	TACAN = true,

	----------- ECM Characteristics -----------
    passivCounterm = {
        CMDS_Edit = true,
        SingleChargeTotal = 2114, -- 26 Nov per Andrew: chaff 1850 = RAF Hist Soc Journal 28 glossary belts (2x350 + 1150, docs\research_cm_crew_2026-11-25.md); flare 264 = same glossary IR decoy belts (92 short + 172 long; garbled PDF text, low confidence)
        chaff = {default = 1850, increment = 1, chargeSz = 1},
        flare = {default = 264, increment = 1, chargeSz = 1}
    },

    -- 25 Nov G2: chaff/flare release points, same table shape as stock B_52H.lua:905-927 (dir {0,-1,0} = released downward; pos = EDM coords, x fwd, y up, z right, metres).
    -- ESTIMATES, not measured from the EDM (ModelViewer not allowed this run). Basis: engine nozzles x -11.9 / y 2.2 (above), fuselage underside y 2.26 at x -10 (lower beacon, below),
    -- tail-cone housing x -13.9 (chute comment above), fuselage centre y 2.94 (fires_pos[1]), main-wing trailing edge about x -11 to -12.
    -- [1],[2] tail cone (ARI 18051 chaff / flare cartridges, real position): x -13400, y 2600, z -/+450 mm.
    -- [3],[4] wing ECM / rear-engine-bay area, trailing edge under each wing: x -11000, y 2200, z -/+8000 mm.
    -- Totals are chaff 1850 (Vulcan belts) / flare 264 (Vulcan belts); the dispensers only set where they leave the aircraft.
    chaff_flare_dispenser = {
        [1] = { dir = {0, -1, 0}, pos = {-13.4, 2.6, -0.45}, },
        [2] = { dir = {0, -1, 0}, pos = {-13.4, 2.6,  0.45}, },
        [3] = { dir = {0, -1, 0}, pos = {-11.0, 2.2, -8.0}, },
        [4] = { dir = {0, -1, 0}, pos = {-11.0, 2.2,  8.0}, },
    }, -- end of chaff_flare_dispenser

    -- 25 Nov G8: free-text DCS labels (stock uses free text too: CHAP_Tu95MS.lua:91 "SPS-171", H-6J.lua:232 "RKL ECM"). Was US names AN/ALQ-157, AN/ALE-47. No ECM key added:
    -- an ECM key could imply a jammer the AI does not have. The 1982 ALQ-101 pod is a payload label only (pods themselves are Andrew's decision G5).
    Countermeasures = {
        IRCM = "Red Steer Mk 2 tail warning radar (label only)",
        DISPENSER = "ARI 18051 chaff / flare dispensers"
    },

	--------- Armament Characteristics ---------
	-- 23 stations built by vulcan_pylons() above: bay 1-21 = Pylon1..Pylon21 (Mk-83 stand-in), 22/23 = Shrike (Pylon22 port, Pylon23 starboard).
	Pylons = vulcan_pylons(),

	-- receivers list Refueling as well as attack tasks (A-6E.lua:88-98); stock attack lists: Su-34.lua:558, A-6E.lua:90
	-- Ground Attack and Runway Attack for the bay bombs, SEAD for the Shrike (F-4E.lua:1548-1553 lists all three; B_52H.lua:949-955 the first two).
	-- Default: Ground Attack (free-fall bombs); Runway Attack stays selectable for the Black Buck loadout.
	Tasks = VULCAN_TASKS,

	DefaultTask = VULCAN_DEFAULT_TASK,

	------------- Damage Table Reference -------------
	-- 24 Nov round 1: measured = volume centroids of the r1 collision shells (hulls of the current Vulcan_B2.edm mesh),
	-- work\modelling\vdm\fires_measure.log. Index layout as stock B_52H.lua: 1 fuselage, 2/3 wing inner, 4/5 wing centre, 6/7 wing outer, 8-11 engines.
	fires_pos =
	{
		[1] = 	{-0.084,	2.942,	0},			-- FUSELAGE_BOTTOM
		[2] = 	{-3.552,	2.777,	6.435},		-- WING_R_IN
		[3] = 	{-3.552,	2.777,	-6.435},	-- WING_L_IN
		[4] = 	{-7.467,	2.245,	12.133},	-- WING_R_CENTER
		[5] = 	{-7.467,	2.245,	-12.133},	-- WING_L_CENTER
		[6] = 	{-10.521,	1.998,	16.096},	-- WING_R_OUT
		[7] = 	{-10.521,	1.998,	-16.096},	-- WING_L_OUT
		[8] = 	{-7.438,	2.880,	1.987},		-- ENGINE_R_IN
		[9] = 	{-7.438,	2.880,	-1.987},	-- ENGINE_L_IN
		[10] = 	{-7.528,	2.711,	3.386},		-- ENGINE_R_OUT
		[11] = 	{-7.528,	2.711,	-3.386},	-- ENGINE_L_OUT
	}, -- end of fires_pos

	-- 25 Nov (dm9b): 64-cell table in vulcan_damage.lua (loaded first by entry.lua); 64 shells in Shapes\vulcan_b2_collision.edm (.lods collision_shell).
	Damage = verbose_to_dmg_properties(VULCAN_DAMAGE),

	DamageParts = VULCAN_DAMAGE_PARTS,

	------- Flight Model Characteristics -------
	SFM_Data =
	{
		aerodynamics =
		{
			Cy0	=	0, -- EST: symmetric-ish delta, no wing incidence
			Mzalfa	=	4.0, -- unchanged (Victor), not tuned
			Mzalfadt	=	0.8, -- unchanged (Victor), not tuned
			kjx	=	2.5, -- unchanged (Victor), not tuned
			kjz	=	0.00125, -- unchanged (Victor/B-52H)
			Czbe	=	-0.016, -- unchanged (Victor)
			cx_gear	=	0.018, -- EST: B-52H 0.015 scaled for a shorter, fatter gear on a smaller wing
			cx_flap	=	0.030, -- EST proxy: Vulcan has no flaps; AI landing config = high-alpha approach drag (24 Nov approach-speed fix)
			cy_flap	=	0.35, -- EST proxy: lift increment so the AI flies the real ~135 kt approach at high alpha (was 0.02: AI held 197 kt on final, run 20261124-055114)
			cx_brk	=	0.010, -- 24 Nov (was 0.035): EST drag area 3.7 m2 vs B-1B 0.0275 x 181 m2 = 5.0 m2; the AI deploys full brake + idle in every attack turn (arg 21 = 1, run 20261124-050006), 0.035 bled 8.5 kt/s
			table_data =
			{
				-- Cx = Cx0 + B2*Cy^2 + B4*Cy^4 (B-52H stock B2 0.0426 = 1/(pi*AR*e) for AR 8.5 shows B2 is the induced factor).
				-- Cya per degree: DATCOM lift slope, AR 3.11, mid-chord sweep 32.6 deg. Cx0: EST, back-solved from range and Vmax (CHANGES.md).
				-- M      Cx0      Cya      B2      B4     Omxmax  Aldop  Cymax
				[1]  = {0.0,  0.0080,  0.0535,  0.120,  0.060,  0.60,  22,  1.15},
				[2]  = {0.2,  0.0080,  0.0539,  0.120,  0.060,  0.70,  22,  1.15},
				[3]  = {0.4,  0.0080,  0.0553,  0.120,  0.060,  0.70,  21,  1.10},
				[4]  = {0.6,  0.0082,  0.0577,  0.120,  0.050,  0.65,  18,  0.95},
				[5]  = {0.7,  0.0085,  0.0596,  0.122,  0.050,  0.60,  16,  0.85},
				[6]  = {0.8,  0.0090,  0.0620,  0.126,  0.060,  0.55,  14,  0.75},
				[7]  = {0.86, 0.0100,  0.0638,  0.130,  0.080,  0.50,  12,  0.65},
				[8]  = {0.9,  0.0130,  0.0652,  0.142,  0.120,  0.45,  11,  0.58},
				[9]  = {0.93, 0.0190,  0.0660,  0.160,  0.200,  0.40,  10,  0.52},
				[10] = {0.96, 0.0310,  0.0670,  0.190,  0.300,  0.35,   9,  0.46},
				[11] = {1.0,  0.0550,  0.0660,  0.230,  0.400,  0.30,   8,  0.40},
				[12] = {1.2,  0.0600,  0.0550,  0.300,  0.400,  0.25,   8,  0.40},
			}, -- end of table_data
		}, -- end of aerodynamics
		engine =
		{
			Nmg	=	60.0, -- unchanged
			MinRUD	=	0,
			MaxRUD	=	1,
			MaksRUD	=	1,
			ForsRUD	=	1,
			type	=	"TurboJet",
			hMaxEng	=	19.5, -- km, as stock B_52H.lua; above the 56-60k ft ceiling
			dcx_eng	=	0.0055, -- unchanged
			cemax	=	0.90, -- EST TSFC lb/(lbf h) at cruise; stock comment: used only for AI flight-time checks
			cefor	=	0.90,
			dpdh_m	=	17600, -- EST, "altitude coefficient for max thrust" (stock comment); tuned on a linear-loss assumption, see CHANGES.md
			dpdh_f	=	17600,
			table_data =
			{
				-- M     Max thrust (N)  "AB" (N, = max, no reheat). 4 x Olympus 301 = 4 x 20,000 lbf = 355,858 N static (S1).
				-- Shape vs Mach: EST, generic high-pressure-ratio turbojet (dip to about 92% at M0.5, ram recovery above).
				[1]  = {0.0,  355858, 355858},
				[2]  = {0.2,  342000, 342000},
				[3]  = {0.4,  331000, 331000},
				[4]  = {0.6,  327000, 327000},
				[5]  = {0.7,  330000, 330000},
				[6]  = {0.8,  338000, 338000},
				[7]  = {0.86, 345000, 345000},
				[8]  = {0.9,  350000, 350000},
				[9]  = {1.0,  360000, 360000},
				[10] = {1.1,  362000, 362000},
				[11] = {1.2,  355000, 355000},
			}, -- end of table_data
		}, -- end of engine
	}, -- end of [SFM_Data]


	-- External lights, wired the stock way (connectors, pattern of B_52H.lua:1117-1215).
	-- Connectors exist in the CGTrader EDM (19 Nov string check): BANO_1 (port red, arg 190), BANO_2 (starboard green, arg 191), BANO_0 (tail white, arg 192),
	-- RED_BEACON (rotating anti-collision, args 199/200), MAIN_SPOT_PTR_1 (landing, arg 209), MAIN_SPOT_PTR_2 (taxi, arg 208).
	-- The fin strobe (arg 193) keeps its explicit position: no stock file I read shows strobelight with a connector.
	lights_data = 	{
		typename = "collection",
		lights = {
			[WOLALIGHT_STROBES] = {},
			[WOLALIGHT_BEACONS] = {
				typename = "collection",
				lights = {
					{
						typename = "collection",
						lights = {
							{typename = "strobelight", position = {-13.296, 8.293 + 0.200, -0.011}, argument = 193, proto = lamp_prototypes.MSL_3_2}, -- fin top
							-- lower red anti-collision light, fuselage underside aft of the bomb bay (bay ends x -7.55; underside y 2.26 at x -10, r6b blend 24 Nov). EDM has no connector here.
							{typename = "strobelight", position = {-10.0, 2.26 - 0.05, 0.0}, argument = 193, proto = lamp_prototypes.MSL_3_2},
							{
								typename = "RotatingBeacon", connector = "RED_BEACON", argument = -1,
								rotary_assembly_argument = 199,
								flood_light_argument = 200,
								proto = lamp_prototypes.MSL_3_2, angular_velocity = math.rad(360.0/1.5),
								range = 0,
							},
						},
					},
				},
			},
			[WOLALIGHT_SPOTS] = {
				typename = "collection",
				lights = {
					{
						typename = "Collection",
						lights = {
							{
								typename = "Spot", connector = "MAIN_SPOT_PTR_1", dir_correction = {azimuth = math.rad(0.0), elevation = math.rad(3.0)}, argument = 209,
								proto = lamp_prototypes.LFS_P_27_200, range = 5000.0, angle_max = math.rad(36.0), angle_min = math.rad(21.0),
								exposure = {{0, 0.9, 1.0}}, movable = true,
							},
						},
					},
				},
			},
			[WOLALIGHT_TAXI_LIGHTS] = {
				typename = "collection",
				lights = {
					{
						typename = "Collection",
						lights = {
							{
								typename = "Spot", connector = "MAIN_SPOT_PTR_2", dir_correction = {azimuth = math.rad(0.0), elevation = math.rad(-25.0)}, argument = 208,
								proto = lamp_prototypes.LFS_P_27_1000, range = 900.0, angle_max = math.rad(40.0), angle_min = math.rad(18.0),
								exposure = {{0, 0.9, 1.0}}, movable = true,
							},
						},
					},
				},
			},
			[WOLALIGHT_NAVLIGHTS] = {
				typename = "collection",
				lights = {
					{typename = "Spot", connector = "BANO_1", dir_correction = {azimuth = math.rad(0.0), elevation = math.rad(45.0)}, argument = 190,
						proto = lamp_prototypes.BANO_8M_red, angle_max = math.rad(160.0), angle_min = math.rad(90.0), exposure = {{223, -0.01, 0.98}}, movable = true,}, -- port, red; off when port tip (arg 223, VISIBLE to 0.99) is gone. exposure gating on a damage arg as stock A-10A.lua BANO_1 (223)
					{typename = "Spot", connector = "BANO_2", dir_correction = {azimuth = math.rad(0.0), elevation = math.rad(45.0)}, argument = 191,
						proto = lamp_prototypes.BANO_8M_green, angle_max = math.rad(160.0), angle_min = math.rad(90.0), exposure = {{213, -0.01, 0.98}}, movable = true,}, -- starboard, green; off when starboard tip (arg 213) is gone (A-10A.lua BANO_2 pattern)
					{typename = "Spot", connector = "BANO_0", dir_correction = {azimuth = math.rad(0.0), elevation = math.rad(0.0)}, argument = 192,
						proto = lamp_prototypes.ANO_3_Bl, range = 75.0, angle_max = math.rad(160.0), angle_min = math.rad(90.0), movable = true,}, -- tail, white
				},
			},
			[WOLALIGHT_FORMATION_LIGHTS] = {
				typename = "collection",
				lights = {},
			},
		},
	},
}

add_aircraft(VulcanB2)

-- Preset loadouts, stock UnitPayloads pattern (HeavyMetalCore\UnitPayloads\B-52H.lua; F-4E\UnitPayloads\F-4E-45MC.lua). "name" matches the unit Name.
-- Station 1 = bomb bay (rack loadouts VULCAN_BAY_*, bombs on connectors Pylon1..21), 2 = wing port, 3 = wing starboard (twin Shrike {VULCAN_LAU118_2xAGM_45A} or ECM pod; 25 Nov). CLSIDs: stock bombs and ALQ-131 pod, Vulcan-only {VULCAN_LAU118_*} Shrikes (vulcan_weapons.lua); see prep\L1_REPORT.md for file + line.
local function rack(clsid) return {{["CLSID"] = clsid, ["num"] = 1}} end
local function join(...)
	local out = {}
	for i, list in ipairs({...}) do
		for j, e in ipairs(list) do out[#out + 1] = e end
	end
	return out
end
-- Task WorldIDs (numbers, as stock payloads use): 32 GroundAttack, 33 PinpointStrike, 34 RunwayAttack, 29 SEAD.
-- Task names are not globals when the ME loads this file, so they must be numbers. One table per payload.
local function bomb_tasks() return {[1] = 32, [2] = 34, [3] = 33} end

local unitPayloads = {
	["name"] = "VulcanB2",
	["payloads"] = {
		[1] = {
			["name"] = "Black Buck: 21 x 1000 lb",
			["displayName"] = "Black Buck: 21 x 1000 lb",
			["pylons"] = rack("{VULCAN_BAY_MK83_21}"),
			["tasks"] = bomb_tasks(),
		},
		[2] = {
			["name"] = "14 x 1000 lb (outer rows)",
			["displayName"] = "14 x 1000 lb (outer rows)",
			["pylons"] = rack("{VULCAN_BAY_MK83_14}"),
			["tasks"] = bomb_tasks(),
		},
		[3] = {
			["name"] = "7 x 1000 lb (centre row)",
			["displayName"] = "7 x 1000 lb (centre row)",
			["pylons"] = rack("{VULCAN_BAY_MK83_7}"),
			["tasks"] = bomb_tasks(),
		},
		[4] = {
			["name"] = "Runway low level: 14 x 1000 lb retarded",
			["displayName"] = "Runway low level: 14 x 1000 lb retarded",
			["pylons"] = rack("{VULCAN_BAY_MK83AIR_14}"),
			["tasks"] = {[1] = 34, [2] = 32},
		},
		[5] = {
			["name"] = "21 x 1000 lb + ECM pod + 2 Shrike",
			["displayName"] = "21 x 1000 lb + ECM pod + 2 Shrike",
			["pylons"] = join(rack("{VULCAN_BAY_MK83_21}"),
				{{["CLSID"] = "{6D21ECEA-F85B-4E8D-9D51-31DC9B8AA4EF}", ["num"] = 2}, {["CLSID"] = "{VULCAN_LAU118_2xAGM_45A}", ["num"] = 3}}),
			["tasks"] = bomb_tasks(),
		},
		[6] = {
			["name"] = "SEAD: 4 x Shrike (twin per pylon)",
			["displayName"] = "SEAD: 4 x Shrike (twin per pylon)",
			["pylons"] = {
				{["CLSID"] = "{VULCAN_LAU118_2xAGM_45A}", ["num"] = 2},
				{["CLSID"] = "{VULCAN_LAU118_2xAGM_45A}", ["num"] = 3},
			},
			["tasks"] = {[1] = 29},
		},
		[7] = {
			["name"] = "Ferry: clean",
			["displayName"] = "Ferry: clean",
			["pylons"] = {},
			["tasks"] = {[1] = 32},
		},
	},
	["unitType"] = "VulcanB2",
}

return unitPayloads

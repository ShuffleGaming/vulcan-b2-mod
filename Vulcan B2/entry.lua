local self_ID = "Vulcan B2"
declare_plugin(self_ID, {
	dirName      = current_mod_path,
	displayName  = _("Vulcan B2"),
	fileMenuName = _("Vulcan B2"),
	version      = "1.0",
	state        = "installed",
	developerName = "Model: Stephen Dowdy (CGTrader); Lua: Claude for Shuffle",
	info         = _("Avro Vulcan B2, AI only (no player cockpit). Receives fuel by probe, 21-store bomb bay, wing stations for an ALQ-131 ECM pod and AGM-45 Shrike (single or twin), chaff and flares, multi-cell damage model. Plan cruise at about 350 kt. Model by Stephen Dowdy (CGTrader)."),
	Skins        = { { name = "Vulcan B2", dir = "Theme" } },
})

mount_vfs_model_path    (current_mod_path.."/Shapes")
mount_vfs_liveries_path (current_mod_path.."/Liveries")
mount_vfs_texture_path  (current_mod_path.."/Textures")

dofile(current_mod_path..'/vulcan_weapons.lua')
dofile(current_mod_path..'/vulcan_damage.lua')
dofile(current_mod_path..'/vulcan_b2.lua')

plugin_done()

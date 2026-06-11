return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Vox Scribe` encountered an error loading the Darktide Mod Framework.")

		new_mod("Vox Scribe", {
			mod_script       = "Vox Scribe/scripts/mods/Vox Scribe/Vox Scribe",
			mod_data         = "Vox Scribe/scripts/mods/Vox Scribe/Vox Scribe_data",
			mod_localization = "Vox Scribe/scripts/mods/Vox Scribe/Vox Scribe_localization",
		})
	end,
	version = "1.0",
	packages = {},
}

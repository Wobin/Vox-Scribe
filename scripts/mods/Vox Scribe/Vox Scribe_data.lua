local mod = get_mod("Vox Scribe")

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,

	options = {
		widgets = {
			{
				setting_id = "copy_format",
				type = "dropdown",
				default_value = "message_only",
				options = {
					{ text = "format_message_only", value = "message_only" },
					{ text = "format_author_and_message", value = "author_and_message" },
				},
			},
			{
				setting_id = "show_notification",
				type = "checkbox",
				default_value = true,
			},
		},
	},
}

--[[
Name: Vox Scribe
Author: Wobin
Date: 11/06/2026
Repository: https://github.com/Wobin/Vox-Scribe
--]]

local mod = get_mod("Vox Scribe")
mod.version = mod.get_metadata and mod:get_metadata("version") or "unknown"

local math_index_wrapper = math.index_wrapper

local _input_service
local ChatSettings

local function copy_to_clipboard(text)
	local cb = rawget(_G, "Clipboard")
	if cb and type(cb.put) == "function" then
		return (pcall(cb.put, text))
	end
	return false
end

local function message_index_at_cursor(self, cx, cy, scale)
	local message_widgets = self._message_widgets
	local num = #message_widgets
	if num == 0 then
		return nil
	end

	local area_pos = self:scenegraph_world_position("chat_message_area", scale)
	local ax, ay = area_pos[1], area_pos[2]
	local spacing = ChatSettings.message_spacing
	local message_vertical_offset = self:scenegraph_size("chat_message_area")[2] + spacing + self._scroll_extra_vertical_offset
	local i = self._first_visible_chat_message
	local last_index = self._last_message_index

	repeat
		local widget = message_widgets[i]
		local size = widget and widget.content.size

		if size then
			message_vertical_offset = message_vertical_offset - (size[2] + spacing)

			local x = ax
			local y = ay + message_vertical_offset * scale
			local w = size[1] * scale
			local h = size[2] * scale

			if cx >= x and cx <= x + w and cy >= y and cy <= y + h then
				return i
			end
		end

		i = math_index_wrapper(i - 1, num)
	until i == last_index or message_vertical_offset <= 0

	return nil
end

local function on_message_clicked(self, message_index)
	local message = self._messages[message_index]
	if not message then
		return
	end

	local text = message.message_text or ""
	if mod:get("copy_format") == "author_and_message" and message.author_name then
		text = message.author_name .. ": " .. text
	end
	text = self:_scrub(text)

	if copy_to_clipboard(text) and mod:get("show_notification") then
		mod:notify(mod:localize("copied_notification"))
	end
end

mod.on_all_mods_loaded = function()
	mod:info(mod.version)

	ChatSettings = ChatSettings or require("scripts/ui/constant_elements/elements/chat/constant_element_chat_settings")

	mod:hook_safe("ConstantElementChat", "_handle_active_chat_input", function(self, input_service, ui_renderer)
		_input_service = input_service
	end)

	mod:hook_safe("ConstantElementChat", "_draw_message_widgets", function(self, ui_renderer)
		local input_service = _input_service
		if not input_service or not self:using_input() then
			return
		end

		if not input_service:get("left_pressed") then
			return
		end

		local cursor = input_service:get("cursor")
		if not cursor then
			return
		end

		local scale = self._render_scale or 1
		local message_index = message_index_at_cursor(self, cursor[1], cursor[2], scale)
		if message_index then
			on_message_clicked(self, message_index)
		end
	end)
end

package main
import "core:strings"
import rl "vendor:raylib"
HUD_COLOR :: rl.DARKGREEN
HUD_X_OFFSET :: 10
HUD_Y_OFFSET :: 10
HUD_FONT_SIZE :: 24
HUD_LINE_SPACING :: HUD_FONT_SIZE + 4

draw_status_message :: proc(sim: ^Sim_State) {
	if sim.status_message == "" do return
	message := strings.clone_to_cstring(sim.status_message)
	defer delete(([^]u8)(message)[:len(sim.status_message)+1])
	rl.DrawTextEx(
		sim.font,
		message,
		rl.Vector2{20, f32(rl.GetScreenHeight() - 45)},
		24,
		TEXT_SPACING,
		rl.WHITE,
	)
}

draw_hud :: proc(sim: ^Sim_State) {
	if sim.show_hud {
		for i in 0 ..< 5 {
			text: cstring
			switch i {
			case 0:
				text = rl.TextFormat("running: %s", (sim.time_stopped) ? "no" : "yes")
			case 1:
				text = rl.TextFormat("Zoom: %.2f", sim.camera.zoom)
			case 2:
				text = rl.TextFormat("particle count: %d", len(sim.particles))
			case 3:
				text = rl.TextFormat("time scale: %f", sim.time_scale)
			case 4:
				text = rl.TextFormat("camera speed %f", sim.camera_speed)
			}

			y := HUD_Y_OFFSET + i32(i) * HUD_LINE_SPACING
			rl.DrawTextEx(
				sim.font,
				text,
				rl.Vector2{f32(HUD_X_OFFSET), f32(y)},
				f32(HUD_FONT_SIZE),
				1,
				HUD_COLOR,
			)
		}
	}
}
parse_prompt_number :: proc(input: string) -> (f32, bool) {
	value: f32
	fractional := false
	has_digit := false
	fraction_scale: f32 = 0.1

	for ch in input {
		if ch == '.' {
			if fractional do return 0, false
			fractional = true
			continue
		}
		if ch < '0' || ch > '9' do return 0, false

		has_digit = true
		digit := f32(ch - '0')
		if fractional {
			value += digit * fraction_scale
			fraction_scale *= 0.1
		} else {
			value = value * 10 + digit
		}
	}
	return value, has_digit
}

parse_prompt_color :: proc(input: string) -> (rl.Color, bool) {
	values: [3]u8
	value: i32
	value_count := 0
	has_digit := false

	for ch in input {
		if ch >= '0' && ch <= '9' {
			value = value * 10 + i32(ch - '0')
			if value > 255 do return rl.GRAY, false
			has_digit = true
		} else if ch == ' ' {
			if has_digit {
				if value_count >= 3 do return rl.GRAY, false
				values[value_count] = u8(value)
				value_count += 1
				value = 0
				has_digit = false
			}
		} else {
			return rl.GRAY, false
		}
	}
	if !has_digit || value_count != 2 do return rl.GRAY, false
	values[2] = u8(value)
	return rl.Color{values[0], values[1], values[2], 255}, true
}

clear_prompt_input :: proc(sim: ^Sim_State) {
	sim.prompt_input = {}
	sim.prompt_input_len = 0
}

prompt_save_name :: proc(sim: ^Sim_State) {
	if rl.IsKeyPressed(rl.KeyboardKey.ESCAPE) {
		clear_prompt_input(sim)
		sim.state = .Save_Menu
		return
	}

	if rl.IsKeyPressed(rl.KeyboardKey.BACKSPACE) && sim.prompt_input_len > 0 {
		sim.prompt_input_len -= 1
		sim.prompt_input[sim.prompt_input_len] = 0
	}

	for {
		ch := rl.GetCharPressed()
		if ch == 0 do break
		if (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || (ch >= '0' && ch <= '9') || ch == ' ' || ch == '_' || ch == '-' || ch == '.' {
			if sim.prompt_input_len < len(sim.prompt_input) - 1 {
				sim.prompt_input[sim.prompt_input_len] = u8(ch)
				sim.prompt_input_len += 1
				sim.prompt_input[sim.prompt_input_len] = 0
			}
		}
	}

	if rl.IsKeyPressed(rl.KeyboardKey.ENTER) {
		name := string(sim.prompt_input[:sim.prompt_input_len])
		if name != "" && name != "." && name != ".." {
			file_name, err := strings.concatenate({name, SAVE_EXTENSION})
			if err == nil {
				_ = menu_save_file(sim, file_name)
				delete(file_name)
			} else {
				sim.status_message = "Could not create the save file name."
			}
		} else {
			sim.status_message = "Enter a valid save name."
		}
	}

	rl.DrawTextEx(
		sim.font,
		"Create new save",
		rl.Vector2{20, 20},
		36,
		TEXT_SPACING,
		rl.WHITE,
	)
	rl.DrawTextEx(
		sim.font,
		"Enter a name (the .grav extension is added automatically):",
		rl.Vector2{20, 80},
		24,
		TEXT_SPACING,
		rl.WHITE,
	)
	input := strings.clone_to_cstring(string(sim.prompt_input[:sim.prompt_input_len]))
	defer delete(([^]u8)(input)[:sim.prompt_input_len+1])
	rl.DrawTextEx(sim.font, input, rl.Vector2{20, 125}, 30, TEXT_SPACING, rl.SKYBLUE)
	draw_status_message(sim)
}

add_prompt_particle :: proc(sim: ^Sim_State) {
	append(
		&sim.particles,
		Particle{
			sim.prompt_radius,
			sim.prompt_mass,
			sim.prompt_mouse_position,
			sim.prompt_velocity,
			{},
			sim.prompt_color,
		},
	)
	sim.state = .Simulation
}

get_particle :: proc(sim: ^Sim_State) {
	if rl.IsKeyPressed(rl.KeyboardKey.ESCAPE) {
		if sim.prompt_radius_entered && sim.prompt_mass_entered {
			add_prompt_particle(sim)
		} else {
			sim.state = .Simulation
		}
		return
	}

	if rl.IsKeyPressed(rl.KeyboardKey.BACKSPACE) && sim.prompt_input_len > 0 {
		sim.prompt_input_len -= 1
		sim.prompt_input[sim.prompt_input_len] = 0
	}

	for {
		ch := rl.GetCharPressed()
		if ch == 0 do break

		if ch >= '0' && ch <= '9' {
			if sim.prompt_input_len < len(sim.prompt_input) - 1 {
				sim.prompt_input[sim.prompt_input_len] = u8(ch)
				sim.prompt_input_len += 1
				sim.prompt_input[sim.prompt_input_len] = 0
			}
		} else if sim.prompt_field == .Color && ch == ' ' {
			if sim.prompt_input_len > 0 && sim.prompt_input_len < len(sim.prompt_input) - 1 {
				sim.prompt_input[sim.prompt_input_len] = ' '
				sim.prompt_input_len += 1
				sim.prompt_input[sim.prompt_input_len] = 0
			}
		} else if sim.prompt_field != .Color && ch == '.' {
			has_period := false
			for i in 0 ..< sim.prompt_input_len {
				if sim.prompt_input[i] == '.' {
					has_period = true
					break
				}
			}
			if !has_period && sim.prompt_input_len < len(sim.prompt_input) - 1 {
				sim.prompt_input[sim.prompt_input_len] = '.'
				sim.prompt_input_len += 1
				sim.prompt_input[sim.prompt_input_len] = 0
			}
		}
	}

	if rl.IsKeyPressed(rl.KeyboardKey.ENTER) {
		input := string(sim.prompt_input[:sim.prompt_input_len])
		switch sim.prompt_field {
		case .Radius:
			value, valid := parse_prompt_number(input)
			if valid && value > 0 {
				sim.prompt_radius = value
				sim.prompt_radius_entered = true
				sim.prompt_field = .Mass
				clear_prompt_input(sim)
			}
		case .Mass:
			value, valid := parse_prompt_number(input)
			if valid && value > 0 {
				sim.prompt_mass = value
				sim.prompt_mass_entered = true
				sim.prompt_field = .Color
				clear_prompt_input(sim)
			}
		case .Color:
			color, valid := parse_prompt_color(input)
			if valid {
				sim.prompt_color = color
				sim.prompt_field = .Vel_X
				clear_prompt_input(sim)
			}
		case .Vel_X:
			value, valid := parse_prompt_number(input)
			if valid {
				sim.prompt_velocity.x = value
				sim.prompt_field = .Vel_Y
				clear_prompt_input(sim)
			}
		case .Vel_Y:
			value, valid := parse_prompt_number(input)
			if valid {
				sim.prompt_velocity.y = value
				add_prompt_particle(sim)
			}
		}
	}

	preview_radius := sim.prompt_radius
	if preview_radius <= 0 {
		preview_radius = 10
	}
	rl.BeginMode2D(sim.camera)
	rl.DrawCircleV(sim.prompt_mouse_position, preview_radius, rl.Fade(sim.prompt_color, 0.55))
	rl.DrawCircleLinesV(sim.prompt_mouse_position, preview_radius, sim.prompt_color)
	rl.EndMode2D()

	line_height: f32 = 32
	for i in 0 ..< 5 {
		text: cstring
		is_selected := false
		switch i {
		case 0:
			is_selected = sim.prompt_field == .Radius
			text = rl.TextFormat("radius: %.2f", sim.prompt_radius)
			if is_selected do text = rl.TextFormat("radius: %s", cstring(&sim.prompt_input[0]))
		case 1:
			is_selected = sim.prompt_field == .Mass
			text = rl.TextFormat("mass: %.2f", sim.prompt_mass)
			if is_selected do text = rl.TextFormat("mass: %s", cstring(&sim.prompt_input[0]))
		case 2:
			is_selected = sim.prompt_field == .Color
			text = rl.TextFormat(
				"color: %d %d %d",
				i32(sim.prompt_color.r),
				i32(sim.prompt_color.g),
				i32(sim.prompt_color.b),
			)
			if is_selected do text = rl.TextFormat("color (RGB): %s", cstring(&sim.prompt_input[0]))
		case 3:
			is_selected = sim.prompt_field == .Vel_X
			text = rl.TextFormat("vel.x: %.2f", sim.prompt_velocity.x)
			if is_selected do text = rl.TextFormat("vel.x: %s", cstring(&sim.prompt_input[0]))
		case 4:
			is_selected = sim.prompt_field == .Vel_Y
			text = rl.TextFormat("vel.y: %.2f", sim.prompt_velocity.y)
			if is_selected do text = rl.TextFormat("vel.y: %s", cstring(&sim.prompt_input[0]))
		}
		prefix: cstring = is_selected ? "> " : "  "
		rl.DrawTextEx(
			sim.font,
			prefix,
			rl.Vector2{20, 20 + f32(i) * line_height},
			24,
			TEXT_SPACING,
			rl.WHITE,
		)
		rl.DrawTextEx(
			sim.font,
			text,
			rl.Vector2{45, 20 + f32(i) * line_height},
			24,
			TEXT_SPACING,
			rl.WHITE,
		)
	}
}

package main

import "core:os"
import "core:path/filepath"
import "core:strings"
import rl "vendor:raylib"

TEXT_SPACING :: 1
Menu_Item_Type :: enum {
	Start,
	Exit,
	Pause,
	Continue,
	Open_Save_Menu,
	Open_Load_Menu,
	Save_File,
	Load_File,
	New_Save,
	Back,
	Disabled,
}

Menu_Item :: struct {
	title:     string,
	font_size: i32,
	color:     rl.Color,
	type:      Menu_Item_Type,
	disabled:  bool,
	owns_title: bool,
}
Menu :: struct {
	title: Menu_Item,
	items: [dynamic]Menu_Item,
	index: i32,
}

SAVES_DIRECTORY :: "../saves"
SAVE_EXTENSION :: ".grav"

clear_menu_items :: proc(menu: ^Menu) {
	for item in menu.items {
		if item.owns_title {
			delete(item.title)
		}
	}
	clear(&menu.items)
	menu.index = 0
}

append_menu_spacer_and_back :: proc(menu: ^Menu) {
	append(
		&menu.items,
		Menu_Item{title = "", font_size = ITEM_SIZE, disabled = true, type = .Disabled},
	)
	append(
		&menu.items,
		Menu_Item{title = "Back", font_size = ITEM_SIZE, type = .Back},
	)
}

menu_select_first_enabled :: proc(menu: ^Menu) {
	for item, i in menu.items {
		if !item.disabled {
			menu.index = i32(i)
			return
		}
	}
}

refresh_save_menu :: proc(sim: ^Sim_State) -> bool {
	clear_menu_items(&sim.save_menu)
	mkdir_err := os.make_directory_all(SAVES_DIRECTORY)
	if mkdir_err != nil && mkdir_err != .Exist {
		sim.status_message = "Could not access the saves directory."
		return false
	}

	files, read_err := os.read_all_directory_by_path(SAVES_DIRECTORY, context.allocator)
	if read_err != nil {
		sim.status_message = "Could not read the saves directory."
		return false
	}
	defer os.file_info_slice_delete(files, context.allocator)

	for file in files {
		if file.type != .Regular || !strings.has_suffix(file.name, SAVE_EXTENSION) {
			continue
		}
		title, clone_err := strings.clone(file.name)
		if clone_err != nil {
			sim.status_message = "Could not list save files."
			clear_menu_items(&sim.save_menu)
			return false
		}
		append(
			&sim.save_menu.items,
			Menu_Item{title = title, font_size = ITEM_SIZE, type = .Save_File, owns_title = true},
		)
	}

	append(
		&sim.save_menu.items,
		Menu_Item{title = "Create new file", font_size = ITEM_SIZE, type = .New_Save},
	)
	append_menu_spacer_and_back(&sim.save_menu)
	menu_select_first_enabled(&sim.save_menu)
	sim.status_message = ""
	return true
}

refresh_load_menu :: proc(sim: ^Sim_State) -> bool {
	clear_menu_items(&sim.load_menu)
	mkdir_err := os.make_directory_all(SAVES_DIRECTORY)
	if mkdir_err != nil && mkdir_err != .Exist {
		sim.status_message = "Could not access the saves directory."
		return false
	}

	files, read_err := os.read_all_directory_by_path(SAVES_DIRECTORY, context.allocator)
	if read_err != nil {
		sim.status_message = "Could not read the saves directory."
		return false
	}
	defer os.file_info_slice_delete(files, context.allocator)

	save_count := 0
	for file in files {
		if file.type != .Regular || !strings.has_suffix(file.name, SAVE_EXTENSION) {
			continue
		}
		title, clone_err := strings.clone(file.name)
		if clone_err != nil {
			sim.status_message = "Could not list save files."
			clear_menu_items(&sim.load_menu)
			return false
		}
		append(
			&sim.load_menu.items,
			Menu_Item{title = title, font_size = ITEM_SIZE, type = .Load_File, owns_title = true},
		)
		save_count += 1
	}

	if save_count == 0 {
		append(
			&sim.load_menu.items,
			Menu_Item{
				title = "No saves are here yet",
				font_size = ITEM_SIZE,
				type = .Disabled,
				disabled = true,
			},
		)
	}
	append_menu_spacer_and_back(&sim.load_menu)
	menu_select_first_enabled(&sim.load_menu)
	sim.status_message = ""
	return true
}

menu_move_selection :: proc(menu: ^Menu, direction: i32) {
	item_count := i32(len(menu.items))
	if item_count == 0 do return
	for _ in 0 ..< item_count {
		menu.index = (menu.index + direction + item_count) % item_count
		if !menu.items[menu.index].disabled do return
	}
}

menu_save_file :: proc(sim: ^Sim_State, file_name: string) -> bool {
	path, err := filepath.join({SAVES_DIRECTORY, file_name})
	if err != nil {
		sim.status_message = "Could not create the save file path."
		return false
	}
	defer delete(path)

	if !save_particles(path, sim.particles[:]) {
		sim.status_message = "Failed to save the simulation."
		return false
	}
	sim.status_message = "Simulation saved."
	sim.state = sim.return_state
	return true
}

menu_load_file :: proc(sim: ^Sim_State, file_name: string) {
	path, err := filepath.join({SAVES_DIRECTORY, file_name})
	if err != nil {
		sim.status_message = "Could not open the save file path."
		return
	}
	defer delete(path)

	particles, ok := load_particles(path)
	if !ok {
		sim.status_message = "Failed to load this save file."
		return
	}
	delete(sim.particles)
	sim.particles = make([dynamic]Particle, len(particles))
	copy(sim.particles[:], particles)
	delete(particles)
	sim.time_stopped = true
	sim.status_message = ""
	sim.state = .Simulation
}

update_menu :: proc(menu: ^Menu, sim_state: ^Sim_State) {
	if rl.IsKeyPressed(rl.KeyboardKey.DOWN) {
		menu_move_selection(menu, 1)
	}
	if rl.IsKeyPressed(rl.KeyboardKey.UP) {
		menu_move_selection(menu, -1)
	}
	if rl.IsKeyPressed(rl.KeyboardKey.ENTER) && len(menu.items) > 0 && !menu.items[menu.index].disabled {
		selected := menu.items[menu.index]
		switch (menu.items[menu.index].type) {
		case .Start, .Continue:
			sim_state.status_message = ""
			sim_state.state = .Simulation
		case .Exit:
			os.exit(0)
		case .Pause:
			sim_state.state = .Pause
		case .Open_Save_Menu:
			sim_state.return_state = sim_state.state
			if refresh_save_menu(sim_state) do sim_state.state = .Save_Menu
		case .Open_Load_Menu:
			sim_state.return_state = sim_state.state
			if refresh_load_menu(sim_state) do sim_state.state = .Load_Menu
		case .Save_File:
			menu_save_file(sim_state, selected.title)
		case .Load_File:
			menu_load_file(sim_state, selected.title)
		case .New_Save:
			sim_state.prompt_input = {}
			sim_state.prompt_input_len = 0
			sim_state.status_message = ""
			sim_state.state = .Save_Name_Prompt
		case .Back:
			sim_state.status_message = ""
			sim_state.state = sim_state.return_state
		case .Disabled:
			{}
		}
	}
}

draw_menu :: proc(font: rl.Font, menu: ^Menu, current_state: Sim_State_Type) {

	// clear the background when in the main menu
	if current_state == .Main_Menu {
		rl.ClearBackground(rl.BLACK)
	}
	draw_color := rl.WHITE
	title_text := strings.clone_to_cstring(menu.title.title)
	title_width := rl.MeasureTextEx(font, title_text, f32(menu.title.font_size), TEXT_SPACING)
	max_text_width := title_width.x
	max_marker_width: f32 = 0
	for item in menu.items {
		item_text := strings.clone_to_cstring(item.title)
		item_width := rl.MeasureTextEx(font, item_text, f32(item.font_size), TEXT_SPACING)
		max_text_width = max(max_text_width, item_width.x)
		max_marker_width = max(
			max_marker_width,
			rl.MeasureTextEx(font, ">", f32(item.font_size), TEXT_SPACING).x,
		)
		delete(([^]u8)(item_text)[:len(item.title)+1])
	}
	marker_gap := f32(ITEM_SIZE) * 0.15
	text_x := (f32(rl.GetScreenWidth()) - max_text_width - max_marker_width - marker_gap) / 2 +
		max_marker_width + marker_gap
	title_pos := rl.Vector2 {
		text_x,
		(f32(rl.GetScreenHeight()) / 6) - (title_width.y / 2),
	}
	rl.DrawTextEx(
		font,
		title_text,
		title_pos,
		f32(menu.title.font_size),
		TEXT_SPACING,
		menu.title.color,
	)
	delete(([^]u8)(title_text)[:len(menu.title.title)+1])
	for item, i in menu.items {
		draw_color = rl.WHITE
		if item.disabled do draw_color = rl.GRAY
		item_text := strings.clone_to_cstring(item.title)
		item_y := (f32(rl.GetScreenHeight() / 2) + f32(i32(i) * item.font_size))
		item_x := text_x
		if menu.index == i32(i) && !item.disabled {
			marker_width := rl.MeasureTextEx(font, ">", f32(item.font_size), TEXT_SPACING).x
			item_offset := (marker_width + marker_gap) / 2
			item_x += item_offset
			rl.DrawTextEx(
				font,
				">",
				rl.Vector2{text_x - item_offset, item_y},
				f32(item.font_size),
				TEXT_SPACING,
				draw_color,
			)
		}
		rl.DrawTextEx(
			font,
			item_text,
			rl.Vector2{item_x, item_y},
			f32(item.font_size),
			TEXT_SPACING,
			draw_color,
		)
		delete(([^]u8)(item_text)[:len(item.title)+1])
	}
}

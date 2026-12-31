package main

import "core:os"
import "core:strings"
import rl "vendor:raylib"

SELECT_COLOR :: rl.WHITE
UNSELECT_COLOR :: rl.GRAY
TEXT_SPACING :: 1
Menu_Item_Type :: enum {
	Start,
	Exit,
	Pause,
	Continue,
}

Menu_Item :: struct {
	title:     string,
	font_size: i32,
	color:     rl.Color,
	type:      Menu_Item_Type,
}
Menu :: struct {
	title: Menu_Item,
	items: [dynamic]Menu_Item,
	index: i32,
}

update_menu :: proc(menu: ^Menu, sim_state: ^Sim_State) {
	if rl.IsKeyPressed(rl.KeyboardKey.DOWN) {
		menu.index = i32(menu.index + 1) % i32(len(menu.items))
	}
	if rl.IsKeyPressed(rl.KeyboardKey.UP) {
		menu.index = (menu.index - 1 + i32(len(menu.items))) % i32(len(menu.items))
	}
	if rl.IsKeyPressed(rl.KeyboardKey.ENTER) {
		// TODO: ADD SWITCH FOR MENU BEHAVIOR
		switch (menu.items[menu.index].type) {
		case .Start:
			fallthrough
		case .Continue:
			{
				sim_state.state = .Simulation
			}
		case .Exit:
			{
				os.exit(0)
			}
		case .Pause:
			{}
		}
	}
}

draw_menu :: proc(font: rl.Font, menu: ^Menu, current_state: Sim_State_Type) {

	// clear the background when in the main menu
	if (current_state == .Main_Menu) {
		rl.ClearBackground(rl.BLACK)
	}
	draw_color := rl.BLACK
	title_width := rl.MeasureTextEx(
		font,
		strings.clone_to_cstring(menu.title.title),
		f32(menu.title.font_size),
		TEXT_SPACING,
	)
	title_pos := rl.Vector2 {
		f32(rl.GetScreenWidth()) / 2 - (title_width.x / 2),
		(f32(rl.GetScreenHeight()) / 6) - (title_width.y / 2),
	}
	rl.DrawTextEx(
		font,
		strings.clone_to_cstring(menu.title.title),
		title_pos,
		f32(menu.title.font_size),
		TEXT_SPACING,
		menu.title.color,
	)
	for item, i in menu.items {
		if menu.index == i32(i) {
			draw_color = SELECT_COLOR
		} else {
			draw_color = UNSELECT_COLOR
		}
		item_width := rl.MeasureTextEx(
			font,
			strings.clone_to_cstring(item.title),
			f32(item.font_size),
			TEXT_SPACING,
		)
		item_x := (f32(rl.GetScreenWidth() / 2.0) - (item_width.x / 2.0))
		item_y := (f32(rl.GetScreenHeight() / 2) + f32(i32(i) * item.font_size))
		rl.DrawTextEx(
			font,
			strings.clone_to_cstring(item.title),
			rl.Vector2{item_x, item_y},
			f32(item.font_size),
			TEXT_SPACING,
			draw_color,
		)
	}
}

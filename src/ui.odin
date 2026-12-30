package main
import rl "vendor:raylib"
HUD_COLOR :: rl.DARKGREEN
HUD_X_OFFSET :: 10
HUD_Y_OFFSET :: 10
HUD_FONT_SIZE :: 24
HUD_LINE_SPACING :: HUD_FONT_SIZE + 4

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
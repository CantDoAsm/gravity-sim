package main

import rl "vendor:raylib"

// BUG: the time scale breaks the simulation when under 60

main :: proc() {
	rl.SetConfigFlags({rl.ConfigFlag.WINDOW_RESIZABLE})
	rl.InitWindow(800, 600, "const char *title")
	defer rl.CloseWindow()
	rl.MaximizeWindow()
	sim: Sim_State
	init_sim(&sim)
	defer deinit_sim(&sim)
	rl.SetExitKey(rl.KeyboardKey.KEY_NULL)
	//solar system
	//append(&particles, Particle{25, 100000, {300, 300}, {0, 0}, rl.YELLOW})
	//append(&particles, Particle{5, 10, {380, 300}, {0, 111.8}, rl.SKYBLUE})
	//append(&particles, Particle{7, 10, {150, 300}, {0, -81.65}, rl.GREEN})
	//append(&particles, Particle{9, 10, {300, 70}, {65.9, 0}, rl.RED})

	// integration test
	//append(&particles, Particle{8, 15000, {154.5, 336.46}, {14.74, 13.67}, rl.RED})
	//append(&particles, Particle{8, 15000, {445.5, 263.54}, {14.00, 13.67}, rl.GREEN})
	//append(&particle Particle{8, 15000, {300, 300}, {-29.48, -27.34}, rl.BLUE})

	for !rl.WindowShouldClose() {
		rl.BeginDrawing()
		if sim.state == .Simulation && rl.IsKeyPressed(rl.KeyboardKey.ESCAPE) {
			sim.state = .Pause
		}
		switch (sim.state) {
		case .Simulation:
			{
				simulate(&sim)
				draw_sim(&sim)
			}
		case .Main_Menu:
			{
				update_menu(&sim.menu, &sim)
				draw_menu(sim.font, &sim.menu, sim.state)
				draw_status_message(&sim)
			}

		case .Pause:
			{
				draw_sim(&sim)
				update_menu(&sim.pause_menu, &sim)
				draw_menu(sim.font, &sim.pause_menu, sim.state)
				draw_status_message(&sim)
			}
		case .Particle_Prompt:
			{
				draw_sim(&sim)
				get_particle(&sim)
			}
		case .Save_Menu:
			{
				draw_sim(&sim)
				update_menu(&sim.save_menu, &sim)
				draw_menu(sim.font, &sim.save_menu, sim.return_state)
				draw_status_message(&sim)
			}
		case .Load_Menu:
			{
				if sim.return_state == .Pause {
					draw_sim(&sim)
				} else {
					rl.ClearBackground(rl.BLACK)
				}
				update_menu(&sim.load_menu, &sim)
				draw_menu(sim.font, &sim.load_menu, sim.return_state)
				draw_status_message(&sim)
			}
		case .Save_Name_Prompt:
			{
				draw_sim(&sim)
				prompt_save_name(&sim)
			}
		}
		rl.EndDrawing()
	}
}

//The main sturct for storing state in the simulation.
package main
import rl "vendor:raylib"

TITLE_FONT_SIZE :: 80
ITEM_SIZE :: 60
FONT_PATH :: "../assets/font.ttf"
CAM_SPEED_UNIT :: 2
SIM_SPEED_UNIT :: 60
BACKGROUND_COLOR :: rl.Color{11, 16, 32, 255}
CURSOR_SIZE :: 4
CURSOR_COLOR :: rl.Color{255,255,255,240}

Sim_State_Type :: enum {
	Main_Menu,
	Simulation,
	Pause,
	Particle_Prompt,
	Save_Menu,
	Load_Menu,
	Save_Name_Prompt,
}

Particle_Prompt_Field :: enum {
	Radius,
	Mass,
	Color,
	Vel_X,
	Vel_Y,
}

Sim_State :: struct {
	state:        Sim_State_Type,
	time_stopped: bool,
	show_hud:     bool,
	particles:    [dynamic]Particle,
	font:         rl.Font,
	menu:         Menu,
	pause_menu:   Menu,
	save_menu:    Menu,
	load_menu:    Menu,
	return_state: Sim_State_Type,
	status_message: string,
	camera:       rl.Camera2D,
	camera_speed: f32,
	time_scale:   f32,
	dt:           f32,
	follow_particle: int,
	cursor:       rl.Rectangle,
	prompt_mouse_position: rl.Vector2,
	prompt_field: Particle_Prompt_Field,
	prompt_input: [65]u8,
	prompt_input_len: int,
	prompt_radius: f32,
	prompt_mass: f32,
	prompt_velocity: rl.Vector2,
	prompt_color: rl.Color,
	prompt_radius_entered: bool,
	prompt_mass_entered: bool,

}

init_sim :: proc(sim: ^Sim_State) {
	sim.state = .Main_Menu
	sim.cursor = rl.Rectangle{
		x = (f32(rl.GetScreenWidth()) - CURSOR_SIZE) / 2,
		y = (f32(rl.GetScreenHeight()) - CURSOR_SIZE) / 2,
		width = CURSOR_SIZE,
		height = CURSOR_SIZE,
	}
	sim.time_stopped = true
	sim.follow_particle = -1
	sim.show_hud = true
	sim.time_scale = 240
	sim.camera = rl.Camera2D {
		zoom     = 1,
		rotation = 0,
		offset   = 0.5,
		target   = {0, 0},
	}
	sim.camera_speed = 5

	// init particles
	//add_galaxy(&sim.particles, {300, 300}, {0, 0}, 200000, 50, 220, 300, rl.GOLD, rl.VIOLET)
	//add_galaxy(&sim.particles, {-350, 300}, {0, -56}, 5000, 18, 65, 140, rl.WHITE, rl.SKYBLUE)
	add_galaxy(&sim.particles, {950, 300}, {0, 56}, 5000, 18, 65, 140, rl.YELLOW, rl.RED)
	// set font
	sim.font = rl.LoadFont(FONT_PATH)
	// initialise the menu
	sim.menu.title = Menu_Item {
		title     = "Gravity Simulator",
		color     = rl.BLUE,
		font_size = TITLE_FONT_SIZE,
	}
	sim.menu.index = 0
	append(
		&sim.menu.items,
		Menu_Item {
			type = .Start,
			title = "Begin Simulation",
			color = rl.BLACK,
			font_size = ITEM_SIZE,
		},
	)
	append(
		&sim.menu.items,
		Menu_Item{
			type = .Open_Load_Menu,
			title = "Load from save",
			color = rl.BLACK,
			font_size = ITEM_SIZE,
		},
	)
	append(
		&sim.menu.items,
		Menu_Item{type = .Exit, title = "Exit", color = rl.BLACK, font_size = ITEM_SIZE},
	)
	// initalise pause menu
	sim.pause_menu.index = 0
	sim.pause_menu.title = Menu_Item {
		title     = "Paused",
		color     = rl.SKYBLUE,
		font_size = TITLE_FONT_SIZE,
	}
	append(
		&sim.pause_menu.items,
		Menu_Item{type = .Continue, title = "Continue", color = rl.BLACK, font_size = ITEM_SIZE},
	)
	append(
		&sim.pause_menu.items,
		Menu_Item{
			type = .Open_Save_Menu,
			title = "Save simulation",
			color = rl.BLACK,
			font_size = ITEM_SIZE,
		},
	)
	append(
		&sim.pause_menu.items,
		Menu_Item{type = .Exit, title = "Exit", color = rl.BLACK, font_size = ITEM_SIZE},
	)
	sim.save_menu.title = Menu_Item{title = "Save Simulation", color = rl.SKYBLUE, font_size = TITLE_FONT_SIZE}
	sim.load_menu.title = Menu_Item{title = "Load from Save", color = rl.BLUE, font_size = TITLE_FONT_SIZE}
}
deinit_sim :: proc(sim: ^Sim_State) {
	clear_menu_items(&sim.save_menu)
	clear_menu_items(&sim.load_menu)
	delete(sim.menu.items)
	delete(sim.pause_menu.items)
	delete(sim.save_menu.items)
	delete(sim.load_menu.items)
	rl.UnloadFont(sim.font)
	delete(sim.particles)
}

draw_sim :: proc(sim: ^Sim_State) {
	sim.cursor.x = (f32(rl.GetScreenWidth()) - sim.cursor.width) / 2
	sim.cursor.y = (f32(rl.GetScreenHeight()) - sim.cursor.height) / 2
	rl.ClearBackground(BACKGROUND_COLOR)
	draw_hud(sim)
	rl.BeginMode2D(sim.camera)
	draw_particles(sim.particles)
	rl.EndMode2D()
	if sim.follow_particle < 0 {
		rl.DrawRectangleRec(sim.cursor, CURSOR_COLOR)
	}
}
update_time_scale :: proc(time_scale: ^f32) {
	if rl.IsKeyPressed(rl.KeyboardKey.Q) {
		time_scale^ += SIM_SPEED_UNIT
	}
	if rl.IsKeyPressed(rl.KeyboardKey.W) && time_scale^ > 60.0 {
		time_scale^ -= SIM_SPEED_UNIT
	}
	if (time_scale^ == 0) {
		time_scale^ = 1
	}
}

update_camera_speed :: proc(camear_speed: ^f32) {
	if rl.IsKeyPressed(rl.KeyboardKey.Z) {
		camear_speed^ += CAM_SPEED_UNIT
	}
	if rl.IsKeyPressed(rl.KeyboardKey.X) && camear_speed^ != CAM_SPEED_UNIT {
		camear_speed^ -= CAM_SPEED_UNIT
	}
}

simulate :: proc(simulation: ^Sim_State) {
	if rl.IsKeyPressed(rl.KeyboardKey.F) {
		if simulation.follow_particle >= 0 {
			simulation.follow_particle = -1
		} else {
			cursor_screen := rl.Vector2{
				f32(rl.GetScreenWidth()) / 2,
				f32(rl.GetScreenHeight()) / 2,
			}
			cursor_world := rl.GetScreenToWorld2D(cursor_screen, simulation.camera)
			for particle, i in simulation.particles {
				if rl.CheckCollisionPointCircle(cursor_world, particle.pos, particle.radius) {
					simulation.follow_particle = i
					break
				}
			}
		}
	}
	if rl.IsKeyPressed(rl.KeyboardKey.SPACE) {
		simulation.time_stopped = !simulation.time_stopped
	}
	if rl.IsKeyPressed(rl.KeyboardKey.F3) {
		simulation.show_hud = !simulation.show_hud
	}
	if rl.IsMouseButtonPressed(rl.MouseButton.LEFT) {
		simulation.prompt_mouse_position = rl.GetScreenToWorld2D(
			rl.GetMousePosition(),
			simulation.camera,
		)
		simulation.prompt_field = .Radius
		simulation.prompt_input = {}
		simulation.prompt_input_len = 0
		simulation.prompt_radius = 0
		simulation.prompt_mass = 0
		simulation.prompt_velocity = {}
		simulation.prompt_color = rl.GRAY
		simulation.prompt_radius_entered = false
		simulation.prompt_mass_entered = false
		simulation.state = .Particle_Prompt
	}
	update_time_scale(&simulation.time_scale)
	update_camera_speed(&simulation.camera_speed)
	simulation.dt = (simulation.time_stopped) ? 0 : 1.0 / simulation.time_scale
	update_particles(&simulation.particles, simulation.dt)
	if simulation.follow_particle >= 0 && simulation.follow_particle < len(simulation.particles) {
		particle := simulation.particles[simulation.follow_particle]
		update_camera_particle(&simulation.camera, particle.pos, particle.radius, rl.GetFrameTime())
	} else {
		simulation.follow_particle = -1
	}
	update_camera_kb(&simulation.camera, simulation.camera_speed, simulation.follow_particle < 0)
}

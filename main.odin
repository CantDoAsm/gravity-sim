package main

import rl "vendor:raylib"
main :: proc() {
	rl.SetConfigFlags({rl.ConfigFlag.WINDOW_RESIZABLE})
	rl.InitWindow(800, 600, "const char *title")
	defer rl.CloseWindow()
	rl.MaximizeWindow()
	particles: [dynamic]Particle
	defer delete(particles)
	//solar system
	//append(&particles, Particle{25, 100000, {300, 300}, {0, 0}, rl.YELLOW})
	//append(&particles, Particle{5, 10, {380, 300}, {0, 111.8}, rl.SKYBLUE})
	//append(&particles, Particle{7, 10, {150, 300}, {0, -81.65}, rl.GREEN})
	//append(&particles, Particle{9, 10, {300, 70}, {65.9, 0}, rl.RED})

	// integration test
	append(&particles, Particle{8, 15000, {154.5, 336.46}, {14.74, 13.67}, rl.RED})
	append(&particles, Particle{8, 15000, {445.5, 263.54}, {14.00, 13.67}, rl.GREEN})
	append(&particles, Particle{8, 15000, {300, 300}, {-29.48, -27.34}, rl.BLUE})
	camera: rl.Camera2D = {
		zoom     = 1,
		rotation = 0,
		offset   = 0.5,
		target   = {0, 0},
	}
	for !rl.WindowShouldClose() {

		dt: f32 = 1.0 / 120.0 // not using the actual delta time
		update_particles(&particles, dt)
		update_camera(&camera)
		rl.ClearBackground(rl.BLACK)
		rl.BeginMode2D(camera)
		draw_particles(particles)
		rl.EndMode2D()
		rl.EndDrawing()
	}
}

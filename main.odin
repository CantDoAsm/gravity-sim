package main

import "core:math"
import rl "vendor:raylib"

add_galaxy :: proc(
	particles: ^[dynamic]Particle,
	center, drift: rl.Vector2,
	core_mass, inner, outer: f32,
	stars: int,
	core_color, arm_color: rl.Color,
) {
	append(particles, Particle{inner * 0.4, core_mass, center, drift, {}, core_color})

	for i in 0 ..< stars {
		t := f32(i) / f32(stars) // 0 at the inner edge, near 1 at the outer
		r := inner + (outer - inner) * t
		jitter := f32(i % 11 - 5) * 0.09
		th := f32(i % 2) * math.PI - 3 * t + jitter // two spiral arms
		dir := rl.Vector2{math.cos(th), math.sin(th)}
		vel := drift + rl.Vector2{-dir.y, dir.x} * math.sqrt(G * core_mass / r)
		color := rl.ColorLerp(core_color, arm_color, min(t * 2, 1))
		append(particles, Particle{1.5, 1, center + dir * r, vel, {}, color})
	}
}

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
	//append(&particles, Particle{8, 15000, {154.5, 336.46}, {14.74, 13.67}, rl.RED})
	//append(&particles, Particle{8, 15000, {445.5, 263.54}, {14.00, 13.67}, rl.GREEN})
	//a app appppend(&particle]s[],] [Particle]{[8, 150]00[], {300, 300}, {-29.48, -27.34}, rl.BLUE})
	// Galaxy clash
	add_galaxy(&particles, {300, 300}, {0, 0}, 200000, 50, 220, 300, rl.GOLD, rl.VIOLET)
	add_galaxy(&particles, {-350, 300}, {0, -56}, 5000, 18, 65, 140, rl.WHITE, rl.SKYBLUE)
	add_galaxy(&particles, {950, 300}, {0, 56}, 5000, 18, 65, 140, rl.YELLOW, rl.RED)
	camera: rl.Camera2D = {
		zoom     = 1,
		rotation = 0,
		offset   = 0.5,
		target   = {0, 0},
	}
	for !rl.WindowShouldClose() {
		dt: f32
		if rl.IsKeyDown(rl.KeyboardKey.SPACE) {
			dt = 1.0 / 120
		}
		update_particles(&particles, dt)
		update_camera(&camera)
		rl.ClearBackground(rl.BLACK)
		rl.BeginMode2D(camera)
		draw_particles(particles)
		rl.EndMode2D()
		rl.EndDrawing()
	}
}

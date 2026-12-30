package main
import "core:math"
import rl "vendor:raylib"
// ported from a C project
update_camera_particle :: proc(cam: ^rl.Camera2D, target: rl.Vector2, radius: f32, dt: f32) {
	target_pos: rl.Vector2 = {target.x + radius / 2, target.y + radius / 2}
	cam_speed: f32 = 8
	dx := target_pos.x - cam.target.x
	dy := target_pos.y - cam.target.y
	lerp_factor := 1.0 - math.exp_f32(-cam_speed * dt)
	cam.target.y += dy * lerp_factor
	cam.target.x += dx * lerp_factor
	cam.target.x = math.floor_f32(cam.target.x * cam.zoom) / cam.zoom
	cam.target.y = math.floor_f32(cam.target.y * cam.zoom) / cam.zoom
	cam.offset.x = f32(rl.GetScreenWidth()) / 2
	cam.offset.y = f32(rl.GetScreenHeight()) / 2

}

update_camera_kb :: proc(camera: ^rl.Camera2D, speed: f32) {
	if rl.IsKeyDown(rl.KeyboardKey.LEFT) do camera.target.x -= speed
	if rl.IsKeyDown(rl.KeyboardKey.RIGHT) do camera.target.x += speed
	if rl.IsKeyDown(rl.KeyboardKey.UP) do camera.target.y -= speed
	if rl.IsKeyDown(rl.KeyboardKey.DOWN) do camera.target.y += speed
	if rl.IsKeyPressed(rl.KeyboardKey.A) do camera.zoom += 0.2
	if rl.IsKeyPressed(rl.KeyboardKey.S) do camera.zoom -= 0.2
}
update_camera :: proc {
	update_camera_kb,
	update_camera_particle,
}

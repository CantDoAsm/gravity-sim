package main
import rl "vendor:raylib"

Particle :: struct {
	radius:    f32,
	mass:      f32,
	using pos: rl.Vector2,
	vel:       rl.Vector2,
	color:     rl.Color,
}
update_particles :: proc(particles: ^[dynamic]Particle, dt: f32) {
	merge_collisions(particles)

	accelerations := compute_accelerations(particles[:])
	defer delete(accelerations)

	integrate_particles(particles[:], accelerations, dt)
}
draw_particle :: proc(p: Particle) {
	rl.DrawCircle(i32(p.x), i32(p.y), p.radius, p.color)
}

update_particle :: proc(p: ^Particle, accel: rl.Vector2, dt: f32) {
	p.vel += accel * dt
	p.pos += p.vel * dt
}


draw_particles :: proc(particles: [dynamic]Particle) {
	for i in 0 ..< len(particles) {
		draw_particle(particles[i])
	}
}

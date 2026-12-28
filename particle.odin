package main
import rl "vendor:raylib"

TRAIL_LEN :: 60

Trail :: struct {
	points: [TRAIL_LEN]rl.Vector2,
	head:   i32,
	count:  i32,
}

Particle :: struct {
	radius:    f32,
	mass:      f32,
	using pos: rl.Vector2,
	vel:       rl.Vector2,
	trail:     Trail,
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
	p.trail.points[p.trail.head] = p.pos
	p.trail.head = (p.trail.head + 1) % TRAIL_LEN
	p.trail.count = min(p.trail.count + 1, TRAIL_LEN)
}

draw_trail :: proc(p: Particle) {
	start := (p.trail.head - p.trail.count + TRAIL_LEN) % TRAIL_LEN
	for k in 1 ..< p.trail.count {
		a := p.trail.points[(start + k - 1) % TRAIL_LEN]
		b := p.trail.points[(start + k) % TRAIL_LEN]
		t := f32(k) / f32(p.trail.count) // 0 at the old end, near 1 at the particle
		rl.DrawLineEx(a, b, p.radius * t, rl.Fade(p.color, t))
	}
}

draw_particles :: proc(particles: [dynamic]Particle) {
	for p in particles do draw_trail(p)
	for p in particles do draw_particle(p)
}

package main

import "core:math"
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

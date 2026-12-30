package main
import "core:math"
import rl "vendor:raylib"

G :: 10.0 //gravitational constant

calc_acc :: proc(p1, p2: Particle) -> rl.Vector2 {
	// distance
	dx := p2.x - p1.x
	dy := p2.y - p1.y
	r_sq := dx * dx + dy * dy
	if (r_sq < 0.001) {
		return {}
	}
	dist := math.sqrt(r_sq)
	// direction
	dir := rl.Vector2{dx / dist, dy / dist}

	// acc magnitude.
	accel := G * p2.mass / r_sq

	return dir * accel
}
resolve_collision :: proc(p1: Particle, p2: Particle) -> Particle {
	mass := p1.mass + p2.mass
	pos := (p1.pos * p1.mass + p2.pos * p2.mass) / mass
	vel := (p1.vel * p1.mass + p2.vel * p2.mass) / mass
	radius := math.sqrt_f32(p1.radius * p1.radius + p2.radius * p2.radius)
	trail := p1.mass >= p2.mass ? p1.trail : p2.trail
	color := rl.ColorLerp(p1.color, p2.color, p2.mass / mass)

	return Particle{radius, mass, pos, vel, trail, color}
}

merge_collisions :: proc(particles: ^[dynamic]Particle) {
	for i := 0; i < len(particles); i += 1 {
		for j := i + 1; j < len(particles); {
			a, b := particles[i], particles[j]
			if rl.CheckCollisionCircles(a.pos, a.radius, b.pos, b.radius) {
				particles[i] = resolve_collision(a, b)
				unordered_remove(particles, j) // j > i, so slot 'i' stays put
				j = i + 1 // particle i grew and moved, so recheck
			} else {
				j += 1
			}
		}
	}
}

compute_accelerations :: proc(particles: []Particle) -> []rl.Vector2 {
	accelerations := make([]rl.Vector2, len(particles))
	for p1, i in particles {
		for p2, j in particles {
			if i != j do accelerations[i] += calc_acc(p1, p2)
		}
	}
	return accelerations // caller deletes
}

integrate_particles :: proc(particles: []Particle, accelerations: []rl.Vector2, dt: f32) {
	for &p, i in particles {
		update_particle(&p, accelerations[i], dt)
	}
}

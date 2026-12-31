package main

import "core:mem"
import "core:os"
import "core:slice"
import rl "vendor:raylib"

Particle_Record :: struct {
	radius: f32,
	mass:   f32,
	pos:    rl.Vector2,
	vel:    rl.Vector2,
	color:  rl.Color,
}

Header :: struct {
	magic:   [4]u8,
	version: u32,
	count:   u64,
}

MAGIC   :: [4]u8{'G', 'R', 'A', 'V'}
VERSION :: 1

save_particles :: proc(path: string, particles: []Particle) -> bool {
	header := Header{MAGIC, VERSION, u64(len(particles))}

	buf: [dynamic]u8
	defer delete(buf)
	append(&buf, ..mem.ptr_to_bytes(&header))

	for p in particles {
		record := Particle_Record{p.radius, p.mass, p.pos, p.vel, p.color}
		append(&buf, ..mem.ptr_to_bytes(&record))
	}

	return os.write_entire_file(path, buf[:]) == nil
}

load_particles :: proc(path: string) -> (particles: []Particle, ok: bool) {
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil do return
	defer delete(data)

	if len(data) < size_of(Header) do return
	header: Header
	mem.copy(&header, raw_data(data), size_of(Header))
	if header.magic != MAGIC || header.version != VERSION do return

	body := data[size_of(Header):]
	if len(body) % size_of(Particle_Record) != 0 do return
	if u64(len(body) / size_of(Particle_Record)) != header.count do return

	records := slice.reinterpret([]Particle_Record, body)
	particles = make([]Particle, len(records))

	for r, i in records {
		particles[i] = Particle{
			radius = r.radius,
			mass   = r.mass,
			pos    = r.pos,
			vel    = r.vel,
			color  = r.color,
		}
	}

	return particles, true
}
extends RefCounted
## What flies off the Church when it burns and breaks: splinters, puffs, spears of
## light and feathers. Drawn in twelve positions a second like everything else.

const MOST := 190
const GRAVITY := 14.0


class Bit extends RefCounted:
	var key := ""
	var at := Vector3.ZERO
	var vel := Vector3.ZERO
	var t := 0.0
	var life := 1.0
	var size := 1.0
	var spin := 0.0
	var turn := 0.0
	var fall := 1.0
	var flat := false
	var long := 0.0


var all: Array[Bit] = []


func toss(key: String, at: Vector3, vel: Vector3, life: float, size: float, spin: float, fall := -1.0) -> Bit:
	if DisplayServer.get_name() == "headless" or all.size() >= (MOST if Settings.effects_level > 0 else 42):
		return null
	var b := Bit.new()
	b.key = key
	b.at = at
	b.vel = vel
	b.life = life
	b.size = size
	b.spin = spin
	b.turn = randf() * TAU
	b.flat = key.begins_with("puff")
	b.fall = fall if fall >= 0.0 else 0.0 if b.flat else 1.0
	all.append(b)
	return b


func spear(at: Vector3, angle: float, length: float, life: float) -> void:
	var b := toss("spear", at, Vector3.ZERO, life, 1.0, 0.0, 0.0)
	if b:
		b.turn = angle
		b.long = length


func step(delta: float) -> void:
	for i in range(all.size() - 1, -1, -1):
		var b := all[i]
		b.t += delta
		if b.t >= b.life:
			all[i] = all[-1]
			all.pop_back()
			continue
		b.vel.y -= GRAVITY * b.fall * delta
		b.at += b.vel * delta
		if b.at.y < 0.08 and b.fall > 0.0:
			b.at.y = 0.08
			b.vel = Vector3.ZERO
			b.spin = 0.0


func draw(cast: Node) -> void:
	for b in all:
		var t := floorf(b.t * 12.0) / 12.0
		if b.long > 0.0:
			var open := clampf(b.t / b.life, 0.0, 1.0)
			var from := b.long * open * open * 0.9
			cast.place(b.key, Transform3D(Basis(Vector3.UP, -b.turn + PI * 0.5) * Basis.from_scale(Vector3(3.2 * (1.0 - open) + 0.4, 1, maxf(0.1, b.long - from))), b.at + Vector3(cos(b.turn), 0, sin(b.turn)) * from))
		elif b.flat:
			var grow := 0.6 + 0.6 * t / b.life
			if t > b.life * 0.7:
				grow *= 0.55
			cast.place(b.key, Transform3D(Basis(Vector3.RIGHT, 0.45) * Basis(Vector3.UP, b.turn + floorf(t * 6.0) * 0.5) * Basis.from_scale(Vector3.ONE * b.size * grow), b.at))
		elif b.key == "feather":
			# It comes down rocking, flat to the page.
			cast.place(b.key, Transform3D(Basis(Vector3.RIGHT, -1.08) * Basis(Vector3.BACK, b.turn + 0.7 * sin(t * 3.0 + b.turn)) * Basis.from_scale(Vector3(b.size * (0.5 + 0.5 * absf(sin(t * 2.0 + b.turn))), b.size, 1.0)), b.at))
		else:
			cast.place(b.key, Transform3D(Basis(Vector3(0.6, 0.3, 0.74).normalized(), b.turn + t * b.spin) * Basis.from_scale(Vector3.ONE * b.size), b.at))

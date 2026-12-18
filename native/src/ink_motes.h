#pragma once

#include <vector>
#include <godot_cpp/classes/multi_mesh.hpp>
#include <godot_cpp/classes/ref_counted.hpp>

namespace godot {

// The particles of one pool (scripts/vfx/vfx_particles.gd): stepped, written
// and uploaded together instead of one call to the renderer for each.
class InkMotes : public RefCounted {
	GDCLASS(InkMotes, RefCounted)

	struct Mote {
		Vector3 pos, vel, shape;
		float floor, age, life, grav, drag, seed;
		uint8_t curve;
		Color color;
		Basis basis;
	};

	Ref<MultiMesh> mesh;
	std::vector<Mote> motes;
	std::vector<double> frac;
	std::vector<float> shadow;
	PackedFloat32Array data;
	int limit = 0;
	int n = 0;
	int shown = -1;
	bool oriented = false;
	bool changed = false;

	static bool step(Mote &m, double dt);
	void write(int i);

protected:
	static void _bind_methods();

public:
	void setup(const Ref<MultiMesh> &target, bool is_oriented);
	void emit(const Vector3 &pos, const Vector3 &vel, const Vector3 &shape, double life, int curve,
			const Color &color, double grav = 0, double drag = 0, const Vector3 &axis = Vector3(),
			double floor_y = -INFINITY, double pre = 0);
	void emit_bite(const Vector3 &pos, const Vector3 &away, double scale, bool is_lead,
			const Vector3 &cam_up, double ground_y, double lift_alpha, double fleck_scale, bool full);
	void emit_dust_ring(const Vector3 &pos, int count, double r0, double speed, double size_y,
			double life, double ground_y, double lift_alpha, double fleck_scale);
	void update(double dt);
	// Uploads what changed. Called once before each drawn frame.
	void flush();
	void clear();
	int get_n() const { return n; }
	int get_limit() const { return limit; }
	void set_limit(int value) { limit = value; }
};

} // namespace godot

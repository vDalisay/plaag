#pragma once

#include <vector>
#include <godot_cpp/classes/multi_mesh.hpp>
#include <godot_cpp/classes/ref_counted.hpp>

namespace godot {

// One layer of printed area marks (scripts/vfx/vfx_areas.gd): ages them, culls
// and thins them as before, and sends the batch once a frame when it changed.
class AreaSheet : public RefCounted {
	GDCLASS(AreaSheet, RefCounted)

	struct Mark {
		int kind;
		Vector3 at;
		float yaw, radius, half, age, life, seed;
		Color ink;
		uint8_t thin;
	};

	Ref<MultiMesh> mesh;
	std::vector<Mark> marks;
	PackedFloat32Array data;
	int cap = 0, limit = 0, n = 0, shown = 0;
	bool changed = false;
	bool endless = false;
	int64_t surge_tick = -10;
	Vector3 surge_at;
	double surge_reach = 0.0, surge_open = 0.0, surge_clock = 0.0, last_pop = -1e30;
	static AreaSheet *live_surge;

	void write(int i, int kind, const Vector3 &at, double yaw, double radius, double half, double t,
			double seed, const Color &ink, double print_radius);

protected:
	static void _bind_methods();

public:
	~AreaSheet();
	void setup(const Ref<MultiMesh> &target);
	void hold_surge(const Vector3 &at, double reach, double opening);
	void surge_hit(const Vector3 &at);
	static void notify_surge_hit(const Vector3 &at);
	void set_surge_clock(double clock) { surge_clock = clock; }
	bool surge_active() const;
	double surge_radius(double dt) const;
	Vector3 get_surge_at() const { return surge_at; }
	static double solid_ink(int kind, double radius, double half);
	// Joins a fresh mark of the kind: -1. Else how many it would lie over.
	int join(int kind, const Vector3 &pos, double radius, double life, bool lasts);
	void print(int kind, const Vector3 &at, double yaw, double radius, double half, double age, double life,
			double seed, const Color &ink, int thin);
	// Returns the solid ink it added to `spent`.
	double run(double dt, const Rect2 &view, double spent, double most, bool cull, int held);
	void put(int kind, const Vector3 &at, double yaw, double radius, double half, double t, double seed,
			const Color &ink, double print_radius);
	void begin() { shown = 0; }
	void flush();
	int get_n() const { return n; }
	int get_shown() const { return shown; }
	int get_cap() const { return cap; }
	void set_limit(int value);
	void set_endless(bool value) { endless = value; }
};

} // namespace godot

#pragma once

#include <cstdint>
#include <godot_cpp/classes/camera3d.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>
#include <godot_cpp/variant/rid.hpp>
#include <godot_cpp/variant/vector2.hpp>
#include <godot_cpp/variant/vector3.hpp>

namespace godot {

// Native ring buffer and batched glyph submitter for WorldOverlay's damage numbers.
// Avoids GDScript per-hit dispatch, Hit object allocation, and 128-entry GDScript draw loops.
class ImpactRing : public RefCounted {
	GDCLASS(ImpactRing, RefCounted)

	static constexpr int MAX_HITS = 128;
	static constexpr double NUMBER_TIME = 0.6;
	static constexpr double CELL = 48.0;
	static constexpr double ATLAS_W = 12.0 * CELL;
	static constexpr double ATLAS_H = 3.0 * CELL;

	struct Hit {
		Vector3 world;
		double amount = 0.0;
		double started = 0.0;
		int row = 0;
		int lane = 0;
		bool swipe = false;
		uint8_t len = 0;
		char text[16] = {};
	};

	Hit hits[MAX_HITS];
	int first = 0;
	int count = 0;
	double clock = 0.0;
	bool changed = false;
	bool numbers_on = true;
	uint64_t settings_id = 0;

	PackedVector2Array points;
	PackedVector2Array uvs;
	PackedInt32Array indices;
	int previous = 0;

	void reserve(int glyphs);
	void refresh_settings();

protected:
	static void _bind_methods();

public:
	ImpactRing();
	void configure(Object *settings);
	void advance(double delta);
	bool add_impact(const Vector3 &world, double amount, bool swipe, bool resisted, bool colony_hit);
	void draw(Camera3D *cam, Vector2 view_size, Vector2 focus, double rise, bool calm, const RID &canvas_item, const RID &texture);
	int get_count() const { return count; }
	int get_first() const { return first; }
	Array snapshot() const;
	bool consume_changed() {
		const bool was = changed;
		changed = false;
		return was;
	}
	bool is_numbers_on() const { return numbers_on; }
};

} // namespace godot

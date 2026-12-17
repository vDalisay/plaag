// Ring of plague stains beneath fallen Crowd members: O(1) cell lookup and
// direct MultiMesh transform updates with zero GDScript dictionary/array churn.
#pragma once

#include <godot_cpp/classes/multi_mesh.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/templates/hash_map.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/rid.hpp>
#include <godot_cpp/variant/vector2i.hpp>
#include <godot_cpp/variant/vector3.hpp>

#include <vector>

namespace godot {

class StreetStains : public RefCounted {
	GDCLASS(StreetStains, RefCounted)

	struct Entry {
		int pool = 0;
		int slot = 0;
		double size = 0.0;
		double turn = 0.0;
		Vector3 place;
	};

	std::vector<Ref<MultiMesh>> pools;
	std::vector<RID> rids;
	std::vector<int> next_slot;
	std::vector<int> vis_count;
	std::vector<int> pool_cap;
	HashMap<Vector2i, Entry> lies;
	std::vector<Vector2i> cell_of;
	std::vector<uint8_t> has_cell;
	int stride = 0;
	double cell_size = 0.75;
	double most_size = 1.7;

protected:
	static void _bind_methods();

public:
	void setup(const Array &meshes, int total_slots, double cell, double most);
	void add(Vector3 at, double seed_value, double size = 1.0);
	void clear();
};

} // namespace godot

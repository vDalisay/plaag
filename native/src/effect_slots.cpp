#include "effect_slots.h"

#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void EffectSlots::_bind_methods() {
	ClassDB::bind_static_method("EffectSlots", D_METHOD("oldest", "ages", "lives", "count"), &EffectSlots::oldest);
}

int EffectSlots::oldest(const PackedFloat32Array &ages, const PackedFloat32Array &lives, int count) {
	ERR_FAIL_COND_V(count < 1 || count > ages.size() || count > lives.size(), 0);
	const float *age = ages.ptr();
	const float *life = lives.ptr();
	int oldest = 0;
	double most = -1.0;
	for (int i = 0; i < count; ++i) {
		const double elapsed = double(age[i]) / life[i];
		if (elapsed > most) {
			oldest = i;
			most = elapsed;
		}
	}
	return oldest;
}

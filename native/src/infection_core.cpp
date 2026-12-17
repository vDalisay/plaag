#include "infection_core.h"

#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void InfectionCore::_bind_methods() {
#define BIND_EXPORT_FIELD(type, variant, name, initial) \
	ClassDB::bind_method(D_METHOD("get_" #name), &InfectionCore::get_##name); \
	ClassDB::bind_method(D_METHOD("set_" #name, #name), &InfectionCore::set_##name); \
	ADD_PROPERTY(PropertyInfo(Variant::variant, #name), "set_" #name, "get_" #name);
	INFECTION_EXPORT_FIELDS(BIND_EXPORT_FIELD)
#undef BIND_EXPORT_FIELD

#define BIND_RUNTIME_FIELD(type, variant, name, initial) \
	ClassDB::bind_method(D_METHOD("get_" #name), &InfectionCore::get_##name); \
	ClassDB::bind_method(D_METHOD("set_" #name, #name), &InfectionCore::set_##name); \
	ADD_PROPERTY(PropertyInfo(Variant::variant, #name, PROPERTY_HINT_NONE, "", PROPERTY_USAGE_NO_EDITOR), "set_" #name, "get_" #name);
	INFECTION_RUNTIME_FIELDS(BIND_RUNTIME_FIELD)
#undef BIND_RUNTIME_FIELD

	ClassDB::bind_method(D_METHOD("get_batch"), &InfectionCore::get_batch);
	ClassDB::bind_method(D_METHOD("set_batch", "batch"), &InfectionCore::set_batch);
	ADD_PROPERTY(PropertyInfo(Variant::OBJECT, "batch", PROPERTY_HINT_RESOURCE_TYPE, "CrowdInfectionSim", PROPERTY_USAGE_NO_EDITOR), "set_batch", "get_batch");
}

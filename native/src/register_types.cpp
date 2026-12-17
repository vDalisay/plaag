// Entry point of the plaag_native GDExtension (see bin/plaag_native.gdextension).
#include "register_types.h"
#include "window_cut.h"

#include <gdextension_interface.h>

#include <godot_cpp/core/defs.hpp>
#include <godot_cpp/godot.hpp>

#include "colony_sim.h"
#include "nav_field_ops.h"
#include "area_sheet.h"
#include "effect_slots.h"
#include "ink_motes.h"
#include "town_targets.h"
#include "street_strikes.h"
#include "crowd_infection_sim.h"
#include "street_copies.h"
#include "street_walk.h"
#include "street_death_queue.h"
#include "street_pose_buffer.h"
#include "prey_walker.h"
#include "street_body.h"
#include "street_heap.h"
#include "blight_field.h"
#include "impact_ring.h"
#include "infection_core.h"
#include "street_stains.h"

using namespace godot;

void initialize_plaag_native(ModuleInitializationLevel p_level) {
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
		return;
	}
	GDREGISTER_CLASS(WindowCut);
	GDREGISTER_CLASS(NavFieldOps);
	GDREGISTER_CLASS(ColonySim);
	GDREGISTER_CLASS(AreaSheet);
	GDREGISTER_CLASS(EffectSlots);
	GDREGISTER_CLASS(InkMotes);
	GDREGISTER_CLASS(StreetStrikes);
	GDREGISTER_CLASS(TownTargets);
	GDREGISTER_CLASS(CrowdInfectionSim);
	GDREGISTER_CLASS(StreetCopies);
	GDREGISTER_CLASS(StreetBand);
	GDREGISTER_CLASS(StreetMeal);
	GDREGISTER_CLASS(StreetWalker);
	GDREGISTER_CLASS(StreetFalls);
	GDREGISTER_CLASS(StreetDeathQueue);
	GDREGISTER_CLASS(StreetHeap);
	GDREGISTER_CLASS(StreetWalk);
	GDREGISTER_CLASS(StreetPoseBuffer);
	GDREGISTER_CLASS(PreyWalker);
	GDREGISTER_CLASS(StreetBody);
	GDREGISTER_CLASS(BlightField);
	GDREGISTER_CLASS(ImpactRing);
	GDREGISTER_CLASS(InfectionCore);
	GDREGISTER_CLASS(StreetStains);
}

void uninitialize_plaag_native(ModuleInitializationLevel p_level) {
	if (p_level == MODULE_INITIALIZATION_LEVEL_SCENE) WindowCut::apply(0);
}

extern "C" {
GDExtensionBool GDE_EXPORT plaag_native_init(GDExtensionInterfaceGetProcAddress p_get_proc_address,
		GDExtensionClassLibraryPtr p_library, GDExtensionInitialization *r_initialization) {
	GDExtensionBinding::InitObject init_obj(p_get_proc_address, p_library, r_initialization);
	init_obj.register_initializer(initialize_plaag_native);
	init_obj.register_terminator(uninitialize_plaag_native);
	init_obj.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
	return init_obj.init();
}
}

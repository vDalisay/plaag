#include "street_walk.h"
#include "street_death_queue.h"

#include <algorithm>
#include <cmath>
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void StreetBand::_bind_methods() {
	ClassDB::bind_method(D_METHOD("get_dead"), &StreetBand::get_dead);
	ClassDB::bind_method(D_METHOD("set_dead", "v"), &StreetBand::set_dead);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "dead"), "set_dead", "get_dead");
	ClassDB::bind_method(D_METHOD("get_living"), &StreetBand::get_living);
	ClassDB::bind_method(D_METHOD("set_living", "v"), &StreetBand::set_living);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "living"), "set_living", "get_living");
	ClassDB::bind_method(D_METHOD("get_price"), &StreetBand::get_price);
	ClassDB::bind_method(D_METHOD("set_price", "v"), &StreetBand::set_price);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "price"), "set_price", "get_price");
	ClassDB::bind_method(D_METHOD("get_cordon_active"), &StreetBand::get_cordon_active);
	ClassDB::bind_method(D_METHOD("set_cordon_active", "v"), &StreetBand::set_cordon_active);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "cordon_active"), "set_cordon_active", "get_cordon_active");
	ClassDB::bind_method(D_METHOD("get_alive_count"), &StreetBand::get_alive_count);
	ClassDB::bind_method(D_METHOD("set_alive_count", "v"), &StreetBand::set_alive_count);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "alive_count"), "set_alive_count", "get_alive_count");
	ClassDB::bind_method(D_METHOD("get_tier"), &StreetBand::get_tier);
	ClassDB::bind_method(D_METHOD("set_tier", "v"), &StreetBand::set_tier);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "tier"), "set_tier", "get_tier");
	ClassDB::bind_method(D_METHOD("get_bitten"), &StreetBand::get_bitten);
	ClassDB::bind_method(D_METHOD("set_bitten", "v"), &StreetBand::set_bitten);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "bitten"), "set_bitten", "get_bitten");
	ClassDB::bind_method(D_METHOD("get_middle"), &StreetBand::get_middle);
	ClassDB::bind_method(D_METHOD("set_middle", "v"), &StreetBand::set_middle);
	ADD_PROPERTY(PropertyInfo(Variant::VECTOR3, "middle"), "set_middle", "get_middle");
	ClassDB::bind_method(D_METHOD("get_contact_reach"), &StreetBand::get_contact_reach);
	ClassDB::bind_method(D_METHOD("set_contact_reach", "v"), &StreetBand::set_contact_reach);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "contact_reach"), "set_contact_reach", "get_contact_reach");
	ClassDB::bind_method(D_METHOD("get_blows"), &StreetBand::get_blows);
	ClassDB::bind_method(D_METHOD("set_blows", "v"), &StreetBand::set_blows);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "blows"), "set_blows", "get_blows");
	ClassDB::bind_method(D_METHOD("get_hue_and_cry"), &StreetBand::get_hue_and_cry);
	ClassDB::bind_method(D_METHOD("set_hue_and_cry", "v"), &StreetBand::set_hue_and_cry);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "hue_and_cry"), "set_hue_and_cry", "get_hue_and_cry");
	ClassDB::bind_method(D_METHOD("get_anchor"), &StreetBand::get_anchor);
	ClassDB::bind_method(D_METHOD("set_anchor", "v"), &StreetBand::set_anchor);
	ADD_PROPERTY(PropertyInfo(Variant::VECTOR3, "anchor"), "set_anchor", "get_anchor");
	ClassDB::bind_method(D_METHOD("get_heading"), &StreetBand::get_heading);
	ClassDB::bind_method(D_METHOD("set_heading", "v"), &StreetBand::set_heading);
	ADD_PROPERTY(PropertyInfo(Variant::VECTOR3, "heading"), "set_heading", "get_heading");
	ClassDB::bind_method(D_METHOD("get_speed"), &StreetBand::get_speed);
	ClassDB::bind_method(D_METHOD("set_speed", "v"), &StreetBand::set_speed);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "speed"), "set_speed", "get_speed");
	ClassDB::bind_method(D_METHOD("get_columns"), &StreetBand::get_columns);
	ClassDB::bind_method(D_METHOD("set_columns", "v"), &StreetBand::set_columns);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "columns"), "set_columns", "get_columns");
	ClassDB::bind_method(D_METHOD("get_held"), &StreetBand::get_held);
	ClassDB::bind_method(D_METHOD("set_held", "v"), &StreetBand::set_held);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "held"), "set_held", "get_held");
	ClassDB::bind_method(D_METHOD("get_front"), &StreetBand::get_front);
	ClassDB::bind_method(D_METHOD("set_front", "v"), &StreetBand::set_front);
	ADD_PROPERTY(PropertyInfo(Variant::VECTOR3, "front"), "set_front", "get_front");
	ClassDB::bind_method(D_METHOD("get_roused"), &StreetBand::get_roused);
	ClassDB::bind_method(D_METHOD("set_roused", "v"), &StreetBand::set_roused);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "roused"), "set_roused", "get_roused");
}

void StreetMeal::_bind_methods() {
	ClassDB::bind_method(D_METHOD("get_max_meals"), &StreetMeal::get_max_meals);
	ClassDB::bind_method(D_METHOD("set_max_meals", "v"), &StreetMeal::set_max_meals);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "max_meals"), "set_max_meals", "get_max_meals");
	ClassDB::bind_method(D_METHOD("get_max_gorge"), &StreetMeal::get_max_gorge);
	ClassDB::bind_method(D_METHOD("set_max_gorge", "v"), &StreetMeal::set_max_gorge);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "max_gorge"), "set_max_gorge", "get_max_gorge");
	ClassDB::bind_method(D_METHOD("get_pool"), &StreetMeal::get_pool);
	ClassDB::bind_method(D_METHOD("set_pool", "v"), &StreetMeal::set_pool);
	ADD_PROPERTY(PropertyInfo(Variant::OBJECT, "pool"), "set_pool", "get_pool");
	ClassDB::bind_method(D_METHOD("get_pool_slot"), &StreetMeal::get_pool_slot);
	ClassDB::bind_method(D_METHOD("set_pool_slot", "v"), &StreetMeal::set_pool_slot);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "pool_slot"), "set_pool_slot", "get_pool_slot");
	ClassDB::bind_method(D_METHOD("get_meals_left"), &StreetMeal::get_meals_left);
	ClassDB::bind_method(D_METHOD("set_meals_left", "v"), &StreetMeal::set_meals_left);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "meals_left"), "set_meals_left", "get_meals_left");
	ClassDB::bind_method(D_METHOD("get_age"), &StreetMeal::get_age);
	ClassDB::bind_method(D_METHOD("set_age", "v"), &StreetMeal::set_age);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "age"), "set_age", "get_age");
	ClassDB::bind_method(D_METHOD("get_eaten"), &StreetMeal::get_eaten);
	ClassDB::bind_method(D_METHOD("set_eaten", "v"), &StreetMeal::set_eaten);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "eaten"), "set_eaten", "get_eaten");
	ClassDB::bind_method(D_METHOD("get_generation"), &StreetMeal::get_generation);
	ClassDB::bind_method(D_METHOD("set_generation", "v"), &StreetMeal::set_generation);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "generation"), "set_generation", "get_generation");
	ClassDB::bind_method(D_METHOD("get_in_corpses_group"), &StreetMeal::get_in_corpses_group);
	ClassDB::bind_method(D_METHOD("set_in_corpses_group", "v"), &StreetMeal::set_in_corpses_group);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "in_corpses_group"), "set_in_corpses_group", "get_in_corpses_group");
}

void StreetMeal::set_meals_left(int64_t v) {
	meals_left = v;
	if (v == 0) {
		static const StringName feast("boss_feast");
		if (is_in_group(feast)) {
			queue_free();
		}
		if (pool_slot >= 0 && pool.is_valid()) {
			pool->release_meal(int(pool_slot));
		}
	}
}

void StreetWalker::_bind_methods() {
#define BIND_FIELD(type, variant, name, initial) \
	ClassDB::bind_method(D_METHOD("get_" #name), &StreetWalker::get_##name); \
	ClassDB::bind_method(D_METHOD("set_" #name, #name), &StreetWalker::set_##name); \
	ADD_PROPERTY(PropertyInfo(Variant::variant, #name), "set_" #name, "get_" #name);
	WALKER_FIELDS(BIND_FIELD)
#undef BIND_FIELD
	ClassDB::bind_method(D_METHOD("get_meter"), &StreetWalker::get_meter);
	ClassDB::bind_method(D_METHOD("set_meter", "meter"), &StreetWalker::set_meter);
	ADD_PROPERTY(PropertyInfo(Variant::OBJECT, "meter"), "set_meter", "get_meter");
	ClassDB::bind_method(D_METHOD("get_band_ref"), &StreetWalker::get_band_ref);
	ClassDB::bind_method(D_METHOD("set_band_ref", "band_ref"), &StreetWalker::set_band_ref);
	ADD_PROPERTY(PropertyInfo(Variant::OBJECT, "band_ref"), "set_band_ref", "get_band_ref");
	ClassDB::bind_method(D_METHOD("watch_hits", "walk", "shed"), &StreetWalker::watch_hits);
	ClassDB::bind_method(D_METHOD("on_struck"), &StreetWalker::on_struck);
	ClassDB::bind_method(D_METHOD("on_wounded", "value"), &StreetWalker::on_wounded);
	ClassDB::bind_method(D_METHOD("clear_flash"), &StreetWalker::clear_flash);
}

void StreetWalker::watch_hits(const Ref<StreetWalk> &walk, const Callable &shed) {
	hit_walk = walk;
	shed_cb = shed;
	crowd_watched = walk.is_valid();
}

void StreetWalker::on_struck() {
	if (hit_walk.is_valid()) {
		hit_walk->mark_flashed(this);
		if (has_band && bitten_at < 0.0) {
			bitten_at = hit_walk->clock_value();
		}
	}
}

void StreetWalker::on_wounded(double val) {
	if (val > 0.0 && bitten_at < 0.0 && is_townsfolk && hit_walk.is_valid()) {
		bitten_at = hit_walk->clock_value();
	}
	// The Watch's iron gives twice: once on crossing 25 (the hat, the shield and its
	// pauldron), then at 50 and on every wound past it until GDScript lets go.
	if (val < 25.0) {
		knocked = false;
	} else if (plated && shed_cb.is_valid() && (val >= 50.0 || !knocked)) {
		knocked = true;
		shed_cb.call(this, val);
	}
}

void StreetWalk::_bind_methods() {
	ClassDB::bind_method(D_METHOD("set_paths", "distances", "at", "side"), &StreetWalk::set_paths);
	ClassDB::bind_method(D_METHOD("steps_at", "pos"), &StreetWalk::steps_at);
	ClassDB::bind_method(D_METHOD("toward", "pos"), &StreetWalk::toward);
	ClassDB::bind_method(D_METHOD("approach", "person", "goal", "gap", "speed"), &StreetWalk::approach);
	ClassDB::bind_method(D_METHOD("clear_of_fire", "person", "pace", "incoming", "colony"), &StreetWalk::clear_of_fire);
	ClassDB::bind_method(D_METHOD("flee", "person", "lead", "colony", "dice", "threat"), &StreetWalk::flee);
	ClassDB::bind_method(D_METHOD("scare", "person", "minds"), &StreetWalk::scare);
	ClassDB::bind_method(D_METHOD("step_flung", "flung", "delta", "redraw", "calm", "after", "crowd"), &StreetWalk::step_flung);
	ClassDB::bind_method(D_METHOD("set_death_queue", "dq"), &StreetWalk::set_death_queue);
	ClassDB::bind_method(D_METHOD("flash", "person", "offset", "pose", "clock", "calm", "work"), &StreetWalk::flash);
	ClassDB::bind_method(D_METHOD("set_clock", "clock"), &StreetWalk::set_clock);
	ClassDB::bind_method(D_METHOD("get_flashed"), &StreetWalk::get_flashed);
	ClassDB::bind_method(D_METHOD("draw_flashed", "toward", "pose_clock", "clock", "calm", "now", "drawn_view", "work"), &StreetWalk::draw_flashed);
	ClassDB::bind_static_method("StreetWalk", D_METHOD("street_distances", "solid", "origin", "size", "corner", "reach"), &StreetWalk::street_distances);
	ClassDB::bind_method(D_METHOD("set_walls_from_native", "ops"), &StreetWalk::set_walls_from_native);
	ClassDB::bind_method(D_METHOD("set_walls", "solid", "bounds", "dimensions", "cell"), &StreetWalk::set_walls);
	ClassDB::bind_method(D_METHOD("ground_state", "at"), &StreetWalk::ground_state);
	ClassDB::bind_method(D_METHOD("wall_ahead", "at", "direction", "gap"), &StreetWalk::wall_ahead);
	ClassDB::bind_method(D_METHOD("shelter", "person", "doors", "slow"), &StreetWalk::shelter);
	ClassDB::bind_method(D_METHOD("steer", "person", "goal", "speed"), &StreetWalk::steer);
	ClassDB::bind_method(D_METHOD("refresh_cells", "people"), &StreetWalk::refresh_cells);
	ClassDB::bind_method(D_METHOD("scan_look", "people", "bands", "lead_pos", "king", "sim", "near_out"), &StreetWalk::scan_look);
	ClassDB::bind_method(D_METHOD("count_pressed", "people", "lead_pos"), &StreetWalk::count_pressed);
	ClassDB::bind_method(D_METHOD("elbow", "person", "radius"), &StreetWalk::elbow);
	ClassDB::bind_method(D_METHOD("last_split"), &StreetWalk::last_split);
	ClassDB::bind_method(D_METHOD("advance", "snapshot", "tick", "calls"), &StreetWalk::advance);
	ClassDB::bind_method(D_METHOD("set_batches", "buffers", "meshes", "counts", "drawn"), &StreetWalk::set_batches);
	ClassDB::bind_method(D_METHOD("setup_crowd", "crowd", "colony", "minds", "doors", "dice", "hostile", "abbey", "harbour", "fields", "pits"), &StreetWalk::setup_crowd);
}

static inline uint64_t cell_id(int32_t x, int32_t z) {
	return (uint64_t(uint32_t(x)) << 32) | uint32_t(z);
}

static inline int cell_bucket(uint64_t key) {
	uint64_t h = key ^ (key >> 33);
	h *= 0xff51afd7ed558ccdULL;
	return int((h ^ (h >> 33)) & 1023);
}

PackedInt32Array StreetWalk::street_distances(const PackedByteArray &solid, Vector2i origin,
		Vector2i size, Vector2i corner, int reach) {
	ERR_FAIL_COND_V(reach < 2 || reach > 1024 || size.x < 0 || size.y < 0 ||
			int64_t(size.x) * size.y > solid.size(), PackedInt32Array());
	const int side = 2 * reach + 1;
	PackedInt32Array result;
	result.resize(side * side);
	int32_t *steps = result.ptrw();
	const uint8_t *walls = solid.ptr();
	const Vector2i offset = corner - origin;
	for (int z = 0; z < side; ++z) {
		for (int x = 0; x < side; ++x) {
			const int gx = offset.x + x, gz = offset.y + z;
			steps[z * side + x] = gx >= 0 && gz >= 0 && gx < size.x && gz < size.y &&
					!walls[gz * size.x + gx] ? -1 : -2;
		}
	}
	std::vector<int> queue;
	queue.reserve(side * side);
	const int centre = reach * side + reach;
	for (int dz = -2; dz <= 2; ++dz) {
		for (int dx = -2; dx <= 2; ++dx) {
			const int i = centre + dz * side + dx;
			if (steps[i] == -1 && (i == centre || steps[centre] == -2)) {
				steps[i] = 0;
				queue.push_back(i);
			}
		}
	}
	for (size_t head = 0; head < queue.size(); ++head) {
		const int i = queue[head];
		auto visit = [&](int neighbour) {
			if (steps[neighbour] == -1) {
				steps[neighbour] = steps[i] + 1;
				queue.push_back(neighbour);
			}
		};
		if (i % side > 0) visit(i - 1);
		if (i % side < side - 1) visit(i + 1);
		if (i >= side) visit(i - side);
		if (i < side * (side - 1)) visit(i + side);
	}
	return result;
}

void StreetWalk::set_walls_from_native(const Ref<NavFieldOps> &ops) {
	ERR_FAIL_COND(ops.is_null() || !ops->snapshot());
	const auto &grid = *ops->snapshot();
	set_walls(grid.solid, grid.bounds, Vector2i(grid.cols, grid.rows), 0.5);
	wall_x = grid.x;
	wall_z = grid.z;
}

void StreetWalk::set_walls(const PackedByteArray &solid, Rect2 bounds, Vector2i dimensions, double cell) {
	ERR_FAIL_COND(cell <= 0 || dimensions.x < 0 || dimensions.y < 0 || int64_t(dimensions.x) * dimensions.y > solid.size());
	walls = solid;
	this->bounds = bounds;
	wall_x.clear();
	wall_z.clear();
	origin = bounds.position;
	inner_bounds = bounds.grow(-0.5);
	size = dimensions;
	wall_cell = cell;
}

bool StreetWalk::blocked(double wx, double wz) const {
	const int x = std::floor((wx - origin.x) / wall_cell);
	const int z = std::floor((wz - origin.y) / wall_cell);
	return x < 0 || z < 0 || x >= size.x || z >= size.y || walls.ptr()[z * size.x + x];
}

int StreetWalk::ground_state(const Vector3 &at) const {
	if (!inner_bounds.has_point(Vector2(at.x, at.z))) return -1;
	return blocked(at.x, at.z) ? 1 : 0;
}

bool StreetWalk::wall_ahead(const Vector3 &at, const Vector3 &dir, double gap) const {
	for (double reach : {1.0, 2.2, 3.6, 5.2}) {
		if (reach < gap && blocked(at.x + dir.x * reach, at.z + dir.z * reach)) return true;
	}
	return false;
}

bool StreetWalk::open(const Vector3 &at, const Vector3 &dir, double reach) const {
	return !blocked(at.x + dir.x * 0.55, at.z + dir.z * 0.55) &&
			!blocked(at.x + dir.x * reach, at.z + dir.z * reach);
}

Vector3 StreetWalk::steer(StreetWalker *person, Vector3 goal, double speed) const {
	ERR_FAIL_NULL_V(person, Vector3());
	if (person->detour_left > 0) return person->detour * speed;
	const Vector3 at = person->get_position();
	Vector3 to = goal - at;
	to.y = 0;
	const double far = to.length();
	if (far < 0.12) {
		return Vector3();
	}
	const Vector3 dir = to / far;
	speed *= std::min(1.0, far);
	if (!open(at, dir, std::min(1.3, far))) {
		constexpr double turns[] = {0.61, -0.61, 1.22, -1.22, 1.83, -1.83};
		for (double angle : turns) {
			const Vector3 turned = dir.rotated(Vector3(0, 1, 0), angle * person->side);
			if (open(at, turned, 1.1)) {
				if (angle < 0) {
					person->side = -person->side;
				}
				return turned * speed;
			}
		}
	}
	return dir * speed;
}

void StreetWalk::refresh_cells(const Array &people) {
	cell_head.assign(CELL_BUCKETS, -1);
	cell_tail.assign(CELL_BUCKETS, -1);
	cell_nodes.clear();
	const int n = people.size();
	if (int(cell_nodes.capacity()) < n) {
		cell_nodes.reserve(n);
	}
	for (int i = 0; i < n; ++i) {
		auto *person = dynamic_cast<StreetWalker *>(static_cast<Object *>(people[i]));
		if (person) {
			const Vector3 at = person->get_position();
			const uint64_t key = cell_id(Math::floor(at.x), Math::floor(at.z));
			const int b = cell_bucket(key);
			const int idx = int(cell_nodes.size());
			cell_nodes.push_back({key, person->get_instance_id(), -1});
			if (cell_tail[b] >= 0) {
				cell_nodes[cell_tail[b]].next = idx;
			} else {
				cell_head[b] = idx;
			}
			cell_tail[b] = idx;
		}
	}
}

Array StreetWalk::scan_look(const Array &people, const Array &bands, const Vector3 &lead_pos,
		bool king, const Ref<ColonySim> &sim, Array near_out) const {
	const int bcount = bands.size();
	for (int i = 0; i < bcount; ++i) {
		auto *b = dynamic_cast<StreetBand *>(static_cast<Object *>(bands[i]));
		if (b) {
			b->alive_count = 0;
			b->bitten = 0;
			b->middle = Vector3();
		}
	}
	near_out.clear();
	int64_t hostiles = 0;
	std::vector<StreetBand *> rank_bands;
	std::vector<PackedVector3Array> rank_points;
	std::unordered_map<StreetBand *, int> band_idx;
	rank_bands.reserve(16);
	rank_points.reserve(16);

	const int pcount = people.size();
	for (int i = 0; i < pcount; ++i) {
		auto *p = dynamic_cast<StreetWalker *>(static_cast<Object *>(people[i]));
		if (!p) continue;
		StreetBand *b = p->band_ref.ptr();
		if (!b) continue;
		const Vector3 pos = p->get_position();
		b->alive_count += 1;
		b->middle += pos;
		if (p->sick() > 0.0) {
			b->bitten += 1;
		}
		if (p->may_fight && p->task != NOTHING) {
			++hostiles;
			if (b->tier > 0 && !p->held && p->state != STEP && p->state != REEL) {
				const double reach = b->contact_reach;
				if (!king || (sim.is_valid() && sim->nearest_follower(pos, reach).is_finite())) {
					auto it = band_idx.find(b);
					int idx;
					if (it == band_idx.end()) {
						idx = int(rank_bands.size());
						band_idx.emplace(b, idx);
						rank_bands.push_back(b);
						rank_points.emplace_back();
					} else {
						idx = it->second;
					}
					rank_points[idx].push_back(pos);
				}
			}
			if (pos.distance_squared_to(lead_pos) < 20.0f) {
				near_out.append(p);
			}
		}
	}

	const int rcount = int(rank_bands.size());
	Array ranks;
	Array points_arr;
	PackedFloat64Array reaches;
	ranks.resize(rcount);
	points_arr.resize(rcount);
	reaches.resize(rcount);
	double *rptr = reaches.ptrw();
	for (int i = 0; i < rcount; ++i) {
		ranks[i] = Ref<StreetBand>(rank_bands[i]);
		points_arr[i] = rank_points[i];
		rptr[i] = rank_bands[i]->contact_reach;
	}
	Array out;
	out.resize(4);
	out[0] = hostiles;
	out[1] = ranks;
	out[2] = points_arr;
	out[3] = reaches;
	return out;
}

int64_t StreetWalk::count_pressed(const Array &people, const Vector3 &lead_pos) const {
	int64_t pressed = 0;
	const int pcount = people.size();
	for (int i = 0; i < pcount; ++i) {
		auto *p = dynamic_cast<StreetWalker *>(static_cast<Object *>(people[i]));
		if (p && p->may_fight && p->task != NOTHING && p->get_position().distance_squared_to(lead_pos) < 64.0f) {
			++pressed;
		}
	}
	return pressed;
}

Vector3 StreetWalk::elbow(StreetWalker *person, double radius) const {
	ERR_FAIL_NULL_V(person, Vector3());
	if (cell_head.empty()) {
		return Vector3();
	}
	const Vector3 at = person->get_position();
	const int cx = Math::floor(at.x);
	const int cz = Math::floor(at.z);
	const double r2 = radius * radius;
	Vector3 push;
	int met = 0;
	const int *heads = cell_head.data();
	const CellNode *nodes = cell_nodes.data();
	for (int x = cx - 1; x <= cx + 1; ++x) {
		for (int z = cz - 1; z <= cz + 1; ++z) {
			const uint64_t key = cell_id(x, z);
			for (int idx = heads[cell_bucket(key)]; idx >= 0; idx = nodes[idx].next) {
				if (nodes[idx].key != key) {
					continue;
				}
				auto *other = static_cast<StreetWalker *>(ObjectDB::get_instance(nodes[idx].id));
				if (!other || other == person) {
					continue;
				}
				const Vector3 off = at - other->get_position();
				const double d2 = double(off.x) * off.x + double(off.z) * off.z;
				if (d2 > r2) {
					continue;
				}
				++met;
				if (d2 < 0.0004) {
					push += Vector3(0.5, 0, 0).rotated(Vector3(0, 1, 0), person->order * 2.4);
				} else {
					const double d = std::sqrt(d2);
					push += off * ((radius - d) / d);
				}
			}
			// A full cell is visited before observing the old row cutoff.
			if (met > 5) {
				break;
			}
		}
	}
	push.y = 0;
	return push.limit_length(0.5) * 5.0;
}

static constexpr double ELBOW = 0.86;

// What every decision begins and ends with, and those that only wait.
void StreetWalk::decide(StreetWalker *p, const Beat &beat, const Calls &calls) {
	const double delta = beat.interval;
	if (p->state != STEP) {
		const int ground = ground_state(p->get_position());
		if (ground < 0) {
			calls.invoke(calls.leave, p);
			return;
		}
		if (ground > 0) {
			unwall(p);
		}
	}
	p->cooldown -= delta;
	p->touch_left -= delta;
	p->wait -= delta;
	p->warned -= delta;
	p->field_left -= delta;
	p->detour_left -= delta;
	Vector3 to_lead = beat.lead->get_position() - p->get_position();
	to_lead.y = 0;
	const double gap = to_lead.length();
	// Keep the old early outs, including the distinction between wait and flee_wait.
	if (p->state == STRIKE || p->state == SWING || p->state == JAB) {
		p->velocity = Vector3();
	} else if (p->state == MILL && gap >= 8.5 && p->wait > 0.0 && p->sick() <= 20.0) {
		if (p->wait < 0.9) p->velocity = Vector3();
	} else if (p->state == PANIC && p->wait > 0.0) {
		if (p->velocity.length_squared() > 0.1) {
			p->velocity = p->velocity.normalized() * 3.5 * (1.0 - 0.3 * p->sick() * 0.01);
		}
	} else if (calls.measure) {
		const auto start = std::chrono::steady_clock::now();
		act(p, beat, to_lead, gap);
		++calls.measure->act_count;
		calls.measure->act_ns += std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - start).count();
	} else {
		act(p, beat, to_lead, gap);
	}
	if (p->state == POST && p->perch.y > 0.0) {
		return;
	}
	if (!bosses_near.empty()) room(p, delta, false);
	// Room between people.
	if (p->state != STEP && p->state != SHELTER && p->state != REEL) {
		const Vector3 push = elbow(p, ELBOW);
		if (push != Vector3()) {
			const Vector3 after = p->get_position() + push * 0.1;
			if (!blocked(after.x, after.z)) {
				p->velocity += push * (p->state == STRIKE || p->state == SWING || p->state == JAB ? 0.5 : 1.0);
			}
		}
	}
	// Headway.
	const Vector3 at = p->get_position();
	if (p->velocity.length_squared() < 0.16 || p->state == STEP || p->state == AWAY) {
		p->still = 0.0;
		p->mark = at;
	} else if (at.distance_squared_to(p->mark) > 0.5) {
		p->mark = at;
		p->still = 0.0;
		p->tries = std::max<int64_t>(0, p->tries - 1);
	} else {
		p->still += delta;
		if (!(p->still < 1.0)) {
			stuck(p, beat, gap);
		}
	}
}

StreetPoseBuffer *StreetWalk::batch(const String &key) const {
	const Ref<StreetPoseBuffer> *found = batches.getptr(key);
	return found ? found->ptr() : nullptr;
}

StreetPoseBuffer *StreetWalk::role_batch(StreetWalker *p) const {
	if (p->cached_walk_gen != batches_gen) {
		p->cached_walk_gen = batches_gen;
		p->cached_role_key = p->role;
		p->cached_role_buf = batch(p->role);
		p->cached_prop_key = String();
		p->cached_prop_buf = nullptr;
		return p->cached_role_buf;
	}
	if (p->cached_role_key != p->role) {
		p->cached_role_key = p->role;
		p->cached_role_buf = batch(p->role);
	}
	return p->cached_role_buf;
}

StreetPoseBuffer *StreetWalk::prop_batch(StreetWalker *p) const {
	if (p->cached_walk_gen != batches_gen) {
		p->cached_walk_gen = batches_gen;
		p->cached_role_key = String();
		p->cached_role_buf = nullptr;
		p->cached_prop_key = p->prop;
		p->cached_prop_buf = batch(p->prop);
		return p->cached_prop_buf;
	}
	if (p->cached_prop_key != p->prop) {
		p->cached_prop_key = p->prop;
		p->cached_prop_buf = batch(p->prop);
	}
	return p->cached_prop_buf;
}

// Exact CutFigures.place slot cache. Residents append to these same arrays
// after advance, so publish both the transforms and the new high-water mark.
void StreetWalk::Plate::place(const Transform3D &xf) {
	if (count >= limit) return;
	if (count >= last.size()) {
		last.push_back(xf);
		mesh->set_instance_transform(count, xf);
	} else if (xf != Transform3D(last[count])) {
		last[count] = xf;
		mesh->set_instance_transform(count, xf);
	}
	++count;
}

void StreetWalk::set_batches(const Dictionary &buffers, const Dictionary &meshes, const Dictionary &counts, const Dictionary &drawn) {
	plate_meshes = meshes;
	plate_counts = counts;
	plate_drawn = drawn;
	plates[0].key = "plate0";
	plates[1].key = "plate1";
	batches.clear();
	const Array keys = buffers.keys();
	for (int i = 0; i < keys.size(); ++i) {
		const Ref<StreetPoseBuffer> buffer = buffers[keys[i]];
		batches.insert(String(keys[i]), buffer);
	}
	++batches_gen;
	buboes_buf = batch(sores);
	shout_buf = batch(shout_mark);
}

void StreetWalk::setup_crowd(Object *crowd, Object *colony, Object *minds, Object *doors,
		const Ref<RandomNumberGenerator> &dice, const Array &hostile,
		bool abbey, bool harbour, bool fields, bool pits) {
	cached_crowd = crowd;
	cached_colony = colony;
	cached_minds = minds;
	cached_doors = doors;
	cached_dice = dice;
	cached_hostile = hostile;
	cached_abbey = abbey;
	cached_harbour = harbour;
	cached_fields = fields;
	cached_pits = pits;
}

void StreetWalk::flash(StreetWalker *p, Vector3 offset, int64_t pose, double clock, bool calm, Callable work) {
	ERR_FAIL_NULL(p);
	Beat beat{};
	beat.clock = clock;
	beat.pose_clock = pose;
	beat.calm = calm;
	Calls calls{};
	calls.at_work = work;
	draw_person(p, beat, calls, p->get_position(), offset);
}

void StreetWalk::mark_flashed(StreetWalker *p) {
	if (!p) return;
	p->flashed = true;
	if (!p->in_flashed) {
		p->in_flashed = true;
		flashed_ids.push_back(p->get_instance_id());
	}
}

Array StreetWalk::get_flashed() const {
	Array out;
	for (uint64_t id : flashed_ids) {
		auto *p = static_cast<StreetWalker *>(ObjectDB::get_instance(id));
		if (p && p->flashed && p->state != AWAY) {
			out.append(p);
		}
	}
	return out;
}

void StreetWalk::draw_flashed(Vector3 toward, int64_t pose_clock, double clock, bool calm, int64_t now,
		const Rect2 &drawn_view, Callable work) {
	if (flashed_ids.empty()) return;
	static const StringName dead_prop("_dead"), flash_from_prop("flash_from");
	const int64_t flash_window = calm ? 250 : 167;
	Beat beat{};
	beat.clock = clock;
	beat.pose_clock = pose_clock;
	beat.calm = calm;
	Calls calls{};
	calls.at_work = work;
	size_t write = 0;
	for (size_t read = 0; read < flashed_ids.size(); ++read) {
		const uint64_t id = flashed_ids[read];
		auto *p = static_cast<StreetWalker *>(ObjectDB::get_instance(id));
		if (!p) continue;
		const bool expired = !p->flashed || p->state == AWAY || !p->meter ||
				(p->core ? (p->core->_dead || (now - p->core->flash_from) >= flash_window)
						 : (bool(p->meter->get(dead_prop)) || (now - int64_t(p->meter->get(flash_from_prop))) >= flash_window));
		if (expired) {
			p->flashed = false;
			p->in_flashed = false;
			continue;
		}
		flashed_ids[write++] = id;
		if (!p->held && p->role != archer && p->has_band && p->kind != elite) {
			const Vector3 at = p->get_position();
			if (drawn_view.has_point(Vector2(at.x, at.z))) {
				draw_person(p, beat, calls, at, toward);
			}
		}
	}
	flashed_ids.resize(write);
}

void StreetWalk::draw_person(StreetWalker *p, const Beat &beat, const Calls &calls, const Vector3 &at, Vector3 white) {
	enum { WALK = 0, RUN = 6, ATTACK = 12, DEATH = 16, IDLE = 20 };
	const bool copy = white != Vector3();
	const int64_t clock = beat.pose_clock;
	int64_t pose = IDLE;
	const double moving = p->velocity.length_squared();
	double lean = 0.0;
	double lift = 0.0;
	const auto attack = [&](double wait, double whole) {
		return ATTACK + std::clamp<int64_t>(int64_t((1.0 - wait / whole) * 4.0), 0, 3);
	};
	switch (p->state) {
		case STRIKE:
			pose = attack(p->wait - 0.2, 0.78);
			break;
		case SWING:
			pose = attack(p->wait, 0.42);
			lean = p->wait > 0.18 ? -0.22 : 0.3;
			break;
		case JAB:
			pose = attack(p->wait, 0.34);
			lean = p->wait > 0.14 ? -0.4 : 0.5;
			break;
		case REEL:
			pose = DEATH;
			lean = -0.5;
			if (p->flight > 0.0 && !beat.calm) {
				const double u = std::clamp((beat.clock - p->flown) / p->flight, 0.0, 1.0);
				pose = DEATH + (u < 1.0 ? 1 : p->wait > 0.25 ? 3 : 0);
				lean = u < 1.0 ? -Math_TAU * std::floor(u * p->flight * 12.0) / 12.0 / p->flight : 0.0;
				lift = 4.0 * p->flight * 1.9 * u * (1.0 - u);
			}
			break;
		case PANIC:
		case SHELTER:
			pose = RUN + (clock + p->order) % 6;
			break;
		case ARM:
			pose = ATTACK;
			break;
		case STEP:
			pose = (p->inward ? RUN : WALK) + (clock + p->order) % 6;
			if (!p->inward && p->wait > 0.5) {
				pose = IDLE;
				lean = 0.25;
			}
			break;
		default:
			if (p->state == POST && p->kind == crew && moving <= 0.06) {
				pose = calls.at_work.call(p, clock);
			} else if (moving > 4.8) {
				pose = RUN + (clock + p->order) % 6;
			} else if (moving > 0.04) {
				pose = WALK + (clock * 2 / 3 + p->order) % 6;
			}
	}
	if (p->role == archer && !copy) {
		calls.invoke(calls.archer, p, clock);
	} else if (moving > 0.04 && p->state != REEL && !copy) {
		p->yaw = Math::lerp_angle(p->yaw, std::atan2(double(p->velocity.x), double(p->velocity.z)), 0.2);
	}
	if (p->kind == elite) {
		if (!copy) calls.invoke(calls.elite, p);
		return;
	}
	const double sick = p->sick();
	Basis basis(Vector3(0, 1, 0), p->yaw);
	if (p->kind == flagellants) {
		lean += 0.12 + 0.26 * double((clock / 3 + p->order) % 3);
	}
	double plague = 0.0;
	if (sick > 0.0) {
		if (p->bitten_at < 0) p->bitten_at = beat.clock;
		plague = std::max(0.42 + sick * 0.0055, 0.95 - (beat.clock - p->bitten_at) * 2.0);
		lean += 0.07 * std::sin(clock * 1.3 + p->seed_value) * sick * 0.02;
	}
	if (lean != 0.0) {
		basis = basis * Basis(Vector3(1, 0, 0), lean);
	}
	Transform3D xf(basis.scaled(Vector3(1, 1, 1) * p->size), at + Vector3(0, 1, 0) * lift);
	if (lift > 0.0) {
		xf.origin += Vector3(0, 1.1, 0) - basis.get_column(1) * 1.1;
	}
	if (p->role != archer) {
		if (auto *body = role_batch(p)) body->put(copy ? xf.translated(white) : xf, Color(pose, plague, p->seed_value, copy ? 1 : 0));
	}
	if (copy) return;
	if (sick > 0.0 && buboes_buf) {
		buboes_buf->put(xf.scaled_local(Vector3(1, 1, 1) * (0.85 + 0.15 * std::ceil(sick / 34.0))), Color());
	}
	if (p->plated || (p->meter && !p->crowd_watched && p->meter->has_meta(plated))) {
		plates[sick >= 25.0].place(xf);
	}
	if (!p->prop.is_empty() && !(p->prop == pennant && (p->role == town_guard || p->role == unplated || p->role == lantern_watchman))) {
		if (StreetPoseBuffer *prop = prop_batch(p)) {
			prop->put(xf, Color());
		}
	}
	if (p->warned > 0.0 && shout_buf) {
		shout_buf->put(Transform3D(Basis::from_scale(Vector3(1, 1, 1) * (clock % 4 < 2 ? 1.25 : 1.0)), at), Color());
	}
}

Array StreetWalk::advance(const Array &snapshot, const Dictionary &tick, const Dictionary &calls) {
	Array far;
	const int64_t number = tick["tick"], period = tick["period"];
	const double delta = tick["delta"];
	Beat beat;
	beat.lead = Object::cast_to<Node3D>(tick["lead"]);
	ERR_FAIL_COND_V(period <= 0 || !beat.lead, far);
	beat.heading = tick["heading"];
	beat.interval = delta * period;
	beat.clock = tick["clock"];
	beat.pose_clock = tick["pose_clock"];
	beat.touch_gap = tick["touch_gap"];
	beat.invulnerable = tick["invulnerable"];
	beat.behind = tick["behind"];
	beat.kept = tick["kept"];
	beat.view = tick["view"];
	beat.redraw = tick["redraw"];
	beat.crowd = tick["crowd"];
	beat.people = snapshot;
	Array bosses_arr;
	if (beat.crowd == cached_crowd && cached_crowd != nullptr) {
		beat.colony = cached_colony;
		beat.minds = cached_minds;
		beat.doors = cached_doors;
		beat.dice = cached_dice;
		beat.hostile = cached_hostile;
		beat.abbey = cached_abbey;
		beat.harbour = cached_harbour;
		beat.fields = cached_fields;
		beat.pits = cached_pits;
		beat.special = cached_abbey || cached_harbour || cached_fields || cached_pits;
		if (tick.has("late")) {
			beat.threat = tick["threat"];
			beat.incoming = tick["incoming"];
			beat.exposed_for = tick["exposed_for"];
			beat.late = tick["late"];
			bosses_arr = tick["bosses"];
		} else {
			beat.threat = beat.minds->get("threat");
			beat.incoming = beat.minds->get("_incoming");
			beat.exposed_for = beat.minds->get("exposed_for");
			beat.late = beat.crowd->call("late");
			bosses_arr = beat.crowd->get("bosses");
		}
	} else {
		beat.colony = beat.crowd->get("colony");
		beat.minds = beat.crowd->get("minds");
		beat.doors = beat.minds->get("doors");
		beat.dice = beat.crowd->get("dice");
		beat.hostile = beat.crowd->get("HOSTILE");
		beat.threat = beat.minds->get("threat");
		beat.incoming = beat.minds->get("_incoming");
		beat.exposed_for = beat.minds->get("exposed_for");
		beat.abbey = static_cast<Object *>(beat.crowd->get("abbey")) != nullptr;
		beat.harbour = static_cast<Object *>(beat.crowd->get("harbour")) != nullptr;
		beat.fields = static_cast<Object *>(beat.crowd->get("fields")) != nullptr;
		beat.pits = static_cast<Object *>(beat.crowd->get("pits")) != nullptr;
		beat.special = beat.abbey || beat.harbour || beat.fields || beat.pits;
		beat.late = beat.crowd->call("late");
		bosses_arr = beat.crowd->get("bosses");
	}
	alarms = 0;
	beat.calm = tick["calm"];
	static const StringName persistent_sn("_has_persistent_zone");
	beat.has_persistent_zone = beat.colony && bool(beat.colony->get(persistent_sn));
	prepare_room(bosses_arr, tick["room_delta"]);
	const bool measure = tick.get("measure", false);
	std::chrono::steady_clock::time_point start;
	if (measure) {
		split = {};
		start = std::chrono::steady_clock::now();
	}
	const Calls call = { measure ? &split : nullptr, calls["leave"], calls["resolve"], calls["archer"],
		calls["elite"], calls["held_elite"], calls["at_work"] };
	if (beat.redraw) {
		for (auto &plate : plates) {
			plate.mesh = plate_meshes.get(plate.key, Variant());
			plate.limit = plate.mesh.is_valid() ? plate.mesh->get_instance_count() : 0;
			plate.last = plate_drawn.get(plate.key, Array());
			plate.count = plate_counts.get(plate.key, 0);
		}
	}
	// A removal or recruitment changes the live warning list, never this turn list.
	std::chrono::steady_clock::time_point copy_start;
	if (measure) copy_start = std::chrono::steady_clock::now();
	turns.clear();
	turns.reserve(snapshot.size());
	for (int i = 0; i < snapshot.size(); ++i) {
		turns.push_back(dynamic_cast<StreetWalker *>(static_cast<Object *>(snapshot[i])));
	}
	if (measure) split.copy_ns = std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - copy_start).count();
	const Vector3 lead_pos = beat.lead->get_position();
	for (StreetWalker *person : turns) {
		if (!person || person->state == AWAY) {
			continue;
		}
		if (person->held) {
			if (beat.redraw) {
				if (person->kind == elite) call.invoke(call.held_elite, person);
				else if (person->held_pose >= 0) {
					if (auto *body = role_batch(person)) body->put(person->held_xf, Color(person->held_pose, 0.35, person->seed_value, 0));
				}
			}
			continue;
		}
		if ((number + person->order) % period == 0) {
			decide(person, beat, call);
			if (person->state == AWAY) {
				continue;
			}
			bool due = false;
			switch (person->state) {
				case STRIKE:
					due = true;
					break;
				case SWING:
				case JAB:
					due = person->wait <= 0.0;
					break;
				case MILL:
					due = person->task != 0;
					break;
				case CHARGE:
				case ESCORT:
					// Either can only rise while the Crowd takes its turns.
					due = person->touch_left <= 0.0 && beat.touch_gap <= 0.0 && beat.invulnerable <= 0.15;
					break;
			}
			if (due) {
				call.invoke(call.resolve, person);
			}
			const Vector3 at = person->get_position();
			const Vector2 flat(at.x, at.z);
			if (!beat.behind.has_point(flat) && person->state != STEP && person->state != ESCORT && person->state != POST) {
				const Vector3 away = at - lead_pos;
				if (!beat.kept.has_point(flat) || away.dot(beat.heading) < -8.0) {
					far.append(person);
				}
			}
		}
		if (person->velocity != Vector3()) {
			person->set_position(person->get_position() + person->velocity * delta);
		}
		if (delta != 0 && !bosses_near.empty()) room(person, delta, true);
		if (beat.redraw) {
			const Vector3 at = person->get_position();
			if (beat.view.has_point(Vector2(at.x, at.z))) {
				draw_person(person, beat, call, at);
			}
		}
	}
	if (beat.redraw) {
		for (auto &plate : plates) {
			if (plate.mesh.is_valid()) plate_counts[plate.key] = plate.count;
		}
	}
	if (measure) {
		split.total_ns = std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - start).count();
	}
	return far;
}

PackedInt64Array StreetWalk::last_split() const {
	PackedInt64Array result;
	result.push_back(split.act_count);
	result.push_back(split.act_ns / 1000);
	result.push_back(split.draw_count);
	result.push_back(split.draw_ns / 1000);
	result.push_back(split.other_ns / 1000);
	result.push_back((split.total_ns - split.copy_ns - split.act_ns - split.draw_ns - split.other_ns) / 1000);
	result.push_back(split.copy_ns / 1000);
	return result;
}

// Keep the reverse landing order and the airborne pose on the landing tick.
// Script owns the meal generation check and the synchronous impact effects.
void StreetFalls::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup", "capacity", "meals"), &StreetFalls::setup);
	ClassDB::bind_method(D_METHOD("set_meals", "meals_array"), &StreetFalls::set_meals);
	ClassDB::bind_method(D_METHOD("age_meals", "delta", "meal_time"), &StreetFalls::age_meals);
	ClassDB::bind_method(D_METHOD("release_meal", "slot"), &StreetFalls::release_meal);
	ClassDB::bind_method(D_METHOD("next_meal", "tick"), &StreetFalls::next_meal);
	ClassDB::bind_method(D_METHOD("launch", "person", "at", "velocity", "roll", "swollen", "meal"), &StreetFalls::launch);
	ClassDB::bind_method(D_METHOD("size"), &StreetFalls::size);
}

void StreetFalls::setup(int capacity, int meals) {
	ERR_FAIL_COND(capacity < 0 || meals <= 0);
	limit = capacity;
	flights.clear();
	flights.reserve(limit);
	order.assign(meals, 0);
	meal_ptrs.clear();
}

void StreetFalls::set_meals(const Array &meals_array) {
	meal_ptrs.clear();
	meal_ptrs.reserve(meals_array.size());
	for (int i = 0; i < meals_array.size(); ++i) {
		meal_ptrs.push_back(dynamic_cast<StreetMeal *>(static_cast<Object *>(meals_array[i])));
	}
}

void StreetFalls::age_meals(double delta, double meal_time) {
	static const StringName corpses("corpses");
	for (StreetMeal *meal : meal_ptrs) {
		if (meal && meal->meals_left > 0) {
			meal->age += delta;
			if (meal->age > meal_time) {
				meal->set_meals_left(0);
				if (meal->in_corpses_group) {
					meal->remove_from_group(corpses);
					meal->in_corpses_group = false;
				}
			}
		}
	}
}

void StreetFalls::release_meal(int slot) {
	ERR_FAIL_INDEX(slot, int(order.size()));
	order[slot] = 0;
}

int StreetFalls::next_meal(int64_t tick) {
	ERR_FAIL_COND_V(order.empty(), -1);
	// A finished meal sorts before every tick. min_element keeps the first
	// slot on equal ages, including multiple falls within a single tick.
	auto oldest = std::min_element(order.begin(), order.end());
	*oldest = tick;
	return int(oldest - order.begin());
}

void StreetFalls::launch(StreetWalker *person, Vector3 at, Vector3 velocity, double roll, bool swollen, Node3D *meal) {
	ERR_FAIL_COND(size() >= limit || !person || !meal || !person->meter);
	if (auto *sm = dynamic_cast<StreetMeal *>(meal)) {
		launch_native(person, at, velocity, roll, swollen, sm);
		return;
	}
	static const StringName gen("generation"), flash("flash_from");
	auto &f = flights.emplace_back();
	f.role = person->role;
	f.pos = at;
	f.vel = velocity;
	f.yaw = person->yaw;
	f.size = person->size;
	f.seed = person->seed_value;
	f.spin = velocity == Vector3() ? 0 : roll;
	f.throe = velocity == Vector3() ? roll : 0;
	f.meal = meal->get_instance_id();
	f.generation = meal->get(gen);
	f.flash_from = person->core ? person->core->flash_from : int64_t(person->meter->get(flash));
	f.swollen = swollen;
}

void StreetFalls::launch_native(StreetWalker *person, const Vector3 &at, const Vector3 &velocity, double roll, bool swollen, StreetMeal *meal) {
	if (size() >= limit || !person || !meal) return;
	auto &f = flights.emplace_back();
	f.role = person->role;
	f.pos = at;
	f.vel = velocity;
	f.yaw = person->yaw;
	f.size = person->size;
	f.seed = person->seed_value;
	f.spin = velocity == Vector3() ? 0 : roll;
	f.throe = velocity == Vector3() ? roll : 0;
	f.meal = meal->get_instance_id();
	f.generation = meal->generation;
	f.flash_from = person->core ? person->core->flash_from : -100000;
	f.swollen = swollen;
}

void StreetWalk::set_death_queue(const Ref<StreetDeathQueue> &dq) {
	death_queue = dq;
}

void StreetWalk::step_flung(const Ref<StreetFalls> &pool, double delta, bool redraw, bool calm, int64_t after, Object *crowd) {
	ERR_FAIL_COND(!crowd || pool.is_null());
	auto &flung = pool->flights;
	// _land can append another fall. setup reserved the hard limit, so
	// additions cannot move the current record or enter this reverse pass.
	enum { DEATH = 16 };
	const Vector3 one(1, 1, 1);
	for (int i = pool->size() - 1; i >= 0; --i) {
		auto &f = flung[i];
		const double throe = f.throe;
		auto draw = [&](Transform3D xf, int pose, double sick, bool swollen) {
			if (auto *body = batch(f.role)) {
				body->put(xf, Color(pose, sick, f.seed, f.flash_from > after ? 1 : 0));
			}
			if (swollen && buboes_buf) {
				buboes_buf->put(xf.scaled_local(one * 1.3), Color());
			}
		};
		if (throe > 0) {
			f.throe = throe - delta;
			if (redraw) {
				const int beat = int((throe - delta) * 12.0) % 2;
				const Basis seized = Basis::from_euler(Vector3(-0.16 + 0.3 * beat, f.yaw, 0.14 - 0.28 * beat));
				draw(Transform3D(seized.scaled(Vector3(1.06, 0.95, 1.06) * f.size), f.pos), DEATH, 1, true);
			}
			continue;
		}
		double t = f.t + delta;
		Vector3 vel = f.vel;
		const bool airborne = vel != Vector3();
		if (airborne) {
			vel.y -= 26.0 * delta;
			Vector3 pos = f.pos + vel * delta;
			f.turn = f.turn + f.spin * delta;
			if (pos.y <= 0 && vel.y < 0) {
				pos.y = 0;
				vel = Vector3();
				t = 0.30;
				crowd->call("_land", pos, i);
			}
			f.vel = vel;
			f.pos = pos;
		}
		f.t = t;
		if (!redraw && (airborne || t < 0.36)) continue;
		const double step = airborne && !calm ? std::floor(f.turn * 3.0) / 3.0 : 0;
		const Basis basis = Basis::from_euler(Vector3(step, f.yaw, 0)).scaled(one * f.size);
		Transform3D xf(basis, f.pos);
		if (airborne) {
			xf.origin += Vector3(0, 1.1, 0) - basis.get_column(1) * 1.1;
			if (calm) xf.origin.y = 0;
			draw(xf, DEATH + 1, 0.4, f.swollen);
		} else if (t < 0.36) {
			draw(xf, DEATH + std::min(3, int(t / 0.09)), 0.4, false);
		} else {
			static const StringName gen("generation"), rest("_rest");
			const auto finished = f;
			flung.erase(flung.begin() + i);
			auto *obj = ObjectDB::get_instance(finished.meal);
			if (death_queue.is_valid() && death_queue->can_rest_native()) {
				auto *sm = dynamic_cast<StreetMeal *>(obj);
				if (sm && sm->generation != finished.generation) sm = nullptr;
				death_queue->rest_native(finished.role, xf, finished.seed, sm, true);
			} else {
				auto *meal = static_cast<Node3D *>(obj);
				if (meal) {
					if (auto *sm = dynamic_cast<StreetMeal *>(meal)) {
						if (sm->generation != finished.generation) meal = nullptr;
					} else if (int64_t(meal->get(gen)) != finished.generation) {
						meal = nullptr;
					}
				}
				crowd->call(rest, finished.role, xf, finished.seed, meal, true);
			}
		}
	}
	if (death_queue.is_valid()) {
		death_queue->sync_counters();
	}
}

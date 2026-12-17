// ColonySim's Godot face: bindings, inputs, events and lookups by rat id.
#include "colony_sim.h"

#include <algorithm>
#include <godot_cpp/classes/worker_thread_pool.hpp>
#include <cstring>
#include <chrono>

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/rect2.hpp>

#include "colony_step.h"
#include "combat.h"
#include "follow.h"
#include "houses_feeding.h"
#include "movement.h"
#include "render_pack.h"
#include "surge.h"

using namespace plaag;

namespace {

Rgb to_rgb(const Variant &v, const Rgb &fallback) {
	if (v.get_type() != Variant::COLOR) {
		return fallback;
	}
	const Color c = v;
	return { (float)c.r, (float)c.g, (float)c.b };
}

PackedVector3Array xz_to_vec3(const std::vector<float> &xz) {
	PackedVector3Array out;
	const int n = (int)xz.size() / 2;
	out.resize(n);
	for (int k = 0; k < n; k++) {
		out.set(k, Vector3(xz[2 * k], 0.0f, xz[2 * k + 1]));
	}
	return out;
}

template <typename T, typename P>
P to_packed(const std::vector<T> &v) {
	P out;
	out.resize((int64_t)v.size());
	for (size_t k = 0; k < v.size(); k++) {
		out.set((int64_t)k, v[k]);
	}
	return out;
}

} // namespace

ColonySim::ColonySim() {
}

void ColonySim::set_batch(int b, const Ref<MultiMesh> &mm) {
	Batch &B = batches[b];
	B.mm = mm;
	B.room = mm.is_valid() ? (int)mm->get_instance_count() : 0;
	B.upload.resize((int64_t)B.room * STRIDE);
	if (mm.is_valid()) {
		mm->set_visible_instance_count(0);
		B.last_visible = 0;
	} else {
		B.last_visible = -1;
	}
}

void ColonySim::upload() {
	for (int b = 0; b < BATCHES; b++) {
		Batch &B = batches[b];
		if (!B.mm.is_valid()) {
			continue;
		}
		const int n = core.visible[b];
		if (n > B.room) {
			// Grown by doubling: a set_buffer sends the whole batch, so it is kept
			// near what it shows rather than the Colony's whole capacity.
			int room = std::max(64, B.room);
			while (room < n) {
				room *= 2;
			}
			B.room = room;
			B.mm->set_instance_count(room);
			B.upload.resize((int64_t)room * STRIDE);
			B.last_visible = -1;
		}
		if (n != B.last_visible) {
			B.mm->set_visible_instance_count(n);
			B.last_visible = n;
		}
		if (n > 0) {
			std::memcpy(B.upload.ptrw(), core.buf[b].data(), (size_t)n * STRIDE * sizeof(float));
			B.mm->set_buffer(B.upload);
		}
	}
}

// ---------------------------------------------------------------------- setup and inputs

void ColonySim::configure(const Dictionary &d) {
	barrier();
	Params &p = core.params;
	auto f = [&](const char *key, float &out) {
		if (d.has(key)) {
			out = (float)(double)d[key];
		}
	};
	f("pup_maturity", p.pup_maturity);
	f("feed_time", p.feed_time);
	f("breed_cooldown", p.breed_cooldown);
	f("pup_feed_bonus", p.pup_feed_bonus);
	if (d.has("extra_pups_per_feed")) {
		p.extra_pups_per_feed = (int)d["extra_pups_per_feed"];
	}
	f("feed_seek_radius", p.feed_seek_radius);
	if (d.has("colony_feed")) {
		p.colony_feed = (bool)d["colony_feed"];
	}
	if (d.has("pups_feed_alone")) {
		p.pups_feed_alone = (bool)d["pups_feed_alone"];
	}
	if (d.has("pups_feed")) {
		p.pups_feed = (bool)d["pups_feed"];
	}
	if (d.has("single_wounds")) {
		p.single_wounds = (bool)d["single_wounds"];
	}
	f("feed_lead_radius", p.feed_lead_radius);
	f("speed_factor", p.speed_factor);
	f("bite_range", p.bite_range);
	f("bite_cooldown", p.bite_cooldown);
	f("bite_chunk", p.bite_chunk);
	f("bite_rate_bonus", p.bite_rate_bonus);
	f("rat_health", p.rat_health);
	f("pup_health", p.pup_health);
	f("surge_radius", p.surge_radius);
	f("surge_speed_mult", p.surge_speed_mult);
	f("swarm_bite_scale", p.swarm_bite_scale);
	if (d.has("pup_shelter")) {
		const bool shelter = (bool)d["pup_shelter"];
		if (shelter != p.pup_shelter) {
			p.pup_shelter = shelter;
			core.dirty_layout = true; // re-rank: the Pups move into the middle band
		}
	}
	// The Follow's feel (Colony.follow_tuning).
	FollowTuning &ft = p.follow;
	f("follow_spacing", ft.spacing);
	f("follow_separation", ft.separation);
	f("follow_alignment", ft.alignment);
	f("follow_stream_width", ft.stream_width);
	f("follow_stream_length", ft.stream_length);
	f("follow_packing", ft.packing);
	f("follow_acceleration", ft.acceleration);
	f("follow_turn_rate", ft.turn_rate);
	f("follow_ripple", ft.ripple);
	f("follow_lookahead", ft.lookahead);
	f("follow_cohesion", ft.cohesion);
	f("follow_pool_spacing", ft.pool_spacing);
	f("follow_pool_churn", ft.pool_churn);
	f("follow_drain_speed", ft.drain_speed);
	ft.spacing = std::max(0.15f, ft.spacing);
	f("swarm_ring0", p.swarm_ring0);
	f("swarm_ring_gap", p.swarm_ring_gap);
	f("swarm_spacing", p.swarm_spacing);
	p.coat_light = to_rgb(d.get("coat_light", Variant()), p.coat_light);
	p.coat_cream = to_rgb(d.get("coat_cream", Variant()), p.coat_cream);
	p.coat_brown = to_rgb(d.get("coat_brown", Variant()), p.coat_brown);
	p.coat_dark = to_rgb(d.get("coat_dark", Variant()), p.coat_dark);
	p.hurt_red = to_rgb(d.get("hurt_red", Variant()), p.hurt_red);
	// The Breeds (docs/adr/0009): their numbers, PLAIN first, and the births' shares.
	auto per_breed = [&](const char *key, float BreedStats::*field) {
		if (!d.has(key)) {
			return;
		}
		const PackedFloat32Array v = d[key];
		for (int b = 0; b < BREEDS && b < v.size(); b++) {
			p.breed[b].*field = v[b];
		}
	};
	per_breed("breed_speed", &BreedStats::speed);
	per_breed("breed_health", &BreedStats::health);
	per_breed("breed_size", &BreedStats::size);
	per_breed("breed_space", &BreedStats::space);
	per_breed("breed_dart", &BreedStats::dart);
	for (BreedStats &s : p.breed) {
		s.health = std::max(0.05f, s.health);
		s.size = std::max(0.05f, s.size);
		s.space = std::max(0.05f, s.space);
	}
	// Sewer Kings: Brutes Feed by themselves and grow by each meal.
	if (d.has("king_feeds")) {
		p.king_feeds = (bool)d["king_feeds"];
	}
	if (d.has("king_most")) {
		p.king_most = clampi((int)d["king_most"], 0, 250);
	}
	f("king_size", p.king_size);
	f("king_health", p.king_health);
	if (d.has("breed_shares")) {
		const PackedFloat32Array v = d["breed_shares"];
		float total = 0.0f;
		for (int b = 0; b < BREEDS && b < v.size(); b++) {
			total += std::max(0.0f, v[b]);
		}
		float run = 0.0f;
		int last = 0;
		for (int b = 0; b < BREEDS; b++) {
			const float w = total > 0.0f && b < v.size() ? std::max(0.0f, v[b]) / total : (b == 0 ? 1.0f : 0.0f);
			run += w;
			p.breed_cumulative[b] = run;
			if (w > 0.0f) {
				last = b;
			}
		}
		// The last Breed with a share closes the roll exactly.
		for (int b = last; b < BREEDS; b++) {
			p.breed_cumulative[b] = 1.0f;
		}
	}
}

void ColonySim::set_multimeshes(const Ref<MultiMesh> &adults, const Ref<MultiMesh> &pups) {
	barrier();
	set_batch(BATCH_ADULTS, adults);
	set_batch(BATCH_PUPS, pups);
}

void ColonySim::set_breed_multimeshes(const Array &meshes) {
	barrier();
	bool all = true;
	for (int k = 0; k < BREEDS - 1; k++) {
		const Ref<MultiMesh> mm = k < meshes.size() ? Ref<MultiMesh>(meshes[k]) : Ref<MultiMesh>();
		set_batch(2 + k, mm);
		all = all && mm.is_valid();
	}
	core.params.breeds_apart = all;
}

void ColonySim::set_nav_grid(const Dictionary &g) {
	barrier();
	// Compatibility with plain-data callers.
	auto grid = std::make_shared<NavGridData>(g.get("bounds", Rect2(-34, -34, 68, 68)));
	grid->cols = g.get("w_cols", 0);
	grid->rows = g.get("w_rows", 0);
	grid->flow_cols = g.get("f_cols", 0);
	grid->flow_rows = g.get("f_rows", 0);
	grid->solid = g.get("solid", PackedByteArray());
	grid->x = g.get("push_x", PackedFloat32Array());
	grid->z = g.get("push_z", PackedFloat32Array());
	grid->flow = g.get("f_solid", PackedByteArray());
	const int64_t wn = int64_t(grid->cols) * grid->rows;
	ERR_FAIL_COND(grid->cols < 0 || grid->rows < 0 || grid->flow_cols < 0 || grid->flow_rows < 0 ||
			grid->solid.size() < wn || grid->x.size() < wn || grid->z.size() < wn ||
			grid->flow.size() < int64_t(grid->flow_cols) * grid->flow_rows);
	install_grid(grid, double(g.get("wall_cell", 0.5)), double(g.get("flow_cell", 1.0)), false);
}

void ColonySim::set_nav_grid_from_native(const Ref<NavFieldOps> &ops, bool patch) {
	barrier();
	ERR_FAIL_COND(ops.is_null() || !ops->snapshot());
	install_grid(ops->snapshot(), 0.5f, 1.0f, patch);
}

void ColonySim::install_grid(std::shared_ptr<const NavGridData> grid, float wall_cell, float flow_cell, bool patch) {
	NavGrid &n = core.nav;
	const bool reuse = patch && field && field->bounds == grid->bounds && n.w_cols == grid->cols &&
			n.w_rows == grid->rows && n.f_cols == grid->flow_cols && n.f_rows == grid->flow_rows;
	field = grid;
	n.bx = grid->bounds.position.x;
	n.bz = grid->bounds.position.y;
	n.bw = grid->bounds.size.x;
	n.bh = grid->bounds.size.y;
	n.wall_cell = wall_cell;
	n.flow_cell = flow_cell;
	n.w_cols = grid->cols;
	n.w_rows = grid->rows;
	n.f_cols = grid->flow_cols;
	n.f_rows = grid->flow_rows;
	n.solid = grid->solid.ptr();
	n.push_x = grid->x.ptr();
	n.push_z = grid->z.ptr();
	n.f_solid = grid->flow.ptr();
	n.last_goal_c = n.last_goal_r = -9999;
	if (reuse) {
		// A blocker edit still empties both spatial snapshots until the next step.
		std::fill(core.hash.head.begin(), core.hash.head.end(), -1);
		std::fill(core.hash.cell_count.begin(), core.hash.cell_count.end(), 0);
		core.bite_grid.clear();
		return;
	}
	const size_t fn = size_t(n.f_cols) * n.f_rows;
	n.flow_x.assign(fn, 0.0f);
	n.flow_z.assign(fn, 0.0f);
	n.dist.assign(fn, -1);
	n.queue.assign(fn, 0);
	n.flow_stamp.assign(fn, -1);
	n.generation = 0;
	core.hash.build_storage(n.bx, n.bz, n.bw, n.bh);
	core.bite_grid.clear();
}

// The cap counts enqueued cells but reach counts only dequeued cells. Keep
// the old search order (including the two-ring fallback for a blocked seed).
bool ColonySim::pocket_sealed(const PackedByteArray &solid, const PackedInt32Array &overlay,
			Vector2i size, Vector2 origin, double cell, Vector2 lead, int min_cells, double min_reach) {
	const int w = size.x, h = size.y;
	ERR_FAIL_COND_V(w <= 0 || h <= 0 || int64_t(w) * h != solid.size() || cell <= 0, true);
	const int cap = (int)std::clamp<int64_t>(int64_t(min_cells) + 64, 1, INT32_MAX);
	const int col = std::clamp((int)std::floor((double(lead.x) - origin.x) / cell), 0, w - 1);
	const int row = std::clamp((int)std::floor((double(lead.y) - origin.y) / cell), 0, h - 1);
	// A candidate and both floods share scratch storage, never the live grid.
	static thread_local std::vector<uint32_t> marks;
	static thread_local std::vector<int> queue;
	static thread_local uint32_t stamp = 0;
	if (stamp > UINT32_MAX - 2) {
		std::fill(marks.begin(), marks.end(), 0);
		stamp = 0;
	}
	if (marks.size() < solid.size()) marks.resize(solid.size());
	if (queue.size() < std::min(cap, w * h)) queue.resize(std::min(cap, w * h));
	++stamp;
	for (int k = 0; k < overlay.size(); ++k) {
		ERR_FAIL_INDEX_V(overlay[k], solid.size(), true);
		marks[overlay[k]] = stamp;
	}
	struct Stats { int cells; double reach; };
	auto flood = [&]() -> Stats {
		auto open = [&](int i) { return !solid[i] && marks[i] != stamp; };
		int start = row * w + col;
		if (!open(start)) {
			start = -1;
			for (int r = 1; r <= 2 && start < 0; ++r) {
				for (int z = std::max(0, row - r); z <= std::min(h - 1, row + r) && start < 0; ++z) {
					for (int x = std::max(0, col - r); x <= std::min(w - 1, col + r); ++x) {
						if (open(z * w + x)) {
							start = z * w + x;
							break;
						}
					}
				}
			}
			if (start < 0) return {0, 0};
		}
		int head = 0, tail = 0;
		auto visit = [&](int i) {
			if (tail < cap && open(i)) {
				marks[i] = stamp;
				queue[tail++] = i;
			}
		};
		visit(start);
		double far = 0;
		while (head < tail && tail < cap) {
			const int i = queue[head++], x = i % w, z = i / w;
			const double dx = origin.x + (x + 0.5) * cell - lead.x;
			const double dz = origin.y + (z + 0.5) * cell - lead.y;
			far = std::max(far, dx * dx + dz * dz);
			if (x > 0) visit(i - 1);
			if (x + 1 < w) visit(i + 1);
			if (z > 0) visit(i - w);
			if (z + 1 < h) visit(i + w);
		}
		return {tail, std::sqrt(far)};
	};
	const Stats after = flood();
	if (after.cells >= min_cells && after.reach >= min_reach) return false;
	++stamp;
	const Stats before = flood();
	return before.cells > 1 && (after.cells < std::min(min_cells, int(before.cells * 0.65)) ||
			after.reach < std::min(min_reach, before.reach * 0.60));
}

void ColonySim::set_lead(const Vector3 &position, const Vector3 &velocity, float max_speed, float frenzy_mult) {
	barrier();
	LeadInput &L = core.lead;
	L.x = (float)position.x;
	L.z = (float)position.z;
	L.vx = (float)velocity.x;
	L.vz = (float)velocity.z;
	L.max_speed = max_speed;
	L.frenzy_mult = frenzy_mult;
}

void ColonySim::set_townsfolk(const PackedInt64Array &handles, const PackedVector3Array &positions) {
	barrier();
	const int n = (int)std::min(handles.size(), positions.size());
	core.folk_handle.resize(n);
	core.folk_x.resize(n);
	core.folk_z.resize(n);
	const int64_t *h = handles.ptr();
	const Vector3 *p = positions.ptr();
	for (int k = 0; k < n; k++) {
		core.folk_handle[k] = h[k];
		core.folk_x[k] = (float)p[k].x;
		core.folk_z[k] = (float)p[k].z;
	}
}

void ColonySim::set_corpses(const PackedInt64Array &handles, const PackedVector3Array &positions,
		const PackedInt32Array &meals_left, const PackedInt32Array &max_meals) {
	barrier();
	const int n = (int)std::min(std::min(handles.size(), positions.size()), std::min(meals_left.size(), max_meals.size()));
	core.corpse_handle.resize(n);
	core.corpse_feed_progress.assign(n, 0.0f);
	core.corpse_x.resize(n);
	core.corpse_z.resize(n);
	core.corpse_meals.resize(n);
	core.corpse_max_meals.resize(n);
	core.corpse_index.clear();
	for (int k = 0; k < n; k++) {
		core.corpse_handle[k] = handles[k];
		core.corpse_x[k] = (float)positions[k].x;
		core.corpse_z[k] = (float)positions[k].z;
		core.corpse_meals[k] = meals_left[k];
		core.corpse_max_meals[k] = max_meals[k];
		core.corpse_index.emplace(handles[k], k);
	}
}

void ColonySim::set_houses(const PackedInt64Array &handles, const PackedVector3Array &doors,
		const PackedVector3Array &normals, const PackedInt32Array &living) {
	barrier();
	for (HouseEntry &h : core.houses) {
		h.valid = false;
	}
	const int n = (int)std::min(std::min(handles.size(), doors.size()), std::min(normals.size(), living.size()));
	for (int k = 0; k < n; k++) {
		const int slot = core.house_slot(handles[k], false);
		if (slot < 0) {
			continue;
		}
		HouseEntry &h = core.houses[slot];
		h.valid = true;
		h.door_x = (float)doors[k].x;
		h.door_z = (float)doors[k].z;
		h.normal_x = (float)normals[k].x;
		h.normal_z = (float)normals[k].z;
		h.living = living[k];
	}
}

void ColonySim::set_danger_zones(const PackedFloat32Array &zones) {
	barrier();
	constexpr int W = 13;
	const int n = (int)(zones.size() / W);
	core.zones.resize(n);
	const float *z = zones.ptr();
	for (int k = 0; k < n; k++) {
		const float *q = z + k * W;
		Zone &o = core.zones[k];
		o.cx = q[0];
		o.cz = q[1];
		o.r = q[2];
		o.active = q[3] != 0.0f;
		o.live_cx = q[4];
		o.live_cz = q[5];
		o.live_r = q[6];
		o.arc_half = q[7];
		o.dir_x = q[8];
		o.dir_y = q[9];
		o.dir_z = q[10];
		o.feet = q[11];
		o.lane_half = q[12];
	}
}

void ColonySim::set_surge(bool surging, const PackedVector3Array &targets) {
	barrier();
	core.surging = surging;
	const int n = (int)targets.size();
	core.surge_in_x.resize(n);
	core.surge_in_z.resize(n);
	for (int k = 0; k < n; k++) {
		const Vector3 t = targets[k];
		const bool empty = !std::isfinite((float)t.x);
		core.surge_in_x[k] = empty ? INF : (float)t.x;
		core.surge_in_z[k] = empty ? INF : (float)t.z;
	}
}

void ColonySim::set_surge_point(const Vector3 &at) {
	barrier();
	core.surge_at = std::isfinite((float)at.x) && std::isfinite((float)at.z);
	if (core.surge_at) {
		core.surge_px = (float)at.x;
		core.surge_pz = (float)at.z;
	}
}

void ColonySim::refresh_surge_targets(const PackedInt64Array &slots) {
	barrier();
	refresh_targets(core, slots.ptr(), (int)slots.size());
}

void ColonySim::clear_surge_targets() {
	barrier();
	clear_targets(core);
}

// ---------------------------------------------------------------------- the frame

ColonySim::~ColonySim() {
	// Never release core or the grid owner under a worker. No upload on teardown.
	if (task >= 0) WorkerThreadPool::get_singleton()->wait_for_task_completion(task);
}

void ColonySim::prepare(void *instance) {
	auto *self = static_cast<ColonySim *>(instance);
	if (!self->measure_prepare) {
		prepare_colony(self->core, self->step_delta);
		return;
	}
	const auto start = std::chrono::steady_clock::now();
	prepare_colony(self->core, self->step_delta);
	self->prepare_us = std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now() - start).count();
}

void ColonySim::begin_step(double delta, const Ref<TownTargets> &snapshot, bool measure) {
	barrier();
	ERR_FAIL_COND(snapshot.is_null());
	pending = snapshot;
	step_delta = float(delta);
	measure_prepare = measure;
	prepare_us = 0;
	// At small populations there is less work than the cost of waking a worker.
	if (core.rats.count >= 400) {
		task = WorkerThreadPool::get_singleton()->add_native_task(prepare, this, true);
	}
}

int64_t ColonySim::finish_step() {
	if (pending.is_null()) return 0;
	int64_t wait_us = 0;
	if (task >= 0) {
		std::chrono::steady_clock::time_point start;
		if (measure_prepare) start = std::chrono::steady_clock::now();
		WorkerThreadPool::get_singleton()->wait_for_task_completion(task);
		if (measure_prepare) {
			wait_us = std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now() - start).count();
		}
		task = -1;
	} else {
		prepare_colony(core, step_delta);
	}
	Ref<TownTargets> snapshot = pending;
	pending.unref();
	snapshot->submit(this);
	finish_colony(core, step_delta);
	upload();
	return wait_us;
}

void ColonySim::step(double delta) {
	barrier();
	step_colony(core, (float)delta);
	upload();
}

bool ColonySim::has_events() const {
	barrier();
	return !core.events.empty();
}

Dictionary ColonySim::flush_events() {
	barrier();
	Events &e = core.events;
	Dictionary d;
	d["bite_folk"] = to_packed<int64_t, PackedInt64Array>(e.bite_folk);
	d["bite_rats"] = to_packed<int32_t, PackedInt32Array>(e.bite_rats);
	d["bite_breed"] = to_packed<uint8_t, PackedByteArray>(e.bite_breed);
	d["bite_grown"] = to_packed<uint8_t, PackedByteArray>(e.bite_grown);
	d["bite_at"] = xz_to_vec3(e.bite_at);
	d["bite_dir"] = xz_to_vec3(e.bite_dir);
	d["bite_chunk"] = core.bite_chunk;
	d["bite_rate"] = core.bite_rate;
	d["house_bites"] = to_packed<int64_t, PackedInt64Array>(e.house_bites);
	d["house_bite_rats"] = to_packed<int32_t, PackedInt32Array>(e.house_bite_rats);
	d["meals"] = to_packed<int64_t, PackedInt64Array>(e.meals);
	d["births"] = xz_to_vec3(e.births);
	d["matured_rats"] = to_packed<int32_t, PackedInt32Array>(e.matured_rats);
	d["maturings"] = xz_to_vec3(e.maturings);
	d["dead_rats"] = to_packed<int32_t, PackedInt32Array>(e.dead_rats);
	d["deaths"] = xz_to_vec3(e.deaths);
	d["death_was_pup"] = to_packed<uint8_t, PackedByteArray>(e.death_was_pup);
	d["death_breed"] = to_packed<uint8_t, PackedByteArray>(e.death_breed);
	// Kings grown by a meal: where, and the meals in it so far (as y).
	PackedVector3Array grew;
	grew.resize((int64_t)(e.grew.size() / 3));
	for (int k = 0; k < (int)grew.size(); k++) {
		grew.set(k, Vector3(e.grew[3 * k], e.grew[3 * k + 2], e.grew[3 * k + 1]));
	}
	d["grew"] = grew;
	d["counts_changed"] = e.counts_changed;
	e.clear();
	return d;
}

// ---------------------------------------------------------------------- rats by id

int ColonySim::add_rat(bool pup, const Vector3 &position, int breed) {
	barrier();
	Rats &r = core.rats;
	if (r.count >= MAX_RATS) {
		return -1;
	}
	if (r.count >= r.cap) {
		core.grow(r.cap * 2);
	}
	float x = (float)position.x;
	float z = (float)position.z;
	core.nav.resolve(x, z);
	const Params &p = core.params;
	const int i = r.push();
	r.pos_x[i] = x;
	r.pos_z[i] = z;
	r.vel_x[i] = 0.0f;
	r.vel_z[i] = 0.0f;
	r.yaw[i] = core.rng.randf() * TAU;
	r.rank[i] = -1;
	r.pool_rank[i] = -1;
	r.lane[i] = core.rng.range(-1.0f, 1.0f);
	r.blocked[i] = 0;
	r.via_d[i] = -1.0f;
	r.swarm_x[i] = INF;
	r.swarm_z[i] = INF;
	r.tgt[i] = -1;
	r.goal_x[i] = x;
	r.goal_z[i] = z;
	r.bite_cd[i] = core.rng.randf() * p.bite_cooldown;
	r.maturity[i] = pup ? p.pup_maturity : 0.0f;
	r.breed_cd[i] = 0.0f;
	r.feed_left[i] = 0.0f;
	r.state_t[i] = 0.0f;
	r.knock_t[i] = 0.0f;
	r.knock_vx[i] = 0.0f;
	r.knock_vz[i] = 0.0f;
	r.air_t[i] = 0.0f;
	r.air_len[i] = 0.0f;
	r.air_h[i] = 0.0f;
	r.lunge_t[i] = INF;
	r.spawn_pop[i] = pup ? 0.34f : 0.24f;
	r.phase[i] = core.rng.randf() * TAU;
	r.hurt_t[i] = 0.0f;
	r.is_pup[i] = pup ? 1 : 0;
	r.breed[i] = breed < 0 ? core.roll_breed() : (uint8_t)clampi(breed, 0, BREEDS - 1);
	r.grown[i] = 0;
	r.dart_t[i] = 0.0f;
	r.hp[i] = core.full_health(i);
	r.coat[i] = coat_of(core, i);
	r.state[i] = FOLLOW;
	r.raiding[i] = 0;
	r.escaping[i] = 0;
	r.house[i] = -1;
	r.corpse[i] = 0;
	r.breed_count[r.breed[i]]++;
	if (pup) {
		r.pup_count++;
	} else {
		r.adult_count++;
		r.breed_adults[r.breed[i]]++;
	}
	core.dirty_layout = true;
	return r.id[i];
}

int ColonySim::rat_breed(int rat_id) const {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_V_MSG(i < 0, -1, "ColonySim: no rat with that id.");
	return core.rats.breed[i];
}

void ColonySim::set_rat_breed(int rat_id, int breed) {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_MSG(i < 0, "ColonySim: no rat with that id.");
	Rats &r = core.rats;
	const uint8_t was = r.breed[i];
	const uint8_t now = (uint8_t)clampi(breed, 0, BREEDS - 1);
	const float before = core.full_health(i);
	r.breed_count[was] = std::max(0, r.breed_count[was] - 1);
	r.breed_count[now]++;
	if (r.is_pup[i] == 0) {
		r.breed_adults[was] = std::max(0, r.breed_adults[was] - 1);
		r.breed_adults[now]++;
	}
	r.breed[i] = now;
	r.dart_t[i] = 0.0f;
	if (now != BRUTE) {
		r.grown[i] = 0; // only a Brute grows
	}
	// Keeps its wounds as a share of its health.
	r.hp[i] *= core.full_health(i) / std::max(0.001f, before);
}

PackedInt32Array ColonySim::breed_counts(bool adults_only) const {
	barrier();
	PackedInt32Array out;
	out.resize(BREEDS);
	for (int b = 0; b < BREEDS; b++) {
		out.set(b, adults_only ? core.rats.breed_adults[b] : core.rats.breed_count[b]);
	}
	return out;
}

void ColonySim::leap(int rat_id, const Vector3 &from, const Vector3 &to, float time, float height) {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_MSG(i < 0, "ColonySim: no rat with that id.");
	Rats &r = core.rats;
	if (r.state[i] >= FUNNEL_IN || r.state[i] == RAID_GO) {
		return;
	}
	float fx = (float)from.x;
	float fz = (float)from.z;
	if (std::isfinite(fx) && std::isfinite(fz)) {
		core.nav.resolve(fx, fz);
		r.pos_x[i] = fx;
		r.pos_z[i] = fz;
	}
	const float t = std::max(0.05f, time);
	const float dx = (float)to.x - r.pos_x[i];
	const float dz = (float)to.z - r.pos_z[i];
	r.air_t[i] = 0.0f;
	r.air_len[i] = t;
	r.air_h[i] = -std::max(0.05f, height);
	r.knock_t[i] = t;
	r.knock_vx[i] = dx / t;
	r.knock_vz[i] = dz / t;
	if (dx * dx + dz * dz > 1e-6f) {
		r.yaw[i] = std::atan2(dx, dz);
	}
	r.lunge_t[i] = INF;
	r.dart_t[i] = -DART_REST;
	r.tgt[i] = -1;
	if (r.state[i] == FEED) {
		r.state[i] = FOLLOW;
		r.corpse[i] = 0;
	}
	core.leaps++;
}

PackedInt32Array ColonySim::nearest_of_breed(int breed, const Vector3 &at, float reach, int most) const {
	barrier();
	const Rats &r = core.rats;
	const float ax = (float)at.x;
	const float az = (float)at.z;
	const float r2 = reach * reach;
	std::vector<std::pair<float, int32_t>> near;
	for (int i = 0; i < r.count; i++) {
		if (r.breed[i] != breed || r.is_pup[i] != 0 || r.state[i] >= RAID_GO || r.knock_t[i] > 0.0f) {
			continue;
		}
		const float dx = r.pos_x[i] - ax;
		const float dz = r.pos_z[i] - az;
		const float d2 = dx * dx + dz * dz;
		if (d2 <= r2) {
			near.emplace_back(d2, r.id[i]);
		}
	}
	const int n = std::min((int)near.size(), std::max(0, most));
	std::partial_sort(near.begin(), near.begin() + n, near.end());
	PackedInt32Array out;
	out.resize(n);
	for (int k = 0; k < n; k++) {
		out.set(k, near[k].second);
	}
	return out;
}

PackedByteArray ColonySim::rat_density(const Vector3 &center, float cell, int size) const {
	barrier();
	PackedByteArray out;
	size = clampi(size, 1, 256);
	out.resize((int64_t)size * size);
	out.fill(0);
	uint8_t *o = out.ptrw();
	const Rats &r = core.rats;
	const float inv = 1.0f / std::max(0.05f, cell);
	const float half = 0.5f * (float)size;
	for (int i = 0; i < r.count; i++) {
		if (r.state[i] >= FUNNEL_IN) {
			continue;
		}
		const int cx = floori(((r.pos_x[i] - (float)center.x) * inv) + half);
		const int cz = floori(((r.pos_z[i] - (float)center.z) * inv) + half);
		if (cx < 0 || cz < 0 || cx >= size || cz >= size) {
			continue;
		}
		uint8_t &v = o[cz * size + cx];
		if (v < 255) {
			v++;
		}
	}
	return out;
}

void ColonySim::set_rat_grown(int rat_id, int meals) {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_MSG(i < 0, "ColonySim: no rat with that id.");
	Rats &r = core.rats;
	if (r.breed[i] != BRUTE || r.is_pup[i] != 0) {
		return;
	}
	const float before = core.full_health(i);
	r.grown[i] = (uint8_t)clampi(meals, 0, std::max(0, core.params.king_most));
	r.hp[i] = std::fmax(0.01f, r.hp[i] + core.full_health(i) - before);
}

PackedInt32Array ColonySim::grown_counts() const {
	barrier();
	PackedInt32Array out;
	const int most = core.params.king_most;
	out.resize(most + 1);
	out.fill(0);
	const Rats &r = core.rats;
	for (int i = 0; i < r.count; i++) {
		if (r.breed[i] == BRUTE && r.is_pup[i] == 0) {
			const int g = std::min((int)r.grown[i], most);
			out.set(g, out[g] + 1);
		}
	}
	return out;
}

void ColonySim::relayout() {
	barrier();
	core.dirty_layout = true;
}

int ColonySim::outdoor_count() const {
	barrier();
	const Rats &r = core.rats;
	int n = 0;
	for (int i = 0; i < r.count; i++) {
		if (r.state[i] < FUNNEL_IN) {
			n++;
		}
	}
	return n;
}

// Each Band counts a rat at most once, even in overlapping ranks. Walk the
// dense rat arrays in rat_ids() order so rout lures still pick the same Adults.
Dictionary ColonySim::weigh_contacts(const Array &fighters, const PackedFloat64Array &reach,
			const Vector3 &lead, double surge_squared, const PackedFloat32Array &weights,
			const Dictionary &scattered, const PackedVector3Array &giants, double giant_weight) const {
	barrier();
	const int bands = fighters.size();
	ERR_FAIL_COND_V(reach.size() != bands || weights.size() < BREEDS, Dictionary());
	struct Rank {
		std::vector<Vector3> points;
		PackedInt32Array adults;
		double squared = 0;
	};
	std::vector<Rank> ranks(bands);
	PackedInt32Array counts;
	PackedFloat64Array loads;
	counts.resize(bands);
	counts.fill(0);
	loads.resize(bands);
	loads.fill(0);
	for (int b = 0; b < bands; ++b) {
		const PackedVector3Array points = fighters[b];
		ranks[b].squared = reach[b] * reach[b];
		for (int k = 0; k < points.size(); ++k) {
			const Vector3 at = points[k];
			// Preserve the old follower-hash rejection, including its float radius.
			if (!giants.is_empty() || nearest_follower(at, (float)reach[b]).is_finite()) {
				ranks[b].points.push_back(at);
			}
		}
	}
	double surge = 0;
	const Rats &r = core.rats;
	const bool scattering = !scattered.is_empty();
	for (int i = 0; i < r.count + giants.size(); ++i) {
		const bool giant = i >= r.count;
		if (!giant && r.state[i] >= FUNNEL_IN) continue;
		const Vector3 at = giant ? giants[i - r.count] : Vector3(r.pos_x[i], 0, r.pos_z[i]);
		const double weight = giant ? giant_weight :
				(r.is_pup[i] || (scattering && scattered.has(r.id[i])) ? 0 : weights[r.breed[i]]);
		if (at.distance_squared_to(lead) <= surge_squared) surge += weight;
		for (int b = 0; b < bands; ++b) {
			Rank &rank = ranks[b];
			for (const Vector3 &point : rank.points) {
				if (at.distance_squared_to(point) > rank.squared) continue;
				loads[b] += weight;
				if (!giant) {
					counts[b]++;
					if (weight > 0) rank.adults.append(r.id[i]);
				}
				break;
			}
		}
	}
	Array adults;
	for (const Rank &rank : ranks) adults.append(rank.adults);
	Dictionary out;
	out["surge"] = surge;
	out["weights"] = loads;
	out["counts"] = counts;
	out["adults"] = adults;
	return out;
}

PackedInt32Array ColonySim::rat_ids() const {
	barrier();
	PackedInt32Array out;
	out.resize(core.rats.count);
	if (core.rats.count > 0) {
		std::memcpy(out.ptrw(), core.rats.id.data(), (size_t)core.rats.count * sizeof(int32_t));
	}
	return out;
}

Vector3 ColonySim::rat_position(int rat_id) const {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_V_MSG(i < 0, Vector3(), "ColonySim: no rat with that id.");
	return Vector3(core.rats.pos_x[i], 0.0f, core.rats.pos_z[i]);
}

void ColonySim::set_rat_position(int rat_id, const Vector3 &position) {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_MSG(i < 0, "ColonySim: no rat with that id.");
	core.rats.pos_x[i] = (float)position.x;
	core.rats.pos_z[i] = (float)position.z;
	core.steering[i].owner = 0;
}

float ColonySim::rat_hp(int rat_id) const {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_V_MSG(i < 0, 0.0f, "ColonySim: no rat with that id.");
	return core.rats.hp[i];
}

void ColonySim::set_rat_hp(int rat_id, float hp) {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_MSG(i < 0, "ColonySim: no rat with that id.");
	core.rats.hp[i] = hp;
}

float ColonySim::rat_maturity(int rat_id) const {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_V_MSG(i < 0, 0.0f, "ColonySim: no rat with that id.");
	return core.rats.maturity[i];
}

void ColonySim::set_rat_maturity(int rat_id, float maturity) {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_MSG(i < 0, "ColonySim: no rat with that id.");
	core.rats.maturity[i] = maturity;
}

bool ColonySim::rat_is_pup(int rat_id) const {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_V_MSG(i < 0, false, "ColonySim: no rat with that id.");
	return core.rats.is_pup[i] != 0;
}

int ColonySim::rat_state(int rat_id) const {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_V_MSG(i < 0, -1, "ColonySim: no rat with that id.");
	return core.rats.state[i];
}

Dictionary ColonySim::rat_info(int rat_id) const {
	barrier();
	Dictionary d;
	const int i = index_of(rat_id);
	if (i < 0) {
		return d;
	}
	const Rats &r = core.rats;
	d["id"] = rat_id;
	d["position"] = Vector3(r.pos_x[i], 0.0f, r.pos_z[i]);
	d["velocity"] = Vector3(r.vel_x[i], 0.0f, r.vel_z[i]);
	d["yaw"] = r.yaw[i];
	d["hp"] = r.hp[i];
	d["maturity"] = r.maturity[i];
	d["is_pup"] = r.is_pup[i] != 0;
	d["breed"] = (int)r.breed[i];
	d["grown"] = (int)r.grown[i];
	d["size"] = core.scale_of(i);
	d["leaping"] = r.air_h[i] < 0.0f && r.air_len[i] > 0.0f;
	d["dart"] = r.dart_t[i];
	d["state"] = (int)r.state[i];
	d["surge_slot"] = r.tgt[i];
	d["hurt"] = r.hurt_t[i];
	d["spawn_pop"] = r.spawn_pop[i];
	d["raiding"] = r.raiding[i] != 0;
	d["house"] = (r.house[i] >= 0 && r.house[i] < (int)core.houses.size()) ? core.houses[r.house[i]].handle : (int64_t)0;
	d["corpse"] = r.corpse[i];
	d["bite_cooldown"] = r.bite_cd[i];
	d["knock"] = r.knock_t[i];
	d["rank"] = r.rank[i];
	d["blocked"] = r.blocked[i] != 0;
	if (r.state[i] == FOLLOW && r.tgt[i] < 0) {
		const FollowAim aim = follow_aim(core, i);
		d["follow_goal"] = Vector3(aim.gx, 0.0f, aim.gz);
		d["pooled"] = aim.pooled;
	}
	return d;
}

PackedInt32Array ColonySim::lure_adults(const Vector3 &from, const Vector3 &to, float width, int limit) {
	barrier();
	PackedInt32Array ids;
	const Vector3 span = to - from;
	const float length2 = std::max(0.001f, span.length_squared());
	auto &r = core.rats;
	for (int i = 0; i < r.count && ids.size() < limit && core.lures.size() < 64; ++i) {
		if (r.is_pup[i] || r.state[i] > FEED || core.lures.count(r.id[i])) continue;
		const Vector3 pos(r.pos_x[i], 0, r.pos_z[i]);
		const float t = clampf((pos - from).dot(span) / length2, 0.0f, 1.0f);
		if (pos.distance_squared_to(from + span * t) > width * width) continue;
		r.state[i] = FOLLOW;
		r.corpse[i] = 0;
		r.tgt[i] = -1;
		core.lures.emplace(r.id[i], std::make_pair(from.x, from.z));
		ids.push_back(r.id[i]);
	}
	return ids;
}

// Only landings and retirements cross the script boundary.
void ColonySim::set_net(int64_t id, const Vector3 &at, float radius) {
	barrier();
	if (radius > 0) core.nets[id] = { at.x, at.z, radius * radius };
	else core.nets.erase(id);
}

void ColonySim::lure_goal(int id, const Vector3 &goal) {
	barrier();
	auto it = core.lures.find(id);
	if (it != core.lures.end()) it->second = { goal.x, goal.z };
}

void ColonySim::release_lure(int id) {
	barrier();
	core.lures.erase(id);
}

bool ColonySim::damage_rat(int rat_id, float damage) {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_V_MSG(i < 0, false, "ColonySim: no rat with that id.");
	return damage_at(core, i, damage);
}

void ColonySim::kill_rat(int rat_id) {
	barrier();
	const int i = index_of(rat_id);
	ERR_FAIL_COND_MSG(i < 0, "ColonySim: no rat with that id.");
	kill_at(core, i);
}

// One pass through exposed followers for an arc, circle or trail. Gather
// stable ids first: kill_at swaps the last slot into the hole. Death events
// and their positions must retain the old rat_ids() encounter order.
PackedVector3Array ColonySim::kill_in_marks(const PackedVector3Array &centres, double radius,
		const Vector3 &direction, double half, double feet) {
	barrier();
	PackedVector3Array dead;
	const Rats &r = core.rats;
	if (centres.is_empty() || r.count == 0) return dead;
	const Vector3 *marks = centres.ptr();
	const int n = int(centres.size());
	const double r2 = radius * radius;
	std::vector<int> victims;
	for (int i = 0; i < r.count; ++i) {
		if (r.state[i] >= FUNNEL_IN) continue;
		const float x = r.pos_x[i], z = r.pos_z[i];
		for (int j = 0; j < n; ++j) {
			const Vector3 &at = marks[j];
			if (half >= 0.0) {
				if (!arc_contains(at.x, at.z, direction.x, direction.y, direction.z,
						float(radius), float(half), float(feet), x, z)) continue;
			} else {
				const double dx = double(x) - at.x, dz = double(z) - at.z;
				if (dx * dx + dz * dz > r2) continue;
			}
			victims.push_back(r.id[i]);
			break;
		}
	}
	return kill_marked(victims);
}

// The Executioner sweeps only the strip travelled this tick. Project onto
// the unnormalised segment so the first and last edges are square.
PackedVector3Array ColonySim::kill_in_lane(const Vector3 &start, const Vector3 &end, double half_width) {
	barrier();
	const double dx = end.x - start.x, dz = end.z - start.z;
	const double length2 = dx * dx + dz * dz;
	if (length2 == 0.0) return {};
	const double side2 = half_width * half_width * length2;
	const Rats &r = core.rats;
	std::vector<int> victims;
	for (int i = 0; i < r.count; ++i) {
		if (r.state[i] >= FUNNEL_IN) continue;
		const double x = r.pos_x[i] - start.x, z = r.pos_z[i] - start.z;
		const double along = x * dx + z * dz;
		const double across = x * dz - z * dx;
		if (along >= 0.0 && along <= length2 && across * across <= side2)
			victims.push_back(r.id[i]);
	}
	return kill_marked(victims);
}

PackedVector3Array ColonySim::kill_marked(const std::vector<int> &victims) {
	const Rats &r = core.rats;
	PackedVector3Array dead;
	if (victims.empty()) return dead;
	dead.resize(victims.size());
	Vector3 *positions = dead.ptrw();
	for (int id : victims) {
		const int i = index_of(id);
		*positions++ = Vector3(r.pos_x[i], 0.0f, r.pos_z[i]);
		kill_at(core, i);
	}
	return dead;
}

PackedVector3Array ColonySim::rat_positions(bool pups) const {
	barrier();
	PackedVector3Array out;
	const Rats &r = core.rats;
	for (int i = 0; i < r.count; i++) {
		if ((r.is_pup[i] != 0) == pups) {
			out.push_back(Vector3(r.pos_x[i], 0.0f, r.pos_z[i]));
		}
	}
	return out;
}

// ---------------------------------------------------------------------- Hide & Raid

void ColonySim::hide_all_in(int64_t house, const Vector3 &door, const Vector3 &normal) {
	barrier();
	plaag::hide_all_in(core, house, (float)door.x, (float)door.z, (float)normal.x, (float)normal.z);
}

void ColonySim::pour_all_out(int64_t house, const Vector3 &door, const Vector3 &normal) {
	barrier();
	plaag::pour_all_out(core, house, (float)door.x, (float)door.z, (float)normal.x, (float)normal.z);
}

int ColonySim::raid_available_count() const {
	barrier();
	return plaag::raid_available_count(core);
}

int ColonySim::start_raid(int64_t house, const Vector3 &door, const Vector3 &normal, int max_n, float duration) {
	barrier();
	return plaag::start_raid(core, house, (float)door.x, (float)door.z, (float)normal.x, (float)normal.z, max_n, duration);
}

PackedInt64Array ColonySim::raid_house_handles() const {
	barrier();
	return to_packed<int64_t, PackedInt64Array>(plaag::raid_house_handles(core));
}

int ColonySim::raiders_inside() const {
	barrier();
	return plaag::raiders_inside(core);
}

// ---------------------------------------------------------------------- queries and strikes

// Pickups and steering need just the closest point. Use the same hash,
// tie order and inclusion test without building a Dictionary for each query.
Vector3 ColonySim::nearest_follower(const Vector3 &center, float radius) const {
	barrier();
	const CrowdResult q = plaag::query_crowd(core, (float)center.x, (float)center.z, radius);
	return q.count > 0 ? Vector3(q.nearest_x, 0.0f, q.nearest_z) : Vector3(INF, INF, INF);
}

PackedVector3Array ColonySim::mote_pickups(const PackedVector3Array &points, float radius) const {
	barrier();
	PackedVector3Array mouths;
	mouths.resize(points.size());
	Vector3 *out = mouths.ptrw();
	for (int i = 0; i < points.size(); ++i) {
		out[i] = nearest_follower(points[i], radius);
	}
	return mouths;
}

Dictionary ColonySim::query_crowd(const Vector3 &center, float radius) const {
	barrier();
	const CrowdResult q = plaag::query_crowd(core, (float)center.x, (float)center.z, radius);
	Dictionary d;
	d["count"] = q.count;
	d["centre"] = q.count > 0 ? Vector3(q.centre_x, 0.0f, q.centre_z) : center;
	d["nearest"] = q.count > 0 ? Vector3(q.nearest_x, 0.0f, q.nearest_z) : Vector3(INF, INF, INF);
	d["nearest_d2"] = q.nearest_d2;
	return d;
}

int ColonySim::hit_circles(const PackedVector3Array &centres, float radius, float damage) {
	barrier();
	std::vector<std::pair<float, float>> marks;
	marks.reserve(centres.size());
	for (int i = 0; i < centres.size(); ++i) {
		const Vector3 &at = centres[i];
		marks.emplace_back(at.x, at.z);
	}
	return plaag::hit_circles(core, marks, radius, damage);
}

int ColonySim::hit_circle(const Vector3 &center, float radius, bool pups_only, float damage) {
	barrier();
	return plaag::hit_circle(core, (float)center.x, (float)center.z, radius, pups_only, damage);
}

int ColonySim::hit_arc(const Vector3 &origin, const Vector3 &dir, float radius, float half_angle, float feet_radius, bool pups_only, float damage) {
	barrier();
	return plaag::hit_arc(core, (float)origin.x, (float)origin.z, (float)dir.x, (float)dir.y, (float)dir.z,
			radius, half_angle, feet_radius, pups_only, damage);
}

int ColonySim::sweep_arc(const Vector3 &origin, const Vector3 &dir, float radius, float half_angle, float feet_radius, float strength, float pup_damage) {
	barrier();
	return plaag::sweep_arc(core, (float)origin.x, (float)origin.z, (float)dir.x, (float)dir.y, (float)dir.z,
			radius, half_angle, feet_radius, strength, pup_damage);
}

int ColonySim::knockback_circle(const Vector3 &from, float radius, float strength, bool kill_pups, float pup_damage) {
	barrier();
	return plaag::knockback_circle(core, (float)from.x, (float)from.z, radius, strength, kill_pups, pup_damage);
}

PackedVector3Array ColonySim::blast(const Vector3 &at, float core, int most, float ring, float strength, const Vector3 &ahead, float half) {
	barrier();
	PackedVector3Array out;
	for (const auto &p : plaag::blast(this->core, (float)at.x, (float)at.z, core, most, ring, strength, (float)ahead.x, (float)ahead.z, half)) {
		out.push_back(Vector3(p.first, 0.0f, p.second));
	}
	return out;
}

bool ColonySim::hit_one_near(const Vector3 &at, float radius, float damage) {
	barrier();
	return plaag::hit_one_near(core, (float)at.x, (float)at.z, radius, damage);
}

PackedVector3Array ColonySim::sample_adult_positions(int max_out) {
	barrier();
	PackedVector3Array out;
	const Rats &r = core.rats;
	if (r.count == 0 || max_out <= 0) {
		return out;
	}
	const int step_i = std::max(1, r.count / max_out);
	int i = (int)(core.rng.next() % (uint32_t)step_i);
	while (i < r.count && out.size() < max_out) {
		if (r.is_pup[i] == 0 && r.state[i] < FUNNEL_IN) {
			out.push_back(Vector3(r.pos_x[i], 0.0f, r.pos_z[i]));
		}
		i += step_i;
	}
	return out;
}

Array ColonySim::random_runner() {
	barrier();
	Array out;
	const Rats &r = core.rats;
	if (r.count == 0) {
		return out;
	}
	const int i = (int)(core.rng.next() % (uint32_t)r.count);
	if (r.state[i] >= FUNNEL_IN) {
		return out;
	}
	out.push_back(Vector3(r.pos_x[i], 0.0f, r.pos_z[i]));
	out.push_back(Vector3(r.vel_x[i], 0.0f, r.vel_z[i]));
	out.push_back(r.is_pup[i] != 0);
	return out;
}

Dictionary ColonySim::follow_state() const {
	barrier();
	const FollowState &fs = core.follow;
	Dictionary d;
	d["pooled"] = fs.pooled;
	d["stopped"] = fs.stopped;
	d["drained"] = fs.drained;
	d["density"] = core.plan.density;
	d["pool_radius"] = fs.ranked > 0 ? pool_radius(core.plan, fs.ranked - 1) : 0.0f;
	d["pool_rings"] = (int)core.plan.ring_area.size();
	d["ranked"] = fs.ranked;
	d["trail"] = core.trail.head_d - fs.start_d;
	d["last_s"] = fs.ranked > 0 && (int)core.plan.s.size() >= fs.ranked ? core.plan.s[fs.ranked - 1] : 0.0f;
	return d;
}

// ---------------------------------------------------------------------- bindings

void ColonySim::_bind_methods() {
	ClassDB::bind_method(D_METHOD("begin_step", "delta", "snapshot", "measure"), &ColonySim::begin_step, DEFVAL(false));
	ClassDB::bind_method(D_METHOD("last_prepare_us"), &ColonySim::last_prepare_us);
	ClassDB::bind_method(D_METHOD("finish_step"), &ColonySim::finish_step);
	ClassDB::bind_method(D_METHOD("configure", "params"), &ColonySim::configure);
	ClassDB::bind_method(D_METHOD("set_multimeshes", "adults", "pups"), &ColonySim::set_multimeshes);
	ClassDB::bind_method(D_METHOD("set_breed_multimeshes", "meshes"), &ColonySim::set_breed_multimeshes);
	ClassDB::bind_method(D_METHOD("set_nav_grid_from_native", "ops", "patch"), &ColonySim::set_nav_grid_from_native, DEFVAL(false));
	ClassDB::bind_static_method("ColonySim", D_METHOD("pocket_sealed", "solid", "overlay", "size",
			"origin", "cell", "lead", "min_cells", "min_reach"), &ColonySim::pocket_sealed);
	ClassDB::bind_method(D_METHOD("set_nav_grid", "grid"), &ColonySim::set_nav_grid);
	ClassDB::bind_method(D_METHOD("set_lead", "position", "velocity", "max_speed", "frenzy_mult"), &ColonySim::set_lead);
	ClassDB::bind_method(D_METHOD("set_townsfolk", "handles", "positions"), &ColonySim::set_townsfolk);
	ClassDB::bind_method(D_METHOD("set_corpses", "handles", "positions", "meals_left", "max_meals"), &ColonySim::set_corpses);
	ClassDB::bind_method(D_METHOD("set_houses", "handles", "doors", "normals", "living"), &ColonySim::set_houses);
	ClassDB::bind_method(D_METHOD("set_danger_zones", "zones"), &ColonySim::set_danger_zones);
	ClassDB::bind_method(D_METHOD("set_surge", "surging", "targets"), &ColonySim::set_surge);
	ClassDB::bind_method(D_METHOD("set_surge_point", "at"), &ColonySim::set_surge_point);
	ClassDB::bind_method(D_METHOD("refresh_surge_targets", "slots"), &ColonySim::refresh_surge_targets);
	ClassDB::bind_method(D_METHOD("clear_surge_targets"), &ColonySim::clear_surge_targets);

	ClassDB::bind_method(D_METHOD("step", "delta"), &ColonySim::step);
	ClassDB::bind_method(D_METHOD("has_events"), &ColonySim::has_events);
	ClassDB::bind_method(D_METHOD("flush_events"), &ColonySim::flush_events);

	ClassDB::bind_method(D_METHOD("add_rat", "pup", "position", "breed"), &ColonySim::add_rat, DEFVAL(-1));
	ClassDB::bind_method(D_METHOD("rat_breed", "id"), &ColonySim::rat_breed);
	ClassDB::bind_method(D_METHOD("set_rat_breed", "id", "breed"), &ColonySim::set_rat_breed);
	ClassDB::bind_method(D_METHOD("breed_counts", "adults_only"), &ColonySim::breed_counts, DEFVAL(false));
	ClassDB::bind_method(D_METHOD("darts"), &ColonySim::darts);
	ClassDB::bind_method(D_METHOD("leaps"), &ColonySim::leaps);
	ClassDB::bind_method(D_METHOD("king_meals"), &ColonySim::king_meals);
	ClassDB::bind_method(D_METHOD("leap", "id", "from", "to", "time", "height"), &ColonySim::leap);
	ClassDB::bind_method(D_METHOD("nearest_of_breed", "breed", "at", "reach", "most"), &ColonySim::nearest_of_breed);
	ClassDB::bind_method(D_METHOD("rat_density", "center", "cell", "size"), &ColonySim::rat_density);
	ClassDB::bind_method(D_METHOD("grown_counts"), &ColonySim::grown_counts);
	ClassDB::bind_method(D_METHOD("set_rat_grown", "id", "meals"), &ColonySim::set_rat_grown);
	ClassDB::bind_method(D_METHOD("relayout"), &ColonySim::relayout);
	ClassDB::bind_method(D_METHOD("rat_count"), &ColonySim::rat_count);
	ClassDB::bind_method(D_METHOD("adult_count"), &ColonySim::adult_count);
	ClassDB::bind_method(D_METHOD("pup_count"), &ColonySim::pup_count);
	ClassDB::bind_method(D_METHOD("outdoor_count"), &ColonySim::outdoor_count);
	ClassDB::bind_method(D_METHOD("feed_progress", "corpse"), &ColonySim::feed_progress);
	ClassDB::bind_method(D_METHOD("active_feeders"), &ColonySim::active_feeders);
	ClassDB::bind_method(D_METHOD("max_corpse_eaten"), &ColonySim::max_corpse_eaten);
	ClassDB::bind_method(D_METHOD("weigh_contacts", "fighters", "reach", "lead", "surge_squared",
			"weights", "scattered", "giants", "giant_weight"), &ColonySim::weigh_contacts);
	ClassDB::bind_method(D_METHOD("rat_ids"), &ColonySim::rat_ids);
	ClassDB::bind_method(D_METHOD("lure_adults", "from", "to", "width", "limit"), &ColonySim::lure_adults);
	ClassDB::bind_method(D_METHOD("set_net", "id", "at", "radius"), &ColonySim::set_net);
	ClassDB::bind_method(D_METHOD("lure_goal", "id", "goal"), &ColonySim::lure_goal);
	ClassDB::bind_method(D_METHOD("release_lure", "id"), &ColonySim::release_lure);
	ClassDB::bind_method(D_METHOD("has_rat", "id"), &ColonySim::has_rat);
	ClassDB::bind_method(D_METHOD("rat_position", "id"), &ColonySim::rat_position);
	ClassDB::bind_method(D_METHOD("set_rat_position", "id", "position"), &ColonySim::set_rat_position);
	ClassDB::bind_method(D_METHOD("rat_hp", "id"), &ColonySim::rat_hp);
	ClassDB::bind_method(D_METHOD("set_rat_hp", "id", "hp"), &ColonySim::set_rat_hp);
	ClassDB::bind_method(D_METHOD("rat_maturity", "id"), &ColonySim::rat_maturity);
	ClassDB::bind_method(D_METHOD("set_rat_maturity", "id", "maturity"), &ColonySim::set_rat_maturity);
	ClassDB::bind_method(D_METHOD("rat_is_pup", "id"), &ColonySim::rat_is_pup);
	ClassDB::bind_method(D_METHOD("rat_state", "id"), &ColonySim::rat_state);
	ClassDB::bind_method(D_METHOD("rat_info", "id"), &ColonySim::rat_info);
	ClassDB::bind_method(D_METHOD("damage_rat", "id", "damage"), &ColonySim::damage_rat);
	ClassDB::bind_method(D_METHOD("kill_rat", "id"), &ColonySim::kill_rat);
	ClassDB::bind_method(D_METHOD("kill_in_lane", "start", "end", "half_width"), &ColonySim::kill_in_lane);
	ClassDB::bind_method(D_METHOD("kill_in_marks", "centres", "radius", "direction", "half", "feet"), &ColonySim::kill_in_marks);
	ClassDB::bind_method(D_METHOD("rat_positions", "pups"), &ColonySim::rat_positions);

	ClassDB::bind_method(D_METHOD("hide_all_in", "house", "door", "normal"), &ColonySim::hide_all_in);
	ClassDB::bind_method(D_METHOD("pour_all_out", "house", "door", "normal"), &ColonySim::pour_all_out);
	ClassDB::bind_method(D_METHOD("raid_available_count"), &ColonySim::raid_available_count);
	ClassDB::bind_method(D_METHOD("start_raid", "house", "door", "normal", "max_n", "duration"), &ColonySim::start_raid);
	ClassDB::bind_method(D_METHOD("raid_house_handles"), &ColonySim::raid_house_handles);
	ClassDB::bind_method(D_METHOD("raiders_inside"), &ColonySim::raiders_inside);

	ClassDB::bind_method(D_METHOD("mote_pickups", "points", "radius"), &ColonySim::mote_pickups);
	ClassDB::bind_method(D_METHOD("nearest_follower", "center", "radius"), &ColonySim::nearest_follower);
	ClassDB::bind_method(D_METHOD("query_crowd", "center", "radius"), &ColonySim::query_crowd);
	ClassDB::bind_method(D_METHOD("hit_circles", "centres", "radius", "damage"), &ColonySim::hit_circles);
	ClassDB::bind_method(D_METHOD("hit_circle", "center", "radius", "pups_only", "damage"), &ColonySim::hit_circle, DEFVAL(false), DEFVAL(1.0));
	ClassDB::bind_method(D_METHOD("hit_arc", "origin", "dir", "radius", "half_angle", "feet_radius", "pups_only", "damage"), &ColonySim::hit_arc, DEFVAL(false), DEFVAL(1.0));
	ClassDB::bind_method(D_METHOD("sweep_arc", "origin", "dir", "radius", "half_angle", "feet_radius", "strength", "pup_damage"), &ColonySim::sweep_arc, DEFVAL(1.0));
	ClassDB::bind_method(D_METHOD("blast", "at", "core", "most", "ring", "strength", "ahead", "half"), &ColonySim::blast, DEFVAL(Vector3()), DEFVAL(0.0));
	ClassDB::bind_method(D_METHOD("knockback_circle", "from", "radius", "strength", "kill_pups", "pup_damage"), &ColonySim::knockback_circle, DEFVAL(true), DEFVAL(1.0));
	ClassDB::bind_method(D_METHOD("hit_one_near", "at", "radius", "damage"), &ColonySim::hit_one_near, DEFVAL(1.0));
	ClassDB::bind_method(D_METHOD("sample_adult_positions", "max_out"), &ColonySim::sample_adult_positions, DEFVAL(64));
	ClassDB::bind_method(D_METHOD("random_runner"), &ColonySim::random_runner);
	ClassDB::bind_method(D_METHOD("follow_state"), &ColonySim::follow_state);

	BIND_CONSTANT(MAX_RATS);
	BIND_ENUM_CONSTANT(STATE_FOLLOW);
	BIND_ENUM_CONSTANT(STATE_FEED);
	BIND_ENUM_CONSTANT(STATE_RAID_GO);
	BIND_ENUM_CONSTANT(STATE_FUNNEL_IN);
	BIND_ENUM_CONSTANT(STATE_INSIDE);
	BIND_ENUM_CONSTANT(STATE_POUR_OUT);
}

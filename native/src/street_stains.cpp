#include "street_stains.h"

#include <godot_cpp/classes/rendering_server.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/math.hpp>

#include <algorithm>
#include <cmath>

using namespace godot;

void StreetStains::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup", "meshes", "total_slots", "cell", "most"), &StreetStains::setup);
	ClassDB::bind_method(D_METHOD("add", "at", "seed_value", "size"), &StreetStains::add, DEFVAL(1.0));
	ClassDB::bind_method(D_METHOD("clear"), &StreetStains::clear);
}

void StreetStains::setup(const Array &meshes, int total_slots, double cell, double most) {
	pools.clear();
	rids.clear();
	next_slot.clear();
	vis_count.clear();
	pool_cap.clear();
	lies.clear();
	cell_size = cell > 0.0 ? cell : 0.75;
	most_size = most;
	const int n = meshes.size();
	stride = total_slots > 0 ? total_slots : 1;
	pools.reserve(n);
	rids.reserve(n);
	next_slot.assign(n, 0);
	vis_count.assign(n, 0);
	pool_cap.reserve(n);
	int max_cap = 0;
	for (int i = 0; i < n; ++i) {
		Ref<MultiMesh> mm = meshes[i];
		pools.push_back(mm);
		rids.push_back(mm.is_valid() ? mm->get_rid() : RID());
		const int cap = mm.is_valid() ? mm->get_instance_count() : 0;
		pool_cap.push_back(cap);
		if (cap > max_cap) {
			max_cap = cap;
		}
	}
	stride = std::max(stride, max_cap);
	cell_of.assign(size_t(n) * size_t(stride), Vector2i());
	has_cell.assign(size_t(n) * size_t(stride), 0);
}

void StreetStains::clear() {
	lies.clear();
	std::fill(next_slot.begin(), next_slot.end(), 0);
	std::fill(vis_count.begin(), vis_count.end(), 0);
	std::fill(has_cell.begin(), has_cell.end(), uint8_t(0));
}

void StreetStains::add(Vector3 at, double seed_value, double size) {
	const int shapes = int(pools.size());
	if (shapes <= 0) {
		return;
	}
	RenderingServer *rs = RenderingServer::get_singleton();
	const double s = size * (0.62 + Math::fposmod(seed_value * 3.7, 1.0) * 0.6);
	const Vector2i cell(int32_t(std::floor(at.x / cell_size)), int32_t(std::floor(at.z / cell_size)));
	Entry *had = lies.getptr(cell);
	if (had != nullptr) {
		had->size = std::min(most_size, std::max(had->size, s) + 0.14 * size);
		const float sc = float(had->size);
		const float c = std::cos(float(had->turn));
		const float sn = std::sin(float(had->turn));
		Transform3D xf;
		xf.basis.set_column(0, Vector3(c * sc, 0.0f, -sn * sc));
		xf.basis.set_column(1, Vector3(0.0f, 1.0f, 0.0f));
		xf.basis.set_column(2, Vector3(sn * sc, 0.0f, c * sc));
		xf.origin = had->place;
		rs->multimesh_instance_set_transform(rids[had->pool], had->slot, xf);
		return;
	}
	const int k = int(int64_t(seed_value * 7.0) % shapes);
	const int cap = pool_cap[k];
	if (cap <= 0) {
		return;
	}
	const int n = next_slot[k];
	const size_t key = size_t(k) * size_t(stride) + size_t(n);
	if (has_cell[key]) {
		lies.erase(cell_of[key]);
	}
	const Vector3 place(at.x, float(0.05 + 0.0004 * (n % 40)), at.z);
	const double turn = seed_value * 6.0;
	const float sc = float(s);
	const float c = std::cos(float(turn));
	const float sn = std::sin(float(turn));
	Transform3D xf;
	xf.basis.set_column(0, Vector3(c * sc, 0.0f, -sn * sc));
	xf.basis.set_column(1, Vector3(0.0f, 1.0f, 0.0f));
	xf.basis.set_column(2, Vector3(sn * sc, 0.0f, c * sc));
	xf.origin = place;
	rs->multimesh_instance_set_transform(rids[k], n, xf);
	if (n + 1 > vis_count[k]) {
		vis_count[k] = n + 1;
		pools[k]->set_visible_instance_count(vis_count[k]);
	}
	Entry entry;
	entry.pool = k;
	entry.slot = n;
	entry.size = s;
	entry.turn = turn;
	entry.place = place;
	lies.insert(cell, entry);
	cell_of[key] = cell;
	has_cell[key] = 1;
	next_slot[k] = (n + 1) % cap;
}

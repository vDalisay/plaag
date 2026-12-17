#include "street_heap.h"
#include <algorithm>
#include <cmath>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/vector2.hpp>

using namespace godot;

void StreetHeap::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup_heap", "size", "cell", "radius"), &StreetHeap::setup_heap);
	ClassDB::bind_method(D_METHOD("stamp", "at", "amount"), &StreetHeap::stamp);
	ClassDB::bind_method(D_METHOD("stamp_pair", "a", "b", "amount"), &StreetHeap::stamp_pair);
	ClassDB::bind_method(D_METHOD("flush_pixels"), &StreetHeap::flush_pixels);
	ClassDB::bind_method(D_METHOD("depth", "at"), &StreetHeap::depth);
	ClassDB::bind_method(D_METHOD("sample_height", "x", "z"), &StreetHeap::sample_height);
	ClassDB::bind_method(D_METHOD("heap_dirty"), &StreetHeap::heap_dirty);
	ClassDB::bind_method(D_METHOD("heap_bytes"), &StreetHeap::heap_bytes);
}

void StreetHeap::setup_heap(int size, double cell, double stamp_radius) {
	ERR_FAIL_COND(size <= 0 || cell <= 0 || stamp_radius <= 0);
	cells = size;
	width = cell;
	inv_width = 1.0 / width;
	radius = stamp_radius;
	radius_sq = radius * radius;
	inv_radius = 1.0 / radius;
	reach = int(std::ceil(radius * inv_width));
	sum.resize(cells * cells);
	pixels.resize(cells * cells);
	sum.fill(0);
	pixels.fill(0);
	dirty_mask.assign(size_t(cells) * size_t(cells), 0);
	dirty_cells.clear();
	dirty = false;
}

void StreetHeap::stamp(Vector3 at, double amount) {
	ERR_FAIL_COND(!cells);
	const int cx = int(std::floor(at.x / width)), cz = int(std::floor(at.z / width));
	const float r_f = float(radius);
	const float r2_f = r_f * r_f;
	float *values = sum.ptrw();
	for (int z = cz - reach; z <= cz + reach; ++z) {
		const float dz = float((z + 0.5) * width - at.z);
		const float dz2 = dz * dz;
		if (dz2 >= r2_f) continue;
		const int row = wrap(z) * cells;
		for (int x = cx - reach; x <= cx + reach; ++x) {
			const float dx = float((x + 0.5) * width - at.x);
			const float d2 = dx * dx + dz2;
			if (d2 >= r2_f) continue;
			const double off = double(std::sqrt(d2));
			if (off >= radius) continue;
			const int i = row + wrap(x);
			values[i] = float(std::max(0.0, values[i] + amount * (1.0 - off / radius) * 1.5));
			if (!dirty_mask[i]) {
				dirty_mask[i] = 1;
				dirty_cells.push_back(i);
			}
		}
	}
	dirty = true;
}

void StreetHeap::flush_pixels() const {
	if (dirty_cells.empty()) return;
	const float *values = sum.ptr();
	uint8_t *bytes = pixels.ptrw();
	for (int i : dirty_cells) {
		const double v = values[i];
		bytes[i] = uint8_t(std::min(1.0, 0.38 * std::min(v, 1.0) + 0.15 * std::max(0.0, v - 1.0)) * 255.0);
		dirty_mask[i] = 0;
	}
	dirty_cells.clear();
}

void StreetHeap::stamp_pair(Vector3 a, Vector3 b, double amount) {
	stamp(a, amount);
	stamp(b, amount);
}

double StreetHeap::depth(Vector3 at) const {
	ERR_FAIL_COND_V(!cells, 0);
	return sum.ptr()[wrap(int(std::floor(at.z / width))) * cells + wrap(int(std::floor(at.x / width)))] * 0.8;
}

double StreetHeap::sample_height(int x, int z) const {
	ERR_FAIL_COND_V(!cells, 0);
	if (!dirty_cells.empty()) flush_pixels();
	return pixels.ptr()[wrap(z) * cells + wrap(x)] / 255.0;
}

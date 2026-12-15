#include "nav_field_ops.h"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void NavFieldOps::_bind_methods() {
	ClassDB::bind_method(D_METHOD("bake", "rect", "blockers", "margin"), &NavFieldOps::bake);
	ClassDB::bind_method(D_METHOD("join_regions", "rect", "regions"), &NavFieldOps::join_regions);
	ClassDB::bind_method(D_METHOD("publish", "rect", "solid", "x", "z", "flow"), &NavFieldOps::publish);
	ClassDB::bind_method(D_METHOD("solid"), &NavFieldOps::solid);
	ClassDB::bind_method(D_METHOD("flow"), &NavFieldOps::flow);
	ClassDB::bind_method(D_METHOD("push_x"), &NavFieldOps::push_x);
	ClassDB::bind_method(D_METHOD("push_z"), &NavFieldOps::push_z);
}

NavGridData::NavGridData(Rect2 rect) : bounds(rect) {
	cols = std::max(4, int(std::ceil(rect.size.x * 2)));
	rows = std::max(4, int(std::ceil(rect.size.y * 2)));
	flow_cols = std::max(4, int(std::ceil(rect.size.x)));
	flow_rows = std::max(4, int(std::ceil(rect.size.y)));
}

void NavGridData::allocate(bool closed) {
	const int64_t count = int64_t(cols) * rows;
	solid.resize(count);
	solid.fill(closed);
	x.resize(count);
	x.fill(0);
	z.resize(count);
	z.fill(0);
	flow.resize(int64_t(flow_cols) * flow_rows);
	flow.fill(closed);
}

void NavFieldOps::publish(Rect2 rect, const PackedByteArray &solid, const PackedFloat32Array &x,
		const PackedFloat32Array &z, const PackedByteArray &flow) {
	auto grid = std::make_shared<NavGridData>(rect);
	ERR_FAIL_COND(solid.size() != int64_t(grid->cols) * grid->rows || x.size() != solid.size() ||
			z.size() != solid.size() || flow.size() != int64_t(grid->flow_cols) * grid->flow_rows);
	grid->solid = solid;
	grid->x = x;
	grid->z = z;
	grid->flow = flow;
	data = grid;
}

void NavFieldOps::bake(Rect2 rect, const Array &blockers, double margin) {
	auto grid = std::make_shared<NavGridData>(rect);
	grid->allocate(false);
	auto *wall = grid->solid.ptrw();
	auto *x = grid->x.ptrw();
	auto *z = grid->z.ptrw();
	auto *flow = grid->flow.ptrw();
	const int cols = grid->cols, rows = grid->rows;
	const double bx = rect.position.x, bz = rect.position.y;
	for (int i = 0; i < blockers.size(); ++i) {
		const Dictionary b = blockers[i];
		const Transform3D xf = b["xf"], inv = xf.affine_inverse();
		const Vector2 half = b["half"];
		const bool along_z = b.get("push_z", false);
		// Script scalars are doubles. Round only at Vector3 boundaries.
		const double hx = half.x + margin, hz = half.y + margin;
		const double rad = std::sqrt(hx * hx + hz * hz) + 0.5;
		const int c0 = std::clamp(int(std::floor((xf.origin.x - rad - bx) * 2)), 0, cols - 1);
		const int c1 = std::clamp(int(std::ceil((xf.origin.x + rad - bx) * 2)), 0, cols - 1);
		const int r0 = std::clamp(int(std::floor((xf.origin.z - rad - bz) * 2)), 0, rows - 1);
		const int r1 = std::clamp(int(std::ceil((xf.origin.z + rad - bz) * 2)), 0, rows - 1);
		for (int r = r0; r <= r1; ++r) {
			for (int c = c0; c <= c1; ++c) {
				const Vector3 local = inv.xform(Vector3(bx + (c + 0.5) * 0.5, 0, bz + (r + 0.5) * 0.5));
				const double ox = hx - std::abs(local.x), oz = hz - std::abs(local.z);
				if (ox < 0 || oz < 0) continue;
				Vector3 push;
				if (ox < oz && !along_z) {
					push.x = (local.x >= 0 ? 1 : -1) * (ox + 0.375);
				} else {
					push.z = (local.z >= 0 ? 1 : -1) * (oz + 0.375);
				}
				const Vector3 world = xf.basis.xform(push);
				const int idx = r * cols + c;
				wall[idx] = 1;
				x[idx] = world.x;
				z[idx] = world.z;
			}
		}
	}
	for (int r = 0; r < grid->flow_rows; ++r) {
		for (int c = 0; c < grid->flow_cols; ++c) {
			const int row = r * 2 + 1, col = c * 2 + 1;
			flow[r * grid->flow_cols + c] = row >= rows || col >= cols || wall[row * cols + col];
		}
	}
	data = grid;
}

void NavFieldOps::join_regions(Rect2 rect, const Array &regions) {
	auto grid = std::make_shared<NavGridData>(rect);
	grid->allocate(true);
	auto *wall = grid->solid.ptrw();
	auto *x = grid->x.ptrw();
	auto *z = grid->z.ptrw();
	auto *flow = grid->flow.ptrw();
	for (int i = 0; i < regions.size(); ++i) {
		const Ref<NavFieldOps> region = regions[i];
		if (region.is_null() || !region->data) continue;
		const NavGridData &src = *region->data;
		if (!rect.encloses(src.bounds)) continue;
		const Vector2 off = src.bounds.position - rect.position;
		const int left = int(off.x * 2), top = int(off.y * 2);
		ERR_FAIL_COND(left + src.cols > grid->cols || top + src.rows > grid->rows ||
				int(off.x) + src.flow_cols > grid->flow_cols || int(off.y) + src.flow_rows > grid->flow_rows);
		const auto *mask = src.solid.ptr();
		const auto *px = src.x.ptr();
		const auto *pz = src.z.ptr();
		const auto *coarse = src.flow.ptr();
		for (int r = 0; r < src.rows; ++r) {
			const int dst = (top + r) * grid->cols + left, from = r * src.cols;
			std::memcpy(wall + dst, mask + from, src.cols);
			std::memcpy(x + dst, px + from, src.cols * sizeof(float));
			std::memcpy(z + dst, pz + from, src.cols * sizeof(float));
		}
		for (int r = 0; r < src.flow_rows; ++r) {
			std::memcpy(flow + (int(off.y) + r) * grid->flow_cols + int(off.x),
					coarse + r * src.flow_cols, src.flow_cols);
		}
	}
	data = grid;
}

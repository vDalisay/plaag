#include "street_copies.h"

#include <algorithm>
#include <cstring>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/object.hpp>

using namespace godot;

void StreetCopies::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup", "node", "part_bounds"), &StreetCopies::setup);
	ClassDB::bind_method(D_METHOD("add", "part"), &StreetCopies::add);
	ClassDB::bind_method(D_METHOD("draw", "view"), &StreetCopies::draw);
	ClassDB::bind_method(D_METHOD("release"), &StreetCopies::release);
	ClassDB::bind_method(D_METHOD("prune"), &StreetCopies::prune);
}

void StreetCopies::setup(MultiMeshInstance3D *target, const AABB &part_bounds) {
	node = target;
	mesh = target->get_multimesh();
	local_bounds = part_bounds;
}

void StreetCopies::place(Copy &copy, const Transform3D &xf) const {
	copy.transform = xf;
	copy.bounds = xf.xform(local_bounds);
	const Vector3 end = copy.bounds.position + copy.bounds.size;
	copy.ground = Rect2(copy.bounds.position.x, copy.bounds.position.z, copy.bounds.size.x, copy.bounds.size.z)
			.abs().grow(std::max(end.y, real_t(0)));
}

void StreetCopies::add(MeshInstance3D *part) {
	Copy copy;
	copy.part = part->get_instance_id();
	Node3D *parent = part->get_parent_node_3d();
	copy.parent = parent ? parent->get_instance_id() : 0;
	place(copy, part->get_global_transform());
	copies.push_back(copy);
}

void StreetCopies::draw(const Rect2 &view) {
	if (capacity < int(copies.size())) {
		capacity = 8;
		while (capacity < int(copies.size())) capacity *= 2;
		mesh->set_instance_count(capacity);
		data.resize(int64_t(capacity) * 12);
		data.fill(0.0f);
	}
	int count = 0;
	bool changed = false;
	AABB hull;
	for (int i = int(copies.size()) - 1; i >= 0; --i) {
		Copy &copy = copies[i];
		auto *part = Object::cast_to<MeshInstance3D>(ObjectDB::get_instance(copy.part));
		if (!part) {
			copies.erase(copies.begin() + i);
			continue;
		}
		if (part->is_visible()) {
			part->hide();
		}
		auto *parent = Object::cast_to<Node3D>(ObjectDB::get_instance(copy.parent));
		if (!parent || !parent->is_visible_in_tree()) {
			continue;
		}
		const Transform3D xf = part->get_global_transform();
		// A yard spans an entire cell. Its origin can leave the frame well
		// before the market goods and the eaves at its far end do.
		if (xf != copy.transform) {
			place(copy, xf);
		}
		if (!view.intersects(copy.ground, true)) {
			continue;
		}
		const Basis &b = xf.basis;
		const float row[] = {
			b[0].x, b[0].y, b[0].z, xf.origin.x,
			b[1].x, b[1].y, b[1].z, xf.origin.y,
			b[2].x, b[2].y, b[2].z, xf.origin.z,
		};
		if (std::memcmp(data.ptr() + count * 12, row, sizeof(row)) != 0) {
			std::memcpy(data.ptrw() + count * 12, row, sizeof(row));
			changed = true;
		}
		hull = count == 0 ? copy.bounds : hull.merge(copy.bounds);
		++count;
	}
	if (changed) {
		mesh->set_buffer(data);
	}
	if (count && node->get_custom_aabb() != hull) {
		node->set_custom_aabb(hull);
		mesh->set_custom_aabb(hull);
	}
	if (mesh->get_visible_instance_count() != count) {
		mesh->set_visible_instance_count(count);
	}
	if (node->is_visible() != (count > 0)) {
		node->set_visible(count > 0);
	}
}

void StreetCopies::release() {
	node->hide();
	for (const Copy &copy : copies) {
		if (auto *part = Object::cast_to<MeshInstance3D>(ObjectDB::get_instance(copy.part))) {
			part->show();
		}
	}
}

bool StreetCopies::prune() {
	copies.erase(std::remove_if(copies.begin(), copies.end(), [](const Copy &copy) {
		auto *part = Object::cast_to<MeshInstance3D>(ObjectDB::get_instance(copy.part));
		return !part || !part->is_inside_tree();
	}), copies.end());
	return copies.empty();
}

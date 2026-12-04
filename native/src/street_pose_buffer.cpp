#include "street_pose_buffer.h"

#include <cstring>
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void StreetPoseBuffer::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup", "mesh"), &StreetPoseBuffer::setup);
	ClassDB::bind_method(D_METHOD("begin"), &StreetPoseBuffer::begin);
	ClassDB::bind_method(D_METHOD("put", "transform", "pose"), &StreetPoseBuffer::put, DEFVAL(Color()));
	ClassDB::bind_method(D_METHOD("flush"), &StreetPoseBuffer::flush);
}

void StreetPoseBuffer::setup(const Ref<MultiMesh> &target) {
	ERR_FAIL_COND(target.is_null() || target->get_transform_format() != MultiMesh::TRANSFORM_3D || target->is_using_colors());
	mesh = target;
	stride = mesh->is_using_custom_data() ? 16 : 12;
	data.resize(int64_t(stride) * mesh->get_instance_count());
	data.fill(0.0f);
	count = 0;
	changed = true;
}

bool StreetPoseBuffer::put(const Transform3D &xf, const Color &pose) {
	const int offset = count * stride;
	if (stride == 0 || offset >= data.size()) {
		return false;
	}
	const Basis &b = xf.basis;
	const float row[] = {
		b[0].x, b[0].y, b[0].z, xf.origin.x,
		b[1].x, b[1].y, b[1].z, xf.origin.y,
		b[2].x, b[2].y, b[2].z, xf.origin.z,
		pose.r, pose.g, pose.b, pose.a,
	};
	const size_t bytes = stride * sizeof(float);
	if (std::memcmp(data.ptr() + offset, row, bytes) != 0) {
		std::memcpy(data.ptrw() + offset, row, bytes);
		changed = true;
	}
	++count;
	return true;
}

int StreetPoseBuffer::flush() {
	if (count && changed) {
		mesh->set_buffer(data);
		changed = false;
	}
	return count;
}


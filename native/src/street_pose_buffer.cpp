#include "street_pose_buffer.h"

#include <cstring>
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void StreetPoseBuffer::_bind_methods() {
	ClassDB::bind_static_method("StreetPoseBuffer", D_METHOD("wheel", "pools", "counts", "running", "runs",
			"drawing", "at", "direction", "size", "turned"), &StreetPoseBuffer::wheel);
	ClassDB::bind_static_method("StreetPoseBuffer", D_METHOD("place_transforms", "mesh", "last", "count",
			"limit", "xfs"), &StreetPoseBuffer::place_transforms);
	ClassDB::bind_method(D_METHOD("setup", "mesh"), &StreetPoseBuffer::setup);
	ClassDB::bind_method(D_METHOD("begin"), &StreetPoseBuffer::begin);
	ClassDB::bind_method(D_METHOD("put", "transform", "pose"), &StreetPoseBuffer::put, DEFVAL(Color()));
	ClassDB::bind_method(D_METHOD("flush"), &StreetPoseBuffer::flush);
}

void StreetPoseBuffer::setup(const Ref<MultiMesh> &target) {
	ERR_FAIL_COND(target.is_null() || target->get_transform_format() != MultiMesh::TRANSFORM_3D || (target->is_using_colors() && target->is_using_custom_data()));
	mesh = target;
	stride = (mesh->is_using_custom_data() || mesh->is_using_colors()) ? 16 : 12;
	capacity_floats = stride * mesh->get_instance_count();
	shadow.assign(size_t(capacity_floats), 0.0f);
	data.resize(int64_t(capacity_floats));
	data.fill(0.0f);
	count = 0;
	changed = true;
}

bool StreetPoseBuffer::put(const Transform3D &xf, const Color &pose) {
	const int offset = count * stride;
	if (stride == 0 || offset >= capacity_floats) {
		return false;
	}
	const Basis &b = xf.basis;
	const float row[] = {
		b[0].x, b[0].y, b[0].z, xf.origin.x,
		b[1].x, b[1].y, b[1].z, xf.origin.y,
		b[2].x, b[2].y, b[2].z, xf.origin.z,
		pose.r, pose.g, pose.b, pose.a,
	};
	const size_t bytes = size_t(stride) * sizeof(float);
	float *dst = shadow.data() + offset;
	if (std::memcmp(dst, row, bytes) != 0) {
		std::memcpy(dst, row, bytes);
		changed = true;
	}
	++count;
	return true;
}

int StreetPoseBuffer::flush() {
	if (count && changed) {
		std::memcpy(data.ptrw(), shadow.data(), size_t(count * stride) * sizeof(float));
		mesh->set_buffer(data);
		changed = false;
	}
	return count;
}

int StreetPoseBuffer::place_transforms(const Ref<MultiMesh> &mm, Array last, int count, int limit, const Array &xfs) {
	if (mm.is_null()) {
		return count;
	}
	MultiMesh *m = mm.ptr();
	const int n = xfs.size();
	int last_size = last.size();
	for (int i = 0; i < n && count < limit; ++i) {
		const Transform3D xf = xfs[i];
		if (count >= last_size) {
			last.push_back(xf);
			++last_size;
			m->set_instance_transform(count, xf);
		} else if (xf != Transform3D(last[count])) {
			last[count] = xf;
			m->set_instance_transform(count, xf);
		}
		++count;
	}
	return count;
}


// A rolling attack and each orbiting wheel share the same four gallop poses
// and bone pool. Keep the draw order and quarter-radian steps of titan.gd.
// Cross the script boundary once per wheel, including when a pool fills.
int StreetPoseBuffer::wheel(const Dictionary &pools, Dictionary counts, const PackedStringArray &running,
		int runs, int drawing, const Vector3 &at, const Vector3 &dir, float size, double turned) {
	ERR_FAIL_COND_V(running.size() != 4, runs);
	Ref<MultiMesh> rats[4];
	int n[4], limit[4];
	for (int i = 0; i < 4; ++i) {
		rats[i] = pools.get(running[i], Variant());
		ERR_FAIL_COND_V(rats[i].is_null(), runs);
		n[i] = counts.get(running[i], 0);
		limit[i] = rats[i]->get_instance_count();
	}
	const String bones("bone_bar");
	Ref<MultiMesh> bars = pools.get(bones, Variant());
	ERR_FAIL_COND_V(bars.is_null(), runs);
	int used = counts.get(bones, 0);
	const int capacity = bars->get_instance_count();
	const Vector3 forward(0, 0, -1), sky(0, 1, 0);
	Vector3 north = forward - dir * forward.dot(dir);
	if (north.length_squared() < 0.2f) north = Vector3(-dir.z, 0, dir.x);
	const Vector3 up = (sky * 0.8f + north.normalized() * 0.6f).normalized();
	const Vector3 hub = at + up * size;
	const double step = Math::floor(turned * 4.0) * 0.25;
	const float rat = 1.35f + size * 0.26f;
	const int rim = CLAMP(int(Math::round(Math_TAU * size / (rat * 0.98))), 6, 16);
	const Basis tilt = Basis(Vector3(1, 0, 0), 0.42f).scaled(Vector3(rat, rat, rat));
	for (int k = 0; k < rim; ++k) {
		const int i = (runs * 3 + runs / 4 + drawing) & 3;
		++runs;
		if (n[i] >= limit[i]) continue;
		const double t = Math_TAU * k / rim + step;
		const float c = Math::cos(t), s = Math::sin(t);
		const Vector3 out = dir * c + up * s;
		const Vector3 along = dir * s - up * c;
		const Basis body(out.cross(along).normalized(), out, along);
		rats[i]->set_instance_transform(n[i]++, Transform3D(body * tilt, hub + out * size));
	}
	for (int i = 0; i < 4; ++i) counts[running[i]] = n[i];

	auto radial = [&](double t) {
		return (dir * Math::cos(t) + up * Math::sin(t)) * (size * 0.8f);
	};
	auto bar = [&](Vector3 from, Vector3 to, float width) {
		const Vector3 along = to - from;
		if (used >= capacity || along.length_squared() < 0.0001f) return;
		const Vector3 vertical = Math::abs(along.normalized().y) < 0.95f ? sky : Vector3(1, 0, 0);
		const Basis axis = Basis::looking_at(along, vertical) * Basis::from_scale(Vector3(width, width, along.length()));
		bars->set_instance_transform(used++, Transform3D(axis, hub + (from + to) * 0.5f));
	};
	for (int k = 0; k < 4; ++k) {
		const Vector3 spoke = radial(step * 0.5 + Math_PI * k / 4);
		bar(-spoke, spoke, 0.9f + size * 0.32f);
	}
	Vector3 last = radial(step * 0.5);
	for (int k = 1; k <= 14; ++k) {
		const Vector3 next = radial(step * 0.5 + Math_TAU * k / 14);
		bar(last, next, 0.8f + size * 0.3f);
		last = next;
	}
	counts[bones] = used;
	return runs;
}

#include "impact_ring.h"

#include "area_sheet.h"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <godot_cpp/classes/rendering_server.hpp>
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void ImpactRing::_bind_methods() {
	ClassDB::bind_method(D_METHOD("configure", "settings"), &ImpactRing::configure);
	ClassDB::bind_method(D_METHOD("advance", "delta"), &ImpactRing::advance);
	ClassDB::bind_method(D_METHOD("add_impact", "world", "amount", "swipe", "resisted", "colony_hit"),
			&ImpactRing::add_impact, DEFVAL(false), DEFVAL(true));
	ClassDB::bind_method(D_METHOD("draw", "cam", "view_size", "focus", "rise", "calm", "canvas_item", "texture"), &ImpactRing::draw);
	ClassDB::bind_method(D_METHOD("get_count"), &ImpactRing::get_count);
	ClassDB::bind_method(D_METHOD("get_first"), &ImpactRing::get_first);
	ClassDB::bind_method(D_METHOD("snapshot"), &ImpactRing::snapshot);
	ClassDB::bind_method(D_METHOD("consume_changed"), &ImpactRing::consume_changed);
	ClassDB::bind_method(D_METHOD("is_numbers_on"), &ImpactRing::is_numbers_on);
}

ImpactRing::ImpactRing() {
	reserve(32);
}

void ImpactRing::reserve(int glyphs) {
	static constexpr int CORNERS[6] = { 0, 1, 2, 0, 2, 3 };
	const int start = int(points.size() / 4);
	points.resize(glyphs * 4);
	uvs.resize(glyphs * 4);
	indices.resize(glyphs * 6);
	int32_t *idx = indices.ptrw();
	for (int i = start; i < glyphs; ++i) {
		for (int j = 0; j < 6; ++j) {
			idx[i * 6 + j] = i * 4 + CORNERS[j];
		}
	}
}

void ImpactRing::configure(Object *settings) {
	settings_id = settings ? settings->get_instance_id() : 0;
	refresh_settings();
}

void ImpactRing::refresh_settings() {
	static const StringName prop("damage_numbers");
	Object *s = settings_id ? ObjectDB::get_instance(settings_id) : nullptr;
	numbers_on = !s || bool(s->get(prop));
}

void ImpactRing::advance(double delta) {
	clock += delta;
	refresh_settings();
	if (count == 0) {
		return;
	}
	if (!numbers_on) {
		count = 0;
		changed = true;
		return;
	}
	while (count > 0 && clock - hits[first].started >= NUMBER_TIME) {
		first = (first + 1) % MAX_HITS;
		--count;
		changed = true;
	}
}

bool ImpactRing::add_impact(const Vector3 &world, double amount, bool swipe, bool resisted, bool colony_hit) {
	if (colony_hit) {
		AreaSheet::notify_surge_hit(world);
	}
	if (!numbers_on) {
		return false;
	}
	if (count == MAX_HITS) {
		first = (first + 1) % MAX_HITS;
		--count;
	}
	Hit &hit = hits[(first + count) % MAX_HITS];
	hit.world = world;
	hit.started = clock;
	hit.amount = amount;
	hit.swipe = swipe;
	hit.row = swipe ? 2 : (resisted ? 1 : 0);
	hit.len = 0;
	hit.lane = 0;
	const int scan = std::min(count, 12);
	for (int i = 0; i < scan; ++i) {
		const Hit &other = hits[(first + count - 1 - i) % MAX_HITS];
		if (clock - other.started > 0.4) {
			break;
		}
		if (other.world.distance_squared_to(world) < 0.64) {
			hit.lane = (other.lane + 1) % 12;
			break;
		}
	}
	++count;
	changed = true;
	return true;
}

void ImpactRing::draw(Camera3D *cam, Vector2 view_size, Vector2 focus, double rise, bool calm,
		const RID &canvas_item, const RID &texture) {
	if (count == 0 || !cam) {
		return;
	}
	int used = 0;
	const double du_x = CELL / ATLAS_W;
	const double dv_y = CELL / ATLAS_H;
	for (int i = 0; i < count; ++i) {
		Hit &hit = hits[(first + i) % MAX_HITS];
		Vector2 at = cam->unproject_position(hit.world);
		if (std::abs(double(at.x) - double(focus.x)) < 46.0 && std::abs(double(at.y) - double(focus.y)) < 60.0) {
			at.y = focus.y - 65.0f;
		}
		const double age = std::floor((clock - hit.started) * 12.0) / 12.0;
		const double scale = calm ? 1.0 : (age == 0.0 ? 1.22 : (age < 0.16 ? 1.08 : 1.0));
		at.x += float(32 * ((hit.lane + 1) % 3 - 1));
		at.y -= float(16 + 22 * int(std::floor(hit.lane / 3.0)));
		at.y -= float(rise * age / NUMBER_TIME);
		if (at.x < -60.0f || at.y < -20.0f || at.x > view_size.x + 60.0f || at.y > view_size.y + 40.0f) {
			continue;
		}
		if (hit.len == 0) {
			if (hit.amount < 0.05) {
				std::memcpy(hit.text, "<0.1", 4);
				hit.len = 4;
			} else if (hit.row == 1 || hit.amount < 1.0) {
				const int n = std::snprintf(hit.text, sizeof(hit.text), "%.1f", hit.amount);
				hit.len = uint8_t(std::clamp(n, 0, int(sizeof(hit.text) - 1)));
			} else {
				const int n = std::snprintf(hit.text, sizeof(hit.text), "%lld", (long long)std::llround(hit.amount));
				hit.len = uint8_t(std::clamp(n, 0, int(sizeof(hit.text) - 1)));
			}
		}
		const Vector2 rounded = at.round();
		const int n = hit.len;
		const float pitch = float((hit.swipe ? 16.0 : 13.0) * scale);
		const float side = float(CELL * scale);
		Vector2 corner = rounded - Vector2(float(n - 1) * pitch + side, side) * 0.5f;
		if ((used + n) * 4 > int(points.size())) {
			reserve(used + n + 32);
		}
		Vector2 *pts = points.ptrw();
		Vector2 *uvp = uvs.ptrw();
		const float uv_y = float(hit.row * dv_y);
		const float uv_y1 = uv_y + float(dv_y);
		for (int j = 0; j < n; ++j) {
			const unsigned char code = uint8_t(hit.text[j]);
			const int column = code == '.' ? 10 : (code == '<' ? 11 : int(code) - '0');
			const float uv_x = float(column * du_x);
			const float uv_x1 = uv_x + float(du_x);
			const int v = used * 4;
			pts[v] = corner;
			pts[v + 1] = Vector2(corner.x + side, corner.y);
			pts[v + 2] = Vector2(corner.x + side, corner.y + side);
			pts[v + 3] = Vector2(corner.x, corner.y + side);
			uvp[v] = Vector2(uv_x, uv_y);
			uvp[v + 1] = Vector2(uv_x1, uv_y);
			uvp[v + 2] = Vector2(uv_x1, uv_y1);
			uvp[v + 3] = Vector2(uv_x, uv_y1);
			++used;
			corner.x += pitch;
		}
	}
	if (used == 0) {
		return;
	}
	if (used < previous) {
		Vector2 *pts = points.ptrw();
		for (int i = used * 4; i < previous * 4; ++i) {
			pts[i] = Vector2();
		}
	}
	previous = used;
	RenderingServer::get_singleton()->canvas_item_add_triangle_array(
			canvas_item, indices, points, PackedColorArray(), uvs,
			PackedInt32Array(), PackedFloat32Array(), texture);
}

Array ImpactRing::snapshot() const {
	Array out;
	out.resize(MAX_HITS);
	for (int i = 0; i < MAX_HITS; ++i) {
		Dictionary d;
		d["world"] = hits[i].world;
		d["amount"] = hits[i].amount;
		d["swipe"] = hits[i].swipe;
		d["started"] = hits[i].started;
		d["row"] = hits[i].row;
		d["lane"] = hits[i].lane;
		out[i] = d;
	}
	return out;
}

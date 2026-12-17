// The Colony sim's plain data: every follower rat (Adults and Pups) in
// struct-of-arrays storage, plus this frame's inputs from GDScript (the Lead
// Rat, townsfolk, corpses, houses, danger zones, Surge targets) and the events
// the sim hands back. Nothing in here knows about Godot nodes.
#pragma once

#include <cmath>
#include <cstdint>
#include <limits>
#include <unordered_map>
#include <vector>

#include "nav_grid.h"
#include "target_grid.h"
#include "trail.h"

namespace plaag {

constexpr int MAX_RATS = 6000;
constexpr int INITIAL_CAP = 256;
constexpr float ADULT_SCALE = 0.92f;
constexpr float PUP_SCALE = 0.54f;
constexpr float HASH_CELL = 0.85f;
// A Pup's personal space and the ground it takes, against an Adult's.
constexpr float PUP_SPACE = 0.72f;
constexpr float PUP_AREA = PUP_SPACE * PUP_SPACE;
// Bites, corpse seeking and danger checks run on one rat in SLICE_COUNT per frame.
constexpr int SLICE_COUNT = 4;
constexpr float FUNNEL_TIME = 0.28f;
constexpr float KNOCK_TIME = 0.25f;
constexpr float LUNGE_TIME = 0.20f;
constexpr float RAID_GIVE_UP = 6.0f;
constexpr float RAID_MIN_INSIDE = 0.5f;
// MultiMesh floats per rat: a 3x4 transform, then an RGBA colour (the hurt tint).
constexpr int STRIDE = 16;
// Seconds a struck rat flashes red.
constexpr float HURT_FLASH = 0.25f;
// Surge: each rat already on a target counts as this many units of distance.
constexpr float SURGE_CROWD_COST = 0.12f;
// Share of the Colony with a pale piebald coat.
constexpr float PIEBALD = 0.2f;
constexpr float TAU = 6.28318530717958647692f;
constexpr float PI = 3.14159265358979323846f;
constexpr float INF = std::numeric_limits<float>::infinity();

enum RatState : uint8_t {
	FOLLOW = 0,
	FEED = 1,
	RAID_GO = 2,
	FUNNEL_IN = 3,
	INSIDE = 4,
	POUR_OUT = 5,
};

// The Colony's Breeds (docs/adr/0009): what kind of rat each follower is. PLAIN
// is the rat no Perk has touched; a Pup carries its Breed from birth and shows
// it from Maturing.
enum Breed : uint8_t {
	PLAIN = 0,
	BLOATER = 1,
	BEARER = 2, // Plague-bearer
	BRUTE = 3, // Sewer Brute
	RUNNER = 4,
};
constexpr int BREEDS = 5;

// What a Breed is, as multiples of the plain Adult (GDScript's breeds.gd hands them over).
struct BreedStats {
	float speed = 1.0f; // its run
	float health = 1.0f; // the blows it takes (times rat_health)
	float size = 1.0f; // drawn size (times ADULT_SCALE)
	float space = 1.0f; // the room it takes in the crowd
	float dart = 0.0f; // m: how far it darts at a person near the Lead Rat (0 = never)
};

// The rat batches the sim packs: plain Adults, Pups, then one per Breed's Adults.
constexpr int BATCH_ADULTS = 0;
constexpr int BATCH_PUPS = 1;
constexpr int BATCHES = 1 + BREEDS;
// A Runner's dart: seconds it may run at its mark, and its rest after one.
constexpr float DART_TIME = 1.6f;
constexpr float DART_REST = 1.4f;
// Darts go only at people this near the Lead Rat (the Runner keeps to the fight).
constexpr float DART_LEASH = 9.0f;
constexpr int DART_MARKS = 48;

struct Rgb {
	float r = 0.0f;
	float g = 0.0f;
	float b = 0.0f;
};

inline Rgb lerp_rgb(const Rgb &a, const Rgb &b, float t) {
	return { a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t };
}

inline float clampf(float v, float lo, float hi) { return v < lo ? lo : (v > hi ? hi : v); }
inline int clampi(int v, int lo, int hi) { return v < lo ? lo : (v > hi ? hi : v); }
inline float lerpf(float a, float b, float t) { return a + (b - a) * t; }
inline int floori(float v) { return (int)std::floor(v); }

inline float fposmod(float x, float y) {
	float v = std::fmod(x, y);
	if ((v < 0.0f && y > 0.0f) || (v > 0.0f && y < 0.0f)) {
		v += y;
	}
	return v;
}

// Godot's lerp_angle: the short way round.
inline float lerp_angle(float from, float to, float weight) {
	const float difference = std::fmod(to - from, TAU);
	const float distance = std::fmod(2.0f * difference, TAU) - difference;
	return from + distance * weight;
}

// PCG32: the sim's own seeded random stream (deterministic for a seed).
struct Rng {
	uint64_t state = 0x853c49e6748fea9bULL;
	uint64_t inc = 0xda3e39cb94b95bdbULL;

	void seed(uint64_t s) {
		state = 0;
		next();
		state += s;
		next();
	}
	uint32_t next() {
		const uint64_t old = state;
		state = old * 6364136223846793005ULL + inc;
		const uint32_t xorshifted = (uint32_t)(((old >> 18u) ^ old) >> 27u);
		const uint32_t rot = (uint32_t)(old >> 59u);
		return (xorshifted >> rot) | (xorshifted << ((-(int32_t)rot) & 31));
	}
	float randf() { return (float)(next() * (1.0 / 4294967296.0)); }
	float range(float a, float b) { return a + (b - a) * randf(); }
};

// The Follow's feel (the Colony's FollowTuning resource; see follow.h for how each is used).
struct FollowTuning {
	float spacing = 0.6f; // personal space, centre to centre (u); also how densely the stream packs
	float separation = 60.0f; // how fast crowding rats push apart (share of the overlap per second)
	float alignment = 0.35f; // 0..1: how much a rat matches its neighbours' velocity
	float stream_width = 12.0f; // comet head width in the open at 400 rats (u); grows with sqrt(count)
	float stream_length = 8.0f; // comet length at 400 rats (u); grows with count^0.35
	float packing = 3.0f; // densest the running stream packs (times 1/spacing^2) before it grows longer
	float acceleration = 24.0f; // u/s^2
	float turn_rate = 8.0f; // rad/s a rat can swing its run
	float ripple = 0.45f; // s for a Lead Rat turn to ripple down the head of the stream
	float lookahead = 0.3f; // s the front of the stream aims ahead of the Lead Rat
	float cohesion = 2.5f; // 1/s pull back to its place in the stream or pool
	float pool_spacing = 1.4f; // pool area per rat, as a multiple of spacing^2
	float pool_churn = 0.3f; // u/s the pool slowly stirs
	float drain_speed = 7.0f; // u/s the stream keeps flowing into the pool after a stop
};

// Tuning the Colony hands over (Colony exports, Run stats, Surge ring layout, coat palette).
struct Params {
	float pup_maturity = 15.0f;
	float feed_time = 1.5f;
	float breed_cooldown = 1.0f;
	float pup_feed_bonus = 5.0f;
	int extra_pups_per_feed = 0;
	float feed_seek_radius = 3.0f;
	bool colony_feed = false;
	bool pups_feed_alone = false;
	bool pups_feed = true;
	bool single_wounds = false;
	float feed_lead_radius = 7.0f;
	float speed_factor = 1.15f;
	float bite_range = 1.6f;
	float bite_cooldown = 1.2f;
	float bite_chunk = 3.0f;
	float bite_rate_bonus = 0.5f;
	float rat_health = 3.0f;
	float pup_health = 1.0f;
	float surge_radius = 6.0f;
	float surge_speed_mult = 1.25f;
	// Run stat: each rat in the Colony adds this share to every Bite.
	float swarm_bite_scale = 0.0f;
	// Run stat pup_shelter (Sheltered Brood): Pups travel inside the stream, ringed by Adults.
	bool pup_shelter = false;
	float swarm_ring0 = 0.85f;
	float swarm_ring_gap = 0.38f;
	float swarm_spacing = 0.52f;
	Rgb coat_light = { 0.722f, 0.580f, 0.416f };
	Rgb coat_cream = { 0.937f, 0.890f, 0.784f };
	Rgb coat_brown = { 0.545f, 0.420f, 0.306f };
	Rgb coat_dark = { 0.369f, 0.290f, 0.227f };
	Rgb hurt_red = { 0.72f, 0.16f, 0.11f };
	FollowTuning follow;
	// Each Breed's numbers, and the share of births each takes (cumulative, the
	// last 1): a new rat rolls once against it.
	BreedStats breed[BREEDS];
	float breed_cumulative[BREEDS] = { 1.0f, 1.0f, 1.0f, 1.0f, 1.0f };
	// The Breed's batches are drawn apart (their MultiMeshes are set).
	bool breeds_apart = false;
	// Sewer Kings (the Brutes' Evolution): a Brute Feeds on bodies by itself and
	// grows by each meal, up to king_most, each meal adding king_size to its drawn
	// size and room and king_health to its blows (shares of its Breed's own).
	bool king_feeds = false;
	int king_most = 6;
	float king_size = 0.16f;
	float king_health = 0.5f;
};

// The Lead Rat as the Colony sees it this frame.
struct LeadInput {
	float x = 0.0f;
	float z = 0.0f;
	float vx = 0.0f;
	float vz = 0.0f;
	float max_speed = 6.0f;
	float frenzy_mult = 1.0f;
};

// Every follower rat. Indices 0..count-1 are live; a death swap-removes.
// Each rat also has a stable id (never reused within a Round).
struct Rats {
	int count = 0;
	int cap = 0;
	int adult_count = 0;
	int pup_count = 0;

	std::vector<float> pos_x, pos_z, vel_x, vel_z, yaw;
	std::vector<int32_t> rank; // place in the Follow stream (0 = right behind the Lead Rat), -1 = unranked
	std::vector<int32_t> pool_rank; // place in the pool (0 = innermost)
	std::vector<float> lane; // -1..1: which side of the stream the rat keeps to
	std::vector<uint8_t> blocked; // 1 = a wall stands between the rat and its goal (take the flow field)
	std::vector<float> via_d; // blocked from its Follow place: the trail point (distance along it) it runs to first, or -1
	std::vector<float> swarm_x, swarm_z; // ring offset round the Surge target
	std::vector<int32_t> tgt; // Surge target slot, -1 = none
	std::vector<float> goal_x, goal_z;
	std::vector<float> bite_cd, maturity, breed_cd, feed_left;
	std::vector<float> state_t; // funnel / pour / inside / raid timer
	std::vector<float> knock_t, knock_vx, knock_vz;
	std::vector<float> air_t, air_len, air_h; // thrown: seconds in the air so far, in all (0 = not thrown), how high
	std::vector<float> lunge_t; // INF = not lunging
	std::vector<float> spawn_pop; // >0 = birth hop arc, <0 = maturing pop
	std::vector<float> phase;
	std::vector<Rgb> coat; // cached coat (sRGB), set at birth and on maturing
	std::vector<float> hp; // health left (rat_health / pup_health)
	std::vector<float> hurt_t; // >0 = flashing red after a hit
	std::vector<uint8_t> is_pup;
	std::vector<uint8_t> breed; // Breed, fixed at birth
	std::vector<uint8_t> grown; // Sewer Kings: the meals a Brute has grown by (0 for every other rat)
	std::vector<float> dart_t; // Runners: >0 darting at (goal_x, goal_z), <0 resting, 0 ready
	std::vector<uint8_t> state; // RatState
	std::vector<uint8_t> raiding;
	std::vector<uint8_t> escaping; // 0 = none, 1 = escape
	std::vector<int32_t> house; // slot in SimCore::houses, -1 = none
	std::vector<int64_t> corpse; // handle of the corpse being Fed on, 0 = none
	std::vector<int32_t> id;

	// id -> index, -1 once the rat is gone. Ids count up from 1.
	std::vector<int32_t> index_of_id;
	int32_t next_id = 1;
	// Living rats of each Breed (Pups included), and the Adults among them.
	int breed_count[BREEDS] = {};
	int breed_adults[BREEDS] = {};

	void grow(int new_cap);
	// Appends a slot (fields uninitialised) and gives it a fresh id. Returns the index.
	int push();
	// O(1) swap-remove of the rat at `i`.
	void remove(int i);
	int index(int32_t rat_id) const {
		if (rat_id <= 0 || rat_id >= (int32_t)index_of_id.size()) {
			return -1;
		}
		return index_of_id[rat_id];
	}

private:
	void copy(int from, int to);
};

// Flat linked-list spatial hash over the District bounds, rebuilt every frame.
struct SpatialHash {
	float bx = -34.0f;
	float bz = -34.0f;
	int cols = 80;
	int rows = 80;
	std::vector<int32_t> head;
	std::vector<int32_t> cell_count;
	std::vector<int32_t> next; // per rat

	void build_storage(float x, float z, float w, float h);
};

struct HouseEntry {
	int64_t handle = 0;
	bool valid = false;
	float door_x = 0.0f;
	float door_z = 0.0f;
	float normal_x = 0.0f;
	float normal_z = 1.0f;
	int living = 0;
};

// A danger zone: the cached cull circle (refreshed at 10 Hz by the Colony) and
// the live shape (circle, arc, or charge lane along dir).
struct Zone {
	float cx = 0.0f, cz = 0.0f, r = 0.0f;
	bool active = false;
	float live_cx = 0.0f, live_cz = 0.0f, live_r = 0.0f;
	float lane_half = 0.0f;
	float arc_half = 0.0f;
	float dir_x = 0.0f, dir_y = 0.0f, dir_z = -1.0f;
	float feet = 0.0f;
};

// The Follow's running state, kept between frames.
struct FollowState {
	bool have_lead = false;
	float prev_x = 0.0f; // Lead Rat last frame
	float prev_z = 0.0f;
	float stream_speed = 0.0f; // how fast the stream slides along the trail (u/s)
	float drained = 0.0f; // stream length already flowed into the pool since the stop (u)
	float start_d = 0.0f; // trail arc length where the walked trail starts (the last pool)
	bool stopped = true;
	bool pooled = true; // everyone has flowed in round the standing Lead Rat
	// The Lead Rat's recent velocity, for the ripple down the stream's head.
	static constexpr int HIST = 256;
	float hist_t[HIST] = {};
	float hist_vx[HIST] = {};
	float hist_vz[HIST] = {};
	int hist_n = 0;
	static constexpr int DELAYS = 17;
	float delayed_vx[DELAYS] = {}; // Lead Rat velocity k/(DELAYS-1) * ripple seconds ago
	float delayed_vz[DELAYS] = {};
	int ranked = 0; // rats holding a rank
	int ranked_pups = 0;
	int band_lo = 0; // Sheltered Brood: ranks [band_lo, band_hi) are the Pups' middle band
	int band_hi = 0;
};

// This frame's Follow plan, per rank: where along the trail that place is,
// whether it has flowed into the pool round the Lead Rat, or whether it lies
// further back than the walked trail (the rat runs for the trail's start).
enum PlanMode : uint8_t {
	PLAN_STREAM = 0,
	PLAN_POOL = 1,
	PLAN_CATCH_UP = 2,
};

struct StreamPlan {
	std::vector<uint8_t> mode;
	std::vector<float> x, z; // trail point
	std::vector<float> tx, tz; // trail tangent
	std::vector<float> c_off, half; // lateral centre offset and half width (along +normal)
	std::vector<float> s; // distance behind the Lead Rat along the trail
	float area = 0.3f; // pool area per rat
	float density = 1.0f; // >1 when the stream had to pack tighter than its spacing
	float start_x = 0.0f; // the walked trail's start (rats with no place on it yet run there)
	float start_z = 0.0f;
	float start_tx = 1.0f; // and the way the Lead Rat went from there
	float start_tz = 0.0f;
	std::vector<float> ring_area; // stopped: open ground within each POOL_DR ring round the Lead Rat, cumulative
};

struct Events {
	std::vector<int64_t> bite_folk;
	std::vector<int32_t> bite_rats;
	std::vector<uint8_t> bite_breed; // the biter's Breed, per bite
	std::vector<uint8_t> bite_grown; // the biter's growth (Sewer Kings), per bite
	std::vector<float> bite_at; // x, z per bite
	std::vector<float> bite_dir; // x, z per bite
	std::vector<int64_t> house_bites;
	std::vector<int32_t> house_bite_rats;
	std::vector<int64_t> meals;
	std::vector<float> births; // x, z per Pup
	std::vector<int32_t> matured_rats;
	std::vector<float> maturings; // x, z per maturing
	std::vector<int32_t> dead_rats;
	std::vector<float> deaths; // x, z per death
	std::vector<uint8_t> death_was_pup;
	std::vector<uint8_t> death_breed; // the dead rat's Breed (an Adult's; PLAIN for a Pup)
	std::vector<float> grew; // x, z, meals so far per Brute a meal has grown (Sewer Kings)
	bool counts_changed = false;

	bool empty() const {
		return bite_folk.empty() && house_bites.empty() && meals.empty() && births.empty() &&
				maturings.empty() && deaths.empty() && !counts_changed;
	}
	void clear();
};

struct SimCore {
	struct Net { float x, z, radius_squared; };
	std::unordered_map<int64_t, Net> nets;
	// Bait and music temporarily own the steering of these living Adults.
	std::unordered_map<int, std::pair<float, float>> lures;
	Rats rats;
	Params params;
	LeadInput lead;
	NavGrid nav;
	SpatialHash hash;
	Rng rng;
	Events events;

	float time = 0.0f;
	int slice = 0;
	float flow_left = 0.0f;
	// Ranks need handing out again (a rat came, went, matured, left a Raid).
	bool dirty_layout = false;
	float rerank_left = 0.0f;
	bool was_surging = false;
	int active_feeders = 0;
	float max_corpse_eaten = 0.0f;
	float bite_chunk = 3.0f; // this frame's Bite chunk and rate (with the crowd bonus)
	float bite_rate = 0.5f;

	// Townsfolk snapshot (living only) and the per-cell Bite index over it.
	std::vector<int64_t> folk_handle;
	std::vector<float> folk_x, folk_z;
	bool index_bites = false;
	TargetGrid bite_grid;
	struct Reach { int left, right, top, bottom; };
	std::vector<Reach> bite_bounds;

	// Corpse snapshot.
	std::vector<int64_t> corpse_handle;
	std::vector<float> corpse_x, corpse_z;
	std::vector<float> corpse_feed_progress; // Longest active meal at each corpse, presentation only.
	std::vector<int32_t> corpse_meals, corpse_max_meals;
	std::unordered_map<int64_t, int> corpse_index;

	// Houses the Colony has Hidden in or Raided (never shrinks; stale ones go invalid).
	std::vector<HouseEntry> houses;

	std::vector<Zone> zones;

	// Surge: target positions this frame (INF = empty slot) and rats per target.
	bool surging = false;
	std::vector<float> surge_in_x, surge_in_z;
	// Surge led by the pointer (docs/adr/0012): the spot the Adults go to while
	// surging, when they have no target. surge_at false: round the Lead Rat.
	bool surge_at = false;
	float surge_px = 0.0f, surge_pz = 0.0f;
	std::vector<float> tg_x, tg_z;
	std::vector<int32_t> tg_count;

	// The Follow: the Lead Rat's trail, the stream laid along it, this frame's
	// plan per rank, and per-rat crowd pushes (see follow.h, crowd.h).
	Trail trail;
	FollowState follow;
	StreamPlan plan;
	// Slot parity follows the low bit of the four-way combat slice. On a
	// swap or spawn the new occupant must take its own first decision.
	struct Steering {
		int32_t owner = 0;
		float push_x = 0, push_z = 0;
		float vx = 0, vz = 0;
		enum Mode { NONE, TRAIL, SURGE } mode = NONE;
	};
	std::vector<Steering> steering;
	float neighbour_delta = 0;
	std::vector<float> sep_x, sep_z; // separation displacement this frame
	std::vector<float> nb_vx, nb_vz; // mean neighbour velocity (alignment)
	std::vector<float> crowding; // how packed the rat is: summed overlap with its neighbours, in personal spaces
	std::vector<float> rank_side; // at the last ranking: how far across the stream each rat ran (NaN: off the trail)
	std::vector<float> space; // this frame's personal space per rat (u): smaller for Pups, roomier in a pool

	// MultiMesh buffers (STRIDE floats per visible rat), one per batch
	// (BATCH_ADULTS, BATCH_PUPS, then 1 + Breed).
	std::vector<float> buf[BATCHES];
	int visible[BATCHES] = {};
	// Runners' marks this frame: people near the Lead Rat (folk snapshot indices).
	std::vector<int32_t> dart_marks;
	int darts = 0; // darts begun this Round
	int leaps = 0; // leaps begun this Round (Black Lightning)
	int king_meals = 0; // meals that grew a Brute this Round (Sewer Kings)

	SimCore();
	// The Breed a new rat is born to, by the births' shares.
	uint8_t roll_breed();
	// The batch rat `i` is drawn in.
	int batch_of(int i) const {
		if (rats.is_pup[i] != 0) {
			return BATCH_PUPS;
		}
		return params.breeds_apart && rats.breed[i] != PLAIN ? 1 + rats.breed[i] : BATCH_ADULTS;
	}
	// How much a King's meals have added to its Breed's size (1 for every other rat).
	float grown_size(int i) const {
		return 1.0f + params.king_size * (float)rats.grown[i];
	}
	// An Adult's full health, by its Breed and its growth; a Pup's.
	float full_health(int i) const {
		return rats.is_pup[i] != 0 ? params.pup_health
								   : params.rat_health * params.breed[rats.breed[i]].health * (1.0f + params.king_health * (float)rats.grown[i]);
	}
	// The drawn size of rat `i`.
	float scale_of(int i) const {
		return rats.is_pup[i] != 0 ? PUP_SCALE : ADULT_SCALE * params.breed[rats.breed[i]].size * grown_size(i);
	}
	void grow(int new_cap);
	int house_slot(int64_t handle, bool add);
	int corpse_at(int64_t handle) const {
		auto it = corpse_index.find(handle);
		return it == corpse_index.end() ? -1 : it->second;
	}
};

} // namespace plaag

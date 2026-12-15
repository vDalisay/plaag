#pragma once

#include <cmath>
#include <vector>

namespace plaag {
// 4 m cells, insertion order within each cell. The hash wraps, coordinates
// do not. This also handles scattered targets outside the loaded town.
class TargetGrid {
	struct Link { int x, z, slot, next; };
	static constexpr int WIDTH = 64;
	int heads[WIDTH * WIDTH];
	std::vector<Link> links;

	static int bucket(int x, int z) { return (x & (WIDTH - 1)) + WIDTH * (z & (WIDTH - 1)); }

public:
	TargetGrid() { clear(); }
	static int cell(double v) { return int(std::floor(v / 4.0)); }
	void clear() {
		for (auto &head : heads) head = -1;
		links.clear();
	}
	// Insert back-to-front to preserve the original order in each list.
	void prepend(int x, int z, int slot) {
		int &head = heads[bucket(x, z)];
		links.push_back({x, z, slot, head});
		head = int(links.size()) - 1;
	}
	template<class Visit>
	bool visit(int x, int z, Visit &&visit_slot) const {
		for (int i = heads[bucket(x, z)]; i >= 0; i = links[i].next) {
			const auto &link = links[i];
			if (x == link.x && z == link.z && !visit_slot(link.slot)) return false;
		}
		return true;
	}
};
} // namespace plaag

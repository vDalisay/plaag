"""How fast the Nest fills, from bot runs' Bones.

    python -B pace.py

BASE: Bones a run with nothing bought (18 bot runs, --repeatable --dodge --limit=1500,
seeds 43-60). FULL: the same seeds with --nest=full. A run in the middle earns, per
seed, between the two by how much of the Nest's price is paid (geometric). Each
trial shuffles the seeds into a career, buys the cheapest rank it can after each
run, and counts the runs to the first purchase and to the full Nest. Haulers add
their tenth a rank on top, as the results do."""
import random, statistics, re, os

HERE = os.path.dirname(os.path.abspath(__file__))
GD = os.path.join(HERE, '..', '..', '..', '..', '..', '..', '..', 'scripts', 'modes', 'endless', 'nest_upgrades.gd')

BASE = [14, 1017, 52, 4926, 10, 6146, 4261, 1099, 9268, 11, 13, 15, 8, 11, 14, 6, 12, 8]
FULL = [2674, 8686, 7492, 8093, 6148, 1585, 6685, 9369, 8576, 2047, 5818, 9213, 3884, 5839, 1217, 5689, 889, 2124]


def upgrades():
    """The costs, read from nest_upgrades.gd so the two never part."""
    t = open(GD, encoding='utf-8').read()
    out = {}
    for m in re.finditer(r'^\t"(\w+)": \["(\w+)", "[^"]*", .*?\[([\d, ]+)\]\],$', t, re.M):
        out[m.group(1)] = [int(v) for v in m.group(3).split(',')]
    return out


def career(costs, base, full, rng, cap=400):
    total = sum(sum(c) for c in costs.values())
    ranks = {k: 0 for k in costs}
    bones = 0
    spent = 0
    first = None
    order = list(range(len(base)))
    for run in range(1, cap + 1):
        i = rng.choice(order)
        p = spent / total
        b0, b1 = max(1, base[i]), max(1, full[i])
        earned = b0 ** (1 - p) * b1 ** p
        earned *= 1 + .1 * ranks['bones']
        bones += int(earned)
        while True:
            options = [(costs[k][ranks[k]], k) for k in costs if ranks[k] < len(costs[k])]
            if not options:
                return first, run
            c, k = min(options)
            if c > bones:
                break
            bones -= c
            spent += c
            ranks[k] += 1
            if first is None:
                first = run
    return first, None


def main(full):
    costs = upgrades()
    total = sum(sum(c) for c in costs.values())
    print('upgrades', len(costs), 'ranks', sum(len(c) for c in costs.values()), 'total cost', total, 'cheapest', min(min(c) for c in costs.values()))
    print('base: mean %.0f median %.0f' % (statistics.mean(BASE), statistics.median(BASE)))
    print('full: mean %.0f median %.0f' % (statistics.mean(full), statistics.median(full)))
    rng = random.Random(5)
    firsts, fulls = [], []
    for t in range(4000):
        f, n = career(costs, BASE, full, rng)
        firsts.append(f)
        fulls.append(n if n else 999)
    fulls.sort()
    print('runs to the first purchase: median %d, 90%% within %d' % (statistics.median(firsts), sorted(firsts)[int(.9 * len(firsts))]))
    print('runs to the full Nest: median %d, 10%%-90%% %d-%d' % (statistics.median(fulls), fulls[len(fulls) // 10], fulls[9 * len(fulls) // 10]))


if __name__ == '__main__':
    import sys
    full = [int(v) for v in sys.argv[1:]] if len(sys.argv) > 1 else FULL
    main(full)

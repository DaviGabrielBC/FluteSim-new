"""Charts comparing result folders that differ in arrival rate.

Each folder must already be merged (1-collectResults-v2.sh), so it has generalSimulationData.csv
next to the per-run files. Usage, from anywhere:

    python plot_rate_comparison.py                                   # default folders below
    python plot_rate_comparison.py scenario1_r4_min0:4 scenario1_r8_min0:8 scenario1_min0:12
    python plot_rate_comparison.py --results <SimulationResults folder> --out <charts folder> name:rate ...

Writes crash_rate.png, throughput.png and airborne_over_time.png to the output folder
(default: charts/ at the repository root).
"""
import argparse, csv, glob, logging, math, os, random, statistics as st

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import MultipleLocator

logging.getLogger("matplotlib.font_manager").setLevel(logging.ERROR)

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
DEFAULT_SETS = ["scenario1_r4_min0:4", "scenario1_r8_min0:8", "scenario1_min0:12"]
STABLE = 2800            # seconds of simulated time per run (maximumStableTime)
SAMPLE_EVERY = 1500      # summary-N.txt has one line per physics step (1/150 s); 1500 lines = 10 s

# Colours and ink (light chart surface)
SURFACE, INK, INK2, MUTED, GRID, AXIS = "#fcfcfb", "#0b0b0b", "#52514e", "#898781", "#e1e0d9", "#c3c2b7"
BLUE, BLUE_LIGHT = "#2a78d6", "#86b6ef"
ORDINAL = ["#86b6ef", "#2a78d6", "#104281"]   # low -> high arrival rate (validated ordinal ramp)

plt.rcParams.update({
    "font.family": ["Segoe UI", "DejaVu Sans"], "font.size": 10,
    "figure.facecolor": SURFACE, "axes.facecolor": SURFACE, "savefig.facecolor": SURFACE,
    "text.color": INK, "axes.labelcolor": INK2, "xtick.color": MUTED, "ytick.color": MUTED,
    "xtick.labelcolor": INK2, "ytick.labelcolor": INK2,
})


def t95(n):
    return {1: 12.706, 2: 4.303, 3: 3.182, 4: 2.776, 5: 2.571, 6: 2.447, 7: 2.365, 8: 2.306, 9: 2.262,
            14: 2.145, 19: 2.093, 23: 2.069, 28: 2.048}.get(n - 1, 2.0)


def mean_ci(xs):
    return st.mean(xs), t95(len(xs)) * st.stdev(xs) / math.sqrt(len(xs))


def load(folder):
    """Per-run crash rate (% of drones that took off) and landings per minute, plus airborne-over-time samples."""
    crash, land, series = [], [], []
    for r in list(csv.reader(open(os.path.join(folder, "generalSimulationData.csv"))))[1:]:
        e = int(r[0])
        # one scheduling list per station; sum the final takeoff/landing counts over all stations
        took = landed = 0
        for path in glob.glob(os.path.join(folder, f"schedulingList*-{e}.txt")):
            last = list(csv.reader(open(path)))[-1]
            took += int(last[3])
            landed += int(last[4])
        crash.append(100 * int(r[-4]) / took)
        land.append(landed / (STABLE / 60))
        pts = []
        with open(os.path.join(folder, f"summary-{e}.txt")) as fh:
            for i, line in enumerate(fh):
                if i % SAMPLE_EVERY == 0:
                    t, c = line.strip().split(",")
                    if 0 <= float(t) <= STABLE:
                        pts.append((float(t), int(c)))
        series.append(pts)
    n = min(len(s) for s in series)
    t = [series[0][k][0] for k in range(n)]
    per_t = [[s[k][1] for s in series] for k in range(n)]
    return dict(crash=crash, land=land, t=t, air_mean=[st.mean(v) for v in per_t],
                air_lo=[min(v) for v in per_t], air_hi=[max(v) for v in per_t])


def style(ax, title, subtitle, xlabel, ylabel):
    for side in ("top", "right", "left"):
        ax.spines[side].set_visible(False)
    ax.spines["bottom"].set_color(AXIS)
    ax.grid(axis="y", color=GRID, linewidth=0.8)
    ax.set_axisbelow(True)
    ax.tick_params(length=0, pad=6)
    ax.set_xlabel(xlabel, labelpad=8)
    ax.set_ylabel(ylabel, labelpad=8)
    ax.set_title(title, loc="left", fontsize=13, fontweight="semibold", color=INK, pad=30)
    ax.text(0, 1.035, subtitle, transform=ax.transAxes, fontsize=9.5, color=INK2, va="bottom")


def rate_axis(ax, rates):
    ax.set_xticks(rates)
    ax.set_xticklabels([f"{r:g}" for r in rates])
    ax.set_xlim(0, max(rates) + 2)


def crash_chart(data, rates, runs, out):
    fig, ax = plt.subplots(figsize=(7.5, 4.8), dpi=200)
    rng = random.Random(1)
    means = []
    for x, d in zip(rates, data):
        ax.scatter([x + rng.uniform(-0.28, 0.28) for _ in d["crash"]], d["crash"], s=16, color=BLUE_LIGHT,
                   edgecolors=SURFACE, linewidths=0.8, zorder=2)
        m, h = mean_ci(d["crash"])
        means.append(m)
        ax.errorbar(x, m, yerr=h, color=BLUE, linewidth=2, capsize=4, capthick=2, zorder=3)
        ax.annotate(f"{m:.1f}%", (x, m), xytext=(12, 0), textcoords="offset points", va="center",
                    fontsize=10.5, fontweight="semibold", color=INK)
    ax.plot(rates, means, color=BLUE, linewidth=2, solid_capstyle="round", zorder=3)
    ax.scatter(rates, means, s=70, color=BLUE, edgecolors=SURFACE, linewidths=2, zorder=4)
    ax.set_ylim(0, max(max(d["crash"]) for d in data) * 1.12)
    ax.yaxis.set_major_locator(MultipleLocator(5))
    ax.yaxis.set_major_formatter("{x:.0f}")
    rate_axis(ax, rates)
    style(ax, "Crashes grow much faster than traffic",
          f"Share of drones that crashed · dots = single runs ({runs}) · line = mean with 95% CI",
          "Arrival rate (drones per minute)", "Drones that crashed (%)")
    fig.tight_layout()
    fig.savefig(out)
    plt.close(fig)


def throughput_chart(data, rates, out):
    fig, ax = plt.subplots(figsize=(7.5, 4.8), dpi=200)
    top = max(rates) + 2
    ax.plot([0, top], [0, top], color=MUTED, linewidth=1, zorder=2)
    ax.text(top * 0.3, top * 0.3, "arrival rate (if every drone made it back)", rotation=45,
            transform_rotates_text=True, rotation_mode="anchor", color=INK2, fontsize=9, ha="left",
            va="bottom", transform=ax.transData)
    ms = [mean_ci(d["land"]) for d in data]
    ax.plot(rates, [m for m, _ in ms], color=BLUE, linewidth=2, solid_capstyle="round", zorder=3)
    ax.scatter(rates, [m for m, _ in ms], s=70, color=BLUE, edgecolors=SURFACE, linewidths=2, zorder=4)
    widest = max(h for _, h in ms)
    for x, (m, _) in zip(rates, ms):
        ax.annotate(f"{m:.2f}/min", (x, m), xytext=(0, -16), textcoords="offset points", ha="center",
                    va="top", fontsize=10, fontweight="semibold", color=INK)
    # gap between demand and landings at the highest rate
    xg, mg = rates[-1], ms[-1][0]
    ax.plot([xg + 0.5, xg + 0.5], [mg, xg], color=INK2, linewidth=1)
    for y in (mg, xg):
        ax.plot([xg + 0.38, xg + 0.62], [y, y], color=INK2, linewidth=1)
    ax.text(xg + 0.75, (mg + xg) / 2, f"{xg - mg:.1f}/min short:\ncrashed, still\nflying or still\nwaiting to\ntake off",
            color=INK2, fontsize=8.5, va="center")
    ax.set_ylim(0, top)
    rate_axis(ax, rates)
    ax.set_xlim(0, top + 1.8)
    style(ax, "The station tops out near 7 landings per minute",
          f"Drones that finished the round trip, per minute · mean of runs (95% CI within ±{widest:.1f}/min)",
          "Arrival rate (drones per minute)", "Landings per minute")
    fig.tight_layout()
    fig.savefig(out)
    plt.close(fig)


def airborne_chart(data, rates, out):
    fig, ax = plt.subplots(figsize=(7.5, 4.8), dpi=200)
    colors = ORDINAL if len(rates) == 3 else [BLUE] * len(rates)
    for d, r, c in zip(data, rates, colors):
        ax.fill_between(d["t"], d["air_lo"], d["air_hi"], color=c, alpha=0.12, linewidth=0, zorder=1)
        ax.plot(d["t"], d["air_mean"], color=c, linewidth=2, solid_capstyle="round", label=f"{r:g}/min", zorder=3)
        end = st.mean(d["air_mean"][-30:])
        ax.annotate(f"{r:g}/min · {end:.0f}", (d["t"][-1], d["air_mean"][-1]), xytext=(8, 0),
                    textcoords="offset points", va="center", fontsize=9.5, color=INK)
    ax.set_xlim(0, STABLE)
    ax.set_xticks(range(0, STABLE + 1, 400))
    ax.set_ylim(0, None)
    leg = ax.legend(title="Arrival rate", loc="upper left", frameon=False, fontsize=9, title_fontsize=9,
                    labelcolor=INK2, handlelength=1.6)
    leg.get_title().set_color(INK2)
    style(ax, "At 12/min the backlog never stops growing",
          "Drones in the air · line = mean of runs · band = lowest to highest run · end label = mean of last 5 min",
          "Simulated time (s)", "Drones in the air")
    fig.tight_layout()
    fig.subplots_adjust(right=0.86)
    fig.savefig(out)
    plt.close(fig)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("sets", nargs="*", default=DEFAULT_SETS, help="folder:rate pairs (rate in drones/min)")
    p.add_argument("--results", default=os.path.join(REPO, "SimulationResults"))
    p.add_argument("--out", default=os.path.join(REPO, "charts"))
    a = p.parse_args()
    sets = sorted(((s.rsplit(":", 1)[0], float(s.rsplit(":", 1)[1])) for s in a.sets), key=lambda s: s[1])
    os.makedirs(a.out, exist_ok=True)
    data = []
    for name, rate in sets:
        print(f"reading {name} ({rate:g}/min)")
        data.append(load(os.path.join(a.results, name)))
    rates = [r for _, r in sets]
    counts = sorted({len(d["crash"]) for d in data})
    runs = " or ".join(str(c) for c in counts) + " per rate"
    crash_chart(data, rates, runs, os.path.join(a.out, "crash_rate.png"))
    throughput_chart(data, rates, os.path.join(a.out, "throughput.png"))
    airborne_chart(data, rates, os.path.join(a.out, "airborne_over_time.png"))
    print("charts written to", a.out)


if __name__ == "__main__":
    main()

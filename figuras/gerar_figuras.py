"""Gera as figuras do RELATORIO_TECNICO.md a partir das pastas mescladas em SimulationResults.
Uso (na raiz do FluteSim):  python figuras/gerar_figuras.py"""
import csv
import glob
import math
import os
import statistics as st

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, Rectangle
from matplotlib.ticker import FuncFormatter, MultipleLocator

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "SimulationResults")
OUT = os.path.join(ROOT, "figuras")

# paleta de referência (slots 1-3, validados para todos os pares em modo claro e escuro)
SURFACE = "#fcfcfb"
INK = "#0b0b0b"
INK2 = "#52514e"
GRID = "#e4e3df"
COLOR = {"DoNothing": "#2a78d6", "SingleDrone original": "#eb6834", "SingleDrone corrigido": "#1baf7a"}
T95 = {9: 2.262}

plt.rcParams.update({
    "font.size": 9, "axes.edgecolor": INK2, "axes.labelcolor": INK2, "xtick.color": INK2, "ytick.color": INK2,
    "text.color": INK, "axes.facecolor": SURFACE, "figure.facecolor": SURFACE, "savefig.facecolor": SURFACE,
})


def virgula(x, nd=1):
    return f"{x:.{nd}f}".replace(".", ",")


def crash_rate(folder):
    """Média e meia-largura do IC 95% da taxa de colisão por execução (drones colididos / drones que decolaram)."""
    folder = os.path.join(RES, folder)
    rates = []
    for r in list(csv.reader(open(os.path.join(folder, "generalSimulationData.csv"))))[1:]:
        e = int(r[0])
        took = 0
        for s in glob.glob(os.path.join(folder, f"schedulingList*-{e}.txt")):
            took += int(list(csv.reader(open(s)))[-1][3])
        rates.append(100 * int(r[-4]) / took)
    h = T95.get(len(rates) - 1, 2.0) * st.stdev(rates) / math.sqrt(len(rates))
    return st.mean(rates), h


def style(ax, axis="y"):
    for side in ("top", "right"):
        ax.spines[side].set_visible(False)
    ax.grid(axis=axis, color=GRID, linewidth=0.8)
    ax.set_axisbelow(True)
    ax.tick_params(length=0)


# ---------------------------------------------------------------- figura 1: cenário 1, correções em sequência
stages = ["Código original", "+ transferência\n(handoffFix)", "Todas as correções"]
fig1 = {
    "DoNothing": ["scenario1_r8_approach0_min0", "scenario1_r8_approach0_handoffFix", "scenario1_r8_approach0_fix2"],
    "SingleDrone original": ["scenario1_r8_min0", "scenario1_r8_approach4_handoffFix", "scenario1_r8_approach4_fix2"],
    "SingleDrone corrigido": ["scenario1_r8_approach8_min0", "scenario1_r8_approach8_handoffFix", "scenario1_r8_approach8_fix2"],
}
fig, ax = plt.subplots(figsize=(7, 3.6), dpi=200)
width = 0.26
for k, (name, folders) in enumerate(fig1.items()):
    for i, f in enumerate(folders):
        m, h = crash_rate(f)
        x = i + (k - 1) * (width + 0.02)
        ax.bar(x, m, width, color=COLOR[name], label=name if i == 0 else None, zorder=2)
        ax.errorbar(x, m, yerr=h, color=INK2, linewidth=0.9, capsize=2.5, zorder=3)
        ax.text(x, m + h + 0.4, virgula(m), ha="center", va="bottom", fontsize=7.5, color=INK2)
ax.set_xticks(range(len(stages)))
ax.set_xticklabels(stages)
ax.set_ylabel("Taxa de colisão (%)")
ax.yaxis.set_major_formatter(FuncFormatter(lambda v, _: virgula(v, 0)))
style(ax)
ax.legend(frameon=False, loc="upper right", fontsize=8)
ax.set_title("Cenário 1 (8 drones/min, 1 estação): taxa de colisão com IC 95%", loc="left", fontsize=9.5, color=INK)
fig.tight_layout()
fig.savefig(os.path.join(OUT, "fig1_cenario1_correcoes.png"))
plt.close(fig)

# ---------------------------------------------------------------- figura 2: cenário 2, estrutura do espaço aéreo
rows = [
    ("DoNothing, estação sorteada", "DoNothing", "scenario2_r12_approach0_fix2"),
    ("DoNothing + estação mais próxima", "DoNothing", "scenario2_r12_approach0_nearest"),
    ("DoNothing + camadas por sentido", "DoNothing", "scenario2_r12_approach0_split"),
    ("DoNothing + ambas", "DoNothing", "scenario2_r12_approach0_struct"),
    ("SingleDrone original, estação sorteada", "SingleDrone original", "scenario2_r12_approach4_fix2"),
    ("SingleDrone corrigido, estação sorteada", "SingleDrone corrigido", "scenario2_r12_approach8_fix2"),
    ("SingleDrone corrigido + ambas", "SingleDrone corrigido", "scenario2_r12_approach8_struct"),
]
fig, ax = plt.subplots(figsize=(7, 3.4), dpi=200)
for i, (label, name, f) in enumerate(rows):
    m, h = crash_rate(f)
    y = len(rows) - 1 - i
    ax.barh(y, m, 0.62, color=COLOR[name], zorder=2)
    ax.errorbar(m, y, xerr=h, color=INK2, linewidth=0.9, capsize=2.5, zorder=3)
    ax.text(m + h + 0.06, y, f"{virgula(m, 2)}%", va="center", fontsize=7.5, color=INK2)
ax.set_yticks(range(len(rows)))
ax.set_yticklabels([r[0] for r in reversed(rows)])
ax.set_xlabel("Taxa de colisão (%)")
ax.xaxis.set_major_locator(MultipleLocator(1))
ax.xaxis.set_major_formatter(FuncFormatter(lambda v, _: virgula(v, 0)))
ax.set_xlim(0, 4.3)
style(ax, axis="x")
fig.suptitle("Cenário 2 (12 drones/min, 2 estações): estrutura do espaço aéreo, taxa de colisão com IC 95%",
             x=0.015, ha="left", fontsize=9.5, color=INK)
fig.tight_layout()
fig.savefig(os.path.join(OUT, "fig2_cenario2_estrutura.png"))
plt.close(fig)

# ---------------------------------------------------------------- figura 3: onde ocorrem as colisões (cenário 2)
panels = [
    ("DoNothing, estação sorteada", "DoNothing", "scenario2_r12_approach0_fix2"),
    ("DoNothing + estação mais próxima + camadas", "DoNothing", "scenario2_r12_approach0_struct"),
    ("SingleDrone corrigido, estação sorteada", "SingleDrone corrigido", "scenario2_r12_approach8_fix2"),
    ("SingleDrone corrigido + estação mais próxima + camadas", "SingleDrone corrigido", "scenario2_r12_approach8_struct"),
]
fig, axes = plt.subplots(2, 2, figsize=(7, 7.6), dpi=200)
for ax, (title, name, f) in zip(axes.flat, panels):
    events = {}
    for r in list(csv.reader(open(os.path.join(RES, f, "droneCollisionData.csv"))))[1:]:
        if len(r) > 11 and r[10].strip():
            events.setdefault((r[0], tuple(sorted((r[10].strip(), r[11].strip())))), (float(r[4]), float(r[6])))
    ax.add_patch(Rectangle((-450, -450), 900, 900, fill=False, edgecolor=INK2, linewidth=0.8, linestyle="--"))
    for zs in (-700, 700):
        ax.add_patch(Circle((0, zs), 200, fill=False, edgecolor=INK2, linewidth=0.8))
        ax.plot(0, zs, marker="s", markersize=4, color=INK2)
    xs = [p[0] for p in events.values()]
    zs_ = [p[1] for p in events.values()]
    ax.scatter(xs, zs_, s=16, color=COLOR[name], edgecolors=SURFACE, linewidths=0.6, zorder=3)
    ax.set_xlim(-950, 950)
    ax.set_ylim(-950, 950)
    ax.set_aspect("equal")
    ax.set_xticks([])
    ax.set_yticks([])
    for side in ax.spines.values():
        side.set_visible(False)
    ax.set_title(f"{title}\n{len(events)} colisões em 10 execuções", fontsize=8.5, color=INK)
fig.text(0.5, 0.012, "Vista superior. Tracejado: área de entregas (900 m × 900 m).\n"
         "Círculos: área das estações (raio de 200 m). Cada ponto é uma colisão.", ha="center", fontsize=7.5, color=INK2)
fig.tight_layout(rect=(0, 0.045, 1, 1))
fig.savefig(os.path.join(OUT, "fig3_locais_colisoes.png"))
plt.close(fig)


# ---------------------------------------------------------------- figura 4: comparação principal (só a evasão muda)
def per_run_rows(folder, prefix):
    for path in glob.glob(os.path.join(ROOT, folder, f"{prefix}-*.csv")):
        for r in csv.reader(open(path)):
            if r and r[0].strip().isdigit():
                yield r


def crash_rate_runs(folder):
    """Como crash_rate, mas a partir dos arquivos por execução (pastas mescladas ou não)."""
    rates = []
    for r in per_run_rows(folder, "generalSimulationData"):
        took = sum(int(list(csv.reader(open(s)))[-1][3])
                   for s in glob.glob(os.path.join(ROOT, folder, f"schedulingList*-{int(r[0])}.txt")))
        rates.append(100 * int(r[-4]) / took)
    h = T95.get(len(rates) - 1, 2.0) * st.stdev(rates) / math.sqrt(len(rates))
    return st.mean(rates), h


def en_route_events(folder):
    """Eventos de colisão (pares) a mais de 230 m da estação, somados nas 10 execuções."""
    ev = {}
    for r in per_run_rows(folder, "droneCollisionData"):
        if len(r) > 11:
            ev.setdefault((r[0], tuple(sorted((r[10].strip(), r[11].strip())))), float(r[2]))
    return sum(d > 230 for d in ev.values())


COLOR["Corrigido, último recurso"] = "#f2a600"
B = "Builds"
fig4 = {  # (cenário publicado, + regra de transferência); None = não terminou
    "DoNothing": (f"{B}/FluteSimA/SimulationResults/full_r12s2_a0_published",
                  "SimulationResults/scenario2_r12_approach0_handoffFix"),
    "SingleDrone original": ("SimulationResults/scenario2_r12_min0",
                             "SimulationResults/scenario2_r12_approach4_handoffFix"),
    "SingleDrone corrigido": (None, f"{B}/FluteSimA/SimulationResults/full_r12s2_a8df_handoff"),
    "Corrigido, último recurso": (f"{B}/FluteSimC/SimulationResults/full_r12s2_a8lr_published",
                                  f"{B}/FluteSimB/SimulationResults/full_r12s2_a8lr_handoff"),
}
groups = ["Cenário publicado", "+ regra de transferência\n(handoffFix)"]
fig, axes = plt.subplots(1, 2, figsize=(7.4, 3.5), dpi=200)
width = 0.2
for k, (name, folders) in enumerate(fig4.items()):
    for i, f in enumerate(folders):
        x = i + (k - 1.5) * (width + 0.015)
        if f is None:
            for ax in axes:
                ax.text(x, 0.15 if ax is axes[0] else 3, "não\nterminou", ha="center", va="bottom", fontsize=6.5,
                        color=INK2, rotation=90)
            continue
        m, h = crash_rate_runs(f)
        axes[0].bar(x, m, width, color=COLOR[name], zorder=2,
                    label={"SingleDrone corrigido": "Corrigido, sempre ativo"}.get(name, name) if i == 1 else None)
        axes[0].errorbar(x, m, yerr=h, color=INK2, linewidth=0.9, capsize=2.5, zorder=3)
        axes[0].text(x, m + h + 0.12, virgula(m), ha="center", va="bottom", fontsize=7.5, color=INK2)
        n = en_route_events(f)
        axes[1].bar(x, n, width, color=COLOR[name], zorder=2)
        axes[1].text(x, n + 1.5, str(n), ha="center", va="bottom", fontsize=7.5, color=INK2)
for ax, ylabel, title in zip(axes, ["Taxa de colisão (%)", "Colisões a mais de 230 m da estação"],
                             ["(a) Taxa de colisão, IC 95%", "(b) Colisões em rota, 10 execuções"]):
    ax.set_xticks(range(len(groups)))
    ax.set_xticklabels(groups, fontsize=8)
    ax.set_ylabel(ylabel)
    ax.set_title(title, loc="left", fontsize=9, color=INK)
    style(ax)
axes[0].yaxis.set_major_formatter(FuncFormatter(lambda v, _: virgula(v, 0)))
fig.legend(*axes[0].get_legend_handles_labels(), frameon=False, loc="lower center", ncol=4, fontsize=7.5)
fig.suptitle("Cenário 2 (12 drones/min, 2 estações), estação sorteada, cruzeiro a 30 m: só a evasão muda",
             x=0.015, ha="left", fontsize=9.5, color=INK)
fig.tight_layout(rect=(0, 0.07, 1, 1))
fig.savefig(os.path.join(OUT, "fig4_comparacao_evasao.png"))
plt.close(fig)
print("figuras geradas em", OUT)

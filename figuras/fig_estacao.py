"""Desenha o esquema da estação Stat-C2-2pads (área de cobertura, pontos O e O', espera) a partir do código
Assets/code/stationScripts/drems/Static Dronepad Allocation/Stat_C2_2pads.cs e de Soares et al. (2025).
Uso (na raiz do FluteSim):  python figuras/fig_estacao.py"""
import math
import os

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyArrowPatch, Rectangle

OUT = os.path.dirname(os.path.abspath(__file__))
SURFACE, INK, INK2, GRID = "#fcfcfb", "#0b0b0b", "#52514e", "#e4e3df"
PARTIDA, CHEGADA, BORDA = "#2a78d6", "#eb6834", "#52514e"
plt.rcParams.update({"font.size": 8, "text.color": INK, "figure.facecolor": SURFACE, "savefig.facecolor": SURFACE})

RC = 200.0       # raio de cobertura da estação (m)
ESPERA = 185.0   # onde o drone em espera acaba parando, no código original (cerca de 183 m)


def pol(r, graus):
    return (r * math.cos(math.radians(graus)), r * math.sin(math.radians(graus)))


def seta(ax, pts, cor):
    for p, q in zip(pts[:-2], pts[1:-1]):
        ax.plot(*zip(p, q), color=cor, lw=1.6, solid_capstyle="round")
    ax.add_patch(FancyArrowPatch(pts[-2], pts[-1], arrowstyle="-|>", mutation_scale=10, color=cor, lw=1.6,
                                 shrinkA=0, shrinkB=0))


def ponto(ax, p, rotulo, dx, dy, ha="left", va="center", cor=INK):
    ax.plot(*p, "o", ms=3.5, color=cor, zorder=5)
    ax.text(p[0] + dx, p[1] + dy, rotulo, ha=ha, va=va, fontsize=8, color=cor)


fig, (a, b) = plt.subplots(1, 2, figsize=(7.4, 3.4), dpi=200, gridspec_kw={"width_ratios": [1, 1.35]})

# ---------------------------------------------------------------- (a) vista de cima
a.set_aspect("equal")
a.axis("off")
a.add_patch(Rectangle((-240, 250), 480, 60, color=GRID, lw=0))
a.text(-35, 280, "área de entregas", ha="center", va="center", color=INK2)
a.add_patch(Circle((0, 0), RC, facecolor=PARTIDA, alpha=0.06, lw=0))
a.add_patch(Circle((0, 0), RC, fill=False, edgecolor=BORDA, lw=1, ls="--"))
a.plot(*zip((0, 0), pol(RC, -35)), color=INK2, lw=0.8)
a.text(*pol(112, -48), "$R_c$ = 200 m", color=INK2, ha="center", va="center")
for x in (-8, 8):
    a.add_patch(Rectangle((x - 5, -5), 10, 10, color=INK, lw=0, zorder=4))
a.text(0, -22, "estação\n(2 pads)", ha="center", va="top", color=INK)

o_ = pol(RC, 72)
seta(a, [(8, 0), o_, pol(300, 72)], PARTIDA)
ponto(a, o_, "O′", 10, -4)
a.text(pol(115, 72)[0] + 12, pol(115, 72)[1], "partida", color=PARTIDA, ha="left", va="center", rotation=72)

entra, espera = pol(300, 115), pol(ESPERA, 115)
seta(a, [entra, espera, (-8, 0)], CHEGADA)
ponto(a, espera, "espera", -10, -6, ha="right")
a.text(pol(105, 115)[0] - 12, pol(105, 115)[1], "chegada", color=CHEGADA, ha="right", va="center", rotation=-65)
a.set_xlim(-235, 235)
a.set_ylim(-215, 310)
a.set_title("(a) Vista de cima", loc="left", fontsize=9)

# ---------------------------------------------------------------- (b) corte lateral (chegada à esquerda, partida à direita)
X = 290
b.add_patch(Rectangle((-RC, 0), 2 * RC, 54, color=PARTIDA, alpha=0.06, lw=0))
for x in (-RC, RC):
    b.axvline(x, color=BORDA, lw=1, ls="--")
b.text(0, 51, "controle da estação (DEM)", ha="center", va="top", color=INK2)
for x in (-(RC + X) / 2, (RC + X) / 2):
    b.text(x, 51, "evasão\na bordo", ha="center", va="top", color=INK2)

seta(b, [(6, 0), (6, 40), (RC, 40), (RC + 30, 30), (X, 30)], PARTIDA)
ponto(b, (6, 40), "O", 5, 2.5, va="bottom")
ponto(b, (RC, 40), "O′", 5, 2.5, va="bottom")
b.text(RC / 2, 41.5, "partida, a 40 m", color=PARTIDA, ha="center", va="bottom")

seta(b, [(-X, 30), (-ESPERA, 30), (-6, 10), (-6, 0)], CHEGADA)
ponto(b, (-ESPERA, 30), "espera", 0, 3, ha="center", va="bottom")
b.text(-RC + 10, 26.5, "chegada, a 30 m", color=CHEGADA, ha="left", va="top", rotation=-7)

b.set_xlim(-X, X)
b.set_ylim(0, 54)
b.set_xticks([-200, -100, 0, 100, 200])
b.xaxis.set_major_formatter(plt.FuncFormatter(lambda v, _: f"{abs(v):.0f}"))
b.set_xlabel("distância à estação (m)", color=INK2)
b.set_ylabel("altitude (m)", color=INK2)
for lado in ("top", "right"):
    b.spines[lado].set_visible(False)
b.tick_params(colors=INK2, labelsize=7.5)
b.set_title("(b) Corte lateral", loc="left", fontsize=9)

fig.tight_layout(pad=0.4, w_pad=1.5)
fig.savefig(os.path.join(OUT, "fig_estacao.png"))
print("ok", os.path.join(OUT, "fig_estacao.png"))

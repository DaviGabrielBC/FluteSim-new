"""Desenha o esquema do desvio do SingleDrone (baseado na Fig. 3 de Oliveira et al., 2024).
Uso (na raiz do FluteSim):  python figuras/fig_singledrone.py"""
import math
import os

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Arc, Circle, FancyArrowPatch, Wedge

OUT = os.path.dirname(os.path.abspath(__file__))
SURFACE, INK, INK2, GRID = "#fcfcfb", "#0b0b0b", "#52514e", "#e4e3df"
AZUL, LARANJA, VERDE = "#2a78d6", "#eb6834", "#1baf7a"
plt.rcParams.update({"font.size": 9, "text.color": INK, "figure.facecolor": SURFACE, "savefig.facecolor": SURFACE})

D, RS = 60.0, 30.0                       # distância até B e raio de segurança (m)
BETA = math.degrees(math.asin(RS / D))   # semiângulo do cone: 30°
ALFA = 12.0                              # ângulo entre a linha de visada e a velocidade relativa
SIGMA = BETA - ALFA                      # menor giro: 18°
B = (D, 0.0)


def pol(r, graus):
    return (r * math.cos(math.radians(graus)), r * math.sin(math.radians(graus)))


def seta(p, q, cor, lw=1.8, estilo="-|>", ls="-", z=4):
    ax.add_patch(FancyArrowPatch(p, q, arrowstyle=estilo, mutation_scale=11, color=cor, lw=lw, linestyle=ls,
                                 shrinkA=0, shrinkB=0, zorder=z))


def arco(r, a0, a1, rotulo, r_txt, cor=INK2):
    ax.add_patch(Arc((0, 0), 2 * r, 2 * r, theta1=a0, theta2=a1, color=cor, lw=1, zorder=3))
    x, y = pol(r_txt, (a0 + a1) / 2)
    ax.text(x, y, rotulo, ha="center", va="center", fontsize=10, color=cor)


fig, ax = plt.subplots(figsize=(7.2, 3.3), dpi=200)
ax.set_aspect("equal")
ax.axis("off")

# cone de colisão e raio de segurança de B
L = 95
ax.add_patch(Wedge((0, 0), L, -BETA, BETA, color=AZUL, alpha=0.08, lw=0, zorder=1))
for s in (1, -1):
    ax.plot(*zip((0, 0), pol(L, s * BETA)), color=AZUL, lw=0.9, zorder=2)
ax.text(*pol(L + 3, BETA + 1), "cone de\ncolisão", color=AZUL, fontsize=8, ha="left", va="bottom")
ax.add_patch(Circle(B, RS, facecolor=GRID, edgecolor=INK2, lw=0.9, ls="--", alpha=0.7, zorder=1))
ax.plot(*zip(B, (B[0] + RS * math.cos(math.radians(-115)), RS * math.sin(math.radians(-115)))), color=INK2, lw=0.8)
ax.text(B[0] - 8, -15, "$R_s$", fontsize=10, color=INK2, ha="right")

# linha de visada
seta((0, 0), (B[0] - 3, 0), INK2, lw=1.0)
ax.text(40, -4.5, r"$\vec{v}_{\mathrm{los}}$", fontsize=10, color=INK2, ha="center", va="top")

# trajetória prevista e ponto de maior aproximação
cpa = pol(D * math.cos(math.radians(ALFA)), ALFA)
ax.plot(*zip(pol(45, ALFA), pol(88, ALFA)), color=LARANJA, lw=1, ls=(0, (3, 2)), zorder=3)
ax.plot(*zip(B, cpa), color=INK, lw=0.9, ls=":", zorder=4)
ax.plot(*cpa, "o", ms=3, color=INK, zorder=5)
ax.text(cpa[0] + 3.5, cpa[1] - 1, r"$d\,\mathrm{sen}\,\alpha < R_s$", fontsize=9, va="top")

# velocidade relativa antes e depois do desvio
seta((0, 0), pol(45, ALFA), LARANJA)
ax.text(*pol(47, ALFA - 4), r"$\vec{v}_{\mathrm{rel}}$", color=LARANJA, fontsize=10, va="top")
seta((0, 0), pol(45, BETA), VERDE)
ax.text(*pol(47, BETA + 5), "após o desvio", color=VERDE, fontsize=8, ha="right", va="bottom")

# ângulos
arco(22, 0, ALFA, r"$\alpha$", 26.5)
arco(33, ALFA, BETA, r"$\sigma$", 37)
arco(17, -BETA, 0, r"$\beta$", 21.5)

# drones
for (x, y), nome, dx, dy, ha, va in (((0, 0), "A", -3, 3, "right", "bottom"), (B, "B", 3, -3, "left", "top")):
    ax.plot(x, y, "s", ms=6, color=INK, zorder=6)
    ax.text(x + dx, y + dy, nome, fontsize=10, fontweight="bold", ha=ha, va=va)

passos = (
    "1. B está no raio de detecção (100 m) de A,\n"
    "    e a trajetória prevista passa a menos de\n"
    "    $R_s$ = 30 m dele: há conflito.\n\n"
    "2. A gira a velocidade pelo menor ângulo,\n"
    r"    $\sigma = \beta - |\alpha|$, até a borda do cone," "\n"
    "    para o lado em que ela já está.\n\n"
    "3. A reduz a velocidade à metade até\n"
    "    o fim do desvio."
)
ax.text(108, 0, passos, fontsize=8.2, va="center", ha="left", linespacing=1.35)

ax.set_xlim(-8, 185)
ax.set_ylim(-50, 60)
fig.tight_layout(pad=0.3)
fig.savefig(os.path.join(OUT, "fig_singledrone.png"))
print("ok", os.path.join(OUT, "fig_singledrone.png"))

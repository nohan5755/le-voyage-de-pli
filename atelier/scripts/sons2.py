"""Les sons de la glissade, de la météo, des habitants et de la fête. sons2.py <dossier des sons>"""

import sys

exec(open(sys.path[0] + "/outils_sons.py").read())  # partagé tel quel, avec ses variables


def lent(d, h):
    """un hasard qui ondule doucement, entre -1 et 1"""
    x = f(bl(d + 2), None, h)[R : R + int(R * d)]
    return x / np.abs(x).max()


# --- la glissade : l'herbe et le tissu qui filent (en boucle)
d, k = 3.0, int(0.5 * R)
x = f(bl(d + 0.5), 700, 5200) * (0.55 + 0.25 * lent(d + 0.5, 9)) + 0.8 * f(bl(d + 0.5), 140, 620) * (0.6 + 0.3 * lent(d + 0.5, 5))
ec("glisse", boucle(x, k), 0.5)
# --- la pluie (en boucle) : un drap fin, et des gouttes une à une
d = 6.0
n = int(R * (d + 0.5))
x = 0.30 * f(bl(d + 0.5), 1800, 9000) + 0.20 * f(bl(d + 0.5), 300, 1500)
for i in range(420):
    t = T(0.05)
    h = g.uniform(1100, 4200)
    y = np.sin(ph(h + 900 * np.exp(-t * 90))) * np.exp(-t / g.uniform(0.004, 0.012)) * g.uniform(0.15, 1.0) ** 2
    q = g.integers(0, n - len(y))
    x[q : q + len(y)] += 1.5 * y
ec("pluie", boucle(x, int(0.5 * R)), 0.55)
# une goutte, un tonnerre tout rond et lointain, une rafale
t = T(0.22)
ec("goutte", np.sin(ph(620 + 900 * np.minimum(t / 0.05, 1) ** 1.6)) * env(t, 0.003, 0.035), 0.45)
t = T(3.2)
ec("tonnerre", f(bl(3.2), 28, 130) * (env(t, 0.25, 0.9) + 0.6 * np.exp(-(((t - 1.0) / 0.35) ** 2))) * (0.8 + 0.3 * lent(3.2, 6)), 0.6)
t = T(2.6)
c = np.sin(np.pi * t / 2.6) ** 2
ec("rafale", sum(f(bl(2.6), h * 0.8, h * 1.2) * np.exp(-(((t / 2.6 - 0.5 - 0.25 * np.sin(i)) / 0.3) ** 2)) for i, h in enumerate((260, 420, 680, 1100))) * c, 0.6)
# --- toc toc
x = np.zeros(int(R * 0.62))
for q, v in ((0.0, 1.0), (0.17, 0.85), (0.34, 1.0)):
    t = T(0.12)
    y = (np.sin(ph(210 * np.exp(-t * 9))) + 0.4 * np.sin(ph(np.full_like(t, 530.0)))) * env(t, 0.001, 0.022) * v
    x[int(q * R) : int(q * R) + len(y)] += y
ec("toc", x, 0.7)
# --- la fête : une fusée qui siffle, son bouquet, des pattes qui applaudissent
t = T(0.95)
ec("fusee", (np.sin(ph(700 + 1500 * (t / 0.95) ** 1.5 + 30 * np.sin(t * 60))) * 0.5 + 0.5 * f(bl(0.95), 2500, 7000)) * np.sin(np.pi * np.minimum(t / 0.95, 1)) ** 0.7, 0.32)
t = T(2.2)
x = f(bl(2.2), 45, 420) * env(t, 0.004, 0.16) * 2.2
for i in range(90):
    q = 0.10 + 1.5 * g.uniform() ** 0.7
    u = T(0.10)
    y = np.sin(ph(np.full_like(u, g.uniform(1800, 5200)))) * np.exp(-u / 0.018) * 0.22 * np.exp(-q / 0.8)
    a = int(q * R)
    x[a : a + len(y)] += y[: len(x) - a]
ec("bouquet", x, 0.62)
x = np.zeros(int(R * 2.4))
for i in range(150):
    q = g.uniform(0, 2.2)
    u = T(0.06)
    y = f(bl(0.06), g.uniform(500, 900), g.uniform(1800, 3200)) * env(u, 0.001, 0.012) * np.sin(np.pi * min(q / 2.2, 1)) ** 0.5 * g.uniform(0.4, 1)
    a = int(q * R)
    x[a : a + len(y)] += y[: len(x) - a]
ec("applaudit", x, 0.5)
# --- un carillon qui monte (une lettre a changé quelque chose), un flocon
ec("carillon", suite([(0.0, 784, 0.5), (0.13, 988, 0.5), (0.26, 1175, 0.5), (0.42, 1568, 0.9), (0.62, 1976, 0.7)], 2.0), 0.5)
ec("flocon", suite([(0.0, 2349, 0.5), (0.22, 3136, 0.7), (0.5, 2637, 0.9), (0.85, 3951, 1.0)], 2.4), 0.32)

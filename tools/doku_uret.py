# H3 (v33): şehir shader'ı için küçük, tekrar eden dokular (yalnız numpy + PIL).
# Kullanım (proje kökünden): python3 tools/doku_uret.py  → art/textures/*.png
import numpy as np
from PIL import Image
rng = np.random.default_rng(31)
N = 256
OUT = 'art/textures/'


def vnoise(n, cells):
    # döşenebilir değer gürültüsü (kenarlar sarar)
    g = rng.random((cells, cells))
    x = np.arange(n) * cells / n
    i0 = np.floor(x).astype(int); f = x - i0; f = f * f * (3 - 2 * f)
    i1 = (i0 + 1) % cells
    a = g[i0][:, i0]; b = g[i0][:, i1]; c = g[i1][:, i0]; d = g[i1][:, i1]
    fx = f[None, :]; fy = f[:, None]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def fbm(n, oct_=5, base=4):
    s = np.zeros((n, n)); amp = 1.0; tot = 0
    for o in range(oct_):
        s += vnoise(n, base * 2 ** o) * amp; tot += amp; amp *= 0.5
    return s / tot


def save_l(a, name):
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8), 'L').save(OUT + name, optimize=True)


# sıva: yumuşak lekeler + ince kum dokusu + birkaç nem lekesi
siva = 0.55 + 0.35 * (fbm(N, 5, 3) - 0.5) * 2 + 0.06 * (rng.random((N, N)) - 0.5)
stain = fbm(N, 3, 2)
siva -= np.clip((stain - 0.62) * 1.6, 0, 0.25)
save_l(siva, 'siva.png')

# kesme taş (3 m karo): 0.45 m sıralar, değişken blok boyu, koyu derz
tas = np.zeros((N, N)); rowh = 38
grain = fbm(N, 4, 8)
for r0 in range(0, N, rowh):
    x = int(rng.integers(0, 40)); r1 = min(N, r0 + rowh)
    while x < N + 60:
        L = int(rng.integers(55, 110)); sh = 0.72 + rng.random() * 0.25
        xs = np.arange(x, x + L) % N
        tas[r0:r1][:, xs] = sh
        tas[r0:r1, x % N] = 0.38; tas[r0:r1, (x + 1) % N] = 0.42
        x += L
    tas[r0:r0 + 2, :] = 0.38
tas = tas * (0.88 + 0.24 * grain)
save_l(tas, 'tas.png')

# asfalt (8 m karo): R tane dokusu, G çatlak, B yama
gr = 0.5 + 0.5 * (fbm(N, 6, 16) - 0.5) * 2 + 0.25 * (rng.random((N, N)) - 0.5)
crack = np.zeros((N, N))
for _ in range(7):
    p = rng.random(2) * N; ang = rng.random() * np.pi * 2
    for _s in range(160):
        ang += (rng.random() - 0.5) * 0.9
        p = (p + np.array([np.cos(ang), np.sin(ang)]) * 1.2) % N
        crack[int(p[1]), int(p[0])] = 1.0
crack = np.maximum(crack, np.roll(crack, 1, 0) * 0.6)
patch = np.zeros((N, N)); yy, xx = np.mgrid[0:N, 0:N]
for _ in range(3):
    cx, cy = rng.random(2) * N; w, h = 20 + rng.random(2) * 40
    dx = np.minimum(abs(xx - cx), N - abs(xx - cx)); dy = np.minimum(abs(yy - cy), N - abs(yy - cy))
    patch[(dx < w) & (dy < h)] = 1.0
rgb = np.stack([np.clip(gr, 0, 1), crack, patch], -1)
Image.fromarray((rgb * 255).astype(np.uint8), 'RGB').save(OUT + 'asfalt.png', optimize=True)

# grafiti: saydam zemin üstünde soyut kalın sprey çizgileri (yazı değil)
G = np.zeros((N, N, 4))
cols = [(0.9, 0.2, 0.25), (0.2, 0.5, 0.9), (0.95, 0.8, 0.2), (0.3, 0.75, 0.35), (0.85, 0.4, 0.85), (0.1, 0.1, 0.1)]
for k in range(9):
    col = cols[k % len(cols)]
    p = np.array([rng.random() * N, 40 + rng.random() * (N - 80)]); ang = rng.random() * np.pi * 2
    rad = 3 + rng.random() * 5
    for _s in range(int(60 + rng.random() * 120)):
        ang += (rng.random() - 0.5) * 0.7
        p = p + np.array([np.cos(ang), np.sin(ang) * 0.6]) * 1.6
        p[1] = np.clip(p[1], 20, N - 20); p[0] %= N
        dx = np.minimum(abs(xx - p[0]), N - abs(xx - p[0])); d = np.hypot(dx, yy - p[1])
        m = np.clip(1.2 - d / rad, 0, 1)
        G[..., :3] = G[..., :3] * (1 - m[..., None]) + np.array(col) * m[..., None]
        G[..., 3] = np.maximum(G[..., 3], m)
Image.fromarray((np.clip(G, 0, 1) * 255).astype(np.uint8), 'RGBA').save(OUT + 'grafiti.png', optimize=True)
print('tamam')

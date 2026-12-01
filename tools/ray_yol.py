# v104 ACİL: Tramvay ve vapur hatlarını binalardan arındırır.
# Kullanım (proje kökünden): python3 tools/ray_yol.py [--yaz]      sonra: python3 tools/arazi_uret.py
#   --yaz olmadan yalnız rapor verir (önce/sonra ihlal sayıları, koridora düşen mekânlar).
# Yaptıkları:
#   1) Tramvay hatları (ray1 T1, ray6 T2 İstiklal, ray7 T3 Moda): köşeler kurp (yay) ile yumuşatılır (fillet,
#      ikinci dereceden Bezier, yarıçap R_TRAM karo). routes.json "pts" yoğun noktalı eğriyle değişir.
#   2) Ray koridoru: eğri boyunca 3 karo genişlikte bant; banttaki BINA karoları taş döşemeli MEYDAN (PLAZA) olur,
#      orta çizgi RAY (suda KÖPRÜ). Eski (keskin köşeli) rayın artakalan karoları MEYDAN olur. Simge yapı
#      (LANDMARK), stat, park, rıhtıma dokunulmaz.
#   3) Vapur hatları: ara köşeler yumuşatılır (iskele bacağı düz kalır, pruva yönü değişmez); iskeledeki gövde
#      karaya/binaya taşıyorsa iskele noktası pruva doğrultusunda geri çekilir (iskele köprüsü vapur3d'de uzar).
# tools/tilegen.py aynı koridoru çizer (yeniden üretimde kaybolmasın). Ölçüm: tools/ray_kontrol.py.
import json, math, sys
import numpy as np
from PIL import Image

WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
WORLD = 48.0
TRAMS = {'ray1': (3.5, 59.0, 21.0), 'ray6': (2.5, 80.0, 19.0), 'ray7': (2.5, 80.0, 19.0)}   # yarıçap karo, modül boyu px, en px
R_FERRY = 3.0
FERRY_L, FERRY_W = 272.0, 64.0
TRAM_OK = {STREET, PLAZA, PARK, ROAD, RAIL, BRIDGE, QUAY, SAND, PITCH}
FERRY_OK = {WATER, BRIDGE}
yaz = '--yaz' in sys.argv

R = json.load(open('data/routes.json'))
a = np.array(Image.open('data/tiles.png').convert('RGB'))
T = a[:, :, 0].copy()
H, W = T.shape


def fillet(pts, rad, nseg=8):
    p = [np.array(q, float) for q in pts]
    out = [p[0]]
    for i in range(1, len(p) - 1):
        P, B, N = p[i - 1], p[i], p[i + 1]
        l1, l2 = np.linalg.norm(B - P), np.linalg.norm(N - B)
        if l1 < 1e-6 or l2 < 1e-6:
            continue
        d1, d2 = (B - P) / l1, (N - B) / l2
        if float(np.dot(d1, d2)) > 0.998:
            out.append(B)
            continue
        r = min(rad, 0.45 * l1, 0.45 * l2)
        S, E = B - d1 * r, B + d2 * r
        for k in range(nseg + 1):
            t = k / nseg
            out.append((1 - t) ** 2 * S + 2 * (1 - t) * t * B + t * t * E)
    out.append(p[-1])
    clean = [out[0]]
    for q in out[1:]:
        if np.linalg.norm(q - clean[-1]) > 0.05:
            clean.append(q)
    return [[round(float(q[0]), 2), round(float(q[1]), 2)] for q in clean]


def tile(px, py, TT):
    x, y = int(px / WORLD), int(py / WORLD)
    if x < 0 or y < 0 or x >= W or y >= H:
        return -1
    return int(TT[y, x])


def foot_bad(c, d, l_px, w_px, ok, TT):
    n = np.array([-d[1], d[0]])
    bad = []
    for fl in (-0.5, 0.0, 0.5):
        for fw in (-0.5, 0.0, 0.5):
            q = c + d * (l_px * fl) + n * (w_px * fw)
            t = tile(q[0], q[1], TT)
            if t not in ok:
                bad.append((q, t))
    return bad


def sweep_rigid(pts, l_px, w_px, ok, TT):
    """Rijit gövde (vapur): merkez hat üstünde, yön o kesimin doğrultusu (vehicles.pose_of gibi)."""
    p = [np.array(q, float) * WORLD for q in pts]
    bad = []
    for a0, b0 in zip(p[:-1], p[1:]):
        ln = float(np.linalg.norm(b0 - a0))
        if ln < 1e-6:
            continue
        d = (b0 - a0) / ln
        k = 0
        while k * 12.0 <= ln:
            bad += foot_bad(a0 + d * (k * 12.0), d, l_px, w_px, ok, TT)
            k += 1
        bad += foot_bad(b0, d, l_px, w_px, ok, TT)
    return bad


def sweep(pts, l_px, w_px, ok, TT):
    """Hat boyunca l_px boyunda bir gövde kaydırılır (eklemli tramvay modülü / vapur). İhlal listesi döner."""
    p = [np.array(q, float) * WORLD for q in pts]
    cum = [0.0]
    for i in range(1, len(p)):
        cum.append(cum[-1] + float(np.linalg.norm(p[i] - p[i - 1])))
    total = cum[-1]

    def at(s):
        s = min(max(s, 0.0), total)
        for i in range(1, len(p)):
            if s <= cum[i] or i == len(p) - 1:
                seg = cum[i] - cum[i - 1]
                t = 0.0 if seg <= 0 else (s - cum[i - 1]) / seg
                return p[i - 1] + (p[i] - p[i - 1]) * t
        return p[0]

    bad = []
    s = 0.0
    while s <= total:
        f, r = at(s + l_px / 2), at(s - l_px / 2)
        dv = f - r
        ln = float(np.linalg.norm(dv))
        if ln > 1e-6:
            bad += foot_bad((f + r) / 2, dv / ln, l_px, w_px, ok, TT)
        s += 12.0
    return bad


# ---------- 1) tramvay eğrileri ----------
from scipy.spatial import cKDTree
CORR_HALF = 1.6           # koridor yarı genişliği (karo): karo merkezi eğriye bu kadar yakınsa koridor (~19 m bant)


def dense(pts, step=0.1):
    """Eğri üstünde step karo aralıklı noktalar (karo biriminde, oyundaki konumla aynı: karo i = [i, i+1))."""
    out = []
    p = [np.array(q, float) for q in pts]
    for a0, b0 in zip(p[:-1], p[1:]):
        ln = float(np.linalg.norm(b0 - a0))
        n = max(1, int(ln / step))
        for k in range(n):
            out.append(a0 + (b0 - a0) * (k / n))
    out.append(p[-1])
    return np.array(out)


LM_CLEAR = 2.7            # simge yapı çekirdeğinin (tilegen r 1.6) merkezine en az uzaklık (karo)
VEN = json.load(open('data/venues.json'))
LMS = [np.array([v['x'] / 100 * W, v['y'] / 100 * H]) for v in VEN if v['c'] == 'landmark' and v['t'] == 1]


def avoid_landmarks(pts, rad):
    """Hat köşesi bir simge yapının (Sirkeci Garı, Sultanahmet...) çekirdeğine düşüyorsa köşe dönüşün iç tarafına
    kaydırılır: tramvay yapının önünden geçer, içinden değil."""
    p = [np.array(q, float) for q in pts]
    for i in range(1, len(p) - 1):
        for c in LMS:
            if np.linalg.norm(p[i] - c) > LM_CLEAR + 1.0:
                continue
            d1 = (p[i] - p[i - 1]) / np.linalg.norm(p[i] - p[i - 1])
            d2 = (p[i + 1] - p[i]) / np.linalg.norm(p[i + 1] - p[i])
            inner = d2 - d1
            if np.linalg.norm(inner) < 1e-6:
                inner = np.array([-d1[1], d1[0]])
            inner = inner / np.linalg.norm(inner)
            base = p[i].copy()
            for k in range(1, 17):
                p[i] = base + inner * (0.5 * k)
                cur = dense(fillet([q.tolist() for q in p], rad))
                if float(np.min(np.linalg.norm(cur - c, axis=1))) >= LM_CLEAR:
                    break
            print('    köşe %d simge yapıdan kaçırıldı: %.1f karo (%.1f, %.1f)' % (i, 0.5 * k, c[0], c[1]))
    return [[round(float(q[0]), 2), round(float(q[1]), 2)] for q in p]


rep = []
old_rail = (T == RAIL)
new_center = np.zeros_like(old_rail)
corr = np.zeros_like(old_rail)
for r in R:
    if r['id'] not in TRAMS:
        continue
    rad, ml, mw = TRAMS[r['id']]
    before = len(sweep(r['pts'], ml, mw, TRAM_OK, T))
    if not r.get('kurp'):                             # bir kez: tekrar çalıştırınca eğri yeniden yumuşatılmasın
        r['pts'] = fillet(avoid_landmarks(r['pts'], rad), rad)
        r['kurp'] = True
    d = dense(r['pts'])
    ix = np.clip(np.floor(d[:, 0]).astype(int), 0, W - 1)
    iy = np.clip(np.floor(d[:, 1]).astype(int), 0, H - 1)
    new_center[iy, ix] = True                         # eğrinin geçtiği karolar = ray
    x0, x1 = max(0, int(d[:, 0].min()) - 3), min(W, int(d[:, 0].max()) + 4)
    y0, y1 = max(0, int(d[:, 1].min()) - 3), min(H, int(d[:, 1].max()) + 4)
    gy, gx = np.mgrid[y0:y1, x0:x1]
    cen = np.stack([gx.ravel() + 0.5, gy.ravel() + 0.5], 1)
    dist, _ = cKDTree(d).query(cen)
    m = (dist <= CORR_HALF).reshape(gy.shape)
    corr[y0:y1, x0:x1] |= m
    rep.append([r['id'], before])
land = T != WATER
T2 = T.copy()
T2[corr & (T == BUILD)] = PLAZA
T2[old_rail & ~new_center] = PLAZA
T2[new_center & land & np.isin(T, [STREET, PLAZA, BUILD, PARK, ROAD, RAIL, QUAY, SAND])] = RAIL
T2[new_center & (T == BRIDGE)] = BRIDGE
for row in rep:
    r = [x for x in R if x['id'] == row[0]][0]
    rad, ml, mw = TRAMS[row[0]]
    after = sweep(r['pts'], ml, mw, TRAM_OK, T2)
    kinds = sorted({t for _, t in after})
    print('%-6s tramvay ihlal: önce %5d → sonra %4d  kalan türler %s  nokta %d' % (row[0], row[1], len(after), kinds, len(r['pts'])))
    if '-v' in sys.argv:
        print('    ', sorted({(int(q[0] // WORLD), int(q[1] // WORLD), t) for q, t in after})[:40])

# ---------- 2) vapur ----------
for r in R:
    if r['k'] != 'vapur':
        continue
    before = len(sweep_rigid(r['pts'], FERRY_L, FERRY_W, FERRY_OK, T2))
    pts = r['pts'] if r.get('kurp') else fillet(r['pts'], R_FERRY)
    r['kurp'] = True
    moved = []
    for e in (0, 1):
        i0, i1 = (0, 1) if e == 0 else (len(pts) - 1, len(pts) - 2)
        dock, prev = np.array(pts[i0], float), np.array(pts[i1], float)
        leg = float(np.linalg.norm(dock - prev))
        bow = (dock - prev) / max(leg, 1e-6)
        back = 0.0
        while back < leg - 0.4 and foot_bad(dock * WORLD - bow * back * WORLD, bow, FERRY_L, FERRY_W, FERRY_OK, T2):
            back += 0.25
        if back > 0:
            q = dock - bow * back
            pts[i0] = [round(float(q[0]), 2), round(float(q[1]), 2)]
            moved.append('%s %.2f karo' % ('baş' if e == 0 else 'son', back))
    r['pts'] = pts
    after = sweep_rigid(pts, FERRY_L, FERRY_W, FERRY_OK, T2)
    print('%-8s vapur ihlal: önce %3d → sonra %3d  %s' % (r['id'], before, len(after), ', '.join(moved)))

# ---------- mekânlar ----------
V = json.load(open('data/venues.json'))
changed = T2 != T
for v in V:
    x, y = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
    near = changed[max(0, y - 1):y + 2, max(0, x - 1):x + 2].any()
    if near:
        print('  bilgi: mekân değişen karoya komşu:', v['id'], v['n'], 'karo', int(T2[y, x]))
print('değişen karo:', int(changed.sum()), {int(k): int(((T2 == k) & changed).sum()) for k in np.unique(T2[changed])})

if yaz:
    a[:, :, 0] = T2
    Image.fromarray(a, 'RGB').save('data/tiles.png', optimize=True)
    mv = np.array(Image.open('data/mapview.png').convert('RGB'))
    base = {PLAZA: (190, 182, 165), RAIL: (120, 108, 96), BRIDGE: (70, 72, 78)}
    for k, c in base.items():
        m = changed & (T2 == k)
        mv[np.repeat(np.repeat(m, 2, 0), 2, 1)] = c
    Image.fromarray(mv).save('data/mapview.png', optimize=True)
    with open('data/routes.json', 'w') as f:
        f.write(json.dumps(R, ensure_ascii=False, indent=0))
    print('yazıldı: routes.json, tiles.png, mapview.png — şimdi: python3 tools/arazi_uret.py')

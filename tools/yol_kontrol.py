# v114 Ö4a/b: Cadde ve köprü hatlarında araç–bina çakışma ölçümü ve düzeltmesi.
# Kullanım (proje kökünden):
#   python3 tools/yol_kontrol.py            yalnız rapor (değiştirmez)
#   python3 tools/yol_kontrol.py --yaz      köşeleri kurpla, koridoru aç, yaz; sonra: python3 tools/arazi_uret.py
#   -v                                      ihlal karolarını da listeler
# Ölçüm (world/vehicles.gd ile aynı model):
#   - araç hattın ekseninden sağa LANE px kaymış şeritte gider; yönü o kesimin doğrultusu (pose_of)
#   - gövde: sedan 4.5×1.9 m (36×15 px), otobüs 12×2.55 m (96×20 px); her 12 px'de 3×3 nokta karo türüne bakılır
#   - yol dışı sayılan karolar: BİNA, SİMGE YAPI, TEZGÂH, KİLİTLİ, SAHA, SU (köprü değilse)
#   - keskin köşe: iki kesim arası > 30° ise araç şerit kayması yüzünden köşede ışınlanır (sıçrama px)
#   - çakışan hatlar: iki farklı hattın kesimleri 40 px'ten yakın ve > 30° açısız 100 px'ten uzun koşuyorsa (iki yönün
#     trafiği birbirinin içinden geçer)
#   - kesişmeler: iki cadde kesişiyorsa kavşak (traffic_lights.gd) yalnız ROAD/BRIDGE karosunda kurulur; başka
#     karoya düşen kesişme "ışıksız" diye raporlanır. Cadde–T1 tramvay kesişmeleri de listelenir.
# Düzeltme (--yaz, bir kez): "yol"/"kopru" köşeleri fillet (ikinci dereceden Bezier, R_ROAD karo) ve routes.json'a
#   "kurp": true; eğri çevresinde CORR_HALF karo bant: BİNA → YOL (karadaki), yarım karo kayması biter.
#   Simge yapı, tezgâh, ray, park, saha karolarına dokunulmaz (rapor edilir). tools/tilegen.py aynı koridoru çizer.
import json, math, sys
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
AD = {WATER: 'su', STREET: 'sokak', PLAZA: 'meydan', BUILD: 'bina', PARK: 'park', ROAD: 'yol', RAIL: 'ray',
      BRIDGE: 'köprü', QUAY: 'rıhtım', LOCKED: 'kilitli', STAND: 'tezgâh', LANDMARK: 'simge', PITCH: 'saha',
      SAND: 'kum', -1: 'dışarı'}
WORLD = 48.0
LANE = 14.0
CAR = (36.0, 15.0)
BUS = (96.0, 20.0)
MB_LANES = [75.0, 103.0]
BAD = {BUILD, LANDMARK, STAND, LOCKED, PITCH, WATER, -1}
R_ROAD = 2.5               # köşe yarıçapı (karo) = 15 m; iç şerit yarıçapı ≈ 13 m
CORR_HALF = 1.2            # koridor yarı genişliği (karo merkezine uzaklık): en dar yerde eksenden ±34 px yol
yaz = '--yaz' in sys.argv
verbose = '-v' in sys.argv

R = json.load(open('data/routes.json'))
a = np.array(Image.open('data/tiles.png').convert('RGB'))
T = a[:, :, 0].copy()
H, W = T.shape


def tile(px, py, TT):
    x, y = int(math.floor(px / WORLD)), int(math.floor(py / WORLD))
    if x < 0 or y < 0 or x >= W or y >= H:
        return -1
    return int(TT[y, x])


def fillet(pts, rad, nseg=8):
    p = [np.array(q, float) for q in pts]
    out = [p[0]]
    for i in range(1, len(p) - 1):
        P, B, N = p[i - 1], p[i], p[i + 1]
        l1, l2 = np.linalg.norm(B - P), np.linalg.norm(N - B)
        if l1 < 1e-6 or l2 < 1e-6:
            continue
        d1, d2 = (B - P) / l1, (N - B) / l2
        if float(np.dot(d1, d2)) > 0.996:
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


def foot(c, d, l_px, w_px, TT):
    n = np.array([-d[1], d[0]])
    out = []
    for fl in (-0.5, 0.0, 0.5):
        for fw in (-0.5, 0.0, 0.5):
            q = c + d * (l_px * fl) + n * (w_px * fw)
            t = tile(q[0], q[1], TT)
            if t in BAD:
                out.append((q, t))
    return out


def sweep(pts, body, lanes, TT, kopru=False):
    """vehicles.gd pose_of: konum = eksen + sağ normal × şerit; iki yön."""
    p = [np.array(q, float) * WORLD for q in pts]
    bad = []
    for a0, b0 in zip(p[:-1], p[1:]):
        ln = float(np.linalg.norm(b0 - a0))
        if ln < 1e-6:
            continue
        d = (b0 - a0) / ln
        k = 0
        while k * 12.0 <= ln:
            c = a0 + d * (k * 12.0)
            for sg in (1.0, -1.0):
                dd = d * sg
                right = -np.array([-dd[1], dd[0]])
                for ln_ in lanes:
                    for q, t in foot(c + right * ln_, dd, body[0], body[1], TT):
                        if t == WATER and kopru:
                            continue
                        bad.append((q, t))
            k += 1
    return bad


def corners(pts):
    out = []
    for i in range(1, len(pts) - 1):
        P, B, N = (np.array(q, float) * WORLD for q in (pts[i - 1], pts[i], pts[i + 1]))
        d1 = (B - P) / max(1e-6, np.linalg.norm(B - P))
        d2 = (N - B) / max(1e-6, np.linalg.norm(N - B))
        ang = math.degrees(math.acos(max(-1.0, min(1.0, float(np.dot(d1, d2))))))
        if ang > 30.0:
            n1, n2 = np.array([-d1[1], d1[0]]), np.array([-d2[1], d2[0]])
            out.append((i, ang, float(np.linalg.norm((n1 - n2) * LANE))))
    return out


def dense(pts, step=0.1):
    out = []
    p = [np.array(q, float) for q in pts]
    for a0, b0 in zip(p[:-1], p[1:]):
        ln = float(np.linalg.norm(b0 - a0))
        n = max(1, int(ln / step))
        for k in range(n):
            out.append(a0 + (b0 - a0) * (k / n))
    out.append(p[-1])
    return np.array(out)


def seg_hit(p1, p2, p3, p4):
    r, s = p2 - p1, p4 - p3
    d = r[0] * s[1] - r[1] * s[0]
    if abs(d) < 1e-9:
        return None
    q = p3 - p1
    t = (q[0] * s[1] - q[1] * s[0]) / d
    u = (q[0] * r[1] - q[1] * r[0]) / d
    if -0.02 <= t <= 1.02 and -0.02 <= u <= 1.02:
        return p1 + r * t
    return None


def roads(RR):
    return [r for r in RR if r['k'] in ('yol', 'kopru', 'metrobus')]


def report(RR, TT, title):
    print('==== %s ====' % title)
    tot = 0
    allbad = []
    for r in roads(RR):
        if r['k'] == 'metrobus':
            b = sweep(r['pts'], CAR, MB_LANES, TT)
            bb = []
        else:
            b = sweep(r['pts'], CAR, [LANE], TT, r['k'] == 'kopru')
            bb = sweep(r['pts'], BUS, [LANE], TT, r['k'] == 'kopru')
        kinds = {}
        for _, t in b + bb:
            kinds[AD[t]] = kinds.get(AD[t], 0) + 1
        cs = corners(r['pts'])
        jump = max([c[2] for c in cs], default=0.0)
        print('%-7s %-40s sedan %4d  otobüs %4d  türler %s  keskin köşe %d (en büyük sıçrama %.0f px)' % (
            r['id'], r['n'][:40], len(b), len(bb), kinds, len(cs), jump))
        tot += len(b) + len(bb)
        allbad += b + bb
    if verbose:
        print('   karolar:', sorted({(int(q[0] // WORLD), int(q[1] // WORLD), AD[t]) for q, t in allbad})[:80])
    # çakışan (üst üste binen) hat parçaları
    rs = [r for r in roads(RR) if r['k'] != 'metrobus']
    over = 0
    for i in range(len(rs)):
        for j in range(i + 1, len(rs)):
            A = dense(rs[i]['pts'], 0.25) * WORLD
            B = dense(rs[j]['pts'], 0.25) * WORLD
            dist, idx = cKDTree(B).query(A)
            close = dist < 40.0
            run = int(close.sum()) * 12
            if run > 160:
                over += 1
                print('  ÇAKIŞAN HAT: %s ~ %s  yaklaşık %d px birlikte (40 px içinde)' % (rs[i]['id'], rs[j]['id'], run))
            elif run > 0:
                print('  bilgi: %s ~ %s  %d px yan yana (T kavşak ağzı)' % (rs[i]['id'], rs[j]['id'], run))
    # kesişmeler
    lightless = 0
    tram = [r for r in RR if r['id'] == 'ray1']
    for i in range(len(rs)):
        A = [np.array(q, float) * WORLD for q in rs[i]['pts']]
        for j in range(i + 1, len(rs)):
            B = [np.array(q, float) * WORLD for q in rs[j]['pts']]
            for ai in range(len(A) - 1):
                for bi in range(len(B) - 1):
                    h = seg_hit(A[ai], A[ai + 1], B[bi], B[bi + 1])
                    if h is not None and tile(h[0], h[1], TT) not in (ROAD, BRIDGE):
                        lightless += 1
                        print('  IŞIKSIZ KESİŞME: %s × %s karo (%d, %d) %s' % (
                            rs[i]['id'], rs[j]['id'], h[0] // WORLD, h[1] // WORLD, AD[tile(h[0], h[1], TT)]))
        for tr in tram:
            B = [np.array(q, float) * WORLD for q in tr['pts']]
            seen = []
            for ai in range(len(A) - 1):
                for bi in range(len(B) - 1):
                    h = seg_hit(A[ai], A[ai + 1], B[bi], B[bi + 1])
                    if h is not None and all(np.linalg.norm(h - s) > 100 for s in seen):
                        seen.append(h)
            for h in seen:
                print('  bilgi: %s × T1 tramvay hemzemin geçit karo (%d, %d)' % (rs[i]['id'], h[0] // WORLD, h[1] // WORLD))
    print('TOPLAM ihlal noktası %d, çakışan hat çifti %d, ışıksız kesişme %d' % (tot, over, lightless))
    return tot


before = report(R, T, 'ÖNCE')
if not yaz:
    sys.exit(0)

# ---------- düzeltme ----------
CORE = {LANDMARK, STAND, PITCH}           # koridor bunları yola çevirmez: hat kendisi kaçar


def core_bad(pts, TT):
    return [q for q, t in sweep(pts, BUS, [LANE], TT, True) if t in CORE]


def arc(pts):
    p = np.array(pts, float)
    c = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    return p, c


def clear_cores(r):
    """Simge yapı (AKM, Sultanahmet, Boğa), tezgâh, saha: hat ucuysa uç geri çekilir; ortadaysa hat 8 karoluk yumuşak
    bir kavisle yapının yanından geçecek kadar itilir (en çok 4 karo)."""
    pts = [list(q) for q in r['pts']]
    for it in range(60):
        bad = core_bad(pts, T)
        if not bad:
            break
        q = bad[0] / WORLD
        p, c = arc(pts)
        k = int(np.argmin(np.linalg.norm(p - q, axis=1)))
        if c[k] < 5.0 or c[-1] - c[k] < 5.0:   # uç: 0.25 karo kısalt
            if c[k] < 5.0:
                d0 = p[1] - p[0]
                L0 = np.linalg.norm(d0)
                if L0 <= 0.3:
                    pts.pop(0)
                else:
                    pts[0] = (p[0] + d0 / L0 * 0.25).round(2).tolist()
            else:
                d0 = p[-2] - p[-1]
                L0 = np.linalg.norm(d0)
                if L0 <= 0.3:
                    pts.pop()
                else:
                    pts[-1] = (p[-1] + d0 / L0 * 0.25).round(2).tolist()
            continue
        cl = np.array([b / WORLD for b in bad if np.linalg.norm(b / WORLD - q) < 3.0]).mean(axis=0)
        tng = p[min(k + 1, len(p) - 1)] - p[max(k - 1, 0)]
        tng = tng / max(1e-6, np.linalg.norm(tng))
        n = np.array([-tng[1], tng[0]])
        if float(np.dot(p[k] - cl, n)) < 0:
            n = -n
        if it > 16:
            print('  UYARI: %s simge/tezgâhtan kaçırılamadı (%.0f, %.0f)' % (r['id'], cl[0], cl[1]))
            break
        L = 8.0
        for i in range(1, len(pts) - 1):
            dd = abs(c[i] - c[k])
            if dd < L:
                w = 0.5 * (1.0 + math.cos(math.pi * dd / L))
                pts[i] = (p[i] + n * 0.25 * w).round(2).tolist()
        if k == 0 or k == len(pts) - 1:
            break
    else:
        pass
    moved = [i for i in range(min(len(pts), len(r['pts']))) if pts[i] != r['pts'][i]]
    if len(pts) != len(r['pts']) or moved:
        print('  %s: hat simge/tezgâhtan kaçırıldı (%d nokta oynadı, %d → %d nokta)' % (r['id'], len(moved), len(r['pts']), len(pts)))
    return pts



corr = np.zeros(T.shape, bool)
for r in R:
    if r['k'] not in ('yol', 'kopru'):
        continue
    if not r.get('kurp'):
        r['pts'] = fillet(r['pts'], R_ROAD)
        r['kurp'] = True
    r['pts'] = clear_cores(r)
    d = dense(r['pts'])
    x0, x1 = max(0, int(d[:, 0].min()) - 3), min(W, int(d[:, 0].max()) + 4)
    y0, y1 = max(0, int(d[:, 1].min()) - 3), min(H, int(d[:, 1].max()) + 4)
    gy, gx = np.mgrid[y0:y1, x0:x1]
    dist, _ = cKDTree(d).query(np.stack([gx.ravel() + 0.5, gy.ravel() + 0.5], 1))
    corr[y0:y1, x0:x1] |= (dist <= CORR_HALF).reshape(gy.shape)
T2 = T.copy()
T2[corr & np.isin(T, [BUILD, LOCKED])] = ROAD
T2[corr & (T == WATER)] = BRIDGE          # sahil yolu/köprü suya taşıyorsa viyadük genişler
# iki caddenin ray karosunda kesiştiği yer yol olur: kavşak (traffic_lights.gd yalnız yol/köprü karosunda kurar);
# raylar 3D'de hat üstünde çizilir (world3d/ray3d.gd), karo türü yalnız yürüme/rota maliyetini etkiler
rs = [r for r in R if r['k'] in ('yol', 'kopru')]
for i in range(len(rs)):
    A = [np.array(q, float) * WORLD for q in rs[i]['pts']]
    for j in range(i + 1, len(rs)):
        B = [np.array(q, float) * WORLD for q in rs[j]['pts']]
        for ai in range(len(A) - 1):
            for bi in range(len(B) - 1):
                h = seg_hit(A[ai], A[ai + 1], B[bi], B[bi + 1])
                if h is None:
                    continue
                hx, hy = int(h[0] // WORLD), int(h[1] // WORLD)
                sub = T2[max(0, hy - 1):hy + 2, max(0, hx - 1):hx + 2]
                if int(T2[hy, hx]) in (RAIL, PLAZA, STREET):
                    print('  kavşak açıldı: %s × %s karo (%d, %d) %s → yol' % (rs[i]['id'], rs[j]['id'], hx, hy, AD[int(T2[hy, hx])]))
                    T2[hy, hx] = ROAD
                sub[sub == RAIL] = ROAD
# v117: uç artıkları — kalan gövde ihlali bina/kilitli karodaysa (hat uçları, D-100 yan şeritleri) o karo yol olur
for r in roads(R):
    lanes = MB_LANES if r['k'] == 'metrobus' else [LANE]
    body = CAR if r['k'] == 'metrobus' else BUS
    for q, t in sweep(r['pts'], body, lanes, T2, r['k'] == 'kopru'):
        if t in (BUILD, LOCKED):
            T2[int(q[1] // WORLD), int(q[0] // WORLD)] = ROAD
changed = T2 != T
V = json.load(open('data/venues.json'))
for v in V:
    x, y = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
    if 0 <= x < W and 0 <= y < H and changed[y, x]:
        print('  bilgi: mekân yola dönen karoda:', v['id'], v['n'], (x, y))
print('değişen karo:', int(changed.sum()), {AD[int(k)]: int(((T2 == k) & changed).sum()) for k in np.unique(T2[changed])})
after = report(R, T2, 'SONRA')
a[:, :, 0] = T2
Image.fromarray(a, 'RGB').save('data/tiles.png', optimize=True)
mv = np.array(Image.open('data/mapview.png').convert('RGB'))
for k, c in {ROAD: (60, 62, 68), BRIDGE: (70, 72, 78)}.items():
    mv[np.repeat(np.repeat(changed & (T2 == k), 2, 0), 2, 1)] = c
Image.fromarray(mv).save('data/mapview.png', optimize=True)
with open('data/routes.json', 'w') as f:
    f.write(json.dumps(R, ensure_ascii=False, indent=0))
print('yazıldı: routes.json, tiles.png, mapview.png (ihlal %d → %d) — şimdi: python3 tools/arazi_uret.py' % (before, after))

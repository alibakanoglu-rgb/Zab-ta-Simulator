# Kullanım (proje kökünden): python tools/tilegen.py [bölge]   (varsayılan: istanbul; tools/regions/<bölge>.json)
# Karo haritası üretici: 1 harita pikseli = 1 karo (oyunda 48 px).
# tiles.png: R = karo türü, G = varyant (çatı rengi / blok kimliği), B = semt stili
# mapview.png: minimap ve tam harita için 2 px/karo renkli önizleme
import json, math, sys, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

_ra = sys.argv[1] if len(sys.argv) > 1 else 'istanbul'
REG = json.load(open(_ra if _ra.endswith('.json') else 'tools/regions/%s.json' % _ra))   # v113: doğrudan .json yolu (tools/harita_genislet.py)
WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
WALK = [STREET, PLAZA, PARK, ROAD, RAIL, BRIDGE, QUAY, SAND]
rng = np.random.default_rng(5)

land = np.array(Image.open(REG['land']).convert('L')) > 128
H, W = land.shape
if REG.get('cut_bottom'): land[REG['cut_bottom']:, :] = False
lab, n = ndimage.label(~land); sz = ndimage.sum(np.ones_like(land), lab, range(1, n + 1))
for i, s in enumerate(sz, 1):
    if s < 2300: land[lab == i] = True
lab, n = ndimage.label(land); sz = ndimage.sum(np.ones_like(land), lab, range(1, n + 1))
for i, s in enumerate(sz, 1):
    if s < 400: land[lab == i] = False

V = json.load(open(REG['venues'])); R = json.load(open(REG['routes']))
ZJ = json.load(open(REG['zones'])); Z = {k: (tuple(v['rect']), v['ad']) for k, v in ZJ.items()}

def zstyle(z):
    return int(ZJ[z].get('stil', 0))
rect = np.zeros((H, W), bool); smap = np.full((H, W), -1, np.int8)
for zn, ((x0, y0, x1, y1), _) in Z.items():
    if zn == 'scoot': continue
    rect[y0:y1, x0:x1] = True; smap[y0:y1, x0:x1] = zstyle(zn)
dist, (iy, ix) = ndimage.distance_transform_edt(~rect, return_indices=True)
city = dist < REG.get('city_margin', 60)
smap = np.where(smap >= 0, smap, smap[iy, ix]); smap[~city] = 3

# semt stilleri: açı, blok (u, v karo), sokak genişliği, eğrilik
STY = {0: (8, 5, 6, 1, 1.5), 1: (-18, 5, 5, 1, 0.8), 2: (22, 6, 6, 1, 0.4), 3: (0, 7, 7, 1, 0.2), 4: (5, 4, 5, 1, 2.2), 5: (-4, 5, 5, 1, 0.3)}  # 4 = Ege kasabası (Bodrum), 5 = Güney apartman (Antalya/Adana)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32) + 0.5
street = np.zeros((H, W), bool); blk = np.zeros((H, W), np.int64)
for si, (ang, bu, bv, w, cv) in STY.items():
    m = smap == si
    a = math.radians(ang)
    u = xx * math.cos(a) + yy * math.sin(a); v = -xx * math.sin(a) + yy * math.cos(a)
    u = u + cv * np.sin(v / 9.0) + cv * 0.5 * np.sin(v / 4.0 + 1.3)
    v = v + cv * np.sin(u / 11.0 + 0.7)
    s = (np.mod(u, bu) < w) | (np.mod(v, bv) < w)
    street[m] = s[m]
    blk[m] = (np.floor(u / bu).astype(np.int64) * 1000 + np.floor(v / bv).astype(np.int64) + si * 10 ** 7)[m]
# 4-bağlantı onarımı: sadece çaprazdan değen sokakları birleştir
for _ in range(2):
    s = street
    d1 = s[:-1, :-1] & s[1:, 1:] & ~s[:-1, 1:] & ~s[1:, :-1]
    street[:-1, 1:] |= d1
    d2 = s[:-1, 1:] & s[1:, :-1] & ~s[:-1, :-1] & ~s[1:, 1:]
    street[:-1, :-1] |= d2

T = np.full((H, W), WATER, np.uint8)
T[land] = BUILD
T[land & street] = STREET
# bina varyantı: blok + bloğu 2-3 binaya bölen alt kimlik
var = ((blk * 2654435761) >> 7) & 0xff
G = var.astype(np.uint8)

img = Image.fromarray(T); d = ImageDraw.Draw(img)
# ana yollar ve köprüler (2 karo genişlik), raylar
for r in R:
    pts = [tuple(p) for p in r['pts']]
    if r['k'] in ('yol', 'kopru'):
        d.line(pts, fill=ROAD, width=3 if r['k'] == 'yol' else 3, joint='curve')
    elif r['k'] == 'metrobus':
        d.line(pts, fill=ROAD, width=7, joint='curve')   # v80 U4b D-100 koridoru (tools/metrobus_yol.py MB_W)
T = np.array(img)
# su üstündeki yol = köprü
br = (T == ROAD) & ~land; T[br] = BRIDGE
img = Image.fromarray(T); d = ImageDraw.Draw(img)
T = np.array(img)
# v104: tramvay rayı eğrinin geçtiği karolara (karo i = [i, i+1), PIL çizgisi yarım karo kayıyordu) ve çevresinde
# ~19 m koridor: koridordaki bina karoları meydan olur (tramvay binaların içinden geçmesin). tools/ray_yol.py ile aynı.
from scipy.spatial import cKDTree
for r in R:
    if r['k'] == 'ray' and not r.get('dash') and r['id'] != 'ray2':
        P = [np.array(q, float) for q in r['pts']]
        dd = []
        for a0, b0 in zip(P[:-1], P[1:]):
            nn = max(1, int(np.linalg.norm(b0 - a0) / 0.1))
            dd += [a0 + (b0 - a0) * (k / nn) for k in range(nn)]
        dd.append(P[-1]); dd = np.array(dd)
        x0, x1 = max(0, int(dd[:, 0].min()) - 3), min(W, int(dd[:, 0].max()) + 4)
        y0, y1 = max(0, int(dd[:, 1].min()) - 3), min(H, int(dd[:, 1].max()) + 4)
        gy, gx = np.mgrid[y0:y1, x0:x1]
        dist, _ = cKDTree(dd).query(np.stack([gx.ravel() + 0.5, gy.ravel() + 0.5], 1))
        sub = T[y0:y1, x0:x1]
        sub[((dist <= 1.6).reshape(gy.shape)) & (sub == BUILD)] = PLAZA
        T[np.clip(np.floor(dd[:, 1]).astype(int), 0, H - 1), np.clip(np.floor(dd[:, 0]).astype(int), 0, W - 1)] = RAIL
T[(T == RAIL) & ~land] = BRIDGE
# v114 Ö4: cadde/köprü koridoru (tools/yol_kontrol.py ile aynı): eğriye 1.2 karo yakın karo merkezleri yol olur
# (PIL çizgisinin yarım karo kayması araçları binaya sokuyordu); sudaysa köprü
for r in R:
    if r['k'] in ('yol', 'kopru'):
        P = [np.array(q, float) for q in r['pts']]
        dd = []
        for a0, b0 in zip(P[:-1], P[1:]):
            nn = max(1, int(np.linalg.norm(b0 - a0) / 0.1))
            dd += [a0 + (b0 - a0) * (k / nn) for k in range(nn)]
        dd.append(P[-1]); dd = np.array(dd)
        x0, x1 = max(0, int(dd[:, 0].min()) - 3), min(W, int(dd[:, 0].max()) + 4)
        y0, y1 = max(0, int(dd[:, 1].min()) - 3), min(H, int(dd[:, 1].max()) + 4)
        gy, gx = np.mgrid[y0:y1, x0:x1]
        dist, _ = cKDTree(dd).query(np.stack([gx.ravel() + 0.5, gy.ravel() + 0.5], 1))
        cm = (dist <= 1.2).reshape(gy.shape)
        sub = T[y0:y1, x0:x1]
        sub[cm & (sub == BUILD)] = ROAD
        sub[cm & (sub == WATER)] = BRIDGE
# M2 metrosu yer altında; sadece Haliç Metro Köprüsü (su üstü kısmı) görünür
m2 = Image.new('L', (W, H)); dm2 = ImageDraw.Draw(m2)
for r in R:
    if r['id'] == 'ray2':
        dm2.line([tuple(p) for p in r['pts']], fill=255, width=1)
m2 = np.array(m2) > 0
# v81: Haliç Metro Köprüsü yalnız 3D (world3d/halic_metro3d.gd); suda karo bırakılmaz, vapurlar serbest geçer
# T[m2 & ~land] = BRIDGE

# rıhtım: kıyıya bitişik kara karoları
coast = land & (ndimage.binary_dilation(~land, iterations=1)) & (T != ROAD) & (T != RAIL)
T[coast] = QUAY

# kumsallar: bölge dosyasındaki dikdörtgenler içinde, suya 7 karodan yakın kara
if REG.get('beaches'):
    near_water = land & (ndimage.distance_transform_edt(land) <= 7)
    bm = np.zeros_like(land)
    for (x0, y0, x1, y1) in REG['beaches']:
        bm[y0:y1, x0:x1] = True
    T[near_water & bm & (T != ROAD)] = SAND
img = Image.fromarray(T); d = ImageDraw.Draw(img)
for v in V:
    x, y = v['x'] / 100 * W, v['y'] / 100 * H
    if 'Stad' in v['n']:
        rx, ry = (7, 5) if v['t'] == 1 else (4, 3)
        d.ellipse([x - rx - 2, y - ry - 2, x + rx + 2, y + ry + 2], fill=PLAZA)
        d.ellipse([x - rx, y - ry, x + rx, y + ry], fill=STAND)
        d.rectangle([x - rx * .55, y - ry * .45, x + rx * .55, y + ry * .45], fill=PITCH)
    elif v['c'] == 'park':
        r = 4 if v['t'] == 1 else 2.5
        d.ellipse([x - r, y - r, x + r, y + r], fill=PARK)
    elif v['c'] == 'landmark' and v['t'] == 1:
        d.ellipse([x - 4, y - 4, x + 4, y + 4], fill=PLAZA)
        d.ellipse([x - 1.6, y - 1.6, x + 1.6, y + 1.6], fill=LANDMARK)
T = np.array(img)
# v72 U3f: elle çizilen kıyı meydanları (bölge dosyası "plazas": çokgen listesi, karo koordinatı). Rıhtım kenarı kalır.
if REG.get('plazas'):
    pm = Image.new('L', (W, H)); dpm = ImageDraw.Draw(pm)
    for poly in REG['plazas']:
        dpm.polygon([tuple(q) for q in poly], fill=255)
    pm = np.array(pm) > 0
    T[pm & land & ~np.isin(T, [QUAY, ROAD, RAIL, BRIDGE, LANDMARK, STAND, PITCH])] = PLAZA
# v73 U3g: büyük simge yapı tabanları (bölge dosyası "landmark_polys"; ör. Mısır Çarşısı) → LANDMARK (yürünmez)
if REG.get('landmark_polys'):
    lm = Image.new('L', (W, H)); dlm = ImageDraw.Draw(lm)
    for poly in REG['landmark_polys']:
        dlm.polygon([tuple(q) for q in poly], fill=255)
    lm = np.array(lm) > 0
    T[lm & land & ~np.isin(T, [QUAY, ROAD, RAIL, BRIDGE])] = LANDMARK
T[~land & (T != BRIDGE)] = WATER
# kumsal kenarı rıhtım değil kum olsun

# mekân girişi: mekân karosu yürünmüyorsa 1 karo meydan aç (anıt değilse komşusuna)
for v in V:
    x, y = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
    if T[y, x] not in WALK:
        if T[y, x] == LANDMARK or T[y, x] == STAND or T[y, x] == PITCH:
            continue
        T[y, x] = PLAZA
# şehir dışı: kilitli
T[land & ~city & (T != WATER)] = LOCKED
# bağlantı: büyük bileşenler geçerli; mekânları en yakın geçerli karoya bağla; küçük cepleri bina yap
walk = np.isin(T, WALK)
for it in range(3):
    lab, n = ndimage.label(walk); sz = ndimage.sum(np.ones_like(walk), lab, range(1, n + 1))
    good = np.isin(lab, [i + 1 for i, s in enumerate(sz) if s >= 3000])
    dm, (jy, jx) = ndimage.distance_transform_edt(~good, return_indices=True)
    fixed = 0
    img = Image.fromarray(T); d = ImageDraw.Draw(img)
    for v in V:
        x, y = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
        if T[y, x] in WALK and not good[y, x] and dm[y, x] < 40:
            d.line([(x, y), (int(jx[y, x]), int(jy[y, x]))], fill=PLAZA, width=1); fixed += 1
    T = np.array(img); T[~land & (T == PLAZA)] = BRIDGE
    walk = np.isin(T, WALK)
    if not fixed: break
lab, n = ndimage.label(walk); sz = ndimage.sum(np.ones_like(walk), lab, range(1, n + 1))
good = np.isin(lab, [i + 1 for i, s in enumerate(sz) if s >= 3000])
T[walk & ~good & land] = BUILD
T[walk & ~good & ~land] = WATER
bad = []
for v in V:
    x, y = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
    if not good[y, x]:
        # anıt/stat merkezi olabilir: komşu 3 karoda geçerli var mı
        if not good[max(0, y - 3):y + 4, max(0, x - 3):x + 4].any(): bad.append(v['n'])
print('bileşenler:', sorted(int(s) for s in sz if s >= 3000), 'ulaşılamayan:', len(bad), bad[:8])

B = (smap.astype(np.int16) + 0).clip(0, 5).astype(np.uint8)
out = np.dstack([T, G, B]).astype(np.uint8)
Image.fromarray(out, 'RGB').save(REG['out'] + '/tiles.png', optimize=True)

# önizleme (minimap/tam harita) 2 px/karo
PAL = {0: [(176, 92, 62), (190, 110, 72), (160, 82, 58), (200, 170, 140), (150, 130, 115)],
       1: [(150, 150, 155), (185, 175, 160), (170, 95, 70), (120, 120, 128), (205, 195, 180)],
       2: [(200, 195, 185), (165, 160, 160), (185, 110, 80), (140, 140, 150), (215, 210, 200)],
       3: [(90, 90, 92)] * 5,
       4: [(238, 236, 230), (246, 244, 238), (226, 222, 212), (236, 232, 222), (214, 208, 196)],
       5: [(196, 190, 178), (176, 172, 166), (210, 200, 182), (160, 158, 156), (220, 214, 200)]}
col = np.zeros((H, W, 3), np.uint8)
base = {WATER: (40, 88, 128), STREET: (92, 94, 100), PLAZA: (190, 182, 165), PARK: (78, 128, 62), ROAD: (60, 62, 68),
        RAIL: (120, 108, 96), BRIDGE: (70, 72, 78), QUAY: (182, 176, 162), LOCKED: (64, 64, 66), STAND: (210, 210, 215),
        LANDMARK: (120, 130, 140), PITCH: (70, 140, 60), SAND: (226, 206, 150)}
for k, c in base.items(): col[T == k] = c
for s, pal in PAL.items():
    m = (T == BUILD) & (B == s)
    pa = np.array(pal, np.uint8); col[m] = pa[G[m] % 5]
Image.fromarray(col).resize((W * 2, H * 2), Image.NEAREST).save(REG['out'] + '/mapview.png', optimize=True)
print('karo türleri:', {k: int((T == k).sum()) for k in range(14)})

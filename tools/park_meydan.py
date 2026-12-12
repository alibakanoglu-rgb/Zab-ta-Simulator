# v425 (kullanıcı 12.12 "her boş alana bina dikme, parklar ve meydanlar olsun"): İstanbul haritasının geri kalanında
# park ve meydan mekânları gerçek boyutuna büyütülür. Eskiden "Cihangir Parkı", "Galatasaray Meydanı", "Moda Sahili ve
# Parkı" gibi yerler tek karo ya da apartman arasında 2-3 karoluk yeşildi (harita_denetim U1 "parkta yeşil yok").
#  - Park mekânları: kademeye göre 6 / 11 / 16 karo yarıçaplı, semt sokak ızgarasına hizalı yeşil alan; ortada
#    meydancık, çapraz yürüyüş yolları. Halı saha ve statlar hariç.
#  - Meydan mekânları ve büyük vapur iskeleleri (Eminönü, Karaköy, Kabataş, Beşiktaş, Kadıköy, Üsküdar): iskele/meydan
#    önünde açık meydan (iskele meydanı), meydanların kenarında ağaçlı şerit.
#  - Moda Sahili ve Parkı kıyıdan 770 m içerideydi: en yakın kıyıya taşınır, kıyı boyunca park olur.
# Yalnız bina/sokak karoları değişir (yol, ray, su, rıhtım dokunulmaz); bina isteyen mekânların çevresi korunur.
# mapview.png aynı karolar için yeniden boyanır. Bir kez çalıştırıldı (v425); tekrar çalıştırmak gerekmez.
# Kullanım: python3 tools/park_meydan.py
import json, math, re
import numpy as np
from PIL import Image
from scipy import ndimage

WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
TILES, MAPV, VEN = 'data/tiles.png', 'data/mapview.png', 'data/venues.json'
img = np.array(Image.open(TILES).convert('RGB'))
T, G, B = img[:, :, 0].copy(), img[:, :, 1], img[:, :, 2]
T0 = T.copy()
H, W = T.shape
vtxt = open(VEN, encoding='utf-8').read()
V = json.loads(vtxt)
STY = {0: 8, 1: -18, 2: 22, 3: 0, 4: 5, 5: -4}          # tilegen semt ızgara açıları
yy, xx = np.mgrid[0:H, 0:W]
MOVE = {}

# Moda Sahili ve Parkı: en yakın kıyı karosu (suya komşu kara)
kiyi = ndimage.binary_dilation(T == WATER) & np.isin(T, [STREET, PLAZA, BUILD, PARK, QUAY])
for v in V:
    if v['n'] == 'Moda Sahili ve Parkı':
        x, y = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
        ky, kx = np.nonzero(kiyi[y - 200:y + 200, x - 200:x + 200])
        i = int(np.argmin((kx - 200) ** 2 + (ky - 200) ** 2))
        MOVE[int(v['id'])] = (x - 200 + int(kx[i]), y - 200 + int(ky[i]))


def vt(v):
    if int(v['id']) in MOVE:
        return MOVE[int(v['id'])]
    return int(v['x'] / 100 * W), int(v['y'] / 100 * H)


SERBEST = {'landmark', 'olay', 'scooter', 'ulasim', 'park'}
prot = np.zeros((H, W), bool)
for v in V:
    x, y = vt(v)
    if not (0 <= x < W and 0 <= y < H):
        continue
    prot[y, x] = True
    if v.get('c') in SERBEST or any(s in v['n'] for s in ('Çay Bahçesi', 'Park', 'Meydan', 'Sahil')):
        continue
    prot[max(0, y - 2):y + 3, max(0, x - 2):x + 3] = True


def orect(c, deg, hl, hw):
    a = math.radians(deg)
    du = (xx - c[0]) * math.cos(a) + (yy - c[1]) * math.sin(a)
    dv = -(xx - c[0]) * math.sin(a) + (yy - c[1]) * math.cos(a)
    return du, dv, (np.abs(du) <= hl) & (np.abs(dv) <= hw)


def put(m, to, frm):
    sel = m & np.isin(T, frm) & ~prot
    T[sel] = to
    return int(sel.sum())


rep = {}
SOFT = [BUILD, STREET, LANDMARK]
for v in V:
    n, c, t = v['n'], v.get('c'), int(v.get('t', 3))
    x, y = vt(v)
    ang = STY.get(int(B[y, x]), 0)
    if c == 'park' and not any(s in n for s in ('Halı Saha', 'Stad', 'Etkinlik')) or n in ('Tepebaşı Parkı', 'Moda Sahili ve Parkı'):
        r = {1: 16, 2: 11, 3: 6}.get(t, 6)
        du, dv, m = orect((x + 0.5, y + 0.5), ang, r, r * 0.8)
        k = put(m, PARK, SOFT)
        yol = m & ((np.abs(du) <= 0.6) | (np.abs(dv) <= 0.6) | ((du ** 2 + dv ** 2) <= 4.5))
        if r >= 10:
            yol |= m & (np.abs(np.abs(du) * 0.8 - np.abs(dv)) <= 0.5)     # çapraz yollar
        rep[n] = k + put(yol, PLAZA, [PARK])
    elif ('Meydan' in n and c == 'landmark') or 'Etkinlik' in n or (c == 'ulasim' and t == 1 and 'İskele' in n):
        r = 16 if 'Etkinlik' in n else (10 if t == 1 else 6)
        du, dv, m = orect((x + 0.5, y + 0.5), ang, r, r * 0.75)
        _, _, m2 = orect((x + 0.5, y + 0.5), ang, r + 2, r * 0.75 + 2)
        k = put(m2 & ~m, PARK, [BUILD]) if 'İskele' not in n else 0
        rep[n] = k + put(m, PLAZA, SOFT + [PARK])

img[:, :, 0] = T
Image.fromarray(img, 'RGB').save(TILES, optimize=True)
PAL = {0: [(176, 92, 62), (190, 110, 72), (160, 82, 58), (200, 170, 140), (150, 130, 115)],
       1: [(150, 150, 155), (185, 175, 160), (170, 95, 70), (120, 120, 128), (205, 195, 180)],
       2: [(200, 195, 185), (165, 160, 160), (185, 110, 80), (140, 140, 150), (215, 210, 200)],
       3: [(90, 90, 92)] * 5,
       4: [(238, 236, 230), (246, 244, 238), (226, 222, 212), (236, 232, 222), (214, 208, 196)],
       5: [(196, 190, 178), (176, 172, 166), (210, 200, 182), (160, 158, 156), (220, 214, 200)]}
BASE = {WATER: (40, 88, 128), STREET: (92, 94, 100), PLAZA: (190, 182, 165), PARK: (78, 128, 62), ROAD: (60, 62, 68),
        RAIL: (120, 108, 96), BRIDGE: (70, 72, 78), QUAY: (182, 176, 162), LOCKED: (64, 64, 66), STAND: (210, 210, 215),
        LANDMARK: (120, 130, 140), PITCH: (70, 140, 60), SAND: (226, 206, 150)}
mv = np.array(Image.open(MAPV).convert('RGB'))
ch = np.argwhere(T != T0)
for y, x in ch:
    t = int(T[y, x])
    mv[y * 2:y * 2 + 2, x * 2:x * 2 + 2] = PAL[min(int(B[y, x]), 5)][int(G[y, x]) % 5] if t == BUILD else BASE.get(t, (0, 0, 0))
Image.fromarray(mv, 'RGB').save(MAPV, optimize=True)
for vid, (tx, ty) in MOVE.items():
    nx, ny = round((tx + 0.5) / W * 100, 2), round((ty + 0.5) / H * 100, 2)
    pat = re.compile(r'(\{"id":%d,[^{}]*?"x":)[-0-9.]+(,"y":)[-0-9.]+' % vid)
    assert pat.search(vtxt), vid
    vtxt = pat.sub(lambda mm: '%s%s%s%s' % (mm.group(1), nx, mm.group(2), ny), vtxt, count=1)
open(VEN, 'w', encoding='utf-8').write(vtxt)
print('değişen karo:', len(ch), 'taşınan:', MOVE)
for k, val in rep.items():
    print(' ', k, val)

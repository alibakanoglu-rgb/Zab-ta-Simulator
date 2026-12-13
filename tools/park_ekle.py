# v426 (kullanıcı 12.12 "parklar ve gülhane parkı gibi simgeler de yok"): haritada mekânı olmayan gerçek parklar
# eklenir (venues.json'a mekân + tiles.png'de yeşil alan + mapview.png boyama). Bir kez çalıştırıldı (v426).
#  Saraçhane Parkı (Atatürk Bulvarı batısı), Gezi Parkı (Taksim Meydanı'nın kuzeyi), Abbasağa Parkı (Beşiktaş içi),
#  Barbaros Meydanı (Beşiktaş iskelesi yanı, Barbaros Hayrettin Paşa anıtı), Yoğurtçu Parkı (Kadıköy güneyi).
# Park çizimi tools/park_meydan.py ile aynı kural: semt ızgarasına hizalı yeşil, ortada meydancık, çapraz yollar.
import json, math
import numpy as np
from PIL import Image

WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK = range(12)
TILES, MAPV, VEN = 'data/tiles.png', 'data/mapview.png', 'data/venues.json'
img = np.array(Image.open(TILES).convert('RGB'))
T, G, B = img[:, :, 0].copy(), img[:, :, 1], img[:, :, 2]
T0 = T.copy()
H, W = T.shape
vtxt = open(VEN, encoding='utf-8').read()
V = json.loads(vtxt)
STY = {0: 8, 1: -18, 2: 22, 3: 0, 4: 5, 5: -4}
yy, xx = np.mgrid[0:H, 0:W]
byname = {v['n']: v for v in V}


def vt(v):
    return int(v['x'] / 100 * W), int(v['y'] / 100 * H)


prot = np.zeros((H, W), bool)
for v in V:
    x, y = vt(v)
    prot[y, x] = True
    if v.get('c') in {'landmark', 'olay', 'scooter', 'ulasim', 'park'}:
        continue
    prot[max(0, y - 2):y + 3, max(0, x - 2):x + 3] = True


def orect(c, deg, hl, hw):
    a = math.radians(deg)
    du = (xx - c[0]) * math.cos(a) + (yy - c[1]) * math.sin(a)
    dv = -(xx - c[0]) * math.sin(a) + (yy - c[1]) * math.cos(a)
    return du, dv, (np.abs(du) <= hl) & (np.abs(dv) <= hw)


def en_iyi(c0, r_ara, r):
    # c0 çevresinde, parkın en çok bina/sokak karosu kapladığı (su/yol/korunan en az) nokta
    best, bp = -1e9, c0
    for dy in range(-r_ara, r_ara + 1, 2):
        for dx in range(-r_ara, r_ara + 1, 2):
            x, y = c0[0] + dx, c0[1] + dy
            w = T[y - r:y + r + 1, x - r:x + r + 1]
            p = prot[y - r:y + r + 1, x - r:x + r + 1]
            sc = np.isin(w, [BUILD, STREET]).sum() - 4 * np.isin(w, [WATER, ROAD, RAIL, LOCKED]).sum() - 3 * p.sum() - 0.5 * (dx * dx + dy * dy) ** 0.5
            if sc > best:
                best, bp = sc, (x, y)
    return bp


tk = vt(byname['Taksim Meydanı ve Cumhuriyet Anıtı'])
YENI = [  # ad, c, t, z, d, merkez tahmini, arama yarıçapı, park yarıçapı, meydan mı
    ('Saraçhane Parkı', 'park', 2, 'Aksaray-Laleli', 'Bozdoğan Kemeri dibinde çınarlar, bank kavgası, simitçi ve güvercin.', (408, 402), 6, 11, False),
    ('Gezi Parkı', 'park', 1, 'Taksim', 'Taksim Meydanı\'nın kuzeyinde koca çınarlar, bankta gazete okuyan emekliler, köpek gezdirenler.', (tk[0], tk[1] - 16), 10, 14, False),
    ('Abbasağa Parkı', 'park', 2, 'Beşiktaş', 'Mahallenin nefes aldığı park: çocuk parkı, satranç masaları, akşam yürüyüşü.', (1070, 160), 8, 11, False),
    ('Barbaros Meydanı', 'landmark', 2, 'Beşiktaş', 'İskele yanında Barbaros Hayrettin Paşa anıtı; vapur bekleyen kalabalık, simitçi, martı.', (1030, 258), 6, 7, True),
    ('Yoğurtçu Parkı', 'park', 2, 'Kadıköy', 'Kurbağalıdere kıyısında park: koşucular, çay ocağı, kedi evleri.', (1135, 520), 8, 11, False),
]
nid = 478
ek = []
rep = {}
for ad, c, t, z, d, c0, ra, r, meydan in YENI:
    assert ad not in byname, ad
    x, y = en_iyi(c0, ra, r)
    ang = STY.get(int(B[y, x]), 0)
    du, dv, m = orect((x + 0.5, y + 0.5), ang, r, r * 0.8)
    sel = m & np.isin(T, [BUILD, STREET, LANDMARK]) & ~prot
    if meydan:
        T[sel] = PLAZA
        _, _, m2 = orect((x + 0.5, y + 0.5), ang, r + 2, r * 0.8 + 2)
        s2 = m2 & ~m & (T == BUILD) & ~prot
        T[s2] = PARK
    else:
        T[sel] = PARK
        yol = m & (T == PARK) & ((np.abs(du) <= 0.6) | (np.abs(dv) <= 0.6) | ((du ** 2 + dv ** 2) <= 4.5) |
                                 (np.abs(np.abs(du) * 0.8 - np.abs(dv)) <= 0.5))
        T[yol] = PLAZA
    rep[ad] = ((x, y), int(sel.sum()))
    ek.append({'id': nid, 'c': c, 't': t, 'n': ad, 'd': d, 'z': z, 'r': 1 if c == 'landmark' else 0,
               'x': round((x + 0.5) / W * 100, 2), 'y': round((y + 0.5) / H * 100, 2)})
    nid += 1

img[:, :, 0] = T
Image.fromarray(img, 'RGB').save(TILES, optimize=True)
PAL = {0: [(176, 92, 62), (190, 110, 72), (160, 82, 58), (200, 170, 140), (150, 130, 115)],
       1: [(150, 150, 155), (185, 175, 160), (170, 95, 70), (120, 120, 128), (205, 195, 180)],
       2: [(200, 195, 185), (165, 160, 160), (185, 110, 80), (140, 140, 150), (215, 210, 200)],
       3: [(90, 90, 92)] * 5,
       4: [(238, 236, 230), (246, 244, 238), (226, 222, 212), (236, 232, 222), (214, 208, 196)],
       5: [(196, 190, 178), (176, 172, 166), (210, 200, 182), (160, 158, 156), (220, 214, 200)]}
BASE = {STREET: (92, 94, 100), PLAZA: (190, 182, 165), PARK: (78, 128, 62)}
mv = np.array(Image.open(MAPV).convert('RGB'))
for y, x in np.argwhere(T != T0):
    mv[y * 2:y * 2 + 2, x * 2:x * 2 + 2] = BASE[int(T[y, x])]
Image.fromarray(mv, 'RGB').save(MAPV, optimize=True)
assert vtxt.rstrip().endswith(']')
vtxt = vtxt.rstrip()[:-1] + ''.join(',' + json.dumps(e, ensure_ascii=False, separators=(',', ':')) for e in ek) + ']'
json.loads(vtxt)
open(VEN, 'w', encoding='utf-8').write(vtxt)
print(rep)

# v427 L2-a (kullanıcı 12.12 "her boş alana bina dikme"): hastane, fakülte, üniversite ve okullar apartman bloğunun
# içinde tek bina değil, kampüs olur: ortada ana bina(lar), çevresinde bahçe (hastane/üniversite: ağaçlı park +
# yollar; okul: asfalt okul bahçesi + kenarda ağaç şeridi). Kampüs dikdörtgenleri data/kampus.json'a yazılır;
# world3d/kampus_cit3d.gd bu sınıra taş duvar üstü demir parmaklık çeker (her kenarın ortasında kapı).
# Yalnız istanbul haritası. Bir kez çalıştırıldı (v427).  Kullanım: python3 tools/kampus.py
import json, math
import numpy as np
from PIL import Image

WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK = range(12)
TILES, MAPV, VEN, OUT = 'data/tiles.png', 'data/mapview.png', 'data/venues.json', 'data/kampus.json'
img = np.array(Image.open(TILES).convert('RGB'))
T, G, B = img[:, :, 0].copy(), img[:, :, 1], img[:, :, 2]
T0 = T.copy()
H, W = T.shape
V = json.load(open(VEN, encoding='utf-8'))


def vt(v):
    return int(v['x'] / 100 * W), int(v['y'] / 100 * H)


BUYUK = ('Hastane', 'Fakülte', 'Üniversite')
OKUL = ('Lise', 'Okul', 'okul', 'İlkokul')
kamp = []
for v in V:
    n = v['n']
    if int(v.get('t', 3)) > 2 or v.get('c') not in ('saglik', 'kamu') or 'Önü' in n:
        continue
    if any(k in n for k in BUYUK):
        kamp.append((v, 10, 8, 4, 3, PARK))
    elif any(k in n for k in OKUL):
        kamp.append((v, 5, 4, 2, 2, PLAZA))

# öteki mekânların çevresi korunur (kampüs onların dükkânını yutmasın)
prot = np.zeros((H, W), bool)
kids = {int(k[0]['id']) for k in kamp}
for v in V:
    if int(v['id']) in kids:
        continue
    x, y = vt(v)
    prot[max(0, y - 2):y + 3, max(0, x - 2):x + 3] = True

out = []
for v, hx, hy, cx, cy, bahce in kamp:
    x, y = vt(v)
    x0, x1, y0, y1 = x - hx, x + hx, y - hy, y + hy
    sub = T[y0:y1 + 1, x0:x1 + 1]
    if prot[y0:y1 + 1, x0:x1 + 1].mean() > 0.35 or np.isin(sub, [WATER, LOCKED]).mean() > 0.1:
        continue                                   # sıkışık / kıyıdaki yer: kampüs yapılmaz
    core = np.zeros((H, W), bool)
    core[y - cy:y + cy + 1, x - cx:x + cx + 1] = True
    alan = np.zeros((H, W), bool)
    alan[y0:y1 + 1, x0:x1 + 1] = True
    m = alan & ~core & ~prot
    T[m & (T == BUILD)] = bahce
    T[m & (T == STREET)] = PLAZA if bahce == PARK else PLAZA
    T[core & ~prot & (T == STREET)] = PLAZA        # ana bina avlusu
    if bahce == PLAZA:                              # okul bahçesinin kenarında ağaç şeridi
        kenar = alan & ~core & ~prot & (T == PLAZA)
        kenar[y0 + 1:y1, x0 + 1:x1] = False
        T[kenar & (T0 == BUILD)] = PARK
    else:                                           # hastane/üniversite bahçesinde yollar
        yol = alan & ~core & ((np.abs(np.mgrid[0:H, 0:W][1] - x) <= 0) | (np.abs(np.mgrid[0:H, 0:W][0] - y) <= 0))
        T[yol & (T == PARK)] = PLAZA
    out.append({'n': v['n'], 'id': int(v['id']), 'rect': [x0, y0, x1 + 1, y1 + 1]})

img[:, :, 0] = T
Image.fromarray(img, 'RGB').save(TILES, optimize=True)
BASE = {STREET: (92, 94, 100), PLAZA: (190, 182, 165), PARK: (78, 128, 62)}
mv = np.array(Image.open(MAPV).convert('RGB'))
for yy, xx in np.argwhere(T != T0):
    mv[yy * 2:yy * 2 + 2, xx * 2:xx * 2 + 2] = BASE[int(T[yy, xx])]
Image.fromarray(mv, 'RGB').save(MAPV, optimize=True)
open(OUT, 'w', encoding='utf-8').write(json.dumps(out, ensure_ascii=False, indent=1) + '\n')
print('kampüs', len(out), 'atlanan', len(kamp) - len(out), 'değişen karo', int((T != T0).sum()))
for o in out:
    print(' ', o['n'], o['rect'])

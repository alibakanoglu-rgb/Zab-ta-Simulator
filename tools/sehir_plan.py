# v422 şehir planı (kullanıcı 12.12: "her boş alana apartman dikme, gerçek haritaya bak"):
# İstanbul haritasının (data/tiles.png) tarihi yarımadasını gerçek plana yaklaştırır ve mapview.png'yi aynı karolar
# için yeniden boyar. Harita YENİDEN ÜRETİLMEZ: mevcut tiles.png üstünde yalnız bina/sokak karoları park, meydan ya da
# sokağa çevrilir (yol, ray, köprü, rıhtım, su dokunulmaz; trafik routes.json'dan gider). Tekrar çalıştırmak aynı
# sonucu verir (kıyı kuralı birkaç karo daha yayılabilir; bir kez çalıştırmak yeter, v422'de çalıştırıldı).
#  - Topkapı Sarayı + Gülhane Parkı: sur içi bahçe (park), saray avluları ve Gülhane yürüyüş yolları (meydan).
#  - Sultanahmet: Ayasofya ile Sultanahmet Camii arası park + ortada şadırvan meydanı, Hipodrom uzun meydan.
#  - Landmark camiler: çevresinde açık meydan + park halkası (Yeni Camii örneği gibi).
#  - Kapalıçarşı: ayak izinin çevresine sokak halkası (apartman çarşıya yapışmasın).
#  - Kıyı: suya 2 karo yakın bina karosu meydan (sahil yolu), 3-4 karo park; Kennedy Caddesi'nin deniz tarafı park.
#  - Süleymaniye Camii Atatürk Bulvarı'nın üstündeydi: gerçekteki gibi bulvarın doğusuna taşınır (venues.json).
# Kullanım (proje kökünden): python3 tools/sehir_plan.py
import json, math, re
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
TILES, MAPV, VEN = 'data/tiles.png', 'data/mapview.png', 'data/venues.json'

img = np.array(Image.open(TILES).convert('RGB'))
T, G, B = img[:, :, 0].copy(), img[:, :, 1], img[:, :, 2]
T0 = T.copy()
H, W = T.shape
vtxt = open(VEN, encoding='utf-8').read()
V = json.loads(vtxt)

# --- mekân taşımaları (yüzde koordinat; karo ortası) ---
MOVE = {53: (522, 392),          # Süleymaniye Camii: bulvarın doğusu, Haliç'e bakan sırt
        27: (726, 465)}          # Sirkeci Orient Pansiyon: saray bahçesinin ortasında kalmasın, gar yanına


def vt(v):
    if int(v['id']) in MOVE:
        return MOVE[int(v['id'])]
    return int(v['x'] / 100 * W), int(v['y'] / 100 * H)


# bina isteyen mekânların çevresi korunur (park ortasında dükkân havada kalmasın)
SERBEST = {'landmark', 'olay', 'scooter', 'ulasim', 'park'}
SERBEST_AD = ('Çay Bahçesi', 'Park', 'Meydan', 'sanatçı', 'Sahil')
prot = np.zeros((H, W), bool)
for v in V:
    x, y = vt(v)
    if not (0 <= x < W and 0 <= y < H):
        continue
    prot[y, x] = True
    if v.get('c') in SERBEST or any(s in v['n'] for s in SERBEST_AD):
        continue
    prot[max(0, y - 2):y + 3, max(0, x - 2):x + 3] = True


def mask_poly(pts):
    m = Image.new('L', (W, H), 0)
    ImageDraw.Draw(m).polygon([tuple(p) for p in pts], fill=1)
    return np.array(m, bool)


def mask_line(pts, w):
    m = Image.new('L', (W, H), 0)
    ImageDraw.Draw(m).line([tuple(p) for p in pts], fill=1, width=w)
    return np.array(m, bool)


yy, xx = np.mgrid[0:H, 0:W]


def mask_disk(c, r):
    return (xx - c[0]) ** 2 + (yy - c[1]) ** 2 <= r * r


def mask_orect(c, u_deg, hl, hw):
    a = math.radians(u_deg)
    ux, uy = math.cos(a), math.sin(a)
    du = (xx - c[0]) * ux + (yy - c[1]) * uy
    dv = -(xx - c[0]) * uy + (yy - c[1]) * ux
    return (np.abs(du) <= hl) & (np.abs(dv) <= hw)


def put(m, to, frm):
    sel = m & np.isin(T, frm) & ~prot
    T[sel] = to
    return int(sel.sum())


rep = {}
SOFT = [BUILD, STREET]

# 1) Kıyı: suya yakın bina karoları sahil yolu (meydan) ve sahil parkı
wat = T == WATER
dist = ndimage.distance_transform_edt(~wat)
walk0 = np.isin(T, [STREET, PLAZA, PARK, ROAD, RAIL, BRIDGE, QUAY, SAND])
lab0, n0 = ndimage.label(walk0)
sz0 = np.bincount(lab0.ravel())
sz0[0] = 0
ana = ndimage.binary_dilation(np.isin(lab0, np.nonzero(sz0 >= 3000)[0]), iterations=6)   # harita_denetim "ana ağ"
rep['kiyi_meydan'] = put((dist <= 2.5) & ana, PLAZA, [BUILD])
rep['kiyi_park'] = put((dist <= 4.5) & ana, PARK, [BUILD])

# 2) Kennedy Caddesi: sahil yolu ile deniz arasındaki her şey park (yarımada güney kıyısı ve Sarayburnu)
zone = np.zeros((H, W), bool)
zone[440:612, 560:850] = True
zone[:470, :760] = False                         # Eminönü-Sirkeci rıhtımı ayrı (iskele, gar)
gecer = zone & ~np.isin(T, [ROAD, RAIL, BRIDGE, LOCKED, WATER])
seed = ndimage.binary_dilation(wat, iterations=1) & gecer
lab, n = ndimage.label(gecer)
sahil = np.isin(lab, np.unique(lab[seed])[1:]) if seed.any() else np.zeros_like(gecer)
d2 = ndimage.distance_transform_edt(~wat)
sahil &= (d2 <= 32) & ana
rep['kennedy_park'] = put(sahil, PARK, [BUILD])
rep['kennedy_yol'] = put(sahil, PARK, [STREET])

# 3) Topkapı Sarayı sur içi + Gülhane Parkı
SARAY = [(733, 508), (733, 462), (762, 458), (780, 445), (795, 433), (806, 431), (845, 466), (838, 512),
         (800, 524), (762, 524), (746, 513)]
ms = mask_poly(SARAY)
rep['saray_park'] = put(ms, PARK, [BUILD, STREET, LANDMARK])
# saray ekseni: Bab-ı Hümayun (GB) → Sarayburnu (KD); O = Babüsselam (Orta Kapı)
O = (790.0, 500.0)
UA = math.degrees(math.atan2(-45, 65))           # ≈ -34.7° (x sağ, y aşağı)


def ax(u, v):
    a = math.radians(UA)
    return (O[0] + u * math.cos(a) - v * math.sin(a), O[1] + u * math.sin(a) + v * math.cos(a))


def court(u0, u1, v0, v1):
    return mask_poly([ax(u0, v0), ax(u1, v0), ax(u1, v1), ax(u0, v1)])


avlu = court(0, 22, -9, 13) | court(22, 37, -8, 8) | court(37, 47, -9, 7)   # 2. avlu (+ mutfaklar), 3. avlu, 4. avlu
avlu |= court(-28, 0, -2.5, 2.5)                                           # 1. avlu (Alay Meydanı) ortası yol
avlu |= court(-31, -27, -7, 7)                                             # Bab-ı Hümayun ve sur
avlu |= court(0, 22, -16, -9)                                              # Harem (v423 topkapi3d)
avlu |= court(-24, -16, -9, -3)                                            # Aya İrini
rep['saray_avlu'] = put(avlu & ms, PLAZA, [PARK, BUILD, STREET])
gul = mask_line([(745, 510), (744, 486), (748, 466), (758, 452)], 2)       # Gülhane ana yolu (çınarlı)
gul |= mask_line([(744, 486), (764, 496), (776, 507)], 1)                  # Alay Köşkü → saray kapısı
gul |= mask_line([(748, 466), (770, 470), (792, 452), (812, 440)], 1)      # Gülhane alt yolu → Sarayburnu
gul |= mask_disk((745, 478), 2.5)                                          # Gülhane havuz meydanı
rep['gulhane_yol'] = put(gul & ms, PLAZA, [PARK])

# 4) Sultanahmet Parkı + Hipodrom + Ayasofya meydanı
SP = [(702, 524), (726, 520), (733, 528), (727, 538), (712, 542), (698, 540)]
msp = mask_poly(SP)
rep['sultanahmet_park'] = put(msp, PARK, SOFT + [LANDMARK])
spy = mask_disk((714, 535), 3.5) | mask_line([(730, 517), (714, 535), (697, 553)], 2) | mask_line([(702, 525), (714, 535), (724, 545)], 1)
rep['sultanahmet_yol'] = put(spy & msp, PLAZA, [PARK])
rep['hipodrom'] = put(mask_orect((670, 536), 120.0, 27, 7.5), PLAZA, SOFT + [PARK])

# 5) Landmark camiler: kıbleye hizalı dikdörtgen meydan + park kuşağı (ölçüler data/camiler.json, cami_plan.gd ile aynı)
#    [mekan id, meydan payı (karo), park payı (karo)]
CAMI = [(33, 3.0, 7.0), (32, 2.5, 4.0), (53, 2.5, 6.0), (354, 2.0, 3.0), (352, 2.0, 3.0), (177, 1.5, 2.0), (60, 1.5, 2.0)]
CDB = json.load(open('data/camiler.json', encoding='utf-8'))
byid = {int(v['id']): v for v in V}
for vid, m1, m2 in CAMI:
    v = byid[vid]
    e = CDB.get(v['n'], {})
    w, d = (e['w'], e['d']) if 'w' in e else tuple(e.get('osm', [40, 40]))
    sc = float(e.get('sc', 0.0))
    ad = float(e['avlu'][1]) if 'avlu' in e else 0.0
    z0 = (ad + sc) * 0.5 if e.get('merkez') == 'toplam' else 0.0
    zmin = z0 - d / 2 - sc - ad - 3.0
    zmax = z0 + d / 2 + (18.0 if e.get('hazire') else 2.0)
    hw = max(w, e['avlu'][0] if 'avlu' in e else 0.0) / 2 + 3.0
    yaw = math.radians(180.0 - float(e.get('yon', 137.0)))
    zx, zy = math.sin(yaw), math.cos(yaw)          # yerel +Z (kıble) dünya eksenleri (karo: x sağ, y aşağı)
    zc = (zmin + zmax) / 2 / 6.0
    cx, cy = vt(v)
    c = (cx + 0.5 + zx * zc, cy + 0.5 + zy * zc)
    hl = (zmax - zmin) / 2 / 6.0
    ang = math.degrees(math.atan2(zy, zx))
    rep['cami_park_%d' % vid] = put(mask_orect(c, ang, hl + m1 + m2, hw / 6.0 + m1 + m2), PARK, SOFT + [LANDMARK])
    rep['cami_meydan_%d' % vid] = put(mask_orect(c, ang, hl + m1, hw / 6.0 + m1), PLAZA, SOFT + [PARK, LANDMARK])

# 6) Kapalıçarşı: ayak izi (kapalicarsi_dis3d YARI = 17 x 13) çevresine sokak halkası
kx, ky = vt(byid[42])
x0, x1, y0, y1 = kx - 18, kx + 18, ky - 14, ky + 14
ring = np.zeros((H, W), bool)
ring[y0:y1 + 1, x0] = ring[y0:y1 + 1, x1] = True
ring[y0, x0:x1 + 1] = ring[y1, x0:x1 + 1] = True
rep['carsi_halka'] = put(ring, STREET, [BUILD])

# 7) taşınan mekânın eski yeri: tek karoluk simge + meydan küçük mahalle meydanı olarak kalır
for vid in MOVE:
    v = byid[vid]
    ox, oy = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
    if (ox, oy) != MOVE[vid]:
        T[max(0, oy - 4):oy + 5, max(0, ox - 4):ox + 5][T[max(0, oy - 4):oy + 5, max(0, ox - 4):ox + 5] == LANDMARK] = PLAZA

# 8) yeni açılan alanın kenarında kalan 1-2 karoluk bina kırıntıları parka katılır
blab, bn = ndimage.label(T == BUILD)
bsz = np.bincount(blab.ravel())
yeni = ndimage.binary_dilation(T != T0, iterations=1)
kir = (blab > 0) & (bsz[blab] <= 2) & yeni
rep['kirinti'] = put(kir, PARK, [BUILD])

# --- yaz ---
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
    c = PAL[min(int(B[y, x]), 5)][int(G[y, x]) % 5] if t == BUILD else BASE.get(t, (0, 0, 0))
    mv[y * 2:y * 2 + 2, x * 2:x * 2 + 2] = c
Image.fromarray(mv, 'RGB').save(MAPV, optimize=True)

for vid, (tx, ty) in MOVE.items():
    nx, ny = round((tx + 0.5) / W * 100, 2), round((ty + 0.5) / H * 100, 2)
    pat = re.compile(r'(\{"id":%d,[^{}]*?"x":)[-0-9.]+(,"y":)[-0-9.]+' % vid)
    assert pat.search(vtxt), vid
    vtxt = pat.sub(lambda m: '%s%s%s%s' % (m.group(1), nx, m.group(2), ny), vtxt, count=1)
open(VEN, 'w', encoding='utf-8').write(vtxt)

print('değişen karo:', len(ch), rep)

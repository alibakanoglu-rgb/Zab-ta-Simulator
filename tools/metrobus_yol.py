# v80 U4b: Metrobüs koridoru (D-100 kesiti) — routes.json kaydı + tiles.png/mapview.png yamaları.
# Kullanım (proje kökünden): python3 tools/metrobus_yol.py [--yaz]
#   --yaz olmadan yalnız rapor verir. Yazınca: routes.json'a "mb1" (k = "metrobus") eklenir/güncellenir,
#   tiles.png'de koridor (MB_W karo genişlik) ROAD olur, mapview.png aynı karolarda yol rengine boyanır.
#   Sonra: python3 tools/arazi_uret.py   (height.png yeni yol karolarıyla yeniden üretilir)
# Neden tilegen değil: depodaki tiles.png'de sonradan elle/araçla yapılmış küçük farklar var (v66 iskele
# taşımaları); tam yeniden üretim onları bozar. tilegen.py de "metrobus" türünü aynı genişlikte çizer.
import json, sys
import numpy as np
from PIL import Image, ImageDraw

WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
MB_W = 7                      # karo (42 m): 2x2 araç şeridi + bariyerli metrobüs yolu + omuz/merdiven bandı
HATLAR = {}
HATLAR["mb1"] = {
    "id": "mb1",
    "n": "34 Metrobüs: Söğütlüçeşme–Altunizade (D-100 kesiti)",
    "k": "metrobus",
    "c": "#d81e2a",
    "w": 6,
    "pts": [[1262, 450], [1271, 405], [1282, 355], [1296, 305], [1312, 262], [1324, 236]],
    "d": "Yol ortasında bariyerli metrobüs şeridi. Peronlara üst geçitten inilir; dört şeritli D-100 trafiği iki yanda akar.",
    "dash": False,
    "lbl": None,
    # durak adı, hat boyunca oran (0 = Söğütlüçeşme ucu)
    "duraklar": [["Söğütlüçeşme", 0.07], ["Fikirtepe", 0.3], ["Uzunçayır", 0.52], ["Acıbadem", 0.74], ["Altunizade", 0.93]],
}
# v125 U4c-2: Avrupa yakası ikinci kesit (Mecidiyeköy–Zincirlikuyu). Büyükdere'nin güneyinde, Halaskargazi
# (batı) ile Barbaros'un (doğu) ARASINDA kalır, ikisini de kesmez; uçlarda şeritler ortada birleşip döner.
HATLAR["mb2"] = {
    "id": "mb2",
    "n": "34 Metrobüs: Mecidiyeköy–Zincirlikuyu (D-100 kesiti)",
    "k": "metrobus",
    "c": "#d81e2a",
    "w": 6,
    "pts": [[969, 70], [995, 73], [1030, 71], [1063, 64]],
    "d": "Şişli'de D-100'ün ortasında bariyerli metrobüs yolu. Mecidiyeköy köprüsünün altından Zincirlikuyu aktarmasına.",
    "dash": False,
    "lbl": None,
    "duraklar": [["Mecidiyeköy", 0.13], ["Zincirlikuyu", 0.87]],
}
# Kullanım: python3 tools/metrobus_yol.py [mb1|mb2] [--yaz]   (ad verilmezse mb1)
hat = [a for a in sys.argv[1:] if a in HATLAR]
ROUTE = HATLAR[hat[0] if hat else "mb1"]

yaz = '--yaz' in sys.argv
R = json.load(open('data/routes.json'))
if any(r['id'] == ROUTE['id'] for r in R):
    R = [ROUTE if r['id'] == ROUTE['id'] else r for r in R]     # yerinde güncelle (araç sırası dizi sırasına bağlı)
else:
    R = R + [ROUTE]

a = np.array(Image.open('data/tiles.png').convert('RGB'))
T = a[:, :, 0]
H, W = T.shape
m = Image.new('L', (W, H)); d = ImageDraw.Draw(m)
d.line([tuple(p) for p in ROUTE['pts']], fill=255, width=MB_W, joint='curve')
m = np.array(m) > 0
ok = m & np.isin(T, [STREET, PLAZA, BUILD, PARK])
print('koridor karo:', int(m.sum()), 'değişen:', int((ok & (T != ROAD)).sum()),
      'dokunulmayan tür:', {int(k): int(((T == k) & m).sum()) for k in np.unique(T[m]) if k not in (STREET, PLAZA, BUILD, PARK, ROAD)})
yol = np.zeros((H, W), bool)
for r in R:
    if r['id'] != ROUTE['id'] and r.get('k') in ('yol', 'kopru', 'metrobus', 'ray', 'tram'):
        ym = Image.new('L', (W, H)); ImageDraw.Draw(ym).line([tuple(q) for q in r['pts']], fill=255, width=int(r.get('w', 4)))
        if (np.array(ym) > 0)[m].any():
            print('UYARI koridor başka yolu kesiyor:', r['id'], r.get('n'))
V = json.load(open('data/venues.json'))
for v in V:
    x, y = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
    if m[y, x]:
        print('UYARI mekân koridorda:', v['id'], v['n'])
if yaz:
    a[:, :, 0][ok] = ROAD
    Image.fromarray(a, 'RGB').save('data/tiles.png', optimize=True)
    mv = np.array(Image.open('data/mapview.png').convert('RGB'))
    big = np.repeat(np.repeat(ok, 2, 0), 2, 1)
    mv[big] = (60, 62, 68)
    Image.fromarray(mv).save('data/mapview.png', optimize=True)
    ind = 0
    with open('data/routes.json', 'w') as f:
        f.write(json.dumps(R, ensure_ascii=False, indent=ind))
    print('yazıldı: routes.json, tiles.png, mapview.png')

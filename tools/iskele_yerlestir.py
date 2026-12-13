# Kullanım (proje kökünden): python3 tools/iskele_yerlestir.py [--yaz] [--bolge yarimada]
# v176: --bolge yarimada → data/yarimada (mekân id + 5000; yalnız haritadaki Yemiş, Kasımpaşa, Balat).
# v78 U3j: Haliç iskelelerinin (world3d/halic_iskele3d.gd) kıyıya oturacağı yeri ve yönü bulur. Kıyı tırtıklı
# olduğundan "suya en yakın yön" taraması köşkü binaya ya da rıhtıma bindirebiliyordu. Bu araç her iskele için
# hedef noktanın 45 m çevresinde rıhtım (8) karolarında kök noktası ve 48 yön dener; köşk + iskele + duba dikdörtgeni
# (yerel x ±6.5, z 1.5..16; Yemiş'te tezgâh güvertesi x 6.5..17) suda, kökün gerisi (z -1..-5) yürünür olmalı.
# Bulunan yer venues.json'a "pier": [x_m, z_m, yaw] olarak yazılır; mekân noktası kökün 4 m gerisine taşınır
# (vapur_rota.py iskele ucunu buna göre seçer). --yaz verilmezse yalnız rapor.
import json, math, sys
import numpy as np
from PIL import Image

WRITE = '--yaz' in sys.argv
BOLGE = sys.argv[sys.argv.index('--bolge') + 1] if '--bolge' in sys.argv else 'istanbul'
DIR = 'data' if BOLGE == 'istanbul' else 'data/' + BOLGE
T = np.array(Image.open(DIR + '/tiles.png'))[:, :, 0]
H, W = T.shape
WALK = (1, 2, 4, 5, 8)
IDS = {356: 'Yemiş', 357: 'Kasımpaşa', 358: 'Balat', 359: 'Hasköy', 360: 'Ayvansaray'}
s = open(DIR + '/venues.json', encoding='utf-8').read()
V = json.loads(s)
byid = {v['id']: v for v in V}
if BOLGE == 'yarimada':
    IDS = {k + 5000: n for k, n in IDS.items() if k + 5000 in byid}


def tt(x, z):
    tx, tz = int(x // 6), int(z // 6)
    if tx < 0 or tz < 0 or tx >= W or tz >= H:
        return 3
    return int(T[tz, tx])


def rect(x0, x1, z0, z1, st=1.0):
    return [(x, z) for x in np.arange(x0, x1 + 0.01, st) for z in np.arange(z0, z1 + 0.01, st)]


WATER_PTS = rect(-6.5, 6.5, 1.5, 16.0)
STALL_PTS = rect(6.5, 17.0, 1.5, 5.5)
LAND_PTS = rect(-2.0, 2.0, -5.0, -1.0)


def ok(rx, rz, yaw, yemis):
    c, sn = math.cos(yaw), math.sin(yaw)

    def w(lx, lz):
        return rx + lx * c + lz * sn, rz - lx * sn + lz * c
    for (lx, lz) in WATER_PTS + (STALL_PTS if yemis else []):
        t = tt(*w(lx, lz))
        if t != 0 and not (lz < 3.0 and t in KOK):
            return False
    for (lx, lz) in LAND_PTS:
        if tt(*w(lx, lz)) not in WALK:
            return False
    return True


KOK = (8,)
changed = 0
for vid, nm in IDS.items():
    v = byid[vid]
    old = json.dumps(v, ensure_ascii=False, separators=(',', ':'))
    v.pop('pier', None)                      # yeniden hesapla
    tx, tz = v['x'] / 100 * W * 6, v['y'] / 100 * H * 6
    best = None
    # v441: gerçek haritada (OSM) her iskelenin altında rıhtım karosu yok; rıhtımda yer yoksa ikinci geçişte
    # suya bakan yürünür kıyı karosu kök sayılır (eski haritalarda ilk geçiş bulduğu için sonuç değişmez).
    for KOK in ((8,), WALK):
        for gz in np.arange(tz - 45, tz + 45, 1.5):
            for gx in np.arange(tx - 45, tx + 45, 1.5):
                if tt(gx, gz) not in KOK:
                    continue
                d = math.hypot(gx - tx, gz - tz)
                if best is not None and d >= best[0]:
                    continue
                for k in range(48):
                    yaw = k / 48 * 2 * math.pi
                    if ok(gx, gz, yaw, nm == 'Yemiş'):
                        best = (d, gx, gz, yaw)
                        break
        if best is not None:
            break
    if best is None:
        print(nm, 'YER BULUNAMADI')
        continue
    d, rx, rz, yaw = best
    lx, lz = rx - 4.0 * math.sin(yaw), rz - 4.0 * math.cos(yaw)
    print('%s: kök (%.1f, %.1f) m, yön %.0f°, hedeften %.0f m; mekân (%.2f, %.2f)' % (nm, rx, rz, math.degrees(yaw), d, lx / 6, lz / 6))
    v['pier'] = [round(float(rx), 2), round(float(rz), 2), round(float(yaw), 4)]
    v['x'] = round(lx / 6 / W * 100, 2)
    v['y'] = round(lz / 6 / H * 100, 2)
    assert old in s, nm                      # dosyanın geri kalanının biçimine dokunma: yalnız bu kaydı değiştir
    s = s.replace(old, json.dumps(v, ensure_ascii=False, separators=(',', ':')))
    changed += 1
if WRITE and changed:
    json.loads(s)
    open(DIR + '/venues.json', 'w', encoding='utf-8').write(s)
    print('yazıldı:', DIR + '/venues.json')

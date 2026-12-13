# Kullanım (proje kökünden): python3 tools/vapur_rota.py [bölge] [--yaz]
# v64 U3: vapur hatlarını SUYUN ÜSTÜNDEN geçirir. Eski routes.json vapur çizgileri karadan, binaların
# üstünden geçiyordu. Bu araç her hat ucunu en yakın iskele mekânına bağlar, o mekâna en yakın ve kıyıdan
# DOCK_M karo açıkta bir "yanaşma noktası" seçer, iki uç arasında kıyıdan uzak duran A* su yolu bulur,
# yolu sadeleştirir ve son bacağı pruva kıyıya bakacak şekilde (İstanbul vapurları gibi baş bodoslama)
# kıyıya dik bitirir. --yaz verilmezse yalnız rapor ve önizleme (/tmp/vapur_rota.png) üretir.
import json, sys, heapq, math
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

args = [a for a in sys.argv[1:] if not a.startswith('--')]
REGION = args[0] if args else 'istanbul'
WRITE = '--yaz' in sys.argv
REG = json.load(open('tools/regions/%s.json' % REGION))
OUT = REG['out']
WATER, BRIDGE = 0, 7
WALK = [1, 2, 4, 5, 6, 7, 8, 13]
DOCK_MIN, DOCK_MAX = 4.0, 6.5       # yanaşma noktası kıyıdan (karo) — vapur 34 m: pruva kıyıya ~1 karo kalır
CLEAR = 2.2                         # seyirde kıyıya en az bu kadar karo

T = np.array(Image.open(OUT + '/tiles.png'))[:, :, 0]
H, W = T.shape
water = T == WATER                  # köprü karoları geçilmez (vapur köprünün altına sığmaz)
dw = ndimage.distance_transform_edt(water)
lab, n = ndimage.label(water)
walk = np.isin(T, WALK) & ~(T == BRIDGE)
dwk, (wy, wx) = ndimage.distance_transform_edt(~walk, return_indices=True)
V = json.load(open(REG['venues']))
R = json.load(open(REG['routes']))


def vpos(v):
    return (v['x'] / 100 * W, v['y'] / 100 * H)


def anchor(p):
    best, bd = None, 140.0
    for v in V:
        if 'skele' in v['n'] or 'Marina' in v['n'] or 'Liman' in v['n']:
            q = vpos(v)
            d = math.hypot(q[0] - p[0], q[1] - p[1])
            if d < bd:
                best, bd = v, d
    return best


USED = []                                         # seçilmiş yanaşma noktaları: aynı iskelede iki vapur üst üste binmesin


def dock(p, comp=None):
    m = (dw >= DOCK_MIN) & (dw <= DOCK_MAX)
    for (ux, uy) in USED:
        m[max(0, uy - 3):uy + 4, max(0, ux - 3):ux + 4] = False
    m &= dwk <= dw + 1.5                            # kıyısı yürünür olmalı (kilitli araziye yanaşılmaz)
    if comp is not None:
        m &= lab == comp
    ys, xs = np.nonzero(m)
    if len(xs) == 0:
        return None, None
    d = (xs + 0.5 - p[0]) ** 2 + (ys + 0.5 - p[1]) ** 2
    i = int(np.argmin(d))
    x, y = int(xs[i]), int(ys[i])
    lx, ly = int(wx[y, x]), int(wy[y, x])          # en yakın yürünür kara (iniş noktası)
    return (x, y), (lx, ly)


def astar(a, b):
    ok = dw >= CLEAR
    cost_extra = 6.0 / np.maximum(dw, 1.0)         # kıyıya yaklaştıkça pahalı: boğazın ortasından git
    openh = [(0.0, a)]
    g = {a: 0.0}
    came = {}
    nb = [(1, 0, 1.0), (-1, 0, 1.0), (0, 1, 1.0), (0, -1, 1.0), (1, 1, 1.414), (1, -1, 1.414), (-1, 1, 1.414), (-1, -1, 1.414)]
    while openh:
        _, c = heapq.heappop(openh)
        if c == b:
            path = [c]
            while c in came:
                c = came[c]
                path.append(c)
            return path[::-1]
        for dx, dy, w in nb:
            q = (c[0] + dx, c[1] + dy)
            if not (0 <= q[0] < W and 0 <= q[1] < H):
                continue
            if not ok[q[1], q[0]] and q != b:
                continue
            ng = g[c] + w * (1.0 + cost_extra[q[1], q[0]])
            if ng < g.get(q, 1e18):
                g[q] = ng
                came[q] = c
                heapq.heappush(openh, (ng + math.hypot(b[0] - q[0], b[1] - q[1]), q))
    return None


def los(p, q):
    n = int(max(abs(q[0] - p[0]), abs(q[1] - p[1])) * 2) + 1
    for k in range(n + 1):
        t = k / n
        x = p[0] + (q[0] - p[0]) * t
        y = p[1] + (q[1] - p[1]) * t
        if dw[int(y), int(x)] < CLEAR:
            return False
    return True


def simplify(path):
    out = [path[0]]
    i = 0
    while i < len(path) - 1:
        j = len(path) - 1
        while j > i + 1 and not los(path[i], path[j]):
            j -= 1
        out.append(path[j])
        i = j
    return out


def approach(e, l):
    # pruva iniş noktasına bakacak şekilde son bacak: yanaşmadan 5 karo geride, kıyıya dik giriş noktası
    dx, dy = l[0] - e[0], l[1] - e[1]
    n = math.hypot(dx, dy) or 1.0
    for back in (6.0, 5.0, 4.0, 3.0):
        p = (int(round(e[0] - dx / n * back)), int(round(e[1] - dy / n * back)))
        if 0 <= p[0] < W and 0 <= p[1] < H and dw[p[1], p[0]] >= CLEAR:
            return p
    return e


# Hat tanımları: id → (uç A, uç B, uç adları). Uç = mekân id'si (int) ya da harita noktası [x, y].
# Su gövdeleri köprülerle ayrık; her hat iki ucunun da yakın olduğu gövdeyi seçer (yürüme mesafesi toplamı en az).
LINES = {
    'istanbul': {
        # v70 U3d: Haliç ağzı açıldı (tools/kaynak/land.png), Galata Köprüsü artık suyun üstünde; Eminönü iskelesi
        # köprünün güney ayağının doğusunda, Haliç ağzı kıyısında (Marmara gövdesi).
        'vapur1': (123, 220, ['Karaköy', 'Kadıköy'], 'Vapur: Karaköy–Kadıköy', 'Simit, çay, martı. Kent Hatları\'nın en kalabalık yaka değişimi.'),
        'vapur2': (123, [1065, 540], ['Karaköy', 'Moda']),
        'vapur3': (178, 220, ['Kabataş', 'Kadıköy']),
        'vapur4': (209, 351, ['Beşiktaş', 'Üsküdar'], 'Vapur: Beşiktaş–Üsküdar', 'Boğaz\'ın iki yakası arasında en kısa çay molası.'),
        'vapur5': (351, 123, ['Üsküdar', 'Karaköy'], 'Vapur: Üsküdar–Karaköy', 'Kız Kulesi\'nin önünden geçen hat. Martılar bu hatta daha cesur.'),
        # v68 U3c: araba vapuru (Harem–Sirkeci parodisi). Harem: Üsküdar ile Kadıköy arası Anadolu kıyısı; Sirkeci
        # v70: Haliç ağzı açılınca Avrupa ucu gerçek yerine, Sirkeci Garı'nın kuzeyindeki kıyıya taşındı. Rota "araba" bayrağı alır.
        'vapur6': ([1150, 300], [770, 428], ['Harem', 'Sirkeci'], 'Araba Vapuru: Harem–Sirkeci', 'Arabanla karşıya geç: güvertede park, cama gelen çay, kornasız yarım saat.'),
        'vapur7': (20, 220, ['Eminönü', 'Kadıköy'], 'Vapur: Eminönü–Kadıköy', 'Mısır Çarşısı kokusundan Moda rüzgârına: Tarihi Yarımada\'nın klasik hattı.'),
        'vapur8': (20, 351, ['Eminönü', 'Üsküdar'], 'Vapur: Eminönü–Üsküdar', 'Galata Köprüsü\'nün altından çıkıp Kız Kulesi\'ne selam veren kısa sefer.'),
        # v78 U3j: Haliç hattı. Unkapanı hizasındaki kara dili su yapıldı (tools/kaynak/land.png), Galata Köprüsü'nün
        # batısındaki Haliç tek gövde. Vapur köprü altından geçemediği için hat, köprüler arasındaki havzada zikzak
        # aktarmalı dört bacak: Yemiş–Kasımpaşa–Balat–Hasköy–Ayvansaray (routes "halic": true).
        'vapur9': (356, 357, ['Yemiş', 'Kasımpaşa'], 'Haliç Hattı: Yemiş–Kasımpaşa', 'Kuruyemiş kokusundan tersane duvarına: Haliç\'in iki yakası arası beş dakika.'),
        'vapur10': (357, 358, ['Kasımpaşa', 'Balat'], 'Haliç Hattı: Kasımpaşa–Balat', 'Haliç\'i çaprazlama geçen kısa sefer. Renkli evler pencereden el sallar.'),
        'vapur11': (358, 359, ['Balat', 'Hasköy'], 'Haliç Hattı: Balat–Hasköy', 'Balat\'ın fotoğrafçılarını Hasköy\'ün müzelerine taşıyan sakin bacak.'),
        'vapur12': (359, 360, ['Hasköy', 'Ayvansaray'], 'Haliç Hattı: Hasköy–Ayvansaray', 'Hattın son bacağı: surların dibinde oltacılar, çay ocağı, sabırlı kaptan.'),
    },
    'bodrum': {
        'b_vapur1': ([70, 290], [336, 384], ['Gümbet', 'Kale']),
        'b_vapur2': ([345, 378], [620, 380], ['Bodrum Limanı', 'Koy durağı']),
    },
    'antalya': {
        'a_vapur1': ([422, 304], [612, 318], ['Kaleiçi Yat Limanı', 'Düden açıkları']),
    },
    # v441 gerçek ölçekli İstanbul: eski İstanbul hatları, uçlar aynı mekân kimlikleri; Moda/Harem/Sirkeci: OSM ferry_terminal karo konumu (tools/harita/proj.py ızgarası).
    # Haliç'te vapur köprü altından geçemediği için yalnız Atatürk Köprüsü batısındaki bacaklar.
    'istanbul_gercek': {
        'vapur1': (123, 220, ['Karaköy', 'Kadıköy'], 'Vapur: Karaköy–Kadıköy', 'Simit, çay, martı. Kent Hatları\'nın en kalabalık yaka değişimi.'),
        'vapur2': (123, [1577, 2465], ['Karaköy', 'Moda']),
        'vapur3': (178, 220, ['Kabataş', 'Kadıköy']),
        'vapur4': (209, 351, ['Beşiktaş', 'Üsküdar'], 'Vapur: Beşiktaş–Üsküdar', 'Boğaz\'ın iki yakası arasında en kısa çay molası.'),
        'vapur5': (351, 123, ['Üsküdar', 'Karaköy'], 'Vapur: Üsküdar–Karaköy', 'Kız Kulesi\'nin önünden geçen hat. Martılar bu hatta daha cesur.'),
        'vapur6': ([1363, 1875], [895, 1764], ['Harem', 'Sirkeci'], 'Araba Vapuru: Harem–Sirkeci', 'Arabanla karşıya geç: güvertede park, cama gelen çay, kornasız yarım saat.'),
        'vapur7': (20, 220, ['Eminönü', 'Kadıköy'], 'Vapur: Eminönü–Kadıköy', 'Mısır Çarşısı kokusundan Moda rüzgârına: Tarihi Yarımada\'nın klasik hattı.'),
        'vapur8': (20, 351, ['Eminönü', 'Üsküdar'], 'Vapur: Eminönü–Üsküdar', 'Galata Köprüsü\'nün altından çıkıp Kız Kulesi\'ne selam veren kısa sefer.'),
        'vapur9': (356, 357, ['Yemiş', 'Kasımpaşa'], 'Haliç Hattı: Yemiş–Kasımpaşa', 'Kuruyemiş kokusundan tersane duvarına: Haliç\'in iki yakası arası beş dakika.'),
        'vapur10': (357, 358, ['Kasımpaşa', 'Balat'], 'Haliç Hattı: Kasımpaşa–Balat', 'Haliç\'i çaprazlama geçen kısa sefer. Renkli evler pencereden el sallar.'),
        'vapur11': (358, 359, ['Balat', 'Hasköy'], 'Haliç Hattı: Balat–Hasköy', 'Balat\'ın fotoğrafçılarını Hasköy\'ün müzelerine taşıyan sakin bacak.'),
        'vapur12': (359, 360, ['Hasköy', 'Ayvansaray'], 'Haliç Hattı: Hasköy–Ayvansaray', 'Hattın son bacağı: surların dibinde oltacılar, çay ocağı, sabırlı kaptan.'),
    },
    # v176 gerçek ölçekli yarımada: Atatürk Köprüsü'nün batısındaki Haliç havzası (Kasımpaşa ve Balat aynı gövdede;
    # Yemiş iki köprü arasındaki havzada tek kaldığı için hattı yok).
    'yarimada': {
        'y_vapur1': (5357, 5358, ['Kasımpaşa', 'Balat'], 'Haliç Hattı: Kasımpaşa–Balat', 'Tersane duvarından Balat\'ın renkli evlerine: Haliç\'i çaprazlama geçen kısa sefer.'),
    },
}
Vd = {v['id']: v for v in V}
PIER_USE = {}
PIER_REACH = 34.5                                    # m: 17 m yarım vapur + 15.7 m iskele + pay
HALIC = ('vapur9', 'vapur10', 'vapur11', 'vapur12', 'y_vapur1')    # v78: Haliç hattı bacakları (güverte anları ayrı)
sz = ndimage.sum(np.ones_like(water), lab, range(1, n + 1))
BIG = [i + 1 for i, s in enumerate(sz) if s > 3000]


def apos(a):
    return vpos(Vd[a]) if isinstance(a, int) else (float(a[0]), float(a[1]))


img = np.zeros((H, W, 3), np.uint8) + 170
img[water] = (40, 90, 160)
img[T == BRIDGE] = (230, 200, 60)
pv = Image.fromarray(img).resize((W * 2, H * 2), Image.NEAREST)
dr = ImageDraw.Draw(pv)
changed = 0
byid = {r['id']: r for r in R}
for rid, cfg in LINES.get(REGION, {}).items():
    if rid not in byid:
        tmpl = next((r for r in R if r['k'] == 'vapur'), None)
        if tmpl is None:                              # v176: bölgede henüz vapur hattı yok (yarımada)
            tmpl = {'id': rid, 'n': cfg[2][0] + '–' + cfg[2][1], 'k': 'vapur', 'c': '#3ac0ff', 'w': 3, 'pts': [], 'd': '',
                    'dash': True, 'lbl': None, 'kurp': True}
        nr = dict(tmpl)
        nr['id'] = rid
        R.append(nr)
        byid[rid] = nr
    r = byid[rid]
    if len(cfg) > 3:
        r['n'] = cfg[3]
        r['d'] = cfg[4]
    pa, pb = apos(cfg[0]), apos(cfg[1])
    best = None
    for c in BIG:
        e0, l0 = dock(pa, c)
        e1, l1 = dock(pb, c)
        if e0 is None or e1 is None:
            continue
        cost = math.hypot(l0[0] - pa[0], l0[1] - pa[1]) + math.hypot(l1[0] - pb[0], l1[1] - pb[1])
        if math.hypot(e0[0] - e1[0], e0[1] - e1[1]) < 30:
            continue                                  # iki uç aynı yere düştü: bu gövdede hat olmaz
        if best is None or cost < best[0]:
            best = (cost, e0, l0, e1, l1)
    _, e0, l0, e1, l1 = best
    # v78: kıyıya kazıklı iskele kurulan mekânda ("pier": kök m, yön; tools/iskele_yerlestir.py) vapur iskelenin
    # ucuna, eksenine hizalı yanaşır: merkez kökten PIER_REACH m açıkta, pruva dubaya değer; iniş mekân noktası.
    exact = [None, None]
    for k, a in enumerate((cfg[0], cfg[1])):
        if isinstance(a, int) and 'pier' in Vd[a]:
            rx, rz, yaw = Vd[a]['pier']
            ex, ez = (rx + math.sin(yaw) * PIER_REACH) / 6.0, (rz + math.cos(yaw) * PIER_REACH) / 6.0
            if PIER_USE.get(a, 0) > 0:
                # iskelenin ikinci hattı: dubanın yanına, eksene paralel 10 m yana kayık ikinci yanaşma yeri
                cands = []
                for sg in (-1.0, 1.0):
                    qx, qz = ex + sg * math.cos(yaw) * 10.0 / 6.0, ez - sg * math.sin(yaw) * 10.0 / 6.0
                    cands.append((dw[int(qz), int(qx)], qx, qz))
                _, ex, ez = max(cands)
            PIER_USE[a] = PIER_USE.get(a, 0) + 1
            exact[k] = [round(ex, 2), round(ez, 2)]
            ei = (int(ex), int(ez))
            li = (int(apos(a)[0]), int(apos(a)[1]))
            if k == 0:
                e0, l0 = ei, li
            else:
                e1, l1 = ei, li
    USED.append(e0)
    USED.append(e1)
    a0 = approach(e0, l0)
    a1 = approach(e1, l1)
    path = astar(a0, a1)
    if path is None:
        print(rid, 'YOL BULUNAMADI')
        continue
    sp = simplify(path)
    pts = [[e0[0] + 0.5, e0[1] + 0.5]] + [[q[0] + 0.5, q[1] + 0.5] for q in sp] + [[e1[0] + 0.5, e1[1] + 0.5]]
    dd = []
    for q in pts:
        if not dd or dd[-1] != q:
            dd.append(q)
    if exact[0]:
        dd[0] = exact[0]
    if exact[1]:
        dd[-1] = exact[1]
    L = sum(math.hypot(dd[i + 1][0] - dd[i][0], dd[i + 1][1] - dd[i][1]) for i in range(len(dd) - 1))
    r['pts'] = dd
    r['uc'] = [cfg[0] if isinstance(cfg[0], int) else -1, cfg[1] if isinstance(cfg[1], int) else -1]
    r['uc_ad'] = cfg[2]
    r['inis'] = [[l0[0] + 0.5, l0[1] + 0.5], [l1[0] + 0.5, l1[1] + 0.5]]
    if rid in HALIC:
        r['halic'] = True
    print('%s %s: %d nokta, %.0f karo (%.1f km), iskele yürüyüşü %.0f karo' % (rid, r['n'], len(dd), L, L * 6 / 1000, best[0]))
    changed += 1
    dr.line([(q[0] * 2, q[1] * 2) for q in dd], fill=(255, 0, 255), width=3)
    for e, l in ((e0, l0), (e1, l1)):
        dr.ellipse([e[0] * 2 - 4, e[1] * 2 - 4, e[0] * 2 + 4, e[1] * 2 + 4], fill=(255, 255, 255))
        dr.ellipse([l[0] * 2 - 4, l[1] * 2 - 4, l[0] * 2 + 4, l[1] * 2 + 4], fill=(255, 0, 0))
    for a in (pa, pb):
        dr.rectangle([a[0] * 2 - 4, a[1] * 2 - 4, a[0] * 2 + 4, a[1] * 2 + 4], fill=(0, 0, 0))
pv.save('/tmp/vapur_rota_%s.png' % REGION)
if WRITE and changed:
    ind = 1 if open(REG['routes'], encoding='utf-8').read().split('\n')[1].startswith(' ') else 0   # dosyanın kendi girintisi
    with open(REG['routes'], 'w', encoding='utf-8') as f:
        f.write(json.dumps(R, ensure_ascii=False, indent=ind))
    print('yazıldı:', REG['routes'])

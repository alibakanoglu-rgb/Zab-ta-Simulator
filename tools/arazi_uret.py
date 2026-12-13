# v56 H6b arazi: bölge yükseklik haritası üretir (deterministik).
# Kullanım (proje kökünden): python3 tools/arazi_uret.py [bölge]   (varsayılan: istanbul)
# Çıktı: <bölge dizini>/height.png  — RGB8, 1 piksel = 1 karo (6 m), karo merkezindeki yükseklik:
#   R*256 + G = santimetre (0-655 m),  B = merdiven: 0 yok, 1 x ekseni boyunca, 2 z (y) ekseni boyunca.
# Kurallar: su, iskele, köprü, kum ve suya 3 karo yakın kıyı bandı 0 m (rıhtımlar düz kalsın);
# eğim en fazla MAX_GRADE (araba ve yaya için okunur yokuş); simge yapıların çevresi düzlenir (teras).
import json, sys
import numpy as np
from PIL import Image
from scipy import ndimage

REGION = sys.argv[1] if len(sys.argv) > 1 else 'istanbul'
REGS = json.load(open('data/regions.json'))
if REGION == 'istanbul':
	raise SystemExit("v441: oyundaki 'istanbul' gerçek haritayı açar; onu 'istanbul_gercek' ile üret. Eski şematik harita arşivdir, yeniden üretme.")
RDIR = REGS[REGION]['dir'].replace('res://', '')
MAX_GRADE = 0.11            # 11 % (karo başına 0.66 m)
STAIR_GRADE = 0.085         # yaya sokağında bu eğimin üstü merdivenli sokak olur
TILE = 6.0

a = np.array(Image.open(RDIR + '/tiles.png').convert('RGB'))
T = a[:, :, 0].astype(np.int32)
H, W = T.shape
WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)

# 1) tepe kontrol noktaları: (x, y karo, tepe m, yarıçap karo). Semt tablosunun dikdörtgenlerinden.
HILLS = {
	'istanbul': [
		# Beyoğlu sırtı: İstiklal ve Taksim sırtta, Cihangir Kabataş'a dik iner, Galata yamacı Karaköy'e
		(765, 245, 40, 70), (845, 128, 44, 80), (900, 228, 34, 45), (795, 183, 30, 45),
		(700, 225, 14, 40), (745, 318, 20, 30), (1050, 150, 20, 60),
		# tarihi yarımada: yedi tepe
		(500, 372, 36, 45), (495, 462, 38, 50), (722, 537, 30, 45), (362, 488, 16, 45),
		(272, 460, 34, 50), (270, 350, 46, 55), (372, 338, 24, 35), (540, 540, 10, 40),
		(265, 548, 14, 40), (655, 435, 6, 30), (725, 470, 12, 30), (185, 340, 32, 60),
		# Anadolu yakası
		# v113 Şişli sırtı: Mecidiyeköy ve Esentepe yaylası (kuzey kenara doğru iner, harita kenarı 0 m)
		(985, 52, 30, 34), (1085, 58, 32, 34),
		(1225, 242, 32, 60), (1150, 300, 12, 30), (1157, 392, 10, 45), (1240, 327, 18, 40),
		(1285, 472, 14, 50), (1177, 485, 20, 35), (1212, 602, 6, 35),
	],
	# Bodrum: beyaz evler amfi tiyatro gibi koylara iner; Yel Değirmenleri sırtı iki koyu ayırır; kale alçak burunda
	'bodrum': [
		(190, 270, 52, 32), (300, 140, 46, 70), (450, 150, 42, 70), (560, 170, 36, 60),
		(100, 205, 34, 50), (335, 322, 10, 14), (360, 228, 12, 26), (262, 240, 14, 30),
		(450, 240, 16, 30),
	],
	# Antalya: şehir falez üstünde düzlük, kuzeye (Kepez, otogar) hafif yükselir; Kaleiçi limana basamaklanır.
	# Not: gerçek falez dik yardır; burada en fazla %11 eğimle iner (dik duvar ayrı iş: H6c).
	'antalya': [
		(300, 240, 28, 60), (420, 200, 30, 70), (520, 220, 28, 60), (380, 130, 38, 80),
		(500, 150, 36, 80), (625, 245, 22, 60), (150, 285, 6, 60), (422, 282, 12, 22),
	],
	# Adana: Çukurova düz; Tepebağ bir höyüktür (çevresinden ~10 m yüksek), baraj kıyısı hafif yamaç.
	'adana': [
		(390, 320, 14, 12), (225, 80, 10, 40), (300, 200, 4, 120),
	],
}
# v174 gerçek ölçekli Tarihi Yarımada: yedi tepe + vadiler gerçek enlem/boylamla (yaklaşık rakımlar, m).
# Karo dönüşümü tools/osm_bolge.py ile aynı (LAT1/LON0 köşe, 6 m karo). (enlem, boylam, m, yarıçap m)
YARIMADA_LL = [
	# yedi tepe
	(41.0095, 28.9800, 40, 330),    # 1. Sarayburnu–Ayasofya–Sultanahmet
	(41.0085, 28.9712, 48, 280),    # 2. Çemberlitaş
	(41.0130, 28.9640, 60, 420),    # 3. Beyazıt–Süleymaniye
	(41.0195, 28.9495, 66, 420),    # 4. Fatih Camii
	(41.0275, 28.9495, 62, 330),    # 5. Yavuz Selim (Çukurbostan)
	(41.0300, 28.9335, 76, 480),    # 6. Edirnekapı–Mihrimah
	(41.0060, 28.9360, 60, 560),    # 7. Cerrahpaşa–Kocamustafapaşa (Kserolofos)
	(41.0215, 28.9400, 64, 300),    # Karagümrük sırtı (4.–6. tepe arası yayla)
	# vadiler: Bayrampaşa deresi (Lykos) Topkapı'dan Vatan Caddesi boyunca Aksaray–Yenikapı'ya iner
	(41.0160, 28.9300, 30, 230), (41.0128, 28.9400, 22, 230), (41.0092, 28.9478, 13, 220), (41.0055, 28.9520, 6, 220),
	# Atatürk Bulvarı vadisi (3. ve 4. tepe arası, Bozdoğan Kemeri bunu aşar) → Unkapanı
	(41.0165, 28.9560, 26, 170), (41.0205, 28.9580, 14, 170), (41.0235, 28.9600, 5, 200),
	# Haliç yamaçları: Fener–Balat sahil düzlüğü, Cibali
	(41.0300, 28.9480, 14, 160), (41.0260, 28.9560, 10, 160),
	# Galata–Beyoğlu: kule tepesi, Şişhane, Cihangir sırtı; Kasımpaşa vadisi
	(41.0256, 28.9741, 38, 150), (41.0285, 28.9735, 54, 200), (41.0318, 28.9830, 58, 220),
	(41.0340, 28.9775, 60, 260), (41.0330, 28.9660, 6, 260),
]
# v441 gerçek ölçekli İstanbul: yarımada tepeleri + Beyoğlu/Şişli sırtı, Beşiktaş vadisi, Üsküdar ve Kadıköy (yaklaşık rakım)
GERCEK_EK_LL = [
	(41.0369, 28.9851, 75, 380), (41.0450, 28.9870, 95, 500), (41.0560, 28.9880, 110, 600), (41.0660, 28.9950, 120, 650),
	(41.0700, 29.0100, 115, 500), (41.0490, 29.0120, 80, 380), (41.0430, 29.0040, 6, 220), (41.0400, 28.9950, 25, 250),
	(41.0390, 28.9700, 50, 350), (41.0450, 28.9600, 45, 450), (41.0400, 28.9530, 10, 250),
	(41.0230, 29.0300, 70, 450), (41.0300, 29.0400, 85, 500), (41.0130, 29.0280, 55, 450), (41.0020, 29.0350, 40, 450),
	(40.9900, 29.0330, 4, 260), (40.9930, 29.0420, 25, 350), (40.9810, 29.0270, 22, 220), (40.9720, 29.0400, 12, 300),
]
if REGION == 'istanbul_gercek':
	sys.path.insert(0, 'tools/harita')
	import proj as _proj                    # tek dönüşüm (tools/harita/proj.py)
	_IZ = _proj.Izgara()
	HILLS['istanbul_gercek'] = [_IZ.karo(lo, la) + (hp, r / 6.0) for (la, lo, hp, r) in YARIMADA_LL + GERCEK_EK_LL]
if REGION == 'yarimada':
	import math as _m
	_KX = 111320.0 * _m.cos(_m.radians((40.995 + 41.036) / 2)) / 6.0
	_KY = 110950.0 / 6.0
	HILLS['yarimada'] = [((lo - 28.918) * _KX, (41.036 - la) * _KY, hp, r / 6.0) for (la, lo, hp, r) in YARIMADA_LL]
# v61 H6c falez: bu kıyı kesiminde kara suya dik yarla iner (kıyı bandı 0 m'ye çekilmez).
# x0..x1 karo aralığı, (hx, hy, hr) limanın çevresi falez değil (Kaleiçi limana basamaklanır), top = yar yüksekliği (m).
# Çıktıda: falezin dibindeki ilk su karoları (water1) yar tepesinin yüksekliğini taşır; 3D (kaide3d.cliff) bunu
# görünce o su karosunun kara tarafına dik kaya yüzü çizer, kara karosu da kenarına kadar düz kalır.
CLIFF = {
	'antalya': {'x0': 272, 'x1': 540, 'hx': 422, 'hy': 291, 'hr': 24, 'top': 32.0},
}.get(REGION)
BASE = {'istanbul': 22.0, 'yarimada': 24.0, 'istanbul_gercek': 24.0, 'bodrum': 30.0, 'antalya': 28.0, 'adana': 4.0}.get(REGION, 12.0)   # kontrol noktası olmayan kara
NOISE_M = {'adana': 1.2, 'bodrum': 6.0, 'yarimada': 3.0, 'istanbul_gercek': 3.0}.get(REGION, 4.0)

yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
num = np.full((H, W), BASE * 0.15, np.float32)
den = np.full((H, W), 0.15, np.float32)
for (hx, hy, hp, hr) in HILLS.get(REGION, []):
	w = np.exp(-((xx - hx) ** 2 + (yy - hy) ** 2) / (2.0 * hr * hr)).astype(np.float32)
	num += w * hp
	den += w
h = num / den
# alçak frekanslı tepecik gürültüsü (±4 m), deterministik
rng = np.random.default_rng(56)
noise = ndimage.gaussian_filter(rng.standard_normal((H, W)).astype(np.float32), 22.0 if W > 1000 else 14.0)
noise = noise / (np.abs(noise).max() + 1e-6) * NOISE_M
h = np.maximum(h + noise, 0.0)
h_raw = h.copy()
# kıyıdan içeri yavaş yükselsin: suya uzaklıkla (karo) yumuşak çarpan
dist = ndimage.distance_transform_edt(T != WATER).astype(np.float32)
f = np.clip((dist - 3.0) / 55.0, 0.0, 1.0)
h = h * (f * f * (3.0 - 2.0 * f))

# 2) sabit sıfırlar: su, iskele, köprü, kum + suya 3 karo yakın kıyı bandı
water = T == WATER
EIGHT = np.ones((3, 3), bool)
cliff_land = np.zeros((H, W), bool)
water1 = np.zeros((H, W), bool)
fix = np.zeros((H, W), bool)
ciy = cix = None
if CLIFF:
	c = CLIFF
	land0 = ~water
	coast = land0 & ndimage.binary_dilation(water, structure=EIGHT)
	dh = np.sqrt((xx - c['hx']) ** 2 + (yy - c['hy']) ** 2)
	tz = np.minimum(np.minimum(xx - c['x0'], c['x1'] - xx), dh - c['hr']) / 14.0
	tz = np.clip(tz, 0.0, 1.0)
	tz = tz * tz * (3.0 - 2.0 * tz)
	top = c['top'] * tz
	soft = np.isin(T, [SAND, BRIDGE])                 # rıhtım (QUAY) yar tepesinde gezinti yolu olur
	cliff_land = coast & ~soft & (top > 4.0) & ~ndimage.binary_dilation(soft, structure=EIGHT, iterations=2)
	other = coast & ~cliff_land
	water1 = water & ndimage.binary_dilation(cliff_land, structure=EIGHT) & ~ndimage.binary_dilation(other, structure=EIGHT)
	# yar tepesine kadar şehir düzlüğü: kıyı çarpanı burada uygulanmaz
	dcl = ndimage.distance_transform_edt(~cliff_land).astype(np.float32)
	wz = np.clip(1.0 - dcl / 60.0, 0.0, 1.0) * tz
	wz = wz * wz * (3.0 - 2.0 * wz)
	h = h * (1.0 - wz) + np.maximum(h_raw, top - 0.5 * dcl) * wz      # yar kenarından içeri hafif iner (%8)
	_, (ciy, cix) = ndimage.distance_transform_edt(~cliff_land, return_indices=True)
	fix = water1
	h[fix] = h[ciy, cix][fix]
cliffreg = ndimage.binary_dilation(cliff_land, structure=EIGHT, iterations=4) & ~water
pin0 = (water & ~water1) | (T == QUAY) | (T == BRIDGE) | (T == SAND)
pin0 |= ndimage.binary_dilation(water & ~water1, iterations=3) & ~cliffreg & ~water1
# harita kenarı da 0: dışarıdaki sonsuz deniz düzlemiyle arada boşluk kalmasın
pin0[:4, :] = True
pin0[-4:, :] = True
pin0[:, :4] = True
pin0[:, -4:] = True
pin0 &= ~(fix | cliff_land)                   # v61 falez: yar tepesi ve dibi sıfıra çekilmez
h[pin0] = 0.0

# vapur iskeleleri deniz seviyesinde: çevreleri de 0 (iskele binası kıyıda havada kalmasın)
yy0, xx0 = np.mgrid[0:H, 0:W]
for v in json.load(open(RDIR + '/venues.json')):
	if 'İskele' in v['n']:
		cx = v['x'] / 100.0 * W
		cy = v['y'] / 100.0 * H
		if REGION in ('yarimada', 'istanbul_gercek') and dist[min(H - 1, int(cy)), min(W - 1, int(cx))] > 10:
			continue                          # v174: kıyıdan içeri taşınmış iskele mekânı (Balat, Kasımpaşa) krater açmasın
		pin0 |= (xx0 - cx) ** 2 + (yy0 - cy) ** 2 <= 7.0 ** 2
h[pin0] = 0.0

# 3) eğim sınırı: h <= komşu + adım (aşağıdan yukarı, sıfırlardan yayılır)
step = MAX_GRADE * TILE
def limit(h):
	for _ in range(400):
		m = ndimage.minimum_filter(h, size=3, mode='nearest')
		nh = np.minimum(h, m + step)
		nh[pin0] = 0.0
		if CLIFF:
			nh[fix] = nh[ciy, cix][fix]      # v61 falez: yarın dibindeki su karosu yar tepesini taşır
		if np.abs(nh - h).max() < 1e-3:
			return nh
		h = nh
	return h
h = limit(h)

# 4) simge yapıların çevresi düz teras (yumuşak geçiş)
venues = json.load(open(RDIR + '/venues.json'))
KEYS = ('Camii', 'Ayasofya', 'Kulesi', 'Sarayı', 'Garı', 'Kalesi', 'Anıtı', 'Hadrian', 'Yel Değirmen', 'Minare')
flat_w = np.zeros((H, W), np.float32)
flat_v = np.zeros((H, W), np.float32)
for v in venues:
	n = v['n']
	if not any(k in n for k in KEYS):
		continue
	cx = v['x'] / 100.0 * W
	cy = v['y'] / 100.0 * H
	r = 9.0 if int(v['t']) == 1 else 5.0
	d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
	core = d <= r
	if not core.any():
		continue
	val = float(h[core].mean())
	wgt = np.clip(1.0 - (d - r) / 7.0, 0.0, 1.0)
	wgt = wgt * wgt * (3 - 2 * wgt)
	upd = wgt > flat_w
	flat_v[upd] = val
	flat_w[upd] = wgt[upd]
h = h * (1.0 - flat_w) + flat_v * flat_w

# 5) hafif yumuşatma, sonra kıyı sıfırlarını ve eğim sınırını yeniden uygula
h = ndimage.gaussian_filter(h, 1.2)
h[pin0] = 0.0
if CLIFF:
	h[fix] = h[ciy, cix][fix]
h = limit(h)

# 6) merdivenli sokaklar: yaya sokağı (STREET), araç yoluna değmiyor, ekseni boyunca eğim yüksek
B = np.zeros((H, W), np.uint8)
road_near = ndimage.binary_dilation((T == ROAD) | (T == RAIL) | (T == BRIDGE), iterations=1)
st = (T == STREET) & ~road_near
L = np.roll(T, 1, 1) == STREET
R = np.roll(T, -1, 1) == STREET
U = np.roll(T, 1, 0) == STREET
D = np.roll(T, -1, 0) == STREET
gx = np.abs(np.roll(h, -1, 1) - np.roll(h, 1, 1)) / (2 * TILE)
gy = np.abs(np.roll(h, -1, 0) - np.roll(h, 1, 0)) / (2 * TILE)
along_x = st & L & R & ~U & ~D & (gx > STAIR_GRADE)
along_y = st & U & D & ~L & ~R & (gy > STAIR_GRADE)
B[along_x] = 1
B[along_y] = 2
# tek karoluk merdiven parçaları anlamsız: en az 2 karo ardışık olsun
lone_x = along_x & ~np.roll(along_x, 1, 1) & ~np.roll(along_x, -1, 1)
lone_y = along_y & ~np.roll(along_y, 1, 0) & ~np.roll(along_y, -1, 0)
B[lone_x | lone_y] = 0
# harita kenarındaki yapay iniş (kenar 0 m) merdivenle süslenmesin
B[:25, :] = 0
B[-25:, :] = 0
B[:, :25] = 0
B[:, -25:] = 0

# 7) seyir terasları (v58): suya bakan yüksek yaya noktaları → <bölge>/seyir.json
semt = json.load(open('data/semtler.json')).get(REGION, {})
def semt_ad(x, y):
	for k, v in semt.items():
		r = v.get('rect')
		if r and r[0] <= x < r[2] and r[1] <= y < r[3]:
			return v.get('ad', k)
	return ''
dw, (iy, ix) = ndimage.distance_transform_edt(T != WATER, return_indices=True)
cand = np.isin(T, [STREET, PLAZA, PARK]) & ~road_near & (dw <= 70) & (dw >= 8) & (B == 0)
cand[:30, :] = False
cand[-30:, :] = False
cand[:, :30] = False
cand[:, -30:] = False
cand &= h >= max(6.0, 0.4 * float(h.max()))
in_semt = np.zeros((H, W), bool)
for v in semt.values():
	r = v.get('rect')
	if r:
		in_semt[r[1]:r[3], r[0]:r[2]] = True
score = np.where(cand, h - 0.2 * dw + np.where(in_semt, 10.0, 0.0), -1e9)
picks = []
order = np.argsort(score, axis=None)[::-1]
for flat in order[:20000]:
	y0, x0 = divmod(int(flat), W)
	if score[y0, x0] < -1e8 or len(picks) >= 8:   # v113: 7→8 (Mecidiyeköy eklenince İstiklal terası düşmesin)
		break
	if any((x0 - px) ** 2 + (y0 - py) ** 2 < 70 ** 2 for (px, py, _, _) in picks):
		continue
	dx = float(ix[y0, x0] - x0)
	dy = float(iy[y0, x0] - y0)
	n = max(1e-6, (dx * dx + dy * dy) ** 0.5)
	picks.append((x0, y0, round(dx / n, 3), round(dy / n, 3)))
seyir = [{'x': int(px), 'y': int(py), 'dir': [fx, fy], 'h': round(float(h[py, px]), 1), 'semt': semt_ad(px, py)} for (px, py, fx, fy) in picks]
if REGION in ('yarimada', 'istanbul_gercek'):
	# v174: yarımadanın seyir noktaları osm_bolge.py'de elle seçildi (Pierre Loti yok, Süleymaniye, Sarayburnu...); yalnız yükseklik güncellenir
	seyir = json.load(open(RDIR + '/seyir.json'))
	for s_ in seyir:
		s_['h'] = round(float(h[min(H - 1, int(s_['y'])), min(W - 1, int(s_['x']))]), 1)
json.dump(seyir, open(RDIR + '/seyir.json', 'w'), ensure_ascii=False, indent=1)
print('seyir terası', len(seyir), [s_['semt'] for s_ in seyir])

cm = np.clip(np.round(h * 100.0), 0, 65535).astype(np.int32)
out = np.zeros((H, W, 3), np.uint8)
out[:, :, 0] = (cm >> 8).astype(np.uint8)
out[:, :, 1] = (cm & 255).astype(np.uint8)
out[:, :, 2] = B
Image.fromarray(out, 'RGB').save(RDIR + '/height.png', optimize=True)

land = ~water
g = np.maximum(np.abs(np.diff(h, axis=1))[:-1, :], np.abs(np.diff(h, axis=0))[:, :-1]) / TILE
print('bölge', REGION, 'boyut', W, H)
print('en yüksek %.1f m, kara ortalaması %.1f m' % (h.max(), h[land].mean()))
print('en dik eğim %%%.1f (sınır %%%.0f)' % (g.max() * 100, MAX_GRADE * 100))
print('merdivenli karo', int((B > 0).sum()))

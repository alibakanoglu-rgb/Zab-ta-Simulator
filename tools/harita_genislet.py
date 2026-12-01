# v113 H-tipi harita genişletme aracı.
# Kullanım (proje kökünden): python3 tools/harita_genislet.py <ad> [--yaz]
#   <ad>: aşağıdaki GENISLET tablosundaki kayıt (ör. "sisli").
#   --yaz olmadan yalnız rapor verir.
# Ne yapar:
#   1) tilegen.py'yi geçici klasöre çalıştırır (zones.json, venues.json, routes.json'daki yeni kayıtlarla).
#   2) Yalnız kaydın dikdörtgeni içindeki karoları data/tiles.png'ye aktarır; dışarıdaki karolar AYNEN kalır
#      (depodaki tiles.png'de tilegen'in üretmediği elle/araçla yapılmış farklar var: v66 iskele, v104 ray koridoru).
#   3) mapview.png'yi aynı karolarda yeni önizlemeyle yamar.
#   4) --yaz ile arazi_uret.py'yi çalıştırır (height.png + seyir.json) ve dikdörtgen dışındaki yükseklik farkını raporlar.
# Yeni semt eklerken sıra: tools/zones.json + data/semtler.json (rect, stil), data/venues.json (mekânlar),
#   data/routes.json (ana yollar, sona ekle — araç sırası dizi sırasına bağlı), arazi_uret.py HILLS (tepe), sonra bu araç.
# Dikkat: dikdörtgen haritanın üst/alt kenarına 8 karodan fazla yaklaşmasın (arazi kenarda 0 m'ye iner, sonsuz deniz).
import json, os, subprocess, sys, tempfile
import numpy as np
from PIL import Image

GENISLET = {
	# v113: Şişli — Mecidiyeköy, Zincirlikuyu-Esentepe, Halaskargazi (Taksim'den kuzeye). Kuzey kenar 8 karo kilitli kalır.
	'sisli': [880, 8, 1175, 125],
}
# Dikdörtgen dışına taşan yeni yolların koridoru da aktarılır (yalnız yol/köprü karoları ve 1 karo kenarı).
YOLLAR = {
	'sisli': ['yol11', 'yol12', 'yol13'],
}
WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
AD = ['su', 'sokak', 'meydan', 'bina', 'park', 'yol', 'ray', 'köprü', 'rıhtım', 'kilitli', 'stant', 'simge', 'saha', 'kum']

if len(sys.argv) < 2 or sys.argv[1] not in GENISLET:
	print('kullanım: python3 tools/harita_genislet.py <%s> [--yaz]' % '|'.join(GENISLET))
	sys.exit(1)
x0, y0, x1, y1 = GENISLET[sys.argv[1]]
yaz = '--yaz' in sys.argv

tmp = tempfile.mkdtemp(prefix='harita_')
reg = json.load(open('tools/regions/istanbul.json'))
reg['out'] = tmp
rj = os.path.join(tmp, 'bolge.json')
json.dump(reg, open(rj, 'w'))
r = subprocess.run([sys.executable, 'tools/tilegen.py', rj], capture_output=True, text=True)
print(r.stdout.strip())
assert r.returncode == 0, r.stderr

old = np.array(Image.open('data/tiles.png').convert('RGB'))
new = np.array(Image.open(os.path.join(tmp, 'tiles.png')).convert('RGB'))
assert old.shape == new.shape, 'harita boyu değişti: %s → %s' % (old.shape, new.shape)
H, W = old.shape[:2]
inr = np.zeros((H, W), bool)
inr[y0:y1, x0:x1] = True
from PIL import ImageDraw
cor = Image.new('L', (W, H))
dc = ImageDraw.Draw(cor)
for rt in json.load(open('data/routes.json')):
	if rt['id'] in YOLLAR.get(sys.argv[1], []):
		dc.line([tuple(q) for q in rt['pts']], fill=255, width=5, joint='curve')
cor = np.array(cor) > 0
nt = new[:, :, 0]
cor &= np.isin(nt, [ROAD, BRIDGE]) | (np.isin(nt, [STREET, PLAZA]) & ~np.isin(old[:, :, 0], [LOCKED, WATER]))
print('dikdörtgen dışı yol koridoru:', int((cor & ~inr).sum()), 'karo')
inr |= cor
diff = (old != new).any(2)
print('dikdörtgen içi değişen karo:', int((diff & inr).sum()), ' dışı (yok sayılır):', int((diff & ~inr).sum()))
To, Tn = old[:, :, 0], new[:, :, 0]
for k in range(14):
	a, b = int(((To == k) & inr).sum()), int(((Tn == k) & inr).sum())
	if a != b:
		print('  %-8s %6d → %6d' % (AD[k], a, b))
# yeni yürünebilir alan eski şehre bağlı mı (tilegen'in büyük bileşen kuralı zaten küçük cepleri bina yapar)
for v in json.load(open('data/venues.json')):
	vx, vy = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
	if inr[vy, vx] and Tn[vy, vx] in (BUILD, LOCKED, WATER):
		print('UYARI mekân yürünmez karoda:', v['id'], v['n'], AD[Tn[vy, vx]])

if not yaz:
	print('rapor bitti (yazmak için --yaz)')
	sys.exit(0)

out = old.copy()
out[inr] = new[inr]
Image.fromarray(out, 'RGB').save('data/tiles.png', optimize=True)
mv = np.array(Image.open('data/mapview.png').convert('RGB'))
mvn = np.array(Image.open(os.path.join(tmp, 'mapview.png')).convert('RGB'))
big = np.repeat(np.repeat(inr, 2, 0), 2, 1)
mv[big] = mvn[big]
Image.fromarray(mv).save('data/mapview.png', optimize=True)

h0 = np.array(Image.open('data/height.png').convert('RGB')).astype(np.int32)
r = subprocess.run([sys.executable, 'tools/arazi_uret.py'], capture_output=True, text=True)
print(r.stdout.strip())
assert r.returncode == 0, r.stderr
h1 = np.array(Image.open('data/height.png').convert('RGB')).astype(np.int32)
cm0 = h0[:, :, 0] * 256 + h0[:, :, 1]
cm1 = h1[:, :, 0] * 256 + h1[:, :, 1]
dh = np.abs(cm1 - cm0)
print('yükseklik: dikdörtgen dışı en büyük fark %.2f m (%d karo > 0.5 m), içi en yüksek %.1f m'
	% (dh[~inr].max() / 100.0, int((dh[~inr] > 50).sum()), cm1[inr].max() / 100.0))
print('yazıldı: tiles.png, mapview.png, height.png, seyir.json')

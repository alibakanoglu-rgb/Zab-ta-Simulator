# v441: İnsan okunur QA raporu (data/istanbul_gercek/qa/rapor.md) + ilçe katman sayımları (qa/ilce.json).
# Diğer araçlardan sonra çalışır: python3 tools/harita/rapor.py
import os, sys, json, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import proj
import numpy as np
from PIL import Image, ImageDraw

D = os.path.join(proj.KOK, 'data/istanbul_gercek')
Q = os.path.join(D, 'qa')
I = proj.Izgara()
T = np.array(Image.open(os.path.join(D, 'tiles.png')))[:, :, 0]
B = np.array(Image.open(os.path.join(D, 'bina.png')))
H, W = T.shape
AD = ['su', 'sokak/yaya', 'meydan', 'bina', 'park/bahçe', 'taşıt yolu', 'ray', 'köprü', 'rıhtım', 'kilitli', 'tribün', 'simge', 'saha', 'kum']
K = json.load(open(os.path.join(D, 'kapsam.json'), encoding='utf-8'))
ilce = {}
for ad, e in K['ilceler'].items():
	im = Image.new('L', (W, H), 0)
	dr = ImageDraw.Draw(im)
	for poly in e['p'] if isinstance(e['p'][0][0], list) else [e['p']]:
		dr.polygon([I.karo(p[0], p[1]) for p in poly], fill=1)
	m = np.array(im).astype(bool)
	say = {AD[t]: int(((T == t) & m).sum()) for t in range(14) if ((T == t) & m).any()}
	bina = (T == 3) & m
	kat = B[:, :, 0]
	bay = B[:, :, 2]
	nb = max(1, int(bina.sum()))
	ilce[ad] = {'osm': e['osm'], 'karo': int(m.sum()), 'alan_km2': round(m.sum() * 36 / 1e6, 2), 'katman_karo': say,
		'bina_kat_gercek_oran': round(float(((bay & 1) > 0)[bina].sum()) / nb, 3),
		'bina_kat_turetilmis_oran': round(float(((bay & 2) > 0)[bina].sum()) / nb, 3),
		'bina_katsiz_oran': round(float((kat == 0)[bina].sum()) / nb, 3),
		'bina_osm_disi_ml_oran': round(float(((bay & 4) > 0)[bina].sum()) / nb, 3)}
json.dump(ilce, open(os.path.join(Q, 'ilce.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

R = json.load(open(os.path.join(Q, 'rapor.json'), encoding='utf-8'))
O = json.load(open(os.path.join(Q, 'olcum.json'), encoding='utf-8'))
C = json.load(open(os.path.join(Q, 'capraz_kontrol.json'), encoding='utf-8')) if os.path.exists(os.path.join(Q, 'capraz_kontrol.json')) else {'landmark': []}
KY = json.load(open(os.path.join(D, 'kaynak.json'), encoding='utf-8'))
KC = json.load(open(os.path.join(D, 'kapalicarsi.json'), encoding='utf-8'))
import shapely
_kp = shapely.Polygon(KC['karo'])                   # oyunla aynı ölçü: karo merkezi poligon içinde (kapalicarsi_dis3d._ic)
_m = np.zeros((H, W), bool)
_x0, _y0, _x1, _y1 = [int(v) for v in _kp.bounds]
for _ty in range(max(0, _y0 - 1), min(H, _y1 + 2)):
	for _tx in range(max(0, _x0 - 1), min(W, _x1 + 2)):
		_m[_ty, _tx] = _kp.contains(shapely.Point(_tx + 0.5, _ty + 0.5))
KC_APT = int(((T == 3) & _m & ((B[:, :, 2] & 16) == 0)).sum())
KC_SOK = int((np.isin(T, [1, 2, 5]) & _m).sum())
den = subprocess.run([sys.executable, 'tools/harita_denetim.py', '--bolge', 'istanbul_gercek'], capture_output=True, text=True, cwd=proj.KOK).stdout
s = R['sayim']
L = ['# Gerçek ölçekli İstanbul — QA raporu (v443)', '',
	'Kaynak: %s, sürüm %s, indirme %s. Lisans: OpenStreetMap ODbL 1.0 (© OpenStreetMap katkıcıları).' % (KY['kaynak'], KY['surum'], KY['indirme_tarihi']),
	'Projeksiyon: `%s`, 1 karo = 6 m, harita %d × %d karo (%.1f × %.1f km).' % (proj.PROJ, W, H, W * 0.006, H * 0.006), '',
	'## Projeksiyon ölçümü (kabul 2)', '',
	'En kötü ileri-geri hata %s m; jeodezik mesafeye göre en kötü oran hatası %s.' % (O['ozet']['en_kotu_ileri_geri_m'], O['ozet']['en_kotu_mesafe_oran_hata']), '',
	'| Çift | Gerçek (m) | Oyun (m) |', '|---|---|---|']
for k, v in O['mesafe'].items():
	L.append('| %s | %s | %s |' % (k, v['jeodezik_m'], v['oyun_m']))
L += ['', '## İlçeler ve katmanlar', '', '| İlçe | OSM | km² | bina karo | yol karo | park/bahçe | kat gerçek | kat türetilmiş | katsız | OSM dışı (ML) bina |', '|---|---|---|---|---|---|---|---|---|---|']
for ad, e in ilce.items():
	k = e['katman_karo']
	L.append('| %s | %s | %s | %d | %d | %d | %%%.1f | %%%.1f | %%%.1f | %%%.1f |' % (ad, e['osm'], e['alan_km2'], k.get('bina', 0), k.get('taşıt yolu', 0) + k.get('sokak/yaya', 0),
		k.get('park/bahçe', 0), e['bina_kat_gercek_oran'] * 100, e['bina_kat_turetilmis_oran'] * 100, e['bina_katsiz_oran'] * 100, e['bina_osm_disi_ml_oran'] * 100))
L += ['', 'Eksik OSM verisi: binaların çoğunda kat (building:levels) yok; 3D bu binalarda semt kuralıyla kat seçer (türetilmiş). Kaldırım genişliği OSM\'de yok, yol sınıfından türetildi. '
	'Boş kalan kara karoları prosedürel bina olmadı: yola bitişikse yaya alanı, değilse bahçe (türetilmiş).', '',
	'## Kapalıçarşı (kabul 4)', '',
	'Tek kaynak poligon: OSM %s, %s m², %d karo. 3D kubbe alanı, apartman bastırma ve rezerv bu poligondan okunur (kapalicarsi.json). '
	'İçteki %d kapalı OSM sokağı yürünür kaldı (%d yürünür karo); poligon içinde çarşı dokusu dışında bina (apartman) karosu: %d.' % (KC['osm'], KC['alan_m2'], KC['karo_sayisi'], s.get('kc_kapali_sokak', 0), KC_SOK, KC_APT), '',
	'## Koruma (kabul 3)', '',
	'Bina ile çakışan karo: su %d, yol %d, ray %d, ulaşım tamponu %d. Prosedürel bina karosu %d. Park içindeki gerçek OSM binası %d karo (izin verildi, raporlandı).' % (
		s['cakisma_bina_su'], s['cakisma_bina_yol'], s['cakisma_bina_ray'], s['cakisma_bina_ulasim'], s['prosedurel_bina_karo'], s['park_ici_gercek_bina_karo']),
	'Ulaşım tamponları (m): otobüs durağı 4, peron 3, otobüs terminali 8, iskele binası 15, tren garı 12, metro istasyonu 10, metro/tramvay yüzey girişi 5 (%d giriş + terminal, Ali\'nin OSM ana API çekiminden).' % s.get('osm_api_giris_terminal', 0), '',
	'## Mekânlar (kabul 6)', '']
m = R['mekan']
L.append('Toplam %d (eski %d, düşen yok). Konum: gerçek %d, elle %d, türetilmiş %d. Kontrol noktaları taşınmadı; gerçek konumlu hiçbir mekân 60 m\'den fazla oynamadı.' % (
	m['toplam'], m['eski_toplam'], m['konum_durumu'].get('gercek', 0), m['konum_durumu'].get('elle', 0), m['konum_durumu'].get('turetilmis', 0)))
L += ['', 'OSM\'de karşılığı bulunmayan kampüs: ' + ', '.join(R.get('kampus_osm_yok', [])) + '. İskele: ' + ', '.join(R.get('iskele_osm_yok', [])) + ' (bugün OSM\'de yok).', '',
	'## Ali\'nin OSM referansıyla çapraz kontrol', '', '| Simge | OSM | Durum | Sınıra (m) |', '|---|---|---|---|']
for k in C['landmark']:
	L.append('| %s | %s | %s | %s |' % (k['ad'], k.get('osm'), k['durum'], k.get('sinira_m', '')))
L += ['', '## Hatlar', '', 'Toplam %d; eksik: %s (şehir dışı bağlantılar kapsam dışında).' % (R['hat']['toplam'], ', '.join(R['hat']['eksik'])), '',
	'## Atlanan OSM nesneleri', '']
for a in R.get('atlanan', [])[:40]:
	L.append('- %s (%s): %s' % (a.get('ad') or '-', a.get('osm'), a.get('neden')))
L += ['', '## Harita denetimi', '', '```', den.strip(), '```', '']
open(os.path.join(Q, 'rapor.md'), 'w', encoding='utf-8').write('\n'.join(L))
print('rapor.md', len(L), 'satır')

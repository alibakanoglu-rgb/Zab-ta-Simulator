#!/usr/bin/env python3
"""v175 K4/K5 otomatik harita denetimi: kullanıcı hatayı bildirmeden önce haritadaki bozuklukları bulur.

Her oturum çalıştırır (yalnız okur, hiçbir dosyayı değiştirmez):
    python3 tools/harita_denetim.py [--bolge istanbul|yarimada|bodrum|antalya|adana|hepsi] [-v] [--duzelt]
--duzelt yalnız H1'i onarır (simge yapı altındaki bina karoları meydan olur, tiles.png yazılır); yarımada için
bunu osm_bolge.py zaten yapar.

Denetimler (H = hata, oyuncunun göreceği bozukluk; U = uyarı, bakılmalı):
  H1 simge–bina çakışması: cami/saray/gar/kule ayak izinin altında BİNA karosu (3D'de iki yapı iç içe)
  H2 mekân karosu: mekân noktası bina/su/kilitli karoda (mekâna yürünemez)
  H3 erişim: mekân, haritanın büyük yürünebilir ağlarına (≥3000 karo; yakalar ayrı sayılır) bağlı değil
  H4 kıyı mantığı: adında İskele/Sahil/Rıhtım/Plaj geçen mekân sudan 12 karodan (72 m) uzak
  H5 kopuk cadde: ana ağa bağlı olmayan CADDE (araç yolu) parçası (trafik orada kapana kısılır)
  U1 park mantığı: adında Park/Bahçe geçen mekânın 8 karo çevresinde park/çim yok
  U2 bina kırıntısı: 1-2 karoluk bina parçası (yol ortasında 6-12 m'lik "kule")
  U3 erişilemez ada: hiçbir kenarı ana yürünebilir ağa değmeyen bina adası
  U4 harita kenarı: simge yapı harita kenarına 12 karodan yakın (yarısı kilitli şeritte kalır)
  U5 mekân noktası bina/su karosunda (yanında ana ağ varsa oyun için sorun değil)
Bilgi: kapalı avlu (ana ağa bağlı olmayan park) karo sayısı, ince (tek karo) bina oranı.
Çıkış satırı: "toplam hata N, uyarı M".
"""
import json
import math
import sys
from pathlib import Path
# v455: camiler.json'da "tur": "kilise" kayıtları cami gibi yerleşir (cami_plan.clear)
import json as _js
KILISE = {k for k, v in _js.load(open(Path(__file__).resolve().parent.parent / 'data' / 'camiler.json', encoding='utf-8')).items() if isinstance(v, dict) and v.get('tur') == 'kilise'}

import numpy as np
from PIL import Image
from scipy import ndimage

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from carpisma_denetim import ayak_izi, karolar  # noqa: E402

KOK = Path(__file__).resolve().parent.parent
WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
WALK = [STREET, PLAZA, PARK, ROAD, RAIL, BRIDGE, QUAY, SAND]
TILE_M = 6.0
KIYI_AD = ("İskele", "Sahil", "Rıhtım", "Plaj")
PARK_AD = ("Park", "Bahçe")


def yukle(bolge):
	regions = json.loads((KOK / "data/regions.json").read_text(encoding="utf-8"))
	cfg = regions[bolge]
	d = KOK / cfg["dir"].replace("res://", "")
	vpath = d / "venues.json" if (d / "venues.json").exists() else KOK / "data/venues.json"
	tpath = d / "tiles.png" if (d / "tiles.png").exists() else KOK / "data/tiles.png"
	venues = json.loads(vpath.read_text(encoding="utf-8"))
	T = np.array(Image.open(tpath).convert("RGB"))[:, :, 0].astype(np.int32)
	return cfg, venues, T


def denetle(bolge, ayrinti, duzelt=False):
	cfg, venues, T = yukle(bolge)
	duzeltilen = []
	H, W = T.shape
	ms = cfg.get("map_size", [W, H])
	print(f"== {cfg.get('ad', bolge)} ({W}x{H} karo, {len(venues)} mekân)")
	hata = {}
	uyari = {}

	def ekle(d, k, metin):
		d.setdefault(k, []).append(metin)

	walk = np.isin(T, WALK)
	lab, n = ndimage.label(walk)
	if n == 0:
		print("  yürünebilir karo yok")
		return 1, 0
	sz = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
	ana = np.isin(lab, [i + 1 for i, s in enumerate(sz) if s >= 3000])     # osm_bolge "good" ile aynı
	su = T == WATER
	su_uz = ndimage.distance_transform_edt(~su)
	park = np.isin(T, [PARK, PITCH])

	def karo(v):
		x = int(min(W - 1, max(0, v["x"] / 100.0 * ms[0])))
		y = int(min(H - 1, max(0, v["y"] / 100.0 * ms[1])))
		return x, y

	for v in venues:
		ad = v["n"]
		x, y = karo(v)
		t = int(T[y, x])
		etiket = f"#{v['id']} {ad}"
		# H1 simge–bina
		iz, _ = ayak_izi(ad, int(v.get("t", 2)))
		if "pier" in v:
			iz = None                 # Haliç iskelesi: köşk suda, yeri iskele_yerlestir.py denetler
		if "Camii" in ad or ad.startswith("Ayasofya") or ad in KILISE:
			iz = None                 # v405: cami ayak izi gerçek ölçüde; altındaki bina karoları oyunda cami_plan.clear ile açılır
		if iz:
			cx = v["x"] / 100.0 * ms[0] * TILE_M
			cz = v["y"] / 100.0 * ms[1] * TILE_M
			nb = 0
			for parca in iz:
				for (kx, ky) in karolar(parca, cx, cz):
					if 0 <= kx < W and 0 <= ky < H and T[ky, kx] == BUILD:
						nb += 1
			if nb > 0:
				ekle(hata, "H1 simge–bina çakışması", f"{etiket}: {nb} bina karosu yapının içinde")
				if duzelt:
					for parca in iz:
						for (kx, ky) in karolar(parca, cx, cz):
							if 0 <= kx < W and 0 <= ky < H and T[ky, kx] == BUILD:
								T[ky, kx] = PLAZA
								duzeltilen.append((kx, ky))
			# U4 kenar
			if v.get("c") == "landmark" and min(x, y, W - 1 - x, H - 1 - y) < 12:
				ekle(uyari, "U4 harita kenarında simge yapı", f"{etiket} ({x},{y})")
		# H2 mekân karosu (simge karosu kendi yapısıdır)
		cami_ = "Camii" in ad or ad.startswith("Ayasofya") or ad in KILISE   # v455 kiliseler de cami_plan ile açılır   # v447: cami noktası oyunda cami_plan.clear ile avluya taşınır
		if t in (BUILD, WATER, LOCKED) and not (t == WATER and v.get("c") == "ulasim") and not (t == BUILD and cami_):
			ekle(uyari, "U5 mekân noktası bina/su karosunda (H3 yoksa yanından erişilir)", f"{etiket}: karo {t} ({x},{y})")
		# H3 erişim: mekânın kendisi ya da 1 karo çevresi ana ağda olmalı
		r = 5 if t == LANDMARK else 1                       # simge karosu: çevresindeki meydan halkası
		y0, y1, x0, x1 = max(0, y - r), min(H, y + r + 1), max(0, x - r), min(W, x + r + 1)
		erisim = bool(ana[y0:y1, x0:x1].any())
		if not erisim and t == PITCH:
			# v441: stat sahası tribünle çevrili; saha parçası tribün tüneli (meydan) üzerinden ana ağa değiyor mu
			sy0, sx0 = max(0, y - 60), max(0, x - 60)
			sl, _ = ndimage.label(T[sy0:y + 61, sx0:x + 61] == PITCH)
			parca = sl == sl[y - sy0, x - sx0]
			erisim = bool((ndimage.binary_dilation(parca) & ana[sy0:y + 61, sx0:x + 61]).any())
		if not erisim and cami_ and t == BUILD:
			erisim = True             # v448: harim oyunda cami_plan.clear ile meydana açılır, nokta avluya taşınır (v456: kıyıdaki camiler de; Godot'ta 6-9 adımda sokağa varıyor)
		if not erisim and v.get("c") == "landmark" and (t == WATER or su_uz[y, x] <= 6):
			ekle(uyari, "U6 suda simge yapı (adacık modeli kendi çizer, tekneyle)", f"{etiket} ({x},{y})")
			erisim = True
		if not erisim:
			ekle(hata, "H3 mekâna ulaşılamıyor", f"{etiket} ({x},{y})")
		# H4 kıyı
		if any(k in ad for k in KIYI_AD) and su.any() and su_uz[y, x] > 12:
			ekle(hata, "H4 kıyı mekânı sudan uzak", f"{etiket}: suya {int(su_uz[y, x] * TILE_M)} m")
		# U1 park
		if any(k in ad for k in PARK_AD) and "Otopark" not in ad and "Çay Bahçesi" not in ad:
			y0, y1, x0, x1 = max(0, y - 8), min(H, y + 9), max(0, x - 8), min(W, x + 9)
			if not park[y0:y1, x0:x1].any():
				ekle(uyari, "U1 parkta yeşil yok", f"{etiket} ({x},{y})")

	# H5 kopuk cadde parçaları
	yol = T == ROAD
	rl, rn = ndimage.label(yol)
	if rn:
		kop = np.unique(rl[yol & ~ana])
		kop = kop[kop > 0]
		rs = ndimage.sum(np.ones_like(rl), rl, kop) if len(kop) else []
		for k, s in zip(kop, rs):
			if s >= 3:
				ys, xs = np.nonzero(rl == k)
				ekle(hata, "H5 kopuk cadde", f"{int(s)} karo, ({int(xs.mean())},{int(ys.mean())})")
	# U2 kırıntı, U3 erişilemez ada
	bina = T == BUILD
	bl, bn = ndimage.label(bina)
	if bn:
		bs = ndimage.sum(np.ones_like(bl), bl, range(1, bn + 1))
		kirinti = int(sum(1 for s in bs if s <= 2))
		if kirinti:
			ekle(uyari, "U2 bina kırıntısı (1-2 karo)", f"{kirinti} parça")
		komsu = ndimage.binary_dilation(ana, iterations=1)
		temas = np.unique(bl[bina & komsu])
		erisilemez = bn - int((temas > 0).sum())
		if erisilemez:
			ekle(uyari, "U3 erişilemez bina adası", f"{erisilemez} ada")
		ince = bina & (((np.roll(walk, 1, 1) & np.roll(walk, -1, 1))) | (np.roll(walk, 1, 0) & np.roll(walk, -1, 0)))
		oran_ince = ince.sum() / max(1, bina.sum())
	else:
		oran_ince = 0.0
	avlu = int((walk & ~ana & (T == PARK)).sum())
	print(f"  bilgi: bina karosu {int(bina.sum())}, tek karo kalınlıkta %{oran_ince * 100:.1f}, kapalı avlu/bahçe karosu {avlu}")

	nh = sum(len(v) for v in hata.values())
	nu = sum(len(v) for v in uyari.values())
	for baslik, d in (("HATA", hata), ("uyarı", uyari)):
		for k, liste in sorted(d.items()):
			print(f"  [{baslik}] {k}: {len(liste)}")
			for m in liste[: (len(liste) if ayrinti else 6)]:
				print(f"      {m}")
			if not ayrinti and len(liste) > 6:
				print(f"      ... (+{len(liste) - 6}, hepsi için -v)")
	print(f"  {bolge}: hata {nh}, uyarı {nu}")
	if duzelt and duzeltilen:
		d = KOK / cfg["dir"].replace("res://", "")
		tp = d / "tiles.png" if (d / "tiles.png").exists() else KOK / "data/tiles.png"
		img = np.array(Image.open(tp).convert("RGB"))
		for (kx, ky) in duzeltilen:
			img[ky, kx, 0] = PLAZA
			img[ky, kx, 1] = 0
		Image.fromarray(img, "RGB").save(tp, optimize=True)
		print(f"  --duzelt: {len(duzeltilen)} bina karosu meydan yapıldı → {tp.relative_to(KOK)} (arazi yeniden üretilmez: yükseklik bina türüne bağlı değil)")
	return nh, nu


def main():
	bolge = "hepsi"
	if "--bolge" in sys.argv:
		bolge = sys.argv[sys.argv.index("--bolge") + 1]
	ayrinti = "-v" in sys.argv
	duzelt = "--duzelt" in sys.argv          # yalnız H1: simge yapı altındaki bina karoları → meydan
	regions = json.loads((KOK / "data/regions.json").read_text(encoding="utf-8"))
	liste = [k for k in regions if not k.startswith("_") and not regions[k].get("_arac")] if bolge == "hepsi" else [bolge]
	th = tu = 0
	for b in liste:
		h, u = denetle(b, ayrinti, duzelt)
		th += h
		tu += u
	print(f"toplam hata {th}, uyarı {tu}")


if __name__ == "__main__":
	main()

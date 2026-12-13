#!/usr/bin/env python3
"""P1 çarpışma denetimi: 3D'de duvar gibi görünen ama 2D mantıkta yürünebilir karoya düşen yapıları raporlar.

Oyunun yürüme çarpışması iki kaynaktan gelir:
  1) karo türü (tiles.png R kanalı; Game.WALKABLE dışındakiler kapalı: BUILD, LOCKED, STAND, LANDMARK...),
  2) "katı" kapsüller (Game.set_solids: refüj, sokak eşyası, gökdelen, v166'dan beri simge yapılar).
city3d binaları karo başına çizildiği için (1) ile birebir örtüşür. Sorun, mekân adından çizilen
simge yapılarda (landmarks.gd: cami, saray, gar, kale, kule, anıt...): bunlar mekân noktasının
çevresine metre ölçüsüyle kurulur, altındaki karo çoğunlukla SOKAK/MEYDAN/PARK'tır.

Kullanım:  python3 tools/carpisma_denetim.py [--bolge istanbul|bodrum|antalya|adana|hepsi] [--ayrinti]
Çıktı: her simge yapı için ayak izi (yaklaşık, dönüşsüz), altındaki yürünebilir karo oranı ve
v166 yapi_carpisma.gd kapsamında olup olmadığı. Son satırda "açık" (kapsanmayan) sayısı.
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

KOK = Path(__file__).resolve().parent.parent
WALKABLE = {1, 2, 4, 5, 6, 7, 8, 13}
ADLAR = {0: "su", 1: "sokak", 2: "meydan", 3: "bina", 4: "park", 5: "cadde", 6: "ray", 7: "köprü",
         8: "rıhtım", 9: "kilitli", 10: "tribün", 11: "simge", 12: "saha", 13: "kum"}
TILE_M = 6.0


_CAMILER = None


def cami_izi(ad: str, tier: int):
	"""cami_plan.gd spec + rects'in Python eşi: harim, son cemaat revakı, avlu kutuları (m), kıble yönüyle döndürülmüş
	merkez + döndürülmüş kutunun eksen hizalı sınırı. Oyundaki küçük konum kaydırması (plan 'off' araması) yok sayılır."""
	global _CAMILER
	if _CAMILER is None:
		_CAMILER = json.loads((KOK / "data/camiler.json").read_text(encoding="utf-8"))
	e = _CAMILER.get(ad, {})
	osm = e.get("osm", [])
	avlu = list(e.get("avlu", []))
	sc = float(e.get("sc", 0.0))
	cati = bool(e.get("cati", False))
	if "w" in e:
		w, d = float(e["w"]), float(e["d"])
	elif len(osm) == 2:
		w, d = float(osm[0]), float(osm[1])
		if d > w * 1.3 and not e.get("avlu_yok", False) and not avlu:
			avlu = [w * 0.95, d - w]
			d = w
		elif not cati and sc <= 0.0:
			sc = 6.0
			d = max(10.0, d - sc)
	else:
		w = 40.0 if tier == 1 else 18.0
		d = w
	if not avlu and sc <= 0.0 and not cati:
		sc = 6.0 if w >= 14.0 else 4.0
	ad_ = float(avlu[1]) if len(avlu) == 2 else 0.0
	z0 = (ad_ + sc) * 0.5 if e.get("merkez", "harim") == "toplam" else 0.0
	kutu = [(0.0, z0, w, d)]
	if sc > 0.0:
		kutu.append((0.0, z0 - d * 0.5 - sc * 0.5, w, sc))
	if len(avlu) == 2:
		kutu.append((0.0, z0 - d * 0.5 - sc - ad_ * 0.5, float(avlu[0]), ad_))
	yaw = math.radians(180.0 - float(e.get("yon", 137.0)))
	c, s_ = math.cos(yaw), math.sin(yaw)
	out = []
	for (x, z, a, b) in kutu:
		out.append(("k", x * c + z * s_, -x * s_ + z * c, abs(a * c) + abs(b * s_), abs(a * s_) + abs(b * c)))
	return out


def ayak_izi(ad: str, tier: int):
	"""landmarks.gd dal sırasıyla aynı: [(tür, dx, dz, a, b)] metre; tür 'k' kutu (a×b), 'd' daire (a=yarıçap).
	Dönüş (cami avlusu yönü) yok sayılır: avlu dört yönden birine düşer, rapor gövdeyi ölçer.
	İkinci değer: yapi_carpisma.gd bunu katı yapar mı."""
	if ad in ("Safir Kulesi", "Büyükdere İkiz Kulesi"):
		return [], True                               # gokdelen3d.gd kendi kapsüllerini kurar
	if "Camii" in ad or ad.startswith("Ayasofya"):
		return cami_izi(ad, tier), True               # v405: data/camiler.json gerçek ölçüsü (cami_plan.gd spec ile aynı)
	if ad == "Kız Kulesi":
		return [("d", 0, 0, 5.0, 0)], True
	if "Galata Kulesi" in ad:
		return [("d", 0, 0, 5.7, 0)], True
	if "Saat Kulesi" in ad:
		return [("k", 0, 0, 6, 6)], True
	if "Sarayı" in ad:
		return [("k", 0, 0, 60, 18)], True
	if "İskelesi" in ad:
		return [("k", 0, 0, 13, 8)], False          # iskele binası: içinden geçilir (vapura biniş)
	if "Yivli Minare" in ad:
		return [("d", 0, 0, 1.8, 0)], True
	if "Hıdırlık" in ad:
		return [("d", 0, 0, 5.4, 0)], True
	if ad.endswith("Garı"):
		return [("k", 0, 0, 46, 14)], True
	if "Kalesi" in ad:
		return [("k", 0, 0, 40, 30)], True
	if "Yel Değirmen" in ad:
		return [("d", -9, 0, 2.6, 0), ("d", 0, 6, 2.6, 0), ("d", 9, 0, 2.6, 0)], True
	if "Cumhuriyet Anıtı" in ad:
		return [("k", 0, 0, 6, 6)], True
	if "Hadrian" in ad:
		return [("k", -5, 0, 3, 3), ("k", 5, 0, 3, 3)], True
	return None, False


def karolar(parca, cx_m, cz_m):
	tur, dx, dz, a, b = parca
	x, z = cx_m + dx, cz_m + dz
	if tur == "k":
		x0, x1, z0, z1 = x - a / 2, x + a / 2, z - b / 2, z + b / 2
	else:
		x0, x1, z0, z1 = x - a, x + a, z - a, z + a
	out = []
	for ty in range(int(math.floor(z0 / TILE_M)), int(math.floor((z1 - 1e-6) / TILE_M)) + 1):
		for tx in range(int(math.floor(x0 / TILE_M)), int(math.floor((x1 - 1e-6) / TILE_M)) + 1):
			if tur == "d":
				# daire: karo merkezi yarıçap + yarım karo içinde mi
				mx, mz = (tx + 0.5) * TILE_M, (ty + 0.5) * TILE_M
				if math.hypot(mx - x, mz - z) > a + TILE_M * 0.5:
					continue
			out.append((tx, ty))
	return out


def denetle(bolge: str, ayrinti: bool) -> int:
	regions = json.loads((KOK / "data/regions.json").read_text(encoding="utf-8"))
	cfg = regions[bolge]
	d = KOK / cfg["dir"].replace("res://", "")
	ms = cfg.get("map_size", [1408, 768])
	vpath = d / "venues.json" if (d / "venues.json").exists() else KOK / "data/venues.json"
	tpath = d / "tiles.png" if (d / "tiles.png").exists() else KOK / "data/tiles.png"
	venues = json.loads(vpath.read_text(encoding="utf-8"))
	T = np.array(Image.open(tpath).convert("RGB"))[:, :, 0]
	h, w = T.shape
	acik = 0
	toplam = 0
	uyari = 0
	print(f"== {cfg.get('ad', bolge)} ({w}x{h} karo, {len(venues)} mekân)")
	for v in venues:
		ad = v["n"]
		iz, kapsam = ayak_izi(ad, int(v.get("t", 2)))
		if not iz:
			continue
		cx = v["x"] / 100.0 * ms[0] * TILE_M
		cz = v["y"] / 100.0 * ms[1] * TILE_M
		say = {}
		n_all = 0
		n_walk = 0
		for parca in iz:
			for (tx, ty) in karolar(parca, cx, cz):
				t = int(T[ty, tx]) if 0 <= tx < w and 0 <= ty < h else 0
				n_all += 1
				say[t] = say.get(t, 0) + 1
				if t in WALKABLE:
					n_walk += 1
		if n_all == 0:
			continue
		toplam += 1
		oran = n_walk / n_all
		if kapsam:
			durum = "katı (v166 yapi_carpisma)"
		elif "İskelesi" in ad:
			durum = "geçilir (bilerek: iskele binası)"
		else:
			durum = "AÇIK"
			if oran > 0.0:
				acik += 1
		if ayrinti or oran > 0.25:
			dag = ", ".join(f"{ADLAR.get(k, k)}:{c}" for k, c in sorted(say.items(), key=lambda e: -e[1]))
			print(f"  #{v['id']:<5} {ad[:34]:<34} yürünebilir %{oran * 100:5.1f}  [{dag}]  → {durum}")
		kotu = sum(c for k, c in say.items() if k in (0, 5, 6, 7, 8))
		if kotu and ("Camii" in ad or ad.startswith("Ayasofya")):
			uyari += 1
			print(f"  ⚠ #{v['id']} {ad}: ayak izinde {kotu} karo su/cadde/ray/köprü/rıhtım (cami_plan.plan kaydırması çözemezse cami yola taşar)")
	print(f"  {toplam} simge yapı tarandı; kapsanmayan açık: {acik}; cami yol/su uyarısı: {uyari}")
	return acik


def main() -> None:
	bolge = "istanbul"
	ayrinti = "--ayrinti" in sys.argv
	if "--bolge" in sys.argv:
		bolge = sys.argv[sys.argv.index("--bolge") + 1]
	regions = json.loads((KOK / "data/regions.json").read_text(encoding="utf-8"))
	liste = [k for k in regions if not k.startswith("_") and not regions[k].get("_arac")] if bolge == "hepsi" else [bolge]
	acik = 0
	for b in liste:
		acik += denetle(b, ayrinti)
	print(f"toplam açık {acik}")


if __name__ == "__main__":
	main()

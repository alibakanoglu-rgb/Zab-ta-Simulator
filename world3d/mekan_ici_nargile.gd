extends RefCounted
# v376 (E7a-3): Nargile salonu iç mekânı. Adında "Nargile" geçen kahve mekânları (Tophane Nargile Salonu ve
# v373 kafelerinden adı nargile salonuna çevrilen 6 mekân: Beyazıt, Laleli, Sultanahmet, Kumkapı...).
# (veri: data/yarimada/venues.json id 6059/6066/6068/6075/6079/6088 adları değiştirildi) mekan_ici_ek.gd TIP listesine "nargile" eklenir; metinler (GIRIS/ALT/LAF/...) orada, yapı ve menü burada.
#  - Oda 12 x 8 m, 3.2 m. Arka ve sol duvar boyunca sedir (oturak 40 cm, derinlik 70 cm) + yastıklar, önlerinde
#    alçak bakır sehpalar (45 cm) ve her sehpada nargile (gövde ~75 cm: cam/bakır fanus, pirinç gövde, lüle, hortum).
#  - Yerde kilim; tavanda renkli cam Osmanlı fenerleri (loş, sıcak); arka köşede köz ocağı (kor parıltısı) ve
#    nargile rafı; duvarda maç yayını. Közcü maşayla sehpa sehpa dolaşır (garson rotası).
#  - Denetim: havalandırma, tek kullanımlık ağızlık, tütün bandrolü (parodi: "Duman Ltd.").
# KAPATMA: ENABLED = false → bu mekânlar eskisi gibi kafe içine açılır.

const ENABLED: bool = true
const ANAHTAR: Array = ["Nargile"]


static func tip_of(n: String) -> String:
	if not ENABLED:
		return ""
	for k in ANAHTAR:
		if n.contains(String(k)):
			return "nargile"
	return ""


static func menu(mk, m, opts: Array) -> void:
	opts.append({"t": "Elma aromalı nargile + çay — %d ₺ (40 dk)" % mk._fiyat(320), "cb": m._buy.bind("Közcü közü üç kez tazeledi. Fokurtuyu dinlerken telsizden iki anons kaçırdın, ikisi de önemsizdi", mk._fiyat(320), 10, 40)})
	opts.append({"t": "Sade çay + tavla (20 dk)", "cb": m._buy.bind("Duman almadan oturdun; yan masadaki amca \"zabıta da mars olur\" dedi, oldun", mk._fiyat(40), 5, 20)})
	opts.append({"t": "Maçın ikinci yarısını izle (45 dk)", "cb": m._buy.bind("İkinci yarı golsüz bitti. Salon yine de üç kez ayağa kalktı, biri hakeme mektup yazmaya söz verdi", mk._fiyat(40), 0, 45)})


static func kur(mk, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var ahsap: Color = Color(0.3, 0.17, 0.1)
	mk._oda(st, gl, wn, -6.0, 6.0, 8.0, 3.2, Color(0.42, 0.3, 0.22), Color(0.38, 0.27, 0.2), Color(0.66, 0.5, 0.36), ahsap, 1.1, Color(0.25, 0.18, 0.13), 0.5)
	# kilimler (ortada iki büyük, desenli şerit)
	var kil: Array = [Color(0.6, 0.14, 0.12), Color(0.15, 0.22, 0.45), Color(0.85, 0.7, 0.35), Color(0.2, 0.35, 0.25)]
	for r in range(2):
		var z0: float = 2.2 + float(r) * 2.6
		mk._b(st, -2.6, 0.005, z0, 2.6, 0.012, z0 + 2.0, kil[r])
		for k in range(8):
			var kx: float = -2.4 + float(k) * 0.65
			mk._b(st, kx, 0.012, z0 + 0.3, kx + 0.3, 0.016, z0 + 1.7, kil[(k + r + 1) % 4])
		mk._b(st, -2.6, 0.012, z0, 2.6, 0.016, z0 + 0.15, kil[2])
		mk._b(st, -2.6, 0.012, z0 + 1.85, 2.6, 0.016, z0 + 2.0, kil[2])
	# sedirler: arka duvar (yüz kapıya) ve sol duvar (yüz +x)
	var kumas: Color = Color(0.55, 0.12, 0.12)
	mk._b(st, -5.95, 0.0, 7.25, 3.4, 0.4, 7.95, ahsap)
	mk._b(st, -5.9, 0.4, 7.3, 3.35, 0.5, 7.9, kumas)
	mk._blk(-6.0, 7.2, 3.4, 8.0)
	mk._b(st, -5.95, 0.0, 2.0, -5.25, 0.4, 7.25, ahsap)
	mk._b(st, -5.9, 0.4, 2.05, -5.3, 0.5, 7.2, kumas)
	mk._blk(-6.0, 2.0, -5.2, 7.25)
	# yastıklar (sırt), renk renk
	var yas: Array = [Color(0.75, 0.55, 0.2), Color(0.2, 0.3, 0.55), Color(0.6, 0.15, 0.2), Color(0.25, 0.45, 0.3)]
	for k in range(12):
		var yx: float = -5.7 + float(k) * 0.75
		if yx > 3.0:
			break
		mk._b(st, yx, 0.5, 7.75, yx + 0.6, 0.95, 7.95, yas[k % 4])
	for k in range(7):
		var yz: float = 2.2 + float(k) * 0.72
		mk._b(st, -5.98, 0.5, yz, -5.78, 0.95, yz + 0.6, yas[(k + 2) % 4])
	# sehpalar + nargileler + oturma yerleri
	var bakir: Color = Color(0.72, 0.42, 0.22)
	for k in range(4):
		var sx: float = -4.6 + float(k) * 2.0
		_sehpa(mk, st, gl, sx, 6.5, bakir)
		for o in [-0.5, 0.5]:
			mk._seats.append({"p": Vector3(sx + float(o), 0.47, 7.55), "yaw": 0.0, "oyun": "", "m": Vector2(sx, 6.5)})
	for k in range(2):
		var sz: float = 3.0 + float(k) * 2.2
		_sehpa(mk, st, gl, -4.5, sz, bakir)
		for o in [-0.5, 0.5]:
			mk._seats.append({"p": Vector3(-5.6, 0.47, sz + float(o)), "yaw": -PI * 0.5, "oyun": "", "m": Vector2(-4.5, sz)})
	# orta masalar (tabureli, tavla)
	mk._masa(st, 0.2, 3.4, 0.8, 0.8, ahsap.lightened(0.15), "we", "tavla", true, Color(0.4, 0.25, 0.15))
	mk._masa(st, 2.4, 3.4, 0.8, 0.8, ahsap.lightened(0.15), "we", "", true, Color(0.4, 0.25, 0.15))
	_nargile(mk, st, gl, 2.4 + 0.55, 3.0, 0.0)
	# arka sağ köşe: köz ocağı + nargile rafı + tezgâh
	mk._b(st, 4.0, 0.0, 6.6, 5.95, 0.9, 7.95, Color(0.45, 0.45, 0.47))      # ocak gövdesi (sac)
	mk._b(gl, 4.2, 0.9, 6.8, 5.75, 0.96, 7.75, Color(1.0, 0.35, 0.08))      # kor tepsisi
	mk._b(st, 4.0, 2.2, 6.5, 5.95, 2.5, 7.95, Color(0.35, 0.35, 0.37))      # davlumbaz
	mk._b(st, 4.6, 2.5, 7.4, 5.0, 3.2, 7.8, Color(0.35, 0.35, 0.37))        # baca
	mk._blk(4.0, 6.5, 6.0, 8.0)
	mk._b(st, 3.6, 0.0, 3.2, 5.95, 1.0, 3.9, ahsap)                         # tezgâh (sağ duvar)
	mk._b(st, 3.55, 1.0, 3.15, 5.95, 1.05, 3.95, Color(0.2, 0.2, 0.2))
	mk._blk(3.55, 3.15, 6.0, 3.95)
	for k in range(5):                                                       # rafta hazır nargileler
		_nargile(mk, st, gl, 4.0 + float(k) * 0.4, 5.6, 0.0)
	mk._b(st, 3.8, 0.0, 5.3, 5.95, 0.05, 5.9, ahsap.darkened(0.2))
	mk._blk(3.8, 5.3, 6.0, 5.9)
	mk._tezgah = Vector2(3.2, 3.55)
	mk._tezgah_ad = "Tezgâh (nargile, çay)"
	mk._isci("yaya_esnaf_2", 4.8, 4.4, PI * 0.5, "dur")
	# maç yayını (sağ duvar)
	mk._b(st, 5.9, 1.7, 1.2, 5.96, 2.5, 2.6, Color(0.05, 0.05, 0.06))
	mk._b(gl, 5.88, 1.75, 1.25, 5.9, 2.45, 2.55, Color(0.25, 0.55, 0.3))
	mk._levha(st, String(mk._v.get("n", "NARGİLE")).to_upper(), 0.0, 2.75, 3.6, 0.36, Color(0.35, 0.1, 0.08), Color(0.95, 0.82, 0.5), 38)
	# renkli cam Osmanlı fenerleri (loş, sıcak)
	var fen: Array = [Color(1.0, 0.55, 0.25), Color(0.95, 0.35, 0.3), Color(0.9, 0.7, 0.3), Color(0.5, 0.6, 0.9)]
	var fi: int = 0
	for lx in [-4.0, -1.5, 1.0, 3.2]:
		for lz in [3.2, 6.0]:
			mk._lamba(st, gl, float(lx), float(lz), false, fen[fi % 4])
			fi += 1
	mk._garson_kur("yaya_genc_2", [Vector2(4.2, 6.2), Vector2(-4.0, 6.0), Vector2(-2.0, 6.0), Vector2(-4.0, 4.2), Vector2(1.3, 4.3), Vector2(3.6, 4.6)])


static func _sehpa(mk, st: SurfaceTool, gl: SurfaceTool, x: float, z: float, bakir: Color) -> void:
	mk._b(st, x - 0.04, 0.0, z - 0.04, x + 0.04, 0.42, z + 0.04, Color(0.25, 0.15, 0.1))
	mk._b(st, x - 0.38, 0.42, z - 0.38, x + 0.38, 0.45, z + 0.38, bakir)     # bakır tepsi (Ø ~75 cm)
	mk._b(st, x - 0.06, 0.45, z - 0.15, x + 0.0, 0.53, z - 0.09, Color(0.55, 0.15, 0.06))   # çay bardağı
	mk._blk(x - 0.4, z - 0.4, x + 0.4, z + 0.4)
	_nargile(mk, st, gl, x + 0.55, z - 0.35, 0.0)


# Nargile: fanus (cam/bakır, Ø ~22 cm, 25 cm), pirinç gövde (~45 cm), lüle (tütün başı), köz; toplam ~75 cm.
static func _nargile(mk, st: SurfaceTool, gl: SurfaceTool, x: float, z: float, y0: float) -> void:
	var fanus: Color = [Color(0.25, 0.45, 0.55), Color(0.55, 0.2, 0.3), Color(0.3, 0.5, 0.25)][absi(int(x * 7.0 + z * 3.0)) % 3]
	var pirinc: Color = Color(0.78, 0.62, 0.3)
	mk._b(st, x - 0.11, y0, z - 0.11, x + 0.11, y0 + 0.25, z + 0.11, fanus)
	mk._b(st, x - 0.03, y0 + 0.25, z - 0.03, x + 0.03, y0 + 0.62, z + 0.03, pirinc)
	mk._b(st, x - 0.09, y0 + 0.5, z - 0.09, x + 0.09, y0 + 0.52, z + 0.09, pirinc)    # kül tablası
	mk._b(st, x - 0.05, y0 + 0.62, z - 0.05, x + 0.05, y0 + 0.7, z + 0.05, Color(0.45, 0.25, 0.15))   # lüle
	mk._b(gl, x - 0.04, y0 + 0.7, z - 0.04, x + 0.04, y0 + 0.73, z + 0.04, Color(1.0, 0.4, 0.1))      # köz
	mk._b(st, x - 0.3, y0 + 0.3, z - 0.01, x - 0.01, y0 + 0.33, z + 0.01, Color(0.15, 0.15, 0.17))     # hortum (kıvrık uç yere sarkar)
	mk._b(st, x - 0.32, y0 + 0.0, z - 0.015, x - 0.29, y0 + 0.33, z + 0.015, Color(0.15, 0.15, 0.17))

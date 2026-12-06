extends RefCounted
# v274 D-ÇEŞİT: Harita modunda (M) adsız ara sokakların adı (kalan: "haritada (M) sokak adları").
#  * Yakınlaşınca (6× ve üstü, "Caddeler" katmanı açıkken) ara sokakların üstüne, sokak yönünde, köşe levhalarında
#    yazan adın aynısı yazılır ("Menekşe Sk.", "Kuyulu Sk."...). Ad kuralı sokak_kimlik3d ile ortak: sütun boyunca
#    giden sokak tx*2, satır boyunca giden ty*2+1 ekseninin karmasından (levha + HUD + harita üçü aynı).
#  * Tarama 7×7 karoluk hücrelerde: hücredeki en uzun, tek karo genişliğinde düz sokak parçası (≥4 karo) seçilir.
#    Sonuç hücre başına önbellekte tutulur (harita yeniden çizilirken tarama tekrarlanmaz). Yazılar üst üste binmez,
#    adlı cadde yazılarının (Game.routes) olduğu yerde de çakışan ara sokak yazısı atlanır.
# Bağlantı: ui/harita_modu.gd _draw → HAS.ciz(self, ...). KAPATMA: ENABLED = false.

const ENABLED: bool = true
const SK = preload("res://world3d/sokak_kimlik3d.gd")
const Z_ESIK: float = 6.0
const HUCRE: int = 7
const EN_AZ: int = 4

static var _onbellek: Dictionary = {}       # Vector2i hücre -> [] ya da [orta (karo), dikey, ad, uzunluk]
static var _city_id: int = 0


static func _ad(city, eksen: int) -> String:
	var ai: int = int(float(city._hash(eksen * 7 + 3, eksen * 13 + 101)) * 9973.0) % SK.ARA_AD.size()
	return "%s Sk." % String(SK.ARA_AD[ai])


static func _sokak(city, x: int, y: int) -> bool:
	return int(city.t_at(x, y)) == SK.T_STREET


# Hücredeki en uzun dar düz sokak parçası.
static func _hucre(city, c: Vector2i) -> Array:
	var en: Array = []
	var en_n: int = EN_AZ - 1
	var x0: int = c.x * HUCRE
	var y0: int = c.y * HUCRE
	for yon in 2:
		var dikey: bool = yon == 1
		for a in HUCRE:
			var run: int = 0
			var dar: int = 0
			var bas: int = 0
			for b in HUCRE + 1:
				var x: int = (x0 + a) if dikey else (x0 + b)
				var y: int = (y0 + b) if dikey else (y0 + a)
				var ok: bool = b < HUCRE and _sokak(city, x, y)
				if ok:
					if run == 0:
						bas = b
					run += 1
					var yan1: bool = _sokak(city, x + 1, y) if dikey else _sokak(city, x, y + 1)
					var yan2: bool = _sokak(city, x - 1, y) if dikey else _sokak(city, x, y - 1)
					if not yan1 and not yan2:
						dar += 1
					continue
				if run > en_n and float(dar) >= float(run) * 0.6:
					en_n = run
					var orta: float = float(bas) + float(run) * 0.5
					var m: Vector2 = Vector2(float(x0 + a) + 0.5, float(y0) + orta) if dikey else Vector2(float(x0) + orta, float(y0 + a) + 0.5)
					var eksen: int = (x0 + a) * 2 if dikey else (y0 + a) * 2 + 1
					en = [m, dikey, _ad(city, eksen), run]
				run = 0
				dar = 0
	return en


static func ciz(c: Control, main, zoom: float, s: float, rect: Rect2, vp: Vector2, dolu: Array) -> void:
	if not ENABLED or not SK.ARA_LEVHA or zoom < Z_ESIK or main == null:
		return
	if main.get("w3d") == null or main.w3d == null or main.w3d.get("city") == null or main.w3d.city == null:
		return
	var city = main.w3d.city
	if city.get_instance_id() != _city_id:
		_city_id = city.get_instance_id()
		_onbellek.clear()
	var font: Font = ThemeDB.fallback_font
	var m0: Vector2 = (Vector2.ZERO - rect.position) / s
	var m1: Vector2 = (vp - rect.position) / s
	var c0: Vector2i = Vector2i(int(floor(m0.x / float(HUCRE))), int(floor(m0.y / float(HUCRE))))
	var c1: Vector2i = Vector2i(int(floor(m1.x / float(HUCRE))), int(floor(m1.y / float(HUCRE))))
	var fs: int = int(clampf(9.0 + zoom * 0.35, 11.0, 13.0))
	var al: float = clampf((zoom - Z_ESIK) / 1.5 + 0.45, 0.45, 0.9)
	var son: Dictionary = {}                     # ad -> son yazıldığı ekran noktası (aynı ad sık tekrar etmesin)
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var key: Vector2i = Vector2i(cx, cy)
			if not _onbellek.has(key):
				_onbellek[key] = _hucre(city, key)
			var e: Array = _onbellek[key]
			if e.is_empty():
				continue
			var sp: Vector2 = rect.position + Vector2(e[0]) * s
			var ad: String = e[2]
			if son.has(ad) and Vector2(son[ad]).distance_to(sp) < 220.0:
				continue
			var tw: float = font.get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if tw > float(int(e[3])) * s * 1.6:
				continue                         # yazı sokaktan çok uzun: yakınlaşınca çıkar
			var dikey: bool = e[1]
			var kutu: Rect2 = Rect2(sp - Vector2(tw / 2.0 + 3.0, 9.0), Vector2(tw + 6.0, 16.0))
			if dikey:
				kutu = Rect2(sp - Vector2(9.0, tw / 2.0 + 3.0), Vector2(16.0, tw + 6.0))
			var cak: bool = false
			for r in dolu:
				if (r as Rect2).intersects(kutu):
					cak = true
					break
			if cak:
				continue
			dolu.append(kutu)
			son[ad] = sp
			c.draw_set_transform(sp, PI / 2.0 if dikey else 0.0, Vector2.ONE)
			c.draw_string_outline(font, Vector2(-tw / 2.0, 4.0), ad, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, al * 0.85))
			c.draw_string(font, Vector2(-tw / 2.0, 4.0), ad, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.8, 0.87, 1.0, al))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

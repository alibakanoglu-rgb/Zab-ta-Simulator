extends RefCounted
# v369 L1: Camilerin gerçek ölçülü yerleşim planı (çizim: world3d/cami3d.gd).
#  - Ölçüler data/camiler.json'dan (kubbe çapı/yüksekliği, harim, avlu, minare boy/şerefe, kıble yönü).
#    Tabloda ölçüsü olmayan cami OSM bina izinden (en/derinlik/yön) türetilir; o da yoksa mahalle camisi ölçüsü.
#  - Cami kıbleye döner (İstanbul'da ~137°, OSM izinden); avlu karşı tarafta (kuzeybatı).
#  - Yol/su/ray üstüne en az binecek konum ±12 m kaydırılarak seçilir.
#  - Bölge yüklenirken (game_state.load_region) harim + avlu + hazire altındaki bina/sokak karoları meydana çevrilir
#    (3D'de iç içe bina kalmasın, avlu yürünebilsin) ve mekân noktası kapıya/avluya taşınır (harim katı; E ile
#    etkileşim avludan yapılır).
# KAPATMA: ENABLED = false → v368 cami biçimleri ve karolar (landmark_detail3d.mosque).

const ENABLED: bool = true
const KL = preload("res://world3d/kilise3d.gd")
const M_PX: float = 8.0               # 1 m = 8 px
const TILE_PX: float = 48.0           # 1 karo = 6 m
const BAD: Array = [0, 5, 6, 7, 8]    # su, cadde, ray, köprü, rıhtım: caminin altına gelmesin
const CLEAR: Array = [1, 3, 4, 11]    # sokak, bina, park (v422: cami bahçesi, harimde ağaç çıkmasın), simge karo → meydan (2)
# v447: OSM'deki cami ayak izi plandan geniş/döndürülmüş olunca harimin kenarında bina şeridi kalıyordu (Sultanahmet'te
# iki cam kule). Açılan alana bitişik dinî karolar (bina.png G = 8) da meydana çevrilir. KAPATMA: IZ_TEMIZLE = false.
const IZ_TEMIZLE: bool = true
const IZ_DERIN: int = 10              # açılan alandan en çok 10 karo (60 m) dışarı yayılır

static var _db: Dictionary = {}
static var _loaded: bool = false


static func is_cami(n: String) -> bool:
	return n.contains("Camii") or n.begins_with("Ayasofya") or is_kilise(n)


# v455: camiler.json'da "tur": "kilise" olan kayıtlar aynı yerleşimi (karo açma, kapı, çarpışma) kullanır; çizim kilise3d.gd.
static func is_kilise(n: String) -> bool:
	if not KL.ENABLED:
		return false
	_load()
	var e: Variant = _db.get(n, null)
	return e is Dictionary and String((e as Dictionary).get("tur", "")) == "kilise"


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var f: FileAccess = FileAccess.open("res://data/camiler.json", FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if data is Dictionary:
		_db = data


# Ölçü kartı: tablodaki değerler + eksiklerin türetilmesi. Tüm uzunluklar metre.
static func spec(n: String, tier: int) -> Dictionary:
	_load()
	var e: Dictionary = _db.get(n, {})
	var osm: Array = e.get("osm", [])
	var avlu: Array = e.get("avlu", [])
	var sc: float = float(e.get("sc", 0.0))
	var kasir: Array = e.get("kasir", [])     # v456: hünkâr kasrı [en, derinlik, yükseklik] — harimin giriş önünde, son cemaat onun içinde
	if kasir.size() == 3:
		sc = float(kasir[1])
	var cati: bool = bool(e.get("cati", false))
	var w: float = 0.0
	var d: float = 0.0
	if e.has("w"):
		w = float(e["w"])
		d = float(e["d"])
	elif osm.size() == 2:
		w = float(osm[0])
		d = float(osm[1])
		if d > w * 1.3 and not bool(e.get("avlu_yok", false)) and avlu.is_empty():
			avlu = [w * 0.95, d - w]           # uzun iz: harim + avlu
			d = w
		elif not cati and sc <= 0.0:
			sc = 6.0
			d = maxf(10.0, d - sc)
	else:
		w = 40.0 if tier == 1 else 18.0
		d = w
	if avlu.is_empty() and sc <= 0.0 and not cati:
		sc = 6.0 if w >= 14.0 else 4.0
	var dd: float = float(e.get("D", minf(minf(w, d) * 0.62, 22.0)))
	var hh: float = float(e.get("H", dd * 1.5 + 2.0))
	var mn: Array = e.get("minare", [["bati", clampf(hh * 1.6, 24.0, 48.0), 1 if dd < 14.0 else 2]])
	var ad: float = float(avlu[1]) if avlu.size() == 2 else 0.0
	var z0: float = (ad + sc) * 0.5 if String(e.get("merkez", "harim")) == "toplam" else 0.0
	var kaide: float = float(e.get("kaide", 0.0))
	var kwd: Array = [w + 8.0, d + sc + 8.0]
	if kaide > 0.0 and osm.size() == 2:
		kwd = [maxf(float(osm[0]), w + 4.0), maxf(float(osm[1]), d + sc + 4.0)]
	return {"w": w, "d": d, "D": dd, "H": hh, "yon": float(e.get("yon", 137.0)), "yarim": String(e.get("yarim", "yok")),
		"avlu": avlu, "sc": sc, "minare": mn, "kaide": kaide, "kwd": kwd, "renk": String(e.get("renk", "tas")),
		"cati": cati, "coklu": int(e.get("coklu", 1)), "sira": int(e.get("sira", 1)), "eksen2": bool(e.get("eksen2", false)),
		"payanda": bool(e.get("payanda", false)), "hazire": bool(e.get("hazire", false)),
		"pencere": int(e.get("pencere", clampi(int(dd * 1.15), 12, 40))), "z0": z0,
		"tur": String(e.get("tur", "cami")), "can": float(e.get("can", 0.0)), "duvar": float(e.get("duvar", 0.0)),
		"hac": bool(e.get("hac", true)), "ikinci": bool(e.get("ikinci", false)), "cati_renk": String(e.get("cati_renk", "kiremit")), "kasir": kasir}


# Yerel dikdörtgenler [cx, cz, yarı_x, yarı_z] (yerel +Z = kıble). İlk öğe harim.
static func rects(s: Dictionary) -> Array:
	var w: float = float(s["w"])
	var d: float = float(s["d"])
	var sc: float = float(s["sc"])
	var z0: float = float(s["z0"])
	var out: Array = [[0.0, z0, w * 0.5 + 2.0, d * 0.5 + 2.0]]
	var ks: Array = s.get("kasir", [])
	if sc > 0.0:
		var sx: float = float(ks[0]) * 0.5 if ks.size() == 3 else w * 0.5
		out.append([0.0, z0 - d * 0.5 - sc * 0.5, maxf(sx, w * 0.5) + 1.0, sc * 0.5 + 1.0])
	var av: Array = s["avlu"]
	if av.size() == 2:
		out.append([0.0, z0 - d * 0.5 - sc - float(av[1]) * 0.5, float(av[0]) * 0.5 + 3.0, float(av[1]) * 0.5 + 3.0])
	if float(s["kaide"]) > 0.0:
		var kwd: Array = s["kwd"]
		out.append([0.0, z0 - sc * 0.5, float(kwd[0]) * 0.5, float(kwd[1]) * 0.5])   # harim + son cemaat bloğunun ortası
	if bool(s["hazire"]):
		out.append([0.0, z0 + d * 0.5 + 10.0, w * 0.4, 8.0])
	for m0 in s["minare"]:
		var m: Array = m0
		if String(m[0]) == "tabhane" and m.size() > 3:
			out.append([0.0, z0 - d * 0.5 + 8.0, float(m[3]) * 0.5 + 3.0, 10.0])   # v447 tabhane kanatları + minareler
	return out


# Yerel nokta (m) → dünya pikseli.
static func to_px(pl: Dictionary, lx: float, lz: float) -> Vector2:
	var off: Vector2 = pl["off"]
	var x: float = lx + off.x
	var z: float = lz + off.y
	var yaw: float = float(pl["yaw"])
	var wm: Vector2 = Vector2(x * cos(yaw) + z * sin(yaw), -x * sin(yaw) + z * cos(yaw))
	return Vector2(pl["o"]) + wm * M_PX


static func _tile(land: Image, q: Vector2) -> int:
	var tx: int = int(floorf(q.x / TILE_PX))
	var ty: int = int(floorf(q.y / TILE_PX))
	if tx < 0 or ty < 0 or tx >= land.get_width() or ty >= land.get_height():
		return -1
	return land.get_pixel(tx, ty).r8


static func _score(land: Image, pl: Dictionary, rs: Array) -> float:
	var sc: float = 0.0
	for ri in rs.size():
		var r: Array = rs[ri]
		var wt: float = 3.0 if ri == 0 else 1.0
		var x: float = float(r[0]) - float(r[2])
		while x <= float(r[0]) + float(r[2]):
			var z: float = float(r[1]) - float(r[3])
			while z <= float(r[1]) + float(r[3]):
				var t: int = _tile(land, to_px(pl, x, z))
				if t < 0 or BAD.has(t):
					sc += wt
				z += 3.0
			x += 3.0
	return sc


# Caminin planı (mekân sözlüğünde "_cami" olarak saklanır): o = asıl mekân noktası (px), yaw, off (yerel m kayma), s, rs.
# v388: dünya pikseli p bu caminin harim / son cemaat / avlu / kaide alanında mı (pay: metre). patrol.gd işgali buraya koymaz.
static func alanda(pl: Dictionary, p: Vector2, pay: float = 2.0) -> bool:
	var wm: Vector2 = (p - Vector2(pl["o"])) / M_PX
	var yaw: float = float(pl["yaw"])
	var off: Vector2 = pl["off"]
	var lx: float = wm.x * cos(yaw) - wm.y * sin(yaw) - off.x
	var lz: float = wm.x * sin(yaw) + wm.y * cos(yaw) - off.y
	for r0 in pl["rs"]:
		var r: Array = r0
		if absf(lx - float(r[0])) <= float(r[2]) + pay and absf(lz - float(r[1])) <= float(r[3]) + pay:
			return true
	return false


static func plan(v: Dictionary, land: Image, ws: Vector2) -> Dictionary:
	if v.has("_cami"):
		return v["_cami"]
	var s: Dictionary = spec(String(v["n"]), int(v.get("t", 2)))
	var rs: Array = rects(s)
	var pv: Vector2 = Vector2(float(v["x"]) / 100.0 * ws.x, float(v["y"]) / 100.0 * ws.y)
	var pl: Dictionary = {"o": pv, "yaw": deg_to_rad(180.0 - float(s["yon"])), "off": Vector2.ZERO, "s": s, "rs": rs}
	if land != null and not land.is_empty():
		var steps: Array = [0.0, -6.0, 6.0, -12.0, 12.0] if int(v.get("t", 2)) == 1 else [0.0, -6.0, 6.0]
		var best: float = 1.0e9
		var best_off: Vector2 = Vector2.ZERO
		for ox in steps:
			for oz in steps:
				pl["off"] = Vector2(float(ox), float(oz))
				var sv: float = _score(land, pl, rs) + (absf(float(ox)) + absf(float(oz))) * 0.05
				if sv < best - 0.001:
					best = sv
					best_off = pl["off"]
		pl["off"] = best_off
	v["_cami"] = pl
	return pl


# Mekân noktasının taşınacağı yer (yerel m): avlu varsa avlunun harime yakın yarısı, yoksa kapının önü.
static func entrance(s: Dictionary) -> Vector2:
	var d: float = float(s["d"])
	var sc: float = float(s["sc"])
	var z0: float = float(s["z0"])
	var av: Array = s["avlu"]
	if av.size() == 2:
		var ad: float = float(av[1])
		return Vector2(0.0, z0 - d * 0.5 - sc - ad * 0.5 + minf(7.0, ad * 0.3))
	var zf: float = z0 - d * 0.5 - sc - 3.0
	if float(s["kaide"]) > 0.0:
		var kwd: Array = s["kwd"]
		zf = minf(zf, z0 - sc * 0.5 - float(kwd[1]) * 0.5 - 8.0)   # merdivenin dibinin önü
	return Vector2(0.0, zf)


# game_state.load_region: karoları aç, mekân noktasını kapıya taşı.
static func clear(land: Image, venues: Array, ws: Vector2) -> void:
	if not ENABLED or land == null or land.is_empty() or land.is_compressed():
		return
	var bina: Image = null
	if IZ_TEMIZLE and FileAccess.file_exists(Game.rpath("bina.png")):
		bina = Game.veri_resmi("bina.png")
		if bina != null and (bina.get_width() != land.get_width() or bina.get_height() != land.get_height()):
			bina = null
	for v0 in venues:
		var v: Dictionary = v0
		if not is_cami(String(v["n"])):
			continue
		var pl: Dictionary = plan(v, land, ws)
		var acik: Array = []
		for r0 in pl["rs"]:
			var r: Array = r0
			var x: float = float(r[0]) - float(r[2])
			while x <= float(r[0]) + float(r[2]):
				var z: float = float(r[1]) - float(r[3])
				while z <= float(r[1]) + float(r[3]):
					var q: Vector2 = to_px(pl, x, z)
					var tx: int = int(floorf(q.x / TILE_PX))
					var ty: int = int(floorf(q.y / TILE_PX))
					if tx >= 0 and ty >= 0 and tx < land.get_width() and ty < land.get_height():
						var c: Color = land.get_pixel(tx, ty)
						if CLEAR.has(c.r8):
							c.r8 = 2
							land.set_pixel(tx, ty, c)
							if bina != null:
								acik.append(Vector2i(tx, ty))
					z += 2.0
				x += 2.0
		if bina != null:
			_iz_temizle(land, bina, acik)
		var en: Vector2 = entrance(pl["s"])
		var ep: Vector2 = to_px(pl, en.x, en.y)
		v["x"] = ep.x / ws.x * 100.0
		v["y"] = ep.y / ws.y * 100.0


# v447: açılan karolardan başlayıp bitişik dinî bina karolarını (aynı caminin OSM izi) meydana çevirir.
static func _iz_temizle(land: Image, bina: Image, acik: Array) -> void:
	var gor: Dictionary = {}
	var kuyruk: Array = []
	for q in acik:
		gor[q] = 0
		kuyruk.append(q)
	var i: int = 0
	while i < kuyruk.size():
		var p: Vector2i = kuyruk[i]
		i += 1
		var d: int = int(gor[p])
		if d >= IZ_DERIN:
			continue
		for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = p + o
			if gor.has(n) or n.x < 0 or n.y < 0 or n.x >= land.get_width() or n.y >= land.get_height():
				continue
			gor[n] = d + 1
			var c: Color = land.get_pixel(n.x, n.y)
			if c.r8 != 3 or bina.get_pixel(n.x, n.y).g8 != 8:
				continue                          # yalnız bina karosu ve dinî sınıf (G 8)
			c.r8 = 2
			land.set_pixel(n.x, n.y, c)
			kuyruk.append(n)

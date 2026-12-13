extends RefCounted
# v37 H5: Sokak mobilyası. city3d.gd kaldırım döngüsünden her kaldırım şeridi için strip() çağırır.
# Semt stiline göre (data/sokak_esyasi.json) karo başına en fazla bir ana eşya + ayrıca sokak kedileri:
# çöp konteyneri (taşan poşetler), beton elektrik direği + kablolar, otobüs durağı (ışıklı reklam panolu),
# büfe, ATM, çay ocağı köşesi, bariyer/delineatör, park etmiş araba ve motosiklet, kedi, köpek, mama kabı.
# Küçük eşyalar ayrıntı mesh'ine (sd: 150 m, gölgesiz), direk ana mesh'e (st) gider.
# v42: katı eşyalar, kedi/köpek ve durak world/furniture_life.gd'ye kaydedilir (FLIFE.ENABLED).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const T_STREET: int = 1
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const OT = preload("res://systems/oturma.gd")   # v428 E3: durak bankı oturulabilir
const KH = preload("res://world3d/kedi_hayat3d.gd")   # v189 D7 kaput kedisi (KH.ENABLED)
const KINDS: Array = ["konteyner", "direk", "durak", "bufe", "atm", "cay", "bariyer", "arac", "motor", "kedi", "kopek"]
const CAR_COLS: Array = [Color(0.92, 0.92, 0.9), Color(0.15, 0.15, 0.16), Color(0.55, 0.57, 0.6), Color(0.62, 0.1, 0.1),
	Color(0.16, 0.25, 0.48), Color(0.95, 0.8, 0.15), Color(0.75, 0.73, 0.66)]
const CAT_COLS: Array = [Color(0.86, 0.52, 0.22), Color(0.12, 0.12, 0.12), Color(0.92, 0.91, 0.88), Color(0.5, 0.5, 0.52), Color(0.62, 0.5, 0.38)]
const LIT: Color = Color(1.0, 0.95, 0.82, 0.9)      # alfa 0.9: gece yanan yüzey (shader lamba türü)
# v197 D-REKLAM2(c): durak camının ışıklı reklam yüzüne parodi marka afişi. KAPATMA: DURAK_REKLAM_ON = false.
const DURAK_REKLAM_ON: bool = true
const DURAK_REKLAM: Array = [
	["TURKCEL", "Her yerde çeker.\n(Tünelde hariç)", Color(0.1, 0.3, 0.75)],
	["TRENDOŞ", "Kargo yarın kapında!\nYarın da yarın.", Color(0.95, 0.45, 0.1)],
	["DOYURGAN", "Acıktın mı?\n20 dakikada kapında.", Color(0.85, 0.1, 0.15)],
	["KAHVE ÂLEMİ", "Kış menüsü geldi:\nsalep, salep, salep.", Color(0.4, 0.22, 0.1)],
	["CIVIL", "Ne düşünüyorsun?\nYaz, herkes duysun.", Color(0.1, 0.55, 0.9)],
	["ŞEHİRKART", "Bakiyen az mı?\nYükle, sonra bas.", Color(0.0, 0.5, 0.5)],
	["MARTAŞ", "Kaldırıma değil,\nparka bırak.", Color(0.15, 0.6, 0.3)],
	["HİÇ BANKASI", "Kredi kartına\n3 taksit, 3 dert.", Color(0.55, 0.1, 0.45)],
]
const WALK_Y: float = 0.15                           # kaldırım üstü
const FLIFE = preload("res://world/furniture_life.gd")
const KO = preload("res://world3d/kose3d.gd")       # v104 Ö3b (KO.ENABLED)
const BB = preload("res://world3d/babalar3d.gd")    # v97 Ö3-2 kaldırım babaları (BB.ENABLED)
const PY = preload("res://world3d/park_yer.gd")     # v116 Ö4c park şeride taşmasın (PY.ENABLED)

var city                                             # city3d.gd
var _cfg: Array = []                                 # stil → {yogunluk, kedi_ek, agirlik}
var _s: int = 0
var _x0: float = 0.0
var _z0: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _reg: bool = false                               # v42: bu şerit furniture_life'a kaydedilsin mi


func _init(c) -> void:
	city = c
	for i in 6:
		_cfg.append({"yogunluk": 0.4, "kedi_ek": 0.15, "agirlik": {"konteyner": 1, "kedi": 1}})
	var f: FileAccess = FileAccess.open("res://data/sokak_esyasi.json", FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		return
	var arr = (d as Dictionary).get("stiller", [])
	if not (arr is Array):
		return
	for e in arr:
		if e is Dictionary:
			var i2: int = int((e as Dictionary).get("stil", -1))
			if i2 >= 0 and i2 < 6:
				_cfg[i2] = e


# --- yerel çerçeve: c = binadan sokağa doğru (0 bina yüzü, 1.4 bordür), u = şerit boyunca 0..6 ---
func _w(c: float, u: float) -> Vector2:
	match _s:
		0:
			return Vector2(_x0 + c, _z0 + u)
		1:
			return Vector2(_x0 + 6.0 - c, _z0 + u)
		2:
			return Vector2(_x0 + u, _z0 + c)
	return Vector2(_x0 + u, _z0 + 6.0 - c)


func _v(c: float, u: float, y: float) -> Vector3:
	var p: Vector2 = _w(c, u)
	return Vector3(p.x, y, p.y)


func _out() -> Vector3:
	var nv: Vector2i = NB[_s]
	return Vector3(-nv.x, 0, -nv.y)


func _b(st: SurfaceTool, c0: float, c1: float, u0: float, u1: float, y0: float, y1: float, top: Color, side: Color) -> void:
	var a: Vector2 = _w(c0, u0)
	var b: Vector2 = _w(c1, u1)
	city._box(st, minf(a.x, b.x), minf(a.y, b.y), maxf(a.x, b.x), maxf(a.y, b.y), y0, y1, top, side)


# Sokağa bakan düz yüz (c sabit), ışıklı pano / ekran için.
func _face(st: SurfaceTool, c: float, u0: float, u1: float, y0: float, y1: float, col: Color) -> void:
	city._quad(st, _v(c, u0, y0), _v(c, u1, y0), _v(c, u1, y1), _v(c, u0, y1), _out(), col)


# İnce kablo: iki nokta arası sarkık hat (5 parça, yatay + dikey şerit).
func _cable(st: SurfaceTool, p0: Vector3, p1: Vector3, sag: float) -> void:
	var col: Color = Color(0.1, 0.1, 0.1)
	var prev: Vector3 = p0
	for i in range(1, 6):
		var t: float = float(i) / 5.0
		var q: Vector3 = p0.lerp(p1, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		var d: Vector3 = q - prev
		var side: Vector3 = d.cross(Vector3.UP)
		if side.length() < 0.001:
			side = Vector3.RIGHT
		side = side.normalized() * 0.02
		var up: Vector3 = Vector3(0, 0.02, 0)
		city._quad(st, prev - side, q - side, q + side, prev + side, Vector3.UP, col)
		city._quad(st, prev - up, q - up, q + up, prev + up, side.normalized(), col)
		prev = q


# --- giriş ---
func strip(st: SurfaceTool, sd: SurfaceTool, tx: int, ty: int, t: int, s: int, sty: int) -> void:
	if not ENABLED:
		return
	_s = s
	_x0 = float(tx) * 6.0
	_z0 = float(ty) * 6.0
	rng.seed = tx * 7919 + ty * 104729 + s * 31 + 5
	_reg = not FLIFE.begin_strip(tx, ty, s)
	var cfg: Dictionary = _cfg[clampi(sty, 0, 5)]
	var lamp: bool = (tx * 7 + ty * 3) % 4 == 0                 # city3d lambası şeridin ortasında (u = 3)
	var slot_b: bool = rng.randf() < 0.5
	var u0: float = 3.5 if (slot_b or lamp) and rng.randf() < 0.8 else 0.7
	var nv: Vector2i = NB[s]
	var across: int = city.t_at(tx - nv.x, ty - nv.y)
	var wide: bool = across == T_STREET or across == T_ROAD   # sokak en az iki karo geniş
	var park_lines: bool = t == T_ROAD and city._hash(tx + 7, ty + s) > 0.55   # street_ground3d ile aynı koşul
	var kind: String = ""
	if rng.randf() < float(cfg.get("yogunluk", 0.4)):
		kind = _pick(cfg.get("agirlik", {}))
		match kind:
			"konteyner":
				_container(sd, u0)
			"direk":
				_pole(st, sd, lamp)
			"durak":
				if t == T_ROAD and not lamp:
					_stop(st, sd)
				else:
					_container(sd, u0)
			"bufe":
				_kiosk(sd, u0)
			"atm":
				_atm(sd, u0)
			"cay":
				_tea(sd, u0)
			"bariyer":
				_barrier(sd, t == T_ROAD)
			"arac":
				var two: bool = rng.randf() < 0.6
				if park_lines and _park_ok(1.5, 5.8, 0.95, 2.7):
					_car(sd, true, 0.6)
					if two and _park_ok(1.5, 5.8, 3.45, 5.2):
						_car(sd, true, 3.1)
				elif (wide or park_lines) and _park_ok(1.55, 3.3, 0.8, 5.1):
					_car(sd, false, 0.0)               # v116: dik park şeride taşıyorsa paralel park
				else:
					_moto(sd, u0)
			"motor":
				_moto(sd, u0)
			"kedi":
				_cats(sd, u0, 1 + rng.randi() % 3)
			"kopek":
				_dog(sd, u0)
	if rng.randf() < float(cfg.get("kedi_ek", 0.15)):
		_cats(sd, 0.7 if u0 > 2.0 else 3.6, 1 + rng.randi() % 2)
	BB.strip(self, sd, tx, ty, t, sty, kind, u0, lamp)
	KO.strip(self, st, sd, tx, ty, t, kind, u0, lamp)          # v104 çınar sırası, mavi branda tezgâh


func _pick(w) -> String:
	if not (w is Dictionary):
		return "kedi"
	var wd: Dictionary = w
	var tot: float = 0.0
	for k in KINDS:
		tot += float(wd.get(k, 0))
	if tot <= 0.0:
		return "kedi"
	var r: float = rng.randf() * tot
	for k in KINDS:
		r -= float(wd.get(k, 0))
		if r < 0.0:
			return String(k)
	return "kedi"


# v42: (c0..c1, u0..u1) dikdörtgenini katı engel olarak kaydet.
# v116 Ö4c: park alanı (şerit koordinatı) trafik şeridinden uzak mı (world3d/park_yer.gd)?
func _park_ok(c0: float, c1: float, u0: float, u1: float) -> bool:
	return PY.rect_clear_m(_w(c0, u0), _w(c1, u1))


func _solid(c0: float, c1: float, u0: float, u1: float) -> void:
	if not _reg:
		return
	var a: Vector2 = _w(c0, u0)
	var b: Vector2 = _w(c1, u1)
	FLIFE.add_rect(a.x, a.y, b.x, b.y)


func _animal(c: float, u: float, dog: bool) -> void:
	if not _reg:
		return
	var p: Vector2 = _w(c, u)
	FLIFE.add_animal(p.x, p.y, dog)


# --- eşyalar ---
# Çöp konteyneri: bordürün hemen önünde, yolda; kapağın üstünde ve dibinde poşetler.
func _container(sd: SurfaceTool, u0: float) -> void:
	var body: Color = Color(0.22, 0.4, 0.26) if rng.randf() < 0.6 else Color(0.46, 0.48, 0.5)
	_b(sd, 1.55, 2.35, u0, u0 + 1.3, 0.12, 1.1, body, body.darkened(0.12))
	_solid(1.55, 2.35, u0, u0 + 1.3)
	if _reg:
		var cp: Vector2 = _w(1.95, u0 + 0.65)
		var co: Vector3 = _out()
		var cu: Vector2 = _w(0.0, 1.0) - _w(0.0, 0.0)
		FLIFE.add_container(cp.x, cp.y, co.x, co.z, cu.x, cu.y)      # v44 H5c çöp denetimi
	_b(sd, 1.52, 2.38, u0 - 0.03, u0 + 1.33, 1.1, 1.18, body.darkened(0.2), body.darkened(0.25))
	for wv in [0.15, 1.15]:
		_b(sd, 1.6, 1.7, u0 + float(wv) - 0.05, u0 + float(wv) + 0.05, 0.0, 0.14, Color(0.1, 0.1, 0.1), Color(0.1, 0.1, 0.1))
		_b(sd, 2.2, 2.3, u0 + float(wv) - 0.05, u0 + float(wv) + 0.05, 0.0, 0.14, Color(0.1, 0.1, 0.1), Color(0.1, 0.1, 0.1))
	var bags: int = rng.randi() % 5
	for i in bags:
		var bc: Color = Color(0.08, 0.08, 0.09) if rng.randf() < 0.6 else Color(0.16, 0.26, 0.55)
		var on_top: bool = i < 2
		var c: float = 1.6 + rng.randf() * 0.5
		var u: float = u0 + (rng.randf() * 1.0 if on_top else 1.35 + rng.randf() * 0.35)
		var y: float = 1.18 if on_top else 0.0
		var sz: float = 0.22 + rng.randf() * 0.12
		_b(sd, c, c + sz, u, u + sz, y, y + sz * 0.9, bc.lightened(0.08), bc)


# Beton elektrik direği, travers, izolatörler; kablolar komşu karolara ve binaya.
func _pole(st: SurfaceTool, sd: SurfaceTool, lamp: bool) -> void:
	var u: float = 3.7 if lamp else 3.0
	var conc: Color = Color(0.64, 0.63, 0.6)
	_b(st, 1.12, 1.32, u - 0.1, u + 0.1, WALK_Y, 9.0, conc, conc.darkened(0.08))
	_solid(1.12, 1.32, u - 0.1, u + 0.1)
	_b(st, 1.18, 1.26, u - 1.1, u + 1.1, 8.4, 8.52, Color(0.35, 0.35, 0.36), Color(0.3, 0.3, 0.31))
	for du in [-0.95, -0.35, 0.35, 0.95]:
		_b(sd, 1.19, 1.25, u + float(du) - 0.03, u + float(du) + 0.03, 8.52, 8.68, Color(0.85, 0.85, 0.82), Color(0.78, 0.78, 0.75))
	if rng.randf() < 0.3:
		_b(st, 1.32, 1.8, u - 0.3, u + 0.3, 6.0, 6.9, Color(0.5, 0.52, 0.5), Color(0.44, 0.46, 0.44))   # trafo kutusu
	for du in [-0.95, 0.95]:
		var a: Vector3 = _v(1.22, u + float(du), 8.66)
		_cable(sd, a, _v(1.22, 0.0 if float(du) < 0.0 else 6.0, 8.55), 0.2)     # komşu direğe doğru
	# binaya abone hattı
	_cable(sd, _v(1.22, u - 0.35, 8.66), _v(0.02, u - 1.6, 6.2), 0.35)
	if rng.randf() < 0.6:
		_cable(sd, _v(1.22, u + 0.35, 8.66), _v(0.02, u + 1.7, 5.8), 0.4)


# Otobüs durağı: arka cam, çatı, bank, ışıklı reklam panosu, durak tabelası.
func _stop(st: SurfaceTool, sd: SurfaceTool) -> void:
	var frame: Color = Color(0.32, 0.36, 0.42)
	for e in [[0.2, 1.0], [0.2, 4.6], [1.2, 1.0], [1.2, 4.6]]:
		var ea: Array = e
		var c: float = float(ea[0])
		var u: float = float(ea[1])
		_b(sd, c - 0.04, c + 0.04, u - 0.04, u + 0.04, WALK_Y, 2.55, frame, frame)
	_b(st, 0.1, 1.38, 0.9, 4.7, 2.55, 2.66, Color(0.2, 0.3, 0.45), Color(0.18, 0.26, 0.4))
	_b(sd, 0.16, 0.2, 1.05, 4.45, 0.45, 2.4, Color(0.5, 0.62, 0.68), Color(0.5, 0.62, 0.68))
	_b(sd, 0.3, 0.72, 1.4, 3.5, 0.55, 0.62, Color(0.55, 0.38, 0.22), Color(0.48, 0.33, 0.19))
	_b(sd, 0.45, 0.55, 1.5, 1.6, WALK_Y, 0.55, frame, frame)
	_b(sd, 0.45, 0.55, 3.3, 3.4, WALK_Y, 0.55, frame, frame)
	_b(sd, 0.25, 1.2, 4.45, 4.6, 0.4, 2.3, frame, frame)
	_face(sd, 1.21, 4.47, 4.58, 0.5, 2.2, LIT)
	var ud: Vector3 = _v(0.0, 0.0, 0.0) - _v(0.0, 1.0, 0.0)
	city._quad(sd, _v(0.3, 4.44, 0.5), _v(1.15, 4.44, 0.5), _v(1.15, 4.44, 2.2), _v(0.3, 4.44, 2.2), ud, LIT)
	if DURAK_REKLAM_ON and city.get("_bld") != null and city._bld.get("_pc") != null:
		var rp: Vector3 = _v(0.725, 4.425, 1.35)
		var ri: int = int(absf(rp.x * 7.0 + rp.z * 13.0)) % DURAK_REKLAM.size()
		var rk: Array = DURAK_REKLAM[ri]
		var rn: Vector3 = ud.normalized()
		var ads: Array = city._bld._pc.ads
		ads.append([rp + Vector3(0, 0.55, 0), rn, String(rk[0]), 0.0012, rk[2], 70.0, false])
		ads.append([rp + Vector3(0, 0.05, 0), rn, String(rk[1]), 0.00068, Color(0.15, 0.15, 0.18), 45.0, false])
	_b(sd, 1.26, 1.32, 0.45, 0.51, WALK_Y, 3.0, frame, frame)
	_b(sd, 1.24, 1.34, 0.2, 0.76, 2.55, 2.95, Color(0.95, 0.76, 0.1), Color(0.12, 0.2, 0.4))
	# v42: arka cam + reklam panosu + tabela direği katı (çatının altından yürünür); bekleme noktası bankın önü
	_solid(0.12, 0.22, 1.0, 4.6)
	_solid(0.25, 1.2, 4.42, 4.6)
	_solid(1.24, 1.34, 0.43, 0.53)
	OT.kaydet(_w(0.55, 2.45) * 8.0, _w(1.0, 2.45) - _w(0.0, 2.45), "Durak bankı")   # v428 E3
	if _reg:
		var sp: Vector2 = _w(0.95, 2.45)
		var o3: Vector3 = _out()
		var ua: Vector2 = _w(0.0, 1.0) - _w(0.0, 0.0)
		FLIFE.add_stop(sp.x, sp.y, o3.x, o3.z, ua.x, ua.y)


# Büfe: renkli kulübe, saçak, gece yanan vitrin, gazete standı.
func _kiosk(sd: SurfaceTool, u0: float) -> void:
	var cols: Array = [Color(0.75, 0.12, 0.1), Color(0.12, 0.35, 0.6), Color(0.15, 0.45, 0.25), Color(0.85, 0.85, 0.82)]
	var c0: Color = cols[rng.randi() % cols.size()]
	_b(sd, 0.1, 1.25, u0, u0 + 1.4, WALK_Y, 2.4, c0.lightened(0.1), c0)
	_b(sd, 0.05, 1.55, u0 - 0.1, u0 + 1.5, 2.4, 2.5, c0.darkened(0.2), c0.darkened(0.25))
	_face(sd, 1.26, u0 + 0.15, u0 + 1.25, 1.0, 2.1, LIT)
	_b(sd, 1.25, 1.45, u0 + 0.1, u0 + 1.3, 0.95, 1.0, Color(0.85, 0.84, 0.8), Color(0.7, 0.7, 0.68))
	_b(sd, 1.0, 1.35, u0 + 1.5, u0 + 1.85, WALK_Y, 1.1, Color(0.3, 0.3, 0.3), Color(0.25, 0.25, 0.25))
	_solid(0.1, 1.25, u0, u0 + 1.4)
	_solid(1.0, 1.35, u0 + 1.5, u0 + 1.85)
	for i in 3:
		var pc: Color = [Color(0.92, 0.9, 0.85), Color(0.85, 0.2, 0.2), Color(0.2, 0.4, 0.8)][i]
		_face(sd, 1.36, u0 + 1.53, u0 + 1.82, 0.55 + float(i) * 0.18, 0.7 + float(i) * 0.18, pc)


# ATM köşkü: koyu gövde, banka renginde başlık, gece yanan ekran.
func _atm(sd: SurfaceTool, u0: float) -> void:
	var bank: Array = [Color(0.1, 0.45, 0.3), Color(0.55, 0.1, 0.18), Color(0.1, 0.3, 0.6), Color(0.85, 0.55, 0.1)]
	var bc: Color = bank[rng.randi() % bank.size()]
	_b(sd, 0.05, 0.75, u0 + 0.2, u0 + 1.0, WALK_Y, 1.95, Color(0.25, 0.26, 0.28), Color(0.22, 0.23, 0.25))
	_solid(0.05, 0.75, u0 + 0.2, u0 + 1.0)
	_b(sd, 0.03, 0.8, u0 + 0.17, u0 + 1.03, 1.95, 2.25, bc, bc.darkened(0.1))
	_face(sd, 0.76, u0 + 0.38, u0 + 0.82, 1.2, 1.5, LIT)
	_b(sd, 0.75, 0.9, u0 + 0.35, u0 + 0.85, 0.95, 1.0, Color(0.5, 0.5, 0.52), Color(0.4, 0.4, 0.42))


# Çay ocağı köşesi: alçak masa, tabureler, demlik, ince belli bardaklar, tüp.
func _tea(sd: SurfaceTool, u0: float) -> void:
	var wood: Color = Color(0.5, 0.33, 0.2)
	_b(sd, 0.3, 0.9, u0 + 0.4, u0 + 1.0, 0.6, 0.65, wood, wood.darkened(0.1))
	_b(sd, 0.55, 0.65, u0 + 0.65, u0 + 0.75, WALK_Y, 0.6, wood.darkened(0.2), wood.darkened(0.2))
	for e in [[1.15, 0.6], [0.6, 1.35], [0.6, 0.05]]:
		var ea: Array = e
		var c: float = float(ea[0])
		var u: float = u0 + float(ea[1])
		var tc: Color = Color(0.2, 0.45, 0.7) if rng.randf() < 0.5 else Color(0.75, 0.2, 0.15)
		_b(sd, c - 0.15, c + 0.15, u - 0.15, u + 0.15, 0.4, 0.45, tc, tc.darkened(0.1))
		_b(sd, c - 0.03, c + 0.03, u - 0.03, u + 0.03, WALK_Y, 0.4, tc.darkened(0.3), tc.darkened(0.3))
	_b(sd, 0.4, 0.58, u0 + 0.5, u0 + 0.68, 0.65, 0.9, Color(0.85, 0.85, 0.86), Color(0.75, 0.75, 0.77))
	_b(sd, 0.43, 0.55, u0 + 0.53, u0 + 0.65, 0.9, 1.02, Color(0.85, 0.85, 0.86), Color(0.75, 0.75, 0.77))
	for i in 3:
		var gu: float = u0 + 0.6 + float(i) * 0.12
		_b(sd, 0.7, 0.75, gu, gu + 0.05, 0.65, 0.75, Color(0.6, 0.18, 0.08), Color(0.55, 0.15, 0.06))
	_b(sd, 0.05, 0.35, u0 + 1.2, u0 + 1.5, WALK_Y, 0.75, Color(0.2, 0.35, 0.7), Color(0.16, 0.3, 0.62))


# Bariyer: caddede turuncu-beyaz delineatörler, sokakta gri yaya bariyeri.
func _barrier(sd: SurfaceTool, road: bool) -> void:
	if road:
		var u: float = 0.5
		while u < 5.6:
			_b(sd, 1.24, 1.34, u, u + 0.1, WALK_Y, 0.95, Color(0.95, 0.45, 0.1), Color(0.95, 0.45, 0.1))
			_b(sd, 1.235, 1.345, u - 0.005, u + 0.105, 0.6, 0.72, Color(0.95, 0.95, 0.92), Color(0.95, 0.95, 0.92))
			u += 1.0
		return
	var g: Color = Color(0.5, 0.52, 0.54)
	_b(sd, 1.27, 1.33, 0.6, 5.4, 0.95, 1.0, g, g)
	_b(sd, 1.28, 1.32, 0.6, 5.4, 0.45, 0.48, g, g)
	for uu in [0.6, 2.2, 3.8, 5.35]:
		_b(sd, 1.27, 1.33, float(uu), float(uu) + 0.06, WALK_Y, 1.0, g.darkened(0.1), g.darkened(0.1))


# Park etmiş araba: dik (park çizgisi arasında) ya da kaldırıma paralel.
func _car(sd: SurfaceTool, perp: bool, us: float) -> void:
	var col: Color = CAR_COLS[rng.randi() % CAR_COLS.size()]
	var glass: Color = Color(0.18, 0.22, 0.27)
	var dark: Color = Color(0.08, 0.08, 0.08)
	# v189 D7: arabaların ~%18'inin kaputunda uyuyan kedi (konumdan türetilen sayı: rng sırası bozulmasın)
	var kp: Vector2 = _w(3.0, us + 1.0)
	var kh: float = absf(fmod(sin(kp.x * 12.9898 + kp.y * 78.233) * 43758.5453, 1.0))
	var kaput_kedi: bool = KH.ENABLED and kh < 0.18
	var kcol: Color = CAT_COLS[int(kh * 1000.0) % CAT_COLS.size()]
	if perp:
		var ua: float = us + 0.35
		var ub2: float = us + 2.1
		_b(sd, 1.5, 5.8, ua, ub2, 0.28, 0.9, col, col.darkened(0.08))
		_solid(1.5, 5.8, ua, ub2)
		_b(sd, 2.6, 4.6, ua + 0.12, ub2 - 0.12, 0.9, 1.42, glass, glass)
		_b(sd, 2.65, 4.55, ua + 0.14, ub2 - 0.14, 1.42, 1.48, col, col)
		for c in [2.0, 5.2]:
			_b(sd, float(c) - 0.3, float(c) + 0.3, ua - 0.02, ub2 + 0.02, 0.0, 0.6, dark, dark)
		if kaput_kedi:
			var um: float = (ua + ub2) * 0.5
			_b(sd, 4.85, 5.27, um - 0.1, um + 0.1, 0.9, 1.03, kcol, kcol.darkened(0.1))          # kıvrılmış gövde
			_b(sd, 4.72, 4.86, um - 0.08, um + 0.08, 0.9, 1.04, kcol.lightened(0.05), kcol)      # baş (cama yaslı)
			_b(sd, 4.9, 5.25, um + 0.1, um + 0.14, 0.9, 0.94, kcol.darkened(0.15), kcol.darkened(0.15))   # kuyruk
			_animal(5.05, um, false)
		return
	_b(sd, 1.55, 3.3, 0.8, 5.1, 0.28, 0.9, col, col.darkened(0.08))
	_solid(1.55, 3.3, 0.8, 5.1)
	_b(sd, 1.67, 3.18, 1.9, 3.9, 0.9, 1.42, glass, glass)
	_b(sd, 1.69, 3.16, 1.95, 3.85, 1.42, 1.48, col, col)
	for u in [1.4, 4.4]:
		_b(sd, 1.53, 3.32, float(u) - 0.3, float(u) + 0.3, 0.0, 0.6, dark, dark)
	if kaput_kedi:
		_b(sd, 2.32, 2.52, 4.1, 4.52, 0.9, 1.03, kcol, kcol.darkened(0.1))
		_b(sd, 2.34, 2.5, 3.96, 4.1, 0.9, 1.04, kcol.lightened(0.05), kcol)
		_b(sd, 2.52, 2.56, 4.15, 4.5, 0.9, 0.94, kcol.darkened(0.15), kcol.darkened(0.15))
		_animal(2.42, 4.3, false)


# Motosiklet / kurye motoru: kaldırımda binaya paralel; arada bir arkada kırmızı kurye kutusu.
func _moto(sd: SurfaceTool, u0: float) -> void:
	var cols: Array = [Color(0.8, 0.1, 0.1), Color(0.1, 0.1, 0.1), Color(0.9, 0.9, 0.88), Color(0.15, 0.3, 0.6)]
	var col: Color = cols[rng.randi() % cols.size()]
	var dark: Color = Color(0.07, 0.07, 0.07)
	var c0: float = 0.55
	_solid(c0 - 0.1, c0 + 0.18, u0 + 0.1, u0 + 1.8)
	_b(sd, c0, c0 + 0.08, u0 + 0.1, u0 + 0.6, WALK_Y, WALK_Y + 0.55, dark, dark)
	_b(sd, c0, c0 + 0.08, u0 + 1.3, u0 + 1.8, WALK_Y, WALK_Y + 0.55, dark, dark)
	_b(sd, c0 - 0.1, c0 + 0.18, u0 + 0.45, u0 + 1.45, WALK_Y + 0.35, WALK_Y + 0.7, col, col.darkened(0.1))
	_b(sd, c0 - 0.1, c0 + 0.18, u0 + 0.95, u0 + 1.5, WALK_Y + 0.7, WALK_Y + 0.82, dark, dark)
	_b(sd, c0 - 0.3, c0 + 0.38, u0 + 0.3, u0 + 0.36, WALK_Y + 1.0, WALK_Y + 1.05, dark, dark)
	_b(sd, c0, c0 + 0.08, u0 + 0.3, u0 + 0.38, WALK_Y + 0.5, WALK_Y + 1.0, dark, dark)
	if rng.randf() < 0.35:
		_b(sd, c0 - 0.22, c0 + 0.3, u0 + 1.4, u0 + 1.9, WALK_Y + 0.82, WALK_Y + 1.3, Color(0.85, 0.15, 0.2), Color(0.75, 0.12, 0.16))


# Sokak kedileri (oturan / yatan) + mama ve su kabı; arada bir tahta kedi evi.
func _cats(sd: SurfaceTool, u0: float, n: int) -> void:
	_animal(0.5, u0 + 1.0, false)
	for i in n:
		var col: Color = CAT_COLS[rng.randi() % CAT_COLS.size()]
		var c: float = 0.2 + rng.randf() * 0.7
		var u: float = u0 + 0.2 + rng.randf() * 1.4
		var y: float = WALK_Y
		if rng.randf() < 0.5:
			# oturan kedi
			_b(sd, c, c + 0.18, u, u + 0.24, y, y + 0.26, col, col.darkened(0.1))
			_b(sd, c + 0.01, c + 0.17, u + 0.02, u + 0.18, y + 0.26, y + 0.4, col.lightened(0.05), col)
			_b(sd, c + 0.02, c + 0.06, u + 0.05, u + 0.09, y + 0.4, y + 0.46, col, col)
			_b(sd, c + 0.12, c + 0.16, u + 0.05, u + 0.09, y + 0.4, y + 0.46, col, col)
			_b(sd, c + 0.07, c + 0.11, u + 0.24, u + 0.5, y, y + 0.04, col.darkened(0.15), col.darkened(0.15))
		else:
			# yatan kedi (güneşlenen)
			_b(sd, c, c + 0.2, u, u + 0.42, y, y + 0.14, col, col.darkened(0.1))
			_b(sd, c + 0.02, c + 0.18, u + 0.42, u + 0.56, y, y + 0.16, col.lightened(0.05), col)
			_b(sd, c + 0.15, c + 0.42, u + 0.02, u + 0.06, y, y + 0.04, col.darkened(0.15), col.darkened(0.15))
	if _reg:
		FLIFE.add_bowl(_w(0.21, u0 + 1.89), _w(0.21, u0 + 2.14))   # v302 mama_kabi3d: boş kabı doldur
	_b(sd, 0.12, 0.3, u0 + 1.8, u0 + 1.98, WALK_Y, WALK_Y + 0.06, Color(0.2, 0.4, 0.85), Color(0.18, 0.36, 0.78))
	_b(sd, 0.14, 0.28, u0 + 1.82, u0 + 1.96, WALK_Y + 0.06, WALK_Y + 0.065, Color(0.4, 0.26, 0.14), Color(0.4, 0.26, 0.14))
	_b(sd, 0.12, 0.3, u0 + 2.05, u0 + 2.23, WALK_Y, WALK_Y + 0.06, Color(0.85, 0.25, 0.2), Color(0.78, 0.22, 0.18))
	_b(sd, 0.14, 0.28, u0 + 2.07, u0 + 2.21, WALK_Y + 0.06, WALK_Y + 0.065, Color(0.5, 0.65, 0.75), Color(0.5, 0.65, 0.75))
	if rng.randf() < 0.25:
		var wood: Color = Color(0.58, 0.42, 0.26)
		_b(sd, 0.02, 0.55, u0 - 0.6, u0 - 0.05, WALK_Y, WALK_Y + 0.45, wood.lightened(0.05), wood)
		_b(sd, -0.02, 0.6, u0 - 0.64, u0 - 0.01, WALK_Y + 0.45, WALK_Y + 0.5, Color(0.45, 0.2, 0.15), Color(0.4, 0.18, 0.13))
		_face(sd, 0.56, u0 - 0.45, u0 - 0.2, WALK_Y + 0.05, WALK_Y + 0.3, Color(0.08, 0.06, 0.05))


# Yatan sokak köpeği (kulağında sarı belediye küpesi) + mama kabı.
func _dog(sd: SurfaceTool, u0: float) -> void:
	var col: Color = Color(0.78, 0.66, 0.45) if rng.randf() < 0.6 else Color(0.18, 0.16, 0.14)
	var c: float = 0.25
	var u: float = u0 + 0.2
	_animal(0.45, u0 + 0.8, true)
	var y: float = WALK_Y
	_b(sd, c, c + 0.36, u, u + 0.85, y, y + 0.28, col, col.darkened(0.1))
	_b(sd, c + 0.04, c + 0.32, u + 0.85, u + 1.13, y, y + 0.24, col.lightened(0.05), col)
	_b(sd, c + 0.12, c + 0.24, u + 1.13, u + 1.25, y, y + 0.12, col.darkened(0.2), col.darkened(0.2))
	_b(sd, c + 0.02, c + 0.08, u + 0.95, u + 1.05, y + 0.24, y + 0.3, col.darkened(0.15), col.darkened(0.15))
	_b(sd, c + 0.0, c + 0.04, u + 0.98, u + 1.03, y + 0.2, y + 0.26, Color(0.98, 0.82, 0.1), Color(0.98, 0.82, 0.1))
	_b(sd, c + 0.15, c + 0.21, u - 0.35, u, y, y + 0.06, col.darkened(0.1), col.darkened(0.1))
	_b(sd, 0.75, 0.97, u0 + 1.0, u0 + 1.22, WALK_Y, WALK_Y + 0.07, Color(0.6, 0.6, 0.62), Color(0.55, 0.55, 0.57))
	_b(sd, 0.77, 0.95, u0 + 1.02, u0 + 1.2, WALK_Y + 0.07, WALK_Y + 0.075, Color(0.42, 0.28, 0.15), Color(0.42, 0.28, 0.15))
	if _reg:
		FLIFE.add_dog_bowl(_w(0.86, u0 + 1.11), _w(c + 0.18, u + 1.0))   # v312 mama_kabi3d: boş köpek kabı

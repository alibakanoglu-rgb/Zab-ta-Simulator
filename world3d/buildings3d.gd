extends RefCounted
# H1 (v31): Tipolojili bina gövdeleri. city3d.gd her bina (BUILD) karosunu buraya yollar.
# Tipler: apartman (cumba/balkon, kapalı balkon, kırma çatı), eski ev (Fatih/Balat: renkli cephe,
# çıkma, kiremit beşik çatı), 19. yy taş apartman (Beyoğlu: yüksek kat, korniş, Fransız balkon),
# kaçak kat / gecekondu (tuğla, filiz demirli tepe), plaza (cam cephe, yalnız büyük yol kenarında).
# Semt stili (tiles.png B kanalı) tip karışımını seçer. Komşu bina daha alçaksa aradaki yüz
# sağır kalkan duvarıdır (pencere yok). Duvar türü shader'a köşe alfasıyla gider (city.gdshader).
# KAPATMA: ENABLED = false → eski düz kutu binalar (city3d.gd içindeki eski yol).

const ENABLED: bool = true

const APT: int = 0
const OLD: int = 1
const STONE: int = 2
const KACAK: int = 3
const PLAZA: int = 4

# köşe alfası = duvar türü (city.gdshader ile aynı aralıklar)
const A_GLASS: float = 0.05
const A_OLD: float = 0.15
const A_STONE: float = 0.25
const A_BRICK: float = 0.35
const A_APT: float = 0.5
const A_BLANK: float = 0.6
const A_RAIL: float = 0.7
const A_TILE: float = 0.8

const TILE: float = 6.0
# [zemin kat yüksekliği, normal kat yüksekliği] tip sırasıyla (shader'daki G/F ile aynı)
const GF: Array = [[3.4, 3.0], [3.0, 2.8], [4.5, 3.8], [2.9, 2.8], [4.5, 3.6]]
# semt stili → [tip, birikimli olasılık]
const MIX: Array = [
	[[OLD, 0.45], [APT, 0.88], [KACAK, 0.95], [STONE, 1.0]],     # 0 tarihi yarımada
	[[STONE, 0.55], [APT, 0.90], [KACAK, 1.0]],                  # 1 Beyoğlu
	[[APT, 0.62], [STONE, 0.80], [OLD, 0.92], [KACAK, 1.0]],     # 2 Kadıköy
	[[KACAK, 0.5], [APT, 1.0]],                                  # 3 kenar mahalle
	[[APT, 1.0]],                                                # 4 Ege kasabası
	[[APT, 0.92], [KACAK, 1.0]]]                                 # 5 güney apartmanları
const PLAZA_P: Array = [0.0, 0.0, 0.03, 0.08, 0.0, 0.18]        # 3x3 karoluk hücre plaza olur mu (v421: tarihi Beyoğlu 0.12 → 0, Kadıköy 0.15 → 0.03)
const APT_FLOORS: Array = [[3, 3], [4, 4], [4, 4], [2, 3], [0, 2], [4, 5]]   # [taban üst kat, aralık]

const OLD_PAL: Array = [Color(0.80, 0.36, 0.29), Color(0.92, 0.76, 0.38), Color(0.47, 0.62, 0.72),
	Color(0.56, 0.68, 0.50), Color(0.89, 0.62, 0.48), Color(0.58, 0.44, 0.34), Color(0.87, 0.82, 0.72)]
const STONE_PAL: Array = [Color(0.86, 0.80, 0.68), Color(0.78, 0.72, 0.62), Color(0.72, 0.66, 0.58),
	Color(0.83, 0.71, 0.58), Color(0.70, 0.70, 0.68)]
const BRICK_PAL: Array = [Color(0.66, 0.36, 0.26), Color(0.60, 0.32, 0.24), Color(0.71, 0.43, 0.31)]
const GLASS_PAL: Array = [Color(0.30, 0.42, 0.50), Color(0.28, 0.38, 0.36), Color(0.42, 0.44, 0.46), Color(0.36, 0.40, 0.52)]
const TILE_PAL: Array = [Color(0.70, 0.34, 0.22), Color(0.62, 0.30, 0.20), Color(0.76, 0.42, 0.28)]
const NRM: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]

var city                       # city3d.gd
var _facade: Array = []        # city3d FACADE / PAL paletleri (döngüsel preload olmasın diye parametre)
var _pal: Array = []
var _type: PackedByteArray = PackedByteArray()
var _w: int = 0
var _h: int = 0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
const FL = preload("res://world3d/facade_life3d.gd")   # v32 cephe hayatı (FL.ENABLED ile kapanır)
const BG = preload("res://world3d/balkon_golge3d.gd")   # v284
var _fl = null
const SEMT = preload("res://world3d/semt3d.gd")      # v48 H10 semt kimlikleri (SEMT.ENABLED)
const PC = preload("res://world3d/parcels3d.gd")      # v35 H1b parseller, köşe pahı, duvar reklamı (PC.ENABLED)
const KD = preload("res://world3d/kaide3d.gd")       # v60 H6c sabit bina tabanı + istinat kaidesi (KD.ENABLED)
const TA = preload("res://world3d/tas_apartman3d.gd")  # v98 Ö3 Beyoğlu taş apartmanı balkonları, köşe kuşağı (TA.ENABLED)
const YP = preload("res://world3d/yipranma3d.gd")    # v99 Ö3 Tarlabaşı yıpranması (YP.ENABLED)
const KTS = preload("res://world3d/kose_tasi3d.gd")   # v417 köşe taşı dişlemesi (KTS.ENABLED)
const KT = preload("res://world3d/kesme_tas3d.gd")   # v345 kesme taş blok derzi (KT.ENABLED)
const MO = preload("res://world3d/moda3d.gd")        # v100 Ö3 Kadıköy/Moda apartmanı (MO.ENABLED)
const KB = preload("res://world3d/kapali_balkon3d.gd")  # v101 Ö3 Beşiktaş kapalı cam balkon (KB.ENABLED)
const AE = preload("res://world3d/ahsap_ev3d.gd")    # v102 Ö3 Üsküdar ahşap evi (AE.ENABLED)
const CS = preload("res://world3d/carsi3d.gd")       # v103 Ö3 Eminönü çarşı zemin katı (CS.ENABLED)
const KO = preload("res://world3d/kose3d.gd")        # v104 Ö3b kavisli köşe balkonu, Üsküdar köşe cumbası (KO.ENABLED)
const CB = preload("res://world3d/cumba3d.gd")       # v96 Ö3 Balat cumbası, zemin kat, palet (CB.ENABLED)
const KC = preload("res://world3d/kapalicarsi_dis3d.gd")   # v393 Kapalıçarşı (KC.ENABLED)
const BD = preload("res://world3d/baca_dumani3d.gd")  # v204 çatı bacaları + duman (BD.ENABLED)
const BK = preload("res://world3d/bina_kimlik3d.gd")  # v479 gerçek haritada OSM binası başına tek kimlik + kırma çatı (BK.ENABLED)
var _bk = null
var _tx: int = 0               # v479: işlenen karo (kırma çatı için)
var _ty: int = 0
var _pc = null
var _part: bool = false        # bu karo parselin ikinci yarısı mı (giriş kapısı çapada)
var _pdir: int = 0             # parsel eşinin yönü (parcels3d.partner_dir)
var _ah: float = 0.0           # parsel başına sabit rastgele sayı (iki yarı aynı kiremidi seçsin)
var _x0: float = 0.0           # işlenen karonun köşesi
var _z0: float = 0.0
var _kb: float = 0.0           # v60: bu karonun sabit taban yüksekliği (kaide3d)
var _moda: bool = false        # v100: Moda apartmanı (moda3d; yatay pencere, orta balkon, kafe)
var _kp: float = 0.25          # v101: kapalı balkon olasılığı (kapali_balkon3d)
var _wood: bool = false        # v102: Üsküdar ahşap evi (ahsap_ev3d)
var _wood_ax: int = 0
var _wood_ay: int = 0
var _round: bool = false       # v104: pahlı köşede kavisli balkon (kose3d)
var _carsi: bool = false       # v103: çarşı dükkânı zemin katı (carsi3d)
var tente_zemin: Array = []     # v308 kaldırım tente gölgesi köşeleri (balkon_golge3d.tente doldurur)
var _worn: bool = false        # v99: yıpranmış cephe (yipranma3d; facade_life çamaşır sıklığı)


func _init(c, facade: Array, pal: Array) -> void:
	city = c
	_fl = FL.new(self)
	_pc = PC.new(self)
	_bk = BK.new()
	_facade = facade
	_pal = pal


# v441 gerçek ölçekli İstanbul: <bölge>/bina.png (tools/harita/uret.py) — R kat (OSM building:levels ya da height/3; 0 bilinmiyor),
# G sınıf (5 gökdelen, 6 yüksek, 8 dini, 3 kamu ...), B bayrak (16 Kapalıçarşı). Kat bilinmeyen yapı semt stiline göre tahmini çizilir.
# KAPATMA: BINA_ON = false → eski tamamen prosedürel kat/tipoloji.
const BINA_ON: bool = true
var _bina: Image = null


func _bina_px(tx: int, ty: int) -> Color:
	if _bina == null or tx < 0 or ty < 0 or tx >= _bina.get_width() or ty >= _bina.get_height():
		return Color(0, 0, 0)
	return _bina.get_pixel(tx, ty)


func reset(w: int, h: int) -> void:
	_w = w
	_h = h
	_bina = null
	if BINA_ON:
		var bp: String = Game.rpath("bina.png")
		if FileAccess.file_exists(bp) or ResourceLoader.exists(bp):
			_bina = Game.veri_resmi("bina.png")       # v444: içe aktarma ayarından bağımsız (game_state.veri_resmi)
			if _bina != null and (_bina.get_width() != w or _bina.get_height() != h):
				_bina = null
	_type.resize(w * h)
	_type.fill(255)
	_bk.reset(city, w, h, _bina != null)                # v479: gerçek haritada bina kimliği
	if _bk.on:
		_pc.reset(0, 0)                               # parsel çapası = bina kökü (parcels3d.anchor), ızgara gerekmez
	else:
		_pc.reset(w, h)
	KD.reset(city, _pc, w, h)
	BD.sifirla()


# Karonun bina tipi (önbellekli; aynı karo her zaman aynı tipi alır).
func kind_of(tx: int, ty: int) -> int:
	if tx < 0 or ty < 0 or tx >= _w or ty >= _h:
		return APT
	if KC.icinde(tx, ty):
		return STONE                            # v393: Kapalıçarşı tek katlı taş dükkân sırası
	if KC.yakin(tx, ty):
		return STONE                            # v421: çarşı çevresi alçak taş han sırası
	var i: int = ty * _w + tx
	var v: int = _type[i]
	if v != 255:
		return v
	if _bk.on:
		var kv: Vector2i = _bk.kok_v(tx, ty)
		if kv.x != tx or kv.y != ty:
			v = kind_of(kv.x, kv.y)             # v479: bütün bina kökün tipini alır
			_type[i] = v
			return v
	v = _pick(tx, ty)
	if _bina != null:
		var sn: int = int(round(_bina_px(tx, ty).g * 255.0))
		if sn == 5 or sn == 6:
			v = PLAZA                           # v441: OSM'de 9+ kat / 27+ m: cam-beton yüksek yapı
		elif v == PLAZA:
			v = APT                             # v441: gerçek verisi alçak olan yere prosedürel kule yok
		elif sn == 8 or sn == 3:
			v = STONE                           # v441: dinî ve kamu yapısı kesme taş
		elif (int(round(_bina_px(tx, ty).b * 255.0)) & 32) != 0:
			v = STONE                           # v443: tarihî parsel (saray, müze, külliye) içindeki yapı
		_type[i] = v
		return v
	if PC.ENABLED and v != PLAZA:
		var a: Vector2i = _pc.anchor(tx, ty)
		if a.x != tx or a.y != ty:
			v = _pick(a.x, a.y)
	_type[i] = v
	return v


func _pick(tx: int, ty: int) -> int:
	var sty: int = city._st(tx, ty)
	var pp: float = PLAZA_P[sty]
	var sm: Dictionary = SEMT.at(tx, ty)
	if not sm.is_empty() and float(sm["plaza"]) >= 0.0:
		pp = float(sm["plaza"])
	if pp > 0.0:
		var cx: int = tx / 3
		var cy: int = ty / 3
		if city._hash(cx * 7 + 1, cy * 13 + 5) < pp and _road_near(cx * 3 - 1, cy * 3 - 1, cx * 3 + 3, cy * 3 + 3):
			return PLAZA
	var r: float = city._hash(tx + 101, ty + 37)
	var mix: Array = MIX[sty]
	if not sm.is_empty() and not (sm["mix"] as Array).is_empty():
		mix = sm["mix"]
	for e in mix:
		var ea: Array = e
		if r < float(ea[1]):
			return int(ea[0])
	return APT


func _road_near(x0: int, y0: int, x1: int, y1: int) -> bool:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			if city.t_at(x, y) == 5:            # ROAD
				return true
	return false


# Üst kat sayısı (zemin kat hariç).
func _floors(k: int, tx: int, ty: int) -> int:
	if KC.icinde(tx, ty):
		return 0                                # v393: Kapalıçarşı tek kat
	if KC.yakin(tx, ty):
		return 1 + city._g(tx, ty) % 2          # v421: çevredeki hanlar 1-2 üst kat (apartman çarşıya yapışmasın)
	if _bk.on:
		var kv: Vector2i = _bk.kok_v(tx, ty)    # v479: bütün bina kökün katını alır (kırıntı karolar dahil)
		tx = kv.x
		ty = kv.y
	if _bina != null:
		var kat: int = int(round(_bina_px(tx, ty).r * 255.0))
		if kat > 0:
			return clampi(kat - 1, 0, 60)       # v441: gerçek kat (zemin hariç üst kat)
		var sn2: int = int(round(_bina_px(tx, ty).g * 255.0))
		if sn2 == 7 or sn2 == 9:
			return city._g(tx, ty) % 2          # v443: katı bilinmeyen ulaşım (iskele, istasyon) / yardımcı yapı alçak kalır
		if (int(round(_bina_px(tx, ty).b * 255.0)) & 32) != 0:
			return 1 + city._g(tx, ty) % 2      # v443: tarihî parselde katı bilinmeyen yapı 2-3 kat (saray kanadı, medrese)
	if PC.ENABLED and k != PLAZA:
		var a: Vector2i = _pc.anchor(tx, ty)
		tx = a.x
		ty = a.y
	var g: int = city._g(tx, ty)
	match k:
		OLD:
			if AE.is_wood(city, tx, ty):
				return 1 + g % 2                       # v102 Üsküdar: alçak ahşap ev
			return 1 + g % 3
		STONE:
			return 3 + g % 3
		KACAK:
			return 1 + g % 3
		PLAZA:
			var ph: float = city._hash((tx / 3) * 5 + 3, (ty / 3) * 11 + 7)
			var smp: Dictionary = SEMT.at((tx / 3) * 3 + 1, (ty / 3) * 3 + 1)      # v113: hücre ortası (9 karo aynı kat)
			var pk: Array = smp.get("plaza_kat", []) if not smp.is_empty() else []
			if pk.size() == 2 and int(pk[1]) > 0:
				return int(pk[0]) + int(ph * float(pk[1]))                       # Şişli gökdelenleri (semtler.json)
			return 8 + int(ph * 9.0)
	var af: Array = APT_FLOORS[city._st(tx, ty)]
	var sm: Dictionary = SEMT.at(tx, ty)
	if not sm.is_empty() and (sm["kat"] as Array).size() == 2 and int(sm["kat"][1]) > 0:
		af = sm["kat"]
	return int(af[0]) + g % int(af[1])


func _top_extra(k: int) -> float:
	match k:
		APT:
			return 0.5          # parapet
		STONE:
			return 0.8          # korniş + attika
		PLAZA:
			return 1.0
	return 0.0


# Duvarların üst kotu (metre). Kamera çarpışması ve tabelalar bunu kullanır.
func height(tx: int, ty: int) -> float:
	var k: int = kind_of(tx, ty)
	var gf: Array = GF[k]
	return float(gf[0]) + float(_floors(k, tx, ty)) * float(gf[1]) + _top_extra(k)


# --- geometri yardımcıları ---
func _dk(c: Color, f: float) -> Color:
	return Color(c.r * f, c.g * f, c.b * f, c.a)


# v483: düz çatılı apartmanın çatı katı var mı (binaya sabit; dev binada yok).
func _cati_kati_var() -> bool:
	if not BK.CATI_KATI:
		return false
	var kv: Vector2i = _bk.kok_v(_tx, _ty)
	return _bk.boyut(_tx, _ty) <= 120 and city._hash(kv.x + 41, kv.y + 23) < 0.45


# v479: binaya sabit kiremit tonu (eski/yeni kiremit, yosun): aynı binanın bütün karoları aynı rengi alır.
func _kiremit(c: Color) -> Color:
	var f: float = 0.84 + 0.24 * _ah
	return Color(c.r * f, c.g * (f - 0.04 * _ah), c.b * (f - 0.06 * _ah), c.a)


func _wa(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, a)


func _q(s2: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	s2.set_color(col)
	s2.set_normal(n)
	s2.add_vertex(a)
	s2.add_vertex(b)
	s2.add_vertex(c)
	s2.add_vertex(a)
	s2.add_vertex(c)
	s2.add_vertex(d)


func _tri(s2: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
	s2.set_color(col)
	s2.set_normal(n)
	s2.add_vertex(a)
	s2.add_vertex(b)
	s2.add_vertex(c)


# Eksen hizalı kutu; bottom = alt yüz de çizilsin (sokaktan görünen çıkmalar).
func _box(s2: SurfaceTool, xa: float, za: float, xb: float, zb: float, y0: float, y1: float, top: Color, side: Color, bottom: bool) -> void:
	_q(s2, Vector3(xa, y1, za), Vector3(xb, y1, za), Vector3(xb, y1, zb), Vector3(xa, y1, zb), Vector3.UP, top)
	if bottom:
		_q(s2, Vector3(xa, y0, za), Vector3(xb, y0, za), Vector3(xb, y0, zb), Vector3(xa, y0, zb), Vector3.DOWN, _dk(side, 0.7))
	_q(s2, Vector3(xa, y0, za), Vector3(xa, y0, zb), Vector3(xa, y1, zb), Vector3(xa, y1, za), Vector3.LEFT, side)
	_q(s2, Vector3(xb, y0, za), Vector3(xb, y0, zb), Vector3(xb, y1, zb), Vector3(xb, y1, za), Vector3.RIGHT, side)
	_q(s2, Vector3(xa, y0, za), Vector3(xb, y0, za), Vector3(xb, y1, za), Vector3(xa, y1, za), Vector3.FORWARD, side)
	_q(s2, Vector3(xa, y0, zb), Vector3(xb, y0, zb), Vector3(xb, y1, zb), Vector3(xa, y1, zb), Vector3.BACK, side)


# Cephe yerel koordinatı → dünya: s kenarı (0 batı, 1 doğu, 2 kuzey, 3 güney), u cephe boyunca 0..6,
# d dışarı doğru uzaklık, y yükseklik.
func _p(s: int, u: float, d: float, y: float) -> Vector3:
	match s:
		0:
			return Vector3(_x0 - d, y, _z0 + u)
		1:
			return Vector3(_x0 + TILE + d, y, _z0 + u)
		2:
			return Vector3(_x0 + u, y, _z0 - d)
	return Vector3(_x0 + u, y, _z0 + TILE + d)


func _udir(s: int) -> Vector3:
	return Vector3(0, 0, 1) if s < 2 else Vector3(1, 0, 0)


# Cepheye yapışık kutu (balkon döşemesi, cumba, korniş...).
func _fb(s2: SurfaceTool, s: int, u0: float, u1: float, d0: float, d1: float, y0: float, y1: float, top: Color, side: Color, bottom: bool) -> void:
	var a: Vector3 = _p(s, u0, d0, y0)
	var b: Vector3 = _p(s, u1, d1, y1)
	_box(s2, minf(a.x, b.x), minf(a.z, b.z), maxf(a.x, b.x), maxf(a.z, b.z), y0, y1, top, side, bottom)


# Cepheye paralel düz yüz (d uzaklığında), dışa bakar.
func _fq(s2: SurfaceTool, s: int, u0: float, u1: float, d: float, y0: float, y1: float, col: Color) -> void:
	_q(s2, _p(s, u0, d, y0), _p(s, u1, d, y0), _p(s, u1, d, y1), _p(s, u0, d, y1), NRM[s], col)


# Demir korkuluk: ön + iki yan yüz. Shader parmaklık aralarını deler; COLOR.b üst kenarı taşır.
func _rail(s2: SurfaceTool, s: int, u0: float, u1: float, d: float, y0: float, y1: float) -> void:
	var col: Color = Color(0.13, 0.0, fposmod(y1, 4.0) / 4.0, A_RAIL)
	_fq(s2, s, u0, u1, d, y0, y1, col)
	var ud: Vector3 = _udir(s)
	_q(s2, _p(s, u0, 0.0, y0), _p(s, u0, d, y0), _p(s, u0, d, y1), _p(s, u0, 0.0, y1), -ud, col)
	_q(s2, _p(s, u1, 0.0, y0), _p(s, u1, d, y0), _p(s, u1, d, y1), _p(s, u1, 0.0, y1), ud, col)


# --- ana giriş: bir bina karosu ---
# st = ana mesh (gölgeli), sd = ayrıntı mesh'i (150 m ötesinde çizilmez, gölgesiz)
func build_tile(st: SurfaceTool, sd: SurfaceTool, tx: int, ty: int) -> void:
	var a0: int = _pc.ads.size()
	var an: Vector2i = _pc.anchor(tx, ty)
	var tohum: Vector2 = Vector2(city._hash(an.x * 3 + 17, an.y * 5 + 29), 1.0)   # v480: bina tohumu (derin pencere, cephe tonu)
	st.set_uv(tohum)
	if sd != st:
		sd.set_uv(tohum)
	_kb = KD.tile_begin(st, sd, tx, ty)             # v60: bütün karo tek tabanla kalkar (kaide3d)
	_build_tile(st, sd, tx, ty)
	KD.tile_end(st, sd, _pc.ads, a0, _kb)
	st.set_uv(Vector2.ZERO)
	if sd != st:
		sd.set_uv(Vector2.ZERO)


func _build_tile(st: SurfaceTool, sd: SurfaceTool, tx: int, ty: int) -> void:
	_x0 = float(tx) * TILE
	_z0 = float(ty) * TILE
	_tx = tx
	_ty = ty
	var ax: int = tx
	var ay: int = ty
	_pdir = 0
	if PC.ENABLED:
		var an: Vector2i = _pc.anchor(tx, ty)
		ax = an.x
		ay = an.y
		_pdir = _pc.partner_dir(tx, ty)
	_part = (not _pc.door_tile(tx, ty)) if PC.ENABLED else false     # v40: üçlü parselde giriş ortada
	if _bk.on:
		_part = not _bk.kapi(tx, ty)             # v479: binada tek giriş (sokağa bakan cephenin ortası)
	_ah = city._hash(ax + 5, ay + 9)
	rng.seed = ax * 92821 + ay * 68917 + 7
	var k: int = kind_of(tx, ty)
	var sty: int = city._st(tx, ty)
	var g: int = city._g(ax, ay)
	var n: int = _floors(k, tx, ty)
	var gf: Array = GF[k]
	var gh: float = float(gf[0])
	var fh: float = float(gf[1])
	var h: float = height(tx, ty)
	var wall: Color
	var wa: float = A_APT
	match k:
		OLD:
			wall = CB.wall_color(g, tx) if CB.ENABLED else OLD_PAL[(g + tx) % OLD_PAL.size()]
			_wood = AE.is_wood(city, ax, ay)
			_wood_ax = ax
			_wood_ay = ay
			if _wood:
				wall = AE.upper_color(city, ax, ay)
			wa = A_OLD
		STONE:
			wall = STONE_PAL[g % STONE_PAL.size()]
			wa = A_STONE
		KACAK:
			if rng.randf() < 0.6:
				wall = BRICK_PAL[g % BRICK_PAL.size()]
				wa = A_BRICK
			else:
				wall = Color(0.74, 0.72, 0.66).lerp(_facade[sty * 5 + (g / 5) % 5], 0.4)
		PLAZA:
			wall = GLASS_PAL[(tx / 3 + ty / 3) % GLASS_PAL.size()]
			wa = A_GLASS
		_:
			wall = _facade[sty * 5 + (g / 5) % 5]
			var sm: Dictionary = SEMT.at(ax, ay)
			if not sm.is_empty() and not (sm["palet"] as Array).is_empty():
				var pal: Array = sm["palet"]
				wall = pal[(g / 5 + ax + ay * 3) % pal.size()]
	if k == OLD and _wood:
		wa = wall.a
	elif k != OLD:
		_wood = false
	wall = _wa(wall * (0.95 + 0.08 * city._hash(ax, ay)), wa)
	_worn = YP.is_worn(self, k, ax, ay)
	_kp = KB.closed_p(ax, ay)
	_carsi = (not _moda) and CS.is_carsi(city, k, ax, ay)
	_moda = (not _worn) and MO.is_moda(self, k, ax, ay)
	if _moda:
		wall = MO.wall(self, ax, ay)
	_round = KO.is_round(city, ax, ay)
	if _worn:
		wall = YP.wall(wall, k)
	elif not _moda and KT.is_kesme(city, k, ax, ay):
		wall = KT.duvar(wall)                  # v345 kesme taş cephe (kesme_tas3d.gd ENABLED)
	var blank: Color = _wa(Color(wall.r, wall.g, wall.b).lerp(Color(0.70, 0.68, 0.64), 0.55), A_BLANK)
	if k == PLAZA:
		blank = wall
	_pc.begin(tx, ty, k, n)
	var hip: bool = k == APT and sty <= 2 and n >= 2 and city._hash(ax + 13, ay + 71) < (0.7 if _moda else 0.38) and not _pc.on
	if _bk.on:
		# v479: çatı kararı bütün binaya; kırma çatılı binada köşe pahı yok (çatı pahın üstünde havada kalmasın)
		hip = k == APT and sty <= 2 and n >= 2 and _bk.boyut(tx, ty) <= 160 and city._hash(ax + 13, ay + 71) < (0.75 if _moda else 0.5)
		if hip:
			_pc.on = false
	var pw_top: float = h - 0.5 if hip else h
	var roof: Color = _pal[sty * 5 + g % 5]
	roof = Color(roof.r, roof.g, roof.b).lerp(Color(0.55, 0.54, 0.52), 0.5)
	# kenarlar: sokağa bakan cephe mi, alçak komşuya bakan kalkan duvarı mı
	var street: Array = [false, false, false, false]
	for s in 4:
		var nv: Vector2i = NB[s]
		var nt: int = city.t_at(tx + nv.x, ty + nv.y)
		var off: float = KD.offset(tx, ty, tx + nv.x, ty + nv.y, _kb)   # v60: komşu tabanı farkı
		if city._is_build(nt):
			var nh: float = city.height_at(tx + nv.x, ty + nv.y) + off
			if nh < pw_top:
				city._side(st, _x0, _z0, _x0 + TILE, _z0 + TILE, maxf(nh, 0.0), pw_top, s, blank)
				if PC.ENABLED and k != PLAZA:
					_pc.maybe_ad(st, tx, ty, s, maxf(nh, 0.0), pw_top)
		else:
			street[s] = true
		if KD.needs(self, s, _kb, off, street[s]):
			KD.plinth(self, st, s, _kb)                   # v60: yokuş aşağı tarafta istinat kaidesi
	match k:
		OLD:
			_old(st, sd, street, gh, fh, n, h, wall)
		STONE:
			_stone(st, sd, street, gh, fh, n, h, wall, roof)
		KACAK:
			_kacak(st, sd, street, gh, fh, n, h, wall, roof)
		PLAZA:
			_plaza(st, sd, street, tx, ty, h, wall)
		_:
			_apt(st, sd, street, gh, fh, n, h, wall, roof, sty, hip)
	if k == STONE and not _moda:
		KTS.ekle(self, sd, street, gh, h, wall)  # v417 köşe taşı dişlemesi (kose_tasi3d.gd ENABLED)
	if BD.ENABLED and k != PLAZA:
		_baca(sd, k, h, hip, tx, ty)


# v204: Çatı bacası (kendi rastgelesiyle; bina üretiminin rng sırasını bozmaz). Tepe noktası baca_dumani3d'ye kaydedilir.
#  eski ev / kaçak: tuğla soba bacası + beton şapka; apartman: parapet kenarında 2-5 ince kombi borusu; taş: sıvalı ocak bacası.
func _baca(sd: SurfaceTool, k: int, h: float, hip: bool, tx: int, ty: int) -> void:
	var r0: float = city._hash(tx * 3 + 101, ty * 5 + 37)
	var r1: float = city._hash(tx * 7 + 11, ty * 3 + 203)
	var r2: float = city._hash(tx + 59, ty * 11 + 7)
	var olas: float = 0.3
	match k:
		OLD, KACAK:
			olas = 0.55
		STONE:
			olas = 0.4
		_:
			olas = 0.42
	if r0 >= olas:
		return
	var x: float = _x0 + 1.4 + r1 * 3.2
	var z: float = _z0 + 1.4 + r2 * 3.2
	var kaideli: bool = KD.on()
	if k == APT and not hip:
		# kombi bacaları: parapet kenarı boyunca dizili ince galvaniz borular, uçta T başlık
		var adet: int = 2 + int(r1 * 4.0)
		var gal: Color = Color(0.72, 0.73, 0.75)
		var kenar_x: bool = r2 < 0.5
		var x0: float = _x0 + 0.6 if kenar_x else x
		var z0: float = z if kenar_x else _z0 + 0.6
		var ust: float = h + 0.7
		for i in adet:
			var bx: float = x0 + (0.0 if kenar_x else float(i) * 0.45)
			var bz: float = z0 + (float(i) * 0.45 if kenar_x else 0.0)
			bx = minf(bx, _x0 + 5.4)
			bz = minf(bz, _z0 + 5.4)
			var uy: float = ust + 0.15 * float(i % 2)
			_box(sd, bx - 0.05, bz - 0.05, bx + 0.05, bz + 0.05, h - 0.5, uy, gal, _dk(gal, 0.85), false)
			_box(sd, bx - 0.12, bz - 0.06, bx + 0.12, bz + 0.06, uy, uy + 0.1, gal, _dk(gal, 0.8), false)
			if i == 0 or i == adet - 1:
				BD.ekle(Vector2i(tx * 8 + i, ty), Vector3(bx, uy + 0.15 + _kb, bz), BD.KOMBI, kaideli)
		return
	var taban: float = h - 0.6
	var tepe: float = h + 1.2
	if k == OLD or hip:
		taban = h
		tepe = h + (2.5 if k == OLD else 1.9)    # kiremit çatının mahyasını aşsın
		if _bk.on:
			var cy: float = _bk.cati_y(tx, ty, x, z, h if k == OLD else h - 0.5)   # v479: bina çatısının o noktadaki kotu
			taban = cy - 0.3
			tepe = cy + (1.4 if k == OLD else 1.1)
	var tug: Color = Color(0.55, 0.3, 0.22) if k != STONE else Color(0.78, 0.74, 0.66)
	if k == KACAK and r1 > 0.6:
		tug = Color(0.62, 0.6, 0.56)              # briket baca
	_box(sd, x - 0.25, z - 0.25, x + 0.25, z + 0.25, taban, tepe, _dk(tug, 0.9), tug, false)
	# taç bilezik + dört ayaklı beton şapka (eski evde sac külah)
	_box(sd, x - 0.3, z - 0.3, x + 0.3, z + 0.3, tepe, tepe + 0.08, Color(0.6, 0.6, 0.58), Color(0.55, 0.55, 0.53), false)
	var sapka: Color = Color(0.58, 0.58, 0.56) if k != OLD else Color(0.35, 0.36, 0.38)
	for q in 4:
		var qx: float = x + (-0.2 if q % 2 == 0 else 0.16)
		var qz: float = z + (-0.2 if q < 2 else 0.16)
		_box(sd, qx, qz, qx + 0.04, qz + 0.04, tepe + 0.08, tepe + 0.3, sapka, sapka, false)
	_box(sd, x - 0.36, z - 0.36, x + 0.36, z + 0.36, tepe + 0.3, tepe + 0.36, sapka, _dk(sapka, 0.85), false)
	BD.ekle(Vector2i(tx * 8, ty), Vector3(x, tepe + 0.4 + _kb, z), BD.SOBA if k != STONE else BD.KOMBI, kaideli)


# Düz çatı eşyaları: su deposu, güneş enerjili termosifon, çanak anten, merdiven kulesi.
func _roof_items(st: SurfaceTool, sd: SurfaceTool, h: float, wall: Color, tower: bool) -> void:
	rng.seed = int(_x0 * 7.0 + _z0 * 131.0) + 11       # parselin iki yarısında aynı depo tekrar etmesin
	if tower and rng.randf() < 0.55:
		var tc: Color = _wa(_dk(wall, 0.92), 1.0)
		var px: float = _x0 + 0.6 + rng.randf() * 2.6
		var pz: float = _z0 + 0.6 + rng.randf() * 2.6
		_box(st, px, pz, px + 2.2, pz + 2.4, h, h + 2.5, Color(0.5, 0.5, 0.5), tc, false)
	if rng.randf() < 0.6:
		var tank: Array = [Color(0.22, 0.42, 0.72), Color(0.62, 0.63, 0.65), Color(0.92, 0.92, 0.9)]
		var c: Color = tank[rng.randi() % 3]
		var tx2: float = _x0 + 0.5 + rng.randf() * 4.2
		var tz2: float = _z0 + 0.5 + rng.randf() * 4.2
		_box(sd, tx2, tz2, tx2 + 1.0, tz2 + 1.0, h, h + 1.15, c, _dk(c, 0.85), false)
	if rng.randf() < 0.4:
		# güneş paneli (güneye eğik) + üstünde yatık su tankı
		var sx: float = _x0 + 0.5 + rng.randf() * 3.4
		var sz: float = _z0 + 0.6 + rng.randf() * 3.2
		var pc: Color = Color(0.12, 0.17, 0.3)
		_q(sd, Vector3(sx, h + 0.3, sz + 1.1), Vector3(sx + 1.7, h + 0.3, sz + 1.1), Vector3(sx + 1.7, h + 1.1, sz), Vector3(sx, h + 1.1, sz), Vector3(0, 0.8, 0.6), pc)
		_box(sd, sx, sz - 0.5, sx + 1.7, sz, h + 1.0, h + 1.45, Color(0.9, 0.9, 0.88), Color(0.8, 0.8, 0.78), false)
		_box(sd, sx + 0.1, sz + 0.9, sx + 0.2, sz + 1.0, h, h + 0.3, pc, pc, false)
		_box(sd, sx + 1.5, sz + 0.9, sx + 1.6, sz + 1.0, h, h + 0.3, pc, pc, false)
	if rng.randf() < 0.5:
		_dish(sd, _x0 + 0.8 + rng.randf() * 4.4, h, _z0 + 0.8 + rng.randf() * 4.4)


# Çanak anten: kısa direk + eğik sekizgen çanak.
func _dish(sd: SurfaceTool, x: float, y: float, z: float) -> void:
	var c: Color = Color(0.86, 0.86, 0.84)
	_box(sd, x - 0.04, z - 0.04, x + 0.04, z + 0.04, y, y + 0.9, c, c, false)
	var ang: float = rng.randf() * TAU
	var nrm: Vector3 = Vector3(cos(ang) * 0.75, 0.66, sin(ang) * 0.75).normalized()
	var ax: Vector3 = nrm.cross(Vector3.UP).normalized()
	var ay: Vector3 = nrm.cross(ax).normalized()
	var ctr: Vector3 = Vector3(x, y + 1.0, z)
	for i in 8:
		var a0: float = float(i) * TAU / 8.0
		var a1: float = float(i + 1) * TAU / 8.0
		_tri(sd, ctr - nrm * 0.12, ctr + (ax * cos(a0) + ay * sin(a0)) * 0.42, ctr + (ax * cos(a1) + ay * sin(a1)) * 0.42, nrm, c)


# Kırma (dört yöne eğimli) kiremit çatı, saçaklı.
func _hip(st: SurfaceTool, h: float, rise: float, e: float, col: Color) -> void:
	var a: Vector3 = Vector3(_x0 - e, h, _z0 - e)
	var b: Vector3 = Vector3(_x0 + TILE + e, h, _z0 - e)
	var c: Vector3 = Vector3(_x0 + TILE + e, h, _z0 + TILE + e)
	var d: Vector3 = Vector3(_x0 - e, h, _z0 + TILE + e)
	var top: Vector3 = Vector3(_x0 + TILE / 2.0, h + rise, _z0 + TILE / 2.0)
	var dark: Color = _dk(col, 0.84)
	_tri(st, a, b, top, Vector3(0, 0.75, -0.66), col)
	_tri(st, b, c, top, Vector3(0.66, 0.75, 0), dark)
	_tri(st, c, d, top, Vector3(0, 0.75, 0.66), dark)
	_tri(st, d, a, top, Vector3(-0.66, 0.75, 0), col)


# Beşik çatı: along_x = mahya doğu-batı. e = kenar başına saçak [batı, doğu, kuzey, güney].
func _gable(st: SurfaceTool, h: float, rise: float, e: Array, o: Array, along_x: bool, col: Color, end: Color) -> void:
	var ex0: float = _x0 - float(o[0])
	var ex1: float = _x0 + TILE + float(o[1])
	var ez0: float = _z0 - float(o[2])
	var ez1: float = _z0 + TILE + float(o[3])
	var xa: float = _x0 - float(e[0])
	var xb: float = _x0 + TILE + float(e[1])
	var za: float = _z0 - float(e[2])
	var zb: float = _z0 + TILE + float(e[3])
	var dark: Color = _dk(col, 0.82)
	if along_x:
		var zm: float = _z0 + TILE / 2.0
		_q(st, Vector3(xa, h, za), Vector3(xb, h, za), Vector3(xb, h + rise, zm), Vector3(xa, h + rise, zm), Vector3(0, 0.75, -0.66), col)
		_q(st, Vector3(xa, h + rise, zm), Vector3(xb, h + rise, zm), Vector3(xb, h, zb), Vector3(xa, h, zb), Vector3(0, 0.75, 0.66), dark)
		_tri(st, Vector3(ex0, h, ez0), Vector3(ex0, h, ez1), Vector3(ex0, h + rise, zm), Vector3.LEFT, end)
		_tri(st, Vector3(ex1, h, ez0), Vector3(ex1, h, ez1), Vector3(ex1, h + rise, zm), Vector3.RIGHT, end)
	else:
		var xm: float = _x0 + TILE / 2.0
		_q(st, Vector3(xa, h, za), Vector3(xa, h, zb), Vector3(xm, h + rise, zb), Vector3(xm, h + rise, za), Vector3(-0.66, 0.75, 0), col)
		_q(st, Vector3(xm, h + rise, za), Vector3(xm, h + rise, zb), Vector3(xb, h, zb), Vector3(xb, h, za), Vector3(0.66, 0.75, 0), dark)
		_tri(st, Vector3(ex0, h, ez0), Vector3(ex1, h, ez0), Vector3(xm, h + rise, ez0), Vector3.FORWARD, end)
		_tri(st, Vector3(ex0, h, ez1), Vector3(ex1, h, ez1), Vector3(xm, h + rise, ez1), Vector3.BACK, end)


# (a) Apartman: zemin kat dükkân, kat silmesi, cumba ya da balkonlar (açık/kapalı), parapet ya da kırma çatı.
func _apt(st: SurfaceTool, sd: SurfaceTool, street: Array, gh: float, fh: float, n: int, h: float, wall: Color, roof: Color, sty: int, hip: bool) -> void:
	var trim: Color = Color(0.9, 0.89, 0.85)
	var slab: Color = Color(0.78, 0.77, 0.74)
	var wt: float = h - 0.5 if hip else h
	var entrance: bool = not _part
	for s in 4:
		if not street[s]:
			continue
		_pc.wall(st, s, wt, wall, gh)
		var cu0: float = 9.0
		var cu1: float = -9.0
		_fb(sd, s, 0.0, TILE, 0.0, 0.14, gh - 0.06, gh + 0.12, trim, _dk(trim, 0.85), true)
		if not hip:
			_fb(sd, s, _pc.lo(s), _pc.hi(s), -0.05, 0.12, h - 0.1, h + 0.06, trim, _dk(trim, 0.85), true)
		if n < 1:
			if FL.ENABLED:
				var nz0: Vector2 = _pc.no_zone(s, cu0, cu1)
				_fl.side(sd, s, APT, gh, fh, n, wt, sty, nz0.x, nz0.y, entrance, 0.0)
				BG.tente(self, st, s, _fl.tente, wall)   # v303 tente altı duvar gölgesi
				entrance = false
			continue
		var r: float = rng.randf()
		if _moda:
			r = 0.5 + 0.38 * r                         # v100: Moda'da cumba yok, hep balkon
		if sty <= 2 and n >= 2 and r < 0.4:
			# cumba: birinci kattan son kata kadar 0.9 m çıkma, iki pencereli
			var ctop: float = gh + float(n) * fh
			cu0 = _pc.ua(s, 1.5)
			cu1 = _pc.ub(s, 4.5)
			_fb(st, s, cu0, cu1, 0.0, 0.9, gh, ctop, _wa(roof, 1.0), wall, true)
			_fb(sd, s, cu0 - 0.15, cu1 + 0.15, 0.0, 1.05, ctop, ctop + 0.12, trim, _dk(trim, 0.85), true)
			CB.apt_brackets(self, sd, s, cu0, cu1, 0.9, gh)
			if BG.APT_CUMBA_ON:
				BG.alt(self, st, s, cu0, cu1, gh, wall, 0.9, BG.ALT_K)   # v303 apartman cumbası altı temas gölgesi
		elif r < 0.88:
			var full: bool = rng.randf() < (0.0 if _moda else 0.45)
			var u0: float = _pc.ua(s, 0.3 if full else 1.5)
			var u1: float = _pc.ub(s, 5.7 if full else 4.5)
			cu0 = u0
			cu1 = u1
			for i in n:
				var yb: float = gh + float(i) * fh
				if rng.randf() < (0.0 if _moda else _kp):
					# kapalı balkon (camekân): pencereli kutu
					if KB.ENABLED:
						KB.draw(self, st, sd, s, u0, u1, yb, fh, wall, slab)
					else:
						_fb(st, s, u0, u1, 0.0, 1.0, yb, yb + fh - 0.05, slab, wall, true)
				else:
					_fb(st, s, u0, u1, 0.0, 1.05, yb, yb + 0.15, slab, _dk(slab, 0.9), true)
					BG.ciz(self, st, s, u0, u1, yb, wall)   # v284 balkon altı/üstü temas gölgesi (balkon_golge3d.gd ENABLED)
					_rail(sd, s, u0 + 0.05, u1 - 0.05, 1.0, yb + 0.15, yb + 1.1)
					if FL.ENABLED:
						_fl.balcony(sd, s, u0, u1, yb)
		if FL.ENABLED:
			var nz: Vector2 = _pc.no_zone(s, cu0, cu1)
			_fl.side(sd, s, APT, gh, fh, n, wt, sty, nz.x, nz.y, entrance, 0.0)
			BG.tente(self, st, s, _fl.tente, wall)   # v303
			entrance = false
	if _round and _pc.on:
		KO.round_balconies(self, sd, gh, fh, n, slab, _moda)
		if BG.ENABLED and BG.KOSE_ON:
			KO.round_shadow(self, st, gh, fh, n, wall, BG.ALT_H, BG.ALT_K)   # v294 köşe balkonu altı temas gölgesi
	else:
		_pc.corner_balconies(sd, gh, fh, n, slab)
		BG.pah(self, st, gh, fh, n, wall)   # v300 pahlı köşe balkonu altı temas gölgesi (balkon_golge3d.gd PAH_ON)
	_pc.corner_shop(st, sd, gh, wall, _wa(GLASS_PAL[0], A_GLASS))
	if not hip:
		_pc.diag_band(sd, h - 0.1, h + 0.06, 0.12, trim, _dk(trim, 0.85), true)
	if hip:
		var tcol: Color = _wa(TILE_PAL[int(_ah * 3.0) % 3], A_TILE)
		if _bk.on:
			_bk.kirma(st, _tx, _ty, h - 0.5, _kiremit(tcol), 0.5, _wa(_dk(wall, 0.5), 1.0), _wa(trim, 1.0))   # v479 bina boyunca tek çatı
		elif _pdir > 0:
			_pc.hip_half(st, h - 0.5, 1.6, 0.4, tcol, _pdir)      # v35: iki karoya yayılan mahyalı çatı
		else:
			_hip(st, h - 0.5, 1.6, 0.4, tcol)
		if not _bk.on:
			_top(st, h - 0.5, roof)
	else:
		_pc.top(st, h - 0.4, roof)
		_parapet_back(st, street, h, wall)
		if _bk.on and n >= 3 and _cati_kati_var():
			_bk.cati_kati(st, _tx, _ty, h - 0.4, 2.9, wall, _wa(roof, 1.0))   # v483 geri çekilmiş çatı katı + teras
		elif not _pc.on:
			_roof_items(st, sd, h - 0.4, wall, n >= 3)


func _first(street: Array) -> int:
	for s in 4:
		if street[s]:
			return s
	return -1


func _top(st: SurfaceTool, y: float, col: Color) -> void:
	_q(st, Vector3(_x0, y, _z0), Vector3(_x0 + TILE, y, _z0), Vector3(_x0 + TILE, y, _z0 + TILE), Vector3(_x0, y, _z0 + TILE), Vector3.UP, _wa(col, 1.0))


# Çatı terasının içe bakan parapet yüzü (tepeden bakınca duvar kalınlığı görünsün).
func _parapet_back(st: SurfaceTool, street: Array, h: float, wall: Color) -> void:
	var inner: Color = _wa(_dk(wall, 0.8), 1.0)
	for s in 4:
		if street[s]:
			var u0: float = _pc.lo(s)
			var u1: float = _pc.hi(s)
			_fq(st, s, u0, u1, -0.2, h - 0.4, h, inner)
			_q(st, _p(s, u0, -0.2, h), _p(s, u1, -0.2, h), _p(s, u1, 0.0, h), _p(s, u0, 0.0, h), Vector3.UP, inner)
	_pc.parapet_diag(st, h, inner)


# (b) Eski ev (Fatih/Balat): renkli cephe, üst katlar 0.6 m çıkma + payandalar, kiremit beşik çatı.
func _old(st: SurfaceTool, sd: SurfaceTool, street: Array, gh: float, fh: float, n: int, h: float, wall: Color) -> void:
	var cikma: bool = n >= 1 and rng.randf() < 0.7
	var od: float = 0.6 if cikma else 0.0
	var e: Array = [0.0, 0.0, 0.0, 0.0]
	var o: Array = [0.0, 0.0, 0.0, 0.0]
	var wood: Color = Color(0.36, 0.25, 0.17)
	var any_ns: bool = false
	for s in 4:
		if not street[s]:
			continue
		e[s] = od + (AE.EAVE if _wood else 0.45)
		o[s] = od
		var ck: int = CB.plan(self, n)                 # v96: cumba kaç kat (0 yok)
		var cz0: float = CB.U0 if ck > 0 else 9.0
		var cz1: float = CB.U1 if ck > 0 else -9.0
		if FL.ENABLED:
			_fl.side(sd, s, OLD, gh, fh, n, h, 0, cz0, cz1, false, od)
		if s >= 2:
			any_ns = true
		if CB.ENABLED:
			CB.ground(self, st, sd, s, gh, AE.ground_color(city, _wood_ax, _wood_ay) if _wood else wall)
			CB.bands(self, sd, s, gh, fh, n, od)
			if ck > 0:
				CB.cumba(self, st, sd, s, gh, fh, n, h, od, ck, wall)
			if BG.CUMBA_ON and (cikma or ck > 0):
				# v289 çıkma/cumba altı temas gölgesi zemin kat cephesinde (balkon_golge3d.gd CUMBA_ON)
				var gb: Color = AE.ground_color(city, _wood_ax, _wood_ay) if _wood else wall
				var gp: Color = _wa(Color(gb.r, gb.g, gb.b) * 0.97, 1.0)
				if cikma:
					BG.alt(self, st, s, 0.0, TILE, gh, gp, od, 0.7, 0.012, false)
				else:
					BG.alt(self, st, s, CB.U0, CB.U1, gh, gp, CB.DEPTH, 0.6, 0.012, true)
		if not cikma:
			if CB.ENABLED:
				_fq(st, s, 0.0, TILE, 0.0, gh, h, wall)
			else:
				_fq(st, s, 0.0, TILE, 0.0, 0.0, h, wall)
			continue
		if not CB.ENABLED:
			_fq(st, s, 0.0, TILE, 0.0, 0.0, gh, wall)
		_fq(st, s, 0.0, TILE, od, gh, h, wall)
		# çıkmanın alt yüzü ve iki ucu
		var under: Color = _wa(_dk(wall, 0.6), 1.0)
		_q(st, _p(s, 0.0, 0.0, gh), _p(s, TILE, 0.0, gh), _p(s, TILE, od, gh), _p(s, 0.0, od, gh), Vector3.DOWN, under)
		var ud: Vector3 = _udir(s)
		_q(st, _p(s, 0.0, 0.0, gh), _p(s, 0.0, od, gh), _p(s, 0.0, od, h), _p(s, 0.0, 0.0, h), -ud, wall)
		_q(st, _p(s, TILE, 0.0, gh), _p(s, TILE, od, gh), _p(s, TILE, od, h), _p(s, TILE, 0.0, h), ud, wall)
		# ahşap payandalar
		for u in [0.4, 2.9, 5.4]:
			var uf: float = u
			_fb(sd, s, uf, uf + 0.2, 0.0, od, gh - 0.55, gh, wood, wood, true)
	if _wood and KO.ENABLED:
		KO.wood_corner(self, st, sd, street, gh, fh, n, h, od, wall)
	var tile: Color = _wa(TILE_PAL[rng.randi() % 3], A_TILE)
	var end: Color = _wa(wall, A_BLANK)
	if _bk.on:
		# v479: bütün binaya tek kırma çatı (eski konakların çoğu kırma çatılı); kiremit rengi binaya sabit
		tile = _kiremit(_wa(TILE_PAL[int(_ah * 3.0) % 3], A_TILE))
		_bk.kirma(st, _tx, _ty, h, tile, od + (AE.EAVE if _wood else 0.45), _wa(_dk(wall, 0.45), 1.0), _wa(_dk(wall, 0.8), 1.0))
	else:
		if _wood:
			for s in 4:
				if street[s] and ((s >= 2) == any_ns):
					var sa: int = 0 if s >= 2 else 2
					AE.soffit(self, sd, s, od, float(e[s]), float(e[sa]), float(e[sa + 1]), h)
		_gable(st, h, 1.7, e, o, any_ns, tile, end)
	if rng.randf() < (0.65 if CB.ENABLED else 0.35):
		# tuğla baca
		var bx: float = _x0 + 1.0 + rng.randf() * 3.5
		var bz: float = _z0 + 1.0 + rng.randf() * 3.5
		var by: float = h
		if _bk.on:
			by = _bk.cati_y(_tx, _ty, bx + 0.22, bz + 0.22, h) - 0.3
		_box(sd, bx, bz, bx + 0.45, bz + 0.45, by, by + 2.3, Color(0.5, 0.3, 0.24), Color(0.6, 0.34, 0.26), false)


# (c) 19. yy taş apartman (Beyoğlu): yüksek kat, kat silmeleri, Fransız balkonlar, büyük korniş, bazen cumba.
func _stone(st: SurfaceTool, sd: SurfaceTool, street: Array, gh: float, fh: float, n: int, h: float, wall: Color, roof: Color) -> void:
	var light: Color = _wa(Color(wall.r, wall.g, wall.b).lerp(Color(0.95, 0.93, 0.88), 0.45), 1.0)
	var slab: Color = _dk(light, 0.92)
	for s in 4:
		if not street[s]:
			continue
		_pc.wall(st, s, h, wall, gh)
		var ul: float = _pc.lo(s)
		var uh: float = _pc.hi(s)
		# büyük korniş (gölge atar) + dişli alt bant
		_fb(st, s, ul, uh, 0.0, 0.55, h - 0.75, h - 0.42, light, _dk(light, 0.88), true)
		_fb(sd, s, ul, uh, 0.0, 0.28, h - 0.98, h - 0.75, _dk(light, 0.95), _dk(light, 0.8), true)
		_fb(sd, s, 0.0, TILE, 0.0, 0.22, gh - 0.1, gh + 0.18, light, _dk(light, 0.85), true)
		for i in range(1, n):
			var yl: float = gh + float(i) * fh
			_fb(sd, s, ul, uh, 0.0, 0.1, yl - 0.05, yl + 0.1, light, _dk(light, 0.85), true)
		var cumba: bool = n >= 3 and rng.randf() < (0.6 if _worn else 0.3)
		var sc0: float = _pc.ua(s, 1.0)
		var sc1: float = _pc.ub(s, 5.0)
		if cumba:
			_fb(st, s, sc0, sc1, 0.0, 0.7, gh + fh, gh + float(n) * fh, light, wall, true)
			BG.alt(self, st, s, sc0, sc1, gh + fh, wall, 0.7, 0.62)   # v289 cumba altı temas gölgesi
		if FL.ENABLED:
			var nz: Vector2 = _pc.no_zone(s, sc0 if cumba else 9.0, sc1 if cumba else -9.0)
			_fl.side(sd, s, STONE, gh, fh, n, h - 1.0, 1, nz.x, nz.y, s == _first(street) and not _part, 0.0)
			BG.tente(self, st, s, _fl.tente, wall)   # v303
		if TA.ENABLED:
			TA.floors(self, sd, s, gh, fh, n, ul, uh, cumba, not _part, slab)
			TA.lightwells(self, sd, s, ul, uh, s == _first(street) and not _part)
			continue
		for i in n:
			if cumba and i > 0:
				break
			var wb: float = gh + float(i) * fh + 0.18 * fh
			for kk in 3:
				if i > 0 and kk != 1:
					continue
				if i > 0 and rng.randf() < 0.35:
					continue
				var cu: float = 1.0 + 2.0 * float(kk)
				if cu - 0.55 < ul or cu + 0.55 > uh:
					continue
				_fb(sd, s, cu - 0.55, cu + 0.55, 0.0, 0.38, wb - 0.14, wb, slab, _dk(slab, 0.85), true)
				_rail(sd, s, cu - 0.5, cu + 0.5, 0.36, wb, wb + 0.85)
	if TA.ENABLED:
		TA.corner(self, sd, gh, fh, n, slab)
		TA.crown(self, st, h, light)
	else:
		_pc.corner_balconies(sd, gh, fh, n, slab)
		BG.pah(self, st, gh, fh, n, wall)   # v300
	_pc.corner_shop(st, sd, gh, wall, _wa(GLASS_PAL[0], A_GLASS))
	_pc.diag_band(st, h - 0.75, h - 0.42, 0.55, light, _dk(light, 0.88), true)      # v40: köşegen korniş
	_pc.diag_band(sd, h - 0.98, h - 0.75, 0.28, _dk(light, 0.95), _dk(light, 0.8), true)
	_pc.top(st, h - 0.3, roof)
	_parapet_back(st, street, h, wall)
	# bacalar (Beyoğlu çatıları)
	for i in 2:
		var bx: float = _x0 + 0.6 + rng.randf() * 4.4
		var bz: float = _z0 + 0.6 + rng.randf() * 4.4
		if _pc.in_cut(bx, bz):
			continue
		_box(sd, bx, bz, bx + 0.6, bz + 0.5, h - 0.3, h + 1.2, _dk(light, 0.7), _dk(light, 0.8), false)
	if rng.randf() < 0.5:
		_dish(sd, _x0 + 1.0 + rng.randf() * 4.0, h - 0.3, _z0 + 1.0 + rng.randf() * 4.0)


# (e) Kaçak kat / gecekondu: tuğla ya da yamalı sıva, sıvasız balkon, yarım kalmış tepe katı: kolonlar + filiz demirler.
func _kacak(st: SurfaceTool, sd: SurfaceTool, street: Array, gh: float, fh: float, n: int, h: float, wall: Color, roof: Color) -> void:
	var conc: Color = Color(0.63, 0.62, 0.59)
	for s in 4:
		if not street[s]:
			continue
		_fq(st, s, 0.0, TILE, 0.0, 0.0, h, wall)
		if n >= 1 and rng.randf() < 0.45:
			_fb(st, s, 0.0, TILE, 0.0, 0.9, gh, gh + 0.18, conc, _dk(conc, 0.85), true)
		if FL.ENABLED:
			_fl.side(sd, s, KACAK, gh, fh, n, h, 3, 9.0, -9.0, s == _first(street) and not _part, 0.0)
	_top(st, h, roof.lerp(conc, 0.6))
	if rng.randf() < 0.75:
		# "bir kat daha çıkacağız": kolonlar ve paslı filiz demirleri
		var rust: Color = Color(0.42, 0.25, 0.17)
		var pts: Array = [0.15, 2.85, 5.55]
		for a in 3:
			for b in 3:
				if a == 1 and b == 1:
					continue
				var cx: float = _x0 + float(pts[a])
				var cz: float = _z0 + float(pts[b])
				_box(st, cx, cz, cx + 0.3, cz + 0.3, h, h + 2.5, conc, _dk(conc, 0.88), false)
				for r in 4:
					var rx: float = cx + (0.04 if r % 2 == 0 else 0.22)
					var rz: float = cz + (0.04 if r < 2 else 0.22)
					_box(sd, rx, rz, rx + 0.04, rz + 0.04, h + 2.5, h + 3.2 + 0.2 * rng.randf(), rust, rust, false)
		if rng.randf() < 0.6:
			# yarım örülmüş tuğla duvar
			var bc: Color = BRICK_PAL[rng.randi() % 3]
			var s2: int = rng.randi() % 4
			_fb(st, s2, 0.3, 5.7, -0.2, 0.0, h, h + 1.1, bc, bc, false)
	else:
		_roof_items(st, sd, h, wall, false)
	if rng.randf() < 0.6:
		var tank: Color = Color(0.22, 0.42, 0.72)
		var px: float = _x0 + 1.0 + rng.randf() * 3.0
		var pz: float = _z0 + 1.0 + rng.randf() * 3.0
		_box(sd, px, pz, px + 1.0, pz + 1.0, h, h + 1.1, tank, _dk(tank, 0.85), false)


# (d) Plaza: cam giydirme cephe, giriş saçağı, çatıda teknik kat ve anten.
func _plaza(st: SurfaceTool, sd: SurfaceTool, street: Array, tx: int, ty: int, h: float, wall: Color) -> void:
	var metal: Color = Color(0.62, 0.64, 0.66)
	for s in 4:
		if not street[s]:
			continue
		_fq(st, s, 0.0, TILE, 0.0, 0.0, h, wall)
		_fb(sd, s, 0.0, TILE, 0.0, 0.1, h - 0.3, h, metal, _dk(metal, 0.85), false)
		if rng.randf() < 0.5:
			_fb(st, s, 0.6, 5.4, 0.0, 2.2, 4.0, 4.3, metal, _dk(metal, 0.8), true)
	_top(st, h - 0.3, Color(0.4, 0.41, 0.42))
	if tx % 3 == 1 and ty % 3 == 1:
		_box(st, _x0 + 0.8, _z0 + 0.8, _x0 + 5.2, _z0 + 5.2, h - 0.3, h + 3.2, Color(0.45, 0.46, 0.47), _wa(metal, 1.0), false)
		_box(sd, _x0 + 2.9, _z0 + 2.9, _x0 + 3.1, _z0 + 3.1, h + 3.2, h + 9.0, Color(0.8, 0.2, 0.2), metal, false)
	elif rng.randf() < 0.4:
		var px: float = _x0 + 1.0 + rng.randf() * 2.5
		var pz: float = _z0 + 1.0 + rng.randf() * 2.5
		_box(sd, px, pz, px + 2.0, pz + 1.5, h - 0.3, h + 1.1, metal, _dk(metal, 0.85), false)


# v35: parça kurulurken boyanan duvar reklamlarının yazıları (city3d._build_chunk çağırır)
func ads_begin() -> void:
	_pc.ads_begin()
	tente_zemin = []                    # v308 parça başına kaldırım tente gölgesi (BG.tente doldurur)


# v308: parçanın tente kaldırım gölgelerini tek yarı saydam mesh olarak parent'a ekle.
func flush_tente_zemin(parent: Node3D) -> void:
	var mi: MeshInstance3D = BG.zemin_mesh(tente_zemin)
	tente_zemin = []
	if mi != null:
		parent.add_child(mi)


func flush_ads(parent: Node3D) -> void:
	_pc.make_labels(parent)

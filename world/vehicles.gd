extends Node2D
# Trafik: arabalar/taksi/dolmuş/otobüs caddelerde, tramvaylar raylarda, vapurlar hatlarında.
# Araçlar routes.json polylinelarını izler (sağdan akış), uçta geri döner.
# Oyuncu önündeyse durur ve ara sıra korna çalar (konuşma balonu).

signal honk(pos: Vector2, text: String)

const TEK_YON_ENABLED: bool = true   # v172: routes.json "tek": true → araçlar tek yönde (kapatınca eski iki yönlü akış)
const CULL := 1700.0
var tex: Texture2D = preload("res://art/vehicles.png")
var focus: Node2D
var lights                 # world/traffic_lights.gd (main bağlar; yoksa ışık yok)
var crossings              # world/crosswalks.gd (yaya geçidi)
var koridor                # v368 E1 world/tram_koridor.gd: tramvay önündeki yaya (main bağlar; yoksa eski davranış)
const PULL_PX: float = 12.0   # sirende sağa çekilme (≈1.5 m)
var siren                  # world/siren.gd: açıkken öndeki araçlar sağa çekilip durur
var ignore_focus: bool = false   # v65: oyuncu dolmuştayken araçlar onun için durmaz (world/dolmus.gd yazar)
var ek_engel: Dictionary = {}   # v265: anahtar → [px noktaları]; yolu kapatan mikser/tanker gibi duran araçlar (şerit konumuna göre)
var obstacles: Array = []   # v44: duran otobüs gibi geçici engeller (px noktaları); öndeki araç durur (world/durak_otobusu.gd yazar)
var paths: Array = []      # {pts: PackedVector2Array, cum: PackedFloat32Array, len, kind}
var vehicles: Array = []   # {path, s, dir, speed, src: Rect2, lane, wait, honk_cd}
const LOD = preload("res://world/trafik_lod.gd")   # v461 akıcılık: uzak araçlar seyrek + basit (LOD.ENABLED)
var yakin: Array = []      # v461: odağa YAKIN_PX içindeki araçlar (her kare yenilenir; taksi/dolmuş taramaları kullanır)
var _kare: int = 0
var lod_fp = null            # v461: LOD odağı (world3d yazar: oyuncu ya da hayalet kamera); yoksa focus
var tam: Array = []        # v464: tam benzetilen (yakın + acil) araçlar; world3d bunları çizer
var seyrek: Array = []     # v464: uzak araçlar (LOD.ilerlet)
var _sinif_t: float = 0.0
var _sinif_n: int = -1
var _rng := RandomNumberGenerator.new()

# vehicles.png atlas bölgeleri (hepsi yukarı bakar)
const CAR_SRC := [Rect2(0, 0, 24, 44), Rect2(24, 0, 24, 44), Rect2(48, 0, 24, 44), Rect2(72, 0, 24, 44), Rect2(96, 0, 24, 44), Rect2(120, 0, 24, 44)]
const DOLMUS_SRC := Rect2(0, 48, 28, 59)
const BUS_SRC := Rect2(28, 48, 29, 97)
const TRAM_SRC := Rect2(60, 48, 29, 150)
const NOSTALJI_SRC := Rect2(92, 48, 27, 71)
const VAPUR_SRC := Rect2(124, 48, 57, 151)
const ARABA_VAPUR_SRC := Rect2(124, 48, 57, 150)   # v68: araba vapuru (2D'de vapurla aynı görünür, 3D'de açık güverte)
const METROBUS_SRC := Rect2(28, 48, 29, 98)         # v80 U4b: körüklü metrobüs (2D'de otobüs gibi, 3D'de VM.metrobus)
const KERB_PULL: float = 1.7                       # v82: kaldırıma yanaşma (PULL_PX katı, ≈2.5 m)
const MB_CAR_LANES: Array = [75.0, 103.0]           # v80: D-100 koridorunda bariyer dışındaki iki araç şeridi (px, eksenden)
const EK_ENGEL_ON: bool = true   # v265: mikser/tanker şeridi kapatır, arkada kuyruk (false → içinden geçilir)
const ENGEL_KORNA := ["Çek şu kamyonu!", "Yol senin babanın mı!", "Beş dakika dedin, yarım saat oldu!", "DIIIIT!", "Ver şu betonu da gidelim!"]
const SK = preload("res://world/sonuk_kavsak.gd")      # v259 sönük kavşakta bekleme (ENABLED)
const AA = preload("res://world/acil_arac.gd")      # v85 U6b ambulans/itfaiyeye yol verme (ENABLED)
var kilit = preload("res://world/kavsak_kilit.gd").new()   # v115 Ö4d kavşak kilidi (kavsak_kilit.gd ENABLED)
const KORNA := ["DIIIT!", "Çeksene abi!", "Yol ver kardeşim!", "Zabıta bile olsan çekil!", "BİİİP!"]


func _init() -> void:
	kilit.vehicles = self


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rebuild()


func rebuild() -> void:
	paths.clear()
	vehicles.clear()
	kilit.reset()
	_rng.seed = 21
	for r in Game.routes:
		var k = String(r["k"])
		var id = String(r["id"])
		if k == "dis" or (k == "ray" and not (id in ["ray1", "ray6", "ray7"])):
			continue   # şehir dışı bağlantılar ve yer altı/füniküler hatlar çizilmez
		if (r.get("pts", []) as Array).size() < 2:
			continue   # v441: noktasız hat (gerçek haritada verisi olmayan bağlantı) araç taşımaz
		var pts = PackedVector2Array()
		for q in r["pts"]:
			pts.append(Vector2(float(q[0]), float(q[1])) * Game.WORLD_SCALE)
		var cum = PackedFloat32Array([0.0])
		for i in range(1, pts.size()):
			cum.append(cum[i - 1] + pts[i - 1].distance_to(pts[i]))
		paths.append({"pts": pts, "cum": cum, "len": cum[cum.size() - 1], "kind": k, "id": id, "araba": bool(r.get("araba", false)),
			"halic": bool(r.get("halic", false)), "tek": TEK_YON_ENABLED and bool(r.get("tek", false))})   # v172: tek yönlü yol   # v92: Haliç tipi küçük vapur (world3d/halic_vapur3d.gd)
		if k == "metrobus":
			# v80 U4b: aynı eksende bariyerin dışında iki şeritli araç trafiği (ayrı yollar: kuyruklar karışmasın)
			for li in MB_CAR_LANES.size():
				paths.append({"pts": pts, "cum": cum, "len": cum[cum.size() - 1], "kind": "yol", "id": "%s_y%d" % [id, li + 1],
					"araba": false, "mb": true, "lane": float(MB_CAR_LANES[li])})
	for pi in paths.size():
		var p: Dictionary = paths[pi]
		match String(p["kind"]):
			"metrobus":
				for j in 4:
					_add(pi, METROBUS_SRC, 92.0, 16.0)   # şeridi world/metrobus.gd her kare ayarlar
			"yol", "kopru":
				if bool(p.get("mb", false)):
					for j in int(float(p["len"]) / 700.0) + 2:
						var src2: Rect2 = CAR_SRC[_rng.randi() % CAR_SRC.size()]
						if _rng.randf() < 0.1:
							src2 = DOLMUS_SRC
						_add(pi, src2, _rng.randf_range(70.0, 110.0), float(p["lane"]))
				else:
					var n = int(float(p["len"]) / 900.0) + 2   # yol uzunluğuna göre araç sayısı
					for j in n:
						var src: Rect2 = CAR_SRC[_rng.randi() % CAR_SRC.size()]
						var roll = _rng.randf()
						if roll < 0.12:
							src = DOLMUS_SRC
						elif roll < 0.2:
							src = BUS_SRC
						_add(pi, src, _rng.randf_range(55.0, 90.0), 14.0)
			"ray":
				var tram_src = TRAM_SRC if String(p["id"]) == "ray1" else NOSTALJI_SRC
				var tl: float = 14.0 if String(p["id"]) == "ray1" else 0.0   # v107: T1 çift hat, yöne göre sağ ray (world3d/ray3d.gd)
				_add(pi, tram_src, 60.0, tl)
				if String(p["id"]) == "ray1":
					_add(pi, tram_src, 60.0, tl)
			"vapur":
				_add(pi, ARABA_VAPUR_SRC if bool(p.get("araba", false)) else VAPUR_SRC, 62.0 if bool(p.get("araba", false)) else 70.0, 0.0)


func _add(path_i: int, src: Rect2, speed: float, lane: float) -> void:
	var p: Dictionary = paths[path_i]
	var yon: float = 1.0 if bool(p.get("tek", false)) or _rng.randf() < 0.5 else -1.0   # v172: tek yönde hep ileri
	vehicles.append({"path": path_i, "s": _rng.randf() * float(p["len"]), "dir": yon,
		"speed": speed, "src": src, "lane": lane, "wait": 0.0, "honk_cd": 0.0})


# v464: araçları yakın (tam benzetim) / uzak (seyrek) diye ayırır; sıra numarası (_i) burada yazılır.
func _sinifla(lfp: Vector2) -> void:
	_sinif_t = LOD.SINIF_S
	_sinif_n = vehicles.size()
	tam.clear()
	seyrek.clear()
	for i in vehicles.size():
		var v: Dictionary = vehicles[i]
		v["_i"] = i
		if LOD.uzak(v, lfp) and not bool(v.get("acil", false)):
			seyrek.append(v)
		else:
			tam.append(v)


# Yol üzerinde s uzaklığındaki nokta ve yön
func _sample(p: Dictionary, s: float) -> Array:
	var pts: PackedVector2Array = p["pts"]
	var cum: PackedFloat32Array = p["cum"]
	for i in range(1, pts.size()):
		if s <= cum[i] or i == pts.size() - 1:
			var seg: float = cum[i] - cum[i - 1]
			var t = 0.0 if seg <= 0.0 else clampf((s - cum[i - 1]) / seg, 0.0, 1.0)
			return [pts[i - 1].lerp(pts[i], t), (pts[i] - pts[i - 1]).normalized()]
	return [pts[0], Vector2.UP]


func _process(delta: float) -> void:
	if Game.paused:
		return
	kilit.clock += delta
	var fp = focus.position if focus else Vector2.ZERO
	# aynı yolda aynı yöne giden araçlar: öndekine çarpmadan arkasında dursun (trafik sıkışması!)
	var by_path: Dictionary = {}
	var lod_on: bool = LOD.ENABLED and focus != null
	var lfp: Vector2 = lod_fp if lod_fp != null else fp
	_kare += 1
	yakin.clear()
	var liste: Array = vehicles
	if lod_on:
		# v464: yakın/uzak sınıflaması 0,5 sn'de bir (her kare 4.400 aracı gezmek yerine); uzaklar her kare 1/ADIM'i kayar
		_sinif_t -= delta
		if _sinif_t <= 0.0 or vehicles.size() != _sinif_n:
			_sinifla(lfp)
		liste = tam
		var n_u: int = seyrek.size()
		var j: int = _kare % LOD.ADIM
		while j < n_u:
			var vu: Dictionary = seyrek[j]
			LOD.ilerlet(self, vu, paths[int(vu["path"])], delta * float(LOD.ADIM))   # v461: uzakta yalnız yol boyunca kayar
			j += LOD.ADIM
	else:
		for i0 in vehicles.size():
			(vehicles[i0] as Dictionary)["_i"] = i0
	for v0 in liste:
		var key: int = int(v0["path"]) * 2 + (1 if float(v0["dir"]) > 0.0 else 0)
		if not by_path.has(key):
			by_path[key] = []
		(by_path[key] as Array).append(v0)
	var acil: Array = []
	for v1 in liste:
		if bool(v1.get("acil", false)):
			acil.append(v1)
	for v in liste:
		var p: Dictionary = paths[int(v["path"])]
		var smp = _sample(p, float(v["s"]))
		var pos: Vector2 = smp[0]
		v["_p"] = pos
		if LOD.ENABLED and focus != null and pos.distance_squared_to(lfp) < LOD.YAKIN_PX * LOD.YAKIN_PX:
			yakin.append(v)
		var sd: Vector2 = smp[1]
		var dir: Vector2 = sd * float(v["dir"])
		var is_acil: bool = bool(v.get("acil", false))
		v["honk_cd"] = maxf(0.0, float(v["honk_cd"]) - delta)
		# önünde oyuncu var mı (sadece kara araçları durur)
		var blocked = false
		var mbk: bool = String(p["kind"]) == "metrobus"     # v80: metrobüs bariyerli yolda; ışık, geçit, oyuncu/siren engeli yok
		var parked: bool = bool(v.get("park", false))   # v91: gece kaldırıma park etti (world/gece_trafik.gd)
		if focus and not ignore_focus and not parked and String(p["kind"]) != "vapur" and not mbk and pos.distance_to(fp) < 200.0:
			var rel = fp - pos
			var ahead = rel.dot(dir)
			var side = absf(rel.dot(Vector2(-dir.y, dir.x)))
			blocked = ahead > 0.0 and ahead < 60.0 and side < 16.0
			if blocked and float(v["honk_cd"]) <= 0.0:
				v["honk_cd"] = 4.0
				if String(p["kind"]) == "ray" and koridor != null:
					koridor.ring_player(pos)      # v368: vatman korna değil zil çalar
				else:
					honk.emit(pos, KORNA[_rng.randi() % KORNA.size()])
		if not blocked and not obstacles.is_empty() and String(p["kind"]) != "vapur" and String(p["kind"]) != "ray" and not mbk:   # v368: "tram" diye yol türü yok, tramvay duran otobüse takılıyordu
			for ob in obstacles:
				var orel: Vector2 = Vector2(ob) - pos
				var oah: float = orel.dot(dir)
				if oah > 0.0 and oah < 56.0 and absf(orel.dot(Vector2(-dir.y, dir.x))) < 18.0:
					blocked = true
					break
		if not blocked and EK_ENGEL_ON and not ek_engel.is_empty() and not mbk and not is_acil and (String(p["kind"]) == "yol" or String(p["kind"]) == "kopru"):
			var yan_v: Vector2 = Vector2(-dir.y, dir.x)
			var sp: Vector2 = pos + yan_v * -(float(v["lane"]) + float(v.get("pull", 0.0)) * PULL_PX)   # aracın şerit konumu
			for ka in ek_engel:
				for ob2 in ek_engel[ka]:
					var r2: Vector2 = Vector2(ob2) - sp
					var ah: float = r2.dot(dir)
					if ah > 0.0 and ah < 60.0 and absf(r2.dot(yan_v)) < 15.0:
						blocked = true
						break
				if blocked:
					break
			if blocked and float(v["honk_cd"]) <= 0.0 and focus != null and pos.distance_to(fp) < 360.0:
				v["honk_cd"] = 6.0 + _rng.randf() * 4.0
				if _rng.randf() < 0.5:
					honk.emit(pos, String(ENGEL_KORNA[_rng.randi() % ENGEL_KORNA.size()]))
		var hold: float = float(v.get("hold", 0.0))
		if hold > 0.0:
			v["hold"] = hold - delta           # v55: T1 durakta bekleme (world/tramvay.gd)
			blocked = true
		if not blocked and koridor != null and String(p["kind"]) == "ray" and koridor.tram_wait(v, pos, dir, delta):
			blocked = true                     # v368 E1: rayda yaya var, vatman zil çalıp bekler (en çok 6 sn)
		var pull_to: float = KERB_PULL if bool(v.get("kerb", false)) else 0.0   # v82: el kaldırılan taksi kaldırıma yanaşır (world/taksi_el.gd)
		if parked:
			blocked = true
			pull_to = KERB_PULL
		if siren != null and bool(siren.on) and String(p["kind"]) != "vapur" and not mbk and pos.distance_to(siren.main.car.position) < 300.0:
			var cfw: Vector2 = Vector2.UP.rotated(float(siren.main.car.rotation))
			var rel2: Vector2 = pos - Vector2(siren.main.car.position)
			var ah2: float = rel2.dot(cfw)
			if ah2 > 0.0 and ah2 < 260.0 and absf(rel2.dot(Vector2(-cfw.y, cfw.x))) < 60.0 and dir.dot(cfw) > 0.3:
				blocked = true                 # siren: öndeki araç sağa çekilip durur
				if String(p["kind"]) != "tram":
					pull_to = 1.0
		var yl: Array = AA.yield_for(v, String(p["kind"]), acil) if not mbk else []
		if not yl.is_empty():
			if bool(yl[0]):
				blocked = true                 # v85: arkadan gelen ambulansa/itfaiyeye yol ver
			if float(yl[1]) > pull_to or is_acil:
				pull_to = float(yl[1])
		v["pull"] = move_toward(float(v.get("pull", 0.0)), pull_to, delta * 1.2)
		if not blocked and lights != null and String(p["kind"]) != "vapur" and not mbk and not is_acil and lights.must_stop(pos, dir):
			blocked = true                     # kırmızı/sarı ışık
		if not blocked and SK.ENABLED and not is_acil and (String(p["kind"]) == "yol" or String(p["kind"]) == "kopru") and SK.bekle(self, v, pos, dir, delta):
			blocked = true                     # v259: ışığı sönük kavşakta bakınıp bekler (world/sonuk_kavsak.gd)
		if not blocked and crossings != null and String(p["kind"]) != "vapur" and not mbk and crossings.must_yield(pos, dir, String(p["kind"]) == "ray"):
			blocked = true                     # geçitte yaya var
		if not mbk and not parked and (String(p["kind"]) == "yol" or String(p["kind"]) == "kopru"):
			if kilit.check(v, int(v["path"]), blocked):
				blocked = true                 # v115: kavşağın içinde başka caddeden araç var
		if not blocked and String(p["kind"]) != "vapur":
			var my_s: float = float(v["s"])
			var my_dir: float = float(v["dir"])
			var gap_need: float = 168.0 if mbk else 52.0   # v80: körüklü metrobüs 18.5 m
			for o in by_path.get(int(v["path"]) * 2 + (1 if my_dir > 0.0 else 0), []):
				if is_same(o, v) or bool(o.get("park", false)):
					continue                   # v91: park etmiş araç kaldırım kenarında, şeridi kapatmaz
				if is_acil and not bool(o.get("acil", false)):
					continue                   # v85: acil araç kenara çekilenleri ortadan sollar
				var gap: float = (float(o["s"]) - my_s) * my_dir
				if gap > 0.0 and gap < gap_need and (bool(o.get("stopped", false)) or float(o["speed"]) <= float(v["speed"])):
					blocked = true
					break
		v["stopped"] = blocked
		if not blocked:
			var s = float(v["s"]) + float(v["dir"]) * float(v["speed"]) * delta
			if (s > float(p["len"]) or s < 0.0) and bool(p.get("tek", false)):
				s = 0.0                            # v172: tek yönlü yolun sonunda başa geçer (geri dönüp ters akmaz)
			elif s > float(p["len"]) or s < 0.0:
				v["dir"] = -float(v["dir"])
				s = clampf(s, 0.0, float(p["len"]))
			v["s"] = s
	if visible:
		queue_redraw()


func _draw() -> void:
	var fp = focus.position if focus else Vector2.ZERO
	# aynı yolda aynı yöne giden araçlar: öndekine çarpmadan arkasında dursun (trafik sıkışması!)
	var by_path: Dictionary = {}
	for v0 in vehicles:
		var key: int = int(v0["path"]) * 2 + (1 if float(v0["dir"]) > 0.0 else 0)
		if not by_path.has(key):
			by_path[key] = []
		(by_path[key] as Array).append(v0)
	for v in vehicles:
		var p: Dictionary = paths[int(v["path"])]
		var smp = _sample(p, float(v["s"]))
		var pos: Vector2 = smp[0]
		if focus and (absf(pos.x - fp.x) > CULL or absf(pos.y - fp.y) > CULL):
			continue
		var sd: Vector2 = smp[1]
		var dir: Vector2 = sd * float(v["dir"])
		pos += Vector2(-dir.y, dir.x) * -(float(v["lane"]) + float(v.get("pull", 0.0)) * PULL_PX)   # sağ şerit
		var src: Rect2 = v["src"]
		draw_set_transform(pos, dir.angle() + PI / 2.0, Vector2.ONE)
		draw_texture_rect_region(tex, Rect2(-src.size / 2.0, src.size), src)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# Bir aracın dünyadaki anlık konumu (oyuncu aracıyla çarpışma için).
func position_of(v: Dictionary) -> Vector2:
	var p: Dictionary = paths[int(v["path"])]
	if bool(p.get("mb", false)) or String(p["kind"]) == "metrobus" or bool(v.get("park", false)):
		return pose_of(v)[0]                  # v91: park eden araç kaldırım kenarında                  # v80: D-100 şeritleri eksenden uzak, şeritli konum
	var smp = _sample(p, float(v["s"]))
	return smp[0]


# 3D çizim için: aracın konumu (şerit kaydırması dahil) ve yön vektörü.
func pose_of(v: Dictionary) -> Array:
	var p: Dictionary = paths[int(v["path"])]
	var smp = _sample(p, float(v["s"]))
	var pos: Vector2 = smp[0]
	var sd: Vector2 = smp[1]
	var dir: Vector2 = sd * float(v["dir"])
	pos += Vector2(-dir.y, dir.x) * -(float(v["lane"]) + float(v.get("pull", 0.0)) * PULL_PX)
	if v.has("face"):
		dir = v["face"]                    # v64: vapur iskelede pruvası kıyıya bakar, kalkışta döner (world/vapur_hatti.gd)
	return [pos, dir]

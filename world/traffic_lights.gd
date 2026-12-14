extends Node
# Trafik ışıkları: trafik hatlarının (routes.json "yol"/"kopru") kesiştiği ya da birbirine bağlandığı
# noktalar kavşak sayılır. Tek bir global saat: 20 sn döngü, önce kuzey-güney, sonra doğu-batı yeşil.
# Araçlar (world/vehicles.gd) kırmızı/sarıda kavşağa ~1.5 karo kala durur. Çizim: world3d/traffic_lights3d.gd.
# Sorun çıkarsa: ENABLED = false → kavşak bulunmaz, araçlar eskisi gibi akar, direkler çizilmez.

const ENABLED: bool = true
const CYCLE: float = 20.0
const GREEN_T: float = 8.0           # yeşil süresi; ardından 2 sn sarı, sonra öbür eksen
const STOP_R: float = 84.0           # kavşak merkezine bu kadar kala dur (≈1.75 karo)
const STOP_WIN: float = 40.0         # durma penceresi (içeri girmiş araç devam eder)
const MERGE_D: float = 200.0
const T_JOIN: float = 150.0          # hat ucu başka hatta bu kadar yakınsa T kavşak
const GREEN: int = 0
const YELLOW: int = 1
const RED: int = 2

var traffic                          # world/vehicles.gd
# v249 elektrik kesintisi (world3d/kesinti_ek3d.gd yazar): bu daire içindeki kavşakların ışığı söner, araçlar
# kırmızıda durmaz; oyuncunun el işaretiyle yönettiği kavşak (YONETILEN) normal döngüye uyar.
static var SONUK_C: Vector2 = Vector2.ZERO        # px
static var SONUK_R: float = 0.0                   # px; 0 = kesinti yok
static var YONETILEN: Vector2 = Vector2(1e9, 1e9) # px


static func sonuk(jp: Vector2) -> bool:
	return SONUK_R > 0.0 and jp.distance_to(SONUK_C) < SONUK_R and jp.distance_to(YONETILEN) > 30.0


# direk (kaldırımdaki ışık direği, px) için yaklaşık sorgu: parıltı/yansıma katmanları kullanır
static func sonuk_direk(q: Vector2) -> bool:
	return SONUK_R > 0.0 and q.distance_to(SONUK_C) < SONUK_R and q.distance_to(YONETILEN) > 240.0


var junctions: Array = []            # {p: Vector2, poles: Array[Vector2]}
var _jgrid: Dictionary = {}          # v467: Vector2i(256 px hücre) → kavşak sıraları (must_stop yalnız yakın hücreler)
var _jgrid_n: int = -1
var _jgrid_rev: int = -1
const JG: float = 256.0
var revision: int = 0
var clock: float = 0.0
var _region: String = ""


func _process(delta: float) -> void:
	if not ENABLED:
		return
	if not Game.paused:
		clock = fmod(clock + delta, CYCLE)
	if traffic != null and _region != Game.region:
		_region = Game.region
		rebuild()


# axis 0: kuzey-güney (dikey hareket), 1: doğu-batı (yatay hareket)
func state(axis: int) -> int:
	var t: float = clock if axis == 0 else fmod(clock + CYCLE * 0.5, CYCLE)
	if t < GREEN_T:
		return GREEN
	if t < CYCLE * 0.5:
		return YELLOW
	return RED


static func axis_of(dir: Vector2) -> int:
	return 1 if absf(dir.x) > absf(dir.y) else 0


func must_stop(pos: Vector2, dir: Vector2) -> bool:
	if not ENABLED or junctions.is_empty():
		return false
	if state(axis_of(dir)) == GREEN:
		return false
	var side_v: Vector2 = Vector2(-dir.y, dir.x)
	# v467 akıcılık: eskiden her kırmızıdaki araç bütün kavşakları (gerçek haritada 338) geziyordu
	if _jgrid_n != junctions.size() or _jgrid_rev != revision:
		_jgrid_kur()
	for gy in range(int(floor((pos.y - 220.0) / JG)), int(floor((pos.y + 220.0) / JG)) + 1):
		for gx in range(int(floor((pos.x - 220.0) / JG)), int(floor((pos.x + 220.0) / JG)) + 1):
			var lst = _jgrid.get(Vector2i(gx, gy))
			if lst == null:
				continue
			for ji in lst:
				var jp: Vector2 = junctions[int(ji)]["p"]
				var rel: Vector2 = jp - pos
				if absf(rel.x) > 220.0 or absf(rel.y) > 220.0:
					continue
				var ahead: float = rel.dot(dir)
				if ahead > STOP_R and ahead < STOP_R + STOP_WIN and absf(rel.dot(side_v)) < 90.0:
					if sonuk(jp):
						continue
					return true
	return false


func _jgrid_kur() -> void:
	_jgrid.clear()
	_jgrid_n = junctions.size()
	_jgrid_rev = revision
	for i in junctions.size():
		var p: Vector2 = junctions[i]["p"]
		var k: Vector2i = Vector2i(int(floor(p.x / JG)), int(floor(p.y / JG)))
		if not _jgrid.has(k):
			_jgrid[k] = []
		(_jgrid[k] as Array).append(i)


static func _seg_hit(p1: Vector2, p2: Vector2, p3: Vector2, p4: Vector2) -> Variant:
	var r: Vector2 = p2 - p1
	var s: Vector2 = p4 - p3
	var d: float = r.cross(s)
	if absf(d) < 0.000001:
		return null
	var t: float = (p3 - p1).cross(s) / d
	var u: float = (p3 - p1).cross(r) / d
	if t >= -0.02 and t <= 1.02 and u >= -0.02 and u <= 1.02:
		return p1 + r * t
	return null


static func _seg_dist(q: Vector2, a: Vector2, b: Vector2) -> float:
	return q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b))


func _add(q: Vector2) -> void:
	for j in junctions:
		var jp: Vector2 = j["p"]
		if jp.distance_to(q) < MERGE_D:
			return
	var t: int = Game.tile_type(q)
	if t != 5 and t != 7:           # ray/simge üstündeki kesişmeler (alt/üst geçit) sayılmaz
		return
	# direkler: dört çapraz yönde yolun bittiği ilk kaldırım noktası
	var poles: Array = []
	for dv in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
		var dn: Vector2 = (dv as Vector2).normalized()
		var d: float = 12.0
		while d < 220.0:
			var tt: int = Game.tile_type(q + dn * d)
			if tt != 5 and tt != 7:
				break
			d += 12.0
		if d < 220.0 and Game.is_land(q + dn * (d + 6.0)):
			poles.append(q + dn * (d + 6.0))
	junctions.append({"p": q, "poles": poles})


func rebuild() -> void:
	junctions.clear()
	revision += 1
	if not ENABLED or traffic == null:
		return
	var lines: Array = []
	for p in traffic.paths:
		var k: String = String(p["kind"])
		if k == "yol" or k == "kopru":
			lines.append(p["pts"])
	for i in lines.size():
		var a: PackedVector2Array = lines[i]
		if a.size() < 2:
			continue
		for j in range(i + 1, lines.size()):
			var b: PackedVector2Array = lines[j]
			for ai in range(a.size() - 1):
				for bi in range(b.size() - 1):
					var hit = _seg_hit(a[ai], a[ai + 1], b[bi], b[bi + 1])
					if hit != null:
						_add(hit)
		# T kavşak: hattın ucu başka bir hatta değiyor
		for e in [a[0], a[a.size() - 1]]:
			var ep: Vector2 = e
			for j2 in lines.size():
				if j2 == i:
					continue
				var c: PackedVector2Array = lines[j2]
				for ci in range(c.size() - 1):
					if _seg_dist(ep, c[ci], c[ci + 1]) < T_JOIN:
						_add(ep)

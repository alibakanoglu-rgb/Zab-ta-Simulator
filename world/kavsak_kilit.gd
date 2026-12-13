extends RefCounted
# v115 Ö4d: Kavşak kilidi — iki farklı caddenin araçları kavşağın içinden aynı anda geçmesin.
# Trafik ışığı yalnız yöne bakar (kuzey-güney / doğu-batı); birbirini dar açıyla kesen iki cadde aynı anda yeşil
# yanabiliyor, ışık değişirken içeride kalan araç ile karşı yolun ilk aracı da iç içe geçiyordu.
# Kural: kavşak merkezine ±IN_PX içindeki araçlar o kavşağı kendi caddesi (grup) adına "dolu" tutar. Başka grubun
# yaklaşan aracı (merkeze IN_PX..NEAR_PX) kavşak boşalana dek bekler. Aynı caddenin iki yönü birlikte geçebilir.
# Adalet: bir grup MAX_HOLD saniyeden uzun tutuyor ve başka grup bekliyorsa tutan grubun yeni gelenleri durur,
# içeridekiler çıkınca sıra bekleyene geçer. Acil araçlar (ambulans, itfaiye) kilide bakmaz.
# Bağlantı: world/vehicles.gd `kilit` (rebuild'de reset, _process'te clock ve check). Kapatmak: ENABLED = false.

const ENABLED: bool = true
const IN_PX: float = 44.0          # kavşak içi (merkezden hat boyunca, ≈5.5 m)
const NEAR_PX: float = 104.0       # yaklaşma bölgesi: burada kilide bakılır (ışığın durma çizgisiyle aynı yer)
const SIDE_PX: float = 130.0       # kavşak merkezi hatta bu kadar yakınsa o hat kavşaktan geçer
const FRESH: float = 0.45          # içeride araç görülmezse kilit bu kadar sonra düşer (sn)
const MAX_HOLD: float = 6.0        # adalet: bekleyen varken bir grubun en uzun tutma süresi (sn)

var vehicles                       # world/vehicles.gd
var clock: float = 0.0
var _key: String = ""
var _near: Array = []              # yol indeksi → [{j: int, s: float}]
var _group: PackedStringArray = PackedStringArray()
var _occ: Array = []               # kavşak indeksi → {grup: son görülme}
var _since: Array = []             # kavşak indeksi → {grup: tutmaya başlama}
var _wait: Array = []              # kavşak indeksi → {grup: son bekleme}
var _turn: Array = []              # kavşak indeksi → [grup, zaman]: boşalınca ilk geçecek bekleyen grup


func reset() -> void:
	_key = ""


func _rebuild() -> void:
	_near = []
	_group = PackedStringArray()
	_occ = []
	_since = []
	_wait = []
	_turn = []
	var lt = vehicles.lights
	var js: Array = lt.junctions if lt != null else []
	for j in js.size():
		_occ.append({})
		_since.append({})
		_wait.append({})
		_turn.append(["", -10.0])
	for pi in vehicles.paths.size():
		var p: Dictionary = vehicles.paths[pi]
		var k: String = String(p["kind"])
		var id: String = String(p["id"])
		_group.append(id.get_slice("_", 0))      # v80 D-100 yan şeritleri (mb1_y1, mb1_y2) tek grup
		var lst: Array = []
		if k == "yol" or k == "kopru":
			var pts: PackedVector2Array = p["pts"]
			var cum: PackedFloat32Array = p["cum"]
			for j in js.size():
				var jp: Vector2 = js[j]["p"]
				var best: float = SIDE_PX
				var bs: float = -1.0
				for i in range(1, pts.size()):
					var a: Vector2 = pts[i - 1]
					var b: Vector2 = pts[i]
					if minf(a.x, b.x) - SIDE_PX > jp.x or maxf(a.x, b.x) + SIDE_PX < jp.x:
						continue
					if minf(a.y, b.y) - SIDE_PX > jp.y or maxf(a.y, b.y) + SIDE_PX < jp.y:
						continue
					var q: Vector2 = Geometry2D.get_closest_point_to_segment(jp, a, b)
					var d: float = q.distance_to(jp)
					if d < best:
						best = d
						bs = cum[i - 1] + a.distance_to(q)
				if bs >= 0.0:
					lst.append({"j": j, "s": bs})
		_near.append(lst)


# Her kara aracı için her kare çağrılır. true: kavşağa girmeden beklemeli. other: araç zaten başka sebeple duruyor
# (ışık, geçit, öndeki araç) — o zaman yalnız içerideyse kavşağı tutar, sıra almaz.
func check(v: Dictionary, path_i: int, other: bool) -> bool:
	if not ENABLED or vehicles == null or vehicles.lights == null:
		return false
	var key: String = "%d|%d" % [int(vehicles.lights.revision), vehicles.paths.size()]
	if key != _key:
		_key = key
		_rebuild()
	if path_i < 0 or path_i >= _near.size():
		return false
	var lst: Array = _near[path_i]
	if lst.is_empty() or bool(v.get("acil", false)) or bool(v.get("park", false)):
		return false
	var g: String = _group[path_i]
	var s: float = float(v["s"])
	var dr: float = float(v["dir"])
	var wait: bool = false
	for e in lst:
		var d: float = (float(e["s"]) - s) * dr        # >0: kavşak önde
		if d <= -IN_PX or d >= NEAR_PX:
			continue
		var j: int = int(e["j"])
		var occ: Dictionary = _occ[j]
		var since: Dictionary = _since[j]
		if d < IN_PX:
			if not occ.has(g) or clock - float(occ[g]) > FRESH:
				since[g] = clock
			occ[g] = clock                              # içeride: kavşağı tutuyor
			var tr0: Array = _turn[j]
			if String(tr0[0]) == g:
				tr0[0] = ""                             # sırası gelen grup girdi
			continue
		if other:
			continue
		# yaklaşıyor: başka grup içerideyse bekle
		var busy: bool = false
		for og in occ:
			if String(og) != g and clock - float(occ[og]) <= FRESH:
				busy = true
				break
		if not busy and occ.has(g) and clock - float(occ[g]) <= FRESH and clock - float(since.get(g, clock)) > MAX_HOLD:
			var wt: Dictionary = _wait[j]
			for wg in wt:
				if String(wg) != g and clock - float(wt[wg]) <= 1.0:
					busy = true                        # adalet: uzun süredir tutuyorsun, sıra bekleyende
					break
		var tr01: Array = _turn[j]
		if not busy and String(tr01[0]) != "" and String(tr01[0]) != g and clock - float(tr01[1]) <= 1.0:
			busy = true                                # boşaldı ama sıra bekleyen öbür caddede
		if busy:
			(_wait[j] as Dictionary)[g] = clock
			if String(tr01[0]) == "" or String(tr01[0]) == g or clock - float(tr01[1]) > 1.0:
				tr01[0] = g
				tr01[1] = clock
			wait = true
	return wait

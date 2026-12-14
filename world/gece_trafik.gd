extends Node
# v91 U6b: Saate göre trafik yoğunluğu — gece araçların bir kısmı kaldırım kenarına park eder.
#  - Gece yarısından sabaha doğru cadde arabalarının (otomobil, klasik, kamyonet, servis) giderek artan bir kısmı
#    (en çok %45, 01:00-05:00) kendi şeridinin kaldırım tarafına yanaşıp durur; farları söner. Sabah 06:30'dan
#    sonra birer birer çıkıp trafiğe karışırlar. Akşam 22'den sonra yavaş yavaş park etmeye başlarlar.
#  - Park yeri seçimi: kavşak değil (iki yanda yol yok), yaya geçidi / cadde durağı / başka park aracı yakın değil,
#    oyuncuya en az PARK_MIN_PX uzak (gözünün önünde aniden durmasın).
#  - Park eden araç trafiği tıkamaz: arkadaki araçlar ona takılmadan geçer (vehicles.gd "park" bayrağı), korna
#    çalmaz, çarpışma ve geçit kontrolü kaldırım kenarındaki gerçek konumuyla yapılır, satıcılar camına gelmez.
# KAPATMA: ENABLED = false → bütün araçlar 24 saat dolaşır (v90 davranışı).

const ENABLED: bool = true
const Veh = preload("res://world/vehicles.gd")
const PY = preload("res://world3d/park_yer.gd")   # v116 Ö4c (PY.ENABLED: gövde denetimi)
const KINDS: Array = ["car", "classic", "kamyonet", "servis"]
const PARK_MIN_PX: float = 480.0            # oyuncuya 60 m'den yakında park etmeye başlamaz
const UNPARK_MIN_PX: float = 320.0          # 40 m'den yakında park yerinden çıkmaz
const PROBE_PX: float = 80.0                # kavşak denetimi: yol ekseninden yana 10 m
const CROSS_PX: float = 110.0
const STOP_PX: float = 130.0
const GAP_S: float = 56.0                   # aynı şeritte iki park arası (px, 7 m)
const LIT_OFF: float = 0.75
const RITIM_GUNDUZ: bool = true             # v219 D10b: gündüz sakin saatlerde de bir kısım araç kaldırıma park eder (sehir_ritmi3d "trafik")
const SR3 = preload("res://world3d/sehir_ritmi3d.gd")                 # vehicle.gdshader: INSTANCE_CUSTOM.a 0.5-0.85 = farlar sönük

var main
var parked: int = 0
var _tick: float = 0.0
var _relit: float = 0.0
var _n: int = -1


func setup(m) -> void:
	main = m


# Saate göre park eden araç oranı (0..1).
static func park_frac(hr: float) -> float:
	if hr >= 22.0:
		return lerpf(0.05, 0.3, (hr - 22.0) / 2.0)
	if hr < 1.0:
		return lerpf(0.3, 0.45, hr)
	if hr < 5.0:
		return 0.45
	if hr < 6.5:
		return lerpf(0.45, 0.2, (hr - 5.0) / 1.5)
	if hr < 7.5:
		return lerpf(0.2, 0.0, hr - 6.5)
	return 0.0


func _process(delta: float) -> void:
	if not ENABLED or main == null or main.traffic == null or main.w3d == null or Game.paused:
		return
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.5
	var vs: Array = main.traffic.vehicles
	if vs.size() != _n:
		_n = vs.size()                              # bölge değişti: araç sözlükleri yeni, bayrak yok
		parked = 0
	var frac: float = park_frac(Game.hour())
	if RITIM_GUNDUZ and SR3.ENABLED:
		# trafik tablosu 1.0 (zirve) iken kimse park etmez; 0.6 (öğleden önce) ≈ %22, Pazar sabahı daha çok
		frac = maxf(frac, clampf((1.0 - SR3.carpan("trafik")) * 0.55, 0.0, 0.45))
	var me: Vector2 = main.player.position
	var tr0 = main.traffic
	var lanes: Dictionary = {}                      # yol*2+yön → Array[s] (park etmiş araçlar)
	for v0 in vs:
		var d0: Dictionary = v0
		if bool(d0.get("park", false)):
			var key0: int = int(d0["path"]) * 2 + (1 if float(d0["dir"]) > 0.0 else 0)
			var l0: Array = lanes.get(key0, [])
			l0.append(float(d0["s"]))
			lanes[key0] = l0
	var count: int = 0
	_relit -= 0.5
	var relit: bool = _relit <= 0.0
	if relit:
		_relit = 3.0
	for i in vs.size():
		var v: Dictionary = vs[i]
		var is_p: bool = bool(v.get("park", false))
		if frac <= 0.0 and not is_p:
			continue
		var want: bool = _roll(i) < frac
		if is_p:
			if not want:
				var pos: Vector2 = tr0.pose_of(v)[0]
				if pos.distance_to(me) > UNPARK_MIN_PX:
					v.erase("park")
					_set_lit(i, true)
					is_p = false
			elif relit:
				_set_lit(i, false)                  # world3d araç türlerini yeniden kurduysa farlar yine yanmasın
			if is_p:
				count += 1
			continue
		if not want or not _eligible(v, i):
			continue
		var smp: Array = tr0._sample(tr0.paths[int(v["path"])], float(v["s"]))
		var ax: Vector2 = smp[0]
		if ax.distance_to(me) < PARK_MIN_PX:
			continue
		var key: int = int(v["path"]) * 2 + (1 if float(v["dir"]) > 0.0 else 0)
		var lst: Array = lanes.get(key, [])
		var clash: bool = false
		for s2 in lst:
			if absf(float(s2) - float(v["s"])) < GAP_S:
				clash = true
				break
		if clash or not _spot_ok(v, smp):
			continue
		v["park"] = true
		lst.append(float(v["s"]))
		lanes[key] = lst
		_set_lit(i, false)
		count += 1
	parked = count


# Araç başına sabit sözde rastgele sayı (hangi araçların önce park edeceği hep aynı).
func _roll(i: int) -> float:
	var x: float = sin(float(i) * 12.9898 + 4.1) * 43758.5453
	return x - floorf(x)


func _eligible(v: Dictionary, i: int) -> bool:
	if bool(v.get("acil", false)) or bool(v.get("kerb", false)) or v.has("bus_at") or float(v.get("hold", 0.0)) > 0.0:
		return false
	var p: Dictionary = main.traffic.paths[int(v["path"])]
	if String(p["kind"]) != "yol" or bool(p.get("mb", false)):
		return false
	var s: float = float(v["s"])
	if s < 120.0 or s > float(p["len"]) - 120.0:
		return false
	var w = main.w3d
	var kc: Array = []
	if w._veh_kind.size() == main.traffic.vehicles.size():
		kc = w._veh_kind[i]
	else:
		kc = w._vehicle_kind(v, i)
	return String(kc[0]) in KINDS


# Kavşakta, geçitte, durakta değil mi?
func _spot_ok(v: Dictionary, smp: Array) -> bool:
	var ax: Vector2 = smp[0]
	var dir: Vector2 = (smp[1] as Vector2) * float(v["dir"])
	var curb: Vector2 = Vector2(dir.y, -dir.x)
	if Game.tile_type(ax) != 5:
		return false
	for f in [-40.0, 0.0, 40.0]:
		var q: Vector2 = ax + dir * float(f)
		if Game.tile_type(q) != 5:
			return false                            # yol bitiyor / köprü
		if Game.tile_type(q + curb * PROBE_PX) == 5 or Game.tile_type(q - curb * PROBE_PX) == 5:
			return false                            # yan yol var: kavşak ya da çok geniş meydan
	if PY.ENABLED:
		# v116 Ö4c: park eden aracın gerçek gövdesi (kaldırıma yanaşmış konum, 4.5×1.9 m) ve kaldırım payı (1.5 m)
		# yol karosunda kalmalı: dar caddede araç bina cephesine gömülmesin
		var cen: Vector2 = ax + curb * (float(v["lane"]) + Veh.KERB_PULL * Veh.PULL_PX)
		for fl in [-18.0, 0.0, 18.0]:
			for fw in [-8.0, 8.0, 20.0]:
				if Game.tile_type(cen + dir * float(fl) + curb * float(fw)) != 5:
					return false
	var cw = main.traffic.crossings
	if cw != null:
		for c in cw.crossings:
			var cc: Vector2 = c["c"]
			if absf(cc.x - ax.x) < CROSS_PX and absf(cc.y - ax.y) < CROSS_PX:
				return false
	if main.otobus != null:
		for sd in main.otobus.stops:
			var sp: Vector2 = sd["p"]
			if absf(sp.x - ax.x) < STOP_PX and absf(sp.y - ax.y) < STOP_PX:
				return false
	return true


# Farları yak / söndür: world3d araç MultiMesh'inde aracın yuvasının özel verisi (renk aynı, alfa ışık durumu).
func _set_lit(i: int, on: bool) -> void:
	var w = main.w3d
	if i >= 0 and i < main.traffic.vehicles.size():
		(main.traffic.vehicles[i] as Dictionary)["_isik_a"] = 1.0 if on else LIT_OFF   # v463: sıkıştırılmış çizim bu alfayı okur
	if w._veh_kind.size() != main.traffic.vehicles.size() or i >= w._veh_kind.size():
		return
	var kc: Array = w._veh_kind[i]
	var k: String = String(kc[0])
	if not w._veh_slots.has(k) or not w.veh_mms.has(k):
		return
	var slots: Array = w._veh_slots[k]
	var n: int = slots.find(i)
	if n < 0:
		return
	var mm: MultiMesh = (w.veh_mms[k] as MultiMeshInstance3D).multimesh
	if n >= mm.instance_count:
		return
	var bc: Color = kc[1]
	mm.set_instance_custom_data(n, Color(bc.r, bc.g, bc.b, 1.0 if on else LIT_OFF))

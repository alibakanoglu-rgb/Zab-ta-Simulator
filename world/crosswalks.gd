extends Node
# Yaya geçitleri: trafik hatları boyunca her ~75 m'de bir ve ışıklı kavşakların iki yanında, yolu dik kesen geçit.
# Yakındaki yayalar ara sıra geçitten karşıya geçer (npc_layer bu yayaları kendi hareketinden çıkarır);
# geçitte yaya varken araçlar (world/vehicles.gd) geçidin önünde durur. Çizim: world3d/crosswalks3d.gd.
# Sorun çıkarsa: ENABLED = false → geçit yok, yayalar ve araçlar eskisi gibi.

const LOD = preload("res://world/trafik_lod.gd")
const ENABLED: bool = true
const ROAD: int = 5
const BRIDGE: int = 7
const EVERY: float = 600.0           # hat boyunca geçit aralığı (px)
const JUNCTION_OFF: float = 60.0     # ışıklı kavşak merkezinden uzaklık
const CROSS_SPEED: float = 15.0      # karşıya geçen yaya (1.9 m/s)
const START_P: float = 0.3           # her 0.5 sn'de boş geçitte birinin geçmeye başlama olasılığı
const ACTIVE_R: float = 1000.0
const TK = preload("res://world/tram_koridor.gd")   # v368 E1: tramvay hattı boyunca hemzemin geçit
const RAY_EVERY: float = 480.0       # tramvay hattında geçit aralığı (60 m)
const COOL: float = 2.5              # v368: geçit boşalınca bekleyen araç/tramvay geçsin diye kısa ara

var traffic                          # world/vehicles.gd
var npcs                             # world/npc_layer.gd
var lights                           # world/traffic_lights.gd
var crossings: Array = []            # {a, b, c, n (yol yönü), half, busy}
var revision: int = 0
var _active: Array = []              # karşıya geçen yaya indeksleri
var _region: String = ""
var _lrev: int = -1
var _t: float = 0.0


func _process(delta: float) -> void:
	if not ENABLED or traffic == null or npcs == null:
		return
	var lr: int = int(lights.revision) if lights != null else 0
	if _region != Game.region or lr != _lrev:
		_region = Game.region
		_lrev = lr
		rebuild()
	if Game.paused:
		return
	_move(delta)
	_t -= delta
	if _t <= 0.0:
		_t = 0.5
		_start_some()


func _is_road(p: Vector2) -> bool:
	var t: int = Game.tile_type(p)
	return t == ROAD or t == BRIDGE


# Yolun iki kenarını bul: q'dan m yönünde kaldırıma kadar.
func _edge(q: Vector2, m: Vector2) -> float:
	var d: float = 0.0
	while d < 260.0:
		if not _is_road(q + m * d):
			return d
		d += 8.0
	return -1.0


func _try_add(q: Vector2, d: Vector2) -> void:
	if Game.tile_type(q) != ROAD:
		return
	for c in crossings:
		var cc: Vector2 = c["c"]
		if cc.distance_to(q) < 120.0:
			return
	var m: Vector2 = Vector2(-d.y, d.x)
	var da: float = _edge(q, m)
	var db: float = _edge(q, -m)
	if da < 0.0 or db < 0.0 or da + db < 40.0 or da + db > 300.0:
		return
	var a: Vector2 = q + m * (da + 8.0)
	var b: Vector2 = q - m * (db + 8.0)
	if not Game.is_land(a) or not Game.is_land(b):
		return
	crossings.append({"a": a, "b": b, "c": (a + b) * 0.5, "n": d, "half": (da + db) * 0.5 + 8.0, "busy": 0})


# v368 E1: tramvay hattını dik kesen yaya geçidi (yalnız tramvay bunun için durur).
func _try_add_ray(q: Vector2, d: Vector2, h: float) -> void:
	for c in crossings:
		var cc: Vector2 = c["c"]
		if cc.distance_to(q) < 120.0:
			return
	var m: Vector2 = Vector2(-d.y, d.x)
	var a: Vector2 = q + m * (h + 8.0)
	var b: Vector2 = q - m * (h + 8.0)
	if not Game.is_land(a) or not Game.is_land(b) or Game.tile_type(a) == ROAD or Game.tile_type(b) == ROAD:
		return
	crossings.append({"a": a, "b": b, "c": q, "n": d, "half": h + 8.0, "busy": 0, "ray": true})


func rebuild() -> void:
	if npcs != null:
		for i in _active:
			if i < npcs.peds.size():
				npcs.peds[i].erase("cross")    # v368: geçit listesi yenilenince yarıda kalan yaya donup kalmasın
	crossings.clear()
	_active.clear()
	revision += 1
	if not ENABLED:
		return
	for p in traffic.paths:
		var k: String = String(p["kind"])
		if k != "yol" and k != "kopru":
			continue
		var plen: float = float(p["len"])
		# ışıklı kavşakların iki yanı
		if lights != null:
			for j in lights.junctions:
				var jp: Vector2 = j["p"]
				var best_s: float = -1.0
				var best_d: float = 40.0
				var s0: float = 0.0
				while s0 <= plen:
					var smp: Array = traffic._sample(p, s0)
					var sp: Vector2 = smp[0]
					var dd: float = sp.distance_to(jp)
					if dd < best_d:
						best_d = dd
						best_s = s0
					s0 += 24.0
				if best_s >= 0.0:
					for off in [-JUNCTION_OFF, JUNCTION_OFF]:
						var sj: float = clampf(best_s + float(off), 0.0, plen)
						var sm: Array = traffic._sample(p, sj)
						_try_add(sm[0], sm[1])
		# hat boyunca ara geçitler
		var s: float = EVERY * 0.5
		while s < plen:
			var smp2: Array = traffic._sample(p, s)
			_try_add(smp2[0], smp2[1])
			s += EVERY
	if TK.ENABLED:
		for p2 in traffic.paths:
			if String(p2["kind"]) != "ray":
				continue
			var h: float = float(TK.HALF.get(String(p2["id"]), 14.0))
			var plen2: float = float(p2["len"])
			var s2: float = RAY_EVERY * 0.5
			while s2 < plen2:
				var smp3: Array = traffic._sample(p2, s2)
				_try_add_ray(smp3[0], smp3[1], h)
				s2 += RAY_EVERY


func _start_some() -> void:
	var fp: Vector2 = npcs.focus.position if npcs.focus else Vector2.ZERO
	var late: bool = Game.hour() < 6.0
	_recount()
	if late:
		return
	for ci in crossings.size():
		var c: Dictionary = crossings[ci]
		var cc: Vector2 = c["c"]
		if float(c.get("cool", 0.0)) > 0.0:
			c["cool"] = float(c["cool"]) - 0.5
			continue
		if int(c["busy"]) > 0 or cc.distance_to(fp) > ACTIVE_R or randf() > START_P:
			continue
		# bir araç geçidin tam üstündeyse bekle
		var car_on: bool = false
		for v in LOD.liste(traffic):           # v467 akıcılık: eskiden 4.400 aracın hepsi (yarım saniyede bir ~27 ms)
			var vp: Vector2 = traffic.position_of(v)
			if vp.distance_to(cc) < float(c["half"]) + 20.0 and absf((vp - cc).dot(Vector2(c["n"]))) < 40.0:
				car_on = true
				break
		if car_on:
			continue
		var from_a: bool = randf() < 0.5
		var start: Vector2 = c["a"] if from_a else c["b"]
		var i: int = npcs.find_near(start, 90.0)
		if i < 0 or npcs.peds[i].has("cross") or npcs.peds[i].has("wait"):
			continue
		var ped: Dictionary = npcs.peds[i]
		var p0: Vector2 = ped["p"]
		ped["cross"] = {"ci": ci, "step": 0, "to": start, "end": c["b"] if from_a else c["a"]}
		ped["v"] = (start - p0).normalized() * CROSS_SPEED
		c["busy"] = int(c["busy"]) + 1
		_active.append(i)


# Karşıya geçen yayalar: önce geçidin başına, sonra karşı uca yürür; varınca normal hayatına döner.
func _move(delta: float) -> void:
	var done: Array = []
	for i in _active:
		if i >= npcs.peds.size():
			done.append(i)
			continue
		var ped: Dictionary = npcs.peds[i]
		if not ped.has("cross"):
			done.append(i)
			continue
		var cr: Dictionary = ped["cross"]
		var p: Vector2 = ped["p"]
		var to: Vector2 = cr["to"]
		var d: Vector2 = to - p
		if d.length() < 4.0:
			if int(cr["step"]) == 0:
				cr["step"] = 1
				cr["to"] = cr["end"]
				continue
			var c: Dictionary = crossings[int(cr["ci"])]
			c["busy"] = maxi(0, int(c["busy"]) - 1)
			if int(c["busy"]) == 0:
				c["cool"] = COOL
			ped.erase("cross")
			ped["t"] = randf_range(2.0, 5.0)
			ped["v"] = Vector2.ZERO
			done.append(i)
			continue
		var stp: Vector2 = d.normalized() * CROSS_SPEED * delta
		if stp.length() > d.length():
			stp = d
		ped["p"] = p + stp
		ped["v"] = d.normalized() * CROSS_SPEED
	for i in done:
		_active.erase(i)


# v368 E1: "busy" sayacı gerçek geçen yayalardan yeniden sayılır. Önceden yayalar yeniden doğunca (bölge
# değişimi) ya da geçiş başka sistemce kesilince sayaç düşmüyordu: geçit sonsuza dek "dolu" kalıp araçları ve
# tramvayı kilitliyordu.
func _recount() -> void:
	var cnt: Dictionary = {}
	for i in _active:
		if i < npcs.peds.size() and npcs.peds[i].has("cross"):
			var ci: int = int(npcs.peds[i]["cross"]["ci"])
			cnt[ci] = int(cnt.get(ci, 0)) + 1
	for ci in crossings.size():
		var c: Dictionary = crossings[ci]
		var nb: int = int(cnt.get(ci, 0))
		if int(c["busy"]) > 0 and nb == 0:
			c["cool"] = COOL
		c["busy"] = nb


# Araç geçidin önündeyse ve geçitte yaya varsa durmalı mı?
func must_yield(pos: Vector2, dir: Vector2, tram: bool = false) -> bool:
	if not ENABLED or _active.is_empty():
		return false
	var side_v: Vector2 = Vector2(-dir.y, dir.x)
	for c in crossings:
		if int(c["busy"]) <= 0:
			continue
		if bool(c.get("ray", false)) and not tram:
			continue                           # v368: tramvay geçidi yalnız tramvayı durdurur
		var cc: Vector2 = c["c"]
		var rel: Vector2 = cc - pos
		if absf(rel.x) > 160.0 or absf(rel.y) > 160.0:
			continue
		var ahead: float = rel.dot(dir)
		if ahead > 18.0 and ahead < 70.0 and absf(rel.dot(side_v)) < float(c["half"]):
			return true
	return false

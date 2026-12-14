extends Node
# v67 U4: Binilebilir belediye otobüsü ve cadde durakları.
#  - Her cadde hattında (routes.json k = "yol") her iki yön için ~STOP_GAP aralıkla bir durak: kaldırımda
#    camlı durak (arka cam, bank, saçak, mavi durak direği, hat kodu ve durak adı; gece saçak ışığı yanar).
#  - Trafikteki otobüsler (vehicles BUS_SRC) durağa yaklaşırken yavaşlar, DWELL sn durur (arkadaki trafik bekler),
#    sonra kalkar.
#  - Durakta E → otobüs bekle (ŞehirKart, FARE ₺). Otobüs gelip durunca binersin; kamera otobüste. Yolculukta
#    "Sıradaki durak" anonsu, ara sıra otobüs anı. E → durak isteği ("dıt!"): bir sonraki durakta inersin.
#    Otobüs bir durakta dururken E'ye basarsan hemen inersin.
# KAPATMA: ENABLED = false → duraklar kurulmaz, otobüsler durmaz, binilmez (v66 davranışı).

const ENABLED: bool = true
const Veh = preload("res://world/vehicles.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const W3 = preload("res://world3d/world3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const FARE: int = 20
const STOP_GAP: float = 3200.0             # duraklar arası (px, ~400 m)
const END_PAD: float = 360.0               # hat uçlarına bu kadar yakın durak olmaz
const SLOW_PX: float = 260.0               # durağa ~32 m kala yavaşlar
const DWELL: float = 7.0                   # durakta bekleme (sn)
const NEAR_PX: float = 64.0                # durağa bu kadar yakınsan duraktasın (8 m)
const APPROACH_PX: float = 1700.0          # çağrılan otobüs görünmeyen yerden bu kadar geriden gelir
const SOZ_T: float = 22.0
const KODLAR: Array = ["28T", "34S", "EM1", "46Ç", "15F", "99A", "61B", "TB2", "500Z", "16D"]
const EKLER: Array = ["Çeşme", "Postane", "Karakol", "Fırın", "Muhtarlık", "Okul", "Eczane", "Hamam", "Cami", "Pazar Yeri", "Sağlık Ocağı", "Köşe"]
const SOZLER: Array = [
	"Şoför: \"Arkaya ilerleyelim, arkada yer var!\" Arka kapının önündeki üç kişi yerinden kımıldamadı.",
	"Bir teyze ayakta kaldı; dört genç aynı anda kalktı. Teyze \"Oturun oturun\" dedi ve oturdu.",
	"Otobüs frene bastı; ayakta kalan herkes aynı anda öne, sonra aynı anda geriye yaslandı. Koreografi.",
	"Arkadan biri bağırdı: \"Kaptan klimayı aç!\" Öbürü: \"Kapat, üşüyoruz!\" Şoför radyoyu açtı.",
	"Kart okuyucu \"Bakiye yetersiz\" dedi. Arkadaki amca bastı: \"Benden olsun evladım.\" Herkes duygulandı.",
	"Cam kenarındaki çocuk her geçen kediyi saydı. Şu an on dört.",
	"Şoför durakta bekleyen birine kornayla selam verdi. Muhtemelen bacanağı.",
]

var main
var riding: bool = false
var waiting: bool = false
var stops: Array = []                       # {pi, s, dir, p (kaldırım px), road (yol noktası px), name, code}
var by_path: Dictionary = {}                # yol indeksi → Array[durak indeksi]
var _key: String = ""
var _root: Node3D
var _lamp_mat: StandardMaterial3D
var _veh: Dictionary = {}
var _wait_si: int = -1
var _wait_t: float = 0.0
var _req: bool = false                      # durak isteği basıldı
var _soz_t: float = 0.0
var _ann_si: int = -1


func setup(m) -> void:
	main = m


func _is_bus(v: Dictionary) -> bool:
	return Rect2(v["src"]) == Veh.BUS_SRC and String(main.traffic.paths[int(v["path"])]["kind"]) == "yol"


func _ensure() -> void:
	var tr0 = main.traffic
	var key: String = "%s|%d" % [Game.region, tr0.paths.size()]
	if key == _key:
		return
	_key = key
	riding = false
	waiting = false
	_veh = {}
	stops = []
	by_path = {}
	for pi in tr0.paths.size():
		var p: Dictionary = tr0.paths[pi]
		if String(p["kind"]) != "yol" or bool(p.get("mb", false)):
			continue                                # v80: D-100 araç şeritlerinde cadde durağı yok
		var ln: float = float(p["len"])
		var code: String = String(KODLAR[pi % KODLAR.size()])
		var lst: Array = []
		var n: int = int((ln - 2.0 * END_PAD) / STOP_GAP) + 1
		for k in n:
			var s0: float = END_PAD + float(k) * STOP_GAP + STOP_GAP * 0.5
			if s0 > ln - END_PAD:
				break
			for dsign in [1.0, -1.0]:
				# iki yönün durağı karşılıklı değil, biraz kaydırılmış (gerçek caddeler gibi)
				var s: float = clampf(s0 + (0.0 if dsign > 0.0 else STOP_GAP * 0.18), END_PAD, ln - END_PAD)
				var smp: Array = tr0._sample(p, s)
				var dir: Vector2 = (smp[1] as Vector2) * float(dsign)
				var curb: Vector2 = Vector2(dir.y, -dir.x)           # pose_of şerit kaydırması tarafı: kaldırım
				var c: Vector2 = smp[0]
				var found: Vector2 = Vector2.INF
				if Game.tile_type(c) != 5:
					continue                                   # köprü/ray üstünde durak olmaz
				var r: float = 8.0
				while r <= 160.0:
					var q: Vector2 = c + curb * r
					var tt: int = Game.tile_type(q)
					if tt == 6 or tt == 7:
						break                                  # ray ya da köprü: durak yok
					if not Game.is_land(q):
						if r >= 48.0:
							found = c + curb * (r - 20.0)     # yol bina/suya dayanıyor: yol kenarında kaldırım
						break
					if tt != 5 and r >= 24.0 and not Game.solid_at(q, 6.0):
						found = q + curb * 6.0 if Game.is_land(q + curb * 6.0) else q
						break
					r += 8.0
				if found == Vector2.INF:
					continue
				var si: int = stops.size()
				stops.append({"pi": pi, "s": s, "dir": float(dsign), "p": found, "road": c, "name": _name_for(found, si),
					"code": code, "along": dir, "curb": curb})
				lst.append(si)
		by_path[pi] = lst
	_build_3d()


func _name_for(p: Vector2, si: int) -> String:
	var v: Dictionary = Game.nearest_venue(p, 960.0)
	if not v.is_empty():
		var n: String = String(v["n"])
		var cut: int = n.find("(")
		if cut > 0:
			n = n.substr(0, cut).strip_edges()
		if n.length() <= 26:
			return n
	var z: Dictionary = Game.nearest_venue(p, 12000.0)
	var zn: String = String(z.get("z", "Merkez")) if not z.is_empty() else "Merkez"
	return "%s %s" % [cut_slash(zn), String(EKLER[(si * 7 + 3) % EKLER.size()])]


func cut_slash(s: String) -> String:
	var i: int = s.find("-")
	return s.substr(0, i) if i > 0 else s


# ---------- 3D duraklar ----------
func _build_3d() -> void:
	if main.w3d == null:
		return
	if _root == null:
		_root = Node3D.new()
		_root.name = "OtobusDuraklari"
		main.w3d.add_child(_root)
		_lamp_mat = StandardMaterial3D.new()
		_lamp_mat.albedo_color = Color(1.0, 0.97, 0.9)
		_lamp_mat.emission_enabled = true
		_lamp_mat.emission = Color(1.0, 0.95, 0.82)
		_lamp_mat.emission_energy_multiplier = 0.2
	for ch in _root.get_children():
		ch.queue_free()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.8
	var glass: StandardMaterial3D = StandardMaterial3D.new()
	glass.albedo_color = Color(0.7, 0.85, 0.92, 0.35)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.1
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	var blue: Color = Color(0.1, 0.32, 0.62)
	var steel: Color = Color(0.6, 0.62, 0.65)
	var wood: Color = Color(0.55, 0.36, 0.2)
	var white: Color = Color(0.93, 0.93, 0.9)
	for st0 in stops:
		var sd: Dictionary = st0
		var p: Vector2 = sd["p"]
		var a: Vector2 = sd["along"]
		var c: Vector2 = sd["curb"]
		var org: Vector3 = W3.p3(p, 0.0)
		var node: Node3D = Node3D.new()
		node.transform = Transform3D(Basis(Vector3(a.x, 0.0, a.y), Vector3.UP, Vector3(-c.x, 0.0, -c.y)), org)
		_root.add_child(node)
		# yerel: +X otobüsün gidiş yönü, +Z yola doğru, -Z kaldırımın içi
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for px in [-1.6, 1.6]:
			VM.box(st, Vector3(float(px), 1.25, -0.85), Vector3(0.08, 2.5, 0.08), steel)       # arka direkler
			VM.box(st, Vector3(float(px), 1.25, 0.45), Vector3(0.06, 2.5, 0.06), steel)        # ön direkler
		VM.box(st, Vector3(0, 2.55, -0.2), Vector3(3.6, 0.1, 1.7), white)                     # saçak
		VM.box(st, Vector3(0, 2.45, 0.62), Vector3(3.6, 0.22, 0.04), blue)                    # saçak alnı
		VM.box(st, Vector3(0, 0.46, -0.6), Vector3(2.6, 0.06, 0.38), wood)                    # bank
		VM.box(st, Vector3(-1.0, 0.23, -0.6), Vector3(0.06, 0.46, 0.3), steel)
		VM.box(st, Vector3(1.0, 0.23, -0.6), Vector3(0.06, 0.46, 0.3), steel)
		VM.box(st, Vector3(1.75, 1.3, -0.85), Vector3(0.05, 1.6, 0.9), Color(0.95, 0.85, 0.3))   # yan pano (hat şeması)
		# durak direği: mavi levha
		VM.box(st, Vector3(-2.3, 1.4, 0.55), Vector3(0.07, 2.8, 0.07), steel)
		VM.box(st, Vector3(-2.3, 2.55, 0.55), Vector3(0.62, 0.62, 0.04), blue)
		VM.box(st, Vector3(-2.3, 2.55, 0.574), Vector3(0.4, 0.06, 0.01), white)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = mat
		mi.visibility_range_end = 320.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mi)
		var gm: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(3.1, 1.9, 0.03)
		gm.mesh = bm
		gm.material_override = glass
		gm.position = Vector3(0, 1.45, -0.86)
		gm.visibility_range_end = 220.0
		gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(gm)
		var lm: MeshInstance3D = MeshInstance3D.new()
		var lb: BoxMesh = BoxMesh.new()
		lb.size = Vector3(2.6, 0.04, 0.16)
		lm.mesh = lb
		lm.material_override = _lamp_mat
		lm.position = Vector3(0, 2.48, -0.2)
		lm.visibility_range_end = 400.0
		lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(lm)
		var lab: Label3D = Label3D.new()
		lab.text = String(sd["name"]).to_upper()
		lab.font = FONT
		lab.font_size = 40
		lab.pixel_size = 0.0055
		lab.modulate = Color(1, 1, 1)
		lab.outline_size = 0
		lab.position = Vector3(0, 2.45, 0.65)
		lab.visibility_range_end = 70.0
		node.add_child(lab)
		var code: Label3D = Label3D.new()
		code.text = "%s\n%s" % ["OTOBÜS", String(sd["code"])]
		code.font = FONT
		code.font_size = 36
		code.pixel_size = 0.0045
		code.modulate = Color(1, 1, 1)
		code.outline_size = 0
		code.position = Vector3(-2.3, 2.55, 0.585)
		code.visibility_range_end = 60.0
		node.add_child(code)


# ---------- otobüs davranışı ----------
func _next_stop(v: Dictionary) -> int:
	var pi: int = int(v["path"])
	var dv: float = float(v["dir"])
	var s: float = float(v["s"])
	var last: int = int(v.get("bus_last", -1))
	var best: int = -1
	var bd: float = 1e18
	for si in by_path.get(pi, []):
		var sd: Dictionary = stops[int(si)]
		if float(sd["dir"]) != dv or int(si) == last:
			continue
		var rem: float = (float(sd["s"]) - s) * dv
		if rem > -3.0 and rem < bd:
			bd = rem
			best = int(si)
	return best


func _process(delta: float) -> void:
	if not ENABLED or main == null or main.traffic == null or Game.paused:
		return
	_ensure()
	if stops.is_empty():
		return
	if _lamp_mat != null:
		_lamp_mat.emission_energy_multiplier = lerpf(0.2, 3.5, float(main.w3d.night_k))
	var tr0 = main.traffic
	for v in preload("res://world/trafik_lod.gd").ozel(tr0):   # v461 kısa liste
		if not _is_bus(v):
			continue
		if not v.has("base_speed"):
			v["base_speed"] = float(v["speed"])
		if float(v.get("hold", 0.0)) > 0.0:
			continue
		var ni: int = _next_stop(v)
		var k: float = 1.0
		if ni >= 0:
			var sd: Dictionary = stops[ni]
			var rem: float = (float(sd["s"]) - float(v["s"])) * float(v["dir"])
			if rem <= 3.0:
				v["s"] = float(sd["s"])
				v["hold"] = DWELL
				v["bus_last"] = ni
				v["bus_at"] = ni
			else:
				k = clampf(rem / SLOW_PX, 0.3, 1.0)
		if riding and is_same(v, _veh):
			k *= 1.6                                   # binilen otobüs biraz daha hızlı (yolculuk sıkmasın)
		v["speed"] = float(v["base_speed"]) * k
	if waiting:
		_wait_t += delta
		var sw: Dictionary = stops[_wait_si]
		if main.player.position.distance_to(sw["p"]) > NEAR_PX * 2.2:
			waiting = false
			main._on_toast("Duraktan ayrıldın. Otobüs tam o sırada geldi tabii.")
		elif not _veh.is_empty() and float(_veh.get("hold", 0.0)) > 0.0 and int(_veh.get("bus_at", -1)) == _wait_si:
			_board()
		elif _wait_t > 80.0 and not _veh.is_empty():
			_veh["s"] = float(sw["s"])                  # takıldıysa: otobüs "geldi"
			_veh["dir"] = float(sw["dir"])
			_veh["hold"] = DWELL
			_veh["bus_last"] = _wait_si
			_veh["bus_at"] = _wait_si
	if riding:
		if _veh.is_empty():
			riding = false
			return
		var pose: Array = tr0.pose_of(_veh)
		main.player.position = pose[0]
		main.heading = pose[1]
		main.last_move = Vector2.ZERO
		_soz_t -= delta
		if _soz_t <= 0.0:
			_soz_t = SOZ_T
			main._on_toast(String(SOZLER[randi() % SOZLER.size()]))
		var held: bool = float(_veh.get("hold", 0.0)) > 0.0
		if held and _req and int(_veh.get("bus_at", -1)) >= 0:
			_leave(int(_veh["bus_at"]))
			return
		if not held:
			var ni2: int = _next_stop(_veh)
			if ni2 >= 0 and ni2 != _ann_si:
				_ann_si = ni2
				main._on_toast("Sıradaki durak: %s.%s" % [String(stops[ni2]["name"]), "" if _req else " (E: durak isteği)"])


func _stop_near() -> int:
	var pp: Vector2 = main.player.position
	var best: int = -1
	var bd: float = NEAR_PX
	for i in stops.size():
		var d: float = pp.distance_to(stops[i]["p"])
		if d < bd:
			bd = d
			best = i
	return best


func _held_at(si: int) -> Dictionary:
	for v in preload("res://world/trafik_lod.gd").ozel(main.traffic):   # v461
		if _is_bus(v) and float(v.get("hold", 0.0)) > 0.6 and int(v.get("bus_at", -1)) == si:
			return v
	return {}


func _summon(si: int) -> Dictionary:
	var sd: Dictionary = stops[si]
	var pi: int = int(sd["pi"])
	var dv: float = float(sd["dir"])
	var tr0 = main.traffic
	var best: Dictionary = {}
	var bd: float = 1e18
	for v in tr0.vehicles:
		if int(v["path"]) != pi or not _is_bus(v):
			continue
		var behind: float = (float(sd["s"]) - float(v["s"])) * dv
		if float(v["dir"]) != dv:
			behind += 1e6                              # ters yöndeki ancak hat ucunda döner
		if behind < -3.0:
			behind += 1e7
		if behind < bd:
			bd = behind
			best = v
	if best.is_empty():
		# bu hatta otobüs kalmadı: görünmeyen bir arabayı otobüs yap (garajdan çıktı)
		for v2 in tr0.vehicles:
			if int(v2["path"]) == pi and Rect2(v2["src"]) != Veh.DOLMUS_SRC and tr0.position_of(v2).distance_to(main.player.position) > 900.0:
				v2["src"] = Veh.BUS_SRC
				if main.w3d != null:
					main.w3d._veh_kind.clear()             # 3D araç türü önbelleği yenilensin (araba → otobüs)
				best = v2
				bd = 1e18
				break
	if best.is_empty():
		return {}
	var far: bool = tr0.position_of(best).distance_to(main.player.position) > 800.0
	if far and bd > APPROACH_PX:
		var ln: float = float(tr0.paths[pi]["len"])
		best["s"] = clampf(float(sd["s"]) - dv * APPROACH_PX, 0.0, ln)
		best["dir"] = dv
		best["hold"] = 0.0
		best["bus_last"] = -1
		best.erase("bus_at")
	return best


func _board() -> void:
	waiting = false
	if Game.money < FARE:
		main._on_toast("Kart okuyucu: \"BAKİYE YETERSİZ\". Şoför sana baktı, sen yola baktın. Otobüs gitti.")
		_veh = {}
		return
	Game.money -= FARE
	Game.stat("harcama", FARE)
	Game.stat("yolculuk")
	if main.on_scooter:
		main._toggle_scooter()
	riding = true
	_req = false
	_soz_t = 10.0
	_ann_si = -1
	_veh["hold"] = maxf(float(_veh.get("hold", 0.0)), 2.0)
	Sfx.play("tik", -6.0)
	main._on_toast("ŞehirKart'ı bastın: \"Dıt! Tam — %d ₺.\" Otobüse bindin, tutamağa yapıştın. E: durak isteği (bir sonraki durakta inersin)." % FARE)


func _leave(si: int) -> void:
	var sd: Dictionary = stops[si]
	main.player.position = sd["p"]
	main.heading = sd["curb"]
	riding = false
	_req = false
	_veh = {}
	main._on_toast("%s durağında indin. Kapı arkandan \"pşşş\" diye kapandı." % String(sd["name"]))


# E tuşu: true = kullanıldı.
func key_e() -> bool:
	if not ENABLED or main == null:
		return false
	if riding:
		var at: int = int(_veh.get("bus_at", -1))
		if float(_veh.get("hold", 0.0)) > 0.0 and at >= 0:
			_leave(at)
			return true
		if not _req:
			_req = true
			Sfx.play("tik", -4.0, 1.4)
			main._on_toast("Dıt! Durak isteği yandı. Şoför: \"Duydum duydum.\"")
		return true
	if waiting or main.car.driving or main.tram.riding or main.vapur.riding or main.dolmus.riding:
		return false
	_ensure()
	var si: int = _stop_near()
	if si < 0:
		return false
	var hv: Dictionary = _held_at(si)
	if not hv.is_empty():
		_veh = hv
		_board()
		return true
	var bv: Dictionary = _summon(si)
	if bv.is_empty():
		main._on_toast("Bu hatta otobüs yok. Durak tabelasında \"Sefer saatleri değişmiştir\" yazıyor.")
		return true
	_veh = bv
	_wait_si = si
	_wait_t = 0.0
	waiting = true
	var dist: float = absf(float(stops[si]["s"]) - float(bv["s"])) / 8.0
	main._on_toast("%s durağında %s bekliyorsun. Durak ekranı: \"%d dk\" (Türkiye dakikası)." % [String(stops[si]["name"]), String(stops[si]["code"]), maxi(1, int(dist / 160.0) + 1)])
	return true


func hud_prompt() -> Dictionary:
	if not ENABLED or main == null or stops.is_empty():
		return {}
	if riding:
		var at: int = int(_veh.get("bus_at", -1)) if float(_veh.get("hold", 0.0)) > 0.0 else -1
		if at >= 0:
			return {"prompt": "Otobüs · %s" % String(stops[at]["name"]), "prompt_sub": "Kapılar açık · E: in", "prompt_key": "E"}
		var sub: String = "Durak isteği yandı — sıradaki durakta ineceksin" if _req else "E: durak isteği"
		return {"prompt": "Otobüs %s" % String(KODLAR[int(_veh["path"]) % KODLAR.size()]), "prompt_sub": sub + " · V: içeriden/dışarıdan", "prompt_key": "E"}
	if waiting:
		var d: float = main.player.position.distance_to(main.traffic.pose_of(_veh)[0]) / 8.0 if not _veh.is_empty() else 0.0
		return {"prompt": "Otobüs bekleniyor", "prompt_sub": "Durakta kal · otobüs %d m uzakta" % int(d)}
	if main.car.driving or main.tram.riding or main.vapur.riding or main.dolmus.riding:
		return {}
	var si: int = _stop_near()
	if si < 0:
		return {}
	var hv: Dictionary = _held_at(si)
	if not hv.is_empty():
		return {"prompt": "Otobüs durakta (%s)" % String(stops[si]["code"]), "prompt_sub": "E: bin (ŞehirKart %d ₺)" % FARE, "prompt_key": "E"}
	return {"prompt": "%s durağı" % String(stops[si]["name"]), "prompt_sub": "%s · E: otobüs bekle (%d ₺)" % [String(stops[si]["code"]), FARE], "prompt_key": "E"}

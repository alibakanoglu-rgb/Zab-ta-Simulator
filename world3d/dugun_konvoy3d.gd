extends Node3D
# v346 D10b kalan: "düğün konvoyu için görünür araç". Hafta sonu (Cuma akşamı da) 15.00-20.00 oyuncu bir caddeye yakınken
# günde bir kez gerçek bir düğün konvoyu geçer: trafik sistemine (world/vehicles.gd) 4-5 araç eklenir, yavaş gider,
# ışıkta/kuyrukta normal araç gibi bekler.
#  * Önde beyaz gelin arabası: kaputta çiçek aranjmanı, boydan ve enine kırmızı kurdele; arkada dörtlüleri yanıp sönen
#    renkli arabalar, birinin arka camından bayrak sallanıyor. Yakındayken "dıt dıt dıııt" korna dizisi ve balonlar.
#  * E (gelin arabasının yanında): el salla / tebrik et / "kornayı kısın" uyarısı (kavşakta dönüp trafiği kilitlediyse).
#  * Konvoy oyuncunun yanından geçip ~80 m uzaklaşınca (ya da 4 dakika sonra) trafikten çıkar.
# sehir_ritmi3d'nin eski sesli bildirimi aynı gün bayrağını görür ve tekrar çalmaz.
# Bağlantı: world3d.gd setup + ek_etkilesim; world3d._vehicle_kind "renk3d" anahtarını okur. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const VEH = preload("res://world/vehicles.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const PX: float = 8.0
const HIZ: float = 46.0                      # px/s (≈ 21 km/s'nin altında, konvoy temposu)
const ARA: float = 62.0                      # araçlar arası (px)
const RENK: Array = [Color(0.95, 0.95, 0.93), Color(0.08, 0.08, 0.1), Color(0.55, 0.08, 0.1), Color(0.5, 0.52, 0.55), Color(0.12, 0.2, 0.42)]
const BALON: Array = ["Gelin geliyooor!", "Dıt dıt dıııt!", "Allah mesut etsin!", "Kız evi bizden önce gitti!", "Damat camdan el sallıyor!"]

var w = null
var _arac: Array = []                        # traffic.vehicles içindeki konvoy sözlükleri (sıra 0 = gelin arabası)
var _sus: Array = []                         # her aracın süs düğümü
var _dort: Array = []                        # dörtlü ışık düğümleri
var _bitis_s: float = 0.0
var _sure: float = 0.0
var _korna_t: float = 0.0
var _balon_t: float = 0.0
var _t: float = 0.0
var _an: float = 0.0
var _uyarildi: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _umat: StandardMaterial3D = null
var _mat: StandardMaterial3D = null


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 6061
	_umat = StandardMaterial3D.new()
	_umat.vertex_color_use_as_albedo = true
	_umat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.7


func _tr():
	if w == null or w.main == null:
		return null
	return w.main.get("traffic")


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	if not _arac.is_empty():
		_adim(delta)
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 5.0
	var h: float = Game.hour()
	var gun: int = Game.weekday()
	if not ((gun >= 5 and h >= 15.0 and h < 20.0) or (gun == 4 and h >= 18.0 and h < 20.0)):
		return
	var k: String = "ritim_dugun_%d" % Game.day
	if Game.flags.has(k) or _rng.randf() > 0.08:
		return
	if w.mekan != null and bool(w.mekan.inside):
		return
	if _baslat(w.main.player.position):
		Game.flags[k] = true


# ---------- kurulum ----------
func _baslat(me: Vector2) -> bool:
	var tr0 = _tr()
	if tr0 == null or not ("paths" in tr0):
		return false
	var bpi: int = -1
	var bs: float = 0.0
	var bd: float = 320.0                     # en çok 40 m uzaktaki cadde
	for pi in tr0.paths.size():
		var p: Dictionary = tr0.paths[pi]
		if String(p.get("kind", "")) != "yol" or bool(p.get("mb", false)):
			continue
		var pts: PackedVector2Array = p["pts"]
		var cum: PackedFloat32Array = p["cum"]
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var ab: Vector2 = b - a
			var L2: float = ab.length_squared()
			if L2 < 1.0:
				continue
			var tt: float = clampf((me - a).dot(ab) / L2, 0.0, 1.0)
			var d: float = me.distance_to(a + ab * tt)
			if d < bd:
				bd = d
				bpi = pi
				bs = cum[i - 1] + sqrt(L2) * tt
	if bpi < 0:
		return false
	var pp: Dictionary = tr0.paths[bpi]
	var uz: float = float(pp["len"])
	var yonler: Array = [1.0] if bool(pp.get("tek", false)) else ([1.0, -1.0] if _rng.randf() < 0.5 else [-1.0, 1.0])
	for yv in yonler:
		var dir: float = float(yv)
		var s0: float = bs - dir * 520.0     # oyuncudan ~65 m geride başlar
		var adet: int = 0
		for k in range(5):
			var s: float = s0 - dir * ARA * float(k)
			if s < 0.0 or s > uz:
				break
			adet += 1
		if adet < 3:
			continue
		for k2 in range(adet):
			var rk: Color = RENK[0] if k2 == 0 else RENK[1 + _rng.randi() % (RENK.size() - 1)]
			var v: Dictionary = {"path": bpi, "s": s0 - dir * ARA * float(k2), "dir": dir, "speed": HIZ, "src": VEH.CAR_SRC[0],
				"lane": 14.0, "wait": 0.0, "honk_cd": 9999.0, "renk3d": rk, "konvoy": k2}
			tr0.vehicles.append(v)
			_arac.append(v)
			_sus_kur(k2)
		_bitis_s = bs + dir * 640.0
		_sure = 0.0
		_korna_t = 1.0
		_balon_t = 3.0
		_uyarildi = false
		var l: Array = ["Uzaktan kornalar: dıt dıt dıııt! Bir düğün konvoyu yaklaşıyor; önde kurdeleli beyaz gelin arabası.",
			"Caddenin başından dörtlüleri yanan bir konvoy geliyor. Gelin arabasının kaputunda çiçekler, arkadaki arabanın camından bayrak sarkıyor."]
		Game.toast.emit(String(l[_rng.randi() % l.size()]))
		return true
	return false


func _sus_kur(k: int) -> void:
	var n: Node3D = Node3D.new()
	add_child(n)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gl: SurfaceTool = SurfaceTool.new()
	gl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kirmizi: Color = Color(0.85, 0.08, 0.12)
	if k == 0:
		# gelin arabası: kaputta boydan + enine kurdele, çiçek aranjmanı, aynalara tül
		VM.box(st, Vector3(0.0, 0.97, -1.55), Vector3(0.09, 0.02, 1.25), kirmizi)
		VM.box(st, Vector3(0.0, 0.97, -1.55), Vector3(1.55, 0.02, 0.09), kirmizi)
		VM.box(st, Vector3(0.0, 1.03, -1.55), Vector3(0.36, 0.1, 0.26), Color(0.3, 0.5, 0.25))
		var cic: Array = [Color(1.0, 1.0, 1.0), Color(1.0, 0.75, 0.85), Color(0.95, 0.3, 0.45)]
		for i in range(9):
			var o: Vector3 = Vector3(-0.15 + float(i % 3) * 0.15, 1.12 + floorf(float(i) / 3.0) * 0.02, -1.66 + floorf(float(i) / 3.0) * 0.11)
			VM.box(gl, o, Vector3(0.09, 0.07, 0.09), cic[i % cic.size()])
		for sx in [-1.0, 1.0]:
			VM.box(st, Vector3(sx * 0.98, 1.05, -0.85), Vector3(0.08, 0.06, 0.14), Color(0.97, 0.97, 0.97))       # aynada tül
			VM.box(st, Vector3(sx * 1.0, 0.92, -0.75), Vector3(0.03, 0.22, 0.04), Color(0.97, 0.97, 0.97))
		VM.box(st, Vector3(0.0, 1.06, 2.05), Vector3(0.9, 0.18, 0.02), Color(0.98, 0.98, 0.96))                # arka "Mutluluklar" levhası
		var lb: Label3D = Label3D.new()
		lb.text = "MUTLULUKLAR"
		lb.font = preload("res://fonts/Inter-Bold.otf")
		lb.font_size = 22
		lb.pixel_size = 0.0035
		lb.modulate = kirmizi
		lb.outline_size = 0
		lb.position = Vector3(0.0, 1.06, 2.07)
		lb.double_sided = false
		lb.visibility_range_end = 30.0
		n.add_child(lb)
	elif k == 1:
		# arka camdan sarkan bayrak (sopayla)
		VM.box(st, Vector3(0.95, 1.45, 0.9), Vector3(0.03, 0.7, 0.03), Color(0.6, 0.45, 0.3))
		VM.box(st, Vector3(1.0, 1.65, 1.15), Vector3(0.02, 0.32, 0.48), Color(0.86, 0.06, 0.1))
		VM.box(st, Vector3(1.012, 1.66, 1.1), Vector3(0.01, 0.1, 0.1), Color(0.98, 0.98, 0.98))
	else:
		# kurdeleli yan aynalar
		for sx2 in [-1.0, 1.0]:
			VM.box(st, Vector3(sx2 * 1.0, 0.92, -0.75), Vector3(0.03, 0.22, 0.04), kirmizi if k % 2 == 0 else Color(0.97, 0.97, 0.97))
	for pr in [[st, _mat], [gl, _umat]]:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = (pr[0] as SurfaceTool).commit()
		mi.material_override = pr[1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 120.0
		n.add_child(mi)
	# dörtlüler (yanıp söner)
	var ds: SurfaceTool = SurfaceTool.new()
	ds.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [Vector3(-0.62, 0.74, -2.17), Vector3(0.62, 0.74, -2.17), Vector3(-0.62, 0.78, 2.17), Vector3(0.62, 0.78, 2.17)]:
		VM.box(ds, q, Vector3(0.16, 0.1, 0.16), Color(1.0, 0.55, 0.05))
	var dm: MeshInstance3D = MeshInstance3D.new()
	dm.mesh = ds.commit()
	dm.material_override = _umat
	dm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dm.visibility_range_end = 120.0
	n.add_child(dm)
	n.visible = false
	_sus.append(n)
	_dort.append(dm)


# ---------- her kare ----------
func _adim(delta: float) -> void:
	var tr0 = _tr()
	if tr0 == null or not _icinde(tr0):
		_bitir()                                  # bölge değişti / trafik yeniden kuruldu
		return
	_sure += delta
	var me: Vector2 = w.main.player.position
	var en_yakin: float = 1e9
	var yanik: bool = fmod(_an, 0.8) < 0.45
	for i in _arac.size():
		var v: Dictionary = _arac[i]
		var pose: Array = tr0.pose_of(v)
		var pp: Vector2 = pose[0]
		var dr: Vector2 = pose[1]
		en_yakin = minf(en_yakin, pp.distance_to(me))
		var n: Node3D = _sus[i]
		var x: float = pp.x / PX
		var z: float = pp.y / PX
		n.transform = Transform3D(Basis(Vector3.UP, atan2(-dr.x, -dr.y)), Vector3(x, TR3.at(x, z), z))
		n.visible = true
		(_dort[i] as Node3D).visible = yanik
	# korna dizisi ve balonlar (yakındayken)
	var lider: Dictionary = _arac[0]
	var lp: Vector2 = tr0.position_of(lider)
	var dl: float = lp.distance_to(me)
	_korna_t -= delta
	if _korna_t <= 0.0:
		_korna_t = _rng.randf_range(5.0, 8.0) if not _uyarildi else _rng.randf_range(16.0, 24.0)
		if dl < 720.0:
			var db: float = -4.0 - dl / 720.0 * 16.0 - (8.0 if _uyarildi else 0.0)
			var dizi: Array = [[0.0, 1.0], [0.25, 1.0], [0.5, 0.95], [1.1, 1.15], [1.35, 1.15], [1.6, 1.1]]
			for e in dizi:
				var ea: Array = e
				get_tree().create_timer(float(ea[0]) + 0.01).timeout.connect(func() -> void: Sfx.play("korna", db, float(ea[1])))
	_balon_t -= delta
	if _balon_t <= 0.0:
		_balon_t = _rng.randf_range(6.0, 10.0)
		if dl < 400.0 and w.main.get("bubbles") != null:
			var bi: int = _rng.randi() % _arac.size()
			w.main.bubbles.say(tr0.position_of(_arac[bi]), String(BALON[_rng.randi() % BALON.size()]))
	# bitiş: lider oyuncuyu geçip ~80 m uzaklaştı ya da 4 dk doldu (oyuncu uzaktayken çıkar)
	var ls: float = float(lider["s"])
	var dir: float = float(lider["dir"])
	var gecti: bool = (ls - _bitis_s) * dir > 0.0
	if (gecti and en_yakin > 400.0) or (_sure > 240.0 and en_yakin > 300.0) or _sure > 420.0:
		_bitir()


func _icinde(tr0) -> bool:
	var v0: Dictionary = _arac[0]
	for v in tr0.vehicles:
		if is_same(v, v0):
			return true
	return false


func _bitir() -> void:
	var tr0 = _tr()
	if tr0 != null:
		for v in _arac:
			tr0.vehicles.erase(v)
	_arac.clear()
	for n in _sus:
		if is_instance_valid(n):
			(n as Node).queue_free()
	_sus.clear()
	_dort.clear()


# ---------- etkileşim ----------
func _yakin() -> bool:
	var tr0 = _tr()
	if _arac.is_empty() or tr0 == null or bool(w.main.car.driving):
		return false
	return tr0.position_of(_arac[0]).distance_to(w.main.player.position) < 7.0 * PX


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Düğün konvoyu (gelin arabası)", "prompt_sub": "E: el salla · tebrik et · kornayı kıs uyarısı", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var ops: Array = [{"t": "El salla", "cb": _el_salla}, {"t": "Tebrik et (\"Allah mesut etsin\")", "cb": _tebrik}]
	if not _uyarildi:
		ops.append({"t": "Uyar: \"Kornayı kısın, mahallede hasta var\"", "cb": _uyar})
	w.main.menu.open("Düğün konvoyu", ops)
	return true


func _el_salla() -> void:
	Game.toast.emit("El salladın. Gelin arabasının arka camı indi; damat el salladı, gelin duvağının altından gülümsedi. Arkadaki arabadan biri \"Zabıta abi de geldi!\" diye bağırdı; konvoy bir tur daha korna çaldı.")


func _tebrik() -> void:
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("\"Allah mesut etsin!\" dedin. Gelin arabasını kullanan dayı camdan bir lokum kutusu uzattı: \"Al evladım, bizden.\" Lokumun üstünde küçük bir kurdele var. (Vicdan +1)")


func _uyar() -> void:
	_uyarildi = true
	Game.amir += 1
	Game.stat("uyari")
	Game.stats_changed.emit()
	Game.toast.emit("Konvoyun önüne geçip kibarca el kaldırdın: \"Kornayı kısın, mahallede hasta var.\" Damat başını salladı; kornalar seyrekleşti, yerine camdan alkış geldi. Düğün sessiz olmaz ama kibar olabilir. (Amir +1)")

extends Node3D
# v208 D6b: Motorlu kurye — kaldırıma çıkan motor (zabıta olayı).
#  * 11.00-23.30 arası, oyuncu dışarıdayken 1-2.5 dakikada bir: 25-70 m içindeki bir lokantanın (Game.venues
#    "yemek") önüne bir kurye motoru KALDIRIMDAN gelir (kırmızı "Doyurgan" çantalı kurye, kask), kapının önüne
#    kaldırıma park eder, kurye inip telefonuna bakarak siparişi bekler (25-40 sn), sonra yine kaldırımdan gider.
#    Öğle (12-14) ve akşam (19-22) yemek saatinde daha sık. Yanından vızır geçerse "Kenara abi!" baloncuğu.
#  * Park hâlindeyken motorun yanında E: tutanak (kaldırım işgali: Amir +1, Vicdan −1), sözlü uyarı + motoru yola
#    indirtme (Vicdan +1), sohbet. Her motor için bir kez.
#  * Motor kodla çizilir (iki teker, gövde, sele, gidon, far); kurye karakter fabrikası "kurye" modeli ("sur" kipi).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const TR = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const SOZ: Array = ["\"Abi on dakikada teslim yazıyor uygulamada, ben de on dakikada teslim ediyorum. Kaldırım kısa yol.\"",
	"\"Günde kırk paket. Her biri 'kapıya kadar' istiyor; kapı dördüncü katta, asansör yok.\"",
	"\"Puanım 4,9. Bir teyze soğuk geldi diye bir yıldız verdi; çorbaydı, buz gibi değildi, ılıktı.\"",
	"\"Yağmurda müşteri bahşiş verir, güneşte vermez. Ben yağmuru severim artık.\""]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _bekle: float = 20.0
var _mat: StandardMaterial3D = null
var _motor_mesh: ArrayMesh = null
var _m: Dictionary = {}                      # aktif motor: {kok, d, rn, hal, a, b, s, v, sure, yon, denetim, uyardi}
var _an: float = 0.0
var _soz: Label3D = null
var _soz_t: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.6


func _tt(pm: Vector2) -> int:
	return Game.tile_type(pm * PX)


func _kaldirim(pm: Vector2) -> bool:
	var k: int = _tt(pm)
	return k == 1 or k == 2 or k == 8


func _zemin(pm: Vector2) -> float:
	return TR.at(pm.x, pm.y) + (0.0 if _tt(pm) == 5 else 0.15)


func _hat(a: Vector2, b: Vector2) -> bool:
	var L: float = a.distance_to(b)
	var n: int = int(ceil(L / 1.5))
	for i in range(n + 1):
		if not _kaldirim(a.lerp(b, float(i) / float(maxi(n, 1)))):
			return false
	return true


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


# ---------- döngü ----------
func _process(delta: float) -> void:
	if w == null or w.main == null or Game.paused:
		return
	_an += delta
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	if not _m.is_empty():
		_adim(delta)
		return
	_bekle -= delta
	if _bekle > 0.0:
		return
	var h: float = Game.hour()
	var yogun: bool = (h >= 12.0 and h < 14.0) or (h >= 19.0 and h < 22.0)
	_bekle = _rng.randf_range(45.0, 90.0) if yogun else _rng.randf_range(80.0, 150.0)
	if h < 11.0 or h >= 23.5 or _icerde() or bool(w.main.car.driving) or w.mekan == null or not w.mekan.has_method("_cerceve"):
		return
	_dogur()


func _dogur() -> void:
	var me: Vector2 = w.main.player.position / PX
	var adaylar: Array = []
	for v in Game.venues:
		if String(v.get("c", "")) != "yemek":
			continue
		var d: float = me.distance_to(Game.venue_pos(v) / PX)
		if d > 25.0 and d < 70.0:
			adaylar.append(v)
	adaylar.shuffle()
	for v in adaylar:
		var c: Dictionary = w.mekan._cerceve(v)
		var a: Vector2 = c["a"]
		var f: Vector2 = c["f"]
		var r: Vector2 = c["r"]
		var park: Vector2 = a + f * 1.0
		if not _kaldirim(park):
			continue
		var yon: float = 1.0 if _rng.randf() < 0.5 else -1.0
		var bas: Vector2 = park + r * yon * 22.0
		if not _hat(bas, park):
			yon = -yon
			bas = park + r * yon * 22.0
			if not _hat(bas, park):
				continue
		var son: Vector2 = park - r * yon * 22.0
		if not _hat(park, son):
			son = bas                             # öbür yön kapalıysa geldiği yoldan döner
		_kur(bas, park, son, f)
		return


func _kur(bas: Vector2, park: Vector2, son: Vector2, f: Vector2) -> void:
	if _motor_mesh == null:
		_motor_mesh = _mesh()
	var kok: Node3D = Node3D.new()
	add_child(kok)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _motor_mesh
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kok.add_child(mi)
	var lb: Label3D = Label3D.new()
	lb.font = FONT
	lb.text = "DOYURGAN"
	lb.font_size = 32
	lb.pixel_size = 0.004
	lb.modulate = Color(1.0, 1.0, 1.0)
	lb.outline_size = 0
	lb.position = Vector3(0.0, 1.38, 0.86)
	lb.visibility_range_end = 35.0
	kok.add_child(lb)
	var n: Node3D = KR.yukle("kurye")
	var d: Dictionary = {}
	if n != null:
		kok.add_child(n)
		d = KR.hazirla(n)
		if d.get("sk") == null:
			n.queue_free()
			d = {}
	_m = {"kok": kok, "d": d, "hal": "gel", "a": bas, "b": park, "son": son, "f": f, "s": 0.0, "v": 6.5,
		"sure": _rng.randf_range(25.0, 40.0), "denetim": false, "uyardi": false}
	_yerles(bas, (park - bas).normalized())
	_binik(true)


# Kurye motorda ("sur") ya da motorun yanında ayakta ("dur").
func _binik(evet: bool) -> void:
	var d: Dictionary = _m["d"]
	if d.is_empty():
		return
	var n: Node3D = d["n"]
	if evet:
		var hp: Vector3 = Vector3(0.0, 0.82, 0.18)
		n.transform = Transform3D(Basis(), hp - Vector3(d["hips0"]))
	else:
		n.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.75, 0.0, 0.1))


func _yerles(p: Vector2, yon: Vector2) -> void:
	var kok: Node3D = _m["kok"]
	kok.position = Vector3(p.x, _zemin(p), p.y)
	if yon.length_squared() > 0.0001:
		kok.rotation.y = atan2(-yon.x, -yon.y)


func _adim(delta: float) -> void:
	var kok: Node3D = _m["kok"]
	if not is_instance_valid(kok):
		_m = {}
		return
	var d: Dictionary = _m["d"]
	var me: Vector2 = w.main.player.position / PX
	var hal: String = String(_m["hal"])
	if hal == "bekle":
		if not d.is_empty():
			KR.poz(d, "dur", _an, 2.0)
		_m["sure"] = float(_m["sure"]) - delta
		if float(_m["sure"]) <= 0.0:
			_m["hal"] = "git"
			_m["a"] = _m["b"]
			_m["b"] = _m["son"]
			_m["s"] = 0.0
			_m["v"] = 1.5
			_binik(true)
		return
	if not d.is_empty():
		d["dir"] = 0.0
		KR.poz(d, "sur", _an, 1.0)
	var a: Vector2 = _m["a"]
	var b: Vector2 = _m["b"]
	var L: float = maxf(a.distance_to(b), 0.01)
	var v: float = float(_m["v"])
	if hal == "gel":
		v = clampf((L - float(_m["s"])) * 0.9, 1.2, 6.5)      # kapıya yaklaşırken yavaşlar
	else:
		v = minf(7.0, v + delta * 2.5)
	_m["v"] = v
	var s: float = float(_m["s"]) + v * delta
	_m["s"] = s
	var p: Vector2 = a.lerp(b, minf(s / L, 1.0))
	_yerles(p, b - a)
	if not bool(_m["uyardi"]) and p.distance_to(me) < 3.0 and v > 2.0:
		_m["uyardi"] = true
		_balon("Kenara abi! Paket soğuyor!", kok.position + Vector3(0.0, 2.3, 0.0))
		if p.distance_to(me) < 1.8:
			Game.toast.emit("Bir kurye motoru kaldırımdan dibinden geçti; çantasındaki lahmacun kokusu yüzüne çarptı. Kaldırım motor yolu değil.")
	if s >= L:
		if hal == "gel":
			_m["hal"] = "bekle"
			_binik(false)
			# park: motor kapıya yan, yan ayağında hafif yatık
			kok.rotation.z = 0.08
		else:
			kok.queue_free()
			_m = {}
	elif kok.rotation.z != 0.0:
		kok.rotation.z = 0.0


func _balon(s: String, p: Vector3) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 40
		_soz.pixel_size = 0.0045
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		_soz.modulate = Color(1.0, 0.97, 0.85)
		add_child(_soz)
	_soz.text = s
	_soz.position = p
	_soz_t = 3.0
	_soz.visible = true


# Kurye motoru (önü −Z): iki teker, kırmızı gövde, siyah sele, gidon, far; arkada kırmızı taşıma kutusu.
func _mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var siyah: Color = Color(0.06, 0.06, 0.07)
	var kir: Color = Color(0.82, 0.12, 0.1)
	var gri: Color = Color(0.55, 0.56, 0.58)
	for z in [-0.68, 0.62]:
		VM.box(st, Vector3(0.0, 0.3, float(z)), Vector3(0.12, 0.6, 0.6), siyah)          # teker (kare kesit, uzaktan yuvarlak)
		VM.box(st, Vector3(0.0, 0.3, float(z)), Vector3(0.13, 0.42, 0.42), gri)
	VM.box(st, Vector3(0.0, 0.55, -0.05), Vector3(0.36, 0.3, 1.0), kir)                    # gövde
	VM.box(st, Vector3(0.0, 0.42, -0.1), Vector3(0.3, 0.12, 0.7), gri)                     # ayak basma
	VM.box(st, Vector3(0.0, 0.78, 0.22), Vector3(0.32, 0.1, 0.7), siyah)                   # sele
	VM.box(st, Vector3(0.0, 0.85, -0.62), Vector3(0.3, 0.55, 0.16), kir)                   # ön kalkan
	VM.box(st, Vector3(0.0, 1.12, -0.6), Vector3(0.7, 0.05, 0.05), siyah)                  # gidon
	VM.box(st, Vector3(0.0, 0.98, -0.71), Vector3(0.16, 0.1, 0.04), Color(1.0, 0.95, 0.8))  # far
	VM.box(st, Vector3(0.0, 0.7, 0.72), Vector3(0.18, 0.06, 0.04), Color(0.9, 0.05, 0.05)) # stop
	VM.box(st, Vector3(0.0, 1.1, 0.62), Vector3(0.48, 0.44, 0.44), kir)                    # taşıma kutusu
	VM.box(st, Vector3(0.0, 1.1, 0.845), Vector3(0.36, 0.14, 0.01), Color(0.98, 0.98, 0.95))
	st.generate_normals()
	return st.commit()


# ---------- etkileşim ----------
func _yakin() -> bool:
	if _m.is_empty() or String(_m["hal"]) != "bekle" or bool(_m["denetim"]):
		return false
	if w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var kok: Node3D = _m["kok"]
	var me: Vector2 = w.main.player.position / PX
	return me.distance_to(Vector2(kok.position.x, kok.position.z)) < 2.6


func hud_prompt() -> Dictionary:
	if not ENABLED or not _yakin():
		return {}
	return {"prompt": "Kaldırımda kurye motoru", "prompt_sub": "E: tutanak · uyar · sohbet", "prompt_key": "E"}


func key_e() -> bool:
	if not ENABLED or not _yakin():
		return false
	w.main.menu.open("Kurye motoru kaldırımda", [
		{"t": "Tutanak tut: kaldırım işgali", "cb": _tutanak},
		{"t": "Sözlü uyar, motoru yola indirt", "cb": _uyar},
		{"t": "Sohbet et", "cb": _sohbet}])
	return true


func _tutanak() -> void:
	if _m.is_empty():
		return
	_m["denetim"] = true
	Game.advance_minutes(6)
	Game.stat("denetim")
	Game.stat("ceza")
	Game.amir += 1
	Game.vicdan -= 1
	Game.stats_changed.emit()
	Game.toast.emit("Tutanak tuttun: kaldırımda motorlu araç. Kurye plakayı yazdırırken siparişin soğuduğunu, puanının düşeceğini, ayın sonunu getiremediğini anlattı. Kural kural. (Amir +1, Vicdan −1)")
	_m["sure"] = minf(float(_m["sure"]), 2.0)


func _uyar() -> void:
	if _m.is_empty():
		return
	_m["denetim"] = true
	Game.advance_minutes(3)
	Game.stat("uyari")
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Kuryeyi sözlü uyardın. Motoru kaldırımdan yola indirdi, \"Haklısın abi, bir daha yok\" dedi. Bir dahakinin ne zaman olduğunu ikiniz de biliyorsunuz. (Vicdan +1)")
	# yola iner: dönüş yolunu kaldırım yerine sokak tarafına kaydır
	var f: Vector2 = _m["f"]
	_m["son"] = Vector2(_m["son"]) - f * 2.5
	_m["sure"] = minf(float(_m["sure"]), 2.0)


func _sohbet() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(SOZ[_rng.randi() % SOZ.size()]))

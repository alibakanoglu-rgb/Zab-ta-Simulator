extends Node3D
# v257 D-İNŞAAT b + D-ÇEŞİT kalanları: Sokakta oynayan çocuklar.
#  * Şantiye kum yığını: mesai dışında (hafta içi 18.00 sonrası, Pazar bütün gün) gün ışığında, kuru havada, oyuncunun
#    ~60 m çevresindeki en yakın iki şantiyeden birinin kumunda 1-2 çocuk: kumdan kale yapan (oturmuş, yanında kova +
#    kürek + kale), tepede zıplayan. santiye3d `_siteler` kaydını okur (kum yeri santiye3d ile aynı formül).
#  * Yaprak yığını: Cumartesi-Pazar 09.30-12.30 arası çöpçünün bıraktığı yaprak yığınının (yaprak_supur3d YIGINLAR)
#    birine kollar havada atlayıp duran çocuk; her düşüşte yapraklar havalanır.
#  * E: kum başında "şantiye tehlikeli, çıkın" (Vicdan +1) / güvenlik bandı yok tutanağı (Amir +1) / kaleye kule ekle;
#    yaprakta "yığını dağıtma" ricası ya da sen de atla (Enerji −2, Vicdan +1).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const T_ROAD: int = 5
const WALK_Y: float = 0.15
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const KR = preload("res://world3d/karakter3d.gd")
const YS = preload("res://world3d/yaprak_supur3d.gd")
const COCUK: Array = ["yaya_afacan_1", "yaya_afacan_2"]
const KUM_CIK: Array = [
	"\"Çocuklar, burası şantiye; çivi var, demir var!\" İkisi de kovasını kaptı. Biri dönüp sordu: \"Abi kumu eve götürsek olur mu?\" Bir kova kum, bir de söz: yarın parka gidecekler. (Vicdan +1)",
	"Çocukları kum yığınından indirdin. Küçük olan ağlamaklı: \"Kalemiz yarım kaldı!\" Kaleyi kaldırımın kenarına taşıdınız; inşaat ustası bile gülümsedi. (Vicdan +1)",
]
const KUM_TUTANAK: String = "Şantiyenin etrafında bant yok, kum kaldırıma taşmış, çocuklar içinde. Müteahhidi aradın: \"Abi Pazar günü kim gelir şantiyeye?\" — \"Çocuklar geliyor işte!\" Tutanak tutuldu, yarın bant çekilecek. (Amir +1)"
const KUM_KULE: String = "Kaleye bir kule ekledin, bir de hendek. Çocuklar seni \"mimar abi\" ilan etti. Kalenin kapısına bir tuğla parçası: \"ZABITA KALESİ\". Kimse yıkamaz artık."
const YAPRAK_ATLA: String = "Sen de atladın! Yapraklar havalandı, çocuk kahkahadan yere yattı. Çöpçü abi uzaktan baktı, başını salladı, gülümsedi: \"Yeniden toplarız.\" (Enerji −2, Vicdan +1)"
const YAPRAK_RICA: String = "\"Çöpçü abi bunları toplamak için iki saat uğraştı, dağıtma güzelim.\" Çocuk durdu, düşündü, sonra dağılan yaprakları elleriyle yığına geri itmeye başladı. Torbanın ağzını birlikte bağladınız."

var w = null
var sn = null                          # santiye3d
var _mat: StandardMaterial3D = null
var _root: Node3D = null
var _anah: String = ""
var _t: float = 0.0
var _an: float = 0.0
var _kisiler: Array = []               # [d, kip, sd]
var _atlayan: Dictionary = {}          # {d, n, p: Vector3, toz, sd}
var _kum: Array = []                   # Vector2 kum yerleri (etkileşim)
var _yaprak: Vector2 = Vector2(1e9, 1e9)


func setup(wd, santiye) -> void:
	w = wd
	sn = santiye
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	if not _atlayan.is_empty():
		var n: Node3D = _atlayan["n"]
		if is_instance_valid(n):
			var ph: float = fmod(_an * 0.9 + float(_atlayan["sd"]), 1.0)
			var zip: float = 4.0 * ph * (1.0 - ph) * 0.55
			n.position = (_atlayan["p"] as Vector3) + Vector3(0.0, zip, 0.0)
			KR.poz(_atlayan["d"], "oyna", _an, float(_atlayan["sd"]))
			var tz: CPUParticles3D = _atlayan["toz"]
			if is_instance_valid(tz):
				tz.emitting = ph < 0.12 or ph > 0.94
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if _root != null and is_instance_valid(_root):
		_root.visible = not _icerde()
	var pm: Vector2 = w.main.player.position / PX
	var h: float = Game.hour()
	var yg: Vector2 = Vector2(1e9, 1e9)
	if not YS.YIGINLAR.is_empty():
		yg = (YS.YIGINLAR[0] as Array)[0]
	var anah: String = "%d|%d|%s|%s|%d|%d|%d|%d" % [Game.day, int(h * 4.0), str(_yagmur()), String(Game.region), int(floor(pm.x / 30.0)), int(floor(pm.y / 30.0)), int(yg.x), int(yg.y)]
	if anah != _anah:
		_anah = anah
		_kur(pm, h)


func _temizle() -> void:
	_kisiler.clear()
	_atlayan = {}
	_kum.clear()
	_yaprak = Vector2(1e9, 1e9)
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null


func _kur(pm: Vector2, h: float) -> void:
	_temizle()
	if _yagmur() or h < 9.5 or h > 18.7:
		return
	_root = Node3D.new()
	_root.name = "CocukOyun"
	add_child(_root)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_kum_kur(st, pm)
	var wd: int = Game.weekday()
	if wd >= 5 and h < 12.5:
		_yaprak_kur(pm)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 60.0
	_root.add_child(mi)


func _kum_kur(st: SurfaceTool, pm: Vector2) -> void:
	if sn == null or not is_instance_valid(sn) or bool(sn._mesai()):
		return
	var siteler = sn.get("_siteler")
	if siteler == null:
		return
	var sirali: Array = []
	for s in siteler:
		var sd: Dictionary = s
		if not bool(sd.get("tasar", false)):
			continue
		var dd: float = pm.distance_to(Vector2(sd["p"]))
		if dd < 60.0:
			sirali.append([dd, sd])
	sirali.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	for i in range(mini(2, sirali.size())):
		var s2: Dictionary = sirali[i][1]
		var hh: int = int(float(s2["h"]) * 1000.0) + Game.day * 7
		if hh % 3 == 2:
			continue                            # bugün bu kumda çocuk yok
		var c: Vector2 = s2["c"]
		var n: Vector2 = s2["n"]
		var al: Vector2 = s2["al"]
		var kum: Vector2 = c + n * 1.55 + al * 2.2
		var y: float = TR3.at(kum.x, kum.y) + (0.01 if int(s2["tt"]) == T_ROAD else WALK_Y)
		_kum.append(kum)
		# kumdan kale yapan çocuk: yığının dibinde oturur
		var kp: Vector2 = kum + al * 0.95 - n * 0.35
		_kisi(String(COCUK[hh % 2]), Vector3(kp.x, y, kp.y), -al, "otur", float(i) * 1.7)
		var kale: Vector2 = kp - al * 0.45 + n * 0.25
		VM.box(st, Vector3(kale.x, y + 0.08, kale.y), Vector3(0.3, 0.16, 0.3), Color(0.74, 0.62, 0.4))
		VM.box(st, Vector3(kale.x, y + 0.21, kale.y), Vector3(0.12, 0.12, 0.12), Color(0.72, 0.6, 0.38))
		for sx in [-1.0, 1.0]:
			VM.box(st, Vector3(kale.x + float(sx) * 0.13, y + 0.2, kale.y + 0.13), Vector3(0.06, 0.1, 0.06), Color(0.72, 0.6, 0.38))
		var kv: Vector2 = kp + n * 0.4
		VM.box(st, Vector3(kv.x, y + 0.09, kv.y), Vector3(0.16, 0.18, 0.16), Color(0.95, 0.75, 0.1))     # sarı kova
		VM.box(st, Vector3(kv.x + 0.22, y + 0.02, kv.y), Vector3(0.28, 0.03, 0.06), Color(0.2, 0.5, 0.9))  # mavi kürek
		# ikinci çocuk tepede zıplıyor (bazı günler)
		var kedi_yok: bool = int(float(s2["h"]) * 1000.0) % 3 == 0     # santiye_olay3d kedisi tepedeyse zıplanmaz
		if kedi_yok and _atlayan.is_empty():
			_atla_kur(String(COCUK[(hh + 1) % 2]), Vector3(kum.x, y + 0.55, kum.y), Color(0.78, 0.66, 0.44, 1.0), float(i) * 0.37)


func _yaprak_kur(pm: Vector2) -> void:
	var en: float = 45.0
	var sec: Array = []
	for e in YS.YIGINLAR:
		var a: Array = e
		var q: Vector2 = a[0]
		var dd: float = q.distance_to(pm)
		if dd < en:
			en = dd
			sec = a
	if sec.is_empty():
		return
	var q2: Vector2 = sec[0]
	if absi(int(q2.x * 3.0 + q2.y) + Game.day) % 3 == 0:
		return                                  # her yığında çocuk yok
	_yaprak = q2
	_atla_kur(String(COCUK[Game.day % 2]), Vector3(q2.x, float(sec[1]) + 0.05, q2.y), Color(0.75, 0.5, 0.18, 1.0), 0.61)


func _atla_kur(ad: String, p: Vector3, renk: Color, sd: float) -> void:
	if not _atlayan.is_empty():
		return
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = p
	nd.rotation.y = sd * 10.0
	var toz: CPUParticles3D = CPUParticles3D.new()
	toz.amount = 26
	toz.lifetime = 1.1
	toz.local_coords = false
	toz.direction = Vector3(0.0, 1.0, 0.0)
	toz.spread = 70.0
	toz.initial_velocity_min = 0.8
	toz.initial_velocity_max = 1.8
	toz.gravity = Vector3(0.0, -2.5, 0.0)
	toz.scale_amount_min = 0.6
	toz.scale_amount_max = 1.3
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.08, 0.06)
	var pmat: StandardMaterial3D = StandardMaterial3D.new()
	pmat.albedo_color = renk
	pmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.material = pmat
	toz.mesh = qm
	toz.emitting = false
	toz.position = Vector3(p.x, p.y, p.z)
	_root.add_child(toz)
	_atlayan = {"d": d, "n": nd, "p": p, "toz": toz, "sd": sd}


func _kisi(ad: String, p: Vector3, bak: Vector2, kip: String, sd: float) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = p
	var b: Vector2 = bak.normalized()
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])


# ---------- etkileşim ----------
func _yakin() -> String:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde() or _root == null:
		return ""
	var pm: Vector2 = w.main.player.position / PX
	for k in _kum:
		if (k as Vector2).distance_to(pm) < 3.0:
			return "kum"
	if _yaprak.distance_to(pm) < 2.6:
		return "yaprak"
	return ""


func hud_prompt() -> Dictionary:
	var y: String = _yakin()
	if y == "kum":
		return {"prompt": "Şantiyenin kumunda oynayan çocuklar", "prompt_sub": "E: tehlikeli, çıkın · bant yok tutanağı · kaleye kule", "prompt_key": "E"}
	if y == "yaprak":
		return {"prompt": "Yaprak yığınına atlayan çocuk", "prompt_sub": "E: sen de atla · dağıtma ricası", "prompt_key": "E"}
	return {}


func key_e() -> bool:
	var y: String = _yakin()
	if y == "":
		return false
	if y == "kum":
		var ops: Array = [{"t": "Kaleye bir kule ekle", "cb": _kum_kule}]
		if int(Game.flags.get("cocuk_kum", -1)) != Game.day:
			ops.insert(0, {"t": "\"Burası şantiye, çıkın çocuklar\"", "cb": _kum_cik})
			ops.insert(1, {"t": "Güvenlik bandı yok: müteahhide tutanak", "cb": _kum_tutanak})
		w.main.menu.open("Şantiyenin kum yığını mahallenin en büyük kum havuzu olmuş: biri kumdan kale yapıyor, öbürü tepede zıplıyor. Kovalar, kürekler; yanı başında tuğla paleti ve çivili tahtalar.", ops)
		return true
	var ops2: Array = []
	if int(Game.flags.get("cocuk_yaprak", -1)) != Game.day:
		ops2.append({"t": "Sen de atla!", "cb": _yaprak_atla})
	ops2.append({"t": "\"Çöpçü abi topladı, dağıtma\"", "cb": _yaprak_rica})
	w.main.menu.open("Çocuk geri geri yürüyüp koşuyor ve kollar havada yaprak yığınına dalıyor. Her seferinde yapraklar havalanıyor, kahkaha bütün sokağı dolduruyor.", ops2)
	return true


func _kum_kule() -> void:
	Game.advance_minutes(5)
	Game.toast.emit(KUM_KULE)


func _yaprak_rica() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(YAPRAK_RICA)


func _kum_cik() -> void:
	Game.flags["cocuk_kum"] = Game.day
	Game.advance_minutes(5)
	Game.apply_fx({"vicdan": 1})
	Game.toast.emit(String(KUM_CIK[Game.day % KUM_CIK.size()]))


func _kum_tutanak() -> void:
	Game.flags["cocuk_kum"] = Game.day
	Game.advance_minutes(8)
	Game.apply_fx({"amir": 1})
	Game.toast.emit(KUM_TUTANAK)


func _yaprak_atla() -> void:
	Game.flags["cocuk_yaprak"] = Game.day
	Game.advance_minutes(3)
	Game.energy = clampi(int(Game.energy) - 2, 0, 100)
	Game.stats_changed.emit()
	Game.apply_fx({"vicdan": 1})
	Game.toast.emit(YAPRAK_ATLA)

extends Node3D
# v324 D1b kalan "ATM önüne dörtlü yakıp park eden aracın görünür olması" (banka_ici3d kapı denetimi metniyle bağ).
#  * Oyuncunun 70 m çevresindeki banka ATM'lerinden (atm_kuyruk3d ile aynı liste ve ATM yeri) bazılarının önünde, gün + 2
#    saatlik dilim + banka karmasıyla (%30, 08.00-22.00) bir sedan yolun kaldırım şeridinde ATM'nin tam önüne çekilmiş:
#    dörtlüleri yanıp söner, ön camda "1 dk" kâğıdı. Araç şeridin kenarını kapatır; trafik yavaşlar (vehicles ek_engel).
#  * E (aracın yanında): sahibine seslen (ATM'deki kişi koşar, araç gider), uyarı kâğıdı (sarı kâğıt cama, Amir +1),
#    tutanak (park cezası: Amir +1, Esnaf −1; araç çekilir). Banka + gün başına bir kez; sonra o gün araç gelmez.
# Bağlar: world3d.setup → ek_etkilesim. KAPATMA: ENABLED = false.
# v340 D1b kalan "sahibinin ATM'den koşup araca binmesi": "Sahibine seslen" deyince ATM'nin önünden biri koşarak
#  aracın kaldırım tarafına gelir, biner; dörtlüler söner, araç yavaşça kalkıp yol boyunca uzaklaşır, şerit açılır.
#  KAPATMA: KOS_ON = false (eskisi gibi anında kaybolur).

const ENABLED: bool = true
const KOS_ON: bool = true                    # v340
const KR = preload("res://world3d/karakter3d.gd")
const SAHIP: Array = ["beyaz_yaka", "yaya_esnaf_1", "yaya_genc_2", "yaya_amca_1"]
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const PX: float = 8.0
const R_KUR: float = 70.0
const OLAS: float = 0.3
const RENKLER: Array = [Color(0.92, 0.92, 0.9), Color(0.08, 0.08, 0.09), Color(0.55, 0.56, 0.58), Color(0.15, 0.22, 0.4),
	Color(0.5, 0.08, 0.1), Color(0.75, 0.75, 0.72)]
const SESLEN: Array = [
	"\"Bu araç kimin?!\" ATM'nin önündeki adam kartını kaptığı gibi koştu: \"Bir dakikalığına abi, para çekiyordum!\" Bir dakika on iki dakika sürmüş. Araç dörtlüleriyle birlikte uzaklaştı.",
	"Seslendin; kuyruktan biri el kaldırdı: \"Benim, benim! Fiş bekliyordum!\" Fişi almadan koştu. Makine fişi tek başına bastı, kimse almadı.",
	"\"Dörtlü yanınca park serbest mi oluyor?\" diye sordun. Sahibi: \"Herkes öyle yapıyor ama.\" — \"Herkes de ceza yiyor.\" Araç gitti; arkadaki minibüs korna ile teşekkür etti.",
]
const UYARI: String = "Ön cama sarı uyarı kâğıdını sıkıştırdın: \"ATM önüne park — ikinci kez cezalı.\" Kâğıt dörtlü ışığında turuncu-sarı yanıp sönüyor; yoldan geçen biri fotoğrafını çekti. (Amir +1)"
const TUTANAK: String = "Plakayı yazdın, park cezası tutanağını cama bıraktın. Sahibi ATM'den döndü, kâğıdı gördü, ATM'ye geri döndü: cezayı ödeyecek parayı çekmeye. (Amir +1, Esnaf −1)"

var w = null
var _root: Node3D = null
var _bankalar: Array = []                    # [venue, c (ATM merkezi), f (içeri), r]
var _bkey: String = ""
var _durum: String = ""
var _arac: Dictionary = {}                   # {"p": Vector2, "anah": String, "dortlu": MeshInstance3D}
var _t: float = 0.0
var _an: float = 0.0
var _sedan: ArrayMesh = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _cik: Dictionary = {}                    # v340 {"d", "n", "p", "hedef", "asama", "t"}


func setup(world) -> void:
	w = world
	_rng.randomize()
	if not ENABLED:
		set_process(false)


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _listele() -> void:
	var k: String = "%s|%d" % [Game.region, Game.venues.size()]
	if k == _bkey:
		return
	_bkey = k
	_bankalar.clear()
	if w.mekan == null or not w.mekan.has_method("ic_tur_of") or not w.mekan.has_method("_cerceve"):
		return
	for v in Game.venues:
		if String(w.mekan.ic_tur_of(v)) != "banka":
			continue
		var c: Dictionary = w.mekan._cerceve(v)
		var a: Vector2 = c["a"]
		var f: Vector2 = c["f"]
		if Game.tile_type((a + f * 6.0) * PX) != 3:      # atm_kuyruk3d / banka_ici3d.dis ile aynı koşul
			continue
		var r: Vector2 = c["r"]
		_bankalar.append([v, a + f * 2.6 + r * 2.3, f, r])


func _anah(v: Dictionary) -> String:
	return "atm_park_%d" % int(v.get("id", 0))


func _var_mi(v: Dictionary) -> bool:
	var h: float = Game.hour()
	if h < 8.0 or h >= 22.0 or int(Game.flags.get(_anah(v), -1)) == Game.day:
		return false
	var k: int = int(v.get("id", 0)) * 7349 + Game.day * 271 + int(h / 2.0) * 53
	return fposmod(sin(float(k) * 0.01371) * 43758.5453, 1.0) < OLAS


func _karo(p: Vector2) -> int:
	return Game.tile_type(p * PX)


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	if not _arac.is_empty():
		var dm = _arac.get("dortlu")
		if dm != null and is_instance_valid(dm):
			(dm as MeshInstance3D).visible = fmod(_an, 0.9) < 0.45
	if not _cik.is_empty():
		_cik_adim(delta)
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if _icerde():
		return
	_listele()
	var pm: Vector2 = w.main.player.position / PX
	var en: float = R_KUR
	var sec: Array = []
	for b in _bankalar:
		var ba: Array = b
		var d: float = (ba[1] as Vector2).distance_to(pm)
		if d < en and _var_mi(ba[0]):
			en = d
			sec = ba
	var durum: String = "" if sec.is_empty() else "%s|%d" % [_anah(sec[0]), Game.day]
	if durum == _durum:
		return
	_durum = durum
	_temizle()
	if not sec.is_empty():
		_kur(sec)


func _temizle() -> void:
	if not _cik.is_empty():
		var cn = _cik.get("n")
		if cn != null and is_instance_valid(cn):
			(cn as Node).queue_free()
		_cik = {}
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_arac = {}
	_engel([])


func _kur(b: Array) -> void:
	var v: Dictionary = b[0]
	var c: Vector2 = b[1]
	var f: Vector2 = b[2]
	var r: Vector2 = b[3]
	# ATM'nin önünden sokağa doğru ilk yol karosu (cadde 5 ya da sokak 1)
	var p: Vector2 = Vector2.ZERO
	var bulundu: bool = false
	for i in range(1, 16):
		var q: Vector2 = c - f * (float(i) * 0.75)
		var tt: int = _karo(q)
		if tt == 5 or tt == 1:
			p = q - f * 1.3                          # kaldırım kenarından 1,3 m içeri: aracın ortası
			bulundu = _karo(p) == tt
			break
	if not bulundu:
		return
	_root = Node3D.new()
	_root.name = "AtmPark"
	add_child(_root)
	if _sedan == null:
		_sedan = VM.sedan()
	var prng: RandomNumberGenerator = RandomNumberGenerator.new()
	prng.seed = int(v.get("id", 0)) * 31 + Game.day
	var yaw: float = atan2(-r.x, -r.y) + (PI if prng.randf() < 0.5 else 0.0) + prng.randf_range(-0.08, 0.08)
	var bs: Basis = Basis(Vector3.UP, yaw)
	var o: Vector3 = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _sedan
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(bs, o))
	var rk: Color = RENKLER[prng.randi() % RENKLER.size()]
	mm.set_instance_custom_data(0, Color(rk.r, rk.g, rk.b, 0.7))
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	if w.get("veh_mat") != null and w.veh_mat != null:
		mmi.material_override = w.veh_mat
	mmi.visibility_range_end = 140.0
	_root.add_child(mmi)
	var ds: SurfaceTool = SurfaceTool.new()
	ds.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [Vector3(-0.62, 0.74, -2.17), Vector3(0.62, 0.74, -2.17), Vector3(-0.62, 0.78, 2.17), Vector3(0.62, 0.78, 2.17)]:
		VM.box(ds, o + bs * (q as Vector3), Vector3(0.16, 0.1, 0.16), Color(1.0, 0.55, 0.05))
	var dm: MeshInstance3D = MeshInstance3D.new()
	dm.mesh = ds.commit()
	var um: StandardMaterial3D = StandardMaterial3D.new()
	um.vertex_color_use_as_albedo = true
	um.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.material_override = um
	dm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dm.visibility_range_end = 120.0
	_root.add_child(dm)
	var ks: SurfaceTool = SurfaceTool.new()
	ks.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(ks, o + bs * Vector3(0.35, 1.2, -1.02), Vector3(0.22, 0.12, 0.02), Color(0.97, 0.97, 0.95))   # "1 dk" kâğıdı
	var km: MeshInstance3D = MeshInstance3D.new()
	km.mesh = ks.commit()
	var kmat: StandardMaterial3D = StandardMaterial3D.new()
	kmat.vertex_color_use_as_albedo = true
	km.material_override = kmat
	km.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	km.visibility_range_end = 40.0
	_root.add_child(km)
	var ileri: Vector2 = Vector2(-sin(yaw), -cos(yaw))
	_arac = {"p": p, "anah": _anah(v), "dortlu": dm, "v": v, "c": c, "f": f, "yaw": yaw}
	_engel([p - ileri * 2.4, p + ileri * 2.4])


# vehicles.gd ek_engel (metre noktaları; boş liste kaldırır) — cuma_cikisi3d ile aynı kanca.
func _engel(noktalar: Array) -> void:
	if w == null or w.main == null or w.main.get("traffic") == null or not ("ek_engel" in w.main.traffic):
		return
	if noktalar.is_empty():
		w.main.traffic.ek_engel.erase("atm_park")
		return
	var px: Array = []
	for n in noktalar:
		px.append((n as Vector2) * PX)
	w.main.traffic.ek_engel["atm_park"] = px


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or _arac.is_empty() or not _cik.is_empty() or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var pm: Vector2 = w.main.player.position / PX
	return (_arac["p"] as Vector2).distance_to(pm) < 3.4


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "ATM önüne park, dörtlüler yanıyor", "prompt_sub": "E: sahibine seslen · uyarı kâğıdı · tutanak", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var ops: Array = [{"t": "Sahibine seslen", "cb": _seslen}, {"t": "Uyarı kâğıdı bırak", "cb": _uyari},
		{"t": "Park cezası tutanağı", "cb": _tutanak}, {"t": "Geç", "cb": func() -> void: pass}]
	w.main.menu.open("Bankanın Paramatik'inin tam önüne bir araç çekilmiş: dörtlüler yanıyor, ön camda \"1 dk\" kâğıdı. Arkadaki araçlar şeridi zorla geçiyor.", ops)
	return true


func _bitir() -> void:
	Game.flags[String(_arac.get("anah", ""))] = Game.day
	_durum = ""
	_t = 0.0
	_temizle()


func _seslen() -> void:
	Game.advance_minutes(2)
	Game.stat("atm_park")
	Game.toast.emit(String(SESLEN[_rng.randi() % SESLEN.size()]))
	if not _kos_basla():
		_bitir()


# ---------- v340 sahibi koşar, araç kalkar ----------
func _kos_basla() -> bool:
	if not KOS_ON or _arac.is_empty() or _root == null or not is_instance_valid(_root) or not _arac.has("c"):
		return false
	var n: Node3D = KR.yukle(String(SAHIP[_rng.randi() % SAHIP.size()]))
	if n == null:
		return false
	add_child(n)
	var d: Dictionary = KR.hazirla(n)
	if d.get("sk") == null:
		n.queue_free()
		return false
	Game.flags[String(_arac.get("anah", ""))] = Game.day       # bugün bir daha gelmesin
	var c: Vector2 = _arac["c"]
	var f: Vector2 = _arac["f"]
	var p0: Vector2 = c - f * 0.7
	n.position = Vector3(p0.x, TR3.at(p0.x, p0.y), p0.y)
	_cik = {"d": d, "n": n, "p": p0, "hedef": (_arac["p"] as Vector2) + f * 1.05, "asama": "kos", "t": 0.0}
	return true


func _cik_adim(delta: float) -> void:
	if _root == null or not is_instance_valid(_root):
		_cik = {}
		_bitir()
		return
	_cik["t"] = float(_cik["t"]) + delta
	var n = _cik.get("n")
	var d: Dictionary = _cik["d"]
	match String(_cik["asama"]):
		"kos":
			var p: Vector2 = _cik["p"]
			var fark: Vector2 = (_cik["hedef"] as Vector2) - p
			var adim: float = 3.4 * delta
			if fark.length() <= adim or float(_cik["t"]) > 8.0:
				p = _cik["hedef"]
				_cik["asama"] = "bin"
				_cik["t"] = 0.0
			elif n != null and is_instance_valid(n):
				p += fark.normalized() * adim
				(n as Node3D).rotation.y = atan2(-fark.x, -fark.y)
			_cik["p"] = p
			if n != null and is_instance_valid(n):
				(n as Node3D).position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
				KR.poz(d, "kos", _an, 0.4)
		"bin":
			if n != null and is_instance_valid(n):
				KR.poz(d, "dur", _an, 0.4)
			if float(_cik["t"]) > 0.8:
				if n != null and is_instance_valid(n):
					(n as Node).queue_free()
				_cik["n"] = null
				var dm = _arac.get("dortlu")
				if dm != null and is_instance_valid(dm):
					(dm as Node).queue_free()
				_arac.erase("dortlu")
				_cik["asama"] = "git"
				_cik["t"] = 0.0
		"git":
			var t: float = float(_cik["t"])
			if t < 1.0:
				return                            # motor çalışıyor
			if t - delta < 1.0:
				_engel([])                        # araç kıpırdadı: şerit açılır
			var tt: float = t - 1.0
			var yol: float = 1.0 * tt * tt
			var yaw: float = float(_arac.get("yaw", 0.0))
			var ileri: Vector2 = Vector2(-sin(yaw), -cos(yaw))
			_root.position = Vector3(ileri.x * yol, 0.0, ileri.y * yol)
			if yol > 40.0 or tt > 8.0:
				_cik = {}
				_bitir()


func _uyari() -> void:
	Game.advance_minutes(2)
	Game.stat("atm_park")
	Game.apply_fx({"amir": 1})
	Game.toast.emit(UYARI)
	_bitir()


func _tutanak() -> void:
	Game.advance_minutes(6)
	Game.stat("atm_park")
	Game.stat("ceza")
	Game.apply_fx({"amir": 1, "esnaf": -1})
	Game.toast.emit(TUTANAK)
	_bitir()

extends Node3D
# v214 D5c: Postacı (kamu tipi, parodi "POSTAŞ").
#  * Hafta içi 09.30-13.00 ve 14.00-16.30 arası, oyuncu dışarıdayken 2-4 dakikada bir 25-55 m ötede bir cephe boyunca
#    kaldırımdan yürüyen postacı doğar: lacivert gömlek, sarı yelek, lacivert kasket, omzunda çanta, yaka kartı.
#    5-9 m'de bir durup binaya döner, kapıya mektup/tebligat bırakır (4 sn); arada seslenir: "Postaaa!",
#    "Ayşe Yılmaz? İmza lazım!", "Kargo değil abla, tebligat!". Köşede yeni cepheye geçer (en çok 3 hat).
#  * Yanında E: "Bana mektup var mı?" (gülünç tebligatlar: fazla mesai cetveli, belediyeden anket...), tebligatta
#    yardım et (kapıyı açmayan daireye haber ver: 5 dk, Vicdan +1, günde bir), sohbet.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const AK = preload("res://world3d/apartman_kapi3d.gd")   # v239 gerçek apartman kapıları (AK.ENABLED)
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const WALK_Y: float = 0.15
const HIZ: float = 1.05
const SES: Array = ["Postaaa!", "Ayşe Yılmaz? İmza lazım!", "Kargo değil abla, tebligat!", "Mehmet Bey, faturanız!",
	"Kimse yok mu? Kâğıdı kapıya bırakıyorum!", "Üçüncü kat, zil çalışmıyor yine!"]
const KAPI_SES: Array = ["*zırrr* Postaaa!", "Dört numara! Tebligat!", "Kapıya bırakıyorum, imzayı sonra atarsınız!",
	"Zil çalışmıyor, kapıyı çalıyorum!", "Kapıcı efendi? Yine yok.", "Elektrik faturası, kapı aralığına!"]
const MEKTUP: Array = ["Postacı çantasını karıştırdı: \"Var, var! Zabıta Müdürlüğü'nden size: 'Fazla mesai cetvelinizi imzalamayı unuttunuz.' Elden teslim, imza buraya.\"",
	"\"Size? Bir dakika... Belediyeden anket: 'Zabıta hizmetlerinden memnun musunuz?' Kendinizi değerlendireceksiniz, zor iş.\"",
	"\"Bugün yok. Ama yarın bir kargo var gibi; 'kırılacak eşya' yazıyor, içinde ne var bilmiyorum, bir şey duymadım.\"",
	"\"Size bir kartpostal var! Kapadokya'dan... gönderen 'Teyzen' yazmış, adres yazmamış. Kimin teyzesi olduğunu da bilmiyoruz.\""]
const SOHBET: Array = ["\"Yirmi yıldır bu mahalle benim. Kim kime borçlu, kimin oğlu askerde, kimin kızı evlendi... Mektuptan değil, kapıdaki yüzden anlarım.\"",
	"\"Eskiden mektup taşırdık, şimdi tebligat ve fatura. Aşk mektubu en son 2004'te taşıdım, adres yanlıştı.\"",
	"\"Köpekler beni sevmez, kediler sever. Kediler çantadaki kâğıt sesini sever.\""]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _bekle: float = 50.0
var _e: Dictionary = {}                      # {kok, d, a, b, n, s, hal, dur_t, ses_t, sonraki, hat_n}
var _an: float = 0.0
var _soz: Label3D = null
var _soz_t: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _saat() -> bool:
	var h: float = Game.hour()
	return Game.weekday() < 5 and ((h >= 9.5 and h < 13.0) or (h >= 14.0 and h < 16.5))


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null or Game.paused:
		return
	_an += delta
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	if not _e.is_empty():
		_adim(delta)
		return
	_bekle -= delta
	if _bekle > 0.0:
		return
	_bekle = _rng.randf_range(120.0, 240.0)
	if not _saat() or _icerde() or bool(w.main.car.driving):
		return
	var hat: Dictionary = _hat_bul(w.main.player.position / PX, 25.0, 55.0)
	if hat.is_empty():
		_bekle = 20.0
		return
	_kur(hat)


# Kaldırım hattı (eskici3d.gd ile aynı yöntem): binaya bakan düz cephe boyunca, cepheye 0.9 m.
func _hat_bul(pm: Vector2, r0: float, r1: float) -> Dictionary:
	var c = w.city
	for _i in range(40):
		var aci: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(r0, r1)
		var q: Vector2 = pm + Vector2(cos(aci), sin(aci)) * r
		var tx: int = int(floor(q.x / 6.0))
		var ty: int = int(floor(q.y / 6.0))
		var t: int = int(c.t_at(tx, ty))
		if t != T_ROAD and t != T_STREET:
			continue
		var s0: int = _rng.randi() % 4
		for k in range(4):
			var s: int = (s0 + k) % 4
			var nv: Vector2i = NB[s]
			if int(c.t_at(tx + nv.x, ty + nv.y)) != T_BUILD:
				continue
			var yan: Vector2i = Vector2i(-nv.y, nv.x)
			var lo: int = 0
			var hi: int = 0
			while lo > -7 and int(c.t_at(tx + yan.x * (lo - 1), ty + yan.y * (lo - 1))) == t and int(c.t_at(tx + yan.x * (lo - 1) + nv.x, ty + yan.y * (lo - 1) + nv.y)) == T_BUILD:
				lo -= 1
			while hi < 7 and int(c.t_at(tx + yan.x * (hi + 1), ty + yan.y * (hi + 1))) == t and int(c.t_at(tx + yan.x * (hi + 1) + nv.x, ty + yan.y * (hi + 1) + nv.y)) == T_BUILD:
				hi += 1
			if hi - lo < 2:
				continue
			var n: Vector2 = Vector2(nv)
			var al: Vector2 = Vector2(yan)
			var c0: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) + n * 2.15
			var a: Vector2 = c0 + al * (float(lo) * 6.0 - 2.0)
			var b: Vector2 = c0 + al * (float(hi) * 6.0 + 2.0)
			if _rng.randf() < 0.5:
				var tmp: Vector2 = a
				a = b
				b = tmp
			return {"a": a, "b": b, "n": n}
	return {}


func _zemin(p: Vector2) -> float:
	return TR3.at(p.x, p.y) + WALK_Y


func _kur(hat: Dictionary) -> void:
	var nd: Node3D = KR.yukle("postaci")
	if nd == null:
		return
	add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var mk: MeshInstance3D = MeshInstance3D.new()          # elde mektup destesi
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.12, 0.03, 0.2)
	mk.mesh = bm
	var mm: StandardMaterial3D = StandardMaterial3D.new()
	mm.albedo_color = Color(0.95, 0.94, 0.88)
	mk.material_override = mm
	mk.position = Vector3(0.24, 0.95, -0.2)
	nd.add_child(mk)
	_e = {"kok": nd, "d": d, "a": hat["a"], "b": hat["b"], "n": hat["n"], "s": 0.0, "hal": "yuru", "dur_t": 0.0,
		"ses_t": _rng.randf_range(2.0, 5.0), "sonraki": _rng.randf_range(3.0, 7.0), "hat_n": 0,
		"duraklar": AK.kapilar_hat(hat["a"], hat["b"], 2.6), "donus": Vector2.ZERO, "donus_on": false, "hedef": Vector2.ZERO, "kdis": Vector2.ZERO}
	_yerles(hat["a"], Vector2(hat["b"]) - Vector2(hat["a"]))


func _yerles(p: Vector2, yon: Vector2) -> void:
	var kok: Node3D = _e["kok"]
	kok.position = Vector3(p.x, _zemin(p), p.y)
	if yon.length_squared() > 0.0001:
		kok.rotation.y = atan2(-yon.x, -yon.y)


func _kaldir() -> void:
	if not _e.is_empty():
		var kok: Node3D = _e["kok"]
		if is_instance_valid(kok):
			kok.queue_free()
	_e = {}


func _adim(delta: float) -> void:
	var kok: Node3D = _e["kok"]
	if not is_instance_valid(kok):
		_e = {}
		return
	var d: Dictionary = _e["d"]
	var pm: Vector2 = w.main.player.position / PX
	var p0: Vector2 = Vector2(kok.position.x, kok.position.z)
	kok.visible = not _icerde()
	if p0.distance_to(pm) > 95.0 or not _saat():
		_kaldir()
		return
	var yakin: bool = p0.distance_to(pm) < 45.0
	var hal: String = String(_e["hal"])
	if hal == "birak" or hal == "konus":
		KR.poz(d, "sat" if hal == "birak" else "konus", _an, 0.9)
		_e["dur_t"] = float(_e["dur_t"]) - delta
		if float(_e["dur_t"]) <= 0.0:
			if bool(_e["donus_on"]):
				_e["hal"] = "don"                       # v239: kapıdan kaldırım hattına geri
				_e["hedef"] = _e["donus"]
			else:
				_e["hal"] = "yuru"
				_yerles(p0, Vector2(_e["b"]) - Vector2(_e["a"]))
		return
	if hal == "kapiya" or hal == "don":
		KR.poz(d, "yuru", _an * 0.85, 0.9)
		var hd: Vector2 = _e["hedef"]
		var fk: Vector2 = hd - p0
		var adim: float = HIZ * delta
		if fk.length() <= adim:
			if hal == "kapiya":
				_e["hal"] = "birak"
				_e["dur_t"] = 4.5
				_yerles(hd, -Vector2(_e["kdis"]))
				if yakin and _rng.randf() < 0.6:
					_balon(String(KAPI_SES[_rng.randi() % KAPI_SES.size()]), kok.position + Vector3(0.0, 2.2, 0.0))
			else:
				_e["hal"] = "yuru"
				_e["donus_on"] = false
				_yerles(hd, Vector2(_e["b"]) - Vector2(_e["a"]))
		else:
			_yerles(p0 + fk.normalized() * adim, fk)
		return
	KR.poz(d, "yuru", _an * 0.85, 0.9)
	var a: Vector2 = _e["a"]
	var b: Vector2 = _e["b"]
	var L: float = maxf(a.distance_to(b), 0.01)
	var s: float = float(_e["s"]) + HIZ * delta
	_e["s"] = s
	var p: Vector2 = a.lerp(b, minf(s / L, 1.0))
	_yerles(p, b - a)
	var st: float = float(_e["ses_t"]) - delta
	_e["ses_t"] = st
	if st <= 0.0:
		_e["ses_t"] = _rng.randf_range(9.0, 16.0)
		if yakin:
			_balon(String(SES[_rng.randi() % SES.size()]), kok.position + Vector3(0.0, 2.2, 0.0))
	var dur: Array = _e["duraklar"]
	if not dur.is_empty():
		if s >= float((dur[0] as Array)[0]):
			var kd: Array = dur.pop_front()               # v239: gerçek apartman kapısına sap
			_e["hal"] = "kapiya"
			_e["hedef"] = kd[1]
			_e["kdis"] = kd[2]
			_e["donus"] = p
			_e["donus_on"] = true
			return
	elif s >= float(_e["sonraki"]) and s < L - 1.0:
		_e["sonraki"] = s + _rng.randf_range(5.0, 9.0)
		_e["hal"] = "birak"
		_e["dur_t"] = 4.0
		_yerles(p, Vector2(_e["n"]))
		return
	if s >= L:
		_e["hat_n"] = int(_e["hat_n"]) + 1
		if int(_e["hat_n"]) >= 3:
			_kaldir()
			return
		var hat: Dictionary = _hat_bul(p, 4.0, 14.0)
		if hat.is_empty():
			_kaldir()
			return
		var ha: Vector2 = hat["a"]
		var hb: Vector2 = hat["b"]
		if hb.distance_to(p) < ha.distance_to(p):
			var tmp: Vector2 = ha
			ha = hb
			hb = tmp
		if ha.distance_to(p) > 9.0:
			_kaldir()
			return
		_e["a"] = ha
		_e["b"] = hb
		_e["n"] = hat["n"]
		_e["s"] = 0.0
		_e["sonraki"] = _rng.randf_range(3.0, 7.0)
		_e["duraklar"] = AK.kapilar_hat(ha, hb, 2.6)
		_yerles(ha, hb - ha)


func _balon(s: String, p: Vector3) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 40
		_soz.pixel_size = 0.0045
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		_soz.modulate = Color(1.0, 0.95, 0.6)
		add_child(_soz)
	_soz.text = s
	_soz.position = p
	_soz_t = 3.0
	_soz.visible = true


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or _e.is_empty() or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var kok: Node3D = _e["kok"]
	if not is_instance_valid(kok):
		return false
	var pm: Vector2 = w.main.player.position / PX
	return pm.distance_to(Vector2(kok.position.x, kok.position.z)) < 2.4


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Postacı (POSTAŞ)", "prompt_sub": "E: mektup sor · tebligatta yardım · sohbet", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var kok: Node3D = _e["kok"]
	var dm: Vector2 = w.main.player.position / PX - Vector2(kok.position.x, kok.position.z)
	_e["hal"] = "konus"
	_e["dur_t"] = 10.0
	kok.rotation.y = atan2(-dm.x, -dm.y)
	var ops: Array = [{"t": "\"Bana mektup var mı?\"", "cb": _mektup}]
	if int(Game.flags.get("postaci_yardim", -1)) != Game.day:
		ops.append({"t": "Tebligatta yardım et (kapıyı açmayan daireye haber ver)", "cb": _yardim})
	ops.append({"t": "Sohbet et", "cb": _sohbet})
	w.main.menu.open("Postacı çantasını omzuna düzeltti: \"Buyurun memur bey, acelem var ama buyurun.\"", ops)
	return true


func _mektup() -> void:
	Game.advance_minutes(2)
	Game.toast.emit(String(MEKTUP[_rng.randi() % MEKTUP.size()]))


func _yardim() -> void:
	Game.flags["postaci_yardim"] = Game.day
	Game.advance_minutes(5)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Kapıcıyı buldun, kapıcı yöneticiyi aradı, yönetici daireyi aradı: Hasan Bey evdeymiş, zil bozukmuş. Tebligat teslim; postacı bir sonraki sokağa yarım saat erken geçti. (Vicdan +1)")


func _sohbet() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(SOHBET[_rng.randi() % SOHBET.size()]))

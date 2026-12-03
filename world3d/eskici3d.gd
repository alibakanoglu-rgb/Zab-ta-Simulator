extends Node3D
# v211 D6c: Eskici — el arabasıyla mahalle mahalle dolaşan eskici (İstanbul'un sesi).
#  * 07.30-19.00 arası (Pazar hariç), oyuncu dışarıdayken 1.5-3 dakikada bir 30-60 m uzakta bir cephe boyunca kaldırımdan
#    yürüyen eskici doğar: kasketli amca, önünde iki tekerli el arabası; arabada eski tüplü televizyon, ters çevrilmiş
#    sandalye, hurda borular, bir çuval, bozuk kombi. Yürürken 8-14 sn'de bir seslenir (baloncuk, yalnız 45 m içinde):
#    "Eskiciii!", "Eski eşya alıyoruuum!", "Bozuk kombi, çalışmayan çamaşır makinesi alıyoruuum!"...
#  * Bazen balkondan bir teyze seslenir ("Eskiciii! Bak buraya, ikinci kat!"): eskici durur, binaya dönüp pazarlık eder
#    ("Kaç yaşında buzdolabı abla?"), sonra yoluna devam eder.
#  * Hat bitince köşede döner, yeni bir cephe boyunca devam eder; oyuncudan 95 m uzaklaşınca kaybolur.
#  * Yanında E: ne alıp ne verdiğini sor, atık toplama belgesini sor, tutanak (izinsiz atık toplama: Amir +1, Vicdan −1;
#    eskici o gün bir daha gelmez), sohbet.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const WALK_Y: float = 0.15
const HIZ: float = 0.6
const SES: Array = ["Eskiciii!", "Eski eşya alıyoruuum!", "Bozuk kombi, çalışmayan çamaşır makinesi alıyoruuum!",
	"Eskici geldiii! Eski halı, eski kilim!", "Hurdacııı! Demir, bakır, alüminyum!", "Eski buzdolabı, eski soba alıyoruuum!"]
const TEYZE: Array = ["Eskiciii! Bak buraya, ikinci kat!", "Eskici, dur! Bir buzdolabı var!", "Eskici! Kaç para verirsin şu sobaya?"]
const PAZAR: Array = ["Kaç yaşında buzdolabı abla?", "Çalışıyorsa başka, çalışmıyorsa başka abla.", "Yukarı çıkamam, sen indir abla!",
	"Yüz lira, son söz. Tamam yüz elli."]
const NE_ALIR: Array = ["\"Ne bulursam abi. Demir kiloyla, bakır daha iyi, kombi kombi gibi. Televizyon? Tüplüyü kimse almıyor, ben alıyorum, gönlüm razı.\"",
	"\"Sana yeni bir şey satmam abi, eskiyi alırım. Ama şu sandalye fena değil, ayağı biraz oynuyor, otururken sağa yaslanırsın.\"",
	"\"Kırk yıldır bu arabayla. Önce babam, sonra ben. Şimdi oğlan kamyonet aldı, megafonla geziyor. Ben sesimle gezerim.\""]
const SOHBET: Array = ["\"Eskiden millet kapıya çağırırdı, çay ikram ederdi. Şimdi internetten satıyorlar. Ama interneti de bize satıyorlar sonunda, bozulunca.\"",
	"\"Bir keresinde bir teyzeden eski radyo aldım; içinden 1987 tarihli piyango bileti çıktı. İkramiye çıkmamış, çerçeveledim.\"",
	"\"Zabıta beyim, ben kimseyi rahatsız etmem. Sadece sabah yedide bağırmam, onu biliyorum artık. Sekizi beklerim.\""]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _bekle: float = 30.0
var _mat: StandardMaterial3D = null
var _araba_mesh: ArrayMesh = null
var _e: Dictionary = {}                      # {kok, d, a, b, n, s, hal, dur_t, ses_t, teyze_s, hat_n, belge}
var _an: float = 0.0
var _soz: Label3D = null
var _soz_t: float = 0.0
var _soz2: Label3D = null
var _soz2_t: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.75


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _saat() -> bool:
	var h: float = Game.hour()
	return Game.weekday() != 6 and h >= 7.5 and h < 19.0


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null or Game.paused:
		return
	_an += delta
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	if _soz2 != null:
		_soz2_t -= delta
		_soz2.visible = _soz2_t > 0.0
	if not _e.is_empty():
		_adim(delta)
		return
	_bekle -= delta
	if _bekle > 0.0:
		return
	_bekle = _rng.randf_range(90.0, 180.0)
	if not _saat() or _icerde() or bool(w.main.car.driving) or int(Game.flags.get("eskici_gun", -1)) == Game.day:
		return
	var pm: Vector2 = w.main.player.position / PX
	var hat: Dictionary = _hat_bul(pm, 30.0, 60.0)
	if hat.is_empty():
		_bekle = 20.0                             # uygun cephe yoksa kısa süre sonra yine dene
		return
	_kur(hat)


# Bir kaldırım hattı: binaya bakan düz cephe boyunca (yol/sokak karosunun bina tarafı, cepheye 0.9 m).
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
			while lo > -8 and int(c.t_at(tx + yan.x * (lo - 1), ty + yan.y * (lo - 1))) == t and int(c.t_at(tx + yan.x * (lo - 1) + nv.x, ty + yan.y * (lo - 1) + nv.y)) == T_BUILD:
				lo -= 1
			while hi < 8 and int(c.t_at(tx + yan.x * (hi + 1), ty + yan.y * (hi + 1))) == t and int(c.t_at(tx + yan.x * (hi + 1) + nv.x, ty + yan.y * (hi + 1) + nv.y)) == T_BUILD:
				hi += 1
			if hi - lo < 3:
				continue
			var n: Vector2 = Vector2(nv)
			var al: Vector2 = Vector2(yan)
			var c0: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) + n * 2.1
			var a: Vector2 = c0 + al * (float(lo) * 6.0 - 2.0)
			var b: Vector2 = c0 + al * (float(hi) * 6.0 + 2.0)
			if _rng.randf() < 0.5:
				var tmp: Vector2 = a
				a = b
				b = tmp
			return {"a": a, "b": b, "n": n, "tt": t}
	return {}


func _zemin(p: Vector2) -> float:
	return TR3.at(p.x, p.y) + WALK_Y


func _kur(hat: Dictionary) -> void:
	if _araba_mesh == null:
		_araba_mesh = _mesh()
	var kok: Node3D = Node3D.new()
	add_child(kok)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _araba_mesh
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kok.add_child(mi)
	var lb: Label3D = Label3D.new()                   # arabanın yanına iliştirilmiş karton
	lb.font = FONT
	lb.text = "ESKİ EŞYA\nALINIR"
	lb.font_size = 26
	lb.pixel_size = 0.004
	lb.modulate = Color(0.12, 0.1, 0.08)
	lb.outline_size = 0
	lb.double_sided = true
	lb.position = Vector3(0.43, 0.82, -1.25)
	lb.rotation.y = PI * 0.5
	lb.visibility_range_end = 30.0
	kok.add_child(lb)
	var n: Node3D = KR.yukle("eskici")
	var d: Dictionary = {}
	if n != null:
		kok.add_child(n)
		d = KR.hazirla(n)
		if d.get("sk") == null:
			n.queue_free()
			d = {}
	_e = {"kok": kok, "d": d, "a": hat["a"], "b": hat["b"], "n": hat["n"], "s": 0.0, "hal": "yuru", "dur_t": 0.0,
		"ses_t": _rng.randf_range(2.0, 5.0), "teyze_s": -1.0, "hat_n": 0, "belge": _rng.randf() < 0.5}
	if _rng.randf() < 0.45:
		_e["teyze_s"] = Vector2(hat["a"]).distance_to(hat["b"]) * _rng.randf_range(0.35, 0.65)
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
	var hal: String = String(_e["hal"])
	if hal == "teyze":
		if not d.is_empty():
			KR.poz(d, "konus", _an, 1.3)
		var dt: float = float(_e["dur_t"]) - delta
		_e["dur_t"] = dt
		if dt < 9.0 and dt + delta >= 9.0:
			_balon(String(PAZAR[_rng.randi() % PAZAR.size()]), kok.position + Vector3(0.0, 2.2, 0.0), p0.distance_to(pm) < 45.0)
		if dt <= 0.0:
			_e["hal"] = "yuru"
			_yerles(p0, Vector2(_e["b"]) - Vector2(_e["a"]))
		return
	if hal == "dur":
		if not d.is_empty():
			KR.poz(d, "dur", _an, 1.3)
		_e["dur_t"] = float(_e["dur_t"]) - delta
		if float(_e["dur_t"]) <= 0.0:
			_e["hal"] = "yuru"
		return
	if not d.is_empty():
		KR.poz(d, "it", _an * 0.8, 1.3)
	var a: Vector2 = _e["a"]
	var b: Vector2 = _e["b"]
	var L: float = maxf(a.distance_to(b), 0.01)
	var s: float = float(_e["s"]) + HIZ * delta
	_e["s"] = s
	var p: Vector2 = a.lerp(b, minf(s / L, 1.0))
	_yerles(p, b - a)
	# seslenme
	var st: float = float(_e["ses_t"]) - delta
	_e["ses_t"] = st
	if st <= 0.0:
		_e["ses_t"] = _rng.randf_range(8.0, 14.0)
		_balon(String(SES[_rng.randi() % SES.size()]), kok.position + Vector3(0.0, 2.2, 0.0), p.distance_to(pm) < 45.0)
	# balkondan teyze
	var ts: float = float(_e["teyze_s"])
	if ts > 0.0 and s >= ts:
		_e["teyze_s"] = -1.0
		var n: Vector2 = _e["n"]
		_e["hal"] = "teyze"
		_e["dur_t"] = 14.0
		_yerles(p, n)
		var bq: Vector2 = p + n * 1.0
		_balon2(String(TEYZE[_rng.randi() % TEYZE.size()]), Vector3(bq.x, _zemin(bq) + 5.6, bq.y), p.distance_to(pm) < 50.0)
		return
	if s >= L:
		# köşe: kısa mola, sonra yeni hat (en fazla 4 hat)
		_e["hat_n"] = int(_e["hat_n"]) + 1
		if int(_e["hat_n"]) >= 4:
			_kaldir()
			return
		var hat: Dictionary = _hat_bul(p, 4.0, 14.0)
		if hat.is_empty():
			_kaldir()
			return
		# yeni hattın başına ışınlanma yerine, en yakın ucundan başlasın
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
		_e["hal"] = "dur"
		_e["dur_t"] = _rng.randf_range(3.0, 7.0)
		if _rng.randf() < 0.35:
			_e["teyze_s"] = ha.distance_to(hb) * _rng.randf_range(0.35, 0.65)
		_yerles(ha, hb - ha)


func _etiket() -> Label3D:
	var l: Label3D = Label3D.new()
	l.font = FONT
	l.font_size = 40
	l.pixel_size = 0.0045
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.outline_size = 10
	l.modulate = Color(1.0, 0.97, 0.85)
	add_child(l)
	return l


func _balon(s: String, p: Vector3, goster: bool) -> void:
	if not goster:
		return
	if _soz == null:
		_soz = _etiket()
	_soz.text = s
	_soz.position = p
	_soz_t = 3.2
	_soz.visible = true


func _balon2(s: String, p: Vector3, goster: bool) -> void:
	if not goster:
		return
	if _soz2 == null:
		_soz2 = _etiket()
		_soz2.modulate = Color(0.85, 0.95, 1.0)
	_soz2.text = s
	_soz2.position = p
	_soz2_t = 4.0
	_soz2.visible = true


# El arabası (önü −Z; kulplar eskicinin ellerinde z≈−0.5): iki teker, tahta kasa, üstünde hurda.
func _mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tahta: Color = Color(0.5, 0.38, 0.24)
	var demir: Color = Color(0.32, 0.33, 0.35)
	var siyah: Color = Color(0.06, 0.06, 0.07)
	for x in [-0.42, 0.42]:
		VM.box(st, Vector3(float(x), 0.3, -1.35), Vector3(0.08, 0.6, 0.6), siyah)          # teker
		VM.box(st, Vector3(float(x), 0.3, -1.35), Vector3(0.09, 0.3, 0.3), demir)
		VM.box(st, Vector3(float(x) * 0.8, 0.95, -0.62), Vector3(0.05, 0.05, 0.4), demir)  # kulp
	VM.box(st, Vector3(0.0, 0.3, -1.35), Vector3(0.84, 0.05, 0.05), demir)               # aks
	VM.box(st, Vector3(0.0, 0.62, -1.3), Vector3(0.8, 0.06, 1.3), tahta)                 # taban
	VM.box(st, Vector3(-0.4, 0.75, -1.3), Vector3(0.03, 0.22, 1.3), tahta.darkened(0.15))
	VM.box(st, Vector3(0.4, 0.75, -1.3), Vector3(0.03, 0.22, 1.3), tahta.darkened(0.15))
	VM.box(st, Vector3(0.0, 0.75, -1.94), Vector3(0.8, 0.22, 0.03), tahta.darkened(0.15))
	VM.box(st, Vector3(0.0, 0.75, -0.66), Vector3(0.8, 0.22, 0.03), tahta.darkened(0.15))
	VM.box(st, Vector3(0.0, 0.8, -0.82), Vector3(0.84, 0.05, 0.05), demir)               # kulp bağlantısı
	VM.box(st, Vector3(-0.3, 0.32, -0.75), Vector3(0.04, 0.6, 0.04), demir)              # arka ayaklar
	VM.box(st, Vector3(0.3, 0.32, -0.75), Vector3(0.04, 0.6, 0.04), demir)
	# hurda: tüplü TV
	VM.box(st, Vector3(-0.12, 0.95, -1.05), Vector3(0.46, 0.4, 0.44), Color(0.55, 0.5, 0.42))
	VM.box(st, Vector3(-0.12, 0.96, -1.275), Vector3(0.36, 0.28, 0.01), Color(0.16, 0.2, 0.2))
	# ters sandalye
	VM.box(st, Vector3(0.18, 0.92, -1.6), Vector3(0.4, 0.04, 0.4), Color(0.6, 0.28, 0.15))
	for zx in [[0.0, -1.42], [0.36, -1.42], [0.0, -1.78], [0.36, -1.78]]:
		VM.box(st, Vector3(float(zx[0]), 1.14, float(zx[1])), Vector3(0.03, 0.42, 0.03), Color(0.55, 0.26, 0.14))
	# hurda borular + çuval + bozuk kombi
	VM.box(st, Vector3(0.22, 0.78, -1.15), Vector3(0.06, 0.06, 1.5), Color(0.6, 0.45, 0.3))
	VM.box(st, Vector3(0.3, 0.8, -1.2), Vector3(0.05, 0.05, 1.4), demir)
	VM.box(st, Vector3(-0.2, 0.86, -1.68), Vector3(0.36, 0.42, 0.42), Color(0.72, 0.64, 0.44))
	VM.box(st, Vector3(0.22, 1.14, -1.05), Vector3(0.32, 0.46, 0.24), Color(0.92, 0.92, 0.9))
	VM.box(st, Vector3(0.22, 1.1, -1.18), Vector3(0.12, 0.06, 0.01), Color(0.2, 0.6, 0.85))
	st.generate_normals()
	return st.commit()


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or _e.is_empty() or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var kok: Node3D = _e["kok"]
	if not is_instance_valid(kok):
		return false
	var pm: Vector2 = w.main.player.position / PX
	return pm.distance_to(Vector2(kok.position.x, kok.position.z)) < 2.8


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Eskici (el arabasıyla)", "prompt_sub": "E: ne alıyor · belge sor · tutanak · sohbet", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	if String(_e["hal"]) == "yuru":
		_e["hal"] = "dur"
		_e["dur_t"] = 12.0
	w.main.menu.open("Eskici arabasını durdurdu, kasketini düzeltti: \"Buyur beyim?\"", [
		{"t": "\"Ne alıyorsun, ne veriyorsun?\"", "cb": _ne_alir},
		{"t": "Atık toplama belgesini sor", "cb": _belge},
		{"t": "Tutanak: izinsiz atık toplama, gürültü", "cb": _tutanak},
		{"t": "Sohbet et", "cb": _sohbet}])
	return true


func _ne_alir() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(NE_ALIR[_rng.randi() % NE_ALIR.size()]))


func _belge() -> void:
	Game.advance_minutes(4)
	if _e.is_empty():
		return
	if bool(_e["belge"]):
		Game.toast.emit("Eskici iç cebinden naylona sarılı, lamine bir belge çıkardı: belediyenin atık toplayıcı kartı, 2009 tarihli ama vize damgaları tam. Fotoğraftaki adam yirmi yaş genç, bıyık aynı.")
	else:
		Game.toast.emit("\"Belge mi? Babamın belgesi vardı beyim, rahmetli. Ben onun yerine çalışıyorum, belge de onun yerine geçer diye düşündüm.\" Geçmez. Ama içtenliği takdire şayan.")


func _tutanak() -> void:
	Game.advance_minutes(7)
	Game.stat("denetim")
	Game.stat("ceza")
	Game.amir += 1
	Game.vicdan -= 1
	Game.flags["eskici_gun"] = Game.day
	Game.stats_changed.emit()
	Game.toast.emit("Tutanak tuttun: belgesiz atık toplama, sesli çağrı. Eskici imzaladı, sonra arabasını çevirdi: \"Yarın başka mahalleye giderim beyim, orada da zabıta var mı?\" Var. (Amir +1, Vicdan −1)")
	if not _e.is_empty():
		_e["hat_n"] = 3
		_e["teyze_s"] = -1.0
		_e["hal"] = "yuru"


func _sohbet() -> void:
	Game.advance_minutes(4)
	Game.toast.emit(String(SOHBET[_rng.randi() % SOHBET.size()]))

extends Node3D
# v260 D7c (kediler devamı): Kedi konteynerden çöp poşetini çekip dağıtıyor.
#  * 19.00-08.00 arası (çöp saati ve sonrası) oyuncunun 40 m çevresindeki çöp konteynerlerinin bir kısmında (gün başına
#    %35, en çok 2) kapağın üstünde oturan bir kedi. Oyuncu 26 m'ye girince sahne bir kez oynar: kedi poşetin başına eğilir,
#    yere atlar ("miyav"), siyah poşeti dişleriyle geri geri kaldırıma doğru sürükler, poşet yırtılır, etrafa çöp saçılır
#    (portakal kabuğu, köfte kâğıdı, tavuk kemiği, yoğurt kabı), kedi oturup ziyafete başlar.
#  * Konteynerin dibine çöp denetimi (world/cop_denetimi.gd) taşma yığını çizdiyse o konteyner atlanır.
#  * E (yanında): poşeti topla, konteynere at (3 dk, Vicdan +1; kedi kapağa döner, size küser), poşete bak — saatsiz
#    çöpün sahibi (kargo etiketi; günde bir Amir +1), kediyi sev.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FLIFE = preload("res://world/furniture_life.gd")
const R_M: float = 40.0
const TETIK_M: float = 26.0
const MAX_SAHNE: int = 2
const RENK: Array = [
	[Color(0.85, 0.52, 0.22), Color(0.95, 0.85, 0.7)],
	[Color(0.45, 0.45, 0.47), Color(0.85, 0.85, 0.85)],
	[Color(0.1, 0.09, 0.09), Color(0.95, 0.95, 0.92)],
	[Color(0.55, 0.4, 0.28), Color(0.2, 0.16, 0.12)],
]
const ETIKET: Array = [
	"Poşetin içinde yırtık bir kargo etiketi: \"Alıcı: Necdet K. — Lale Apt. D:6\". Necdet Bey çöpü saat 14.00'te çıkarmış, kedi 14.05'te bulmuş. Kapıcıya not bıraktın. (Amir +1)",
	"Poşetten bir fatura çıktı: \"Abone: Gülten Y., 3. kat\". Altında el yazısıyla market listesi: \"süt, yumurta, kedi maması (!)\". Kedinin bu poşeti neden seçtiği anlaşıldı. (Amir +1)",
	"İçinde boş bir pizza kutusu, üstünde adres: \"Doyurgan — 2. kat, zil bozuk\". Saatsiz çöp, adresli delil. Yöneticiye tutanak bıraktın. (Amir +1)",
]
const SEV: Array = [
	"Kedi ağzındaki köfte kâğıdını bırakmadan başını eline sürttü. Teşekkür mü, \"bu benim\" uyarısı mı, belli değil.",
	"Kedi seni kokladı, sonra poşeti kokladı, poşeti seçti. Kişisel algılama.",
	"Mırıl mırıl. Bir pati poşetin üstünde, öbürü senin ayakkabında. Mahallenin gerçek muhtarı hem çöpünü hem zabıtasını sahiplendi.",
]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _t: float = 0.0
var _sahne: Dictionary = {}                 # anahtar Vector2i → sahne sözlüğü
var _mat: StandardMaterial3D = null
var _cozuldu: Dictionary = {}               # anahtar → gün
var _etiket_gun: int = -1
var _oynadi: Dictionary = {}                # anahtar → gün (sahne o gece bir kez oynar; geri gelince dağılmış hâli görünür)


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_rng.seed = 7311


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


static func _hs(a: int, b: int, c: int) -> float:
	return float(hash(Vector3i(a, b, c)) % 1000) / 1000.0


func _saat_uygun() -> bool:
	var h: float = Game.hour()
	return h >= 19.0 or h < 8.0


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	for k in _sahne:
		_adim(_sahne[k], delta)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.5
	if not _saat_uygun() or _icerde():
		_hepsini_sil()
		return
	var me: Vector2 = w.main.player.position
	var gun: int = Game.day
	# saat 08.00'i geçen sahne gün içinde değişmesin diye: akşam 19.00'dan sabaha kadar olan gece, akşamın günüyle anılır
	if Game.hour() < 8.0:
		gun -= 1
	var istek: Dictionary = {}
	for c in FLIFE.containers:
		var ca: Array = c
		var p: Vector2 = ca[0]
		if absf(p.x - me.x) > R_M * PX or absf(p.y - me.y) > R_M * PX:
			continue
		var k: Vector2i = Vector2i(int(p.x), int(p.y))
		if _hs(k.x, k.y, gun) > 0.35:
			continue
		if w.main.copd != null and String(w.main.copd.kind_at(p)) != "":
			continue                          # taşma yığını zaten çizili
		istek[k] = ca
		if istek.size() >= MAX_SAHNE:
			break
	for k in _sahne.keys():
		if not istek.has(k):
			(_sahne[k]["kok"] as Node3D).queue_free()
			_sahne.erase(k)
	for k in istek:
		if not _sahne.has(k):
			_sahne[k] = _kur(k, istek[k], gun)
	# tetik: oyuncu yaklaşınca bir kez oynar
	for k in _sahne:
		var e: Dictionary = _sahne[k]
		if float(e["t"]) < 0.0 and not bool(e["cozuldu"]) and (e["p"] as Vector2).distance_to(me) < TETIK_M * PX:
			e["t"] = 0.0
			_oynadi[k] = gun


func _hepsini_sil() -> void:
	for k in _sahne:
		(_sahne[k]["kok"] as Node3D).queue_free()
	_sahne.clear()


func _lw(e: Dictionary, lx: float, ly: float, lz: float) -> Vector3:
	return (e["o"] as Vector3) + (e["ax"] as Vector3) * lx + Vector3.UP * ly + (e["az"] as Vector3) * lz


func _kur(k: Vector2i, ca: Array, gun: int) -> Dictionary:
	var p: Vector2 = ca[0]
	var out2: Vector2 = ca[1]
	var al2: Vector2 = ca[2]
	var ox: float = p.x / PX
	var oz: float = p.y / PX
	var o: Vector3 = Vector3(ox, TR3.at(ox, oz), oz)
	var e: Dictionary = {"p": p, "o": o, "ax": Vector3(al2.x, 0.0, al2.y).normalized(), "az": Vector3(out2.x, 0.0, out2.y).normalized(),
		"t": -1.0, "cozuldu": _cozuldu.get(k, -99) == gun, "sd": _hs(k.x, k.y, 3) * 10.0, "dagildi": false}
	var kok: Node3D = Node3D.new()
	add_child(kok)
	e["kok"] = kok
	var rk: Array = RENK[int(_hs(k.x, k.y, 7) * RENK.size()) % RENK.size()]
	var yur: MeshInstance3D = MeshInstance3D.new()
	yur.mesh = _kedi_mesh(rk[0], rk[1], false)
	yur.material_override = _mat
	yur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kok.add_child(yur)
	var otur: MeshInstance3D = MeshInstance3D.new()
	otur.mesh = _kedi_mesh(rk[0], rk[1], true)
	otur.material_override = _mat
	otur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kok.add_child(otur)
	var pos: MeshInstance3D = MeshInstance3D.new()
	pos.mesh = _poset_mesh()
	pos.material_override = _mat
	kok.add_child(pos)
	var cop: MeshInstance3D = MeshInstance3D.new()
	cop.mesh = _cop_mesh(e, k)
	cop.material_override = _mat
	cop.visible = false
	kok.add_child(cop)
	e["yur"] = yur
	e["otur"] = otur
	e["pos"] = pos
	e["cop"] = cop
	if _oynadi.get(k, -99) == gun:
		e["t"] = 99.0
	_poz(e, float(e["t"]))
	return e


# --- sahne zaman çizelgesi (sn): 0-2.5 kapakta eğilir, 2.5-3.1 atlar, 3.1-7.5 geri geri sürükler, 7.5 yırtılır, sonra yer
func _adim(e: Dictionary, delta: float) -> void:
	if float(e["t"]) >= 0.0:
		var t0: float = float(e["t"])
		e["t"] = t0 + delta
		if t0 < 2.5 and float(e["t"]) >= 2.5 and (e["p"] as Vector2).distance_to(w.main.player.position) < 20.0 * PX:
			Sfx.play("miyav", -10.0, randf_range(0.95, 1.15))
	_poz(e, float(e["t"]))


func _yuz(n: Node3D, f: Vector3) -> void:
	if f.length() < 0.001:
		return
	n.basis = Basis.looking_at(f.normalized(), Vector3.UP)


func _poz(e: Dictionary, t: float) -> void:
	var yur: MeshInstance3D = e["yur"]
	var otur: MeshInstance3D = e["otur"]
	var pos: MeshInstance3D = e["pos"]
	var cop: MeshInstance3D = e["cop"]
	var ax: Vector3 = e["ax"]
	var az: Vector3 = e["az"]
	var an: float = Time.get_ticks_msec() / 1000.0 + float(e["sd"])
	if bool(e["cozuldu"]):
		# toplandı: kedi kapağın üstünde küskün oturur, poşet ve çöp yok
		yur.visible = false
		otur.visible = true
		pos.visible = false
		cop.visible = false
		otur.position = _lw(e, -0.3, 1.18, 0.05)
		_yuz(otur, -az)
		return
	if t < 0.0 or t < 2.5:
		# kapakta, poşetin üstüne eğilmiş (yürür model, başı aşağı salınır)
		yur.visible = true
		otur.visible = false
		yur.position = _lw(e, 0.25, 1.18 - (0.04 * absf(sin(an * 2.0)) if t >= 0.0 else 0.0), 0.0)
		_yuz(yur, ax)
		pos.visible = true
		pos.position = _lw(e, 0.85, 0.0, 0.05)
		pos.rotation = Vector3.ZERO
		cop.visible = false
		return
	if t < 3.1:
		# atlayış: kapaktan konteynerin yanına, poşetin öbür tarafına
		var u: float = (t - 2.5) / 0.6
		var a: Vector3 = _lw(e, 0.25, 1.18, 0.0)
		var b: Vector3 = _lw(e, 1.3, 0.0, 0.05)
		yur.position = a.lerp(b, u) + Vector3.UP * (sin(u * PI) * 0.35)
		_yuz(yur, ax)
		return
	if t < 7.5:
		# geri geri sürükler: kedi poşete bakar (-ax), ikisi +ax yönünde 1.1 m kaldırım kenarına
		var u2: float = smoothstep(3.1, 7.5, t)
		var cek: float = u2 * 1.1 + sin(t * 9.0) * 0.03
		yur.position = _lw(e, 1.3 + cek, 0.0, 0.05 - u2 * 0.25)
		_yuz(yur, -ax)
		pos.position = _lw(e, 0.85 + cek, 0.0, 0.05 - u2 * 0.25)
		pos.rotation = Vector3(0.0, sin(t * 7.0) * 0.25, sin(t * 11.0) * 0.12)
		return
	# yırtıldı: poşet yatık, çöp saçılmış, kedi oturup yiyor (başını sallar)
	yur.visible = false
	otur.visible = true
	cop.visible = true
	e["dagildi"] = true
	otur.position = _lw(e, 2.25, 0.0, -0.3)
	_yuz(otur, -ax + az * (0.3 * sin(an * 0.7)))
	otur.position.y -= 0.03 * absf(sin(an * 3.0))
	pos.position = _lw(e, 1.95, -0.08, -0.2)
	pos.rotation = Vector3(0.0, 0.6, 1.2)


static func _kedi_mesh(c1: Color, c2: Color, otur: bool) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if otur:
		VM.box(st, Vector3(0, 0.1, 0.06), Vector3(0.17, 0.2, 0.2), c1)
		VM.box(st, Vector3(0, 0.22, -0.03), Vector3(0.15, 0.24, 0.14), c1)
		VM.box(st, Vector3(0, 0.24, -0.1), Vector3(0.1, 0.16, 0.02), c2)
		VM.box(st, Vector3(0, 0.37, -0.07), Vector3(0.15, 0.13, 0.13), c1)
		VM.box(st, Vector3(-0.045, 0.455, -0.07), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0.045, 0.455, -0.07), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0, 0.35, -0.135), Vector3(0.07, 0.05, 0.02), c2)
		VM.box(st, Vector3(-0.04, 0.05, -0.1), Vector3(0.04, 0.1, 0.04), c1)
		VM.box(st, Vector3(0.04, 0.05, -0.1), Vector3(0.04, 0.1, 0.04), c1)
		VM.box(st, Vector3(0.1, 0.02, 0.0), Vector3(0.035, 0.035, 0.24), c2)
	else:
		VM.box(st, Vector3(0, 0.2, 0.0), Vector3(0.17, 0.15, 0.4), c1)
		VM.box(st, Vector3(0, 0.21, 0.05), Vector3(0.175, 0.08, 0.16), c2)
		VM.box(st, Vector3(0, 0.27, -0.25), Vector3(0.15, 0.13, 0.13), c1)        # baş biraz aşağıda (kokluyor)
		VM.box(st, Vector3(-0.045, 0.355, -0.26), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0.045, 0.355, -0.26), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0, 0.25, -0.315), Vector3(0.07, 0.05, 0.02), c2)
		for o in [Vector2(-0.06, -0.14), Vector2(0.06, -0.14), Vector2(-0.06, 0.14), Vector2(0.06, 0.14)]:
			var ov: Vector2 = o
			VM.box(st, Vector3(ov.x, 0.065, ov.y), Vector3(0.04, 0.13, 0.04), c1)
		VM.box(st, Vector3(0, 0.33, 0.27), Vector3(0.035, 0.035, 0.18), c2)
		VM.box(st, Vector3(0, 0.43, 0.34), Vector3(0.035, 0.18, 0.035), c2)
	return st.commit()


static func _poset_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var k: Color = Color(0.07, 0.07, 0.08)
	VM.box(st, Vector3(0, 0.17, 0), Vector3(0.42, 0.32, 0.36), k)
	VM.box(st, Vector3(0, 0.36, 0), Vector3(0.12, 0.08, 0.1), k.lightened(0.06))      # düğüm
	VM.box(st, Vector3(-0.06, 0.42, 0), Vector3(0.05, 0.06, 0.03), k)               # kulak
	VM.box(st, Vector3(0.06, 0.42, 0), Vector3(0.05, 0.06, 0.03), k)
	return st.commit()


# Saçılan çöp: sahnenin yerel çerçevesinde, poşetin son yerinin çevresinde (dünya koordinatında, kök orijinde).
func _cop_mesh(e: Dictionary, k: Vector2i) -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(k) + 17
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var renk: Array = [Color(0.95, 0.55, 0.12), Color(0.95, 0.95, 0.92), Color(0.82, 0.78, 0.7), Color(0.9, 0.85, 0.3),
		Color(0.6, 0.2, 0.15), Color(0.3, 0.55, 0.3), Color(0.15, 0.3, 0.6)]
	for i in 16:
		var lx: float = 1.95 + rng.randf_range(-0.7, 0.8)
		var lz: float = -0.2 + rng.randf_range(-0.6, 0.45)
		var ly: float = 0.15 if lz < -0.42 else 0.0
		var c: Vector3 = _lw(e, lx, ly + 0.015, lz)
		var col: Color = renk[rng.randi() % renk.size()]
		var sx: float = rng.randf_range(0.05, 0.16)
		var sz: float = rng.randf_range(0.04, 0.14)
		var sy: float = 0.03 if rng.randf() < 0.7 else rng.randf_range(0.05, 0.09)    # çoğu yassı (kâğıt, kabuk)
		VM.box(st, c, Vector3(sx, sy, sz), col)
	# yırtık poşet parçası
	VM.box(st, _lw(e, 1.7, 0.012, -0.05), Vector3(0.3, 0.02, 0.22), Color(0.08, 0.08, 0.09))
	return st.commit()


# --- etkileşim ---
func _yakin() -> Dictionary:
	if w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var me: Vector2 = w.main.player.position
	for k in _sahne:
		var e: Dictionary = _sahne[k]
		if bool(e["dagildi"]) and not bool(e["cozuldu"]):
			var c: Vector3 = _lw(e, 1.95, 0.0, -0.2)
			if Vector2(c.x, c.z).distance_to(me / PX) < 2.6:
				e["_k"] = k
				return e
	return {}


func hud_prompt() -> Dictionary:
	if _yakin().is_empty():
		return {}
	return {"prompt": "Kedi çöp poşetini dağıtmış", "prompt_sub": "E: topla · poşete bak · kediyi sev", "prompt_key": "E"}


func key_e() -> bool:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return false
	var ops: Array = [{"t": "Çöpleri topla, konteynere at (3 dk)", "cb": _topla.bind(e)}]
	if _etiket_gun != Game.day:
		ops.append({"t": "Poşete bak: saatsiz çöp kimin?", "cb": _etiket})
	ops.append({"t": "Kediyi sev", "cb": _sev})
	w.main.menu.open("Yırtık poşetten kaldırıma portakal kabuğu, köfte kâğıdı ve bir tavuk kemiği saçılmış. Kemik kedide; kedi sende.", ops)
	return true


func _topla(e: Dictionary) -> void:
	Game.advance_minutes(3)
	Game.vicdan += 1
	Game.stats_changed.emit()
	e["cozuldu"] = true
	_cozuldu[e["_k"]] = Game.day if Game.hour() >= 8.0 else Game.day - 1
	Game.toast.emit("Kabukları, kâğıtları, yırtık poşeti topladın, konteynere attın. Kedi kapağın üstüne çıktı, sırtını döndü. Bu gece ona göre senin adın: \"zabıta\" değil, \"ziyafet bozan\". (Vicdan +1)")


func _etiket() -> void:
	_etiket_gun = Game.day
	Game.advance_minutes(2)
	Game.apply_fx({"amir": 1})
	Game.toast.emit(String(ETIKET[_rng.randi() % ETIKET.size()]))


func _sev() -> void:
	Game.advance_minutes(1)
	Sfx.play("miyav", -8.0, randf_range(1.0, 1.2))
	Game.toast.emit(String(SEV[_rng.randi() % SEV.size()]))

extends Node3D
# v256 D-ÇEŞİT kalanı (yaprak3d.gd devamı): Çöpçünün yaprak süpürmesi — süpürülen kaldırım o gün temiz.
#  * Cadde ağaçları 30 m'lik hücrelere ayrılır; hücrelerin ~%75'i her sabah kendi saatinde (06.30-10.30 arası, hücre
#    karmasıyla) süpürülür. Süpürülen hücrede yerdeki yaprak %12'ye iner, öğleden sonra ağaçlar döktükçe yavaş yavaş
#    geri gelir (akşama ~%60). Süpürülmeyen ara sokaklar halı gibi kalır.
#  * Süpürme sırasında (hücre başına ~20 dk) turuncu yelekli çöpçü ağaçların dibinde ileri geri süpürür, ucunda toz ve
#    yaprak kalkar. Süpürülen hücrede kaldırım kenarında yaprak yığını + ağzı bağlı siyah torba öğlene kadar bekler.
#  * E (çöpçünün yanında): süpürgeyi al, sen süpür (hücre hemen temizlenir; Vicdan +1, Enerji −5), sohbet.
#  * yaprak3d.gd yaprakları kurarken `oran(p)` ile çarpanı sorar (tek satırlık kanca) ve saat başı yeniden kurar.
# KAPATMA: ENABLED = false → yapraklar süpürülmez (v246 davranışı).

const ENABLED: bool = true
const PX: float = 8.0
const HUCRE: float = 30.0
const SURE: float = 0.35                    # bir hücrenin süpürülme süresi (saat)
const SK = preload("res://world3d/sokak_kimlik3d.gd")
const AR = preload("res://world3d/agac_ruzgar3d.gd")
const YAPRAKLI_AY: Array = [9, 10, 11, 12, 1, 2, 3]   # yaprak3d.AY'de yerde yaprak > %4 olan aylar
const KR = preload("res://world3d/karakter3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const SOHBET: Array = [
	"Çöpçü: \"Sonbaharda sabah süpürürsün, öğlene yine aynı. Ağaçla yarışılmaz evladım; ama yarışıyoruz işte.\"",
	"Çöpçü: \"Çınar yaprağı büyük, iyi. Akasya yaprağı minicik, süpürgeden kaçar. Ben ağacı yaprağından tanırım.\"",
	"Çöpçü: \"Yaprak yığını yapıyorum, çocuklar gelip içine atlıyor. Kızamıyorum da; ben de atlardım.\"",
	"Çöpçü: \"Yağmur yağınca yaprak yapışır, kaldırım kaygan olur. Yaşlılar düşmesin diye önce durak önlerini süpürüyorum.\"",
]
const SUPUR: Array = [
	"Süpürgeyi aldın. Çöpçü abi kenara geçip sigarasını yaktı: \"Sağdan sola, bileği kullan.\" On dakika sonra kaldırım pırıl pırıl, sen ter içinde. Geçen bir teyze: \"Maşallah, zabıta da süpürüyor!\" (Vicdan +1, Enerji −5)",
	"Süpürmeye başladın; rüzgâr yaprakların yarısını geri getirdi. Çöpçü güldü: \"Rüzgârın tersinden süpürülür.\" İkinci denemede oldu. Torbayı birlikte bağladınız. (Vicdan +1, Enerji −5)",
]

var w = null
var _mat: StandardMaterial3D = null
var _root: Node3D = null
var _anah: String = ""
var _t: float = 0.0
var _an: float = 0.0
static var YIGINLAR: Array = []           # v257: kurulu yaprak yığınları [Vector2 q, y0] (cocuk_oyun3d okur)
static var SURUM: int = 0                 # elle süpürünce artar (yaprak3d anahtarı)
var _copcu: Dictionary = {}       # {d, n, p: Vector2, boy: Vector2, hucre: Vector2i, toz}


static func _hh(a: int, b: int) -> float:
	var v: float = sin(float(a) * 127.1 + float(b) * 311.7) * 43758.5453
	return v - floor(v)


static func hucre(p: Vector2) -> Vector2i:
	return Vector2i(int(floor(p.x / HUCRE)), int(floor(p.y / HUCRE)))


# Hücrenin bugünkü süpürme saati; -1 = bugün süpürülmez.
static func saat(c: Vector2i) -> float:
	if _hh(c.x * 3 + Game.day * 11, c.y * 5 + 7) > 0.75:
		return -1.0
	if Game.weekday() == 6 and _hh(c.x, c.y + Game.day) > 0.5:
		return -1.0                         # Pazar ekip yarım
	return 6.5 + _hh(c.x * 7 + 1, c.y * 13 + Game.day * 3) * 4.0


static func _bayrak(c: Vector2i) -> String:
	return "yaprak_supur_%d_%d" % [c.x, c.y]


# Hücre ne zamandan beri temiz (saat), -1 = süpürülmedi.
static func temiz_saat(c: Vector2i) -> float:
	var h: float = Game.hour()
	if int(Game.flags.get(_bayrak(c), -1)) == Game.day:
		return 0.0
	var ts: float = saat(c)
	if ts < 0.0 or h < ts + SURE:
		return -1.0
	return ts + SURE


# yaprak3d kancası: bu ağacın dibindeki yaprak çarpanı.
static func oran(p: Vector2) -> float:
	if not ENABLED:
		return 1.0
	var ts: float = temiz_saat(hucre(p))
	if ts < 0.0:
		return 1.0
	var geri: float = clampf((Game.hour() - ts - 3.0) / 9.0, 0.0, 1.0)
	return 0.12 + 0.48 * geri


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.9


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _yaprak_var() -> bool:
	return YAPRAKLI_AY.has(AR.takvim_ayi())


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	if not _copcu.is_empty():
		var n: Node3D = _copcu["n"]
		if is_instance_valid(n):
			var boy: Vector2 = _copcu["boy"]
			var g: float = sin(_an * 0.22) * 4.5
			var p: Vector2 = (_copcu["p"] as Vector2) + boy * g
			n.position = Vector3(p.x, TR3.at(p.x, p.y) + 0.15, p.y)
			var yon: Vector2 = boy * signf(cos(_an * 0.22))
			n.rotation.y = atan2(-yon.x, -yon.y)
			KR.poz(_copcu["d"], "yuru", _an * 0.45, 0.0)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if _root != null and is_instance_valid(_root):
		_root.visible = not _icerde()
	var pm: Vector2 = w.main.player.position / PX
	var c: Vector2i = hucre(pm)
	var h: float = Game.hour()
	var anah: String = "%d|%d|%d|%d|%s|%d|%d" % [Game.day, int(h * 20.0), c.x, c.y, String(Game.region), SK.AGAC_SURUM, int(Game.flags.get(_bayrak(c), -1))]
	if anah != _anah:
		_anah = anah
		_kur(pm, h)


func _temizle() -> void:
	_copcu = {}
	YIGINLAR = []
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null


func _kur(pm: Vector2, h: float) -> void:
	_temizle()
	if not _yaprak_var() or h < 6.4 or h > 13.0:
		return
	var pc: Vector2i = hucre(pm)
	# 3x3 hücre: her hücrenin oyuncuya en yakın ağacı
	var agac: Dictionary = {}
	for e in SK.AGACLAR:
		var a: Array = e
		var tur: String = String(a[4])
		if tur == "palmiye" or tur == "yok":
			continue
		var p: Vector2 = a[0]
		var c: Vector2i = hucre(p)
		if absi(c.x - pc.x) > 1 or absi(c.y - pc.y) > 1:
			continue
		if not agac.has(c) or p.distance_to(pm) < ((agac[c] as Array)[0] as Vector2).distance_to(pm):
			agac[c] = a
	if agac.is_empty():
		return
	_root = Node3D.new()
	_root.name = "YaprakSupur"
	add_child(_root)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var en_d: float = 1e9
	var sec: Array = []
	for k in agac.keys():
		var c: Vector2i = k
		var a: Array = agac[c]
		var p: Vector2 = a[0]
		var y0: float = float(a[1])
		var yola3: Vector3 = a[2]
		var boy3: Vector3 = a[3]
		var yola: Vector2 = Vector2(yola3.x, yola3.z)
		var boy: Vector2 = Vector2(boy3.x, boy3.z)
		var ts: float = saat(c)
		var elle: bool = int(Game.flags.get(_bayrak(c), -1)) == Game.day
		if not elle and ts >= 0.0 and h >= ts and h < ts + SURE:
			var dd: float = p.distance_to(pm)
			if dd < en_d:
				en_d = dd
				sec = [c, p, yola, boy]
		var tz: float = temiz_saat(c)
		if tz >= 0.0 and h < 12.5:
			_yigin(st, p + boy * 1.6 + yola * 0.55, y0, absi(c.x * 7 + c.y))
			YIGINLAR.append([p + boy * 1.6 + yola * 0.55, y0])
	if not sec.is_empty():
		_copcu_kur(st, sec[0], sec[1], sec[2], sec[3])
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 80.0
	_root.add_child(mi)


func _yigin(st: SurfaceTool, q: Vector2, y0: float, hm: int) -> void:
	var renk: Array = [Color(0.72, 0.45, 0.15), Color(0.55, 0.34, 0.14), Color(0.8, 0.62, 0.2), Color(0.45, 0.3, 0.16)]
	var ay: int = AR.takvim_ayi()
	if ay == 12 or ay <= 2:
		renk = [Color(0.4, 0.28, 0.16), Color(0.33, 0.23, 0.14), Color(0.45, 0.32, 0.18)]
	# yığın: iç içe üç yassı kat
	VM.box(st, Vector3(q.x, y0 + 0.06, q.y), Vector3(1.0, 0.12, 0.8), renk[0])
	VM.box(st, Vector3(q.x + 0.05, y0 + 0.15, q.y - 0.03), Vector3(0.7, 0.1, 0.55), renk[1 % renk.size()])
	VM.box(st, Vector3(q.x - 0.04, y0 + 0.22, q.y + 0.02), Vector3(0.4, 0.07, 0.32), renk[2 % renk.size()])
	for i in 6:
		var a: float = float(i) * 1.05 + float(hm % 5)
		var r: float = 0.55 + 0.12 * float(i % 3)
		VM.box(st, Vector3(q.x + cos(a) * r, y0 + 0.02, q.y + sin(a) * r * 0.8), Vector3(0.09, 0.01, 0.07), renk[i % renk.size()])
	# ağzı bağlı siyah torba
	VM.box(st, Vector3(q.x + 0.85, y0 + 0.3, q.y + 0.1), Vector3(0.5, 0.58, 0.45), Color(0.07, 0.07, 0.08))
	VM.box(st, Vector3(q.x + 0.85, y0 + 0.64, q.y + 0.1), Vector3(0.12, 0.1, 0.1), Color(0.07, 0.07, 0.08))


func _copcu_kur(st: SurfaceTool, c: Vector2i, p: Vector2, yola: Vector2, boy: Vector2) -> void:
	var nd: Node3D = KR.yukle("copcu")
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var tp: Vector2 = p + yola * 0.25
	nd.position = Vector3(tp.x, TR3.at(tp.x, tp.y) + 0.15, tp.y)
	# süpürgenin ucundan kalkan toz + yaprak (modele bağlı, dünya uzayında iz)
	var toz: CPUParticles3D = CPUParticles3D.new()
	toz.amount = 22
	toz.lifetime = 1.4
	toz.local_coords = false
	toz.position = Vector3(0.0, 0.1, -0.55)
	toz.direction = Vector3(0.0, 0.5, -1.0)
	toz.spread = 50.0
	toz.initial_velocity_min = 0.2
	toz.initial_velocity_max = 0.6
	toz.gravity = Vector3(0.0, -0.4, 0.0)
	toz.scale_amount_min = 0.5
	toz.scale_amount_max = 1.2
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.09, 0.07)
	var pmat: StandardMaterial3D = StandardMaterial3D.new()
	pmat.vertex_color_use_as_albedo = true
	pmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.material = pmat
	toz.mesh = qm
	var gr: Gradient = Gradient.new()
	gr.set_color(0, Color(0.75, 0.5, 0.2, 1.0))
	gr.set_color(1, Color(0.55, 0.5, 0.45, 0.0))
	toz.color_ramp = gr
	nd.add_child(toz)
	# kaldırım kenarında yeşil el arabası
	var ap: Vector2 = p + yola * 0.75 - boy * 2.2
	var y0: float = TR3.at(ap.x, ap.y) + 0.15
	VM.box(st, Vector3(ap.x, y0 + 0.45, ap.y), Vector3(0.6, 0.7, 0.6), Color(0.18, 0.42, 0.24))
	VM.box(st, Vector3(ap.x, y0 + 0.82, ap.y), Vector3(0.64, 0.05, 0.64), Color(0.14, 0.33, 0.19))
	VM.box(st, Vector3(ap.x, y0 + 0.13, ap.y), Vector3(0.7, 0.24, 0.12), Color(0.08, 0.08, 0.08))
	_copcu = {"d": d, "n": nd, "p": tp, "boy": boy, "hucre": c}


# ---------- etkileşim ----------
func _yakin() -> bool:
	if _copcu.is_empty() or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var n: Node3D = _copcu["n"]
	if not is_instance_valid(n):
		return false
	var pm: Vector2 = w.main.player.position / PX
	return Vector2(n.position.x, n.position.z).distance_to(pm) < 2.6


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Çöpçü abi yaprak süpürüyor", "prompt_sub": "E: süpürgeyi al · sohbet", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var c: Vector2i = _copcu["hucre"]
	var ops: Array = [
		{"t": "Süpürgeyi al, sen süpür", "cb": func() -> void: _supur(c)},
		{"t": "Sohbet et", "cb": _sohbet},
	]
	w.main.menu.open("Çalı süpürgenin hışırtısı, havalanan kuru yapraklar, kenarda yarısı dolu torba. Çöpçü abi doğruldu, belini tuttu: \"Buyur evladım?\"", ops)
	return true


func _supur(c: Vector2i) -> void:
	Game.flags[_bayrak(c)] = Game.day
	Game.advance_minutes(10)
	Game.energy = clampi(int(Game.energy) - 5, 0, 100)
	Game.stats_changed.emit()
	Game.apply_fx({"vicdan": 1})
	Game.toast.emit(String(SUPUR[Game.day % SUPUR.size()]))
	_anah = ""
	_t = 0.0
	SURUM += 1                                # yaprak3d yeniden kursun


func _sohbet() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(SOHBET[(Game.day + int(Game.hour())) % SOHBET.size()]))

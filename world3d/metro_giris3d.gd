extends Node3D
# v63 U2 metro, füniküler, Tünel ve Marmaray: yer altı hatlarının her durak mekânında sokakta bir giriş yapısı
# (aşağı inen merdiven ağzı, iki yanda taş korkuluk duvarı, cam saçak, "M" / "F" / "T" / "MARMARAY" direği,
# istasyon adı). Bu hatlarla yolculukta kısa bir "tünel geçişi" ekranı (karanlık tünel, geçen ışıklar,
# "Sonraki istasyon", vagon anonsu) açılır; ekran kararıkken varış istasyonunun girişinden çıkılır.
# Hatlar <bölge> transit.json'dan; adı UG listesindeki bir kelimeyi içeren hat yer altı sayılır.
# KAPATMA: ENABLED = false → giriş yapıları kurulmaz, yolculuk eskisi gibi anında (main._open_transit).

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const MS = preload("res://world3d/metro_sacak3d.gd")   # v194 K7a2: referans görsele göre cam saçaklı giriş
const YM = preload("res://world3d/yuruyen_merdiven3d.gd")   # v286
const UG: Array = ["Metro", "M2", "F1", "Füniküler", "Tünel", "Marmaray", "Antray", "metro"]
const TILE_PX: float = 48.0
const ANONS: Array = [
	"Kapılar sağ taraftan açılacaktır. Açılmadı, soldan açıldı.",
	"Lütfen kapıları zorlamayınız. Biri zorladı, kapı kazandı.",
	"Vagonda tek boş koltuk vardı; bir çanta oturuyordu.",
	"Yanındaki amca telefonda hoparlörle konuşuyor. Bütün vagon konuya hâkim.",
	"Tünelde sinyal yok. Herkes aynı anda ekrandan başını kaldırdı.",
	"Bir çocuk cama yapışmış, karanlığı izliyor. Haklı, güzel karanlık.",
	"Turnikede İstanbulkard'ı üç kez okuttun. Üçüncüde kabul etti, ikisini de kesti.",
	"Yürüyen merdivende sağda durulur. Herkes solda durdu.",
]

var w                                       # world3d
var _key: String = ""
var _root: Node3D = null
var _mat: StandardMaterial3D
var _busy: bool = false


var _kp_t: float = 0.0
var _kp_son: bool = false


func setup(world) -> void:
	w = world
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if not ENABLED:
		set_process(false)


static func underground(line_name: String) -> bool:
	if not ENABLED:
		return false
	for k in UG:
		if line_name.contains(String(k)):
			return true
	return false


# Bölge ya da hat listesi değişince girişleri yeniden kur (transit.json bölgeyle birlikte yüklenir).
func _process(_d: float) -> void:
	if w == null or w.main == null:
		return
	_kp_t -= _d
	if _kp_t <= 0.0:
		_kp_t = 1.0
		var kap: bool = MS.ENABLED and MS.KEPENK_ON and MS.kapali_saat()     # v202 K7a3: gece kepengi
		if kap != _kp_son:
			_kp_son = kap
			YM.calis(not kap)                                           # v286 gece yürüyen merdiven durur
			for n in get_tree().get_nodes_in_group(MS.KEPENK_GRUP):
				(n as Node3D).visible = kap
	var lines: Array = w.main.transit.get("lines", [])
	var key: String = "%s|%d" % [Game.region, lines.size()]
	if key == _key:
		return
	_key = key
	_rebuild(lines)


func _rebuild(lines: Array) -> void:
	if _root != null:
		_root.queue_free()
		_root = null
	_root = Node3D.new()
	_root.name = "MetroGirisleri"
	add_child(_root)
	var done: Dictionary = {}
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any: bool = false
	for line in lines:
		var ln: String = String(line.get("n", ""))
		if not underground(ln):
			continue
		for sid in line.get("stops", []):
			var id: int = int(sid)
			if done.has(id) or not Game.by_id.has(id):
				continue
			done[id] = true
			_entrance(st, id, ln)
			any = true
	if any:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = _mat
		_root.add_child(mi)


# Sembol ve renk: M kırmızı (metro), F yeşil (füniküler), T kahverengi (Tünel), Marmaray lacivert.
func _badge(ln: String) -> Array:
	if ln.contains("Marmaray"):
		return ["MARMARAY", Color(0.12, 0.25, 0.55)]
	if ln.contains("F1") or ln.contains("Füniküler"):
		return ["F", Color(0.15, 0.5, 0.3)]
	if ln.contains("Tünel"):
		return ["T", Color(0.45, 0.3, 0.18)]
	return ["M", Color(0.8, 0.12, 0.12)]


func _box(st: SurfaceTool, bas: Basis, o: Vector3, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	var faces: Array = [
		[Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], [Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)],
		[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)], [Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)],
		[Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 1, 0)]]
	st.set_color(col)
	for f in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var cc: Vector3 = c + n * h
		var uu: Vector3 = u * h
		var vv: Vector3 = v * h
		var p: Array = [cc - uu - vv, cc + uu - vv, cc + uu + vv, cc - uu + vv]
		st.set_normal(bas * n)
		for k in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(o + bas * (p[k] as Vector3))


# Giriş: yerel eksende +z sokağa (ağız), -z binaya doğru iner. Karo merkezinde, zemin yüksekliğinde.
func _entrance(st: SurfaceTool, id: int, ln: String) -> void:
	var vp: Vector2 = Game.pos_of(id)
	var tx: int = int(floor(vp.x / TILE_PX))
	var ty: int = int(floor(vp.y / TILE_PX))
	var city = w.city
	# açık yön: yürünebilir komşu; arkada bina varsa iniş oraya doğru
	var nb: Array = [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]
	var open_d: Vector2i = Vector2i(0, 1)
	var best: int = -1
	for d in nb:
		var dv: Vector2i = d
		var t_front: int = city.t_at(tx + dv.x, ty + dv.y)
		var t_back: int = city.t_at(tx - dv.x, ty - dv.y)
		var sc: int = 0
		if t_front == city.STREET or t_front == city.PLAZA or t_front == city.ROAD:
			sc += 2
		if t_back == city.BUILD:
			sc += 1
		if sc > best:
			best = sc
			open_d = dv
	var c: Vector3 = Vector3((float(tx) + 0.5) * 6.0, 0.0, (float(ty) + 0.5) * 6.0)
	c.y = TR.at(c.x, c.z)
	var yaw: float = atan2(float(open_d.x), float(open_d.y))
	var bas: Basis = Basis(Vector3.UP, yaw)
	var stone: Color = Color(0.62, 0.6, 0.57)
	var dark: Color = Color(0.06, 0.06, 0.07)
	var step: Color = Color(0.42, 0.42, 0.42)
	var steel: Color = Color(0.3, 0.32, 0.34)
	var glass: Color = Color(0.45, 0.6, 0.66)
	var badge: Array = _badge(ln)
	var bc: Color = badge[1]
	if MS.ENABLED and String(badge[0]) == "M":
		MS.kur(self, st, c, bas, _ad(id))
		return
	# merdiven ağzı: 2.4 m geniş, 4 m uzun karanlık çukur; basamak çizgileri içeri doğru koyulaşır
	_box(st, bas, c, Vector3(0, 0.02, -0.6), Vector3(2.4, 0.04, 4.0), dark)
	for i in 9:
		var z: float = 1.3 - float(i) * 0.42
		var k: float = 1.0 - float(i) / 10.0
		_box(st, bas, c, Vector3(0, 0.045, z), Vector3(2.3, 0.01, 0.12), Color(step.r * k, step.g * k, step.b * k))
	# iki yanda ve arkada taş korkuluk duvarı (üstü paslanmaz küpeşte)
	for sx in [-1.0, 1.0]:
		var x: float = float(sx) * 1.32
		_box(st, bas, c, Vector3(x, 0.5, -0.6), Vector3(0.24, 1.0, 4.2), stone)
		_box(st, bas, c, Vector3(x, 1.04, -0.6), Vector3(0.1, 0.06, 4.2), steel)
	_box(st, bas, c, Vector3(0, 0.5, -2.75), Vector3(2.88, 1.0, 0.24), stone)
	# cam saçak: dört ince direk, hafif eğimli cam
	for px in [-1.3, 1.3]:
		for pz in [-2.6, 1.2]:
			_box(st, bas, c, Vector3(float(px), 1.5, float(pz)), Vector3(0.08, 2.0, 0.08), steel)
	_box(st, bas, c, Vector3(0, 2.52, -0.7), Vector3(2.9, 0.06, 4.2), glass)
	_box(st, bas, c, Vector3(0, 2.44, 1.38), Vector3(2.9, 0.22, 0.06), bc)                 # saçak alnı hat renginde
	# tabela direği: girişin sağ önünde, tepede hat rengi kutu
	_box(st, bas, c, Vector3(1.9, 1.6, 1.6), Vector3(0.14, 3.2, 0.14), steel)
	var sw: float = 2.2 if String(badge[0]).length() > 2 else 0.8
	_box(st, bas, c, Vector3(1.9, 3.5, 1.6), Vector3(sw, 0.8, 0.16), bc)
	# yazılar
	var nm: String = _ad(id)
	var fwd: Vector3 = bas * Vector3(0, 0, 1)
	for side in [1.0, -1.0]:
		var lb: Label3D = Label3D.new()
		lb.text = String(badge[0])
		lb.font_size = 96
		lb.pixel_size = 0.0045 if sw > 1.0 else 0.008
		lb.outline_size = 0
		lb.modulate = Color(1, 1, 1)
		lb.double_sided = false
		lb.visibility_range_end = 220.0
		var pos: Vector3 = c + bas * Vector3(1.9, 3.5, 1.6 + 0.09 * float(side))
		lb.transform = Transform3D(Basis.looking_at(-fwd * float(side), Vector3.UP), pos)
		_root.add_child(lb)
	var ln2: Label3D = Label3D.new()
	ln2.text = nm
	ln2.font_size = 64
	ln2.pixel_size = 0.004
	ln2.outline_size = 0
	ln2.modulate = Color(1, 1, 1)
	ln2.double_sided = false
	ln2.visibility_range_end = 120.0
	ln2.transform = Transform3D(Basis.looking_at(-fwd, Vector3.UP), c + bas * Vector3(0, 2.44, 1.42))
	_root.add_child(ln2)


# İstasyon adı: mekân adından ek kelimeler atılır ("Vezneciler metro (M2)" → "Vezneciler").
func _ad(id: int) -> String:
	var nm: String = String(Game.by_id[id]["n"])
	for cut in [" metro", " Aktarma", " (", " ve ", " –", " Füniküler"]:
		var i2: int = nm.find(String(cut))
		if i2 > 0:
			nm = nm.substr(0, i2)
	return nm


# Yolculuk: tünel ekranı aç, kararıkken asıl yolculuğu (main._travel) çağır, sonra ekranı kapat.
func ride(line_name: String, dest_name: String, fare: int, cb: Callable) -> void:
	if _busy or Game.money < fare:
		cb.call()                                 # bakiye yetersizse main._travel kendi uyarısını verir
		return
	_busy = true
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	var scr: TunnelScreen = TunnelScreen.new()
	scr.set_anchors_preset(Control.PRESET_FULL_RECT)
	scr.mouse_filter = Control.MOUSE_FILTER_STOP
	scr.title = line_name
	scr.next_name = dest_name
	scr.anons = String(ANONS[randi() % ANONS.size()])
	scr.cb = cb
	scr.done = func() -> void:
		_busy = false
		layer.queue_free()
	layer.add_child(scr)


class TunnelScreen extends Control:
	var title: String = ""
	var next_name: String = ""
	var anons: String = ""
	var cb: Callable
	var done: Callable
	var t: float = 0.0
	var _fired: bool = false

	func _process(delta: float) -> void:
		t += delta
		if not _fired and t >= 2.8 - 0.45:
			_fired = true
			if cb.is_valid():
				cb.call()
		if t >= 2.8:
			if done.is_valid():
				done.call()
			set_process(false)
			return
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		var a: float = clampf(t / 0.3, 0.0, 1.0) * clampf((2.8 - t) / 0.35, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.02, 0.02, 0.03, a))
		var ctr: Vector2 = sz * 0.5 + Vector2(0.0, -sz.y * 0.05)
		var rmax: float = maxf(sz.x, sz.y) * 0.75
		for k in 9:
			var ph: float = fmod(t * 1.3 + float(k) / 9.0, 1.0)
			var r: float = 12.0 + rmax * ph * ph
			draw_arc(ctr, r, 0.0, TAU, 48, Color(0.25, 0.25, 0.27, a * (0.25 + 0.6 * ph)), 2.0 + 5.0 * ph)
			for j in 2:
				var ang: float = PI * 0.82 + float(j) * PI * 0.36
				var lp: Vector2 = ctr + Vector2.from_angle(ang) * r
				draw_circle(lp, 1.5 + 7.0 * ph, Color(1.0, 0.85, 0.5, a * ph))
		# vagon penceresi çerçevesi
		var fr: Rect2 = Rect2(sz * 0.08, sz * 0.84)
		draw_rect(fr, Color(0.55, 0.57, 0.6, a), false, 18.0)
		var font: Font = ThemeDB.fallback_font
		var col: Color = Color(1, 1, 1, a)
		draw_string(font, Vector2(sz.x * 0.08, sz.y * 0.06), title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 26, Color(1.0, 0.8, 0.3, a))
		draw_string(font, Vector2(0.0, sz.y * 0.80), "Sonraki istasyon: " + next_name, HORIZONTAL_ALIGNMENT_CENTER, sz.x, 34, col)
		draw_string(font, Vector2(0.0, sz.y * 0.86), anons, HORIZONTAL_ALIGNMENT_CENTER, sz.x, 20, Color(0.85, 0.85, 0.85, a))

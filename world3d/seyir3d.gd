extends Node3D
# v58 H6c seyir terasları: tepelerde suya bakan küçük teraslar — taş zemin, demir korkuluk, iki bank,
# jetonlu dürbün, "Seyir Terası" tabelası. Oyuncu yaklaşınca kısa bir manzara anı (bildirim) çıkar.
# Yerler tools/arazi_uret.py'nin ürettiği <bölge>/seyir.json'dan gelir (yüksek, suya 50-420 m, yaya karosu).
# KAPATMA: ENABLED = false → teraslar kurulmaz, anı çıkmaz.

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const NEAR_PX: float = 12.0 * 8.0          # 12 m
const AGAIN_S: float = 180.0                 # aynı terasta anı tekrarı
const LINES: Array = [
	"Manzaraya karşı çay 15 ₺. Manzara bedava, çay değil.",
	"Dürbüne jeton attın. Karşı apartmanın balkonundan bir teyze de sana bakıyor.",
	"Martılar burada simit değil, selfie bekliyor.",
	"Banktaki amca: 'Bu yokuşu her gün çıkarım, doktor şaşırıyor.'",
	"Turist çift telefonu uzattı: 'Photo please?' Zabıta da olsan reddedemezsin.",
	"Rüzgâr şapkanı almaya çalıştı. Zabıta şapkası direndi.",
	"Aşağıda korna, yukarıda huzur. Arada da sen.",
	"Biri gelin-damat çekimi yapıyor. Arka planda kaçak tezgâh var ama bugün görmedin.",
	"Vapur düdüğü yokuştan yukarı kadar geldi. Biraz duygulandın.",
	"Bir genç gitarla aynı şarkının ilk dört akorunu çalıyor. Üçüncü kez.",
]

var w                                      # world3d
var _pts: Array = []                       # [Vector2 px, String ad]
var _seen: Dictionary = {}                 # indis → son anı zamanı
var _clock: float = 0.0
var _root: Node3D = null
var _mat: StandardMaterial3D


func setup(world) -> void:
	w = world
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rebuild()


func rebuild() -> void:
	if _root != null:
		_root.queue_free()
		_root = null
	_pts = []
	_seen = {}
	if not ENABLED:
		return
	var path: String = String(Game.region_dir) + "/seyir.json"
	if not FileAccess.file_exists(path):
		return
	var txt: String = FileAccess.get_file_as_string(path)
	var data = JSON.parse_string(txt)
	if not (data is Array):
		return
	_root = Node3D.new()
	_root.name = "SeyirTeraslari"
	add_child(_root)
	for e in data:
		if not (e is Dictionary):
			continue
		var d: Dictionary = e
		var tx: int = int(d.get("x", 0))
		var ty: int = int(d.get("y", 0))
		var dv: Array = d.get("dir", [0.0, 1.0])
		var f: Vector3 = Vector3(float(dv[0]), 0.0, float(dv[1]))
		if f.length() < 0.01:
			f = Vector3(0.0, 0.0, 1.0)
		f = f.normalized()
		var c: Vector3 = Vector3(float(tx) * 6.0 + 3.0, 0.0, float(ty) * 6.0 + 3.0)
		var ad: String = String(d.get("semt", ""))
		_build(c, f, ad)
		_pts.append([Vector2(c.x * 8.0, c.z * 8.0), ad])


# Yerel çerçeve: f = suya doğru (ileri), r = sağ. Her parça zeminin o noktadaki yüksekliğine oturur.
func _build(c: Vector3, f: Vector3, ad: String) -> void:
	var r: Vector3 = f.cross(Vector3.UP).normalized()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stone: Color = Color(0.72, 0.68, 0.6)
	var iron: Color = Color(0.16, 0.17, 0.18)
	var wood: Color = Color(0.55, 0.36, 0.2)
	var scope: Color = Color(0.2, 0.42, 0.62)
	# taş zemin: 6 x 4 m, köşeler eğimi izler, 0.12 m kalın
	var corners: Array = []
	for k in 4:
		var sx: float = -3.0 if (k == 0 or k == 3) else 3.0
		var sf: float = -1.5 if k < 2 else 2.5
		var q: Vector3 = c + r * sx + f * sf
		corners.append(Vector3(q.x, TR.at(q.x, q.z) + 0.12, q.z))
	_quad(st, corners[0], corners[1], corners[2], corners[3], Vector3.UP, stone)
	for k2 in 4:
		var a: Vector3 = corners[k2]
		var b: Vector3 = corners[(k2 + 1) % 4]
		_quad(st, a, b, b - Vector3(0, 0.3, 0), a - Vector3(0, 0.3, 0), Vector3.UP, stone * 0.85)
	# korkuluk: terasın suya bakan kenarında, 7 dikme + üst tırabzan
	for i in 7:
		var u: float = -3.0 + float(i)
		_box(st, c + r * u + f * 2.4, r, f, Vector3(0.06, 1.0, 0.06), iron)
	var mid: Vector3 = c + f * 2.4
	_box_at(st, Vector3(mid.x, TR.at(mid.x, mid.z) + 0.12 + 1.0, mid.z), r, f, Vector3(6.1, 0.06, 0.08), iron)
	# iki bank: suya bakar
	for sgn in [-1.0, 1.0]:
		var bc: Vector3 = c + r * (float(sgn) * 1.6) + f * 0.3
		_box(st, bc, r, f, Vector3(1.6, 0.45, 0.45), wood, 0.0, 0.45)
		_box(st, bc - f * 0.22, r, f, Vector3(1.6, 0.4, 0.06), wood, 0.45, 0.85)
	# jetonlu dürbün: direk + gövde + iki mercek
	var sc: Vector3 = c + f * 1.7 + r * 0.0
	_box(st, sc, r, f, Vector3(0.12, 1.15, 0.12), iron)
	_box(st, sc, r, f, Vector3(0.42, 0.26, 0.34), scope, 1.15, 1.41)
	for sgn2 in [-1.0, 1.0]:
		_box(st, sc + r * (float(sgn2) * 0.1) + f * 0.2, r, f, Vector3(0.1, 0.1, 0.12), iron, 1.22, 1.32)
	# tabela direği
	var pc: Vector3 = c - r * 3.4 + f * 0.0
	_box(st, pc, r, f, Vector3(0.08, 2.4, 0.08), iron)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 220.0
	_root.add_child(mi)
	var lab: Label3D = Label3D.new()
	lab.text = "Seyir Terası" + ("\n" + ad if ad != "" else "")
	lab.font_size = 40
	lab.pixel_size = 0.01
	lab.outline_size = 10
	lab.modulate = Color(1.0, 0.95, 0.8)
	lab.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	lab.visibility_range_end = 80.0
	lab.position = Vector3(pc.x, TR.at(pc.x, pc.z) + 2.7, pc.z)
	_root.add_child(lab)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


# Zeminden y0..y1 arası kutu (y1 < 0 ise boy s.y). p: kutu tabanının yatay merkezi.
func _box(st: SurfaceTool, p: Vector3, r: Vector3, f: Vector3, s: Vector3, col: Color, y0: float = 0.0, y1: float = -1.0) -> void:
	var top: float = y1 if y1 >= 0.0 else y0 + s.y
	var g: float = TR.at(p.x, p.z) + 0.12
	var cc: Vector3 = Vector3(p.x, g + (y0 + top) * 0.5, p.z)
	_box_at(st, cc, r, f, Vector3(s.x, top - y0, s.z), col)


# Merkezi cc olan, r/f eksenlerine hizalı kutu.
func _box_at(st: SurfaceTool, cc: Vector3, r: Vector3, f: Vector3, s: Vector3, col: Color) -> void:
	var hx: Vector3 = r * (s.x * 0.5)
	var hy: Vector3 = Vector3(0.0, s.y * 0.5, 0.0)
	var hz: Vector3 = f * (s.z * 0.5)
	var dark: Color = Color(col.r * 0.82, col.g * 0.82, col.b * 0.82, col.a)
	_quad(st, cc - hx + hy - hz, cc + hx + hy - hz, cc + hx + hy + hz, cc - hx + hy + hz, Vector3.UP, col)
	_quad(st, cc - hx - hy - hz, cc + hx - hy - hz, cc + hx - hy + hz, cc - hx - hy + hz, Vector3.DOWN, dark)
	_quad(st, cc - hx - hy + hz, cc + hx - hy + hz, cc + hx + hy + hz, cc - hx + hy + hz, f, col)
	_quad(st, cc - hx - hy - hz, cc + hx - hy - hz, cc + hx + hy - hz, cc - hx + hy - hz, -f, dark)
	_quad(st, cc + hx - hy - hz, cc + hx - hy + hz, cc + hx + hy + hz, cc + hx + hy - hz, r, col)
	_quad(st, cc - hx - hy - hz, cc - hx - hy + hz, cc - hx + hy + hz, cc - hx + hy - hz, -r, dark)


func _process(delta: float) -> void:
	_clock += delta
	if _pts.is_empty() or w == null or w.main == null:
		return
	var pp: Vector2 = w.main.player.position
	for i in _pts.size():
		var e: Array = _pts[i]
		var q: Vector2 = e[0]
		if pp.distance_to(q) > NEAR_PX:
			continue
		var last: float = float(_seen.get(i, -1000.0))
		if _clock - last < AGAIN_S:
			continue
		_seen[i] = _clock
		var ad: String = String(e[1])
		var line: String = String(LINES[(i * 7 + int(_clock)) % LINES.size()])
		w.main._on_toast("Seyir Terası" + (" (" + ad + ")" if ad != "" else "") + ": " + line)

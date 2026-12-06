extends Node3D
# Dükkân tabelaları: yakındaki mekânların (Game.venues) adı, en yakın binanın zemin kat cephesine
# yatay tabela olarak asılır (kategori renginde kutu + beyaz yazı). Uçan tabelalar (world3d.gd) aynen kalır.
# Yerleşim: mekân karosunun 2 karo çevresinde, yanında yürünebilir karo olan BINA karosu aranır;
# o yüz (cephe) tabelanın yüzüdür. Sonuç mekân başına önbelleğe alınır (bölge değişince reset()).
# Kapatmak için: ENABLED = false.

const ENABLED: bool = true
const STANDS: bool = true                        # v30: cephe yoksa (tek katlı bina) kaldırıma ayaklı tabela
const Cats = preload("res://cats.gd")
const PX_PER_M: float = 8.0
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const KD = preload("res://world3d/kaide3d.gd")       # v60: cephedeki tabela bina tabanına oturur
const TILE_PX: float = 48.0
const TILE_M: float = 6.0
const POOL: int = 18
const NEAR_PX: float = 75.0 * PX_PER_M          # 75 m içindekiler
const SIGN_Y: float = 3.35                       # zemin kat üstü (kat = 3.2 m)
const SHOP_CATS: Array = ["yemek", "kahve", "market", "avm", "saglik", "eglence", "esnaf", "kamu"]
const SIGN_FONT: FontFile = preload("res://fonts/Inter-Bold.otf")

var main
var city                                         # city3d.gd
var _slots: Array = []                           # [Node3D kök, MeshInstance3D kutu, Label3D]
var _place: Dictionary = {}                      # venue indeksi → [Vector3 konum, float açı] ya da []
var _mats: Dictionary = {}                       # kategori → StandardMaterial3D
var _box: BoxMesh
var _leg_mat: StandardMaterial3D
const STAND_Y: float = 1.15                      # ayaklı tabela levha ortası (v30)
var _t: float = 0.0


func setup(m, c) -> void:
	main = m
	city = c
	if not ENABLED:
		return
	_box = BoxMesh.new()
	_box.size = Vector3(1.0, 1.0, 1.0)
	_leg_mat = StandardMaterial3D.new()
	_leg_mat.albedo_color = Color(0.25, 0.25, 0.27)
	for i in POOL:
		var root: Node3D = Node3D.new()
		root.visible = false
		add_child(root)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = _box
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		var l: Label3D = Label3D.new()
		l.font = SIGN_FONT
		l.font_size = 48
		l.pixel_size = 0.01
		l.outline_size = 6
		l.outline_modulate = Color(0, 0, 0, 0.5)
		l.modulate = Color(1, 1, 1)
		l.double_sided = false
		l.position = Vector3(0.0, 0.0, 0.09)
		root.add_child(l)
		# ayaklı tabela (tek katlı binalar): arka yüz yazısı ve iki ayak, yalnız o modda görünür
		var l2: Label3D = l.duplicate() as Label3D
		l2.position = Vector3(0.0, 0.0, -0.09)
		l2.rotation = Vector3(0.0, PI, 0.0)
		l2.visible = false
		root.add_child(l2)
		var legs: Array = []
		for side in [-1.0, 1.0]:
			var leg: MeshInstance3D = MeshInstance3D.new()
			leg.mesh = _box
			leg.material_override = _leg_mat
			leg.scale = Vector3(0.06, 1.1, 0.06)
			leg.visible = false
			root.add_child(leg)
			legs.append(leg)
		_slots.append([root, mi, l, l2, legs])


func reset() -> void:
	_place.clear()


func _mat(cat: String) -> StandardMaterial3D:
	if _mats.has(cat):
		return _mats[cat]
	var c: Color = Cats.color_of(cat).darkened(0.15)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 0.35            # gece de seçilsin
	m.roughness = 0.6
	_mats[cat] = m
	return m


# Mekânın tabelası için cephe: [konum, açı] ya da [] (uygun cephe yok).
func _find_facade(vp: Vector2) -> Array:
	var tx: int = int(floor(vp.x / TILE_PX))
	var ty: int = int(floor(vp.y / TILE_PX))
	var nb: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
	var best: Array = []
	var best_d: float = 1e9
	var low: Array = []                          # tek katlı bina yüzü: ayaklı tabela yedeği
	var low_d: float = 1e9
	var vm: Vector2 = vp / PX_PER_M
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			var bx: int = tx + dx
			var by: int = ty + dy
			if city.t_at(bx, by) != city.BUILD:
				continue
			var tall: bool = city.height_at(bx, by) >= SIGN_Y + 0.6
			for s in 4:
				var nv: Vector2i = nb[s]
				var nt: int = city.t_at(bx + nv.x, by + nv.y)
				if not (nt == city.STREET or nt == city.PLAZA or nt == city.ROAD or nt == city.PARK):
					continue
				# yüzün ortası (metre) ve dışa bakan normal
				var cx: float = (float(bx) + 0.5) * TILE_M + float(nv.x) * TILE_M * 0.5
				var cz: float = (float(by) + 0.5) * TILE_M + float(nv.y) * TILE_M * 0.5
				var d: float = Vector2(cx, cz).distance_to(vm)
				if not tall:
					if d < low_d and nt != city.ROAD:
						low_d = d
						low = [Vector3(cx + float(nv.x) * 1.0, STAND_Y, cz + float(nv.y) * 1.0), atan2(float(nv.x), float(nv.y)), true]
					continue
				if d < best_d:
					best_d = d
					var pos: Vector3 = Vector3(cx + float(nv.x) * 0.1, SIGN_Y, cz + float(nv.y) * 0.1)
					best = [pos, atan2(float(nv.x), float(nv.y)), false]
	if best.is_empty() and STANDS:
		return low
	return best


func _process(delta: float) -> void:
	if not ENABLED or main == null or city == null or city._w == 0:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	var me: Vector2 = main.player.position
	var near: Array = []
	for i in Game.venues.size():
		var v: Dictionary = Game.venues[i]
		if not SHOP_CATS.has(String(v.get("c", ""))):
			continue
		var d: float = Game.venue_pos(v).distance_to(me)
		if d < NEAR_PX:
			near.append([d, i])
	near.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	var used: Dictionary = {}                     # aynı cepheye iki tabela binmesin
	var k: int = 0
	for e in near:
		if k >= _slots.size():
			break
		var vi: int = int(e[1])
		if not _place.has(vi):
			_place[vi] = _find_facade(Game.venue_pos(Game.venues[vi]))
		var pl: Array = _place[vi]
		if pl.is_empty():
			continue
		var p: Vector3 = pl[0]
		var key: Vector2i = Vector2i(int(round(p.x * 2.0)), int(round(p.z * 2.0)))
		if used.has(key):
			continue
		used[key] = true
		var v2: Dictionary = Game.venues[vi]
		var nm: String = String(v2.get("n", ""))
		var slot: Array = _slots[k]
		k += 1
		var root: Node3D = slot[0]
		var mi: MeshInstance3D = slot[1]
		var l: Label3D = slot[2]
		# yazı genişliği tahmini: harf başına ~0.27 m (48 px x 0.01); 5.2 m'ye sığdır
		var lines: int = 1
		var longest: int = nm.length()
		if nm.length() > 20:
			# uzun ad: ortaya en yakın boşluktan iki satıra böl
			var mid: int = nm.length() / 2
			var cut: int = -1
			for off in mid:
				if mid + off < nm.length() and nm[mid + off] == " ":
					cut = mid + off
					break
				if mid - off >= 0 and nm[mid - off] == " ":
					cut = mid - off
					break
			if cut > 0:
				var a1: String = nm.substr(0, cut)
				var a2: String = nm.substr(cut + 1)
				nm = a1 + "\n" + a2
				lines = 2
				longest = maxi(a1.length(), a2.length())
		var stand: bool = pl.size() > 2 and bool(pl[2])
		var max_w: float = 1.8 if stand else 4.8          # ayaklı tabela dar
		var raw_w: float = float(maxi(longest, 3)) * 0.27
		var sc: float = minf(1.0, max_w / raw_w)
		l.pixel_size = 0.01 * sc
		l.text = nm
		var w: float = minf(max_w + 0.6, raw_w * sc + 0.6)
		var bh: float = 0.75 if lines == 1 else 0.75 + 0.48 * sc
		mi.scale = Vector3(w, bh, 0.14)
		mi.material_override = _mat(String(v2.get("c", "")))
		var l2: Label3D = slot[3]
		l2.visible = stand
		if stand:
			l2.pixel_size = l.pixel_size
			l2.text = nm
		var legs: Array = slot[4]
		for li in legs.size():
			var leg: MeshInstance3D = legs[li]
			leg.visible = stand
			leg.position = Vector3((w * 0.5 - 0.12) * (-1.0 if li == 0 else 1.0), -STAND_Y * 0.5, 0.0)
		root.position = p + Vector3(0.0, KD.facade_y(p.x, p.z), 0.0)   # v60: cephe tabanıyla birlikte
		root.rotation = Vector3(0.0, float(pl[1]), 0.0)
		root.visible = true
		root.set_meta("vc", String(v2.get("c", "")))     # v317 tabela_saat3d: kategoriye göre gece kapanışı
		root.set_meta("vn", String(v2.get("n", "")))
		root.set_meta("vid", int(v2.get("id", 0)))
	for j in range(k, _slots.size()):
		var r: Node3D = _slots[j][0]
		r.visible = false

extends Node3D
# v75 U3i: Mısır Çarşısı içi (kapalı çarşı koridoru).
#  * eminonu3d.gd'nin bulduğu L biçimli çarşı tabanından (bz_tiles) iç koridor çıkarılır: 8 komşusu da çarşı
#    olan "iç" karolar koridor bandıdır; bandın dış kenarlarından SHOP_D kadar içeri çekilen dikdörtgenler
#    yürünür alandır (5 m koridor), aradaki şeritler iki yanda dükkândır.
#  * Taç kapıdan (bz_gate_t/bz_gate_o) koridora bir geçit açılır. Dışarıda kapının önünde E → içeri girilir,
#    içeride kapıya yakınken E → dışarı çıkılır. İçerideyken: main._fits yerine fits(), oyuncu yüksekliği
#    floor_y (world3d _update_player), kamera koridorun içinde (world3d _update_camera → cam_fix), dış kütle gizli.
#  * Dükkânlar: tezgâhta baharat tepeleri, arka rafta kavanozlar, tavandan sarkan kurutulmuş biber/patlıcan
#    dizileri, renkli mozaik lambalar, tabelalı alınlık, tezgâh arkasında esnaf. Kademeli tonoz tavan,
#    kırmızı-krem kemer bantları, gündüz tepe pencerelerinden ışık, gece sıcak lambalar.
#  * v76 U3k: koridorda gezinen kalabalık (people.gdshader yaya modelleri: teyze, amca, genç, turist), karodan
#    komşu karoya ortak kenar üzerinden yürür (her bacak tek dikdörtgen içinde kalır, duvara girmez), dükkân
#    önlerinde durup bakar; tezgâh arkalarında beyaz önlüklü esnaf modeli. Yalnız içerideyken güncellenir.
#  * v77 U3l: L dönüşündeki köşe nişinde çay ocağı (semaver, ince belli bardaklar, tabureler, çaycı); E ile çay.
#  * Dükkân önünde E: tadım (günde bir, bedava), alışveriş, fiyat etiketi denetimi (zabıta işi, Game.stat "uyari").
# KAPATMA: ENABLED = false → çarşıya girilmez, dış bina eskisi gibi (eminonu3d).

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0                       # 8 px = 1 m
const SHOP_D: float = 3.5                   # dükkân derinliği (koridor kenarından arka duvara)
const WALL_H: float = 5.2
const DOOR_H: float = 3.6
const NB: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const KINDS: Array = [
	["Baharatçı Hilmi", "Pulbiberci Nazif", "Sumakçı Bedri", "Baharat Dünyası Sefa", "Kekikçi Ayten", "Tarçın Sarayı"],
	["Lokumcu Nazım Efendi", "Lokum Ali", "Cevizli Sucuk Necdet", "Gül Lokumu Fikret"],
	["Kuruyemiş Rıza", "Kayısıcı Malatyalı Eşref", "Leblebici Hayri", "Fıstıkçı Gaziantepli Mahmut"],
	["Kahveci Kâzım", "Ihlamurcu Feyza", "Çaycı Kadir", "Kurutulmuş Çiçekler Nurten"],
	["Lambacı Orhan", "Hediyelik Nazarlık Celal", "Peştemalci Gülsüm", "Sabuncu Remzi"]]
const CALLS: Array = [
	["Gel abi, tadına bak, almasan da olur!", "Bunu yemeğe atan bir daha başka baharat sormaz!", "Abla bu sumak değil, mutluluk!"],
	["Sıcak lokum, yeni kesildi!", "Bir tane al, ikincisi için geri geleceksin!", "Fıstıklı mı cevizli mi, ikisi de mi?"],
	["Kayısı Malatya'dan dün geldi, kendisi söyledi!", "Leblebi sıcak, bilet istemez!", "Bir avuç dene, bir kilo götür!"],
	["Taze çekilmiş kahve, kokusu bedava!", "Ihlamur var, gece uykusu garantili!", "Çay ister misin abi, bizden!"],
	["Lambayı yak bak, evin saray olur!", "Nazarlık al, zabıtaya nazar değmesin!", "Peştemal hamamda da olur, plajda da!"]]
const BUY: Array = [
	["Karışık baharat paketi", 90, 1],
	["Yarım kilo lokum (çifte kavrulmuş)", 160, 8],
	["Kuru kayısı + leblebi karışık", 120, 6],
	["Taze çekilmiş kahve (100 g)", 110, 4],
	["Nazarlıklı anahtarlık", 60, 0]]
const PT = preload("res://world3d/people_types.gd")
const CROWD: int = 26
const CROWD_VARS: Array = [2, 3, 4, 5, 2, 5, 0, 3, 4]   # teyze, amca, genç, turist, hödük
const SELLER_VAR: int = 7
const SPICE: Array = [Color(0.78, 0.18, 0.08), Color(0.9, 0.68, 0.1), Color(0.5, 0.12, 0.14), Color(0.35, 0.5, 0.16),
	Color(0.55, 0.32, 0.14), Color(0.86, 0.42, 0.12), Color(0.95, 0.92, 0.82), Color(0.3, 0.22, 0.12)]

var _wd = null
var _ver: int = -1
var _root: Node3D = null
var _mat: StandardMaterial3D
var _glow_mat: StandardMaterial3D
var _sky_mat: StandardMaterial3D
var inside: bool = false
var floor_y: float = 0.0
var _ok: bool = false
var _rects: Array = []                      # yürünür Rect2 (metre, x-z)
var _shops: Array = []                      # {"p": Vector2 (m, koridorda tezgâh önü), "n": String, "k": int}
var _gate_edge: Vector2 = Vector2.ZERO      # kapı ağzı (m)
var _gate_out: Vector2 = Vector2.ZERO       # dışa birim yön
var _call_t: float = 4.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _pmat: ShaderMaterial
var _trect: Dictionary = {}                 # Vector2i iç karo → yürünür Rect2
var _adj: Dictionary = {}                   # Vector2i → [[komşu karo, ortak kenar a, b], ...]
var _walkers: Array = []                    # {"p", "t", "prev", "way", "pause", "spd", "dir", "v", "slot", "sd"}
var _sellers: Array = []                    # [Vector3, yaw]
var _ppl: Dictionary = {}                   # tip → MultiMesh
var _ym = null                              # v145 F1b-2j: yakındaki çarşı kalabalığı + esnaf iskeletli modelle (yaya_model3d)
var _seller0: int = 0                       # esnaf MultiMesh'inde ilk esnaf sırası
const MODEL_ACIK: bool = true               # v145 KAPATMA: false → çarşı içi eskisi gibi yalnız kutu gövdeler
var _blocks: Array = []                     # yürünmez Rect2 (metre): çay ocağı tezgâhı


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.9
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glow_mat = StandardMaterial3D.new()
	_glow_mat.vertex_color_use_as_albedo = true
	_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_sky_mat = StandardMaterial3D.new()
	_sky_mat.albedo_color = Color(0.85, 0.9, 1.0)
	_sky_mat.emission_enabled = true
	_sky_mat.emission = Color(0.85, 0.92, 1.0)
	_sky_mat.emission_energy_multiplier = 1.2
	_pmat = ShaderMaterial.new()
	_pmat.shader = preload("res://world3d/people.gdshader")


func _lb(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col: Color) -> void:
	VM.box(st, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), col)


# Yerel çerçevede kutu: kenar çizgisi boyunca u, içeri (koridordan duvara) w; o = dışa (duvara) yön.
func _fb(st: SurfaceTool, base: Vector2, ax: Vector2, o: Vector2, u0: float, u1: float, w0: float, w1: float, y0: float, y1: float, col: Color) -> void:
	var a: Vector2 = base + ax * u0 + o * w0
	var b: Vector2 = base + ax * u1 + o * w1
	_lb(st, minf(a.x, b.x), y0, minf(a.y, b.y), maxf(a.x, b.x), y1, maxf(a.y, b.y), col)


func _process(delta: float) -> void:
	if _wd == null or _wd.main == null or _wd.eminonu == null:
		return
	var em = _wd.eminonu
	if int(em.bz_ver) != _ver:
		_ver = int(em.bz_ver)
		_build(em)
	if not _ok:
		if inside:
			_set_inside(false)
		return
	var m = _wd.main
	var pm: Vector2 = m.player.position / PX
	if inside:
		if bool(m.car.driving) or not _in_rects(pm, 2.0):
			_set_inside(false)               # haritadan ışınlanma, araca binme vb.
	elif not bool(m.car.driving) and _in_rects(pm, -0.2):
		_set_inside(true)                    # kayıttan çarşının içinde yüklendi
	if inside:
		_sky_mat.emission_energy_multiplier = 1.4 * (1.0 - float(_wd.night_k)) + 0.05
		_step_walkers(delta)
		_call_t -= delta
		if _call_t <= 0.0:
			_call_t = _rng.randf_range(5.0, 9.0)
			_shop_call(pm)


func _set_inside(v: bool) -> void:
	inside = v
	if _root != null:
		_root.visible = v
	if not v and _ym != null:
		_ym.hepsini_birak()
	var em = _wd.eminonu
	if em != null and em.bz_node != null and is_instance_valid(em.bz_node):
		em.bz_node.visible = not v
	_wd._cam_snap = true


func _in_rects(pm: Vector2, grow: float) -> bool:
	for r in _rects:
		if (r as Rect2).grow(grow).has_point(pm):
			return true
	return false


# main._fits yerine (içerideyken): ayak karesinin dört köşesi yürünür dikdörtgenlerin birleşiminde olmalı.
func fits(p: Vector2) -> bool:
	var pm: Vector2 = p / PX
	for o in [Vector2(-0.3, -0.3), Vector2(0.3, -0.3), Vector2(-0.3, 0.3), Vector2(0.3, 0.3)]:
		if not _in_rects(pm + (o as Vector2), 0.0):
			return false
		for bk in _blocks:
			if (bk as Rect2).has_point(pm + (o as Vector2)):
				return false
	return true


# Kamera: hedeften en fazla 3.2 m geride, koridorun (dükkânlara 0.8 m taşarak) içinde ve tonozun altında.
func cam_fix(want: Vector3, target: Vector3) -> Vector3:
	var d: Vector3 = want - target
	if d.length() > 3.2:
		d = d.normalized() * 3.2
	var best: Vector3 = target
	for i in range(10, 0, -1):
		var q: Vector3 = target + d * (float(i) / 10.0)
		if _in_rects(Vector2(q.x, q.z), 0.8):
			best = q
			break
	best.y = clampf(best.y, floor_y + 0.8, floor_y + WALL_H + 0.6)
	return best


# ---------- kurulum ----------
func _build(em) -> void:
	if _root != null:
		_root.queue_free()
		_root = null
	_rects.clear()
	_shops.clear()
	if _ym != null:
		_ym.hepsini_birak()
	_walkers.clear()
	_sellers.clear()
	_ppl.clear()
	_adj.clear()
	_blocks.clear()
	_trect = {}
	_ok = false
	inside = false
	var tiles: Dictionary = em.bz_tiles
	if tiles.is_empty():
		return
	var inner: Dictionary = {}
	for k in tiles.keys():
		var t: Vector2i = k
		var all8: bool = true
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				if not tiles.has(t + Vector2i(dx, dy)):
					all8 = false
		if all8:
			inner[t] = true
	if inner.is_empty():
		return
	floor_y = -999.0
	for k2 in inner.keys():
		var t2: Vector2i = k2
		floor_y = maxf(floor_y, TR.at(float(t2.x) * 6.0 + 3.0, float(t2.y) * 6.0 + 3.0))
	floor_y += 0.06
	# yürünür dikdörtgenler (karo başına, dış kenarlardan SHOP_D içeri)
	var trect: Dictionary = {}
	for k3 in inner.keys():
		var t3: Vector2i = k3
		var x0: float = float(t3.x) * 6.0
		var z0: float = float(t3.y) * 6.0
		var w: float = 0.0 if inner.has(t3 + Vector2i(-1, 0)) else SHOP_D
		var e: float = 0.0 if inner.has(t3 + Vector2i(1, 0)) else SHOP_D
		var n: float = 0.0 if inner.has(t3 + Vector2i(0, -1)) else SHOP_D
		var s: float = 0.0 if inner.has(t3 + Vector2i(0, 1)) else SHOP_D
		var r: Rect2 = Rect2(x0 + w, z0 + n, 6.0 - w - e, 6.0 - n - s)
		if r.size.x < 1.5 or r.size.y < 1.5:
			continue
		_rects.append(r)
		trect[t3] = r
	if _rects.is_empty():
		return
	_trect = trect
	# komşuluk: ortak kenarı en az 1.4 m olan iç karolar
	for k9 in trect.keys():
		var ta: Vector2i = k9
		var ra: Rect2 = trect[ta]
		var lst: Array = []
		for o9 in NB:
			var tb: Vector2i = ta + (o9 as Vector2i)
			if not trect.has(tb):
				continue
			var rb: Rect2 = trect[tb]
			var ea: Vector2 = Vector2.ZERO
			var eb: Vector2 = Vector2.ZERO
			if (o9 as Vector2i).x != 0:
				var ex: float = ra.end.x if (o9 as Vector2i).x > 0 else ra.position.x
				var z0e: float = maxf(ra.position.y, rb.position.y) + 0.6
				var z1e: float = minf(ra.end.y, rb.end.y) - 0.6
				if z1e - z0e < 0.2:
					continue
				ea = Vector2(ex, z0e)
				eb = Vector2(ex, z1e)
			else:
				var ez: float = ra.end.y if (o9 as Vector2i).y > 0 else ra.position.y
				var x0e: float = maxf(ra.position.x, rb.position.x) + 0.6
				var x1e: float = minf(ra.end.x, rb.end.x) - 0.6
				if x1e - x0e < 0.2:
					continue
				ea = Vector2(x0e, ez)
				eb = Vector2(x1e, ez)
			lst.append([tb, ea, eb])
		_adj[ta] = lst
	# kapı geçidi: taç kapı ağzından içeri, koridora değene kadar
	var gt: Vector2i = em.bz_gate_t
	var go: Vector2i = em.bz_gate_o
	_gate_out = Vector2(go)
	_gate_edge = (Vector2(gt) + Vector2(0.5, 0.5) + _gate_out * 0.5) * 6.0
	var reach: float = -1.0
	var sx: float = 0.5
	while sx <= 16.0:
		if _in_rects(_gate_edge - _gate_out * sx, -0.1):
			reach = sx + 0.6
			break
		sx += 0.5
	if reach < 0.0:
		_rects.clear()
		return
	var pa: Vector2 = _gate_edge + Vector2(-_gate_out.y, _gate_out.x) * 1.5
	var pb: Vector2 = _gate_edge - _gate_out * reach - Vector2(-_gate_out.y, _gate_out.x) * 1.5
	var pass_r: Rect2 = Rect2(Vector2(minf(pa.x, pb.x), minf(pa.y, pb.y)), (pa - pb).abs())
	_rects.append(pass_r)
	_root = Node3D.new()
	_root.name = "CarsiIci"
	_root.visible = false
	add_child(_root)
	_rng.seed = 7575
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gl: SurfaceTool = SurfaceTool.new()
	gl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sk: SurfaceTool = SurfaceTool.new()
	sk.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fy: float = floor_y
	var cream: Color = Color(0.9, 0.85, 0.74)
	var stone: Color = Color(0.74, 0.67, 0.55)
	var red: Color = Color(0.62, 0.2, 0.15)
	var lights: Array = []
	var name_i: Array = [0, 0, 0, 0, 0]
	var shop_n: int = 0
	for k4 in trect.keys():
		var t4: Vector2i = k4
		var r4: Rect2 = trect[t4]
		var x0b: float = float(t4.x) * 6.0
		var z0b: float = float(t4.y) * 6.0
		# zemin: büyük taş döşeme, iki tonlu dama
		var fc: Color = Color(0.62, 0.58, 0.52) if (t4.x + t4.y) % 2 == 0 else Color(0.56, 0.52, 0.47)
		_lb(st, x0b, fy - 0.4, z0b, x0b + 6.0, fy, z0b + 6.0, fc)
		_lb(st, r4.position.x + 0.3, fy, r4.position.y + 0.3, r4.end.x - 0.3, fy + 0.01, r4.end.y - 0.3, fc.darkened(0.12))
		# tonoz: koridor kenarlarından (kısaltılan kenarlar) kademeli içe yükselen halkalar, tepede düz tavan + pencere
		var ins: Array = [0.0, 0.55, 1.0, 1.35]
		var hs: Array = [WALL_H, WALL_H + 0.6, WALL_H + 1.05, WALL_H + 1.35]
		var cut: Dictionary = {}
		for o5 in NB:
			var od: Vector2i = o5
			cut[od] = not inner.has(t4 + od)
		var top: Rect2 = r4
		for o6 in NB:
			var od2: Vector2i = o6
			if not bool(cut[od2]):
				continue
			var ov: Vector2 = Vector2(od2)
			var ax: Vector2 = Vector2(absf(ov.y), absf(ov.x))
			var edge_c: Vector2 = r4.get_center() + Vector2(ov.x * r4.size.x, ov.y * r4.size.y) * 0.5
			var half: float = (r4.size.x if ax.x > 0.5 else r4.size.y) * 0.5
			var base: Vector2 = edge_c - ax * half
			var slen: float = half * 2.0
			for li in 3:
				# ring li: içe doğru ins[li]..ins[li+1], yükseklik hs[li]; yükselti ins[li+1]'de hs[li]..hs[li+1]
				var a0: float = -float(ins[li + 1])
				var a1: float = -float(ins[li])
				_fb(st, base, ax, ov, 0.0, slen, a0, a1, float(hs[li]) + fy, float(hs[li]) + fy + 0.12, cream)
				_fb(st, base, ax, ov, 0.0, slen, a0 - 0.08, a0, float(hs[li]) + fy, float(hs[li + 1]) + fy + 0.12, cream.darkened(0.08))
			# alınlık: koridor kenarında kapı/dükkân ağzının üstü (3.3 m'den tonoza)
			_fb(st, base, ax, ov, 0.0, slen, 0.0, 0.25, fy + 3.3, fy + WALL_H + 0.12, cream)
			_fb(st, base, ax, ov, 0.0, slen, -0.04, 0.0, fy + 3.3, fy + 3.5, red)
		var tl: float = float(ins[3])
		var tx0: float = top.position.x + (tl if bool(cut[Vector2i(-1, 0)]) else 0.0)
		var tx1: float = top.end.x - (tl if bool(cut[Vector2i(1, 0)]) else 0.0)
		var tz0: float = top.position.y + (tl if bool(cut[Vector2i(0, -1)]) else 0.0)
		var tz1: float = top.end.y - (tl if bool(cut[Vector2i(0, 1)]) else 0.0)
		_lb(st, tx0 - 0.05, fy + WALL_H + 1.35, tz0 - 0.05, tx1 + 0.05, fy + WALL_H + 1.5, tz1 + 0.05, cream)
		# tepe penceresi (gündüz ışık)
		var tc: Vector2 = Vector2((tx0 + tx1) * 0.5, (tz0 + tz1) * 0.5)
		_lb(sk, tc.x - 0.45, fy + WALL_H + 1.33, tc.y - 0.45, tc.x + 0.45, fy + WALL_H + 1.34, tc.y + 0.45, Color.WHITE)
		# kemer bandı: + yönlerdeki iç komşuyla sınırda, kırmızı-krem taşlı (çift çizmemek için yalnız +x/+z)
		for o7 in [Vector2i(1, 0), Vector2i(0, 1)]:
			var od3: Vector2i = o7
			if not inner.has(t4 + od3) or not trect.has(t4 + od3):
				continue
			if od3.x == 1:
				var bx: float = r4.end.x
				var segs: int = 6
				for sgi in segs:
					var za: float = tz0 + (tz1 - tz0) * float(sgi) / float(segs)
					var zb: float = tz0 + (tz1 - tz0) * float(sgi + 1) / float(segs)
					_lb(st, bx - 0.3, fy + WALL_H + 1.1, za, bx + 0.3, fy + WALL_H + 1.36, zb, red if sgi % 2 == 0 else cream)
			else:
				var bz: float = r4.end.y
				var segs2: int = 6
				for sgj in segs2:
					var xa: float = tx0 + (tx1 - tx0) * float(sgj) / float(segs2)
					var xb: float = tx0 + (tx1 - tx0) * float(sgj + 1) / float(segs2)
					_lb(st, xa, fy + WALL_H + 1.1, bz - 0.3, xb, fy + WALL_H + 1.36, bz + 0.3, red if sgj % 2 == 0 else cream)
		# ışık: her iki karoda bir sıcak lamba
		if (t4.x + t4.y) % 2 == 0 and lights.size() < 14:
			lights.append(Vector3(r4.get_center().x, fy + 3.6, r4.get_center().y))
		# dükkân şeritleri
		for o8 in NB:
			var od4: Vector2i = o8
			if not bool(cut[od4]):
				continue
			var ov4: Vector2 = Vector2(od4)
			var ax4: Vector2 = Vector2(absf(ov4.y), absf(ov4.x))
			var ec4: Vector2 = r4.get_center() + Vector2(ov4.x * r4.size.x, ov4.y * r4.size.y) * 0.5
			var half4: float = (r4.size.x if ax4.x > 0.5 else r4.size.y) * 0.5
			var base4: Vector2 = ec4 - ax4 * half4
			var len4: float = half4 * 2.0
			# şerit tavanı ve arka duvar
			_fb(st, base4, ax4, ov4, 0.0, len4, 0.0, SHOP_D + 0.3, fy + WALL_H, fy + WALL_H + 0.15, cream)
			# geçit bu şeritten geçiyorsa: iki yanına dolu ayak, üstüne alınlık
			var strip: Rect2 = Rect2(base4 + ov4 * 0.0, Vector2.ZERO).expand(base4 + ax4 * len4 + ov4 * SHOP_D)
			if strip.grow(-0.05).intersects(pass_r):
				var pu0: float = (pass_r.position - base4).dot(ax4)
				var pu1: float = (pass_r.end - base4).dot(ax4)
				var pl: float = minf(pu0, pu1)
				var ph: float = maxf(pu0, pu1)
				if pl > 0.05:
					_fb(st, base4, ax4, ov4, 0.0, pl, 0.0, SHOP_D + 0.3, fy, fy + WALL_H + 1.5, stone)
				if ph < len4 - 0.05:
					_fb(st, base4, ax4, ov4, ph, len4, 0.0, SHOP_D + 0.3, fy, fy + WALL_H + 1.5, stone)
				continue
			_fb(st, base4, ax4, ov4, 0.0, len4, SHOP_D, SHOP_D + 0.3, fy, fy + WALL_H + 1.5, cream)
			_fb(st, base4, ax4, ov4, 0.0, len4, SHOP_D - 0.03, SHOP_D, fy, fy + 1.1, Color(0.42, 0.26, 0.15))
			var nsh: int = 2 if len4 >= 5.0 else (1 if len4 >= 2.0 else 0)
			if nsh == 0:
				_fb(st, base4, ax4, ov4, 0.0, len4, 0.0, SHOP_D, fy, fy + WALL_H, stone)
				continue
			for si in nsh:
				var u0: float = len4 * float(si) / float(nsh)
				var u1: float = len4 * float(si + 1) / float(nsh)
				var kind: int = (t4.x * 7 + t4.y * 3 + si + shop_n) % 5
				if kind == 4 and shop_n % 3 != 0:
					kind = 0                        # baharatçı ağırlıklı
				var nm: String = String((KINDS[kind] as Array)[int(name_i[kind]) % (KINDS[kind] as Array).size()])
				name_i[kind] = int(name_i[kind]) + 1
				shop_n += 1
				_shop(st, gl, base4, ax4, ov4, u0, u1, kind, nm)
				var front: Vector2 = base4 + ax4 * ((u0 + u1) * 0.5) - ov4 * 0.7
				_shops.append({"p": front, "n": nm, "k": kind})
	# geçit: zemin, yan duvarlar, tavan
	_lb(st, pass_r.position.x, fy - 0.4, pass_r.position.y, pass_r.end.x, fy, pass_r.end.y, Color(0.6, 0.56, 0.5))
	var side: Vector2 = Vector2(-_gate_out.y, _gate_out.x)
	for sg in [-1.0, 1.0]:
		var c0: Vector2 = _gate_edge + side * 1.5 * float(sg)
		var c1: Vector2 = c0 - _gate_out * reach + side * 0.3 * float(sg)
		_lb(st, minf(c0.x, c1.x), fy, minf(c0.y, c1.y), maxf(c0.x, c1.x), fy + DOOR_H + 0.4, maxf(c0.y, c1.y), stone)
	var q0: Vector2 = _gate_edge + side * 1.8
	var q1: Vector2 = _gate_edge - _gate_out * reach - side * 1.8
	_lb(st, minf(q0.x, q1.x), fy + DOOR_H, minf(q0.y, q1.y), maxf(q0.x, q1.x), fy + DOOR_H + 0.4, maxf(q0.y, q1.y), cream)
	# kapı içi tabela
	var lbl: Label3D = Label3D.new()
	lbl.text = "MISIR ÇARŞISI · ÇIKIŞ"
	lbl.font = FONT
	lbl.font_size = 64
	lbl.pixel_size = 0.006
	lbl.modulate = Color(0.95, 0.85, 0.5)
	var lp: Vector2 = _gate_edge - _gate_out * (reach - 0.25)
	lbl.position = Vector3(lp.x, fy + DOOR_H + 0.25, lp.y)
	lbl.rotation.y = atan2(-_gate_out.x, -_gate_out.y)
	_root.add_child(lbl)
	_tea_nooks(st, gl, inner, trect, lights)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	_root.add_child(mi)
	var mg: MeshInstance3D = MeshInstance3D.new()
	mg.mesh = gl.commit()
	mg.material_override = _glow_mat
	mg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mg)
	var ms: MeshInstance3D = MeshInstance3D.new()
	ms.mesh = sk.commit()
	ms.material_override = _sky_mat
	ms.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(ms)
	_make_crowd()
	for lp3 in lights:
		var ol: OmniLight3D = OmniLight3D.new()
		ol.position = lp3
		ol.omni_range = 8.0
		ol.light_energy = 1.3
		ol.light_color = Color(1.0, 0.78, 0.5)
		ol.shadow_enabled = false
		_root.add_child(ol)
	_ok = true


# Bir dükkân: u0..u1 kenar boyunca, 0..SHOP_D içeri (ov yönü duvara).
func _shop(st: SurfaceTool, gl: SurfaceTool, base: Vector2, ax: Vector2, ov: Vector2, u0: float, u1: float, kind: int, nm: String) -> void:
	var fy: float = floor_y
	var wood: Color = Color(0.45, 0.28, 0.15)
	var stone: Color = Color(0.74, 0.67, 0.55)
	# bölme duvarları
	_fb(st, base, ax, ov, u0, u0 + 0.18, 0.0, SHOP_D, fy, fy + WALL_H + 1.5, stone)
	_fb(st, base, ax, ov, u1 - 0.18, u1, 0.0, SHOP_D, fy, fy + WALL_H + 1.5, stone)
	# tezgâh
	var ua: float = u0 + 0.35
	var ub: float = u1 - 0.35
	_fb(st, base, ax, ov, ua, ub, 0.15, 0.85, fy, fy + 0.9, wood)
	_fb(st, base, ax, ov, ua - 0.05, ub + 0.05, 0.1, 0.9, fy + 0.9, fy + 0.96, wood.lightened(0.2))
	# tezgâh üstü: türüne göre mal
	var n: int = maxi(2, int((ub - ua) / 0.6))
	for i in n:
		var c: float = ua + (ub - ua) * (float(i) + 0.5) / float(n)
		var col: Color = SPICE[(i * 3 + kind * 5 + int(u0 * 7.0)) % SPICE.size()]
		match kind:
			0:
				# baharat tepeleri: kademeli koni
				for lv in 3:
					var rr: float = 0.24 - float(lv) * 0.07
					_fb(st, base, ax, ov, c - rr, c + rr, 0.5 - rr, 0.5 + rr, fy + 0.96 + float(lv) * 0.08, fy + 1.04 + float(lv) * 0.08, col)
			1:
				# lokum tepsileri: pembe-beyaz-yeşil küpler
				var lc: Array = [Color(0.95, 0.6, 0.7), Color(0.97, 0.95, 0.9), Color(0.5, 0.75, 0.35), Color(0.95, 0.85, 0.55)]
				_fb(st, base, ax, ov, c - 0.26, c + 0.26, 0.24, 0.76, fy + 0.96, fy + 1.0, Color(0.75, 0.72, 0.68))
				_fb(st, base, ax, ov, c - 0.22, c + 0.22, 0.28, 0.72, fy + 1.0, fy + 1.1, lc[i % lc.size()])
			2:
				# kuruyemiş sepetleri
				_fb(st, base, ax, ov, c - 0.24, c + 0.24, 0.26, 0.74, fy + 0.96, fy + 1.16, Color(0.6, 0.45, 0.25))
				_fb(st, base, ax, ov, c - 0.2, c + 0.2, 0.3, 0.7, fy + 1.16, fy + 1.22, [Color(0.95, 0.6, 0.2), Color(0.85, 0.75, 0.5), Color(0.5, 0.6, 0.25)][i % 3])
			3:
				# kahve/çay kavanozları
				_fb(st, base, ax, ov, c - 0.12, c + 0.12, 0.4, 0.64, fy + 0.96, fy + 1.3, Color(0.75, 0.82, 0.8))
				_fb(st, base, ax, ov, c - 0.1, c + 0.1, 0.42, 0.62, fy + 0.98, fy + 1.15, [Color(0.3, 0.18, 0.1), Color(0.55, 0.65, 0.25), Color(0.8, 0.4, 0.5)][i % 3])
			_:
				# hediyelik: nazarlık ve sabun
				_fb(st, base, ax, ov, c - 0.15, c + 0.15, 0.4, 0.6, fy + 0.96, fy + 1.1, [Color(0.1, 0.3, 0.8), Color(0.9, 0.85, 0.6), Color(0.6, 0.2, 0.5)][i % 3])
	# arka raflar: üç kat, kavanoz/paket sırası
	for sh in 3:
		var y: float = fy + 1.2 + float(sh) * 0.62
		_fb(st, base, ax, ov, u0 + 0.2, u1 - 0.2, SHOP_D - 0.45, SHOP_D, y, y + 0.05, wood)
		var m: int = int((u1 - u0 - 0.4) / 0.28)
		for j in m:
			var cu: float = u0 + 0.34 + float(j) * 0.28
			var jc: Color = SPICE[(j * 5 + sh * 3 + kind) % SPICE.size()]
			_fb(st, base, ax, ov, cu - 0.09, cu + 0.09, SHOP_D - 0.38, SHOP_D - 0.12, y + 0.05, y + 0.32, jc.lightened(0.1))
	# tavandan sarkan kurutulmuş biber/patlıcan dizileri (baharatçı ve kuruyemişçide)
	if kind == 0 or kind == 2:
		var hn: int = int((u1 - u0) / 0.45)
		for hj in hn:
			var hu: float = u0 + 0.3 + float(hj) * 0.45
			var hc: Color = Color(0.7, 0.1, 0.06) if hj % 3 != 1 else Color(0.32, 0.1, 0.26)
			var hl: float = 0.9 + float((hj * 7) % 3) * 0.25
			_fb(st, base, ax, ov, hu - 0.05, hu + 0.05, 0.45, 0.55, fy + 3.3 - hl, fy + 3.3, hc)
	# esnaf: tezgâhın arkasında
	var ec: float = (u0 + u1) * 0.5 + (0.4 if kind % 2 == 0 else -0.4)
	var sp2: Vector2 = base + ax * ec + ov * 1.35
	_sellers.append([Vector3(sp2.x, fy, sp2.y), atan2(ov.x, ov.y)])
	# mozaik lambalar (parlak, gölgesiz): lambacıda çok, diğerlerinde iki
	var ln: int = 7 if kind == 4 else 2
	var lc2: Array = [Color(1.0, 0.45, 0.2), Color(0.3, 0.6, 1.0), Color(1.0, 0.85, 0.3), Color(0.9, 0.3, 0.6), Color(0.4, 0.9, 0.5)]
	for lj in ln:
		var lu: float = u0 + 0.4 + (u1 - u0 - 0.8) * (float(lj) + 0.5) / float(ln)
		var lh: float = 2.6 - float(lj % 3) * 0.25
		_fb(gl, base, ax, ov, lu - 0.13, lu + 0.13, 0.9 + float(lj % 2) * 0.5, 1.16 + float(lj % 2) * 0.5, fy + lh, fy + lh + 0.3, lc2[(lj + kind) % lc2.size()])
		_fb(st, base, ax, ov, lu - 0.01, lu + 0.01, 1.02 + float(lj % 2) * 0.5, 1.04 + float(lj % 2) * 0.5, fy + lh + 0.3, fy + 3.3, Color(0.2, 0.18, 0.15))
	# tabela: alınlıkta yeşil levha + yaldızlı ad
	var mid: Vector2 = base + ax * ((u0 + u1) * 0.5)
	var bw: float = minf(u1 - u0 - 0.3, 2.6)
	var bc: float = (u0 + u1) * 0.5
	_fb(st, base, ax, ov, bc - bw * 0.5, bc + bw * 0.5, -0.08, 0.0, fy + 3.6, fy + 4.15, Color(0.08, 0.28, 0.18))
	var lb: Label3D = Label3D.new()
	lb.text = nm
	lb.font = FONT
	lb.font_size = 48
	lb.pixel_size = 0.0045
	lb.width = bw / 0.0045
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.modulate = Color(0.98, 0.85, 0.45)
	lb.position = Vector3(mid.x - ov.x * 0.1, fy + 3.88, mid.y - ov.y * 0.1)
	lb.rotation.y = atan2(-ov.x, -ov.y)
	_root.add_child(lb)


# ---------- köşe nişi çay ocağı (v77 U3l) ----------
# Dört komşusu da iç karo olan (kesiksiz) karonun, köşegen komşusu iç olmayan çeyreği: iki dükkân şeridinin
# bölmeleri arasında kalan boş niş. Köşeye L tezgâh, semaver, bardaklar, çaycı; önüne iki tabure.
func _tea_nooks(st: SurfaceTool, gl: SurfaceTool, inner: Dictionary, trect: Dictionary, lights: Array) -> void:
	var fy: float = floor_y
	var wood: Color = Color(0.45, 0.28, 0.15)
	var brass: Color = Color(0.85, 0.65, 0.25)
	var n: int = 0
	for k in trect.keys():
		var t: Vector2i = k
		var full: bool = true
		for o in NB:
			if not inner.has(t + (o as Vector2i)):
				full = false
		if not full:
			continue
		for dg in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
			var dd: Vector2i = dg
			if inner.has(t + dd) or n >= 2:
				continue
			n += 1
			var d: Vector2 = Vector2(dd)
			var c: Vector2 = (Vector2(t) + Vector2(0.5, 0.5) + d * 0.5) * 6.0      # karo köşesi (nişin dip köşesi)
			var blk: Rect2 = Rect2(c, Vector2.ZERO).expand(c - d * 1.4)
			_blocks.append(blk)
			# L tezgâh: köşeden 0.8-1.4 m uzakta, iki kol
			var t0: Vector2 = c - d * 1.4
			var t1: Vector2 = c - Vector2(d.x * 0.8, d.y * 1.4)
			var t2: Vector2 = c - Vector2(d.x * 1.4, d.y * 0.8)
			var ra: Rect2 = Rect2(t0, Vector2.ZERO).expand(c - Vector2(d.x * 0.8, 0.0))
			var rb: Rect2 = Rect2(t0, Vector2.ZERO).expand(c - Vector2(0.0, d.y * 0.8))
			for rr in [ra, rb]:
				var r: Rect2 = rr
				_lb(st, r.position.x, fy, r.position.y, r.end.x, fy + 0.95, r.end.y, wood)
				_lb(st, r.position.x - 0.03, fy + 0.95, r.position.y - 0.03, r.end.x + 0.03, fy + 1.0, r.end.y + 0.03, Color(0.82, 0.8, 0.76))
			# semaver: üst üste daralan pirinç kutular + baca
			var sv: Vector2 = (t1 + t2) * 0.5
			var rs: Array = [0.2, 0.17, 0.12, 0.07, 0.04]
			for j in rs.size():
				var r2: float = float(rs[j])
				_lb(st, sv.x - r2, fy + 1.0 + float(j) * 0.12, sv.y - r2, sv.x + r2, fy + 1.12 + float(j) * 0.12, sv.y + r2, brass)
			# ince belli bardaklar (kırmızı çay) tezgâh boyunca
			for g in 5:
				var gp: Vector2 = t0.lerp(c - Vector2(d.x * 0.85, d.y * 1.1), float(g) / 4.0) if g < 3 else t0.lerp(c - Vector2(d.x * 1.1, d.y * 0.85), float(g - 2) / 3.0)
				_lb(st, gp.x - 0.035, fy + 1.0, gp.y - 0.035, gp.x + 0.035, fy + 1.11, gp.y + 0.035, Color(0.62, 0.12, 0.06))
				_lb(st, gp.x - 0.06, fy + 1.0, gp.y - 0.06, gp.x + 0.06, fy + 1.005, gp.y + 0.06, Color(0.9, 0.9, 0.92))
			# tabureler ve duvarda "ÇAY OCAĞI" levhası, tepede lamba
			for sg in [Vector2(-2.2, -1.2), Vector2(-1.2, -2.2)]:
				var sp: Vector2 = c + Vector2(d.x * (sg as Vector2).x, d.y * (sg as Vector2).y)
				_lb(st, sp.x - 0.18, fy, sp.y - 0.18, sp.x + 0.18, fy + 0.42, sp.y + 0.18, Color(0.2, 0.42, 0.75))
			var lp: Vector2 = c - d * 0.7
			_lb(gl, lp.x - 0.15, fy + 2.5, lp.y - 0.15, lp.x + 0.15, fy + 2.8, lp.y + 0.15, Color(1.0, 0.8, 0.45))
			lights.append(Vector3(lp.x, fy + 2.4, lp.y))
			var lbl: Label3D = Label3D.new()
			lbl.text = "ÇAY OCAĞI"
			lbl.font = FONT
			lbl.font_size = 48
			lbl.pixel_size = 0.005
			lbl.modulate = Color(0.98, 0.85, 0.45)
			lbl.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
			lbl.position = Vector3(lp.x, fy + 3.1, lp.y)
			_root.add_child(lbl)
			# çaycı: köşede, tezgâhın arkasında, nişe bakar
			var cp: Vector2 = c - d * 0.45
			_sellers.append([Vector3(cp.x, fy, cp.y), atan2(d.x, d.y)])
			_shops.append({"p": c - d * 2.1, "n": "Çay Ocağı Kadir Usta", "k": 5})


func _tea_menu() -> void:
	var m = _wd.main
	m.menu.open("Çay Ocağı Kadir Usta — Enerji: %d/100   Cüzdan: %s ₺" % [Game.energy, Game.fmt(Game.money)], [
		{"t": "İnce belli çay — 20 ₺ (enerji +4, 5 dk)", "cb": m._buy.bind("Tavşan kanı çay geldi. Esnaflar \"afiyet olsun zabıta bey\" dedi, sen de bir an çarşılı oldun", 20, 4, 5)},
		{"t": "Çay + simit — 45 ₺ (enerji +12, 10 dk)", "cb": m._buy.bind("Çayın yanına simit. Taburede oturdun, çarşının uğultusunu dinledin", 45, 12, 10)},
		{"t": "Esnafa çay ısmarla — 120 ₺ (tüm koridor sana dua eder)", "cb": _tea_treat}])


func _tea_treat() -> void:
	if Game.money < 120:
		Game.toast.emit("Kadir Usta: \"Cebin yetmiyor abi, niyetin yeter. Bir dahakine.\"")
		return
	Game.eat(120, 2)
	Game.toast.emit("Kadir Usta tepsiyi doldurup koridora çıktı: \"Zabıta beyden!\" Dükkânlardan \"Eksik olma!\" sesleri yükseldi.")


# ---------- kalabalık (v76 U3k) ----------
func _rand_in(r: Rect2) -> Vector2:
	var g: Rect2 = r.grow(-0.6)
	if g.size.x <= 0.0 or g.size.y <= 0.0:
		return r.get_center()
	for _i in 6:
		var q: Vector2 = Vector2(_rng.randf_range(g.position.x, g.end.x), _rng.randf_range(g.position.y, g.end.y))
		var ok: bool = true
		for bk in _blocks:
			if (bk as Rect2).grow(0.5).has_point(q):
				ok = false
		if ok:
			return q
	return r.get_center()


func _make_crowd() -> void:
	var keys: Array = _trect.keys()
	if keys.is_empty():
		return
	var counts: Dictionary = {}
	for i in CROWD:
		var v: int = int(CROWD_VARS[i % CROWD_VARS.size()])
		var t: Vector2i = keys[_rng.randi() % keys.size()]
		var slot: int = int(counts.get(v, 0))
		counts[v] = slot + 1
		_walkers.append({"p": _rand_in(_trect[t]), "t": t, "prev": t, "way": [], "pause": _rng.randf_range(0.0, 3.0),
			"spd": _rng.randf_range(0.7, 1.15), "dir": Vector2(0.0, 1.0), "v": v, "slot": slot, "sd": _rng.randi_range(0, 99999)})
	var seller0: int = int(counts.get(SELLER_VAR, 0))
	_seller0 = seller0
	counts[SELLER_VAR] = seller0 + _sellers.size()
	for vk in counts.keys():
		var v2: int = int(vk)
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = PT.build(v2)
		mm.instance_count = int(counts[vk])
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = _pmat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(mmi)
		_ppl[v2] = mm
	var smm: MultiMesh = _ppl[SELLER_VAR]
	for j in _sellers.size():
		var sd: int = _rng.randi_range(0, 99999)
		var sv: Array = _sellers[j]
		smm.set_instance_transform(seller0 + j, Transform3D(Basis(Vector3.UP, float(sv[1])), sv[0]))
		smm.set_instance_custom_data(seller0 + j, Color(float(sd % 10) / 255.0, float((sd / 10) % 6) / 255.0, float((sd / 60) % 20) / 255.0, float(sd % 100) / 200.0))
	for w in _walkers:
		_place(w, false)
	if MODEL_ACIK and _ym == null:
		_ym = preload("res://world3d/yaya_model3d.gd").new()
		add_child(_ym)


func _gizli() -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0))


func _place(w: Dictionary, walking: bool, wi: int = -1, me: Vector2 = Vector2(1e9, 1e9)) -> void:
	var mm: MultiMesh = _ppl[int(w["v"])]
	var p: Vector2 = w["p"]
	var d: Vector2 = w["dir"]
	var sd: int = int(w["sd"])
	if wi >= 0 and _ym != null:
		# v145: yakındaysa iskeletli model (yürürken "yuru", dükkâna bakarken "dur"); kutu gövde gizlenir
		var hv: Vector2 = d * float(w["spd"]) * PX if walking else Vector2.ZERO
		if _ym.ciz(wi, int(w["v"]), Vector3(p.x, floor_y, p.y), atan2(-d.x, -d.y), hv, p.distance_to(me)):
			mm.set_instance_transform(int(w["slot"]), _gizli())
			return
	var b: Basis = Basis(Vector3.UP, atan2(-d.x, -d.y))     # model -Z'ye bakar
	var sc: float = PT.scale_of(int(w["v"]))
	if sc != 1.0:
		b = b.scaled(Vector3(sc, sc, sc))
	mm.set_instance_transform(int(w["slot"]), Transform3D(b, Vector3(p.x, floor_y, p.y)))
	var th: int = (sd / 60) % 20
	if (int(w["v"]) == 2 or int(w["v"]) == 3) and sd % 5 != 0:
		th = 12 + th % 4                                     # teyze/amca: gri saç
	var a: float = float(sd % 100) / 200.0 + (0.5 if walking else 0.0)
	mm.set_instance_custom_data(int(w["slot"]), Color(float(sd % 10) / 255.0, float((sd / 10) % 6) / 255.0, float(th) / 255.0, a))


func _next_leg(w: Dictionary) -> void:
	var t: Vector2i = w["t"]
	var opts: Array = _adj.get(t, [])
	if opts.is_empty() or _rng.randf() < 0.15:
		w["way"] = [_rand_in(_trect[t])]       # aynı karoda başka dükkâna bak
		return
	var pick: Array = opts[_rng.randi() % opts.size()]
	if opts.size() > 1 and (pick[0] as Vector2i) == (w["prev"] as Vector2i) and _rng.randf() < 0.8:
		pick = opts[_rng.randi() % opts.size()]                # geri dönmeyi pek sevmez
	var nt: Vector2i = pick[0]
	var ea: Vector2 = pick[1]
	var eb: Vector2 = pick[2]
	w["way"] = [ea.lerp(eb, _rng.randf()), _rand_in(_trect[nt])]
	w["prev"] = t
	w["t"] = nt


func _step_walkers(delta: float) -> void:
	if _ym != null:
		_ym.basla(delta)
	var me: Vector2 = _wd.main.player.position / PX
	var wi: int = -1
	for w in _walkers:
		wi += 1
		var wd: Dictionary = w
		var walking: bool = false
		if float(wd["pause"]) > 0.0:
			wd["pause"] = float(wd["pause"]) - delta
			if float(wd["pause"]) <= 0.0:
				_next_leg(wd)
		else:
			var way: Array = wd["way"]
			if way.is_empty():
				_next_leg(wd)
				way = wd["way"]
			var p: Vector2 = wd["p"]
			var tg: Vector2 = way[0]
			var d: Vector2 = tg - p
			var stp: float = float(wd["spd"]) * delta
			if d.length() <= stp:
				wd["p"] = tg
				way.pop_front()
				if way.is_empty():
					wd["pause"] = _rng.randf_range(0.8, 5.0)
					# dükkâna dön, bak
					var sh: Dictionary = _near_shop_any(tg)
					if not sh.is_empty():
						var to: Vector2 = (sh["p"] as Vector2) - tg
						if to.length() > 0.05:
							wd["dir"] = to.normalized()
			else:
				wd["p"] = p + d.normalized() * stp
				wd["dir"] = d.normalized()
				walking = true
		_place(wd, walking, wi, me)
	_esnaf_ciz(me)
	if _ym != null:
		_ym.bitir()


# v145: tezgâh arkasındaki esnaf ve çaycı yakındaysa "sat" kipinde model (sıra 1000+j, yayalarla çakışmaz)
func _esnaf_ciz(me: Vector2) -> void:
	if _ym == null or not _ppl.has(SELLER_VAR):
		return
	var smm: MultiMesh = _ppl[SELLER_VAR]
	for j in _sellers.size():
		var sv: Array = _sellers[j]
		var sp: Vector3 = sv[0]
		var yaw: float = float(sv[1])
		var dist: float = Vector2(sp.x, sp.z).distance_to(me)
		if _ym.ciz(1000 + j, SELLER_VAR, sp, yaw, Vector2.ZERO, dist, "yuru", "sat"):
			smm.set_instance_transform(_seller0 + j, _gizli())
		else:
			smm.set_instance_transform(_seller0 + j, Transform3D(Basis(Vector3.UP, yaw), sp))


func _near_shop_any(p: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var bd: float = 4.0
	for s in _shops:
		var d: float = p.distance_to((s as Dictionary)["p"])
		if d < bd:
			bd = d
			best = s
	return best


# ---------- etkileşim ----------
func _near_gate(pm: Vector2, out_side: bool) -> bool:
	var p: Vector2 = _gate_edge + _gate_out * (2.2 if out_side else -1.2)
	return pm.distance_to(p) < (3.5 if out_side else 2.2)


func _near_shop(pm: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var bd: float = 1.8
	for s in _shops:
		var d: float = pm.distance_to((s as Dictionary)["p"])
		if d < bd:
			bd = d
			best = s
	return best


func key_e() -> bool:
	if not ENABLED or not _ok or _wd == null or _wd.main == null or bool(_wd.main.car.driving):
		return false
	var m = _wd.main
	var pm: Vector2 = m.player.position / PX
	if not inside:
		if _near_gate(pm, true):
			m.player.position = (_gate_edge - _gate_out * 1.2) * PX
			_set_inside(true)
			Game.toast.emit("Mısır Çarşısı'na girdin. Tarçın, kimyon ve taze kahve kokusu aynı anda çarptı; burnun hangisine yetişeceğini bilemedi.")
			return true
		return false
	if _near_gate(pm, false):
		m.player.position = (_gate_edge + _gate_out * 2.2) * PX
		_set_inside(false)
		Game.toast.emit("Çarşıdan çıktın. Üstün başın baharat kokuyor; güvercinler bunu yem sandı.")
		return true
	var sh: Dictionary = _near_shop(pm)
	if sh.is_empty():
		return false
	if int(sh["k"]) == 5:
		_tea_menu()
		return true
	_shop_menu(sh)
	return true


func _shop_menu(sh: Dictionary) -> void:
	var m = _wd.main
	var k: int = int(sh["k"])
	var nm: String = String(sh["n"])
	var b: Array = BUY[k]
	var opts: Array = []
	var tk: String = "carsi_tadim_%s_%d" % [nm, Game.day]
	if not Game.flags.has(tk):
		opts.append({"t": "Tadımlık iste (bedava, enerji +2)", "cb": _taste.bind(nm, tk)})
	opts.append({"t": "%s — %d ₺ (enerji %+d)" % [String(b[0]), int(b[1]), int(b[2])], "cb": m._buy.bind("%s aldın. %s poşete bir avuç da hediye attı" % [String(b[0]), nm], int(b[1]), int(b[2]), 5)})
	var dk: String = "carsi_denetim_%s_%d" % [nm, Game.day]
	if not Game.flags.has(dk):
		opts.append({"t": "Fiyat etiketi denetimi (zabıta)", "cb": _inspect.bind(nm, dk)})
	opts.append({"t": "Sohbet et", "cb": _chat.bind(k, nm)})
	m.menu.open("%s — Mısır Çarşısı   Cüzdan: %s ₺" % [nm, Game.fmt(Game.money)], opts)


func _taste(nm: String, key: String) -> void:
	Game.flags[key] = true
	Game.energy = mini(100, Game.energy + 2)
	Game.stats_changed.emit()
	var l: Array = ["%s kürdana bir parça uzattı: \"Ye ye, para sormuyoruz, gönül soruyoruz.\"",
		"%s avucuna bir tutam koydu: \"Kokla önce. Sonra hayatını düşün.\"",
		"%s: \"Tadım bedava, pişmanlık da bedava ama almazsan.\""]
	Game.toast.emit(String(l[randi() % l.size()]) % nm)


func _inspect(nm: String, key: String) -> void:
	Game.flags[key] = true
	Game.advance_minutes(5)
	if randf() < 0.55:
		Game.toast.emit("%s: Etiketler tam, kilo fiyatı yazılı, terazi damgalı. Esnaf gururla bıyığını düzeltti." % nm)
	else:
		Game.stat("uyari")
		var l: Array = ["%s: Safranın etiketi yok. Esnaf: \"Safran zaten pahalı abi, etiket koysam korkarlar.\" Sözlü uyarı verdin.",
			"%s: Etikette \"fiyat sorunuz\" yazıyor. Sordun, üç farklı cevap aldın. Sözlü uyarı verdin.",
			"%s: Kilo fiyatı 100 gramlık yazılmış. \"Hesap kolay olsun diye\" dedi. Sözlü uyarı verdin."]
		Game.toast.emit(String(l[randi() % l.size()]) % nm)


func _chat(k: int, nm: String) -> void:
	var l: Array = [
		["\"Bu çarşı 1660'tan beri burada abi. Ben 1998'den beri. Yani ikimiz de eskiyiz.\"", "\"Turist 'Viagra çayı' soruyor, ben de ıhlamur veriyorum. Kimse şikâyet etmedi.\""],
		["\"Lokumu bıçakla değil gönülle keseceksin. Bıçak da lazım tabii.\"", "\"Çifte kavrulmuşun sırrı sabır. Bir de şeker.\""],
		["\"Kayısı sarıysa kükürtlü, kahverengiyse gün kurusu. Sen kahverengini al.\"", "\"Leblebi sınavda iyi gelir derler. Ben sınava hiç girmedim, emin değilim.\""],
		["\"Kahve kırk yıl hatır, ıhlamur kırk dakika uyku.\"", "\"Çay demlenmeden konuşulmaz abi, otur.\""],
		["\"Bu lambalar el yapımı. Benim el. Akşam bak, çarşı yıldız gibi olur.\"", "\"Nazarlık iki tane al; biri sana, biri arabana.\""]]
	var a: Array = l[k % l.size()]
	Game.toast.emit("%s: %s" % [nm, String(a[randi() % a.size()])])


func _shop_call(pm: Vector2) -> void:
	var best: Dictionary = {}
	var bd: float = 9.0
	for s in _shops:
		var d: float = pm.distance_to((s as Dictionary)["p"])
		if d < bd and d > 1.0 and _rng.randf() < 0.6:
			bd = d
			best = s
	if best.is_empty():
		return
	if int(best["k"]) >= CALLS.size():
		return
	var cl: Array = CALLS[int(best["k"])]
	var p: Vector2 = best["p"]
	_wd.main.bubbles.say(p * PX + Vector2(0.0, 40.0), String(cl[_rng.randi() % cl.size()]))


func hud_prompt() -> Dictionary:
	if not ENABLED or not _ok or _wd == null or _wd.main == null or bool(_wd.main.car.driving):
		return {}
	var pm: Vector2 = _wd.main.player.position / PX
	if not inside:
		if _near_gate(pm, true):
			return {"prompt": "Mısır Çarşısı (taç kapı)", "prompt_sub": "E: içeri gir", "prompt_key": "E"}
		return {}
	if _near_gate(pm, false):
		return {"prompt": "Mısır Çarşısı kapısı", "prompt_sub": "E: dışarı çık", "prompt_key": "E"}
	var sh: Dictionary = _near_shop(pm)
	if not sh.is_empty():
		if int(sh["k"]) == 5:
			return {"prompt": String(sh["n"]), "prompt_sub": "E: çay iç · esnafa çay ısmarla", "prompt_key": "E"}
		return {"prompt": String(sh["n"]), "prompt_sub": "E: tadım · alışveriş · etiket denetimi", "prompt_key": "E"}
	return {}

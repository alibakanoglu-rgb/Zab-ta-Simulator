extends Node3D
# v375 (E7a-2): Çay bahçelerinin DIŞ görünümü. Adında "Çay Bahçesi" geçen her mekânın (v375'te park, sahil ve
# meydan kenarlarına 23 yenisi eklendi: tools/cay_bahcesi_yay.py) kapı noktası çevresine, yalnız açık karolara
# (sokak, meydan, park, rıhtım, kum) kurulur; içine girince cay_bahcesi3d.gd'nin bahçesi açılır.
#  - Ölçüler: kare ahşap masa 60x60 cm, 70 cm; alçak tabure 32x32 cm, 42 cm (çay bahçesi taburesi); masalar arası
#    2.3 m. Masaların yarısında ekose örtü, üstünde ince belli bardak + tabak.
#  - Çay ocağı kulübesi 2.4 x 1.8 m, 2.5 m (sac çatı, tezgâh, semaver, "ÇAY" levhası).
#  - Direkler arasında ampul zinciri (3.0 m), gece yanar; elektrik kesintisinde de söner (EKES).
#  - Yalnız oyuncuya 140 m içindekiler kurulur (en fazla 4 bahçe), 180 m ötede silinir.
# KAPATMA: ENABLED = false → çay bahçesi noktasında yalnız tabela/kapı kalır.

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")
const YAKIN_M: float = 140.0
const UZAK_M: float = 180.0
const MAX_B: int = 4
const ARA: float = 2.3
const ACIK_KARO: Array = [1, 2, 4, 8, 13]

var w                                          # world3d.gd
var _b: Dictionary = {}                        # anahtar → [Node3D, Vector2 merkez m, StandardMaterial3D ampul]
var _mat: StandardMaterial3D
var _t: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null or w.city == null:
		return
	_t -= delta
	if _t > 0.0:
		_isik()
		return
	_t = 1.0
	var me: Vector2 = w.main.player.position / 8.0
	var gor: Dictionary = {}
	for v in Game.venues:
		var n: String = String(v.get("n", ""))
		if String(v.get("c", "")) != "kahve" or not n.contains("Çay Bahçesi"):
			continue
		var p: Vector2 = Game.venue_pos(v) / 8.0
		var d: float = p.distance_to(me)
		var k: String = "%d|%s" % [int(v.get("id", 0)), n]
		if d < UZAK_M:
			gor[k] = true
		if d < YAKIN_M and not _b.has(k) and _b.size() < MAX_B:
			_b[k] = _kur(p, absi(hash(n)))
	for k in _b.keys():
		if not gor.has(k):
			(_b[k][0] as Node3D).queue_free()
			_b.erase(k)
	_isik()


func _isik() -> void:
	var nk: float = clampf((float(w.night_k) - 0.3) / 0.4, 0.0, 1.0)
	for k in _b:
		var e: Array = _b[k]
		var m: StandardMaterial3D = e[2]
		var c: Vector2 = e[1]
		var on: float = nk
		if EKES.karanlik(c):
			on = 0.0
		m.emission_energy_multiplier = 0.2 + 3.5 * on


func _acik(x: float, z: float) -> bool:
	var t: int = int(w.city.t_at(int(floor(x / 6.0)), int(floor(z / 6.0))))
	return ACIK_KARO.has(t)


func _kur(p: Vector2, h: int) -> Array:
	var kok: Node3D = Node3D.new()
	add_child(kok)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var am: SurfaceTool = SurfaceTool.new()
	am.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = h
	var yaw: float = float(h % 4) * PI * 0.5        # ızgara yönü (karo eksenine hizalı)
	var ex: Vector2 = Vector2(cos(yaw), sin(yaw))
	var ez: Vector2 = Vector2(-ex.y, ex.x)
	var masalar: Array = []
	for j in range(-1, 3):
		for i in range(-2, 3):
			if masalar.size() >= 10:
				break
			var q: Vector2 = p + ex * (float(i) * ARA) + ez * (float(j) * ARA + 1.5)
			if not _acik(q.x, q.y) or not _acik(q.x + 0.8, q.y + 0.8) or not _acik(q.x - 0.8, q.y - 0.8):
				continue
			masalar.append(q)
	var orta: Vector2 = p
	for q in masalar:
		_masa(st, q, rng)
	# çay ocağı kulübesi: bahçenin arka kenarında (kapıdan uzak taraf), açıksa
	var kq: Vector2 = p + ez * (3.0 * ARA + 1.6)
	if not _acik(kq.x, kq.y):
		kq = p - ex * (3.0 * ARA)
	if _acik(kq.x, kq.y):
		_kulube(st, am, kq, yaw)
	# ampul zinciri: masaların dış köşelerinde 4 direk, aralarında sarkık zincir
	if masalar.size() >= 3:
		var mn: Vector2 = Vector2(1e9, 1e9)
		var mx: Vector2 = Vector2(-1e9, -1e9)
		for q in masalar:
			var l: Vector2 = Vector2((q - p).dot(ex), (q - p).dot(ez))
			mn = Vector2(minf(mn.x, l.x), minf(mn.y, l.y))
			mx = Vector2(maxf(mx.x, l.x), maxf(mx.y, l.y))
		mn -= Vector2(1.0, 1.0)
		mx += Vector2(1.0, 1.0)
		var kose: Array = [Vector2(mn.x, mn.y), Vector2(mx.x, mn.y), Vector2(mx.x, mx.y), Vector2(mn.x, mx.y)]
		var dun: Array = []
		for c in kose:
			var wq: Vector2 = p + ex * c.x + ez * c.y
			dun.append(wq)
			var y0: float = TR.at(wq.x, wq.y)
			_kutu(st, Vector3(wq.x, y0 + 1.5, wq.y), Vector3(0.08, 3.0, 0.08), Color(0.2, 0.2, 0.21))
		for i in 4:
			var a: Vector2 = dun[i]
			var b: Vector2 = dun[(i + 1) % 4]
			var n: int = int(a.distance_to(b) / 0.6)
			for s in range(1, n):
				var f: float = float(s) / float(n)
				var u: Vector2 = a.lerp(b, f)
				var y: float = TR.at(u.x, u.y) + 2.95 - 0.45 * sin(f * PI)      # sarkma
				_kutu(am, Vector3(u.x, y, u.y), Vector3(0.07, 0.09, 0.07), Color(1.0, 0.85, 0.55))
		orta = (dun[0] + dun[2]) * 0.5
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = UZAK_M
	kok.add_child(mi)
	var am_mat: StandardMaterial3D = StandardMaterial3D.new()
	am_mat.vertex_color_use_as_albedo = true
	am_mat.emission_enabled = true
	am_mat.emission = Color(1.0, 0.78, 0.45)
	am_mat.emission_energy_multiplier = 0.2
	var ai: MeshInstance3D = MeshInstance3D.new()
	ai.mesh = am.commit()
	ai.material_override = am_mat
	ai.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ai.visibility_range_end = UZAK_M
	kok.add_child(ai)
	return [kok, orta, am_mat]


func _masa(st: SurfaceTool, q: Vector2, rng: RandomNumberGenerator) -> void:
	var y0: float = TR.at(q.x, q.y)
	var ahsap: Color = Color(0.45, 0.3, 0.17).darkened(rng.randf_range(0.0, 0.2))
	var ortu: bool = rng.randf() < 0.5
	var ust: Color = ahsap
	if ortu:
		ust = [Color(0.7, 0.18, 0.15), Color(0.2, 0.35, 0.6), Color(0.25, 0.5, 0.3)][rng.randi() % 3]
	_kutu(st, Vector3(q.x, y0 + 0.68, q.y), Vector3(0.62, 0.04, 0.62), ust)
	for sx in [-0.26, 0.26]:
		for sz in [-0.26, 0.26]:
			_kutu(st, Vector3(q.x + sx, y0 + 0.33, q.y + sz), Vector3(0.04, 0.66, 0.04), ahsap.darkened(0.2))
	# bardak + tabak (ince belli çay bardağı ~10 cm, demli kırmızı)
	var nb: int = rng.randi_range(0, 3)
	for b in nb:
		var bx: float = q.x + rng.randf_range(-0.2, 0.2)
		var bz: float = q.y + rng.randf_range(-0.2, 0.2)
		_kutu(st, Vector3(bx, y0 + 0.705, bz), Vector3(0.1, 0.01, 0.1), Color(0.92, 0.92, 0.9))
		_kutu(st, Vector3(bx, y0 + 0.76, bz), Vector3(0.045, 0.1, 0.045), Color(0.55, 0.16, 0.06))
	# tabureler: dört yanda, bazıları eksik / kaymış
	var tc: Color = [Color(0.2, 0.4, 0.75), Color(0.75, 0.2, 0.15), Color(0.42, 0.28, 0.16)][rng.randi() % 3]
	var yon: Array = [Vector2(0.62, 0.0), Vector2(-0.62, 0.0), Vector2(0.0, 0.62), Vector2(0.0, -0.62)]
	for o in yon:
		if rng.randf() < 0.2:
			continue
		var t: Vector2 = q + (o as Vector2) * rng.randf_range(0.9, 1.15)
		var ty: float = TR.at(t.x, t.y)
		_kutu(st, Vector3(t.x, ty + 0.41, t.y), Vector3(0.32, 0.03, 0.32), tc)
		_kutu(st, Vector3(t.x, ty + 0.2, t.y), Vector3(0.26, 0.4, 0.26), tc.darkened(0.35))


func _kulube(st: SurfaceTool, am: SurfaceTool, q: Vector2, yaw: float) -> void:
	var y0: float = TR.at(q.x, q.y)
	var b: Basis = Basis(Vector3.UP, -yaw)
	var o: Vector3 = Vector3(q.x, y0, q.y)
	_kutu_b(st, o, b, Vector3(0.0, 1.2, 0.0), Vector3(2.4, 2.4, 1.8), Color(0.82, 0.78, 0.66))       # gövde (badanalı)
	_kutu_b(st, o, b, Vector3(0.0, 2.48, -0.1), Vector3(2.8, 0.08, 2.4), Color(0.45, 0.47, 0.5))     # sac çatı, önde saçak
	_kutu_b(st, o, b, Vector3(0.0, 1.05, -0.95), Vector3(2.0, 0.08, 0.3), Color(0.5, 0.35, 0.2))     # tezgâh
	_kutu_b(st, o, b, Vector3(0.0, 1.7, -0.91), Vector3(1.9, 0.9, 0.02), Color(0.12, 0.1, 0.09))     # açık pencere (iç karanlık)
	_kutu_b(st, o, b, Vector3(-0.6, 1.32, -0.95), Vector3(0.28, 0.45, 0.28), Color(0.78, 0.76, 0.7)) # semaver (çelik)
	_kutu_b(st, o, b, Vector3(-0.6, 1.62, -0.95), Vector3(0.2, 0.14, 0.2), Color(0.85, 0.8, 0.7))    # demlik
	_kutu_b(st, o, b, Vector3(0.0, 2.3, -1.25), Vector3(1.2, 0.3, 0.04), Color(0.75, 0.12, 0.1))     # "ÇAY" levhası
	_kutu_b(am, o, b, Vector3(0.0, 2.3, -1.28), Vector3(0.7, 0.12, 0.02), Color(1.0, 0.95, 0.85))    # levha yazısı (gece yanar)


func _kutu_b(st: SurfaceTool, o: Vector3, b: Basis, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	var ax: Vector3 = b.x * h.x
	var ay: Vector3 = b.y * h.y
	var az: Vector3 = b.z * h.z
	_kutu_genel(st, o + b * c, ax, ay, az, col)


func _kutu(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	_kutu_genel(st, c, Vector3(h.x, 0, 0), Vector3(0, h.y, 0), Vector3(0, 0, h.z), col)


func _kutu_genel(st: SurfaceTool, c: Vector3, ax: Vector3, ay: Vector3, az: Vector3, col: Color) -> void:
	var yuz: Array = [[ax, ay, az], [-ax, ay, -az], [az, ay, -ax], [-az, ay, ax], [ay, -az, -ax], [-ay, az, -ax]]   # r = n x u
	st.set_color(col)
	for f in yuz:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var r: Vector3 = f[2]
		var m: Vector3 = c + n
		var nn: Vector3 = n.normalized()
		var p0: Vector3 = m - u - r
		var p1: Vector3 = m - u + r
		var p2: Vector3 = m + u + r
		var p3: Vector3 = m + u - r
		st.set_normal(nn)
		for v in [p0, p1, p2, p0, p2, p3]:                # dışarıdan saat yönü (Godot ön yüz)
			st.add_vertex(v)

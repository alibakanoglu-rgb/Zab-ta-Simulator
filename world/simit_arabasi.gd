extends Node
# v88 U6b: Simitçi arabaları — kaldırımda itilen kırmızı camlı simit arabaları.
#  - Oyuncunun çevresinde (gündüz 06-21) birkaç araba binaya bakan kaldırım şeridinde yürür: düz devam, iç köşede
#    döner, dış köşede binanın etrafından dolaşır, çıkmazda geri döner. Arada durup "Simiiit!" diye bağırır.
#  - Önünde oyuncu varsa bekler ("Pardon abi"). Gece evine gider (gizli).
#  - E: simit/açma al (enerji), ruhsatına bak (zabıta seçimi: uyar / el koy / görmezden gel).
#  - 3D: kırmızı ahşap kasa, camlı vitrin içinde dizili simitler, iki bisiklet tekerleği, itme kolu,
#    yarısında kırmızı-beyaz şemsiye, arkasında önlüklü simitçi (people.gdshader MultiMesh, yürürken kol-bacak).
# Kapatmak: ENABLED = false.

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const PT = preload("res://world3d/people_types.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const N: int = 5
const SPEED: float = 7.0                    # px/sn (~0.9 m/s, yük itiyor)
const LANE: float = 18.4                    # karo merkezinden binaya doğru şerit (kaldırım 1.4 m, ortası 0.7 m)
const NEAR_E: float = 20.0                  # E menzili (px, 2.5 m)
const FAR_PX: float = 3400.0                # bu kadar uzaklaşan araba oyuncunun yakınına yeniden doğar
const SIDES: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]   # city3d kaldırım yanı sırası
const BAGIR: Array = ["Simiiit! Taze simiiit!", "Sıcak simit, susamlı simit!", "Açma var, poğaça var!", "Simit çay yanında olur abla!", "Fırından yeni çıktı, daha buharı tütüyor!"]
const PARDON: Array = ["Pardon abi, bir müsaade.", "Abi yol ver, simitler soğuyor.", "Yandan geç kardeşim, araba geri gitmiyor."]

var main = null
var carts: Array = []                       # {p, q, tile, s, dir, wait, sell_t, pause, root, slot, ruhsat, gone}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _root: Node3D
var _mm: MultiMesh
var _cart_mesh: ArrayMesh
var _glass_mesh: ArrayMesh
var _umb_mesh: ArrayMesh
var _mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _seek_t: float = 0.0
var _near_i: int = -1
var _ym = null                              # v130 F1b-2: yakındaki satıcı iskeletli modelle (world3d/yaya_model3d.gd)


func setup(m) -> void:
	main = m
	_rng.seed = 1453


# ---------------- karo yardımcıları ----------------

func _tt(t: Vector2i) -> int:
	return Game.tile_type(Vector2((float(t.x) + 0.5) * 48.0, (float(t.y) + 0.5) * 48.0))


func _walk_t(t: Vector2i) -> bool:
	var k: int = _tt(t)
	return k == 1 or k == 5


func _build_t(t: Vector2i) -> bool:
	var k: int = _tt(t)
	return k == 3 or k == 9 or k == 10


func _center(t: Vector2i) -> Vector2:
	return Vector2((float(t.x) + 0.5) * 48.0, (float(t.y) + 0.5) * 48.0)


func _sv(s: int) -> Vector2:
	return Vector2(SIDES[s])


func _side_of(v: Vector2i) -> int:
	for k in 4:
		if SIDES[k] == v:
			return k
	return 0


# Bu karo/yan için sıradaki hedef noktayı ve sonraki durumu belirle (cart sözlüğünü günceller).
func _plan(c: Dictionary) -> void:
	var t: Vector2i = c["tile"]
	var s: int = int(c["s"])
	var dv: Vector2i = c["dir"]
	var sv: Vector2 = _sv(s)
	var dvf: Vector2 = Vector2(dv)
	var nt: Vector2i = t + dv
	if _build_t(nt):
		# iç köşe: aynı karoda, öbür binanın kaldırımına dön
		c["q"] = _center(t) + sv * LANE + dvf * LANE
		c["next"] = {"tile": t, "s": _side_of(dv), "dir": -SIDES[s]}
		return
	if _walk_t(nt) and _build_t(nt + SIDES[s]):
		c["q"] = _center(t) + sv * LANE + dvf * 24.0
		c["next"] = {"tile": nt, "s": s, "dir": dv}
		return
	var d: Vector2i = nt + SIDES[s]
	if _walk_t(nt) and _walk_t(d) and _build_t(d - dv) and _rng.randf() < 0.8:
		# dış köşe: binanın ucundan dolaş
		c["q"] = _center(t) + sv * LANE + dvf * (48.0 - LANE)
		c["next"] = {"tile": d, "s": _side_of(-dv), "dir": SIDES[s]}
		return
	# çıkmaz (ya da köşede vazgeçti): geri dön
	c["q"] = Vector2(c["p"])
	c["next"] = {"tile": t, "s": s, "dir": -dv}


func _advance(c: Dictionary) -> void:
	var nx: Dictionary = c["next"]
	c["tile"] = nx["tile"]
	c["s"] = int(nx["s"])
	c["dir"] = nx["dir"]
	_plan(c)


func _spawn(c: Dictionary, around: Vector2) -> bool:
	var ct: Vector2i = Vector2i(int(around.x / 48.0), int(around.y / 48.0))
	for _k in 60:
		var r: int = _rng.randi_range(6, 32)
		var a: float = _rng.randf() * TAU
		var t: Vector2i = ct + Vector2i(int(cos(a) * float(r)), int(sin(a) * float(r)))
		if not _walk_t(t):
			continue
		var opts: Array = []
		for s in 4:
			if _build_t(t + SIDES[s]):
				opts.append(s)
		if opts.is_empty():
			continue
		var s2: int = int(opts[_rng.randi() % opts.size()])
		var perp: Vector2i = Vector2i(SIDES[s2].y, SIDES[s2].x)
		if _rng.randf() < 0.5:
			perp = -perp
		c["tile"] = t
		c["s"] = s2
		c["dir"] = perp
		c["p"] = _center(t) + _sv(s2) * LANE
		c["face"] = Vector2(perp)
		c["wait"] = 0.0
		c["sell_t"] = _rng.randf_range(15.0, 40.0)
		c["ruhsat"] = _rng.randf() < 0.6
		c["gone"] = false
		_plan(c)
		return true
	return false


# ---------------- döngü ----------------

func _day() -> bool:
	var m: int = int(Game.minute)
	return m >= 6 * 60 and m < 21 * 60


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	if main.w3d == null:
		return
	if _root == null:
		_build_3d()
	var day: bool = _day()
	_root.visible = day
	if not day:
		return
	var pp: Vector2 = main.player.position
	if _ym != null:
		_ym.basla(delta)
	_seek_t -= delta
	_near_i = -1
	var best: float = NEAR_E
	for i in carts.size():
		var c: Dictionary = carts[i]
		if float(c["cool"]) > 0.0:
			c["cool"] = float(c["cool"]) - delta       # el konan araba bir süre gelmez
			continue
		if bool(c["gone"]) or Vector2(c["p"]).distance_to(pp) > FAR_PX:
			if _seek_t <= 0.0:
				_seek_t = 0.5
				if _spawn(c, pp):
					_place_3d(i, false)
			if bool(c["gone"]) or Vector2(c["p"]).distance_to(pp) > FAR_PX:
				c["root"].visible = false
				continue
		c["root"].visible = true
		var p: Vector2 = c["p"]
		var walking: bool = false
		if float(c["wait"]) > 0.0:
			c["wait"] = float(c["wait"]) - delta
		else:
			var q: Vector2 = c["q"]
			var to: Vector2 = q - p
			var ahead: Vector2 = Vector2(c["face"])
			var blocked: bool = false
			var rel: Vector2 = pp - p
			if rel.length() < 14.0 and rel.dot(ahead) > 2.0 and not bool(main.car.driving):
				blocked = true
				if randf() < delta * 0.25:
					main.bubbles.say(p, PARDON[randi() % PARDON.size()])
			if not blocked:
				var stp: float = SPEED * delta
				if to.length() <= stp:
					c["p"] = q
					_advance(c)
				else:
					c["p"] = p + to.normalized() * stp
					c["face"] = Vector2(c["face"]).lerp(to.normalized(), clampf(delta * 4.0, 0.0, 1.0)).normalized()
				walking = true
			c["sell_t"] = float(c["sell_t"]) - delta
			if float(c["sell_t"]) <= 0.0:
				c["sell_t"] = _rng.randf_range(25.0, 55.0)
				c["wait"] = _rng.randf_range(8.0, 18.0)
				if Vector2(c["p"]).distance_to(pp) < 320.0:
					main.bubbles.say(Vector2(c["p"]), BAGIR[randi() % BAGIR.size()])
		var d: float = Vector2(c["p"]).distance_to(pp)
		if d < best:
			best = d
			_near_i = i
		_place_3d(i, walking)
	if _ym != null:
		_ym.bitir()


func _place_3d(i: int, walking: bool) -> void:
	var c: Dictionary = carts[i]
	var p: Vector2 = c["p"]
	var f: Vector2 = c["face"]
	if f.length() < 0.01:
		f = Vector2(0, -1)
	var x: float = p.x / 8.0
	var z: float = p.y / 8.0
	var y: float = TR.at(x, z) + 0.15
	var yaw: float = atan2(-f.x, -f.y)
	var root: Node3D = c["root"]
	root.position = Vector3(x, y, z)
	root.rotation = Vector3(0.0, yaw, 0.0)
	var b: Basis = Basis(Vector3.UP, yaw)
	var vp: Vector3 = Vector3(x, y, z) + b * Vector3(0.0, 0.0, 1.05)
	if _ym != null:
		# v130: yakında önlüklü satıcı modeli arabayı iter, dururken mal gösterip el sallar
		var pv: Vector3 = main.w3d.p3(main.player.position, 0.0)
		if _ym.ciz(i, 9, vp - Vector3(0.0, 0.15, 0.0), yaw, Vector2(SPEED, 0.0) if walking else Vector2.ZERO, vp.distance_to(pv), "it", "sat"):
			_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0)))
			return
	_mm.set_instance_transform(i, Transform3D(b, vp))
	var a: float = float(i * 37 % 100) / 200.0 + (0.5 if walking else 0.0)
	_mm.set_instance_custom_data(i, Color(3.0 / 255.0, float(i % 6) / 255.0, float((i * 7) % 16) / 255.0, a))


# ---------------- etkileşim ----------------

func key_e() -> bool:
	if not ENABLED or main == null or _near_i < 0 or not _day():
		return false
	if bool(main.car.driving) or bool(main.metrobus.riding) or bool(main.tram.riding):
		return false
	var c: Dictionary = carts[_near_i]
	c["wait"] = maxf(float(c["wait"]), 12.0)
	var opts: Array = [
		{"t": "Simit al (15 ₺) — enerji +4", "cb": _buy.bind(15, 4, "Simidi aldın. Susamın yarısı üniformada, olsun.")},
		{"t": "Açma al (20 ₺) — enerji +5", "cb": _buy.bind(20, 5, "Açma sıcacık. Simitçi \"Yanına çay al, ben ararım çaycıyı\" dedi.")},
		{"t": "Ruhsatına bak (zabıta)", "cb": _ruhsat.bind(_near_i)},
	]
	if main.get("envanter") != null and bool(main.envanter.ENABLED):      # v472 E6: sonraya sakla
		opts.insert(2, {"t": "Simit al, cebe koy (15 ₺) — envantere", "cb": _cebe.bind(15, "Simit")})
		opts.insert(3, {"t": "Açma al, cebe koy (20 ₺) — envantere", "cb": _cebe.bind(20, "Açma")})
	main.menu.open("Simitçi arabası — Enerji: %d/100   Cüzdan: %s ₺" % [Game.energy, Game.fmt(Game.money)], opts)
	return true


func _buy(price: int, en: int, msg: String) -> void:
	if Game.money < price:
		main._on_toast("Para yetmedi. Simitçi \"Yarın verirsin\" dedi; gururun izin vermedi.")
		return
	Game.money -= price
	Game.stat("harcama", price)
	Game.stat("simit")
	Game.energy = mini(100, Game.energy + en)
	main._on_toast(msg)


# v472 E6: yemeden envantere koy (I ile ye ya da birine ver). Cep doluysa para alınmaz.
func _cebe(price: int, ad: String) -> void:
	if Game.money < price:
		main._on_toast("Para yetmedi. Simitçi \"Yarın verirsin\" dedi; gururun izin vermedi.")
		return
	if not bool(main.envanter.ekle(ad, 1)):
		main._on_toast("Cebin %s dolu. Simitçi: \"Amirim önce onları ye, bayatlamasın.\"" % ad.to_lower())
		return
	Game.money -= price
	Game.stat("harcama", price)
	Game.stat("simit")
	main._on_toast("%s kâğıda sarıldı, cebe girdi. I ile ye ya da birine ver." % ad)


func _ruhsat(i: int) -> void:
	if i < 0 or i >= carts.size():
		return
	var c: Dictionary = carts[i]
	if bool(c["ruhsat"]):
		Game.apply_fx({"esnaf": 1})
		main._on_toast("Ruhsat vitrinin köşesine bantlanmış, sararmış ama geçerli. Simitçi gururla susamları düzeltti.")
		return
	main.menu.open("Ruhsat yok — ne yapacaksın?", [
		{"t": "Uyar, belediyeye başvurmasını söyle", "cb": _karar.bind(i, 0)},
		{"t": "Arabaya el koy (tutanak)", "cb": _karar.bind(i, 1)},
		{"t": "Görmezden gel, bir simit al", "cb": _karar.bind(i, 2)},
	])


func _karar(i: int, k: int) -> void:
	if i < 0 or i >= carts.size():
		return
	var c: Dictionary = carts[i]
	match k:
		0:
			Game.apply_fx({"vicdan": 1, "esnaf": 1})
			c["ruhsat"] = true
			main._on_toast("Simitçi \"Yarın sabah ilk iş, valla\" dedi. Sen de inandın. Biraz.")
		1:
			Game.apply_fx({"amir": 2, "vicdan": -2, "esnaf": -1})
			Game.stat("el_koyma")
			c["gone"] = true
			c["cool"] = 180.0
			c["root"].visible = false
			_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0)))
			main._on_toast("Tutanak tutuldu, araba depoya. Simitler de. Depodakiler bu akşam bayram edecek.")
		2:
			Game.apply_fx({"vicdan": 1, "amir": -1})
			Game.energy = mini(100, Game.energy + 4)
			main._on_toast("Simidi aldın, ruhsatı görmedin. Simitçi göz kırptı; ikiniz de bir şey olmamış gibi yaptınız.")


func hud_prompt() -> Dictionary:
	if not ENABLED or _near_i < 0 or not _day() or bool(main.car.driving):
		return {}
	return {"prompt": "Simitçi arabası", "prompt_sub": "E: simit / açma al · ruhsatına bak", "prompt_key": "E"}


# ---------------- 3D ----------------

func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	var n: Vector3 = (c - a).cross(b - a).normalized()
	st.set_color(col)
	st.set_normal(n)
	for v in [a, b, c, a, c, d]:
		st.add_vertex(v)


func _box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	var p: Array = []
	for k in 8:
		p.append(c + Vector3(h.x if (k & 1) != 0 else -h.x, h.y if (k & 2) != 0 else -h.y, h.z if (k & 4) != 0 else -h.z))
	_quad(st, p[0], p[1], p[3], p[2], col.darkened(0.25))    # -z
	_quad(st, p[5], p[4], p[6], p[7], col.darkened(0.15))    # +z
	_quad(st, p[4], p[0], p[2], p[6], col.darkened(0.2))     # -x
	_quad(st, p[1], p[5], p[7], p[3], col.darkened(0.1))     # +x
	_quad(st, p[2], p[3], p[7], p[6], col)                   # üst
	_quad(st, p[4], p[5], p[1], p[0], col.darkened(0.4))     # alt


# x ekseninde teker (n köşeli silindir).
func _wheel(st: SurfaceTool, c: Vector3, r: float, w: float, col: Color, rim: Color) -> void:
	var n: int = 12
	for k in n:
		var a0: float = float(k) * TAU / float(n)
		var a1: float = float(k + 1) * TAU / float(n)
		var o0: Vector3 = Vector3(0.0, sin(a0) * r, cos(a0) * r)
		var o1: Vector3 = Vector3(0.0, sin(a1) * r, cos(a1) * r)
		var l: Vector3 = Vector3(-w * 0.5, 0.0, 0.0)
		var rr: Vector3 = Vector3(w * 0.5, 0.0, 0.0)
		_quad(st, c + o0 + l, c + o0 + rr, c + o1 + rr, c + o1 + l, col)
		for sx in [l, rr]:
			var sv: Vector3 = sx
			st.set_color(rim)
			st.set_normal(Vector3(signf(sv.x), 0.0, 0.0))
			st.add_vertex(c + sv)
			st.add_vertex(c + o0 * 0.82 + sv)
			st.add_vertex(c + o1 * 0.82 + sv)
			st.set_color(col)
			st.add_vertex(c + o0 * 0.82 + sv)
			st.add_vertex(c + o0 + sv)
			st.add_vertex(c + o1 + sv)
			st.add_vertex(c + o0 * 0.82 + sv)
			st.add_vertex(c + o1 + sv)
			st.add_vertex(c + o1 * 0.82 + sv)


# Yatık simit halkası (torus).
func _ring(st: SurfaceTool, c: Vector3, R: float, r: float, col: Color) -> void:
	var nu: int = 9
	var nv: int = 5
	for i in nu:
		for j in nv:
			var pts: Array = []
			for dd in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				var u: float = float(i + int(dd[0])) * TAU / float(nu)
				var v: float = float(j + int(dd[1])) * TAU / float(nv)
				var rad: float = R + r * cos(v)
				pts.append(c + Vector3(cos(u) * rad, sin(v) * r * 0.8, sin(u) * rad))
			var shade: Color = col.lightened(0.12) if j == 1 else col
			_quad(st, pts[0], pts[3], pts[2], pts[1], shade)


func _build_meshes() -> void:
	var red: Color = Color(0.72, 0.1, 0.1)
	var wood: Color = Color(0.5, 0.32, 0.18)
	var steel: Color = Color(0.55, 0.57, 0.6)
	var tire: Color = Color(0.08, 0.08, 0.09)
	var simit: Color = Color(0.72, 0.42, 0.18)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, Vector3(0.0, 0.78, -0.05), Vector3(0.74, 0.12, 1.3), red)            # taban tablası
	_box(st, Vector3(0.0, 0.6, -0.05), Vector3(0.66, 0.26, 1.2), red.darkened(0.1)) # alt dolap
	_box(st, Vector3(0.0, 0.6, -0.66), Vector3(0.62, 0.2, 0.01), Color(0.95, 0.85, 0.3))   # ön şerit (sarı)
	for k in 4:                                                                      # vitrin köşe dikmeleri
		var sx: float = -0.34 if k % 2 == 0 else 0.34
		var sz: float = -0.66 if k < 2 else 0.56
		_box(st, Vector3(sx, 1.1, sz), Vector3(0.04, 0.52, 0.04), red)
	_box(st, Vector3(0.0, 1.38, -0.05), Vector3(0.78, 0.05, 1.32), red)             # vitrin tavanı
	_box(st, Vector3(0.0, 1.44, -0.05), Vector3(0.5, 0.08, 0.9), red.darkened(0.15))
	for row in 3:                                                                    # vitrin içinde simit yığınları
		for col in 2:
			for h in 3:
				var cc: Vector3 = Vector3(-0.17 + float(col) * 0.34, 0.86 + float(h) * 0.045, -0.48 + float(row) * 0.4)
				_ring(st, cc, 0.1, 0.028, simit.darkened(float(h) * 0.06))
	_box(st, Vector3(0.0, 0.86, 0.38), Vector3(0.3, 0.05, 0.22), Color(0.93, 0.8, 0.55))   # açma tepsisi
	for k2 in 2:                                                                     # tekerlek ve aks
		var wx: float = -0.42 if k2 == 0 else 0.42
		_wheel(st, Vector3(wx, 0.34, 0.05), 0.34, 0.05, tire, steel)
	_box(st, Vector3(0.0, 0.34, 0.05), Vector3(0.84, 0.03, 0.03), steel)
	_box(st, Vector3(0.0, 0.22, -0.6), Vector3(0.04, 0.44, 0.04), steel)            # ön ayak
	for k3 in 2:                                                                     # itme kolları
		var hx: float = -0.28 if k3 == 0 else 0.28
		_box(st, Vector3(hx, 0.86, 0.75), Vector3(0.035, 0.035, 0.42), steel)
	_box(st, Vector3(0.0, 0.88, 0.95), Vector3(0.6, 0.04, 0.04), wood)               # tutamak
	_cart_mesh = st.commit()
	var sg: SurfaceTool = SurfaceTool.new()
	sg.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(sg, Vector3(0.0, 1.1, -0.05), Vector3(0.7, 0.5, 1.24), Color(0.8, 0.9, 0.95, 0.25))
	_glass_mesh = sg.commit()
	var su: SurfaceTool = SurfaceTool.new()
	su.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(su, Vector3(0.36, 1.75, 0.45), Vector3(0.03, 0.75, 0.03), steel)            # şemsiye direği
	var top: Vector3 = Vector3(0.36, 2.35, 0.1)
	var nseg: int = 10
	for k4 in nseg:
		var a0: float = float(k4) * TAU / float(nseg)
		var a1: float = float(k4 + 1) * TAU / float(nseg)
		var e0: Vector3 = top + Vector3(cos(a0) * 0.85, -0.3, sin(a0) * 0.85)
		var e1: Vector3 = top + Vector3(cos(a1) * 0.85, -0.3, sin(a1) * 0.85)
		var cl: Color = Color(0.85, 0.12, 0.12) if k4 % 2 == 0 else Color(0.95, 0.95, 0.92)
		su.set_color(cl)
		su.set_normal(Vector3.UP)
		su.add_vertex(top)
		su.add_vertex(e1)
		su.add_vertex(e0)
	_box(su, Vector3(0.36, 2.05, 0.28), Vector3(0.02, 0.6, 0.02), steel)
	_umb_mesh = su.commit()


func _build_3d() -> void:
	_root = Node3D.new()
	_root.name = "SimitArabalari"
	main.w3d.add_child(_root)
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat = StandardMaterial3D.new()
	_glass_mat.vertex_color_use_as_albedo = true
	_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass_mat.roughness = 0.05
	_glass_mat.metallic = 0.2
	_glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_build_meshes()
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = PT.build(7)
	_mm.instance_count = N
	var pmat: ShaderMaterial = ShaderMaterial.new()
	pmat.shader = preload("res://world3d/people.gdshader")
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = _mm
	mmi.material_override = pmat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 220.0
	_root.add_child(mmi)
	_ym = preload("res://world3d/yaya_model3d.gd").new()
	_root.add_child(_ym)
	carts = []
	for i in N:
		var r: Node3D = Node3D.new()
		_root.add_child(r)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = _cart_mesh
		mi.material_override = _mat
		mi.visibility_range_end = 220.0
		r.add_child(mi)
		var mg: MeshInstance3D = MeshInstance3D.new()
		mg.mesh = _glass_mesh
		mg.material_override = _glass_mat
		mg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mg.visibility_range_end = 120.0
		r.add_child(mg)
		if i % 2 == 0:
			var mu: MeshInstance3D = MeshInstance3D.new()
			mu.mesh = _umb_mesh
			mu.material_override = _mat
			mu.visibility_range_end = 260.0
			r.add_child(mu)
		var lb: Label3D = Label3D.new()
		lb.text = "SİMİT"
		lb.font = FONT
		lb.font_size = 40
		lb.pixel_size = 0.004
		lb.modulate = Color(1.0, 0.95, 0.8)
		lb.outline_size = 8
		lb.outline_modulate = Color(0.45, 0.05, 0.05)
		lb.position = Vector3(0.0, 1.5, -0.66)
		lb.rotation = Vector3(0.0, PI, 0.0)
		lb.visibility_range_end = 90.0
		r.add_child(lb)
		var c: Dictionary = {"p": Vector2.ZERO, "q": Vector2.ZERO, "tile": Vector2i.ZERO, "s": 0, "dir": Vector2i(1, 0),
			"next": {}, "face": Vector2(0, -1), "wait": 0.0, "sell_t": 20.0, "ruhsat": true, "gone": true, "cool": 0.0, "root": r}
		carts.append(c)
		r.visible = false
		_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0)))

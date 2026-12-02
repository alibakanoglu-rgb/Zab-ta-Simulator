extends Node
# v122 Ö7: Odak / nişan bakışı — sağ fare tuşunu BASILI TUT (yürürken).
#  - Kamera omuz üstüne yaklaşır (sağ omuz, ≈2.3 m, dar açı), oyuncu kameranın baktığı yöne döner, ekranın
#    ortasında küçük bir nişangâh çıkar.
#  - Baktığın yaya / işgal eden esnaf / mekân (≤ 22 m) vurgulanır: ayağında sarı halka, başının üstünde adı ve
#    ne yapılabileceği ("[Sol tık] Seslen", "[Sol tık] Topla · [Q] Uyar", "[Sol tık] Gir").
#  - Odaktayken sol tık o hedefle etkileşir (yayaya uzaktan seslenilir, esnafa ve mekâna yaklaşmak gerekir);
#    Q tuşu odaktaki esnafı uyarır (en yakındakini değil).
#  - Sağ tuşa kısa basıp bırakmak eskisi gibi Q (sözlü uyarı) sayılır; ≥ HOLD sn basılı tutunca odak açılır.
#  - 1. kişi bakışta kamera değişmez, yalnız nişangâh ve vurgu çalışır; sinematikte ve araçta/tasıtta kapalı.
# Bağlantı: world3d.setup → odak; world3d._update_camera başında `odak.cam_on()` → `odak.camera()`;
#           main._unhandled_input sağ tuş bas/bırak → `press()`/`release()`; main._mouse_button sol → `click()`;
#           main._patrol_act → `esnaf_target()`.
# KAPATMA: ENABLED = false (sağ tık eskisi gibi yalnız Q olur).

const ENABLED: bool = true
const PX: float = 8.0                    # world3d.PX_PER_M
const HOLD: float = 0.22                 # bu kadar basılı tutunca odak açılır (daha kısası = Q)
const RANGE_M: float = 22.0
const SHOULDER: float = 0.55             # sağ omuz kayması (m)
const DIST: float = 2.3
const FOV: float = 52.0
const TR = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")

var _wd = null                           # world3d
var _held: bool = false
var _held_t: float = 0.0
var active: bool = false                 # odak açık mı (kamera + vurgu)
var _fov: float = 70.0
var _cpos: Vector3 = Vector3.ZERO
var _snap: bool = true
var _scan_t: float = 0.0
var t_kind: String = ""                  # "" | "yaya" | "esnaf" | "mekan"
var t_idx: int = -1
var t_pos: Vector2 = Vector2.ZERO        # hedefin 2D piksel konumu
var t_name: String = ""
var _venue: Dictionary = {}
var _ring: MeshInstance3D = null
var _ring_mat: StandardMaterial3D = null
var _lab: Label3D = null
var _layer: CanvasLayer = null
var _cross: Control = null
var _dots: Array = []


func _init() -> void:
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mat.no_depth_test = true
	_ring_mat.albedo_color = Color(1.0, 0.8, 0.2, 0.85)
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = 0.48
	tm.outer_radius = 0.58
	tm.rings = 24
	tm.ring_segments = 4
	_ring = MeshInstance3D.new()
	_ring.mesh = tm
	_ring.material_override = _ring_mat
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.scale = Vector3(1.0, 0.15, 1.0)
	_ring.visible = false
	add_child(_ring)
	_lab = Label3D.new()
	_lab.font = FONT
	_lab.font_size = 34
	_lab.pixel_size = 0.0009
	_lab.fixed_size = true
	_lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_lab.no_depth_test = true
	_lab.outline_size = 9
	_lab.outline_modulate = Color(0.0, 0.0, 0.0, 0.9)
	_lab.visible = false
	add_child(_lab)
	# nişangâh: ortada nokta + dört kısa çizgi
	_layer = CanvasLayer.new()
	_layer.layer = 12
	_cross = Control.new()
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cross.set_anchors_preset(Control.PRESET_CENTER)
	_cross.visible = false
	var rects: Array = [Rect2(-2, -2, 4, 4), Rect2(-14, -1, 7, 2), Rect2(7, -1, 7, 2), Rect2(-1, -14, 2, 7), Rect2(-1, 7, 2, 7)]
	for r in rects:
		var rr: Rect2 = r
		var c: ColorRect = ColorRect.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.position = rr.position
		c.size = rr.size
		c.color = Color(1, 1, 1, 0.85)
		_cross.add_child(c)
		_dots.append(c)
	_layer.add_child(_cross)
	add_child(_layer)


func setup(wd) -> void:
	_wd = wd


# ---------------------------------------------------------------- girdi (main.gd)
# Sağ tuşa basıldı: yürürken odak sayacı başlar. true → main Q'yu bırakmaya erteler.
func press() -> bool:
	if not ENABLED or not _can_aim():
		return false
	_held = true
	_held_t = 0.0
	return true


# Sağ tuş bırakıldı: kısa basışsa true döner (main Q uygular).
func release() -> bool:
	if not _held:
		return false
	var short: bool = _held_t < HOLD
	_held = false
	_off()
	return short


# Odaktayken sol tık: hedefle etkileş. İşlendiyse true.
func click() -> bool:
	if not active or t_kind == "":
		return false
	var m = _wd.main
	var me: Vector2 = m.player.position
	var d_m: float = me.distance_to(t_pos) / PX
	match t_kind:
		"yaya":
			m.chat_ped_at(t_idx)
		"esnaf":
			if me.distance_to(t_pos) > float(m.patrol.REACH):
				m._on_toast("%s için biraz daha yaklaş (%d m)." % [t_name, int(d_m)])
			else:
				m.patrol_act_at(t_pos, true)
		"mekan":
			if me.distance_to(t_pos) > float(m.NEAR_DIST):
				m._on_toast("%s — kapısına yaklaş (%d m)." % [t_name, int(d_m)])
			else:
				m._interact()
	return true


# main._patrol_act: odaktaki esnaf varsa onun konumu (yoksa Vector2.INF).
func esnaf_target() -> Vector2:
	if active and t_kind == "esnaf":
		return t_pos
	return Vector2.INF


func cam_on() -> bool:
	if not active or _wd == null:
		return false
	if _wd.carsi != null and _wd.carsi.inside:
		return false                      # dar mekânda (çarşı, vapur salonu) kamera eskisi gibi; vurgu yine çalışır
	if _wd.vapur_salon != null and _wd.vapur_salon.inside():
		return false
	return _wd.bakis == null or int(_wd.bakis.mode) == 0


# ---------------------------------------------------------------- iç
func _can_aim() -> bool:
	if _wd == null:
		return false
	var m = _wd.main
	if bool(m.title.active) or bool(m.map_open) or bool(m.dialogue.active) or bool(m.phone.active) or bool(m.pazar.active) or bool(m.menu.active) or bool(m.stall.active):
		return false
	if bool(m.car.driving) or bool(m.on_scooter):
		return false
	if bool(m.tram.riding) or bool(m.vapur.riding) or bool(m.dolmus.riding) or bool(m.otobus.riding) or bool(m.metrobus.riding) or bool(m.taksi.riding):
		return false
	if _wd.bakis != null and int(_wd.bakis.mode) == 2:
		return false
	return true


func _off() -> void:
	active = false
	t_kind = ""
	t_idx = -1
	_ring.visible = false
	_lab.visible = false
	_cross.visible = false
	_snap = true
	if _wd != null:
		_wd._cam_snap = false             # 3. kişiye yumuşak dönsün


func _process(delta: float) -> void:
	if not ENABLED or _wd == null:
		return
	if _held:
		if not _can_aim() or not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			# panel açıldı ya da bırakma olayı GUI'ye gitti: sessizce kapat (Q sayılmaz)
			_held = false
			_off()
			return
		_held_t += delta
		if not active and _held_t >= HOLD:
			active = true
			_scan_t = 0.0
	if not active:
		_fov = lerpf(_fov, 70.0, clampf(delta * 6.0, 0.0, 1.0))
		return
	_cross.visible = true
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = 0.1
		_scan()
	_refresh_pos()
	_show()


# Kameranın baktığı ışına en yakın hedefi seç (2D düzlemde; yan uzaklık + mesafe cezası).
func _scan() -> void:
	var m = _wd.main
	var me: Vector2 = m.player.position
	var fwd: Vector2 = _wd.forward_px()
	var rg: float = RANGE_M * PX
	var best: float = 1e9
	var kind: String = ""
	var idx: int = -1
	var pos: Vector2 = Vector2.ZERO
	var peds: Array = m.npcs.peds
	for i in peds.size():
		var p: Vector2 = peds[i]["p"]
		var sc: float = _score(me, fwd, p, rg, 0.7)
		if sc < best:
			best = sc
			kind = "yaya"
			idx = i
			pos = p
	var items: Array = m.patrol.items
	for i in items.size():
		if int(items[i]["state"]) == 2:
			continue
		var p: Vector2 = items[i]["pos"]
		var sc: float = _score(me, fwd, p, rg, 0.9) - 0.15      # esnaf yayaya göre biraz öncelikli
		if sc < best:
			best = sc
			kind = "esnaf"
			idx = i
			pos = p
	var vbest: Dictionary = {}
	for v in Game.venues:
		var vd: Dictionary = v
		var p: Vector2 = Game.venue_pos(vd)
		if absf(p.x - me.x) > rg or absf(p.y - me.y) > rg:
			continue
		var sc: float = _score(me, fwd, p, rg, 2.2) + 0.1         # mekân geniş hedef, ama yaya/esnaf önce
		if sc < best:
			best = sc
			kind = "mekan"
			idx = int(vd.get("id", -1))
			pos = p
			vbest = vd
	t_kind = kind
	t_idx = idx
	t_pos = pos
	_venue = vbest
	t_name = _name_of()


# Düşük skor iyi. Işının arkasında / menzil dışında / yanda kalan 1e9.
func _score(me: Vector2, fwd: Vector2, p: Vector2, rg: float, width_m: float) -> float:
	var rel: Vector2 = p - me
	var along: float = rel.dot(fwd)
	if along < -4.0 or along > rg:
		return 1e9
	var side_m: float = absf(rel.x * fwd.y - rel.y * fwd.x) / PX
	var allow: float = width_m + maxf(along, 0.0) / PX * 0.05
	if side_m > allow:
		return 1e9
	return side_m / allow + maxf(along, 0.0) / rg * 0.35


func _name_of() -> String:
	var m = _wd.main
	match t_kind:
		"yaya":
			var types: Array = m.npc_lines.get("tipler", [])
			if types.is_empty() or t_idx < 0 or t_idx >= m.npcs.peds.size():
				return "Yaya"
			var typ: String = String(types[int(m.npcs.peds[t_idx]["row"]) % types.size()])
			return typ.substr(0, 1).to_upper() + typ.substr(1)
		"esnaf":
			var it: Dictionary = m.patrol.items[t_idx]
			return String(it["kind"]) + ("  (uyarıldı)" if int(it["state"]) == 1 else "")
		"mekan":
			return String(_venue.get("n", "Mekân"))
	return ""


# Yaya yürüyor: konumu her kare kaynağından tazele (dizi yeniden kurulduysa hedefi bırak).
func _refresh_pos() -> void:
	var m = _wd.main
	if t_kind == "yaya":
		if t_idx < 0 or t_idx >= m.npcs.peds.size():
			t_kind = ""
			return
		t_pos = m.npcs.peds[t_idx]["p"]
	elif t_kind == "esnaf":
		if t_idx < 0 or t_idx >= m.patrol.items.size() or int(m.patrol.items[t_idx]["state"]) == 2:
			t_kind = ""
			return


func _hint() -> String:
	var m = _wd.main
	var d: float = m.player.position.distance_to(t_pos)
	match t_kind:
		"yaya":
			return "[Sol tık] Seslen"
		"esnaf":
			if d > float(m.patrol.REACH):
				return "%d m · yaklaş" % int(d / PX)
			return "[Sol tık] Topla · [Q] Uyar"
		"mekan":
			if d > float(m.NEAR_DIST):
				return "%d m · yaklaş" % int(d / PX)
			return "[Sol tık] Etkileş"
	return ""


func _show() -> void:
	var has: bool = t_kind != ""
	for c in _dots:
		(c as ColorRect).color = Color(1.0, 0.82, 0.25, 0.95) if has else Color(1, 1, 1, 0.8)
	_ring.visible = has
	_lab.visible = has
	if not has:
		return
	var x: float = t_pos.x / PX
	var z: float = t_pos.y / PX
	var g: Vector3 = Vector3(x, TR.at(x, z), z)
	var pulse: float = 1.0 + sin(float(Time.get_ticks_msec()) * 0.008) * 0.08
	var rs: float = (2.2 if t_kind == "mekan" else 1.0) * pulse
	_ring.position = g + Vector3(0.0, 0.05, 0.0)
	_ring.scale = Vector3(rs, 0.15, rs)
	_lab.position = g + Vector3(0.0, 4.2 if t_kind == "mekan" else 2.25, 0.0)
	_lab.text = t_name + "\n" + _hint()
	_lab.modulate = Color(1.0, 0.9, 0.55) if t_kind == "esnaf" else Color(1, 1, 1)


# Omuz üstü kamera (world3d._update_camera çağırır, bakış 3. kişiyken).
func camera(cam: Camera3D, delta: float) -> void:
	var yaw: float = float(_wd.yaw)
	var pitch: float = float(_wd.pitch)
	_fov = lerpf(_fov, FOV, clampf(delta * 8.0, 0.0, 1.0))
	cam.fov = _fov
	var pr: Node3D = _wd.player_root
	pr.rotation.y = yaw                                    # gövde kameranın baktığı yöne (model -Z'ye bakar)
	var dir: Vector3 = Basis(Vector3.UP, yaw) * (Basis(Vector3.RIGHT, -pitch * 0.7) * Vector3(0.0, 0.0, 1.0))
	var right: Vector3 = Vector3(cos(yaw), 0.0, -sin(yaw))
	var pivot: Vector3 = pr.position + Vector3(0.0, 1.6, 0.0) + right * SHOULDER
	var use: float = DIST
	for i in range(1, 7):
		var f: float = float(i) / 6.0
		var q: Vector3 = pivot + dir * DIST * f
		var hq: float = float(_wd.city.top_at_px(Vector2(q.x * PX, q.z * PX)))
		if hq > q.y - 0.3:
			use = maxf(0.6, DIST * f - 0.5)
			break
	var pos: Vector3 = pivot + dir * use
	if _snap:
		_cpos = cam.global_position
		_snap = false
	_cpos = _cpos.lerp(pos, clampf(delta * 14.0, 0.0, 1.0))
	cam.global_position = _cpos
	cam.look_at(_cpos - dir * 12.0, Vector3.UP)

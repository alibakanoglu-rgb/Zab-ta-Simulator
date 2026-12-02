extends Node3D
# Pazar yeri 3D: hafta sonu (Cumartesi-Pazar) 07:00-19:00 arası, adı "...Pazarı" ya da "pazar simülatörü"
# olan market mekânlarının çevresindeki sokak/meydan karolarına karşılıklı iki sıra tenteli tezgâh kurulur.
# Her tezgâhın arkasında bir esnaf durur; ortadaki koridorda alışveriş yapan kalabalık gezinir,
# bazıları tezgâh önünde durup bakar. Yalnızca oyuncuya en yakın (250 m içi) pazar çizilir.
# Mantık değişmez (denetim ve tezgâh açma eskisi gibi E menüsünden); bu dosya yalnızca görüntü.
# Kapatmak için: ENABLED = false.

const ENABLED: bool = true
const BLOCK: bool = true                             # v26: tezgâhlar katı (oyuncu, araç, yaya içinden geçemez)
const PM = preload("res://world3d/props_mesh.gd")
const PT = preload("res://world3d/people_types.gd")
const PX_PER_M: float = 8.0
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const TILE_PX: float = 48.0
const TILE_M: float = 6.0
const MAX_TILES: int = 10
const NEAR_M: float = 250.0
const SHOPPER_VARS: Array = [2, 3, 0, 4, 2, 5]       # teyze ağırlıklı kalabalık
const SELLER_VAR: int = 7                            # beyaz önlüklü esnaf
const TENTS: Array = [Color(0.85, 0.2, 0.18), Color(0.15, 0.45, 0.8), Color(0.95, 0.75, 0.15),
	Color(0.2, 0.6, 0.3), Color(0.92, 0.92, 0.9), Color(0.9, 0.45, 0.15)]

var w                                                # world3d.gd
var _stall_mm: MultiMeshInstance3D
var _crate_mm: MultiMeshInstance3D
var _ppl: Dictionary = {}                            # varyant → MultiMeshInstance3D
var _pazars: Array = []                              # venue indeksleri
var _pazar_region: String = ""
var _layouts: Dictionary = {}                        # venue indeksi → {"stalls", "crates", "people"}
var _cur: int = -1
var _t: float = 0.0
var _clock: float = 0.0
var _ym = null                                       # v130 F1b-2: yakındaki pazarcı/müşteri iskeletli modelle (yaya_model3d)


func setup(world) -> void:
	w = world
	if not ENABLED:
		return
	_stall_mm = _mm(PM.stall(), w.veh_mat)
	_crate_mm = _mm(PM.crates(), w.veh_mat)
	var vars: Array = SHOPPER_VARS.duplicate()
	vars.append(SELLER_VAR)
	for v in vars:
		if _ppl.has(v):
			continue
		var sm: ShaderMaterial = ShaderMaterial.new()
		sm.shader = preload("res://world3d/people.gdshader")
		_ppl[v] = _mm(PT.build(int(v)), sm)
	_ym = preload("res://world3d/yaya_model3d.gd").new()
	add_child(_ym)


func _mm(mesh: Mesh, mat: Material) -> MultiMeshInstance3D:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 0
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.visible = false
	add_child(mmi)
	return mmi


func reset() -> void:
	_layouts.clear()
	_pazar_region = ""
	_cur = -1
	_show(false)


func _show(on: bool) -> void:
	if _stall_mm == null:
		return
	if not on and not Game.blocked_rects.is_empty():
		Game.set_blockers([])
	_stall_mm.visible = on
	_crate_mm.visible = on
	for v in _ppl:
		(_ppl[v] as MultiMeshInstance3D).visible = on
	if not on and _ym != null:
		_ym.hepsini_birak()


func _find_pazars() -> void:
	_pazars.clear()
	_pazar_region = Game.region
	for i in Game.venues.size():
		var v: Dictionary = Game.venues[i]
		var nm: String = String(v.get("n", ""))
		if String(v.get("c", "")) != "market":
			continue
		if nm.contains("pazar simülatörü") or nm.ends_with("Pazarı"):
			_pazars.append(i)


static func _h(a: int, b: int) -> float:
	var x: float = sin(float(a) * 12.9898 + float(b) * 78.233) * 43758.5453
	return x - floor(x)


# Pazar yerleşimi: mekâna en yakın MAX_TILES sokak/meydan karosu, her karoda 2+2 karşılıklı tezgâh.
func _build_layout(vi: int) -> Dictionary:
	var c = w.city
	var vp: Vector2 = Game.venue_pos(Game.venues[vi])
	var tx: int = int(floor(vp.x / TILE_PX))
	var ty: int = int(floor(vp.y / TILE_PX))
	var cand: Array = []
	for dy in range(-4, 5):
		for dx in range(-4, 5):
			var t: int = c.t_at(tx + dx, ty + dy)
			if t == c.STREET or t == c.PLAZA:
				cand.append([dx * dx + dy * dy, Vector2i(tx + dx, ty + dy)])
	cand.sort_custom(func(a, b) -> bool: return int(a[0]) < int(b[0]))
	var stalls: Array = []                           # [Vector3, yaw, renk]
	var crates: Array = []
	var people: Array = []                           # [varyant, Vector3 taban, tür (0 esnaf, 1 bakan, 2 gezen), tohum, yaw]
	for n in mini(cand.size(), MAX_TILES):
		var tile: Vector2i = cand[n][1]
		var x0: float = float(tile.x) * TILE_M
		var z0: float = float(tile.y) * TILE_M
		for row in 2:
			var z: float = z0 + (1.2 if row == 0 else 4.8)
			var yaw: float = PI if row == 0 else 0.0      # tezgâhın önü koridora (karonun ortası) bakar
			var front: float = 1.0 if row == 0 else -1.0
			for col in 2:
				var x: float = x0 + (1.5 if col == 0 else 4.5)
				var hh: float = _h(tile.x * 4 + row * 2 + col, tile.y)
				var tent: Color = TENTS[int(hh * 60.0) % TENTS.size()]
				stalls.append([Vector3(x, 0.0, z), yaw, tent])
				# esnaf tezgâhın arkasında, koridora bakar
				people.append([SELLER_VAR, Vector3(x + (hh - 0.5) * 0.6, 0.0, z - front * 0.85), 0, int(hh * 997.0), yaw, stalls.size() - 1])
				if hh > 0.55:
					crates.append([Vector3(x + 1.05, 0.0, z - front * 0.2), yaw + 0.3])
				if hh < 0.45:
					# tezgâh önünde durup bakan müşteri
					var sv: int = SHOPPER_VARS[int(hh * 977.0) % SHOPPER_VARS.size()]
					people.append([sv, Vector3(x + (hh - 0.2) * 1.5, 0.0, z + front * 1.05), 1, int(hh * 541.0), yaw + PI, stalls.size() - 1])
		# koridorda gezinenler
		for k in 3:
			var hk: float = _h(tile.x + k * 31, tile.y * 3 + 7)
			var sv2: int = SHOPPER_VARS[int(hk * 613.0) % SHOPPER_VARS.size()]
			people.append([sv2, Vector3(x0 + 3.0, 0.0, z0 + 2.4 + hk * 1.2), 2, int(hk * 7919.0) + k, 0.0])
	return {"stalls": stalls, "crates": crates, "people": people}


func _activate(vi: int) -> void:
	if not _layouts.has(vi):
		_layouts[vi] = _build_layout(vi)
	var lay: Dictionary = _layouts[vi]
	var st: Array = lay["stalls"]
	var mm: MultiMesh = _stall_mm.multimesh
	mm.instance_count = st.size()
	for i in st.size():
		var s: Array = st[i]
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(s[1])), _lift(s[0])))   # v56 yokuş
		var tc: Color = s[2]
		mm.set_instance_custom_data(i, Color(tc.r, tc.g, tc.b, 1.0))
	var cr: Array = lay["crates"]
	var mm2: MultiMesh = _crate_mm.multimesh
	mm2.instance_count = cr.size()
	for j in cr.size():
		var q: Array = cr[j]
		mm2.set_instance_transform(j, Transform3D(Basis(Vector3.UP, float(q[1])), _lift(q[0])))
		mm2.set_instance_custom_data(j, Color(0.62, 0.45, 0.25, 1.0))
	var counts: Dictionary = {}
	for v in _ppl:
		counts[v] = 0
	for p in lay["people"]:
		var pv: int = int(p[0])
		counts[pv] = int(counts[pv]) + 1
	for v2 in _ppl:
		(_ppl[v2] as MultiMeshInstance3D).multimesh.instance_count = int(counts[v2])
	_cur = vi
	_show(true)
	if BLOCK:
		# tezgâh ayak izi (1.8 x 0.9 m + pay) dünya pikselinde; oyuncu o an içindeyse o tezgâh atlanır
		var me: Vector2 = w.main.player.position
		var rects: Array = []
		for s2 in st:
			var sp: Vector3 = s2[0]
			var r: Rect2 = Rect2(sp.x * PX_PER_M - 8.0, sp.z * PX_PER_M - 4.5, 16.0, 9.0)
			if not r.grow(6.0).has_point(me):
				rects.append(r)
		Game.set_blockers(rects)


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null or w.city == null or w.city._w == 0:
		return
	if not Game.paused:
		_clock += delta
	_t -= delta
	if _t <= 0.0:
		_t = 1.0
		if _pazar_region != Game.region:
			reset()
			_find_pazars()
		var h: float = Game.hour()
		var open: bool = Game.weekday() >= 5 and h >= 7.0 and h < 19.0
		var best: int = -1
		if open:
			var me: Vector2 = w.main.player.position
			var bd: float = NEAR_M * PX_PER_M
			for vi in _pazars:
				var d: float = Game.venue_pos(Game.venues[vi]).distance_to(me)
				if d < bd:
					bd = d
					best = int(vi)
		if best < 0:
			if _cur >= 0:
				_cur = -1
				_show(false)
		elif best != _cur:
			_activate(best)
	if _cur >= 0:
		_update_people()


func _update_people() -> void:
	var lay: Dictionary = _layouts[_cur]
	var slots: Dictionary = {}
	for v in _ppl:
		slots[v] = 0
	var ppl: Array = lay["people"]
	var me: Vector3 = w.p3(w.main.player.position, 0.0)
	if _ym != null:
		_ym.basla(get_process_delta_time())
	for i in ppl.size():
		var p: Array = ppl[i]
		var pv: int = int(p[0])
		var mm: MultiMesh = (_ppl[pv] as MultiMeshInstance3D).multimesh
		var slot: int = int(slots[pv])
		slots[pv] = slot + 1
		var sd: int = int(p[3])
		var base: Vector3 = p[1]
		var pos: Vector3 = base
		var yaw: float = float(p[4])
		var walking: bool = false
		var kind: int = int(p[2])
		if kind == 2:
			# koridorda ileri geri ağır ağır yürü, ara ara dur (pazarda acele eden olmaz)
			var sp: float = 0.12 + float(sd % 7) * 0.015
			var ph: float = _clock * sp + float(sd % 100) * 0.37
			var cyc: float = sin(ph)
			pos.x = base.x + cyc * 2.6
			var vel: float = cos(ph)
			walking = absf(vel) > 0.25
			yaw = -PI * 0.5 if vel > 0.0 else PI * 0.5      # +x yönüne giderken -Z modeli +x'e çevir
			if not walking:
				yaw = (PI if (sd % 2) == 0 else 0.0)        # durunca bir tezgâha bakar
		elif kind == 1:
			yaw += sin(_clock * 0.3 + float(sd)) * 0.4     # tezgâhı süzüyor
		var dur_kip: String = "sat" if kind == 0 else "dur"
		var yuru_kip: String = "yuru"
		if w.pazar_tepki != null and p.size() > 5:
			# v131 F3b: tutanaklı tezgâhın esnafı toplanıp gider, müşterisi dağılır; itibar düşükse el sallanmaz
			var ov: Dictionary = w.pazar_tepki.kisi(int(p[5]), kind, pos, yaw)
			if not ov.is_empty():
				if bool(ov.get("gizli", false)):
					mm.set_instance_transform(slot, Transform3D(Basis.from_scale(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0)))
					continue
				pos = ov["pos"]
				yaw = float(ov["yaw"])
				walking = bool(ov["yuru"])
				if walking:
					yuru_kip = String(ov["kip"])
				else:
					dur_kip = String(ov["kip"])
		var b: Basis = Basis(Vector3.UP, yaw)
		var sc: float = PT.scale_of(pv)
		if sc != 1.0:
			b = b.scaled(Vector3(sc, sc, sc))
		var wp: Vector3 = _lift(pos)
		if _ym != null:
			# v130: yakındaysa model; esnaf durunca mal gösterip el sallar, gezen 0.5 m/s civarı yürür
			var hv: Vector2 = Vector2(4.0, 0.0) if walking else Vector2.ZERO
			if _ym.ciz(i, pv, wp, yaw, hv, wp.distance_to(me), yuru_kip, dur_kip):
				mm.set_instance_transform(slot, Transform3D(Basis.from_scale(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0)))
				continue
		mm.set_instance_transform(slot, Transform3D(b, wp))
		var a: float = float(sd % 100) / 200.0 + (0.5 if walking else 0.0)
		var th: int = (sd / 60) % 20
		if (pv == 2 or pv == 3) and sd % 5 != 0:
			th = 12 + th % 4                                 # teyze/amca: gri saç
		mm.set_instance_custom_data(slot, Color(float(sd % 10) / 255.0, float((sd / 10) % 6) / 255.0,
			float(th) / 255.0, a))
	if _ym != null:
		_ym.bitir()


# v56: tezgâh, kasa ve pazarcı yokuşta zemine otursun.
static func _lift(v: Vector3) -> Vector3:
	return Vector3(v.x, v.y + TR.at(v.x, v.z), v.z)

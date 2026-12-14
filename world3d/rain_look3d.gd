extends Node3D
# Yağmur görünümü: yağmur başlayınca "ıslaklık" (wet) 0→1 yavaşça artar, durunca kurur.
# - Zemin koyulaşır, yer yer gökyüzünü yansıtan su birikintileri (city.gdshader `wet`).
# - Gökyüzü griye döner, güneş zayıflar, sis koyulaşır (world3d günışığını her kare yazar; bu düğüm
#   onun çocuğu olduğu için ondan sonra işler ve üstüne uygular).
# - Yayaların ~%30'u şemsiye taşır (tek MultiMesh, kişi başı renk).
# Kapatmak için: ENABLED = false.

const ENABLED: bool = true
const PX_PER_M: float = 8.0
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const PT = preload("res://world3d/people_types.gd")
const CULL_M: float = 170.0
const UMB_COLS: Array = [Color(0.08, 0.08, 0.1), Color(0.12, 0.16, 0.35), Color(0.6, 0.12, 0.12),
	Color(0.15, 0.35, 0.22), Color(0.5, 0.45, 0.12), Color(0.45, 0.2, 0.45), Color(0.3, 0.3, 0.32)]

var w                                    # world3d.gd
var wet: float = 0.0
var _umb: MultiMeshInstance3D
var _who: PackedInt32Array = PackedInt32Array()   # şemsiyeli yaya indeksleri
var _n_peds: int = -1
var _region: String = ""
var _player_umb: MeshInstance3D = null    # v28: Trendoş şemsiyesi (has_semsiye) oyuncunun elinde


func setup(world) -> void:
	w = world
	if not ENABLED:
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var canopy: CylinderMesh = CylinderMesh.new()
	canopy.top_radius = 0.04
	canopy.bottom_radius = 0.62
	canopy.height = 0.32
	canopy.radial_segments = 8
	canopy.rings = 1
	var stick: CylinderMesh = CylinderMesh.new()
	stick.top_radius = 0.018
	stick.bottom_radius = 0.018
	stick.height = 0.95
	stick.radial_segments = 5
	stick.rings = 1
	# sap sağ elden (yan, 1.05 m) başın üstüne çıkar, kubbe başın biraz üstünde
	st.append_from(canopy, 0, Transform3D(Basis.IDENTITY, Vector3(0.12, 2.12, 0.0)))
	st.append_from(stick, 0, Transform3D(Basis(Vector3.FORWARD, 0.12), Vector3(0.18, 1.55, 0.0)))
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = st.commit()
	mm.instance_count = 0
	_umb = MultiMeshInstance3D.new()
	_umb.multimesh = mm
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.4
	_umb.material_override = mat
	_umb.visible = false
	add_child(_umb)


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null:
		return
	var raining: bool = bool(w.main.weather.raining)
	var target: float = 1.0 if raining else 0.0
	wet = move_toward(wet, target, delta / (12.0 if raining else 40.0))   # çabuk ıslanır, yavaş kurur
	if w.city != null and w.city.material != null:
		w.city.material.set_shader_parameter("wet", wet)
	if wet > 0.001:
		_apply_sky()
	_update_umbrellas(raining)
	var walking: bool = not bool(w.main.car.driving) and not bool(w.main.on_scooter)
	var want: bool = raining and wet > 0.3 and walking and Game.flags.has("has_semsiye")
	if want:
		_ensure_player_umb()
	if _player_umb != null and is_instance_valid(_player_umb):
		_player_umb.visible = want


# Oyuncu modeli kahraman değişince yeniden kurulur (player_root silinir); şemsiye her seferinde yeniden takılır.
func _ensure_player_umb() -> void:
	if _umb == null or w.player_root == null:
		return
	if _player_umb != null and is_instance_valid(_player_umb) and _player_umb.get_parent() == w.player_root:
		return
	_player_umb = MeshInstance3D.new()
	_player_umb.mesh = _umb.multimesh.mesh
	var pm: StandardMaterial3D = StandardMaterial3D.new()
	pm.albedo_color = Color(0.1, 0.32, 0.6)                # zabıta laciverti
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	pm.roughness = 0.4
	_player_umb.material_override = pm
	_player_umb.position = Vector3(0.0, 0.08, 0.0)          # zabıta modeli yayadan biraz uzun
	w.player_root.add_child(_player_umb)


func _apply_sky() -> void:
	var k: float = wet * 0.85
	var top: Color = w.sky_mat.sky_top_color
	var hor: Color = w.sky_mat.sky_horizon_color
	var gt: float = (top.r + top.g + top.b) / 3.0
	var gh: float = (hor.r + hor.g + hor.b) / 3.0
	w.sky_mat.sky_top_color = top.lerp(Color(gt, gt, gt * 1.04) * 0.85, k)
	w.sky_mat.sky_horizon_color = hor.lerp(Color(gh, gh, gh * 1.03) * 0.9, k)
	w.sun.light_energy *= 1.0 - 0.6 * wet
	w.env.ambient_light_energy *= 1.0 - 0.15 * wet
	# v383: eski 0.0035 + 0.005*wet sağanakta 100 m'de manzaranın yarısını siliyordu (kullanıcı: "aşırı beyaz sis").
	# Şimdi kuru havada far_city ile aynı 0.0026, sağanakta 0.0046 → 100 m'de %37, 200 m'de %60 sis.
	preload("res://world3d/berrak_hava3d.gd").sis(w.env, wet)   # v465 derinlik sisi; kapalıysa v463 üstel (FOG_DENSITY + 0.0026*wet)


func _update_umbrellas(raining: bool) -> void:
	if _umb == null:
		return
	if wet < 0.4 or not raining:
		_umb.visible = false
		return
	var peds: Array = w.main.npcs.peds
	var n: int = peds.size()
	var mm: MultiMesh = _umb.multimesh
	if n != _n_peds or Game.region != _region:
		_n_peds = n
		_region = Game.region
		_who.clear()
		for i in n:
			if absi(hash(i * 104729 + 17)) % 10 < 3:
				_who.append(i)
		mm.instance_count = _who.size()
		for j in _who.size():
			mm.set_instance_color(j, UMB_COLS[absi(hash(_who[j] * 31)) % UMB_COLS.size()])
	_umb.visible = true
	var me: Vector3 = _p3(w.main.player.position)
	var late: bool = Game.hour() < 6.0
	var hidden: Transform3D = Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0))
	for j in _who.size():
		var i: int = _who[j]
		if i >= n:
			mm.set_instance_transform(j, hidden)
			continue
		var pos: Vector3 = _p3(peds[i]["p"])
		if pos.distance_to(me) > CULL_M or (late and i % 5 > 1):
			mm.set_instance_transform(j, hidden)
			continue
		var v: Vector2 = peds[i]["v"]
		var yaw: float = atan2(-v.x, -v.y) if v.length() > 0.1 else float(i)
		var b: Basis = Basis(Vector3.UP, yaw)
		var sc: float = PT.scale_of(w._ped_var[i]) if i < w._ped_var.size() else 1.0
		if sc != 1.0:
			b = b.scaled(Vector3(sc, sc, sc))
		mm.set_instance_transform(j, Transform3D(b, pos))


static func _p3(p: Vector2) -> Vector3:
	return Vector3(p.x / PX_PER_M, TR.at(p.x / PX_PER_M, p.y / PX_PER_M), p.y / PX_PER_M)   # v56 yokuş

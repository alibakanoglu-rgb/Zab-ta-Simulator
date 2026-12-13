extends Node3D
# v46 H8b: Gece ayrıntısı (world3d.gd kurar).
#  - Vitrin ışığı: yakındaki dükkân tabelalarının (shop_signs3d) önünde kaldırıma ve yol kenarına düşen sıcak ışık
#    lekesi (toplamalı, ışıksız dörtgen; gece yoğunlaşır, yağmurda biraz daha parlak).
#  - Neon titremesi: bazı dükkânların tabelası arada bir kısa kısa söner-yanar (adına bağlı, hep aynı dükkânlar).
#  - Simge yapı aydınlatması: cami, kule, saray gibi yapılar gece altın sarısı projektörle aydınlanır.
#  - Refüj direkleri de ışık havuzu verir (atmosphere3d MED_LIGHTS, medians3d.lamps).
# KAPATMA: ENABLED = false → v45 gecesi (refüj ışığı için atmosphere3d.gd MED_LIGHTS).

const ENABLED: bool = true
const POOLS: int = 24
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const FLOOD: Color = Color(1.0, 0.8, 0.5)
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")   # v254 kesintide tabela/vitrin söner (EKES.TABELA)
const TS = preload("res://world3d/tabela_saat3d.gd")   # v317 kapanış saatinde tabela söner (TS.sonuk = kesinti + saat)

var w                                       # world3d.gd
var _mm: MultiMesh
var _mmi: MultiMeshInstance3D
var _pool_mat: ShaderMaterial
var _dark: StandardMaterial3D
var _flick: Dictionary = {}                 # slot indeksi → {"t": kalan, "on": bool, "n": kalan geçiş}
var _lm_count: int = -1
var _lm_mats: Array = []
var _t: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float k = 0.0;
void fragment() {
	vec2 q = (UV - vec2(0.5, 0.0)) * vec2(2.0, 1.0);   // y=0 cephe, y=1 yol
	float r = length(vec2(q.x * 0.9, q.y * 1.1));
	float a = clamp(1.0 - r, 0.0, 1.0);
	a = a * a * (0.6 + 0.4 * (1.0 - UV.y));
	ALBEDO = vec3(1.0, 0.72, 0.4) * a * k * COLOR.a;
}
"""
	_pool_mat = ShaderMaterial.new()
	_pool_mat.shader = sh
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(5.0, 2.4)                 # x: cephe boyunca, z: dışa doğru (kaldırım 1.4 m + bordür ötesi biraz)
	pm.center_offset = Vector3(0.0, 0.0, 1.2)   # kenarı cephede
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = pm
	_mm.instance_count = POOLS
	_mm.visible_instance_count = 0
	_mmi = MultiMeshInstance3D.new()
	_mmi.multimesh = _mm
	_mmi.material_override = _pool_mat
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mmi)
	_dark = StandardMaterial3D.new()
	_dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_dark.albedo_color = Color(0.02, 0.02, 0.03, 0.82)
	_dark.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func _process(delta: float) -> void:
	if not ENABLED or w == null or _mm == null:
		return
	var nk: float = float(w.night_k)
	var on: float = clampf((nk - 0.35) / 0.4, 0.0, 1.0)
	var wet: float = 0.0
	if w.main != null and w.main.weather != null and bool(w.main.weather.raining):
		wet = 1.0
	_pool_mat.set_shader_parameter("k", on * (0.55 + 0.35 * wet))
	_flicker(delta, on > 0.2)
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	_update_pools(on > 0.01)
	_update_landmarks(on)


# Vitrin ışığı lekeleri: shop_signs3d'nin o an gösterdiği cephe tabelaları (ayaklı tabelalar hariç).
func _update_pools(goster: bool) -> void:
	var ss = w.shop_signs
	if not goster or ss == null:
		_mm.visible_instance_count = 0
		return
	var n: int = 0
	for i in ss._slots.size():
		if n >= POOLS:
			break
		var slot: Array = ss._slots[i]
		var root: Node3D = slot[0]
		if not root.visible:
			continue
		var l2: Label3D = slot[3]
		if l2 != null and l2.visible:
			continue                                  # ayaklı tabela: önünde vitrin yok
		if TS.sonuk(root):
			continue                                  # v254 elektrik kesintisi / v317 dükkân kapandı
		var yaw: float = root.rotation.y
		var out: Vector3 = Vector3(sin(yaw), 0.0, cos(yaw))
		var base: Vector3 = Vector3(root.position.x, 0.17 + TR.at(root.position.x, root.position.z), root.position.z) - out * 0.1   # v56
		var b: Basis = Basis(Vector3.UP, yaw)
		_mm.set_instance_transform(n, Transform3D(b, base))
		var lab: Label3D = slot[2]
		var kf: float = 0.75 + 0.25 * float(absi(hash(lab.text)) % 100) / 100.0
		_mm.set_instance_color(n, Color(1, 1, 1, kf))
		n += 1
	_mm.visible_instance_count = n


# Neon titremesi: adı karmasına göre seçilmiş tabelalar kısa söner-yanar (karartma örtüsüyle).
func _flicker(delta: float, night: bool) -> void:
	var ss = w.shop_signs
	if ss == null:
		return
	for i in ss._slots.size():
		var slot: Array = ss._slots[i]
		var root: Node3D = slot[0]
		var mi: MeshInstance3D = slot[1]
		var lab: Label3D = slot[2]
		if night and root.visible and TS.sonuk(root):
			mi.material_overlay = _dark              # v254 elektrik kesintisi / v317 kapanış saati: tabela sönük
			lab.modulate.a = 0.3
			_flick.erase(i)
			continue
		var chosen: bool = night and root.visible and absi(hash(lab.text)) % 5 == 0
		if not chosen:
			if mi.material_overlay != null:
				mi.material_overlay = null
				lab.modulate.a = 1.0
			_flick.erase(i)
			continue
		var f: Dictionary = _flick.get(i, {"t": randf_range(1.0, 6.0), "on": true, "n": 0})
		f["t"] = float(f["t"]) - delta
		if float(f["t"]) <= 0.0:
			if int(f["n"]) > 0:
				f["on"] = not bool(f["on"])
				f["n"] = int(f["n"]) - 1
				f["t"] = randf_range(0.04, 0.13)
			else:
				if not bool(f["on"]):
					f["on"] = true
				if randf() < 0.5:
					f["n"] = 2 + randi() % 5             # titreme patlaması
					f["t"] = randf_range(0.05, 0.1)
				else:
					f["t"] = randf_range(2.0, 7.0)
		_flick[i] = f
		var lit: bool = bool(f["on"])
		mi.material_overlay = null if lit else _dark
		lab.modulate.a = 1.0 if lit else 0.35


# Simge yapılara gece projektör ışığı (landmarks.gd her parçaya ayrı StandardMaterial3D verir).
func _update_landmarks(on: float) -> void:
	var lm = w.landmarks
	if lm == null:
		return
	var cnt: int = lm.get_child_count() + absi(hash(Game.region)) % 1000 * 100000
	if cnt != _lm_count:
		_lm_count = cnt
		_lm_mats = []
		for c in lm.get_children():
			var mi: MeshInstance3D = c as MeshInstance3D
			if mi == null or mi.is_queued_for_deletion():
				continue
			var m: StandardMaterial3D = mi.material_override as StandardMaterial3D
			if m == null:
				continue
			m.emission_enabled = true
			m.emission = m.albedo_color * FLOOD
			m.emission_energy_multiplier = 0.0
			_lm_mats.append(m)
	for m in _lm_mats:
		(m as StandardMaterial3D).emission_energy_multiplier = on * 0.55

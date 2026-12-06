extends Node3D
# v199 D-GRAFİK (h): Gece ışık konileri (sahte hacimsel ışık; world3d.gd kurar).
#  - Sokak lambaları: kameraya en yakın lambaların başından kaldırıma inen yumuşak ışık konisi. city3d._lamp ile
#    aynı yer (atmosphere3d._update_lamps tarama kuralı). Koni toplamalı ve ışıksız: kenarları bakış açısıyla
#    yumuşar (silüet kaybolur), lambaya yakın parlak, yere doğru söner; kameraya çok yakın ya da uzaktaysa söner.
#  - Yağmurda/sisli havada koniler belirginleşir (havada su zerreciği); gün batımında yavaş yavaş belirir.
#  - Oyuncu aracı: gece iki far hüzmesi (aracın önünde yola doğru uzanan ince koni); yağmurda daha belirgin.
#  - Kalite: Düşük'te kapalı, Orta 20, Yüksek 36 koni. Yüksek'te hacimsel sis zaten ışığı biraz gösterdiği için koni %30 hafif.
#  - v268: cadde refüjündeki çift kollu aydınlatma direklerinin iki başından da şeritlere inen uzun, geniş koni (7,5 m);
#    kesinti alanında söner. Orta 8, Yüksek 14 baş.
# KAPATMA: ENABLED = false → koni yok (lambalar eskisi gibi yalnız ışık havuzu verir). Yalnız farlar: FAR = false.
#   Yalnız refüj direkleri: REFUJ = false.

const ENABLED: bool = true
const FAR: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")   # v245
const T_STREET: int = 1
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const ADET: Array = [0, 20, 36]
const BOY: float = 4.9                       # lamba başı (5.0 m) → kaldırım
const FAR_BOY: float = 11.0
const FAR_ACI: float = PI * 0.5 - 0.07       # x ekseni dönüşü: koni ileri ve hafif aşağı
const REFUJ: bool = true
const MED = preload("res://world3d/medians3d.gd")
const R_ADET: Array = [0, 8, 14]
const R_BOY: float = 7.4                     # refüj lamba başı (7,55 m) → asfalt
const R_UZAK: float = 55.0

var w = null
var _mm: MultiMesh = null
var _mat: ShaderMaterial = null
var _far_mat: ShaderMaterial = null
var _far: Array = []
var _tara: float = 0.0
var _mm_r: MultiMesh = null
var _r_mat: ShaderMaterial = null


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float k = 0.0;
uniform float boy = 4.9;
uniform float uzak = 60.0;
uniform vec3 renk : source_color = vec3(1.0, 0.8, 0.55);
varying float hy;
varying float kd;
void vertex() {
	hy = clamp(VERTEX.y / boy + 0.5, 0.0, 1.0);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	kd = distance(wp, CAMERA_POSITION_WORLD);
}
void fragment() {
	float rim = abs(dot(normalize(NORMAL), VIEW));
	float a = rim * rim * (3.0 - 2.0 * rim);
	a *= pow(hy, 1.6) * 0.85 + 0.15 * hy;
	a *= smoothstep(1.2, 4.5, kd) * (1.0 - smoothstep(uzak * 0.7, uzak, kd));
	ALBEDO = renk * a * k * COLOR.a;
}
"""
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("boy", BOY)
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.2
	cm.bottom_radius = 2.4
	cm.height = BOY
	cm.radial_segments = 18
	cm.rings = 1
	cm.cap_top = false
	cm.cap_bottom = false
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = cm
	_mm.instance_count = ADET[2]
	_mm.visible_instance_count = 0
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = _mm
	mmi.material_override = _mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.custom_aabb = AABB(Vector3(-100000.0, -1000.0, -100000.0), Vector3(200000.0, 2000.0, 200000.0))
	add_child(mmi)
	if REFUJ:
		_r_mat = _mat.duplicate() as ShaderMaterial
		_r_mat.set_shader_parameter("boy", R_BOY)
		_r_mat.set_shader_parameter("uzak", 75.0)
		_r_mat.set_shader_parameter("renk", Color(1.0, 0.86, 0.62))      # sodyum yerine biraz daha beyaz LED armatür
		var rm: CylinderMesh = CylinderMesh.new()
		rm.top_radius = 0.28
		rm.bottom_radius = 3.1
		rm.height = R_BOY
		rm.radial_segments = 18
		rm.rings = 1
		rm.cap_top = false
		rm.cap_bottom = false
		_mm_r = MultiMesh.new()
		_mm_r.transform_format = MultiMesh.TRANSFORM_3D
		_mm_r.use_colors = true
		_mm_r.mesh = rm
		_mm_r.instance_count = R_ADET[2]
		_mm_r.visible_instance_count = 0
		var rmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		rmi.multimesh = _mm_r
		rmi.material_override = _r_mat
		rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rmi.custom_aabb = AABB(Vector3(-100000.0, -1000.0, -100000.0), Vector3(200000.0, 2000.0, 200000.0))
		add_child(rmi)
	if FAR and w.get("car_root") != null:
		_far_mat = _mat.duplicate() as ShaderMaterial
		_far_mat.set_shader_parameter("boy", FAR_BOY)
		_far_mat.set_shader_parameter("uzak", 80.0)
		_far_mat.set_shader_parameter("renk", Color(0.92, 0.95, 1.0))
		var fm: CylinderMesh = CylinderMesh.new()
		fm.top_radius = 0.09
		fm.bottom_radius = 1.6
		fm.height = FAR_BOY
		fm.radial_segments = 14
		fm.rings = 1
		fm.cap_top = false
		fm.cap_bottom = false
		var ust: Vector3 = Vector3(0.0, cos(FAR_ACI), sin(FAR_ACI))     # koninin dar ucu yönü (araç yerelinde)
		for sx in [-0.62, 0.62]:
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.mesh = fm
			mi.material_override = _far_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var fener: Vector3 = Vector3(float(sx), 0.72, -2.25)      # far camı (car_beam 0.9 m, -2.5 m)
			mi.transform = Transform3D(Basis(Vector3.RIGHT, FAR_ACI), fener - ust * FAR_BOY * 0.5)
			mi.visible = false
			(w.car_root as Node3D).add_child(mi)
			_far.append(mi)


func _kalite() -> int:
	if w.atmo != null and w.atmo.get("quality") != null:
		return clampi(int(w.atmo.quality), 0, 2)
	return 1


func _process(delta: float) -> void:
	if not ENABLED or w == null or _mm == null:
		return
	var nk: float = float(w.night_k)
	var on: float = clampf((nk - 0.32) / 0.4, 0.0, 1.0)
	var q: int = _kalite()
	var yagmur: bool = w.main != null and w.main.get("weather") != null and bool(w.main.weather.raining)
	var hava: float = 1.7 if yagmur else 1.0
	var hafif: float = 0.7 if q >= 2 else 1.0
	_mat.set_shader_parameter("k", on * 0.16 * hava * hafif)
	if _r_mat != null:
		_r_mat.set_shader_parameter("k", on * 0.12 * hava * hafif)
	# farlar: oyuncu araç kullanırken ve gece
	var surus: bool = w.main != null and w.main.get("car") != null and bool(w.main.car.driving)
	var far_on: bool = surus and on > 0.05 and q > 0
	for mi in _far:
		(mi as MeshInstance3D).visible = far_on
	if _far_mat != null and far_on:
		_far_mat.set_shader_parameter("k", on * 0.11 * hava * hafif)
	if on <= 0.01 or q == 0:
		_mm.visible_instance_count = 0
		if _mm_r != null:
			_mm_r.visible_instance_count = 0
		return
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 0.45
	_yerlestir(ADET[q])
	if _mm_r != null:
		_refuj(int(R_ADET[q]))


# v268: kameraya en yakın refüj lamba başları (medians3d.lamp_heads), kesinti alanı hariç.
func _refuj(n: int) -> void:
	if w.cam == null:
		_mm_r.visible_instance_count = 0
		return
	var cp: Vector3 = w.cam.global_position
	var aday: Array = []
	for h in MED.lamp_heads:
		var hp: Vector3 = h
		var d2: float = Vector2(hp.x - cp.x, hp.z - cp.z).length_squared()
		if d2 > R_UZAK * R_UZAK:
			continue
		if EKES.karanlik(Vector2(hp.x, hp.z)):
			continue
		aday.append([d2, hp])
	aday.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	var say: int = mini(n, aday.size())
	for i in say:
		var hp2: Vector3 = aday[i][1]
		var y0: float = TR.at(hp2.x, hp2.z)
		_mm_r.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(i) * 0.7), Vector3(hp2.x, y0 + hp2.y - R_BOY * 0.5, hp2.z)))
		_mm_r.set_instance_color(i, Color(1, 1, 1, 0.8 + 0.2 * float((i * 37) % 10) / 10.0))
	_mm_r.visible_instance_count = say


# Kameraya en yakın sokak lambaları (atmosphere3d ile aynı kural: (tx*7 + ty*3) % 4 == 0, yanında bina olan kaldırım).
func _yerlestir(n: int) -> void:
	var city = w.city
	if city == null or w.cam == null:
		_mm.visible_instance_count = 0
		return
	var cp: Vector3 = w.cam.global_position
	var ctx: int = int(floor(cp.x / 6.0))
	var cty: int = int(floor(cp.z / 6.0))
	var bulunan: Array = []
	for ty in range(cty - 10, cty + 11):
		for tx in range(ctx - 10, ctx + 11):
			if (tx * 7 + ty * 3) % 4 != 0:
				continue
			if EKES.karanlik_karo(tx, ty):          # v245 elektrik kesintisi: lamba sönük
				continue
			var t: int = city.t_at(tx, ty)
			if t != T_STREET and t != T_ROAD:
				continue
			for s in 4:
				var nv: Vector2i = NB[s]
				if not city._is_build(city.t_at(tx + nv.x, ty + nv.y)):
					continue
				var p: Vector3 = Vector3(float(tx) * 6.0 + 3.0, 0.0, float(ty) * 6.0 + 3.0)
				match s:
					0:
						p.x = float(tx) * 6.0 + 1.9
					1:
						p.x = float(tx) * 6.0 + 4.1
					2:
						p.z = float(ty) * 6.0 + 1.9
					3:
						p.z = float(ty) * 6.0 + 4.1
				bulunan.append([cp.distance_squared_to(Vector3(p.x, cp.y, p.z)), p, tx * 31 + ty * 17 + s])
	bulunan.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	var say: int = mini(n, bulunan.size())
	for i in say:
		var e: Array = bulunan[i]
		var p2: Vector3 = e[1]
		var y0: float = TR.at(p2.x, p2.z)
		_mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(int(e[2]) % 7) * 0.4), Vector3(p2.x, y0 + 5.0 - BOY * 0.5, p2.z)))
		var tohum: int = absi(int(e[2]) * 7919) % 100
		_mm.set_instance_color(i, Color(1, 1, 1, 0.75 + 0.25 * float(tohum) / 100.0))
	_mm.visible_instance_count = say

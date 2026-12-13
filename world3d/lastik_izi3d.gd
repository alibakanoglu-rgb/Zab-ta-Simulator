extends Node3D
# v398 A1-c kalan: lastik izi. Zabıta aracı el freniyle ya da savrularak (yanal kayma > ~2.5 m/s) giderken arka
# tekerlerin altında asfalta koyu iz bırakır; 22 cm genişlik (lastik), 40 cm'lik parçalar. Halka tampon: en çok
# 360 parça, eskiler sırayla yerini yenilere bırakır; iz 90 saniyede silikleşir (shader yaşa göre soldurur).
# v399: lastik cıyaklaması (sfx/lastik.wav, Python+numpy ile üretildi): kayarken döngüde çalar, kaymanın gücüyle
#  yükselir, hızla perdesi biraz artar; kayma bitince 0.25 sn'de söner. Yalnız ses: SES = false.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const ADET: int = 360
const ADIM_PX: float = 3.2               # 40 cm'de bir parça
const OMUR: float = 90.0
const SES: bool = true

var w = null
var _mm: MultiMesh = null
var _mat: ShaderMaterial = null
var _i: int = 0
var _son: Array = [Vector2.INF, Vector2.INF]
var _t: float = 0.0
var _ses: AudioStreamPlayer = null
var _ses_k: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
uniform float simdi = 0.0;
uniform float omur = 90.0;
varying float yas;
varying float koyu;   // v439: INSTANCE_CUSTOM fragment'te okunamaz (shader derlenmiyordu, iz hiç görünmüyordu)
void vertex() {
	yas = simdi - INSTANCE_CUSTOM.r;
	koyu = INSTANCE_CUSTOM.g;
}
void fragment() {
	float kenar = 1.0 - smoothstep(0.35, 0.5, abs(UV.x - 0.5));
	float a = 0.55 * kenar * (1.0 - smoothstep(omur * 0.4, omur, yas)) * koyu;
	ALBEDO = vec3(0.04, 0.04, 0.045);
	ALPHA = a;
}
"""
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("omur", OMUR)
	var pl: PlaneMesh = PlaneMesh.new()
	pl.size = Vector2(0.22, 0.42)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = pl
	_mm.instance_count = ADET
	var gizli: Transform3D = Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0))
	for i in ADET:
		_mm.set_instance_transform(i, gizli)
		_mm.set_instance_custom_data(i, Color(-1000.0, 0.0, 0.0, 0.0))
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-100000.0, -1000.0, -100000.0), Vector3(200000.0, 2000.0, 200000.0))
	add_child(mi)
	if SES and ResourceLoader.exists("res://sfx/lastik.wav"):
		var st: AudioStreamWAV = load("res://sfx/lastik.wav")
		if st != null:
			st.loop_mode = AudioStreamWAV.LOOP_FORWARD
			st.loop_begin = 0
			st.loop_end = int(st.get_length() * st.mix_rate)
			_ses = AudioStreamPlayer.new()
			_ses.stream = st
			_ses.volume_db = -60.0
			add_child(_ses)


func _process(delta: float) -> void:
	_t += delta
	_mat.set_shader_parameter("simdi", _t)
	if w == null or w.main == null:
		return
	var car = w.main.car
	if car == null or not bool(car.driving) or not car.get("kayma") is Vector2:
		_son = [Vector2.INF, Vector2.INF]
		_ses_ayarla(0.0, 1.0, delta)
		return
	var ky: Vector2 = car.kayma
	var kayiyor: bool = ky.length() > 20.0 or (bool(car.el_freni) and absf(float(car.speed)) > 30.0)
	var sg: float = clampf(ky.length() / 90.0 + (0.45 if bool(car.el_freni) and absf(float(car.speed)) > 30.0 else 0.0), 0.0, 1.0) if kayiyor else 0.0
	_ses_ayarla(sg, 0.9 + clampf(absf(float(car.speed)) / 240.0, 0.0, 1.0) * 0.25, delta)
	if not kayiyor:
		_son = [Vector2.INF, Vector2.INF]
		return
	var fwd: Vector2 = Vector2.UP.rotated(float(car.rotation))
	var yan: Vector2 = fwd.orthogonal()
	var guc: float = clampf(ky.length() / 80.0 + (0.5 if bool(car.el_freni) else 0.0), 0.35, 1.0)
	for s in 2:
		var p: Vector2 = Vector2(car.position) - fwd * 11.0 + yan * (6.0 if s == 0 else -6.0)
		var son: Vector2 = _son[s]
		if son == Vector2.INF:
			_son[s] = p
			continue
		var d: Vector2 = p - son
		if d.length() < ADIM_PX:
			continue
		var orta: Vector2 = (p + son) * 0.5
		var x: float = orta.x / 8.0
		var z: float = orta.y / 8.0
		var yon: float = atan2(d.x, d.y)
		var uz: float = d.length() / 8.0 / 0.42
		var b: Basis = Basis(Vector3.UP, yon) * Basis.from_scale(Vector3(1.0, 1.0, uz))
		_mm.set_instance_transform(_i, Transform3D(b, Vector3(x, TR.at(x, z) + 0.03, z)))
		_mm.set_instance_custom_data(_i, Color(_t, guc, 0.0, 0.0))
		_i = (_i + 1) % ADET
		_son[s] = p


func _ses_ayarla(hedef: float, perde: float, delta: float) -> void:
	if _ses == null:
		return
	_ses_k = move_toward(_ses_k, hedef, delta * 4.0)
	if _ses_k <= 0.01:
		if _ses.playing:
			_ses.stop()
		return
	if not _ses.playing:
		_ses.play()
	_ses.volume_db = linear_to_db(_ses_k * 0.7) + float(Sfx.fx_db)
	_ses.pitch_scale = perde

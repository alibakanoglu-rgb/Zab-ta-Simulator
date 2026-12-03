extends Node3D
# v226 D-GRAFİK (h devamı): Güneş lens parlaması (GTA'daki "kameraya vuran güneş").
#  * Güneş ekrandayken çevresinde sıcak bir hale + yatay ince anamorfik çizgi, güneşten ekran ortasına uzanan hatta
#    beş renkli "hayalet" halka/disk (merceğin iç yansımaları).
#  * Örtme: tam ekran dörtgen, derinlik dokusunda güneşin ekran noktası ve çevresindeki 8 noktaya bakar; gökyüzü
#    (derinlik = 0, ters Z) görünmüyorsa parlama söner. Bina, ağaç, köprü, iç mekân duvarı güneşi örtünce kendiliğinden kaybolur;
#    güneş bir kornişin arkasından çıkarken yavaşça doğar.
#  * Gün ışığına bağlı: güneş enerjisi düşükse (gece, alacakaranlık sonu, yağmur bulutu) yok; gün batımında güneşin
#    rengini alır (turuncu). Ekran kenarına yaklaşınca söner.
#  * Kalite: Düşük kapalı, Orta yumuşak, Yüksek tam. Tek çizim çağrısı, piksel başına 9 derinlik okuması.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const BULUT_ON: bool = true                   # v234 bulut geçişinde kısılma (KAPATMA: false)
const GUC: Array = [0.0, 0.7, 1.0]

var w = null
var _mi: MeshInstance3D = null
var _mat: ShaderMaterial = null
var _k: float = 0.0
var _uv: Vector2 = Vector2(0.5, 0.5)


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec2 sun_uv = vec2(0.5);
uniform float k = 0.0;
uniform float aspect = 1.7778;
uniform vec3 renk : source_color = vec3(1.0, 0.9, 0.75);

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

float gok(vec2 uv) {
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		return 0.0;
	}
	return texture(depth_tex, uv).r <= 0.000001 ? 1.0 : 0.0;
}

void fragment() {
	if (k < 0.002) {
		discard;
	}
	float o = gok(sun_uv);
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.785398;
		o += gok(sun_uv + vec2(cos(a) / aspect, sin(a)) * 0.014);
	}
	float kk = k * o / 9.0;
	if (kk < 0.002) {
		discard;
	}
	vec2 p = SCREEN_UV;
	vec2 q = (p - sun_uv) * vec2(aspect, 1.0);
	float d = length(q);
	vec3 c = renk * (exp(-d * d * 90.0) * 0.8 + exp(-d * 7.0) * 0.16);
	c += renk * exp(-q.y * q.y * 9000.0) * exp(-abs(q.x) * 3.2) * 0.3;
	vec2 v = vec2(0.5) - sun_uv;
	float gt[5] = float[5](0.42, 0.7, 1.18, 1.55, 2.05);
	float gr[5] = float[5](0.035, 0.06, 0.025, 0.09, 0.14);
	vec3 gc[5] = vec3[5](vec3(1.0, 0.75, 0.35), vec3(0.45, 0.85, 0.6), vec3(0.6, 0.6, 1.0), vec3(1.0, 0.55, 0.75), vec3(0.5, 0.75, 1.0));
	for (int i = 0; i < 5; i++) {
		vec2 g = sun_uv + v * gt[i];
		float gd = length((p - g) * vec2(aspect, 1.0));
		float r = gr[i];
		float disk = smoothstep(r, r * 0.55, gd) * 0.07;
		float hx = (gd - r) / (r * 0.12);
		float halka = exp(-hx * hx) * 0.05;
		c += gc[i] * renk * (i == 4 ? halka * 1.4 : disk + halka * 0.4);
	}
	ALBEDO = c * kk;
}
"""
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.render_priority = 100
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	_mi = MeshInstance3D.new()
	_mi.mesh = qm
	_mi.material_override = _mat
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi.custom_aabb = AABB(Vector3(-100000.0, -100000.0, -100000.0), Vector3(200000.0, 200000.0, 200000.0))
	_mi.extra_cull_margin = 16384.0
	_mi.visible = false
	add_child(_mi)


# v234: bulut güneşin önünden geçince parlama kısılır. gokyuzu3d ile aynı günlük kapsama (açık 0.25 .. parçalı 0.55,
# yağmurda 0.95); bulut geçişi oyun saatine bağlı yavaş dalga (gökyüzündeki bulutlar da oyun saatiyle kayar).
func _bulut_carpan() -> float:
	var g: float = fposmod(sin(float(Game.day) * 12.9898) * 43758.5453, 1.0)
	var yag: bool = w.main != null and w.main.get("weather") != null and bool(w.main.weather.raining)
	var kapsama: float = 0.95 if yag else 0.25 + 0.3 * g
	var z: float = (float(Game.day) * 1440.0 + Game.hour() * 60.0) * 0.6
	var dalga: float = 0.5 + 0.3 * sin(z * 0.021 + g * 6.0) + 0.2 * sin(z * 0.053 + 1.7)
	var perde: float = smoothstep(1.0 - kapsama - 0.12, 1.0 - kapsama + 0.12, dalga)
	return lerpf(1.0, 0.15, perde)


func _kalite() -> int:
	if w != null and w.gfx != null and w.gfx.get("_q") != null:
		return clampi(int(w.gfx.get("_q")), 0, 2)
	return 1


func _process(delta: float) -> void:
	if _mi == null or w == null or w.sun == null:
		return
	var cam: Camera3D = get_viewport().get_camera_3d()
	var hedef: float = 0.0
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if cam != null and vs.x > 1.0 and vs.y > 1.0:
		var yon: Vector3 = w.sun.global_transform.basis.z.normalized()      # ışık −Z'ye vurur; güneş +Z yönünde
		var p: Vector3 = cam.global_position + yon * 500.0
		if yon.y > 0.02 and not cam.is_position_behind(p):
			_uv = cam.unproject_position(p) / vs
			var kenar: float = minf(minf(_uv.x, 1.0 - _uv.x), minf(_uv.y, 1.0 - _uv.y))
			var gun: float = clampf((float(w.sun.light_energy) - 0.35) / 0.55, 0.0, 1.0)
			hedef = float(GUC[_kalite()]) * gun * smoothstep(-0.04, 0.12, kenar) * 0.6
			if BULUT_ON:
				hedef *= _bulut_carpan()
	_k = move_toward(_k, hedef, delta * 1.5)
	_mi.visible = _k > 0.002
	if not _mi.visible:
		return
	_mat.set_shader_parameter("k", _k)
	_mat.set_shader_parameter("sun_uv", _uv)
	_mat.set_shader_parameter("aspect", vs.x / vs.y)
	var lc: Color = w.sun.light_color
	_mat.set_shader_parameter("renk", Vector3(lc.r, lc.g * 0.95, lc.b * 0.85))

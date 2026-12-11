extends RefCounted
# v406 L1-a "gündüz pencereden süzülen ışık" (gerçekçilik işi): cami harimine güneş huzmeleri.
#  * Gündüz, güneşin vurduğu taraftaki yan duvar pencerelerinden, kıble duvarı pencerelerinden ve kubbe kasnağı
#    pencerelerinden eğik ışık huzmeleri iner; yönü dışarıdaki güneşle (world3d.sun) aynı, gün boyunca döner.
#  * Huzmede ağır ağır dönen toz ve arada parlayan zerreler; huzmenin halıya düştüğü yerde yumuşak kenarlı sıcak ışık lekesi.
#  * Sabah/akşam güneş alçakken huzmeler uzun ve turuncuya çalar; öğlen kısa ve beyaz. Yağmurda/kapalıda çok sönük,
#    gece hiç yok.
# Bağlar: cami_ici3d.kur (pencere ölçüleri) ve cami_ici3d.adim. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const YENILE: float = 15.0          # s: güneş yönü değiştikçe huzmeler yeniden kurulur
const EN_FAZLA: int = 64
const HUZME: String = """shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// v406 cami huzmesi (cami_isik_ic.gd): UV.x yüz boyunca 0..1 (kenarda söner), UV.y pencere 0 → zemin 1
uniform float guc = 0.0;
uniform vec3 renk = vec3(1.0, 0.86, 0.62);
varying vec3 wp;
float h3(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float kenar = sin(UV.x * 3.14159);
	kenar *= kenar;
	float toz = 0.78 + 0.22 * sin(wp.x * 3.1 + TIME * 0.4) * sin(wp.y * 2.3 - TIME * 0.3) * sin(wp.z * 2.7 + TIME * 0.25);
	float zerre = step(0.9965, h3(floor(wp * 16.0 + vec3(TIME * 0.05, TIME * 0.12, 0.0)))) * 1.6;
	float uc = smoothstep(0.0, 0.08, UV.y) * (1.0 - UV.y * 0.5);
	ALBEDO = renk * guc * kenar * uc * (toz + zerre) * 0.07;
}
"""
const YAMA: String = """shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// v406 huzmenin halıya düştüğü ışık lekesi
uniform float guc = 0.0;
uniform vec3 renk = vec3(1.0, 0.86, 0.62);
void fragment() {
	float k = smoothstep(0.0, 0.18, UV.x) * smoothstep(1.0, 0.82, UV.x) * smoothstep(0.0, 0.18, UV.y) * smoothstep(1.0, 0.82, UV.y);
	ALBEDO = renk * guc * k * 0.32;
}
"""

var _pen: Array = []                # [merkez, yarı-genişlik vektörü, yarı-yükseklik vektörü, içe normal] (oda yereli)
var _x0: float = 0.0
var _x1: float = 0.0
var _d: float = 0.0
var _mi: MeshInstance3D = null
var _my: MeshInstance3D = null
var _hm: ShaderMaterial = null
var _ym: ShaderMaterial = null
var _sure: float = 0.0
var _guc: float = 0.0


# cami_ici3d.kur ile aynı pencere düzeni (iki sıra yan duvar + kıble duvarı + kasnak).
func kur(w: float, d: float, hw: float, r: float, pn: int) -> void:
	_x0 = -w * 0.5
	_x1 = w * 0.5
	_d = d
	_pen.clear()
	var ust1: float = minf(hw - 3.0, 9.0)
	for row in [[2.9, 4.9], [ust1, ust1 + 2.4]]:
		var y0: float = float(row[0])
		var y1: float = float(row[1])
		var yc: Vector3 = Vector3(0.0, (y1 - y0) * 0.5, 0.0)
		var zz: float = 3.0
		while zz < d - 2.0:
			_pen.append([Vector3(_x0, (y0 + y1) * 0.5, zz + 0.65), Vector3(0.0, 0.0, 0.65), yc, Vector3(1.0, 0.0, 0.0)])
			_pen.append([Vector3(_x1, (y0 + y1) * 0.5, zz + 0.65), Vector3(0.0, 0.0, 0.65), yc, Vector3(-1.0, 0.0, 0.0)])
			zz += 3.6
		var xx: float = _x0 + 2.0
		while xx < _x1 - 2.0:
			if absf(xx + 0.65) > 4.5:
				_pen.append([Vector3(xx + 0.65, (y0 + y1) * 0.5, d), Vector3(0.65, 0.0, 0.0), yc, Vector3(0.0, 0.0, -1.0)])
			xx += 3.6
	if r > 0.0:
		var dc: float = d * 0.5
		var tw: float = minf(0.45, r * 0.06)
		for i in pn:
			var a: float = TAU * (float(i) + 0.5) / float(pn)
			var ic: Vector3 = -Vector3(cos(a), 0.0, sin(a))
			_pen.append([Vector3(cos(a) * r, hw + 1.0, dc + sin(a) * r), Vector3(-sin(a), 0.0, cos(a)) * tw, Vector3(0.0, 0.7, 0.0), ic])
	_sure = 0.0


func adim(t, delta: float) -> void:
	if not ENABLED or t._root == null or t._wd == null:
		return
	if _mi != null and not is_instance_valid(_mi):
		return                                                     # oda yıkıldı (yeni kur bekleniyor)
	if _hm == null:
		_hazirla(t)
	var sun: DirectionalLight3D = t._wd.sun
	var dir: Vector3 = Vector3.DOWN
	if sun != null:
		dir = -sun.global_transform.basis.z                        # güneş ışığının gittiği yön (dünya)
	var yerel: Vector3 = (t._root.global_transform.basis.inverse() * dir).normalized()
	var gun: float = 1.0 - float(t._wd.night_k)
	var hedef: float = clampf((-yerel.y - 0.08) / 0.25, 0.0, 1.0) * smoothstep(0.35, 0.8, gun)
	var m = t._wd.main
	if m != null and m.get("weather") != null and bool(m.weather.raining):
		hedef *= 0.2
	_guc = lerpf(_guc, hedef, clampf(delta * 2.0, 0.0, 1.0))
	var alcak: float = clampf(1.0 - (-yerel.y - 0.1) / 0.5, 0.0, 1.0)  # güneş alçaldıkça turuncu
	var renk: Color = Color(1.0, 0.9, 0.72).lerp(Color(1.0, 0.66, 0.38), alcak)
	_hm.set_shader_parameter("guc", _guc)
	_ym.set_shader_parameter("guc", _guc)
	_hm.set_shader_parameter("renk", Vector3(renk.r, renk.g, renk.b))
	_ym.set_shader_parameter("renk", Vector3(renk.r, renk.g, renk.b))
	_sure -= delta
	if _sure <= 0.0:
		_sure = YENILE
		_kurgu(yerel)
	_mi.visible = _guc > 0.01
	_my.visible = _mi.visible


func _hazirla(t) -> void:
	_hm = ShaderMaterial.new()
	_hm.shader = Shader.new()
	_hm.shader.code = HUZME
	_ym = ShaderMaterial.new()
	_ym.shader = Shader.new()
	_ym.shader.code = YAMA
	_mi = MeshInstance3D.new()
	_mi.material_override = _hm
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_my = MeshInstance3D.new()
	_my.material_override = _ym
	_my.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._root.add_child(_mi)
	t._root.add_child(_my)


# L: odanın yerel ekseninde ışığın gittiği yön (aşağı doğru, y < 0).
func _kurgu(L: Vector3) -> void:
	_mi.mesh = null
	_my.mesh = null
	if L.y > -0.08:
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sy: SurfaceTool = SurfaceTool.new()
	sy.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_h: int = 0
	var n_y: int = 0
	for p0 in _pen:
		if n_h >= EN_FAZLA:
			break
		var p: Array = p0
		var nn: Vector3 = p[3]
		if L.dot(nn) < 0.15:
			continue                                                # güneş bu pencereye vurmuyor
		var c: Vector3 = p[0]
		var uw: Vector3 = p[1]
		var uh: Vector3 = p[2]
		var kose: Array = [c - uw - uh, c + uw - uh, c + uw + uh, c - uw + uh]
		var tt: float = (c.y - 0.03) / -L.y
		tt = minf(tt, _duvara(c + nn * 0.05, L))
		var zemin: bool = absf(c.y + L.y * tt - 0.03) < 0.3
		var ins: Array = []
		for k0 in kose:
			var k: Vector3 = k0
			var tk: float = (k.y - 0.03) / -L.y if zemin else tt
			ins.append(k + L * tk)
		for i in 4:
			var a0: Vector3 = kose[i]
			var a1: Vector3 = kose[(i + 1) % 4]
			var b0: Vector3 = ins[i]
			var b1: Vector3 = ins[(i + 1) % 4]
			_dortgen(st, a0, a1, b1, b0, [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		n_h += 1
		if zemin:
			_dortgen(sy, ins[0] + Vector3(0, 0.01, 0), ins[1] + Vector3(0, 0.01, 0), ins[2] + Vector3(0, 0.01, 0), ins[3] + Vector3(0, 0.01, 0),
				[Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
			n_y += 1
	if n_h > 0:
		_mi.mesh = st.commit()
	if n_y > 0:
		_my.mesh = sy.commit()


# o noktasından L yönünde odanın yan/ön/arka duvarına kadar mesafe.
func _duvara(o: Vector3, L: Vector3) -> float:
	var t: float = 1.0e6
	if L.x > 0.001:
		t = minf(t, (_x1 - o.x) / L.x)
	elif L.x < -0.001:
		t = minf(t, (_x0 - o.x) / L.x)
	if L.z > 0.001:
		t = minf(t, (_d - o.z) / L.z)
	elif L.z < -0.001:
		t = minf(t, (0.0 - o.z) / L.z)
	return maxf(t, 0.5)


func _dortgen(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, uv: Array) -> void:
	var vs: Array = [a, b, c, a, c, d]
	var us: Array = [uv[0], uv[1], uv[2], uv[0], uv[2], uv[3]]
	for i in 6:
		st.set_uv(us[i])
		st.add_vertex(vs[i])

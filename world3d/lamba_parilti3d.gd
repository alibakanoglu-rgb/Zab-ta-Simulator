extends Node3D
# v231 D-GRAFİK (h devamı): Gece ışık parıltısı — sokak lambası ve trafik ışığının çevresinde merceğe düşen küçük "yıldız"
#  (yumuşak çekirdek + ince dört ışın). GTA gecesindeki ıslak, parıl parıl sokak hissi; yağmurda ışınlar uzar.
#  * Kaynaklar: kameraya yakın sokak lambaları (islak_yansima3d / isik_konisi3d ile aynı ızgara kuralı, baş 5 m) ve trafik
#    ışığı direklerinin yanan lambası (renkli). Tek MultiMesh, kameraya dönük kartlar; binalar arkasında kalanı derinlik
#    testiyle örtülür (kart ışığın 0,4 m önüne çekilir, direğe gömülmez).
#  * Uzaktakiler küçülmez gibi durur (boy mesafeyle hafif büyür), 60 m ötesi yok. Gündüz ve iç mekânda kapalı.
#  * Kalite: Düşük kapalı, Orta 24, Yüksek 40 kart; 0.15 sn'de bir tazelenir.
#  * v234: trafik araçlarının farları da parıldar: kameraya bakan ön farlar sıcak beyaz (karşıdan gelen araç), uzaklaşan
#    aracın stopları küçük kırmızı yıldız. Park etmiş araçlar sönük. Orta +8, Yüksek +14 kart.
#  * v268: cadde refüjündeki çift kollu direklerin iki lamba başı da (7,5 m) parıldar; kesinti alanında söner.
# KAPATMA: ENABLED = false (yalnız farlar: FAR_ON = false; yalnız refüj direkleri: REFUJ = false).

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")   # v245
const TL = preload("res://world/traffic_lights.gd")
const ADET: Array = [0, 32, 54]
const UZAK: float = 60.0
const T_STREET: int = 1
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const LAMBA_R: Color = Color(1.0, 0.8, 0.55)
const ISIK_R: Array = [Color(0.3, 1.0, 0.5), Color(1.0, 0.72, 0.15), Color(1.0, 0.18, 0.1)]
# v234: trafik araçlarının farları (kameraya bakan ön far: beyaz-sarı, arkası dönük: küçük kırmızı stop). KAPATMA: FAR_ON = false.
const FAR_ON: bool = true
const REFUJ: bool = true
const MED = preload("res://world3d/medians3d.gd")
const FAR_ADET: Array = [0, 8, 14]
const FAR_UZAK: float = 55.0
const FAR_TUR: Array = ["car", "classic", "taxi", "dolmus", "bus", "metrobus", "kurye", "kamyonet", "servis", "cop", "ambulans", "itfaiye"]
const FAR_R: Color = Color(1.0, 0.93, 0.78)
const STOP_R: Color = Color(1.0, 0.12, 0.08)

var w = null
var _mm: MultiMesh = null
var _mat: ShaderMaterial = null
var _tara: float = 0.0
var _n: int = 0
var _direk: Array = []
var _direk_rev: int = -1
var _olcu: Dictionary = {}                   # araç türü → Vector3(yarı genişlik, ön z, arka z)


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float k = 0.0;
uniform float isin = 1.0;
varying vec4 renk;
void vertex() {
	vec3 merkez = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 kam = INV_VIEW_MATRIX[3].xyz;
	vec3 sag = INV_VIEW_MATRIX[0].xyz;
	vec3 ust = INV_VIEW_MATRIX[1].xyz;
	float uz = length(kam - merkez);
	vec3 ileri = (kam - merkez) / max(uz, 0.001);
	float boy = (0.9 + uz * 0.035) * (0.7 + COLOR.a * 0.6);
	vec3 wp = merkez + ileri * 0.4 + (sag * VERTEX.x + ust * VERTEX.y) * boy;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
	renk = COLOR;
}
void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float d = length(q);
	float cekirdek = exp(-d * d * 22.0);
	float hale = exp(-d * 4.5) * 0.12;
	float isinlar = exp(-abs(q.y) * 55.0) * exp(-abs(q.x) * (3.2 / isin)) + exp(-abs(q.x) * 55.0) * exp(-abs(q.y) * (3.2 / isin));
	float kenar = 1.0 - smoothstep(0.85, 1.0, max(abs(q.x), abs(q.y)));
	ALBEDO = renk.rgb * (cekirdek * 0.85 + hale + isinlar * 0.32) * kenar * k;
}
"""
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = qm
	_mm.instance_count = int(ADET[2])
	_mm.visible_instance_count = 0
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-100000.0, -1000.0, -100000.0), Vector3(200000.0, 2000.0, 200000.0))
	add_child(mi)


func _kalite() -> int:
	if w.atmo != null and w.atmo.get("quality") != null:
		return clampi(int(w.atmo.quality), 0, 2)
	return 1


func _islaklik() -> float:
	if w.city == null or w.city.get("material") == null or w.city.material == null:
		return 0.0
	var wv = w.city.material.get_shader_parameter("wet")
	return float(wv) if wv != null else 0.0


func _process(delta: float) -> void:
	if w == null or _mm == null:
		return
	var on: float = clampf((float(w.night_k) - 0.3) / 0.4, 0.0, 1.0)
	var q: int = _kalite()
	var ic: bool = w.get("mekan") != null and w.mekan != null and bool(w.mekan.inside)
	if on <= 0.01 or q == 0 or ic or w.cam == null:
		_mm.visible_instance_count = 0
		return
	var wet: float = clampf((_islaklik() - 0.12) / 0.5, 0.0, 1.0)
	_mat.set_shader_parameter("k", on * (0.8 if q >= 2 else 0.65))
	_mat.set_shader_parameter("isin", 1.0 + wet * 0.8)
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 0.15
	_n = 0
	var cp: Vector3 = w.cam.global_position
	var lim: int = int(ADET[q])
	_isiklar(cp, mini(lim, 10))
	if FAR_ON:
		_farlar(cp, mini(lim, _n + int(FAR_ADET[q])))
	_lambalar(cp, lim)
	_mm.visible_instance_count = _n


func _koy(p: Vector3, c: Color, tohum: float) -> void:
	if _n >= _mm.instance_count:
		return
	_mm.set_instance_transform(_n, Transform3D(Basis.IDENTITY, p))
	_mm.set_instance_color(_n, Color(c.r, c.g, c.b, tohum))
	_n += 1


func _isiklar(cp: Vector3, lim: int) -> void:
	var ml = w.main.lights if w.main != null else null
	if ml == null or not TL.ENABLED:
		return
	if int(ml.revision) != _direk_rev:
		_direk_rev = int(ml.revision)
		_direk.clear()
		for j in ml.junctions:
			for qq in j["poles"]:
				var qp: Vector2 = qq
				_direk.append(Vector3(qp.x / 8.0, 0.0, qp.y / 8.0))
	var aday: Array = []
	for d in _direk:
		var dp: Vector3 = d
		var d2: float = Vector2(dp.x - cp.x, dp.z - cp.z).length_squared()
		if d2 < UZAK * UZAK and d2 > 4.0:
			aday.append([d2, dp])
	aday.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for e in aday:
		var p: Vector3 = e[1]
		if TL.sonuk_direk(Vector2(p.x, p.z) * 8.0):   # v249 kesintide ışık sönük
			continue
		var y0: float = TR.at(p.x, p.z)
		for ax in 2:
			if _n >= lim:
				return
			var st: int = clampi(int(ml.state(ax)), 0, 2)
			var h: float = (3.72 if ax == 0 else 2.62) - float(2 - st) * 0.32
			_koy(Vector3(p.x, y0 + h, p.z), ISIK_R[st], 0.3)


func _far_olcu(k: String, m: MultiMesh) -> Vector3:
	if _olcu.has(k):
		return _olcu[k]
	var o: Vector3 = Vector3(0.9, -2.3, 2.3)
	if m.mesh != null:
		var bb: AABB = m.mesh.get_aabb()
		o = Vector3(bb.size.x * 0.5 - 0.25, bb.position.z + 0.05, bb.position.z + bb.size.z - 0.05)
	_olcu[k] = o
	return o


# Gece giden araçların farları: trafik_far3d ile aynı kaynak (world3d veh_mms), park etmişler (custom.a 0.5..0.85) yok.
func _farlar(cp: Vector3, lim: int) -> void:
	if w.get("veh_mms") == null:
		return
	var aday: Array = []
	for k in FAR_TUR:
		if not (w.veh_mms as Dictionary).has(k):
			continue
		var mi: MultiMeshInstance3D = w.veh_mms[k]
		if mi == null or not mi.visible:
			continue
		var m: MultiMesh = mi.multimesh
		var say: int = m.instance_count if m.visible_instance_count < 0 else mini(m.visible_instance_count, m.instance_count)
		for i in range(say):
			var xf: Transform3D = m.get_instance_transform(i)
			if xf.origin.y < -20.0:
				continue
			var d2: float = xf.origin.distance_squared_to(cp)
			if d2 > FAR_UZAK * FAR_UZAK or d2 < 9.0:
				continue
			if m.use_custom_data:
				var cd: Color = m.get_instance_custom_data(i)
				if cd.a > 0.5 and cd.a < 0.85:
					continue
			aday.append([d2, k, xf])
	aday.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for e in aday:
		if _n + 2 > lim:
			return
		var k2: String = e[1]
		var xf2: Transform3D = e[2]
		var o: Vector3 = _far_olcu(k2, (w.veh_mms[k2] as MultiMeshInstance3D).multimesh)
		var ileri: Vector3 = -xf2.basis.z.normalized()
		var kama: Vector3 = (cp - xf2.origin).normalized()
		var bakis: float = ileri.dot(kama)
		var yy: float = 0.72 if k2 != "bus" and k2 != "metrobus" else 0.95
		for sgn in [-1.0, 1.0]:
			if bakis > 0.15:
				_koy(xf2 * Vector3(o.x * float(sgn), yy, o.y - 0.08), FAR_R, clampf(0.2 + bakis * 0.6, 0.0, 0.8))
			elif bakis < -0.3:
				_koy(xf2 * Vector3(o.x * float(sgn), yy + 0.1, o.z + 0.06), STOP_R, 0.05)


func _lambalar(cp: Vector3, lim: int) -> void:
	var city = w.city
	if city == null:
		return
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
				var d2: float = cp.distance_squared_to(Vector3(p.x, cp.y, p.z))
				if d2 < UZAK * UZAK:
					p.y = 4.95
					bulunan.append([d2, p, tx * 31 + ty * 17 + s])
	if REFUJ:
		var i: int = 0
		for h in MED.lamp_heads:
			i += 1
			var hp: Vector3 = h
			var d3: float = cp.distance_squared_to(Vector3(hp.x, cp.y, hp.z))
			if d3 < UZAK * UZAK and d3 > 9.0 and not EKES.karanlik(Vector2(hp.x, hp.z)):
				bulunan.append([d3, Vector3(hp.x, hp.y - 0.1, hp.z), i * 13])
	bulunan.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for e in bulunan:
		if _n >= lim:
			return
		var p2: Vector3 = e[1]
		p2.y += TR.at(p2.x, p2.z)
		_koy(p2, LAMBA_R, float(int(e[2]) % 97) * 0.01)

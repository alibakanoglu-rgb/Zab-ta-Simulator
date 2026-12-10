extends Node3D
# v222 D-GRAFİK (a devamı): Islak asfaltta ışıkların uzayan yansıması (GTA gecesindeki "ışık çizgileri").
#  * Yağmur sonrası/yağarken gece, sokak lambalarının, trafik araçlarının farlarının (araç sana bakıyorsa) ve stop
#    lambalarının (araç senden uzaklaşıyorsa) asfaltta kameraya doğru uzanan yumuşak, hafif dalgalı ışık şeridi.
#  * Ayna geometrisi: şerit, ışığın yere yansıdığı noktadan (ışık yüksekliği / kamera yüksekliği oranı) başlar, kameraya
#    doğru uzar; ıslaklık arttıkça uzun ve parlak. Kameranın dibine kadar gelmez. Binalar şeridi örter (derinlik testi).
#  * Kaynaklar world3d veh_mms MultiMesh'lerinden (trafik_far3d ile aynı okuma) ve lamba ızgarasından (isik_konisi3d
#    ile aynı kural); araç/lamba sistemlerine dokunmaz. Kuru zeminde, gündüz ve iç mekânda tamamen kapalı.
#  * Kalite: Düşük kapalı, Orta 40 şerit, Yüksek 72; 0.1 sn'de bir tazelenir. Tek MultiMesh, tek çizim çağrısı.
#  * v229: trafik ışığı direklerinin yanan lambası (kırmızı/sarı/yeşil, ışık değişince şerit de değişir) ve yakın dükkân
#    vitrinlerinin geniş sıcak yansıması eklendi (öncelik: araç > trafik ışığı > vitrin > sokak lambası).
#  * v253: oyuncunun kendi aracı (zabıta kamyoneti) — arkadan bakarken stop lambaları (fren yapınca parlar), karşıdan
#    bakarken farlar ve tepedeki turuncu-mavi döner lambanın asfaltta yanıp sönen yansıması; dükkân tabelasının kendi
#    renginde (kategori rengi: eczane yeşil, kasap kırmızı...) dar ikinci bir şerit (neon yansıması).
#  * v264: kavşak LED ekranlarının (led_ekran3d) kehribar ve reklam panolarının (reklam3d CLP/megalight) fon renginde
#    geniş yansıması; yansıma iki yönden de (pano iki yüzlü) gelir, kesintide söner.
#  * v280: su birikintisinin üstünde yansıma keskinleşir: city.gdshader'daki birikinti deseni (aynı formül) burada da
#    hesaplanır; birikintide şerit dar, parlak ve neredeyse kıpırtısız (ayna), ıslak asfaltta eskisi gibi geniş ve dalgalı.
# KAPATMA: ENABLED = false. Yalnız v280 birikinti keskinliği: BIRIKINTI = false. Yalnız v229 eki: ISIK = false. Yalnız v253 ekleri: OYUNCU = false, NEON = false. v264: REKLAM = false.

const ENABLED: bool = true
const BIRIKINTI: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")   # v245
const TS = preload("res://world3d/tabela_saat3d.gd")   # v317 kapanış saatinde tabela yansıması yok
const TL = preload("res://world/traffic_lights.gd")
const TURLER: Array = ["car", "classic", "taxi", "dolmus", "bus", "metrobus", "kurye", "kamyonet", "servis", "cop", "ambulans", "itfaiye"]
const ADET: Array = [0, 40, 72]
const ARAC_N: Array = [0, 8, 14]
const UZAK: float = 70.0
const T_STREET: int = 1
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const LAMBA_R: Color = Color(1.0, 0.76, 0.45)
const FAR_R: Color = Color(1.0, 0.95, 0.85)
const STOP_R: Color = Color(1.0, 0.12, 0.06)
const ISIK: bool = true                     # v229: trafik ışığı (kırmızı/sarı/yeşil) yansıması; false → yalnız lamba + araç
const ISIK_N: Array = [0, 8, 14]
const VITRIN_N: Array = [0, 6, 10]
const VITRIN_R: Color = Color(1.0, 0.88, 0.7)
const ISIK_R: Array = [Color(0.25, 1.0, 0.45), Color(1.0, 0.7, 0.12), Color(1.0, 0.12, 0.08)]
const OYUNCU: bool = true                   # v253: oyuncu aracının far/stop/tepe lambası yansıması
const REFUJ: bool = true                    # v268: refüjdeki çift kollu direklerin lamba başları da asfaltta yansır
const MED = preload("res://world3d/medians3d.gd")
const NEON: bool = true                     # v253: tabela renginde dar yansıma şeridi
const REKLAM: bool = true                   # v264: LED ekran + reklam panosu yansıması
const REKLAM_N: Array = [0, 4, 7]
const LED_R: Color = Color(1.0, 0.62, 0.12)
const LED = preload("res://world3d/led_ekran3d.gd")
const RK = preload("res://world3d/reklam3d.gd")

var w = null
var _mm: MultiMesh = null
var _mat: ShaderMaterial = null
var _olcu: Dictionary = {}
var _tara: float = 0.0
var _n: int = 0
var _direk: Array = []                       # v229 trafik ışığı direkleri (dünya, m)
var _direk_rev: int = -1
var _hiz_once: float = 0.0                  # v253 fren algısı
var _fren: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float k = 0.0;
uniform float keskin = 1.0;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
// v383: birikinti deseni (gerçekçi): iki katlı değer gürültüsü; seyrek (~%8), farklı boyda, düzensiz kenarlı.
// Eski sin x sin deseni her 7.5 m'de bir aynı ovali tekrarlıyordu (kullanıcı ekran görüntüsü 10.12).
float pud_h(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float pud_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(pud_h(i), pud_h(i + vec2(1.0, 0.0)), f.x), mix(pud_h(i + vec2(0.0, 1.0)), pud_h(i + vec2(1.0, 1.0)), f.x), f.y);
}
float birikinti(vec2 xz) {
	float n = pud_vn(xz * 0.11) * 0.6 + pud_vn(xz * 0.37 + vec2(17.3, 5.1)) * 0.28 + pud_vn(xz * 1.3 + vec2(3.7, 9.2)) * 0.12;
	return smoothstep(0.66, 0.74, n);
}
void fragment() {
	// UV.y = 0 ışık tarafı, 1 kamera tarafı; COLOR.a = tohum
	float x = (UV.x - 0.5) * 2.0;
	float y = UV.y;
	// v280: city.gdshader birikinti deseni (aynı formül) — birikintide ayna gibi keskin
	float pud = birikinti(wp.xz) * step(wp.y, 0.5) * keskin;   // v383: city.gdshader ile aynı desen
	float yan = mix(exp(-x * x * 5.0), exp(-x * x * 26.0) * 1.15 + exp(-x * x * 6.0) * 0.25, pud);
	float boy = smoothstep(0.0, 0.2, y) * (1.0 - smoothstep(0.35, 1.0, y));
	float dal = 0.7 + 0.3 * sin(y * 46.0 + TIME * 5.0 + COLOR.a * 40.0) * sin(y * 17.0 - TIME * 3.0);
	float kir = 0.8 + 0.2 * sin(x * 9.0 + y * 23.0 + TIME * 2.0);
	dal = mix(dal, 0.95 + 0.05 * sin(y * 30.0 + TIME * 1.5), pud);
	kir = mix(kir, 1.0, pud);
	ALBEDO = COLOR.rgb * yan * boy * dal * kir * k * (1.0 + 0.7 * pud);
}
"""
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("keskin", 1.0 if BIRIKINTI else 0.0)
	var pl: PlaneMesh = PlaneMesh.new()
	pl.size = Vector2(1.0, 1.0)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = pl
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
	var wet: float = clampf((_islaklik() - 0.12) / 0.5, 0.0, 1.0)
	var q: int = _kalite()
	var ic: bool = w.get("mekan") != null and w.mekan != null and bool(w.mekan.inside)
	if on * wet <= 0.01 or q == 0 or ic or w.cam == null:
		_mm.visible_instance_count = 0
		return
	_mat.set_shader_parameter("k", on * wet * (0.75 if q >= 2 else 0.9))
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 0.1
	_n = 0
	var cp: Vector3 = w.cam.global_position
	var lim: int = int(ADET[q])
	if OYUNCU:
		_oyuncu(cp, wet)
	_araclar(cp, int(ARAC_N[q]), lim, wet)
	if ISIK:
		_isiklar(cp, mini(lim, _n + int(ISIK_N[q])), wet)
		_vitrinler(cp, mini(lim, _n + int(VITRIN_N[q])), wet)
	if REKLAM:
		_reklamlar(cp, mini(lim, _n + int(REKLAM_N[q])), wet)
	_lambalar(cp, lim, wet)
	_mm.visible_instance_count = _n


# Işık noktası L (dünya), yükseklik h (yerden), renk; şerit L'nin yer izinden kameraya doğru.
func _serit(cp: Vector3, l: Vector3, h: float, renk: Color, gen: float, wet: float, tohum: float) -> void:
	if _n >= _mm.instance_count:
		return
	var yer_l: float = TR.at(l.x, l.z)
	var yc: float = maxf(0.8, cp.y - TR.at(cp.x, cp.z))
	var fark: Vector2 = Vector2(cp.x - l.x, cp.z - l.z)
	var dd: float = fark.length()
	if dd < 2.0 or dd > UZAK:
		return
	var yon: Vector2 = fark / dd
	var ayna: float = dd * h / (h + yc)               # yansımanın yerdeki merkezi (ışığın dibinden)
	var uz: float = clampf(dd * 0.45, 1.5, 4.0 + 10.0 * wet)
	var s0: float = maxf(0.0, ayna - uz * 0.25)
	var s1: float = minf(dd - 1.2, ayna + uz * 0.75)
	if s1 - s0 < 0.6:
		return
	var a2: Vector2 = Vector2(l.x, l.z) + yon * s0
	var b2: Vector2 = Vector2(l.x, l.z) + yon * s1
	var a3: Vector3 = Vector3(a2.x, TR.at(a2.x, a2.y) + 0.05, a2.y)
	var b3: Vector3 = Vector3(b2.x, TR.at(b2.x, b2.y) + 0.05, b2.y)
	if absf(a3.y - yer_l) > 1.5:
		return                                       # basamak/rıhtım kenarı: yansıma havada kalmasın
	var dik: Vector3 = Vector3(-yon.y, 0.0, yon.x) * gen
	var bs: Basis = Basis(dik, Vector3.UP, b3 - a3)
	_mm.set_instance_transform(_n, Transform3D(bs, (a3 + b3) * 0.5))
	_mm.set_instance_color(_n, Color(renk.r, renk.g, renk.b, tohum))
	_n += 1


func _olcu_of(k: String, m: MultiMesh) -> Vector3:
	if _olcu.has(k):
		return _olcu[k]
	var o: Vector3 = Vector3(0.9, -2.3, 2.3)
	if m.mesh != null:
		var bb: AABB = m.mesh.get_aabb()
		o = Vector3(bb.size.x * 0.5 - 0.25, bb.position.z + 0.05, bb.position.z + bb.size.z - 0.05)
	_olcu[k] = o
	return o


func _araclar(cp: Vector3, n: int, lim: int, wet: float) -> void:
	if w.get("veh_mms") == null:
		return
	var aday: Array = []
	for k in TURLER:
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
			if d2 > UZAK * UZAK or d2 < 9.0:
				continue
			if m.use_custom_data:
				var cd: Color = m.get_instance_custom_data(i)
				if cd.a > 0.5 and cd.a < 0.85:
					continue                         # park etmiş, ışıklar sönük
			aday.append([d2, k, xf])
	aday.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for j in range(mini(n, aday.size())):
		if _n >= lim - 4:
			return
		var k2: String = aday[j][1]
		var xf2: Transform3D = aday[j][2]
		var o: Vector3 = _olcu_of(k2, (w.veh_mms[k2] as MultiMeshInstance3D).multimesh)
		var ileri: Vector3 = -xf2.basis.z
		ileri.y = 0.0
		if ileri.length_squared() < 0.0001:
			continue
		ileri = ileri.normalized()
		var kam: Vector3 = cp - xf2.origin
		kam.y = 0.0
		var bak: float = ileri.dot(kam.normalized()) if kam.length_squared() > 0.01 else 0.0
		var yy: float = 0.72 if k2 != "bus" and k2 != "metrobus" else 0.95
		var on_k: float = smoothstep(0.1, 0.6, bak)
		var arka_k: float = smoothstep(0.1, 0.6, -bak)
		for s in range(2):
			var sx: float = o.x * (-1.0 if s == 0 else 1.0)
			var tohum: float = float(j * 2 + s) * 0.137
			if on_k > 0.02:
				_serit(cp, xf2 * Vector3(sx, yy, o.y), yy, FAR_R * on_k, 0.42, wet, tohum)
			if arka_k > 0.02:
				_serit(cp, xf2 * Vector3(sx * 0.9, yy + 0.1, o.z), yy + 0.1, STOP_R * (0.7 * arka_k), 0.32, wet, tohum + 0.5)


# v229: kameraya yakın trafik ışığı direklerinin yanan lambası (iki kafa: kuzey-güney üstte, doğu-batı altta;
# yükseklikler traffic_lights3d.gd ile aynı). Kırmızıda kırmızı, yeşilde yeşil şerit asfaltta titrer.
func _isiklar(cp: Vector3, lim: int, wet: float) -> void:
	var ml = w.main.lights if w.main != null else null
	if ml == null or not TL.ENABLED:
		return
	if int(ml.revision) != _direk_rev:
		_direk_rev = int(ml.revision)
		_direk.clear()
		for j in ml.junctions:
			for q in j["poles"]:
				var qp: Vector2 = q
				_direk.append(Vector3(qp.x / 8.0, 0.0, qp.y / 8.0))
	if _direk.is_empty():
		return
	var aday: Array = []
	for d in _direk:
		var dp: Vector3 = d
		var d2: float = Vector2(dp.x - cp.x, dp.z - cp.z).length_squared()
		if d2 < UZAK * UZAK:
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
			_serit(cp, Vector3(p.x, y0 + h, p.z), h, ISIK_R[st], 0.42, wet, fmod(p.x * 0.13 + p.z * 0.07 + float(ax) * 0.5, 1.0))


# v229: yakın dükkân vitrinlerinin (shop_signs3d tabela yuvaları; ayaklı tabelalar hariç) geniş, sıcak yansıması.
func _vitrinler(cp: Vector3, lim: int, wet: float) -> void:
	var ss = w.get("shop_signs")
	if ss == null or ss.get("_slots") == null:
		return
	var aday: Array = []
	for i in ss._slots.size():
		var slot: Array = ss._slots[i]
		var root: Node3D = slot[0]
		if root == null or not root.visible:
			continue
		var l2: Label3D = slot[3]
		if l2 != null and l2.visible:
			continue
		if TS.sonuk(root):
			continue                                 # v254 kesintide / v317 kapanış saatinde vitrin/neon yansıması yok
		var d2: float = Vector2(root.position.x - cp.x, root.position.z - cp.z).length_squared()
		if d2 < 45.0 * 45.0:
			aday.append([d2, root.position, root.rotation.y, i])
	aday.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for e in aday:
		if _n >= lim:
			return
		var rp: Vector3 = e[1]
		var yaw: float = float(e[2])
		var o: Vector3 = Vector3(sin(yaw), 0.0, cos(yaw)) * 0.4
		var p: Vector3 = Vector3(rp.x + o.x, TR.at(rp.x, rp.z) + 1.4, rp.z + o.z)
		_serit(cp, p, 1.4, VITRIN_R, 1.1, wet, float(int(e[3]) % 89) * 0.011)
		if NEON and _n < lim:
			var slot: Array = ss._slots[int(e[3])]
			var tm: MeshInstance3D = slot[1]
			if tm != null and tm.material_override is StandardMaterial3D:
				var tc: Color = (tm.material_override as StandardMaterial3D).albedo_color
				var mx: float = maxf(0.05, maxf(tc.r, maxf(tc.g, tc.b)))
				var nc: Color = Color(tc.r / mx, tc.g / mx, tc.b / mx) * 0.85
				var th: float = clampf(rp.y - TR.at(rp.x, rp.z), 2.0, 6.0)
				_serit(cp, Vector3(rp.x + o.x, rp.y, rp.z + o.z), th, nc, 0.55, wet, float(int(e[3]) % 53) * 0.019 + 0.3)


# v264: LED ekranı (kehribar) ve reklam panosu (fon rengi, açık tonlu) yansımaları; en yakınlar önce.
func _reklamlar(cp: Vector3, lim: int, wet: float) -> void:
	var aday: Array = []
	for e in LED.ISIKLAR:
		var a: Array = e
		var lp: Vector3 = a[0]
		var d2: float = Vector2(lp.x - cp.x, lp.z - cp.z).length_squared()
		if d2 < 60.0 * 60.0 and not EKES.karanlik(a[2] as Vector2):
			aday.append([d2, lp, float(a[1]), LED_R * 0.8, 1.5])
	for e in RK.PANOLAR:
		var a: Array = e
		var lp: Vector3 = a[0]
		var d2: float = Vector2(lp.x - cp.x, lp.z - cp.z).length_squared()
		if d2 < 55.0 * 55.0 and not EKES.karanlik(a[3] as Vector2):
			var fc: Color = (a[2] as Color).lerp(Color(1, 1, 1), 0.35)
			aday.append([d2, lp, float(a[1]), fc * 0.75, 1.25])
	aday.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	for i in aday.size():
		if _n >= lim:
			return
		var e2: Array = aday[i]
		_serit(cp, e2[1], float(e2[2]), e2[3], float(e2[4]), wet, float(i % 37) * 0.027 + 0.5)


# Kameraya en yakın sokak lambaları (isik_konisi3d / atmosphere3d ile aynı kural).
func _lambalar(cp: Vector3, lim: int, wet: float) -> void:
	var city = w.city
	if city == null:
		return
	var ctx: int = int(floor(cp.x / 6.0))
	var cty: int = int(floor(cp.z / 6.0))
	var bulunan: Array = []
	for ty in range(cty - 9, cty + 10):
		for tx in range(ctx - 9, ctx + 10):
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
				bulunan.append([cp.distance_squared_to(Vector3(p.x, cp.y, p.z)), p, tx * 31 + ty * 17 + s, 5.0])
	if REFUJ:
		var i: int = 0
		for hd in MED.lamp_heads:
			i += 1
			var hp: Vector3 = hd
			var d3: float = cp.distance_squared_to(Vector3(hp.x, cp.y, hp.z))
			if d3 < UZAK * UZAK and not EKES.karanlik(Vector2(hp.x, hp.z)):
				bulunan.append([d3, Vector3(hp.x, 0.0, hp.z), i * 13, hp.y])
	bulunan.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for e in bulunan:
		if _n >= lim:
			return
		var p2: Vector3 = e[1]
		var h: float = float(e[3])
		p2.y = TR.at(p2.x, p2.z) + h
		_serit(cp, p2, h, LAMBA_R, 0.6 if h < 6.0 else 0.85, wet, float(int(e[2]) % 97) * 0.01)


# v253: oyuncunun aracı. Kamera arkadaysa stop lambaları (fren yapınca güçlü), öndeyse farlar; tepe lambası yanıyorsa
# (araç sürülürken turuncu-mavi yanıp söner) renginde geniş şerit.
func _oyuncu(cp: Vector3, wet: float) -> void:
	var cr = w.get("car_root")
	if cr == null or w.main == null or w.main.get("car") == null:
		return
	var car_root: Node3D = cr
	if not car_root.visible:
		return
	var surus: bool = bool(w.main.car.driving)
	var hiz: float = absf(float(w.main.car.speed))
	var yavas: float = (_hiz_once - hiz) / 0.1
	_hiz_once = hiz
	_fren = 1.0 if surus and (yavas > 25.0 or hiz < 4.0) else maxf(0.0, _fren - 0.25)
	var xf: Transform3D = car_root.global_transform
	if surus:
		var ileri: Vector3 = -xf.basis.z
		ileri.y = 0.0
		var kam: Vector3 = cp - xf.origin
		kam.y = 0.0
		if ileri.length_squared() > 0.0001 and kam.length_squared() > 0.01:
			var bak: float = ileri.normalized().dot(kam.normalized())
			var on_k: float = smoothstep(0.1, 0.6, bak)
			var arka_k: float = smoothstep(0.1, 0.6, -bak)
			for sx in [-0.62, 0.62]:
				if on_k > 0.02:
					_serit(cp, xf * Vector3(float(sx), 0.72, -2.3), 0.72, FAR_R * on_k, 0.45, wet, 0.91 + float(sx))
				if arka_k > 0.02:
					_serit(cp, xf * Vector3(float(sx) * 1.1, 0.85, 2.35), 0.85, STOP_R * ((0.45 + 0.55 * _fren) * arka_k), 0.34, wet, 0.47 + float(sx))
	var cl = w.get("car_light")
	if cl == null:
		return
	var lmi: MeshInstance3D = cl
	if not (lmi.material_override is StandardMaterial3D):
		return
	var lm: StandardMaterial3D = lmi.material_override
	if lm.emission_energy_multiplier <= 0.01:
		return
	var lc: Color = lm.emission
	_serit(cp, xf * Vector3(0.0, 1.84, -0.6), 1.84, Color(lc.r, lc.g, lc.b) * 0.8, 0.7, wet, 0.23)

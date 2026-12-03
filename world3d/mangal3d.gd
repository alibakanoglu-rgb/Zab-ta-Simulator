extends Node3D
# v250 D5b + D-GRAFİK: Hafta sonu mangalı — parkta piknik mangalı ve Pazar akşamı balkon mangalı.
#  * Parkta (karo tipi PARK, ağaçsız iç karolar): Cumartesi-Pazar 11.30-19.00 arası, kuru havada, oyuncunun ~75 m
#    çevresinde en çok 4 piknik grubu: yere serilmiş örtü, ayaklı mangal + kızaran köz, soğutucu çanta, termos;
#    mangalın başında köz yelpazeleyen amca ("izgara"), örtüde oturan 2-3 kişi (teyze, genç, çocuk).
#    E: "Afiyet olsun" (köfte-ekmek ikramı: enerji +10), "çimde mangal yasak" uyarısı (Amir +1, Vicdan −1) ya da
#    mangal alanını gösterme (Vicdan +1). Grup başına günde bir kez.
#  * Balkonda (balkon_hayat3d kayıtlı açık balkonları): Pazar 17.30-22.00 (Cumartesi daha seyrek), oyuncunun ~45 m
#    çevresinde 1-2 balkonda küçük mangal + başında biri; duman cepheden yukarı yalar. Aşağıdan E: yukarı seslen
#    (Amir +1), alt kat komşusunu dinle, "bir şiş de bize" (sepetle köfte iner, enerji +5).
#  * Duman: tek MultiMesh, shader'da (ocak_dumani3d.gd yöntemi): mangal başına 7 topak, köze yakın topaklar gece
#    turuncu. Mevsim: yaz tam, bahar/güz %70, kış %35 olasılık ("kış güneşinde termoslu piknik").
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const PARK_T: int = 4
const TOPAK: int = 7
const AZAMI: int = 8
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const KR = preload("res://world3d/karakter3d.gd")
const BH = preload("res://world3d/balkon_hayat3d.gd")
const AR = preload("res://world3d/agac_ruzgar3d.gd")
const IZGARACI: Array = ["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_hoduk_1", "yaya_esnaf_2"]
const OTURAN: Array = ["yaya_teyze_1", "yaya_genc_2", "yaya_afacan_1", "yaya_teyze_2", "yaya_genc_1", "yaya_afacan_2", "yaya_teyze_3", "yaya_asosyal_2"]
const ORTU: Array = [Color(0.75, 0.15, 0.15), Color(0.2, 0.35, 0.7), Color(0.85, 0.7, 0.2), Color(0.3, 0.55, 0.3)]

const PIKNIK_IKRAM: Array = [
	"\"Afiyet olsun\" dedin, bitti mi? Bitmedi: amca ekmeğin arasına üç köfte koydu, teyze yanına közlenmiş biber, çocuk da ayran. \"Zabıta abi aç kalmasın!\" (Enerji +10)",
	"Afiyet olsun demenle teyzenin \"Gel otur bir lokma!\" demesi aynı saniyeye denk geldi. On dakika sonra örtüdeydin, elinde köfte ekmek ve çay. (Enerji +10)",
]
const PIKNIK_YASAK: String = "\"Parkta çimde mangal yasak, tabela orada.\" Amca tabelaya baktı, sonra köfteye baktı: \"Abi bunlar pişmek üzere, yarım saat ver.\" Mangalı kaldırdılar; köz kovaya, köfteler tepsiye, aile üzgün. (Amir +1, Vicdan −1)"
const PIKNIK_ALAN: String = "Onlara parkın öbür ucundaki mangal alanını gösterdin. Amca: \"Orası dolu abi, bütün Bağcılar orada.\" Yine de toparlanıp gittiler; giderken sana bir şiş tutuşturdular. (Vicdan +1)"
const BALKON_DUYURU: Array = [
	"Köz kokusu bütün sokağa yayıldı. Üst katlardan birinde Pazar mangalı yanmış; alt kattan biri camı çarparak kapattı: \"Çamaşırlarım!\"",
	"Pazar akşamı klasiği: bir balkonda mangal, bütün apartman duman içinde, karşı balkonda biri \"Bize de pişir!\" diye bağırıyor.",
]
const BALKON_SESLEN: String = "\"Komşu, duman alt kata gidiyor; site yönetim planında balkonda mangal yasak!\" Yukarıdan: \"Bir şiş kaldı abi, bitiriyorum!\" Mangalın kapağı kapandı, duman inceldi. (Amir +1)"
const BALKON_DINLE: Array = [
	"Alt kat komşusu kapıda yakaladı: \"Her Pazar bu! Perdelerim köfte kokuyor, misafir gelse sucuklu ev sanıyor.\" Sonra fısıldadı: \"Ama sucuk iyi pişiyor, onu söyleyeyim.\"",
	"Alt kattaki teyze: \"Geçen Pazar dumanından yangın sanıp itfaiyeyi arayacaktım. Sonra bana da bir tabak indirdi, aramadım.\"",
]
const BALKON_SIS: String = "\"Komşu, bir şiş de bize!\" diye seslendin. Yukarıdan ipe bağlı sepet indi: içinde bir dürüm, peçete ve bir not: \"Zabıtaya rüşvet değildir, komşuluktur.\" (Enerji +5)"

var w = null
var _mm: MultiMesh = null
var _duman_mat: ShaderMaterial = null
var _mat: StandardMaterial3D = null
var _koz_mat: StandardMaterial3D = null
var _root: Node3D = null
var _anah: String = ""
var _t: float = 0.0
var _an: float = 0.0
var _kisiler: Array = []                    # [d, kip, sd]
var _kaynak: Array = []                     # Vector3 duman ağzı
var _piknik: Array = []                     # {p: Vector2 (m), id: String}
var _balkon: Array = []                     # {p: Vector2 (zemin, m), id: String}
var _duyurulan: int = -1


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float isik = 1.0;
uniform float gece = 0.0;
uniform vec2 ruzgar = vec2(0.6, 0.3);
varying float v_t;
varying float v_a;
void vertex() {
	float seed = INSTANCE_CUSTOM.x;
	v_a = INSTANCE_CUSTOM.y;
	float t = fract(TIME / 3.6 + seed);
	v_t = t;
	vec3 off = vec3(ruzgar.x * t * t * 3.2 + sin(TIME * 1.9 + seed * 23.0) * 0.25 * t,
		2.6 * t,
		ruzgar.y * t * t * 3.2 + cos(TIME * 1.4 + seed * 17.0) * 0.25 * t);
	float s = mix(0.18, 1.4, sqrt(t));
	vec3 c = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + off;
	vec3 r = INV_VIEW_MATRIX[0].xyz;
	vec3 u = INV_VIEW_MATRIX[1].xyz;
	vec3 wp = c + (r * VERTEX.x + u * VERTEX.y) * s;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
void fragment() {
	vec2 q = UV - vec2(0.5);
	float d = length(q) * 2.0;
	float kenar = 0.5 + 0.3 * sin(atan(q.y, q.x) * 5.0 + v_t * 9.0);
	float a = smoothstep(1.0, kenar * 0.5, d);
	a *= smoothstep(0.0, 0.1, v_t) * pow(1.0 - v_t, 1.4);
	a *= v_a * 0.38;
	vec3 duman = vec3(0.62, 0.6, 0.58) * mix(0.95, 1.1, v_t);
	vec3 ates = vec3(1.0, 0.5, 0.18);
	vec3 col = duman * isik;
	col = mix(col, ates * 0.85, gece * smoothstep(0.2, 0.0, v_t) * 0.8);
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
"""
	_duman_mat = ShaderMaterial.new()
	_duman_mat.shader = sh
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = q
	_mm.instance_count = AZAMI * TOPAK
	_mm.visible_instance_count = 0
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = _duman_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-5000.0, -200.0, -5000.0), Vector3(10000.0, 600.0, 10000.0))
	add_child(mi)
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_koz_mat = StandardMaterial3D.new()
	_koz_mat.albedo_color = Color(0.9, 0.3, 0.05)
	_koz_mat.emission_enabled = true
	_koz_mat.emission = Color(1.0, 0.35, 0.05)
	_koz_mat.emission_energy_multiplier = 2.2


static func _hash(x: int, y: int) -> float:
	# city3d.gd _hash ile aynı formül (ağaçlı park karosunu ayırmak için)
	var v: float = sin(float(x) * 127.1 + float(y) * 311.7) * 43758.5453
	return v - floor(v)


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


func _mevsim_k() -> float:
	var ay: int = AR.takvim_ayi()
	if ay >= 6 and ay <= 8:
		return 1.0
	if ay == 12 or ay <= 2:
		return 0.35
	return 0.7


func _tip(tx: int, ty: int) -> int:
	return Game.tile_type(Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) * PX)


func _process(delta: float) -> void:
	if w == null or w.main == null or _mm == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var ic: bool = _icerde()
	if _root != null and is_instance_valid(_root):
		_root.visible = not ic
	var pm: Vector2 = w.main.player.position / PX
	var h: float = Game.hour()
	var anah: String = "%d|%d|%s|%s|%d|%d" % [Game.day, int(h * 2.0), str(_yagmur()), String(Game.region), int(floor(pm.x / 60.0)), int(floor(pm.y / 60.0))]
	if anah != _anah:
		_anah = anah
		_kur(pm, h)
	if ic or _kaynak.is_empty():
		_mm.visible_instance_count = 0
		return
	var nk: float = clampf(float(w.night_k), 0.0, 1.0) if w.get("night_k") != null else 0.0
	_duman_mat.set_shader_parameter("isik", lerpf(1.0, 0.35, nk))
	_duman_mat.set_shader_parameter("gece", nk)
	var ang: float = 0.4 + 0.8 * sin(_an * 0.017)
	_duman_mat.set_shader_parameter("ruzgar", Vector2(cos(ang), sin(ang)) * 0.8)
	_koz_mat.emission_energy_multiplier = 1.6 + 2.4 * nk
	# balkon dumanı duyurusu: günde bir kez, yakından geçince
	if not _balkon.is_empty() and _duyurulan != Game.day and not bool(w.main.car.driving):
		for b in _balkon:
			if (b["p"] as Vector2).distance_to(pm) < 22.0:
				_duyurulan = Game.day
				Game.toast.emit(String(BALKON_DUYURU[Game.day % BALKON_DUYURU.size()]))
				break


func _temizle() -> void:
	_kisiler.clear()
	_kaynak.clear()
	_piknik.clear()
	_balkon.clear()
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_mm.visible_instance_count = 0


func _kur(pm: Vector2, h: float) -> void:
	_temizle()
	if _yagmur():
		return
	var wd: int = Game.weekday()
	if wd < 5:
		return
	_root = Node3D.new()
	_root.name = "Mangal"
	add_child(_root)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mk: float = _mevsim_k()
	if h >= 11.5 and h < 19.0:
		_piknikler(st, pm, (0.35 if wd == 6 else 0.22) * mk)
	if h >= (17.5 if wd == 6 else 18.0) and h < 22.0:
		_balkonlar(st, pm, (0.8 if wd == 6 else 0.35) * mk)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 110.0
	_root.add_child(mi)
	var i: int = 0
	for p in _kaynak:
		if i >= AZAMI * TOPAK:
			break
		var hs: float = fmod(absf((p as Vector3).x * 0.37 + (p as Vector3).z * 0.71), 1.0)
		for m in TOPAK:
			_mm.set_instance_transform(i, Transform3D(Basis(), p))
			_mm.set_instance_custom_data(i, Color(fmod(hs * 5.0 + float(m) / float(TOPAK), 1.0), 1.0, 0.0, 0.0))
			i += 1
	_mm.visible_instance_count = i


# ---------- park pikniği ----------
func _piknikler(st: SurfaceTool, pm: Vector2, oran: float) -> void:
	var r: int = 12
	var ctx: int = int(floor(pm.x / 6.0))
	var cty: int = int(floor(pm.y / 6.0))
	var aday: Array = []
	for ty in range(cty - r, cty + r + 1):
		for tx in range(ctx - r, ctx + r + 1):
			if _hash(tx, ty) <= 0.3 and _hash(tx + Game.day * 13, ty - Game.day * 7) < oran:
				if _tip(tx, ty) != PARK_T:
					continue
				if _tip(tx + 1, ty) != PARK_T or _tip(tx - 1, ty) != PARK_T or _tip(tx, ty + 1) != PARK_T or _tip(tx, ty - 1) != PARK_T:
					continue
				var c: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
				aday.append([c.distance_to(pm), c, tx, ty])
	aday.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	var secilen: Array = []
	for e in aday:
		if secilen.size() >= 4:
			break
		var c: Vector2 = e[1]
		var uzak: bool = true
		for s in secilen:
			if (s as Vector2).distance_to(c) < 14.0:
				uzak = false
		if not uzak:
			continue
		secilen.append(c)
		_piknik_kur(st, c, int(e[2]) * 31 + int(e[3]) * 17 + Game.day)


func _piknik_kur(st: SurfaceTool, c: Vector2, hm: int) -> void:
	var y0: float = TR3.at(c.x, c.y)
	var o: Vector3 = Vector3(c.x, y0, c.y)
	var dr: bool = hm % 2 == 0                       # örtünün uzun kenarı x mi z mi
	var ox: Vector3 = Vector3(1, 0, 0) if dr else Vector3(0, 0, 1)
	var oz: Vector3 = Vector3(0, 0, 1) if dr else Vector3(1, 0, 0)
	var renk: Color = ORTU[absi(hm) % ORTU.size()]
	VM.box(st, o + Vector3(0.0, 0.015, 0.0), (ox * 2.4 + oz * 1.7).abs() + Vector3(0.0, 0.02, 0.0), renk)
	VM.box(st, o + Vector3(0.0, 0.027, 0.0), (ox * 2.42 + oz * 0.12).abs() + Vector3(0.0, 0.006, 0.0), Color(0.95, 0.95, 0.9))   # örtü deseni
	# soğutucu çanta + termos + ekmek poşeti
	VM.box(st, o + ox * 0.9 + oz * 0.55 + Vector3(0.0, 0.17, 0.0), (ox * 0.5 + oz * 0.32).abs() + Vector3(0.0, 0.32, 0.0), Color(0.15, 0.45, 0.75))
	VM.box(st, o + ox * 0.95 + oz * 0.55 + Vector3(0.0, 0.345, 0.0), (ox * 0.52 + oz * 0.34).abs() + Vector3(0.0, 0.04, 0.0), Color(0.95, 0.95, 0.95))
	VM.box(st, o - ox * 0.2 + oz * 0.3 + Vector3(0.0, 0.17, 0.0), Vector3(0.1, 0.3, 0.1), Color(0.75, 0.1, 0.1))
	VM.box(st, o - ox * 0.6 - oz * 0.2 + Vector3(0.0, 0.07, 0.0), (ox * 0.4 + oz * 0.2).abs() + Vector3(0.0, 0.12, 0.0), Color(0.95, 0.9, 0.8))
	# ayaklı mangal örtünün ucunda
	var mp: Vector3 = o + ox * 2.0 - oz * 0.3
	_mangal(st, mp, ox, oz)
	_kaynak.append(mp + Vector3(0.0, 0.85, 0.0))
	var mid: String = "piknik_%d_%d" % [int(c.x), int(c.y)]
	_piknik.append({"p": c, "id": mid})
	# insanlar
	var izg: String = String(IZGARACI[absi(hm) % IZGARACI.size()])
	var ip: Vector3 = mp + ox * 0.65
	_kisi(izg, Vector2(ip.x, ip.z), -Vector2(ox.x, ox.z), "izgara", float(hm % 5))
	var adet: int = 2 + absi(hm) % 2
	for i in adet:
		var s: float = float(i) - float(adet - 1) * 0.5
		var kp: Vector3 = o + ox * (s * 0.8) - oz * (0.45 if i % 2 == 0 else -0.45)
		var bak: Vector2 = Vector2(oz.x, oz.z) * (1.0 if i % 2 == 0 else -1.0)
		var kip: String = "cay" if i == 1 else "otur"
		var ad: String = String(OTURAN[absi(hm + i * 3) % OTURAN.size()])
		if kip == "cay":
			_kisi(ad, Vector2(kp.x, kp.z) - bak * 0.4, bak, "cay", float(i) * 1.3)
		else:
			_kisi(ad, Vector2(kp.x, kp.z), bak, "otur", float(i) * 1.3)


func _mangal(st: SurfaceTool, mp: Vector3, ox: Vector3, oz: Vector3) -> void:
	var gri: Color = Color(0.22, 0.22, 0.23)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			VM.box(st, mp + ox * (0.28 * float(sx)) + oz * (0.13 * float(sz)) + Vector3(0.0, 0.3, 0.0), Vector3(0.03, 0.6, 0.03), gri)
	VM.box(st, mp + Vector3(0.0, 0.66, 0.0), (ox * 0.65 + oz * 0.32).abs() + Vector3(0.0, 0.12, 0.0), Color(0.15, 0.15, 0.15))
	VM.box(st, mp + Vector3(0.0, 0.735, 0.0), (ox * 0.62 + oz * 0.3).abs() + Vector3(0.0, 0.01, 0.0), Color(0.6, 0.6, 0.62))   # ızgara teli
	for k in 4:
		VM.box(st, mp + ox * (float(k) * 0.14 - 0.21) + Vector3(0.0, 0.75, 0.0), (ox * 0.08 + oz * 0.05).abs() + Vector3(0.0, 0.03, 0.0), Color(0.45, 0.25, 0.15))   # köfte/sucuk
	var km: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = (ox * 0.58 + oz * 0.26).abs() + Vector3(0.0, 0.03, 0.0)
	km.mesh = bm
	km.material_override = _koz_mat
	km.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	km.position = mp + Vector3(0.0, 0.71, 0.0)
	km.visibility_range_end = 90.0
	_root.add_child(km)


# ---------- balkon mangalı ----------
func _balkonlar(st: SurfaceTool, pm: Vector2, oran: float) -> void:
	var r: float = 45.0
	var aday: Array = []
	for ty in range(int(floor((pm.y - r) / 6.0)), int(floor((pm.y + r) / 6.0)) + 1):
		for tx in range(int(floor((pm.x - r) / 6.0)), int(floor((pm.x + r) / 6.0)) + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not BH.BALKON.has(k):
				continue
			for e in (BH.BALKON[k] as Dictionary).values():
				var a: Array = e
				if String(a[5]) != String(Game.region) or bool(a[6]):   # çamaşır ipli balkonda mangal yok
					continue
				var c: Vector2 = a[0]
				var hs: float = _hash(int(c.x * 3.0) + Game.day * 5, int(c.y * 3.0) + int(float(a[2]) * 10.0))
				if hs > 0.08 * oran:
					continue
				aday.append([c.distance_to(pm), a])
	aday.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	var n: int = 0
	for e in aday:
		if n >= 2:
			break
		var a: Array = e[1]
		var c: Vector2 = a[0]
		var di: Vector2 = BH.DIS[int(a[1])]
		var yb: float = float(a[4]) + float(a[2]) + 0.15
		var bo: Vector2 = Vector2(-di.y, di.x)
		var yan: float = minf(float(a[3]) * 0.3, 0.9)
		var mp2: Vector2 = c + di * 0.55 + bo * yan
		var mp: Vector3 = Vector3(mp2.x, yb, mp2.y)
		var o3: Vector3 = Vector3(bo.x, 0.0, bo.y)
		var d3: Vector3 = Vector3(di.x, 0.0, di.y)
		_mangal(st, mp, o3, d3)
		_kaynak.append(mp + Vector3(0.0, 0.85, 0.0) + d3 * 0.3)
		var kp: Vector2 = mp2 - bo * 0.65
		var nd_ad: String = String(IZGARACI[absi(int(c.x * 7.0 + c.y)) % IZGARACI.size()])
		_kisi(nd_ad, kp, bo, "izgara", float(n) * 2.1, yb)
		_balkon.append({"p": c + di * 2.5, "id": "balkon_%d_%d_%d" % [int(c.x), int(c.y), int(yb)]})
		n += 1


func _kisi(ad: String, p: Vector2, bak: Vector2, kip: String, sd: float, y: float = -9999.0) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var yy: float = y if y > -9000.0 else TR3.at(p.x, p.y)
	nd.position = Vector3(p.x, yy, p.y)
	var b: Vector2 = bak.normalized()
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	for e in _piknik:
		if (e["p"] as Vector2).distance_to(pm) < 3.8:
			return {"tur": "piknik", "id": String(e["id"])}
	for e in _balkon:
		if (e["p"] as Vector2).distance_to(pm) < 4.5:
			return {"tur": "balkon", "id": String(e["id"])}
	return {}


func hud_prompt() -> Dictionary:
	var y: Dictionary = _yakin()
	if y.is_empty():
		return {}
	if String(y["tur"]) == "piknik":
		return {"prompt": "Parkta mangal keyfi", "prompt_sub": "E: afiyet olsun · mangal yasak · mangal alanı", "prompt_key": "E"}
	return {"prompt": "Balkonda Pazar mangalı — duman aşağı iniyor", "prompt_sub": "E: yukarı seslen · alt kat komşusu · bir şiş de bize", "prompt_key": "E"}


func key_e() -> bool:
	var y: Dictionary = _yakin()
	if y.is_empty():
		return false
	var id: String = String(y["id"])
	var bayrak: String = "mangal_" + id
	var yapildi: bool = int(Game.flags.get(bayrak, -1)) == Game.day
	if String(y["tur"]) == "piknik":
		var ops: Array = [{"t": "\"Afiyet olsun\" de", "cb": func() -> void: _piknik_ikram(bayrak)}]
		if not yapildi:
			ops.append({"t": "Çimde mangal yasak uyarısı", "cb": func() -> void: _piknik_yasak(bayrak)})
			ops.append({"t": "Mangal alanını göster", "cb": func() -> void: _piknik_alan(bayrak)})
		w.main.menu.open("Örtü serilmiş, mangal kızarmış; köfte kokusu çimenlere yayılmış. Amca kartonla közü yelpazeliyor, teyze termostan çay dolduruyor. Seni görünce herkes bir an dondu.", ops)
		return true
	var ops2: Array = [{"t": "Alt kat komşusunu dinle", "cb": _balkon_dinle}]
	if not yapildi:
		ops2.append({"t": "Yukarı seslen: duman alt kata gidiyor", "cb": func() -> void: _balkon_seslen(bayrak)})
		ops2.append({"t": "\"Komşu, bir şiş de bize!\"", "cb": func() -> void: _balkon_sis(bayrak)})
	w.main.menu.open("Yukarıdaki balkondan köz dumanı cepheyi yalayarak yükseliyor; alt kattaki camlar kapalı, perdeler çekili. Mangalın başındaki amca seni fark etmedi bile.", ops2)
	return true


func _enerji(n: int) -> void:
	Game.energy = mini(100, int(Game.energy) + n)
	Game.stats_changed.emit()


func _piknik_ikram(bayrak: String) -> void:
	if int(Game.flags.get(bayrak + "_ikram", -1)) == Game.day:
		Game.toast.emit("\"Yine mi geldin abi? Gel gel, köfte bitti ama közde mısır var.\" Bu sefer yalnız selamlaştınız.")
		return
	Game.flags[bayrak + "_ikram"] = Game.day
	Game.advance_minutes(10)
	_enerji(10)
	Game.toast.emit(String(PIKNIK_IKRAM[Game.day % PIKNIK_IKRAM.size()]))


func _piknik_yasak(bayrak: String) -> void:
	Game.flags[bayrak] = Game.day
	Game.advance_minutes(5)
	Game.apply_fx({"amir": 1, "vicdan": -1})
	Game.toast.emit(PIKNIK_YASAK)


func _piknik_alan(bayrak: String) -> void:
	Game.flags[bayrak] = Game.day
	Game.advance_minutes(6)
	Game.apply_fx({"vicdan": 1})
	Game.toast.emit(PIKNIK_ALAN)


func _balkon_dinle() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(BALKON_DINLE[Game.day % BALKON_DINLE.size()]))


func _balkon_seslen(bayrak: String) -> void:
	Game.flags[bayrak] = Game.day
	Game.advance_minutes(2)
	Game.apply_fx({"amir": 1})
	Game.toast.emit(BALKON_SESLEN)


func _balkon_sis(bayrak: String) -> void:
	Game.flags[bayrak] = Game.day
	Game.advance_minutes(4)
	_enerji(5)
	Game.toast.emit(BALKON_SIS)

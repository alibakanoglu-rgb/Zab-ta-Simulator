extends Node3D
# v246 D-ÇEŞİT kalan "sonbaharda ağaç dibinde dökülmüş yaprak" + D-GRAFİK: Dökülen ve uçuşan yapraklar.
#  * sokak_kimlik3d'nin cadde ağaçları (`SK.AGACLAR`) çevresinde, kaldırım şeridine (duvar ile kaldırım kenarı arası)
#    yassı yaprak kümeleri: ağaç çukurunda yoğun, cadde boyunca seyrelir, rüzgâr altına doğru kayar. Tek MultiMesh.
#  * Takvim ayına göre (agac_ruzgar3d.takvim_ayi): Eylül birkaç sarı yaprak, Ekim-Kasım halı gibi (sarı, turuncu,
#    kızıl, kahve), Aralık hâlâ bol ama kahveleşmiş, Ocak-Şubat çürümüş koyu kahve kalıntı, Mart'tan Ağustos'a yok.
#    Ay içinde gün gün bir sonraki aya kayar. Yağmurda yerdeki yapraklar koyulaşır (ıslak).
#  * Uçuşan yapraklar: oyuncuya en yakın birkaç ağacın tacından dönerek süzülen yapraklar, rüzgâr yönünde
#    (agac_ruzgar3d'nin "yon"/"ruzgar" değerleri) savrulur. Palmiyeden yaprak dökülmez.
#  * Kalite: Düşük'te kapalı, Orta'da yerde ≤1800 yaprak + 5 ağaçtan düşüş, Yüksek'te ≤3200 + 9 ağaç.
# KAPATMA: ENABLED = false → yerde ve havada yaprak yok. Yalnız uçuşanlar: UCUSAN = false.

const ENABLED: bool = true
const UCUSAN: bool = true
const SK = preload("res://world3d/sokak_kimlik3d.gd")
const AR = preload("res://world3d/agac_ruzgar3d.gd")
const YS = preload("res://world3d/yaprak_supur3d.gd")   # v256 süpürülen kaldırım (YS.ENABLED)
const PX_M: float = 8.0
const R_YER: float = 70.0
const YENILE_M: float = 22.0
const EN_COK: Array = [0, 1800, 3200]
const DUSEN_AGAC: Array = [0, 5, 9]
# takvim ayı → [yerde yoğunluk, düşen yoğunluk, renk karışımı 0 yeşil-sarı … 1 taze sonbahar … 2 çürük kahve]
const AY: Dictionary = {
	1: [0.3, 0.0, 2.0], 2: [0.18, 0.0, 2.0], 3: [0.05, 0.0, 2.0], 4: [0.0, 0.0, 2.0], 5: [0.0, 0.0, 0.0],
	6: [0.0, 0.0, 0.0], 7: [0.0, 0.0, 0.0], 8: [0.03, 0.03, 0.0], 9: [0.16, 0.2, 0.3], 10: [0.55, 0.55, 0.8],
	11: [0.95, 0.85, 1.0], 12: [0.75, 0.4, 1.5],
}
const TAZE: Array = [Color(0.86, 0.66, 0.16), Color(0.9, 0.48, 0.12), Color(0.72, 0.25, 0.1), Color(0.55, 0.33, 0.14), Color(0.8, 0.72, 0.3)]
const YESIL: Array = [Color(0.62, 0.66, 0.22), Color(0.75, 0.7, 0.25), Color(0.5, 0.55, 0.2)]
const CURUK: Array = [Color(0.33, 0.23, 0.14), Color(0.27, 0.19, 0.12), Color(0.4, 0.3, 0.18), Color(0.22, 0.17, 0.11)]

var w = null
var _mm: MultiMesh = null
var _mmi: MultiMeshInstance3D = null
var _yer_mat: StandardMaterial3D = null
var _ucan_mat: StandardMaterial3D = null
var _ucanlar: Array = []
var _t: float = 0.79   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _anahtar: String = ""
var _islak: bool = false


func setup(w3d) -> void:
	w = w3d
	if not ENABLED:
		set_process(false)
		return
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(0.13, 0.09)
	_yer_mat = StandardMaterial3D.new()
	_yer_mat.vertex_color_use_as_albedo = true
	_yer_mat.roughness = 0.88
	_yer_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	pm.material = _yer_mat
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = pm
	_mm.instance_count = EN_COK[2]
	_mm.visible_instance_count = 0
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "DokulenYaprak"
	_mmi.multimesh = _mm
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.visibility_range_end = 75.0
	add_child(_mmi)
	_ucan_mat = StandardMaterial3D.new()
	_ucan_mat.vertex_color_use_as_albedo = true
	_ucan_mat.roughness = 0.85
	_ucan_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ucan_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_ucan_mat.billboard_keep_scale = true


func _kalite() -> int:
	if w.atmo != null and w.atmo.get("quality") != null:
		return clampi(int(w.atmo.quality), 0, 2)
	return 1


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


# Ay içinde bir sonraki aya doğru kayan [yer, düşen, renk].
func _mevsim() -> Array:
	var ay: int = AR.takvim_ayi()
	var sonra: int = ay % 12 + 1
	var f: float = float((Game.day - 1) % 30) / 30.0
	var a: Array = AY[ay]
	var b: Array = AY[sonra]
	return [lerpf(float(a[0]), float(b[0]), f), lerpf(float(a[1]), float(b[1]), f), lerpf(float(a[2]), float(b[2]), f)]


func _renk(rr: RandomNumberGenerator, km: float) -> Color:
	var c: Color
	if km < 1.0:
		var y: Color = YESIL[rr.randi() % YESIL.size()]
		var t: Color = TAZE[rr.randi() % TAZE.size()]
		c = y.lerp(t, clampf(km + rr.randf_range(-0.25, 0.25), 0.0, 1.0))
	else:
		var t2: Color = TAZE[rr.randi() % TAZE.size()]
		var k: Color = CURUK[rr.randi() % CURUK.size()]
		c = t2.lerp(k, clampf(km - 1.0 + rr.randf_range(-0.2, 0.2), 0.0, 1.0))
	var p: float = rr.randf_range(0.85, 1.1)
	return Color(c.r * p, c.g * p, c.b * p)


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.7
	var q: int = _kalite()
	var ms: Array = _mevsim()
	var gizle: bool = q == 0 or _icerde() or float(ms[0]) < 0.01
	_mmi.visible = not gizle
	if gizle:
		_ucan_temizle()
		return
	var pm: Vector2 = w.main.player.position / PX_M
	var islak: bool = _yagmur()
	if islak != _islak:
		_islak = islak
		_yer_mat.albedo_color = Color(0.62, 0.6, 0.58) if islak else Color(1, 1, 1)
		_yer_mat.roughness = 0.35 if islak else 0.88
	var anahtar: String = "%d|%d|%d|%s|%d|%d" % [SK.AGAC_SURUM, Game.day, q, String(Game.region), int(Game.hour()) if YS.ENABLED else 0, YS.SURUM]
	if anahtar != _anahtar or pm.distance_to(_merkez) > YENILE_M:
		_anahtar = anahtar
		_merkez = pm
		_yer_kur(pm, ms, q)
		_ucan_kur(pm, ms, q)
	_ruzgar_ver()



func _yer_kur(pm: Vector2, ms: Array, q: int) -> void:
	var yog: float = float(ms[0])
	var km: float = float(ms[2])
	var aday: Array = []
	for e in SK.AGACLAR:
		var a: Array = e
		if String(a[4]) == "palmiye" or String(a[4]) == "yok":
			continue
		var p: Vector2 = a[0]
		var d: float = p.distance_to(pm)
		if d < R_YER:
			aday.append([d, a])
	aday.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	var en: int = EN_COK[q]
	var n: int = 0
	var ry: Vector2 = _ruzgar_yonu()
	for e in aday:
		if n >= en:
			break
		var a: Array = e[1]
		var p: Vector2 = a[0]
		var y0: float = float(a[1])
		var yola3: Vector3 = a[2]
		var boy3: Vector3 = a[3]
		var yola: Vector2 = Vector2(yola3.x, yola3.z)
		var boy: Vector2 = Vector2(boy3.x, boy3.z)
		var rr: RandomNumberGenerator = RandomNumberGenerator.new()
		rr.seed = int(p.x * 13.0) * 7919 + int(p.y * 7.0) * 31 + Game.day
		var adet: int = int(yog * (55.0 + rr.randf() * 35.0) * YS.oran(p))   # v256 çöpçü süpürdüyse az
		var kayma: float = ry.dot(boy) * 0.9          # rüzgâr altına doğru cadde boyunca kayma
		for i in adet:
			if n >= en:
				break
			var lp: Vector2
			if i < adet / 4:
				lp = p + Vector2(rr.randf_range(-0.42, 0.42), rr.randf_range(-0.42, 0.42))   # ağaç çukurunda
			else:
				var g: float = (rr.randf() + rr.randf() + rr.randf() - 1.5) * 2.6 + kayma
				lp = p + boy * g + yola * rr.randf_range(-0.72, 0.68)
			var yy: float = y0 + 0.028 + float(i % 7) * 0.0012
			var b: Basis = Basis(Vector3.UP, rr.randf() * TAU)
			b = b * Basis(Vector3.RIGHT, rr.randf_range(-0.25, 0.25))
			var sc: float = rr.randf_range(0.75, 1.35)
			b = b.scaled(Vector3(sc, 1.0, sc))
			_mm.set_instance_transform(n, Transform3D(b, Vector3(lp.x, yy, lp.y)))
			_mm.set_instance_color(n, _renk(rr, km))
			n += 1
	_mm.visible_instance_count = n


func _ruzgar_yonu() -> Vector2:
	var m: Material = AR.malzeme(null)
	if m is ShaderMaterial:
		var v = (m as ShaderMaterial).get_shader_parameter("yon")
		if v is Vector2:
			return v
	return Vector2(0.8, 0.6)


func _ruzgar_gucu() -> float:
	var m: Material = AR.malzeme(null)
	if m is ShaderMaterial:
		var v = (m as ShaderMaterial).get_shader_parameter("ruzgar")
		if v is float:
			return v
	return 0.5


func _ucan_temizle() -> void:
	for p in _ucanlar:
		if is_instance_valid(p):
			(p as Node).queue_free()
	_ucanlar.clear()


func _ucan_kur(pm: Vector2, ms: Array, q: int) -> void:
	_ucan_temizle()
	if not UCUSAN or float(ms[1]) < 0.02:
		return
	var aday: Array = []
	for e in SK.AGACLAR:
		var a: Array = e
		if String(a[4]) == "palmiye" or String(a[4]) == "yok":
			continue
		var d: float = (a[0] as Vector2).distance_to(pm)
		if d < 45.0:
			aday.append([d, a])
	aday.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	var km: float = float(ms[2])
	var rr: RandomNumberGenerator = RandomNumberGenerator.new()
	rr.seed = Game.day * 131 + 7
	var gr: Gradient = Gradient.new()
	gr.set_color(0, _renk(rr, km))
	gr.set_color(1, _renk(rr, km))
	gr.add_point(0.5, _renk(rr, km))
	for i in mini(DUSEN_AGAC[q], aday.size()):
		var a: Array = aday[i][1]
		var p: Vector2 = a[0]
		var pr: CPUParticles3D = CPUParticles3D.new()
		pr.amount = maxi(2, int(7.0 * float(ms[1])))
		pr.lifetime = 7.0
		pr.randomness = 0.6
		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(0.12, 0.085)
		qm.material = _ucan_mat
		pr.mesh = qm
		pr.color_initial_ramp = gr
		pr.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		pr.emission_box_extents = Vector3(1.5, 0.6, 1.5)
		pr.direction = Vector3(0.0, -1.0, 0.0)
		pr.spread = 40.0
		pr.initial_velocity_min = 0.1
		pr.initial_velocity_max = 0.35
		pr.angular_velocity_min = -260.0
		pr.angular_velocity_max = 260.0
		pr.angle_min = 0.0
		pr.angle_max = 360.0
		pr.damping_min = 0.3
		pr.damping_max = 0.8
		pr.local_coords = false
		pr.position = Vector3(p.x, float(a[1]) + 4.3, p.y)
		pr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pr.visibility_range_end = 55.0
		add_child(pr)
		_ucanlar.append(pr)
	_ruzgar_ver()


# Rüzgâr: yapraklar ağır ağır düşerken rüzgâr yönünde savrulur (yerçekimi + yatay itiş).
func _ruzgar_ver() -> void:
	if _ucanlar.is_empty():
		return
	var y: Vector2 = _ruzgar_yonu()
	var g: float = _ruzgar_gucu()
	var dus: float = -0.55 if not _islak else -0.9
	var it: Vector3 = Vector3(y.x, 0.0, y.y) * (0.25 + 0.6 * g)
	for p in _ucanlar:
		if is_instance_valid(p):
			(p as CPUParticles3D).gravity = it + Vector3(0.0, dus, 0.0)

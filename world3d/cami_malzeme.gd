extends RefCounted
# v370 gerçekçilik turu (FAZ 7 ilkesi): camilerin taş ve kurşun malzemesi + gece projektör aydınlatması.
#  * cami3d.build sonunda caminin taş renkleri desenleriyle kaydedilir (taş / almaşık tuğla / sıva).
#  * landmarks._merge renk başına birleşik mesh'e StandardMaterial yerine buradaki ShaderMaterial'i verir:
#    world3d/cami_tas.gdshader (kesme taş blok + derz + kir), world3d/kursun.gdshader (kurşun levha + patina).
#    Kurşun malzeme tüm simge yapıların kurşun kubbe/külahına uygulanır (aynı renk).
#  * landmarks._process → tick(): akşam 18.30-20.00 arası yanar, sabah 05.30-07.00 arası söner ("gece" katsayısı).
# KAPATMA: ENABLED = false → v369 düz renkli malzemeler, gece ışığı yok.

const ENABLED: bool = true
const LEAD: Color = Color(0.52, 0.58, 0.63)
const CAM: Color = Color(0.2, 0.26, 0.3)         # v402: cami pencere camı (cami3d.CAM ile aynı) — yansır, gece içerden sarı yanar
const PIRINC: Color = Color(0.76, 0.6, 0.28)      # v402 kapı tokmağı (taş desenine girmesin)
# v474 kilise malzemesi: sıvalı/beyaz kiliseler kireç badana (desen 3, kilise başına zemin kotu), kiremit çatılar alaturka
# kiremit (desen 4: oluk-kapak sıraları, bindirme gölgesi, kiremit başına ton, oluklarda kir ve yosun).
# KAPATMA: KILISE_MALZEME = false → v455 görünümü (sıva da kesme taş deseni, kiremit düz renk).
const KILISE_MALZEME: bool = true
const KIREMIT: Color = Color(0.6, 0.32, 0.23)    # kilise3d.KIREMIT ile aynı
const VITRAY: Color = Color(0.21, 0.25, 0.31)    # v477 kilise3d.VITRAY ile aynı (renkli kurşunlu cam)
const SH_VITRAY: Shader = preload("res://world3d/vitray.gdshader")
const CAM_ISIK: Color = Color(1.0, 0.76, 0.42)
const SH_TAS: Shader = preload("res://world3d/cami_tas.gdshader")
const SH_KURSUN: Shader = preload("res://world3d/kursun.gdshader")
# v429 Ayasofya dış sıvası (Fossati bantları, dökük sıvada Bizans tuğlası, yağmur izi, dip nemi).
# KAPATMA: AYASOFYA_SIVA = false → v370 lekeli düz sıva (cami_tas desen 2).
const AYASOFYA_SIVA: bool = true
const SH_SIVA: Shader = preload("res://world3d/ayasofya_siva.gdshader")

static var _desen: Dictionary = {}      # Color → 0 taş, 1 tuğla, 2 sıva, 3 kireç badana (v435), 4 kiremit (v474)
static var _mats: Dictionary = {}       # Color → ShaderMaterial
static var _son_ms: int = -100000
static var _gece: float = -1.0
static var _taban_renk: Dictionary = {}   # v435 Color → zemin kotu (desen 3 badana)
static var _taban: float = 0.0         # v429 sıvalı caminin zemin kotu (dip nemi için)


# Caminin parçalarındaki taş renklerini kaydet (mermer, koyu pencere, kurşun, servi, gövde dışı renkler hariç).
static func kaydet(root: Node, renk: String) -> void:
	if not ENABLED:
		return
	var d: int = 1 if renk == "tugla" else (2 if renk == "ayasofya" else 0)
	if KILISE_MALZEME and (renk == "siva" or renk == "beyaz"):
		d = 3
	if d == 2 and root is Node3D:
		_taban = (root as Node3D).position.y
	var stack: Array = [root]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		for ch in nd.get_children():
			stack.append(ch)
		var mi: MeshInstance3D = nd as MeshInstance3D
		if mi == null:
			continue
		var m: StandardMaterial3D = mi.material_override as StandardMaterial3D
		if m == null:
			continue
		var c: Color = m.albedo_color
		var mx: float = maxf(c.r, maxf(c.g, c.b))
		var mn: float = minf(c.r, minf(c.g, c.b))
		if c.is_equal_approx(LEAD) or c.is_equal_approx(PIRINC) or mx - mn < 0.045 or c.g > c.r or (c.r + c.g + c.b) / 3.0 < 0.35:
			continue
		if KILISE_MALZEME and c.is_equal_approx(KIREMIT):
			_desen[c] = 4
			continue
		_desen[c] = d
		if d == 3 and KILISE_MALZEME and root is Node3D:
			_taban_renk[c] = (root as Node3D).position.y


# Birleşik mesh için malzeme; bu modülün işi değilse null.
static func mat_for(c: Color) -> Material:
	if not ENABLED:
		return null
	if _mats.has(c):
		return _mats[c]
	if c.is_equal_approx(CAM):
		var gm: StandardMaterial3D = StandardMaterial3D.new()
		gm.albedo_color = CAM
		gm.metallic = 0.45
		gm.roughness = 0.1
		gm.emission_enabled = true
		gm.emission = CAM_ISIK
		gm.emission_energy_multiplier = maxf(0.0, _gece) * 1.1
		_mats[c] = gm
		return gm
	if KILISE_MALZEME and c.is_equal_approx(VITRAY):
		var vm: ShaderMaterial = ShaderMaterial.new()
		vm.shader = SH_VITRAY
		vm.set_shader_parameter("gece", maxf(0.0, _gece))
		_mats[c] = vm
		return vm
	var sh: Shader = null
	var d: int = 0
	if c.is_equal_approx(LEAD):
		sh = SH_KURSUN
	elif _desen.has(c):
		sh = SH_TAS
		d = int(_desen[c])
	if sh == null:
		return null
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("albedo", Color(c.r, c.g, c.b))
	if sh == SH_TAS and d == 2 and AYASOFYA_SIVA:
		sm.shader = SH_SIVA
		sm.set_shader_parameter("taban", _taban)
	elif sh == SH_TAS:
		sm.set_shader_parameter("desen", float(d))
		if d == 3:
			sm.set_shader_parameter("taban", float(_taban_renk.get(c, 0.0)))
	sm.set_shader_parameter("gece", maxf(0.0, _gece))
	_mats[c] = sm
	return sm


static func gece_of(h: float) -> float:
	var aksam: float = smoothstep(18.5, 20.0, h)
	var sabah: float = 1.0 - smoothstep(5.5, 7.0, h)
	return maxf(aksam, sabah)


# Saniyede bir gece katsayısını günceller (landmarks._process çağırır).
static func tick() -> void:
	if not ENABLED or _mats.is_empty():
		return
	var now: int = Time.get_ticks_msec()
	if now - _son_ms < 1000:
		return
	_son_ms = now
	var g: float = gece_of(Game.hour())
	if absf(g - _gece) < 0.01:
		return
	_gece = g
	preload("res://world3d/cami_kandil3d.gd").tick(g)   # v410 şerefe kandilleri / mahya
	for k in _mats:
		var mt: Material = _mats[k]
		if mt is ShaderMaterial:
			(mt as ShaderMaterial).set_shader_parameter("gece", g)
		elif mt is StandardMaterial3D:
			(mt as StandardMaterial3D).emission_energy_multiplier = g * 1.1   # v402 pencere camı

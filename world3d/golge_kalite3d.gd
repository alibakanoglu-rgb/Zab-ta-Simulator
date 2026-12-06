extends Node
# v338 G-GRAFİK (f) "dinamik gölge kalitesi (yakın cascade)": güneş gölgesini kaliteye ve duruma göre ayarlar.
#  * Kademeler (cascade): Düşük 2 kademe, Orta 4 kademe (ilki yakın 0-~10 m: karakter/bank/direk gölgesi keskin;
#    Godot varsayılanı 0-14 m), Yüksek 4 kademe (yakın ~0-11 m, toplam mesafe daha uzun) + kademe geçişlerinde yumuşak karışım (blend_splits).
#  * Gölge atlası: Düşük 2048, Orta/Yüksek 4096. Yumuşak filtre: Düşük sert, Orta düşük, Yüksek orta kalite;
#    Yüksek'te güneşin açısal boyutu (PCSS): gölge temas noktasında keskin, uzağa doğru yumuşar.
#  * Durum: mekân/çarşı içinde mesafe 40 m (aynı atlas küçük alana: iç mekânda çok net), hızlı araç sürerken ×1,3
#    (önündeki yol gölgesiz kalmasın), alçak güneşte (sabah/akşam) ×1,15 + yüksek normal sapması (uzun gölgede
#    "gölge sivilcesi" olmasın), gece ay ışığında ×0,55 (zaten belli belirsiz, boşa çizim olmasın).
#  * Mesafe her kare değil, hedef %12'den fazla değişince atlanır (kademe sınırları sürekli kayıp titremesin).
# Bağlar: world3d.gd (_ready'de kurulur), atmosphere3d.gd (quality, SHADOW_M). KAPATMA: ENABLED = false → v337 gölgesi
#  (atmosphere3d'nin sabit mesafesi, Godot varsayılan kademeleri).

const ENABLED: bool = true
const ATM = preload("res://world3d/atmosphere3d.gd")
const ATLAS: Array = [2048, 4096, 4096]
const BOLME: Array = [[0.15, 0.3, 0.6], [0.07, 0.2, 0.5], [0.05, 0.16, 0.42]]
const IC_MESAFE: float = 40.0

var w = null
var _q: int = -1
var _hedef: float = 0.0
var _t: float = 0.0


func setup(w3d) -> void:
	w = w3d
	set_process(ENABLED)


func _kalite() -> int:
	if w == null or w.atmo == null:
		return 1
	return clampi(int(w.atmo.quality), 0, 2)


func _uygula_kalite(q: int) -> void:
	_q = q
	var sun: DirectionalLight3D = w.sun
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if q >= 1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	var b: Array = BOLME[q]
	sun.directional_shadow_split_1 = float(b[0])
	sun.directional_shadow_split_2 = float(b[1])
	sun.directional_shadow_split_3 = float(b[2])
	sun.directional_shadow_blend_splits = q >= 2
	sun.directional_shadow_fade_start = 0.85
	sun.shadow_bias = 0.03
	sun.light_angular_distance = 0.35 if q >= 2 else 0.0
	RenderingServer.directional_shadow_atlas_set_size(int(ATLAS[q]), true)
	var f: int = RenderingServer.SHADOW_QUALITY_HARD
	if q == 1:
		f = RenderingServer.SHADOW_QUALITY_SOFT_LOW
	elif q >= 2:
		f = RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM
	RenderingServer.directional_soft_shadow_filter_set_quality(f)
	_hedef = 0.0


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.sun == null or w.main == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.25
	var q: int = _kalite()
	if q != _q:
		_uygula_kalite(q)
	var sun: DirectionalLight3D = w.sun
	var m: float = float(ATM.SHADOW_M[q])
	var ic: bool = (w.mekan != null and bool(w.mekan.inside)) or (w.carsi != null and bool(w.carsi.inside))
	var h: float = Game.hour()
	var elev: float = sin((h - 6.0) / 12.0 * PI)
	var gece: bool = elev < 0.05
	var alcak: float = clampf(1.0 - elev / 0.3, 0.0, 1.0) if not gece else 0.0
	if ic:
		m = IC_MESAFE
	else:
		var car = w.main.car
		if car != null and bool(car.driving) and absf(float(car.speed)) > 80.0:
			m *= 1.3
		m *= 1.0 + 0.15 * alcak
		if gece:
			m *= 0.55
	sun.shadow_normal_bias = 1.0 + 1.2 * alcak
	# atmosphere3d.set_quality mesafeyi kendi değerine çekmiş olabilir: o da yeniden uygulama sebebi
	if _hedef <= 0.0 or absf(m - _hedef) / _hedef > 0.12 or absf(sun.directional_shadow_max_distance - _hedef) > 0.5:
		_hedef = m
		sun.directional_shadow_max_distance = m

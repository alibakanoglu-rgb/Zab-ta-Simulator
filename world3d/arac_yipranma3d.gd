extends Node3D
# v364 D11+ kalan "`arac_bakim` bayrağının oyuncu aracına etkisi": zabıta aracının yıpranması ve sanayi bakımı.
#  * Araç durumu 0-100 (Game.flags.arac_durum, ilk oyunda 72). Sürdükçe azalır (km başına 1,5), çarpışmada −3,
#    sert çarpışmada −8. Oto tamircide (oto_tamir_ici3d) "aracına baktır" yapınca (arac_bakim bayrağı o gün) 100'e çıkar.
#  * Etki (world/player_car.gd verim / hiz_k / fren_k):
#      85+ : bakımlı — hızlanma ×1,05 ("motor kedi gibi")
#      50-85: normal
#      30-50: hızlanma ×0,88, azami hız ×0,92; egzozdan ince gri duman
#      <30 : hızlanma ×0,75, azami hız ×0,85, fren ×0,85; gaza basarken 25-50 sn'de bir "öksürme" (hız bir anlığına
#            düşer, balon + toast); egzozdan koyu duman. <15'te duman kapkara.
#  * Araca binince durum 50'nin altındaysa günde bir uyarı ("Araç durumu 42/100: ..."). 30'un altında güne
#    başlarken Amir Rıza telsizden "sanayiye götür" der (günde bir, ölçü değişmez).
# Bağlar: world3d.gd (tek satır, car_root kurulduktan sonra), oto_tamir_ici3d (seçenekte durum yazısı).
# KAPATMA: ENABLED = false → araç hep eski performans (çarpanlar 1), duman yok.

const ENABLED: bool = true
const PX: float = 8.0
const BASLANGIC: float = 72.0
const KM_ASINMA: float = 1.5
const CARPMA: float = 3.0
const SERT_CARPMA: float = 8.0
const OKSUR: Array = ["Motor öksürdü: \"pöh... pöh-pöh.\" Araç bir an düşündü, sonra devam etti. Sanayiye uğramanın vakti gelmiş.",
	"Araç hıçkırdı. Arkadaki minibüs şoförü camdan: \"Abi o aracı belediye mi aldı, müzeden mi?\"",
	"Gaz pedalı boşa bastı, motor iç çekti. Torpidodaki tespih sallandı. (Sanayide bakım: oto tamirci)",
	"Egzozdan bir bulut çıktı; kaldırımdaki amca öksürdü, sen de öksürdün. Araç öksürmeyi sürdürdü."]
const BALON: Array = ["Pöh-pöh!", "Ihhh... hıh!", "Tık tık tık...", "Pırrr-pöh!"]
const BIN_UYARI: Array = ["Araç durumu %d/100: direksiyon titriyor, fren pedalı biraz derinde. Oto tamircide bakım iyi gelir.",
	"Araç durumu %d/100: kontağı çevirince motor iki kez düşündü. Torpidoda üç ay önceki servis fişi duruyor.",
	"Araç durumu %d/100: gösterge panelinde tanımadığın bir lamba yanıyor. Sanayide bir usta \"o lamba hep yanar\" der, yine de baktır."]
const AMIR: Array = ["Telsiz — Amir Rıza: \"Garajdan aradılar, araç yağ damlatıyormuş. Bugün sanayiye götür, fişini getir. Belediye öder... sonra.\"",
	"Telsiz — Amir Rıza: \"Dün aracın egzozu yüzünden vatandaş şikâyet etmiş: 'Zabıta aracı kirliliği denetlesin, kendisi kirletmesin.' Sanayiye.\""]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _son_p: Vector2 = Vector2.ZERO
var _surdu: bool = false
var _koyu_son: float = -1.0
var _gun: int = -1
var _oksur_t: float = 30.0
var _duman: CPUParticles3D = null
var _t: float = 0.0


func setup(world) -> void:
	w = world
	_rng.randomize()
	set_process(ENABLED)
	if not ENABLED:
		return
	w.main.car.crash.connect(_carpti)
	_duman = CPUParticles3D.new()
	_duman.amount = 26
	_duman.lifetime = 1.6
	_duman.emitting = false
	_duman.local_coords = false
	_duman.direction = Vector3(0.0, 0.6, 1.0)
	_duman.spread = 18.0
	_duman.initial_velocity_min = 0.6
	_duman.initial_velocity_max = 1.3
	_duman.gravity = Vector3(0.0, 0.55, 0.0)
	_duman.damping_min = 0.4
	_duman.damping_max = 0.8
	_duman.scale_amount_min = 0.6
	_duman.scale_amount_max = 1.6
	var sc: Curve = Curve.new()
	sc.add_point(Vector2(0.0, 0.35))
	sc.add_point(Vector2(1.0, 1.0))
	_duman.scale_amount_curve = sc
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.32, 0.32)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	qm.material = m
	_duman.mesh = qm
	_duman.position = Vector3(0.45, 0.35, 2.35)          # arka tampon sağ altı (ileri −Z)
	if w.car_root != null:
		w.car_root.add_child(_duman)


func durum() -> float:
	return clampf(float(Game.flags.get("arac_durum", BASLANGIC)), 0.0, 100.0)


func _yaz(d: float) -> void:
	Game.flags["arac_durum"] = snappedf(clampf(d, 0.0, 100.0), 0.1)


func _carpti(_p: Vector2, _text: String, hard: bool) -> void:
	if ENABLED:
		_yaz(durum() - (SERT_CARPMA if hard else CARPMA))


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null:
		return
	var car = w.main.car
	# bakım yapıldı mı (oto_tamir_ici3d o gün bayrak koyar)
	var bg: int = int(Game.flags.get("arac_bakim", -99))
	if bg != int(Game.flags.get("arac_bakim_uyg", -99)):
		Game.flags["arac_bakim_uyg"] = bg
		_yaz(100.0)
	var d: float = durum()
	var surus: bool = bool(car.driving)
	if surus:
		var km: float = (car.position - _son_p).length() / PX / 1000.0
		if _surdu and km < 0.05:                          # ışınlanma/vapur atlaması sayılmasın
			_yaz(d - km * KM_ASINMA)
			d = durum()
		_son_p = car.position
		if not _surdu:
			_bindi(d)
	_surdu = surus
	_carpanlar(car, d)
	_t -= delta
	if _t <= 0.0:
		_t = 0.5
		_duman_ayarla(surus, d, absf(float(car.speed)))
		if _gun != int(Game.day):
			_gun = int(Game.day)
			if d < 30.0 and Game.hour() < 12.0 and _bir_kez("arac_amir"):
				Game.toast.emit(String(AMIR[_rng.randi() % AMIR.size()]))
	if surus and d < 30.0:
		var gaz: bool = Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
		if gaz and float(car.speed) > 40.0:
			_oksur_t -= delta
			if _oksur_t <= 0.0:
				_oksur_t = _rng.randf_range(25.0, 50.0)
				car.speed = float(car.speed) * 0.6
				if w.main.get("bubbles") != null:
					w.main.bubbles.say(car.position, String(BALON[_rng.randi() % BALON.size()]))
				Game.toast.emit(String(OKSUR[_rng.randi() % OKSUR.size()]))
				if _duman != null:
					_duman.restart()


func _carpanlar(car, d: float) -> void:
	var v: float = 1.0
	var h: float = 1.0
	var f: float = 1.0
	if d >= 85.0:
		v = 1.05
	elif d < 30.0:
		v = 0.75
		h = 0.85
		f = 0.85
	elif d < 50.0:
		v = 0.88
		h = 0.92
	car.verim = v
	car.hiz_k = h
	car.fren_k = f


func _bindi(d: float) -> void:
	if d < 50.0 and _bir_kez("arac_bin"):
		Game.toast.emit(String(BIN_UYARI[_rng.randi() % BIN_UYARI.size()]) % int(d))
	elif d >= 99.0 and _bir_kez("arac_bin"):
		Game.toast.emit("Araç durumu %d/100: motor kedi gibi mırlıyor, frenler yeni. Sanayi çayının hakkı verilmiş." % int(d))


func _bir_kez(k: String) -> bool:
	if int(Game.flags.get(k, -99)) == int(Game.day):
		return false
	Game.flags[k] = int(Game.day)
	return true


func _duman_ayarla(surus: bool, d: float, _hiz: float) -> void:
	if _duman == null or not is_instance_valid(_duman):
		return
	var ac: bool = surus and d < 50.0
	if _duman.emitting != ac:
		_duman.emitting = ac
	if not ac:
		return
	var koyu: float = clampf((50.0 - d) / 40.0, 0.0, 1.0)
	if absf(koyu - _koyu_son) < 0.05:
		return
	_koyu_son = koyu
	var g: float = lerpf(0.72, 0.12, koyu)
	var a: float = lerpf(0.18, 0.5, koyu)
	var gr: Gradient = Gradient.new()
	gr.set_color(0, Color(g, g, g, a))
	gr.set_color(1, Color(g + 0.1, g + 0.1, g + 0.1, 0.0))
	_duman.color_ramp = gr

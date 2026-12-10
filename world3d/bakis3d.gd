extends Node
# v105 Ö0: Bakış açısı — 3. kişi / 1. kişi / sinematik (C tuşu, döngü).
#  - 3. kişi: eski kamera (world3d._update_camera), bu dosya hiç karışmaz.
#  - 1. kişi: yürürken/scooterda oyuncunun gözünden (≈1.62 m), gövde gizli, fare doğrudan bakış, adımda hafif
#    sallanma; araç sürerken "sürücü gözü" (ön camın önü, sol koltuk hizası, fareyle ±80° bakınma, bırakınca öne döner).
#  - Sinematik: dar açı (FOV ≈ 50), yavaş yumuşak takip; 10-20 sn'de bir kendiliğinden çekim değişir:
#    geniş arka, yan profil, alçak açı, sabit sokak kamerası (oyuncu geçip gidince yeniden kurulur).
#  - Geçiş: 0.4 sn kısa karartma. Tramvay/dolmuş/otobüs/metrobüs yolculuğunda kendi kameraları geçerli (bu dosya
#    karışmaz); çarşı içi ve vapur salonunda sinematik yerine 3. kişi kullanılır (dar mekân).
#  - Kayıtta tutulmaz: her açılışta 3. kişi.
# Bağlantı: world3d._update_camera başında `bakis.cam_on()` → `bakis.camera(cam, delta)`; main.gd KEY_C → `cycle()`.
# KAPATMA: ENABLED = false (C tuşu bir şey yapmaz).

const ENABLED: bool = true
const PX: float = 8.0                    # world3d.PX_PER_M
const EYE: float = 1.62
const FADE: float = 0.4
const NAMES: Array = ["3. kişi", "1. kişi", "sinematik"]
const SHOT_NAMES: Array = ["geniş", "yan profil", "alçak açı", "sokak kamerası"]

var mode: int = 0                        # 0 = 3. kişi, 1 = 1. kişi, 2 = sinematik
var _wd = null                           # world3d
var _fade: float = 0.0
var _layer: CanvasLayer = null
var _rect: ColorRect = null
var _fov: float = 70.0
var _shot: int = 0
var _shot_t: float = 0.0
var _side: float = 1.0
var _fixed: Vector3 = Vector3.ZERO
var _fixed_ok: bool = false
var _look: Vector3 = Vector3.ZERO
var _cpos: Vector3 = Vector3.ZERO
var _snap: bool = true
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 60
	_rect = ColorRect.new()
	_rect.color = Color(0, 0, 0, 0)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_rect)
	add_child(_layer)
	_rng.randomize()


func setup(wd) -> void:
	_wd = wd


# main C tuşu: sıradaki bakış; toast metnini döndürür.
# v112: V tuşu (yürürken / scooterda): yalnız 1. kişi ↔ 3. kişi. Sinematikten V ile 3. kişiye döner.
func toggle_fp() -> String:
	if not ENABLED or _wd == null:
		return ""
	mode = 1 if mode != 1 else 0
	_fade = FADE
	_snap = true
	_wd._cam_snap = true
	return "Bakış: " + String(NAMES[mode]) + ("  (fareyle bak)" if mode == 1 else "") + "   (V: 1./3. kişi · C: sinematik)"


func cycle() -> String:
	if not ENABLED or _wd == null:
		return ""
	mode = (mode + 1) % 3
	_fade = FADE
	_snap = true
	_wd._cam_snap = true
	if mode == 2:
		_new_shot(true)
	var hint: String = ""
	match mode:
		1:
			hint = " (fareyle bak)"
		2:
			hint = " — çekim: " + String(SHOT_NAMES[_shot])
	return "Bakış: " + String(NAMES[mode]) + hint + "   (C: değiştir)"


func _riding() -> bool:
	var m = _wd.main
	return bool(m.tram.riding) or bool(m.dolmus.riding) or bool(m.otobus.riding) or bool(m.metrobus.riding) or bool(m.taksi.riding)


func _tight() -> bool:
	if _wd.carsi != null and _wd.carsi.inside:
		return true
	return _wd.vapur_salon != null and _wd.vapur_salon.inside()


func cam_on() -> bool:
	if not ENABLED or mode == 0 or _wd == null:
		return false
	if _riding():
		return false
	if mode == 2 and _tight():
		return false
	return true


func _process(delta: float) -> void:
	if _fade > 0.0:
		_fade = maxf(0.0, _fade - delta)
		var k: float = _fade / FADE
		_rect.color = Color(0, 0, 0, clampf(k * 1.6, 0.0, 1.0) * 0.85)
	elif _rect.color.a > 0.0:
		_rect.color = Color(0, 0, 0, 0)


func camera(cam: Camera3D, delta: float) -> void:
	_wd._cam_snap = true                 # 3. kişiye dönünce kamera doğrudan arkaya otursun
	if mode == 1:
		_first(cam, delta)
	else:
		_cine(cam, delta)


# ------------------------------------------------------------------ 1. kişi
func _first(cam: Camera3D, delta: float) -> void:
	var m = _wd.main
	_fov = lerpf(_fov, 75.0, clampf(delta * 4.0, 0.0, 1.0))
	if bool(m.car.driving):
		_driver(cam, delta)
		return
	_wd.player_root.visible = false
	var yaw: float = float(_wd.yaw)
	var el: float = clampf(0.6 - float(_wd.pitch) * 1.25, -1.3, 1.35)   # fare aşağı → aşağı bak (v387: yukarı ~77°)
	var moving: bool = m.last_move.length() > 0.01 and not bool(m.on_scooter)
	var ph: float = float(_wd._walk_phase)
	var sway: float = sin(ph * 0.5) * 0.035 if moving else 0.0
	var right: Vector3 = Vector3(cos(yaw), 0.0, -sin(yaw))
	var eye: Vector3 = _wd.player_root.position + Vector3(0.0, EYE, 0.0) + right * sway
	if bool(m.on_scooter):
		eye.y += 0.05
	var look: Vector3 = Vector3(-sin(yaw) * cos(el), sin(el), -cos(yaw) * cos(el))
	cam.fov = _fov
	cam.global_position = eye
	cam.look_at(eye + look, Vector3.UP)
	_cpos = eye
	_look = eye + look * 6.0


# Sürücü gözü: ön camın önü, sol koltuk hizası; fareyle bakınma ±80°, bırakınca yavaşça öne döner.
func _driver(cam: Camera3D, delta: float) -> void:
	var rot: float = -float(_wd.main.car.rotation)
	var off: float = clampf(wrapf(float(_wd.yaw) - rot, -PI, PI), -1.4, 1.4)
	off = lerpf(off, 0.0, clampf(delta * 1.2, 0.0, 1.0))
	_wd.yaw = rot + off
	var b: Basis = Basis(Vector3.UP, rot)
	var fwd: Vector3 = b * Vector3(0.0, 0.0, -1.0)
	var right: Vector3 = b * Vector3(1.0, 0.0, 0.0)
	var eye: Vector3 = _wd.car_root.position + Vector3(0.0, 1.2, 0.0) + fwd * 1.25 - right * 0.3
	var el: float = clampf(0.45 - float(_wd.pitch) * 0.8, -0.5, 0.35)
	var dir: Vector3 = Basis(Vector3.UP, rot + off) * Vector3(0.0, 0.0, -1.0)
	var look: Vector3 = Vector3(dir.x * cos(el), sin(el), dir.z * cos(el))
	cam.fov = _fov
	cam.global_position = eye
	cam.look_at(eye + look * 10.0, Vector3.UP)
	_cpos = eye
	_look = eye + look * 6.0


# ------------------------------------------------------------------ sinematik
func _target() -> Vector3:
	if bool(_wd.main.car.driving):
		return _wd.car_root.position + Vector3(0.0, 1.1, 0.0)
	return _wd.player_root.position + Vector3(0.0, 1.3, 0.0)


func _heading() -> float:
	if bool(_wd.main.car.driving):
		return -float(_wd.main.car.rotation)
	return float(_wd.yaw)


func _new_shot(first: bool) -> void:
	var prev: int = _shot
	_shot = _rng.randi() % 4
	if not first and _shot == prev:
		_shot = (_shot + 1 + _rng.randi() % 3) % 4
	_shot_t = 10.0 + _rng.randf() * 10.0
	_side = -1.0 if _rng.randf() < 0.5 else 1.0
	_fixed_ok = false
	_snap = true


# Hedeften istenen konuma doğru bina/tepe varsa kamerayı yaklaştır.
func _clear(target: Vector3, pos: Vector3) -> Vector3:
	var d: Vector3 = pos - target
	var ln: float = d.length()
	if ln < 0.01:
		return pos
	for i in range(1, 13):
		var f: float = float(i) / 12.0
		var q: Vector3 = target + d * f
		var hq: float = float(_wd.city.top_at_px(Vector2(q.x * PX, q.z * PX)))
		if hq > q.y - 0.3:
			var keep: float = maxf(1.5, ln * f - 0.8)
			return target + d / ln * keep
	return pos


func _visible_from(p: Vector3, target: Vector3) -> bool:
	for i in range(1, 10):
		var q: Vector3 = p.lerp(target, float(i) / 10.0)
		if float(_wd.city.top_at_px(Vector2(q.x * PX, q.z * PX))) > q.y - 0.2:
			return false
	return true


func _place_fixed(target: Vector3, hd: float) -> void:
	var fwd: Vector3 = Vector3(-sin(hd), 0.0, -cos(hd))
	var right: Vector3 = Vector3(cos(hd), 0.0, -sin(hd))
	var ahead: float = 16.0 if bool(_wd.main.car.driving) else 9.0
	for tries in 4:
		var side: float = _side * (3.0 + float(tries))
		var p: Vector3 = target + fwd * ahead + right * side
		var gy: float = float(_wd.city.top_at_px(Vector2(p.x * PX, p.z * PX)))
		p.y = maxf(gy, 0.0) + 2.4
		if _visible_from(p, target):
			_fixed = p
			_fixed_ok = true
			return
		_side = -_side
	_fixed = target + fwd * ahead * 0.5 + Vector3(0.0, 2.0, 0.0)
	_fixed_ok = true


func _cine(cam: Camera3D, delta: float) -> void:
	var target: Vector3 = _target()
	var hd: float = _heading()
	_shot_t -= delta
	if _shot_t <= 0.0:
		_new_shot(false)
		_fade = FADE * 0.6
	var back: Vector3 = Vector3(sin(hd), 0.0, cos(hd))           # hedefin arkası
	var right: Vector3 = Vector3(cos(hd), 0.0, -sin(hd))
	var driving: bool = bool(_wd.main.car.driving)
	var pos: Vector3 = target
	var aim: Vector3 = target
	var fov: float = 50.0
	var follow: float = 2.2
	match _shot:
		0:
			# geniş arka: yüksek ve uzak, yavaş
			var dist: float = 15.0 if driving else 9.0
			pos = target + back * dist + Vector3(0.0, 4.5 if driving else 3.2, 0.0)
			aim = target + Vector3(0.0, 0.3, 0.0) - back * 3.0
			fov = 48.0
			follow = 1.6
		1:
			# yan profil: hedefin yanında, göz hizası
			var sd: float = 9.0 if driving else 5.0
			pos = target + right * _side * sd + back * 1.0 + Vector3(0.0, 0.2, 0.0)
			aim = target - back * 1.5
			fov = 45.0
			follow = 3.0
		2:
			# alçak açı: önden-yandan, yerden 40 cm, yukarı bakar
			var dd: float = 7.0 if driving else 3.6
			pos = target - back * dd + right * _side * 1.6
			pos.y = target.y - (0.7 if driving else 0.9)
			aim = target + Vector3(0.0, 0.8, 0.0)
			fov = 58.0
			follow = 2.6
		3:
			# sabit sokak kamerası: oyuncu yaklaşır, geçer; uzaklaşınca ya da görüş kapanınca ileride yeniden kurulur
			if not _fixed_ok or _fixed.distance_to(target) > (40.0 if driving else 22.0) or not _visible_from(_fixed, target):
				_place_fixed(target, hd)
				_snap = true
			pos = _fixed
			aim = target
			fov = clampf(70.0 - _fixed.distance_to(target) * 1.1, 28.0, 60.0)   # uzaktayken yakınlaştır
			follow = 20.0
	if _shot != 3:
		pos = _clear(target, pos)
		var gy: float = float(_wd.city.top_at_px(Vector2(pos.x * PX, pos.z * PX)))
		pos.y = maxf(pos.y, maxf(gy, 0.0) + 0.35)
	if _snap:
		_cpos = pos
		_look = aim
		_fov = fov
		_snap = false
	else:
		_cpos = _cpos.lerp(pos, clampf(delta * follow, 0.0, 1.0))
		_look = _look.lerp(aim, clampf(delta * 4.0, 0.0, 1.0))
		_fov = lerpf(_fov, fov, clampf(delta * 1.5, 0.0, 1.0))
	cam.fov = _fov
	cam.global_position = _cpos
	if _cpos.distance_to(_look) > 0.2:
		cam.look_at(_look, Vector3.UP)

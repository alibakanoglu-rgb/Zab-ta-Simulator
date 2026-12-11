extends Node2D
# Oyuncunun sürdüğü zabıta aracı. Basit "arcade" fizik: gaz/fren, direksiyon, sürtünme.
# Binaya çarpınca seker; trafiğe/yayaya çarpınca trajikomik tepki (kimse yaralanmaz).

signal crash(pos: Vector2, text: String, hard: bool)

const ACCEL := 70.0
const BRAKE := 160.0
const MAX_SPEED := 240.0      # 30 m/s
const REVERSE_MAX := -60.0
const FRICTION := 40.0
const TURN := 1.9            # rad/sn (tam hızda)
const SURTUN: bool = true    # v385: duvar boyunca kayma; false = eski sekme
# v397 A1-c gerçekçi sürüş: Space = el freni (arka teker kilitlenir: hız düşer, direksiyonla kuyruk savrulur,
# araç bir süre yana kayar), hızlı virajda hafif savrulma (yanal kayma yavaş toparlanır). KAPATMA: KAYMA = false.
const KAYMA: bool = true
const EL_FRENI: float = 120.0            # px/s² (15 m/s²)
const TUTUNMA: float = 3.2               # yanal kaymanın sönme hızı (1/s); el freninde 0.8
const CORNERS := [Vector2(-7, -17), Vector2(7, -17), Vector2(-7, 17), Vector2(7, 17)]
const CRASH_LINES := ["GÜMM! Tampon: hafif yaralı. Sen: utangaç.", "Duvar kazandı. Araç 'ben iyiyim' dedi.", "Ön far şimdi biraz şaşı bakıyor.", "Esnaf alkışladı. Neden, bilmiyorsun."]

var tex: Texture2D = preload("res://art/zabita_arac.png")
var speed := 0.0
var driving := false
var _crash_cd := 0.0
var verim: float = 1.0          # v364 arac_yipranma3d: hızlanma çarpanı (bakımlı 1.05, yorgun 0.75)
var hiz_k: float = 1.0          # v364: azami hız çarpanı
var fren_k: float = 1.0         # v364: fren çarpanı
var kayma: Vector2 = Vector2.ZERO   # v397: yanal kayma hızı (px/s)
var el_freni: bool = false
var hasar: float = 0.0           # v400 A1-c: 0 temiz, 1 hurdaya dönmüş (görünüm; her sabah atölyeden onarılmış gelir)


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 1


func park_at(p: Vector2) -> void:
	position = p
	rotation = 0.0
	speed = 0.0
	kayma = Vector2.ZERO


func _fits_at(p: Vector2, rot: float) -> bool:
	for c in CORNERS:
		var cv: Vector2 = c
		if not Game.is_land(p + cv.rotated(rot)):
			return false
	# v41: refüj gibi ince engeller; araç zaten içindeyse (engel sonradan kurulduysa) çıkabilsin
	if not Game.solid_sets.is_empty() and _solid_at(p, rot) and not _solid_at(position, rotation):
		return false
	return true


# Aracın gövdesi: uzun ekseni boyunca 4 nokta, her biri 7 px (yarım genişlik) yarıçaplı.
func _solid_at(p: Vector2, rot: float) -> bool:
	var ax: Vector2 = Vector2.UP.rotated(rot)
	for t in [-13.0, -4.5, 4.5, 13.0]:
		var tf: float = t
		if Game.solid_at(p + ax * tf, 7.0):
			return true
	return false


# Sürüş: girdiyi okuyup aracı hareket ettirir. Çarpışmada sinyal verir.
func drive(delta: float) -> void:
	_crash_cd = maxf(0.0, _crash_cd - delta)
	var gas = float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	var rev = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var steer = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	if gas > 0.0:
		speed += ACCEL * verim * delta
	elif rev > 0.0:
		speed -= (BRAKE * fren_k if speed > 0.0 else ACCEL * 0.6) * delta
	else:
		speed = move_toward(speed, 0.0, FRICTION * delta)
	# v59: yokuşta yerçekimi bileşeni (9.81 m/s² x eğim; 8 px = 1 m). Dururken sürtünme tutar, araç kaymaz.
	if absf(speed) > 1.0 or gas > 0.0 or rev > 0.0:
		speed -= preload("res://world3d/terrain3d.gd").grade_px(position, Vector2.UP.rotated(rotation)) * 78.5 * delta
	el_freni = KAYMA and Input.is_key_pressed(KEY_SPACE)
	if el_freni:
		speed = move_toward(speed, 0.0, EL_FRENI * delta)
	speed = clampf(speed, REVERSE_MAX, MAX_SPEED * hiz_k)
	# hız arttıkça direksiyon etkisi artar, durağanken dönmez
	var turn_k = clampf(absf(speed) / 60.0, 0.0, 1.0) * signf(speed)
	if el_freni and absf(speed) > 50.0:
		turn_k *= 1.9                                   # v397: arka kilitli, kuyruk savrulur
	if SURTUN and absf(speed) < 12.0 and steer != 0.0 and (gas > 0.0 or rev > 0.0):
		turn_k = 0.35 * (1.0 if gas > 0.0 else -1.0)      # v385: dar yerde gaz/geri + direksiyonla yavaşça manevra
	var new_rot = rotation + steer * TURN * turn_k * delta
	var fwd = Vector2.UP.rotated(new_rot)
	if KAYMA:
		# yön değişince eski hızın yana düşen kısmı hemen kaybolmaz: yanal kayma (savrulma) olarak kalır
		var eski: Vector2 = Vector2.UP.rotated(rotation) * speed
		var yeni: Vector2 = fwd * speed
		var esik: float = 0.0 if el_freni else 150.0      # normalde yalnız hızlı virajda (≈19 m/s üstü)
		if absf(speed) > esik:
			kayma += (eski - yeni) * (0.85 if el_freni else 0.35)
		kayma = kayma.move_toward(Vector2.ZERO, kayma.length() * (0.8 if el_freni else TUTUNMA) * delta + 4.0 * delta)
	var np = position + fwd * speed * delta + kayma * delta
	# v385 (kullanıcı 10.12 "arabayı harbiden kullanabilelim"): araç zaten sıkışmışsa (engel içinde doğduysa)
	# her harekete izin ver ki çıkabilsin; duvara sürtünce sekmek yerine duvar boyunca kayar.
	if not _fits_at(position, rotation):
		position = np
		rotation = new_rot
		return
	if _fits_at(np, new_rot):
		position = np
		rotation = new_rot
		return
	if SURTUN and _kay(np, new_rot, fwd, delta):
		return
	if absf(speed) > 60.0 and _crash_cd <= 0.0:
		_crash_cd = 1.2
		crash.emit(position + fwd * 20.0, CRASH_LINES[randi() % CRASH_LINES.size()], absf(speed) > 160.0)
	speed = -speed * 0.3
	kayma = Vector2.ZERO


# v385: duvar sürtünmesi. Sırayla dene: (1) dönmeden ilerle, (2) yanlara 1-3 px kayarak ilerle (köşeyi sıyır),
# (3) yerinde dön. Başarılı olursa hız sürtünmeyle azalır, çarpışma sayılmaz. true = hareket etti.
func _kay(np: Vector2, new_rot: float, fwd: Vector2, delta: float) -> bool:
	var yan: Vector2 = fwd.orthogonal()
	var adaylar: Array = [[position + Vector2.UP.rotated(rotation) * speed * delta, rotation]]
	for d in [1.5, -1.5, 3.0, -3.0]:
		var df: float = d
		adaylar.append([np + yan * df, new_rot])
		adaylar.append([np + yan * df, rotation])
	adaylar.append([position, new_rot])
	for a in adaylar:
		var p: Vector2 = a[0]
		var r: float = a[1]
		if _fits_at(p, r):
			position = p
			rotation = r
			speed *= 1.0 - minf(1.0, 2.5 * delta)          # sürtünme: saniyede ~%92 hız kaybı değil, yumuşak
			if absf(speed) > 150.0 and _crash_cd <= 0.0:
				_crash_cd = 1.2
				crash.emit(position + fwd * 20.0, CRASH_LINES[randi() % CRASH_LINES.size()], false)
			return true
	return false


func _draw() -> void:
	draw_texture(tex, -tex.get_size() / 2.0)
	if driving and speed > 0.0 and Time.get_ticks_msec() % 400 < 200:
		draw_rect(Rect2(-5, -10, 5, 4), Color(0.2, 0.4, 1.0))   # tepe lambası yanıp söner


func _process(_d: float) -> void:
	queue_redraw()

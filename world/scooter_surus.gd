extends RefCounted
# v118 Ö5c: Scooter sürüş hissi — hızlanma/fren, viraj eğilmesi, kaldırım sarsıntısı, çarpınca düşme.
# Eskiden scooter yürüyüşün hızlı hâliydi: tuşa basınca anında 9 m/s, bırakınca anında dur, yön anında döner.
# Şimdi: hız (speed) ve yön (hdg) ayrı tutulur; W/A/S/D kameraya göre istenen yönü verir, scooter o yöne
# hızına göre sınırlı açısal hızla döner ve dönerken içe yatar (lean). İstenen yön arkadaysa fren yapar.
# Kaldırım inişi/çıkışı (scooter_agi.on_sidewalk değişimi) hızlıyken sarsar (bump) ve biraz yavaşlatır.
# Hızlıyken yayaya, trafikteki araca ya da duvara çarparsan düşersin: 1.8 sn yerdesin, yaya laf atar.
# Bağlantı: main._move (on_scooter iken move()), world3d._update_player (lean, bump). KAPATMA: ENABLED = false
# (eski anında hız davranışı döner).

const ENABLED: bool = true
const MAX_SPEED: float = 72.0      # px/sn (9 m/s ≈ 32 km/s; main.SCOOTER_SPEED ile aynı)
const ACCEL: float = 40.0          # px/sn² (5 m/s²: 0 → tam hız 1.8 sn)
const BRAKE: float = 130.0         # px/sn²
const COAST: float = 26.0          # gaz bırakınca yavaşlama
const TURN_LO: float = 4.2         # rad/sn (yavaşken)
const TURN_HI: float = 1.8         # rad/sn (tam hızda)
const LEAN_MAX: float = 0.38       # rad (~22°)
const FALL_PED: float = 40.0       # bu hızın üstünde yayaya çarpınca düşersin (5 m/s)
const FALL_WALL: float = 52.0      # duvara/direğe bu hızın üstünde çarpınca düşersin
const FALL_T: float = 1.8
const PED_LINES: Array = ["Kaldırım senin mi kardeşim?!", "Ayyy! Bu scooter'lar yasaklansın!", "Zabıta bile scooter'la mı çarpıyor?",
	"Bacağım! Ha yok, poşetim.", "Gözün nerede abi?!"]
const FALL_PED_TOAST: Array = ["Yayaya çarptın, ikiniz de yerdesiniz. Teyze kalkıp sana bir de nasihat verdi. (Vicdan -1)",
	"Kaldırımda yayaya çarptın. Pazar poşetindeki domatesler İstiklal'e dağıldı. (Vicdan -1)"]
const FALL_WALL_TOAST: Array = ["Scooter'la duvarı öptün. Uygulama \"Sürüşünüz nasıldı?\" diye sordu. Bir yıldız.",
	"Direğe çarpıp yere kapaklandın. Karşı kaldırımdaki çay ocağı alkışladı.",
	"Tökezledin, düştün, kalktın. Hız iyi, frenleri de bir dahaki sefere."]
const FALL_CAR_TOAST: Array = ["Arabaya sürttün! Şoför camı indirdi: \"Kardeşim bu yol scooter yolu değil!\" Yerdesin.",
	"Trafikteki arabanın aynasına çarptın, yere düştün. Ayna sağlam, gurur kırık."]

var main = null
var speed: float = 0.0
var hdg: Vector2 = Vector2.UP
var lean: float = 0.0              # + : sağa yatış (world3d rotation.z = -lean)
var bump: float = 0.0              # m, sarsıntı (world3d oyuncu kökünü yükseltir)
var fall_t: float = 0.0
var _fall_side: float = 1.0
var _frame: int = -100
var _kerb: bool = false
var _bump_v: float = 0.0
var _cd: float = 0.0


func _reset() -> void:
	speed = 0.0
	lean = 0.0
	bump = 0.0
	_bump_v = 0.0
	fall_t = 0.0
	var h: Vector2 = main.heading
	hdg = h.normalized() if h.length() > 0.01 else Vector2.UP
	_kerb = bool(main.scooter_agi.on_sidewalk(main.player.position))


func fallen() -> bool:
	return fall_t > 0.0


# main._move'dan her fizik karesinde (on_scooter iken). wish: kameraya göre istenen yön (normalize değil).
func move(delta: float, wish: Vector2) -> void:
	var fr: int = Engine.get_physics_frames()
	if fr - _frame > 3:
		_reset()                                    # yeni biniş ya da arada başka kip vardı
	_frame = fr
	_cd = maxf(0.0, _cd - delta)
	# sarsıntı: yay-sönüm
	_bump_v += (-bump * 180.0 - _bump_v * 14.0) * delta
	bump = maxf(-0.05, bump + _bump_v * delta)
	if fall_t > 0.0:
		fall_t -= delta
		speed = 0.0
		lean = lerpf(lean, 1.25 * _fall_side if fall_t > 0.5 else 0.0, clampf(delta * 9.0, 0.0, 1.0))
		main.last_move = Vector2.ZERO
		return
	var p: Vector2 = main.player.position
	var maxs: float = MAX_SPEED * float(main.scooter_agi.speed_factor())
	maxs *= preload("res://world3d/terrain3d.gd").walk_factor(p, hdg)   # yokuş yukarı yavaş
	var omega: float = 0.0
	if wish.length() > 0.01:
		var w: Vector2 = wish.normalized()
		var ang: float = hdg.angle_to(w)
		if absf(ang) > 2.4 and speed > 6.0:
			speed = maxf(0.0, speed - BRAKE * delta)          # arkaya bastın: fren
		else:
			if speed < 6.0:
				hdg = w                                      # dururken gidonu çevirip yerinde dön
			else:
				var tr0: float = lerpf(TURN_LO, TURN_HI, clampf(speed / MAX_SPEED, 0.0, 1.0))
				var rot: float = clampf(ang, -tr0 * delta, tr0 * delta)
				hdg = hdg.rotated(rot).normalized()
				omega = rot / maxf(delta, 0.0001)
				if absf(ang) > 1.2:
					speed = maxf(0.0, speed - COAST * 1.5 * delta)   # keskin dönüşte yavaşla
			if speed > maxs:
				speed = maxf(maxs, speed - BRAKE * 0.5 * delta)
			else:
				speed = minf(maxs, speed + ACCEL * delta)
	else:
		speed = maxf(0.0, speed - COAST * delta)
	var lt: float = clampf(omega * speed / (MAX_SPEED * 2.2), -LEAN_MAX, LEAN_MAX)
	lean = lerpf(lean, lt, clampf(delta * 6.0, 0.0, 1.0))
	main.heading = hdg
	main.last_move = hdg * (speed / MAX_SPEED) if speed > 1.0 else Vector2.ZERO
	if speed <= 0.01:
		return
	var step: Vector2 = hdg * speed * delta
	main._ignore_solid = Game.solid_at(p, 3.0)
	var q: Vector2 = p
	var hit: bool = false
	if main._fits(p + step):
		q = p + step
	elif main._fits(p + Vector2(step.x, 0)):
		q.x += step.x
		hit = true
	elif main._fits(p + Vector2(0, step.y)):
		q.y += step.y
		hit = true
	else:
		hit = true
		if speed > FALL_WALL:
			_fall(FALL_WALL_TOAST[randi() % FALL_WALL_TOAST.size()], 0)
		else:
			if speed > 20.0 and _cd <= 0.0:
				Sfx.play("tik", -6.0, 0.7)
				_cd = 0.6
			_bump_v += 0.6
		speed = 0.0
	main._ignore_solid = false
	if hit and speed > 0.0:
		speed = maxf(0.0, speed - 140.0 * delta)          # duvara sürtünerek kay
	main.player.position = q
	# kaldırım inişi / çıkışı
	var kb: bool = bool(main.scooter_agi.on_sidewalk(q))
	if kb != _kerb:
		_kerb = kb
		if speed > 18.0:
			_bump_v += 0.5 + 0.9 * speed / MAX_SPEED
			speed *= 0.85
			if _cd <= 0.0:
				Sfx.play("tik", -10.0, 0.55 if kb else 0.8)
				_cd = 0.35
	# yaya
	var pdi: int = main.npcs.find_near(q, 8.0)
	if pdi >= 0:
		if speed > FALL_PED:
			var pp: Vector2 = main.npcs.peds[pdi]["p"]
			main.npcs.peds[pdi]["v"] = (pp - q).normalized() * 40.0
			main.npcs.peds[pdi]["t"] = 1.2
			main.bubbles.say(pp, PED_LINES[randi() % PED_LINES.size()])
			Game.apply_fx({"vicdan": -1})
			_fall(FALL_PED_TOAST[randi() % FALL_PED_TOAST.size()], 1)
			return
		main._push_peds(q)
	# trafik
	if speed > 12.0:
		var tr2 = main.traffic
		for v in tr2.vehicles:
			if bool(v.get("park", false)):
				continue
			var k: String = String(tr2.paths[int(v["path"])]["kind"])
			if k == "vapur" or k == "metrobus":
				continue
			var vp: Vector2 = tr2.position_of(v)
			if absf(vp.x - q.x) > 44.0 or absf(vp.y - q.y) > 44.0:
				continue
			var pose: Array = tr2.pose_of(v)
			var c: Vector2 = pose[0]
			var d: Vector2 = pose[1]
			var rel: Vector2 = q - c
			if absf(rel.dot(d)) < 20.0 and absf(rel.dot(Vector2(-d.y, d.x))) < 10.0:
				Sfx.play("korna", -6.0, 1.1)
				_fall(FALL_CAR_TOAST[randi() % FALL_CAR_TOAST.size()], 2)
				return


func _fall(text: String, kind: int) -> void:
	fall_t = FALL_T
	_fall_side = -1.0 if lean < 0.0 else 1.0
	speed = 0.0
	_bump_v += 1.2
	main.last_move = Vector2.ZERO
	Sfx.play("tik", -2.0, 0.5)
	if _cd <= 0.0 or kind == 1:
		main._on_toast(text)
	_cd = 2.0

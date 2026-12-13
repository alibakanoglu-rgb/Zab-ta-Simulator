extends Node
# v433 E5: Hareket mekaniği (yaya iken).
#  * Zıplama: Space. Gerçekçi sıçrama: kalkış hızı 3.3 m/s, yerçekimi 9.81 → ~55 cm, havada ~0.7 sn; havadayken
#    yönlendirme sürer. Araçta, scooterda, oturmuşken, konuşma açıkken, hayalette zıplanmaz.
#  * Düşme: zemin (yokuş, metrobüs peronu, üst geçit merdiveni...) bir anda 40 cm'den fazla alçalırsa karakter
#    "ışınlanmaz", yerçekimiyle düşer. 2.5 m'den yüksekten inince sendeler (1.2 sn yavaş, öne eğik), 4 m üstü enerji -3.
#    Mekâna girme/çıkma gibi 4 m'den büyük anlık kot değişimi düşme sayılmaz (doğrudan yerleşir).
#  * Hızlanma: duruştan harekete ~0.2 sn'de tam hıza çıkar (eskiden anında); iniş sonrası kısa yavaşlama.
# Bağlantı: main.gd (değişken + setup + _move'da hız çarpanı), world3d._update_player (kot + eğilme).
# KAPATMA: ENABLED = false → eski hareket (zıplama yok, kot anında değişir, ivme yok).

const ENABLED: bool = true
const G: float = 9.81
const V0: float = 3.3
const DUS_ESIK: float = 0.4        # m: zemin bu kadar birden alçalırsa düşme başlar
const ISINLAN: float = 4.0         # m: bundan büyük anlık kot farkı = ışınlanma (mekân girişi vb.)
const SENDELE_YUK: float = 2.5
const ACI_YUK: float = 4.0
const IVME: float = 5.0            # 1/sn: hız çarpanının 0'dan 1'e çıkış hızı

var main = null
var havada: bool = false
var _y: float = 0.0
var _vy: float = 0.0
var _tepe: float = 0.0
var _ilk: bool = true
var _sendele: float = 0.0
var _ivme: float = 0.0


func setup(m) -> void:
	main = m


func _process(delta: float) -> void:
	if not ENABLED or main == null:
		return
	_sendele = maxf(0.0, _sendele - delta)
	var hedef: float = 1.0 if main.last_move.length() > 0.01 else 0.0
	_ivme = move_toward(_ivme, hedef, delta * IVME) if hedef > 0.0 else 0.0


func _unhandled_input(event: InputEvent) -> void:
	if not ENABLED or main == null:
		return
	var ke: InputEventKey = event as InputEventKey
	if ke == null or not ke.pressed or ke.echo or ke.keycode != KEY_SPACE:
		return
	if havada or not _zipla_olur():
		return
	havada = true
	_vy = V0
	_tepe = _y
	get_viewport().set_input_as_handled()


func _zipla_olur() -> bool:
	if Game.paused or main.car.driving or main.on_scooter or main.dialogue.active or main.oturma.oturuyor:
		return false
	var w = main.w3d
	if w == null or not w.player_root.visible:
		return false
	if w.hayalet != null and w.hayalet.on:
		return false
	return true


# world3d._update_player: hesaplanan zemin kotunu (taban) alır, zıplama/düşme uygulanmış kotu döner.
func kot(taban: float, delta: float) -> float:
	if not ENABLED:
		return taban
	if _ilk or absf(taban - _y) > ISINLAN or main.car.driving or main.on_scooter:
		_ilk = false
		havada = false
		_vy = 0.0
		_y = taban
		return _y
	if not havada and _y - taban > DUS_ESIK:
		havada = true                       # zemin ayağının altından çekildi: düş
		_vy = 0.0
		_tepe = _y
	if havada:
		_vy -= G * delta
		_y += _vy * delta
		_tepe = maxf(_tepe, _y)
		if _y <= taban and _vy <= 0.0:
			_in(_tepe - taban)
			_y = taban
	else:
		_y = taban
	return _y


func _in(yuk: float) -> void:
	havada = false
	_vy = 0.0
	if yuk >= SENDELE_YUK:
		_sendele = 1.2
		Sfx.play("tik", -6.0, 0.5)
		if yuk >= ACI_YUK:
			Game.energy = maxi(0, Game.energy - 3)
			Game.stats_changed.emit()
			Game.toast.emit("Yüksekten indin, dizlerin sızladı. (Enerji -3)")
	else:
		Sfx.play("tik", -16.0, 0.7)


# main._move: hızlanma ve iniş sonrası yavaşlama çarpanı.
func hiz_carpani() -> float:
	if not ENABLED:
		return 1.0
	var c: float = 0.35 + 0.65 * _ivme
	if _sendele > 0.0:
		c *= 0.4
	return c


# world3d: sendelerken ve havada gövdenin öne eğilmesi (rad).
func egim() -> float:
	if not ENABLED:
		return 0.0
	if _sendele > 0.0:
		return 0.35 * minf(1.0, _sendele / 0.6)
	if havada and _vy > 0.0:
		return -0.08
	return 0.0

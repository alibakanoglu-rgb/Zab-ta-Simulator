extends Node
# Kırmızıda geçme cezası: oyuncu zabıta aracıyla kırmızı ışıkta kavşağa girerse amir −1 ve mizahi bildirim.
# Algılama: araç bir kavşak merkezine ENTER_R pikselden daha fazla yaklaştığı karede, gidiş ekseninin ışığı
# kırmızıysa ceza. Sarıda geçmek serbest (Türkiye klasiği). Aynı kavşak için 30 sn, genel 8 sn bekleme.
# Siren açıkken (world/siren.gd, G tuşu) ceza yok.
# Kapatmak için: ENABLED = false.

const ENABLED: bool = true
const TL = preload("res://world/traffic_lights.gd")
const ENTER_R: float = 56.0           # ≈7 m: şerit kavşak merkezinden biraz kayık olabilir
const MIN_SPEED: float = 25.0           # px/sn (≈3 m/s): kavşakta yavaşça sürünen ceza yemesin
const LINES: Array = [
	"Zabıta da olsan ışık ışıktır. Amir telsizden gördü: −1.",
	"Kırmızıda geçtin. Kavşaktaki simitçi bile durdu, sen durmadın.",
	"Trafik polisi selam verdi, sonra not aldı. Amir: −1.",
	"\"Acil durum mu?\" diye sordu amir. Değildi. −1.",
	"Kırmızı ışık: dur demek. Zabıta aracı: hızlı dur demek değil.",
	"Mahalle grubuna düştün: \"Zabıta kırmızıda geçiyor, biz ne yapalım?\"",
]

var main
var _prev_pos: Vector2 = Vector2.ZERO
var _inside: Dictionary = {}            # kavşak indeksi → içeride mi
var _cool: Dictionary = {}              # kavşak indeksi → kalan bekleme
var _global_cd: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	var car = main.car
	var lights = main.lights
	var pos: Vector2 = car.position
	var moved: Vector2 = pos - _prev_pos
	_prev_pos = pos
	_global_cd = maxf(0.0, _global_cd - delta)
	for k in _cool.keys():
		_cool[k] = float(_cool[k]) - delta
		if float(_cool[k]) <= 0.0:
			_cool.erase(k)
	var siren_on: bool = main.siren != null and bool(main.siren.on)
	if not bool(car.driving) or siren_on or lights == null or not TL.ENABLED or delta <= 0.0:
		_inside.clear()
		return
	var js: Array = lights.junctions
	for i in js.size():
		var jp: Vector2 = js[i]["p"]
		if absf(jp.x - pos.x) > 300.0 or absf(jp.y - pos.y) > 300.0:
			_inside.erase(i)
			continue
		var now_in: bool = jp.distance_to(pos) < ENTER_R
		var was_in: bool = bool(_inside.get(i, false))
		_inside[i] = now_in
		if not now_in or was_in:
			continue
		# kavşağa bu karede girdi
		if moved.length() / delta < MIN_SPEED or moved.length() > 200.0:   # çok büyük sıçrama = ışınlanma
			continue
		if int(lights.state(TL.axis_of(moved))) != TL.RED or TL.sonuk(jp):
			continue
		if _cool.has(i) or _global_cd > 0.0:
			continue
		_cool[i] = 30.0
		_global_cd = 8.0
		Game.apply_fx({"amir": -1})
		Game.toast.emit(String(LINES[_rng.randi() % LINES.size()]))
		Sfx.play("duduk", -6.0, 0.9)

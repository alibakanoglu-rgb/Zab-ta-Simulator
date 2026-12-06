extends Node
# v320 D-ÇEŞİT kalan "yaprak yığınına basınca hışırtı sfx": sonbaharda yaprak üstünde yürürken adım hışırtısı.
#  * Oyuncu yürürken (araçta/scooterda değil, dışarıda) her ~0,75 m'de bir adım sayılır. En yakın cadde ağacı
#    (sokak_kimlik3d.AGACLAR, palmiye hariç) 5 m içindeyse ve yerde yaprak varsa (yaprak3d mevsimi × süpürülmüş hücre
#    oranı yaprak_supur3d.oran) o adımda yoğunluk olasılığıyla sfx/yaprak.wav çalar; ses yoğunlukla artar, perde
#    rastgele. Yağmurda yaprak ıslak: hışırtı yok (ıslak yaprak ses çıkarmaz).
#  * Çöpçünün bıraktığı yaprak yığınına (yaprak_supur3d.YIGINLAR) 1,1 m yaklaşınca sfx/yaprak_yigin.wav; günün ilk
#    dalışında küçük bir laf (yığın dağıldı, çöpçü/çocuk tepkisi).
#  * Sesler: tools/yaprak_sesi.py (sentez).
# Bağlar: world3d.setup. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const ADIM_M: float = 0.75
const AGAC_R: float = 5.0
const SK = preload("res://world3d/sokak_kimlik3d.gd")
const YS = preload("res://world3d/yaprak_supur3d.gd")
const YP = preload("res://world3d/yaprak3d.gd")
const AR = preload("res://world3d/agac_ruzgar3d.gd")
const YIGIN_LAF: Array = [
	"Yaprak yığınının ortasından geçtin; hışırtı bütün sokağa duyuldu. Uzaktan çöpçünün sesi: \"Heeey! Yarım saattir topluyorum onu!\"",
	"Yığına bastın, yapraklar dizine kadar savruldu. Balkondan bir çocuk: \"Anneee, zabıta yaprağa atladı!\" Anne: \"Sen atlama.\"",
	"Yaprak yığınını dağıttın. Utanıp ayağınla geri toparladın; yığın eskisinden düzgün oldu. Kimse görmedi, umarım.",
]

var w = null
var _ses: AudioStreamPlayer = null
var _sesler: Dictionary = {}
var _son: Vector2 = Vector2(1e9, 1e9)
var _yol: float = 0.0
var _yigin_t: float = 0.0
var _t: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_ses = AudioStreamPlayer.new()
	add_child(_ses)
	for ad in ["yaprak", "yaprak_yigin"]:
		var s = load("res://sfx/%s.wav" % ad)
		if s != null:
			_sesler[ad] = s


func _cal(ad: String, db: float) -> void:
	if _ses == null or not _sesler.has(ad):
		return
	_ses.stream = _sesler[ad]
	_ses.volume_db = db + Sfx.fx_db
	_ses.pitch_scale = _rng.randf_range(0.85, 1.18)
	_ses.play()


# Yerdeki yaprak yoğunluğu (0..1): ay ve ay içi kayma (yaprak3d._mevsim ile aynı formül).
func _yer_yogun() -> float:
	var ay: int = AR.takvim_ayi()
	var sonra: int = ay % 12 + 1
	var f: float = float((Game.day - 1) % 30) / 30.0
	return lerpf(float((YP.AY[ay] as Array)[0]), float((YP.AY[sonra] as Array)[0]), f)


func _agac_yakin(pm: Vector2) -> bool:
	for e in SK.AGACLAR:
		var a: Array = e
		var tur: String = String(a[4])
		if tur == "palmiye" or tur == "yok":
			continue
		if (a[0] as Vector2).distance_to(pm) < AGAC_R:
			return true
	return false


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_yigin_t -= delta
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.08
	if bool(w.main.car.driving) or (w.mekan != null and bool(w.mekan.inside)):
		_son = Vector2(1e9, 1e9)
		return
	if not YP.ENABLED:
		return
	var pm: Vector2 = w.main.player.position / PX
	if _son.x > 1e8:
		_son = pm
		return
	var d: float = pm.distance_to(_son)
	_son = pm
	if d > 3.0:
		return                                       # ışınlanma / bölge değişimi
	_yol += d
	if _yol < ADIM_M:
		return
	_yol = 0.0
	if w.main.get("weather") != null and bool(w.main.weather.raining):
		return
	var yo: float = _yer_yogun()
	if yo < 0.04:
		return
	# yaprak yığını
	if _yigin_t <= 0.0:
		for e in YS.YIGINLAR:
			if ((e as Array)[0] as Vector2).distance_to(pm) < 1.1:
				_yigin_t = 3.0
				_cal("yaprak_yigin", -4.0)
				if int(Game.flags.get("yaprak_yigin_gun", -1)) != Game.day:
					Game.flags["yaprak_yigin_gun"] = Game.day
					Game.toast.emit(String(YIGIN_LAF[_rng.randi() % YIGIN_LAF.size()]))
				return
	if not _agac_yakin(pm):
		return
	var k: float = clampf(yo * YS.oran(pm), 0.0, 1.0)
	if _rng.randf() > k * 1.3:
		return
	_cal("yaprak", lerpf(-20.0, -8.0, k))

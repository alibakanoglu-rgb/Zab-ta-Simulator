extends Node
# v85 U6b ambulans ve itfaiye trafikte "acil": (world3d/arac_cesit.gd pick → v["acil"] = true)
#   * Aynı yolda aynı yönde önündeki ~32 m içindeki araçlar sağa çekilip durur, acil araç şeridin ortasından
#     (pull −0.6) sollar; kırmızı ışıkta durmaz (oyuncu ve yaya geçidi için yine durur). Mantık world/vehicles.gd'de.
#   * Yakındaki acil araçtan kodla üretilen iki tonlu (hi-lo) siren sesi, uzaklığa göre kısılır.
#   * 25 m içinden geçerse arada bir laf (90 sn'de en çok bir).
# KAPATMA: ENABLED = false → acil araçlar sıradan araç gibi davranır, ses yok.

const ENABLED: bool = true
const RATE: int = 22050
const HEAR_M: float = 140.0
const YIELD_PX: float = 260.0
const SELF_PULL: float = -0.6
const LAFLAR: Array = [
	"Ambulans geçerken araçlar sağa çekildi. Bu manzarayı anlatsan kimse inanmaz.",
	"Çakarı gören herkes bir anda örnek sürücü oldu. 10 saniyeliğine.",
	"Siren duyulunca kaldırımdaki herkes aynı anda telefonuna baktı: \"Benim mi çalıyor?\"",
	"Sirenli aracın arkasına takılıp trafikten sıyrılmaya çalışan bir taksi gördün. Not alındı.",
]

var main
var _snd: AudioStreamPlayer = null
var _laf_cd: float = 20.0


func setup(m) -> void:
	main = m
	if not ENABLED:
		set_process(false)
		return
	_snd = AudioStreamPlayer.new()
	_snd.stream = _make_wav()
	_snd.volume_db = -40.0
	add_child(_snd)


# Türk ambulansı "hi-lo": 0.45 sn 960 Hz, 0.45 sn 740 Hz.
func _make_wav() -> AudioStreamWAV:
	var dur: float = 1.8
	var n: int = int(float(RATE) * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * 2)
	var ph: float = 0.0
	for i in n:
		var t: float = float(i) / float(RATE)
		var f: float = 960.0 if fmod(t, 0.9) < 0.45 else 740.0
		ph += f / float(RATE)
		ph -= floor(ph)
		var s: float = sin(TAU * ph) * 0.8 + (0.2 if ph < 0.5 else -0.2)
		data.encode_s16(i * 2, int(clampf(s * 0.5, -1.0, 1.0) * 32000.0))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = n
	return wav


# world/vehicles.gd her kare çağırır: v aracı, önündeki acil araca yol verip vermemeli? [blocked, pull_to] ya da [].
static func yield_for(v: Dictionary, kind: String, acil: Array) -> Array:
	if not ENABLED:
		return []
	if bool(v.get("acil", false)):
		return [false, SELF_PULL]
	if acil.is_empty() or not (kind == "yol" or kind == "kopru"):
		return []
	for a in acil:
		if int(a["path"]) == int(v["path"]) and float(a["dir"]) == float(v["dir"]):
			var ga: float = (float(v["s"]) - float(a["s"])) * float(v["dir"])
			if ga > 0.0 and ga < YIELD_PX:
				return [true, 1.0]
	return []


func _process(delta: float) -> void:
	if main == null or main.traffic == null or _snd == null:
		return
	if Game.paused:
		if _snd.playing:
			_snd.stop()
		return
	_laf_cd = maxf(0.0, _laf_cd - delta)
	var me: Vector2 = main.player.position
	var best: float = 1e9
	for v in main.traffic.vehicles:
		if not bool(v.get("acil", false)):
			continue
		var d: float = (main.traffic.pose_of(v)[0] as Vector2).distance_to(me) / 8.0
		best = minf(best, d)
	if best < HEAR_M:
		var k: float = clampf(1.0 - best / HEAR_M, 0.0, 1.0)
		_snd.volume_db = linear_to_db(maxf(0.02, k * k * 0.55))
		if not _snd.playing:
			_snd.play()
	elif _snd.playing:
		_snd.stop()
	if best < 25.0 and _laf_cd <= 0.0:
		_laf_cd = 90.0
		main._on_toast(String(LAFLAR[randi() % LAFLAR.size()]))

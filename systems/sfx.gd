extends Node
# Autoload "Sfx": kısa efektleri havuzdaki oynatıcılarla çalar, şehir uğultusunu döngüde tutar.

const SOUNDS := ["duduk", "topla", "para", "bildirim", "korna", "tramvay", "marti", "tik", "gunaydin", "miyav"]
var _streams: Dictionary = {}
var _pool: Array = []
var _next := 0
var fx_db: float = 0.0          # efekt sesi ayarı (ui/settings.gd)
var _amb := AudioStreamPlayer.new()


func _ready() -> void:
	for n in SOUNDS:
		_streams[n] = load("res://sfx/%s.wav" % n)
	for i in 8:
		var p = AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	var amb: AudioStreamWAV = load("res://sfx/sehir.wav")
	amb.loop_mode = AudioStreamWAV.LOOP_FORWARD
	amb.loop_begin = 0
	amb.loop_end = int(amb.get_length() * amb.mix_rate)
	_amb.stream = amb
	_amb.volume_db = -14.0
	add_child(_amb)


func play(snd: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not _streams.has(snd):
		return
	var p: AudioStreamPlayer = _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = _streams[snd]
	p.volume_db = volume_db + fx_db
	p.pitch_scale = pitch
	p.play()


func ambience(on: bool) -> void:
	if on and not _amb.playing:
		_amb.play()
	elif not on:
		_amb.stop()

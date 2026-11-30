extends Node
# Hareket sesleri (ses dosyası gerekmez, hepsi kodla üretilir):
# - Adım sesi: yürürken/koşarken her adımda kısa bir gürültü patlaması. Zemine göre değişir:
#   kaldırım/asfalt sert "tık", park/kum yumuşak hışırtı, yağmurda ıslak şıpırtı, köprüde tok tahta.
# - Motor sesi: zabıta aracındayken hıza göre perdesi yükselen uğultu (testere dalgası + alt oktav,
#   alçak geçiren süzgeç); scooter'da ince elektrik vınlaması. AudioStreamGenerator ile her kare doldurulur.
# Kapatmak için: ENABLED = false.

const ENABLED: bool = true
const RATE: float = 22050.0
const CAR_MAX: float = 240.0            # player_car.gd MAX_SPEED (px/sn)

var w                                   # world3d.gd
var _steps: Dictionary = {}             # zemin adı → [AudioStreamWAV, AudioStreamWAV]
var _step_players: Array = []
var _sp_next: int = 0
var _last_step: int = 0
var _eng: AudioStreamPlayer
var _pb: AudioStreamGeneratorPlayback
var _phase: float = 0.0
var _lp: float = 0.0
var _vol: float = 0.0
var _freq: float = 40.0
var _mode: int = 0                      # 0 araç, 1 scooter
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world) -> void:
	w = world
	if not ENABLED:
		return
	_rng.seed = 4242
	# [süre sn, süzgeç katsayısı (büyük = tiz), sönüm hızı, kazanç, gümleme frekansı]
	var specs: Dictionary = {
		"sert": [0.07, 0.55, 75.0, 0.55, 110.0],
		"yumusak": [0.11, 0.12, 38.0, 0.7, 0.0],
		"islak": [0.12, 0.75, 32.0, 0.38, 90.0],
		"tahta": [0.09, 0.2, 55.0, 0.45, 70.0],
	}
	for k in specs:
		var sp: Array = specs[k]
		_steps[k] = [_make_step(sp, 0), _make_step(sp, 1)]
	for i in 3:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p)
		_step_players.append(p)
	_eng = AudioStreamPlayer.new()
	var gen: AudioStreamGenerator = AudioStreamGenerator.new()
	gen.mix_rate = RATE
	gen.buffer_length = 0.15
	_eng.stream = gen
	add_child(_eng)


func _make_step(sp: Array, variant: int) -> AudioStreamWAV:
	var dur: float = float(sp[0]) * (1.0 + 0.15 * float(variant))
	var n: int = int(RATE * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * 2)
	var lp: float = 0.0
	var k: float = float(sp[1])
	var decay: float = float(sp[2])
	var gain: float = float(sp[3])
	var thump: float = float(sp[4])
	for i in n:
		var t: float = float(i) / RATE
		var noise: float = _rng.randf_range(-1.0, 1.0)
		lp += (noise - lp) * k
		var s: float = lp * exp(-t * decay) * gain
		if thump > 0.0:
			s += sin(TAU * thump * t) * exp(-t * 55.0) * 0.45
		var v: int = int(clampf(s, -1.0, 1.0) * 32000.0)
		data.encode_s16(i * 2, v)
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = int(RATE)
	wav.stereo = false
	wav.data = data
	return wav


func _ground() -> String:
	var c = w.city
	if c == null or c._w == 0:
		return "sert"
	var p: Vector2 = w.main.player.position
	var t: int = c.t_at(int(floor(p.x / 48.0)), int(floor(p.y / 48.0)))
	if t == c.BRIDGE or t == c.QUAY:
		return "tahta"
	if bool(w.main.weather.raining):
		return "islak"
	if t == c.PARK or t == c.SAND or t == c.PITCH:
		return "yumusak"
	return "sert"


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null:
		return
	var m = w.main
	var driving: bool = bool(m.car.driving)
	var riding: bool = bool(m.on_scooter)
	var moving: bool = m.last_move.length() > 0.01
	# --- adımlar: yürüme fazı her yarım turda bir adım (world3d._walk_phase) ---
	var k: int = int(floor(float(w._walk_phase) / PI))
	if k != _last_step:
		_last_step = k
		if moving and not driving and not riding and not Game.paused:
			var g: String = _ground()
			var pair: Array = _steps[g]
			var p: AudioStreamPlayer = _step_players[_sp_next]
			_sp_next = (_sp_next + 1) % _step_players.size()
			p.stream = pair[absi(k) % 2]
			var run: bool = Input.is_key_pressed(KEY_SHIFT)
			p.volume_db = (-13.0 if run else -16.0) + Sfx.fx_db
			p.pitch_scale = _rng.randf_range(0.88, 1.12)
			p.play()
	# --- motor ---
	var target_vol: float = 0.0
	var target_f: float = 40.0
	if driving and not Game.paused:
		var r: float = clampf(absf(float(m.car.speed)) / CAR_MAX, 0.0, 1.0)
		_mode = 0
		target_vol = 0.22 + 0.3 * r
		target_f = 36.0 + 95.0 * r
	elif riding and moving and not Game.paused:
		_mode = 1
		target_vol = 0.08
		target_f = 420.0
	_vol = move_toward(_vol, target_vol, delta * 1.5)
	_freq = lerpf(_freq, target_f, clampf(delta * 3.0, 0.0, 1.0))
	if _vol <= 0.0005 and target_vol == 0.0:
		if _eng.playing:
			_eng.stop()
			_pb = null
		return
	if not _eng.playing and _eng.is_inside_tree():
		_eng.play()
		_pb = _eng.get_stream_playback() as AudioStreamGeneratorPlayback
	if _pb == null:
		return
	_eng.volume_db = -6.0 + Sfx.fx_db
	var frames: int = _pb.get_frames_available()
	var step: float = _freq / RATE
	for i in frames:
		_phase += step
		if _phase >= 2.0:
			_phase -= 2.0                    # 0-2: alt oktav için iki tur
		var s: float = 0.0
		if _mode == 0:
			var saw: float = fmod(_phase, 1.0) * 2.0 - 1.0
			var sub: float = sin(PI * _phase)
			s = saw * 0.45 + sub * 0.55 + _rng.randf_range(-0.12, 0.12)
			_lp += (s - _lp) * 0.09
			s = _lp
		else:
			s = sin(TAU * _phase) * 0.7 + sin(TAU * _phase * 2.0) * 0.2
		var o: float = s * _vol
		_pb.push_frame(Vector2(o, o))

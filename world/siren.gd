extends Node
# Zabıta aracı sireni (araçtayken G): yükselip alçalan siren sesi (kodla üretilir), tepe lambası hızlı
# kırmızı-mavi yanıp söner ve çevreyi boyar, öndeki araçlar sağa çekilip durur (world/vehicles.gd),
# kırmızıda geçme cezası kesilmez (world/red_light_fine.gd).
# Mizah: ihbar yokken sireni uzun süre açık tutarsan amir fark eder (−1, 2 dakikada bir).
# Siren kapalıyken tepe lambası yanmaz (önceden araçta hep yanıp sönüyordu).
# Kapatmak için: ENABLED = false (G çalışmaz, lamba eski haliyle hep yanıp söner).

const ENABLED: bool = true
const RATE: int = 22050
const ABUSE_LINES: Array = [
	"Amir telsizden: \"Sireni çay ocağına yetişmek için açmıyoruz evladım.\" −1",
	"Siren açık, ihbar yok. Mahalle \"deprem mi oldu\" diye balkona çıktı. Amir: −1",
	"Sirenle simit almaya gidilmez. Amir not aldı.",
]

var main
var on: bool = false
var _snd: AudioStreamPlayer
var _wav: AudioStreamWAV = null
var _on_t: float = 0.0
var _abuse_cd: float = 0.0
var _clock: float = 0.0
var _omni: OmniLight3D = null
var _ped_t: float = 0.0
var _say_cd: float = 0.0
const PEDS_REACT: bool = true           # v29: yayalar yoldan çekilir, bazıları durup izler (kapatmak: false)
const PED_LINES: Array = [
	"Hayırdır, nereye yangın var?",
	"Sirenli zabıta... Kesin pazarda tartı hilesi.",
	"Çekil oğlum, devlet geçiyor!",
	"Bu siren benim telefonun zil sesine benziyor.",
	"Videoya al, videoya!",
	"Simitçiye mi gidiyorlar acaba?",
	"Ben bir şey yapmadım ama yine de kenara çekileyim.",
]


func setup(m) -> void:
	main = m
	if not ENABLED:
		return
	_snd = AudioStreamPlayer.new()
	add_child(_snd)
	var w = main.w3d
	if w != null and w.car_root != null:
		_omni = OmniLight3D.new()
		_omni.position = Vector3(0.0, 2.3, -0.6)
		_omni.omni_range = 14.0
		_omni.light_energy = 0.0
		_omni.shadow_enabled = false
		w.car_root.add_child(_omni)


# Yükselip alçalan "wail" (3.2 sn döngü): 650 Hz ↔ 1350 Hz, hafif kare dalga tınısı.
func _make_wav() -> AudioStreamWAV:
	var dur: float = 3.2
	var n: int = int(float(RATE) * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * 2)
	var ph: float = 0.0
	for i in n:
		var t: float = float(i) / float(RATE)
		var f: float = 1000.0 - 350.0 * cos(TAU * t / dur)
		ph += f / float(RATE)
		ph -= floor(ph)
		var s: float = sin(TAU * ph) * 0.75 + (0.25 if ph < 0.5 else -0.25)
		data.encode_s16(i * 2, int(clampf(s * 0.55, -1.0, 1.0) * 32000.0))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = n
	return wav


func toggle() -> String:
	if not ENABLED:
		return ""
	on = not on
	_on_t = 0.0
	if on:
		if _wav == null:
			_wav = _make_wav()
		_snd.stream = _wav
		_snd.volume_db = -12.0 + Sfx.fx_db
		_snd.play()
		return "Siren açık. Trafik kenara çekiliyor (G: kapat)."
	_snd.stop()
	return "Siren kapalı."


func _process(delta: float) -> void:
	if not ENABLED or main == null:
		return
	_clock += delta
	var driving: bool = bool(main.car.driving)
	if on and (not driving):
		on = false
		_snd.stop()
	if on and Game.paused:
		_snd.stream_paused = true
	elif _snd.stream_paused:
		_snd.stream_paused = false
	_abuse_cd = maxf(0.0, _abuse_cd - delta)
	if on and not Game.paused:
		_on_t += delta
		_snd.volume_db = -12.0 + Sfx.fx_db
		if Game.ihbar.is_empty() and _on_t > 40.0 and _abuse_cd <= 0.0:
			_abuse_cd = 120.0
			Game.apply_fx({"amir": -1})
			Game.toast.emit(String(ABUSE_LINES[randi() % ABUSE_LINES.size()]))
	_update_lamp()
	if on and PEDS_REACT and not Game.paused:
		_say_cd = maxf(0.0, _say_cd - delta)
		_ped_t -= delta
		if _ped_t <= 0.0:
			_ped_t = 0.5
			_react_peds()


# world3d._update_car lambayı her kare yazar; bu düğüm ondan sonra işlediği için (main'de w3d'den sonra
# eklendi) üstüne yazar.
func _update_lamp() -> void:
	var w = main.w3d
	if w == null or w.car_light == null:
		return
	var lm: StandardMaterial3D = w.car_light.material_override
	if on:
		var red: bool = int(_clock * 7.0) % 2 == 0
		var lc: Color = Color(1.0, 0.12, 0.1) if red else Color(0.15, 0.35, 1.0)
		lm.albedo_color = lc
		lm.emission = lc
		lm.emission_energy_multiplier = 4.0
		if _omni != null:
			_omni.light_color = lc
			_omni.light_energy = 2.5
	else:
		lm.albedo_color = Color(0.7, 0.35, 0.1)
		lm.emission_energy_multiplier = 0.0
		if _omni != null:
			_omni.light_energy = 0.0


# Sirene tepki: aracın önündeki yol üstündeki yayalar yana kaçar, yakındaki diğerleri durup izler.
func _react_peds() -> void:
	var cp: Vector2 = main.car.position
	var cfw: Vector2 = Vector2.UP.rotated(float(main.car.rotation))
	var side: Vector2 = Vector2(-cfw.y, cfw.x)
	var peds: Array = main.npcs.peds
	var watcher: int = -1
	for i in peds.size():
		var ped: Dictionary = peds[i]
		if ped.has("cross"):
			continue                           # geçitten geçen yaya crosswalks.gd'de
		var pp: Vector2 = ped["p"]
		var rel: Vector2 = pp - cp
		if absf(rel.x) > 170.0 or absf(rel.y) > 170.0:
			continue
		var ahead: float = rel.dot(cfw)
		var lat: float = rel.dot(side)
		if ahead > -20.0 and ahead < 170.0 and absf(lat) < 70.0:
			ped["v"] = side * (32.0 if lat >= 0.0 else -32.0)   # aracın yolundan yana kaç
			ped["t"] = 1.6
		elif rel.length() < 150.0:
			ped["v"] = Vector2.ZERO               # durup izle
			ped["t"] = 2.0
			watcher = i
	if watcher >= 0 and _say_cd <= 0.0:
		_say_cd = 5.0
		var wp: Vector2 = peds[watcher]["p"]
		main.bubbles.say(wp, String(PED_LINES[randi() % PED_LINES.size()]))

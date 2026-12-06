extends Node3D
# v343 D10b kalan: kalabalık uğultusu Cuma çıkışından (cuma_cikisi3d SES_ON) diğer kalabalıklara.
#  - PAZAR: hafta sonu pazar yeri açıkken tezgâh sıralarının ortasında döngüde pazar uğultusu (sfx/pazar.wav: mırıltı +
#    kelimesiz pazarcı bağırışı + poşet hışırtısı). Saate göre: sabah 07-09 seyrek, 10-14 kalabalık, 17-19 "son saat"
#    (pazarcı malı bitirmek ister) en yüksek, 18.30'dan sonra kısılır.
#  - SAHA: açık halı sahada maç sürerken saha ortasında kısık uğultu (sfx/kalabalik.wav, kenardaki yedekler/izleyenler) ve
#    her golde tek seferlik tezahürat (sfx/tezahurat.wav). Gece yarısı sonrası maçta tezahürat kısık ("apartmanlar uyuyor").
# İçeride (mekân) iken sesler susar. Sesler tools/kalabalik_sesi2.py ile üretilir.
# Bağlantı: world3d.gd → setup(self, acik_saha). Yalnız okur; pazar3d/acik_saha3d mantığına dokunmaz.
# KAPATMA: ENABLED = false (hepsi), PAZAR_ON / SAHA_ON / GOL_ON tek tek.

const ENABLED: bool = true
const PAZAR_ON: bool = true
const SAHA_ON: bool = true
const GOL_ON: bool = true
const TR3 = preload("res://world3d/terrain3d.gd")

var w = null
var _saha = null                       # acik_saha3d.gd
var _pazar_pl: AudioStreamPlayer3D = null
var _saha_pl: AudioStreamPlayer3D = null
var _gol_pl: AudioStreamPlayer3D = null
var _pazar_vi: int = -2
var _saha_id: String = ""
var _skor_top: int = -1
var _t: float = 0.0


func setup(world, acik_saha) -> void:
	w = world
	_saha = acik_saha
	if not ENABLED:
		set_process(false)
		return
	_pazar_pl = _oyuncu("res://sfx/pazar.wav", true, 9.0, 70.0)
	_saha_pl = _oyuncu("res://sfx/kalabalik.wav", true, 6.0, 50.0)
	_gol_pl = _oyuncu("res://sfx/tezahurat.wav", false, 9.0, 90.0)


func _oyuncu(yol: String, dongu: bool, birim: float, menzil: float) -> AudioStreamPlayer3D:
	var pl: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	var a = load(yol)
	if a != null and a is AudioStreamWAV:
		var wav: AudioStreamWAV = (a as AudioStreamWAV).duplicate() as AudioStreamWAV
		if dongu:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin = 0
			wav.loop_end = int(wav.get_length() * wav.mix_rate)
		else:
			wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
		pl.stream = wav
	pl.unit_size = birim
	pl.max_distance = menzil
	add_child(pl)
	return pl


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	if SAHA_ON or GOL_ON:
		_gol_bak()
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var ic: bool = _icerde()
	if PAZAR_ON:
		_pazar_adim(ic)
	if SAHA_ON:
		_saha_adim(ic)


# ---------- pazar ----------
func _pazar_db(h: float) -> float:
	if h < 9.0:
		return -12.0
	if h < 10.0:
		return -8.0
	if h < 14.0:
		return -4.0
	if h < 17.0:
		return -7.0
	if h < 18.5:
		return -2.0                        # son saat: "Hepsi beş lira, hepsi!"
	return -2.0 - (h - 18.5) * 20.0        # 19.00'a doğru söner


func _pazar_adim(ic: bool) -> void:
	if _pazar_pl == null or _pazar_pl.stream == null:
		return
	var pz = w.pazar3d
	var vi: int = -1
	if pz != null and not ic:
		vi = int(pz._cur)
	if vi < 0:
		if _pazar_pl.playing:
			_pazar_pl.stop()
		_pazar_vi = -1
		return
	if vi != _pazar_vi:
		_pazar_vi = vi
		var lay: Dictionary = pz._layouts.get(vi, {})
		var st: Array = lay.get("stalls", [])
		if st.is_empty():
			return
		var top: Vector3 = Vector3.ZERO
		for s in st:
			top += (s[0] as Vector3)
		top /= float(st.size())
		_pazar_pl.position = Vector3(top.x, TR3.at(top.x, top.z) + 1.6, top.z)
		_pazar_pl.pitch_scale = 0.97 + 0.03 * float(vi % 3)
	_pazar_pl.volume_db = _pazar_db(Game.hour()) + float(Sfx.fx_db)
	if not _pazar_pl.playing:
		_pazar_pl.play(randf() * 3.5)


# ---------- halı saha ----------
func _mac() -> Dictionary:
	if _saha == null or not is_instance_valid(_saha):
		return {}
	var m: Dictionary = _saha._mac
	if m.is_empty() or _saha._root == null or not is_instance_valid(_saha._root) or not _saha._root.visible:
		return {}
	return m


func _gece_kis() -> float:
	var h: float = Game.hour()
	return -10.0 if (h >= 23.5 or h < 6.0) else 0.0


func _saha_adim(ic: bool) -> void:
	if _saha_pl == null or _saha_pl.stream == null:
		return
	var m: Dictionary = {} if ic else _mac()
	if m.is_empty():
		if _saha_pl.playing:
			_saha_pl.stop()
		_saha_id = ""
		return
	var id: String = String(m.get("id", ""))
	if id != _saha_id:
		_saha_id = id
		var c: Vector2 = m["c"]
		_saha_pl.position = Vector3(c.x, float(m.get("y", TR3.at(c.x, c.y))) + 1.4, c.y)
		_saha_pl.pitch_scale = 1.08           # genç sesler, cami önünden biraz tiz
	_saha_pl.volume_db = -16.0 + _gece_kis() + float(Sfx.fx_db)
	if not _saha_pl.playing:
		_saha_pl.play(randf() * 3.5)


func _gol_bak() -> void:
	if not GOL_ON or _gol_pl == null or _gol_pl.stream == null:
		return
	var m: Dictionary = _mac()
	if m.is_empty():
		_skor_top = -1
		return
	var sk: Array = _saha._skor
	var top: int = int(sk[0]) + int(sk[1])
	if _skor_top >= 0 and top > _skor_top and not _icerde():
		var c: Vector2 = m["c"]
		_gol_pl.position = Vector3(c.x, float(m.get("y", 0.0)) + 1.6, c.y)
		_gol_pl.pitch_scale = randf_range(0.94, 1.08)
		_gol_pl.volume_db = -3.0 + _gece_kis() + float(Sfx.fx_db)
		_gol_pl.play()
	_skor_top = top

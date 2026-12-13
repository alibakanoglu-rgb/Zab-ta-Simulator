extends Node
# v356 D-GRAFİK kalan "10 Kasım 09.05'te sokakta duran yaya/araçlar ve siren sesi".
#  * 10 Kasım sabahı 09.05'te (oyuncu o sırada dışarıdaysa ya da içerideyse kısık) şehrin her yanından sabit tonlu sirenler
#    yükselir (sfx/saygi_siren.wav, tools/saygi_sesi.py sentezi, dikişsiz döngü); uzaktan iki kez vapur düdüğü.
#  * Bir dakika (60 gerçek sn) boyunca oyuncunun çevresindeki araçlar (yol, köprü, tramvay, metrobüs) olduğu yerde durur,
#    kaldırımdaki yayalar yürümeyi bırakır. Acil araçlar (ambulans/itfaiye) geçmeye devam eder.
#  * Saat de bu dakika boyunca 09.05'te bekler (SAAT_DUR): oyun saati 1 sn = 1 dk aktığı için aksi hâlde "bir dakika"
#    bir saniye sürerdi.
#  * Sirenler susunca: oyuncu kıpırdamadan durduysa Vicdan +1 ve yanındaki birinden "Ruhu şad olsun." balonu; şehir
#    kaldığı yerden devam eder (araçlar, yayalar, simitçinin sesi). Yürüdüysen ya da sürdüysen ceza yok, yalnız not.
# KAPATMA: ENABLED = false. Saati durdurmadan: SAAT_DUR = false.

const ENABLED: bool = true
const SAAT_DUR: bool = true
const AR = preload("res://world3d/agac_ruzgar3d.gd")
const SURE: float = 60.0
const DURAN_TUR: Array = ["yol", "kopru", "tram", "metrobus"]

var w = null
var _aktif: bool = false
var _gun: int = -1
var _t: float = 0.0
var _tik: float = 0.0
var _ses: AudioStreamPlayer = null
var _duduk: AudioStreamPlayer = null
var _duduk_n: int = 0
var _bas_poz: Vector2 = Vector2.ZERO
var _kipir: float = 0.0


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)


static func bugun_mu() -> bool:
	return AR.takvim_ayi() == 11 and Game.day_of_month() == 10


func aktif() -> bool:
	return _aktif


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _process(delta: float) -> void:
	if w == null or w.main == null or Game.paused:
		return
	if not _aktif:
		if _gun != Game.day and Game.minute >= 9 * 60 + 5 and Game.minute < 9 * 60 + 10 and bugun_mu():
			_gun = Game.day
			_basla()
		return
	_t += delta
	if SAAT_DUR:
		Game._acc = maxf(float(Game._acc) - delta, -1.0)      # saat 09.05'te bekler (Game._process ekledikçe geri alınır)
	_kipir = maxf(_kipir, w.main.player.position.distance_to(_bas_poz))
	_tik -= delta
	if _tik <= 0.0:
		_tik = 0.4
		_dondur()
	# ses zarfı: 4 sn'de yükselir, son 6 sn'de söner
	if _ses != null:
		var taban: float = -9.0 if not _icerde() else -20.0
		var z: float = clampf(_t / 4.0, 0.0, 1.0) * clampf((SURE - _t) / 6.0, 0.0, 1.0)
		_ses.volume_db = lerpf(-40.0, taban, z) + float(Sfx.fx_db)
	if (_duduk_n == 0 and _t > 9.0) or (_duduk_n == 1 and _t > 31.0):
		_duduk_n += 1
		if _duduk != null:
			_duduk.volume_db = (-12.0 if not _icerde() else -24.0) + float(Sfx.fx_db)
			_duduk.play()
	if _t >= SURE:
		_bitir()


func _oynatici(ad: String, dongu: bool) -> AudioStreamPlayer:
	var a = load("res://sfx/%s.wav" % ad)
	if a == null:
		return null
	if dongu and a is AudioStreamWAV:
		var aw: AudioStreamWAV = a
		aw.loop_mode = AudioStreamWAV.LOOP_FORWARD
		aw.loop_begin = 0
		aw.loop_end = int(aw.get_length() * aw.mix_rate)
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.stream = a
	add_child(p)
	return p


func _basla() -> void:
	_aktif = true
	_t = 0.0
	_tik = 0.0
	_duduk_n = 0
	_kipir = 0.0
	_bas_poz = w.main.player.position
	if _ses == null:
		_ses = _oynatici("saygi_siren", true)
	if _duduk == null:
		_duduk = _oynatici("vapur_duduk", false)
	if _ses != null:
		_ses.volume_db = -40.0
		_ses.play()
	if _icerde():
		Game.toast.emit("Saat 09.05. Dışarıdan, şehrin her yanından sirenler yükseliyor. İçerideki herkes ayağa kalktı; çay ocağındaki kaşık sesi bile kesildi.")
	else:
		Game.toast.emit("Saat 09.05. Şehrin her yanından sirenler yükseliyor. Arabalar olduğu yerde durdu, kaldırımdaki herkes yürümeyi bıraktı. Bir dakika...")
	_dondur()


# Yakındaki araçları ve yayaları her 0.4 sn'de bir yeniden "beklet": yeni doğanlar da durur, bitince en geç 1 sn'de çözülür.
func _dondur() -> void:
	var me: Vector2 = w.main.player.position
	var tr0 = w.main.get("traffic")
	if tr0 != null and "vehicles" in tr0 and "paths" in tr0:
		for v in tr0.vehicles:
			if bool(v.get("acil", false)):
				continue
			var pi: int = int(v.get("path", -1))
			if pi < 0 or pi >= tr0.paths.size():
				continue
			if not DURAN_TUR.has(String(tr0.paths[pi].get("kind", ""))):
				continue
			v["hold"] = maxf(float(v.get("hold", 0.0)), 1.0)
	var np = w.main.get("npcs")
	if np != null and "peds" in np:
		for ped in np.peds:
			var pp: Vector2 = ped["p"]
			if absf(pp.x - me.x) > 900.0 or absf(pp.y - me.y) > 900.0:
				continue
			ped["v"] = Vector2.ZERO
			ped["t"] = 1.0


func _bitir() -> void:
	_aktif = false
	if _ses != null:
		_ses.stop()
	var bub = w.main.get("bubbles")
	var me: Vector2 = w.main.player.position
	if _kipir < 16.0:
		Game.vicdan += 1
		Game.stats_changed.emit()
		if bub != null and not _icerde():
			var en: Vector2 = Vector2.ZERO
			var bd: float = 200.0
			var np = w.main.get("npcs")
			if np != null and "peds" in np:
				for ped in np.peds:
					var d: float = (ped["p"] as Vector2).distance_to(me)
					if d < bd and d > 12.0:
						bd = d
						en = ped["p"]
			if bd < 200.0:
				bub.say(en, "Ruhu şad olsun.")
		Game.toast.emit("Sirenler sustu. Bir dakika boyunca kıpırdamadın; yanındaki amca başını salladı. Sonra bir korna, bir simitçi sesi: şehir kaldığı yerden devam etti. (Vicdan +1)")
	else:
		Game.toast.emit("Sirenler sustu; o bir dakikayı yürüyerek geçirdin, birkaç kişi dönüp baktı. Şehir kaldığı yerden devam etti.")

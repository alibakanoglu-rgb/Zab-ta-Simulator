extends Node3D
# v200 D10: Şehir ritmi — saat/gün tablosu + şehrin saatle tekrar eden anları (world3d.gd kurar).
#  * TABLO: kanal başına 24 saatlik çarpan (toplu taşıma, yaya, trafik, fırın). Hafta sonu düzeltmesi tek yerde.
#    Başka sistemler `RITIM.carpan("toplu")` / `RITIM.yogun_saat()` ile okur (v200: otobüs, metrobüs, tramvay
#    içindeki "iş saati kalabalığı" artık buradan; Cumartesi/Pazar sabahı sardalye kutusu yok).
#  * Okul zili: hafta içi 08.30 / 10.10 / 12.30 / 13.20 / 15.30, 200 m içindeki okuldan zil sesi (uzaklığa göre kısık);
#    15.30'da okul önündeysen çıkış anı (servisler, simitçi).
#  * Fırın kuyruğu: her sabah 06.30-08.30 (Pazar 08.00-10.30, akşam 18.00-19.00 kısa) en yakın fırının kapısında
#    tabloya göre 2-6 kişilik ekmek kuyruğu (kapıya dönük, sırayla bekler).
#  * Kepenk: 21.00-23.00 arası dükkânların yanındaysan kepenk iner (ses + laf), akşam en çok iki kez.
#  * Çöp kamyonu: 01.30-03.30 dışarıdaysan gecede bir kez geçer (dizel, geri vites bip, hidrolik, tangırtı).
#  * Düğün konvoyu: Cumartesi-Pazar 15.00-20.00 cadde yakınındaysan günde bir kez korna dizisi.
#  Sesler sentez: tools/ritim_sesleri.py → sfx/zil.wav, kepenk.wav, cop_kamyonu.wav.
# KAPATMA: ENABLED = false → anlar olmaz, kuyruk kurulmaz, toplu taşıma içleri eski saat kuralına döner.

const ENABLED: bool = true
const PX: float = 8.0
const TR = preload("res://world3d/terrain3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
# saat başı çarpanlar (0 = gece yarısı); ara saatler doğrusal
const TABLO: Dictionary = {
	"toplu": [0.1, 0.05, 0.03, 0.03, 0.05, 0.15, 0.4, 0.9, 1.0, 0.8, 0.5, 0.45, 0.55, 0.5, 0.45, 0.55, 0.7, 0.95, 1.0, 0.8, 0.5, 0.4, 0.3, 0.2],
	"yaya": [0.15, 0.08, 0.05, 0.04, 0.05, 0.12, 0.35, 0.7, 0.85, 0.75, 0.7, 0.75, 1.0, 0.9, 0.75, 0.8, 0.85, 0.95, 1.0, 0.9, 0.8, 0.65, 0.45, 0.3],
	"trafik": [0.2, 0.12, 0.08, 0.06, 0.08, 0.2, 0.5, 0.95, 1.0, 0.75, 0.6, 0.6, 0.7, 0.65, 0.6, 0.7, 0.85, 1.0, 1.0, 0.8, 0.6, 0.5, 0.4, 0.3],
	"firin": [0.0, 0.0, 0.0, 0.0, 0.0, 0.2, 0.7, 1.0, 0.8, 0.3, 0.1, 0.1, 0.2, 0.1, 0.1, 0.1, 0.2, 0.4, 0.6, 0.4, 0.1, 0.0, 0.0, 0.0],
}
const ZIL: Array = [8.5, 10.1667, 12.5, 13.3333, 15.5]
const ZIL_M: float = 200.0
const FIRIN_AD: Array = ["Fırın", "Ekmek", "Simit", "Unlu Mamul", "Börek"]
const KUYRUK_AD: Array = ["teyze", "ogrenci", "yaya_amca_1", "yaya_amca_2", "yaya_teyze_1", "yaya_teyze_3", "yaya_genc_1", "yaya_esnaf_2", "kapici"]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _ses: AudioStreamPlayer = null
var _sesler: Dictionary = {}
var _t: float = 1.0
var _key: String = ""
var _okullar: Array = []                     # metre konumları
var _firinlar: Array = []                    # mekân sözlükleri
var _kuyruk: Array = []                      # [{d, n, sd}]
var _kuyruk_id: int = -1
var _an: float = 0.0


# ---------- tablo (statik: başka dosyalar preload ile okur) ----------
static func carpan(kanal: String, h: float = -1.0, gun: int = -1) -> float:
	var a: Array = TABLO.get(kanal, [])
	if a.is_empty():
		return 1.0
	if h < 0.0:
		h = Game.hour()
	if gun < 0:
		gun = Game.weekday()
	h = fposmod(h, 24.0)
	var i0: int = int(floor(h)) % 24
	var i1: int = (i0 + 1) % 24
	var v: float = lerpf(float(a[i0]), float(a[i1]), h - floor(h))
	if gun >= 5:                                     # hafta sonu: sabah işe gidiş yok, Pazar genel olarak sakin
		if kanal == "toplu" or kanal == "trafik":
			if h >= 6.0 and h < 11.0:
				v *= 0.55
			if gun == 6:
				v *= 0.8
		elif kanal == "firin" and gun == 6:
			v = lerpf(float(a[maxi(i0 - 1, 0)]), float(a[i0]), h - floor(h))   # Pazar kahvaltısı bir saat geç
	return v


static func yogun_saat() -> bool:
	return carpan("toplu") >= 0.8


# ---------- kurulum ----------
func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_ses = AudioStreamPlayer.new()
	add_child(_ses)
	for ad in ["zil", "kepenk", "cop_kamyonu"]:
		var s = load("res://sfx/%s.wav" % ad)
		if s != null:
			_sesler[ad] = s


func _cal(ad: String, mesafe_k: float) -> void:
	if _ses == null or not _sesler.has(ad):
		return
	_ses.stream = _sesler[ad]
	var fx: float = Sfx.fx_db
	_ses.volume_db = lerpf(-3.0, -26.0, clampf(mesafe_k, 0.0, 1.0)) + fx
	_ses.pitch_scale = _rng.randf_range(0.96, 1.04)
	_ses.play()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _listele() -> void:
	var k: String = "%s|%d" % [Game.region, Game.venues.size()]
	if k == _key:
		return
	_key = k
	_okullar.clear()
	_firinlar.clear()
	_kuyruk_sil()
	for v in Game.venues:
		var n: String = String(v.get("n", ""))
		if n.contains("Okulu") or n.contains("Lisesi") or n.contains("İlkokulu") or n.contains("Ortaokulu"):
			if not n.contains("Sürücü") and not n.contains("Dil Okulu"):
				_okullar.append(Game.venue_pos(v) / PX)
		for fa in FIRIN_AD:
			if n.contains(String(fa)) and String(v.get("c", "")) != "olay":
				_firinlar.append(v)
				break


func _process(delta: float) -> void:
	if w == null or w.main == null or Game.paused:
		return
	_an += delta
	for e in _kuyruk:
		KR.poz(e["d"], String(e["kip"]), _an, float(e["sd"]))
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	_listele()
	var me: Vector2 = w.main.player.position / PX
	var dis: bool = not _icerde()
	var surus: bool = bool(w.main.car.driving)
	_firin_kuyrugu(me, dis)
	if not dis:
		return
	_okul_zili(me)
	_kepenk(me, surus)
	_cop_kamyonu(surus)
	_dugun(me)


# ---------- okul zili ----------
func _okul_zili(me: Vector2) -> void:
	if Game.weekday() >= 5 or _okullar.is_empty():
		return
	var h: float = Game.hour()
	for z in ZIL:
		var zz: float = float(z)
		if h < zz or h >= zz + 0.1:
			continue
		var k: String = "ritim_zil_%d_%d" % [Game.day, int(zz * 100.0)]
		if Game.flags.has(k):
			return
		Game.flags[k] = true
		var bd: float = ZIL_M
		for p in _okullar:
			bd = minf(bd, me.distance_to(p))
		if bd >= ZIL_M:
			return
		_cal("zil", bd / ZIL_M)
		if absf(zz - 15.5) < 0.01 and bd < 70.0:
			var l: Array = ["Okul zili çaldı: kapıdan önlüklü bir sel aktı. Servis minibüsleri aynı anda korna çaldı, simitçi tablasını başının üstüne kaldırdı, bir veli \"Atkını tak!\" diye bağırdı.",
				"Çıkış zili! Kantinciden son tostu kapan çocuk koşarak servise yetişti; hostes abla listeden isim okuyor, kimse duymuyor.",
				"Zil sustu, okul önü bir anda pazar yerine döndü: çiğköfteci, pamuk şekerci, top sektiren üç çocuk ve hepsini izleyen nöbetçi öğretmen."]
			Game.toast.emit(String(l[_rng.randi() % l.size()]))
		elif absf(zz - 8.5) < 0.01 and bd < 70.0:
			Game.toast.emit("Sabah zili: bahçede sıralar oluştu, geç kalan iki öğrenci duvarın dibinden koşarak kapıya yetişti. Nöbetçi öğretmen saatine baktı, bir şey demedi.")
		return


# ---------- fırın kuyruğu ----------
func _firin_kuyrugu(me: Vector2, dis: bool) -> void:
	var yogun: float = carpan("firin")
	var en: Dictionary = {}
	var bd: float = 60.0
	if dis and yogun >= 0.35 and w.mekan != null and w.mekan.has_method("_cerceve"):
		for v in _firinlar:
			var d: float = me.distance_to(Game.venue_pos(v) / PX)
			if d < bd:
				bd = d
				en = v
	if en.is_empty():
		if not _kuyruk.is_empty():
			_kuyruk_sil()
		return
	var id: int = int(en.get("id", -1))
	if id == _kuyruk_id:
		return
	_kuyruk_sil()
	_kuyruk_id = id
	var c: Dictionary = w.mekan._cerceve(en)
	var a: Vector2 = c["a"]
	var f: Vector2 = c["f"]
	var r: Vector2 = c["r"]
	var yan: Vector2 = r
	if not _yurunur(a - f * 0.9 + r * 1.6) and _yurunur(a - f * 0.9 - r * 1.6):
		yan = -r
	var adet: int = clampi(int(round(yogun * 6.0)), 2, 6)
	var rr: RandomNumberGenerator = RandomNumberGenerator.new()
	rr.seed = id * 977 + Game.day
	for i in range(adet):
		var p: Vector2 = a - f * (0.85 + rr.randf_range(-0.1, 0.15)) + yan * (0.9 + 0.72 * float(i))
		if not _yurunur(p):
			break
		var ad: String = String(KUYRUK_AD[rr.randi() % KUYRUK_AD.size()])
		var n: Node3D = KR.yukle(ad)
		if n == null:
			continue
		add_child(n)
		var d: Dictionary = KR.hazirla(n)
		if d.get("sk") == null:
			n.queue_free()
			continue
		var y: float = float(w.kedi_hayat._zemin(p)) if w.kedi_hayat != null else TR.at(p.x, p.y) + 0.15
		var yon: Vector2 = -yan                                     # kapıya dönük
		n.position = Vector3(p.x, y, p.y)
		n.rotation.y = atan2(-yon.x, -yon.y) + rr.randf_range(-0.25, 0.25)
		var kip: String = "dur"
		if i > 0 and i % 2 == 0 and rr.randf() < 0.6:
			kip = "konus"
		_kuyruk.append({"d": d, "n": n, "kip": kip, "sd": float(i) * 1.7 + float(id % 13)})


func _yurunur(pm: Vector2) -> bool:
	var k: int = Game.tile_type(pm * PX)
	return k == 1 or k == 2 or k == 7 or k == 8


func _kuyruk_sil() -> void:
	for e in _kuyruk:
		var n: Node3D = e["n"]
		if is_instance_valid(n):
			n.queue_free()
	_kuyruk.clear()
	_kuyruk_id = -1


# ---------- kepenk ----------
func _kepenk(me: Vector2, surus: bool) -> void:
	var h: float = Game.hour()
	if surus or h < 21.0 or h >= 23.0 or _rng.randf() > 0.04:
		return
	var say: int = int(Game.flags.get("ritim_kepenk_%d" % Game.day, 0))
	if say >= 2:
		return
	var en: Dictionary = Game.nearest_venue(me * PX, 35.0 * PX, func(x: Dictionary) -> bool: return ["esnaf", "market"].has(String(x.get("c", ""))))
	if en.is_empty():
		return
	Game.flags["ritim_kepenk_%d" % Game.day] = say + 1
	_cal("kepenk", me.distance_to(Game.venue_pos(en) / PX) / 40.0)
	var ad: String = String(en.get("n", "Dükkân"))
	var l: Array = ["%s kepengini indirdi: önce yarıya kadar, bir müşteri eğilip girdi, sonra sonuna kadar. Esnaf kilidi iki kez kontrol etti." % ad,
		"Takır takır takır... güm. %s kapandı. Esnaf komşu dükkâna seslendi: \"Yarın erken açıyorum, ekmekleri sen al.\"" % ad,
		"%s kepengi gıcırdayarak indi; yarı yolda takıldı, esnaf ayağıyla ittirdi. Mahalle bu sesle saatini ayarlar." % ad]
	Game.toast.emit(String(l[_rng.randi() % l.size()]))


# ---------- çöp kamyonu ----------
func _cop_kamyonu(surus: bool) -> void:
	var h: float = Game.hour()
	if surus or h < 1.5 or h >= 3.5 or _rng.randf() > 0.05:
		return
	var k: String = "ritim_cop_%d" % Game.day
	if Game.flags.has(k):
		return
	Game.flags[k] = true
	_cal("cop_kamyonu", 0.25)
	var l: Array = ["Gecenin sessizliğinde çöp kamyonu: geri vites bip bip, hidrolik vınlama, konteyner tangırtısı. Görevli arkadaki basamağa atladı, el salladı; bir kedi konteynerden son anda fırladı.",
		"Turuncu yelekli iki görevli konteyneri kamyona yasladı; kaldıraç homurdandı, konteyner boşaldı, kamyon bir sonraki sokağa ağır ağır döndü. Sabaha sokak temiz.",
		"Çöp kamyonu dar sokakta takıldı: aynanın biri balkon demirine değdi. Şoför indi, baktı, katladı, devam etti. Kimse uyanmadı (iki kişi hariç)."]
	Game.toast.emit(String(l[_rng.randi() % l.size()]))


# ---------- düğün konvoyu ----------
func _dugun(me: Vector2) -> void:
	var h: float = Game.hour()
	if Game.weekday() < 5 or h < 15.0 or h >= 20.0 or _rng.randf() > 0.012:
		return
	var k: String = "ritim_dugun_%d" % Game.day
	if Game.flags.has(k):
		return
	var yol: bool = false
	for dv in [Vector2(0, 0), Vector2(12, 0), Vector2(-12, 0), Vector2(0, 12), Vector2(0, -12)]:
		if Game.tile_type((me + (dv as Vector2)) * PX) == 5:
			yol = true
			break
	if not yol:
		return
	Game.flags[k] = true
	var dizi: Array = [[0.0, 1.0], [0.25, 1.0], [0.5, 0.95], [1.1, 1.15], [1.35, 1.15], [1.6, 1.1], [2.3, 0.9], [2.55, 1.0], [2.8, 1.2]]
	for e in dizi:
		var ea: Array = e
		get_tree().create_timer(float(ea[0]) + 0.01).timeout.connect(func() -> void: Sfx.play("korna", -7.0, float(ea[1])))
	var l: Array = ["Düğün konvoyu geçiyor: önde kurdeleli gelin arabası, arkada dörtlüleri yanan on araba, camdan sarkan bir amca ve bir bayrak sallayan çocuk. Kornalar: dıt dıt dıııt!",
		"Kornalar ritim tutuyor: \"dıt-dıt-dıt, dıt-dıt-dıt\". Gelin arabasının arkasındaki araçta davulcu bile var. Trafik durdu, kimse kızmadı; biri alkışladı.",
		"Bir düğün konvoyu kavşağı üç tur döndü. Polis değil ama sen zabıtasın: el salladın. Damat da el salladı."]
	Game.toast.emit(String(l[_rng.randi() % l.size()]))

extends RefCounted
# v224 D11: Kuyumcu (ic_temel3d.gd tür modülü). Tarif: docs/detay-gecesi.md §1 (kuyumcu), YAPILACAKLAR "D9c/D11+".
#  * 7 x 6 m dükkân: önde camekânlı tezgâh (kadife zemin, ışıl ışıl bilezik/künye/yüzük sıraları), sol duvarda boy vitrini,
#    arka duvarda kadife tepsi panosu ve ayna, sağ arka köşede çelik kasa, tezgâhta hassas terazi (yeşil ekran),
#    sağ duvarda canlı altın fiyat panosu (gram / çeyrek / yarım / tam / cumhuriyet / 22 ayar bilezik; birkaç saniyede kıpırdar).
#  * Usta tezgâhta, çırak arkada parlatma yapar; öğleden sonra nişan yüzüğüne bakan genç çift, bileziğini tarttıran teyze.
#  * E: çeyrek altın al (cebe girer; düğün salonunda "cebindeki çeyreği tak" seçeneği çıkar), gümüş yüzük, bileziklere bak,
#    ayar damgası + fiyat etiketi denetimi (zabıta, günde bir), sohbet. Panoda E: fiyatlara bak.
#  * Sokakta kapının yanında siyah zemin altın harfli ışıklı dikey "KUYUMCU" levhası.
#  * v329 (BOZDUR_ON): cebindeki kutulu çeyreği bozdurabilirsin (alış fiyatından, "kutusu bizden" pazarlığıyla); teyzenin
#    bileziğini tarttırmasına zabıta gözüyle şahit olursun (günde bir, dükkân başına): çoğunlukla dürüst tartı, bazen
#    terazinin darası kaymış → sıfırlatırsın (Vicdan +1, Esnaf −1) ya da usta işçilik kesintisini abartır → uyarı (Amir +1).
#  * v329 (SEZON_ON): düğün sezonu (takvimde Mayıs-Eylül) Cuma-Cumartesi-Pazar: kapıdan tezgâha 3-5 kişilik kuyruk
#    (çeyrek desteleyen damat babası, kayınvalide), sezon lafları, çeyrekte %2 "sezon farkı".
# KAPATMA: ENABLED = false (ya da ic_temel3d.gd TURLER'den "kuyumcu" satırını sil). Yalnız v329: BOZDUR_ON / SEZON_ON = false.

const PS = preload("res://world3d/ic_sablon/personel3d.gd")
const AR = preload("res://world3d/agac_ruzgar3d.gd")
const BOZDUR_ON: bool = true
const SEZON_ON: bool = true
const SEZON_LAF: Array = ["Kuyruktaki damat babası çeyrekleri deste deste sayıyor: \"Yirmi, yirmi bir... dur, baştan.\"",
	"Kayınvalide camekâna eğildi: \"Bize takılan setin aynısı olsun, ama daha ağır görünsün.\"",
	"Usta kuyruğa seslendi: \"Çeyrek isteyen sağa, bilezik isteyen sola, fikrini değiştiren dışarı!\"",
	"Kapıdan biri: \"Kırk çeyrek var mı?\" Usta: \"Var. Kasada sabır da var, onu da alın.\"",
	"Genç çift alyans deniyor; kızın annesi kuyruktan yorum yapıyor: \"Çok ince, kaybolur o.\""]
const BOZ_LAF: Array = ["Kutulu çeyreği tezgâha koydun. Usta kutuyu açmadan teraziye koydu, sonra kutudan çıkardı, tekrar tarttı: \"Kutusu bizden olsun.\" Alış fiyatından saydı. (+%s ₺)",
	"Usta çeyreği ışığa tuttu, ayar damgasına baktı: \"Düğüne gitmedin demek. Olsun, altın küsmez.\" Alış fiyatından nakit verdi. (+%s ₺)"]
const TARTI_DURUST: Array = ["Teyzenin bileziği teraziye kondu: ekranda 22,40 gr. Usta hesap makinesini teyzeye çevirdi: \"Gram şu, ayar bu, işçilik düşülmez, bozdurma.\" Teyze sana döndü: \"Zabıta da gördü, değil mi?\" Gördün. Her şey dürüst.",
	"Terazi sıfırda, damga yerinde, hesap açık. Teyze parayı iki kez saydı, bir kez de sana saydırdı. \"Rahmetli bunu nişanda takmıştı\" dedi, sesi titredi; usta çay söyledi."]
const TARTI_DARA: String = "Bilezik teraziye konmadan ekranda 0,30 gr yazıyordu: dara kaymış. Ustaya gösterdin; kızardı, \"Sabah sildim, toz olmuş\" deyip sıfırladı. Bilezik 0,30 gr \"hafifledi\", teyze o kadar az para alacaktı; şimdi tam aldı. Teyze sana bir naneli şeker verdi. (Vicdan +1, Esnaf −1)"
const TARTI_KESINTI: String = "Tartı doğru ama usta hesapta \"eskime payı\" diye gramın %8'ini düşüyor. 22 ayar bilezikte bozdurma kesintisi bu kadar olmaz, panoda yazan alış fiyatını gösterdin. Usta: \"Peki, %3 diyelim.\" Fiyat panoya uygun hesaplandı; sözlü uyarı. (Amir +1)"
const ENABLED: bool = true
const EN_COK: int = 10
const TEZ_P: Vector2 = Vector2(0.0, 2.75)
const PANO_P: Vector2 = Vector2(2.85, 2.1)
const ALTIN: Color = Color(1.0, 0.78, 0.25)
const KADIFE: Color = Color(0.42, 0.06, 0.1)
const LAF: Array = ["Kuyumcu camekâna eğilen müşteriye: \"Bakmak serbest, dokunmak eldivenle.\"",
	"Teyze bileziğini teraziye koydu: \"Kırk yıl önce bunun ağırlığı daha fazlaydı.\" Usta: \"Hepimizin öyle.\"",
	"Genç çift yüzüklere bakıyor; kız taşlıyı, oğlan fiyat etiketini izliyor.",
	"Çırak arkada bir künyeyi parlatıyor; parlattıkça gülümsüyor.",
	"Usta telefonda: \"Gram şu an ... dur, değişti. Tekrar arayın.\""]
const SOHBET: Array = ["\"Altın düşerken alan akıllı, çıkarken alan da akıllı; ikisini de satan ben, en akıllı.\"",
	"\"Düğün sezonu başladı mı burası Kapalıçarşı'dan kalabalık olur. Çeyreği tanesiyle değil, desteyle sayarız.\"",
	"\"Zabıta bey, sizin yeleğin fermuarı pirinç mi? — Plastik. — Yazık, cilalasak parlardı.\"",
	"\"Bu meslek babamdan, babam dedemden. Dedem ilk terazisini at arabasıyla getirmiş; at hâlâ anlatılır.\""]
const GUMUS: Array = ["Gümüş yüzük aldın. Usta parmağına bakmadan söyledi: \"16 numara.\" 16 numaraymış.",
	"Gümüş yüzük kadife bir keseye kondu. Usta: \"Gümüş kararır; kararınca getir, bedava parlatırız. Kalbin kararırsa onu bilmem.\""]
const BAK: Array = ["Camekâna eğilip bileziklere baktın. Usta camı silmek için hemen yanında bitti: \"Zevkinize sağlık, hangisi?\" — \"Bakıyorum.\" — \"Bakmak da zevk.\"",
	"Burma bilezik, Trabzon hasırı, kelepçe... Etiketlerde fiyat yok, \"gr\" yazıyor. Gramı hesaplayınca camdan bir adım geri çekildin.",
	"Vitrindeki taşlı yüzüğe baktın. Arkandaki genç: \"Abi siz de mi evleniyorsunuz?\" — \"Yok, denetim.\" Denetim değildi."]


static func acik_ozel(_v: Dictionary) -> bool:
	return false


var _fiyat: Array = []          # [ad, gram çarpanı, değer]
var _lb: Array = []
var _fiyat_t: float = 0.0


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	t._oda(st, gl, wn, -3.5, 3.5, 6.0, 3.0, Color(0.92, 0.9, 0.86), Color(0.86, 0.84, 0.8), Color(0.95, 0.92, 0.84), Color(0.28, 0.16, 0.1), 1.0, Color(0.97, 0.96, 0.93), 0.5)
	var ahsap: Color = Color(0.3, 0.17, 0.1)
	var krom: Color = Color(0.78, 0.8, 0.82)
	# ön camekânlı tezgâh (kapıya bakan) + iki yan kolu
	t._b(st, -2.8, 0.0, 3.2, 2.8, 0.85, 3.8, ahsap)
	t._b(st, -2.75, 0.85, 3.25, 2.75, 0.88, 3.75, KADIFE)
	_dizi(t, gl, -2.6, 2.6, 3.35, 3.65, 0.88)
	for xp in [-2.8, 2.8]:
		var x: float = float(xp)
		t._b(st, x - 0.03, 0.85, 3.2, x + 0.03, 1.15, 3.8, krom)
	t._b(st, -2.8, 1.12, 3.17, 2.8, 1.15, 3.23, krom)
	t._b(st, -2.8, 1.12, 3.77, 2.8, 1.15, 3.83, krom)
	t._b(gl, -2.7, 1.13, 3.24, 2.7, 1.14, 3.26, Color(0.8, 0.92, 1.0))              # cam kenarı parlaması
	t._blk(-2.8, 3.2, 2.8, 3.8)
	# tezgâhta hassas terazi + kasa makinesi
	t._b(st, 1.5, 1.15, 3.4, 1.85, 1.2, 3.65, Color(0.85, 0.85, 0.82))
	t._b(st, 1.55, 1.2, 3.42, 1.8, 1.32, 3.47, Color(0.2, 0.2, 0.22))
	t._b(gl, 1.58, 1.24, 3.415, 1.77, 1.29, 3.42, Color(0.4, 0.95, 0.5))
	t._b(st, -2.2, 1.15, 3.4, -1.8, 1.35, 3.7, Color(0.15, 0.15, 0.17))
	# sol duvarda boy vitrini (kadife arka, üç ışıklı raf)
	t._b(st, -3.5, 0.0, 0.9, -3.0, 2.3, 2.7, ahsap)
	t._b(st, -3.02, 0.6, 1.0, -3.0, 2.15, 2.6, KADIFE)
	for i in range(3):
		var y: float = 0.75 + float(i) * 0.5
		t._b(st, -3.45, y - 0.02, 1.0, -3.02, y, 2.6, krom)
		_dizi_z(t, gl, -3.3, -3.1, 1.1, 2.5, y)
	t._blk(-3.5, 0.9, -3.0, 2.7)
	# arka duvar: kadife tepsi panosu + ayna + "Hayırlı olsun" yazısı
	t._b(st, -2.3, 1.1, 5.88, 1.4, 2.4, 6.0, KADIFE)
	for r in range(3):
		_dizi(t, gl, -2.1, 1.2, 5.86, 5.87, 1.3 + float(r) * 0.4)
	t._b(st, -3.3, 0.9, 5.94, -2.5, 2.4, 6.0, Color(0.75, 0.82, 0.86))                 # ayna
	t._yazi("HAYIRLI OLSUN", Vector3(-0.45, 2.6, 5.88), PI, 26, Color(0.75, 0.55, 0.15))
	# sağ arka köşe: çelik kasa (çevirmeli kilit)
	t._b(st, 2.55, 0.0, 5.2, 3.45, 1.35, 5.95, Color(0.16, 0.26, 0.2))
	t._b(st, 2.95, 0.55, 5.17, 3.15, 0.75, 5.2, krom)
	t._b(gl, 3.03, 0.63, 5.165, 3.07, 0.67, 5.17, Color(0.95, 0.85, 0.4))
	t._blk(2.55, 5.2, 3.45, 5.95)
	# sağ duvar: altın fiyat panosu
	t._b(st, 3.4, 1.5, 1.2, 3.5, 2.7, 3.0, Color(0.05, 0.05, 0.06))
	t._yazi("CİNS        ALIŞ      SATIŞ", Vector3(3.38, 2.56, 2.1), -PI * 0.5, 20, Color(0.95, 0.8, 0.3))
	_fiyat.clear()
	_lb.clear()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = Game.day * 37 + 11
	var gram: float = 3750.0 * (1.0 + rng.randf_range(-0.012, 0.012) + float(Game.day) * 0.0008)
	var cins: Array = [["GRAM (24 AYAR)", 1.0], ["ÇEYREK", 1.64], ["YARIM", 3.28], ["TAM", 6.52], ["CUMHURİYET", 6.75], ["22 AYAR BİLEZİK", 0.93]]
	for i in range(cins.size()):
		_fiyat.append([String(cins[i][0]), float(cins[i][1]), gram * float(cins[i][1])])
		var lb: Label3D = Label3D.new()
		lb.font = preload("res://fonts/Inter-Bold.otf")
		lb.font_size = 20
		lb.pixel_size = 0.004
		lb.outline_size = 0
		lb.shaded = false
		lb.position = Vector3(3.38, 2.36 - float(i) * 0.16, 2.1)
		lb.rotation.y = -PI * 0.5
		lb.double_sided = false
		t._root.add_child(lb)
		_lb.append(lb)
	_yaz(0)
	# kapı yanında "Eldivensiz dokunmayınız" ve tavan kamerası
	t._yazi("CAMEKÂNA DOKUNMAYINIZ\nALTIN ALINIR — SATILIR — BOZULUR", Vector3(-3.47, 2.55, 1.8), PI * 0.5, 14, Color(0.3, 0.15, 0.08))
	t._b(st, 2.9, 2.85, 0.6, 3.2, 3.0, 0.9, Color(0.15, 0.15, 0.16))
	t._b(gl, 3.02, 2.84, 0.72, 3.08, 2.85, 0.78, Color(0.95, 0.1, 0.1))
	# sıcak spot ışıklar
	t._lamba(st, gl, -1.4, 3.5, false, Color(1.0, 0.92, 0.75))
	t._lamba(st, gl, 1.4, 3.5, false, Color(1.0, 0.92, 0.75))
	t._lamba(st, gl, 0.0, 1.6, true, Color(1.0, 0.97, 0.9))


# Camekân içinde ışıl ışıl takı sırası (x yönünde): bilezik halkaları, künye, yüzük kutuları.
func _dizi(t, gl: SurfaceTool, x0: float, x1: float, z0: float, z1: float, y: float) -> void:
	var x: float = x0
	var i: int = 0
	while x < x1 - 0.05:
		var w: float = 0.06 if i % 3 != 2 else 0.12
		var c: Color = ALTIN if i % 5 != 4 else Color(0.92, 0.92, 0.95)          # arada gümüş
		t._b(gl, x, y, z0 + (z1 - z0) * 0.3, x + w, y + 0.04, z1 - (z1 - z0) * 0.3, c)
		x += w + 0.07
		i += 1


func _dizi_z(t, gl: SurfaceTool, x0: float, x1: float, z0: float, z1: float, y: float) -> void:
	var z: float = z0
	var i: int = 0
	while z < z1 - 0.05:
		var w: float = 0.07 if i % 2 == 0 else 0.11
		t._b(gl, x0, y, z, x1, y + 0.05, z + w, ALTIN if i % 4 != 3 else Color(0.92, 0.92, 0.95))
		z += w + 0.08
		i += 1


func _yaz(oynat: int) -> void:
	for i in range(_fiyat.size()):
		var c: Array = _fiyat[i]
		var once: float = float(c[2])
		if oynat != 0:
			c[2] = once * (1.0 + randf_range(-0.0012, 0.0013))
		var al: float = float(c[2])
		var sat: float = al * 1.012
		var lb: Label3D = _lb[i]
		if not is_instance_valid(lb):
			continue
		lb.text = "%-16s %8.0f   %8.0f  %s" % [String(c[0]), al, sat, "↑" if al >= once else "↓"]
		lb.modulate = Color(0.35, 0.95, 0.45) if al >= once else Color(0.95, 0.3, 0.25)


func _satis(i: int) -> int:
	if i < 0 or i >= _fiyat.size():
		return 2450
	return int(round(float((_fiyat[i] as Array)[2]) * 1.012 / 10.0)) * 10


# v329: düğün sezonu (takvim Mayıs-Eylül, Cuma-Pazar).
static func sezon() -> bool:
	if not SEZON_ON:
		return false
	var ay: int = AR.takvim_ayi()
	return ay >= 5 and ay <= 9 and Game.weekday() >= 4


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var h: float = Game.hour()
	if sezon():
		var kuyruk: Array = [Vector2(-1.3, 2.0), Vector2(-1.85, 1.55), Vector2(-2.4, 1.1), Vector2(-1.2, 1.1), Vector2(-1.8, 0.6)]
		var mod: Array = ["yaya_amca_2", "yaya_teyze_1", "yaya_genc_3", "yaya_teyze_3", "yaya_amca_1"]
		for i in range(3 + rng.randi() % 3):
			var kp: Vector2 = kuyruk[i]
			t._isci(String(mod[i]), kp.x, kp.y, PI + 0.35, "tel" if i == 2 else ("konus" if i == 1 else "dur"))
	t._isci(PS.ad("kuyumcu", "yaya_esnaf_2"), 0.0, 4.4, 0.0, "kasa")                     # usta
	t._isci("yaya_genc_2", 1.9, 5.3, PI * 0.5, "dur")                                    # çırak (parlatma)
	if h >= 13.0 and rng.randf() < 0.6:
		t._isci("yaya_genc_1", -0.75, 2.75, PI, "konus")                               # nişan yüzüğüne bakan çift
		t._isci("yaya_genc_3", -0.25, 2.7, PI, "dur")
	if rng.randf() < 0.45:
		t._isci("yaya_teyze_2" if rng.randf() < 0.5 else "yaya_teyze_1", 1.5, 2.75, PI, "konus")
	if Game.weekday() == 5 and rng.randf() < 0.5:
		t._isci("yaya_amca_2", 0.6, 1.9, PI, "dur")                                     # Cumartesi sırası


func adim(_t, delta: float, _lp: Vector2) -> void:
	if _lb.is_empty():
		return
	_fiyat_t -= delta
	if _fiyat_t <= 0.0:
		_fiyat_t = randf_range(3.0, 6.0)
		_yaz(1)


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(PANO_P) < 0.9:
		return {"prompt": "Altın fiyat panosu", "prompt_sub": "E: fiyatlara bak", "prompt_key": "E"}
	if lp.distance_to(TEZ_P) < 1.3:
		return {"prompt": "Kuyumcu ustası", "prompt_sub": "E: çeyrek · yüzük · denetim · sohbet", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	if lp.distance_to(PANO_P) < 0.9:
		Game.advance_minutes(1)
		var s: String = ""
		for c in _fiyat:
			s += "%s %.0f · " % [String((c as Array)[0]).capitalize(), float((c as Array)[2])]
		Game.toast.emit("Pano: %s Usta: \"Pano canlı, fiyat canlı; bakan da canlı olsun, karar versin.\"" % s.trim_suffix(" · "))
		return true
	if lp.distance_to(TEZ_P) < 1.3:
		var ceyrek: int = _satis(1)
		if sezon():
			ceyrek = int(round(float(ceyrek) * 1.02 / 10.0)) * 10
		var ops: Array = [
			{"t": "Çeyrek altın al (kutulu, düğün için) — %s ₺" % Game.fmt(ceyrek), "cb": _ceyrek.bind(ceyrek)},
			{"t": "Gümüş yüzük — 450 ₺", "cb": _al.bind(450, String(GUMUS[t._rng.randi() % GUMUS.size()]))},
			{"t": "Bileziklere bak (sadece bakmak)", "cb": _bak.bind(t)}]
		if BOZDUR_ON:
			if int(Game.flags.get("cep_ceyrek", 0)) > 0:
				var alis: int = int(round(float((_fiyat[1] as Array)[2]) / 10.0)) * 10 if _fiyat.size() > 1 else 6000
				ops.append({"t": "Cebindeki çeyreği bozdur — %s ₺" % Game.fmt(alis), "cb": _bozdur.bind(t, alis)})
			var tk: String = "kuyumcu_tarti_%d_%d" % [int(t._v.get("id", 0)), Game.day]
			if not Game.flags.has(tk):
				ops.append({"t": "Teyzenin bilezik bozdurmasına şahit ol (terazi)", "cb": _tarti.bind(t, tk)})
		var dk: String = "kuyumcu_den_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			ops.append({"t": "Denetim: ayar damgası + fiyat etiketi (zabıta)", "cb": _denetim.bind(t, dk)})
		ops.append({"t": "Sohbet", "cb": _sohbet.bind(t)})
		t._wd.main.menu.open("%s — Cüzdan: %s ₺" % [String(t._v.get("n", "Kuyumcu")), Game.fmt(Game.money)], ops)
		return true
	return false


func _bozdur(t, alis: int) -> void:
	var cep: int = int(Game.flags.get("cep_ceyrek", 0))
	if cep <= 0:
		return
	Game.flags["cep_ceyrek"] = cep - 1
	Game.money += alis
	Game.advance_minutes(4)
	Game.stats_changed.emit()
	Game.toast.emit(String(BOZ_LAF[t._rng.randi() % BOZ_LAF.size()]) % Game.fmt(alis))


func _tarti(t, tk: String) -> void:
	Game.flags[tk] = true
	Game.advance_minutes(8)
	var z: float = t._rng.randf()
	if z < 0.6:
		Game.toast.emit(String(TARTI_DURUST[t._rng.randi() % TARTI_DURUST.size()]))
		return
	Game.stat("denetim")
	if z < 0.8:
		Game.vicdan += 1
		Game.esnaf -= 1
		Game.stats_changed.emit()
		Game.toast.emit(TARTI_DARA)
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit(TARTI_KESINTI)


func _ceyrek(fiyat: int) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺. Usta: \"Gümüş de takı sayılır, düğünde kimse sormaz.\" Sorarlar." % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.flags["cep_ceyrek"] = int(Game.flags.get("cep_ceyrek", 0)) + 1
	Game.advance_minutes(5)
	Game.stats_changed.emit()
	Game.toast.emit("Usta çeyreği teraziye koydu (1,75 gr), kırmızı kadife kutuya yerleştirdi, kutuya bir fiyonk yapıştırdı: \"Gelin hanıma hayırlı olsun.\" Çeyrek cebinde; bir düğün salonunda takabilirsin. (−%s ₺)" % Game.fmt(fiyat))


func _al(fiyat: int, msg: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺, yetmiyor. Usta: \"Taksit yok, gönül var.\" Gönül yetmedi." % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.advance_minutes(4)
	Game.stats_changed.emit()
	Game.toast.emit("%s (−%d ₺)" % [msg, fiyat])


func _bak(t) -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(BAK[t._rng.randi() % BAK.size()]))


func _sohbet(t) -> void:
	Game.advance_minutes(4)
	Game.toast.emit(String(SOHBET[t._rng.randi() % SOHBET.size()]))


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(12)
	if t._rng.randf() < 0.6:
		Game.toast.emit("Ayar damgaları yerinde, her ürünün gram ve fiyat etiketi var, terazinin kalibrasyon belgesi bu yıl. Usta: \"Altında hile olmaz; olsa terazi söyler, terazi susmaz.\"")
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit("Camekânın arka sırasındaki bileziklerde etiket yok: \"Gramla satıyoruz, herkes biliyor.\" Herkes bilmiyor. Etiketleri yazdırdın, panoya \"işçilik dahil\" notu eklendi. Sözlü uyarı. (Amir +1)")


func laf() -> Array:
	if sezon():
		return LAF + SEZON_LAF
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	return "%s. Camekânlar ışıl ışıl, içerisi parfüm ve metal cilası kokuyor; panoda rakamlar kıpırdıyor." % ad


func cikis() -> String:
	return "Kuyumcudan çıktın; güneş camekândaki bileziklerden daha az parlak geldi."


func kapali(_t, v: Dictionary) -> bool:
	Game.advance_minutes(1)
	Game.toast.emit("%s kapalı. İnik kepenkte sprey boyayla: \"ALTIN ALINIR\" ve bir telefon numarası; numaranın son iki hanesi yağmurla silinmiş." % String(v.get("n", "Kuyumcu")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	return " · E: kepenkteki yazıyı oku"


# ---------- sokak: kapının yanında cepheye dik ışıklı "KUYUMCU" levhası ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, _v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if not ENABLED:
		return []
	var c: Vector2 = a + f * 2.95 - r * 1.35
	var y0: float = float(t.zemin_y(c.x, c.y))
	var k0: Vector2 = c
	var k1: Vector2 = c - f * 0.8
	t._b(st, minf(k0.x, k1.x) - 0.02, y0 + 3.4, minf(k0.y, k1.y) - 0.02, maxf(k0.x, k1.x) + 0.02, y0 + 3.45, maxf(k0.y, k1.y) + 0.02, Color(0.3, 0.3, 0.32))
	var m0: Vector2 = c - f * 0.9 - r * 0.05
	var m1: Vector2 = c - f * 0.1 + r * 0.05
	t._b(st, minf(m0.x, m1.x), y0 + 1.9, minf(m0.y, m1.y), maxf(m0.x, m1.x), y0 + 3.35, maxf(m0.y, m1.y), Color(0.06, 0.06, 0.07))
	var g0: Vector2 = c - f * 0.85 - r * 0.055
	var g1: Vector2 = c - f * 0.15 + r * 0.055
	t._b(gl, minf(g0.x, g1.x), y0 + 1.93, minf(g0.y, g1.y), maxf(g0.x, g1.x), y0 + 1.97, maxf(g0.y, g1.y), ALTIN)
	t._b(gl, minf(g0.x, g1.x), y0 + 3.28, minf(g0.y, g1.y), maxf(g0.x, g1.x), y0 + 3.32, maxf(g0.y, g1.y), ALTIN)
	for yon in [-1.0, 1.0]:
		var nr: Vector2 = r * float(yon)
		var lb: Label3D = Label3D.new()
		lb.text = "K\nU\nY\nU\nM\nC\nU"
		lb.font = preload("res://fonts/Inter-Bold.otf")
		lb.font_size = 26
		lb.pixel_size = 0.004
		lb.outline_size = 0
		lb.shaded = false
		lb.modulate = ALTIN
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var cc: Vector2 = c - f * 0.5 + nr * 0.06
		lb.position = Vector3(cc.x, y0 + 2.63, cc.y)
		lb.rotation.y = atan2(nr.x, nr.y)
		lb.double_sided = false
		lb.visibility_range_end = 70.0
		t._dis_root.add_child(lb)
	return []

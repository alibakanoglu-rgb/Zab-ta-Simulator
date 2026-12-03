extends RefCounted
# v227 D16: Benzinlik market (ic_temel3d.gd tür modülü). Tarif: docs/detay-gecesi.md §1 (D16), YAPILACAKLAR "D11+".
#  * 8 x 7 m 7/24 market: solda dört kapılı ışıklı içecek dolabı (enerji içecekleri, ayran, su), ortada iki sıra reyon
#    (cips, bisküvi, çikolata), arkada motor yağı / antifriz rafı ve yerde cam suyu bidonları, sol arka köşede "WC" kapısı,
#    sağ önde kasa: tost makinesi (turuncu ışık), "ÇAY 7/24" semaveri, araç kokusu ağaçları, şarj kabloları; sağ duvarda
#    LED akaryakıt fiyat panosu (gün gün kıpırdar).
#  * Rutin: gündüz anne-çocuk dolap önünde, akşam pompacı içeride çay içer; gece taksici enerji içeceği, gece yarısı
#    öğrenci cips alır; kasiyer gece rafı dizip uyanık kalır.
#  * E: kasada enerji içeceği / tost + ayran / çay / tuvalet anahtarı (kocaman tahta anahtarlık) / zabıta denetimi
#    (son kullanma tarihi + fiyat etiketi) / sohbet; dolaba bak; fiyat panosu.
#  * Sokakta kapının yanında cepheye yaslı fiyat totemi (markanın parodi adı + benzin/motorin/LPG).
# KAPATMA: ENABLED = false (ya da ic_temel3d.gd TURLER'den "benzinlik" satırını sil).

const ENABLED: bool = true
const EN_COK: int = 9
const KASA_P: Vector2 = Vector2(2.6, 1.2)
const DOLAP_P: Vector2 = Vector2(-3.0, 3.0)
const PANO_P: Vector2 = Vector2(3.4, 5.0)
const FIY_BOGA: int = 75
const FIY_TOST: int = 140
const FIY_CAY: int = 15
const LAF: Array = ["Gece 03.00: taksici enerji içeceğini açtı, pompacı çayını tazeledi, kasiyer uyumamak için aynı rafı üçüncü kez dizdi.",
	"Kasiyer telsizden pompacıya: \"Üç numara full, dört numara 'yüz liralık', beş numara sadece cam suyu.\"",
	"Çocuk dolabın camına yüzünü yapıştırdı: \"Anne, mavi olan!\" Anne: \"O büyüklerin.\" Çocuk: \"Ben büyüğüm.\"",
	"Tost makinesi tıslıyor; kasiyer tostu bıçakla değil, cetvelle ikiye böldü.",
	"Pompacı içeri girdi, ellerini ovuşturdu: \"Dışarısı buz. Benzin bile üşüyor abi.\""]
const SOHBET: Array = ["\"Gece vardiyası güzel abi: müşteri az, dert çok. Herkes derdini kasada anlatıyor, ben de fişini kesiyorum.\"",
	"\"Fiyat panosunu her sabah ben değiştiriyorum. Bazı sabahlar iki kere. Merdiveni artık eve götürmüyorum.\"",
	"\"Tuvalet anahtarını kaybetmesinler diye kütüğe bağladık. Geçen hafta kütükle birlikte gitti.\"",
	"\"Zabıta bey, siz de mi gece mesaisi? Bu saatte burada ya taksici olur ya zabıta ya da sınava çalışan öğrenci.\""]
const DOLAP: Array = ["Dolabın camı buğulu. Üst rafta sıra sıra \"Kızgın Boğa\", ortada ayran, altta beş litrelik su; en köşede kimsenin almadığı bir \"limonlu soda\".",
	"Dolabı açtın, soğuk hava yüzüne çarptı. Kasiyer uzaktan: \"Abi kapatırsan sevinirim, motor zaten yorgun.\"",
	"Enerji içeceklerinin etiketinde: \"Günde bir kutudan fazla tüketmeyiniz.\" Taksici iki tane aldı, birini arkadaşı için. Arkadaşı yok."]
const BOGA: Array = ["Kızgın Boğa'yı açtın; ilk yudumda gözlerin büyüdü, ikinci yudumda telsiz cızırtısını renkli duydun.",
	"Kutuyu tek dikişte bitirdin. Kalbin bir an Mehter temposuna geçti, sonra normale döndü."]
const TUVALET: Array = ["Kasiyer bir anahtar uzattı; anahtar yarım metrelik bir tahta küreğe zincirle bağlı. \"Kaybolmasın diye.\" Tuvalet temiz çıktı; kürekle kapıyı açmak zordu.",
	"\"Tuvalet anahtarı mı? Pompacıda. Pompacı tuvalette.\" Beş dakika bekledin, ikisi birlikte geldi."]


static func acik_ozel(_v: Dictionary) -> bool:
	return true


var _fiyat: Array = []


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	t._oda(st, gl, wn, -4.0, 4.0, 7.0, 3.0, Color(0.88, 0.88, 0.86), Color(0.82, 0.82, 0.8), Color(0.95, 0.95, 0.93), Color(0.75, 0.12, 0.1), 0.15, Color(0.97, 0.97, 0.96), 0.5)
	var metal: Color = Color(0.72, 0.73, 0.75)
	# sol duvar: dört kapılı ışıklı içecek dolabı
	t._b(st, -4.0, 0.0, 0.9, -3.4, 2.15, 5.1, Color(0.18, 0.18, 0.2))
	for i in range(4):
		var z0: float = 1.0 + float(i) * 1.02
		t._b(gl, -3.42, 0.2, z0, -3.4, 2.0, z0 + 0.95, Color(0.82, 0.9, 0.96))           # cam arkası ışık
		for r in range(5):
			var y: float = 0.3 + float(r) * 0.36
			for k in range(4):
				var z: float = z0 + 0.1 + float(k) * 0.21
				var c: Color = [Color(0.15, 0.3, 0.75), Color(0.85, 0.1, 0.12), Color(0.95, 0.95, 0.95), Color(0.2, 0.7, 0.3), Color(0.9, 0.75, 0.1)][(r + i) % 5]
				t._b(st, -3.39, y, z, -3.33, y + 0.22, z + 0.12, c)
		t._b(st, -3.34, 0.15, z0 + 0.46, -3.32, 2.05, z0 + 0.49, metal)                     # kapı kayıt
	t._yazi("SOĞUK İÇECEK", Vector3(-3.38, 2.35, 3.0), PI * 0.5, 22, Color(0.1, 0.35, 0.7))
	t._blk(-4.0, 0.9, -3.4, 5.1)
	# ortada iki sıra reyon
	for zr in [2.5, 4.1]:
		var z0: float = float(zr)
		t._b(st, -2.4, 0.0, z0, 0.6, 1.4, z0 + 0.5, metal)
		for k in range(3):
			var y: float = 0.25 + float(k) * 0.42
			var x: float = -2.35
			var j: int = 0
			while x < 0.5:
				var c2: Color = [Color(0.95, 0.65, 0.1), Color(0.75, 0.15, 0.15), Color(0.3, 0.2, 0.12), Color(0.2, 0.5, 0.85), Color(0.6, 0.2, 0.6)][(j + k + int(z0)) % 5]
				t._b(st, x, y, z0 - 0.03, x + 0.24, y + 0.3, z0 + 0.53, c2)
				x += 0.28
				j += 1
		t._blk(-2.4, z0, 0.6, z0 + 0.5)
	# arka duvar: motor yağı + antifriz rafı, yerde cam suyu bidonları
	t._b(st, -1.5, 0.0, 6.6, 2.6, 1.9, 7.0, metal)
	for k in range(3):
		var y: float = 0.25 + float(k) * 0.55
		var x: float = -1.4
		var j: int = 0
		while x < 2.5:
			var c3: Color = Color(0.95, 0.78, 0.1) if (j + k) % 3 != 0 else (Color(0.1, 0.1, 0.12) if k != 1 else Color(0.2, 0.75, 0.75))
			t._b(st, x, y, 6.62, x + 0.18, y + 0.36, 6.82, c3)
			x += 0.22
			j += 1
	for i in range(5):
		var x2: float = -1.3 + float(i) * 0.4
		t._b(st, x2, 0.0, 6.1, x2 + 0.3, 0.38, 6.4, Color(0.3, 0.55, 0.9))
	t._blk(-1.5, 6.05, 2.6, 7.0)
	t._yazi("MADENİ YAĞ · ANTİFRİZ · CAM SUYU", Vector3(0.55, 2.2, 6.95), PI, 18, Color(0.6, 0.1, 0.08))
	# sol arka: WC kapısı
	t._b(st, -3.8, 0.0, 6.93, -2.9, 2.1, 6.98, Color(0.55, 0.55, 0.58))
	t._yazi("WC\nANAHTAR KASADA", Vector3(-3.35, 2.35, 6.92), PI, 16, Color(0.15, 0.15, 0.2))
	# sağ ön: kasa
	t._b(st, 1.3, 0.0, 1.6, 3.95, 1.0, 2.3, Color(0.75, 0.12, 0.1))
	t._b(st, 1.28, 1.0, 1.58, 3.97, 1.04, 2.32, Color(0.92, 0.92, 0.9))
	t._b(st, 2.1, 1.04, 1.75, 2.5, 1.3, 2.05, Color(0.15, 0.15, 0.17))                        # yazar kasa
	t._b(gl, 2.15, 1.18, 1.74, 2.45, 1.27, 1.75, Color(0.4, 0.9, 1.0))
	t._b(st, 3.0, 1.04, 1.7, 3.5, 1.2, 2.1, Color(0.6, 0.6, 0.62))                           # tost makinesi
	t._b(gl, 3.05, 1.12, 1.69, 3.45, 1.15, 1.7, Color(1.0, 0.45, 0.1))
	t._prizma(st, 3.75, 1.95, 1.04, 1.45, 0.12, 0.1, metal, 8)                               # semaver
	t._yazi("ÇAY 7/24", Vector3(3.75, 1.6, 1.82), PI, 14, Color(0.75, 0.1, 0.08))
	t._b(st, 1.4, 1.04, 1.7, 1.8, 1.4, 1.75, Color(0.85, 0.85, 0.82))                         # araç kokusu standı
	for i in range(4):
		t._b(st, 1.43 + float(i) * 0.09, 1.15, 1.68, 1.5 + float(i) * 0.09, 1.32, 1.7, [Color(0.1, 0.6, 0.2), Color(0.9, 0.8, 0.1), Color(0.9, 0.3, 0.5), Color(0.2, 0.4, 0.9)][i])
	t._blk(1.3, 1.6, 3.95, 2.3)
	# kasanın arkasında şarj kablosu / araç aksesuarı panosu
	t._b(st, 1.6, 1.1, 3.9, 3.8, 2.3, 3.95, Color(0.2, 0.2, 0.22))
	for i in range(8):
		var x3: float = 1.75 + float(i) * 0.26
		t._b(st, x3, 1.4 + float(i % 2) * 0.45, 3.86, x3 + 0.16, 1.7 + float(i % 2) * 0.45, 3.9, [Color(0.9, 0.9, 0.9), Color(0.15, 0.15, 0.15), Color(0.9, 0.2, 0.2)][i % 3])
	t._b(st, 1.6, 0.0, 3.4, 3.8, 1.0, 3.9, Color(0.75, 0.12, 0.1))
	t._blk(1.6, 3.4, 3.8, 3.95)
	# sağ duvar: LED akaryakıt fiyat panosu
	t._b(st, 3.9, 1.5, 4.2, 4.0, 2.6, 5.9, Color(0.04, 0.04, 0.05))
	_fiyat = fiyatlar()
	var s: String = ""
	for f in _fiyat:
		s += "%-8s %6.2f\n" % [String((f as Array)[0]), float((f as Array)[1])]
	t._yazi("AKARYAKIT  ₺/LT\n" + s.strip_edges(), Vector3(3.88, 2.05, 5.05), -PI * 0.5, 22, Color(1.0, 0.75, 0.15))
	# ışık: soğuk beyaz uzun floresanlar
	t._lamba(st, gl, -1.0, 2.0, true, Color(0.92, 0.97, 1.0))
	t._lamba(st, gl, -1.0, 5.0, true, Color(0.92, 0.97, 1.0))
	t._lamba(st, gl, 2.6, 3.0, true, Color(0.92, 0.97, 1.0))


static func fiyatlar() -> Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = Game.day * 53 + 7
	var z: float = 1.0 + float(Game.day) * 0.0006 + rng.randf_range(-0.004, 0.006)
	return [["BENZİN", 52.4 * z], ["MOTORİN", 54.1 * z], ["LPG", 26.3 * z]]


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var h: float = Game.hour()
	t._isci("yaya_genc_2", 2.6, 2.95, 0.0, "kasa")                                         # kasiyer
	if h >= 8.0 and h < 20.0:
		if rng.randf() < 0.5:
			t._isci("yaya_teyze_1", -2.7, 2.0, -PI * 0.5, "dur")                            # anne dolap önünde
			t._isci("yaya_afacan_1", -2.9, 1.5, -PI * 0.4, "konus")
		if rng.randf() < 0.5:
			t._isci("yaya_amca_2", 2.2, 1.15, PI, "konus")
	else:
		if rng.randf() < 0.7:
			t._isci("yaya_amca_3", 2.9, 1.15, PI, "konus")                                  # taksici
		if h >= 22.0 or h < 4.0:
			if rng.randf() < 0.6:
				t._isci("yaya_genc_1", -0.8, 3.4, 0.0, "dur")                           # cips seçen öğrenci
	if h >= 17.0 or h < 7.0:
		t._isci("yaya_esnaf_1", 3.4, 0.7, PI * 0.8, "dur")                                  # pompacı içeride çay içer


func adim(_t, _delta: float, _lp: Vector2) -> void:
	pass


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(KASA_P) < 1.2:
		return {"prompt": "Kasa", "prompt_sub": "E: enerji içeceği · tost · çay · tuvalet · denetim · sohbet", "prompt_key": "E"}
	if lp.distance_to(DOLAP_P) < 1.3:
		return {"prompt": "İçecek dolabı", "prompt_sub": "E: dolaba bak", "prompt_key": "E"}
	if lp.distance_to(PANO_P) < 1.0:
		return {"prompt": "Akaryakıt fiyat panosu", "prompt_sub": "E: fiyatlara bak", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	if lp.distance_to(KASA_P) < 1.2:
		var ops: Array = [
			{"t": "Kızgın Boğa enerji içeceği — %d ₺" % FIY_BOGA, "cb": _boga.bind(t)},
			{"t": "Kaşarlı tost + ayran — %d ₺" % FIY_TOST, "cb": _tost},
			{"t": "Çay (karton bardak) — %d ₺" % FIY_CAY, "cb": _cay},
			{"t": "Tuvalet anahtarını iste", "cb": _tuvalet.bind(t)}]
		var dk: String = "benzin_den_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			ops.append({"t": "Denetim: son kullanma tarihi + fiyat etiketi (zabıta)", "cb": _denetim.bind(t, dk)})
		ops.append({"t": "Sohbet", "cb": _sohbet.bind(t)})
		t._wd.main.menu.open("%s — Cüzdan: %s ₺" % [String(t._v.get("n", "Benzinlik")), Game.fmt(Game.money)], ops)
		return true
	if lp.distance_to(DOLAP_P) < 1.3:
		Game.advance_minutes(1)
		Game.toast.emit(String(DOLAP[t._rng.randi() % DOLAP.size()]))
		return true
	if lp.distance_to(PANO_P) < 1.0:
		Game.advance_minutes(1)
		var s: String = ""
		for f in _fiyat:
			s += "%s %.2f ₺ · " % [String((f as Array)[0]).capitalize(), float((f as Array)[1])]
		Game.toast.emit("Pano: %s Kasiyer: \"Dün akşamki fiyatı sormayın abi, ben de hatırlamıyorum.\"" % s.trim_suffix(" · "))
		return true
	return false


func _ode(fiyat: int) -> bool:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺. Kasiyer: \"Kart da geçer abi.\" Kartın limiti de geçmiş." % Game.fmt(Game.money))
		return false
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	return true


func _boga(t) -> void:
	if not _ode(FIY_BOGA):
		return
	var bk: String = "boga_%d" % Game.day
	var n: int = int(Game.flags.get(bk, 0)) + 1
	Game.flags[bk] = n
	Game.advance_minutes(3)
	if n >= 3:
		Game.toast.emit("Bugünün üçüncü kutusu. Ellerin titriyor, telsizin sesini ayak parmaklarınla duyuyorsun; enerji gelmedi, sadece çarpıntı. Kasiyer suyu uzattı: \"Bunu iç abi, bedava.\" (−%d ₺)" % FIY_BOGA)
	else:
		Game.energy = mini(100, Game.energy + 12)
		Game.toast.emit("%s (−%d ₺, enerji +12)" % [String(BOGA[t._rng.randi() % BOGA.size()]), FIY_BOGA])
	Game.stats_changed.emit()


func _tost() -> void:
	if not _ode(FIY_TOST):
		return
	Game.advance_minutes(8)
	Game.energy = mini(100, Game.energy + 18)
	Game.stats_changed.emit()
	Game.toast.emit("Tost makinesinden çıkan kaşarlı tost ikiye bölündü, peçeteye sarıldı; yanına buz gibi ayran. Gece yarısı tostu, gündüz tostundan iki kat lezzetli; bilimsel değil ama doğru. (−%d ₺, enerji +18)" % FIY_TOST)


func _cay() -> void:
	if not _ode(FIY_CAY):
		return
	Game.advance_minutes(4)
	Game.energy = mini(100, Game.energy + 3)
	Game.stats_changed.emit()
	Game.toast.emit("Karton bardakta demli çay; pompacı kendi bardağını tokuşturdu: \"Gece vardiyasına.\" (−%d ₺)" % FIY_CAY)


func _tuvalet(t) -> void:
	Game.advance_minutes(5)
	Game.toast.emit(String(TUVALET[t._rng.randi() % TUVALET.size()]))


func _sohbet(t) -> void:
	Game.advance_minutes(4)
	Game.toast.emit(String(SOHBET[t._rng.randi() % SOHBET.size()]))


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(12)
	if t._rng.randf() < 0.55:
		Game.toast.emit("Reyonlarda her ürünün etiketi var, dolaptaki sütlerin tarihi ileri, tost kaşarı bugünkü. Kasiyer: \"Gece denetimi mi? Biz geceye alışkınız, siz de alışın.\"")
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit("Rafın arkasındaki üç sandviçin son kullanma tarihi dün. Kasiyer: \"Abi dün de yediler, bir şey olmadı.\" Sandviçler ayrıldı, etiketsiz araç kokularına fiyat yazıldı. Sözlü uyarı. (Amir +1)")


func laf() -> Array:
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	return "%s marketi. Floresan ışığı göz alıyor, dolap motoru vızıldıyor, tost makinesi tıslıyor; burası 7/24 uyanık." % ad


func cikis() -> String:
	return "Marketten çıktın; dışarıda benzin kokusu, pompaların dijital rakamları ve uzakta bir korna."


func kapali(_t, _v: Dictionary) -> bool:
	return false


func kapali_hud(_v: Dictionary) -> String:
	return ""


# ---------- sokak: cepheye yaslı fiyat totemi ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if not ENABLED:
		return []
	var c: Vector2 = a + f * 2.95 + r * 2.1
	var y0: float = float(t.zemin_y(c.x, c.y))
	var p0: Vector2 = c - r * 0.35
	var p1: Vector2 = c + r * 0.35 - f * 0.25
	t._b(st, minf(p0.x, p1.x), y0, minf(p0.y, p1.y), maxf(p0.x, p1.x), y0 + 3.6, maxf(p0.y, p1.y), Color(0.92, 0.92, 0.9))
	var g0: Vector2 = c - r * 0.33 - f * 0.25
	var g1: Vector2 = c + r * 0.33 - f * 0.27
	t._b(gl, minf(g0.x, g1.x), y0 + 2.75, minf(g0.y, g1.y), maxf(g0.x, g1.x), y0 + 3.5, maxf(g0.y, g1.y), Color(0.9, 0.15, 0.1))
	t._b(st, minf(g0.x, g1.x), y0 + 1.1, minf(g0.y, g1.y), maxf(g0.x, g1.x), y0 + 2.6, maxf(g0.y, g1.y), Color(0.05, 0.05, 0.06))
	var ad: String = String(v.get("n", "Benzin")).split(" ")[0].to_upper()
	var fy: Array = fiyatlar()
	var s: String = ""
	for e in fy:
		s += "%s\n%.2f\n" % [String((e as Array)[0]), float((e as Array)[1])]
	var yaw: float = atan2(-f.x, -f.y)
	var lc: Vector2 = c - f * 0.29
	for parca in [[ad, y0 + 3.12, 44, Color(1.0, 0.95, 0.6)], [s.strip_edges(), y0 + 1.85, 18, Color(1.0, 0.7, 0.15)]]:
		var lb: Label3D = Label3D.new()
		lb.text = String(parca[0])
		lb.font = preload("res://fonts/Inter-Bold.otf")
		lb.font_size = int(parca[2])
		lb.pixel_size = 0.004
		lb.outline_size = 0
		lb.shaded = false
		lb.modulate = parca[3]
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.position = Vector3(lc.x, float(parca[1]), lc.y)
		lb.rotation.y = yaw
		lb.double_sided = false
		lb.visibility_range_end = 70.0
		t._dis_root.add_child(lb)
	return []

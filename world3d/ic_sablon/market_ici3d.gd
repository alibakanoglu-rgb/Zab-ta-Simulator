extends RefCounted
# v436 E7: Zincir market (BUM, BAM, A-102, MİGREN, Mikros, ŞOK-EDİCİ) ve mahalle bakkalı içi (ic_temel3d.gd tür modülü).
#  Market: 14 x 10 m, 3.2 m (gerçek mahalle indirim marketi ~150-250 m²; burada küçük şube). Kapının sağında iki kasa
#  bandı, ortada kolili gondol raflar (indirim marketinde ürün koliyle rafa konur), arka duvarda süt-peynir soğuk dolabı,
#  sağ arkada "aktüel" paletleri. Salı ve Cuma sabahı (09-12) aktüel izdihamı: kuyruk uzar, paletin başında kalabalık.
#  Bakkal: 6 x 5 m; tezgâh, arkada sigara/raf, solda içecek dolabı, kapı yanında ekmek dolabı, tezgâhta veresiye defteri.
#  * E: kasa (su, ayran, kek, gofret → envantere girer, I ile yenir; fiyat etiketi denetimi günde bir), aktüel paleti
#    (komik ürünler; aktüel gününde kuyruk düzenleme), bakkalda veresiye defteri.
# KAPATMA: ic_temel3d.gd TURLER'den "market" ve "bakkal" satırlarını sil (ya da IC_ENABLED = false).

const PS = preload("res://world3d/ic_sablon/personel3d.gd")
const EN_COK: int = 22
const KASA_M: Vector2 = Vector2(2.0, 2.2)
const AKTUEL_M: Vector2 = Vector2(4.6, 4.4)
const KASA_B: Vector2 = Vector2(0.5, 2.2)
const DEFTER_B: Vector2 = Vector2(-1.2, 2.2)
const RENK: Dictionary = {"BUM": [Color(0.8, 0.12, 0.15), Color(0.15, 0.25, 0.6)], "BAM": [Color(0.15, 0.3, 0.65), Color(0.95, 0.75, 0.1)],
	"A-102": [Color(0.1, 0.35, 0.7), Color(0.95, 0.8, 0.1)], "MİGREN": [Color(0.95, 0.5, 0.1), Color(0.2, 0.2, 0.22)],
	"Mikros": [Color(0.1, 0.5, 0.3), Color(0.95, 0.95, 0.95)], "ŞOK-EDİCİ": [Color(0.95, 0.8, 0.1), Color(0.2, 0.3, 0.6)]}
const URUN: Array = [["Su şişesi", "Su 0,5 L", 10], ["Ayran", "Ayran 300 ml", 20], ["Paketli kek", "Paketli kek (kakaolu)", 25],
	["Gofret", "Çikolatalı gofret", 15]]
const AKTUEL: Array = [["Katlanır kamp sandalyesi", 349, "Kamp sandalyesi aldın. Kampa gitmiyorsun ama balkon artık kamp."],
	["Hava fritözünün kuzeni (2,5 L)", 1299, "Fritözün kuzenini aldın. Kutunun üstünde \"Yağsız patates, yağlı hayaller\" yazıyor."],
	["Elektrikli kuruyemiş kavurucu", 489, "Kuruyemiş kavurucu aldın. Ömründe bir kez kullanılacak, sonra dolabın üstüne çıkacak."],
	["Üçlü tencere seti", 599, "Tencere seti aldın. Annen \"Bizim tencereler varken?\" diyecek, biliyorsun."]]
const LAF_M: Array = ["Kasaya! Kasaya bakar mısınız!", "Poşet ister misiniz? — İsterim. — 2 lira. — İstemem.",
	"Aktüelde çadır varmış, kim kurar bilmem ama alacağım.", "Bu süt dün 34'tü, bugün 36. Yarın inek de zam ister.",
	"Abla koliyi açmadan al, hepsi aynı zaten.", "Kartla mı nakit mi? — Nakit. — Bozuk var mı? — Yok. — Ben de yok."]
const LAF_B: Array = ["Remzi abi, yaz deftere, ay başı veririm.", "Ekmek sıcak mı? — Sabah sıcaktı.",
	"Bir paket çay, bir de... ne alacaktım? Peki, çay.", "Annem gönderdi, bir yumurta, bir de 'bozuk olsun' dedi."]
const SOHBET_M: Array = ["\"Zabıta bey, aktüel günü buraya bir ekip lazım. Geçen Salı iki teyze tek bir çadır için münazara yaptı.\"",
	"\"Raf düzenine bakmayın, koliyle koyuyoruz; müşteri kendisi açsın diye. Öyle daha ucuz oluyormuş.\"",
	"\"Bu dükkânda bir müdür, iki kasiyer, bir reyoncu var. Reyoncu aynı zamanda müdür. Müdür de ben.\""]
const SOHBET_B: Array = ["\"Zincir marketler geldi, bakkal bitti diyorlar. Ama veresiye defteri onlarda yok evladım.\"",
	"\"Mahallenin bütün anahtarları bende; tatile giden bırakır. Kendi anahtarımı bulamıyorum o ayrı.\"",
	"\"Otuz yıldır buradayım. Çocuklar büyüdü, ekmek aynı; fiyatı değişti sadece.\""]

var _tur: String = ""


static func acik_ozel(_v: Dictionary) -> bool:
	return false


static func _zincir(v: Dictionary) -> String:
	var n: String = String(v.get("n", ""))
	for k in RENK:
		if n.contains(String(k)):
			return String(k)
	return "BUM"


static func _aktuel_gunu() -> bool:
	var g: int = Game.weekday()        # 0 = Pazartesi
	return g == 1 or g == 4


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_tur = String(t.tip)
	if _tur == "bakkal":
		_kur_bakkal(t, st, gl, wn)
	else:
		_kur_market(t, st, gl, wn)


func _koli_raf(t, st: SurfaceTool, x0: float, x1: float, z0: float, z1: float, cift: bool) -> void:
	var rng: RandomNumberGenerator = t._rng
	var gri: Color = Color(0.78, 0.79, 0.8)
	t._b(st, x0, 0.0, z0, x1, 1.75, z1, gri)
	var etiket: Array = [Color(0.85, 0.2, 0.2), Color(0.2, 0.45, 0.85), Color(0.95, 0.8, 0.2), Color(0.3, 0.7, 0.4), Color(0.95, 0.95, 0.95), Color(0.9, 0.5, 0.2)]
	for k in range(4):
		var y: float = 0.12 + float(k) * 0.42
		var yuzler: Array = [-1.0, 1.0] if cift else [1.0]
		for sx in yuzler:
			var xf: float = x1 if float(sx) > 0.0 else x0
			t._b(st, minf(xf, xf + 0.06 * float(sx)), y - 0.03, z0, maxf(xf, xf + 0.06 * float(sx)), y, z1, Color(0.55, 0.56, 0.58))
			var z: float = z0 + 0.05
			while z < z1 - 0.3:
				var w: float = rng.randf_range(0.3, 0.5)
				var hh: float = rng.randf_range(0.22, 0.34)
				var dx: float = 0.35 * float(sx)
				var xa: float = xf - 0.02 * float(sx)
				t._b(st, minf(xa, xa - dx), y, z, maxf(xa, xa - dx), y + hh, z + w, Color(0.62, 0.47, 0.3).darkened(rng.randf_range(0.0, 0.15)))   # koli
				t._b(st, minf(xa, xa + 0.005 * float(sx)), y + hh * 0.35, z + w * 0.2, maxf(xa, xa + 0.005 * float(sx)), y + hh * 0.75, z + w * 0.8, etiket[rng.randi() % etiket.size()])
				z += w + 0.04
	t._blk(x0, z0, x1, z1)


func _kur_market(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var zr: Array = RENK[_zincir(t._v)]
	var ana: Color = zr[0]
	var ikinci: Color = zr[1]
	t._oda(st, gl, wn, -7.0, 7.0, 10.0, 3.2, Color(0.86, 0.86, 0.84), Color(0.8, 0.8, 0.79), Color(0.95, 0.95, 0.94), ana, 0.25, Color(0.96, 0.96, 0.96), 0.6)
	# kasa bantları (kapının sağı): gövde + siyah bant + kasa ekranı; kasiyer bandın sağında
	for kx in [2.6, 4.9]:
		var x0: float = float(kx)
		t._b(st, x0, 0.0, 1.0, x0 + 0.8, 0.9, 3.4, Color(0.9, 0.9, 0.9))
		t._b(st, x0 + 0.05, 0.9, 1.6, x0 + 0.75, 0.93, 3.35, Color(0.08, 0.08, 0.09))
		t._b(st, x0 + 0.55, 0.93, 1.1, x0 + 0.8, 1.2, 1.45, Color(0.15, 0.15, 0.17))
		t._b(gl, x0 + 0.56, 1.0, 1.09, x0 + 0.79, 1.18, 1.1, Color(0.5, 0.85, 0.6))
		t._b(st, x0 + 0.1, 0.93, 1.05, x0 + 0.45, 1.05, 1.5, Color(0.25, 0.25, 0.27))     # poşet askısı / tartı
		t._blk(x0, 1.0, x0 + 0.8, 3.4)
	t._b(st, 6.2, 0.0, 0.2, 6.9, 1.9, 0.9, ikinci)                                               # sigara dolabı
	t._b(gl, 6.25, 1.2, 0.22, 6.85, 1.85, 0.24, Color(0.9, 0.9, 0.85))
	t._blk(6.2, 0.2, 7.0, 0.9)
	# gondol raflar (kolili)
	_koli_raf(t, st, -6.95, -6.4, 2.0, 8.8, false)
	for gx in [-4.6, -2.2, 0.2]:
		_koli_raf(t, st, float(gx), float(gx) + 0.9, 4.0, 8.4, true)
	# arka duvar soğuk dolap (süt, peynir, yoğurt)
	t._b(st, -6.9, 0.0, 9.35, 2.4, 2.1, 10.0, Color(0.85, 0.87, 0.9))
	t._b(gl, -6.8, 0.25, 9.33, 2.3, 1.95, 9.35, Color(0.82, 0.92, 1.0))
	var rng: RandomNumberGenerator = t._rng
	for k in range(5):
		var x: float = -6.6
		while x < 2.1:
			var w2: float = rng.randf_range(0.12, 0.25)
			t._b(st, x, 0.3 + float(k) * 0.33, 9.45, x + w2, 0.5 + float(k) * 0.33, 9.6, [Color(0.95, 0.95, 0.95), Color(0.3, 0.5, 0.85), Color(0.95, 0.85, 0.3), Color(0.85, 0.3, 0.3)][rng.randi() % 4])
			x += w2 + 0.02
	t._blk(-6.9, 9.3, 2.4, 10.0)
	t._yazi("SÜT · PEYNİR · YOĞURT", Vector3(-2.2, 2.45, 9.3), PI, 26, ana)
	# aktüel paletleri (sağ arka)
	for p in [[3.0, 5.2], [4.8, 5.2], [3.0, 7.2], [4.8, 7.2]]:
		var px: float = float(p[0])
		var pz: float = float(p[1])
		t._b(st, px, 0.0, pz, px + 1.2, 0.14, pz + 1.0, Color(0.6, 0.45, 0.28))                # tahta palet
		var yk: float = 0.14
		for _k in range(1 + rng.randi() % 3):
			var hh2: float = rng.randf_range(0.3, 0.6)
			t._b(st, px + 0.05, yk, pz + 0.05, px + 1.15, yk + hh2, pz + 0.95, [Color(0.9, 0.9, 0.88), Color(0.7, 0.55, 0.35), ikinci][rng.randi() % 3])
			yk += hh2
		t._blk(px, pz, px + 1.2, pz + 1.0)
	t._yazi("AKTÜEL ÜRÜNLER\nSALI & CUMA", Vector3(4.6, 2.5, 8.9), PI, 30, ana)
	t._levha(st, String(t._v.get("n", "MARKET")).to_upper(), -2.2, 2.85, 6.0, 0.45, ana, Color(1, 1, 1), 40)
	t._yazi("Poşet ücretlidir.\nKoliyi açmadan alabilirsiniz.", Vector3(3.8, 1.6, 3.42), PI, 18, Color(0.3, 0.3, 0.32))
	# sepet yığını kapı solunda
	for k2 in range(5):
		t._b(st, -1.9, 0.02 + float(k2) * 0.09, 0.6, -1.3, 0.1 + float(k2) * 0.09, 1.0, ana)
	t._blk(-1.9, 0.6, -1.3, 1.0)
	for lx in [-4.5, -1.0, 2.5, 5.5]:
		for lz in [2.5, 6.0, 8.5]:
			t._lamba(st, gl, float(lx), float(lz), true, Color(0.97, 1.0, 1.0))


func _kur_bakkal(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	t._oda(st, gl, wn, -3.0, 3.0, 5.0, 3.0, Color(0.7, 0.62, 0.5), Color(0.64, 0.56, 0.45), Color(0.9, 0.87, 0.78), Color(0.45, 0.3, 0.18), 0.9, Color(0.92, 0.9, 0.85), 0.4)
	var rng: RandomNumberGenerator = t._rng
	# tezgâh (ahşap, üstü cam vitrin) + kasa + veresiye defteri
	t._b(st, -1.8, 0.0, 2.8, 2.6, 0.95, 3.4, Color(0.45, 0.3, 0.18))
	t._b(gl, -1.7, 0.95, 2.85, 0.2, 1.15, 3.35, Color(0.85, 0.9, 0.85))
	t._b(st, 0.4, 0.95, 2.9, 0.9, 1.15, 3.25, Color(0.2, 0.2, 0.22))
	t._b(st, -1.5, 0.95, 2.95, -0.9, 0.99, 3.3, Color(0.15, 0.3, 0.55))                        # veresiye defteri
	t._blk(-1.8, 2.8, 2.6, 3.4)
	# arka raf
	t._b(st, -2.9, 0.0, 4.6, 2.9, 2.4, 5.0, Color(0.5, 0.36, 0.22))
	for k in range(5):
		var y: float = 0.3 + float(k) * 0.42
		var x: float = -2.8
		while x < 2.7:
			var w: float = rng.randf_range(0.1, 0.22)
			t._b(st, x, y, 4.62, x + w, y + rng.randf_range(0.15, 0.32), 4.85, [Color(0.85, 0.2, 0.2), Color(0.2, 0.45, 0.85), Color(0.95, 0.8, 0.2), Color(0.95, 0.95, 0.95), Color(0.3, 0.6, 0.3)][rng.randi() % 5])
			x += w + 0.03
	t._blk(-2.9, 4.5, 2.9, 5.0)
	# içecek dolabı (sol duvar) + ekmek dolabı (kapı sağı)
	t._b(st, -3.0, 0.0, 0.8, -2.3, 2.0, 2.4, Color(0.85, 0.15, 0.15))
	t._b(gl, -2.32, 0.2, 0.9, -2.3, 1.9, 2.3, Color(0.8, 0.9, 1.0))
	t._blk(-3.0, 0.8, -2.3, 2.4)
	t._b(st, 1.6, 0.0, 0.3, 2.9, 1.2, 0.9, Color(0.75, 0.6, 0.4))
	t._b(gl, 1.65, 1.2, 0.35, 2.85, 1.25, 0.85, Color(0.95, 0.85, 0.6))
	t._yazi("TAZE EKMEK", Vector3(2.25, 1.5, 0.92), PI, 22, Color(0.5, 0.25, 0.1))
	t._blk(1.6, 0.3, 2.9, 0.9)
	t._levha(st, String(t._v.get("n", "BAKKAL")).to_upper(), 0.0, 2.65, 4.0, 0.35, Color(0.2, 0.35, 0.25), Color(0.98, 0.95, 0.85), 32)
	t._yazi("VERESİYE\nAY BAŞINA KADAR", Vector3(-2.2, 2.4, 4.58), PI, 18, Color(0.5, 0.15, 0.1))
	t._lamba(st, gl, 0.0, 2.5, false, Color(1.0, 0.92, 0.8))


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var havuz: Array = ["yaya_teyze_1", "yaya_amca_1", "yaya_teyze_3", "yaya_amca_2", "yaya_genc_1", "yaya_esnaf_1", "yaya_teyze_2", "yaya_genc_3"]
	if _tur == "bakkal":
		t._isci(PS.ad("bakkal", "yaya_amca_3"), 0.4, 4.0, 0.0, "kasa")
		if rng.randf() < 0.7:
			t._isci(String(havuz[rng.randi() % havuz.size()]), 0.3, 2.3, PI, "konus")
		return
	var h: float = Game.hour()
	var izdiham: bool = _aktuel_gunu() and h >= 9.0 and h < 12.0
	t._isci(PS.ad("kasiyer", "yaya_genc_2"), 3.9, 2.4, PI * 0.5, "kasa")
	if izdiham or rng.randf() < 0.5:
		t._isci(PS.ad("kasiyer", "yaya_teyze_2"), 6.2, 2.4, PI * 0.5, "kasa")
	t._isci(PS.ad("reyoncu", "yaya_esnaf_2"), -1.0, 6.2, -PI * 0.5, "tasi")
	var sira: int = (3 + rng.randi() % 3) if izdiham else rng.randi() % 3
	for i in range(sira):
		if t._npc.size() >= EN_COK:
			break
		t._isci(String(havuz[rng.randi() % havuz.size()]), 2.1, 2.0 + float(i) * 0.75, PI, "dur" if i > 0 else "konus")
	var gezen: int = (5 + rng.randi() % 4) if izdiham else 1 + rng.randi() % 3
	for j in range(gezen):
		if t._npc.size() >= EN_COK:
			break
		var x: float = 4.3 if izdiham and j < 5 else [-5.5, -3.1, -0.7, 1.6][rng.randi() % 4]
		var z: float = rng.randf_range(4.6, 8.0) if not (izdiham and j < 5) else 4.6 + float(j) * 0.25
		var yaw: float = PI if izdiham and j < 5 else (PI * 0.5 if rng.randf() < 0.5 else -PI * 0.5)
		t._isci(String(havuz[rng.randi() % havuz.size()]), x, z, yaw, "dur")


func adim(_t, _delta: float, _lp: Vector2) -> void:
	pass


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if _tur == "bakkal":
		if lp.distance_to(KASA_B) < 1.2:
			return {"prompt": "Bakkal", "prompt_sub": "E: su · ayran · kek · gofret · denetim", "prompt_key": "E"}
		if lp.distance_to(DEFTER_B) < 0.9:
			return {"prompt": "Veresiye defteri", "prompt_sub": "E: bak", "prompt_key": "E"}
		return {}
	if lp.distance_to(KASA_M) < 1.2:
		return {"prompt": "Kasa", "prompt_sub": "E: su · ayran · kek · gofret · fiyat etiketi denetimi", "prompt_key": "E"}
	if lp.distance_to(AKTUEL_M) < 1.5:
		return {"prompt": "Aktüel ürünler", "prompt_sub": "E: bak" + (" · kuyruk düzenle" if _aktuel_gunu() else ""), "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var m = t._wd.main
	var kasa: Vector2 = KASA_B if _tur == "bakkal" else KASA_M
	if lp.distance_to(kasa) < 1.2:
		var opts: Array = []
		for u in URUN:
			opts.append({"t": "%s — %d ₺ (envantere)" % [String(u[1]), int(u[2])], "cb": _al.bind(t, String(u[0]), int(u[2]))})
		var dk: String = "market_denetim_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			opts.append({"t": "Denetim: raf etiketi ile kasa fiyatı aynı mı? (zabıta)", "cb": _denetim.bind(t, dk)})
		m.menu.open("%s — Cüzdan: %s ₺" % [String(t._v.get("n", "")), Game.fmt(Game.money)], opts)
		return true
	if _tur == "bakkal" and lp.distance_to(DEFTER_B) < 0.9:
		Game.advance_minutes(2)
		var l: Array = ["Veresiye defterine göz attın: \"Kapıcı Nuri — 3 ekmek, 1 deterjan, 'ay başı'\". Üç ay başı geçmiş.",
			"Defterin son sayfasında senin adın var: \"Zabıta Ahmet — 1 su\". Geçen hafta. Bakkal gülümsedi: \"Acelesi yok.\"",
			"Defter kalın, kalem ipe bağlı. Bakkal: \"Defter bitince yenisini açarım, eskisini saklarım. Mahallenin tarihi bu.\""]
		Game.toast.emit(String(l[t._rng.randi() % l.size()]))
		return true
	if _tur != "bakkal" and lp.distance_to(AKTUEL_M) < 1.5:
		var o2: Array = []
		for a in AKTUEL:
			o2.append({"t": "%s — %s ₺" % [String(a[0]), Game.fmt(int(a[1]))], "cb": _aktuel_al.bind(int(a[1]), String(a[2]))})
		var kk: String = "aktuel_kuyruk_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if _aktuel_gunu() and not Game.flags.has(kk):
			o2.append({"t": "Kuyruğu düzenle (zabıta)", "cb": _kuyruk.bind(kk)})
		m.menu.open("Aktüel ürünler" + (" — bugün aktüel günü!" if _aktuel_gunu() else ""), o2)
		return true
	return false


func _al(t, ad: String, fiyat: int) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺, yetmiyor. Kasiyer: \"Kart da geçer.\" Kartı düşündün, vazgeçtin." % Game.fmt(Game.money))
		return
	var env = t._wd.main.get("envanter")
	if env != null and env.ENABLED and not env.ekle(ad, 1):
		Game.toast.emit("Çantanda %s için yer kalmadı. Önce birini ye ya da ver (I)." % ad)
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.stats_changed.emit()
	Game.toast.emit("%s aldın (%d ₺). Çantana koydun; I ile yiyebilirsin. Kasiyer: \"Poşet?\" — \"Yok, cebime sığar.\"" % [ad, fiyat])


func _aktuel_al(fiyat: int, msg: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺. Aktüel seni bekler, maaş günü gel." % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.stats_changed.emit()
	Game.toast.emit(msg)


func _kuyruk(kk: String) -> void:
	Game.flags[kk] = true
	Game.stat("denetim")
	Game.esnaf += 1
	Game.advance_minutes(10)
	Game.stats_changed.emit()
	Game.toast.emit("Aktüel kuyruğunu düzene soktun: önce sıradakiler, çadır tek kişiye bir. İki teyze barıştı, biri sana kamp sandalyesi gösterdi: \"Sen de al evladım.\" (Esnaf +1)")


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(10)
	var r: float = t._rng.randf()
	if r < 0.5:
		Game.toast.emit("Raf etiketleri ile kasa fiyatları tuttu, son kullanma tarihleri de yerinde. Müdür rahatladı: \"Bir çay?\"")
	elif r < 0.8:
		Game.stat("uyari")
		Game.toast.emit("Rafta 34,90 yazan süt kasada 36,50 geçiyor. Etiket hemen değiştirildi, fark müşterilere iade edilecek. Sözlü uyarı.")
	else:
		Game.stat("ceza")
		Game.toast.emit("Üç üründe etiket fiyatı ile kasa fiyatı farklı, biri de tarihi geçmiş yoğurt. Fiyat etiketi tutanağı tuttun; idari para cezası.")


func laf() -> Array:
	return LAF_B if _tur == "bakkal" else LAF_M


func sohbet() -> Array:
	return SOHBET_B if _tur == "bakkal" else SOHBET_M


func giris(ad: String) -> String:
	if _tur == "bakkal":
		return "%s'na girdin. Kapının zili çınladı; ekmek, deterjan ve biraz da naftalin kokusu." % ad
	if _aktuel_gunu() and Game.hour() >= 9.0 and Game.hour() < 12.0:
		return "%s: bugün aktüel günü! Paletin başında kalabalık, kasada kuyruk kapıya kadar." % ad
	return "%s'ne girdin. Floresan ışık, koliler, kasada \"Poşet ister misiniz?\" sesi." % ad


func cikis() -> String:
	return "Dışarı çıktın; kapıdaki sensör arkandan bir kez daha \"bip\" dedi, bir şey çalmadın ama yine de cebine baktın."


func kapali(_t, _v: Dictionary) -> bool:
	return false


func kapali_hud(_v: Dictionary) -> String:
	return ""


func dis(_t, _st: SurfaceTool, _gl: SurfaceTool, _v: Dictionary, _a: Vector2, _f: Vector2, _r: Vector2) -> Array:
	return []

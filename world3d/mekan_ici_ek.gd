extends RefCounted
# v372 E7a-1: Yeni girilebilir yeme-içme türleri (mekan_ici3d.gd'nin şablonlarıyla aynı kabuk, masa, garson):
#  * kafe (Starkahve, Kafe, Kafein, Çatı Kafe, Pastane, Boza Evi): 10 × 7 m, 3.4 m tavan. Arka solda L bar tezgâhı
#    (taş tezgâh, iki gruplu espresso makinesi, değirmen, bardak rafı), yanında ışıklı pasta vitrini, tebeşir menü
#    panosu; vitrin önünde sokağa bakan bar (taburelerde laptopçu), ortada 2'lik masalar, sağda 6 kişilik ortak masa,
#    arka sağda koltuk köşesi. Ahşap döşeme, sarkıt sıcak lambalar, saksı bitkileri. Barista + masaları toplayan garson.
#  * meyhane (Meyhane, Restoran, Balık/Balıkçı): 14 × 9 m. Beyaz örtülü masalar (rakı bardağı + sürahi + meze),
#    girişte ışıklı meze dolabı; adında "Balık" geçiyorsa buz tezgâhında balıklar ve duvarda ağ, değilse arka sağda
#    fasıl köşesi (sandalye + saz/darbuka). Çerçeveli eski İstanbul fotoğrafları, loş sıcak ışık. Garson masa arası.
#  * Ayrıca kumpir / fast food / ekmek arası → börekçi şablonu (ayakta tezgâh), boza evi → kafe.
# Ölçüler gerçek: masa 75 cm, tezgâh 105 cm, bar sandalyesi 75 cm, kapı 1.6 m.
# KAPATMA: ENABLED = false → bu mekânlara eskisi gibi girilmez (kapıda menü).

const ENABLED: bool = true
const CT = preload("res://world3d/cati_manzara.gd")   # v378 çatı kafe
const NG = preload("res://world3d/mekan_ici_nargile.gd")   # v376 nargile salonu
const TIP: Array = [
	["kafe", ["Starkahve", "Kafe", "Kafein", "Pastane", "Boza"]],
	["meyhane", ["Meyhane", "Restoran", "Balıkçı", "Balık Lokanta", "Balıkçısı"]],
	["borekci", ["Kumpir", "Fast Food", "Ekmek Arası"]]]
const SAAT: Dictionary = {"kafe": [8.0, 24.0], "meyhane": [12.0, 26.0], "nargile": [11.0, 26.0]}
const GIRIS: Dictionary = {
	"kafe": "%s'ye girdin. Değirmenin vızıltısı, süt köpüğünün tıslaması; köşedeki üç kişi aynı anda laptopuna eğilmiş.",
	"meyhane": "%s'ye girdin. Beyaz örtüler, buğulu sürahiler; meze dolabının önünde biri \"hepsinden birer tane\" diyor.",
	"nargile": "%s'na girdin. Elma kokulu ince bir duman, fokur fokur sesler; közcü maşasıyla sehpadan sehpaya koşuyor, ekranda maç."}
const ALT: Dictionary = {"kafe": "E: kahve söyle · tatlı · laptopla çalış · denetim", "meyhane": "E: meze · balık · fasıl · denetim", "nargile": "E: nargile · çay + tavla · maç · denetim"}
const LAF: Dictionary = {
	"kafe": ["Bir yulaf sütlü latte, şurupsuz, köpüksüz, sıcak değil ılık.", "Şifre neydi? Şifre \"kahve1234\" mü?",
		"Abi bu prizi ben tuttum, şarjım yüzde üç.", "Türk kahvesi var mı? Var. Oh be.", "Bu masa üç saattir tek filtre kahveyle duruyor."],
	"meyhane": ["Ustam bir haydari, bir de deniz börülcesi.", "Fasıl başlasın, ilk şarkı benden!", "Balık taze mi? Sabah denizdeydi abi, sen de daha uyanmamıştın.",
		"Hesabı ayrı mı yapalım? Ayrı yapalım ama ben ödeyeyim.", "Şerefe! Zabıta beye de bir şalgam!"],
	"nargile": ["Köz abi! Köz! Bu söndü!", "Ofsayt değil o, ben buradan gördüm.", "Bir naneli daha, bu sefer hafif olsun.",
		"Hortumu bana ver, sen konuşurken iki saat geçti.", "Közcü kardeş, sen olmasan bu salon donar."]}
const SOHBET: Dictionary = {
	"kafe": ["\"Zabıta bey, ben burada startup kuruyorum. Ne startup'ı? Henüz bilmiyoruz ama ofisimiz burası.\"",
		"\"Üç senedir bu kafede tez yazıyorum. Garsonlar artık hocamdan daha çok soruyor.\"",
		"\"Kahvenin fiyatı yemekle aynı olmuş ama manzarası bedava, öyle düşünüyorum.\""],
	"meyhane": ["\"Bu masada otuz yıldır her perşembe aynı dört kişi oturuyor. Biri gelmezse ona da meze söylüyoruz.\"",
		"\"Zabıta bey, siz görevdesiniz biliyorum; şu acılı ezmeyi tadın bari, devlete yük olmaz.\"",
		"\"Fasıl heyeti \"Kâtibim\"i çalınca bütün masalar susar, sonra herkes başka nakarat söyler.\""],
	"nargile": ["\"Zabıta bey, ben buraya ders çalışmaya geliyorum. Kitap çantada, çanta evde.\"",
		"\"Közcülük meslek abi, közü ne zaman değiştireceğini dumanın renginden anlarsın.\"",
		"\"Maçı evde izlesem yalnız bağırıyorum, burada kırk kişi bağırıyoruz; daha sosyal.\""]}
const TEMIZ: Dictionary = {
	"kafe": "Fiyat listesi kasanın yanında, son kullanma tarihleri etikette. Barista sütün sıcaklığını bile termometreyle gösterdi.",
	"meyhane": "Meze dolabı 3 derece, balıkların gözü parlak, fiyatlar menüde KDV dahil. Garson: \"Müfettişe de böyle demiştik.\"",
	"nargile": "Havalandırma çalışıyor, ağızlıklar tek kullanımlık ve paketinde, tütünlerin bandrolü tamam. Közcü yangın tüpünü bile gösterdi."}
const UYARI: Dictionary = {
	"kafe": "Menüde \"fiyat için barista'ya sorunuz\" yazıyor. Barista da bilmiyor. Fiyat listesi asılana kadar sözlü uyarı.",
	"meyhane": "Masaya sorulmadan \"servis ücreti\" eklenmiş. Hesaptan çıkarttırdın, garson gülümsemeyi unuttu. Tutanak yazdın.",
	"nargile": "Havalandırma fanı \"gürültü yapıyor\" diye kapatılmış, salon sis bulutu. Fanı açtırdın, ağızlık kutusunu masaya koydurdun. Tutanak yazdın."}


static func tip_of(n: String) -> String:
	if not ENABLED or n.contains("Ekmek Teknesi") or n.contains("Balık-Ekmek"):
		return ""
	if NG.tip_of(n) != "":
		return "nargile"
	for e in TIP:
		for k in (e[1] as Array):
			if n.contains(String(k)):
				return String(e[0])
	return ""


static func yogun(t: String, h: float) -> float:
	if t == "kafe":
		return 1.0 if (h >= 10.0 and h < 13.0) or (h >= 15.0 and h < 19.0) else 0.45
	if t == "meyhane":
		return 1.0 if h >= 19.5 or h < 1.0 else 0.3
	if t == "nargile":
		return 1.0 if h >= 20.0 or h < 1.5 else 0.4
	return -1.0


static func adlar(t: String) -> Array:
	if t == "kafe":
		return ["yaya_genc_1", "ogrenci", "yaya_asosyal_1", "yaya_genc_3", "yaya_turist_1", "yaya_teyze_2", "yaya_asosyal_2"]
	if t == "meyhane":
		return ["yaya_amca_1", "yaya_hoduk_1", "yaya_esnaf_2", "yaya_teyze_1", "yaya_amca_3", "yaya_genc_2", "yaya_turist_1"]
	if t == "nargile":
		return ["yaya_genc_1", "yaya_genc_2", "yaya_genc_3", "ogrenci", "yaya_amca_1", "yaya_hoduk_1", "yaya_turist_1"]
	return []


static func menu(mk, m, opts: Array) -> void:
	var n: String = String(mk._v.get("n", ""))
	if mk.tip == "nargile":
		NG.menu(mk, m, opts)
	elif mk.tip == "kafe":
		opts.append({"t": "Filtre kahve + cheesecake — %d ₺ (enerji +20)" % mk._fiyat(230), "cb": m._buy.bind("Kahve meyveli notalıymış, barista söyledi. Sen cheesecake'e odaklandın", mk._fiyat(230), 20, 15)})
		opts.append({"t": "Türk kahvesi + lokum — %d ₺ (enerji +10)" % mk._fiyat(110), "cb": m._buy.bind("Köpüğü tam. Fincanı kapatmadın, barista yine de \"falına bakayım mı\" diye sordu", mk._fiyat(110), 10, 10)})
		if n.contains("Boza"):
			opts.append({"t": "Tarçınlı boza + leblebi — %d ₺ (enerji +18)" % mk._fiyat(90), "cb": m._buy.bind("Boza kalın, ekşi-tatlı. Leblebiyi üstüne serptin, kış birden güzelleşti", mk._fiyat(90), 18, 15)})
		opts.append({"t": "Köşedeki prize yakın masada rapor yaz (45 dk)", "cb": m._buy.bind("Devriye raporunu yazdın. Yan masadaki çocuk \"zabıta da mı uzaktan çalışıyor\" diye fısıldadı", 0, 0, 45)})
	elif mk.tip == "meyhane":
		opts.append({"t": "Meze tabağı (haydari, acılı ezme, şakşuka) — %d ₺ (enerji +30)" % mk._fiyat(260), "cb": m._buy.bind("Mezeler geldi, ekmek sepeti iki kez tazelendi. Görevde olduğun için yanına şalgam istedin", mk._fiyat(260), 30, 30)})
		opts.append({"t": "Günün balığı ızgara (çupra) + roka — %d ₺ (enerji +50)" % mk._fiyat(480), "cb": m._buy.bind("Çupra tam pişmiş, kılçığı garson ayıkladı. Limonu sıkarken kendini tatilde sandın", mk._fiyat(480), 50, 40)})
		if not n.contains("Balık"):
			opts.append({"t": "Fasıl heyetine bir şarkı iste (20 dk, 100 ₺ bahşiş)", "cb": m._buy.bind("\"Üsküdar'a gider iken\" başladı, bütün masa nakarata girdi. Sen de mırıldandın, kimse duymadı sandın", 100, 5, 20)})


static func kur(mk, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	mk._cati = CT.cati_mi(String(mk._v.get("n", "")))    # v378: _oda'dan önce
	if mk.tip == "nargile":
		NG.kur(mk, st, gl, wn)
	elif mk.tip == "kafe":
		_kafe(mk, st, gl, wn)
	else:
		_meyhane(mk, st, gl, wn)


static func _bitki(mk, st: SurfaceTool, x: float, z: float, h: float) -> void:
	mk._b(st, x - 0.2, 0.0, z - 0.2, x + 0.2, 0.4, z + 0.2, Color(0.75, 0.42, 0.28))
	mk._b(st, x - 0.32, 0.4, z - 0.32, x + 0.32, 0.4 + h, z + 0.32, Color(0.22, 0.42, 0.2))
	mk._b(st, x - 0.22, 0.4 + h, z - 0.22, x + 0.22, 0.6 + h, z + 0.22, Color(0.28, 0.5, 0.24))
	mk._blk(x - 0.3, z - 0.3, x + 0.3, z + 0.3)


static func _kafe(mk, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var ahsap: Color = Color(0.36, 0.24, 0.15)
	mk._oda(st, gl, wn, -5.0, 5.0, 7.0, 3.4, Color(0.55, 0.38, 0.24), Color(0.5, 0.34, 0.21), Color(0.93, 0.91, 0.86), ahsap, 1.0, Color(0.2, 0.2, 0.21), 0.4)
	# açık tavan: kanal ve kablo tavası
	mk._b(st, -5.0, 3.05, 3.3, 5.0, 3.35, 3.7, Color(0.6, 0.62, 0.64))
	# arka duvarda tuğla kaplama şeridi (lambri üstü)
	for k in range(10):
		var by: float = 1.0 + float(k) * 0.24
		var off: float = 0.0 if k % 2 == 0 else 0.12
		for j in range(42):
			var bx: float = -5.0 + off + float(j) * 0.24
			if bx > 4.9:
				break
			mk._b(st, bx, by, 6.96, minf(5.0, bx + 0.22), by + 0.21, 6.98, Color(0.62, 0.36, 0.27).darkened(float((j * 7 + k * 3) % 5) * 0.03))
	# L bar tezgâhı (sol arka)
	var tas: Color = Color(0.86, 0.86, 0.84)
	mk._b(st, -4.9, 0.0, 4.6, -0.6, 1.0, 5.25, ahsap)
	mk._b(st, -4.95, 1.0, 4.55, -0.55, 1.05, 5.3, tas)
	mk._b(st, -1.25, 0.0, 3.2, -0.6, 1.0, 4.6, ahsap)
	mk._b(st, -1.3, 1.0, 3.15, -0.55, 1.05, 4.6, tas)
	mk._blk(-5.0, 3.15, -0.55, 7.0)
	var inox: Color = Color(0.78, 0.8, 0.82)
	mk._b(st, -4.3, 1.05, 4.7, -3.6, 1.45, 5.15, inox)                   # espresso makinesi
	mk._b(st, -4.25, 1.45, 4.75, -3.65, 1.5, 5.1, Color(0.7, 0.15, 0.12))
	mk._b(st, -4.15, 1.12, 4.62, -4.05, 1.22, 4.7, Color(0.1, 0.1, 0.1))  # grup başlıkları
	mk._b(st, -3.85, 1.12, 4.62, -3.75, 1.22, 4.7, Color(0.1, 0.1, 0.1))
	mk._b(st, -3.4, 1.05, 4.8, -3.15, 1.5, 5.05, Color(0.15, 0.15, 0.16))   # değirmen
	mk._b(st, -3.36, 1.5, 4.84, -3.19, 1.62, 5.01, Color(0.55, 0.4, 0.25))
	for k2 in range(6):
		mk._b(st, -2.8 + float(k2) * 0.14, 1.05, 4.85, -2.72 + float(k2) * 0.14, 1.14, 4.93, Color(0.95, 0.95, 0.93))   # fincanlar
	mk._b(st, -4.9, 1.7, 6.75, -1.0, 1.74, 6.98, ahsap)                     # raf
	for k3 in range(12):
		var rx: float = -4.7 + float(k3) * 0.3
		mk._b(st, rx, 1.74, 6.8, rx + 0.12, 1.86, 6.92, Color(0.95, 0.95, 0.93) if k3 % 3 != 0 else Color(0.35, 0.22, 0.14))
	# pasta vitrini (ışıklı cam dolap)
	mk._b(st, -1.25, 0.0, 2.0, -0.6, 0.85, 3.15, ahsap)
	mk._b(gl, -1.22, 0.85, 2.05, -0.63, 1.3, 3.1, Color(1.0, 0.95, 0.85))
	var pasta: Array = [Color(0.95, 0.85, 0.7), Color(0.4, 0.22, 0.12), Color(0.9, 0.4, 0.45), Color(0.98, 0.95, 0.88), Color(0.85, 0.65, 0.3)]
	for k4 in range(5):
		mk._b(st, -1.05, 0.9, 2.15 + float(k4) * 0.19, -0.8, 1.02, 2.3 + float(k4) * 0.19, pasta[k4])
	mk._blk(-1.3, 2.0, -0.55, 3.15)
	mk._tezgah = Vector2(-0.1, 3.9)
	mk._tezgah_ad = "Bar (kahve, tatlı)"
	mk._isci("yaya_genc_3", -2.6, 5.9, 0.0, "dur")
	# tebeşir menü panosu
	mk._b(st, -4.6, 2.05, 6.93, -1.6, 3.0, 6.97, Color(0.12, 0.13, 0.12))
	mk._yazi("ESPRESSO 95\nFİLTRE 120\nLATTE 140\nTÜRK KAHVESİ 90\nCHEESECAKE 150", Vector3(-3.1, 2.52, 6.92), PI, 30, Color(0.95, 0.95, 0.9))
	# vitrin barı (sokağa bakan, taburelerde laptopçu)
	var bc: Color = Color(0.3, 0.2, 0.13)
	for sx in [-1.0, 1.0]:
		var x0: float = 1.0 if sx > 0.0 else -4.8
		var x1: float = 4.8 if sx > 0.0 else -1.0
		mk._b(st, x0, 1.0, 0.25, x1, 1.05, 0.65, bc)
		mk._b(st, x0, 0.0, 0.25, x0 + 0.06, 1.0, 0.35, Color(0.15, 0.15, 0.15))
		mk._b(st, x1 - 0.06, 0.0, 0.25, x1, 1.0, 0.35, Color(0.15, 0.15, 0.15))
		mk._blk(x0, 0.2, x1, 0.65)
		var n: int = int((x1 - x0) / 0.9)
		for k5 in range(n):
			var tx: float = x0 + 0.45 + float(k5) * 0.9
			mk._b(st, tx - 0.17, 0.72, 0.85, tx + 0.17, 0.77, 1.19, Color(0.2, 0.2, 0.2))   # bar taburesi
			mk._b(st, tx - 0.02, 0.0, 1.0, tx + 0.02, 0.72, 1.04, Color(0.4, 0.4, 0.42))
			mk._blk(tx - 0.18, 0.84, tx + 0.18, 1.2)
			mk._seats.append({"p": Vector3(tx, 0.8, 1.0), "yaw": 0.0, "oyun": "", "m": Vector2(tx, 0.45)})
			if k5 % 2 == 0:
				mk._b(st, tx - 0.16, 1.05, 0.35, tx + 0.16, 1.07, 0.57, Color(0.25, 0.26, 0.28))   # laptop
				mk._b(gl, tx - 0.15, 1.07, 0.33, tx + 0.15, 1.27, 0.35, Color(0.75, 0.82, 0.95))
	# 2'lik masalar
	var mc: Color = Color(0.82, 0.8, 0.76)
	var sc: Color = Color(0.25, 0.22, 0.2)
	mk._masa(st, 0.6, 2.6, 0.7, 0.7, mc, "we", "", false, sc, false)
	mk._masa(st, 2.6, 2.6, 0.7, 0.7, mc, "we", "", false, sc, false)
	mk._masa(st, 0.6, 4.6, 0.7, 0.7, mc, "ns", "", false, sc, false)
	# ortak masa (6 kişilik, sağ duvar boyunca)
	mk._masa(st, 4.2, 3.6, 0.9, 2.4, ahsap.lightened(0.15), "w", "", true, Color(0.35, 0.3, 0.26), false)
	# koltuk köşesi (arka sağ)
	var kol: Color = Color(0.35, 0.45, 0.4)
	mk._b(st, 1.6, 0.0, 6.2, 4.9, 0.45, 6.9, kol)
	mk._b(st, 1.6, 0.45, 6.75, 4.9, 1.0, 6.95, kol.darkened(0.1))
	mk._b(st, 2.4, 0.0, 5.2, 3.9, 0.42, 5.7, Color(0.4, 0.3, 0.2))           # sehpa
	mk._blk(1.6, 5.2, 4.9, 7.0)
	for k6 in range(3):
		var kx: float = 2.1 + float(k6) * 1.1
		mk._seats.append({"p": Vector3(kx, 0.5, 6.45), "yaw": 0.0, "oyun": "", "m": Vector2(kx, 5.45)})
	for c in mk._seats:
		var mp: Vector2 = c["m"]
		if mp.y > 1.5 and mp.y < 5.0 and mk._rng.randf() < 0.6:
			mk._b(st, mp.x - 0.05, 0.75, mp.y - 0.05, mp.x + 0.05, 0.85, mp.y + 0.05, Color(0.95, 0.95, 0.93))   # kahve bardağı
	_bitki(mk, st, 4.5, 1.6, 1.1)
	_bitki(mk, st, -0.2, 6.5, 0.8)
	mk._levha(st, String(mk._v.get("n", "KAFE")).to_upper(), 3.2, 2.7, 3.0, 0.38, Color(0.12, 0.3, 0.25), Color(0.95, 0.92, 0.82), 40)
	for lx in [-3.2, -1.6, 0.8, 2.6, 4.2]:
		for lz in [2.6, 5.4]:
			if float(lx) < -1.0 and float(lz) < 3.0:
				continue
			mk._lamba(st, gl, float(lx), float(lz), false, Color(1.0, 0.82, 0.55))
	mk._garson_kur("yaya_genc_1", [Vector2(-0.1, 3.9), Vector2(1.6, 3.6), Vector2(3.4, 2.4), Vector2(2.4, 1.6), Vector2(1.4, 5.0), Vector2(-0.1, 3.0)])


static func _meyhane(mk, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var balik: bool = String(mk._v.get("n", "")).contains("Balık")
	var ahsap: Color = Color(0.38, 0.22, 0.13)
	mk._oda(st, gl, wn, -7.0, 7.0, 9.0, 3.3, Color(0.7, 0.55, 0.42), Color(0.64, 0.5, 0.38), Color(0.94, 0.9, 0.8), ahsap, 1.2, Color(0.88, 0.85, 0.78))
	for k in range(7):
		var kz: float = 0.9 + float(k) * 1.25
		mk._b(st, -7.0, 3.05, kz - 0.1, 7.0, 3.3, kz + 0.1, Color(0.42, 0.26, 0.15))   # ahşap kirişler
	# meze dolabı (girişin sağında, ışıklı)
	mk._b(st, 3.6, 0.0, 0.6, 6.9, 0.85, 1.6, Color(0.82, 0.83, 0.85))
	mk._b(gl, 3.65, 0.85, 0.65, 6.85, 1.35, 1.55, Color(0.9, 0.97, 1.0))
	var meze: Array = [Color(0.95, 0.93, 0.85), Color(0.8, 0.2, 0.12), Color(0.45, 0.55, 0.2), Color(0.7, 0.4, 0.5), Color(0.95, 0.75, 0.3), Color(0.35, 0.45, 0.15)]
	for k2 in range(14):
		var mx: float = 3.75 + float(k2 % 7) * 0.44
		var mz: float = 0.75 + floorf(float(k2) / 7.0) * 0.4
		mk._b(st, mx, 0.86, mz, mx + 0.32, 0.93, mz + 0.3, Color(0.96, 0.96, 0.95))
		mk._b(st, mx + 0.04, 0.93, mz + 0.04, mx + 0.28, 0.96, mz + 0.26, meze[k2 % meze.size()])
	mk._b(st, 3.6, 1.35, 0.6, 6.9, 1.4, 1.6, Color(0.82, 0.83, 0.85))
	mk._blk(3.6, 0.6, 6.9, 1.6)
	mk._tezgah = Vector2(5.2, 2.1)
	mk._tezgah_ad = "Meze dolabı (meze, balık)"
	mk._isci("yaya_esnaf_1", 5.6, 0.3, PI, "dur")
	if balik:
		# buz tezgâhında balıklar + duvarda ağ
		mk._b(st, -6.9, 0.0, 0.8, -4.6, 0.9, 1.8, Color(0.75, 0.77, 0.8))
		mk._b(st, -6.85, 0.9, 0.85, -4.65, 0.97, 1.75, Color(0.93, 0.96, 0.98))
		for k3 in range(8):
			var fx: float = -6.7 + float(k3 % 4) * 0.52
			var fz: float = 0.95 + floorf(float(k3) / 4.0) * 0.4
			mk._b(st, fx, 0.97, fz, fx + 0.42, 1.04, fz + 0.14, Color(0.62, 0.68, 0.72) if k3 % 3 != 0 else Color(0.85, 0.45, 0.35))
		mk._blk(-7.0, 0.8, -4.6, 1.8)
		for k4 in range(9):
			mk._b(st, -6.0 + float(k4) * 0.25, 1.6, 8.97, -5.98 + float(k4) * 0.25, 2.9, 8.99, Color(0.6, 0.5, 0.3))
			mk._b(st, -6.0, 1.6 + float(k4) * 0.15, 8.97, -4.0, 1.61 + float(k4) * 0.15, 8.99, Color(0.6, 0.5, 0.3))
		mk._b(st, -5.2, 2.2, 8.95, -4.6, 2.5, 8.98, Color(0.85, 0.75, 0.3))   # cam şamandıra
	else:
		# fasıl köşesi (arka sağ): üç sandalye, saz ve darbuka
		for k5 in range(3):
			var fx2: float = 3.8 + float(k5) * 1.0
			mk._sandalye(st, fx2, 8.2, 0.0, false, ahsap)
			mk._blk(fx2 - 0.25, 7.9, fx2 + 0.25, 8.5)
		mk._b(st, 3.7, 0.5, 7.8, 3.9, 0.9, 8.4, Color(0.55, 0.32, 0.15))       # saz
		mk._b(st, 5.75, 0.45, 7.85, 6.05, 0.75, 8.15, Color(0.75, 0.6, 0.35))  # darbuka
		mk._isci("yaya_amca_2", 4.8, 8.0, 0.0, "dur")
	# beyaz örtülü masalar
	var ortu: Color = Color(0.96, 0.96, 0.94)
	var sc: Color = Color(0.45, 0.28, 0.16)
	for row in [3.0, 5.2, 7.2]:
		for mx2 in [-4.8, -1.6, 1.6]:
			if float(row) > 7.0 and float(mx2) > 1.0 and not balik:
				continue
			mk._masa(st, float(mx2), float(row), 1.2, 0.8, ortu, "nswe" if float(mx2) > -4.0 else "nse", "", false, sc, false)
	mk._masa(st, 5.2, 4.4, 1.2, 0.8, ortu, "nsw", "", false, sc, false)
	for s in mk._seats:
		var mp: Vector2 = s["m"]
		var sp: Vector3 = s["p"]
		var to: Vector2 = (mp - Vector2(sp.x, sp.z)).normalized() * 0.32
		var gp: Vector2 = Vector2(sp.x, sp.z) + to
		mk._b(st, gp.x - 0.025, 0.75, gp.y - 0.025, gp.x + 0.025, 0.9, gp.y + 0.025, Color(0.9, 0.92, 0.93))   # ince uzun bardak
	var masalar: Dictionary = {}
	for s2 in mk._seats:
		masalar[s2["m"]] = true
	for mp2 in masalar:
		var q: Vector2 = mp2
		mk._b(st, q.x - 0.06, 0.75, q.y - 0.06, q.x + 0.06, 0.98, q.y + 0.06, Color(0.85, 0.92, 0.95))   # su sürahisi
		mk._b(st, q.x + 0.15, 0.75, q.y - 0.12, q.x + 0.4, 0.78, q.y + 0.08, Color(0.8, 0.25, 0.12))      # meze tabağı
		mk._b(st, q.x - 0.4, 0.75, q.y - 0.1, q.x - 0.18, 0.78, q.y + 0.1, Color(0.92, 0.9, 0.8))
	# çerçeveli eski fotoğraflar
	for k6 in range(5):
		var px: float = -6.0 + float(k6) * 1.6
		if balik and px < -3.8:
			continue
		mk._b(st, px, 1.7, 8.96, px + 0.9, 2.4, 8.99, Color(0.3, 0.2, 0.12))
		mk._b(st, px + 0.07, 1.77, 8.95, px + 0.83, 2.33, 8.96, Color(0.72, 0.68, 0.6).darkened(float(k6) * 0.05))
	mk._levha(st, String(mk._v.get("n", "MEYHANE")).to_upper(), 0.0, 2.75, 3.6, 0.4, Color(0.45, 0.1, 0.1), Color(0.98, 0.92, 0.75), 40)
	mk._yazi("MEZE 70 ₺\nÇUPRA 380 ₺\nLEVREK 400 ₺\nŞALGAM 40 ₺", Vector3(-6.94, 2.0, 4.5), PI * 0.5, 32, Color(0.15, 0.12, 0.1))
	mk._b(st, -6.99, 1.5, 3.8, -6.96, 2.5, 5.2, Color(0.98, 0.97, 0.92))
	for lx in [-4.8, -1.6, 1.6, 4.8]:
		for lz in [3.0, 6.2]:
			mk._lamba(st, gl, float(lx), float(lz), false, Color(1.0, 0.78, 0.5))
	mk._garson_kur("yaya_genc_2", [Vector2(5.2, 2.1), Vector2(3.2, 4.1), Vector2(0.0, 4.1), Vector2(-3.2, 4.1), Vector2(-3.2, 6.2), Vector2(0.0, 6.2), Vector2(3.2, 2.1)])

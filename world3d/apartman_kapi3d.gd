extends Node3D
# v237 D-KAT2 (c) + D6b (kapıcı ekmeği) + D8b (apartman kapısı): Apartman girişleri yaşıyor.
#  * Kayıt: buildings3d bir apartman girişini çizerken (facade_life3d giriş bloğu) kapı merkezini KAPILAR'a yazar
#    (karo → [kapı önü m, kenar, kat sayısı, taban y, bölge]). Başka sistemler (postacı, kurye, kapıcı) de bu kaydı okuyabilir:
#    `AK.yakin_kapi(p_m, r_m)`.
#  * Kapıda saat ve gün karmasıyla eşya: sabah 06.30-10.00 kapı koluna asılı ekmek poşetleri (kapıcı dağıttı),
#    gündüz kapı önünde bırakılmış kargo kutusu (Trendoş bandı), camda apartman yönetiminin ilanı ("KAPIYI SERT KAPATMAYINIZ!!",
#    "ASANSÖR ARIZALIDIR (3. gün)"...).
#  * Sabah 07.00-09.30 oyuncuya en yakın girişte kapıcı Remzi Efendi elinde ekmek poşetleriyle kapının önünde.
#  * E (kapının önünde): zile bas (rastgele daire; gündüz/gece ayrı tepkiler, bazen kapı sorgusuz açılır), kapıcının ziline bas
#    (apartman dedikodusu), ilanı oku, kargo kutusunu kapıcıya teslim et (günde bir, Vicdan +1).
#  * Dükkân kapısının 4 m yakınındaki girişler atlanır (mekân E'si önceliklidir).
# KAPATMA: ENABLED = false → kayıt tutulmaz, kapı eşyası ve kapıcı çıkmaz, zil etkileşimi yok.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const R_KUR: float = 55.0
const EKMEK_BAS: float = 7.0                  # v348: kapı kolundaki ekmek bu saatten itibaren; 06.00-07.00 arası kapici_tur3d asar (eskisi 6.5)
const YENILE_M: float = 25.0
const DIS: Array = [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]    # kenar s → dışa doğru (x, z)
const BOY: Array = [Vector2(0, 1), Vector2(0, 1), Vector2(1, 0), Vector2(1, 0)]      # kenar s → cephe boyunca

static var KAPILAR: Dictionary = {}          # Vector2i karo → [Vector2 kapı merkezi (m, duvarda), s, n kat, taban y, bölge]

const ILAN: Array = [
	["KAPIYI SERT\nKAPATMAYINIZ!!\n— Yönetim", "Altına başka bir kalemle: \"Yavaş kapatınca da kapanmıyor, ne yapalım?\" Altına üçüncü bir kalemle: \"Menteşeyi yağlayın.\" Tartışma üç aydır kâğıt üstünde sürüyor."],
	["AİDATLAR AYIN\n5'İNE KADAR\n— Yönetim", "Kâğıdın köşesine kurşun kalemle: \"Asansör çalışırsa.\" Yönetici bu notu kimin yazdığını biliyor; herkes biliyor."],
	["ASANSÖR\nARIZALIDIR\n(3. gün)", "\"3\" silinip \"11\" yazılmış, o da silinip \"?\" yapılmış. Beşinci kattaki amca merdivende mola yerine sandalye koymuş."],
	["KOMBİ BAKIMI\nÇARŞAMBA 10.00\nEVDE OLUNUZ", "\"10.00 ile 17.00 arası\" diye düzeltilmiş. Bütün apartman Çarşamba izin alacak."],
	["MERDİVEN\nTEMİZLİĞİ\nPERŞEMBE", "Altında: \"Perşembe ıslak zemine basmayınız. Basan Cuma yine temizler.\""],
	["KAYIP KEDİ\nTEKİR, ADI\nBOŞVER", "Kedinin adı gerçekten \"Boşver\". Sahibi her seslendiğinde mahallede birileri \"boşver\" diye cevap veriyor; kedi hiç gelmiyor."],
	["BİSİKLETİ\nGİRİŞE\nBAĞLAMAYINIZ", "İlanın tam altına bir bisiklet bağlı. Kilidin üstünde post-it: \"Bir dakikalığına.\" Post-it sararmış."],
	["ÇÖPLERİ\n20.00'DEN SONRA\nÇIKARINIZ", "Kapının yanında saat 11'den beri bekleyen bir poşet var. Poşet ilanı okumuş, umursamamış."],
	["SU SAYACI\nOKUNACAK\nKAPI AÇIK KALSIN", "Kapı açık kalmış, sayaç okunmamış, yerine iki kurye bir de bozacı girmiş."],
]

const ZIL_GUN: Array = [
	"Diiit... Hoparlörden cızırtı: \"Kim o?\" — \"Zabıta.\" — \"Biz bir şey sipariş etmedik!\" Cızırt. Kapandı.",
	"Kimse \"kim o\" demeden kapı vızıldayarak açıldı. Apartmanın güvenlik politikası: zile basan herkes misafirdir.",
	"\"Ekmekçi mi?\" — \"Hayır, zabıta.\" — \"Ekmek getirseydin açacaktım.\" Haklı bir pazarlık pozisyonu.",
	"Bir çocuk sesi: \"Annem evde yok, kimseye açma dedi. Sen kimsin?\" — \"Zabıta.\" — \"Zabıtaya da açma dedi mi bilmiyorum, sorayım.\" Uzaktan telefon çalıyor.",
	"\"Kargo mu? Kapıcıya bırak!\" Bodrumdan Remzi Efendi: \"Ben bırakılacak yer değilim!\"",
	"Yaşlı bir ses: \"Ayşe, sen misin? Anahtarını yine mi unuttun?\" Ayşe değilsin. Teyze yine de kapıyı açtı: \"Gel bir çay iç, Ayşe nasılsa gelir.\"",
	"\"Yanlış zil oğlum. Kemal Beylerin zili bozuk, herkes bizimkini çalıyor. Kemal Bey'e söyle, zili yaptırsın.\" Kemal Bey'i tanımıyorsun; artık bir görevin var.",
	"Zil çaldı, cevap yok. Üçüncü katta perde aralandı, kapandı. Apartman seni gördü; apartman seni tarttı.",
	"\"Aidat için mi geldiniz? Yöneticiye söyleyin, bu ay asansör çalışmadı, ödemiyorum!\" Yönetici değilsin; yine de not aldın.",
	"Görüntülü interkomda yalnız alnın görünüyor. İçeriden: \"Kim bu? Eğil biraz. Hah. Yok, tanımıyorum.\"",
	"\"Anketse istemiyoruz, kurban derisiyse verdik, seçimse karar verdik, zabıtaysa... bir dakika, zabıta ne istiyor?\"",
	"\"Temizlikçi kadın mı geldi? Perşembe gelecekti!\" Bugün Perşembe değil. Panik sesleri, süpürge sesi, sonra sessizlik.",
]

const ZIL_GECE: Array = [
	"\"Saat kaç biliyor musun!\" Üst kattan pencere açıldı, bir terlik uçtu. Sana değil, kediye. Kedi alışık.",
	"Üç kat yukarıdan: \"Kim çalıyor bu saatte? Zabıta mı? Gece de mi denetim var? Ben de mi denetleniyorum?\"",
	"Zil çaldı; apartmanın bütün ışıkları sırayla yandı, sırayla söndü. Sabah toplantısında konuşulacaksın.",
	"Kapı sorgusuz açıldı. İçeriden uykulu bir ses: \"Pizzayı kapıya bırak.\" Pizza yok. Hayal kırıklığı var.",
]

const KAPICI: Array = [
	"Kapıcı Remzi Efendi bodrumdan çıktı: \"Dördüncü kata öğrenci geldi. Beşinci kat şikâyet edecek, haberin olsun; daha gelmeden etti zaten.\"",
	"Remzi Efendi: \"Asansörün kartı yine yandı. Yönetici 'bütçe yok' diyor, ama girişe yeni paspas geldi. Altın varaklı.\"",
	"Remzi Efendi: \"Bu apartmanda kim ne zaman ekmek alır, ben bilirim. Kim almaz, onu da bilirim. Kim komşuya söyler, onu da.\"",
	"Remzi Efendi: \"İkinci kattaki çatıda güvercin besliyor, sokaktaki bütün arabaların kaportası gitti. Ama adam iyi adam, bayramda baklava getirir.\"",
	"Remzi Efendi: \"'Kapıyı sert kapatmayın' yazdım, bu sefer menteşe söküldü. 'Yumuşak da kapatmayın' mı yazayım?\"",
	"Remzi Efendi: \"Yönetici seçimi var bu akşam. Kimse aday değil. Gelmeyen seçilecek, o yüzden herkes geliyor.\"",
]

var w = null
var _mat: StandardMaterial3D = null
var _root: Node3D = null
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _bolge: String = "?"
var _t: float = 0.21   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _an: float = 0.0
var _durum: String = ""
var _kapilar: Array = []                    # yakın kapılar: {"on": Vector2 m, "ilan": int, "kargo": bool, "kapici": bool, "id": Vector2i}
var _kapici: Dictionary = {}
var _dukkan: Dictionary = {}                  # karo → yakında mekân var mı (bölge değişince silinir)
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


# buildings3d → facade_life3d giriş bloğundan çağrılır (b = buildings3d, eo = giriş kaydırması).
static func kaydet(b, s: int, eo: float, n: int) -> void:
	if not ENABLED:
		return
	var p: Vector3 = b._p(s, eo + 3.95, 0.0, 0.0)
	var tx: int = int(floor(b._x0 / 6.0))
	var ty: int = int(floor(b._z0 / 6.0))
	KAPILAR[Vector2i(tx, ty)] = [Vector2(p.x, p.z), s, n, float(b._kb), String(Game.region)]


# En yakın kayıtlı apartman kapısı (p m, r m içinde). Boşsa {}. Dönüş: {"p": kapı merkezi, "dis": dışa birim, "s", "n"}
static func yakin_kapi(p: Vector2, r: float) -> Dictionary:
	if not ENABLED:
		return {}
	var en: float = r
	var sonuc: Dictionary = {}
	var t0: Vector2i = Vector2i(int(floor((p.x - r) / 6.0)), int(floor((p.y - r) / 6.0)))
	var t1: Vector2i = Vector2i(int(floor((p.x + r) / 6.0)), int(floor((p.y + r) / 6.0)))
	for ty in range(t0.y, t1.y + 1):
		for tx in range(t0.x, t1.x + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not KAPILAR.has(k):
				continue
			var e: Array = KAPILAR[k]
			if String(e[4]) != String(Game.region):
				continue
			var d: float = (e[0] as Vector2).distance_to(p)
			if d < en:
				en = d
				sonuc = {"p": e[0], "dis": DIS[int(e[1])], "s": int(e[1]), "n": int(e[2]), "y": float(e[3]), "id": k}
	return sonuc


# a→b kaldırım hattına (r m içinde) bakan kapılar, hat boyunca sıralı: [[hat üzerindeki uzaklık, kapı önü (0.6 m), dışa birim], ...]
static func kapilar_hat(a: Vector2, b: Vector2, r: float) -> Array:
	var out: Array = []
	if not ENABLED:
		return out
	var L: float = a.distance_to(b)
	if L < 0.5:
		return out
	var yon: Vector2 = (b - a) / L
	var t0: Vector2i = Vector2i(int(floor((minf(a.x, b.x) - r) / 6.0)), int(floor((minf(a.y, b.y) - r) / 6.0)))
	var t1: Vector2i = Vector2i(int(floor((maxf(a.x, b.x) + r) / 6.0)), int(floor((maxf(a.y, b.y) + r) / 6.0)))
	for ty in range(t0.y, t1.y + 1):
		for tx in range(t0.x, t1.x + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not KAPILAR.has(k):
				continue
			var e: Array = KAPILAR[k]
			if String(e[4]) != String(Game.region):
				continue
			var dis: Vector2 = DIS[int(e[1])]
			if absf(dis.dot(yon)) > 0.3:
				continue                                   # hatta dik bakan kapı (köşe) değil
			var on: Vector2 = (e[0] as Vector2) + dis * 0.6
			var sa: float = (on - a).dot(yon)
			var dik: float = absf((on - a).dot(Vector2(-yon.y, yon.x)))
			if sa < 1.0 or sa > L - 1.0 or dik > r:
				continue
			out.append([sa, on, dis])
	out.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	return out


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.75
	_rng.seed = 2207


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _h(x: int, y: int) -> float:
	return float(w.city._hash(x, y))


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null:
		return
	_an += delta
	if not _kapici.is_empty():
		KR.poz(_kapici["d"], "dur", _an, 0.7)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if Game.region != _bolge:
		_bolge = Game.region
		_merkez = Vector2(1e9, 1e9)
		_dukkan.clear()
	if _icerde():
		return
	var pm: Vector2 = w.main.player.position / PX
	var h: float = Game.hour()
	var dilim: int = 0
	if h >= EKMEK_BAS and h < 10.0:
		dilim = 1
	elif h >= 10.0 and h < 19.0:
		dilim = 2
	var kp: bool = h >= 7.0 and h < 9.5
	var durum: String = "%d|%d|%s|%d" % [Game.day, dilim, str(kp), KAPILAR.size() / 100]
	if pm.distance_to(_merkez) > YENILE_M or durum != _durum:
		_durum = durum
		_kur(pm, dilim, kp)


# Kapı çerçevesinde nokta: u cephe boyunca (kapı merkezinden), d dışarı, y taban üstü.
func _nk(e: Dictionary, u: float, d: float, y: float) -> Vector3:
	var c: Vector2 = e["p"]
	var bo: Vector2 = BOY[int(e["s"])]
	var di: Vector2 = DIS[int(e["s"])]
	var q: Vector2 = c + bo * u + di * d
	return Vector3(q.x, float(e["y"]) + y, q.y)


func _kutu(st: SurfaceTool, e: Dictionary, u: float, d: float, y: float, gu: float, gd: float, gy: float, col: Color) -> void:
	var s: int = int(e["s"])
	var sz: Vector3 = Vector3(gu, gy, gd) if s >= 2 else Vector3(gd, gy, gu)
	VM.box(st, _nk(e, u, d, y), sz, col)


func _kur(pm: Vector2, dilim: int, kp: bool) -> void:
	_merkez = pm
	if _root != null:
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "ApartmanKapilari"
	add_child(_root)
	_kapilar.clear()
	_kapici = {}
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var adet: int = 0
	var en_yakin: Dictionary = {}
	var en_d: float = 40.0
	var t0: Vector2i = Vector2i(int(floor((pm.x - R_KUR) / 6.0)), int(floor((pm.y - R_KUR) / 6.0)))
	var t1: Vector2i = Vector2i(int(floor((pm.x + R_KUR) / 6.0)), int(floor((pm.y + R_KUR) / 6.0)))
	for ty in range(t0.y, t1.y + 1):
		for tx in range(t0.x, t1.x + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not KAPILAR.has(k):
				continue
			var a: Array = KAPILAR[k]
			if String(a[4]) != String(Game.region):
				continue
			var e: Dictionary = {"p": a[0], "s": int(a[1]), "n": int(a[2]), "y": float(a[3]), "id": k}
			var on: Vector2 = (a[0] as Vector2) + DIS[int(a[1])] * 0.9
			if on.distance_to(pm) > R_KUR:
				continue
			if not _dukkan.has(k):
				_dukkan[k] = not Game.nearest_venue(on * PX, 4.0 * PX).is_empty()
			if bool(_dukkan[k]):
				continue                                   # dükkân kapısı önceliklidir (sonuç karo başına önbellekte)
			e["on"] = on
			var hi: float = _h(tx * 41 + 7, ty * 19 + 3)
			e["ilan"] = int(hi * 9973.0) % ILAN.size() if hi < 0.6 else -1
			var hg: float = _h(tx * 13 + Game.day * 7, ty * 37 + Game.day)
			e["kargo"] = dilim == 2 and hg < 0.14
			e["ekmek"] = dilim == 1 and hg > 0.45
			e["kapici"] = false
			_esya(st, e)
			_kapilar.append(e)
			adet += 1
			var dd: float = on.distance_to(pm)
			if kp and dd < en_d and dd > 4.0:
				en_d = dd
				en_yakin = e
	if kp and not en_yakin.is_empty():
		_kapici_kur(st, en_yakin)
	if adet == 0:
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 70.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)


func _esya(st: SurfaceTool, e: Dictionary) -> void:
	var id: Vector2i = e["id"]
	# camdaki yönetim ilanı (kapı camı: u -0.35..0.35, y 1.2..2.05, d 0.06)
	if int(e["ilan"]) >= 0:
		_kutu(st, e, 0.0, 0.075, 1.62, 0.36, 0.01, 0.44, Color(0.97, 0.97, 0.94))
		var lb: Label3D = Label3D.new()
		lb.font = FONT
		lb.font_size = 20
		lb.pixel_size = 0.0011
		lb.outline_size = 0
		lb.double_sided = false
		lb.modulate = Color(0.1, 0.1, 0.12)
		lb.text = String(ILAN[int(e["ilan"])][0])
		lb.visibility_range_end = 14.0
		var di: Vector2 = DIS[int(e["s"])]
		lb.position = _nk(e, 0.0, 0.085, 1.62)
		lb.basis = Basis.looking_at(-Vector3(di.x, 0.0, di.y), Vector3.UP)
		_root.add_child(lb)
	# sabah: kapı koluna asılı ekmek poşetleri (kol u≈0.3, y≈1.05)
	if bool(e["ekmek"]):
		var adet: int = 1 + int(_h(id.x * 5 + Game.day, id.y * 3) * 3.0)
		for i in adet:
			var u: float = 0.3 - float(i) * 0.17
			_kutu(st, e, u, 0.11, 0.86, 0.15, 0.07, 0.3, Color(0.94, 0.93, 0.88))         # kâğıt poşet
			_kutu(st, e, u, 0.11, 1.08, 0.08, 0.05, 0.14, Color(0.8, 0.56, 0.27))          # poşetten taşan ekmek ucu
			_kutu(st, e, u, 0.08, 1.07, 0.02, 0.02, 0.06, Color(0.85, 0.85, 0.82))         # askı
	# gündüz: kapı önüne bırakılmış kargo kutusu
	if bool(e["kargo"]):
		_kutu(st, e, -0.75, 0.32, 0.15, 0.45, 0.34, 0.3, Color(0.66, 0.5, 0.32))
		_kutu(st, e, -0.75, 0.32, 0.305, 0.08, 0.35, 0.012, Color(0.95, 0.5, 0.12))      # Trendoş turuncu bandı
		_kutu(st, e, -0.6, 0.495, 0.18, 0.12, 0.005, 0.08, Color(0.96, 0.96, 0.96))       # irsaliye


func _kapici_kur(st: SurfaceTool, e: Dictionary) -> void:
	var nd: Node3D = KR.yukle("kapici")
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var p3: Vector3 = _nk(e, -0.95, 0.75, 0.0)
	var di: Vector2 = DIS[int(e["s"])]
	nd.position = Vector3(p3.x, TR3.at(p3.x, p3.z) + 0.15, p3.z)
	nd.rotation.y = atan2(-di.x, -di.y) + 0.6
	_kapici = {"d": d}
	e["kapici"] = true
	# ayak dibinde ekmek dolu file (iki poşet)
	var b0: Vector3 = _nk(e, -0.5, 1.0, 0.0)
	var by: float = TR3.at(b0.x, b0.z) + 0.15
	VM.box(st, Vector3(b0.x, by + 0.16, b0.z), Vector3(0.3, 0.32, 0.3), Color(0.92, 0.9, 0.85))
	VM.box(st, Vector3(b0.x, by + 0.36, b0.z), Vector3(0.22, 0.1, 0.12), Color(0.8, 0.56, 0.27))


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	for e in _kapilar:
		var ed: Dictionary = e
		if (ed["on"] as Vector2).distance_to(pm) < 1.3:
			return ed
	return {}


func hud_prompt() -> Dictionary:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return {}
	var alt: String = "E: zile bas · kapıcı · ilan"
	if bool(e["kargo"]):
		alt = "Kapıda kargo kutusu · E: zil · kapıcı · kargo"
	return {"prompt": "Apartman girişi (%d kat)" % (int(e["n"]) + 1), "prompt_sub": alt, "prompt_key": "E"}


func key_e() -> bool:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return false
	var ops: Array = [{"t": "Rastgele bir daireye zil çal", "cb": _zil}]
	if bool(e["kapici"]):
		ops.append({"t": "Remzi Efendi'yle konuş", "cb": _kapici_konus})
	else:
		ops.append({"t": "Kapıcının ziline bas (K)", "cb": _kapici_konus})
	if int(e["ilan"]) >= 0:
		ops.append({"t": "Camdaki ilanı oku", "cb": _ilan.bind(int(e["ilan"]))})
	if bool(e["kargo"]) and int(Game.flags.get("apt_kargo", -1)) != Game.day:
		ops.insert(0, {"t": "Kapıdaki kargoyu kapıcıya teslim et", "cb": _kargo})
	var bas: String = "Zil panelinde %d düğme; yarısının isim etiketi silinmiş, birinde \"ZİL BOZUK — KAPIYI ÇALINIZ\" yazıyor." % ((int(e["n"]) + 1) * 2)
	if bool(e["ekmek"]):
		bas += " Kapı kolunda ekmek poşetleri sallanıyor."
	w.main.menu.open(bas, ops)
	return true


func _zil() -> void:
	Game.advance_minutes(1)
	var h: float = Game.hour()
	if h >= 23.0 or h < 7.0:
		Game.toast.emit(String(ZIL_GECE[_rng.randi() % ZIL_GECE.size()]))
	else:
		Game.toast.emit(String(ZIL_GUN[_rng.randi() % ZIL_GUN.size()]))


func _kapici_konus() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(KAPICI[_rng.randi() % KAPICI.size()]))


func _ilan(i: int) -> void:
	Game.advance_minutes(1)
	Game.toast.emit(String(ILAN[i][1]))


func _kargo() -> void:
	Game.flags["apt_kargo"] = Game.day
	Game.advance_minutes(5)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Kutuyu bodrumdaki Remzi Efendi'ye teslim ettin. \"Bu kutu sabahtan beri orada, üç kişi üstünden atladı, biri 'benimdir belki' diye salladı.\" İrsaliyede: \"Kapıya bırakıldı — teslim alan: KAPI.\" (Vicdan +1)")

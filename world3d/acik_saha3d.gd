extends Node3D
# v255 D11+ (halı saha kalanı): Açık havadaki halı saha / çim sahalarda (karo tipi PITCH) gerçek saha + maç.
#  * Oyuncunun ~110 m çevresindeki her PITCH alanı (bağlı karo kümesi) için: beyaz çizgiler (kenar, orta çizgi, orta
#    yuvarlak, ceza alanları), iki kale (direk + üst direk + ağ), küçük sahalarda yeşil tel örgü çit + direkler,
#    köşelerde projektör direkleri (gece yanar), çitte saha adı ve skor tabelası.
#  * En yakın sahada (≤ 85 m) rezervasyon saatinde maç: hafta içi 17-24, hafta sonu 10-24 (saat başı ~%80 dolu);
#    küçük sahada 5'e 5, büyükte 7'ye 7. Top fiziği + kovalama + pas/şut (halisaha_ici3d.gd ile aynı mantık), kaleciler,
#    gol olunca golcünün başında balon, skor saat başı (yeni rezervasyon) sıfırlanır. Gece projektör ışığı (OmniLight).
#  * E (çitin dibinde): maçı izle (15 dk), "eksik var mı?" kaleye geç (Enerji −12), gece 23.00'ten sonra gürültü
#    şikâyeti (Amir +1, Vicdan −1; ışıklar söner, maç biter).
# v278 kalanlar: (1) TOP_DISARI: kaleyi ıskalayan sert şut ara sıra çitin üstünden dışarı uçar; maç durur, oyuncular
#  çite döner, biri "Abi topu atar mısın?" diye seslenir. Topun yanına gidip E: geri at (Vicdan +1, alkış); atmazsan
#  15 sn sonra kenardaki bir çocuk atar. (2) KAVGA: rezervasyonun son 6 dakikasında, skor başa baş ise maç sonu
#  tartışması: iki oyuncu ortada karşı karşıya ("Faul değildi o!", "Saha saat dokuza kadar bizim!"), diğerleri halka
#  olur. E: araya gir (Amir +1, Vicdan +1) / saha sahibini çağır / bırak kendi aralarında çözsünler. Yumruk yok, yalnız laf.
# KAPATMA: ENABLED = false. Yalnız dışarı kaçan top: TOP_DISARI = false; yalnız maç sonu tartışması: KAVGA = false.

const ENABLED: bool = true
const TOP_DISARI: bool = true
const TOP_P: float = 0.18
const KAVGA: bool = true
const KAVGA_P: float = 0.45
const KAVGA_SOZ: Array = ["\"Faul değildi o!\"", "\"Ayağıma bastın abi!\"", "\"Saha saat dokuza kadar bizim!\"", "\"Parayı kim topluyor?\"",
	"\"Gol değildi, direkti o!\"", "\"Sen kaleye geçmedin bir kere!\"", "\"Tamam abi uzatma!\"", "\"Rövanş! Haftaya aynı saat!\""]
const KAVGA_AYIR: String = "Araya girdin: \"Beyler, maç bitti, kimse kimseye kızmıyor. El sıkışın.\" Önce isteksiz bir el sıkışma, sonra biri \"Haftaya rövanş\" dedi, öteki \"Saha parasını bu sefer sen topluyorsun\" dedi. Barış sağlandı, kasa belirsiz. (Amir +1, Vicdan +1)"
const KAVGA_SAHIP: String = "Saha sahibini çağırdın. Adam elinde çay bardağıyla geldi: \"Gençler, bir sonraki takım kapıda bekliyor. Kavganın ücreti ayrı, saatlik.\" Herkes güldü, çantalar toplandı. (Esnaf +1)"
const KAVGA_BIRAK: String = "Karışmadın. Beş dakika \"o faul değildi\" tartışması, iki dakika tekrar izleme isteği (telefon kaydı yok), bir dakika sessizlik. Sonra hep birlikte dönerciye gittiler. Halı saha diplomasisi."
const TOP_GERI: Array = [
	"Topu yerden alıp çitin üstünden geri vurdun. Fazla sert oldu; top sahanın öbür ucundaki kaleye kadar gitti. İçeriden alkış: \"Zabıta abi transfer!\" (Vicdan +1)",
	"Topu elle attın, tam ortaya düştü. Biri bağırdı: \"Abi eksiğimiz var, gel!\" Görevdesin, el salladın. (Vicdan +1)",
]
const PX: float = 8.0
const PITCH_T: int = 12
const R_TARA: int = 18
const MAC_R: float = 85.0
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const KR = preload("res://world3d/karakter3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const HAVUZ: Array = ["yaya_genc_1", "yaya_genc_2", "yaya_genc_3", "yaya_hoduk_1", "yaya_hoduk_2", "yaya_esnaf_2", "yaya_amca_1", "yaya_afacan_1"]
const ADLAR: Array = ["YILDIZLAR HALI SAHA", "ÇİMEN SPOR TESİSLERİ", "GOLCÜ HALI SAHA", "MAHALLE ARENA", "KARDEŞLER HALI SAHA", "ŞAMPİYON SPOR"]
const GOL_BALON: Array = ["GOOOOL!", "\"Kim tuttu bunu?!\"", "\"Sol ayak, sol ayak!\"", "\"Saydım bunu!\"", "\"Kaleci uyuyor mu?\""]
const IZLE: Array = [
	"Çitin dibinde on beş dakika: üç gol, bir \"el vardı!\" tartışması, bir de topun yan apartmanın balkonuna gidişi. Top bir teyzenin elinden geri geldi, yanında nasihatle.",
	"Kenardan izledin. Bir takım formalı, öbürü \"fanila takımı\". Formalılar dört farkla yeniliyor; kaptan hakeme itiraz ediyor ama hakem yok.",
	"Maçı izlerken kenardaki yedek: \"Abi bu sahayı üç ay önceden tuttuk. Yarısı gelmedi, kadroyu Whatsapp'tan tamamladık.\"",
]
const KALE: Array = [
	"\"Eksik var mı?\" dedin; on kişi aynı anda \"Kaleye geç abi!\" dedi. Yarım saat kalede: iki kurtarış, bir kafa, bir de kendi kalene top sektirme. Maç sonu herkes sana \"Zabıta duvarı\" diyor. (Enerji −12)",
	"Kaleye geçtin. İlk dakikada gol yedin, sonra açıldın: penaltı kurtardın! Karşı takımdan biri \"Zabıtadan penaltı atılmaz\" diye söylendi. (Enerji −12)",
]
const SIKAYET: String = "\"Saat gece yarısı, apartmanlar uyuyor; gol sevinçleri balkonlara kadar geliyor.\" Saha sahibi projektörleri tek tek kapattı: \"Son pozisyon abi!\" Son pozisyon da gol oldu, sevinçler fısıltıyla yapıldı. (Amir +1, Vicdan −1)"

var w = null
var _mat: StandardMaterial3D = null
var _ag_mat: StandardMaterial3D = null
var _lamba_mat: StandardMaterial3D = null
var _root: Node3D = null
var _anah: String = ""
var _t: float = 0.0
var _an: float = 0.0
var _sahalar: Array = []     # {c: Vector2, al: Vector2 (boy ekseni), aw: Vector2, L, W, kucuk: bool, y: float, ad}
var _mac: Dictionary = {}    # en yakın sahadaki maçın sahası
var _oyuncu: Array = []      # {d, n, p: Vector2 (saha yereli), kip, ev, tak, kaleci, hiz, sd}
var _top: MeshInstance3D = null
var _top_p: Vector2 = Vector2.ZERO
var _top_v: Vector2 = Vector2.ZERO
var _vurus_bekle: float = 0.0
var _skor: Array = [0, 0]
var _skor_saat: int = -1
var _tabela: Label3D = null
var _balon: Label3D = null
var _balon_t: float = 0.0
var _isik: OmniLight3D = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _disari: Dictionary = {}                # v278 {t, a, b, yer, bekle, geri, soz}
var _kavga: Dictionary = {}                 # v278 {a, b, m, t, i}
var _kavga_saat: int = -1


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_ag_mat = StandardMaterial3D.new()
	_ag_mat.vertex_color_use_as_albedo = true
	_ag_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ag_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ag_mat.roughness = 0.9
	_lamba_mat = StandardMaterial3D.new()
	_lamba_mat.albedo_color = Color(0.95, 0.95, 0.9)
	_lamba_mat.emission_enabled = true
	_lamba_mat.emission = Color(1.0, 0.97, 0.88)
	_lamba_mat.emission_energy_multiplier = 0.0
	_rng.seed = 5501


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _tip(tx: int, ty: int) -> int:
	return Game.tile_type(Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) * PX)


func _h(a: int, b: int) -> float:
	var v: float = sin(float(a) * 127.1 + float(b) * 311.7) * 43758.5453
	return v - floor(v)


# saha yereli (x: en, y: boy) → dünya (m, x-z)
func _dunya(s: Dictionary, p: Vector2) -> Vector2:
	return (s["c"] as Vector2) + (s["al"] as Vector2) * p.y + (s["aw"] as Vector2) * p.x


func _gece() -> float:
	return clampf(float(w.night_k), 0.0, 1.0) if w.get("night_k") != null else 0.0


func _rezerve(s: Dictionary) -> bool:
	var h: float = Game.hour()
	var hi: bool = Game.weekday() < 5
	if h < (17.0 if hi else 10.0) and h >= 1.0:
		return false
	if int(Game.flags.get("saha_kapat_" + String(s["id"]), -1)) == Game.day:
		return false
	return _h(absi(String(s["id"]).hash()) % 9973 + Game.day * 7, int(h)) < 0.8


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	if not _mac.is_empty() and _root != null and _root.visible:
		if not _kavga.is_empty():
			_kavga_adim(delta)
		elif not _disari.is_empty():
			_disari_adim(delta)
		else:
			_mac_adim(delta)
	if _balon != null and is_instance_valid(_balon):
		_balon_t -= delta
		_balon.visible = _balon_t > 0.0
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var ic: bool = _icerde()
	if _root != null and is_instance_valid(_root):
		_root.visible = not ic
	var pm: Vector2 = w.main.player.position / PX
	var h: float = Game.hour()
	var anah: String = "%d|%d|%s|%d|%d" % [Game.day, int(h), String(Game.region), int(floor(pm.x / 40.0)), int(floor(pm.y / 40.0))]
	if anah != _anah:
		_anah = anah
		_kur(pm)
	if KAVGA and not _mac.is_empty() and _kavga.is_empty() and _kavga_saat != int(h) and fmod(h, 1.0) >= 0.9:
		_kavga_saat = int(h)
		if absi(int(_skor[0]) - int(_skor[1])) <= 1 and _rng.randf() < KAVGA_P:
			_kavga_basla()
	var nk: float = _gece()
	var yanik: bool = nk > 0.25 and not _mac.is_empty()
	_lamba_mat.emission_energy_multiplier = 3.0 * nk if yanik else 0.0
	if _isik != null and is_instance_valid(_isik):
		_isik.visible = yanik
		_isik.light_energy = 2.2 * nk


func _temizle() -> void:
	_sahalar.clear()
	_mac = {}
	_oyuncu.clear()
	_disari = {}
	_kavga = {}
	_top = null
	_tabela = null
	_balon = null
	_isik = null
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null


func _tara(pm: Vector2) -> Array:
	var ctx: int = int(floor(pm.x / 6.0))
	var cty: int = int(floor(pm.y / 6.0))
	var gorulen: Dictionary = {}
	var out: Array = []
	for ty in range(cty - R_TARA, cty + R_TARA + 1):
		for tx in range(ctx - R_TARA, ctx + R_TARA + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if gorulen.has(k) or _tip(tx, ty) != PITCH_T:
				continue
			# BFS: bağlı PITCH kümesi
			var kuyruk: Array = [k]
			gorulen[k] = true
			var mn: Vector2i = k
			var mx: Vector2i = k
			var say: int = 0
			while not kuyruk.is_empty() and say < 1600:
				var q: Vector2i = kuyruk.pop_back()
				say += 1
				mn = Vector2i(mini(mn.x, q.x), mini(mn.y, q.y))
				mx = Vector2i(maxi(mx.x, q.x), maxi(mx.y, q.y))
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var n: Vector2i = q + (d as Vector2i)
					if not gorulen.has(n) and _tip(n.x, n.y) == PITCH_T:
						gorulen[n] = true
						kuyruk.append(n)
			var bw: int = mx.x - mn.x + 1
			var bh: int = mx.y - mn.y + 1
			if bw < 3 or bh < 3:
				continue
			if float(say) / float(bw * bh) < 0.7:
				continue                                     # düzensiz alan: saha çizilmez
			out.append([mn, mx])
	return out


func _kur(pm: Vector2) -> void:
	_temizle()
	var liste: Array = _tara(pm)
	if liste.is_empty():
		return
	_root = Node3D.new()
	_root.name = "AcikSaha"
	add_child(_root)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ag: SurfaceTool = SurfaceTool.new()
	ag.begin(Mesh.PRIMITIVE_TRIANGLES)
	var en_d: float = MAC_R
	for e in liste:
		var mn: Vector2i = e[0]
		var mx: Vector2i = e[1]
		var x0: float = float(mn.x) * 6.0
		var y0: float = float(mn.y) * 6.0
		var x1: float = float(mx.x + 1) * 6.0
		var y1: float = float(mx.y + 1) * 6.0
		var c: Vector2 = Vector2((x0 + x1) * 0.5, (y0 + y1) * 0.5)
		var sx: float = x1 - x0
		var sy: float = y1 - y0
		var boy_x: bool = sx >= sy
		var kucuk: bool = minf(sx, sy) <= 30.0
		var pay: float = 1.2 if kucuk else 3.0
		var s: Dictionary = {
			"id": "%d_%d" % [mn.x, mn.y], "c": c,
			"al": Vector2(1, 0) if boy_x else Vector2(0, 1), "aw": Vector2(0, 1) if boy_x else Vector2(1, 0),
			"L": maxf(sx, sy) - pay * 2.0, "W": minf(sx, sy) - pay * 2.0, "kucuk": kucuk,
			"y": TR3.at(c.x, c.y), "ad": String(ADLAR[absi(mn.x * 7 + mn.y * 3) % ADLAR.size()]),
			"dis": Vector2(maxf(sx, sy), minf(sx, sy)),
		}
		_saha_ciz(st, ag, s)
		_sahalar.append(s)
		var dd: float = c.distance_to(pm)
		if dd < en_d and _rezerve(s):
			en_d = dd
			_mac = s
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 220.0
	_root.add_child(mi)
	var mi2: MeshInstance3D = MeshInstance3D.new()
	mi2.mesh = ag.commit()
	mi2.material_override = _ag_mat
	mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi2.visibility_range_end = 140.0
	_root.add_child(mi2)
	if not _mac.is_empty():
		_mac_kur(_mac)


# yereldeki kutu: p (x en, y boy) merkez, boyutlar (en, yükseklik, boy), taban yüksekliği yb
func _kutu(st: SurfaceTool, s: Dictionary, p: Vector2, yb: float, en: float, yuk: float, boy: float, col: Color) -> void:
	var wp: Vector2 = _dunya(s, p)
	var al: Vector2 = s["al"]
	var aw: Vector2 = s["aw"]
	var sz: Vector3 = Vector3(absf(al.x) * boy + absf(aw.x) * en, yuk, absf(al.y) * boy + absf(aw.y) * en)
	VM.box(st, Vector3(wp.x, TR3.at(wp.x, wp.y) + yb + yuk * 0.5, wp.y), sz, col)   # eğimde her parça kendi zemininde


func _cizgi(st: SurfaceTool, s: Dictionary, a: Vector2, b: Vector2) -> void:
	var beyaz: Color = Color(0.93, 0.95, 0.93)
	var n: int = maxi(1, int(ceil(a.distance_to(b) / 5.0)))      # eğimde gömülmesin: 5 m'lik parçalar
	for i in n:
		var p0: Vector2 = a.lerp(b, float(i) / float(n))
		var p1: Vector2 = a.lerp(b, float(i + 1) / float(n))
		var m: Vector2 = (p0 + p1) * 0.5
		var d: Vector2 = p1 - p0
		_kutu(st, s, m, 0.025, maxf(absf(d.x), 0.09), 0.012, maxf(absf(d.y), 0.09), beyaz)


func _saha_ciz(st: SurfaceTool, ag: SurfaceTool, s: Dictionary) -> void:
	var L: float = float(s["L"])
	var W: float = float(s["W"])
	var hl: float = L * 0.5
	var hw: float = W * 0.5
	var kucuk: bool = bool(s["kucuk"])
	# çizgiler
	_cizgi(st, s, Vector2(-hw, -hl), Vector2(hw, -hl))
	_cizgi(st, s, Vector2(-hw, hl), Vector2(hw, hl))
	_cizgi(st, s, Vector2(-hw, -hl), Vector2(-hw, hl))
	_cizgi(st, s, Vector2(hw, -hl), Vector2(hw, hl))
	_cizgi(st, s, Vector2(-hw, 0.0), Vector2(hw, 0.0))
	var r: float = minf(W * 0.16, 9.15)
	for i in 20:
		var a0: float = TAU * float(i) / 20.0
		var a1: float = TAU * float(i + 1) / 20.0
		var p0: Vector2 = Vector2(cos(a0), sin(a0)) * r
		var p1: Vector2 = Vector2(cos(a1), sin(a1)) * r
		# kısa kenarlı kutularla yaklaşık daire: segment orta noktasında küçük kare
		_kutu(st, s, (p0 + p1) * 0.5, 0.02, 0.12 + absf(p1.x - p0.x), 0.012, 0.12 + absf(p1.y - p0.y), Color(0.93, 0.95, 0.93))
	var ce: float = minf(W * 0.55, 40.3) * 0.5
	var cd: float = minf(L * 0.15, 16.5)
	var kale_y: float = 3.0 if kucuk else 7.32
	var kale_h: float = 2.0 if kucuk else 2.44
	for sg in [-1.0, 1.0]:
		var gl: float = hl * float(sg)
		var ic: float = gl - cd * float(sg)
		_cizgi(st, s, Vector2(-ce, ic), Vector2(ce, ic))
		_cizgi(st, s, Vector2(-ce, gl), Vector2(-ce, ic))
		_cizgi(st, s, Vector2(ce, gl), Vector2(ce, ic))
		_kutu(st, s, Vector2(0.0, gl - (cd * 0.65) * float(sg)), 0.02, 0.22, 0.013, 0.22, Color(0.93, 0.95, 0.93))   # penaltı noktası
		# kale: direkler + üst direk + ağ (arkaya doğru)
		var beyaz: Color = Color(0.96, 0.96, 0.96)
		var hy: float = kale_y * 0.5
		var der: float = 1.2 if kucuk else 2.0
		for kx in [-hy, hy]:
			_kutu(st, s, Vector2(float(kx), gl), 0.0, 0.12, kale_h, 0.12, beyaz)
			_kutu(st, s, Vector2(float(kx), gl + der * float(sg)), 0.0, 0.05, kale_h * 0.7, 0.05, Color(0.7, 0.7, 0.7))
		_kutu(st, s, Vector2(0.0, gl), kale_h - 0.12, kale_y + 0.12, 0.12, 0.12, beyaz)
		var ag_c: Color = Color(0.92, 0.92, 0.92, 0.35)
		_kutu(ag, s, Vector2(0.0, gl + der * float(sg)), 0.0, kale_y, kale_h * 0.7, 0.02, ag_c)                     # arka ağ
		_kutu(ag, s, Vector2(-hy, gl + der * 0.5 * float(sg)), 0.0, 0.02, kale_h * 0.85, der, ag_c)                # yan ağlar
		_kutu(ag, s, Vector2(hy, gl + der * 0.5 * float(sg)), 0.0, 0.02, kale_h * 0.85, der, ag_c)
		_kutu(ag, s, Vector2(0.0, gl + der * 0.5 * float(sg)), kale_h * 0.85, kale_y, 0.02, der, ag_c)              # üst ağ
	# çit (küçük saha) ya da alçak korkuluk (büyük saha) + projektörler
	var dis: Vector2 = s["dis"]
	var fl: float = dis.x * 0.5 - 0.3
	var fw: float = dis.y * 0.5 - 0.3
	var yuk: float = 4.5 if kucuk else 1.1
	var gri: Color = Color(0.25, 0.3, 0.27)
	var ad: float = 3.0
	for kenar in 4:
		var a: Vector2
		var b: Vector2
		match kenar:
			0:
				a = Vector2(-fw, -fl)
				b = Vector2(fw, -fl)
			1:
				a = Vector2(fw, -fl)
				b = Vector2(fw, fl)
			2:
				a = Vector2(fw, fl)
				b = Vector2(-fw, fl)
			_:
				a = Vector2(-fw, fl)
				b = Vector2(-fw, -fl)
		var u: float = a.distance_to(b)
		var n: int = maxi(1, int(ceil(u / ad)))
		for i in n + 1:
			var q: Vector2 = a.lerp(b, float(i) / float(n))
			_kutu(st, s, q, 0.0, 0.07, yuk, 0.07, gri)
		var m: Vector2 = (a + b) * 0.5
		var dd: Vector2 = b - a
		_kutu(st, s, m, yuk - 0.05, maxf(absf(dd.x), 0.05), 0.05, maxf(absf(dd.y), 0.05), gri)        # üst boru
		if kucuk:
			_kutu(ag, s, m, 0.0, maxf(absf(dd.x), 0.02), yuk, maxf(absf(dd.y), 0.02), Color(0.15, 0.35, 0.2, 0.4))   # tel örgü
	# köşe projektörleri
	var py: float = 9.0 if kucuk else 14.0
	for cx in [-fw, fw]:
		for cz in [-fl, fl]:
			var q2: Vector2 = Vector2(float(cx), float(cz))
			_kutu(st, s, q2, 0.0, 0.18, py, 0.18, Color(0.5, 0.52, 0.55))
			var wp: Vector2 = _dunya(s, q2 * 0.97)
			var lm: MeshInstance3D = MeshInstance3D.new()
			var bm: BoxMesh = BoxMesh.new()
			bm.size = Vector3(1.0, 0.5, 1.0)
			lm.mesh = bm
			lm.material_override = _lamba_mat
			lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lm.position = Vector3(wp.x, float(s["y"]) + py + 0.2, wp.y)
			lm.visibility_range_end = 260.0
			_root.add_child(lm)
	# saha adı (çitin uzun kenarında, dışa bakar)
	var lb: Label3D = Label3D.new()
	lb.font = FONT
	lb.font_size = 72
	lb.pixel_size = 0.008
	lb.modulate = Color(0.95, 0.95, 0.2)
	lb.outline_size = 10
	lb.outline_modulate = Color(0.05, 0.2, 0.1)
	lb.text = String(s["ad"]) + ("\nRezervasyon: 0 555 GOL 00 00" if kucuk else "")
	lb.visibility_range_end = 70.0
	var lp: Vector2 = _dunya(s, Vector2(-fw - 0.06, 0.0))
	var aw: Vector2 = s["aw"]
	lb.position = Vector3(lp.x, float(s["y"]) + minf(yuk, 3.2) - 0.6, lp.y)
	lb.basis = Basis.looking_at(Vector3(aw.x, 0.0, aw.y), Vector3.UP)
	_root.add_child(lb)


# ---------- maç ----------
func _mac_kur(s: Dictionary) -> void:
	var saat: int = int(Game.hour())
	if _skor_saat != saat:
		_skor_saat = saat
		_skor = [0, 0]
	_rng.seed = int(String(s["id"]).hash()) + Game.day * 31 + saat
	var L: float = float(s["L"])
	var W: float = float(s["W"])
	var yarim: int = 5 if bool(s["kucuk"]) else 7
	for tak in 2:
		for i in yarim:
			var kaleci: bool = i == 0
			var ev: Vector2
			var yon: float = -1.0 if tak == 0 else 1.0       # tak 0 savunduğu kale: -L/2
			if kaleci:
				ev = Vector2(0.0, (L * 0.5 - 0.8) * yon)
			else:
				var sira: float = float(i - 1) / maxf(float(yarim - 2), 1.0)
				var hat: float = 0.32 if (i - 1) % 2 == 0 else 0.1
				ev = Vector2(lerpf(-W * 0.36, W * 0.36, sira), L * hat * yon)
			var ad: String = String(HAVUZ[(i * 3 + tak * 5 + _rng.randi() % 4) % HAVUZ.size()])
			var nd: Node3D = KR.yukle(ad)
			if nd == null:
				continue
			_root.add_child(nd)
			var d: Dictionary = KR.hazirla(nd)
			if d.get("sk") == null:
				nd.queue_free()
				continue
			_oyuncu.append({"d": d, "n": nd, "p": ev, "kip": "dur", "ev": ev, "tak": tak, "kaleci": kaleci,
				"hiz": _rng.randf_range(3.2, 4.6), "sd": float(i) * 1.3 + float(tak)})
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.11
	sm.height = 0.22
	_top = MeshInstance3D.new()
	_top.mesh = sm
	var tm: StandardMaterial3D = StandardMaterial3D.new()
	tm.albedo_color = Color(0.97, 0.97, 0.97)
	_top.material_override = tm
	_top.visibility_range_end = 90.0
	_root.add_child(_top)
	_top_p = Vector2.ZERO
	_top_v = Vector2(_rng.randf_range(-2.0, 2.0), _rng.randf_range(-3.0, 3.0))
	# skor tabelası (orta çizgi hizasında, çitin üstünde)
	_tabela = Label3D.new()
	_tabela.font = FONT
	_tabela.font_size = 64
	_tabela.pixel_size = 0.01
	_tabela.outline_size = 8
	_tabela.modulate = Color(1.0, 0.45, 0.2)
	_tabela.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_tabela.visibility_range_end = 80.0
	var dis: Vector2 = s["dis"]
	var tp: Vector2 = _dunya(s, Vector2(-dis.y * 0.5, 0.0))
	_tabela.position = Vector3(tp.x, float(s["y"]) + (5.3 if bool(s["kucuk"]) else 2.4), tp.y)
	_tabela_yaz()
	_root.add_child(_tabela)
	_balon = Label3D.new()
	_balon.font = FONT
	_balon.font_size = 48
	_balon.pixel_size = 0.008
	_balon.outline_size = 8
	_balon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_balon.visible = false
	_root.add_child(_balon)
	_isik = OmniLight3D.new()
	_isik.omni_range = maxf(L, W) * 0.8
	_isik.light_color = Color(1.0, 0.97, 0.9)
	_isik.shadow_enabled = false
	_isik.visible = false
	var c: Vector2 = s["c"]
	_isik.position = Vector3(c.x, float(s["y"]) + 9.0, c.y)
	_root.add_child(_isik)


func _tabela_yaz() -> void:
	if _tabela != null:
		_tabela.text = "EV  %d - %d  DEPLASMAN" % [int(_skor[0]), int(_skor[1])]


func _en_yakin(tak: int, kaleci_haric: bool) -> Dictionary:
	var en: float = 1e9
	var bul: Dictionary = {}
	for o in _oyuncu:
		var od: Dictionary = o
		if int(od["tak"]) != tak or (kaleci_haric and bool(od["kaleci"])):
			continue
		var dd: float = (od["p"] as Vector2).distance_to(_top_p)
		if dd < en:
			en = dd
			bul = od
	return bul


func _mac_adim(delta: float) -> void:
	if _oyuncu.is_empty() or _top == null or not is_instance_valid(_top):
		return
	var s: Dictionary = _mac
	var L: float = float(s["L"])
	var W: float = float(s["W"])
	var hl: float = L * 0.5
	var hw: float = W * 0.5
	var kale_y: float = 1.5 if bool(s["kucuk"]) else 3.66
	var dt: float = minf(delta, 0.05)
	_top_p += _top_v * dt
	_top_v *= maxf(0.0, 1.0 - 0.7 * dt)
	if absf(_top_p.x) > hw - 0.12:
		_top_p.x = signf(_top_p.x) * (hw - 0.12)
		_top_v.x = -_top_v.x * 0.7
	for kc in [[-hl, 1], [hl, 0]]:
		var zc: float = float(kc[0])
		var atan0: int = int(kc[1])
		var gecti: bool = (_top_p.y < zc + 0.1) if zc < 0.0 else (_top_p.y > zc - 0.1)
		if not gecti:
			continue
		if absf(_top_p.x) < kale_y:
			_skor[atan0] = int(_skor[atan0]) + 1
			_tabela_yaz()
			var atan_o: Dictionary = _en_yakin(atan0, false)
			if not atan_o.is_empty() and _balon != null:
				var bp: Vector2 = _dunya(s, atan_o["p"])
				_balon.text = String(GOL_BALON[_rng.randi() % GOL_BALON.size()])
				_balon.position = Vector3(bp.x, float(s["y"]) + 2.4, bp.y)
				_balon_t = 2.5
			_top_p = Vector2.ZERO
			_top_v = Vector2.ZERO
			_vurus_bekle = 1.8
		elif TOP_DISARI and _top_v.length() > 9.0 and _rng.randf() < TOP_P:
			# v278 sert şut çitin üstünden dışarı
			var dis: Vector2 = s["dis"]
			var sx: float = clampf(_top_p.x + _top_v.x * 0.15, -hw + 0.5, hw - 0.5)
			_disari = {"t": 0.0, "a": Vector2(_top_p.x, zc), "b": Vector2(sx, signf(zc) * (dis.x * 0.5 + 2.6)),
				"yer": false, "bekle": 0.0, "geri": false, "soz": false}
			_top_v = Vector2.ZERO
			return
		else:
			_top_p.y = zc + (0.15 if zc < 0.0 else -0.15)
			_top_v.y = -_top_v.y * 0.6
	var tw: Vector2 = _dunya(s, _top_p)
	_top.position = Vector3(tw.x, TR3.at(tw.x, tw.y) + 0.12 + minf(0.6, _top_v.length() * 0.03), tw.y)
	_top.rotate_x(_top_v.y * dt * 6.0)
	if _vurus_bekle > 0.0:
		_vurus_bekle -= dt
	var kovalayan: Array = [_en_yakin(0, true), _en_yakin(1, true)]
	var al: Vector2 = s["al"]
	var aw: Vector2 = s["aw"]
	for o in _oyuncu:
		var od: Dictionary = o
		var p: Vector2 = od["p"]
		var hedef: Vector2 = od["ev"]
		var hiz: float = 1.6
		var tak: int = int(od["tak"])
		if bool(od["kaleci"]):
			var zg: float = (-hl + 0.7) if tak == 0 else (hl - 0.7)
			hedef = Vector2(clampf(_top_p.x * 0.4, -kale_y + 0.3, kale_y - 0.3), zg)
			hiz = 2.6
		elif not (kovalayan[tak] as Dictionary).is_empty() and is_same(kovalayan[tak], od):
			hedef = _top_p
			hiz = float(od["hiz"])
		else:
			var ev: Vector2 = od["ev"]
			hedef = ev + Vector2(_top_p.x * 0.35, _top_p.y * 0.5)
		var dv: Vector2 = hedef - p
		var bak: Vector2 = _top_p - p
		if dv.length() > 0.3:
			p += dv.normalized() * minf(hiz * dt, dv.length())
			od["kip"] = "kos" if hiz > 2.2 else "yuru"
			if dv.length() > 0.6:
				bak = dv
		else:
			od["kip"] = "dur"
		od["p"] = p
		var n: Node3D = od["n"]
		if is_instance_valid(n):
			var wp: Vector2 = _dunya(s, p)
			n.position = Vector3(wp.x, TR3.at(wp.x, wp.y), wp.y)
			var wb: Vector2 = al * bak.y + aw * bak.x
			if wb.length_squared() > 0.0001:
				n.rotation.y = atan2(-wb.x, -wb.y)
			KR.poz(od["d"], String(od["kip"]), _an, float(od["sd"]))
		if _vurus_bekle <= 0.0 and p.distance_to(_top_p) < 0.6 and _top_v.length() < 3.5:
			_vur(od, hl, kale_y)


func _vur(od: Dictionary, hl: float, kale_y: float) -> void:
	var tak: int = int(od["tak"])
	var hedef_kale: float = hl if tak == 0 else -hl
	var hedef: Vector2 = Vector2.ZERO
	var guc: float = 0.0
	if bool(od["kaleci"]):
		hedef = Vector2(_rng.randf_range(-5.0, 5.0), 0.0)
		guc = _rng.randf_range(10.0, 14.0)
	elif absf(_top_p.y - hedef_kale) < hl * 0.45 and _rng.randf() < 0.5:
		hedef = Vector2(_rng.randf_range(-kale_y * 1.5, kale_y * 1.5), hedef_kale)
		guc = _rng.randf_range(11.0, 16.0)
	else:
		var arkadas: Array = []
		for o in _oyuncu:
			var oo: Dictionary = o
			if int(oo["tak"]) == tak and not is_same(oo, od) and not bool(oo["kaleci"]):
				arkadas.append(oo)
		if arkadas.is_empty():
			hedef = Vector2(_rng.randf_range(-4.0, 4.0), hedef_kale)
		else:
			hedef = (arkadas[_rng.randi() % arkadas.size()] as Dictionary)["p"]
		guc = _rng.randf_range(6.0, 9.5)
	var yon: Vector2 = hedef - _top_p
	if yon.length() < 0.1:
		yon = Vector2(0.0, 1.0 if tak == 0 else -1.0)
	_top_v = yon.normalized() * guc
	_vurus_bekle = 0.35


# ---------- v278 dışarı kaçan top ----------
func _top_dunya() -> Vector3:
	if _top == null or not is_instance_valid(_top):
		return Vector3(1e9, 0.0, 1e9)
	return _top.position


func _oyuncular_dur(bak_yerel: Vector2) -> void:
	var s: Dictionary = _mac
	var al: Vector2 = s["al"]
	var aw: Vector2 = s["aw"]
	for o in _oyuncu:
		var od: Dictionary = o
		var n: Node3D = od["n"]
		if not is_instance_valid(n):
			continue
		od["kip"] = "dur"
		var bak: Vector2 = bak_yerel - Vector2(od["p"])
		var wb: Vector2 = al * bak.y + aw * bak.x
		if wb.length_squared() > 0.0001:
			n.rotation.y = lerp_angle(n.rotation.y, atan2(-wb.x, -wb.y), 0.1)
		KR.poz(od["d"], "dur", _an, float(od["sd"]))


func _disari_adim(delta: float) -> void:
	if _top == null or not is_instance_valid(_top):
		_disari = {}
		return
	var s: Dictionary = _mac
	var d: Dictionary = _disari
	var a: Vector2 = d["a"]
	var b: Vector2 = d["b"]
	if bool(d["geri"]):
		a = d["b"]
		b = Vector2(Vector2(d["b"]).x * 0.5, 0.0)
	if not bool(d["yer"]):
		var t: float = minf(1.0, float(d["t"]) + delta / (1.3 if not bool(d["geri"]) else 1.5))
		d["t"] = t
		var lp: Vector2 = a.lerp(b, t)
		var wp: Vector2 = _dunya(s, lp)
		_top.position = Vector3(wp.x, TR3.at(wp.x, wp.y) + 0.12 + 5.5 * 4.0 * t * (1.0 - t), wp.y)
		_top.rotate_x(delta * 9.0)
		if t >= 1.0:
			if bool(d["geri"]):
				_top_p = b
				_top_v = Vector2(_rng.randf_range(-1.5, 1.5), _rng.randf_range(-1.5, 1.5))
				_vurus_bekle = 1.0
				_disari = {}
				return
			d["yer"] = true
	else:
		d["bekle"] = float(d["bekle"]) + delta
		if not bool(d["soz"]) and float(d["bekle"]) > 0.8 and _balon != null:
			d["soz"] = true
			var yak: Dictionary = {}
			var en: float = 1e9
			for o in _oyuncu:
				var od: Dictionary = o
				var dd: float = Vector2(od["p"]).distance_to(a)
				if dd < en:
					en = dd
					yak = od
			if not yak.is_empty():
				var bp: Vector2 = _dunya(s, yak["p"])
				_balon.text = "\"Abi topu atar mısın?!\""
				_balon.position = Vector3(bp.x, float(s["y"]) + 2.4, bp.y)
				_balon_t = 4.0
		if float(d["bekle"]) > 15.0:
			_top_geri(false)
	_oyuncular_dur(b if not bool(d["geri"]) else Vector2.ZERO)


func _top_geri(oyuncu: bool) -> void:
	if _disari.is_empty() or bool(_disari["geri"]):
		return
	_disari["geri"] = true
	_disari["yer"] = false
	_disari["t"] = 0.0
	if oyuncu:
		Game.advance_minutes(1)
		Game.apply_fx({"vicdan": 1})
		Game.toast.emit(String(TOP_GERI[_rng.randi() % TOP_GERI.size()]))
	elif _balon != null and not _mac.is_empty():
		var bp: Vector2 = _dunya(_mac, _disari["b"])
		_balon.text = "\"Tamam, çocuk attı!\""
		_balon.position = Vector3(bp.x, float(_mac["y"]) + 1.8, bp.y)
		_balon_t = 2.5


func _top_yakin() -> bool:
	if _disari.is_empty() or not bool(_disari["yer"]) or bool(_disari["geri"]) or w.main.car.driving or _icerde():
		return false
	var tp: Vector3 = _top_dunya()
	var pm: Vector2 = w.main.player.position / PX
	return Vector2(tp.x, tp.z).distance_to(pm) < 3.0


# ---------- v278 maç sonu tartışması ----------
func _kavga_basla() -> void:
	var ta: Array = [[], []]
	for o in _oyuncu:
		var od: Dictionary = o
		if not bool(od["kaleci"]):
			(ta[int(od["tak"])] as Array).append(od)
	if (ta[0] as Array).is_empty() or (ta[1] as Array).is_empty():
		return
	var a: Dictionary = (ta[0] as Array)[_rng.randi() % (ta[0] as Array).size()]
	var b: Dictionary = (ta[1] as Array)[_rng.randi() % (ta[1] as Array).size()]
	var W: float = float(_mac["W"])
	var L: float = float(_mac["L"])
	var m: Vector2 = Vector2(_rng.randf_range(-W * 0.2, W * 0.2), _rng.randf_range(-L * 0.12, L * 0.12))
	_kavga = {"a": a, "b": b, "m": m, "t": 0.0, "i": 0}
	_top_v = Vector2.ZERO
	_disari = {}


func _kavga_adim(delta: float) -> void:
	var s: Dictionary = _mac
	var k: Dictionary = _kavga
	var m: Vector2 = k["m"]
	var al: Vector2 = s["al"]
	var aw: Vector2 = s["aw"]
	k["t"] = float(k["t"]) + delta
	var halka: int = 0
	for o in _oyuncu:
		var od: Dictionary = o
		var n: Node3D = od["n"]
		var p: Vector2 = od["p"]
		var hedef: Vector2 = p
		var kip: String = "dur"
		var bak: Vector2 = m - p
		if is_same(od, k["a"]):
			hedef = m + Vector2(-0.45, 0.0)
			kip = "konus"
			bak = Vector2(1.0, 0.0)
		elif is_same(od, k["b"]):
			hedef = m + Vector2(0.45, 0.0)
			kip = "konus"
			bak = Vector2(-1.0, 0.0)
		elif not bool(od["kaleci"]):
			var ac: float = float(halka) / 6.0 * TAU + 0.4
			hedef = m + Vector2(cos(ac), sin(ac)) * (2.1 + 0.35 * float(halka % 2))
			halka += 1
		var dv: Vector2 = hedef - p
		if dv.length() > 0.25:
			p += dv.normalized() * minf(2.6 * delta, dv.length())
			kip = "kos" if dv.length() > 3.0 else "yuru"
			bak = dv
		od["p"] = p
		od["kip"] = kip
		if is_instance_valid(n):
			var wp: Vector2 = _dunya(s, p)
			n.position = Vector3(wp.x, TR3.at(wp.x, wp.y), wp.y)
			var wb: Vector2 = al * bak.y + aw * bak.x
			if wb.length_squared() > 0.0001:
				n.rotation.y = lerp_angle(n.rotation.y, atan2(-wb.x, -wb.y), clampf(delta * 8.0, 0.0, 1.0))
			KR.poz(od["d"], kip, _an, float(od["sd"]))
	# sırayla laf atışması (balon iki tartışan arasında gidip gelir)
	if float(k["t"]) > 2.0 and _balon != null and _balon_t <= 0.0:
		var i: int = int(k["i"])
		k["i"] = i + 1
		var kim: Dictionary = k["a"] if i % 2 == 0 else k["b"]
		var bp: Vector2 = _dunya(s, kim["p"])
		_balon.text = String(KAVGA_SOZ[(i * 3 + int(_skor[0])) % KAVGA_SOZ.size()])
		_balon.position = Vector3(bp.x, float(s["y"]) + 2.3, bp.y)
		_balon_t = 2.4


func _kavga_bitir(k: String) -> void:
	_kavga = {}
	match k:
		"ayir":
			Game.advance_minutes(4)
			Game.apply_fx({"amir": 1, "vicdan": 1})
			Game.toast.emit(KAVGA_AYIR)
		"sahip":
			Game.advance_minutes(3)
			Game.apply_fx({"esnaf": 1})
			Game.toast.emit(KAVGA_SAHIP)
		_:
			Game.advance_minutes(8)
			Game.toast.emit(KAVGA_BIRAK)
	if _balon != null:
		_balon.text = "\"Tamam, el sıkışalım.\""
		_balon_t = 2.5


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	for e in _sahalar:
		var s: Dictionary = e
		var d: Vector2 = pm - (s["c"] as Vector2)
		var u: float = absf(d.dot(s["al"] as Vector2))
		var v: float = absf(d.dot(s["aw"] as Vector2))
		var dis: Vector2 = s["dis"]
		var ex: float = maxf(u - dis.x * 0.5, v - dis.y * 0.5)
		if ex > -1.5 and ex < 3.0:
			return s
	return {}


func hud_prompt() -> Dictionary:
	if _top_yakin():
		return {"prompt": "Top çitin dışına kaçtı", "prompt_sub": "E: topu geri at", "prompt_key": "E"}
	var s: Dictionary = _yakin()
	if s.is_empty():
		return {}
	if not _kavga.is_empty() and String(s["id"]) == String(_mac.get("id", "")):
		return {"prompt": "Maç sonu tartışması", "prompt_sub": "E: araya gir · saha sahibi · bırak", "prompt_key": "E"}
	if is_same(s, _mac) or (not _mac.is_empty() and String(s["id"]) == String(_mac["id"])):
		return {"prompt": "%s — maç var (%d-%d)" % [String(s["ad"]), int(_skor[0]), int(_skor[1])], "prompt_sub": "E: izle · eksik var mı? · gürültü", "prompt_key": "E"}
	return {}


func key_e() -> bool:
	if _top_yakin():
		_top_geri(true)
		return true
	var s: Dictionary = _yakin()
	if s.is_empty() or _mac.is_empty() or String(s["id"]) != String(_mac["id"]):
		return false
	if not _kavga.is_empty():
		w.main.menu.open("Maç bitmek üzere, skor %d-%d. Ortada iki oyuncu burun buruna; ötekiler halka olmuş, kimi ayırmaya, kimi dinlemeye geliyor. Konu: son pozisyon." % [int(_skor[0]), int(_skor[1])],
			[{"t": "Araya gir, ayır", "cb": func() -> void: _kavga_bitir("ayir")},
			{"t": "Saha sahibini çağır", "cb": func() -> void: _kavga_bitir("sahip")},
			{"t": "Karışma, kendi aralarında çözsünler", "cb": func() -> void: _kavga_bitir("birak")}])
		return true
	var id: String = String(s["id"])
	var ops: Array = [{"t": "Maçı izle (15 dk)", "cb": _izle}]
	if int(Game.flags.get("saha_kale_" + id, -1)) != Game.day:
		ops.append({"t": "\"Eksik var mı?\" — kaleye geç", "cb": func() -> void: _kale(id)})
	var h: float = Game.hour()
	if h >= 23.0 or h < 1.0:
		ops.append({"t": "Gece gürültüsü: maçı bitirt", "cb": func() -> void: _sikayet(id)})
	var kac: String = "5'e 5" if bool(s["kucuk"]) else "7'ye 7"
	w.main.menu.open("Çitin ardında %s maç; skor %d-%d. Kenarda yedekler, çitin dibinde su şişeleri, birisi \"Pas veeer!\" diye bağırıyor." % [kac, int(_skor[0]), int(_skor[1])], ops)
	return true


func _izle() -> void:
	Game.advance_minutes(15)
	_skor[_rng.randi() % 2] = int(_skor[_rng.randi() % 2]) + 1
	_tabela_yaz()
	Game.toast.emit(String(IZLE[_rng.randi() % IZLE.size()]) + " (Skor %d-%d)" % [int(_skor[0]), int(_skor[1])])


func _kale(id: String) -> void:
	Game.flags["saha_kale_" + id] = Game.day
	Game.advance_minutes(30)
	Game.energy = clampi(int(Game.energy) - 12, 0, 100)
	Game.stats_changed.emit()
	Game.toast.emit(String(KALE[_rng.randi() % KALE.size()]))


func _sikayet(id: String) -> void:
	Game.flags["saha_kapat_" + id] = Game.day
	Game.advance_minutes(5)
	Game.apply_fx({"amir": 1, "vicdan": -1})
	Game.toast.emit(SIKAYET)
	_anah = ""
	_t = 0.0

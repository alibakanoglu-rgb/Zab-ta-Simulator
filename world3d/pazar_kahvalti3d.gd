extends Node3D
# v282 D10b haftalık ritim "Pazar sabahı kahvaltı salonları" (detay defteri §3): hafta sonu kaldırıma taşan kahvaltı.
#  * Pazar 09.00-12.30 (Cumartesi 09.30-11.30 daha sakin): adı Kafe / Kahvaltı / Börek / Pastane / Lokanta / Simit /
#    Fırın / Starkahve geçen yemek-kahve mekânlarından oyuncuya en yakın olanın (90 m) önünde kaldırıma taşmış masalar.
#    Çay bahçeleri (kendi iç sahnesi var), internet kafe, kıraathane, nargile hariç.
#  * Masa başına 2-4 kişi ("masa" kipi, plastik sandalyede), masada serpme kahvaltı tabakları (domates, salatalık,
#    peynir, zeytin, bal, reçel, sucuklu yumurta tavası), çaydanlık ve ince belli bardaklar. Tepsili garson kapı ile
#    masalar arasında dolaşır. Pazar 09.30-12.00 kapının yanında sıra bekleyen aileler (havada sıra replikleri).
#    Kapıda "SERPME KAHVALTI" ayaklı pano.
#  * Yağmurda masalar içeri alınmış: dışarıda yalnız sıra (şemsiyeli, v281 semsiye_ek3d).
#  * E (masaların yanında): göz yum (Esnaf +1) / masaları duvara çektir (Amir +1, Vicdan +1 → masalar duvar dibine,
#    en çok 3) / tutanak: kaldırım işgali (Amir +2, Esnaf −1, Vicdan −1 → 2 masa kalır) / sıraya kulak ver (laf) /
#    sen de otur (450 ₺, enerji +35, 40 dk; günde bir). Mekân başına günde bir denetim kararı.
# Bağlantı: world3d.gd → ek_etkilesim. KAPATMA: ENABLED = false → hafta sonu sabahları kahvaltıcı önleri eskisi gibi.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const SEM = preload("res://world3d/semsiye_ek3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const YAKIN_M: float = 90.0
const FIYAT: int = 450
const ANAHTAR: Array = ["Kafe", "Kahvalt", "Börek", "Pastane", "Lokanta", "Simit", "Fırın", "Starkahve", "Cafe"]
const HARIC: Array = ["Çay Bahçesi", "İnternet", "Kıraathane", "Nargile", "Okey", "PS"]
const AILE: Array = ["yaya_teyze_1", "yaya_amca_2", "yaya_genc_1", "beyaz_yaka_kadin", "yaya_amca_1", "yaya_teyze_3",
	"yaya_genc_2", "beyaz_yaka", "yaya_teyze_2", "yaya_hoduk_1", "yaya_amca_3", "yaya_genc_3"]
const SIRA_HAVUZ: Array = ["bebek_anne", "yaya_genc_2", "beyaz_yaka", "yaya_teyze_2", "fotografci", "yaya_amca_3",
	"kopekli_genc", "yaya_asosyal_1", "bebek_baba", "yaya_teyze_1"]
const SANDALYE: Array = [Color(0.92, 0.92, 0.9), Color(0.75, 0.15, 0.12), Color(0.15, 0.45, 0.3), Color(0.2, 0.3, 0.55)]
const TABAK: Array = [Color(0.85, 0.15, 0.1), Color(0.35, 0.6, 0.2), Color(0.96, 0.95, 0.9), Color(0.1, 0.1, 0.08),
	Color(0.9, 0.65, 0.15), Color(0.55, 0.1, 0.2), Color(0.95, 0.85, 0.55), Color(0.9, 0.45, 0.1)]
const SIRA_SATIR: Array = [
	["Kaç kişiyiz? — Beş. — Yarım saat.", "Geçen hafta da yarım saat dediniz!", "Geçen hafta da beştiniz abla."],
	["Rezervasyon yaptırmıştık...", "Pazar sabahı rezervasyon yok abi.", "Telefonda var dediniz!", "Telefondaki çocuk yeni başladı."],
	["Şu masa kalkıyor mu?", "Hesabı istedi ama çayı tazeledi.", "Çay tazelendi mi bitti o iş."],
	["Anne acıktım!", "Bak sucuk kokusu geliyor, az kaldı.", "Kokuyla doymuyorum!"],
]
const LAF: Array = [
	"Sıradaki aile garsona: \"Serpme kahvaltı iki kişilik ama dört kişi yeriz, değil mi?\" Garson: \"Abla her masa öyle diyor zaten.\"",
	"Masadaki genç, yumurtası soğurken tabakları on dakikadır yukarıdan fotoğraflıyor. Annesi: \"Oğlum yesene artık!\" — \"Anne ışık gitti, bir daha.\"",
	"Garson üçüncü kez \"Çaylar tazeleniyor!\" diye bağırıyor; aynı demlik, aynı çay, yalnız bardaklar değişiyor.",
	"Sıradaki amca: \"Bizim zamanımızda kahvaltı evde yapılırdı.\" Eşi: \"Bizim zamanımızda kahvaltıyı ben hazırlardım.\" Amca konuyu değiştirdi.",
	"Yandaki masada sucuklu yumurta krizi: \"Sucuk kızarsın.\" — \"Yumurta sulu kalsın.\" Tava ikisini birden yapamıyor, aile ikiye bölündü.",
	"Sırada bekleyen biri telefonla: \"Geldik geldik, beş dakikaya oturuyoruz.\" Önünde dört aile var. Beş dakika diyorsa beş dakikadır.",
]
const GOZ_YUM: Array = [
	"\"Pazar sabahı, öğlene toplarlar\" dedin. Garson bir bardak çay uzattı: \"Abi çay bizden, kaldırım sizden.\" Çayı almadın; garson bardağı yine de pervaza koydu. (Esnaf +1)",
	"Göz yumdun. Mekân sahibi kapıdan el salladı: \"Haftaya pazartesi hepsini içeri alıyoruz abi, söz!\" Haftaya pazartesi zaten kimse dışarıda oturmuyor. (Esnaf +1)",
]
const GERI: String = "Masaları duvara çektirdin; kaldırımda bir bebek arabası geçecek kadar yer açıldı. Garson söylene söylene sandalyeleri sıkıştırdı: \"Abi şimdi de dirsekler çarpışıyor.\" Bebek arabalı bir anne geçerken teşekkür etti. (Amir +1, Vicdan +1)"
const TUTANAK: String = "Tutanak tuttun: kaldırım işgali, izinsiz açık alan. İki masa içeri alındı; dışarıda oturanlar sana bir süre sucuk bakışı attı. Sıra uzadı ama kimse kahvaltısından vazgeçmedi. (Amir +2, Esnaf −1, Vicdan −1)"
const BAK: String = "Kahvaltıcının önü bugün denetlendi; garson seni görünce sandalyeleri refleksle duvara yaklaştırıyor."
const OTUR: String = "Köşede boş bir tabure buldun, ilişip serpme kahvaltının yarısını yedin: yirmi iki tabak, iki yumurta, sınırsız çay. Garson: \"Zabıta abiye ballı kaymak ekstra.\" Ekstra hesaba yazıldı. (Enerji +35, %d ₺)"

var w = null
var _root: Node3D = null
var _adaylar: Array = []                     # [venue, a, f, r]
var _key: String = ""
var _aktif: String = ""
var _v: Dictionary = {}
var _kisiler: Array = []                     # [d, kip, sd]
var _masa_p: Vector2 = Vector2(1e9, 1e9)
var _garson: Dictionary = {}                 # {d, n, yol: [Vector2], i, p, bekle}
var _sira_lbl: Label3D = null
var _sira_satir: Array = []
var _t: float = 0.0
var _an: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 6062


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


static func uygun(v: Dictionary) -> bool:
	var c: String = String(v.get("c", ""))
	if c != "yemek" and c != "kahve":
		return false
	var n: String = String(v.get("n", ""))
	for h in HARIC:
		if n.contains(String(h)):
			return false
	for a in ANAHTAR:
		if n.contains(String(a)):
			return true
	return false


func _listele() -> void:
	var k: String = "%s|%d" % [Game.region, Game.venues.size()]
	if k == _key:
		return
	_key = k
	_adaylar.clear()
	if w.mekan == null or not w.mekan.has_method("_cerceve"):
		return
	for v in Game.venues:
		if not uygun(v):
			continue
		var c: Dictionary = w.mekan._cerceve(v)
		_adaylar.append([v, c["a"], c["f"], c["r"]])


func _faz() -> String:
	var h: float = Game.hour()
	var g: int = Game.weekday()
	if g == 6 and h >= 9.0 and h < 12.5:
		return "pazar"
	if g == 5 and h >= 9.5 and h < 11.5:
		return "cmt"
	return ""


func _mod() -> String:
	var ak: String = "kahvalti_%d" % int(_v.get("id", 0))
	if int(Game.flags.get(ak, -1)) != Game.day:
		return ""
	return String(Game.flags.get(ak + "_k", ""))


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	_garson_adim(delta)
	if _sira_lbl != null and is_instance_valid(_sira_lbl) and not _sira_satir.is_empty():
		var tx: String = String(_sira_satir[int(_an / 3.4) % _sira_satir.size()])
		if _sira_lbl.text != tx:
			_sira_lbl.text = tx
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var faz: String = _faz()
	if faz == "" or _icerde():
		if _aktif != "":
			_temizle()
		return
	_listele()
	var pm: Vector2 = w.main.player.position / PX
	var en: float = YAKIN_M
	var sec: Array = []
	for c in _adaylar:
		var d: float = (c[1] as Vector2).distance_to(pm)
		if d < en:
			en = d
			sec = c
	if sec.is_empty():
		if _aktif != "":
			_temizle()
		return
	var v: Dictionary = sec[0]
	_v = v
	var sira_var: bool = faz == "pazar" and Game.hour() >= 9.5 and Game.hour() < 12.0
	var anahtar: String = "%d|%s|%d|%s|%s|%s" % [int(v.get("id", 0)), faz, Game.day, _mod(), str(_yagmur()), str(sira_var)]
	if anahtar != _aktif:
		_temizle()
		_aktif = anahtar
		_kur(sec, faz, sira_var)


func _temizle() -> void:
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_kisiler.clear()
	_garson = {}
	_sira_lbl = null
	_sira_satir = []
	_aktif = ""
	_masa_p = Vector2(1e9, 1e9)


func _bos_yer(p: Vector2) -> bool:
	var tt: int = Game.tile_type(p * PX)
	return tt == 1 or tt == 2 or tt == 4


func _kur(c: Array, faz: String, sira_var: bool) -> void:
	_root = Node3D.new()
	_root.name = "PazarKahvalti"
	add_child(_root)
	var a: Vector2 = c[1]
	var f: Vector2 = c[2]                     # mekâna doğru (cepheye dik); sokak −f yönünde
	var r: Vector2 = c[3]
	var id: int = int(_v.get("id", 0))
	var rr: RandomNumberGenerator = RandomNumberGenerator.new()
	rr.seed = id * 733 + Game.day * 7
	var mod: String = _mod()
	var yagmur: bool = _yagmur()
	var adet: int = 4 if faz == "pazar" else 2
	var uzak: float = 1.55
	if mod == "geri":
		adet = mini(adet, 3)
		uzak = 0.95
	elif mod == "tutanak":
		adet = mini(adet, 2)
	if yagmur:
		adet = 0
	var renk: Color = SANDALYE[id % SANDALYE.size()]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cam: SurfaceTool = SurfaceTool.new()
	cam.begin(Mesh.PRIMITIVE_TRIANGLES)
	var masalar: Array = []
	var yari: float = float(adet - 1) * 0.5
	for i in adet:
		var m: Vector2 = a - f * uzak + r * ((float(i) - yari) * 1.95)
		if not _bos_yer(m) or not _bos_yer(m - f * 0.6):
			continue
		masalar.append(m)
		_masa(st, cam, m, f, r, renk, rr, i, uzak)
	if not masalar.is_empty():
		var top: Vector2 = Vector2.ZERO
		for m in masalar:
			top += m
		_masa_p = top / float(masalar.size())
	else:
		_masa_p = a - f * 1.2
	# ayaklı pano (kapının öbür yanında)
	var pano_p: Vector2 = a - f * 0.75 - r * (yari * 1.95 + 1.3)
	if _bos_yer(pano_p):
		_pano(st, pano_p, f, r)
	_mesh(st, 45.0, false)
	_mesh(cam, 25.0, true)
	# garson: kapıdan masalara tur
	if not masalar.is_empty():
		var yol: Array = [a - f * 0.35]
		for m in masalar:
			yol.append((m as Vector2) + r * 0.975 - f * 0.2)
			yol.append(a - f * 0.35)
		_garson_kur(yol)
	# sıra: kapının sağ yanında, cepheye paralel
	if sira_var:
		var n: int = 3 + rr.randi() % 3
		var s0: float = yari * 1.95 + 1.6
		if mod == "tutanak":
			n += 2                              # masalar içeri alındı, sıra uzadı
		for k in n:
			var sp: Vector2 = a - f * 0.55 + r * (s0 + float(k) * 0.72)
			if not _bos_yer(sp):
				break
			var kip: String = ["tel", "dur", "konus", "dur"][(k + id) % 4]
			var bak: Vector2 = -r
			if kip == "konus" and k > 0:
				bak = (-r + f * 0.3).normalized()
			_kisi(String(SIRA_HAVUZ[(k + id + Game.day) % SIRA_HAVUZ.size()]), sp, bak, kip, float(k) * 1.3 + rr.randf(), true)
		var lp: Vector2 = a - f * 0.55 + r * (s0 + 0.9)
		var lb: Label3D = Label3D.new()
		lb.font = FONT
		lb.font_size = 40
		lb.pixel_size = 0.006
		lb.outline_size = 10
		lb.modulate = Color(1.0, 0.97, 0.85)
		lb.outline_modulate = Color(0.1, 0.06, 0.03, 0.9)
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.width = 480.0
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.visibility_range_end = 28.0
		lb.position = Vector3(lp.x, TR3.at(lp.x, lp.y) + 2.35, lp.y)
		_root.add_child(lb)
		_sira_lbl = lb
		_sira_satir = SIRA_SATIR[(id + Game.day) % SIRA_SATIR.size()]


# Masa (0,8 m kare, 0,74 m), çevresinde 2-4 sandalye + oturanlar, üstünde serpme kahvaltı.
func _masa(st: SurfaceTool, cam: SurfaceTool, m: Vector2, f: Vector2, r: Vector2, renk: Color, rr: RandomNumberGenerator, i: int, uzak: float) -> void:
	var y0: float = TR3.at(m.x, m.y)
	var o: Vector3 = Vector3(m.x, y0, m.y)
	VM.box(st, o + Vector3(0.0, 0.73, 0.0), Vector3(0.84, 0.03, 0.84), Color(0.95, 0.95, 0.93))
	VM.box(st, o + Vector3(0.0, 0.745, 0.0), Vector3(0.86, 0.004, 0.86), Color(0.85, 0.2, 0.18) if i % 2 == 0 else Color(0.25, 0.4, 0.7))   # örtü
	for sx in [-0.36, 0.36]:
		for sz in [-0.36, 0.36]:
			VM.box(st, o + Vector3(sx, 0.36, sz), Vector3(0.04, 0.72, 0.04), Color(0.9, 0.9, 0.88))
	# serpme kahvaltı: 3x3 küçük tabak + ortada tava
	for k in 9:
		if k == 4:
			continue
		var gx: float = (float(k % 3) - 1.0) * 0.22
		var gz: float = (float(k / 3) - 1.0) * 0.22
		var tp: Vector3 = o + Vector3(gx, 0.76, gz)
		VM.box(st, tp, Vector3(0.15, 0.015, 0.15), Color(0.97, 0.97, 0.97))
		VM.box(st, tp + Vector3(0.0, 0.017, 0.0), Vector3(0.09, 0.02, 0.09), TABAK[(k + i * 3 + rr.randi() % 3) % TABAK.size()])
	VM.box(st, o + Vector3(0.0, 0.77, 0.0), Vector3(0.2, 0.03, 0.2), Color(0.12, 0.12, 0.12))   # sahan
	VM.box(st, o + Vector3(0.0, 0.79, 0.0), Vector3(0.14, 0.01, 0.14), Color(0.95, 0.8, 0.25))   # yumurta
	VM.box(st, o + Vector3(0.03, 0.795, 0.02), Vector3(0.05, 0.012, 0.05), Color(0.6, 0.12, 0.08))   # sucuk
	# sandalyeler + oturanlar
	var kisi: int = 2 + rr.randi() % 3
	var yonler: Array = [r, -r, -f, f]
	for s in kisi:
		var dv: Vector2 = yonler[s]
		if s == 3 and (uzak < 1.2 or not _bos_yer(m + f * 0.75)):
			continue
		var sp: Vector2 = m + dv * 0.62
		var yuz: Vector2 = -dv
		var sy: float = TR3.at(sp.x, sp.y)
		var so: Vector3 = Vector3(sp.x, sy, sp.y)
		var d3: Vector3 = Vector3(dv.x, 0.0, dv.y)
		VM.box(st, so + Vector3(0.0, 0.44, 0.0), Vector3(0.42, 0.04, 0.42), renk)
		VM.box(st, so + d3 * 0.2 + Vector3(0.0, 0.68, 0.0), (d3 * 0.04).abs() + (Vector3(dv.y, 0.0, dv.x) * 0.42).abs() + Vector3(0.0, 0.44, 0.0), renk)
		for q in [Vector2(-0.17, -0.17), Vector2(0.17, -0.17), Vector2(-0.17, 0.17), Vector2(0.17, 0.17)]:
			VM.box(st, so + Vector3(q.x, 0.21, q.y), Vector3(0.035, 0.42, 0.035), renk.darkened(0.15))
		_oturt(String(AILE[(s + i * 3 + int(_v.get("id", 0)) + Game.day) % AILE.size()]), Vector3(sp.x, sy + 0.47, sp.y), yuz, float(s) * 1.7 + float(i) * 0.8)
		# kişinin önünde çay bardağı (amber, yarı saydam)
		var bp: Vector2 = m + dv * 0.3 + Vector2(dv.y, dv.x) * 0.12
		VM.box(cam, Vector3(bp.x, y0 + 0.795, bp.y), Vector3(0.045, 0.08, 0.045), Color(0.75, 0.3, 0.08, 0.8))
	# çaydanlık (masa köşesinde)
	var cp: Vector2 = m + (r + f) * 0.3
	VM.box(st, Vector3(cp.x, y0 + 0.83, cp.y), Vector3(0.14, 0.16, 0.14), Color(0.75, 0.76, 0.78))
	VM.box(st, Vector3(cp.x, y0 + 0.95, cp.y), Vector3(0.09, 0.09, 0.09), Color(0.8, 0.81, 0.83))


func _pano(st: SurfaceTool, p: Vector2, f: Vector2, r: Vector2) -> void:
	var y0: float = TR3.at(p.x, p.y)
	var o: Vector3 = Vector3(p.x, y0, p.y)
	var r3: Vector3 = Vector3(r.x, 0.0, r.y)
	var f3: Vector3 = Vector3(f.x, 0.0, f.y)
	VM.box(st, o + Vector3(0.0, 0.6, 0.0), (r3 * 0.62).abs() + (f3 * 0.06).abs() + Vector3(0.0, 1.0, 0.0), Color(0.12, 0.14, 0.12))   # kara tahta
	VM.box(st, o + Vector3(0.0, 1.13, 0.0), (r3 * 0.68).abs() + (f3 * 0.08).abs() + Vector3(0.0, 0.06, 0.0), Color(0.45, 0.3, 0.15))   # çerçeve
	var lb: Label3D = Label3D.new()
	lb.text = "SERPME\nKAHVALTI\n%d ₺\nÇAY SINIRSIZ" % FIYAT
	lb.font = FONT
	lb.font_size = 24
	lb.pixel_size = 0.0045
	lb.outline_size = 0
	lb.modulate = Color(0.98, 0.95, 0.8)
	var lp: Vector2 = p - f * 0.045
	lb.position = Vector3(lp.x, y0 + 0.68, lp.y)
	lb.rotation.y = atan2(-f.x, -f.y)
	lb.visibility_range_end = 22.0
	_root.add_child(lb)


func _mesh(st: SurfaceTool, menzil: float, saydam: bool) -> void:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.6 if saydam else 0.85
	if saydam:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = menzil
	_root.add_child(mi)


func _oturt(ad: String, hip: Vector3, yuz: Vector2, sd: float) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var b: Basis = Basis(Vector3.UP, atan2(-yuz.x, -yuz.y))
	nd.transform = Transform3D(b, hip - b * Vector3(d["hips0"]))
	_kisiler.append([d, "masa", sd])


func _kisi(ad: String, p: Vector2, bak: Vector2, kip: String, sd: float, semsiye: bool) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	var b: Vector2 = bak.normalized() if bak.length() > 0.01 else Vector2(0, 1)
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])
	if semsiye:
		SEM.tak(nd, int(sd * 19.0) + int(p.x * 3.0), w)


# ---------- garson ----------
func _garson_kur(yol: Array) -> void:
	var nd: Node3D = KR.yukle("cayci")
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var p0: Vector2 = yol[0]
	nd.position = Vector3(p0.x, TR3.at(p0.x, p0.y), p0.y)
	_garson = {"d": d, "n": nd, "yol": yol, "i": 1, "p": p0, "bekle": 1.5}


func _garson_adim(delta: float) -> void:
	if _garson.is_empty():
		return
	var n: Node3D = _garson["n"]
	if not is_instance_valid(n):
		_garson = {}
		return
	var d: Dictionary = _garson["d"]
	var bekle: float = float(_garson["bekle"])
	if bekle > 0.0:
		_garson["bekle"] = bekle - delta
		d["yuru"] = false
		KR.poz(d, "tepsi", _an, 0.7)
		return
	var yol: Array = _garson["yol"]
	var i: int = int(_garson["i"]) % yol.size()
	var hedef: Vector2 = yol[i]
	var p: Vector2 = _garson["p"]
	var fark: Vector2 = hedef - p
	var adim: float = 1.05 * delta
	if fark.length() <= adim:
		p = hedef
		_garson["i"] = i + 1
		_garson["bekle"] = randf_range(1.8, 3.5) if i % 2 == 1 else randf_range(1.0, 2.0)
	else:
		p += fark.normalized() * adim
		n.rotation.y = atan2(-fark.x, -fark.y)
	_garson["p"] = p
	n.position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	d["yuru"] = true
	KR.poz(d, "tepsi", _an, 0.7)


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or _aktif == "" or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var pm: Vector2 = w.main.player.position / PX
	return pm.distance_to(_masa_p) < 5.0


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	if _yagmur():
		return {"prompt": "%s önünde kahvaltı sırası" % String(_v.get("n", "Kahvaltıcı")), "prompt_sub": "E: sıraya kulak ver · sen de otur", "prompt_key": "E"}
	return {"prompt": "Kaldırıma taşan hafta sonu kahvaltısı", "prompt_sub": "E: göz yum · duvara çektir · tutanak · otur", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var mod: String = _mod()
	var ops: Array = []
	if mod == "" and not _yagmur():
		ops.append({"t": "Göz yum (hafta sonu sabahı)", "cb": _karar.bind("goz")})
		ops.append({"t": "Masaları duvara çektir, yaya yolu açılsın", "cb": _karar.bind("geri")})
		ops.append({"t": "Tutanak: kaldırım işgali", "cb": _karar.bind("tutanak")})
	elif mod != "":
		ops.append({"t": "Kaldırıma bak", "cb": _bak})
	ops.append({"t": "Sıraya kulak ver", "cb": _laf})
	if int(Game.flags.get("kahvalti_yedi", -1)) != Game.day:
		ops.append({"t": "Sen de otur: serpme kahvaltı (%d ₺, 40 dk)" % FIYAT, "cb": _otur})
	var bas: String = "%s: kaldırımda masalar, tabak tabak serpme kahvaltı, kapıda sıra. Yayalar masaların arasından yan yan geçiyor." % String(_v.get("n", "Kahvaltıcı"))
	if _yagmur():
		bas = "%s: yağmur yüzünden masalar içeride; sıra kapının önünde şemsiyelerin altında bekliyor." % String(_v.get("n", "Kahvaltıcı"))
	w.main.menu.open(bas, ops)
	return true


func _karar(k: String) -> void:
	var ak: String = "kahvalti_%d" % int(_v.get("id", 0))
	Game.flags[ak] = Game.day
	Game.flags[ak + "_k"] = k
	match k:
		"goz":
			Game.advance_minutes(2)
			Game.esnaf += 1
			Game.toast.emit(String(GOZ_YUM[_rng.randi() % GOZ_YUM.size()]))
		"geri":
			Game.advance_minutes(6)
			Game.amir += 1
			Game.vicdan += 1
			Game.stat("uyari")
			Game.toast.emit(GERI)
		"tutanak":
			Game.advance_minutes(10)
			Game.stat("denetim")
			Game.stat("ceza")
			Game.amir += 2
			Game.esnaf -= 1
			Game.vicdan -= 1
			Game.toast.emit(TUTANAK)
	Game.stats_changed.emit()
	_aktif = "yenile"                       # bir sonraki tikte sahne yeni düzenle kurulur


func _bak() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(BAK)


func _laf() -> void:
	Game.advance_minutes(2)
	Game.toast.emit(String(LAF[_rng.randi() % LAF.size()]))


func _otur() -> void:
	if Game.money < FIYAT:
		Game.toast.emit("Cüzdan %s ₺. Garson: \"Abi yarım porsiyon diye bir şey yok, serpme serpilir.\" Simitçiye yöneldin." % Game.fmt(Game.money))
		return
	Game.money -= FIYAT
	Game.stat("harcama", FIYAT)
	Game.flags["kahvalti_yedi"] = Game.day
	Game.energy = mini(100, Game.energy + 35)
	Game.advance_minutes(40)
	Game.stats_changed.emit()
	Game.toast.emit(OTUR % FIYAT)

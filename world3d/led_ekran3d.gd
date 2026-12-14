extends Node3D
# v209 D-REKLAM2 (e): Kavşaklarda belediyenin kayan yazılı LED ekranı.
#  * Oyuncunun 120 m çevresindeki cadde kavşaklarından (3+ yöne cadde) bazılarının köşe kaldırımında 4 m'lik direğe
#    asılı 2.6 x 0.9 m siyah çerçeveli ekran; iki yüzünde kehribar renkli kayan yazı: saat, hava, belediye duyuruları
#    ("Çöplerinizi 19.00-23.00 arası çıkarınız", "Kaldırım yayanındır", "Zabıta Alo 153"...). Gece ekran parlar.
#  * 48 m'lik hücre başına en fazla bir ekran, hücrelerin ~%40'ında; en fazla 5 ekran. Yazı yalnız 70 m içindekilerde akar.
#  * Çarpışma: Game "led_ekran" (direk). 50 m yürüyünce yeniden kurulur.
# v365 D-OLAY2 kalan "LED ekran panelinin kendi parlaklığı": her ekran paneli kendi ağı + kendi malzemesiyle çizilir;
#  elektrik kesintisinde yalnız yazı değil panelin kehribar parıltısı da söner (koyu cam), elektrik gelince 1,2 sn'lik
#  titreşimle yeniden yanar. KAPATMA (yalnız bu): PANEL_SONER = false (eski paylaşılan malzeme).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")   # v249
static var ISIKLAR: Array = []              # v264: [Vector3 ekran merkezi (dünya), yükseklik (yerden), Vector2 p] (islak_yansima3d okur)
const PX: float = 8.0
const T_STREET: int = 1
const T_PLAZA: int = 2
const T_ROAD: int = 5
const R_KUR: float = 120.0
const YENILE_M: float = 50.0
const EN_COK: int = 5
const PANEL_SONER: bool = true             # v365
const PENCERE: int = 24
const DUYURU: Array = ["ÇÖPLERİNİZİ 19.00-23.00 ARASI ÇIKARINIZ", "KALDIRIM YAYANINDIR, ARACINIZI KALDIRIMA PARK ETMEYİNİZ",
	"ZABITA ALO 153", "HAFTA SONU SEMT PAZARI KURULACAKTIR", "SALI 10.00-16.00 PLANLI SU KESİNTİSİ",
	"BELEDİYE KONSERVATUVARI KAYITLARI BAŞLADI", "SOKAK HAYVANLARININ SU KAPLARINI TEMİZ TUTALIM",
	"ŞEHRİMİZİ BİRLİKTE TEMİZ TUTALIM", "TOPLU TAŞIMAYI TERCİH EDİNİZ", "YAYA GEÇİDİNDE ÖNCELİK YAYANINDIR",
	"KÜLTÜR MERKEZİNDE BU AKŞAM: KARAGÖZ İLE HACİVAT", "YAĞIŞLI HAVALARDA SÜRÜCÜLERİMİZİN DİKKATİNE"]

var w = null
var _t: float = 0.12   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _kay_t: float = 0.0
var _ofs: int = 0
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _root: Node3D = null
var _mat: StandardMaterial3D = null
var _ekran_mat: StandardMaterial3D = null
var _ekranlar: Array = []                    # {p: Vector2, lb: [Label3D, Label3D], sira: int}
var _metin: String = ""
var _metin_dk: int = -1


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.5
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ekran_mat = StandardMaterial3D.new()
	_ekran_mat.albedo_color = Color(0.04, 0.03, 0.02)
	_ekran_mat.emission_enabled = true
	_ekran_mat.emission = Color(0.25, 0.12, 0.02)
	_ekran_mat.emission_energy_multiplier = 0.6
	_ekran_mat.cull_mode = BaseMaterial3D.CULL_DISABLED


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null:
		return
	var me: Vector2 = w.main.player.position / PX
	_t -= delta
	if _t <= 0.0:
		_t = 2.0
		if me.distance_to(_merkez) > YENILE_M:
			_kur(me)
		_metni_guncelle()
	if _ekranlar.is_empty():
		return
	_kay_t -= delta
	if _kay_t > 0.0:
		return
	_kay_t = 0.14
	_ofs += 1
	var nk: float = float(w.night_k) if w.get("night_k") != null else 0.0
	_ekran_mat.emission_energy_multiplier = 0.5 + 1.2 * nk
	if PANEL_SONER:
		_panel_isik(0.5 + 1.2 * nk)
	var L: int = _metin.length()
	if L == 0:
		return
	for e in _ekranlar:
		var p: Vector2 = e["p"]
		if p.distance_to(me) > 70.0:
			continue
		if EKES.karanlik(p) or float(e.get("yan", 0.0)) > 0.0:                    # v249 elektrik kesintisinde ekran söner
			if String((e["lb"][0] as Label3D).text) != "":
				for lb in e["lb"]:
					(lb as Label3D).text = ""
			continue
		var bas: int = (_ofs + int(e["sira"]) * 17) % L
		var s: String = (_metin + _metin).substr(bas, PENCERE)
		for lb in e["lb"]:
			(lb as Label3D).text = s


func _metni_guncelle() -> void:
	var dk: int = int(Game.hour() * 60.0)
	if dk == _metin_dk and _metin != "":
		return
	_metin_dk = dk
	var hava: String = "AÇIK"
	if w.main.get("weather") != null and bool(w.main.weather.raining):
		hava = "YAĞMURLU, ŞEMSİYENİZİ UNUTMAYINIZ"
	var parca: Array = ["SAAT %02d:%02d" % [dk / 60 % 24, dk % 60], "HAVA %s" % hava]
	var gun: int = Game.day
	for i in range(4):
		parca.append(String(DUYURU[(gun * 3 + i * 5 + dk / 30) % DUYURU.size()]))
	_metin = "   •   ".join(PackedStringArray(parca)) + "   •   "


func _kur(me: Vector2) -> void:
	_merkez = me
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_ekranlar.clear()
	ISIKLAR.clear()
	_root = Node3D.new()
	_root.name = "LedEkran"
	add_child(_root)
	var c = w.city
	var t0: Vector2i = Vector2i(int(floor((me.x - R_KUR) / 6.0)), int(floor((me.y - R_KUR) / 6.0)))
	var t1: Vector2i = Vector2i(int(floor((me.x + R_KUR) / 6.0)), int(floor((me.y + R_KUR) / 6.0)))
	var hucre: Dictionary = {}
	var aday: Array = []
	for ty in range(t0.y, t1.y + 1):
		for tx in range(t0.x, t1.x + 1):
			if int(c.t_at(tx, ty)) != T_ROAD:
				continue
			var yol: int = 0
			for nv in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				if int(c.t_at(tx + nv.x, ty + nv.y)) == T_ROAD:
					yol += 1
			if yol < 3:
				continue
			var hk: Vector2i = Vector2i(tx / 8, ty / 8)
			if hucre.has(hk):
				continue
			if float(c._hash(hk.x * 13 + 7, hk.y * 17 + 3)) > 0.4:
				hucre[hk] = true
				continue
			# köşe kaldırımı: çapraz komşu sokak/meydan karosu
			for dg in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
				var kt: int = int(c.t_at(tx + dg.x, ty + dg.y))
				if kt == T_STREET or kt == T_PLAZA:
					var kav: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
					var kose: Vector2 = Vector2(float(tx + dg.x) * 6.0 + 3.0, float(ty + dg.y) * 6.0 + 3.0)
					var p: Vector2 = kose + (kav - kose).normalized() * 1.6
					hucre[hk] = true
					aday.append([p.distance_squared_to(me), p, (kav - p).normalized()])
					break
	aday.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var es: SurfaceTool = SurfaceTool.new()
	es.begin(Mesh.PRIMITIVE_TRIANGLES)
	var caps: Array = []
	for i in range(mini(EN_COK, aday.size())):
		var p2: Vector2 = aday[i][1]
		var n: Vector2 = aday[i][2]
		if PANEL_SONER:
			var es1: SurfaceTool = SurfaceTool.new()               # v365: panel başına ayrı ağ + malzeme
			es1.begin(Mesh.PRIMITIVE_TRIANGLES)
			_ekran(st, es1, p2, n, i)
			var pm: StandardMaterial3D = _ekran_mat.duplicate() as StandardMaterial3D
			var pmi: MeshInstance3D = MeshInstance3D.new()
			pmi.mesh = es1.commit()
			pmi.material_override = pm
			pmi.visibility_range_end = 160.0
			_root.add_child(pmi)
			var son: Dictionary = _ekranlar[_ekranlar.size() - 1]
			son["mat"] = pm
			son["kar"] = EKES.karanlik(p2)
			son["yan"] = 0.0
		else:
			_ekran(st, es, p2, n, i)
		caps.append([(p2 - Vector2(0.01, 0.0)) * PX, (p2 + Vector2(0.01, 0.0)) * PX, 0.16 * PX])
	Game.set_solids("led_ekran", caps)
	if _ekranlar.is_empty():
		return
	for pair in [[st, _mat], [es, _ekran_mat]]:
		if PANEL_SONER and pair[1] == _ekran_mat:
			continue                                           # v365: paneller ayrı çizildi
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = (pair[0] as SurfaceTool).commit()
		mi.material_override = pair[1]
		mi.visibility_range_end = 160.0
		_root.add_child(mi)


# Direk + ekran kutusu. Ekran düzlemi n'ye dik (yüzleri kavşağa ve arkaya bakar).
func _ekran(st: SurfaceTool, es: SurfaceTool, p: Vector2, n: Vector2, sira: int) -> void:
	var y: float = TR.at(p.x, p.y) + 0.15
	var yaw: float = atan2(n.x, n.y)
	var b: Basis = Basis(Vector3.UP, yaw)          # yerel +Z = n
	var o: Vector3 = Vector3(p.x, y, p.y)
	var gri: Color = Color(0.3, 0.31, 0.33)
	var siyah: Color = Color(0.05, 0.05, 0.06)
	_kutu(st, o, b, Vector3(0.0, 2.1, 0.0), Vector3(0.16, 4.2, 0.16), gri)
	_kutu(st, o, b, Vector3(0.0, 0.05, 0.0), Vector3(0.4, 0.1, 0.4), gri)
	_kutu(st, o, b, Vector3(0.0, 4.55, 0.0), Vector3(2.8, 1.05, 0.22), siyah)
	_kutu(st, o, b, Vector3(0.0, 5.12, 0.0), Vector3(2.9, 0.08, 0.3), gri)
	_kutu(es, o, b, Vector3(0.0, 4.55, 0.0), Vector3(2.6, 0.88, 0.24), Color(1, 1, 1))
	ISIKLAR.append([o + Vector3(0.0, 4.55, 0.0), 4.7, p])
	var lbs: Array = []
	for sd in [1.0, -1.0]:
		var lb: Label3D = Label3D.new()
		lb.font = FONT
		lb.font_size = 72
		lb.pixel_size = 0.0045
		lb.outline_size = 0
		lb.shaded = false
		lb.modulate = Color(1.0, 0.68, 0.12)
		lb.double_sided = false
		lb.width = 560.0
		lb.autowrap_mode = TextServer.AUTOWRAP_OFF
		lb.position = o + b * Vector3(0.0, 4.55, 0.125 * float(sd))
		lb.rotation.y = yaw if float(sd) > 0.0 else yaw + PI
		lb.visibility_range_end = 80.0
		_root.add_child(lb)
		lbs.append(lb)
	_ekranlar.append({"p": p, "lb": lbs, "sira": sira})


func _kutu(st: SurfaceTool, o: Vector3, b: Basis, c: Vector3, s: Vector3, col: Color) -> void:
	# yerel kutuyu dünya ağına yaz (VM.box eksen hizalı; burada dönük çizmek için köşeleri dönüştür)
	var h: Vector3 = s * 0.5
	var k: Array = []
	for i in range(8):
		var v: Vector3 = Vector3(h.x * (1.0 if (i & 1) != 0 else -1.0), h.y * (1.0 if (i & 2) != 0 else -1.0), h.z * (1.0 if (i & 4) != 0 else -1.0))
		k.append(o + b * (c + v))
	var yuz: Array = [[0, 2, 3, 1], [4, 5, 7, 6], [0, 1, 5, 4], [2, 6, 7, 3], [0, 4, 6, 2], [1, 3, 7, 5]]
	var nrm: Array = [Vector3(0, 0, -1), Vector3(0, 0, 1), Vector3(0, -1, 0), Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(1, 0, 0)]
	for f in range(6):
		var q: Array = yuz[f]
		var nn: Vector3 = b * (nrm[f] as Vector3)
		st.set_color(col)
		st.set_normal(nn)
		for idx in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(k[int(q[int(idx)])])


# v365: panelin parıltısı kesintide söner; elektrik gelince kısa titreşimle yanar (0,14 sn adımlarla çağrılır).
func _panel_isik(enerji: float) -> void:
	for e in _ekranlar:
		if not e.has("mat"):
			continue
		var pm: StandardMaterial3D = e["mat"]
		var kar: bool = EKES.karanlik(e["p"] as Vector2)
		if bool(e["kar"]) and not kar:
			e["yan"] = 1.2                                     # elektrik geldi: titreşim
		e["kar"] = kar
		if kar:
			pm.emission_energy_multiplier = 0.0
			pm.albedo_color = Color(0.02, 0.02, 0.025)
			continue
		var y: float = float(e["yan"])
		if y > 0.0:
			e["yan"] = maxf(0.0, y - 0.14)
			var ac: bool = (int(y * 20.0) % 3) != 0
			pm.emission_energy_multiplier = enerji * (0.9 if ac else 0.05)
		else:
			pm.emission_energy_multiplier = enerji
		pm.albedo_color = Color(0.04, 0.03, 0.02)

extends RefCounted
# v410 L1-b "Ramazan'da mahya, şerefe kandilleri":
#  * Her minarenin her şerefesinin korkuluğunda bir sıra küçük sıcak ampul (kandil): akşam ezanına doğru yanar, sabah
#    söner (cami_malzeme gece katsayısı). İstanbul'da büyük camilerin minareleri her gece böyle ışıklı görünür.
#  * Ramazan'da (takvimde 8 Şubat - 9 Mart 2027) iki minareli camilerde en yüksek iki minare arasına mahya gerilir:
#    sarkık ip üstünde ampul dizisi ve noktalı ışık yazısı ("RAMAZAN BEREKETTİR" gibi). Gerçek mahyalarda olduğu gibi
#    yazı iki minare arasının ortasında, alt şerefe hizasının biraz altında asılı durur.
#  * v413 kandil geceleri (Regaip 10 Aralık, Miraç 4 Ocak, Berat 22 Ocak, Kadir 5 Mart; Diyanet takvimi): şerefe
#    kandilleri daha parlak, mahya da gerilir ve "KANDİLİNİZ MÜBAREK" yazar (sığmazsa "MÜBAREK GECE").
# Bağlar: cami3d._minareler (şerefe noktaları), cami3d.build sonu (mahya), cami_malzeme.tick (gece/Ramazan).
# KAPATMA: ENABLED = false. Yalnız mahya: MAHYA_ON = false.

const ENABLED: bool = true
const MAHYA_ON: bool = true
const AMPUL: Color = Color(1.0, 0.78, 0.42)
const YAZILAR: Array = ["RAMAZAN BEREKETTİR", "HOŞ GELDİN RAMAZAN", "ORUÇ SABIRDIR", "PAYLAŞ", "SABIR", "İYİLİK",
	"KOMŞUNU UNUTMA", "SOFRAN BEREKETLİ OLSUN"]
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")

static var _mat: StandardMaterial3D = null
static var _mahya_mat: StandardMaterial3D = null
static var _serefe: Array = []         # cami3d build sırasında: [Vector3 yerel şerefe merkezi, yarıçap] (yalnız en üst şerefe)
static var _yazilar: Array = []        # Label3D (Ramazan dışında gizli)
static var _gece: float = 0.0


static func _hazirla() -> void:
	if _mat != null:
		return
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = AMPUL
	_mat.emission_enabled = true
	_mat.emission = AMPUL
	_mat.emission_energy_multiplier = 0.0
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mahya_mat = _mat.duplicate() as StandardMaterial3D


# cami3d.build başında: bu caminin şerefe listesini sıfırla.
static func basla() -> void:
	_serefe.clear()


# cami3d._minareler → LD.minaret ile aynı şerefe kotları. L: landmarks (yerel gövde koordinatı).
static func minare(L: Node3D, p: Vector3, h: float, r: float, serefe: int) -> void:
	if not ENABLED:
		return
	_hazirla()
	var shaft_h: float = h * 0.8
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var en_ust: float = 0.0
	for i in serefe:
		var y: float = shaft_h * (0.55 + 0.45 * float(i + 1) / float(serefe + 1)) if serefe > 1 else shaft_h * 0.82
		en_ust = maxf(en_ust, y)
		var rr: float = r * 1.72
		var n: int = 18
		for k in n:
			var a: float = TAU * float(k) / float(n)
			_kup(st, p + Vector3(cos(a) * rr, y + 1.22, sin(a) * rr), 0.16)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("keep", true)
	L.add_child(mi)
	_serefe.append([p + Vector3(0.0, en_ust, 0.0), r])


# cami3d._body sonunda (gövde yerel koordinatında, pivot'a taşınmadan önce): en uzak iki yüksek minare arasına mahya.
static func mahya(L: Node3D, ad: String) -> void:
	if not ENABLED or not MAHYA_ON or _serefe.size() < 2:
		return
	var a: Vector3 = Vector3.ZERO
	var b: Vector3 = Vector3.ZERO
	var en: float = 0.0
	for i in _serefe.size():
		for j in range(i + 1, _serefe.size()):
			var pa: Vector3 = (_serefe[i] as Array)[0]
			var pb: Vector3 = (_serefe[j] as Array)[0]
			var dd: float = Vector2(pa.x - pb.x, pa.z - pb.z).length()
			if dd > en:
				en = dd
				a = pa
				b = pb
	if en < 18.0:
		return
	var y: float = minf(a.y, b.y) - 1.0
	var u: Vector3 = Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
	var p0: Vector3 = Vector3(a.x, y, a.z) + u * 2.0
	var p1: Vector3 = Vector3(b.x, y, b.z) - u * 2.0
	var ln: float = Vector2(p1.x - p0.x, p1.z - p0.z).length()
	# sarkık taşıyıcı ip: zincir eğrisi yerine parabol (orta sehim ln * 0.06), üstünde 0,9 m arayla ampul
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = maxi(8, int(ln / 0.9))
	var seh: float = ln * 0.06
	for k in n + 1:
		var f: float = float(k) / float(n)
		var q: Vector3 = p0.lerp(p1, f) - Vector3(0.0, 4.0 * seh * f * (1.0 - f), 0.0)
		_kup(st, q, 0.2)
	var ip: MeshInstance3D = MeshInstance3D.new()
	ip.mesh = st.commit()
	ip.material_override = _mahya_mat
	ip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ip.set_meta("keep", true)
	ip.set_meta("mahya", true)
	L.add_child(ip)
	_yazilar.append(ip)
	# yazı: ipten sarkan ışık noktaları — Label3D (iki yüz, ikisi de okunur), boyu ~3,2 m
	var sec: Array = []
	for t0 in YAZILAR:
		if String(t0).length() * 1.9 <= ln * 0.85:
			sec.append(t0)
	if sec.is_empty():
		return
	var metin: String = String(sec[absi(hash(ad)) % sec.size()])
	var kan: String = metin
	for kt in ["KANDİLİNİZ MÜBAREK", "MÜBAREK GECE"]:
		if String(kt).length() * 1.9 <= ln * 0.85:
			kan = String(kt)
			break
	var orta: Vector3 = p0.lerp(p1, 0.5) - Vector3(0.0, seh + 3.0, 0.0)
	var yaw: float = atan2(u.x, u.z) - PI * 0.5      # Label3D +z yüzü ipe dik
	for yon in [0.0, PI]:
		var l: Label3D = Label3D.new()
		l.text = metin
		l.font = FONT
		l.font_size = 64
		l.pixel_size = 0.05
		l.modulate = Color(1.0, 0.86, 0.55)
		l.outline_size = 0
		l.double_sided = false
		l.position = orta
		l.rotation.y = yaw + float(yon)
		l.visibility_range_end = 900.0
		l.set_meta("keep", true)
		l.set_meta("ram", metin)
		l.set_meta("kan", kan)
		l.visible = (ramazan() or kandil() != "") and _gece > 0.25
		if kandil() != "" and not ramazan():
			l.text = kan
		L.add_child(l)
		_yazilar.append(l)


# cami_malzeme.tick (saniyede bir, gece katsayısı değişince).
static func tick(g: float) -> void:
	if _mat == null:
		return
	_gece = g
	var kn: bool = kandil() != ""
	_mat.emission_energy_multiplier = g * (4.2 if kn else 2.4)          # v413 kandil gecesi şerefeler daha parlak
	var ram: bool = ramazan()
	_mahya_mat.emission_energy_multiplier = g * 3.0 if (ram or kn) else 0.0
	var temiz: Array = []
	for n0 in _yazilar:
		if not is_instance_valid(n0):
			continue
		var nd: Node3D = n0 as Node3D
		nd.visible = (ram or kn) and g > 0.25
		var lb: Label3D = nd as Label3D
		if lb != null and lb.has_meta("kan"):
			lb.text = String(lb.get_meta("ram")) if ram else String(lb.get_meta("kan"))   # v413
		temiz.append(nd)
	_yazilar = temiz


# v413 Diyanet 2026-27 dinî günler: kandil geceleri (takvim ayı, gün) → ad. Kadir Gecesi Ramazan içinde.
const KANDILLER: Array = [[12, 10, "Regaip Kandili"], [1, 4, "Miraç Kandili"], [1, 22, "Berat Kandili"], [3, 5, "Kadir Gecesi"]]


static func kandil() -> String:
	var ay: int = (12 - 1 + Game.month() - 1) % 12 + 1
	var gun: int = Game.day_of_month()
	for k0 in KANDILLER:
		var k: Array = k0
		if int(k[0]) == ay and int(k[1]) == gun:
			return String(k[2])
	return ""


# Oyun takvimi (agac_ruzgar3d.takvim_ayi: oyun Aralık'ta başlar) → 2027 Ramazanı: 8 Şubat - 9 Mart.
static func ramazan() -> bool:
	var ay: int = (12 - 1 + Game.month() - 1) % 12 + 1
	var gun: int = Game.day_of_month()
	return (ay == 2 and gun >= 8) or (ay == 3 and gun <= 9)


static func _kup(st: SurfaceTool, c: Vector3, s: float) -> void:
	var h: float = s * 0.5
	var v: Array = [Vector3(-h, -h, -h), Vector3(h, -h, -h), Vector3(h, h, -h), Vector3(-h, h, -h),
		Vector3(-h, -h, h), Vector3(h, -h, h), Vector3(h, h, h), Vector3(-h, h, h)]
	for f in [[0, 1, 2, 3], [5, 4, 7, 6], [4, 0, 3, 7], [1, 5, 6, 2], [3, 2, 6, 7], [4, 5, 1, 0]]:
		var fa: Array = f
		for k in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(c + (v[int(fa[k])] as Vector3))

extends RefCounted
# v113 H11 Şişli gökdelenleri: Büyükdere Caddesi silueti için iki simge kule (data/venues.json 368-369).
#  - Safir Kulesi (Zincirlikuyu): ince cam levha, ortadan dikey yarık, her 40 m'de koyu "gökyüzü bahçesi" bandı,
#    çelik taç çerçevesi, anten direği ve kırmızı uçak ikaz lambası (~220 m; şehrin her yerinden görünür).
#  - Büyükdere İkiz Kulesi (Esentepe): iki kare kule (140/128 m), 60. metrede cam köprü, piramit başlık.
# Kuleler Beyoğlu ızgarasına (stil 1, -18°) hizalı döner; parçalar landmarks._merge ile renk başına birleşir.
# Gece: night_detail3d her landmark malzemesine projektör ışığı verir; kat bantları açık renk olduğu için ışıklı görünür.
# Oyuncu kule gövdesinin içinden geçmesin: Game.set_solids("gokdelen") kapsülleri (landmarks.rebuild sonunda).
# KAPATMA: ENABLED = false → bu iki mekân 3D'de boş meydan olarak kalır (oyun mantığı etkilenmez).

const ENABLED: bool = true
const YAW: float = 0.3141593                    # 18° (tilegen STY[1] açısı -18°: karo ızgarasına hizalı)
const GLASS: Color = Color(0.25, 0.36, 0.44)
const GLASS_DARK: Color = Color(0.1, 0.14, 0.18)
const BAND: Color = Color(0.58, 0.62, 0.64)       # kat kirişi (gece projektörle parlar)
const STEEL: Color = Color(0.7, 0.72, 0.74)
const PODIUM: Color = Color(0.52, 0.53, 0.55)
const RED: Color = Color(0.95, 0.12, 0.1)
const TWIN: Color = Color(0.3, 0.42, 0.38)       # ikiz kule yeşilimsi cam


static func handles(n: String) -> bool:
	return ENABLED and (n == "Safir Kulesi" or n == "Büyükdere İkiz Kulesi")


# caps: Game.set_solids kapsül listesi (px). Döner: yok; caps'e ekler.
static func build(L, p: Vector3, n: String, caps: Array) -> void:
	var root: Node3D = Node3D.new()
	root.position = p
	root.rotation.y = YAW
	L.add_child(root)
	if n == "Safir Kulesi":
		_safir(L, root)
		_solid(caps, p, Vector2(-9.5, 0.0), Vector2(9.5, 0.0), 6.5)
	else:
		_twin(L, root, Vector3(-10.0, 0.0, 0.0), 140.0)
		_twin(L, root, Vector3(10.0, 0.0, 0.0), 128.0)
		_solid(caps, p, Vector2(-10.0, 0.0), Vector2(10.0, 0.0), 7.0)


static func _part(L, root: Node3D, mesh: Mesh, pos: Vector3, col: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = L._mat(col)
	root.add_child(mi)
	return mi


static func _bx(L, root: Node3D, c: Vector3, s: Vector3, col: Color) -> MeshInstance3D:
	return _part(L, root, L._box(s), c, col)


# Yerel (dönmüş) a-b doğru parçasını dünya px kapsülüne çevirir.
static func _solid(caps: Array, p: Vector3, a: Vector2, b: Vector2, r_m: float) -> void:
	var ca: float = cos(YAW)
	var sa: float = sin(YAW)
	# Godot Y ekseni dönüşü: yerel (x, z) → dünya (x cos + z sin, -x sin + z cos)
	var wa: Vector2 = Vector2(p.x + a.x * ca + a.y * sa, p.z - a.x * sa + a.y * ca)
	var wb: Vector2 = Vector2(p.x + b.x * ca + b.y * sa, p.z - b.x * sa + b.y * ca)
	caps.append([wa * 8.0, wb * 8.0, r_m * 8.0])


static func _safir(L, root: Node3D) -> void:
	var w: float = 19.0
	var d: float = 12.5
	var base: float = 7.0
	var h: float = 168.0
	# kaide: giriş saçağı ve döner kapı
	_bx(L, root, Vector3(0, base / 2.0, 0), Vector3(w + 4.0, base, d + 3.0), PODIUM)
	_bx(L, root, Vector3(0, base - 0.3, d / 2.0 + 3.5), Vector3(10.0, 0.5, 4.0), STEEL)
	_bx(L, root, Vector3(0, 1.6, d / 2.0 + 1.55), Vector3(3.0, 3.2, 0.2), GLASS_DARK)
	# gövde: gökyüzü bahçeleri arasındaki cam bölümler
	var gardens: Array = [48.0, 92.0, 136.0]
	var y0: float = base
	for gi in gardens.size() + 1:
		var y1: float = base + h if gi == gardens.size() else base + float(gardens[gi])
		_bx(L, root, Vector3(0, (y0 + y1) / 2.0, 0), Vector3(w, y1 - y0, d), GLASS)
		if gi < gardens.size():
			_bx(L, root, Vector3(0, y1 + 1.6, 0), Vector3(w - 1.2, 3.2, d - 1.2), GLASS_DARK)
			_bx(L, root, Vector3(0, y1 + 3.3, 0), Vector3(w + 0.3, 0.35, d + 0.3), STEEL)
			y0 = y1 + 3.4
	# kat kirişleri (her 3.8 m) ve dikey yarık
	var fy: float = base + 3.8
	while fy < base + h - 1.0:
		_bx(L, root, Vector3(0, fy, 0), Vector3(w + 0.12, 0.22, d + 0.12), BAND)
		fy += 3.8
	_bx(L, root, Vector3(2.4, base + h / 2.0, 0), Vector3(1.3, h - 2.0, d + 0.2), GLASS_DARK)
	for sx in [-1.0, 1.0]:
		_bx(L, root, Vector3(sx * (w / 2.0 + 0.15), base + h / 2.0, 0), Vector3(0.35, h, d + 0.35), STEEL)
	# taç: eğik kesilmiş çerçeve (iki halka + dört dikme), anten ve ikaz lambası
	var top: float = base + h
	_bx(L, root, Vector3(0, top + 0.4, 0), Vector3(w + 0.4, 0.8, d + 0.4), STEEL)
	for cx in [-1.0, 1.0]:
		for cz in [-1.0, 1.0]:
			var ch: float = 18.0 if cx > 0.0 else 11.0
			_bx(L, root, Vector3(cx * (w / 2.0 - 0.4), top + ch / 2.0, cz * (d / 2.0 - 0.4)), Vector3(0.6, ch, 0.6), STEEL)
	_bx(L, root, Vector3(w / 4.0, top + 18.0, 0), Vector3(w / 2.0, 0.6, d), STEEL)
	_bx(L, root, Vector3(-w / 4.0, top + 11.0, 0), Vector3(w / 2.0, 0.6, d), STEEL)
	_bx(L, root, Vector3(0, top + 6.0, 0), Vector3(w - 1.0, 0.4, d - 1.0), STEEL)
	_part(L, root, L._cyl(0.25, 0.55, 30.0, 8), Vector3(w / 4.0, top + 18.0 + 15.0, 0), STEEL)
	var lamp: SphereMesh = SphereMesh.new()
	lamp.radius = 0.7
	lamp.height = 1.4
	lamp.radial_segments = 8
	lamp.rings = 4
	_part(L, root, lamp, Vector3(w / 4.0, top + 18.0 + 30.4, 0), RED)
	# kaide önünde tabela
	var lab: Label3D = Label3D.new()
	lab.text = "SAFİR"
	lab.font = preload("res://fonts/Inter-Bold.otf")
	lab.font_size = 96
	lab.pixel_size = 0.02
	lab.modulate = Color(0.92, 0.94, 0.96)
	lab.outline_size = 0
	lab.position = Vector3(0, base + 1.4, d / 2.0 + 1.52)
	lab.visibility_range_end = 160.0
	root.add_child(lab)


static func _twin(L, root: Node3D, c: Vector3, h: float) -> void:
	var s: float = 13.0
	var base: float = 6.0
	_bx(L, root, c + Vector3(0, base / 2.0, 0), Vector3(s + 3.0, base, s + 3.0), PODIUM)
	_bx(L, root, c + Vector3(0, base + h / 2.0, 0), Vector3(s, h, s), TWIN)
	var fy: float = base + 4.0
	while fy < base + h - 1.0:
		_bx(L, root, c + Vector3(0, fy, 0), Vector3(s + 0.1, 0.25, s + 0.1), BAND)
		fy += 4.0
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_bx(L, root, c + Vector3(sx * s / 2.0, base + h / 2.0, sz * s / 2.0), Vector3(0.7, h, 0.7), STEEL)
	var cap: MeshInstance3D = _part(L, root, L._cyl(0.0, s * 0.72, 16.0, 4), c + Vector3(0, base + h + 8.0, 0), STEEL)
	cap.rotation.y = PI / 4.0
	_part(L, root, L._cyl(0.15, 0.3, 10.0, 6), c + Vector3(0, base + h + 21.0, 0), STEEL)
	# 60. metrede iki kuleyi bağlayan cam köprü (yalnız sol kuleden çizilir)
	if c.x < 0.0:
		_bx(L, root, Vector3(0, base + 60.0, 0), Vector3(20.0 - s, 4.0, 5.0), GLASS_DARK)
		_bx(L, root, Vector3(0, base + 58.0, 0), Vector3(20.0 - s + 0.4, 0.4, 5.4), STEEL)

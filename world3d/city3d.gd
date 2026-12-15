extends Node3D
# 3D şehir: Game.land (tiles.png) karo verisinden parça parça (chunk) mesh üretir.
# 1 karo = 6 m. Binalar karo başına kutu; komşu daha alçaksa aradaki duvar çizilir (bloklar birleşik görünür).
# Oyuncunun çevresindeki parçalar her karede en fazla bir tane olacak şekilde üretilir, uzaktakiler silinir.

const CHUNK: int = 16
const TILE_M: float = 6.0
const VIEW: int = 5                 # oyuncu çevresinde kaç parça yarıçapı (16 karo x 6 m = 96 m/parça)
var view: int = VIEW                # ayarlardan değişir (3-6)
const LOD_ENABLED: bool = true      # v22 performans: küçük ayrıntılar ayrı mesh, LOD_DETAIL_M ötesinde çizilmez
const LOD_DETAIL_M: float = 150.0
const TAC = preload("res://world3d/agac_tac.gd")   # v465 yuvarlak ağaç tacı
const DILIM_ON: bool = true         # v463 akıcılık: parça kurulumu karelere bölünür (false → v462: bir parça tek karede)
const DILIM_US: int = 4000          # oyun sırasında kare başına parça kurulum bütçesi (µs)
const DILIM_YAKIN_US: int = 10000   # oyuncunun hemen yanındaki parça eksikse daha cömert
const DILIM_YUKLE_US: int = 60000   # başlık ekranı / duraklatma: hızlı yükle
var iz_dilim_us: int = 0      # v465 QA (tools/qa/olcum.gd): en uzun parça dilimi / bitiriş (µs)
var iz_bitir_us: int = 0
var _kuruluyor: bool = false        # v463: bir parça kuruluyor (aynı anda tek parça)
var _gen: int = 0                   # v463: bölge değişince artar; yarım kalan kurulum iptal olur
const WATER_Y: float = -0.7
const WALK_Y: float = 0.0

const WATER: int = 0
const STREET: int = 1
const PLAZA: int = 2
const BUILD: int = 3
const PARK: int = 4
const ROAD: int = 5
const RAIL: int = 6
const BRIDGE: int = 7
const QUAY: int = 8
const LOCKED: int = 9
const STAND: int = 10
const LANDMARK: int = 11
const PITCH: int = 12
const SAND: int = 13

# Çatı paletleri (2D shader ile aynı): stil * 5 + varyant
const PAL: Array = [
	Color(0.69, 0.36, 0.24), Color(0.75, 0.43, 0.28), Color(0.63, 0.32, 0.23), Color(0.78, 0.67, 0.55), Color(0.59, 0.51, 0.45),
	Color(0.59, 0.59, 0.61), Color(0.73, 0.69, 0.63), Color(0.67, 0.37, 0.27), Color(0.47, 0.47, 0.50), Color(0.80, 0.76, 0.71),
	Color(0.78, 0.76, 0.73), Color(0.65, 0.63, 0.63), Color(0.73, 0.43, 0.31), Color(0.55, 0.55, 0.59), Color(0.84, 0.82, 0.78),
	Color(0.40, 0.40, 0.41), Color(0.42, 0.42, 0.43), Color(0.38, 0.38, 0.40), Color(0.44, 0.43, 0.42), Color(0.40, 0.41, 0.42),
	Color(0.93, 0.93, 0.90), Color(0.96, 0.96, 0.93), Color(0.89, 0.87, 0.83), Color(0.93, 0.91, 0.87), Color(0.84, 0.82, 0.77),
	Color(0.77, 0.75, 0.70), Color(0.69, 0.67, 0.65), Color(0.82, 0.78, 0.71), Color(0.63, 0.62, 0.61), Color(0.86, 0.84, 0.78)]
# Duvar boyaları (Ege beyaz, diğerleri sıcak tonlar)
const FACADE: Array = [
	Color(0.93, 0.87, 0.74), Color(0.90, 0.66, 0.55), Color(0.88, 0.75, 0.45), Color(0.92, 0.76, 0.72), Color(0.82, 0.80, 0.76),
	Color(0.84, 0.78, 0.66), Color(0.72, 0.80, 0.70), Color(0.85, 0.68, 0.62), Color(0.68, 0.68, 0.70), Color(0.92, 0.88, 0.78),
	Color(0.90, 0.86, 0.80), Color(0.80, 0.84, 0.88), Color(0.88, 0.78, 0.70), Color(0.75, 0.75, 0.78), Color(0.95, 0.92, 0.86),
	Color(0.55, 0.55, 0.56), Color(0.58, 0.57, 0.55), Color(0.52, 0.53, 0.55), Color(0.56, 0.55, 0.53), Color(0.54, 0.55, 0.57),
	Color(0.97, 0.97, 0.95), Color(0.98, 0.98, 0.96), Color(0.95, 0.94, 0.91), Color(0.97, 0.96, 0.93), Color(0.93, 0.92, 0.89),
	Color(0.86, 0.83, 0.76), Color(0.92, 0.90, 0.85), Color(0.80, 0.78, 0.74), Color(0.88, 0.84, 0.72), Color(0.95, 0.94, 0.90)]
const FLOOR_BASE: Array = [2, 4, 3, 2, 1, 4]
const FLOOR_SPAN: Array = [3, 4, 3, 1, 1, 4]

var focus_px: Vector2 = Vector2.ZERO
var material: ShaderMaterial
var _chunks: Dictionary = {}        # Vector2i -> MeshInstance3D
var _data: PackedByteArray = PackedByteArray()
var _w: int = 0
var _h: int = 0
var _outer: MeshInstance3D
const FLife = preload("res://world3d/facade_life3d.gd")   # v32 cephe hayatı (gece kepenk)
const Bld = preload("res://world3d/buildings3d.gd")   # v31 tipolojili binalar (Bld.ENABLED ile kapanır)
var _bld = null
const WT = preload("res://world3d/water3d.gd")         # v38 su, rıhtım, tekne, martı (WT.ENABLED)
var _wt = null
const AR = preload("res://world3d/agac_ruzgar3d.gd")       # v242 park ağacı tacı salınımı (AR.ENABLED)
const SF = preload("res://world3d/street_furniture3d.gd")   # v37 sokak mobilyası (SF.ENABLED)
var _sf = null
const MD = preload("res://world3d/medians3d.gd")       # v36 refüj + kaldırım rampaları (MD.ENABLED)
const RY = preload("res://world3d/ray3d.gd")              # v107 ACİL: raylar hat eğrisinde (RY.ENABLED)
const SG = preload("res://world3d/street_ground3d.gd")    # v34 sokak zemini (SG.ENABLED ile kapanır)
const KZ = preload("res://world3d/kaldirim_zemin3d.gd")   # v296 semt başına kaldırım döşemesi (KZ.ENABLED)
var _sg = null
const BR = preload("res://world3d/bridge_life3d.gd")      # v52 köprü hayatı: iki katlı Galata, oltacılar (BR.ENABLED)
var _br = null
const TR = preload("res://world3d/terrain3d.gd")          # v56 H6b tepeler ve merdivenli sokaklar (TR.ENABLED)
const KD = preload("res://world3d/kaide3d.gd")            # v60 H6c sabit bina tabanı (KD.ENABLED)
const YC = preload("res://world3d/yapi_carpisma.gd")   # v167 P1b simge yapı kamera çarpışması
const OLD_ZEBRA: bool = false                              # v127 F2: eski rastgele (hash) kavşak zebraları; v14 gerçek geçitleri (crosswalks3d) var. Geri açmak için true.
const MBX = preload("res://world/metrobus.gd")            # v80 U4b: D-100 koridorunda rastgele zebra/rögar çizilmez


func _init() -> void:
	_bld = Bld.new(self, FACADE, PAL)
	_sg = SG.new(self)
	_sf = SF.new(self)
	if BR.ENABLED:
		_br = BR.new(self)
	if WT.ENABLED:
		_wt = WT.new()
		_wt.city = self
		add_child(_wt)


func _ready() -> void:
	material = ShaderMaterial.new()
	material.shader = load("res://world3d/city.gdshader")
	material.set_shader_parameter("kepenk", 1.0 if FLife.ENABLED else 0.0)
	preload("res://world3d/doku3d.gd").apply(material)          # v33 H3 dokular (doku3d.gd ENABLED)
	preload("res://world3d/derin_pencere3d.gd").apply(material)  # v480 derin pencereler (derin_pencere3d.gd ENABLED)
	rebuild()


# Bölge değişince her şeyi baştan kur.
func rebuild() -> void:
	_gen += 1                                  # v463: yarımdaki parça kurulumu bırakılsın
	_kuruluyor = false
	for k in _chunks:
		var mi: MeshInstance3D = _chunks[k]
		mi.queue_free()
	_chunks.clear()
	var img: Image = Game.land.duplicate() as Image
	if img.get_format() != Image.FORMAT_RGB8:
		img.convert(Image.FORMAT_RGB8)
	_data = img.get_data()
	_w = img.get_width()
	_h = img.get_height()
	TR.load_region()                                          # v56: bölgenin tepe haritası (yoksa düz)
	TR.apply(material, _w, _h)
	_bld.reset(_w, _h)
	preload("res://world/furniture_life.gd").reset()          # v42: eşya kayıtları yeni bölge için sıfırlanır
	if _wt != null:
		_wt.reset()
	if _br != null:
		_br.reset()
	_build_outer_sea()


# Haritanın dışını sonsuz deniz gibi gösteren büyük düzlem.
func _build_outer_sea() -> void:
	if _outer:
		_outer.queue_free()
	_outer = MeshInstance3D.new()
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(_w * TILE_M + 4000.0, _h * TILE_M + 4000.0)
	_outer.mesh = pm
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(0.16, 0.33, 0.47)
	m.roughness = 0.35
	_outer.material_override = m
	_outer.position = Vector3(_w * TILE_M / 2.0, WATER_Y - 0.05, _h * TILE_M / 2.0)
	if _wt != null:
		_outer.material_override = _wt.material          # v38: tüm deniz tek dalgalı düzlem
		_outer.position.y = WATER_Y
	add_child(_outer)


func t_at(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= _w or y >= _h:
		return WATER
	return _data[(y * _w + x) * 3]


func _g(x: int, y: int) -> int:
	return _data[(y * _w + x) * 3 + 1]


func _st(x: int, y: int) -> int:
	return clampi(_data[(y * _w + x) * 3 + 2], 0, 5)


func _hash(x: int, y: int) -> float:
	var v: float = sin(float(x) * 127.1 + float(y) * 311.7) * 43758.5453
	return v - floor(v)


# Karonun bina yüksekliği (metre). Bina değilse 0.
func height_at(x: int, y: int) -> float:
	var t: int = t_at(x, y)
	if t == BUILD:
		if Bld.ENABLED:
			return _bld.height(x, y)
		var st: int = _st(x, y)
		var g: int = _g(x, y)
		var floors: int = FLOOR_BASE[st] + g % (FLOOR_SPAN[st] + 1)
		return float(floors) * 3.2 + 0.4
	if t == LOCKED:
		return 5.0 + float(_g(x, y) % 3) * 3.0
	if t == STAND:
		return 9.0
	return 0.0


# Dünya pikselinden (2D mantık koordinatı) bina yüksekliği: kamera çarpışması için.
func height_at_px(p: Vector2) -> float:
	return height_at(int(floor(p.x / 48.0)), int(floor(p.y / 48.0)))


# v56: binanın çatısının dünyadaki yüksekliği (zemin + bina). Kamera çarpışması bunu kullanır.
func top_at_px(p: Vector2) -> float:
	var h: float = height_at_px(p) + KD.facade_px(p)        # v60: bina karosunda parsel tabanı
	if YC.ENABLED:
		h = maxf(h, YC.top_at(p))                            # v167 P1b: cami, saray, gar, kule gövdesi
	return h


func _process(_d: float) -> void:
	if _w == 0:
		return
	var cx: int = int(floor(focus_px.x / 48.0)) / CHUNK
	var cy: int = int(floor(focus_px.y / 48.0)) / CHUNK
	# uzaktaki parçaları sil
	var drop: Array = []
	for k in _chunks:
		var kv: Vector2i = k
		if absi(kv.x - cx) > view + 1 or absi(kv.y - cy) > view + 1:
			drop.append(kv)
	for kv in drop:
		var mi: MeshInstance3D = _chunks[kv]
		mi.queue_free()
		_chunks.erase(kv)
	# en yakın eksik parçayı üret (karede bir tane)
	var best: Vector2i = Vector2i(-1, -1)
	var best_d: int = 1000000
	for dy in range(-view, view + 1):
		for dx in range(-view, view + 1):
			var k2: Vector2i = Vector2i(cx + dx, cy + dy)
			if k2.x < 0 or k2.y < 0 or k2.x * CHUNK >= _w or k2.y * CHUNK >= _h:
				continue
			if _chunks.has(k2):
				continue
			var d: int = dx * dx + dy * dy
			if d < best_d:
				best_d = d
				best = k2
	if best.x >= 0 and not _kuruluyor:
		_build_chunk(best, DILIM_ON, best_d <= 2)


func _ground_color(t: int, x: int, y: int, st: int) -> Color:
	var n: float = 0.93 + 0.07 * _hash(x, y)
	match t:
		WATER:
			return Color(0.16, 0.34, 0.48)
		STREET:
			if st == 0:
				return Color(0.42, 0.40, 0.38) * n          # Arnavut kaldırımı tonu
			if st == 4:
				return Color(0.50, 0.48, 0.45) * n          # Ege taş döşeme (v465: 0.68 → 0.56, v481: 0.50)
			return Color(0.33, 0.34, 0.37) * n
		ROAD:
			return Color(0.24, 0.25, 0.28) * n
		PLAZA, LANDMARK:
			return Color(0.50, 0.48, 0.44) * n          # v465: 0.74 → 0.58, v481: 0.50 (güçlü güneşte meydan bembeyaz kalmasın)
		PARK:
			return Color(0.30, 0.50, 0.24) * n
		RAIL:
			return Color(0.42, 0.38, 0.34) * n
		BRIDGE:
			return Color(0.36, 0.36, 0.38)
		QUAY:
			return Color(0.50, 0.49, 0.46) * n          # v465: 0.70 → 0.56, v481: 0.50
		SAND:
			return Color(0.88, 0.80, 0.58) * n
		PITCH:
			return Color(0.26, 0.55, 0.24)
	return Color(0.5, 0.5, 0.5)


# --- mesh yardımcıları (SurfaceTool, renk + normal) ---
func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


func _top(st: SurfaceTool, x0: float, z0: float, x1: float, z1: float, y: float, col: Color) -> void:
	_quad(st, Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.UP, col)


# Kutunun bir yan yüzü: side 0=batı(-x) 1=doğu(+x) 2=kuzey(-z) 3=güney(+z)
func _side(st: SurfaceTool, x0: float, z0: float, x1: float, z1: float, y0: float, y1: float, side: int, col: Color) -> void:
	match side:
		0:
			_quad(st, Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x0, y1, z0), Vector3.LEFT, col)
		1:
			_quad(st, Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3.RIGHT, col)
		2:
			_quad(st, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x0, y1, z0), Vector3.FORWARD, col)
		3:
			_quad(st, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.BACK, col)


func _box(st: SurfaceTool, x0: float, z0: float, x1: float, z1: float, y0: float, y1: float, top_col: Color, side_col: Color) -> void:
	_top(st, x0, z0, x1, z1, y1, top_col)
	for s in 4:
		_side(st, x0, z0, x1, z1, y0, y1, s, side_col)


# Rengi koyulaştır/aç ama alfayı koru (alfa shader'da yüzey türüdür: 0.85-0.95 lamba gibi parlar).
func _dim(c: Color, f: float) -> Color:
	return Color(c.r * f, c.g * f, c.b * f, c.a)


func _is_road(t: int) -> bool:
	return t == ROAD or t == BRIDGE


# Sokak lambası: kaldırım şeridinin ortasında direk, yola uzanan kol, ucunda lamba (gece yanar: alfa 0.9).
func _lamp(st: SurfaceTool, x0: float, z0: float, x1: float, z1: float, side: int) -> void:
	var cx: float = (x0 + x1) / 2.0
	var cz: float = (z0 + z1) / 2.0
	var pole: Color = Color(0.22, 0.24, 0.26)
	_box(st, cx - 0.08, cz - 0.08, cx + 0.08, cz + 0.08, 0.15, 5.2, pole, pole)
	var dx: float = 0.0
	var dz: float = 0.0
	match side:
		0:
			dx = 1.2
		1:
			dx = -1.2
		2:
			dz = 1.2
		3:
			dz = -1.2
	_box(st, minf(cx, cx + dx) - 0.05, minf(cz, cz + dz) - 0.05, maxf(cx, cx + dx) + 0.05, maxf(cz, cz + dz) + 0.05, 5.1, 5.2, pole, pole)
	var head: Color = Color(1.0, 0.86, 0.55, 0.9)
	_box(st, cx + dx - 0.22, cz + dz - 0.22, cx + dx + 0.22, cz + dz + 0.22, 4.95, 5.1, head, head)


# Beşik çatı: doğu-batı mahya, iki eğimli yüz + uçlarda üçgen alınlık.
func _gable(st: SurfaceTool, x0: float, z0: float, x1: float, z1: float, h: float, col: Color) -> void:
	var zm: float = (z0 + z1) / 2.0
	var top: float = h + 1.8
	var dark: Color = col * 0.82
	dark.a = 1.0
	_quad(st, Vector3(x0, h, z0), Vector3(x1, h, z0), Vector3(x1, top, zm), Vector3(x0, top, zm), Vector3(0, 0.7, -0.7), col)
	_quad(st, Vector3(x0, top, zm), Vector3(x1, top, zm), Vector3(x1, h, z1), Vector3(x0, h, z1), Vector3(0, 0.7, 0.7), dark)
	for x in [x0, x1]:
		var xv: float = x
		st.set_color(dark)
		st.set_normal(Vector3.LEFT if xv == x0 else Vector3.RIGHT)
		st.add_vertex(Vector3(xv, h, z0))
		st.add_vertex(Vector3(xv, h, z1))
		st.add_vertex(Vector3(xv, top, zm))


func _is_build(t: int) -> bool:
	return t == BUILD or t == LOCKED or t == STAND


# v463: dilim = true ise kurulum kare bütçesini aşınca bir sonraki kareye bırakır (await); yakin: oyuncunun dibindeki parça.
func _build_chunk(k: Vector2i, dilim: bool = false, yakin: bool = false) -> void:
	var gen: int = _gen
	var butce: int = DILIM_YAKIN_US if yakin else DILIM_US
	var t0: int = Time.get_ticks_usec()
	if dilim:
		_kuruluyor = true
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# küçük ayrıntılar (çatı kutusu, kaldırım taşı, şerit, zebra, bank, ray) ayrı mesh'e: uzakta çizilmez
	var sd: SurfaceTool = st
	var sdet: SurfaceTool = null
	if LOD_ENABLED:
		sdet = SurfaceTool.new()
		sdet.begin(Mesh.PRIMITIVE_TRIANGLES)
		sd = sdet
	# v60: UV2 biçimi ilk köşeden önce açılsın (kaide3d). v444: arazi/kaide kapalıyken de açık; salınan çamaşır ve
	# tekstil (facade_life3d/carsi3d _salin) UV2 yazar, biçim yoksa her karo binlerce SurfaceTool hatası veriyordu.
	st.set_uv2(Vector2.ZERO)
	st.set_uv(Vector2.ZERO)                     # v480: UV = bina tohumu (buildings3d.build_tile; derin pencere)
	if sdet != null:
		sdet.set_uv2(Vector2.ZERO)
		sdet.set_uv(Vector2.ZERO)
	var nb: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
	if Bld.ENABLED:
		_bld.ads_begin()
	for ty in range(k.y * CHUNK, mini((k.y + 1) * CHUNK, _h)):
		for tx in range(k.x * CHUNK, mini((k.x + 1) * CHUNK, _w)):
			if dilim and Time.get_ticks_usec() - t0 > (DILIM_YUKLE_US if Game.paused else butce):
				iz_dilim_us = maxi(iz_dilim_us, Time.get_ticks_usec() - t0)
				await get_tree().process_frame          # v463: kalan karolar sonraki karede
				if gen != _gen:
					return                             # bölge değişti: yarım parça atılır (bayrağı yeni kurulum tutar)
				if not is_inside_tree():
					_kuruluyor = false
					return
				t0 = Time.get_ticks_usec()
			var t: int = t_at(tx, ty)
			var sty: int = _st(tx, ty)
			var x0: float = tx * TILE_M
			var z0: float = ty * TILE_M
			var x1: float = x0 + TILE_M
			var z1: float = z0 + TILE_M
			if t == BUILD and Bld.ENABLED:
				_bld.build_tile(st, sd, tx, ty)
				continue
			if _is_build(t):
				var h: float = height_at(tx, ty)
				var roof: Color = PAL[sty * 5 + _g(tx, ty) % 5]
				roof = _dim(roof, 0.94 + 0.1 * _hash(tx / 2, ty / 2))
				if t == LOCKED:
					var gr: float = (roof.r + roof.g + roof.b) / 3.0 * 0.55
					roof = Color(gr, gr, gr)
				if t == STAND:
					roof = Color(0.80, 0.80, 0.85)
				var wall: Color = FACADE[sty * 5 + (_g(tx, ty) / 5) % 5]
				if t == LOCKED or t == STAND:
					wall = roof * 0.82
				wall.a = 0.5                                 # shader için "pencereli duvar" işareti
				if t == BUILD and sty == 0:
					_gable(st, x0, z0, x1, z1, h, roof)       # Fatih: kiremitli beşik çatı
				else:
					_top(st, x0, z0, x1, z1, h, roof)
				for s in 4:
					var nv: Vector2i = nb[s]
					var nh: float = height_at(tx + nv.x, ty + nv.y)
					if nh < h:
						_side(st, x0, z0, x1, z1, nh, h, s, wall)
				# çatı detayı: klima / termosifon kutusu
				var hc: float = _hash(tx, ty)
				if t == BUILD and hc > 0.7:
					var cx: float = x0 + 1.5 + hc * 2.0
					var cz: float = z0 + 1.5 + _hash(ty, tx) * 2.0
					var tank: Color = Color(0.9, 0.9, 0.88) if sty == 5 else Color(0.6, 0.6, 0.62)
					_box(sd, cx, cz, cx + 1.2, cz + 0.9, h, h + 0.9, tank, _dim(tank, 0.85))
				continue
			if t == WATER and KD.cliff(self, st, tx, ty, _wt == null):
				continue                                   # v61 falez: dibi denizde dik kaya yüzü
			var y: float = WALK_Y
			if t == WATER:
				y = WATER_Y
			var gc: Color = _ground_color(t, tx, ty, sty)
			gc.a = 1.0                                     # "* n" alfayı da küçültüyordu (lamba sanılıp gece parlıyordu)
			if _sg.cobble(t, sty):
				gc = Color(0.46, 0.43, 0.40, SG.A_COBBLE)      # arnavut kaldırımı (shader deseni)
			if not (t == WATER and _wt != null):
				_top(st, x0, z0, x1, z1, y, gc)
			if t == WATER:
				# kıyı duvarı: suyun yanındaki karaya doğru taş yüz
				for s in 4:
					var nv2: Vector2i = nb[s]
					var nt: int = t_at(tx + nv2.x, ty + nv2.y)
					if nt != WATER and nt != BRIDGE:
						_side(st, x0, z0, x1, z1, WATER_Y, WALK_Y, s, Color(0.55, 0.53, 0.50))
				continue
			if t == QUAY and KD.cliff_top(tx, ty):
				KD.cliff_rail(self, sd, tx, ty)            # v61: yar tepesinde gezinti yolu korkuluğu
			elif t == QUAY and _wt != null:
				_wt.quay(sd, tx, ty)                       # v38 granit kenar, baba, usturmaça, tekne
			if t == STREET or t == ROAD:
				# kaldırım: binaya bakan kenarda 1.4 m genişlik, 0.15 m yükseklik
				for s in 4:
					var nv3: Vector2i = nb[s]
					if _is_build(t_at(tx + nv3.x, ty + nv3.y)):
						var sx0: float = x0
						var sz0: float = z0
						var sx1: float = x1
						var sz1: float = z1
						match s:
							0:
								sx1 = x0 + 1.4
							1:
								sx0 = x1 - 1.4
							2:
								sz1 = z0 + 1.4
							3:
								sz0 = z1 - 1.4
						_box(sd, sx0, sz0, sx1, sz1, 0.0, 0.15, KZ.renk(tx, ty), Color(0.5, 0.5, 0.5))
						if SG.ENABLED:
							_sg.curb(sd, sx0, sz0, sx1, sz1, s)
						if MD.ENABLED:
							MD.ramps(self, sd, tx, ty, s, sx0, sz0, sx1, sz1)
						if SF.ENABLED:
							_sf.strip(st, sd, tx, ty, t, s, sty)
						if (tx * 7 + ty * 3) % 4 == 0:
							_lamp(st, sx0, sz0, sx1, sz1, s)
			if t == STREET and TR.ENABLED:
				var sax: int = TR.stair_axis(tx, ty)
				if sax > 0:
					TR.stairs(self, sd, tx, ty, sax)           # v56 merdivenli yokuş sokağı
			var mb_cor: bool = t == ROAD and MBX.in_corridor(tx, ty)
			if (t == STREET or t == ROAD) and SG.ENABLED and not mb_cor:
				_sg.tile(sd, tx, ty, t)
			if t == ROAD and not mb_cor:
				# yol çizgisi: tek yönlü uzanan yolda kesik beyaz şerit
				var hz2: bool = _is_road(t_at(tx - 1, ty)) and _is_road(t_at(tx + 1, ty))
				var vt2: bool = _is_road(t_at(tx, ty - 1)) and _is_road(t_at(tx, ty + 1))
				var lane: Color = Color(0.92, 0.9, 0.82)
				if hz2 and not vt2:
					_box(sd, x0 + 1.0, z0 + 2.9, x0 + 4.0, z0 + 3.1, 0.0, 0.03, lane, lane)
				elif vt2 and not hz2:
					_box(sd, x0 + 2.9, z0 + 1.0, x0 + 3.1, z0 + 4.0, 0.0, 0.03, lane, lane)
				elif OLD_ZEBRA and hz2 and vt2 and _hash(tx, ty) > 0.82:
					# kavşakta yaya geçidi (zebra)
					for zi in 5:
						var zz: float = z0 + 0.6 + float(zi) * 1.0
						_box(sd, x0 + 0.4, zz, x0 + 1.8, zz + 0.5, 0.0, 0.03, lane, lane)
			if t == BRIDGE:
				# köprü korkuluğu: suya bakan kenarlarda
				for s in 4:
					var nv4: Vector2i = nb[s]
					if t_at(tx + nv4.x, ty + nv4.y) == WATER:
						var bx0: float = x0
						var bz0: float = z0
						var bx1: float = x1
						var bz1: float = z1
						match s:
							0:
								bx1 = x0 + 0.3
							1:
								bx0 = x1 - 0.3
							2:
								bz1 = z0 + 0.3
							3:
								bz0 = z1 - 0.3
						_box(st, bx0, bz0, bx1, bz1, 0.0, 1.1, Color(0.55, 0.5, 0.45), Color(0.5, 0.46, 0.42))
				if _br != null:
					_br.tile(st, sd, tx, ty)               # v52 lokanta katı, oltacılar, fener
			if t == PARK and _hash(tx, ty) > 0.3:
				# ağaç: gövde + taç
				var px: float = x0 + 2.0 + _hash(tx + 1, ty) * 2.0
				var pz: float = z0 + 2.0 + _hash(tx, ty + 1) * 2.0
				var th: float = 2.0 + _hash(tx + 3, ty) * 1.4
				var cr: float = 1.2 + _hash(tx, ty + 5) * 0.9
				var leaf: Color = Color(0.18, 0.40, 0.16).lerp(Color(0.32, 0.46, 0.18), _hash(tx + 9, ty))
				_box(st, px - 0.18, pz - 0.18, px + 0.18, pz + 0.18, 0.0, th + 0.4, Color(0.4, 0.28, 0.16), Color(0.36, 0.25, 0.14))
				var tac_isaret: bool = AR.ENABLED and KD.on()
				if tac_isaret:
					st.set_uv2(Vector2(-9999.0, -4.0))     # v242: taç rüzgârda salınır + mevsim (agac_ruzgar3d)
				if TAC.ENABLED:
					# v465: yuvarlak düzensiz taç (kutu taçlar "piksel piksel" görünüyordu)
					TAC.topak(st, Vector3(px, th + 1.25, pz), cr * 1.12, 1.35, leaf, tx * 31 + ty * 17)
					if _hash(tx + 4, ty + 2) > 0.45:
						TAC.topak(st, Vector3(px + 0.35, th + 2.35, pz - 0.25), cr * 0.72, 0.85, _dim(leaf, 1.08), tx * 13 + ty * 7 + 5)
				else:
					_box(st, px - cr, pz - cr, px + cr, pz + cr, th, th + 2.0, leaf, _dim(leaf, 0.85))
					_box(st, px - cr * 0.65, pz - cr * 0.65, px + cr * 0.65, pz + cr * 0.65, th + 2.0, th + 3.0, _dim(leaf, 1.08), _dim(leaf, 0.9))
				if tac_isaret:
					st.set_uv2(Vector2.ZERO)
				if _hash(tx + 2, ty + 2) > 0.6:
					# park bankı
					var bx: float = x0 + 0.8
					var wood: Color = Color(0.5, 0.33, 0.18)
					var iron: Color = Color(0.2, 0.2, 0.2)
					_box(sd, bx, z0 + 4.4, bx + 1.8, z0 + 4.9, 0.4, 0.48, wood, _dim(wood, 0.8))
					_box(sd, bx, z0 + 4.85, bx + 1.8, z0 + 4.95, 0.48, 0.9, wood, _dim(wood, 0.8))
					_box(sd, bx + 0.1, z0 + 4.5, bx + 0.2, z0 + 4.8, 0.0, 0.4, iron, iron)
					_box(sd, bx + 1.6, z0 + 4.5, bx + 1.7, z0 + 4.8, 0.0, 0.4, iron, iron)
			if t == RAIL and not RY.ENABLED:
				# raylar: iki ince metal çizgi (yöne bakmadan her iki eksende); v107'den beri world3d/ray3d.gd çizer
				var hz: bool = t_at(tx - 1, ty) == RAIL or t_at(tx + 1, ty) == RAIL
				if hz:
					_box(sd, x0, z0 + 2.2, x1, z0 + 2.4, 0.0, 0.12, Color(0.7, 0.7, 0.72), Color(0.6, 0.6, 0.62))
					_box(sd, x0, z0 + 3.6, x1, z0 + 3.8, 0.0, 0.12, Color(0.7, 0.7, 0.72), Color(0.6, 0.6, 0.62))
				else:
					_box(sd, x0 + 2.2, z0, x0 + 2.4, z1, 0.0, 0.12, Color(0.7, 0.7, 0.72), Color(0.6, 0.6, 0.62))
					_box(sd, x0 + 3.6, z0, x0 + 3.8, z1, 0.0, 0.12, Color(0.7, 0.7, 0.72), Color(0.6, 0.6, 0.62))
	var tb: int = Time.get_ticks_usec()
	var mesh: ArrayMesh = st.commit()
	var mi2: MeshInstance3D = MeshInstance3D.new()
	mi2.mesh = mesh
	mi2.material_override = material
	add_child(mi2)
	_chunks[k] = mi2
	if dilim:
		_kuruluyor = false                        # v463: sıradaki parça başlayabilir
	if _br != null:
		_br.flush(mi2)                            # v52 köprü lokanta tabelaları
	if Bld.ENABLED:
		_bld.flush_ads(mi2)                       # v35 kalkan duvarı reklam yazıları
	TR.cull(mi2)                                  # v56: tepe yüksekliği sınır kutusunda yok
	TR.lift_children(mi2)                         # v56: yazılar yokuşta zemine otursun
	if Bld.ENABLED:
		_bld.flush_tente_zemin(mi2)               # v308 kaldırıma yarı saydam tente gölgesi (balkon_golge3d ZEMIN_ON)
	iz_bitir_us = maxi(iz_bitir_us, Time.get_ticks_usec() - tb)
	iz_dilim_us = maxi(iz_dilim_us, Time.get_ticks_usec() - t0)
	if sdet != null:
		var arr: Array = sdet.commit_to_arrays()
		var verts = arr[Mesh.ARRAY_VERTEX]
		if not (verts is PackedVector3Array) or (verts as PackedVector3Array).is_empty():
			return                                # açık deniz parçası: ayrıntı yok
		var dmesh: ArrayMesh = ArrayMesh.new()
		dmesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var dm: MeshInstance3D = MeshInstance3D.new()
		dm.mesh = dmesh
		dm.material_override = material
		dm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dm.visibility_range_end = LOD_DETAIL_M
		dm.visibility_range_end_margin = 20.0
		TR.cull(dm)
		mi2.add_child(dm)                         # parça silinince birlikte gider

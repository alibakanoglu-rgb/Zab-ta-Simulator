extends Node3D
# v326 D-GRAFİK kalan "rüzgârda sallanan bayrak": dalgalanan Türk bayrakları.
#  * Kamu binaları (okul, lise, karakol, belediye, vergi dairesi, muhtarlık, POSTAŞ/PTT, hastane): kapının yanında 7 m'lik
#    gönder (gri boru + altın top), tepesinde 1,5 x 1 m bayrak. Bayrak rüzgârın estiği yöne açılır (agac_ruzgar3d ile aynı
#    rüzgâr: şiddet + yön), zayıf rüzgârda serbest ucu sarkar, yağmurda sertleşir.
#  * Balkon bayrakları: kayıtlı açık balkonların (balkon_hayat3d.BALKON) korkuluk köşesine çapraz takılmış kısa gönder +
#    90 x 60 cm bayrak. Milli bayramlarda (23 Nisan, 19 Mayıs, 30 Ağustos, 29 Ekim; iki gün önce - bir gün sonra) balkonların
#    ~%40'ında, diğer günler ~%5'inde. Çamaşır ipli balkonlarda da olabilir.
#  * Okul bayrak töreni: Pazartesi 08.20-08.40 bayrak gönderde yavaşça yükselir, Cuma 15.20-15.40 iner; Cuma töreninden
#    Pazartesi törenine kadar okul gönderi boş. Tören sırasında oyuncu 45 m yakınsa kapının üstünde
#    yazı ("İSTİKLAL MARŞI") ve günde bir küçük not.
#  * Bayrak shader'da çizilir (bayrak.gdshader: hilal + yıldız oranları, kılıf şeridi), doku dosyası yok. Gölge atmaz,
#    150 m'den sonra görünmez. Oyuncunun 120 m çevresi kurulur; 50 m yürüyünce yeniden.
#  * v330: aynı bayrak vapurların kıç direğinde (vapur3d, direkle sallanır) ve Kız Kulesi'nin direğinde
#    (landmark_detail3d, rüzgâr yönüne döner: SABIT kaydı). Ortak malzeme/mesh: ortak_mat(), bayrak_dugum().
#  * v350: belediye, hastane, karakol, vergi dairesi ve valilik binalarının çatısında da 4,5 m gönder + 1,2 m bayrak
#    (cephe tarafında, uzaktan siluette okunur; CATI_ON). Saat kuleleri ve iskele kulelerinde de bayrak (landmark_detail3d
#    KULE_BAYRAK). 10 Kasım'da kamu gönderlerindeki bayraklar gün boyu yarıya iner; 09.05'ten sonra yakındaysan not (YARIYA_ON).
# Bağlar: world3d.setup. KAPATMA: ENABLED = false. Yalnız balkonlar: BALKON_ON = false. Yalnız tören: TOREN_ON = false.

const ENABLED: bool = true
const BALKON_ON: bool = true
const TOREN_ON: bool = true
const CATI_ON: bool = true                    # v350 kamu binası çatı gönderi
const YARIYA_ON: bool = true                  # v350 10 Kasım yarıya indirilmiş bayrak
const CATI_KAMU: Array = ["Belediyesi", "Hastanesi", "Karakolu", "Vergi Dairesi", "Valiliği"]
const CATI_H: float = 4.5
const BH = preload("res://world3d/balkon_hayat3d.gd")
const AR = preload("res://world3d/agac_ruzgar3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const R_KUR: float = 120.0
const YENILE_M: float = 50.0
const GONDER_H: float = 7.0
const KAMU: Array = ["Okulu", "Lisesi", "İlkokulu", "Ortaokulu", "Karakolu", "Belediyesi", "Vergi Dairesi", "Muhtarlığı", "PTT ", "POSTAŞ", "Hastanesi"]
const DIS: Array = [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]
const BOY: Array = [Vector2(0, 1), Vector2(0, 1), Vector2(1, 0), Vector2(1, 0)]
const MILLI: Array = [[4, 23], [5, 19], [8, 30], [10, 29]]
const TOREN_NOT: Array = [
	"Okulda bayrak töreni: İstiklal Marşı okunuyor. Kaldırımdaki simitçi tablasını yere bırakıp hazır ola geçti; sen de geçtin.",
	"Okul bahçesinden İstiklal Marşı yükseliyor; arka sıradaki çocuklar her zamanki gibi bir kıta geriden geliyor. Bayrak gönderde yavaşça yükseliyor.",
]

static var _smat: ShaderMaterial = null
static var _smesh: ArrayMesh = null
static var SABIT: Array = []        # v330 rüzgâra dönen sabit bayraklar (simge yapılar): Node3D pivotları


static func ortak_mat() -> ShaderMaterial:
	if _smat == null:
		_smat = ShaderMaterial.new()
		_smat.shader = preload("res://world3d/bayrak.gdshader")
	return _smat


static func ortak_mesh() -> ArrayMesh:
	if _smesh == null:
		_smesh = _bayrak_mesh()
	return _smesh


# v330: ağaca eklenmemiş bayrak düğümü (orijin = gönderde bayrağın orta yüksekliği, bayrak yerel +x'e uzanır). g = en (m).
static func bayrak_dugum(g: float) -> Node3D:
	var n: Node3D = Node3D.new()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = ortak_mesh()
	mi.material_override = ortak_mat()
	mi.scale = Vector3(g, g, g)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 150.0 if g < 1.5 else 400.0
	mi.extra_cull_margin = 0.5
	n.add_child(mi)
	return n


static func sabit_kaydet(n: Node3D) -> void:
	SABIT.append(n)


var w = null
var _root: Node3D = null
var _mat: ShaderMaterial = null
var _gmat: StandardMaterial3D = null
var _altin: StandardMaterial3D = null
var _mesh: ArrayMesh = null
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _bolge: String = "?"
var _gun: int = -1
var _t: float = 0.96   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _an: float = 0.0
var _bayraklar: Array = []          # {"n": Node3D (bayrak), "dis": Vector2 (duvardan dışa; yoksa ZERO), "okul": bool, "taban": float, "tepe": float, "lbl": Label3D}
var _ruz_yon: Vector2 = Vector2(1, 0)
var _ruz: float = 0.6
var _toren_not: int = -1
var _yas_not: int = -1


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_mat = ortak_mat()
	_gmat = StandardMaterial3D.new()
	_gmat.albedo_color = Color(0.72, 0.73, 0.74)
	_gmat.metallic = 0.6
	_gmat.roughness = 0.35
	_altin = StandardMaterial3D.new()
	_altin.albedo_color = Color(0.85, 0.66, 0.2)
	_altin.metallic = 0.8
	_altin.roughness = 0.3
	_mesh = ortak_mesh()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _kalite() -> int:
	if w.atmo != null and w.atmo.get("quality") != null:
		return clampi(int(w.atmo.quality), 0, 2)
	return 1


# 14 x 5 bölmeli düzlem: x 0..1.5, y -0.5..0.5 (shader dalgalandırır).
static func _bayrak_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx: int = 14
	var ny: int = 5
	for j in ny:
		for i in nx:
			var q: Array = [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]
			for c in q:
				var u: float = float(c[0]) / float(nx)
				var v: float = float(c[1]) / float(ny)
				st.set_normal(Vector3(0, 0, 1))
				st.set_uv(Vector2(u, v))
				st.add_vertex(Vector3(u * 1.5, v - 0.5, 0.0))
	return st.commit()


func _milli_gun() -> bool:
	var ay: int = AR.takvim_ayi()
	var g: int = Game.day_of_month()
	for m in MILLI:
		if int(m[0]) == ay and g >= int(m[1]) - 2 and g <= int(m[1]) + 1:
			return true
	return false


# Okul gönderinde bayrağın yükseklik oranı (0 = dipte/indirilmiş, 1 = tepede). -1 = gönder boş.
func _okul_oran() -> float:
	var wd: int = Game.weekday()
	var h: float = Game.hour()
	if wd == 0:
		if h < 8.333:
			return -1.0
		if h < 8.667:
			return clampf((h - 8.333) / 0.333, 0.0, 1.0)
		return 1.0
	if wd == 4:
		if h < 15.333:
			return 1.0
		if h < 15.667:
			return clampf(1.0 - (h - 15.333) / 0.333, 0.0, 1.0)
		return -1.0
	if wd >= 5:
		return -1.0
	return 1.0


func _toren_mi() -> bool:
	var wd: int = Game.weekday()
	var h: float = Game.hour()
	return (wd == 0 and h >= 8.333 and h < 8.667) or (wd == 4 and h >= 15.333 and h < 15.667)


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null:
		return
	_an += delta
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	_ruzgar_oku()
	if _root != null:
		_root.visible = not _icerde()
	var pm: Vector2 = w.main.player.position / PX
	if Game.region != _bolge or Game.day != _gun or pm.distance_to(_merkez) > YENILE_M:
		_bolge = Game.region
		_gun = Game.day
		_merkez = pm
		_kur(pm)
	_yonelt()
	_okul_guncelle(pm)


func _ruzgar_oku() -> void:
	var m: ShaderMaterial = AR._malzeme
	if AR.ENABLED and m != null:
		var r = m.get_shader_parameter("ruzgar")
		var y = m.get_shader_parameter("yon")
		if r != null:
			_ruz = float(r)
		if y != null and (y as Vector2).length() > 0.1:
			_ruz_yon = (y as Vector2).normalized()
	else:
		var hamle: float = 0.5 + 0.5 * sin(_an * 0.21) * sin(_an * 0.067 + 1.3)
		_ruz = 0.3 + 0.5 * hamle
	_mat.set_shader_parameter("ruzgar", _ruz)


func _temizle() -> void:
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_bayraklar.clear()


func _kur(pm: Vector2) -> void:
	_temizle()
	_root = Node3D.new()
	add_child(_root)
	_kamu_kur(pm)
	if BALKON_ON and BH.ENABLED:
		_balkon_kur(pm)


func _kamu_kur(pm: Vector2) -> void:
	if w.mekan == null or not w.mekan.has_method("_cerceve"):
		return
	for v in Game.venues:
		var ad: String = String(v.get("n", "")) + " "
		var uy: bool = false
		for k in KAMU:
			if ad.contains(String(k)):
				uy = true
				break
		if not uy or ad.contains("Eczanesi") or ad.contains("Lokantası") or ad.contains("Sürücü") or ad.contains("Dil Okulu"):
			continue
		if pm.distance_to(Game.venue_pos(v) / PX) > R_KUR:
			continue
		var c: Dictionary = w.mekan._cerceve(v)
		var a: Vector2 = c["a"]
		var f: Vector2 = c["f"]
		var r: Vector2 = c["r"]
		var okul: bool = ad.contains("Okulu") or ad.contains("Lisesi")
		var yan: float = 3.2 if int(v.get("id", 0)) % 2 == 0 else -3.2
		var gp: Vector2 = a + f * 1.4 + r * yan
		var gy: float = TR3.at(gp.x, gp.y)
		# gönder: kaide + boru + altın top
		var kaide: MeshInstance3D = MeshInstance3D.new()
		var km: CylinderMesh = CylinderMesh.new()
		km.top_radius = 0.16
		km.bottom_radius = 0.2
		km.height = 0.3
		km.radial_segments = 8
		kaide.mesh = km
		kaide.material_override = _gmat
		kaide.position = Vector3(gp.x, gy + 0.15, gp.y)
		_root.add_child(kaide)
		var boru: MeshInstance3D = MeshInstance3D.new()
		var bm: CylinderMesh = CylinderMesh.new()
		bm.top_radius = 0.035
		bm.bottom_radius = 0.06
		bm.height = GONDER_H
		bm.radial_segments = 6
		bm.rings = 1
		boru.mesh = bm
		boru.material_override = _gmat
		boru.position = Vector3(gp.x, gy + GONDER_H * 0.5, gp.y)
		boru.visibility_range_end = 220.0
		_root.add_child(boru)
		var top: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.08
		sm.height = 0.16
		sm.radial_segments = 8
		sm.rings = 4
		top.mesh = sm
		top.material_override = _altin
		top.position = Vector3(gp.x, gy + GONDER_H + 0.06, gp.y)
		top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(top)
		var tepe: float = gy + GONDER_H - 0.6
		var taban: float = gy + 1.4
		var bn: Node3D = _bayrak(Vector3(gp.x, tepe, gp.y), 1.0)
		var e: Dictionary = {"n": bn, "dis": Vector2.ZERO, "okul": okul, "taban": taban, "tepe": tepe, "x": gp.x, "z": gp.y, "lbl": null}
		if okul and TOREN_ON:
			var lb: Label3D = Label3D.new()
			lb.font = FONT
			lb.font_size = 44
			lb.pixel_size = 0.006
			lb.outline_size = 10
			lb.modulate = Color(1.0, 0.97, 0.85)
			lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			lb.text = "İSTİKLAL MARŞI"
			lb.position = Vector3(a.x + f.x * 2.0, TR3.at(a.x, a.y) + 4.2, a.y + f.y * 2.0)
			lb.visibility_range_end = 60.0
			lb.visible = false
			_root.add_child(lb)
			e["lbl"] = lb
		e["gonder"] = true
		_bayraklar.append(e)
		if CATI_ON:
			_cati_kur(ad, a, f)


# v350: kamu binasının çatısında, cepheden 2,2 m içeride gönder + bayrak. Bina yüksekliği city3d.height_at'ten.
func _cati_kur(ad: String, a: Vector2, f: Vector2) -> void:
	var uy: bool = false
	for k in CATI_KAMU:
		if ad.contains(String(k)):
			uy = true
			break
	if not uy or not w.city.has_method("height_at"):
		return
	var rp: Vector2 = a - f * 2.2
	var bh: float = float(w.city.height_at(int(floor(rp.x / 6.0)), int(floor(rp.y / 6.0))))
	if bh < 5.0:
		return
	var y0: float = TR3.at(rp.x, rp.y) + bh
	var boru: MeshInstance3D = MeshInstance3D.new()
	var bm: CylinderMesh = CylinderMesh.new()
	bm.top_radius = 0.035
	bm.bottom_radius = 0.06
	bm.height = CATI_H
	bm.radial_segments = 6
	bm.rings = 1
	boru.mesh = bm
	boru.material_override = _gmat
	boru.position = Vector3(rp.x, y0 + CATI_H * 0.5, rp.y)
	boru.visibility_range_end = 400.0
	boru.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(boru)
	var top: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.09
	sm.height = 0.18
	sm.radial_segments = 8
	sm.rings = 4
	top.mesh = sm
	top.material_override = _altin
	top.position = Vector3(rp.x, y0 + CATI_H + 0.07, rp.y)
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top.visibility_range_end = 250.0
	_root.add_child(top)
	var tepe: float = y0 + CATI_H - 0.7
	var bn: Node3D = _bayrak(Vector3(rp.x, tepe, rp.y), 1.2)
	_bayraklar.append({"n": bn, "dis": Vector2.ZERO, "okul": false, "taban": y0 + 1.0, "tepe": tepe, "x": rp.x, "z": rp.y, "lbl": null, "gonder": true})


# v350: 10 Kasım — kamu gönderlerinde bayrak yarıda.
func _yas_gunu() -> bool:
	return YARIYA_ON and AR.takvim_ayi() == 11 and Game.day_of_month() == 10


func _balkon_kur(pm: Vector2) -> void:
	var p: float = 0.4 if _milli_gun() else 0.05
	var sinir: int = [6, 12, 20][_kalite()]
	var adaylar: Array = []
	for ty in range(int(floor((pm.y - R_KUR) / 6.0)), int(floor((pm.y + R_KUR) / 6.0)) + 1):
		for tx in range(int(floor((pm.x - R_KUR) / 6.0)), int(floor((pm.x + R_KUR) / 6.0)) + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not BH.BALKON.has(k):
				continue
			var kd: Dictionary = BH.BALKON[k]
			for kk in kd.keys():
				var a: Array = kd[kk]
				if String(a[5]) != String(Game.region):
					continue
				var c: Vector2 = a[0]
				var dd: float = c.distance_to(pm)
				if dd > R_KUR:
					continue
				var hs: float = absf(float(hash(Vector3i(tx, ty, int((kk as Vector2i).x) * 1000 + int((kk as Vector2i).y))) % 10007)) / 10007.0
				# milli günde bayrak asan balkon, sıradan günlerde asanları da kapsar (aynı karma)
				if hs >= p:
					continue
				adaylar.append([dd, a, hs])
	adaylar.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	for i in mini(adaylar.size(), sinir):
		var a: Array = adaylar[i][1]
		var s: int = int(a[1])
		var di: Vector2 = DIS[s]
		var bo: Vector2 = BOY[s]
		var c: Vector2 = a[0]
		var yb: float = float(a[4]) + float(a[2]) + 0.15
		var yan: float = (float(a[3]) * 0.5 - 0.12) * (1.0 if float(adaylar[i][2]) * 1000.0 - floor(float(adaylar[i][2]) * 1000.0) < 0.5 else -1.0)
		var kp: Vector2 = c + di * 0.95 + bo * yan
		var taban: Vector3 = Vector3(kp.x, yb + 0.95, kp.y)
		var yon: Vector3 = (Vector3(di.x, 0.0, di.y) * 0.55 + Vector3.UP).normalized()
		var uz: float = 1.6
		var cub: MeshInstance3D = MeshInstance3D.new()
		var cm: CylinderMesh = CylinderMesh.new()
		cm.top_radius = 0.012
		cm.bottom_radius = 0.015
		cm.height = uz
		cm.radial_segments = 4
		cm.rings = 1
		cub.mesh = cm
		cub.material_override = _gmat
		cub.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cub.visibility_range_end = 120.0
		var y3: Vector3 = yon
		var x3: Vector3 = y3.cross(Vector3(bo.x, 0.0, bo.y)).normalized()
		var z3: Vector3 = x3.cross(y3).normalized()
		cub.transform = Transform3D(Basis(x3, y3, z3), taban + yon * (uz * 0.5))
		_root.add_child(cub)
		var tepe3: Vector3 = taban + yon * uz
		var bn: Node3D = _bayrak(tepe3 - Vector3(0, 0.32, 0), 0.6)
		_bayraklar.append({"n": bn, "dis": di, "okul": false, "taban": tepe3.y - 0.32, "tepe": tepe3.y - 0.32, "x": tepe3.x, "z": tepe3.z, "lbl": null})


# g = bayrak eni (m); düğümün orijini gönder üzerinde bayrağın orta yüksekliği.
func _bayrak(p: Vector3, g: float) -> Node3D:
	var n: Node3D = bayrak_dugum(g)
	n.position = p
	_root.add_child(n)
	return n


# Bayrak rüzgârın estiği yöne açılır; balkon bayrağı duvara doğru esen rüzgârda duvarın içine dönmez (dış yarım düzleme yansıtılır).
func _yonelt() -> void:
	for sn in SABIT:
		if sn == null or not is_instance_valid(sn) or not (sn as Node3D).is_inside_tree():
			continue
		var yx: Vector3 = Vector3(_ruz_yon.x, 0.0, _ruz_yon.y)
		(sn as Node3D).global_basis = Basis(yx, Vector3.UP, yx.cross(Vector3.UP))
	for e in _bayraklar:
		var n: Node3D = e["n"]
		if not is_instance_valid(n):
			continue
		var y: Vector2 = _ruz_yon
		var di: Vector2 = e["dis"]
		if di != Vector2.ZERO and y.dot(di) < 0.15:
			y = (y - di * (y.dot(di) - 0.15)).normalized()
		var x3: Vector3 = Vector3(y.x, 0.0, y.y)
		var z3: Vector3 = x3.cross(Vector3.UP)
		n.basis = Basis(x3, Vector3.UP, z3)


func _okul_guncelle(pm: Vector2) -> void:
	var oran: float = _okul_oran()
	var toren: bool = TOREN_ON and _toren_mi()
	var yas: bool = _yas_gunu()
	if yas:
		oran = minf(oran, 0.55)
	for e in _bayraklar:
		if not bool(e["okul"]):
			if bool(e.get("gonder", false)):
				var ny: Node3D = e["n"]
				if is_instance_valid(ny):
					var hy: float = lerpf(float(e["taban"]), float(e["tepe"]), 0.55) if yas else float(e["tepe"])
					ny.position = Vector3(float(e["x"]), hy, float(e["z"]))
					if yas and _yas_not != Game.day and not _icerde() and Game.hour() >= 9.08 and Game.hour() < 9.4 and pm.distance_to(Vector2(float(e["x"]), float(e["z"]))) < 60.0:
						_yas_not = Game.day
						Game.toast.emit("10 Kasım, saat 09.05'i geçiyor. Kamu binasının gönderinde bayrak yarıda; az önce şehirde sirenler çaldı, kaldırımdaki herkes bir dakika durdu. Sonra simitçi yine seslendi.")
			continue
		var n: Node3D = e["n"]
		if not is_instance_valid(n):
			continue
		if not TOREN_ON:
			continue
		n.visible = oran >= 0.0
		var y: float = lerpf(float(e["taban"]), float(e["tepe"]), maxf(oran, 0.0))
		n.position = Vector3(float(e["x"]), y, float(e["z"]))
		var lb = e.get("lbl")
		if lb != null and is_instance_valid(lb):
			var yakin: bool = pm.distance_to(Vector2(float(e["x"]), float(e["z"]))) < 45.0
			(lb as Label3D).visible = toren and yakin
			if toren and yakin and _toren_not != Game.day and not _icerde():
				_toren_not = Game.day
				Game.toast.emit(String(TOREN_NOT[Game.day % TOREN_NOT.size()]))

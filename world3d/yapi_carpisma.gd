extends RefCounted
# v166 P1: Simge yapı çarpışması. Hata: cami, saray, gar, kale, saat kulesi, anıt gibi simge yapılar (landmarks.gd)
# mekân noktasının çevresine metre ölçüsüyle kuruluyor; altındaki karolar çoğunlukla SOKAK/MEYDAN/PARK
# (tools/carpisma_denetim.py raporu: Nusretiye Camii %100, Topkapı %68, Sirkeci Garı %62 yürünebilir).
# Oyuncunun çarpışması yalnız karo türüne ve Game katı kapsüllerine baktığı için bu yapıların içinden geçiliyordu.
# Çözüm: landmarks.rebuild() her mekânın parçalarını kurduktan hemen sonra (birleştirmeden önce) buraya yollar;
# yere değen ve boy hizasını kesen her kutu/silindir parçası dünya pikselinde kapsüllere çevrilir →
# Game.set_solids("simge", ...). Oyuncu yürürken, scooterda ve kendi aracında bunlara çarpar (main._fits,
# player_car._solid_at). Yaya/trafik rotaları değişmez (is_land'e girmez).
#  * İskele binaları katı yapılmaz (vapura binmek için içinden geçilir); gökdelenler kendi kapsülünü kurar.
#  * Güvenlik: mekân noktasına etkileşim mesafesinde (main.NEAR_DIST 110 px) eskiden erişilebiliyorsa ama
#    kapsüllerle erişilemez olduysa o mekânın kapsülleri eklenmez (görev/etkileşim kilitlenmesin).
#  * Oyuncu bir kapsülün içinde kalırsa (ör. kayıttan yükleme) main._ignore_solid ile dışarı çıkabilir.
# v167 P1b: aynı kapsüller (a) kamera çarpışmasına yükseklikleriyle (city3d.top_at_px → top_at), (b) yayaların
# yürüyüşüne (npc_layer → blocks) girer: kamera caminin/garın içine girmez, yayalar duvarın içinden yürümez.
# KAPATMA: ENABLED = false → simge yapılar eskisi gibi içinden geçilir.

const ENABLED: bool = true
const PX: float = 8.0                 # 1 m = 8 px
const STRIP_PX: float = 24.0          # geniş kutu bu kalınlıkta şeritlere bölünür (köşe boşluğu ≤ 1.5 m yarıçap)
const MIN_HALF_M: float = 0.18        # bundan ince parça (cam, saat kadranı) katı değil
const LOW_M: float = 1.2              # parçanın altı zeminden en fazla bu kadar yukarıdaysa yere değer
const HIGH_M: float = 0.9             # parçanın üstü zeminden en az bu kadar yüksekse yolu keser
const REACH_PX: float = 104.0         # main.NEAR_DIST (110) içinde kalan erişim halkası


static func skip(n: String) -> bool:
	return n.contains("İskelesi")


# root: landmarks düğümü; from_idx: bu mekândan önceki çocuk sayısı. gy: mekân noktasının zemin yüksekliği (m).
# Kapsülleri out'a ekler (dünya pikseli): [a, b, r, üst_y_m]. 4. öğe Game.solid_at'te okunmaz; top_at/blocks
# yalnız 4 öğeli (simge) kapsüllere bakar. pv: mekânın 2D konumu (px).
static func collect(root: Node3D, from_idx: int, gy: float, pv: Vector2, out: Array) -> void:
	if not ENABLED:
		return
	var caps: Array = []
	var kids: Array = root.get_children()
	var stack: Array = []
	for i in range(from_idx, kids.size()):
		stack.append(kids[i])
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		for ch in nd.get_children():
			stack.append(ch)
		var mi: MeshInstance3D = nd as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.visible:
			continue
		if mi.has_meta("keep"):
			continue                                      # dönen saat kolları vb.
		_piece(root, mi, gy, caps)
	if caps.is_empty():
		return
	if _reachable(pv, []) and not _reachable(pv, caps):
		push_warning("yapi_carpisma: mekân erişilemez olurdu, katı yapılmadı: %s" % str(pv))
		return
	out.append_array(caps)


static func _rel(nd: Node, root: Node) -> Transform3D:
	var t: Transform3D = Transform3D.IDENTITY
	var n: Node = nd
	while n != null and n != root:
		var n3: Node3D = n as Node3D
		if n3 != null:
			t = n3.transform * t
		n = n.get_parent()
	return t


static func _piece(root: Node3D, mi: MeshInstance3D, gy: float, caps: Array) -> void:
	var bb: AABB = mi.mesh.get_aabb()
	var xf: Transform3D = _rel(mi, root)
	var ymin: float = 1.0e9
	var ymax: float = -1.0e9
	for i in 8:
		var c: Vector3 = xf * bb.get_endpoint(i)
		ymin = minf(ymin, c.y)
		ymax = maxf(ymax, c.y)
	if ymin > gy + LOW_M or ymax < gy + HIGH_M:
		return
	var cen3: Vector3 = xf * bb.get_center()
	var cen: Vector2 = Vector2(cen3.x, cen3.z) * PX
	var ex3: Vector3 = xf.basis * Vector3(bb.size.x, 0.0, 0.0)
	var ez3: Vector3 = xf.basis * Vector3(0.0, 0.0, bb.size.z)
	var u: Vector2 = Vector2(ex3.x, ex3.z) * PX
	var v: Vector2 = Vector2(ez3.x, ez3.z) * PX
	var lu: float = u.length()
	var lv: float = v.length()
	if lu < 0.001 or lv < 0.001:
		return
	if mi.mesh is CylinderMesh or mi.mesh is SphereMesh:
		var r: float = maxf(lu, lv) * 0.5
		if r < MIN_HALF_M * PX:
			return
		caps.append([cen, cen, r, ymax])
		return
	# kutu: uzun eksen boyunca şeritler
	var ua: Vector2 = u / lu
	var va: Vector2 = v / lv
	var hl: float = lu * 0.5
	var hs: float = lv * 0.5
	if lv > lu:
		ua = v / lv
		va = u / lu
		hl = lv * 0.5
		hs = lu * 0.5
	if hs < MIN_HALF_M * PX:
		return
	var n: int = maxi(1, int(ceil(hs * 2.0 / STRIP_PX)))
	var rs: float = hs / float(n)
	var half: float = maxf(0.0, hl - rs)
	for i in n:
		var off: float = -hs + rs * float(2 * i + 1)
		var c: Vector2 = cen + va * off
		caps.append([c - ua * half, c + ua * half, rs, ymax])


# Mekân noktasının çevresinde (etkileşim mesafesi içinde) yürünebilir ve kapsül dışı bir nokta var mı?
static func _reachable(pv: Vector2, caps: Array) -> bool:
	if _free(pv, caps):
		return true
	var r: float = 16.0
	while r <= REACH_PX:
		for a in 24:
			var q: Vector2 = pv + Vector2.from_angle(float(a) * TAU / 24.0) * r
			if _free(q, caps):
				return true
		r += 12.0
	return false


static func _free(q: Vector2, caps: Array) -> bool:
	if not Game.is_land(q):
		return false
	for e in caps:
		var c: Array = e
		var a: Vector2 = c[0]
		var b: Vector2 = c[1]
		var rr: float = float(c[2]) + 4.0
		var ab: Vector2 = b - a
		var l2: float = ab.length_squared()
		var t: float = 0.0
		if l2 > 0.0001:
			t = clampf((q - a).dot(ab) / l2, 0.0, 1.0)
		if q.distance_squared_to(a + ab * t) < rr * rr:
			return false
	return true


# v167: p noktasındaki simge yapının çatı/üst yüksekliği (m, mutlak). Yoksa -1e9. Kamera çarpışması.
static func top_at(p: Vector2) -> float:
	var best: float = -1.0e9
	if not ENABLED or Game._solid_grid.is_empty():
		return best
	var gk: Vector2i = Vector2i(int(floor(p.x / Game.SOLID_CELL)), int(floor(p.y / Game.SOLID_CELL)))
	if not Game._solid_grid.has(gk):
		return best
	var lst: Array = Game._solid_grid[gk]
	for e in lst:
		var c: Array = e
		if c.size() < 4 or float(c[3]) <= best:
			continue
		if _in_cap(p, c, 0.0):
			best = float(c[3])
	return best


# v167: yaya bu noktaya adım atabilir mi? Simge yapı kapsülünün içindeyse hayır.
static func blocks(p: Vector2) -> bool:
	if not ENABLED or Game._solid_grid.is_empty():
		return false
	var gk: Vector2i = Vector2i(int(floor(p.x / Game.SOLID_CELL)), int(floor(p.y / Game.SOLID_CELL)))
	if not Game._solid_grid.has(gk):
		return false
	var lst: Array = Game._solid_grid[gk]
	for e in lst:
		var c: Array = e
		if c.size() >= 4 and _in_cap(p, c, 2.0):
			return true
	return false


static func _in_cap(p: Vector2, c: Array, pad: float) -> bool:
	var a: Vector2 = c[0]
	var b: Vector2 = c[1]
	var rr: float = float(c[2]) + pad
	var ab: Vector2 = b - a
	var l2: float = ab.length_squared()
	var t: float = 0.0
	if l2 > 0.0001:
		t = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_squared_to(a + ab * t) < rr * rr

extends RefCounted
# v404 L1-c "camilerin çevre meydanı bank+ağaç, avluda güvercin" (kullanıcı 09.12 gerçekçilik ilkesi):
#  * Her gerçek ölçülü caminin (cami3d) çevresinde, harim/avlu duvarının 6-7 m dışındaki meydan karolarında yaşlı
#    çınarlar: gövde Ø ~0,8 m, 5,5 m'de dallanır, taç ~11 m genişlik / ~13 m boy (Sultanahmet ve Süleymaniye dış
#    avlusundaki çınarlar gibi). Taçlar cadde ağaçlarıyla aynı rüzgâr + mevsim malzemesinde (agac_ruzgar3d).
#  * Ağaçların arasında, duvar dibine 3,5 m mesafede camiye bakan dökme demir ayaklı ahşap banklar (1,8 m, oturak 45 cm).
#  * Ana taç kapının, yan kapıların ve kıble tarafının önü boş bırakılır; bank ve ağaçlar çarpışma kapsülü alır
#    (yayalar da içinden geçmez).
#  * Avlunun taş zemininde şadırvanın çevresinde 14-25 güvercin: gagalar, oyuncu 3 m'ye girince sekerek kenara kaçar,
#    akşam karanlığında çekilir. Avlusu olmayan camide kapı önünde.
# Bağlar: landmarks._build_one (cami3d.build'den sonra), landmarks.rebuild (çarpışma "cami_cevre"),
#  world3d._update_daylight (güvercin gece/oyuncu). KAPATMA: ENABLED = false.

const OT = preload("res://systems/oturma.gd")   # v419 E3 oturak kaydı
const ENABLED: bool = true
const CP = preload("res://world3d/cami_plan.gd")
const TR = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const AR = preload("res://world3d/agac_ruzgar3d.gd")
const PX: float = 8.0
const AGAC_OFS: float = 6.5          # duvardan ağaç sırasına (m)
const BANK_OFS: float = 3.5          # duvardan bank sırasına (m)
const AGAC_ARA: float = 9.0
const AGAC_MAX: int = 16
const BANK_MAX: int = 12
const GUVERCIN_SHADER: String = """
shader_type spatial;
// v404 cami avlusu güvercini: gagalama + oyuncudan sekerek kaçma + gece çekilme (cami_cevre3d.gd)
uniform vec3 oyuncu = vec3(0.0, -999.0, 0.0);
uniform float gorun = 1.0;
float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() {
	float id = float(INSTANCE_ID);
	float ph = h1(id + 0.37) * 20.0;
	float t = TIME * (0.7 + h1(id) * 0.5) + ph;
	float c = fract(t);
	float peck = smoothstep(0.0, 0.08, c) * (1.0 - smoothstep(0.16, 0.26, c));
	float a = -0.8 * peck * step(0.4, h1(floor(t) + id * 3.1));
	vec3 v = VERTEX - vec3(0.0, 0.1, 0.0);
	v = vec3(v.x, v.y * cos(a) - v.z * sin(a), v.y * sin(a) + v.z * cos(a));
	vec3 wo = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 dv = wo.xz - oyuncu.xz;
	float d = length(dv);
	float k = 1.0 - smoothstep(1.4, 3.2, d);
	vec2 yon = d > 0.01 ? dv / d : vec2(1.0, 0.0);
	vec3 kac = vec3(yon.x, 0.0, yon.y) * k * 2.2 + vec3(0.0, k * 0.22 * abs(sin(TIME * 11.0 + ph)), 0.0);
	VERTEX = (v + vec3(0.0, 0.1, 0.0)) * gorun + inverse(mat3(MODEL_MATRIX)) * kac;
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.85;
}
"""

static var caps: Array = []          # landmarks.rebuild sıfırlar ve Game.set_solids("cami_cevre") ile kaydeder
static var _mat: StandardMaterial3D = null
static var _guv_mat: ShaderMaterial = null
static var _bank: ArrayMesh = null
static var _govde: ArrayMesh = null
static var _tac: ArrayMesh = null
static var _guv: ArrayMesh = null


static func build(L: Node3D, v: Dictionary) -> void:
	if not ENABLED or Game.land == null or Game.land.is_empty():
		return
	_hazirla()
	var pl: Dictionary = CP.plan(v, Game.land, Game.world_size)
	var s: Dictionary = pl["s"]
	var rs: Array = pl["rs"]
	var xm: float = 0.0
	var z_on: float = 1.0e9
	var z_arka: float = -1.0e9
	for r0 in rs:
		var r: Array = r0
		xm = maxf(xm, float(r[2]))
		z_on = minf(z_on, float(r[1]) - float(r[3]))
		z_arka = maxf(z_arka, float(r[1]) + float(r[3]))
	var z0: float = float(s["z0"])
	var av: Array = s["avlu"]
	var avc: float = 1.0e9
	if av.size() == 2:
		avc = z0 - float(s["d"]) * 0.5 - float(s["sc"]) - float(av[1]) * 0.5
	var agaclar: Array = []          # [Vector2 dünya m, iç yön]
	for nk in _cevre(xm + AGAC_OFS, z_on - AGAC_OFS, z_arka + AGAC_OFS, AGAC_ARA):
		if agaclar.size() >= AGAC_MAX:
			break
		var lp: Vector2 = nk[0]
		if _kapi_onu(lp, xm, z_on, z_arka, z0, avc):
			continue
		var wp: Vector2 = CP.to_px(pl, lp.x, lp.y)
		if not _uygun(pl, wp, 3.0, [2]) or _yakin(agaclar, wp, 7.5):
			continue
		agaclar.append([wp, nk[1]])
	var banklar: Array = []
	for nk2 in _cevre(xm + BANK_OFS, z_on - BANK_OFS, z_arka + BANK_OFS, 6.0):
		if banklar.size() >= BANK_MAX:
			break
		var lp2: Vector2 = nk2[0]
		if _kapi_onu(lp2, xm, z_on, z_arka, z0, avc):
			continue
		var wp2: Vector2 = CP.to_px(pl, lp2.x, lp2.y)
		if not _uygun(pl, wp2, 1.3, [1, 2]) or _yakin(banklar, wp2, 5.0) or _yakin(agaclar, wp2, 3.0):
			continue
		banklar.append([wp2, nk2[1]])
	var yaw: float = float(pl["yaw"])
	var hs: int = absi(hash(String(v.get("n", ""))))
	if not agaclar.is_empty():
		var tg: Array = []
		for i in agaclar.size():
			var a: Array = agaclar[i]
			var p: Vector2 = a[0]
			var sk: float = 0.85 + float((hs + i * 37) % 30) / 100.0
			var b: Basis = Basis(Vector3.UP, float((hs + i * 53) % 628) / 100.0).scaled(Vector3(sk, sk, sk))
			tg.append(Transform3D(b, Vector3(p.x / PX, TR.at(p.x / PX, p.y / PX) - 0.05, p.y / PX)))
			caps.append([p - Vector2(0.0, 0.01), p + Vector2(0.0, 0.01), 0.5 * PX * sk])
		_mm(L, _govde, _mat, tg, 160.0, false)
		_mm(L, _tac, AR.malzeme(_mat), tg, 220.0, true)
	if not banklar.is_empty():
		var tb: Array = []
		for bk in banklar:
			var ba: Array = bk
			var bp: Vector2 = ba[0]
			var ic: Vector2 = ba[1]
			var bb: Basis = Basis(Vector3.UP, yaw + atan2(ic.x, ic.y))   # yerel +z (oturanın baktığı) → camiye doğru
			tb.append(Transform3D(bb, Vector3(bp.x / PX, TR.at(bp.x / PX, bp.y / PX), bp.y / PX)))
			OT.kaydet(bp, Vector2(bb.z.x, bb.z.z), "Cami bankı")   # v419 E3 oturulabilir
			var ex: Vector3 = bb.x * 0.8
			caps.append([bp - Vector2(ex.x, ex.z) * PX, bp + Vector2(ex.x, ex.z) * PX, 0.28 * PX])
		_mm(L, _bank, _mat, tb, 90.0, false)
	_guvercinler(L, pl, s, avc, hs)


# Güvercinler: avluda şadırvanın çevresi; avlu yoksa kapının önü.
static func _guvercinler(L: Node3D, pl: Dictionary, s: Dictionary, avc: float, hs: int) -> void:
	var av: Array = s["avlu"]
	var mrk: Vector2 = Vector2(0.0, avc)
	var r0: float = 3.0
	var r1: float = 8.0
	var aw: float = 0.0
	if av.size() == 2:
		aw = float(av[0])
		var ad: float = float(av[1])
		var k: float = clampf(aw / 45.0, 0.7, 1.3)
		var pd: float = clampf(ad * 0.14, 4.5, 7.0)
		r0 = 3.4 * k
		r1 = maxf(r0 + 2.0, minf(aw, ad) * 0.5 - pd - 1.2)
	else:
		mrk = CP.entrance(s)
		r0 = 1.5
		r1 = 6.0
	var n: int = 14 + hs % 12
	var tl: Array = []
	for i in n * 3:
		if tl.size() >= n:
			break
		var a: float = float((hs + i * 97) % 628) / 100.0
		var rr: float = lerpf(r0, r1, sqrt(float(((hs >> 3) + i * 61) % 100) / 100.0))
		var lp: Vector2 = mrk + Vector2(cos(a), sin(a)) * rr
		var wp: Vector2 = CP.to_px(pl, lp.x, lp.y)
		if aw == 0.0 and not _uygun_karo(wp, [1, 2]):
			continue
		var y: float = TR.at(wp.x / PX, wp.y / PX) + 0.06
		tl.append(Transform3D(Basis(Vector3.UP, float((hs + i * 41) % 628) / 100.0), Vector3(wp.x / PX, y, wp.y / PX)))
	if not tl.is_empty():
		_mm(L, _guv, _guv_mat, tl, 60.0, false)


# world3d._update_daylight her kare: gece güvercinler çekilir; oyuncunun konumu (dünya m) kaçış için.
static func guncelle(gece: float, oyuncu: Vector3) -> void:
	if _guv_mat == null:
		return
	_guv_mat.set_shader_parameter("gorun", 1.0 - smoothstep(0.45, 0.7, gece))
	_guv_mat.set_shader_parameter("oyuncu", oyuncu)


static func _mm(L: Node3D, mesh: Mesh, mat: Material, tl: Array, menzil: float, golge: bool) -> void:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = tl.size()
	for i in tl.size():
		mm.set_instance_transform(i, tl[i])
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.visibility_range_end = menzil
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if golge else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("keep", true)       # landmarks._merge ve yapi_carpisma dokunmasın
	L.add_child(mi)


# Dikdörtgen çevre üstünde aralıklı noktalar: [yerel nokta, içe (camiye) bakan yön].
static func _cevre(x: float, z_on: float, z_arka: float, ara: float) -> Array:
	var out: Array = []
	var nx: int = maxi(1, int(floor(2.0 * x / ara)))
	for i in nx + 1:
		var px: float = -x + 2.0 * x * float(i) / float(nx)
		out.append([Vector2(px, z_on), Vector2(0.0, 1.0)])
		out.append([Vector2(px, z_arka), Vector2(0.0, -1.0)])
	var nz: int = maxi(1, int(floor((z_arka - z_on) / ara)))
	for j in range(1, nz):
		var pz: float = z_on + (z_arka - z_on) * float(j) / float(nz)
		out.append([Vector2(x, pz), Vector2(-1.0, 0.0)])
		out.append([Vector2(-x, pz), Vector2(1.0, 0.0)])
	return out


# Taç kapı (ön orta), avlu yan kapıları, harim yan kapıları ve kıble tarafı ortası boş kalsın.
static func _kapi_onu(lp: Vector2, xm: float, z_on: float, z_arka: float, z0: float, avc: float) -> bool:
	if lp.y <= z_on + 0.5 or lp.y >= z_arka - 0.5:
		return absf(lp.x) < 8.0
	if absf(lp.x) >= xm:
		return absf(lp.y - avc) < 5.0 or absf(lp.y - z0) < 5.0
	return false


static func _uygun(pl: Dictionary, wp: Vector2, pay_m: float, izin: Array) -> bool:
	if CP.alanda(pl, wp, 1.0):
		return false
	for o in [Vector2.ZERO, Vector2(pay_m, 0.0), Vector2(-pay_m, 0.0), Vector2(0.0, pay_m), Vector2(0.0, -pay_m)]:
		var ov: Vector2 = o
		if not _uygun_karo(wp + ov * PX, izin):
			return false
	if not Game.nearest_venue(wp, 4.0 * PX).is_empty():
		return false                                      # dükkân/mekân kapısının önü boş
	return true


static func _uygun_karo(wp: Vector2, izin: Array) -> bool:
	return izin.has(CP._tile(Game.land, wp))


static func _yakin(lst: Array, wp: Vector2, m: float) -> bool:
	for e in lst:
		var a: Array = e
		if (a[0] as Vector2).distance_to(wp) < m * PX:
			return true
	return false


static func _hazirla() -> void:
	if _mat != null:
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sh: Shader = Shader.new()
	sh.code = GUVERCIN_SHADER
	_guv_mat = ShaderMaterial.new()
	_guv_mat.shader = sh
	# bank: dökme demir yan ayaklar + 3 oturak, 2 sırt tahtası (gerçek ölçü: 1,8 m, oturak 45 cm, sırt 85 cm)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var demir: Color = Color(0.1, 0.11, 0.1)
	var tahta: Color = Color(0.5, 0.33, 0.19)
	for sx in [-0.8, 0.8]:
		VM.box(st, Vector3(float(sx), 0.22, 0.0), Vector3(0.06, 0.44, 0.45), demir)
		VM.box(st, Vector3(float(sx), 0.66, -0.2), Vector3(0.05, 0.48, 0.05), demir)
	for i in 3:
		VM.box(st, Vector3(0.0, 0.46, -0.13 + float(i) * 0.13), Vector3(1.8, 0.04, 0.1), tahta)
	for i in 2:
		VM.box(st, Vector3(0.0, 0.66 + float(i) * 0.17, -0.21), Vector3(1.8, 0.1, 0.035), tahta)
	st.generate_normals()
	_bank = st.commit()
	# çınar gövdesi: kalın, alacalı gri-bej; 5,5 m'de iki ana dala ayrılır; dibinde toprak halkası
	var sg: SurfaceTool = SurfaceTool.new()
	sg.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kabuk: Color = Color(0.58, 0.56, 0.47)
	_silindir(sg, Vector3.ZERO, Vector3(0.0, 5.6, 0.0), 0.42, 0.3, kabuk, 9)
	_silindir(sg, Vector3(0.0, 5.3, 0.0), Vector3(1.6, 8.6, -0.7), 0.24, 0.13, kabuk.darkened(0.05), 7)
	_silindir(sg, Vector3(0.0, 5.3, 0.0), Vector3(-1.4, 8.4, 1.0), 0.24, 0.13, kabuk.darkened(0.05), 7)
	_silindir(sg, Vector3(0.0, 5.0, 0.0), Vector3(0.3, 9.5, 0.4), 0.2, 0.1, kabuk.darkened(0.08), 6)
	sg.generate_normals()
	_govde = sg.commit()
	# taç: üst üste binen basık yumaklar (agac_ruzgar: COLOR.a 1 → mevsim tonu alır)
	var sc: SurfaceTool = SurfaceTool.new()
	sc.begin(Mesh.PRIMITIVE_TRIANGLES)
	_yumak(sc, Vector3(0.0, 9.0, 0.0), 4.6, 3.3, Color(0.29, 0.43, 0.19))
	_yumak(sc, Vector3(1.9, 10.4, -0.9), 3.2, 2.6, Color(0.33, 0.48, 0.21))
	_yumak(sc, Vector3(-1.8, 10.0, 1.3), 3.4, 2.6, Color(0.27, 0.41, 0.18))
	_yumak(sc, Vector3(0.3, 11.6, 0.4), 2.6, 2.1, Color(0.35, 0.5, 0.22))
	sc.generate_normals()
	_tac = sc.commit()
	# güvercin (meydan_guvercin3d ile aynı oran: 32 cm boy)
	var sp: SurfaceTool = SurfaceTool.new()
	sp.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gri: Color = Color(0.55, 0.57, 0.62)
	VM.box(sp, Vector3(0.0, 0.11, 0.0), Vector3(0.11, 0.1, 0.22), gri)
	VM.box(sp, Vector3(0.0, 0.17, -0.09), Vector3(0.08, 0.08, 0.07), Color(0.4, 0.5, 0.48))
	VM.box(sp, Vector3(0.0, 0.21, -0.12), Vector3(0.065, 0.06, 0.07), gri)
	VM.box(sp, Vector3(0.0, 0.2, -0.165), Vector3(0.02, 0.02, 0.03), Color(0.2, 0.2, 0.2))
	VM.box(sp, Vector3(0.0, 0.13, 0.04), Vector3(0.13, 0.04, 0.17), Color(0.45, 0.47, 0.52))
	VM.box(sp, Vector3(0.0, 0.12, 0.15), Vector3(0.08, 0.025, 0.08), Color(0.25, 0.26, 0.3))
	VM.box(sp, Vector3(0.025, 0.03, 0.0), Vector3(0.012, 0.06, 0.012), Color(0.8, 0.35, 0.35))
	VM.box(sp, Vector3(-0.025, 0.03, 0.0), Vector3(0.012, 0.06, 0.012), Color(0.8, 0.35, 0.35))
	sp.generate_normals()
	_guv = sp.commit()


# a → b ekseni boyunca kesik koni (yan yüzler).
static func _silindir(st: SurfaceTool, a: Vector3, b: Vector3, ra: float, rb: float, col: Color, n: int) -> void:
	var ax: Vector3 = (b - a).normalized()
	var u: Vector3 = ax.cross(Vector3.FORWARD if absf(ax.y) > 0.9 else Vector3.UP).normalized()
	var w: Vector3 = ax.cross(u)
	for i in n:
		var a0: float = TAU * float(i) / float(n)
		var a1: float = TAU * float(i + 1) / float(n)
		var d0: Vector3 = u * cos(a0) + w * sin(a0)
		var d1: Vector3 = u * cos(a1) + w * sin(a1)
		var tone: Color = col.darkened(0.08 * float(i % 3))   # alacalı kabuk
		st.set_color(tone)
		st.add_vertex(a + d0 * ra)
		st.add_vertex(b + d0 * rb)
		st.add_vertex(b + d1 * rb)
		st.add_vertex(a + d0 * ra)
		st.add_vertex(b + d1 * rb)
		st.add_vertex(a + d1 * ra)


# Basık, hafif yamuk küre (6 halka × 9 dilim).
static func _yumak(st: SurfaceTool, c: Vector3, r: float, ry: float, col: Color) -> void:
	var halka: int = 6
	var dilim: int = 9
	for i in halka:
		var t0: float = PI * float(i) / float(halka)
		var t1: float = PI * float(i + 1) / float(halka)
		for j in dilim:
			var p0: float = TAU * float(j) / float(dilim)
			var p1: float = TAU * float(j + 1) / float(dilim)
			var q: Array = [_kp(c, r, ry, t0, p0), _kp(c, r, ry, t1, p0), _kp(c, r, ry, t1, p1), _kp(c, r, ry, t0, p1)]
			st.set_color(col.lightened(0.06) if (i + j) % 3 == 0 else col)
			st.add_vertex(q[0])
			st.add_vertex(q[1])
			st.add_vertex(q[2])
			st.add_vertex(q[0])
			st.add_vertex(q[2])
			st.add_vertex(q[3])


static func _kp(c: Vector3, r: float, ry: float, t: float, p: float) -> Vector3:
	var bozu: float = 1.0 + 0.12 * sin(p * 3.0 + t * 2.0)    # yumru yumru kenar
	return c + Vector3(sin(t) * cos(p) * r * bozu, cos(t) * ry, sin(t) * sin(p) * r * bozu)

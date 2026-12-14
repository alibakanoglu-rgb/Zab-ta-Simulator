extends Node3D
# v104 ACİL: Eklemli (körüklü) T1 tramvayı.
# Eski T1 gövdesi 30 m tek parça kutuydu: kurplarda dönmüyor, köşede binaların içinden geçiyordu. Artık gövde
# 4 modül (iki uçta kabin, ortada iki yolcu modülü) + 3 körükten oluşur. Her modülün ön ve arka ucu ray eğrisinin
# üstünde ayrı ayrı örneklenir; modül bu iki noktanın arasına yerleşir → tramvay kurpta gerçekten kıvrılır.
#   * Düşük tabanlı Citadis tarzı: beyaz gövde, turkuaz şerit, geniş cam bandı, eğik ön cam, kabinde hat
#     göstergesi (gece yanar), ön farlar / arka stoplar, orta modüllerde pantograf, her modülde bir çift kapı.
#   * Çift hat: T1 tramvayları yönüne göre sağ raydan gider (vehicles.gd ray1 şeridi 14 px = 1.75 m).
# İç mekân için hazırlık (sonra detaylanacak): gövde yerel koordinatı tek bir "plan" (z −15..15, x ±1.18 iç,
# zemin 0.35, tavan 2.6 — data/arac_ici.json "tramvay_t1"). body_xf(…, z) bir plan noktasının hangi modülde ve
# dünyada nerede olduğunu verir; iç mekân sistemi binilen tramvayı hide_v ile dışarıdan gizleyebilir.
# Kullananlar: world3d (gövde; eski "tram" MultiMesh'i gizlenir), tram_kapi3d (yolcu/kapı modül modül).
# KAPATMA: ENABLED = false → v103'teki tek parça gövde (ray eğrileri ve koridor yine yeni kalır).

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR = preload("res://world3d/terrain3d.gd")
const TV = preload("res://world/tramvay.gd")
const Veh = preload("res://world/vehicles.gd")
const PX: float = 8.0
const W: float = 2.65
const LEN: float = 30.0
# [z0, z1, mesh türü] — gövde planında (ön −Z). 0 ön kabin, 1/2 yolcu modülü, 3 arka kabin
const MODS: Array = [[-15.0, -7.6, 0], [-7.4, -0.1, 1], [0.1, 7.4, 2], [7.6, 15.0, 3]]
const JOINTS: Array = [-7.5, 0.0, 7.5]
const DOORS: Array = [-10.5, -3.5, 3.5, 10.5]
const CULL_M: float = 260.0
const WHITE: Color = Color(0.94, 0.95, 0.96, 0.5)
const TEAL: Color = Color(0.1, 0.55, 0.6, 0.5)
const DARK: Color = Color(0.16, 0.17, 0.19, 0.5)
const DOORC: Color = Color(0.22, 0.3, 0.34, 0.5)
const LED: Color = Color(1.0, 0.62, 0.12, 1.0)

var _wd = null
var _mms: Array = []                        # MultiMesh: 0-3 modül türleri, 4 körük
var hide_v: Dictionary = {}                 # iç mekân sistemi binilen tramvayı buraya yazar: dış gövde çizilmez


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	var meshes: Array = [_module(0), _module(1), _module(2), _module(3), _bellows()]
	for mesh in meshes:
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = 0
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = wd.veh_mat
		add_child(mmi)
		_mms.append(mmi)


static func is_t1(tr0, v: Dictionary) -> bool:
	var pi: int = int(v.get("path", -1))
	return pi >= 0 and pi < tr0.paths.size() and String(tr0.paths[pi]["id"]) == TV.PATH_ID


# Hat üstünde s noktası (uçlardan taşarsa son doğrultuda uzatılır), aracın şeridine kaydırılmış (vehicles.pose_of gibi).
static func _pt(tr0, p: Dictionary, s: float, vdir: float, lane: float) -> Vector2:
	var ln: float = float(p["len"])
	var smp: Array = tr0._sample(p, clampf(s, 0.0, ln))
	var pos: Vector2 = smp[0]
	var sd: Vector2 = smp[1]
	if s < 0.0:
		pos += sd * s
	elif s > ln:
		pos += sd * (s - ln)
	var dir: Vector2 = sd * vdir
	return pos + Vector2(-dir.y, dir.x) * -lane


# Gövde planındaki z aralığını (z0 önde, z1 arkada) rayın üstüne oturtan dönüşüm; kökeni aralığın ortası.
static func span_xf(wd, tr0, v: Dictionary, z0: float, z1: float) -> Transform3D:
	var zc: float = (z0 + z1) * 0.5
	if not ENABLED:
		var pose: Array = tr0.pose_of(v)
		var w0: Vector3 = wd.p3(pose[0], 0.0)
		var xf0: Transform3D = Transform3D(TR.tilt(w0, wd.yaw_of(pose[1]), 2.0), w0)
		return xf0 * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, zc))
	var p: Dictionary = tr0.paths[int(v["path"])]
	var s: float = float(v["s"])
	var vd: float = float(v["dir"])
	var lane: float = float(v["lane"]) + float(v.get("pull", 0.0)) * Veh.PULL_PX
	var f: Vector2 = _pt(tr0, p, s - z0 * PX * vd, vd, lane)
	var r: Vector2 = _pt(tr0, p, s - z1 * PX * vd, vd, lane)
	var fwd: Vector2 = f - r
	if fwd.length() < 0.01:
		fwd = tr0.pose_of(v)[1]
	var w: Vector3 = wd.p3((f + r) * 0.5, 0.0)
	return Transform3D(TR.tilt(w, wd.yaw_of(fwd.normalized()), maxf(1.0, (z1 - z0) * 0.5)), w)


static func module_of(z: float) -> int:
	for i in MODS.size():
		if z <= float(MODS[i][1]) + 0.1:
			return i
	return MODS.size() - 1


static func module_xf(wd, tr0, v: Dictionary, mi: int) -> Transform3D:
	var m: Array = MODS[mi]
	return span_xf(wd, tr0, v, float(m[0]), float(m[1]))


# İç mekân kancası: gövde planındaki bir nokta (x, y, z) dünyada nerede (hangi modülde olduğu otomatik).
static func body_point(wd, tr0, v: Dictionary, local: Vector3) -> Vector3:
	var mi: int = module_of(local.z)
	var m: Array = MODS[mi]
	var zc: float = (float(m[0]) + float(m[1])) * 0.5
	return module_xf(wd, tr0, v, mi) * Vector3(local.x, local.y, local.z - zc)


func _process(_d: float) -> void:
	if _wd == null or _wd.main == null or _wd.main.traffic == null:
		return
	var tr0 = _wd.main.traffic
	var me: Vector3 = _wd.p3(_wd.main.player.position, 0.0)
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam != null:
		me = cam.global_position
	var list: Array = []
	for v in preload("res://world/trafik_lod.gd").ozel(tr0):   # v461 kısa liste
		var vd: Dictionary = v
		if not is_t1(tr0, vd) or (not hide_v.is_empty() and is_same(vd, hide_v)):
			continue
		var pose: Array = tr0.pose_of(vd)
		if _wd.p3(pose[0], 0.0).distance_to(me) < CULL_M:
			list.append(vd)
	for k in 5:
		var mm: MultiMesh = (_mms[k] as MultiMeshInstance3D).multimesh
		var need: int = list.size() * (3 if k == 4 else 1)
		if mm.instance_count != need:
			mm.instance_count = need
	for n in list.size():
		var v2: Dictionary = list[n]
		for mi in MODS.size():
			var kind: int = int(MODS[mi][2])
			(_mms[kind] as MultiMeshInstance3D).multimesh.set_instance_transform(n, module_xf(_wd, tr0, v2, mi))
		for j in JOINTS.size():
			var jz: float = float(JOINTS[j])
			(_mms[4] as MultiMeshInstance3D).multimesh.set_instance_transform(n * 3 + j, span_xf(_wd, tr0, v2, jz - 0.6, jz + 0.6))


# ---------- modeller (modülün kendi yerel ekseni: merkez 0, ön −Z) ----------
func _module(kind: int) -> ArrayMesh:
	var m: Array = MODS[kind]
	var l: float = float(m[1]) - float(m[0])
	var zc: float = (float(m[0]) + float(m[1])) * 0.5
	var hl: float = l * 0.5
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cab_f: bool = kind == 0
	var cab_r: bool = kind == 3
	var zs: float = -hl + (0.55 if cab_f else 0.0)            # düz gövdenin önü (kabinde burun ayrı)
	var ze: float = hl - (0.55 if cab_r else 0.0)
	var bl: float = ze - zs
	var bc: float = (zs + ze) * 0.5
	VM.box(st, Vector3(0, 0.27, bc), Vector3(W - 0.1, 0.26, bl), DARK)                  # etek / boji örtüsü
	VM.box(st, Vector3(0, 0.95, bc), Vector3(W, 1.1, bl), WHITE)                        # alt gövde
	VM.box(st, Vector3(0, 1.56, bc), Vector3(W + 0.01, 0.12, bl), TEAL)                 # şerit
	VM.box(st, Vector3(0, 2.2, bc), Vector3(W, 1.16, bl - 0.1), VM.GLASS)               # cam bandı
	VM.box(st, Vector3(0, 2.98, bc), Vector3(W, 0.36, bl), WHITE)                       # tavan kenarı
	VM.box(st, Vector3(0, 3.2, bc), Vector3(W - 0.3, 0.12, bl - 0.2), WHITE)            # tavan
	# pencere dikmeleri (kapı boşluğunda yok)
	var door_z: float = 99.0
	for dz in DOORS:
		if float(dz) >= float(m[0]) and float(dz) <= float(m[1]):
			door_z = float(dz) - zc
	var z: float = zs + 0.08
	while z < ze:
		if absf(z - door_z) > 0.7:
			VM.box(st, Vector3(0, 2.2, z), Vector3(W + 0.012, 1.16, 0.1), WHITE)
		z += 1.15
	if door_z < 50.0:
		for sx in [-1.0, 1.0]:
			var x: float = float(sx) * (W * 0.5 + 0.006)
			VM.box(st, Vector3(x, 1.55, door_z), Vector3(0.02, 2.4, 1.2), DOORC)        # kapı kanatları (camlı)
			VM.box(st, Vector3(x, 1.55, door_z), Vector3(0.025, 2.4, 0.04), DARK)       # orta conta
			VM.box(st, Vector3(x, 1.55, door_z - 0.62), Vector3(0.025, 2.46, 0.05), DARK)
			VM.box(st, Vector3(x, 1.55, door_z + 0.62), Vector3(0.025, 2.46, 0.05), DARK)
			VM.box(st, Vector3(x, 1.9, door_z), Vector3(0.03, 0.06, 1.1), Color(0.95, 0.78, 0.15, 0.5))   # sarı tutamak bandı
	if kind == 1 or kind == 2:
		VM.box(st, Vector3(0, 3.38, 0), Vector3(1.2, 0.24, 1.8), VM.TRIM)               # pantograf tabanı
		VM.box(st, Vector3(0, 3.75, 0.3), Vector3(0.08, 0.7, 0.08), VM.TRIM)
		VM.box(st, Vector3(0, 4.1, 0), Vector3(1.6, 0.05, 0.12), VM.TRIM)               # sürtünme kolu
	else:
		VM.box(st, Vector3(0, 3.34, 0.4 if cab_f else -0.4), Vector3(1.6, 0.2, 2.6), Color(0.8, 0.82, 0.84, 0.5))   # klima kutusu
	if cab_f or cab_r:
		var sg: float = -1.0 if cab_f else 1.0                                          # burun yönü
		var nz: float = sg * (hl - 0.28)
		VM.box(st, Vector3(0, 0.95, nz), Vector3(W - 0.12, 1.1, 0.56), WHITE)            # burun
		VM.box(st, Vector3(0, 1.56, nz), Vector3(W - 0.11, 0.12, 0.56), TEAL)
		VM.box(st, Vector3(0, 2.15, sg * (hl - 0.4)), Vector3(W - 0.2, 1.1, 0.5), VM.GLASS)   # eğik ön cam (kademeli)
		VM.box(st, Vector3(0, 2.15, sg * (hl - 0.12)), Vector3(W - 0.5, 0.9, 0.1), VM.GLASS)
		VM.box(st, Vector3(0, 2.92, sg * (hl - 0.3)), Vector3(W - 0.15, 0.34, 0.6), WHITE)
		VM.box(st, Vector3(0, 2.92, sg * (hl - 0.02)), Vector3(1.5, 0.2, 0.04), LED if cab_f else Color(0.12, 0.1, 0.08, 0.5))   # hat göstergesi
		for sx2 in [-0.85, 0.85]:
			VM.box(st, Vector3(float(sx2), 0.85, sg * (hl - 0.0)), Vector3(0.32, 0.16, 0.04), VM.HEAD if cab_f else VM.TAIL)
		VM.box(st, Vector3(0, 0.45, sg * (hl - 0.02)), Vector3(W - 0.5, 0.14, 0.05), DARK)   # kalkan
	return st.commit()


func _bellows() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(st, Vector3(0, 1.75, 0), Vector3(W - 0.25, 2.7, 0.75), Color(0.2, 0.21, 0.23, 0.5))
	for k in 4:
		VM.box(st, Vector3(0, 1.75, -0.3 + float(k) * 0.2), Vector3(W - 0.2, 2.72, 0.04), Color(0.12, 0.12, 0.13, 0.5))
	VM.box(st, Vector3(0, 0.3, 0), Vector3(W - 0.3, 0.3, 0.8), DARK)
	return st.commit()

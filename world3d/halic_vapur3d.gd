extends RefCounted
# v92 U3m-b: "Haliç tipi" küçük vapur.
# Haliç hatlarındaki (routes "halic") yolcu vapurları Boğaz vapurundan kısa ve dar çizilir: gövde pruva ucu sabit
# kalacak biçimde yatayda KX × KZ ölçeklenir (yükseklikler aynı: güverte katları, merdiven, salon tavanı değişmez).
# Pruva ucu sabit olduğu için iskeleye yanaşma, iskele tahtası ve yüzer iskele hizası bozulmaz.
# Güverte yürüme, salon, oturma yerleri vapur_hatti.deck_h ile AYNI yerel "plan" koordinatlarında kalır; dünyaya
# çevirirken bu dosyanın ship_xf'i uygulanır (ayrı ölçü tablosu = plan × ölçek). Oyuncu ölçeklenmez, yalnız konumu.
# Görünüş: lacivert alt gövde, mavi şerit, beyaz-mavi baca, kısa üst kat, pruvada baba; adı "HALİÇ".
# Kullananlar: world3d (gövde MultiMesh türü "halic_vapur"), vapur3d (güverte katmanı + place_player + martı),
#   vapur_salon3d (_ship_xf). KAPATMA: ENABLED = false → Haliç vapurları yine Boğaz vapuru boyunda ve renginde.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const KX: float = 0.86                      # en: 8 m → 6.9 m
const KZ: float = 0.74                      # boy: ~37 m → ~27 m
const BOW: float = 18.8                     # vapur3d.BOW_M: ölçek merkezi pruva ucu
const NAMES: Array = ["HALİÇ", "AYVANSARAY", "FENER", "HASKÖY", "SÜTLÜCE"]


static func is_halic(tr0, v: Dictionary) -> bool:
	if not ENABLED or tr0 == null:
		return false
	var pi: int = int(v.get("path", -1))
	if pi < 0 or pi >= tr0.paths.size():
		return false
	var p: Dictionary = tr0.paths[pi]
	return String(p["kind"]) == "vapur" and bool(p.get("halic", false)) and not bool(p.get("araba", false))


# Boğaz vapuru gövde dönüşümünü (base) Haliç tipine çevirir: pruva ucu etrafında yatay ölçek.
static func xf(base: Transform3D) -> Transform3D:
	var sb: Basis = base.basis * Basis.from_scale(Vector3(KX, 1.0, KZ))
	var org: Vector3 = base.origin + base.basis * Vector3(0.0, 0.0, -BOW * (1.0 - KZ))
	return Transform3D(sb, org)


static func ship_xf(tr0, v: Dictionary, base: Transform3D) -> Transform3D:
	if is_halic(tr0, v):
		return xf(base)
	return base


# Plan koordinatındaki z'nin gövde merkezine göre gerçek yeri (martılar kıçı izlesin diye).
static func plan_z(tr0, v: Dictionary, z: float) -> float:
	if is_halic(tr0, v):
		return z * KZ - BOW * (1.0 - KZ)
	return z


# Haliç tipi gövde: Boğaz vapuruyla aynı plan (ölçek world3d'de uygulanır), farklı renk düzeni ve sade üst kat.
static func mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var navy: Color = Color(0.07, 0.13, 0.27, 0.5)
	var blue: Color = Color(0.13, 0.36, 0.72, 0.5)
	VM.box(st, Vector3(0, 0.4, 0), Vector3(8.0, 1.6, 34.0), navy)
	VM.box(st, Vector3(0, 0.0, -17.5), Vector3(5.0, 1.2, 2.0), navy)                     # pruva
	VM.box(st, Vector3(0, 1.22, 0), Vector3(8.04, 0.1, 34.0), Color(0.9, 0.9, 0.88, 0.5))  # su hattı üstü beyaz çizgi
	VM.box(st, Vector3(0, 2.1, 0), Vector3(8.0, 1.8, 32.0), VM.WHITE)                      # 1. kat (salon planı aynı)
	VM.box(st, Vector3(0, 2.2, 0), Vector3(8.02, 0.7, 30.0), VM.GLASS)
	VM.box(st, Vector3(0, 3.0, 0), Vector3(8.04, 0.1, 32.0), blue)                         # mavi şerit
	VM.box(st, Vector3(0, 1.0, -16.5), Vector3(0.7, 0.5, 0.9), Color(0.92, 0.92, 0.9, 0.5))     # pruvada beyaz numara levhası
	for sx in [-2.4, 2.4]:                                                                 # babalar
		VM.box(st, Vector3(float(sx), 1.45, -16.4), Vector3(0.45, 0.5, 0.45), Color(0.12, 0.12, 0.13, 0.5))
	VM.box(st, Vector3(0, 4.0, 3.0), Vector3(6.6, 1.6, 20.0), VM.WHITE)                    # 2. kat daha kısa
	VM.box(st, Vector3(0, 4.1, 3.0), Vector3(6.62, 0.6, 18.0), VM.GLASS)
	VM.box(st, Vector3(0, 5.3, -5.0), Vector3(4.2, 1.2, 3.6), VM.WHITE)                    # köprü üstü
	VM.box(st, Vector3(0, 5.35, -6.82), Vector3(3.8, 0.5, 0.04), VM.GLASS)                 # köprü camı
	VM.box(st, Vector3(0, 6.6, 2.0), Vector3(1.4, 2.0, 2.2), VM.WHITE)                     # baca
	VM.box(st, Vector3(0, 7.0, 2.0), Vector3(1.42, 0.45, 2.22), blue)
	VM.box(st, Vector3(0, 7.7, 2.0), Vector3(1.42, 0.35, 2.22), Color(0.06, 0.06, 0.06, 0.5))
	VM.box(st, Vector3(0, 4.8, -11.0), Vector3(0.14, 3.6, 0.14), VM.WHITE)                 # direk
	return st.commit()

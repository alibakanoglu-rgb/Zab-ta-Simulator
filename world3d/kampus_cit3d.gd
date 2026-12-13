extends Node3D
# v427 L2-a: kampüs çitleri. tools/kampus.py hastane, fakülte, üniversite ve okulları bahçeli kampüse çevirdi ve
# sınırlarını data/<bölge>/kampus.json'a yazdı (karo dikdörtgeni [x0, y0, x1, y1), x1/y1 hariç). Burada sınır boyunca
# alçak kesme taş duvar + üstünde demir parmaklık, her 6 m'de taş ayak çekilir; her kenarın ortasındaki karo kapı
# (açık). Yol, ray, su karosunun kenarına çit konmaz. Duvar katıdır (Game.set_solids "kampus").
# KAPATMA: ENABLED = false → kampüs bahçeleri çitsiz (karolar yine bahçe).

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const TAS: Color = Color(0.78, 0.74, 0.66)
const DEMIR: Color = Color(0.12, 0.13, 0.14)
const ACIK: Array = [2, 3, 4]                  # meydan, bina, park: çit bu karoların kenarına
const DUVAR_H: float = 0.6
const PARMAK_H: float = 1.5
const ARA: float = 0.5                         # parmaklık aralığı (m)

var w = null
var _bolge: String = "-"
var _kok: Node3D = null


func setup(wd) -> void:
	w = wd
	set_process(ENABLED)


func _process(_d: float) -> void:
	if Game.region == _bolge or Game.land == null:
		return
	_bolge = Game.region
	if _kok != null:
		_kok.queue_free()
		_kok = null
	Game.set_solids("kampus", [])
	var path: String = Game.rpath("kampus.json")
	if not FileAccess.file_exists(path):
		return
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if not (data is Array):
		return
	_kur(data)


func _tt(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= Game.land.get_width() or y >= Game.land.get_height():
		return -1
	return Game.land.get_pixel(x, y).r8


func _kur(list: Array) -> void:
	_kok = Node3D.new()
	add_child(_kok)
	var tas: SurfaceTool = SurfaceTool.new()
	tas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dem: SurfaceTool = SurfaceTool.new()
	dem.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bars: Array = []                         # Transform3D
	var caps: Array = []
	var duvar: BoxMesh = BoxMesh.new()
	duvar.size = Vector3(6.0, DUVAR_H + 1.0, 0.36)
	var ayak: BoxMesh = BoxMesh.new()
	ayak.size = Vector3(0.5, DUVAR_H + PARMAK_H + 1.2, 0.5)
	var ray: BoxMesh = BoxMesh.new()
	ray.size = Vector3(6.0, 0.06, 0.06)
	for e0 in list:
		var e: Dictionary = e0
		var r: Array = e.get("rect", [])
		if r.size() < 4:
			continue
		var x0: int = int(r[0])
		var y0: int = int(r[1])
		var x1: int = int(r[2])
		var y1: int = int(r[3])
		# kenarlar: [başlangıç karosu, adım, uzunluk, dış komşu yönü, kenar çizgisi]
		var kenarlar: Array = [
			[Vector2i(x0, y0), Vector2i(1, 0), x1 - x0, Vector2i(0, -1), 0],
			[Vector2i(x0, y1 - 1), Vector2i(1, 0), x1 - x0, Vector2i(0, 1), 1],
			[Vector2i(x0, y0), Vector2i(0, 1), y1 - y0, Vector2i(-1, 0), 2],
			[Vector2i(x1 - 1, y0), Vector2i(0, 1), y1 - y0, Vector2i(1, 0), 3]]
		for k0 in kenarlar:
			var k: Array = k0
			var bas: Vector2i = k[0]
			var ad: Vector2i = k[1]
			var n: int = int(k[2])
			var dis: Vector2i = k[3]
			for i in n:
				if i == int(float(n) * 0.5):
					continue                      # kapı
				var t: Vector2i = bas + ad * i
				if not ACIK.has(_tt(t.x, t.y)):
					continue
				# kenar orta noktası (m): karo merkezi + dış yöne yarım karo
				var cx: float = (float(t.x) + 0.5 + float(dis.x) * 0.5) * 6.0
				var cz: float = (float(t.y) + 0.5 + float(dis.y) * 0.5) * 6.0
				var ry: float = 0.0 if ad.x != 0 else PI * 0.5
				var gy: float = TR.at(cx, cz)
				var b: Basis = Basis(Vector3.UP, ry)
				tas.append_from(duvar, 0, Transform3D(b, Vector3(cx, gy + (DUVAR_H - 1.0) * 0.5, cz)))
				var ax: Vector3 = b * Vector3(1.0, 0.0, 0.0)
				tas.append_from(ayak, 0, Transform3D(b, Vector3(cx, gy, cz) - ax * 3.0 + Vector3(0.0, (DUVAR_H + PARMAK_H + 1.2) * 0.5 - 1.0, 0.0)))
				dem.append_from(ray, 0, Transform3D(b, Vector3(cx, gy + DUVAR_H + PARMAK_H - 0.08, cz)))
				dem.append_from(ray, 0, Transform3D(b, Vector3(cx, gy + DUVAR_H + 0.15, cz)))
				var s: float = -2.75
				while s <= 2.76:
					bars.append(Transform3D(Basis.IDENTITY, Vector3(cx, gy + DUVAR_H + PARMAK_H * 0.5, cz) + ax * s))
					s += ARA
				var a: Vector2 = Vector2(cx, cz) - Vector2(ax.x, ax.z) * 3.0
				var c: Vector2 = Vector2(cx, cz) + Vector2(ax.x, ax.z) * 3.0
				caps.append([a * 8.0, c * 8.0, 3.0])
	if caps.is_empty():
		return
	_ekle(tas.commit(), TAS, 0.9)
	_ekle(dem.commit(), DEMIR, 0.5)
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.035, PARMAK_H, 0.035)
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bm
	mm.instance_count = bars.size()
	for i in bars.size():
		mm.set_instance_transform(i, bars[i])
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = _mat(DEMIR, 0.5)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 220.0
	_kok.add_child(mmi)
	Game.set_solids("kampus", caps)


func _ekle(m: Mesh, c: Color, rough: float) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = _mat(c, rough)
	_kok.add_child(mi)


func _mat(c: Color, rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

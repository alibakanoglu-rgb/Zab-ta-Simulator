extends Node3D
# v252 D8b kalanı (cesme3d.gd devamı): Çeşmeye gelen güvercinler + yalaktan su içen kedi + su kesintisinde belediye tankeri.
#  * Gündüz (06.20-19.30, kuru havada) oyuncunun ~60 m çevresindeki her tarihi çeşmenin önünde 3-6 güvercin
#    gagalıyor, biri yalağın kenarında su içiyor. Üstlerine yürüyünce kanat çırpıp havalanıyor, ~40 sn sonra dönüyor.
#  * Bazı günler (çeşme + gün karması, ~%35) 07.00-21.00 arası bir kedi yalağın kenarına çıkmış su içiyor;
#    o çeşmede güvercinler kediden uzak duruyor.
#  * Su kesintisi günü (cesme3d._kesinti, 10.00-18.00) en yakın kesinti çeşmesine 11.00-17.30 arası "SUDAŞ İçme
#    Suyu" tankeri yanaşıyor: çeşmenin önündeki ilk araç yoluna, kaldırım tarafına. Arka musluğunda bidonlu
#    3-5 kişilik kuyruk, kabinin yanında telefonla konuşan şoför.
#    E (tanker arkasında): teyzenin bidonlarını taşı (Vicdan +1, Enerji −4), şoförle konuş, "tanker yolu kapatmış" uyarısı.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const T_ROAD: int = 5
const T_BUILD: int = 3
const WALK_Y: float = 0.15
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const KR = preload("res://world3d/karakter3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const KUYRUK_AD: Array = ["yaya_teyze_1", "yaya_amca_2", "yaya_teyze_3", "yaya_genc_1", "yaya_teyze_2", "yaya_amca_1"]
const SOFOR_AD: String = "yaya_esnaf_2"
const UCUS_SN: float = 3.0
const DONUS_SN: float = 40.0

const TASI: Array = [
	"İki yirmi litrelik bidonu kaldırdın, teyze önden yürüdü: \"Üçüncü kat evladım, asansör de elektrikle çalışıyor ya, o da bozuk.\" Merdivenin başında kolonya ve lokum ikramı. (Vicdan +1, Enerji −4)",
	"Bidonları taşıdın; teyze kapıda çeyreğini döktü, \"Bereket\" dedi. İçeride sana bir bardak çay, yanında da \"suyu bizden olsun\" esprisi. (Vicdan +1, Enerji −4)",
]
const SOFOR: Array = [
	"Şoför: \"Sabah üç mahalle dolaştım abi. Tanker on ton, mahalle on bir ton istiyor. Hesap tutmuyor.\"",
	"Şoför telefonu kapattı: \"Hanım arıyor, bizim evde de su yokmuş. Ben de su dağıtıyorum, ona bak sen!\"",
	"Şoför: \"Herkes içme suyu diye alıyor, sonra balkon yıkanıyor, halı yıkanıyor. Musluk açılınca mahallenin temizlik günü başlıyor.\"",
]
const UYARI: String = "\"Abi tanker yolu yarı yarıya kapatmış, arkada otobüs sıkıştı.\" Şoför motoru çalıştırıp iki metre ileri, kaldırıma doğru yanaştı; kuyruktakiler bidonlarıyla birlikte iki metre yürüdü. Herkes mutlu değil ama yol açıldı. (Amir +1, Vicdan −1)"

var w = null
var _c = null                 # cesme3d düğümü
var _mat: StandardMaterial3D = null
var _guv_mesh: ArrayMesh = null
var _kedi_mesh: ArrayMesh = null
var _root: Node3D = null
var _anah: String = ""
var _t: float = 0.0
var _an: float = 0.0
var _kuslar: Array = []       # {n, p: Vector3, yon: float, sd, ucus: float (-1 yerde), d: Vector3}
var _kediler: Array = []      # [MeshInstance3D, Vector3, sd]
var _kisiler: Array = []      # [d, kip, sd]
var _tanker: Dictionary = {}  # {p: Vector2 musluk (m)}


func setup(wd, cesme) -> void:
	w = wd
	_c = cesme
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gri: Color = Color(0.55, 0.57, 0.62)
	VM.box(st, Vector3(0.0, 0.11, 0.0), Vector3(0.11, 0.1, 0.22), gri)                               # gövde
	VM.box(st, Vector3(0.0, 0.17, -0.09), Vector3(0.08, 0.08, 0.07), Color(0.4, 0.5, 0.48))           # yeşil-mor boyun
	VM.box(st, Vector3(0.0, 0.21, -0.12), Vector3(0.065, 0.06, 0.07), gri)                            # baş
	VM.box(st, Vector3(0.0, 0.2, -0.165), Vector3(0.02, 0.02, 0.03), Color(0.2, 0.2, 0.2))           # gaga
	VM.box(st, Vector3(0.0, 0.13, 0.04), Vector3(0.13, 0.04, 0.17), Color(0.45, 0.47, 0.52))          # kanat
	VM.box(st, Vector3(0.0, 0.12, 0.15), Vector3(0.08, 0.025, 0.08), Color(0.25, 0.26, 0.3))          # kuyruk
	VM.box(st, Vector3(0.025, 0.03, 0.0), Vector3(0.012, 0.06, 0.012), Color(0.8, 0.35, 0.35))
	VM.box(st, Vector3(-0.025, 0.03, 0.0), Vector3(0.012, 0.06, 0.012), Color(0.8, 0.35, 0.35))
	_guv_mesh = st.commit()
	# su içen kedi: dört ayak üstünde, baş aşağı (kedi_hayat3d çizgisinde)
	var k1: Color = Color(0.85, 0.55, 0.25)
	var k2: Color = Color(0.95, 0.92, 0.85)
	var sk: SurfaceTool = SurfaceTool.new()
	sk.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(sk, Vector3(0, 0.2, 0.0), Vector3(0.17, 0.15, 0.4), k1)
	VM.box(sk, Vector3(0, 0.21, 0.05), Vector3(0.175, 0.08, 0.16), k2)
	VM.box(sk, Vector3(0, 0.17, -0.25), Vector3(0.15, 0.12, 0.13), k1)                              # baş aşağıda
	VM.box(sk, Vector3(-0.045, 0.245, -0.25), Vector3(0.04, 0.05, 0.03), k1)
	VM.box(sk, Vector3(0.045, 0.245, -0.25), Vector3(0.04, 0.05, 0.03), k1)
	for o in [Vector2(-0.06, -0.14), Vector2(0.06, -0.14), Vector2(-0.06, 0.14), Vector2(0.06, 0.14)]:
		var ov: Vector2 = o
		VM.box(sk, Vector3(ov.x, 0.065, ov.y), Vector3(0.04, 0.13, 0.04), k1)
	VM.box(sk, Vector3(0, 0.3, 0.3), Vector3(0.035, 0.035, 0.22), k2)
	_kedi_mesh = sk.commit()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


func _h(a: int, b: int) -> float:
	var v: float = sin(float(a) * 127.1 + float(b) * 311.7) * 43758.5453
	return v - floor(v)


func _process(delta: float) -> void:
	if w == null or w.main == null or _c == null or not is_instance_valid(_c):
		return
	_an += delta
	var pm: Vector2 = w.main.player.position / PX
	_kus_adim(delta, pm)
	for k in _kediler:
		var kn: MeshInstance3D = k[0]
		if is_instance_valid(kn):
			kn.rotation.x = 0.06 * maxf(0.0, sin(_an * 4.0 + float(k[2])))
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var ic: bool = _icerde()
	if _root != null and is_instance_valid(_root):
		_root.visible = not ic
	var h: float = Game.hour()
	var mz: Vector2 = _c.get("_merkez") if _c.get("_merkez") != null else Vector2.ZERO
	var anah: String = "%d|%d|%s|%s|%d|%d|%d|%d" % [Game.day, int(h * 4.0), str(_yagmur()), String(Game.region), int(floor(pm.x / 30.0)), int(floor(pm.y / 30.0)), int(mz.x), int(mz.y)]
	if anah != _anah:
		_anah = anah
		_kur(pm, h)


func _kus_adim(delta: float, pm: Vector2) -> void:
	for k in _kuslar:
		var n: MeshInstance3D = k["n"]
		if not is_instance_valid(n):
			continue
		var u: float = float(k["ucus"])
		var p: Vector3 = k["p"]
		var sd: float = float(k["sd"])
		if u < 0.0:
			if Vector2(p.x, p.z).distance_to(pm) < 1.7 and not bool(w.main.car.driving):
				var kac: Vector2 = (Vector2(p.x, p.z) - pm).normalized()
				if kac == Vector2.ZERO:
					kac = Vector2(1.0, 0.0)
				kac = kac.rotated((_h(int(sd * 100.0), 3) - 0.5) * 1.2)
				k["d"] = Vector3(kac.x, 0.0, kac.y)
				k["ucus"] = 0.0
				n.rotation.y = atan2(-kac.x, -kac.y)
				continue
			var gag: float = pow(maxf(0.0, sin(_an * 3.1 + sd)), 6.0)
			var zip: float = pow(maxf(0.0, sin(_an * 1.1 + sd * 2.3)), 30.0) * 0.08
			n.position = p + Vector3(0.0, zip, 0.0)
			n.rotation.x = -0.7 * gag
			n.rotation.y = float(k["yon"]) + 0.6 * sin(_an * 0.4 + sd)
			continue
		u += delta
		k["ucus"] = u
		if u < UCUS_SN:
			var d: Vector3 = k["d"]
			n.visible = true
			n.position = p + d * (u * 3.2 + u * u * 0.8) + Vector3(0.0, u * 1.6 + u * u * 0.9, 0.0)
			n.rotation.x = 0.35
			n.scale = Vector3(1.0 + 0.5 * absf(sin(_an * 28.0 + sd)), 1.0, 1.0)   # kanat çırpma: genişleyip daralır
		elif u < DONUS_SN:
			n.visible = false
		else:
			k["ucus"] = -1.0
			n.visible = true
			n.scale = Vector3.ONE
			n.rotation.x = 0.0


func _temizle() -> void:
	_kuslar.clear()
	_kediler.clear()
	_kisiler.clear()
	_tanker = {}
	_engel("cesme_tanker", [])
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null


func _kur(pm: Vector2, h: float) -> void:
	_temizle()
	var liste = _c.get("_cesmeler")
	if liste == null or (liste as Array).is_empty():
		return
	_root = Node3D.new()
	_root.name = "CesmeEk"
	add_child(_root)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gunduz: bool = h >= 6.3 and h < 19.5 and not _yagmur()
	var tanker_e: Dictionary = {}
	var tanker_d: float = 70.0
	for x in (liste as Array):
		var e: Dictionary = x
		var on: Vector2 = e["on"]
		var dd: float = on.distance_to(pm)
		if bool(e["kesinti"]) and dd < tanker_d:
			tanker_d = dd
			tanker_e = e
		if dd > 60.0:
			continue
		var f: Array = e["f"]
		var tx: int = int(f[0])
		var ty: int = int(f[1])
		var s: int = int(f[2])
		var tb: float = float(f[3])
		var yola: Vector2 = e["yola"]
		var kedi: bool = h >= 7.0 and h < 21.0 and _h(tx * 7 + Game.day * 3, ty * 5 + s) < 0.35
		if kedi:
			var kp: Vector2 = _c._yer(tx, ty, s, 3.25, 0.9)
			var kn: MeshInstance3D = MeshInstance3D.new()
			kn.mesh = _kedi_mesh
			kn.material_override = _mat
			kn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			kn.visibility_range_end = 45.0
			kn.position = Vector3(kp.x, tb + 0.43, kp.y)
			kn.rotation.y = atan2(yola.x, yola.y)        # baş duvara (yalağa) dönük
			_root.add_child(kn)
			_kediler.append([kn, kn.position, float(tx + ty)])
		if not gunduz:
			continue
		var n: int = 3 + int(_h(tx + Game.day, ty * 3) * 4.0)
		for i in n:
			var u: float = 1.4 + _h(tx * 3 + i, ty + i * 7 + Game.day) * 3.2
			var cc: float = 1.5 + _h(tx + i * 11, ty * 2 + i) * 1.6
			if kedi and u > 2.4:
				u = 1.0 + _h(i, tx) * 1.0                 # kediden uzak dur
			var gp: Vector2 = _c._yer(tx, ty, s, u, cc)
			_kus(Vector3(gp.x, TR3.at(gp.x, gp.y) + WALK_Y, gp.y), _h(i * 5, tx + ty) * TAU, float(i) * 1.37 + float(tx % 7))
		if not kedi:
			var yp: Vector2 = _c._yer(tx, ty, s, 2.6, 0.9)
			_kus(Vector3(yp.x, tb + 0.43, yp.y), atan2(yola.x, yola.y), float(ty % 5))
	if not tanker_e.is_empty() and h >= 11.0 and h < 17.5:
		_tanker_kur(st, tanker_e)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 120.0
	_root.add_child(mi)


func _kus(p: Vector3, yon: float, sd: float) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _guv_mesh
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 45.0
	mi.position = p
	mi.rotation.y = yon
	_root.add_child(mi)
	_kuslar.append({"n": mi, "p": p, "yon": yon, "sd": sd, "ucus": -1.0, "d": Vector3.ZERO})


func _tip_m(p: Vector2) -> int:
	return int(w.city.t_at(int(floor(p.x / 6.0)), int(floor(p.y / 6.0))))


# Yerel eksenlerle kutu: al = tanker boyu yönü, yn = yan (yola), merkez b.
func _kb(st: SurfaceTool, b: Vector3, al: Vector3, yn: Vector3, a: float, s: float, y: float, la: float, ls: float, ly: float, col: Color) -> void:
	VM.box(st, b + al * a + yn * s + Vector3(0.0, y, 0.0), (al * la).abs() + (yn * ls).abs() + Vector3(0.0, ly, 0.0), col)


func _tanker_kur(st: SurfaceTool, e: Dictionary) -> void:
	var on: Vector2 = e["on"]
	var yola: Vector2 = e["yola"]
	# çeşmenin önünden yola doğru ilk araç yolu noktası
	var kenar: float = -1.0
	var dd: float = 1.0
	while dd < 14.0:
		if _tip_m(on + yola * dd) == T_ROAD:
			kenar = dd
			break
		dd += 0.5
	if kenar < 0.0:
		return
	var m2: Vector2 = on + yola * (kenar + 1.35)
	var al2: Vector2 = Vector2(-yola.y, yola.x)
	for a in [-3.6, 0.0, 3.6]:
		var q: Vector2 = m2 + al2 * float(a)
		if _tip_m(q) == T_BUILD or _tip_m(q + yola * 1.2) == T_BUILD:
			return
	var y0: float = TR3.at(m2.x, m2.y)
	var b: Vector3 = Vector3(m2.x, y0, m2.y)
	var al: Vector3 = Vector3(al2.x, 0.0, al2.y)
	var yn: Vector3 = Vector3(yola.x, 0.0, yola.y)
	var beyaz: Color = Color(0.92, 0.93, 0.94)
	var mavi: Color = Color(0.12, 0.35, 0.68)
	var lastik: Color = Color(0.07, 0.07, 0.07)
	# şasi + tekerler
	_kb(st, b, al, yn, 0.0, 0.0, 0.62, 6.8, 2.2, 0.22, Color(0.15, 0.15, 0.16))
	for a in [2.4, -1.3, -2.4]:
		for sy in [-1.0, 1.0]:
			_kb(st, b, al, yn, float(a), float(sy) * 1.02, 0.48, 0.95, 0.3, 0.95, lastik)
	# kabin (önde, +al)
	_kb(st, b, al, yn, 2.75, 0.0, 1.55, 1.7, 2.3, 1.7, beyaz)
	_kb(st, b, al, yn, 3.61, 0.0, 1.85, 0.04, 2.05, 0.75, Color(0.2, 0.28, 0.35))     # ön cam
	_kb(st, b, al, yn, 2.9, 1.16, 1.85, 1.0, 0.03, 0.6, Color(0.2, 0.28, 0.35))      # yan cam
	_kb(st, b, al, yn, 2.9, -1.16, 1.85, 1.0, 0.03, 0.6, Color(0.2, 0.28, 0.35))
	_kb(st, b, al, yn, 2.75, 0.0, 0.9, 1.72, 2.32, 0.18, mavi)                     # kabin şeridi
	_kb(st, b, al, yn, 3.62, 0.0, 0.85, 0.06, 2.0, 0.3, Color(0.6, 0.6, 0.6))      # tampon
	# tank: yuvarlatılmış silindir taklidi (üç kat)
	_kb(st, b, al, yn, -0.75, 0.0, 1.62, 4.4, 2.2, 1.3, beyaz)
	_kb(st, b, al, yn, -0.75, 0.0, 1.62, 4.4, 1.7, 1.7, beyaz)
	_kb(st, b, al, yn, -0.75, 0.0, 1.62, 4.36, 2.24, 0.25, mavi)                    # mavi kuşak
	_kb(st, b, al, yn, -0.3, 0.0, 2.52, 0.6, 0.6, 0.12, Color(0.75, 0.76, 0.78))    # üst kapak
	# arka musluk (kaldırım tarafı = -yn) + hortum
	var mus: Vector3 = b - al * 3.0 - yn * 1.05
	_kb(st, mus, al, yn, 0.0, 0.0, 0.9, 0.12, 0.25, 0.12, Color(0.75, 0.62, 0.25))
	_kb(st, mus, al, yn, 0.0, -0.25, 0.45, 0.07, 0.07, 0.9, Color(0.1, 0.1, 0.1))
	# tankerin yanında ikaz konisi
	var kon: Vector3 = b - al * 4.1
	kon.y = TR3.at(kon.x, kon.z)
	VM.box(st, kon + Vector3(0.0, 0.25, 0.0), Vector3(0.22, 0.5, 0.22), Color(0.95, 0.4, 0.1))
	VM.box(st, kon + Vector3(0.0, 0.3, 0.0), Vector3(0.23, 0.08, 0.23), Color(0.95, 0.95, 0.95))
	# yazı: kaldırıma bakan yanda
	var lb: Label3D = Label3D.new()
	lb.font = FONT
	lb.font_size = 64
	lb.pixel_size = 0.006
	lb.outline_size = 0
	lb.modulate = mavi
	lb.text = "SUDAŞ\nİÇME SUYU"
	lb.visibility_range_end = 45.0
	lb.position = b - al * 0.75 - yn * 1.12 + Vector3(0.0, 1.75, 0.0)
	lb.basis = Basis.looking_at(yn, Vector3.UP)
	_root.add_child(lb)
	# kuyruk: musluktan tankerin yanı boyunca kaldırım tarafında
	var kac: int = 3 + int(_h(Game.day, int(on.x)) * 3.0)
	var kq: Vector2 = Vector2(mus.x, mus.z) - yola * 0.75
	for i in kac:
		var p: Vector2 = kq + al2 * (float(i) * 0.85)
		var yy: float = TR3.at(p.x, p.y) + (0.0 if _tip_m(p) == T_ROAD else WALK_Y)
		var kip: String = "kasa" if i == 0 else ("tel" if i % 3 == 2 else "konus")
		_kisi(String(KUYRUK_AD[(i + Game.day) % KUYRUK_AD.size()]), Vector3(p.x, yy, p.y), -al2, kip, float(i) * 1.7)
		var bp: Vector3 = Vector3(p.x, yy, p.y) + yn * 0.35 + al * 0.05
		_kb(st, bp, al, yn, 0.0, 0.0, 0.2, 0.25, 0.18, 0.4, Color(0.2, 0.45, 0.8) if i % 2 == 0 else Color(0.95, 0.95, 0.9))
		_kb(st, bp, al, yn, 0.0, 0.0, 0.43, 0.06, 0.06, 0.06, Color(0.1, 0.3, 0.6))
	# şoför kabinin yanında (kaldırım tarafı), telefonla
	var sp: Vector2 = m2 + al2 * 2.6 - yola * 1.55
	_kisi(SOFOR_AD, Vector3(sp.x, TR3.at(sp.x, sp.y) + (0.0 if _tip_m(sp) == T_ROAD else WALK_Y), sp.y), yola, "tel", 0.7)
	_tanker = {"p": Vector2(mus.x, mus.z), "id": "%d_%d" % [int(on.x), int(on.y)]}
	if int(Game.flags.get("tanker_%s_uyari" % String(_tanker["id"]), -1)) != Game.day:
		_engel("cesme_tanker", [m2 - al2 * 3.4, m2, m2 + al2 * 3.4])   # v265: şeridi kapatır (uyarınca kenara yanaşır)


func _kisi(ad: String, p: Vector3, bak: Vector2, kip: String, sd: float) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = p
	var b: Vector2 = bak.normalized()
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde() or _tanker.is_empty():
		return false
	var pm: Vector2 = w.main.player.position / PX
	return (_tanker["p"] as Vector2).distance_to(pm) < 3.2


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "SUDAŞ su tankeri — bidon kuyruğu", "prompt_sub": "E: bidon taşı · şoförle konuş · yol uyarısı", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var bayrak: String = "tanker_" + String(_tanker["id"])
	var ops: Array = []
	if int(Game.flags.get(bayrak + "_tasi", -1)) != Game.day:
		ops.append({"t": "Teyzenin bidonlarını taşı", "cb": func() -> void: _tasi(bayrak)})
	ops.append({"t": "Şoförle konuş", "cb": _sofor})
	if int(Game.flags.get(bayrak + "_uyari", -1)) != Game.day:
		ops.append({"t": "\"Tanker yolu kapatmış\" uyarısı", "cb": func() -> void: _uyari(bayrak)})
	w.main.menu.open("Mahallede su yok; belediyenin tankeri gelmiş. Arka musluktan bidonlara su doluyor, kuyrukta herkes elindeki kabın hikâyesini anlatıyor. Biri çaydanlıkla gelmiş.", ops)
	return true


func _tasi(bayrak: String) -> void:
	Game.flags[bayrak + "_tasi"] = Game.day
	Game.advance_minutes(10)
	Game.energy = clampi(int(Game.energy) - 4, 0, 100)
	Game.stats_changed.emit()
	Game.apply_fx({"vicdan": 1})
	Game.toast.emit(String(TASI[Game.day % TASI.size()]))


func _sofor() -> void:
	Game.advance_minutes(2)
	Game.toast.emit(String(SOFOR[(Game.day + int(Game.hour())) % SOFOR.size()]))


func _uyari(bayrak: String) -> void:
	Game.flags[bayrak + "_uyari"] = Game.day
	Game.advance_minutes(3)
	Game.apply_fx({"amir": 1, "vicdan": -1})
	_engel("cesme_tanker", [])                     # v265: kaldırıma yanaştı, şerit açıldı
	Game.toast.emit(UYARI)


# v265: trafik engeli (world/vehicles.gd ek_engel); noktalar metre, boş liste kaldırır.
func _engel(k: String, noktalar: Array) -> void:
	if w == null or w.main == null or w.main.get("traffic") == null or not ("ek_engel" in w.main.traffic):
		return
	if noktalar.is_empty():
		w.main.traffic.ek_engel.erase(k)
		return
	var px: Array = []
	for n in noktalar:
		px.append((n as Vector2) * PX)
	w.main.traffic.ek_engel[k] = px

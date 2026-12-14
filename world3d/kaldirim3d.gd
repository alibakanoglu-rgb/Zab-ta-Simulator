extends Node3D
# v190 D8 Apartman/kaldırım detay paketi (tarif: docs/detay-gecesi.md §3 "Apartman detayı / Kaldırım").
# (Zil paneli, klima, saksı, çamaşır ipi zaten facade_life3d.gd'de var; bu dosya eksikleri ekler.)
#  * Rögar kapakları: yol karolarında ~36 m'lik hücre başına bir döküm kapak (ızgara desenli). Bazıları AÇIK: kapak yanda,
#    çevresinde turuncu dubalar ve kırmızı-beyaz şerit. E → Alo 153'e ihbar (Vicdan +1).
#  * Yangın musluğu: kaldırımda kırmızı musluk (hücrelerin ~%35'i).
#  * "SAHİBİNDEN KİRALIK / SATILIK" pankartları: birinci kat penceresinde sarı zemin kırmızı yazı + telefon; bazıları zemin katta
#    kapı camına yapışık A3 kâğıt ("KİRALIK DÜKKAN") → E: numarayı ara (mizahi ilan pazarlığı).
#  * Değnekçi (korsan otopark): 09.00-23.00 arası oyuncunun çevresindeki bir caddede elinde değnek, arabaları park yerine
#    çağıran adam. E → tutanak (Amir +1) / uyar, gitsin / "Kaç para?" sohbeti.
#  * Yalnız oyuncunun 110 m çevresi kurulur; 60 m yürüyünce yeniden kurulur. Çarpışma: Game "kaldirim" (musluk, duba).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const HUCRE: int = 6
const R_KUR: float = 110.0
const YENILE_M: float = 60.0
const WALK_Y: float = 0.15
const DEGNEK_MODEL: Array = ["yaya_hoduk_1", "yaya_amca_2", "yaya_esnaf_1"]
const KIRALIK_YAZI: Array = [["SAHİBİNDEN KİRALIK", "0532 ••• 41 07"], ["SAHİBİNDEN SATILIK", "0544 ••• 19 88"],
	["KİRALIK 2+1", "Emlakçılar aramasın"], ["SATILIK DAİRE", "0555 ••• 03 12"]]
const KIRALIK_ARA: Array = [
	"Ev sahibi açtı: \"Kira 28 bin, depozito üç kira, aidat ayrı. Öğrenci, evcil hayvan, gece misafiri olmaz. Bir de kombiyi sen değiştireceksin.\" Telefonu yavaşça kapattın.",
	"\"Dükkân mı? Bakkal açacaksan olmaz, karşıda var. Kuaför olmaz, yanında var. Ne açacaksın? Zabıta mısın?! ...Alo? Alo?\" Hat kesildi.",
	"Emlakçı açtı: \"Abi ilanı sahibi asmıştı ama ben de yetkiliyim.\" Komisyonu sordun; cevap bir kira artı KDV artı \"çay parası\".",
	"\"Kiralık ama önce kızımın düğününden sonra, Haziran gibi. İlanı şimdiden astım ki sıra olsun.\" İlan iki yaşında.",
	"Açan teyze: \"Evi görmek mi? Önce bir çaya gel, tanışalım. Kiracıyı yüzünden anlarım ben.\" Bu bir mülakattı.",
]
const DEGNEK_SOZ: Array = [
	"\"Abi burası park yeri değil, ben buraya park yeri diyorum. O yüzden park yeri.\"",
	"\"Gel gel gel, kır sağa, dur! Tamam abi, yirmi lira. Zabıtaya bedava tabii, hehe.\"",
	"\"Ruhsat mı? Abi ben burada on beş yıldır duruyorum, ruhsat benim yüzüm.\"",
	"\"Arabaya ben bakıyorum abi, çizik olmaz. Olursa da ben görmedim.\"",
]

var w = null                                 # world3d.gd
var _mat: StandardMaterial3D
var _root: Node3D = null
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _bolge: String = ""
var _t: float = 0.71   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _anim: float = 0.0
var _hucre: Dictionary = {}                  # Vector2i → Dictionary (hücre adayları)
var _nokta: Array = []                       # {"p": Vector2 m, "tur": "rogar"/"kiralik"/"degnek", "k": String, "i": int}
var _degnek: Dictionary = {}                 # {d: karakter, p: Vector2, yon: Vector2, k: String}
var _degnek_bozuk: bool = false
var _son_saat_durum: bool = false


func setup(world) -> void:
	w = world
	if not ENABLED:
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null or w.city == null:
		return
	_anim += delta
	_degnek_adim()
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if Game.region != _bolge:
		_bolge = Game.region
		_hucre.clear()
		_merkez = Vector2(1e9, 1e9)
	if w.mekan != null and bool(w.mekan.inside):
		return
	var pm: Vector2 = w.main.player.position / PX
	if pm.distance_to(_merkez) > YENILE_M or _degnek_saat_degisti():
		_kur(pm)


func _h(x: int, y: int) -> float:
	return float(w.city._hash(x, y))


# ---------- hücre adayları (karo taraması, önbellekli) ----------
func _aday(cx: int, cy: int) -> Dictionary:
	var key: Vector2i = Vector2i(cx, cy)
	if _hucre.has(key):
		return _hucre[key]
	var c = w.city
	var r: Dictionary = {}
	var b_rog: float = -1.0
	var b_mus: float = -1.0
	var b_kir: float = -1.0
	var b_deg: float = -1.0
	for ty in range(cy * HUCRE, cy * HUCRE + HUCRE):
		for tx in range(cx * HUCRE, cx * HUCRE + HUCRE):
			var t: int = int(c.t_at(tx, ty))
			if t != T_ROAD and t != T_STREET:
				continue
			if t == T_ROAD:
				var hr: float = _h(tx * 19 + 2, ty * 23 + 7)
				if hr > b_rog:
					b_rog = hr
					r["rogar"] = {"tx": tx, "ty": ty, "h": hr}
			for s in 4:
				var nv: Vector2i = NB[s]
				if int(c.t_at(tx + nv.x, ty + nv.y)) != T_BUILD:
					continue
				var yan: Vector2i = Vector2i(-nv.y, nv.x)
				var duz: bool = int(c.t_at(tx + yan.x, ty + yan.y)) == t and int(c.t_at(tx - yan.x, ty - yan.y)) == t
				var hm: float = _h(tx * 7 + s, ty * 29 + 1)
				if t == T_ROAD and hm > b_mus:
					b_mus = hm
					r["musluk"] = {"tx": tx, "ty": ty, "s": s, "h": hm}
				var hk: float = _h(tx * 3 + s * 5, ty * 13 + 4)
				if duz and hk > b_kir:
					b_kir = hk
					r["kiralik"] = {"tx": tx, "ty": ty, "s": s, "h": hk}
				if t == T_ROAD and duz:
					var hd: float = _h(tx * 11 + s, ty * 5 + 9)
					if hd > b_deg and Game.nearest_venue(Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) * PX, 8.0 * PX).is_empty():
						b_deg = hd
						r["degnek"] = {"tx": tx, "ty": ty, "s": s, "h": hd}
	var hc: float = _h(cx * 31 + 5, cy * 37 + 3)
	if hc > 0.35:
		r.erase("musluk")
	if fposmod(hc * 7.1, 1.0) > 0.3:
		r.erase("kiralik")
	if fposmod(hc * 13.7, 1.0) > 0.22:
		r.erase("degnek")
	_hucre[key] = r
	return r


func _degnek_saati() -> bool:
	var h: float = Game.hour()
	return h >= 9.0 and h < 23.0


func _degnek_saat_degisti() -> bool:
	var d: bool = _degnek_saati()
	if d != _son_saat_durum:
		_son_saat_durum = d
		return true
	return false


# ---------- kurulum ----------
func _kur(pm: Vector2) -> void:
	_merkez = pm
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "Kaldirim"
	add_child(_root)
	_nokta.clear()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var caps: Array = []
	var hm: float = float(HUCRE) * 6.0
	var c0: Vector2i = Vector2i(int(floor((pm.x - R_KUR) / hm)), int(floor((pm.y - R_KUR) / hm)))
	var c1: Vector2i = Vector2i(int(floor((pm.x + R_KUR) / hm)), int(floor((pm.y + R_KUR) / hm)))
	var deg_aday: Array = []
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var r: Dictionary = _aday(cx, cy)
			if r.has("rogar"):
				_rogar(st, r["rogar"], caps)
			if r.has("musluk"):
				_musluk(st, r["musluk"], caps)
			if r.has("kiralik"):
				_kiralik(st, r["kiralik"])
			if r.has("degnek"):
				deg_aday.append(r["degnek"])
	Game.set_solids("kaldirim", caps)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 140.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)
	_degnek_kur(pm, deg_aday)


func _kutu(st: SurfaceTool, p: Vector2, a: Vector2, n: Vector2, ha: float, hn: float, y0: float, y1: float, col: Color) -> void:
	var q0: Vector2 = p - a * ha - n * hn
	var q1: Vector2 = p + a * ha + n * hn
	var mn: Vector2 = Vector2(minf(q0.x, q1.x), minf(q0.y, q1.y))
	var mx: Vector2 = Vector2(maxf(q0.x, q1.x), maxf(q0.y, q1.y))
	VM.box(st, Vector3((mn.x + mx.x) * 0.5, (y0 + y1) * 0.5, (mn.y + mx.y) * 0.5), Vector3(mx.x - mn.x, y1 - y0, mx.y - mn.y), col)


func _disk(st: SurfaceTool, p: Vector2, r: float, y0: float, y1: float, col: Color) -> void:
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = y1 - y0
	cm.radial_segments = 14
	cm.rings = 1
	var a: Array = cm.get_mesh_arrays()
	var cs: PackedColorArray = PackedColorArray()
	cs.resize((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	cs.fill(col)
	a[Mesh.ARRAY_COLOR] = cs
	var am: ArrayMesh = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	st.append_from(am, 0, Transform3D(Basis.IDENTITY, Vector3(p.x, (y0 + y1) * 0.5, p.y)))


func _yazi(s: String, p: Vector2, y: float, yon: Vector2, fs: int, col: Color, gen: float) -> void:
	var lb: Label3D = Label3D.new()
	lb.text = s
	lb.font = FONT
	lb.font_size = fs
	lb.pixel_size = 0.004
	lb.outline_size = 0
	lb.shaded = false
	lb.modulate = col
	lb.width = gen / 0.004
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.position = Vector3(p.x, y, p.y)
	lb.rotation.y = atan2(yon.x, yon.y)
	lb.double_sided = false
	lb.visibility_range_end = 70.0
	_root.add_child(lb)


# Rögar: yolun bina tarafı şeridinde döküm kapak. Açık rögar: kapak yana kaymış, kara delik, 3 duba + şerit.
func _rogar(st: SurfaceTool, a: Dictionary, caps: Array) -> void:
	var tx: int = int(a["tx"])
	var ty: int = int(a["ty"])
	var h: float = float(a["h"])
	var c: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
	var p: Vector2 = c + Vector2(fposmod(h * 17.0, 1.0) - 0.5, fposmod(h * 29.0, 1.0) - 0.5) * 2.4
	var y0: float = TR3.at(p.x, p.y) + 0.012
	var dokum: Color = Color(0.17, 0.17, 0.18)
	var acik: bool = fposmod(h * 53.0, 1.0) < 0.12
	if acik:
		_disk(st, p, 0.34, y0, y0 + 0.004, Color(0.01, 0.01, 0.01))                       # kuyu
		_disk(st, p + Vector2(0.55, 0.25), 0.33, y0, y0 + 0.03, dokum)                    # yana kaymış kapak
		var yer: Array = [Vector2(0.0, -0.95), Vector2(0.85, 0.5), Vector2(-0.85, 0.5)]
		for i in yer.size():
			var q: Vector2 = p + (yer[i] as Vector2)
			_duba(st, q, TR3.at(q.x, q.y))
			caps.append([(q - Vector2(0.01, 0.0)) * PX, (q + Vector2(0.01, 0.0)) * PX, 0.22 * PX])
		for i in yer.size():
			var q0: Vector2 = p + (yer[i] as Vector2)
			var q1: Vector2 = p + (yer[(i + 1) % yer.size()] as Vector2)
			var m: Vector2 = (q0 + q1) * 0.5
			var al: Vector2 = (q1 - q0).normalized()
			var n: Vector2 = Vector2(-al.y, al.x)
			var yy: float = TR3.at(m.x, m.y) + 0.62
			var L: float = q0.distance_to(q1) * 0.5
			var seg: int = 6
			for j in seg:
				var u: float = (float(j) + 0.5) / float(seg) * 2.0 - 1.0
				var col: Color = Color(0.85, 0.1, 0.1) if j % 2 == 0 else Color(0.95, 0.95, 0.92)
				_kutu(st, m + al * u * L, al, n, L / float(seg), 0.003, yy, yy + 0.07, col)
		_nokta.append({"p": p, "tur": "rogar", "k": "rogar_%d_%d" % [tx, ty], "i": 0})
		return
	_disk(st, p, 0.35, y0, y0 + 0.012, dokum)
	# ızgara deseni: dört ince sırt
	for i in range(4):
		var off: float = -0.21 + float(i) * 0.14
		_kutu(st, p + Vector2(off, 0.0), Vector2(0.0, 1.0), Vector2(1.0, 0.0), 0.24, 0.02, y0 + 0.012, y0 + 0.018, Color(0.24, 0.24, 0.25))


func _duba(st: SurfaceTool, q: Vector2, y: float) -> void:
	var tur: Color = Color(0.98, 0.42, 0.08)
	_kutu(st, q, Vector2(1.0, 0.0), Vector2(0.0, 1.0), 0.2, 0.2, y, y + 0.05, Color(0.1, 0.1, 0.1))
	_kutu(st, q, Vector2(1.0, 0.0), Vector2(0.0, 1.0), 0.12, 0.12, y + 0.05, y + 0.3, tur)
	_kutu(st, q, Vector2(1.0, 0.0), Vector2(0.0, 1.0), 0.095, 0.095, y + 0.3, y + 0.42, Color(0.96, 0.96, 0.94))
	_kutu(st, q, Vector2(1.0, 0.0), Vector2(0.0, 1.0), 0.075, 0.075, y + 0.42, y + 0.7, tur)


# Yangın musluğu: kaldırımda bordüre yakın, kırmızı gövde + iki yan ağız + kapak.
func _musluk(st: SurfaceTool, a: Dictionary, caps: Array) -> void:
	var n: Vector2 = Vector2(NB[int(a["s"])])
	var al: Vector2 = Vector2(-n.y, n.x)
	var h: float = float(a["h"])
	var c: Vector2 = Vector2(float(a["tx"]) * 6.0 + 3.0, float(a["ty"]) * 6.0 + 3.0)
	var p: Vector2 = c + n * 2.05 + al * ((fposmod(h * 31.0, 1.0) - 0.5) * 4.0)
	var y: float = TR3.at(p.x, p.y) + WALK_Y
	var kir: Color = Color(0.78, 0.1, 0.08)
	_kutu(st, p, al, n, 0.13, 0.13, y, y + 0.06, Color(0.3, 0.3, 0.3))
	_kutu(st, p, al, n, 0.09, 0.09, y + 0.06, y + 0.62, kir)
	_kutu(st, p, al, n, 0.11, 0.11, y + 0.62, y + 0.68, kir.darkened(0.15))
	_kutu(st, p, al, n, 0.06, 0.06, y + 0.68, y + 0.78, kir)
	_kutu(st, p, al, n, 0.16, 0.035, y + 0.4, y + 0.47, Color(0.75, 0.68, 0.3))   # pirinç yan ağızlar
	caps.append([(p - al * 0.01) * PX, (p + al * 0.01) * PX, 0.18 * PX])


# Kiralık/satılık: birinci kat penceresinde sarı pankart; %40 zemin katta kapı camında A3 kâğıt (E ile aranır).
func _kiralik(st: SurfaceTool, a: Dictionary) -> void:
	var tx: int = int(a["tx"])
	var ty: int = int(a["ty"])
	var n: Vector2 = Vector2(NB[int(a["s"])])            # binaya doğru
	var al: Vector2 = Vector2(-n.y, n.x)
	var h: float = float(a["h"])
	var c: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
	var p: Vector2 = c + n * 2.96 + al * ((fposmod(h * 23.0, 1.0) - 0.5) * 2.6)
	var y0: float = TR3.at(p.x, p.y) + WALK_Y
	var yz: Array = KIRALIK_YAZI[int(fposmod(h * 71.0, float(KIRALIK_YAZI.size())))]
	var bak: Vector2 = -n                                   # yazı sokağa baksın
	var zemin: bool = fposmod(h * 37.0, 1.0) < 0.4
	if zemin:
		var q: Vector2 = p - n * 0.01
		_kutu(st, q, al, n, 0.21, 0.004, y0 + 1.25, y0 + 1.85, Color(0.97, 0.97, 0.95))
		_kutu(st, q - n * 0.005, al, n, 0.19, 0.002, y0 + 1.68, y0 + 1.8, Color(0.85, 0.1, 0.1))
		_yazi("KİRALIK\nDÜKKAN", q - n * 0.012, y0 + 1.5, bak, 26, Color(0.8, 0.08, 0.08), 0.38)
		_yazi("Sahibinden", q - n * 0.012, y0 + 1.33, bak, 14, Color(0.15, 0.15, 0.18), 0.38)
		_nokta.append({"p": q - n * 0.9, "tur": "kiralik", "k": "kir_%d_%d" % [tx, ty], "i": int(h * 1000.0)})
		return
	var q2: Vector2 = p - n * 0.02
	var yb: float = y0 + 4.3
	_kutu(st, q2, al, n, 0.85, 0.01, yb, yb + 0.75, Color(0.98, 0.84, 0.12))
	_kutu(st, q2 - n * 0.012, al, n, 0.87, 0.004, yb + 0.72, yb + 0.78, Color(0.85, 0.12, 0.1))
	_yazi(String(yz[0]), q2 - n * 0.025, yb + 0.47, bak, 40, Color(0.8, 0.08, 0.08), 1.65)
	_yazi(String(yz[1]), q2 - n * 0.025, yb + 0.18, bak, 30, Color(0.12, 0.12, 0.15), 1.65)


# ---------- değnekçi ----------
func _degnek_kur(pm: Vector2, adaylar: Array) -> void:
	var en: Dictionary = {}
	var ed: float = 1e9
	if _degnek_saati() and not _degnek_bozuk:
		for a in adaylar:
			var ad: Dictionary = a
			var k: String = "degnek_%d_%d" % [int(ad["tx"]), int(ad["ty"])]
			if int(Game.flags.get(k, -1)) == Game.day:
				continue                               # bugün tutanak yedi / uyarıldı
			var cc: Vector2 = Vector2(float(ad["tx"]) * 6.0 + 3.0, float(ad["ty"]) * 6.0 + 3.0)
			var d: float = cc.distance_to(pm)
			if d > 14.0 and d < ed:
				ed = d
				en = ad
	var k2: String = "" if en.is_empty() else "degnek_%d_%d" % [int(en["tx"]), int(en["ty"])]
	if not _degnek.is_empty() and String(_degnek["k"]) == k2:
		_nokta.append({"p": _degnek["p"], "tur": "degnek", "k": k2, "i": 0})
		return                                     # aynı yerde zaten duruyor
	_degnek_kaldir()
	if en.is_empty():
		return
	var ad2: String = String(DEGNEK_MODEL[int(float(en["h"]) * 997.0) % DEGNEK_MODEL.size()])
	var nd: Node3D = KR.yukle(ad2)
	if nd == null:
		_degnek_bozuk = true
		return
	add_child(nd)
	var d0: Dictionary = KR.hazirla(nd)
	var dg: MeshInstance3D = MeshInstance3D.new()       # değnek (sağ elde; turuncu uçlu)
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.04, 0.04, 0.9)
	dg.mesh = bm
	var dm: StandardMaterial3D = StandardMaterial3D.new()
	dm.albedo_color = Color(0.55, 0.4, 0.22)
	dg.material_override = dm
	dg.position = Vector3(0.32, 1.0, -0.35)
	dg.rotation.x = 0.5
	nd.add_child(dg)
	var n: Vector2 = Vector2(NB[int(en["s"])])
	var al: Vector2 = Vector2(-n.y, n.x)
	var c: Vector2 = Vector2(float(en["tx"]) * 6.0 + 3.0, float(en["ty"]) * 6.0 + 3.0)
	var p: Vector2 = c + n * 2.0 + al * ((fposmod(float(en["h"]) * 19.0, 1.0) - 0.5) * 2.0)
	_degnek = {"d": d0, "p": p, "yon": -n, "al": al, "k": k2}
	nd.position = Vector3(p.x, TR3.at(p.x, p.y) + WALK_Y, p.y)
	_nokta.append({"p": p, "tur": "degnek", "k": k2, "i": 0})


func _degnek_kaldir() -> void:
	if not _degnek.is_empty():
		var nd: Node3D = _degnek["d"]["n"]
		if is_instance_valid(nd):
			nd.queue_free()
	_degnek = {}


# Yola dönük: bir bakar, değneğiyle "gel gel" der (kol öne), arada iki yana bakınır.
func _degnek_adim() -> void:
	if _degnek.is_empty():
		return
	var d: Dictionary = _degnek["d"]
	var nd: Node3D = d["n"]
	if not is_instance_valid(nd):
		_degnek = {}
		return
	var ic: bool = w.mekan != null and bool(w.mekan.inside)
	nd.visible = not ic
	var faz: float = fposmod(_anim, 9.0)
	var yon: Vector2 = _degnek["yon"]
	if faz > 6.0:
		yon = yon.rotated(sin(_anim * 0.8) * 0.9)
	nd.rotation.y = atan2(-yon.x, -yon.y)
	KR.poz(d, "sat" if faz < 6.0 else "dur", _anim, 2.3)


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving):
		return {}
	if w.mekan != null and bool(w.mekan.inside):
		return {}
	var pm: Vector2 = w.main.player.position / PX
	var en: Dictionary = {}
	var bd: float = 1.9
	for e in _nokta:
		var d: float = pm.distance_to(e["p"])
		if d < bd:
			bd = d
			en = e
	return en


func hud_prompt() -> Dictionary:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return {}
	match String(e["tur"]):
		"rogar":
			if int(Game.flags.get(String(e["k"]), -1)) == Game.day:
				return {}
			return {"prompt": "Açık rögar (dubalı)", "prompt_sub": "E: Alo 153'e ihbar et", "prompt_key": "E"}
		"kiralik":
			return {"prompt": "\"Kiralık dükkân\" ilanı", "prompt_sub": "E: numarayı ara", "prompt_key": "E"}
		"degnek":
			return {"prompt": "Değnekçi (korsan otopark)", "prompt_sub": "E: tutanak · uyar · sohbet", "prompt_key": "E"}
	return {}


func key_e() -> bool:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return false
	var k: String = String(e["k"])
	match String(e["tur"]):
		"rogar":
			if int(Game.flags.get(k, -1)) == Game.day:
				return false
			Game.flags[k] = Game.day
			Game.advance_minutes(5)
			Game.vicdan += 1
			Game.stats_changed.emit()
			Game.toast.emit("Alo 153: \"Kaydınız alındı, ekip yönlendirildi.\" Duba ekibi iki saat önce gelmiş, kapak ekibi yarın gelecekmiş. Sen de bir duba daha yaklaştırdın. (Vicdan +1)")
			return true
		"kiralik":
			Game.advance_minutes(3)
			Game.toast.emit(String(KIRALIK_ARA[int(e["i"]) % KIRALIK_ARA.size()]))
			return true
		"degnek":
			w.main.menu.open("Elinde değnek, yolun ortasına çıkıp arabaları \"gel gel\" diye park ettiriyor.", [
				{"t": "Tutanak: izinsiz otopark işletmeciliği", "cb": _degnek_sonuc.bind(k, 0)},
				{"t": "Uyar: \"Bugün burada görmeyeyim.\"", "cb": _degnek_sonuc.bind(k, 1)},
				{"t": "\"Kaç para burası?\"", "cb": _degnek_sonuc.bind(k, 2)}])
			return true
	return false


func _degnek_sonuc(k: String, secim: int) -> void:
	Game.advance_minutes(5)
	if secim == 2:
		Game.toast.emit("Değnekçi: " + String(DEGNEK_SOZ[randi() % DEGNEK_SOZ.size()]))
		return
	Game.flags[k] = Game.day
	Game.stat("denetim")
	if secim == 0:
		Game.stat("ceza")
		Game.amir += 1
		Game.stats_changed.emit()
		Game.toast.emit("Kimlik istedin; değnekçi değneği arkasına sakladı: \"Ne değneği abi, bu baston.\" Tutanak tuttun, değnek emanete alındı. Park eden sürücüler alkışladı. (Amir +1)")
	else:
		Game.vicdan += 1
		Game.stats_changed.emit()
		Game.toast.emit("\"Tamam abi, tamam, gidiyorum.\" Köşeyi döndü. Yarın aynı köşede olacağını ikiniz de biliyorsunuz. (Vicdan +1)")
	_degnek_kaldir()
	_merkez = Vector2(1e9, 1e9)
	_t = 0.0

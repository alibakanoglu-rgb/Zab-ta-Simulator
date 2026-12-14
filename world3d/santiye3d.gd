extends Node3D
# v210 D-İNŞAAT: Kaldırıma taşan şantiye (zabıta işi: kaldırım işgali).
#  * Karo taramasıyla (kaldirim3d.gd gibi, hücre başına önbellekli, deterministik) düz cepheli bazı binaların önüne
#    tadilat şantiyesi kurulur: cephe boyunca boru iskele + tahta platformlar, ikinci kattan yukarı yeşil file,
#    filede firma brandası ("YILDIRIM YAPI — Biz Yaparız!"). Kaldırımda ve yol kenarında kum yığını, tuğla paleti,
#    çimento torbaları, el arabası, küçük betoniyer; dubalar + kırmızı-beyaz şerit, "KALDIRIM KAPALI" levhası.
#    Gece dubanın üstünde turuncu uyarı lambası yanıp söner.
#  * Mesai (08.00-18.00, Pazar hariç) en yakın iki şantiyede işçiler: biri kum başında harç karıştırır, biri iskelede
#    sıva yapar, biri çimento torbasında oturup çay içer (ebedî çay molası), şantiye şefi (beyaz baret) telefonla konuşur.
#    Altından geçerken arada "Aşağıdakiler dikkaaat!" baloncuğu.
#  * Şantiye önünde E: ruhsat/izin sor, tutanak (kaldırım işgali: Amir +1), uyar (malzemeyi içeri çeksinler: Vicdan +1),
#    şefle sohbet. Tutanak/uyarıdan sonra o gün kaldırım boşalır (malzeme çizilmez), ertesi gün yine taşar.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const HUCRE: int = 8
const R_KUR: float = 120.0
const YENILE_M: float = 55.0
const WALK_Y: float = 0.15
const ISCI_R: float = 60.0                   # bu yakınlıktaki en fazla 2 şantiyede işçi modeli
const FIRMA: Array = [["YILDIRIM YAPI", "Biz Yaparız!"], ["SAĞLAM-İŞ İNŞAAT", "Teslim tarihi: Yakında"],
	["KARDEŞLER YAPI", "Kentsel dönüşümde güvenilir adres"], ["ÖZ-BETON İNŞ. TAAH.", "Sağlam zemin, mutlu komşu"],
	["METİN USTA TADİLAT", "Mantolama · Boya · Çatı · Her İşe Bakılır"]]
const SEF_SOZ: Array = ["\"Müdürüm iki haftalık iş. Üç aydır iki haftalık iş, ama iki haftalık.\"",
	"\"Mantolama yapıyoruz, bina sıcacık olacak. Faturalar düşecek. Kira artacak ama o başka konu.\"",
	"\"Malzeme gelince içeri alacaktık, kamyon geç geldi. Kamyon hep geç gelir müdürüm, kamyonun doğası.\"",
	"\"Komşular şikâyet ediyor, haklılar. Ben de kendi evimde tadilat olsa şikâyet ederim.\"",
	"\"Bu iskeleyi kuran ekip yarın sökmeye de gelecek. Yarın derken, haftaya.\""]
const ISCI_SOZ: Array = ["\"Abi çay molası değil bu, harç donsun diye bekliyoruz.\"",
	"\"Usta yukarıda, ben aşağıda. Aşağısı daha güvenli ama daha tozlu.\"",
	"\"Kum bitti abi, kamyon gelecek. Kamyon hep gelecek.\""]
const UST_BALON: Array = ["Aşağıdakiler dikkaaat!", "Kova geliyor, çekil abi!", "Usta, harç bitti!", "Bir tuğla daha atsana!"]

var w = null
var _mat: StandardMaterial3D = null
var _file_mat: StandardMaterial3D = null
var _lamba_mat: StandardMaterial3D = null
var _root: Node3D = null
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _bolge: String = ""
var _t: float = 0.29   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _an: float = 0.0
var _hucre: Dictionary = {}                  # Vector2i → aday {tx, ty, s, h, bh} ya da {}
var _siteler: Array = []                     # {p, k, n, al, h, tasar}
var _isci: Array = []                        # {d, kip, sd}
var _lambalar: Array = []                    # MeshInstance3D (gece yanıp söner)
var _mesai_son: bool = false
var _balon_t: float = 8.0
var _soz: Label3D = null
var _soz_t: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_file_mat = StandardMaterial3D.new()
	_file_mat.vertex_color_use_as_albedo = true
	_file_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_file_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_file_mat.roughness = 0.95
	_lamba_mat = StandardMaterial3D.new()
	_lamba_mat.albedo_color = Color(1.0, 0.55, 0.1)
	_lamba_mat.emission_enabled = true
	_lamba_mat.emission = Color(1.0, 0.5, 0.08)
	_lamba_mat.emission_energy_multiplier = 3.0


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _mesai() -> bool:
	var h: float = Game.hour()
	return Game.weekday() != 6 and h >= 8.0 and h < 18.0


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null:
		return
	_an += delta
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	_isci_adim(delta)
	_lamba_adim()
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if Game.region != _bolge:
		_bolge = Game.region
		_hucre.clear()
		_merkez = Vector2(1e9, 1e9)
	if _icerde():
		return
	var pm: Vector2 = w.main.player.position / PX
	var ms: bool = _mesai()
	if pm.distance_to(_merkez) > YENILE_M or ms != _mesai_son:
		_mesai_son = ms
		_kur(pm)


func _h(x: int, y: int) -> float:
	return float(w.city._hash(x, y))


# ---------- aday tarama ----------
func _aday(cx: int, cy: int) -> Dictionary:
	var key: Vector2i = Vector2i(cx, cy)
	if _hucre.has(key):
		return _hucre[key]
	var c = w.city
	var r: Dictionary = {}
	var hc: float = _h(cx * 41 + 7, cy * 43 + 11)
	if hc < 0.2:                                 # hücrelerin ~%20'sinde şantiye
		var best: float = -1.0
		for ty in range(cy * HUCRE, cy * HUCRE + HUCRE):
			for tx in range(cx * HUCRE, cx * HUCRE + HUCRE):
				var t: int = int(c.t_at(tx, ty))
				if t != T_ROAD and t != T_STREET:
					continue
				for s in 4:
					var nv: Vector2i = NB[s]
					if int(c.t_at(tx + nv.x, ty + nv.y)) != T_BUILD:
						continue
					var yan: Vector2i = Vector2i(-nv.y, nv.x)
					# düz cephe: iki yandaki karolar da aynı tür, arkalarında da bina
					if int(c.t_at(tx + yan.x, ty + yan.y)) != t or int(c.t_at(tx - yan.x, ty - yan.y)) != t:
						continue
					if int(c.t_at(tx + yan.x + nv.x, ty + yan.y + nv.y)) != T_BUILD or int(c.t_at(tx - yan.x + nv.x, ty - yan.y + nv.y)) != T_BUILD:
						continue
					var bh: float = float(c.height_at(tx + nv.x, ty + nv.y))
					if bh < 6.0:
						continue
					var hd: float = _h(tx * 17 + s * 3, ty * 7 + 5)
					if hd <= best:
						continue
					if not Game.nearest_venue(Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) * PX, 12.0 * PX).is_empty():
						continue                     # dükkân kapısını kapatmasın
					best = hd
					r = {"tx": tx, "ty": ty, "s": s, "h": hd, "bh": bh}
	_hucre[key] = r
	return r


# ---------- kurulum ----------
func _kur(pm: Vector2) -> void:
	_merkez = pm
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "Santiye"
	add_child(_root)
	_siteler.clear()
	_isci.clear()
	_lambalar.clear()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sf: SurfaceTool = SurfaceTool.new()
	sf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var caps: Array = []
	var hm: float = float(HUCRE) * 6.0
	var c0: Vector2i = Vector2i(int(floor((pm.x - R_KUR) / hm)), int(floor((pm.y - R_KUR) / hm)))
	var c1: Vector2i = Vector2i(int(floor((pm.x + R_KUR) / hm)), int(floor((pm.y + R_KUR) / hm)))
	var n_site: int = 0
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var a: Dictionary = _aday(cx, cy)
			if a.is_empty():
				continue
			_site(st, sf, a, caps)
			n_site += 1
	Game.set_solids("santiye", caps)
	if n_site == 0:
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 160.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)
	var mf: MeshInstance3D = MeshInstance3D.new()
	mf.mesh = sf.commit()
	mf.material_override = _file_mat
	mf.visibility_range_end = 160.0
	mf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mf)
	if _mesai():
		_isci_kur(pm)


func _kutu(st: SurfaceTool, p: Vector2, a: Vector2, n: Vector2, ha: float, hn: float, y0: float, y1: float, col: Color) -> void:
	var q0: Vector2 = p - a * ha - n * hn
	var q1: Vector2 = p + a * ha + n * hn
	var mn: Vector2 = Vector2(minf(q0.x, q1.x), minf(q0.y, q1.y))
	var mx: Vector2 = Vector2(maxf(q0.x, q1.x), maxf(q0.y, q1.y))
	VM.box(st, Vector3((mn.x + mx.x) * 0.5, (y0 + y1) * 0.5, (mn.y + mx.y) * 0.5), Vector3(mx.x - mn.x, y1 - y0, mx.y - mn.y), col)


func _yazi(s: String, p: Vector2, y: float, yon: Vector2, fs: int, col: Color, gen: float, menzil: float) -> void:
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
	lb.visibility_range_end = menzil
	_root.add_child(lb)


func _zemin(tile_t: int, k: float, q: Vector2) -> float:
	# yol karosunda bina tarafı ~1.85 m'den sonrası kaldırım (+15 cm); sokak karosu baştan kaldırım yüksekliğinde
	if tile_t == T_ROAD and k < 1.85:
		return TR3.at(q.x, q.y) + 0.01
	return TR3.at(q.x, q.y) + WALK_Y


func _site(st: SurfaceTool, sf: SurfaceTool, a: Dictionary, caps: Array) -> void:
	var tx: int = int(a["tx"])
	var ty: int = int(a["ty"])
	var h: float = float(a["h"])
	var tt: int = int(w.city.t_at(tx, ty))
	var n: Vector2 = Vector2(NB[int(a["s"])])          # binaya doğru
	var al: Vector2 = Vector2(-n.y, n.x)
	var c: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
	var k: String = "santiye_%d_%d" % [tx, ty]
	var temiz: bool = int(Game.flags.get(k, -1)) == Game.day
	var y0: float = TR3.at(c.x + n.x * 2.6, c.y + n.y * 2.6) + WALK_Y
	var H: float = clampf(float(a["bh"]) - 0.6, 5.0, 16.5)
	var boru: Color = Color(0.62, 0.64, 0.66)
	var tahta: Color = Color(0.58, 0.44, 0.26)
	var L: float = 3.6                                   # cephe boyunca yarı uzunluk
	# --- iskele: iki sıra dikme (cepheye 0.08 m ve 0.85 m), 1.8 m arayla; 2 m'de bir kat ---
	var dk: Array = [2.9, 2.15]
	var nx: int = 5
	for i in range(nx):
		var u: float = -L + 2.0 * L * float(i) / float(nx - 1)
		for kk in dk:
			var q: Vector2 = c + n * float(kk) + al * u
			_kutu(st, q, al, n, 0.03, 0.03, y0, y0 + H + 1.0, boru)
		caps.append([(c + n * 2.15 + al * u - al * 0.01) * PX, (c + n * 2.15 + al * u + al * 0.01) * PX, 0.1 * PX])
	var kat: int = int(floor(H / 2.0))
	for j in range(1, kat + 1):
		var y: float = y0 + float(j) * 2.0
		for kk in dk:
			_kutu(st, c + n * float(kk), al, n, L + 0.1, 0.025, y + 0.9, y + 0.95, boru)   # korkuluk
			_kutu(st, c + n * float(kk), al, n, L + 0.1, 0.025, y - 0.05, y, boru)        # kuşak
		_kutu(st, c + n * 2.52, al, n, L, 0.36, y, y + 0.05, tahta)                        # platform tahtası
		_kutu(st, c + n * 2.17, al, n, L, 0.015, y + 0.05, y + 0.2, tahta.darkened(0.2)) # topuk tahtası
		# çapraz: kademeli küçük kutularla taklit (her bölmede bir)
		if j % 2 == 1:
			for m in range(8):
				var f: float = float(m) / 7.0
				var q2: Vector2 = c + n * 2.12 + al * (-L + f * L)
				_kutu(st, q2, al, n, 0.12, 0.02, y - 2.0 + f * 2.0, y - 1.82 + f * 2.0, boru.darkened(0.1))
	# --- yeşil file (2. kattan yukarı, dış yüz) + firma brandası ---
	var fy0: float = y0 + 2.2
	var fy1: float = y0 + H + 0.9
	_kutu(sf, c + n * 2.08, al, n, L + 0.15, 0.005, fy0, fy1, Color(0.12, 0.42, 0.2, 0.62))
	var fr: Array = FIRMA[int(h * 997.0) % FIRMA.size()]
	var by: float = minf(y0 + 4.0, fy1 - 1.2)
	_kutu(st, c + n * 2.06, al, n, 2.4, 0.006, by - 0.55, by + 0.55, Color(0.96, 0.95, 0.9))
	_kutu(st, c + n * 2.055, al, n, 2.4, 0.004, by + 0.42, by + 0.55, Color(0.85, 0.12, 0.1))
	_yazi(String(fr[0]), c + n * 2.045, by + 0.12, -n, 64, Color(0.1, 0.15, 0.35), 4.6, 110.0)
	_yazi(String(fr[1]) + "  ·  0212 ••• 47 47", c + n * 2.045, by - 0.32, -n, 30, Color(0.2, 0.2, 0.22), 4.6, 60.0)
	# --- zemin: iskele ayağı tabanları ---
	for i in range(nx):
		var u2: float = -L + 2.0 * L * float(i) / float(nx - 1)
		for kk in dk:
			var q3: Vector2 = c + n * float(kk) + al * u2
			_kutu(st, q3, al, n, 0.1, 0.1, y0 - 0.02, y0 + 0.03, Color(0.4, 0.3, 0.2))
	var site: Dictionary = {"p": c + n * 1.7, "k": k, "n": n, "al": al, "h": h, "c": c, "y0": y0, "tasar": not temiz, "tt": tt}
	_siteler.append(site)
	if temiz:
		# uyarı/tutanak sonrası: malzeme içeride; yalnız iskele dibinde iki duba
		for u3 in [-L, L]:
			var qd: Vector2 = c + n * 2.0 + al * float(u3)
			_duba(st, qd, _zemin(tt, 2.0, qd))
		return
	# --- kaldırıma taşan malzeme ---
	var kum: Vector2 = c + n * 1.55 + al * 2.2
	_yigin(st, kum, _zemin(tt, 1.55, kum), 1.0, 0.75, Color(0.78, 0.66, 0.44))
	caps.append([(kum - al * 0.3) * PX, (kum + al * 0.3) * PX, 0.75 * PX])
	var kurek: Vector2 = kum + al * 0.2 - n * 0.1
	_kutu(st, kurek, al, n, 0.03, 0.03, _zemin(tt, 1.55, kum) + 0.3, _zemin(tt, 1.55, kum) + 1.35, Color(0.5, 0.36, 0.2))
	var pal: Vector2 = c + n * 1.95 + al * -1.6                   # tuğla paleti
	var py: float = _zemin(tt, 1.95, pal)
	_kutu(st, pal, al, n, 0.55, 0.45, py, py + 0.14, Color(0.6, 0.48, 0.3))
	for r in range(4):
		var tc: Color = Color(0.72, 0.3, 0.18).darkened(0.06 * float(r % 2))
		_kutu(st, pal, al, n, 0.5, 0.4, py + 0.14 + float(r) * 0.16, py + 0.29 + float(r) * 0.16, tc)
	_kutu(st, pal, al, n, 0.505, 0.405, py + 0.5, py + 0.53, Color(0.95, 0.95, 0.95, 1.0))   # streç bant
	caps.append([(pal - al * 0.3) * PX, (pal + al * 0.3) * PX, 0.5 * PX])
	var tor: Vector2 = c + n * 2.0 + al * 0.4                      # çimento torbaları (oturulan yığın)
	var ty0: float = _zemin(tt, 2.0, tor)
	for r2 in range(3):
		for q4 in range(3 - r2):
			var tp: Vector2 = tor + al * (float(q4) - float(2 - r2) * 0.5) * 0.46
			_kutu(st, tp, al, n, 0.21, 0.3, ty0 + float(r2) * 0.13, ty0 + float(r2) * 0.13 + 0.12, Color(0.86, 0.84, 0.78).darkened(0.05 * float((q4 + r2) % 2)))
			_kutu(st, tp - n * 0.302, al, n, 0.12, 0.002, ty0 + float(r2) * 0.13 + 0.03, ty0 + float(r2) * 0.13 + 0.09, Color(0.15, 0.3, 0.6))
	caps.append([(tor - al * 0.4) * PX, (tor + al * 0.4) * PX, 0.4 * PX])
	var ea: Vector2 = c + n * 1.35 + al * 0.9                      # el arabası
	var ey: float = _zemin(tt, 1.35, ea)
	_kutu(st, ea, al, n, 0.3, 0.38, ey + 0.32, ey + 0.58, Color(0.2, 0.45, 0.25))
	_kutu(st, ea - n * 0.48, al, n, 0.04, 0.2, ey + 0.05, ey + 0.35, Color(0.08, 0.08, 0.08))
	for sgn in [-1.0, 1.0]:
		_kutu(st, ea + al * 0.22 * float(sgn) + n * 0.5, al, n, 0.02, 0.32, ey + 0.45, ey + 0.5, Color(0.5, 0.36, 0.2))
	_kutu(st, ea, al, n, 0.27, 0.35, ey + 0.55, ey + 0.585, Color(0.5, 0.5, 0.5))   # içinde harç
	var bt: Vector2 = c + n * 1.4 + al * -3.0                     # betoniyer
	var bty: float = _zemin(tt, 1.4, bt)
	_kutu(st, bt, al, n, 0.45, 0.4, bty, bty + 0.45, Color(0.25, 0.25, 0.27))
	_silindir(st, Vector3(bt.x, bty + 0.85, bt.y), 0.42, 0.75, al, Color(0.95, 0.55, 0.1))
	_silindir(st, Vector3(bt.x, bty + 0.85, bt.y) + Vector3(al.x, 0.0, al.y) * 0.45, 0.24, 0.2, al, Color(0.9, 0.5, 0.1))
	caps.append([(bt - al * 0.2) * PX, (bt + al * 0.2) * PX, 0.55 * PX])
	# --- dubalar + şerit + levha ---
	var dub: Array = [c + n * 0.95 + al * (L + 0.3), c + n * 0.95 + al * 0.0, c + n * 0.95 + al * -(L + 0.3)]
	for i2 in dub.size():
		var qd2: Vector2 = dub[i2]
		_duba(st, qd2, _zemin(tt, 0.95, qd2))
		caps.append([(qd2 - al * 0.01) * PX, (qd2 + al * 0.01) * PX, 0.2 * PX])
	for i3 in range(dub.size() - 1):
		var q0: Vector2 = dub[i3]
		var q1: Vector2 = dub[i3 + 1]
		var m: Vector2 = (q0 + q1) * 0.5
		var yy: float = _zemin(tt, 0.95, m) + 0.62
		var hl: float = q0.distance_to(q1) * 0.5
		var seg: int = 10
		for j2 in range(seg):
			var uu: float = (float(j2) + 0.5) / float(seg) * 2.0 - 1.0
			var col: Color = Color(0.85, 0.1, 0.1) if j2 % 2 == 0 else Color(0.95, 0.95, 0.92)
			_kutu(st, m + al * uu * hl, al, n, hl / float(seg), 0.003, yy, yy + 0.07, col)
	var lv: Vector2 = dub[1]
	var ly: float = _zemin(tt, 0.95, lv)
	_kutu(st, lv - n * 0.15, al, n, 0.02, 0.02, ly, ly + 1.55, Color(0.3, 0.3, 0.32))
	_kutu(st, lv - n * 0.17, al, n, 0.42, 0.01, ly + 1.05, ly + 1.6, Color(0.98, 0.84, 0.12))
	_yazi("DİKKAT! ŞANTİYE\nKALDIRIM KAPALI\nKarşı kaldırımı kullanınız", lv - n * 0.185, ly + 1.33, -n, 20, Color(0.08, 0.08, 0.08), 0.8, 45.0)
	# gece uyarı lambası (orta dubanın üstünde)
	var lm: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.1, 0.08, 0.1)
	lm.mesh = bm
	lm.material_override = _lamba_mat
	lm.position = Vector3(dub[1].x, _zemin(tt, 0.95, dub[1]) + 0.76, dub[1].y)
	lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lm.visibility_range_end = 120.0
	_root.add_child(lm)
	_lambalar.append(lm)


func _duba(st: SurfaceTool, q: Vector2, y: float) -> void:
	var tur: Color = Color(0.98, 0.42, 0.08)
	var a: Vector2 = Vector2(1.0, 0.0)
	var b: Vector2 = Vector2(0.0, 1.0)
	_kutu(st, q, a, b, 0.2, 0.2, y, y + 0.05, Color(0.1, 0.1, 0.1))
	_kutu(st, q, a, b, 0.12, 0.12, y + 0.05, y + 0.3, tur)
	_kutu(st, q, a, b, 0.095, 0.095, y + 0.3, y + 0.42, Color(0.96, 0.96, 0.94))
	_kutu(st, q, a, b, 0.075, 0.075, y + 0.42, y + 0.7, tur)


# Kum yığını: üst üste daralan kademeler (uzaktan koni).
func _yigin(st: SurfaceTool, q: Vector2, y: float, r: float, hgt: float, col: Color) -> void:
	var nk: int = 6
	for i in range(nk):
		var f: float = float(i) / float(nk)
		var rr: float = r * (1.0 - f * 0.85)
		var c2: Color = col.darkened(0.04 * float(i % 2))
		VM.box(st, Vector3(q.x, y + hgt * f + hgt / float(nk) * 0.5, q.y), Vector3(rr * 1.6, hgt / float(nk), rr * 1.4), c2)


# Yatay silindir (ekseni al yönünde, betoniyer kazanı).
func _silindir(st: SurfaceTool, mrk: Vector3, r: float, uz: float, al: Vector2, col: Color) -> void:
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r * 0.7
	cm.bottom_radius = r
	cm.height = uz
	cm.radial_segments = 12
	cm.rings = 1
	var arr: Array = cm.get_mesh_arrays()
	var cs: PackedColorArray = PackedColorArray()
	cs.resize((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	cs.fill(col)
	arr[Mesh.ARRAY_COLOR] = cs
	var am: ArrayMesh = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var ax: Vector3 = Vector3(al.x, 0.35, al.y).normalized()       # hafif yukarı bakan ağız
	var yan: Vector3 = ax.cross(Vector3.UP).normalized()
	var ust: Vector3 = yan.cross(ax).normalized()
	var bs: Basis = Basis(yan, ax, ust)
	st.append_from(am, 0, Transform3D(bs, mrk))


# ---------- işçiler ----------
func _isci_ekle(model: String, pos: Vector3, yon: Vector2, kip: String, eksi_aci: float) -> void:
	var nd: Node3D = KR.yukle(model)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = pos
	nd.rotation.y = atan2(-yon.x, -yon.y) + eksi_aci
	_isci.append({"d": d, "kip": kip, "sd": _rng.randf_range(0.0, 6.0)})


func _isci_kur(pm: Vector2) -> void:
	var sirali: Array = []
	for st0 in _siteler:
		var dd: float = pm.distance_to(Vector2(st0["p"]))
		if dd < ISCI_R:
			sirali.append([dd, st0])
	sirali.sort_custom(func(x, y): return float(x[0]) < float(y[0]))
	for i in range(mini(2, sirali.size())):
		var s: Dictionary = sirali[i][1]
		var c: Vector2 = s["c"]
		var n: Vector2 = s["n"]
		var al: Vector2 = s["al"]
		var y0: float = float(s["y0"])
		var tt: int = int(s["tt"])
		# iskelede sıvacı (birinci platform, cepheye dönük)
		var q1: Vector2 = c + n * 2.55 + al * -0.8
		_isci_ekle("insaatci", Vector3(q1.x, y0 + 2.05, q1.y), n, "izgara", 0.0)
		# şef: dubaların önünde, yola dönük telefonla
		var q2: Vector2 = c + n * 1.55 + al * -0.4
		_isci_ekle("santiye_sefi", Vector3(q2.x, _zemin(tt, 1.55, q2), q2.y), -n, "konus", 0.0)
		if bool(s["tasar"]):
			# kum başında harç karıştıran
			var q3: Vector2 = c + n * 1.5 + al * 1.3
			_isci_ekle("insaatci_2", Vector3(q3.x, _zemin(tt, 1.5, q3), q3.y), al, "izgara", 0.0)
			# çimento torbasında çay içen
			var q4: Vector2 = c + n * 1.98 + al * 0.4
			_isci_ekle("insaatci" if int(float(s["h"]) * 100.0) % 2 == 0 else "insaatci_2", Vector3(q4.x, _zemin(tt, 2.0, q4) + 0.24, q4.y), -n, "otur", 0.0)


func _isci_adim(delta: float) -> void:
	if _isci.is_empty():
		return
	var ic: bool = _icerde()
	for e in _isci:
		var d: Dictionary = e["d"]
		var nd: Node3D = d["n"]
		if not is_instance_valid(nd):
			continue
		nd.visible = not ic
		KR.poz(d, String(e["kip"]), _an, float(e["sd"]))
	if ic or _siteler.is_empty() or w.main == null:
		return
	_balon_t -= delta
	if _balon_t > 0.0:
		return
	_balon_t = _rng.randf_range(18.0, 34.0)
	var pm: Vector2 = w.main.player.position / PX
	for s in _siteler:
		var c: Vector2 = s["c"]
		var n: Vector2 = s["n"]
		if pm.distance_to(c + n * 2.0) < 6.0:
			var q: Vector2 = c + n * 2.5
			_balon(String(UST_BALON[_rng.randi() % UST_BALON.size()]), Vector3(q.x, float(s["y0"]) + 4.6, q.y))
			return


func _lamba_adim() -> void:
	if _lambalar.is_empty():
		return
	var h: float = Game.hour()
	var gece: bool = h >= 18.5 or h < 6.5
	var yan: bool = gece and fposmod(_an, 1.2) < 0.55
	for lm in _lambalar:
		if is_instance_valid(lm):
			(lm as MeshInstance3D).visible = yan


func _balon(s: String, p: Vector3) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 40
		_soz.pixel_size = 0.0045
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		_soz.modulate = Color(1.0, 0.97, 0.85)
		add_child(_soz)
	_soz.text = s
	_soz.position = p
	_soz_t = 3.0
	_soz.visible = true


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	var en: Dictionary = {}
	var bd: float = 3.2
	for s in _siteler:
		var d: float = pm.distance_to(Vector2(s["p"]))
		if d < bd:
			bd = d
			en = s
	return en


func hud_prompt() -> Dictionary:
	var s: Dictionary = _yakin()
	if s.is_empty():
		return {}
	if int(Game.flags.get(String(s["k"]), -1)) == Game.day:
		return {"prompt": "Şantiye (bugün denetlendi)", "prompt_sub": "E: şefle sohbet", "prompt_key": "E"}
	return {"prompt": "Kaldırıma taşan şantiye", "prompt_sub": "E: ruhsat sor · tutanak · uyar · sohbet", "prompt_key": "E"}


func key_e() -> bool:
	var s: Dictionary = _yakin()
	if s.is_empty():
		return false
	var k: String = String(s["k"])
	if int(Game.flags.get(k, -1)) == Game.day:
		_sohbet()
		return true
	w.main.menu.open("Tadilat şantiyesi: iskele cephede, kum-tuğla-betoniyer kaldırımda. Yayalar yoldan yürüyor.", [
		{"t": "Ruhsatı ve kaldırım işgal iznini sor", "cb": _ruhsat.bind(s)},
		{"t": "Tutanak: izinsiz kaldırım işgali", "cb": _sonuc.bind(k, 0)},
		{"t": "Uyar: \"Malzemeyi içeri çekin, yayaya yol açın.\"", "cb": _sonuc.bind(k, 1)},
		{"t": "Şefle sohbet et", "cb": _sohbet}])
	return true


func _ruhsat(s: Dictionary) -> void:
	Game.advance_minutes(4)
	var h: float = float(s["h"])
	if fposmod(h * 31.0, 1.0) < 0.6:
		Game.toast.emit("Şef dosyadan yapı ruhsatını çıkardı: tadilat izni tamam, iskele izni tamam. Kaldırım işgal izni? \"O da... şey, başvurduk müdürüm. Başvuru da bir izin sayılır mı?\" Sayılmaz.")
	else:
		Game.toast.emit("\"Ruhsat müteahhitte müdürüm, müteahhit Ankara'da, Ankara da uzak.\" Şef telefonla birini aradı, kimse açmadı. Kaldırım işgal izni de yok tabii.")


func _sonuc(k: String, secim: int) -> void:
	Game.flags[k] = Game.day
	Game.stat("denetim")
	if secim == 0:
		Game.advance_minutes(8)
		Game.stat("ceza")
		Game.amir += 1
		Game.stats_changed.emit()
		Game.toast.emit("Tutanak tuttun: izinsiz kaldırım işgali, yaya güvenliği. Şef imzaladı, sonra işçilere bağırdı: \"Toplayın şunları, belediye geldi!\" Kum yığını dahil her şey yarım saatte içeri girdi. (Amir +1)")
	else:
		Game.advance_minutes(5)
		Game.stat("uyari")
		Game.vicdan += 1
		Game.stats_changed.emit()
		Game.toast.emit("Sözlü uyardın. Şef \"Haklısınız, beş dakika\" dedi; gerçekten beş dakikada kaldırım boşaldı. Kum yığını içeride nasıl sığdı, o bir sır. (Vicdan +1)")
	_merkez = Vector2(1e9, 1e9)
	_t = 0.0


func _sohbet() -> void:
	Game.advance_minutes(3)
	var hepsi: Array = SEF_SOZ + ISCI_SOZ
	Game.toast.emit(String(hepsi[_rng.randi() % hepsi.size()]))

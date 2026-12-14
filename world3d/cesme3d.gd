extends Node3D
# v235 D8 (Kaldırım: "su sebili / tarihi çeşme" + Olaylar: "su kesintisi (çeşme kuyruğu)"): Tarihi duvar çeşmeleri.
#  * Tarihi semtlerde (Sultanahmet, Süleymaniye, Balat, Beyazıt, Eminönü, Karagümrük, Samatya, Kumkapı, Üsküdar...) ~48 m'lik
#    hücrelerin bir kısmında bina duvarına yaslı mermer Osmanlı çeşmesi: yan pilastrlar, kemerli niş, yeşil zemin üstünde
#    yaldızlı kitabe, geniş saçak, pirinç musluk, önünde mermer yalak, musluktan akan ince su. Yanında küçük levha
#    "TARİHİ ÇEŞME (1732) — Suyu içilmez. Herkes içer." Diğer semtlerde seyrek.
#  * Su kesintisi: bazı günler bir semtte 10.00-18.00 planlı kesinti (gün + semt karmasıyla). O semtte en yakın çeşmenin
#    önünde elinde bidonla 3-5 kişilik kuyruk ve duvarda "PLANLI SU KESİNTİSİ" kâğıdı; çeşme kaynaktan beslendiği için akar.
#  * E (çeşmenin önünde): su iç (enerji +2), kitabeyi oku (mahalleli "tercüme" eder), kesinti günü kuyruğu düzenle
#    (günde bir, Vicdan +1), sohbet.
#  * Yalnız oyuncunun 110 m çevresi kurulur; 60 m yürüyünce ya da kesinti saati değişince yeniden. Çarpışma: "cesme".
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
const SEMT = preload("res://world3d/semt3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const HUCRE: int = 8
const R_KUR: float = 110.0
const YENILE_M: float = 60.0
const KUYRUK_R: float = 70.0
const WALK_Y: float = 0.15
const TARIHI: Dictionary = {"Sultanahmet": 0.5, "Süleymaniye-Vefa": 0.55, "Fener-Balat": 0.45, "Beyazıt": 0.35, "Eminönü": 0.3,
	"Edirnekapı-Karagümrük": 0.4, "Samatya-Yedikule": 0.35, "Kumkapı-Yenikapı": 0.3, "Sirkeci": 0.25, "Üsküdar": 0.45,
	"Eyüp": 0.5, "Kasımpaşa": 0.3, "Karaköy-Galata": 0.2}
const DIGER_P: float = 0.05
const KUYRUK_MODEL: Array = ["yaya_teyze_1", "yaya_amca_1", "yaya_teyze_2", "yaya_genc_2", "yaya_amca_3", "yaya_teyze_3"]
const KITABE: Array = [
	"Çeşmenin önündeki amca kitabeyi gösterdi: \"Burada 'Bu suyu içen bir daha İstanbul'dan gitmez' yazıyor.\" Yanındaki teyze: \"Yok, 'Ayakkabıyla girilmez' yazıyor.\" İkisi de okuma bilmiyor; ikisi de emin.",
	"Kitabe yaldızlı, Osmanlıca, ve tepesinde bir güvercin yuvası var. Geçen bir öğrenci okudu: \"Hicri 1145... vakfeden... sakalar... Abi bir de 'Kim buraya araba bağlarsa' diye bir şey var ama devamı silinmiş.\"",
	"Esnaf çaycı: \"Bu çeşmeyi bir paşa annesi için yaptırmış. Biz de annemiz için çay ocağını yanına kurduk. Belediye 'tarihi doku' dedi, kaldırttı.\"",
	"Kitabenin altına keçeli kalemle eklenmiş: \"Ali + Ayşe 2009\". Tarih iki katmanlı oldu.",
]
const SOHBET: Array = [
	"\"Bu çeşmenin suyu başka abi. Çayı bununla demlersen kırmızı çıkar.\" (Belediye levhası: 'İçilmez.')",
	"\"Kesinti olunca bütün mahalle buraya gelir. Komşuyla ancak su kesilince konuşuyoruz.\"",
	"\"Geçen yıl turistler bozuk para attı yalağa. Çocuklar topladı, simit aldı. Kültür alışverişi.\"",
	"\"Bu çeşme üç yüz yıldır akıyor, faturası hiç gelmedi. Benim faturam üç günde geliyor.\"",
]

var w = null
var _mat: StandardMaterial3D = null
var _su_mat: StandardMaterial3D = null
var _root: Node3D = null
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _bolge: String = "?"
var _t: float = 0.87   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _an: float = 0.0
var _hucre: Dictionary = {}
var _cesmeler: Array = []                    # {"on": Vector2 m (yalak önü), "yola": Vector2, "kesinti": bool, "semt": String}
var _kuyruk: Array = []                      # KR durumları {"d", "sd", "kip"}
var _son_durum: String = ""
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.6
	_su_mat = StandardMaterial3D.new()
	_su_mat.albedo_color = Color(0.7, 0.85, 0.95, 0.55)
	_su_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_su_mat.roughness = 0.05
	_su_mat.metallic_specular = 0.9
	_su_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_su_mat.disable_receive_shadows = true   # v439: Godot 3 adı (shadows_disabled) yerine
	_rng.seed = 1453


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null:
		return
	_an += delta
	for e in _kuyruk:
		var ed: Dictionary = e
		KR.poz(ed["d"], String(ed["kip"]), _an, float(ed["sd"]))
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
	var durum: String = "%d|%s" % [Game.day, str(_kesinti_saati())]
	if pm.distance_to(_merkez) > YENILE_M or durum != _son_durum:
		_son_durum = durum
		_kur(pm)


func _h(x: int, y: int) -> float:
	return float(w.city._hash(x, y))


func _kesinti_saati() -> bool:
	var h: float = Game.hour()
	return h >= 10.0 and h < 18.0


# Bugün bu semtte planlı su kesintisi var mı (gün + semt adı karması; ~%15).
func _kesinti(semt: String) -> bool:
	if semt == "" or not _kesinti_saati():
		return false
	var k: int = hash(semt) % 1000
	return fposmod(sin(float(Game.day * 31 + k) * 12.9898) * 43758.5453, 1.0) < 0.15


# ---------- hücre adayı (düz duvar önü kaldırım) ----------
func _aday(cx: int, cy: int) -> Dictionary:
	var key: Vector2i = Vector2i(cx, cy)
	if _hucre.has(key):
		return _hucre[key]
	var c = w.city
	var r: Dictionary = {}
	var en: float = -1.0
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
				if int(c.t_at(tx + yan.x, ty + yan.y)) != t or int(c.t_at(tx - yan.x, ty - yan.y)) != t:
					continue
				if int(c.t_at(tx + nv.x + yan.x, ty + nv.y + yan.y)) != T_BUILD or int(c.t_at(tx + nv.x - yan.x, ty + nv.y - yan.y)) != T_BUILD:
					continue
				var hh: float = _h(tx * 23 + s * 7 + 11, ty * 17 + 31)
				if hh > en:
					en = hh
					r = {"tx": tx, "ty": ty, "s": s}
	if not r.is_empty():
		var sm: Dictionary = SEMT.at(int(r["tx"]), int(r["ty"]))
		var ad: String = String(sm.get("ad", "")) if not sm.is_empty() else ""
		var p: float = float(TARIHI.get(ad, DIGER_P))
		if _h(cx * 13 + 7, cy * 29 + 3) > p:
			r = {}
		else:
			var mp: Vector2 = _yer(int(r["tx"]), int(r["ty"]), int(r["s"]), 3.0, 1.0)
			if not Game.nearest_venue(mp * PX, 5.0 * PX).is_empty():
				r = {}                               # dükkân kapısının önüne çeşme yok
			else:
				r["semt"] = ad
	_hucre[key] = r
	return r


# Karo yüzünde (u: yüz boyunca 0..6, c: duvardan) dünya noktası (m).
func _yer(tx: int, ty: int, s: int, u: float, c: float) -> Vector2:
	match s:
		0:
			return Vector2(float(tx) * 6.0 + c, float(ty) * 6.0 + u)
		1:
			return Vector2(float(tx) * 6.0 + 6.0 - c, float(ty) * 6.0 + u)
		2:
			return Vector2(float(tx) * 6.0 + u, float(ty) * 6.0 + c)
	return Vector2(float(tx) * 6.0 + u, float(ty) * 6.0 + 6.0 - c)


# Yüz çerçevesinde kutu: u0..u1 boyunca, c0..c1 duvardan, y0..y1 (taban yüksekliğine göre).
func _k(st: SurfaceTool, f: Array, u0: float, u1: float, c0: float, c1: float, y0: float, y1: float, col: Color) -> void:
	var a: Vector2 = _yer(int(f[0]), int(f[1]), int(f[2]), u0, c0)
	var b: Vector2 = _yer(int(f[0]), int(f[1]), int(f[2]), u1, c1)
	var tb: float = float(f[3])
	VM.box(st, Vector3((a.x + b.x) * 0.5, tb + (y0 + y1) * 0.5, (a.y + b.y) * 0.5), Vector3(absf(b.x - a.x), y1 - y0, absf(b.y - a.y)), col)


# ---------- kurulum ----------
func _kur(pm: Vector2) -> void:
	_merkez = pm
	if _root != null:
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "Cesmeler"
	add_child(_root)
	_cesmeler.clear()
	_kuyruk.clear()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var su: SurfaceTool = SurfaceTool.new()
	su.begin(Mesh.PRIMITIVE_TRIANGLES)
	var caps: Array = []
	var hm: float = float(HUCRE) * 6.0
	var c0: Vector2i = Vector2i(int(floor((pm.x - R_KUR) / hm)), int(floor((pm.y - R_KUR) / hm)))
	var c1: Vector2i = Vector2i(int(floor((pm.x + R_KUR) / hm)), int(floor((pm.y + R_KUR) / hm)))
	var kuyruk_aday: Dictionary = {}
	var kuyruk_d: float = KUYRUK_R
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var r: Dictionary = _aday(cx, cy)
			if r.is_empty():
				continue
			var e: Dictionary = _cesme(st, su, r, caps)
			_cesmeler.append(e)
			var dd: float = (e["on"] as Vector2).distance_to(pm)
			if bool(e["kesinti"]) and dd < kuyruk_d:
				kuyruk_d = dd
				kuyruk_aday = {"r": r, "e": e}
	if not kuyruk_aday.is_empty():
		_kuyruk_kur(st, kuyruk_aday["r"], kuyruk_aday["e"])
	Game.set_solids("cesme", caps)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 150.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)
	if not _cesmeler.is_empty():
		var ms: MeshInstance3D = MeshInstance3D.new()
		ms.mesh = su.commit()
		ms.material_override = _su_mat
		ms.visibility_range_end = 60.0
		ms.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(ms)


func _cesme(st: SurfaceTool, su: SurfaceTool, r: Dictionary, caps: Array) -> Dictionary:
	var tx: int = int(r["tx"])
	var ty: int = int(r["ty"])
	var s: int = int(r["s"])
	var orta: Vector2 = _yer(tx, ty, s, 3.0, 0.3)
	var tb: float = TR3.at(orta.x, orta.y) + WALK_Y
	var f: Array = [tx, ty, s, tb]
	var mermer: Color = Color(0.88, 0.86, 0.8)
	var mermer2: Color = Color(0.8, 0.78, 0.72)
	var nis: Color = Color(0.66, 0.64, 0.6)
	var yesil: Color = Color(0.1, 0.3, 0.22)
	var altin: Color = Color(0.86, 0.68, 0.24)
	var yas: float = _h(tx * 5 + 3, ty * 9 + s)
	if yas > 0.6:
		mermer = mermer.darkened(0.12)                  # yıllanmış, kararmış mermer
		mermer2 = mermer2.darkened(0.12)
	# gövde + kaide + pilastrlar
	_k(st, f, 1.8, 4.2, 0.0, 0.42, 0.0, 3.0, mermer)
	_k(st, f, 1.7, 4.3, 0.0, 0.5, 0.0, 0.18, mermer2)
	for uu in [1.8, 3.95]:
		_k(st, f, float(uu), float(uu) + 0.25, 0.0, 0.5, 0.18, 2.75, mermer2)
		_k(st, f, float(uu) - 0.03, float(uu) + 0.28, 0.0, 0.53, 2.75, 2.88, mermer2)      # başlık
	# kemerli niş (basamaklı yarım daire)
	_k(st, f, 2.3, 3.7, 0.0, 0.44, 0.18, 1.85, nis)
	for i in 5:
		var a: float = PI * float(i + 1) / 6.0
		var yar: float = 0.7 * sin(a)
		var yk: float = 1.85 + 0.6 * (float(i) / 4.0)
		_k(st, f, 3.0 - yar * 0.9, 3.0 + yar * 0.9, 0.0, 0.44, yk, yk + 0.15, nis)
	_k(st, f, 2.25, 3.75, 0.0, 0.46, 2.5, 2.56, mermer2)                                 # kemer silmesi
	# kitabe: yeşil zemin, yaldız satırlar
	_k(st, f, 2.15, 3.85, 0.0, 0.45, 2.6, 2.95, yesil)
	for j in 3:
		var yy: float = 2.66 + float(j) * 0.1
		var u0: float = 2.25 + _h(tx + j, ty * 3 + s) * 0.15
		var u1: float = 3.75 - _h(tx * 2 + j, ty + s * 5) * 0.15
		_k(st, f, u0, u1, 0.0, 0.465, yy, yy + 0.035, altin)
	_k(st, f, 2.15, 3.85, 0.0, 0.47, 2.95, 2.98, altin)
	# saçak
	_k(st, f, 1.55, 4.45, 0.0, 0.78, 3.0, 3.12, mermer2)
	_k(st, f, 1.65, 4.35, 0.0, 0.7, 3.12, 3.2, Color(0.55, 0.3, 0.22))                   # kiremit örtü
	# musluk (pirinç) + yalak
	_k(st, f, 2.97, 3.03, 0.44, 0.62, 0.92, 0.97, altin)
	_k(st, f, 2.95, 3.05, 0.58, 0.63, 0.86, 0.94, altin)
	_k(st, f, 2.35, 3.65, 0.42, 0.9, 0.0, 0.42, mermer2)
	_k(st, f, 2.45, 3.55, 0.48, 0.84, 0.36, 0.425, Color(0.35, 0.45, 0.48))              # yalakta su
	# akan su
	_k(su, f, 2.985, 3.015, 0.59, 0.62, 0.42, 0.88, Color(1, 1, 1))
	# yan levha
	var lp: Vector2 = _yer(tx, ty, s, 4.75, 0.03)
	var nv: Vector2i = NB[s]
	var yola: Vector2 = Vector2(-float(nv.x), -float(nv.y))
	_k(st, f, 4.5, 5.0, 0.0, 0.025, 1.45, 1.75, Color(0.2, 0.22, 0.25))
	var lb: Label3D = Label3D.new()
	lb.font = FONT
	lb.font_size = 22
	lb.pixel_size = 0.0018
	lb.outline_size = 0
	lb.shaded = false
	lb.double_sided = false
	lb.modulate = Color(0.95, 0.92, 0.82)
	lb.text = "TARİHİ ÇEŞME (%d)\nSuyu içilmez.\nHerkes içer." % (1650 + int(yas * 170.0))
	lb.visibility_range_end = 25.0
	lb.position = Vector3(lp.x + yola.x * 0.01, tb + 1.6, lp.y + yola.y * 0.01)
	lb.basis = Basis.looking_at(-Vector3(yola.x, 0.0, yola.y), Vector3.UP)
	_root.add_child(lb)
	var g0: Vector2 = _yer(tx, ty, s, 1.9, 0.25)
	var g1: Vector2 = _yer(tx, ty, s, 4.1, 0.25)
	caps.append([g0 * PX, g1 * PX, 0.3 * PX])
	var y0: Vector2 = _yer(tx, ty, s, 2.5, 0.68)
	var y1: Vector2 = _yer(tx, ty, s, 3.5, 0.68)
	caps.append([y0 * PX, y1 * PX, 0.24 * PX])
	var semt: String = String(r.get("semt", ""))
	return {"on": _yer(tx, ty, s, 3.0, 1.25), "yola": yola, "kesinti": _kesinti(semt), "semt": semt, "f": f}


func _kuyruk_kur(st: SurfaceTool, r: Dictionary, e: Dictionary) -> void:
	var f: Array = e["f"]
	var tx: int = int(r["tx"])
	var ty: int = int(r["ty"])
	var s: int = int(r["s"])
	# duvarda kesinti kâğıdı
	_k(st, f, 4.55, 5.05, 0.0, 0.02, 1.95, 2.6, Color(0.97, 0.97, 0.95))
	var kp: Vector2 = _yer(tx, ty, s, 4.8, 0.03)
	var yola: Vector2 = e["yola"]
	var lb: Label3D = Label3D.new()
	lb.font = FONT
	lb.font_size = 22
	lb.pixel_size = 0.0016
	lb.outline_size = 0
	lb.double_sided = false
	lb.modulate = Color(0.75, 0.1, 0.1)
	lb.text = "PLANLI SU\nKESİNTİSİ\n10.00 - 18.00\n— Su İdaresi"
	lb.visibility_range_end = 20.0
	lb.position = Vector3(kp.x + yola.x * 0.01, float(f[3]) + 2.28, kp.y + yola.y * 0.01)
	lb.basis = Basis.looking_at(-Vector3(yola.x, 0.0, yola.y), Vector3.UP)
	_root.add_child(lb)
	# kuyruk: çeşmenin solundan duvar boyunca, ellerinde/ayak dibinde bidon
	_rng.seed = Game.day * 977 + tx * 31 + ty
	var n: int = 3 + _rng.randi() % 3
	var bas: Vector2 = _yer(tx, ty, s, 3.0, 1.15)
	var boy: Vector2 = _yer(tx, ty, s, 4.0, 1.15) - bas
	var yon: float = -1.0 if _rng.randf() < 0.5 else 1.0
	for i in n:
		var p: Vector2 = bas + boy * yon * (1.4 + float(i) * 0.85) + yola * _rng.randf_range(-0.1, 0.15)
		var nd: Node3D = KR.yukle(String(KUYRUK_MODEL[(i + _rng.randi() % 3) % KUYRUK_MODEL.size()]))
		if nd == null:
			continue
		_root.add_child(nd)
		var d: Dictionary = KR.hazirla(nd)
		if d.get("sk") == null:
			nd.queue_free()
			continue
		var bak: Vector2 = -boy * yon
		nd.position = Vector3(p.x, TR3.at(p.x, p.y) + WALK_Y, p.y)
		nd.rotation.y = atan2(-bak.x, -bak.y)
		_kuyruk.append({"d": d, "sd": float(i) * 1.7, "kip": "konus" if i % 2 == 1 else "dur"})
		# bidon (beyaz 19 L ya da mavi 10 L) ayak dibinde
		var bp: Vector2 = p + yola * 0.35 + boy * yon * 0.2
		var by: float = TR3.at(bp.x, bp.y) + WALK_Y
		var bc: Color = Color(0.93, 0.93, 0.9) if i % 2 == 0 else Color(0.2, 0.42, 0.8)
		VM.box(st, Vector3(bp.x, by + 0.22, bp.y), Vector3(0.28, 0.44, 0.28), bc)
		VM.box(st, Vector3(bp.x, by + 0.48, bp.y), Vector3(0.1, 0.08, 0.1), Color(0.15, 0.35, 0.7))


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	for e in _cesmeler:
		var ed: Dictionary = e
		if (ed["on"] as Vector2).distance_to(pm) < 1.5:
			return ed
	return {}


func hud_prompt() -> Dictionary:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return {}
	var alt: String = "E: su iç · kitabeyi oku · sohbet"
	if bool(e["kesinti"]):
		alt = "Su kesintisi kuyruğu · E: kuyruğu düzenle · su iç · kitabe"
	return {"prompt": "Tarihi çeşme", "prompt_sub": alt, "prompt_key": "E"}


func key_e() -> bool:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return false
	var ops: Array = [{"t": "Su iç (avuçla)", "cb": _su_ic}, {"t": "Kitabeyi oku", "cb": _kitabe}]
	var ul = w.get("uniforma_leke")
	if ul != null and bool(ul.lekeli()):
		ops.insert(0, {"t": "Omzundaki lekeyi yıka", "cb": _leke_yika})     # v307 uniforma_leke3d
	if bool(e["kesinti"]) and int(Game.flags.get("cesme_kuyruk", -1)) != Game.day:
		ops.insert(0, {"t": "Kuyruğu düzenle (bidonlar sıraya)", "cb": _duzenle})
	ops.append({"t": "Sohbet et", "cb": _sohbet})
	var bas: String = "Mermer çeşme serin; musluktan ince bir su akıyor, yalağın kenarında bir güvercin bekliyor."
	if bool(e["kesinti"]):
		bas = "Mahallede su yok, çeşmede var: bidonlar, tencereler, bir de çiçek sulama kabı sırada."
	w.main.menu.open(bas, ops)
	return true


func _leke_yika() -> void:
	var ul = w.get("uniforma_leke")
	if ul == null:
		return
	var toz: bool = String(ul.tur()) == "toz"
	ul.temizle()
	Game.advance_minutes(3)
	Game.stat("cesme_leke_yika")
	Game.toast.emit("Avucuna su alıp omzunu ovaladın; " + ("toz çamura döndü, sonra gitti." if toz else "beyaz leke gitti, yerinde ıslak bir harita kaldı.")
		+ " Yalaktaki güvercin seni suçlu gibi izledi. (Leke gitti; üniforma yine de çamaşırhane ister)")


func _su_ic() -> void:
	Game.advance_minutes(2)
	Game.energy = mini(100, Game.energy + 2)
	Game.stats_changed.emit()
	Game.toast.emit("Avuçlarına buz gibi su doldurdun. Levha \"içilmez\" diyor, yanındaki amca \"üç yüz yıldır içiyoruz\" diyor; amca dinç görünüyor. (enerji +2)")


func _kitabe() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(KITABE[_rng.randi() % KITABE.size()]))


func _duzenle() -> void:
	Game.flags["cesme_kuyruk"] = Game.day
	Game.advance_minutes(10)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Bidonları sıraya dizdin, \"Önce yaşlılar\" dedin; teyze iki bidonunu önce torununa doldurttu, sonra kendine. Kimse kimseyle kavga etmedi; bir komşu çay getirdi. Su İdaresi'nin yapamadığını zabıta yaptı. (Vicdan +1)")


func _sohbet() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(SOHBET[_rng.randi() % SOHBET.size()]))

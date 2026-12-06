extends Node3D
# v299 D8b kalan "güvercin sürüsünün meydanlarda yemci teyzeyle büyük hâli":
#  * Büyük meydanların (Yeni Cami önü, Beyazıt, Sultanahmet, Kadıköy Boğa/rıhtım, Taksim, Üsküdar iskelesi) 70 m
#    yakınına gelince, meydanın açık zemininde (PLAZA; yoksa yaya zemini) 28-42 güvercinlik sürü: gagalar, ara ara
#    birkaç adım sekerek yer değiştirir. Gündüz 06.30-19.30, kuru havada.
#  * İçlerinden yürüyünce ürkenler zincirleme havalanır (yanındakileri de kaldırır): yükselir, meydanın üstünde
#    4-6 m'de bir iki tur atar, başka bir yere konar. Ortadan geçersen bütün sürü kalkar.
#  * Meydanın kenarında yemci teyze (08.00-18.00): katlanır masa, tepside kâğıt bardak yemler, "YEM 20 ₺" tabelası,
#    ara ara "Yem var yem!" diye seslenir.
#    E: bir kap yem al (20 ₺) → 25 sn boyunca sürü ayağının dibine üşüşür (bu sırada kaçmazlar); sohbet;
#    "izinsiz satış" uyarısı (Amir +1, Vicdan −1; teyze o gün tezgâhı toplar, güvercinler yine de kalır).
# v304 kalan "turistin elinden yem kapan sürü": yemci varken (oyuncu 35 m içindeyse) 40-80 sn'de bir turist gelir,
#  teyzeden yem alır, meydanın ortasına yürüyüp avucunu açar; sürü ayağının dibine üşüşür, ikisi kollarına/omzuna
#  konar, turist çığlık atıp güler ("Oh my god!"), sonra kaçar gibi uzaklaşır. Oyuncu o an yem veriyorsa sürü
#  oyuncuyu seçer. KAPATMA: TURIST_ON = false.
# Bağlar: world3d.setup → ek_etkilesim (hud_prompt / key_e). Meydan yerleri Game.venues (ad listesi MEYDAN).
# v307 sürünün ortasından geçip 8+ kuşu birden kaldırınca (%30, günde bir) omza pislik → world3d.uniforma_leke
#  (üniforma lekeli; çeşmede/çamaşırhanede temizlenir). KAPATMA: PISLIK_ON = false.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const T_STREET: int = 1
const T_PLAZA: int = 2
const T_QUAY: int = 8
const T_LANDMARK: int = 11
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const KR = preload("res://world3d/karakter3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const MEYDAN: Array = ["Yeni Camii", "Beyazıt Meydanı ve Üniversite", "Sultanahmet Meydanı", "Boğa Heykeli Meydanı",
	"Kadıköy Rıhtım ve Çarşı", "Taksim Meydanı ve Cumhuriyet Anıtı", "Üsküdar İskelesi"]
const YAKIN_M: float = 70.0
const FIYAT: int = 20
const YEMCI_AD: Array = ["teyze", "yaya_teyze_2", "yaya_teyze_1"]
const SESLEN: Array = ["Yem var yem! Güvercine yem!", "Yirmi liraya bereket, al evladım!", "Turist bey, yem! Feed, feed!",
	"Taze yem, buğday, darı!"]
const SOHBET: Array = [
	"Yemci teyze: \"Otuz senedir buradayım evladım. Güvercinler değişti, ben değişmedim. Bir de fiyat değişti tabii.\"",
	"Yemci teyze: \"Bunların hepsini tanırım. Şu topal olan Hüsnü, şu kabadayı Şahin. Hüsnü'ye fazla ver, yetişemiyor.\"",
	"Yemci teyze: \"Turist gelir, eline yem alır, sürü üstüne çullanır, çığlık atar. Sonra bir daha alır. Herkes mutlu.\"",
	"Yemci teyze: \"Belediye 'beslemeyin' tabelası astı, güvercinler okuma bilmiyor. Ben de bilmiyormuş gibi yapıyorum.\"",
]
const YEM_AL: Array = [
	"Kâğıt bardağı aldın, avucuna döktün. Bir saniye sonra omzunda bir, ayağının dibinde otuz güvercin. Üniformaya bir hatıra bıraktılar mı? Bakmamak en iyisi.",
	"Yemi serptin; meydan bir anda gri bir halıya döndü. Yanından geçen turist telefonu çıkardı: zabıta ve güvercinler, Instagram'da günün karesi.",
	"Avucunu açtın, en cesuru bileğine kondu. Teyze uzaktan seslendi: \"Bak, Şahin seni sevdi!\"",
]
const TURIST_ON: bool = true                # v304
const PISLIK_ON: bool = true                # v307 kalkışta omuza pislik → uniforma_leke3d
const PISLIK_OLASI: float = 0.3
const PISLIK_MSG: Array = [
	"Sürü tependen havalandı... ve omzuna sıcak bir \"hediye\" bıraktı. Yemci teyze uzaktan: \"Uğurdur evladım, uğur!\" (Üniforma lekelendi)",
	"Kanat sesleri, toz, tüy... bir de sağ omzunda beyaz bir leke. Bugün kimse seni ciddiye almayacak. (Üniforma lekelendi — çeşmede ya da çamaşırhanede temizlenir)",
]
const TURIST_AD: Array = ["turist", "yaya_turist_1", "yaya_turist_2"]
const TURIST_SES: Array = ["Oh my god! Oh my god!", "Aaa, kafama kondu!", "Take a photo, quick!", "Ahaha, it tickles!",
	"Bu kadar çok olacağını söylemediniz!"]
const TURIST_AL: Array = ["One please! Bir!", "Yem, yem... how much? Yirmi? Okay!", "Bir tane lütfen. Teşekkürler!"]
const UYARI: String = "\"Teyzeciğim, meydanda izinsiz satış var, biliyorsun.\" Teyze masayı katlarken söylendi: \"Evladım bunlar aç kalır ama... Peki, peki. Yarın yine buradayım, haberin olsun.\" (Amir +1, Vicdan −1)"

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _mat: StandardMaterial3D = null
var _guv_mesh: ArrayMesh = null
var _root: Node3D = null
var _tara: float = 0.5
var _an: float = 0.0
var _anah: String = ""
var _meydanlar: Array = []          # [ad, merkez (m)]
var _mey_bolge: String = "?"
var _merkez: Vector2 = Vector2.ZERO  # sürünün merkezi (m)
var _yaricap: float = 6.0
var _kuslar: Array = []
var _yemci: Dictionary = {}          # {d, p: Vector2, sd}
var _yem_t: float = 0.0
var _yem_p: Vector2 = Vector2.ZERO
var _yem_kim: String = ""            # v304 "oyuncu" / "turist"
var _turist: Dictionary = {}         # v304 {d, n, p, hal, hedef, t, kuslar: [MeshInstance3D]}
var _turist_bekle: float = 15.0
var _ses_t: float = 12.0
var _soz: Label3D = null
var _soz_t: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gri: Color = Color(0.55, 0.57, 0.62)
	VM.box(st, Vector3(0.0, 0.11, 0.0), Vector3(0.11, 0.1, 0.22), gri)
	VM.box(st, Vector3(0.0, 0.17, -0.09), Vector3(0.08, 0.08, 0.07), Color(0.4, 0.5, 0.48))
	VM.box(st, Vector3(0.0, 0.21, -0.12), Vector3(0.065, 0.06, 0.07), gri)
	VM.box(st, Vector3(0.0, 0.2, -0.165), Vector3(0.02, 0.02, 0.03), Color(0.2, 0.2, 0.2))
	VM.box(st, Vector3(0.0, 0.13, 0.04), Vector3(0.13, 0.04, 0.17), Color(0.45, 0.47, 0.52))
	VM.box(st, Vector3(0.0, 0.12, 0.15), Vector3(0.08, 0.025, 0.08), Color(0.25, 0.26, 0.3))
	VM.box(st, Vector3(0.025, 0.03, 0.0), Vector3(0.012, 0.06, 0.012), Color(0.8, 0.35, 0.35))
	VM.box(st, Vector3(-0.025, 0.03, 0.0), Vector3(0.012, 0.06, 0.012), Color(0.8, 0.35, 0.35))
	_guv_mesh = st.commit()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


func _tip(m: Vector2) -> int:
	return int(w.city.t_at(int(floor(m.x / 6.0)), int(floor(m.y / 6.0))))


func _yurur(t: int) -> bool:
	return t == T_PLAZA or t == T_STREET or t == T_QUAY


func _y(m: Vector2) -> float:
	return TR3.at(m.x, m.y) + (0.03 if _tip(m) == T_PLAZA else 0.15)


func _meydan_listesi() -> void:
	_mey_bolge = String(Game.region)
	_meydanlar.clear()
	for v in Game.venues:
		var vd: Dictionary = v
		if MEYDAN.has(String(vd.get("n", ""))):
			_meydanlar.append([String(vd["n"]), Game.venue_pos(vd) / PX])


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null or Game.paused:
		return
	_an += delta
	if _soz != null and _soz_t > 0.0:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	var pm: Vector2 = w.main.player.position / PX
	if _yem_t > 0.0:
		_yem_t -= delta
	if not _kuslar.is_empty():
		_kus_adim(delta, pm)
	if not _yemci.is_empty():
		_yemci_adim(delta, pm)
	if TURIST_ON:
		_turist_adim(delta, pm)
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 2.5
	if _mey_bolge != String(Game.region):
		_meydan_listesi()
	var h: float = Game.hour()
	var gunduz: bool = h >= 6.5 and h < 19.5 and not _yagmur() and not _icerde()
	var secilen: Array = []
	if gunduz:
		var en: float = YAKIN_M
		for m in _meydanlar:
			var L: float = Vector2(m[1]).distance_to(pm)
			if L < en:
				en = L
				secilen = m
	var yemci_var: bool = h >= 8.0 and h < 18.0 and int(Game.flags.get("guvercin_yemci_uyari", -1)) != Game.day
	var anah: String = "" if secilen.is_empty() else "%s|%d|%s" % [String(secilen[0]), Game.day, str(yemci_var)]
	if anah == _anah:
		return
	# saat bitince oyuncu sürünün içindeyse hemen silme (birden yok olmasın)
	if anah == "" and not _kuslar.is_empty() and pm.distance_to(_merkez) < 25.0 and not _icerde():
		return
	_anah = anah
	_temizle()
	if not secilen.is_empty():
		_kur(Vector2(secilen[1]), yemci_var, String(secilen[0]))


func _temizle() -> void:
	_kuslar.clear()
	_yemci = {}
	_yem_t = 0.0
	_turist = {}
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null


# Meydanın ortası: venue noktasına en yakın PLAZA karosu (10 karo içinde), yoksa en yakın yaya zemini.
func _merkez_bul(v: Vector2) -> Vector2:
	var tx0: int = int(floor(v.x / 6.0))
	var ty0: int = int(floor(v.y / 6.0))
	var en_p: float = 1e9
	var en_y: float = 1e9
	var bp: Vector2 = Vector2(-1.0, -1.0)
	var by: Vector2 = Vector2(-1.0, -1.0)
	for dy in range(-10, 11):
		for dx in range(-10, 11):
			var t: int = int(w.city.t_at(tx0 + dx, ty0 + dy))
			var d2: float = float(dx * dx + dy * dy)
			var c: Vector2 = Vector2(float(tx0 + dx) * 6.0 + 3.0, float(ty0 + dy) * 6.0 + 3.0)
			if t == T_PLAZA and d2 < en_p:
				# çevresinde de meydan olan karoyu tercih et (kenar değil orta)
				var kom: int = 0
				for k in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var kv: Vector2i = k
					if int(w.city.t_at(tx0 + dx + kv.x, ty0 + dy + kv.y)) == T_PLAZA:
						kom += 1
				var skor: float = d2 - float(kom) * 6.0
				if skor < en_p:
					en_p = skor
					bp = c
			elif _yurur(t) and d2 < en_y:
				en_y = d2
				by = c
	if bp.x >= 0.0:
		return bp
	return by


func _kur(v: Vector2, yemci_var: bool, ad: String) -> void:
	var m: Vector2 = _merkez_bul(v)
	if m.x < 0.0:
		return
	_merkez = m
	_yaricap = 7.0 if _tip(m) == T_PLAZA else 4.5
	_root = Node3D.new()
	_root.name = "MeydanGuvercin"
	add_child(_root)
	var hs: int = absi(hash(ad + str(Game.day)))
	var n: int = 28 + hs % 15
	for i in n:
		var ev: Vector2 = _yer_bul(_merkez, _yaricap)
		if ev.x < 0.0:
			continue
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = _guv_mesh
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 50.0
		var p: Vector3 = Vector3(ev.x, _y(ev), ev.y)
		mi.position = p
		mi.rotation.y = _rng.randf() * TAU
		_root.add_child(mi)
		_kuslar.append({"n": mi, "p": p, "sd": _rng.randf() * 10.0, "ucus": -1.0, "u_bas": Vector3.ZERO, "u_son": Vector3.ZERO,
			"u_sure": 8.0, "a0": 0.0, "R": 5.0, "hz": 1.0, "hy": 5.0, "sek_t": _rng.randf_range(2.0, 9.0), "hedef": p})
	if yemci_var:
		_yemci_kur()


func _yer_bul(c: Vector2, r: float) -> Vector2:
	for _i in range(10):
		var a: float = _rng.randf() * TAU
		var q: Vector2 = c + Vector2(cos(a), sin(a)) * sqrt(_rng.randf()) * r
		if _yurur(_tip(q)):
			return q
	return Vector2(-1.0, -1.0)


func _yemci_kur() -> void:
	# sürünün kenarında, merkezden 1.2 yarıçap uzakta yürünür bir nokta
	var yp: Vector2 = Vector2(-1.0, -1.0)
	for i in 12:
		var a: float = float(i) / 12.0 * TAU + 0.4
		var q: Vector2 = _merkez + Vector2(cos(a), sin(a)) * (_yaricap * 1.2 + 1.0)
		if _yurur(_tip(q)) and _yurur(_tip(q + (q - _merkez).normalized() * 1.2)):
			yp = q
			break
	if yp.x < 0.0:
		return
	var nd: Node3D = KR.yukle(String(YEMCI_AD[absi(hash(str(Game.day))) % YEMCI_AD.size()]))
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var ic: Vector2 = (_merkez - yp).normalized()
	var yaw: float = atan2(-ic.x, -ic.y)
	nd.position = Vector3(yp.x, _y(yp), yp.y)
	nd.rotation.y = yaw
	# masa: teyzenin önünde, merkeze doğru 0.6 m
	var mp: Vector2 = yp + ic * 0.62
	var masa: Node3D = Node3D.new()
	_root.add_child(masa)
	masa.position = Vector3(mp.x, _y(mp), mp.y)
	masa.rotation.y = yaw
	_kutu(masa, Vector3(0.7, 0.03, 0.45), Vector3(0.0, 0.72, 0.0), Color(0.85, 0.82, 0.75))
	for sx in [-1.0, 1.0]:
		_kutu(masa, Vector3(0.025, 0.72, 0.025), Vector3(0.3 * sx, 0.36, 0.0), Color(0.3, 0.3, 0.32), Vector3(0.0, 0.0, 0.2 * sx))
	_kutu(masa, Vector3(0.6, 0.02, 0.38), Vector3(0.0, 0.745, 0.0), Color(0.7, 0.6, 0.35))       # tepsi
	for i in 8:
		var bx: float = -0.22 + float(i % 4) * 0.145
		var bz: float = -0.08 + floor(float(i) / 4.0) * 0.16
		_kutu(masa, Vector3(0.07, 0.08, 0.07), Vector3(bx, 0.795, bz), Color(0.95, 0.95, 0.93))
		_kutu(masa, Vector3(0.06, 0.01, 0.06), Vector3(bx, 0.84, bz), Color(0.82, 0.68, 0.35))      # buğday
	var lb: Label3D = Label3D.new()
	lb.font = FONT
	lb.font_size = 44
	lb.pixel_size = 0.004
	lb.text = "YEM %d ₺" % FIYAT
	lb.modulate = Color(0.15, 0.15, 0.2)
	lb.outline_size = 0
	lb.position = Vector3(0.0, 0.62, -0.235)
	lb.rotation.y = PI
	masa.add_child(lb)
	_kutu(masa, Vector3(0.36, 0.14, 0.01), Vector3(0.0, 0.62, -0.228), Color(1.0, 0.93, 0.55))
	_yemci = {"d": d, "p": yp, "sd": _rng.randf() * 10.0, "n": nd, "masa": masa}


func _kutu(ust: Node3D, boy: Vector3, poz: Vector3, c: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = boy
	mi.mesh = bm
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.8
	mi.material_override = m
	mi.position = poz
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 50.0
	ust.add_child(mi)
	return mi


# ---------- güvercinler ----------
func _kaldir(k: Dictionary, gecik: float) -> void:
	if float(k["ucus"]) >= 0.0 or float(k["ucus"]) < -1.5:
		return
	var p: Vector3 = k["p"]
	k["ucus"] = 0.0
	k["gecik"] = gecik
	k["u_bas"] = p
	var son: Vector2 = _yer_bul(_merkez, _yaricap)
	if son.x < 0.0:
		son = Vector2(p.x, p.z)
	k["u_son"] = Vector3(son.x, _y(son), son.y)
	k["u_sure"] = _rng.randf_range(7.0, 11.5)
	var rel: Vector2 = Vector2(p.x, p.z) - _merkez
	k["a0"] = atan2(rel.y, rel.x)
	k["R"] = _rng.randf_range(_yaricap * 0.6, _yaricap * 1.05)
	k["hz"] = _rng.randf_range(0.8, 1.3) * (1.0 if _rng.randf() < 0.85 else -1.0)
	k["hy"] = _rng.randf_range(3.8, 6.2)


func _kus_adim(delta: float, pm: Vector2) -> void:
	var surucu: bool = bool(w.main.car.driving)
	var besle: bool = _yem_t > 0.0 and _yem_p.distance_to(_merkez) < _yaricap + 16.0
	var korku_r: float = 0.55 if besle else 1.6
	var kalkan: Array = []
	for k in _kuslar:
		var n: MeshInstance3D = k["n"]
		if not is_instance_valid(n):
			continue
		var u: float = float(k["ucus"])
		var sd: float = float(k["sd"])
		if u < 0.0:
			var p: Vector3 = k["p"]
			var p2: Vector2 = Vector2(p.x, p.z)
			if not surucu and p2.distance_to(pm) < korku_r:
				kalkan.append(k)
				continue
			# sekerek yer değiştirme / yeme koşma
			var hedef: Vector3 = k["hedef"]
			var hd: Vector2 = Vector2(hedef.x, hedef.z)
			var yol: Vector2 = hd - p2
			if besle:
				var yh: Vector2 = Vector2(k.get("yh", Vector2.ZERO))
				if yh == Vector2.ZERO or yh.distance_to(_yem_p) > 2.0:
					var a: float = _rng.randf() * TAU
					yh = _yem_p + Vector2(cos(a), sin(a)) * _rng.randf_range(0.6, 1.5)
					k["yh"] = yh
				hd = yh
				yol = hd - p2
				if yol.length() > 18.0:
					yol = Vector2.ZERO
			if yol.length() > 0.08:
				var hiz: float = 1.3 if besle else 0.5
				var adim: Vector2 = yol.normalized() * minf(yol.length(), hiz * delta)
				p2 += adim
				if _yurur(_tip(p2)) or besle:
					p = Vector3(p2.x, _y(p2), p2.y)
					k["p"] = p
					n.rotation.y = atan2(-yol.x, -yol.y)
				else:
					k["hedef"] = p
				var sek: float = absf(sin(_an * 9.0 + sd)) * 0.05
				n.position = p + Vector3(0.0, sek, 0.0)
				n.rotation.x = 0.0
			else:
				var gag: float = pow(maxf(0.0, sin(_an * 3.1 + sd)), 6.0)
				n.position = p
				n.rotation.x = -0.7 * gag
				k["sek_t"] = float(k["sek_t"]) - delta
				if float(k["sek_t"]) <= 0.0 and not besle:
					k["sek_t"] = _rng.randf_range(4.0, 12.0)
					var q: Vector2 = p2 + Vector2(_rng.randf_range(-1.2, 1.2), _rng.randf_range(-1.2, 1.2))
					if _yurur(_tip(q)) and q.distance_to(_merkez) < _yaricap * 1.15:
						k["hedef"] = Vector3(q.x, _y(q), q.y)
			continue
		# uçuş
		var gk: float = float(k.get("gecik", 0.0))
		if gk > 0.0:
			k["gecik"] = gk - delta
			continue
		u += delta
		k["ucus"] = u
		var sure: float = float(k["u_sure"])
		var R: float = float(k["R"])
		var a1: float = float(k["a0"]) + float(k["hz"]) * u
		var hy: float = float(k["hy"]) + sin(u * 1.3 + sd) * 0.4
		var cpos: Vector3 = Vector3(_merkez.x + cos(a1) * R, TR3.at(_merkez.x, _merkez.y) + hy, _merkez.y + sin(a1) * R)
		var pos: Vector3 = cpos
		if u < 1.6:
			var kk: float = smoothstep(0.0, 1.6, u)
			pos = Vector3(k["u_bas"]).lerp(cpos, kk)
			pos.y += sin(kk * PI) * 0.5
		elif u > sure - 1.6:
			var ks: float = smoothstep(sure - 1.6, sure, u)
			pos = cpos.lerp(Vector3(k["u_son"]), ks)
		var onceki: Vector3 = n.position
		n.position = pos
		var hz: Vector3 = pos - onceki
		if Vector2(hz.x, hz.z).length() > 0.0001:
			n.rotation.y = atan2(-hz.x, -hz.z)
		n.rotation.x = 0.25
		n.scale = Vector3(1.0 + 0.55 * absf(sin(_an * 26.0 + sd)), 1.0, 1.0)
		if u >= sure:
			k["ucus"] = -1.0
			k["p"] = k["u_son"]
			k["hedef"] = k["u_son"]
			n.position = k["p"]
			n.scale = Vector3.ONE
			n.rotation.x = 0.0
	# zincirleme kalkış: ürken kuşun 2.6 m çevresindekiler de, küçük gecikmeyle
	if kalkan.is_empty():
		return
	for k0 in kalkan:
		_kaldir(k0, 0.0)
	var dalga: Array = kalkan.duplicate()
	var toplam: int = kalkan.size()
	var tur: int = 0
	while not dalga.is_empty() and tur < 4:
		tur += 1
		var yeni: Array = []
		for k1 in dalga:
			var p1: Vector3 = (k1 as Dictionary)["p"]
			for k2 in _kuslar:
				if float(k2["ucus"]) >= 0.0:
					continue
				var p3: Vector3 = k2["p"]
				if Vector2(p3.x - p1.x, p3.z - p1.z).length() < 2.6:
					_kaldir(k2, 0.12 * float(tur) + _rng.randf() * 0.15)
					yeni.append(k2)
		dalga = yeni
		toplam += yeni.size()
	# v307 sürünün ortasından geçince büyük kalkış → omuza "hediye" (günde en çok bir kez)
	if PISLIK_ON and toplam >= 8 and not surucu and int(Game.flags.get("guvercin_pislik", -1)) != Game.day \
			and _rng.randf() < PISLIK_OLASI:
		var ul = w.get("uniforma_leke")
		if ul != null and not bool(ul.lekeli()):
			Game.flags["guvercin_pislik"] = Game.day
			ul.lekele("guvercin", String(PISLIK_MSG[_rng.randi() % PISLIK_MSG.size()]))


# ---------- yemci ----------
func _yemci_adim(delta: float, pm: Vector2) -> void:
	var d: Dictionary = _yemci["d"]
	KR.poz(d, "sat", _an, float(_yemci["sd"]))
	_ses_t -= delta
	if _ses_t <= 0.0:
		_ses_t = _rng.randf_range(18.0, 34.0)
		var yp: Vector2 = _yemci["p"]
		if yp.distance_to(pm) < 22.0:
			_balon(String(SESLEN[_rng.randi() % SESLEN.size()]), Vector3(yp.x, _y(yp) + 2.0, yp.y))


func _balon(s: String, p: Vector3) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 40
		_soz.pixel_size = 0.0045
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		add_child(_soz)
	_soz.modulate = Color(1.0, 0.95, 0.85)
	_soz.text = s
	_soz.position = p
	_soz_t = 3.0
	_soz.visible = true


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or _yemci.is_empty() or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var yp: Vector2 = _yemci["p"]
	return yp.distance_to(w.main.player.position / PX) < 2.4


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Yemci teyze", "prompt_sub": "E: yem al (%d ₺) · sohbet · izinsiz satış" % FIYAT, "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var ops: Array = []
	ops.append({"t": "Bir kap yem al (%d ₺)" % FIYAT, "cb": _yem_al})
	ops.append({"t": "Sohbet et", "cb": func() -> void: Game.toast.emit(String(SOHBET[_rng.randi() % SOHBET.size()]))})
	ops.append({"t": "\"Meydanda izinsiz satış var teyze.\"", "cb": _uyar})
	ops.append({"t": "Kolay gelsin", "cb": func() -> void: pass})
	w.main.menu.open("Yemci teyze tepsiyi düzeltti: \"Buyur evladım, yem mi lazım? Güvercinler seni bekliyor.\"", ops)
	return true


func _yem_al() -> void:
	if int(Game.money) < FIYAT:
		Game.toast.emit("Yemci teyze: \"Paran yok mu? Al bir avuç, benden olsun. Zabıtaya da yem lazım.\"")
	else:
		Game.apply_fx({"para": -FIYAT})
		Game.toast.emit(String(YEM_AL[_rng.randi() % YEM_AL.size()]))
	_yem_t = 25.0
	_yem_p = w.main.player.position / PX
	_yem_kim = "oyuncu"
	for k in _kuslar:
		(k as Dictionary).erase("yh")
	Game.stat("guvercin_yem")


func _uyar() -> void:
	Game.flags["guvercin_yemci_uyari"] = Game.day
	Game.apply_fx({"amir": 1, "vicdan": -1})
	Game.advance_minutes(2)
	Game.toast.emit(UYARI)
	# teyze tezgâhı toplar: yalnız onun düğümleri kalkar, sürü yerinde kalır
	if not _yemci.is_empty():
		for nm in ["n", "masa"]:
			var nd = _yemci.get(nm)
			if nd != null and is_instance_valid(nd):
				(nd as Node3D).queue_free()
	_yemci = {}
	_anah = _anah.replace("|true", "|false")


# ---------- v304 yem alan turist ----------
func _turist_adim(delta: float, pm: Vector2) -> void:
	if _turist.is_empty():
		if _yemci.is_empty() or _root == null or _kuslar.is_empty():
			return
		_turist_bekle -= delta
		if _turist_bekle > 0.0:
			return
		_turist_bekle = _rng.randf_range(40.0, 80.0)
		if pm.distance_to(_merkez) > 35.0 or bool(w.main.car.driving):
			return
		_turist_kur(pm)
		return
	var nd: Node3D = _turist["n"]
	if not is_instance_valid(nd):
		_turist = {}
		return
	var d: Dictionary = _turist["d"]
	var p: Vector2 = _turist["p"]
	var hal: String = String(_turist["hal"])
	var kip: String = "yuru"
	if hal == "al" or hal == "besle":
		_turist["t"] = float(_turist["t"]) - delta
		kip = "sat" if hal == "besle" else "konus"
		if hal == "besle":
			if _yem_t <= 0.0 or _yem_kim == "turist":
				_yem_t = 0.4
				_yem_p = p + (_merkez - p).normalized() * 0.5
				_yem_kim = "turist"
			var kt: float = float(_turist["t"])
			var kl: Array = _turist["kuslar"]
			for i in kl.size():
				var km: MeshInstance3D = kl[i]
				var gor: bool = kt < 9.0 - float(i) * 1.5 and kt > 1.5
				km.visible = gor
				if gor:
					km.scale = Vector3(1.0 + 0.4 * absf(sin(_an * (20.0 + float(i) * 3.0))), 1.0, 1.0)
			_turist["ses_t"] = float(_turist["ses_t"]) - delta
			if float(_turist["ses_t"]) <= 0.0:
				_turist["ses_t"] = _rng.randf_range(2.5, 4.0)
				if pm.distance_to(p) < 25.0:
					_balon(String(TURIST_SES[_rng.randi() % TURIST_SES.size()]), Vector3(p.x, _y(p) + 2.1, p.y))
		if float(_turist["t"]) <= 0.0:
			if hal == "al":
				_turist["hal"] = "git"
				var a: float = _rng.randf() * TAU
				var fp: Vector2 = _merkez + Vector2(cos(a), sin(a)) * _rng.randf_range(0.5, 2.0)
				_turist["hedef"] = fp if _yurur(_tip(fp)) else _merkez
			else:
				_turist["hal"] = "kac"
				for km2 in _turist["kuslar"]:
					(km2 as Node3D).visible = false
				_turist["hedef"] = _turist["bas"]           # geldiği yürünür noktaya döner, orada kaybolur
				if _yem_kim == "turist":
					_yem_t = 0.0
				# kalkan turist sürünün bir kısmını da kaldırır
				for k in _kuslar:
					var kp: Vector3 = (k as Dictionary)["p"]
					if Vector2(kp.x, kp.z).distance_to(p) < 2.2:
						_kaldir(k, _rng.randf() * 0.3)
	else:
		var hd: Vector2 = _turist["hedef"]
		var dv: Vector2 = hd - p
		var hiz: float = 1.6 if hal == "kac" else 1.1
		if dv.length() < 0.15:
			match hal:
				"gel":
					_turist["hal"] = "al"
					_turist["t"] = 3.0
					var yp: Vector2 = _yemci.get("p", p) if not _yemci.is_empty() else p
					var bak: Vector2 = yp - p
					nd.rotation.y = atan2(-bak.x, -bak.y)
					if pm.distance_to(p) < 20.0:
						_balon(String(TURIST_AL[_rng.randi() % TURIST_AL.size()]), Vector3(p.x, _y(p) + 2.1, p.y))
				"git":
					_turist["hal"] = "besle"
					_turist["t"] = 11.0
					_turist["ses_t"] = 2.0
				"kac":
					nd.queue_free()
					_turist = {}
					return
		else:
			p += dv.normalized() * minf(dv.length(), hiz * delta)
			_turist["p"] = p
			nd.rotation.y = lerp_angle(nd.rotation.y, atan2(-dv.x, -dv.y), clampf(delta * 7.0, 0.0, 1.0))
	nd.position = Vector3(p.x, _y(p), p.y)
	KR.poz(d, kip, _an, 0.9)


func _turist_kur(pm: Vector2) -> void:
	if _yemci.is_empty():
		return
	var yp: Vector2 = _yemci["p"]
	var ic: Vector2 = (_merkez - yp).normalized()
	# yemcinin önü (masanın merkez tarafı, 1.2 m)
	var on: Vector2 = yp + ic * 1.25 + ic.orthogonal() * 0.3
	# başlangıç: oyuncunun öbür yanında, meydanın kenarında yürünür bir yer
	var bas: Vector2 = Vector2(-1.0, -1.0)
	for i in 10:
		var a: float = _rng.randf() * TAU
		var q: Vector2 = _merkez + Vector2(cos(a), sin(a)) * (_yaricap * 2.2 + 4.0)
		if _yurur(_tip(q)) and q.distance_to(pm) > 12.0:
			bas = q
			break
	if bas.x < 0.0:
		return
	var nd: Node3D = KR.yukle(String(TURIST_AD[_rng.randi() % TURIST_AD.size()]))
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	# kollarına/omzuna konacak üç güvercin (modelin çocuğu; ileri −Z)
	var kl: Array = []
	for o in [Vector3(0.22, 1.45, -0.02), Vector3(-0.3, 1.18, -0.38), Vector3(0.05, 1.12, -0.52)]:
		var km: MeshInstance3D = MeshInstance3D.new()
		km.mesh = _guv_mesh
		km.material_override = _mat
		km.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		km.position = o
		km.rotation.y = _rng.randf() * TAU
		km.visible = false
		nd.add_child(km)
		kl.append(km)
	nd.position = Vector3(bas.x, _y(bas), bas.y)
	_turist = {"d": d, "n": nd, "p": bas, "hal": "gel", "hedef": on, "t": 0.0, "kuslar": kl, "ses_t": 2.0, "bas": bas}

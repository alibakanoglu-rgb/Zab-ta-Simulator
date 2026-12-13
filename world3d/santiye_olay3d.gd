extends Node3D
# v217 D-İNŞAAT b: Şantiye olayları (santiye3d.gd şantiyelerinin üstüne açık dünya olayları).
#  * Erken gürültü: hafta içi/Cumartesi 07.00-08.00 arası yakındaki (≤45 m) bir şantiyede usta erken başlar: iskelede
#    matkap/çekiç ("VIIIZZZ!", "TAK TAK TAK!"), yan binanın ikinci kat balkonunda sabahlıklı komşu teyze bağırır
#    ("Saat yedi! Çocuk uyuyor!"). Şantiye önünde E: gürültü tutanağı (Amir +1), ustayı sekize kadar çaya gönder
#    (Vicdan +1) ya da teyzeyi sakinleştir. Saat sekizde kendiliğinden biter ("Artık yasal gürültü!").
#  * Beton mikseri: mesaide 10.00-15.00 arası günde bir kez, yakındaki bir şantiyenin önüne mikser kamyonu yanaşır,
#    yolun bir şeridini (dar sokakta tamamını) kapatır; tambur döner, oluk şantiyeye uzanır, geri vites "Bip bip bip".
#    3 dakika kalır. Yanında E: yol kapatma izni sor, tutanak (Amir +1), trafiği yönlendir (Vicdan +1).
#  * Düşen sıva: mesaide iskelenin dibinden geçerken (günde şantiye başına %25 şansla) yukarıdan sıva parçası düşer,
#    "Dikkaaat!", yere çarpınca toz bulutu. İsabet ederse Enerji −5 ve 60 sn içinde E ile "İş güvenliği tutanağı:
#    koruyucu file eksik" (Amir +1).
#  * Mesai dışında (ve Pazar) en yakın iki şantiyenin kum yığınının tepesinde kıvrılıp uyuyan kedi.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const T_ROAD: int = 5
const T_BUILD: int = 3
const WALK_Y: float = 0.15
const USTA_SES: Array = ["VIIIIZZZ!", "TAK TAK TAK TAK!", "DRRRRRT!", "Usta, matkabı ver!"]
const TEYZE_SES: Array = ["Saat yedi! YEDİ! Çocuk uyuyor!", "Sekizden önce yasak, biliyorsunuz değil mi?!",
	"Üç aydır her sabah! Üç ay!", "Ben şikâyet edeceğim! Kime edeceğim, onu da bilmiyorum!", "Kocam gece vardiyasından geldi, uyuyamıyor!"]
const MIKSER_SES: Array = ["Bip... bip... bip...", "Abi beş dakika, beton donar!", "Geri gel, geri gel, dur! Tamam!", "DIIIIT! (arkadaki taksi)"]

var w = null
var sn = null                                # santiye3d.gd
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _t: float = 2.0
var _an: float = 0.0
var _mat_cache: Dictionary = {}
var _soz: Label3D = null
var _soz_t: float = 0.0
var _erken: Dictionary = {}                  # {k, usta(d), teyze(d), dugum[], ses_t, cozuldu}
var _mikser: Dictionary = {}                 # {k, kok, tambur, kalan, ses_t, p}
var _siva: Dictionary = {}                   # {n, v, y_hedef, p, toz, toz_t}
var _siva_isabet: Dictionary = {}            # {k, son} — E ile tutanak penceresi
var _kediler: Array = []                     # Node3D
var _kedi_t: float = 0.0


func setup(wd, santiye) -> void:
	w = wd
	sn = santiye
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _site_bul(k: String) -> Dictionary:
	if sn == null:
		return {}
	for s in sn._siteler:
		if String((s as Dictionary)["k"]) == k:
			return s
	return {}


func _yakin_site(pm: Vector2, r: float) -> Dictionary:
	var en: Dictionary = {}
	var bd: float = r
	if sn == null:
		return en
	for s in sn._siteler:
		var d: float = pm.distance_to(Vector2((s as Dictionary)["p"]))
		if d < bd:
			bd = d
			en = s
	return en


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null or sn == null or Game.paused:
		return
	_an += delta
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	var ic: bool = _icerde()
	_erken_adim(delta, ic)
	_mikser_adim(delta, ic)
	_siva_adim(delta)
	_kedi_t -= delta
	if _kedi_t <= 0.0:
		_kedi_t = 10.0
		_kedi_kur()
	for kd in _kediler:
		if is_instance_valid(kd):
			(kd as Node3D).visible = not ic
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if ic or bool(w.main.car.driving):
		return
	var pm: Vector2 = w.main.player.position / PX
	var h: float = Game.hour()
	var gun: int = Game.weekday()
	# erken gürültü
	if _erken.is_empty() and gun != 6 and h >= 7.0 and h < 7.92 and int(Game.flags.get("santiye_erken", -1)) != Game.day:
		var s: Dictionary = _yakin_site(pm, 45.0)
		if not s.is_empty() and pm.distance_to(Vector2(s["p"])) > 8.0:
			Game.flags["santiye_erken"] = Game.day
			_erken_kur(s)
	# beton mikseri
	if _mikser.is_empty() and sn._mesai() and h >= 10.0 and h < 15.0 and int(Game.flags.get("santiye_mikser", -1)) != Game.day:
		var s2: Dictionary = _yakin_site(pm, 70.0)
		if not s2.is_empty() and pm.distance_to(Vector2(s2["p"])) > 25.0 and bool(s2["tasar"]):
			Game.flags["santiye_mikser"] = Game.day
			_mikser_kur(s2)
	# düşen sıva
	if _siva.is_empty() and sn._mesai():
		var s3: Dictionary = _yakin_site(pm, 3.0)
		if not s3.is_empty():
			var fk: String = "siva_" + String(s3["k"])
			if int(Game.flags.get(fk, -1)) != Game.day:
				Game.flags[fk] = Game.day
				if _rng.randf() < 0.25:
					_siva_kur(s3, pm)


# ---------- yardımcılar ----------
func _mat(c: Color, em: float = 0.0) -> StandardMaterial3D:
	var key: String = c.to_html() + str(em)
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	if em > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = em
	_mat_cache[key] = m
	return m


func _kutu(ust: Node3D, boy: Vector3, poz: Vector3, c: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = boy
	mi.mesh = bm
	mi.material_override = _mat(c)
	mi.position = poz
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 90.0
	ust.add_child(mi)
	return mi


func _model(ad: String, ust: Node3D) -> Dictionary:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return {}
	ust.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return {}
	return d


func _yon(nd: Node3D, yon: Vector2) -> void:
	nd.rotation.y = atan2(-yon.x, -yon.y)


func _balon(s: String, p: Vector3, c: Color) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 40
		_soz.pixel_size = 0.0045
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		add_child(_soz)
	_soz.modulate = c
	_soz.text = s
	_soz.position = p
	_soz_t = 2.8
	_soz.visible = true


func _sil(n) -> void:
	if n != null and is_instance_valid(n):
		(n as Node).queue_free()


# ---------- erken gürültü ----------
func _erken_kur(s: Dictionary) -> void:
	var c: Vector2 = s["c"]
	var n: Vector2 = s["n"]
	var al: Vector2 = s["al"]
	var y0: float = float(s["y0"])
	var kok: Node3D = Node3D.new()
	add_child(kok)
	var e: Dictionary = {"k": String(s["k"]), "kok": kok, "usta": {}, "teyze": {}, "ses_t": 1.0, "sira": 0, "cozuldu": false, "y0": y0}
	var u: Dictionary = _model("insaatci", kok)
	if not u.is_empty():
		var un: Node3D = u["n"]
		var q1: Vector2 = c + n * 2.55 + al * 0.6
		un.position = Vector3(q1.x, y0 + 2.05, q1.y)
		_yon(un, n)
		var matkap: MeshInstance3D = _kutu(un, Vector3(0.06, 0.08, 0.26), Vector3(0.24, 1.05, -0.32), Color(0.15, 0.45, 0.75))
		matkap.name = "matkap"
		e["usta"] = u
	# komşu balkonu: iskelenin yanındaki bina (önce +al, sonra −al), 2. kat
	var tar: float = 0.0
	for sd in [1.0, -1.0]:
		var q: Vector2 = c + n * 4.2 + al * 5.4 * float(sd)
		if int(w.city.t_at(int(floor(q.x / 6.0)), int(floor(q.y / 6.0)))) == T_BUILD:
			tar = float(sd)
			break
	var t: Dictionary = _model("teyze", kok)
	if not t.is_empty():
		var tn: Node3D = t["n"]
		if tar != 0.0:
			var b0: Vector2 = c + n * 2.45 + al * 5.4 * tar
			var by: float = y0 + 3.3
			var bal: Node3D = Node3D.new()
			kok.add_child(bal)
			bal.position = Vector3(b0.x, by, b0.y)
			_yon(bal, -n)
			_kutu(bal, Vector3(1.5, 0.12, 1.0), Vector3(0.0, -0.06, 0.05), Color(0.72, 0.7, 0.66))      # döşeme
			_kutu(bal, Vector3(1.5, 0.05, 0.05), Vector3(0.0, 0.95, -0.42), Color(0.18, 0.18, 0.2))     # korkuluk
			for kx in range(7):
				_kutu(bal, Vector3(0.025, 0.95, 0.025), Vector3(-0.7 + 0.233 * float(kx), 0.47, -0.42), Color(0.18, 0.18, 0.2))
			_kutu(bal, Vector3(0.9, 2.1, 0.06), Vector3(0.0, 1.05, 0.55), Color(0.35, 0.25, 0.18))       # balkon kapısı
			_kutu(bal, Vector3(0.22, 0.2, 0.22), Vector3(0.58, 0.1, -0.25), Color(0.65, 0.35, 0.2))       # saksı
			_kutu(bal, Vector3(0.3, 0.25, 0.3), Vector3(0.58, 0.32, -0.25), Color(0.25, 0.55, 0.25))
			tn.position = Vector3(b0.x, by, b0.y) + Vector3(n.x, 0.0, n.y) * 0.05
		else:
			var b1: Vector2 = c + n * 1.4 + al * 4.6
			tn.position = Vector3(b1.x, TR3.at(b1.x, b1.y) + WALK_Y, b1.y)
		_yon(tn, -n + al * 0.4 * (-tar if tar != 0.0 else -1.0))
		e["teyze"] = t
	_erken = e


func _erken_adim(delta: float, ic: bool) -> void:
	if _erken.is_empty():
		return
	var kok: Node3D = _erken["kok"]
	if not is_instance_valid(kok):
		_erken = {}
		return
	kok.visible = not ic
	var h: float = Game.hour()
	var s: Dictionary = _site_bul(String(_erken["k"]))
	var pm: Vector2 = w.main.player.position / PX
	if s.is_empty() or h >= 8.0 or h < 6.5 or pm.distance_to(Vector2(s["p"])) > 110.0:
		if not s.is_empty() and h >= 8.0 and pm.distance_to(Vector2(s["p"])) < 40.0 and not bool(_erken["cozuldu"]):
			Game.toast.emit("Saat sekiz oldu. Balkondaki teyze: \"Tamam, artık yasal gürültü. Ama ben yine şikâyetçiyim!\" İçeri girdi, kapıyı çarptı.")
		_sil(kok)
		_erken = {}
		return
	var cozuldu: bool = bool(_erken["cozuldu"])
	var u: Dictionary = _erken["usta"]
	var t: Dictionary = _erken["teyze"]
	if not u.is_empty():
		KR.poz(u, "dur" if cozuldu else "izgara", _an, 1.3)
		var mk: Node3D = (u["n"] as Node3D).get_node_or_null("matkap") as Node3D
		if mk != null:
			mk.visible = not cozuldu
			mk.position.x = 0.24 + (sin(_an * 60.0) * 0.006 if not cozuldu else 0.0)
	if not t.is_empty():
		KR.poz(t, "konus" if not cozuldu else "dur", _an, 4.1)
	if cozuldu:
		return
	_erken["ses_t"] = float(_erken["ses_t"]) - delta
	if float(_erken["ses_t"]) > 0.0 or pm.distance_to(Vector2(s["p"])) > 45.0:
		return
	_erken["ses_t"] = _rng.randf_range(3.5, 6.0)
	_erken["sira"] = int(_erken["sira"]) + 1
	if int(_erken["sira"]) % 2 == 1 and not u.is_empty():
		var un: Node3D = u["n"]
		_balon(String(USTA_SES[_rng.randi() % USTA_SES.size()]), un.global_position + Vector3(0.0, 2.1, 0.0), Color(1.0, 0.85, 0.5))
	elif not t.is_empty():
		var tn: Node3D = t["n"]
		var cumle: String = String(TEYZE_SES[_rng.randi() % TEYZE_SES.size()])
		if pm.distance_to(Vector2(s["p"])) < 14.0 and _rng.randf() < 0.4:
			cumle = "Zabıtayı arıyorum! ...Aa, zabıta buradaymış! Memur bey, BAKSANIZA!"
		_balon(cumle, tn.global_position + Vector3(0.0, 2.0, 0.0), Color(1.0, 0.7, 0.75))


func _erken_cozum(secim: int) -> void:
	if _erken.is_empty():
		return
	_erken["cozuldu"] = true
	Game.stat("denetim")
	match secim:
		0:
			Game.advance_minutes(7)
			Game.stat("ceza")
			Game.amir += 1
			Game.stats_changed.emit()
			Game.toast.emit("Tutanak: yönetmelikteki saatler dışında gürültülü inşaat çalışması. Usta matkabı bıraktı: \"Şef 'erken başla' dedi abi.\" Şef telefonu açmadı. Balkondan alkış geldi. (Amir +1)")
		1:
			Game.advance_minutes(4)
			Game.vicdan += 1
			Game.stats_changed.emit()
			Game.toast.emit("\"Usta, sekize kadar çay molası.\" Usta hiç itiraz etmedi, iskeleden indi, çimento torbasına oturdu. Teyze: \"Allah razı olsun evladım, sana da bir çay yollayayım mı?\" (Vicdan +1)")
		_:
			Game.advance_minutes(5)
			Game.toast.emit("Teyzeyi dinledin: üç aydır her sabah, kocası gece vardiyası, torun sınav haftasında. \"Sen dinledin ya, yeter.\" Usta da matkabı bıraktı, utandı galiba.")


# ---------- beton mikseri ----------
func _mikser_kur(s: Dictionary) -> void:
	var c: Vector2 = s["c"]
	var n: Vector2 = s["n"]
	var al: Vector2 = s["al"]
	var tt: int = int(s["tt"])
	var off: float = 1.0 if tt == T_ROAD else 1.3
	var q: Vector2 = c - n * off + al * 0.6
	var y: float = TR3.at(q.x, q.y) + (0.01 if tt == T_ROAD else WALK_Y)
	var kok: Node3D = Node3D.new()
	add_child(kok)
	kok.position = Vector3(q.x, y, q.y)
	_yon(kok, al)                               # ön (−Z) cephe boyunca
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kab: Color = Color(0.92, 0.9, 0.86)
	VM.box(st, Vector3(0.0, 0.75, 0.0), Vector3(2.4, 0.35, 7.6), Color(0.15, 0.15, 0.16))            # şasi
	VM.box(st, Vector3(0.0, 1.75, -2.95), Vector3(2.4, 1.8, 1.6), kab)                                 # kabin
	VM.box(st, Vector3(0.0, 2.05, -3.76), Vector3(2.2, 0.85, 0.04), Color(0.25, 0.35, 0.42))         # ön cam
	for sx in [-1.0, 1.0]:
		VM.box(st, Vector3(1.205 * float(sx), 2.05, -3.0), Vector3(0.02, 0.7, 1.1), Color(0.25, 0.35, 0.42))   # yan cam
		VM.box(st, Vector3(1.3 * float(sx), 2.0, -3.6), Vector3(0.08, 0.3, 0.12), Color(0.1, 0.1, 0.1))          # ayna
	VM.box(st, Vector3(0.0, 0.95, -3.77), Vector3(2.3, 0.3, 0.06), Color(0.3, 0.3, 0.32))            # tampon
	VM.box(st, Vector3(0.0, 2.7, -2.95), Vector3(2.4, 0.08, 1.6), Color(0.95, 0.55, 0.1))            # kabin üstü bant
	VM.box(st, Vector3(0.0, 1.4, 3.35), Vector3(0.9, 1.1, 0.6), Color(0.55, 0.56, 0.58))             # arka besleme hunisi
	VM.box(st, Vector3(0.0, 1.0, 4.0), Vector3(0.5, 0.12, 1.4), Color(0.5, 0.5, 0.52))               # oluk
	for z in [-2.9, 1.3, 2.6]:
		for sx2 in [-1.0, 1.0]:
			VM.box(st, Vector3(1.08 * float(sx2), 0.5, float(z)), Vector3(0.36, 1.0, 1.0), Color(0.06, 0.06, 0.06))
			VM.box(st, Vector3(1.27 * float(sx2), 0.5, float(z)), Vector3(0.02, 0.5, 0.5), Color(0.7, 0.7, 0.72))
	var gv: MeshInstance3D = MeshInstance3D.new()
	gv.mesh = st.commit()
	var vm: StandardMaterial3D = StandardMaterial3D.new()
	vm.vertex_color_use_as_albedo = true
	vm.roughness = 0.7
	gv.material_override = vm
	gv.visibility_range_end = 160.0
	kok.add_child(gv)
	# tambur: eğik silindir (arkaya doğru yükselir), şeritli
	var tam: Node3D = Node3D.new()
	kok.add_child(tam)
	tam.position = Vector3(0.0, 2.25, 1.0)
	tam.rotation.x = PI * 0.5 - 0.22                # dar ağız arkada ve yukarıda
	var tm: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.75
	cm.bottom_radius = 1.15
	cm.height = 4.0
	cm.radial_segments = 14
	tm.mesh = cm
	tm.material_override = _mat(Color(0.95, 0.55, 0.12))
	tam.add_child(tm)
	for k in range(3):
		var sr: MeshInstance3D = _kutu(tam, Vector3(0.12, 4.02, 0.06), Vector3(0.0, 0.0, 0.0), Color(0.95, 0.95, 0.92))
		sr.rotation.y = TAU * float(k) / 3.0
		sr.position = Vector3(sin(TAU * float(k) / 3.0) * 0.95, 0.0, cos(TAU * float(k) / 3.0) * 0.95)
	var yz: Label3D = Label3D.new()
	yz.font = FONT
	yz.font_size = 64
	yz.pixel_size = 0.006
	yz.text = "ÖZ-BETON"
	yz.modulate = Color(0.15, 0.2, 0.45)
	yz.outline_size = 0
	yz.position = Vector3(-1.23, 1.75, -2.9)
	yz.rotation.y = -PI * 0.5
	yz.visibility_range_end = 60.0
	kok.add_child(yz)
	var yz2: Label3D = yz.duplicate() as Label3D
	yz2.position = Vector3(1.23, 1.75, -2.9)
	yz2.rotation.y = PI * 0.5
	kok.add_child(yz2)
	var capsul: Array = [[(q - al * 3.4) * PX, (q + al * 3.4) * PX, 1.3 * PX]]
	Game.set_solids("santiye_mikser", capsul)
	if tt == T_ROAD:
		_engel("santiye_mikser", [q - al * 3.4, q, q + al * 3.4])    # v265: şeridi kapatır, trafik arkada bekler
	_mikser = {"k": String(s["k"]), "kok": kok, "tambur": tam, "kalan": 180.0, "ses_t": 2.0, "p": q, "cozuldu": false}


func _mikser_kaldir() -> void:
	if not _mikser.is_empty():
		_sil(_mikser["kok"])
	_mikser = {}
	Game.set_solids("santiye_mikser", [])
	_engel("santiye_mikser", [])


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


func _mikser_adim(delta: float, ic: bool) -> void:
	if _mikser.is_empty():
		return
	var kok = _mikser["kok"]
	if kok == null or not is_instance_valid(kok):
		_mikser_kaldir()
		return
	(kok as Node3D).visible = not ic
	var tam: Node3D = _mikser["tambur"]
	if is_instance_valid(tam):
		tam.rotate_object_local(Vector3.UP, delta * 1.6)
	_mikser["kalan"] = float(_mikser["kalan"]) - delta
	var pm: Vector2 = w.main.player.position / PX
	var q: Vector2 = _mikser["p"]
	if float(_mikser["kalan"]) <= 0.0 or _site_bul(String(_mikser["k"])).is_empty() or pm.distance_to(q) > 120.0:
		if pm.distance_to(q) < 40.0 and float(_mikser["kalan"]) <= 0.0:
			Game.toast.emit("Beton mikseri tamburunu çevire çevire uzaklaştı. Arkasında yolda gri bir iz, şantiyede yeni dökülmüş bir balkon.")
		_mikser_kaldir()
		return
	_mikser["ses_t"] = float(_mikser["ses_t"]) - delta
	if float(_mikser["ses_t"]) <= 0.0:
		_mikser["ses_t"] = _rng.randf_range(6.0, 11.0)
		if pm.distance_to(q) < 35.0 and _soz_t <= 0.0:
			_balon(String(MIKSER_SES[_rng.randi() % MIKSER_SES.size()]), Vector3(q.x, (kok as Node3D).position.y + 3.6, q.y), Color(1.0, 0.9, 0.6))


func _mikser_cozum(secim: int) -> void:
	if _mikser.is_empty():
		return
	_mikser["cozuldu"] = true
	match secim:
		0:
			Game.advance_minutes(3)
			Game.toast.emit("Şoför camdan sarktı: \"Yol kapatma izni mi? Abi ben betonu getiriyorum, izni şef alır. Şef de... şef nerede?\" Şef telefonda. İzin yok.")
			_mikser["cozuldu"] = false
		1:
			Game.stat("denetim")
			Game.stat("ceza")
			Game.advance_minutes(8)
			Game.amir += 1
			Game.stats_changed.emit()
			Game.toast.emit("Tutanak: izinsiz yol kapatma ve trafik güvenliğini tehlikeye atma. Şef koşarak geldi, imzaladı, mikser on dakikada boşaltıp gitti. (Amir +1)")
			_mikser["kalan"] = minf(float(_mikser["kalan"]), 12.0)
		_:
			Game.stat("denetim")
			Game.advance_minutes(10)
			Game.vicdan += 1
			Game.stats_changed.emit()
			Game.toast.emit("Düdüğü çıkarıp trafiği tek şeritten akıttın. Bir taksici \"Zabıta trafik de mi yönetiyor artık?\" dedi ama geçti. Beton döküldü, yol açıldı. (Vicdan +1)")
			_mikser["kalan"] = minf(float(_mikser["kalan"]), 10.0)


# ---------- düşen sıva ----------
func _siva_kur(s: Dictionary, pm: Vector2) -> void:
	var n: Vector2 = s["n"]
	var y0: float = float(s["y0"])
	var hedef: Vector2 = pm + n * 0.25
	var parca: MeshInstance3D = _kutu(self, Vector3(0.28, 0.06, 0.22), Vector3(hedef.x, y0 + 7.5, hedef.y), Color(0.82, 0.8, 0.74))
	_siva = {"n": parca, "v": 0.0, "y": TR3.at(hedef.x, hedef.y) + 0.18, "p": hedef, "k": String(s["k"]), "toz": null, "toz_t": 0.0, "dustu": false}
	_balon("Dikkaaat! Aşağıdakiler!", Vector3(hedef.x, y0 + 5.0, hedef.y), Color(1.0, 0.6, 0.5))


func _siva_adim(delta: float) -> void:
	if _siva.is_empty():
		return
	var parca = _siva["n"]
	if not bool(_siva["dustu"]):
		if parca == null or not is_instance_valid(parca):
			_siva = {}
			return
		var pn: MeshInstance3D = parca as MeshInstance3D
		var v: float = float(_siva["v"]) + 9.8 * delta
		_siva["v"] = v
		pn.position.y -= v * delta
		pn.rotation += Vector3(4.0, 2.5, 3.0) * delta
		if pn.position.y <= float(_siva["y"]):
			_siva["dustu"] = true
			pn.position.y = float(_siva["y"]) - 0.12
			pn.rotation = Vector3(0.0, pn.rotation.y, 0.0)
			pn.scale = Vector3(1.4, 0.6, 1.3)
			var toz0: MeshInstance3D = MeshInstance3D.new()
			var sm: SphereMesh = SphereMesh.new()
			sm.radius = 0.5
			sm.height = 0.6
			sm.radial_segments = 10
			sm.rings = 5
			toz0.mesh = sm
			var tm: StandardMaterial3D = StandardMaterial3D.new()
			tm.albedo_color = Color(0.85, 0.82, 0.74, 0.55)
			tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			toz0.material_override = tm
			toz0.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(toz0)
			var hp: Vector2 = _siva["p"]
			toz0.position = Vector3(hp.x, float(_siva["y"]) + 0.1, hp.y)
			_siva["toz"] = toz0
			_siva["toz_t"] = 1.4
			var pm: Vector2 = w.main.player.position / PX
			if pm.distance_to(hp) < 0.8 and not bool(w.main.car.driving):
				Game.energy = maxi(0, Game.energy - 5)
				Game.stats_changed.emit()
				_siva_isabet = {"k": String(_siva["k"]), "son": 60.0}
				Game.toast.emit("Omzuna avuç kadar sıva parçası düştü! Üniforma bembeyaz, omuz sızlıyor. (Enerji −5) — Şantiyenin koruyucu filesi eksik: E ile iş güvenliği tutanağı.")
			else:
				_balon("Pardon abi! Kazara! Kimseye bir şey olmadı, değil mi?", Vector3(hp.x, float(_siva["y"]) + 4.5, hp.y), Color(1.0, 0.85, 0.5))
		return
	var toz = _siva["toz"]
	_siva["toz_t"] = float(_siva["toz_t"]) - delta
	var k: float = 1.0 - float(_siva["toz_t"]) / 1.4
	if toz != null and is_instance_valid(toz):
		var tn: MeshInstance3D = toz as MeshInstance3D
		tn.scale = Vector3.ONE * (0.4 + 2.2 * k)
		tn.position.y += delta * 0.4
		var tmm: StandardMaterial3D = tn.material_override as StandardMaterial3D
		tmm.albedo_color.a = 0.55 * (1.0 - k)
	if float(_siva["toz_t"]) <= 0.0:
		_sil(toz)
		# parça 40 sn yerde kalır
		if float(_siva["toz_t"]) < -40.0:
			_sil(_siva["n"])
			_siva = {}


func _siva_cozum() -> void:
	_siva_isabet = {}
	Game.stat("denetim")
	Game.stat("ceza")
	Game.advance_minutes(9)
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit("Tutanak: cephe çalışmasında koruyucu file ve yaya korunağı eksik, yaya yaralanma tehlikesi. Şef: \"File geldi müdürüm, kamyonda!\" Hangi kamyonda, o bilinmiyor. (Amir +1)")


# ---------- kum yığınında uyuyan kedi ----------
func _kedi_kur() -> void:
	for kd in _kediler:
		_sil(kd)
	_kediler.clear()
	if sn == null or sn._mesai() or _icerde() or w.main == null:
		return
	var pm: Vector2 = w.main.player.position / PX
	var sirali: Array = []
	for s in sn._siteler:
		var sd: Dictionary = s
		if not bool(sd["tasar"]):
			continue
		var dd: float = pm.distance_to(Vector2(sd["p"]))
		if dd < 60.0:
			sirali.append([dd, sd])
	sirali.sort_custom(func(x, y): return float(x[0]) < float(y[0]))
	for i in range(mini(2, sirali.size())):
		var s2: Dictionary = sirali[i][1]
		var hh: int = int(float(s2["h"]) * 1000.0)
		if hh % 3 == 0:
			continue                            # her kum yığınında kedi yok
		var c: Vector2 = s2["c"]
		var n: Vector2 = s2["n"]
		var al: Vector2 = s2["al"]
		var kum: Vector2 = c + n * 1.55 + al * 2.2
		var y: float = TR3.at(kum.x, kum.y) + (0.01 if int(s2["tt"]) == T_ROAD else WALK_Y) + 0.7
		var kd2: Node3D = Node3D.new()
		add_child(kd2)
		kd2.position = Vector3(kum.x, y, kum.y)
		kd2.rotation.y = float(hh % 628) * 0.01
		var renk: Color = [Color(0.85, 0.55, 0.25), Color(0.2, 0.2, 0.2), Color(0.6, 0.58, 0.55), Color(0.95, 0.93, 0.88)][hh % 4]
		var g: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.2
		sm.height = 0.22
		sm.radial_segments = 10
		sm.rings = 5
		g.mesh = sm
		g.material_override = _mat(renk)
		g.scale = Vector3(1.0, 0.9, 1.25)
		g.position = Vector3(0.0, 0.08, 0.0)
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.visibility_range_end = 50.0
		kd2.add_child(g)
		var bs: MeshInstance3D = MeshInstance3D.new()
		var sb: SphereMesh = SphereMesh.new()
		sb.radius = 0.09
		sb.height = 0.17
		sb.radial_segments = 8
		sb.rings = 4
		bs.mesh = sb
		bs.material_override = _mat(renk)
		bs.position = Vector3(0.12, 0.12, -0.2)
		bs.visibility_range_end = 50.0
		kd2.add_child(bs)
		for sx in [-1.0, 1.0]:
			_kutu(kd2, Vector3(0.04, 0.06, 0.03), Vector3(0.12 + 0.045 * float(sx), 0.21, -0.2), renk.darkened(0.2))
		_kutu(kd2, Vector3(0.05, 0.04, 0.32), Vector3(-0.15, 0.03, 0.05), renk)       # kuyruk sarılı
		_kediler.append(kd2)


# ---------- etkileşim (santiye3d'nin önünde sorulur) ----------
func _yakin_tur() -> String:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return ""
	var pm: Vector2 = w.main.player.position / PX
	if not _siva_isabet.is_empty():
		var s: Dictionary = _site_bul(String(_siva_isabet["k"]))
		if not s.is_empty() and pm.distance_to(Vector2(s["p"])) < 6.0:
			return "siva"
	if not _erken.is_empty() and not bool(_erken["cozuldu"]):
		var s2: Dictionary = _site_bul(String(_erken["k"]))
		if not s2.is_empty() and pm.distance_to(Vector2(s2["p"])) < 6.0:
			return "erken"
	if not _mikser.is_empty() and not bool(_mikser["cozuldu"]):
		if pm.distance_to(Vector2(_mikser["p"])) < 5.0:
			return "mikser"
	return ""


func _physics_process(delta: float) -> void:
	if not _siva_isabet.is_empty():
		_siva_isabet["son"] = float(_siva_isabet["son"]) - delta
		if float(_siva_isabet["son"]) <= 0.0:
			_siva_isabet = {}


func hud_prompt() -> Dictionary:
	match _yakin_tur():
		"siva":
			return {"prompt": "Şantiye: düşen sıva", "prompt_sub": "E: iş güvenliği tutanağı (file eksik)", "prompt_key": "E"}
		"erken":
			return {"prompt": "Şantiye: sabah yedide gürültü", "prompt_sub": "E: gürültü tutanağı · ustayı çaya gönder · teyzeyi dinle", "prompt_key": "E"}
		"mikser":
			return {"prompt": "Beton mikseri yolu kapatmış", "prompt_sub": "E: izin sor · tutanak · trafiği yönlendir", "prompt_key": "E"}
	return {}


func key_e() -> bool:
	match _yakin_tur():
		"siva":
			_siva_cozum()
			return true
		"erken":
			w.main.menu.open("Saat sekiz olmadan iskelede matkap, balkonda öfkeli komşu. Yönetmelik hafta içi 08.00'den önce gürültülü çalışmaya izin vermiyor.", [
				{"t": "Tutanak: saat dışı gürültülü çalışma", "cb": _erken_cozum.bind(0)},
				{"t": "\"Usta, sekize kadar çay molası.\"", "cb": _erken_cozum.bind(1)},
				{"t": "Teyzeyi dinle, sakinleştir", "cb": _erken_cozum.bind(2)}])
			return true
		"mikser":
			w.main.menu.open("ÖZ-BETON mikseri şantiyenin önünde yolu kapatmış, tambur dönüyor, arkada araçlar korna çalıyor.", [
				{"t": "Yol kapatma iznini sor", "cb": _mikser_cozum.bind(0)},
				{"t": "Tutanak: izinsiz yol kapatma", "cb": _mikser_cozum.bind(1)},
				{"t": "Trafiği tek şeritten yönlendir", "cb": _mikser_cozum.bind(2)}])
			return true
	return false

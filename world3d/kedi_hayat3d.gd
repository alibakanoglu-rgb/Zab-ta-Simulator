extends Node3D
# v189 D7 Kediler paketi (İstanbul'un gerçek muhtarları):
# - Gezen kediler: oyuncunun ~55 m çevresindeki kedi köşelerinden (street_furniture3d → furniture_life.animals)
#   en fazla 6'sında bir kedi yuvası çevresinde dolaşır, oturur, yalanır; yanından geçince bazen peşine takılır.
#   E → sev (furniture_life.try_pet ile aynı ödül: enerji/vicdan) ve sevilen kedi 25 sn oyuncunun peşinden gelir.
# - Kedi besleyen teyze (Saadet Hanım): sabah 07.00-09.30 ve akşam 17.30-19.30 arasında yakındaki kedi köşelerini
#   sırayla dolaşır, her köşede eğilip mama döker; peşinde 3 kedi kuyruk olur. E → yardım et / sohbet / yönetmelik.
# - Park etmiş arabaların bir kısmının kaputunda uyuyan kedi (street_furniture3d._car, aynı ENABLED'a bakar).
# KAPATMA: ENABLED = false → gezen kedi, teyze ve kaput kedisi hiç kurulmaz (eski oturan/yatan kediler kalır).

const ENABLED: bool = true
const PX: float = 8.0
const VM = preload("res://world3d/vehicle_mesh.gd")
const KR = preload("res://world3d/karakter3d.gd")
const TR = preload("res://world3d/terrain3d.gd")
const FLIFE = preload("res://world/furniture_life.gd")
const WALK_Y: float = 0.15
const KEDI_MAX: int = 6
const KEDI_R_M: float = 55.0
const GEZ_R_M: float = 2.6
const TEYZE_AD: String = "yaya_teyze_2"
const RENK: Array = [
	[Color(0.85, 0.52, 0.22), Color(0.95, 0.85, 0.7)],     # sarman
	[Color(0.45, 0.45, 0.47), Color(0.85, 0.85, 0.85)],    # tekir gri
	[Color(0.95, 0.94, 0.9), Color(0.12, 0.1, 0.1)],       # beyaz-siyah
	[Color(0.1, 0.09, 0.09), Color(0.95, 0.95, 0.92)],     # smokin
	[Color(0.55, 0.4, 0.28), Color(0.2, 0.16, 0.12)],      # kahve tekir
	[Color(0.9, 0.75, 0.55), Color(0.98, 0.96, 0.92)],     # krem
]
const SEV_TAKIP: Array = [
	"Kedi seni sahiplendi: peşinden geliyor. Devriye artık iki kişilik.",
	"Sevdiğin kedi kuyruğunu dik tutup arkandan yürüyor. Mahalleli \"Zabıtanın kedisi\" diyecek.",
	"Kedi bacaklarına sürtünerek eşlik ediyor. Yürümek zorlaştı ama moral yükseldi.",
]
const TEYZE_SOHBET: Array = [
	"\"Bu sarman var ya, üç sokağın en akıllısı. Bakkal Cemal'in kasasının yanında uyur, kimse ses etmez.\"",
	"\"Kızım üniversiteyi bitirdi, iş arıyor. Belediyede bir şey yok mu evladım? Kedilere bakmayı çok iyi bilir.\"",
	"\"Karşı apartmanın yöneticisi kedi evlerini kaldırtacakmış. Kaldırsın bakalım, mahalle ayağa kalkar.\"",
	"\"Eskiden bu sokakta yirmi kedi vardı. Şimdi on iki. Ben saydım, deftere yazıyorum.\"",
	"\"Mamayı Doyurgan'dan alıyorum, indirimdeyken. Kediler marka bilir, ucuzunu koklamıyorlar.\"",
	"\"Gece bozacı geçti mi bunlar hep birlikte miyavlar. Koro gibi. Sen hiç dinledin mi?\"",
	"\"Şu siyah olan var ya, Paşa. Veterinere götürdüm, aşısı tam. Sen de bir sev bakalım.\"",
]
const TEYZE_YARDIM: Array = [
	"Mama poşetini sen taşıdın, Saadet Hanım kapları doldurdu. Cebine iki naneli şeker sıkıştırdı: \"Mesai uzun, ye bunları.\" (+3 enerji, Vicdan +1)",
	"Su kaplarını çeşmeden doldurdun. Kediler önce sana, sonra suya baktı. Saadet Hanım: \"Allah razı olsun evladım.\" (+3 enerji, Vicdan +1)",
]

var w                                        # world3d.gd
var _mat: StandardMaterial3D
var _mesh_yuru: Array = []                   # renk başına yürüyen kedi mesh
var _mesh_otur: Array = []                   # renk başına oturan kedi mesh
var _kediler: Array = []                     # {n, p(m), h(m: yuva), hedef, bekle, ri, takip, yuva_px}
var _takipci: Array = []                     # teyzenin peşindeki 3 kedi (aynı sözlük yapısı)
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _tick: float = 0.0
var _t: float = 0.0
var _teyze: Dictionary = {}                  # {d (karakter), p, rota[], i, bekle, bitti, omur}
var _teyze_bekleme: float = 30.0
var _teyze_bozuk: bool = false


func setup(w3d) -> void:
	w = w3d
	if not ENABLED:
		return
	_rng.seed = 41
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.9
	for r in RENK:
		var ra: Array = r
		_mesh_yuru.append(_kedi_mesh(ra[0], ra[1], false))
		_mesh_otur.append(_kedi_mesh(ra[0], ra[1], true))


# Kedi: gövde, yan çizgi, baş, kulaklar, burun, 4 bacak, kuyruk. Oturan: arka kısım alçak, gövde dik, kuyruk yerde dolanır.
func _kedi_mesh(c1: Color, c2: Color, otur: bool) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if otur:
		VM.box(st, Vector3(0, 0.1, 0.06), Vector3(0.17, 0.2, 0.2), c1)        # kalça
		VM.box(st, Vector3(0, 0.22, -0.03), Vector3(0.15, 0.24, 0.14), c1)    # dik gövde
		VM.box(st, Vector3(0, 0.24, -0.1), Vector3(0.1, 0.16, 0.02), c2)      # göğüs akı
		VM.box(st, Vector3(0, 0.37, -0.07), Vector3(0.15, 0.13, 0.13), c1)    # baş
		VM.box(st, Vector3(-0.045, 0.455, -0.07), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0.045, 0.455, -0.07), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0, 0.35, -0.135), Vector3(0.07, 0.05, 0.02), c2)
		VM.box(st, Vector3(-0.04, 0.05, -0.1), Vector3(0.04, 0.1, 0.04), c1)  # ön patiler
		VM.box(st, Vector3(0.04, 0.05, -0.1), Vector3(0.04, 0.1, 0.04), c1)
		VM.box(st, Vector3(0.1, 0.02, 0.0), Vector3(0.035, 0.035, 0.24), c2)  # kuyruk yerde
	else:
		VM.box(st, Vector3(0, 0.2, 0.0), Vector3(0.17, 0.15, 0.4), c1)
		VM.box(st, Vector3(0, 0.21, 0.05), Vector3(0.175, 0.08, 0.16), c2)
		VM.box(st, Vector3(0, 0.3, -0.24), Vector3(0.15, 0.13, 0.13), c1)
		VM.box(st, Vector3(-0.045, 0.385, -0.25), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0.045, 0.385, -0.25), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0, 0.28, -0.305), Vector3(0.07, 0.05, 0.02), c2)
		for o in [Vector2(-0.06, -0.14), Vector2(0.06, -0.14), Vector2(-0.06, 0.14), Vector2(0.06, 0.14)]:
			var ov: Vector2 = o
			VM.box(st, Vector3(ov.x, 0.065, ov.y), Vector3(0.04, 0.13, 0.04), c1)
		VM.box(st, Vector3(0, 0.33, 0.27), Vector3(0.035, 0.035, 0.18), c2)
		VM.box(st, Vector3(0, 0.43, 0.34), Vector3(0.035, 0.18, 0.035), c2)  # dik kuyruk
	return st.commit()


# --- yardımcılar ---
func _yurunur(pm: Vector2) -> bool:
	var k: int = Game.tile_type(pm * PX)
	return k == 1 or k == 2 or k == 5 or k == 7 or k == 8


func _zemin(pm: Vector2) -> float:
	var k: int = Game.tile_type(pm * PX)
	return TR.at(pm.x, pm.y) + (0.0 if k == 5 else WALK_Y)


# a→b arası düz çizgi bina/su içinden geçmiyor mu (2 m adım)?
func _hat_acik(a: Vector2, b: Vector2) -> bool:
	var n: int = maxi(1, int(a.distance_to(b) / 2.0))
	for i in range(n + 1):
		if not _yurunur(a.lerp(b, float(i) / float(n))):
			return false
	return true


func _yeni_kedi(ri: int) -> Dictionary:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _mesh_otur[ri]
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return {"n": mi, "p": Vector2.ZERO, "h": Vector2.ZERO, "hedef": Vector2.ZERO, "bekle": 0.0, "ri": ri,
		"takip": 0.0, "yuva_px": Vector2.ZERO, "otur": true}


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null or Game.paused:
		return
	_t += delta
	var gizle: bool = _icerde()
	visible = not gizle
	if gizle:
		return
	var me: Vector2 = w.main.player.position / PX
	_tick -= delta
	if _tick <= 0.0:
		_tick = 1.5
		_ata(me)
		_teyze_karar(me)
	for k in _kediler:
		_kedi_adim(k, delta, me, Vector2.ZERO)
	_teyze_adim(delta, me)


# Yakındaki kedi köşelerine gezen kedi ata, uzaklaşanı bırak.
func _ata(me: Vector2) -> void:
	var yuvalar: Array = []
	for e in FLIFE.animals:
		var ea: Array = e
		if bool(ea[1]):
			continue
		var pp: Vector2 = ea[0]
		var d: float = (pp / PX).distance_to(me)
		if d < KEDI_R_M:
			yuvalar.append([d, pp])
	yuvalar.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var istenen: Dictionary = {}
	for i in range(mini(KEDI_MAX, yuvalar.size())):
		istenen[yuvalar[i][1]] = true
	# bırak
	for k in _kediler:
		var kd: Dictionary = k
		if float(kd["takip"]) > 0.0:
			continue
		if not istenen.has(kd["yuva_px"]):
			kd["yuva_px"] = Vector2(-1.0, -1.0)
			(kd["n"] as Node3D).visible = false
	var dolu: Dictionary = {}
	for k in _kediler:
		dolu[k["yuva_px"]] = true
	for key in istenen.keys():
		if dolu.has(key):
			continue
		var bos: Dictionary = {}
		for k in _kediler:
			if (k["yuva_px"] as Vector2).x < 0.0 and float(k["takip"]) <= 0.0:
				bos = k
				break
		if bos.is_empty():
			if _kediler.size() >= KEDI_MAX + 2:
				continue
			bos = _yeni_kedi(_kediler.size() % RENK.size())
			_kediler.append(bos)
		var yp: Vector2 = key
		var h: Vector2 = yp / PX
		bos["yuva_px"] = yp
		bos["h"] = h
		bos["p"] = h + Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0))
		if not _yurunur(bos["p"]):
			bos["p"] = h
		bos["hedef"] = bos["p"]
		bos["bekle"] = _rng.randf_range(0.0, 6.0)
		(bos["n"] as Node3D).visible = true


# Kedi adımı: bekle (oturur) → yuva çevresinde yeni hedef → yürü. takip > 0 ise oyuncuyu (ya da 'lider'i) izler.
func _kedi_adim(k: Dictionary, delta: float, me: Vector2, lider: Vector2) -> void:
	var n: MeshInstance3D = k["n"]
	if not n.visible:
		return
	var p: Vector2 = k["p"]
	var ri: int = int(k["ri"])
	var hiz: float = 0.55
	var hedef: Vector2 = k["hedef"]
	if lider != Vector2.ZERO:
		hedef = lider
		hiz = 1.05
		if p.distance_to(lider) < 0.5:
			hedef = p
	elif float(k["takip"]) > 0.0:
		k["takip"] = float(k["takip"]) - delta
		hiz = 1.4
		hedef = me + (p - me).normalized() * 0.9 if p.distance_to(me) > 0.01 else p
		if p.distance_to(me) < 1.1:
			hedef = p
		if float(k["takip"]) <= 0.0:
			# takip bitti: bulunduğu yer yeni yuvası olur, orada oturup dolaşır
			k["h"] = p
			k["hedef"] = p
			k["bekle"] = _rng.randf_range(4.0, 9.0)
	else:
		var bk: float = float(k["bekle"])
		if bk > 0.0:
			k["bekle"] = bk - delta
			hedef = p
		elif p.distance_to(hedef) < 0.08:
			k["bekle"] = _rng.randf_range(3.0, 12.0)
			var h: Vector2 = k["h"]
			# yanından geçen oyuncuya bazen sokulur
			if _rng.randf() < 0.25 and me.distance_to(p) < 4.0 and me.distance_to(h) < GEZ_R_M + 2.0:
				k["hedef"] = me + Vector2(_rng.randf_range(-0.5, 0.5), _rng.randf_range(-0.5, 0.5))
			else:
				for _i in range(6):
					var q: Vector2 = h + Vector2(_rng.randf_range(-GEZ_R_M, GEZ_R_M), _rng.randf_range(-GEZ_R_M, GEZ_R_M))
					if _yurunur(q) and _hat_acik(p, q):
						k["hedef"] = q
						break
			hedef = p
	var dv: Vector2 = hedef - p
	var yuruyor: bool = dv.length() > 0.05
	if yuruyor:
		var stp: float = minf(dv.length(), hiz * delta)
		var np: Vector2 = p + dv.normalized() * stp
		if _yurunur(np):
			p = np
		else:
			k["hedef"] = p
		k["p"] = p
		n.rotation.y = atan2(-dv.x, -dv.y)
	var otur: bool = not yuruyor
	if otur != bool(k["otur"]):
		k["otur"] = otur
		n.mesh = _mesh_otur[ri] if otur else _mesh_yuru[ri]
	var bob: float = absf(sin(_t * 11.0 + float(ri))) * 0.012 if yuruyor else 0.0
	n.position = Vector3(p.x, _zemin(p) + bob, p.y)


# --- E ve HUD (main._interact / HUD) ---
func _yakin_kedi(me: Vector2) -> Dictionary:
	var best: float = 1.6
	var hit: Dictionary = {}
	for k in _kediler + _takipci:
		var kd: Dictionary = k
		if not (kd["n"] as Node3D).visible:
			continue
		var d: float = (kd["p"] as Vector2).distance_to(me)
		if d < best:
			best = d
			hit = kd
	return hit


func _teyze_yakin(me: Vector2) -> bool:
	return not _teyze.is_empty() and (_teyze["p"] as Vector2).distance_to(me) < 2.2


func hud_prompt() -> Dictionary:
	if not ENABLED or w == null or w.main == null or _icerde():
		return {}
	var me: Vector2 = w.main.player.position / PX
	if _teyze_yakin(me):
		return {"prompt": "Kedi teyzesi Saadet Hanım", "prompt_sub": "E: yardım et · sohbet", "prompt_key": "E"}
	if not _yakin_kedi(me).is_empty():
		return {"prompt": "Sokak kedisi", "prompt_sub": "E: sev", "prompt_key": "E"}
	return {}


# v305: oyuncu bugün boş bir mama kabı doldurduysa (mama_kabi3d) teyze sevinir, yarım paketini verir (+3 porsiyon).
func _mama_paylas() -> void:
	Game.flags["kedi_teyze_mama"] = Game.day
	Game.flags["mama_porsiyon"] = int(Game.flags.get("mama_porsiyon", 0)) + 3
	Game.apply_fx({"vicdan": 1})
	Game.toast.emit("Saadet Hanım'ın gözleri parladı: \"Sen miydin o? Ben de 'bu kabı kim doldurmuş' diyordum! Al evladım, şu yarım paket de sende dursun; benim dizler eskisi gibi değil.\" (Çantaya +3 porsiyon mama, Vicdan +1)")


func key_e() -> bool:
	if not ENABLED or w == null or w.main == null or _icerde():
		return false
	var me: Vector2 = w.main.player.position / PX
	if _teyze_yakin(me):
		var secenek: Array = [{"t": "Sohbet et", "cb": _sohbet}]
		if int(Game.flags.get("kedi_teyze_yardim", -1)) != Game.day:
			secenek.push_front({"t": "Mama poşetini taşı, yardım et", "cb": _yardim})
		if int(Game.flags.get("mama_vicdan_gun", -1)) == Game.day and int(Game.flags.get("kedi_teyze_mama", -1)) != Game.day:
			secenek.push_front({"t": "\"Ben de birkaç boş kabı doldurdum teyze.\"", "cb": _mama_paylas})   # v305 mama_kabi3d
		secenek.append({"t": "\"Kaldırıma mama dökmek yönetmeliğe aykırı teyzeciğim...\"", "cb": _yonetmelik})
		w.main.menu.open("Saadet Hanım (mahallenin kedi teyzesi) mama poşetiyle duruyor; peşinde kediler.", secenek)
		return true
	var k: Dictionary = _yakin_kedi(me)
	if k.is_empty():
		return false
	var yp: Vector2 = k["yuva_px"]
	# ödül ve replik furniture_life'tan (yuva noktası onun listesinde): bulamazsa kendi repliği
	var ok: bool = false
	if w.main.flife != null and yp.x >= 0.0:
		ok = bool(w.main.flife.try_pet(yp))
	if not ok:
		Sfx.play("miyav", -5.0, _rng.randf_range(0.92, 1.15))
		w.main._on_toast("Mırr... Kedi kafasını eline dayadı.")
	if _takipci.find(k) < 0 and _rng.randf() < 0.6:
		k["takip"] = 25.0
		Game.toast.emit(String(SEV_TAKIP[_rng.randi() % SEV_TAKIP.size()]))
	return true


func _sohbet() -> void:
	Game.advance_minutes(5)
	Game.toast.emit("Saadet Hanım: " + String(TEYZE_SOHBET[_rng.randi() % TEYZE_SOHBET.size()]))


func _yardim() -> void:
	Game.flags["kedi_teyze_yardim"] = Game.day
	Game.advance_minutes(10)
	Game.energy = mini(100, Game.energy + 3)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(TEYZE_YARDIM[_rng.randi() % TEYZE_YARDIM.size()]))


func _yonetmelik() -> void:
	Game.advance_minutes(3)
	if int(Game.flags.get("kedi_teyze_azar", -1)) != Game.day:
		Game.flags["kedi_teyze_azar"] = Game.day
		Game.vicdan -= 1
		Game.stats_changed.emit()
		Game.toast.emit("Saadet Hanım poşeti yere koydu: \"Yönetmelik mi? Bu kediler bu sokakta senin yönetmeliğinden önce vardı evladım!\" Arkadaki üç kedi de sana baktı. (Vicdan −1)")
	else:
		Game.toast.emit("Saadet Hanım seni duymazdan geldi. Kediler de.")


# --- kedi besleyen teyze rutini ---
func _teyze_saati() -> bool:
	var h: float = Game.hour()
	return (h >= 7.0 and h < 9.5) or (h >= 17.5 and h < 19.5)


func _teyze_karar(me: Vector2) -> void:
	if not _teyze.is_empty():
		var tp: Vector2 = _teyze["p"]
		_teyze["omur"] = float(_teyze["omur"]) - 1.5
		if (bool(_teyze["bitti"]) or float(_teyze["omur"]) <= 0.0) and tp.distance_to(me) > 30.0:
			_teyze_kaldir()
		elif tp.distance_to(me) > 120.0:
			_teyze_kaldir()
		return
	_teyze_bekleme -= 1.5
	if _teyze_bekleme > 0.0 or _teyze_bozuk or not _teyze_saati():
		return
	_teyze_bekleme = 150.0
	# rota: oyuncunun 15-70 m çevresindeki kedi köşeleri, yakın komşu sırasıyla, aralarında açık hat
	var aday: Array = []
	for e in FLIFE.animals:
		var ea: Array = e
		if bool(ea[1]):
			continue
		var pm: Vector2 = (ea[0] as Vector2) / PX
		var d: float = pm.distance_to(me)
		if d > 12.0 and d < 70.0:
			aday.append(pm)
	if aday.size() < 2:
		return
	aday.sort_custom(func(a, b): return (a as Vector2).distance_to(me) > (b as Vector2).distance_to(me))
	var bas: Vector2 = aday[0]
	var rota: Array = [bas]
	aday.remove_at(0)
	while rota.size() < 4 and not aday.is_empty():
		var son: Vector2 = rota[rota.size() - 1]
		var en: int = -1
		var ed: float = 45.0
		for i in aday.size():
			var q: Vector2 = aday[i]
			var dq: float = q.distance_to(son)
			if dq < ed and _hat_acik(son, q):
				ed = dq
				en = i
		if en < 0:
			break
		rota.append(aday[en])
		aday.remove_at(en)
	if rota.size() < 2:
		return
	var n: Node3D = KR.yukle(TEYZE_AD)
	if n == null:
		_teyze_bozuk = true
		return
	add_child(n)
	var d0: Dictionary = KR.hazirla(n)
	# mama poşeti (sol elde, basit kutu)
	var po: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.22, 0.3, 0.12)
	po.mesh = bm
	var pmat: StandardMaterial3D = StandardMaterial3D.new()
	pmat.albedo_color = Color(0.85, 0.35, 0.15)
	po.material_override = pmat
	po.position = Vector3(-0.3, 0.55, -0.05)
	n.add_child(po)
	_teyze = {"d": d0, "p": bas + Vector2(0.8, 0.8), "rota": rota, "i": 0, "bekle": 0.0, "bitti": false, "omur": 420.0}
	if not _yurunur(_teyze["p"]):
		_teyze["p"] = bas
	# peşindeki 3 kedi
	for i in range(3):
		var k: Dictionary = _yeni_kedi((i * 2 + 1) % RENK.size())
		k["p"] = (_teyze["p"] as Vector2) + Vector2(0.6 * float(i + 1), 0.4)
		if not _yurunur(k["p"]):
			k["p"] = _teyze["p"]
		k["hedef"] = k["p"]
		_takipci.append(k)


func _teyze_kaldir() -> void:
	if not _teyze.is_empty():
		(_teyze["d"]["n"] as Node3D).queue_free()
	_teyze = {}
	for k in _takipci:
		(k["n"] as Node3D).queue_free()
	_takipci = []


func _teyze_adim(delta: float, me: Vector2) -> void:
	if _teyze.is_empty():
		return
	var d: Dictionary = _teyze["d"]
	var n: Node3D = d["n"]
	var p: Vector2 = _teyze["p"]
	var rota: Array = _teyze["rota"]
	var i: int = int(_teyze["i"])
	var kip: String = "dur"
	var yon: Vector2 = Vector2.ZERO
	if float(_teyze["bekle"]) > 0.0:
		_teyze["bekle"] = float(_teyze["bekle"]) - delta
		kip = "sat"                                   # eğilip kaba mama döker (eli önde)
	elif i < rota.size() and not _teyze_yakin(me):
		var hd: Vector2 = rota[i]
		var dv: Vector2 = hd - p
		if dv.length() < 0.7:
			_teyze["i"] = i + 1
			_teyze["bekle"] = 9.0
			if w.get("mama_kabi") != null:
				w.mama_kabi.teyze_doldur(hd)          # v305 bu köşenin mama kabı da doldu (mama_kabi3d.gd)
			if i + 1 >= rota.size():
				_teyze["bitti"] = true
		else:
			yon = dv.normalized()
			p += yon * minf(dv.length(), 0.95 * delta)
			_teyze["p"] = p
			kip = "yuru"
			n.rotation.y = atan2(-dv.x, -dv.y)
	elif _teyze_yakin(me):
		var dm: Vector2 = me - p
		n.rotation.y = atan2(-dm.x, -dm.y)          # konuşurken oyuncuya döner
	n.position = Vector3(p.x, _zemin(p), p.y)
	KR.poz(d, kip, _t, 1.7)
	# kediler: yürürken arkasında sıra, dururken çevresinde halka
	for j in _takipci.size():
		var k: Dictionary = _takipci[j]
		var hedef: Vector2
		if kip == "yuru":
			hedef = p - yon * (0.8 + 0.55 * float(j)) + Vector2(yon.y, -yon.x) * (0.25 * float(j % 2 * 2 - 1))
		else:
			var a: float = float(j) * 2.1 + 0.4
			hedef = p + Vector2(cos(a), sin(a)) * 0.75
		if not _yurunur(hedef):
			hedef = p
		_kedi_adim(k, delta, me, hedef)

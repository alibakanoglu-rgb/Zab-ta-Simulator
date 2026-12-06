extends Node3D
# v260 D7c (kediler devamı): Kedi konteynerden çöp poşetini çekip dağıtıyor.
#  * 19.00-08.00 arası (çöp saati ve sonrası) oyuncunun 40 m çevresindeki çöp konteynerlerinin bir kısmında (gün başına
#    %35, en çok 2) kapağın üstünde oturan bir kedi. Oyuncu 26 m'ye girince sahne bir kez oynar: kedi poşetin başına eğilir,
#    yere atlar ("miyav"), siyah poşeti dişleriyle geri geri kaldırıma doğru sürükler, poşet yırtılır, etrafa çöp saçılır
#    (portakal kabuğu, köfte kâğıdı, tavuk kemiği, yoğurt kabı), kedi oturup ziyafete başlar.
#  * Konteynerin dibine çöp denetimi (world/cop_denetimi.gd) taşma yığını çizdiyse o konteyner atlanır.
#  * E (yanında): poşeti topla, konteynere at (3 dk, Vicdan +1; kedi kapağa döner, size küser), poşete bak — saatsiz
#    çöpün sahibi (kargo etiketi; günde bir Amir +1), kediyi sev.
# v266 D7c devamı: dağılan çöp sabaha kalıyor.
#  * Şafakta (06.00'dan) kedi çekilir, 2-4 martı dağınığa iner, gagalayıp birbirini kovalar; 4 m'ye girince çığlık atıp
#    havalanır, yarım dakika sonra geri gelir (MARTI_ON).
#  * 07.00-09.10 arası her dağınığa kendi saatinde turuncu yelekli çöpçü gelir: yürüyerek yanaşır, süpürür (toz kalkar),
#    çöpü yığıp poşete doldurur, gider; martılar onu görünce kaçar. E: yardım et (iş biter, Vicdan +1) · sohbet (SABAH_ON).
#  * Gece toplanmış (E ile) dağınıkta sabah ne martı ne çöpçü olur; 10.00'da sahne kapanır.
# KAPATMA: ENABLED = false. Yalnız sabah eki: MARTI_ON / SABAH_ON = false (eski gibi 08.00'de kaybolur).

const ENABLED: bool = true
const PX: float = 8.0
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FLIFE = preload("res://world/furniture_life.gd")
const R_M: float = 40.0
const TETIK_M: float = 26.0
const MAX_SAHNE: int = 2
const MARTI_ON: bool = true
const SABAH_ON: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const SABAH_SON: float = 10.0
const SUPUR_SURE: float = 0.2                   # oyun saati (12 dk ≈ 12 gerçek sn)
const MARTI_BAS: float = 6.0
# v295 D7c kalan "martının kemiği çatıya taşıması": dağınık başındaki martılardan biri her 20-35 sn'de bir tavuk kemiği kapıp
#  arkadaki binanın saçağına uçar (çatı kenarı city.top_at_px ile bulunur), orada kemiği gagalar; aşağıdakiler bağırır.
#  Yakındaysan kısa not. Bina bulunamazsa olmaz. KAPATMA: KEMIK_ON = false.
const KEMIK_ON: bool = true
const KEMIK_UCUS: float = 3.2
const COPCU_SOHBET: Array = [
	"Çöpçü abi süpürgeyi yasladı: \"Bu kedi her gece aynı konteyner. Ben ona Necati diyorum. Necati'nin ziyafeti, benim mesaim.\"",
	"\"Martı mı kedi mi diye sorarsan, martı. Kedi en azından poşeti bir yere toplar. Martı havadan dağıtıyor abi, havadan!\"",
	"\"Çöpü saatinde çıkarsalar kedi de bulamaz, ben de eğilmem. Siz bir yazın şunları, benim belim sizin olsun.\"",
	"\"Sabah altıdan beri yedinci dağınık. Bir de diyorlar ki belediye ne iş yapıyor. Gel bir gün benimle tur at.\"",
]
const YARDIM: String = "Faraşı sen tuttun, çöpçü abi süpürdü. Kabukları, kemiği, yırtık poşeti yeni poşete doldurdunuz. \"Zabıta faraş tutuyor, kim görse inanmaz\" dedi, telefonunu çıkardı. Fotoğraf belediye grubuna düştü. (Vicdan +1)"
const RENK: Array = [
	[Color(0.85, 0.52, 0.22), Color(0.95, 0.85, 0.7)],
	[Color(0.45, 0.45, 0.47), Color(0.85, 0.85, 0.85)],
	[Color(0.1, 0.09, 0.09), Color(0.95, 0.95, 0.92)],
	[Color(0.55, 0.4, 0.28), Color(0.2, 0.16, 0.12)],
]
const ETIKET: Array = [
	"Poşetin içinde yırtık bir kargo etiketi: \"Alıcı: Necdet K. — Lale Apt. D:6\". Necdet Bey çöpü saat 14.00'te çıkarmış, kedi 14.05'te bulmuş. Kapıcıya not bıraktın. (Amir +1)",
	"Poşetten bir fatura çıktı: \"Abone: Gülten Y., 3. kat\". Altında el yazısıyla market listesi: \"süt, yumurta, kedi maması (!)\". Kedinin bu poşeti neden seçtiği anlaşıldı. (Amir +1)",
	"İçinde boş bir pizza kutusu, üstünde adres: \"Doyurgan — 2. kat, zil bozuk\". Saatsiz çöp, adresli delil. Yöneticiye tutanak bıraktın. (Amir +1)",
]
const SEV: Array = [
	"Kedi ağzındaki köfte kâğıdını bırakmadan başını eline sürttü. Teşekkür mü, \"bu benim\" uyarısı mı, belli değil.",
	"Kedi seni kokladı, sonra poşeti kokladı, poşeti seçti. Kişisel algılama.",
	"Mırıl mırıl. Bir pati poşetin üstünde, öbürü senin ayakkabında. Mahallenin gerçek muhtarı hem çöpünü hem zabıtasını sahiplendi.",
]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _t: float = 0.0
var _sahne: Dictionary = {}                 # anahtar Vector2i → sahne sözlüğü
var _mat: StandardMaterial3D = null
var _cozuldu: Dictionary = {}               # anahtar → gün
var _etiket_gun: int = -1
var _oynadi: Dictionary = {}                # anahtar → gün (sahne o gece bir kez oynar; geri gelince dağılmış hâli görünür)


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_rng.seed = 7311


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


static func _hs(a: int, b: int, c: int) -> float:
	return float(hash(Vector3i(a, b, c)) % 1000) / 1000.0


func _saat_uygun() -> bool:
	var h: float = Game.hour()
	return h >= 19.0 or h < (SABAH_SON if (SABAH_ON or MARTI_ON) else 8.0)


# Akşam 19.00'dan ertesi sabaha kadar olan gece, akşamın günüyle anılır.
static func _gece_gunu() -> int:
	return Game.day if Game.hour() >= 19.0 else Game.day - 1


# Sabah saatleri (gece yarısından sonra, 19.00'dan önce); gece kısmında -1.
static func _sabah_saat() -> float:
	var h: float = Game.hour()
	return h if h < 19.0 else -1.0


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	for k in _sahne:
		_adim(_sahne[k], delta)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.5
	if not _saat_uygun() or _icerde():
		_hepsini_sil()
		return
	var me: Vector2 = w.main.player.position
	var gun: int = _gece_gunu()
	var sabah: bool = Game.hour() >= 8.0 and Game.hour() < 19.0
	var istek: Dictionary = {}
	for c in FLIFE.containers:
		var ca: Array = c
		var p: Vector2 = ca[0]
		if absf(p.x - me.x) > R_M * PX or absf(p.y - me.y) > R_M * PX:
			continue
		var k: Vector2i = Vector2i(int(p.x), int(p.y))
		if _hs(k.x, k.y, gun) > 0.35:
			continue
		if sabah and int(_oynadi.get(k, -99)) != gun:
			continue                          # 08.00'den sonra yalnız gece dağılmış olanlar (sabah eki)
		if w.main.copd != null and String(w.main.copd.kind_at(p)) != "":
			continue                          # taşma yığını zaten çizili
		istek[k] = ca
		if istek.size() >= MAX_SAHNE:
			break
	for k in _sahne.keys():
		if not istek.has(k):
			(_sahne[k]["kok"] as Node3D).queue_free()
			_sahne.erase(k)
	for k in istek:
		if not _sahne.has(k):
			_sahne[k] = _kur(k, istek[k], gun)
	# tetik: oyuncu yaklaşınca bir kez oynar
	for k in _sahne:
		var e: Dictionary = _sahne[k]
		if float(e["t"]) < 0.0 and not bool(e["cozuldu"]) and (e["p"] as Vector2).distance_to(me) < TETIK_M * PX:
			e["t"] = 0.0
			_oynadi[k] = gun


func _hepsini_sil() -> void:
	for k in _sahne:
		(_sahne[k]["kok"] as Node3D).queue_free()
	_sahne.clear()


func _lw(e: Dictionary, lx: float, ly: float, lz: float) -> Vector3:
	return (e["o"] as Vector3) + (e["ax"] as Vector3) * lx + Vector3.UP * ly + (e["az"] as Vector3) * lz


func _kur(k: Vector2i, ca: Array, gun: int) -> Dictionary:
	var p: Vector2 = ca[0]
	var out2: Vector2 = ca[1]
	var al2: Vector2 = ca[2]
	var ox: float = p.x / PX
	var oz: float = p.y / PX
	var o: Vector3 = Vector3(ox, TR3.at(ox, oz), oz)
	var e: Dictionary = {"p": p, "o": o, "ax": Vector3(al2.x, 0.0, al2.y).normalized(), "az": Vector3(out2.x, 0.0, out2.y).normalized(),
		"t": -1.0, "cozuldu": _cozuldu.get(k, -99) == gun, "sd": _hs(k.x, k.y, 3) * 10.0, "dagildi": false,
		"ts": 7.0 + _hs(k.x, k.y, 11) * 2.1, "urk": -1.0, "k": k}
	var kok: Node3D = Node3D.new()
	add_child(kok)
	e["kok"] = kok
	var rk: Array = RENK[int(_hs(k.x, k.y, 7) * RENK.size()) % RENK.size()]
	var yur: MeshInstance3D = MeshInstance3D.new()
	yur.mesh = _kedi_mesh(rk[0], rk[1], false)
	yur.material_override = _mat
	yur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kok.add_child(yur)
	var otur: MeshInstance3D = MeshInstance3D.new()
	otur.mesh = _kedi_mesh(rk[0], rk[1], true)
	otur.material_override = _mat
	otur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kok.add_child(otur)
	var pos: MeshInstance3D = MeshInstance3D.new()
	pos.mesh = _poset_mesh()
	pos.material_override = _mat
	kok.add_child(pos)
	var cop: MeshInstance3D = MeshInstance3D.new()
	cop.mesh = _cop_mesh(e, k)
	cop.material_override = _mat
	cop.visible = false
	kok.add_child(cop)
	e["yur"] = yur
	e["otur"] = otur
	e["pos"] = pos
	e["cop"] = cop
	var yig: MeshInstance3D = MeshInstance3D.new()
	yig.mesh = _yigin_mesh(e)
	yig.material_override = _mat
	yig.visible = false
	kok.add_child(yig)
	e["yig"] = yig
	if MARTI_ON:
		var ms: Array = []
		var n: int = 2 + int(_hs(k.x, k.y, 13) * 3.0)
		for i in n:
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.mesh = _marti_mesh()
			mi.material_override = _mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visible = false
			kok.add_child(mi)
			var a: float = float(i) / float(n) * TAU + _hs(k.x, k.y, 20 + i) * 1.2
			ms.append([mi, Vector2(1.95 + cos(a) * 0.75, -0.2 + sin(a) * 0.55), _hs(k.x, k.y, 30 + i) * 9.0, a + PI])
		e["martilar"] = ms
	if _oynadi.get(k, -99) == gun:
		e["t"] = 99.0
	_poz(e, float(e["t"]))
	return e


# --- sahne zaman çizelgesi (sn): 0-2.5 kapakta eğilir, 2.5-3.1 atlar, 3.1-7.5 geri geri sürükler, 7.5 yırtılır, sonra yer
func _adim(e: Dictionary, delta: float) -> void:
	if float(e["t"]) >= 0.0:
		var t0: float = float(e["t"])
		e["t"] = t0 + delta
		if t0 < 2.5 and float(e["t"]) >= 2.5 and (e["p"] as Vector2).distance_to(w.main.player.position) < 20.0 * PX:
			Sfx.play("miyav", -10.0, randf_range(0.95, 1.15))
	if float(e["urk"]) >= 0.0:
		e["urk"] = float(e["urk"]) + delta
		if float(e["urk"]) > 32.0:
			e["urk"] = -1.0                       # martılar geri iner
	_poz(e, float(e["t"]))
	_sabah(e, delta)


func _yuz(n: Node3D, f: Vector3) -> void:
	if f.length() < 0.001:
		return
	n.basis = Basis.looking_at(f.normalized(), Vector3.UP)


func _poz(e: Dictionary, t: float) -> void:
	var yur: MeshInstance3D = e["yur"]
	var otur: MeshInstance3D = e["otur"]
	var pos: MeshInstance3D = e["pos"]
	var cop: MeshInstance3D = e["cop"]
	var ax: Vector3 = e["ax"]
	var az: Vector3 = e["az"]
	var an: float = Time.get_ticks_msec() / 1000.0 + float(e["sd"])
	if bool(e["cozuldu"]):
		# toplandı: kedi kapağın üstünde küskün oturur, poşet ve çöp yok (şafakta çekip gider)
		yur.visible = false
		otur.visible = _sabah_saat() < MARTI_BAS
		pos.visible = false
		cop.visible = false
		otur.position = _lw(e, -0.3, 1.18, 0.05)
		_yuz(otur, -az)
		return
	if t < 0.0 or t < 2.5:
		# kapakta, poşetin üstüne eğilmiş (yürür model, başı aşağı salınır)
		yur.visible = true
		otur.visible = false
		yur.position = _lw(e, 0.25, 1.18 - (0.04 * absf(sin(an * 2.0)) if t >= 0.0 else 0.0), 0.0)
		_yuz(yur, ax)
		pos.visible = true
		pos.position = _lw(e, 0.85, 0.0, 0.05)
		pos.rotation = Vector3.ZERO
		cop.visible = false
		return
	if t < 3.1:
		# atlayış: kapaktan konteynerin yanına, poşetin öbür tarafına
		var u: float = (t - 2.5) / 0.6
		var a: Vector3 = _lw(e, 0.25, 1.18, 0.0)
		var b: Vector3 = _lw(e, 1.3, 0.0, 0.05)
		yur.position = a.lerp(b, u) + Vector3.UP * (sin(u * PI) * 0.35)
		_yuz(yur, ax)
		return
	if t < 7.5:
		# geri geri sürükler: kedi poşete bakar (-ax), ikisi +ax yönünde 1.1 m kaldırım kenarına
		var u2: float = smoothstep(3.1, 7.5, t)
		var cek: float = u2 * 1.1 + sin(t * 9.0) * 0.03
		yur.position = _lw(e, 1.3 + cek, 0.0, 0.05 - u2 * 0.25)
		_yuz(yur, -ax)
		pos.position = _lw(e, 0.85 + cek, 0.0, 0.05 - u2 * 0.25)
		pos.rotation = Vector3(0.0, sin(t * 7.0) * 0.25, sin(t * 11.0) * 0.12)
		return
	# yırtıldı: poşet yatık, çöp saçılmış, kedi oturup yiyor (başını sallar); şafakta çekilir
	yur.visible = false
	otur.visible = _sabah_saat() < MARTI_BAS or not (MARTI_ON or SABAH_ON)
	cop.visible = true
	e["dagildi"] = true
	otur.position = _lw(e, 2.25, 0.0, -0.3)
	_yuz(otur, -ax + az * (0.3 * sin(an * 0.7)))
	otur.position.y -= 0.03 * absf(sin(an * 3.0))
	pos.position = _lw(e, 1.95, -0.08, -0.2)
	pos.rotation = Vector3(0.0, 0.6, 1.2)


# --- v266 sabah: martılar + çöpçü ---
func _sabah(e: Dictionary, delta: float) -> void:
	var hs: float = _sabah_saat()
	var temiz: bool = bool(e["cozuldu"])
	var dagin: bool = bool(e["dagildi"]) and not temiz
	var ts: float = float(e["ts"])
	if temiz:
		(e["yig"] as MeshInstance3D).visible = false
	var sure_bitti: bool = SABAH_ON and hs >= ts + SUPUR_SURE
	if dagin and sure_bitti:
		# süpürüldü: kaldırımda iz yok
		(e["cop"] as MeshInstance3D).visible = false
		(e["pos"] as MeshInstance3D).visible = false
		(e["yig"] as MeshInstance3D).visible = false
		e["temiz"] = true
	# martılar
	if e.has("martilar"):
		var var_m: bool = MARTI_ON and dagin and not sure_bitti and hs >= MARTI_BAS and (not SABAH_ON or hs < ts)
		var me3: Vector2 = w.main.player.position / PX
		var mrk: Vector3 = _lw(e, 1.95, 0.0, -0.2)
		if var_m and float(e["urk"]) < 0.0 and Vector2(mrk.x, mrk.z).distance_to(me3) < 4.0:
			e["urk"] = 0.0
			Sfx.play("marti", -6.0, randf_range(0.9, 1.15))
		var an: float = Time.get_ticks_msec() / 1000.0
		var km: Dictionary = _kemik_adim(e, var_m, delta, me3)
		for m in e["martilar"]:
			var ma: Array = m
			var mi: MeshInstance3D = ma[0]
			if not km.is_empty() and m == (e["martilar"] as Array)[0]:
				continue                              # v295 kemikli martı kendi yolunda
			var lp: Vector2 = ma[1]
			var sd: float = float(ma[2])
			var u: float = float(e["urk"])
			mi.visible = var_m and (u < 0.0 or u < 4.0)
			if not mi.visible:
				continue
			var taban: Vector3 = _lw(e, lp.x, 0.0, lp.y)
			if u < 0.0:
				# gagalar, arada kısa zıplayıp yanındakini kovalar
				var gag: float = pow(maxf(0.0, sin(an * 2.9 + sd)), 6.0)
				var zip: float = pow(maxf(0.0, sin(an * 0.8 + sd * 2.3)), 30.0) * 0.2
				mi.position = taban + Vector3.UP * zip
				mi.rotation = Vector3(-0.6 * gag, float(ma[3]) + 0.6 * sin(an * 0.37 + sd), 0.0)
			else:
				# ürktü: dışa ve yukarı kanat çırparak uçar
				var dis: Vector3 = (taban - mrk)
				dis.y = 0.0
				if dis.length() < 0.01:
					dis = Vector3(1, 0, 0)
				dis = dis.normalized()
				mi.position = taban + dis * (u * u * 1.6 + u * 1.2) + Vector3.UP * (u * 2.2 + sin(u * 18.0 + sd) * 0.08)
				mi.rotation = Vector3(0.35, atan2(-dis.x, -dis.z), sin(u * 16.0 + sd) * 0.3)
	# çöpçü
	var var_c: bool = SABAH_ON and dagin and hs >= ts and hs < ts + SUPUR_SURE
	if not var_c:
		if e.has("copcu"):
			((e["copcu"] as Array)[0] as Node3D).queue_free()
			e.erase("copcu")
		return
	if e.has("copcu_yok"):
		return
	if not e.has("copcu"):
		var nd: Node3D = KR.yukle("copcu")
		if nd == null:
			e["copcu_yok"] = true
			return
		(e["kok"] as Node3D).add_child(nd)
		var d: Dictionary = KR.hazirla(nd)
		if d.get("sk") == null:
			nd.queue_free()
			e["copcu_yok"] = true
			return
		nd.add_child(_toz())
		e["copcu"] = [nd, d]
	var ca: Array = e["copcu"]
	var n: Node3D = ca[0]
	var u2: float = clampf((hs - ts) / SUPUR_SURE, 0.0, 1.0)
	var an2: float = Time.get_ticks_msec() / 1000.0
	var lx: float = 0.0
	var bak: Vector3 = -(e["ax"] as Vector3)
	var kip_t: float = an2
	var toz_on: bool = false
	if u2 < 0.2:
		# kaldırım boyunca yanaşır
		lx = lerpf(9.0, 2.9, u2 / 0.2)
		kip_t = an2 * 1.0
	elif u2 < 0.8:
		# süpürür: dağınığın önünde yavaşça ileri geri
		var g: float = (u2 - 0.2) / 0.6
		lx = 2.9 - g * 0.6 + sin(an2 * 1.4) * 0.35
		kip_t = an2 * 0.45
		toz_on = true
		(e["cop"] as MeshInstance3D).visible = g < 0.65
		(e["yig"] as MeshInstance3D).visible = g >= 0.35
		(e["pos"] as MeshInstance3D).visible = g < 0.65
	else:
		# poşete doldurdu, geldiği yöne uzaklaşır
		(e["cop"] as MeshInstance3D).visible = false
		(e["pos"] as MeshInstance3D).visible = false
		(e["yig"] as MeshInstance3D).visible = false
		lx = lerpf(2.3, 9.0, (u2 - 0.8) / 0.2)
		bak = -bak
	n.position = _lw(e, lx, 0.0, 0.45)
	_yuz(n, bak)
	KR.poz(ca[1], "yuru", kip_t, float(e["sd"]))
	for c in n.get_children():
		if c is CPUParticles3D:
			(c as CPUParticles3D).emitting = toz_on


# v295: kemik kapan martı. e["kemik"] = {"u": uçuş süresi (≥ KEMIK_UCUS → çatıda), "bas": Vector3, "hedef": Vector3, "yaw"}.
#  Döndürür: etkin durum (boşsa martı 0 sürüyle davranır).
func _kemik_adim(e: Dictionary, var_m: bool, delta: float, me: Vector2) -> Dictionary:
	if not KEMIK_ON or not var_m or (e["martilar"] as Array).is_empty():
		if e.has("kemik"):
			e.erase("kemik")
			_kemik_gizle(e)
		return {}
	var ma: Array = (e["martilar"] as Array)[0]
	var mi: MeshInstance3D = ma[0]
	if not e.has("kemik"):
		if float(e["urk"]) >= 0.0:
			return {}
		e["kemik_t"] = float(e.get("kemik_t", 20.0 + _hs(int(e["k"].x), int(e["k"].y), 41) * 15.0)) - delta
		if float(e["kemik_t"]) > 0.0:
			return {}
		e["kemik_t"] = 20.0 + randf() * 15.0
		var hd: Vector3 = _cati_kenari(e)
		if hd == Vector3.INF:
			e["kemik_t"] = 9999.0                    # arkada bina yok: bu konteynerde olmaz
			return {}
		var lp: Vector2 = ma[1]
		e["kemik"] = {"u": 0.0, "bas": _lw(e, lp.x, 0.0, lp.y), "hedef": hd}
		if not e.has("kemik_n"):
			var st: SurfaceTool = SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			VM.box(st, Vector3(0.0, 0.25, -0.32), Vector3(0.025, 0.025, 0.14), Color(0.93, 0.88, 0.78))
			VM.box(st, Vector3(0.0, 0.25, -0.39), Vector3(0.045, 0.04, 0.035), Color(0.93, 0.88, 0.78))
			var kn: MeshInstance3D = MeshInstance3D.new()
			kn.mesh = st.commit()
			kn.material_override = _mat
			kn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.add_child(kn)
			e["kemik_n"] = kn
		(e["kemik_n"] as MeshInstance3D).visible = true
		if Vector2(mi.global_position.x, mi.global_position.z).distance_to(me) < 18.0:
			Sfx.play("marti", -4.0, randf_range(0.85, 1.0))
			Game.toast.emit("Martılardan biri koca bir tavuk kemiğini kapıp karşı binanın saçağına uçtu. Aşağıdakiler arkasından bağırıyor; kimse ona yetişemiyor.")
	var k: Dictionary = e["kemik"]
	var u: float = float(k["u"]) + delta
	k["u"] = u
	var b0: Vector3 = k["bas"]
	var h1: Vector3 = k["hedef"]
	mi.visible = true
	var an: float = Time.get_ticks_msec() / 1000.0
	if u < KEMIK_UCUS:
		var f: float = u / KEMIK_UCUS
		var ez: float = f * f * (3.0 - 2.0 * f)
		var p: Vector3 = b0.lerp(h1, ez)
		p.y = lerpf(b0.y, h1.y, sqrt(f)) + sin(f * PI) * 1.5
		mi.position = p
		var yon: Vector3 = h1 - b0
		mi.rotation = Vector3(-0.25, atan2(-yon.x, -yon.z), sin(u * 16.0) * 0.3)
	else:
		# çatıda: sokağa dönük, kemiği gagalayıp başını kaldırır
		var gag: float = pow(maxf(0.0, sin(an * 2.4 + 1.3)), 5.0)
		mi.position = h1
		var bak: Vector3 = b0 - h1
		mi.rotation = Vector3(-0.5 * gag, atan2(-bak.x, -bak.z), 0.0)
	return k


func _kemik_gizle(e: Dictionary) -> void:
	if e.has("kemik_n") and is_instance_valid(e["kemik_n"]):
		(e["kemik_n"] as MeshInstance3D).visible = false


# Konteynerin arkasındaki (-az) ya da yanındaki ilk binanın sokağa bakan saçak noktası (dünya m); yoksa Vector3.INF.
func _cati_kenari(e: Dictionary) -> Vector3:
	var o: Vector3 = e["o"]
	var az: Vector3 = e["az"]
	var ax: Vector3 = e["ax"]
	for yon in [-az, az, ax, -ax]:
		var dy: Vector3 = yon
		var onceki: float = 0.0
		var adim: float = 0.5
		var d: float = 1.0
		while d <= 14.0:
			var p: Vector3 = o + dy * d
			var top: float = float(w.city.top_at_px(Vector2(p.x, p.z) * PX)) - o.y    # mutlak → konteyner tabanına göre
			if top > 4.0 and onceki <= 4.0:
				var kenar: Vector3 = o + dy * (d + 0.2)
				return Vector3(kenar.x, o.y + top + 0.06, kenar.z)
			onceki = top
			d += adim
	return Vector3.INF


func _toz() -> CPUParticles3D:
	var toz: CPUParticles3D = CPUParticles3D.new()
	toz.amount = 18
	toz.lifetime = 1.2
	toz.local_coords = false
	toz.position = Vector3(0.0, 0.1, -0.55)
	toz.direction = Vector3(0.0, 0.5, -1.0)
	toz.spread = 50.0
	toz.initial_velocity_min = 0.2
	toz.initial_velocity_max = 0.5
	toz.gravity = Vector3(0.0, -0.4, 0.0)
	toz.scale_amount_min = 0.5
	toz.scale_amount_max = 1.1
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.08, 0.06)
	var pmat: StandardMaterial3D = StandardMaterial3D.new()
	pmat.vertex_color_use_as_albedo = true
	pmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.material = pmat
	toz.mesh = qm
	var gr: Gradient = Gradient.new()
	gr.set_color(0, Color(0.7, 0.62, 0.5, 0.9))
	gr.set_color(1, Color(0.55, 0.5, 0.45, 0.0))
	toz.color_ramp = gr
	toz.emitting = false
	return toz


var _mm: ArrayMesh = null


func _marti_mesh() -> ArrayMesh:
	if _mm != null:
		return _mm
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(st, Vector3(0.0, 0.16, 0.0), Vector3(0.14, 0.13, 0.36), Color(0.96, 0.96, 0.95))
	VM.box(st, Vector3(0.0, 0.27, -0.17), Vector3(0.1, 0.1, 0.11), Color(0.97, 0.97, 0.97))
	VM.box(st, Vector3(0.0, 0.26, -0.25), Vector3(0.03, 0.03, 0.08), Color(0.95, 0.78, 0.15))
	VM.box(st, Vector3(0.0, 0.19, 0.06), Vector3(0.18, 0.05, 0.3), Color(0.62, 0.65, 0.7))
	VM.box(st, Vector3(0.0, 0.2, 0.22), Vector3(0.12, 0.03, 0.1), Color(0.12, 0.12, 0.13))
	VM.box(st, Vector3(0.04, 0.05, 0.0), Vector3(0.015, 0.1, 0.015), Color(0.9, 0.7, 0.4))
	VM.box(st, Vector3(-0.04, 0.05, 0.0), Vector3(0.015, 0.1, 0.015), Color(0.9, 0.7, 0.4))
	_mm = st.commit()
	return _mm


# Süpürülüp yığılmış çöp + ağzı açık yeni poşet (dünya koordinatında, kök orijinde).
func _yigin_mesh(e: Dictionary) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c: Vector3 = _lw(e, 2.0, 0.0, -0.1)
	VM.box(st, c + Vector3(0, 0.04, 0), Vector3(0.34, 0.08, 0.28), Color(0.55, 0.45, 0.32))
	VM.box(st, c + Vector3(0.05, 0.09, 0.03), Vector3(0.12, 0.05, 0.1), Color(0.95, 0.55, 0.12))
	VM.box(st, c + Vector3(-0.07, 0.085, -0.04), Vector3(0.1, 0.04, 0.08), Color(0.95, 0.95, 0.92))
	var b: Vector3 = _lw(e, 2.55, 0.0, 0.25)
	VM.box(st, b + Vector3(0, 0.22, 0), Vector3(0.4, 0.44, 0.36), Color(0.1, 0.1, 0.11))
	VM.box(st, b + Vector3(0, 0.46, 0), Vector3(0.44, 0.04, 0.4), Color(0.14, 0.14, 0.15))
	return st.commit()


static func _kedi_mesh(c1: Color, c2: Color, otur: bool) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if otur:
		VM.box(st, Vector3(0, 0.1, 0.06), Vector3(0.17, 0.2, 0.2), c1)
		VM.box(st, Vector3(0, 0.22, -0.03), Vector3(0.15, 0.24, 0.14), c1)
		VM.box(st, Vector3(0, 0.24, -0.1), Vector3(0.1, 0.16, 0.02), c2)
		VM.box(st, Vector3(0, 0.37, -0.07), Vector3(0.15, 0.13, 0.13), c1)
		VM.box(st, Vector3(-0.045, 0.455, -0.07), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0.045, 0.455, -0.07), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0, 0.35, -0.135), Vector3(0.07, 0.05, 0.02), c2)
		VM.box(st, Vector3(-0.04, 0.05, -0.1), Vector3(0.04, 0.1, 0.04), c1)
		VM.box(st, Vector3(0.04, 0.05, -0.1), Vector3(0.04, 0.1, 0.04), c1)
		VM.box(st, Vector3(0.1, 0.02, 0.0), Vector3(0.035, 0.035, 0.24), c2)
	else:
		VM.box(st, Vector3(0, 0.2, 0.0), Vector3(0.17, 0.15, 0.4), c1)
		VM.box(st, Vector3(0, 0.21, 0.05), Vector3(0.175, 0.08, 0.16), c2)
		VM.box(st, Vector3(0, 0.27, -0.25), Vector3(0.15, 0.13, 0.13), c1)        # baş biraz aşağıda (kokluyor)
		VM.box(st, Vector3(-0.045, 0.355, -0.26), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0.045, 0.355, -0.26), Vector3(0.04, 0.05, 0.03), c1)
		VM.box(st, Vector3(0, 0.25, -0.315), Vector3(0.07, 0.05, 0.02), c2)
		for o in [Vector2(-0.06, -0.14), Vector2(0.06, -0.14), Vector2(-0.06, 0.14), Vector2(0.06, 0.14)]:
			var ov: Vector2 = o
			VM.box(st, Vector3(ov.x, 0.065, ov.y), Vector3(0.04, 0.13, 0.04), c1)
		VM.box(st, Vector3(0, 0.33, 0.27), Vector3(0.035, 0.035, 0.18), c2)
		VM.box(st, Vector3(0, 0.43, 0.34), Vector3(0.035, 0.18, 0.035), c2)
	return st.commit()


static func _poset_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var k: Color = Color(0.07, 0.07, 0.08)
	VM.box(st, Vector3(0, 0.17, 0), Vector3(0.42, 0.32, 0.36), k)
	VM.box(st, Vector3(0, 0.36, 0), Vector3(0.12, 0.08, 0.1), k.lightened(0.06))      # düğüm
	VM.box(st, Vector3(-0.06, 0.42, 0), Vector3(0.05, 0.06, 0.03), k)               # kulak
	VM.box(st, Vector3(0.06, 0.42, 0), Vector3(0.05, 0.06, 0.03), k)
	return st.commit()


# Saçılan çöp: sahnenin yerel çerçevesinde, poşetin son yerinin çevresinde (dünya koordinatında, kök orijinde).
func _cop_mesh(e: Dictionary, k: Vector2i) -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(k) + 17
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var renk: Array = [Color(0.95, 0.55, 0.12), Color(0.95, 0.95, 0.92), Color(0.82, 0.78, 0.7), Color(0.9, 0.85, 0.3),
		Color(0.6, 0.2, 0.15), Color(0.3, 0.55, 0.3), Color(0.15, 0.3, 0.6)]
	for i in 16:
		var lx: float = 1.95 + rng.randf_range(-0.7, 0.8)
		var lz: float = -0.2 + rng.randf_range(-0.6, 0.45)
		var ly: float = 0.15 if lz < -0.42 else 0.0
		var c: Vector3 = _lw(e, lx, ly + 0.015, lz)
		var col: Color = renk[rng.randi() % renk.size()]
		var sx: float = rng.randf_range(0.05, 0.16)
		var sz: float = rng.randf_range(0.04, 0.14)
		var sy: float = 0.03 if rng.randf() < 0.7 else rng.randf_range(0.05, 0.09)    # çoğu yassı (kâğıt, kabuk)
		VM.box(st, c, Vector3(sx, sy, sz), col)
	# yırtık poşet parçası
	VM.box(st, _lw(e, 1.7, 0.012, -0.05), Vector3(0.3, 0.02, 0.22), Color(0.08, 0.08, 0.09))
	return st.commit()


# --- etkileşim ---
func _yakin() -> Dictionary:
	if w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var me: Vector2 = w.main.player.position
	for k in _sahne:
		var e: Dictionary = _sahne[k]
		if bool(e["dagildi"]) and not bool(e["cozuldu"]) and not bool(e.get("temiz", false)):
			var c: Vector3 = _lw(e, 1.95, 0.0, -0.2)
			if Vector2(c.x, c.z).distance_to(me / PX) < 2.6:
				e["_k"] = k
				return e
	return {}


func hud_prompt() -> Dictionary:
	var y: Dictionary = _yakin()
	if y.is_empty():
		return {}
	if y.has("copcu"):
		return {"prompt": "Çöpçü abi kedinin dağınığını süpürüyor", "prompt_sub": "E: yardım et · sohbet", "prompt_key": "E"}
	return {"prompt": "Kedi çöp poşetini dağıtmış", "prompt_sub": "E: topla · poşete bak · kediyi sev", "prompt_key": "E"}


func key_e() -> bool:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return false
	if e.has("copcu"):
		w.main.menu.open("Turuncu yelekli çöpçü abi faraşı yere koymuş, süpürgeyle portakal kabuklarını kovalıyor. Martılar karşı çatıdan izliyor.", [
			{"t": "Faraşı tut, yardım et (2 dk)", "cb": _yardim.bind(e)},
			{"t": "Sohbet et", "cb": _copcu_sohbet},
		])
		return true
	var ops: Array = [{"t": "Çöpleri topla, konteynere at (3 dk)", "cb": _topla.bind(e)}]
	var baslik: String = "Yırtık poşetten kaldırıma portakal kabuğu, köfte kâğıdı ve bir tavuk kemiği saçılmış. Kemik kedide; kedi sende."
	if _sabah_saat() >= MARTI_BAS:
		baslik = "Gecenin ziyafetinden geriye kalanlar sabaha kalmış. Kedi çoktan gitmiş; nöbeti martılar devralmış, biri tavuk kemiğini çatıya taşıyor."
	if _etiket_gun != Game.day:
		ops.append({"t": "Poşete bak: saatsiz çöp kimin?", "cb": _etiket})
	if _sabah_saat() < MARTI_BAS:
		ops.append({"t": "Kediyi sev", "cb": _sev})
	w.main.menu.open(baslik, ops)
	return true


func _topla(e: Dictionary) -> void:
	Game.advance_minutes(3)
	Game.vicdan += 1
	Game.stats_changed.emit()
	e["cozuldu"] = true
	_cozuldu[e["_k"]] = _gece_gunu()
	if _sabah_saat() >= MARTI_BAS:
		Game.toast.emit("Kabukları, kâğıtları, yırtık poşeti topladın, konteynere attın. Martılar karşı çatıya kondu, sana kırgın kırgın bağırıyorlar. Çöpçü abinin bir dağınığı eksildi. (Vicdan +1)")
		return
	Game.toast.emit("Kabukları, kâğıtları, yırtık poşeti topladın, konteynere attın. Kedi kapağın üstüne çıktı, sırtını döndü. Bu gece ona göre senin adın: \"zabıta\" değil, \"ziyafet bozan\". (Vicdan +1)")


func _etiket() -> void:
	_etiket_gun = Game.day
	Game.advance_minutes(2)
	Game.apply_fx({"amir": 1})
	Game.toast.emit(String(ETIKET[_rng.randi() % ETIKET.size()]))


func _sev() -> void:
	Game.advance_minutes(1)
	Sfx.play("miyav", -8.0, randf_range(1.0, 1.2))
	Game.toast.emit(String(SEV[_rng.randi() % SEV.size()]))


func _yardim(e: Dictionary) -> void:
	Game.advance_minutes(2)
	Game.vicdan += 1
	Game.stats_changed.emit()
	e["cozuldu"] = true
	_cozuldu[e["_k"]] = _gece_gunu()
	Game.toast.emit(YARDIM)


func _copcu_sohbet() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(String(COPCU_SOHBET[_rng.randi() % COPCU_SOHBET.size()]))

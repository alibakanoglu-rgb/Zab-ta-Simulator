extends Node3D
# v213 D8c: Balkondan sepet sarkıtan teyze (bakkala ipli sepet).
#  * 08.00-12.00 ve 16.00-19.00 arası, oyuncu dışarıdayken 2-4 dakikada bir, 15-45 m içindeki düz cepheli ve en az üç katlı
#    bir binanın ikinci katında (6.4 m) küçük bir balkon belirir; teyze balkona çıkar, "Cemaaal! Bir ekmek!" diye seslenip
#    ipli hasır sepeti yavaş yavaş kaldırıma indirir. Sepette para ve kâğıda yazılmış liste vardır.
#  * Bir süre sonra bakkal çırağı (önlüklü bakkal modeli) kaldırım boyunca gelir, sepete ekmek ve poşeti koyar, döner;
#    teyze sepeti çeker, "Allah razı olsun!" der, içeri girer. Balkon kalır, teyze ve sepet kaybolur.
#  * Sepet yerdeyken E: listeyi oku, teyzeye seslen, "Ben götürürüm" (bakkala sen gidersin: 10 dk, Vicdan +2, çırak gelmez,
#    sepet dolu çıkar).
# v263 D8c devamı (GERCEK_BAKKAL): çırak en yakın gerçek bakkal/market mekânının (Game.venues c=market, 70 m) yönünden
#  gelir ve o yöne döner; teyze dükkânın adıyla seslenir. Sabah 11.00'e kadar sepetlerin bir kısmı simitçiye iner:
#  "Simitçiii! Üç simit!" — tablalı simitçi gelir, sepete simit koyar. Ben götürürüm metni de dükkân adını kullanır.
# v357 D8c kalan "veresiye defteri esprisi" (VERESIYE_ON): çırak sepete bakkal malı koyunca teyzenin borcu Cemal'in
#  veresiye defterine yazılır (Game.flags.sepet_veresiye; listede para olan gün peşin, "dünkü borcu da al" günü borç
#  azalır). Çırak dönerken "Deftere yazdım teyze!" balonu. Sepet yerdeyken E: "Veresiye defterini sor" (defterdeki sayfa,
#  üstü çizilmiş ödeme tarihleri) ve paran yetiyorsa "Teyzenin veresiyesini kapat" (para gider, Vicdan +2). Kapattıysan
#  bir sonraki sepette teyze "Cemaal! Borcumu kim kapattı?!" diye seslenir.
# v361 D8c kalan (TEYZE_BASI): borç her teyzenin kendi sayfasında (balkon konumuyla anahtarlı; Game.flags.sepet_veresiye_k),
#  her balkonun teyzesinin bir adı ve katı var ("Nermin Tz. (3. kat, sepetli)"). Defterde başka sayfaların sayısı ve
#  mahallenin toplam veresiyesi de görünür. Eski tek sayfalık borç ilk karşılaşılan teyzeye devredilir. Sepetin indiği
#  gerçek balkon balkon_hayat3d'de rezerve edilir (aynı balkona ikinci kişi çıkmaz).
# KAPATMA: ENABLED = false. Yalnız v263 eki: GERCEK_BAKKAL = false. Yalnız veresiye: VERESIYE_ON = false.
#  Yalnız v361 teyze başına defter: TEYZE_BASI = false (eski tek sayfa).

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const BH = preload("res://world3d/balkon_hayat3d.gd")   # v241 gerçek balkon kaydı (GERCEK_BALKON)
const GERCEK_BALKON: bool = true                        # v241: false → eski usul (cepheye eklenen sahte balkon)
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const WALK_Y: float = 0.15
const KAT_Y: float = 6.4
const SESLEN: Array = ["Cemaaal! Bir ekmek, yarım peynir!", "Bakkaaal! Sepet iniyor, bak!", "Oğlum Cemal! Sigara değil, süt!",
	"Cemal! Dünkü veresiyeyi de yaz!"]
const LISTE: Array = ["Sepetteki kâğıtta, el yazısıyla: \"1 ekmek (kepekli değil), yarım kilo beyaz peynir (Ezine olsun, Cemal bilir), 1 süt. Para üstünü sepete koy.\" Altında 100 lira.",
	"Kâğıtta: \"2 ekmek, 10 yumurta, maydanoz. Torun geliyor, çikolata da koy.\" Kâğıdın arkasında çocuk çizimi bir kedi.",
	"Kâğıtta: \"Ekmek. Domates (sert olsun). Dünkü borcu da al.\" Sepette iki tane 50 lira, biri yırtık bantlanmış.",
	"Kâğıtta büyük harflerle: \"CEMAL OĞLUM BUGÜN GAZETE DE\". Altında bozuk paralar, bir de toka."]
const TEYZE_SOZ: Array = ["\"Zabıta oğlum sen misin? Merdiven çıkmak zor yavrum, dizlerim. Sepet olmasa aç kalırdım.\"",
	"\"Kırk yıldır bu sepetle alışveriş yaparım. İnternetten mi? İnternet bana ekmek getirmez, Cemal getirir.\"",
	"\"Bir keresinde sepete kedi girdi, yukarı kadar çektim. Şimdi bizim kedi oldu, adı Sepet.\""]
const GERCEK_BAKKAL: bool = true
const VERESIYE_ON: bool = true                          # v357
const DEFTER: Array = ["Cemal tezgâhın altından yağlı kapaklı bir defter çıkardı: \"{ad} Tz. ({kat}. kat, sepetli)\" sayfası. Altında {borc} lira. \"Bayramda\" yazıp çizmiş, \"Emekli ikramiyesinde\" yazıp çizmiş, en altta kurşun kalemle \"Torun gelince\".",
	"Defterde {ad} teyzenin sayfası kediyle başlıyor: köşeye biri bir kedi çizmiş. Toplam {borc} lira. Cemal: \"Babam bu defteri otuz yıl tuttu, bir kere bile silgi kullanmadı. Ödeyen ödüyor, ödemeyene de ekmek veriyoruz.\"",
	"\"{ad} Tz. — {kat}. kat\" sayfasında üç ayrı el yazısı var: babası, Cemal, bir de çırak. Hepsi aynı teyzeye yazmış. Güncel toplam: {borc} lira. Cemal: \"Kart çekelim dedim, 'kartı bana sepetle mi göndereceksin' dedi.\""]
const TEYZE_BASI: bool = true                           # v361
const ISIM: Array = ["Ayşe", "Fatma", "Nermin", "Hayriye", "Müzeyyen", "Gülsüm", "Naciye", "Sabiha", "Nadide", "Şükran"]
const DEFTER_EK: Array = ["Cemal sayfaları çevirdi: \"Bu sokakta {n} sepet var abi, hepsinin sayfası ayrı. Toplam {top} lira. Babam 'veresiye defteri mahallenin nüfus kâğıdıdır' derdi.\"",
	"Defterin arkasında bir liste: {n} teyze, toplam {top} lira. Bir sayfanın kenarına kırmızı kalemle \"zabıta abi ödedi\" notu düşülmüş, sonra biri yanına kalp çizmiş.",
	"\"Mahallenin toplamı {top} lira, {n} sayfa\" dedi Cemal. \"Ramazanda biri gelir, hepsini kapatır, adını söylemez. Her yıl başka sayfadan başlar.\""]
const SIMIT_SESLEN: Array = ["Simitçiii! Üç simit, bir de poğaça!", "Simitçi! Susamlı olsun, iki tane!", "Simitçi abiii! Sepete bak!"]
const CIRAK_GEL: float = 25.0                # sepet indikten sonra çırağın yola çıkma süresi (sn)

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _bekle: float = 40.0
var _mat: StandardMaterial3D = null
var _e: Dictionary = {}
var _an: float = 0.0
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


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _saat() -> bool:
	var h: float = Game.hour()
	return (h >= 8.0 and h < 12.0) or (h >= 16.0 and h < 19.0)


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null or Game.paused:
		return
	_an += delta
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	if not _e.is_empty():
		_adim(delta)
		return
	_bekle -= delta
	if _bekle > 0.0:
		return
	_bekle = _rng.randf_range(120.0, 240.0)
	if not _saat() or _icerde() or bool(w.main.car.driving):
		return
	var yer: Dictionary = {}
	if GERCEK_BALKON and BH.ENABLED:
		yer = _yer_balkon(w.main.player.position / PX)
	if yer.is_empty():
		yer = _yer_bul(w.main.player.position / PX)
	if yer.is_empty():
		_bekle = 25.0
		return
	_kur(yer)


# v241: kayıtlı gerçek açık balkonlardan (balkon_hayat3d) biri: 15-45 m, çamaşır ipi yok, döşeme 2.5-13 m, altında düz kaldırım.
func _yer_balkon(pm: Vector2) -> Dictionary:
	var c = w.city
	var aday: Array = []
	for ty in range(int(floor((pm.y - 45.0) / 6.0)), int(floor((pm.y + 45.0) / 6.0)) + 1):
		for tx in range(int(floor((pm.x - 45.0) / 6.0)), int(floor((pm.x + 45.0) / 6.0)) + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not BH.BALKON.has(k):
				continue
			for e in (BH.BALKON[k] as Dictionary).values():
				var a: Array = e
				if String(a[5]) != String(Game.region) or bool(a[6]) or float(a[3]) < 1.4:
					continue
				if float(a[2]) < 2.5 or float(a[2]) > 13.0:
					continue
				var m: Vector2 = a[0]
				var dd: float = m.distance_to(pm)
				if dd < 15.0 or dd > 45.0:
					continue
				if BH.dolu(m, float(a[4]) + float(a[2]) + 0.15, "sepet"):
					continue                                 # v361: balkonda başka biri var
				aday.append(a)
	for _i in range(mini(12, aday.size())):
		var a: Array = aday[_rng.randi() % aday.size()]
		var sd: int = int(a[1])
		var n: Vector2 = -Vector2(NB[sd])                      # yoldan binaya (kenar s dışa bakar)
		var al: Vector2 = Vector2(absf(n.y), absf(n.x))
		var cc: Vector2 = (a[0] as Vector2) - n * 3.0          # cephe önündeki karonun merkezi
		var tx: int = int(floor(cc.x / 6.0))
		var ty: int = int(floor(cc.y / 6.0))
		var t: int = int(c.t_at(tx, ty))
		if t != T_ROAD and t != T_STREET:
			continue
		var ok: bool = true
		for kk in [-2, -1, 1, 2]:
			if int(c.t_at(tx + int(al.x) * int(kk), ty + int(al.y) * int(kk))) != t:
				ok = false
				break
		if not ok or not Game.nearest_venue(cc * PX, 6.0 * PX).is_empty():
			continue
		return {"c": cc, "n": n, "al": al, "by": float(a[4]) + float(a[2]) + 0.15, "gercek": true, "bk": a[0]}
	return {}


func _yer_bul(pm: Vector2) -> Dictionary:
	var c = w.city
	for _i in range(40):
		var aci: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(15.0, 45.0)
		var q: Vector2 = pm + Vector2(cos(aci), sin(aci)) * r
		var tx: int = int(floor(q.x / 6.0))
		var ty: int = int(floor(q.y / 6.0))
		var t: int = int(c.t_at(tx, ty))
		if t != T_ROAD and t != T_STREET:
			continue
		for s in 4:
			var nv: Vector2i = NB[s]
			if int(c.t_at(tx + nv.x, ty + nv.y)) != T_BUILD:
				continue
			var yan: Vector2i = Vector2i(-nv.y, nv.x)
			# çırağın yürüyeceği düz kaldırım: iki yönde en az 2 karo
			var ok: bool = true
			for k in [-2, -1, 1, 2]:
				if int(c.t_at(tx + yan.x * int(k), ty + yan.y * int(k))) != t:
					ok = false
					break
			if not ok:
				continue
			if float(c.height_at(tx + nv.x, ty + nv.y)) < 9.5:
				continue
			var p: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
			if not Game.nearest_venue(p * PX, 6.0 * PX).is_empty():
				continue
			return {"c": p, "n": Vector2(nv), "al": Vector2(yan)}
	return {}


func _kutu(st: SurfaceTool, p: Vector2, a: Vector2, n: Vector2, ha: float, hn: float, y0: float, y1: float, col: Color) -> void:
	var q0: Vector2 = p - a * ha - n * hn
	var q1: Vector2 = p + a * ha + n * hn
	var mn: Vector2 = Vector2(minf(q0.x, q1.x), minf(q0.y, q1.y))
	var mx: Vector2 = Vector2(maxf(q0.x, q1.x), maxf(q0.y, q1.y))
	VM.box(st, Vector3((mn.x + mx.x) * 0.5, (y0 + y1) * 0.5, (mn.y + mx.y) * 0.5), Vector3(mx.x - mn.x, y1 - y0, mx.y - mn.y), col)


func _model(ad: String, parent: Node3D) -> Dictionary:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return {}
	parent.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return {}
	return d


func _kur(yer: Dictionary) -> void:
	var c: Vector2 = yer["c"]
	var n: Vector2 = yer["n"]
	var al: Vector2 = yer["al"]
	var y0: float = TR3.at(c.x + n.x * 2.6, c.y + n.y * 2.6) + WALK_Y
	var kok: Node3D = Node3D.new()
	add_child(kok)
	# balkon: cepheden 0.85 m taşan döşeme + demir korkuluk + saksı
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bp: Vector2 = c + n * 2.55
	var by: float = y0 + KAT_Y
	var gercek: bool = bool(yer.get("gercek", false))
	if gercek:
		by = float(yer["by"])
		bp = c + n * 2.5
	_kutu(st, bp, al, n, 1.0, 0.45, by - 0.14, by, Color(0.78, 0.76, 0.72))
	var dem: Color = Color(0.18, 0.18, 0.2)
	_kutu(st, bp - n * 0.42, al, n, 1.0, 0.02, by + 0.92, by + 0.97, dem)
	for i in range(11):
		var u: float = -0.95 + 0.19 * float(i)
		_kutu(st, bp - n * 0.42 + al * u, al, n, 0.012, 0.012, by, by + 0.95, dem)
	for sg in [-1.0, 1.0]:
		_kutu(st, bp + al * 0.98 * float(sg), al, n, 0.02, 0.42, by + 0.92, by + 0.97, dem)
	_kutu(st, bp + al * 0.75 - n * 0.25, al, n, 0.12, 0.12, by, by + 0.22, Color(0.7, 0.35, 0.2))     # saksı
	_kutu(st, bp + al * 0.75 - n * 0.25, al, n, 0.16, 0.16, by + 0.22, by + 0.45, Color(0.2, 0.5, 0.2))
	_kutu(st, bp - al * 0.2 + n * 0.43, al, n, 0.42, 0.02, by, by + 2.1, Color(0.35, 0.25, 0.18))     # balkon kapısı
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 120.0
	if not gercek:
		kok.add_child(mi)                                    # v241: gerçek balkonda sahte balkon çizilmez
	else:
		mi.free()
	# sepet + ip (ayrı düğümler, boyu kodla değişir)
	var sepet: MeshInstance3D = MeshInstance3D.new()
	var s2: SurfaceTool = SurfaceTool.new()
	s2.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has: Color = Color(0.72, 0.56, 0.3)
	VM.box(s2, Vector3(0.0, 0.14, 0.0), Vector3(0.42, 0.26, 0.32), has)
	VM.box(s2, Vector3(0.0, 0.27, 0.0), Vector3(0.44, 0.03, 0.34), has.darkened(0.2))
	VM.box(s2, Vector3(0.0, 0.42, 0.0), Vector3(0.03, 0.3, 0.03), has.darkened(0.25))                # sap
	VM.box(s2, Vector3(0.0, 0.56, 0.0), Vector3(0.3, 0.03, 0.03), has.darkened(0.25))
	VM.box(s2, Vector3(0.06, 0.29, 0.04), Vector3(0.14, 0.02, 0.1), Color(0.97, 0.97, 0.95))          # kâğıt liste
	s2.generate_normals()
	sepet.mesh = s2.commit()
	sepet.material_override = _mat
	sepet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kok.add_child(sepet)
	var dolu: MeshInstance3D = MeshInstance3D.new()                        # çırağın koyduğu ekmek + poşet
	var s3: SurfaceTool = SurfaceTool.new()
	s3.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(s3, Vector3(-0.06, 0.33, 0.0), Vector3(0.34, 0.1, 0.12), Color(0.85, 0.62, 0.3))
	VM.box(s3, Vector3(0.1, 0.36, 0.05), Vector3(0.16, 0.18, 0.12), Color(0.95, 0.95, 0.97))
	s3.generate_normals()
	dolu.mesh = s3.commit()
	dolu.material_override = _mat
	dolu.visible = false
	sepet.add_child(dolu)
	var ip: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.012, 1.0, 0.012)
	ip.mesh = bm
	var im: StandardMaterial3D = StandardMaterial3D.new()
	im.albedo_color = Color(0.85, 0.82, 0.7)
	ip.material_override = im
	kok.add_child(ip)
	var teyze: Dictionary = _model("teyze", kok)
	if not teyze.is_empty():
		var tn: Node3D = teyze["n"]
		var tp: Vector2 = bp + n * 0.05
		tn.position = Vector3(tp.x, by, tp.y)
		tn.rotation.y = atan2(n.x, n.y)                       # sokağa (−n) bak
	var cikis: Vector2 = c + n * 1.95
	var ust: Vector3 = Vector3(bp.x - n.x * 0.5, by + 0.95, bp.y - n.y * 0.5)
	_e = {"kok": kok, "sepet": sepet, "dolu": dolu, "ip": ip, "teyze": teyze, "cirak": {}, "ust": ust,
		"alt_y": TR3.at(ust.x, ust.z) + WALK_Y,
		"hal": "seslen", "t": 3.0, "y": ust.y - 0.6, "c": c, "n": n, "al": al, "cikis": cikis,
		"liste": _rng.randi() % LISTE.size(), "ben": false, "cp": Vector2.ZERO, "cyon": 1.0}
	# v361: teyzenin kimliği (defter sayfası) ve balkon rezervasyonu
	if gercek:
		var bk: Vector2 = yer["bk"]
		BH.rezerve(bk, by, "sepet")
		_e["vkey"] = BH.anahtar(bk, by)
	else:
		_e["vkey"] = "%d,%d" % [int(round(c.x)), int(round(c.y))]
	_e["kat"] = maxi(1, int(round((by - y0) / 3.2)))
	_e["ad"] = String(ISIM[absi(hash(String(_e["vkey"]))) % ISIM.size()])
	if VERESIYE_ON and TEYZE_BASI and int(Game.flags.get("sepet_veresiye", 0)) > 0:
		_borc_yaz(_borc() + int(Game.flags.get("sepet_veresiye", 0)))   # eski tek sayfa bu teyzeye devredilir
		Game.flags.erase("sepet_veresiye")
	_sepet_ciz()
	var ses: String = String(SESLEN[_rng.randi() % SESLEN.size()])
	if GERCEK_BAKKAL:
		ses = _bakkal_ayarla(c, cikis, al, ses)
		if bool(_e.get("simit", false)):
			var smt: MeshInstance3D = MeshInstance3D.new()
			smt.mesh = _simit_mesh()
			smt.material_override = _mat
			smt.visible = false
			sepet.add_child(smt)
			_e["dolu"] = smt                                  # dolu yerine simitler görünür
	if VERESIYE_ON and _kapandi_al() and not bool(_e.get("simit", false)):
		ses = "Cemaaal! Borcumu kim kapattı?! Söyle, bir tabak dolma göndereceğim!"
	_balon(ses, Vector3(ust.x, ust.y + 1.3, ust.z))


# v263: en yakın gerçek bakkal yönü ve uzaklığı; sabahları simitçi. Dönüş: teyzenin seslenişi.
func _bakkal_ayarla(c: Vector2, cikis: Vector2, al: Vector2, ses: String) -> String:
	if Game.hour() < 11.0 and _rng.randf() < 0.35:
		_e["simit"] = true
		return String(SIMIT_SESLEN[_rng.randi() % SIMIT_SESLEN.size()])
	var mk: Dictionary = Game.nearest_venue(c * PX, 70.0 * PX, func(x: Dictionary) -> bool: return String(x.get("c", "")) == "market")
	if mk.is_empty():
		return ses
	var vp: Vector2 = Game.venue_pos(mk) / PX
	var izd: float = (vp - cikis).dot(al)
	_e["byon"] = 1.0 if izd >= 0.0 else -1.0
	_e["bmes"] = clampf(absf(izd), 6.0, 28.0)
	_e["bakkal"] = String(mk.get("n", ""))
	if _rng.randf() < 0.5:
		return "%s! Sepet iniyor, ekmek!" % String(mk.get("n", "Bakkal"))
	return ses


func _simit_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kab: Color = Color(0.62, 0.36, 0.16)
	for k in 3:
		var cx: float = -0.1 + 0.1 * float(k)
		var cy: float = 0.31 + 0.03 * float(k)
		for i in 8:
			var a: float = float(i) / 8.0 * TAU
			VM.box(st, Vector3(cx + cos(a) * 0.065, cy, sin(a) * 0.065), Vector3(0.035, 0.03, 0.035), kab)
	st.generate_normals()
	return st.commit()


func _sepet_ciz() -> void:
	var ust: Vector3 = _e["ust"]
	var y: float = float(_e["y"])
	var sepet: MeshInstance3D = _e["sepet"]
	sepet.position = Vector3(ust.x, y, ust.z)
	var ip: MeshInstance3D = _e["ip"]
	var L: float = maxf(ust.y - (y + 0.56), 0.02)
	ip.scale = Vector3(1.0, L, 1.0)
	ip.position = Vector3(ust.x, y + 0.56 + L * 0.5, ust.z)


func _kaldir() -> void:
	BH.birak("sepet")
	if not _e.is_empty():
		var kok: Node3D = _e["kok"]
		if is_instance_valid(kok):
			kok.queue_free()
	_e = {}


func _adim(delta: float) -> void:
	var kok: Node3D = _e["kok"]
	if not is_instance_valid(kok):
		_e = {}
		return
	kok.visible = not _icerde()
	var pm: Vector2 = w.main.player.position / PX
	var c: Vector2 = _e["c"]
	if pm.distance_to(c) > 110.0:
		_kaldir()
		return
	var teyze: Dictionary = _e["teyze"]
	var hal: String = String(_e["hal"])
	if not teyze.is_empty():
		KR.poz(teyze, "konus" if hal == "seslen" or hal == "cek" else "dur", _an, 0.7)
	var ust: Vector3 = _e["ust"]
	var alt: float = float(_e["alt_y"])
	match hal:
		"seslen":
			_e["t"] = float(_e["t"]) - delta
			if float(_e["t"]) <= 0.0:
				_e["hal"] = "indir"
		"indir":
			_e["y"] = maxf(alt, float(_e["y"]) - 0.9 * delta)
			_sepet_ciz()
			if float(_e["y"]) <= alt + 0.001:
				_e["hal"] = "bekle"
				_e["t"] = CIRAK_GEL
		"bekle":
			_e["t"] = float(_e["t"]) - delta
			if float(_e["t"]) <= 0.0:
				if bool(_e["ben"]):
					_e["hal"] = "cek"
					_e["t"] = 2.0
				else:
					_cirak_kur()
		"cirak":
			_cirak_adim(delta)
		"cek":
			_e["t"] = float(_e["t"]) - delta
			if float(_e["t"]) > 0.0:
				return
			_e["y"] = minf(ust.y - 0.6, float(_e["y"]) + 0.7 * delta)
			_sepet_ciz()
			if float(_e["y"]) >= ust.y - 0.601:
				_e["hal"] = "bitti"
				_e["t"] = 4.0
				if pm.distance_to(c) < 45.0:
					_balon("Allah razı olsun evladım!", Vector3(ust.x, ust.y + 1.3, ust.z))
		"bitti":
			_e["t"] = float(_e["t"]) - delta
			if float(_e["t"]) <= 0.0:
				# teyze ve sepet içeri; balkon bir süre kalsın diye düğümü 20 sn sonra sil
				if not teyze.is_empty() and is_instance_valid(teyze["n"]):
					(teyze["n"] as Node3D).visible = false
				(_e["sepet"] as Node3D).visible = false
				(_e["ip"] as Node3D).visible = false
				_e["hal"] = "son"
				_e["t"] = 20.0
		"son":
			_e["t"] = float(_e["t"]) - delta
			if float(_e["t"]) <= 0.0:
				_kaldir()


func _cirak_kur() -> void:
	var kok: Node3D = _e["kok"]
	var d: Dictionary = _model("simitci" if bool(_e.get("simit", false)) else "bakkal", kok)
	_e["hal"] = "cirak"
	if d.is_empty():
		(_e["dolu"] as Node3D).visible = true
		_e["hal"] = "cek"
		_e["t"] = 1.0
		return
	var al: Vector2 = _e["al"]
	var cikis: Vector2 = _e["cikis"]
	var yon: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var mes: float = 11.0
	if _e.has("byon"):
		yon = float(_e["byon"])                          # v263: gerçek bakkalın tarafından gelir
		mes = float(_e["bmes"])
	_e["cirak"] = d
	_e["cyon"] = yon
	_e["cmes"] = mes
	_e["cp"] = cikis + al * yon * mes
	_e["chal"] = "gel"
	_e["t"] = 0.0


func _cirak_adim(delta: float) -> void:
	var d: Dictionary = _e["cirak"]
	if d.is_empty():
		return
	var nd: Node3D = d["n"]
	var cikis: Vector2 = _e["cikis"]
	var al: Vector2 = _e["al"]
	var p: Vector2 = _e["cp"]
	var ch: String = String(_e["chal"])
	var hedef: Vector2 = cikis - al * float(_e["cyon"]) * 0.6
	if ch == "don":
		hedef = cikis + al * float(_e["cyon"]) * (float(_e.get("cmes", 11.0)) + 1.0)
	if ch == "koy":
		KR.poz(d, "sat", _an, 1.1)
		var u3: Vector3 = _e["ust"]
		var yn: Vector2 = Vector2(u3.x, u3.z) - p
		nd.rotation.y = atan2(-yn.x, -yn.y)
		_e["t"] = float(_e["t"]) - delta
		if float(_e["t"]) <= 0.0:
			(_e["dolu"] as Node3D).visible = true
			_e["chal"] = "don"
			_e["hal"] = "cirak"
			_e["cek_bas"] = true
			if VERESIYE_ON and not bool(_e.get("simit", false)) and not bool(_e["ben"]):
				_veresiye_yaz()
		nd.position = Vector3(p.x, TR3.at(p.x, p.y) + WALK_Y, p.y)
		return
	var dv: Vector2 = hedef - p
	if dv.length() < 0.15:
		if ch == "gel":
			_e["chal"] = "koy"
			_e["t"] = 4.0
			return
		nd.visible = false
		_e["hal"] = "cek"
		_e["t"] = 1.0
		return
	p += dv.normalized() * minf(dv.length(), 1.15 * delta)
	_e["cp"] = p
	nd.position = Vector3(p.x, TR3.at(p.x, p.y) + WALK_Y, p.y)
	nd.rotation.y = atan2(-dv.x, -dv.y)
	KR.poz(d, "yuru", _an, 1.1)
	# çırak dönerken teyze sepeti çekmeye başlasın
	if ch == "don" and bool(_e.get("cek_bas", false)) and p.distance_to(cikis) > 3.0:
		_e["cek_bas"] = false
		var ust: Vector3 = _e["ust"]
		if (w.main.player.position / PX).distance_to(Vector2(_e["c"])) < 45.0:
			var veda: String = "Simitçi, yarın da gel!" if bool(_e.get("simit", false)) else "Cemal'e selam söyle!"
			if String(_e.get("ver_soz", "")) != "":
				veda = String(_e["ver_soz"])
			_balon(veda, Vector3(ust.x, ust.y + 1.3, ust.z))


func _balon(s: String, p: Vector3) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 40
		_soz.pixel_size = 0.0045
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		_soz.modulate = Color(0.85, 0.95, 1.0)
		add_child(_soz)
	_soz.text = s
	_soz.position = p
	_soz_t = 3.5
	_soz.visible = true


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or _e.is_empty() or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	if String(_e["hal"]) != "bekle":
		return false
	var ust: Vector3 = _e["ust"]
	var pm: Vector2 = w.main.player.position / PX
	return pm.distance_to(Vector2(ust.x, ust.z)) < 2.2


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Balkondan inen sepet", "prompt_sub": "E: listeyi oku · teyzeye seslen · ben götürürüm", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	_e["t"] = maxf(float(_e["t"]), 12.0)                   # oyuncu ilgilenirken çırak gelmesin
	var ops: Array = [
		{"t": "Listeyi oku", "cb": _liste},
		{"t": "Teyzeye seslen", "cb": _seslen},
		{"t": "\"Teyze, ben götürürüm!\" (bakkala sen git)", "cb": _gotur}]
	var borc: int = _borc()
	if VERESIYE_ON and borc > 0 and not bool(_e.get("simit", false)):
		ops.append({"t": "Bakkala veresiye defterini sor", "cb": _defter})
		if Game.money >= borc:
			ops.append({"t": "Teyzenin veresiyesini kapat (%d TL)" % borc, "cb": _veresiye_kapat})
	w.main.menu.open("İpe bağlı hasır sepet kaldırımda bekliyor. Yukarıdan teyze bakıyor.", ops)
	return true


# v357: çırak sepete malı koyunca borç deftere (listede para varsa peşin; "dünkü borcu da al" günü borç azalır).
func _veresiye_yaz() -> void:
	var li: int = int(_e.get("liste", 0)) % LISTE.size()
	var borc: int = _borc()
	if li == 0:
		_e["ver_soz"] = "Para üstünü saydım teyze, tamam!"
		return
	if li == 2 and borc > 0:
		borc = maxi(0, borc - 100)
		_e["ver_soz"] = "Dünkünü düştüm teyze, kalanı deftere!"
	else:
		borc += _rng.randi_range(45, 95)
		_e["ver_soz"] = "Deftere yazdım %s teyze! Hayırlı olsun!" % String(_e.get("ad", ""))
	_borc_yaz(borc)


func _defter() -> void:
	Game.advance_minutes(4)
	var borc: int = _borc()
	var t: String = String(DEFTER[_rng.randi() % DEFTER.size()]).format({"ad": String(_e.get("ad", "Ayşe")), "kat": int(_e.get("kat", 2)), "borc": borc})
	if TEYZE_BASI:
		var d: Dictionary = Game.flags.get("sepet_veresiye_k", {})
		var n: int = 0
		var top: int = 0
		for k in d.keys():
			if int(d[k]) > 0:
				n += 1
				top += int(d[k])
		if n >= 2:
			t += " " + String(DEFTER_EK[_rng.randi() % DEFTER_EK.size()]).format({"n": n, "top": top})
	Game.toast.emit(t)


func _veresiye_kapat() -> void:
	var borc: int = _borc()
	if borc <= 0 or Game.money < borc:
		return
	Game.money -= borc
	Game.vicdan += 2
	_borc_yaz(0)
	_kapandi_yaz()
	Game.advance_minutes(6)
	Game.stats_changed.emit()
	Game.toast.emit("Bakkala gidip " + String(_e.get("ad", "")) + " teyzenin sayfasını kapattın (%d TL). Cemal defterin sayfasına kocaman \"ÖDENDİ\" yazdı, altına da \"zabıta abi\". \"Teyzeye söylemeyeyim mi?\" dedi; sen omuz silktin. (Vicdan +2)" % borc)


func _liste() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(String(LISTE[int(_e.get("liste", 0)) % LISTE.size()]))


func _seslen() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(TEYZE_SOZ[_rng.randi() % TEYZE_SOZ.size()]))


func _gotur() -> void:
	if _e.is_empty() or bool(_e["ben"]):
		return
	_e["ben"] = true
	Game.advance_minutes(10)
	Game.vicdan += 2
	Game.stats_changed.emit()
	(_e["dolu"] as Node3D).visible = true
	_e["t"] = 0.5
	if bool(_e.get("simit", false)):
		Game.toast.emit("Köşedeki simitçiye koştun, üç susamlı simitle bir poğaça aldın. Simitçi \"" + String(_e.get("ad", "Ayşe")) + " teyze mi? O hep kenarı yanık sever\" dedi, en yanığını seçti. Sepete koydun. (Vicdan +2)")
		return
	if _e.has("bakkal"):
		Game.toast.emit(("Listeyi alıp \"%s\" dükkânına gittin. " % String(_e["bakkal"])) + "Kasadaki çırak \"" + String(_e.get("ad", "Ayşe")) + " teyzenin sepeti mi? Peyniri Ezine olacak\" deyip paketledi, para üstünü saydı. Sepete koydun; teyze yukarıdan \"Zabıta da olsa iyi çocuk\" dedi. (Vicdan +2)")
		return
	Game.toast.emit("Listeyi alıp köşedeki bakkala gittin. Cemal \"" + String(_e.get("ad", "Ayşe")) + " teyzenin sepeti mi? Peyniri Ezine olacak\" deyip paketledi, para üstünü saydı. Sepete koydun; teyze yukarıdan \"Zabıta da olsa iyi çocuk\" dedi. (Vicdan +2)")


# ---------- v361: teyze başına veresiye sayfası ----------
func _borc() -> int:
	if not TEYZE_BASI:
		return int(Game.flags.get("sepet_veresiye", 0))
	var d: Dictionary = Game.flags.get("sepet_veresiye_k", {})
	return int(d.get(String(_e.get("vkey", "")), 0))


func _borc_yaz(b: int) -> void:
	if not TEYZE_BASI:
		Game.flags["sepet_veresiye"] = b
		return
	var d: Dictionary = Game.flags.get("sepet_veresiye_k", {})
	var k: String = String(_e.get("vkey", ""))
	if b <= 0:
		d.erase(k)
	else:
		d[k] = b
	Game.flags["sepet_veresiye_k"] = d


func _kapandi_yaz() -> void:
	if not TEYZE_BASI:
		Game.flags["sepet_veresiye_kapandi"] = true
		return
	var d: Dictionary = Game.flags.get("sepet_veresiye_kap", {})
	d[String(_e.get("vkey", ""))] = true
	Game.flags["sepet_veresiye_kap"] = d


# Bu teyzenin borcu kapatıldıysa bir kere true döner (bayrak silinir).
func _kapandi_al() -> bool:
	if not TEYZE_BASI:
		if Game.flags.has("sepet_veresiye_kapandi"):
			Game.flags.erase("sepet_veresiye_kapandi")
			return true
		return false
	var d: Dictionary = Game.flags.get("sepet_veresiye_kap", {})
	var k: String = String(_e.get("vkey", ""))
	if d.has(k):
		d.erase(k)
		Game.flags["sepet_veresiye_kap"] = d
		return true
	return false

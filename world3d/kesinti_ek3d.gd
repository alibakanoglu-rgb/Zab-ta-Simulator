extends Node3D
# v249 D-OLAY2 devamı: elektrik kesintisinin sokağa yayılan etkileri (elektrik_kesinti3d.gd'nin yanında çalışır).
#  * Kesinti alanındaki kavşaklarda trafik ışıkları söner (world/traffic_lights.gd `SONUK_*`): araçlar kırmızıda
#    durmaz, ilk kez yaklaşınca korna + "kavşak karıştı" bildirimi. Işık direği parıltısı/ıslak yansıması da söner,
#    belediye LED ekranının yazısı gider (led_ekran3d).
#  * E (sönük kavşağın ortasında, yayayken): "El işaretiyle trafiği yönet" → oyuncu orada durdukça o kavşak eski
#    döngüye uyar (araçlar sırayla durur). 5 oyun dakikası dayanıp ayrılınca Amir +1, Vicdan +1.
#  * Balkonlara çıkan komşular: kayıtlı açık balkonlardan (balkon_hayat3d) en yakın 3-5'ine telefon fenerli komşu.
#  * BOĞAZDAŞ arıza aracı: planlı kesintide baştan, plansızda 12 dk sonra jeneratörlü dükkânın biraz ilerisine
#    beyaz-turuncu kamyonet yanaşır; ekip kaldırımdaki dağıtım panosunu açmış çalışır. E: ekibe sor / çay söylet
#    (Vicdan +1) / "kaldırıma park etmişsiniz" tutanağı (Amir +1, Vicdan −1, tartışma yüzünden kesinti 8 dk uzar).
# KAPATMA: ENABLED = false → ışıklar kesintide de yanar, balkon/araç/kavşak etkileşimi olmaz.

const ENABLED: bool = true
const EK = preload("res://world3d/elektrik_kesinti3d.gd")
const TL = preload("res://world/traffic_lights.gd")
const BH = preload("res://world3d/balkon_hayat3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const BALKON_M: float = 45.0
const KOMSU: Array = ["yaya_teyze_1", "yaya_amca_2", "yaya_genc_1", "yaya_teyze_3", "yaya_amca_1", "beyaz_yaka_kadin"]

const KARMASA: Array = [
	"Kavşakta ışıklar söndü. Dört yönden dört araç aynı anda \"önce ben\" dedi; bir dolmuş bu tartışmayı kaldırımdan çözdü. Korna konseri başladı.",
	"Işıksız kavşak: herkes birbirine el kaldırıyor, kimse geçmiyor; sonra herkes aynı anda geçiyor. İstanbul trafiğinin en saf hâli.",
	"Trafik ışığı karardı. Bir taksici camdan: \"Abi sen zabıtasın, bir el işareti yap da kurtulalım!\"",
]
const YONET_BAS: Array = [
	"Kavşağın ortasına geçip kolunu kaldırdın. Bir an herkes durdu: bir zabıtanın trafik yönettiğini ilk kez görüyorlar. Sonra düdüğünü hatırladın.",
	"El işaretiyle trafiği yönetmeye başladın. Kuzey-güney akıyor, doğu-batı bekliyor; bekleyenlerden biri sana \"Abi bizi unuttun!\" diye bağırıyor.",
]
const YONET_ARA: Array = [
	"Bir minibüs şoförü geçerken selam verdi: \"Eline sağlık başkanım!\" Arkasındaki otomobil sırasını beklemeden peşinden daldı.",
	"Kaldırımdan bir çocuk senin hareketlerini taklit ediyor. Bir araba ona da yol verdi.",
	"Telefon fenerli bir teyze balkondan seslendi: \"Oğlum sen olmasan burada kaza olurdu!\"",
]
const YONET_SON: String = "Kavşağı %d dakika el işaretiyle yönettin. Ayrılırken korna sesleri yine başladı ama ilk kez teşekkür kornası gibi. (Amir +1, Vicdan +1)"
const YONET_KISA: String = "Kavşaktan ayrıldın. Trafik yine kendi kendini yönetmeye karar verdi: dört yön, dört korna."
const EKIP_SOR: Array = [
	"Ekip şefi panodan başını kaldırmadan: \"Trafo değil abi, bu kablo. Kablo değilse trafo. Yarım saate bir şey olmaz... ya da olur.\"",
	"Teknisyen: \"Bizim sistem burada 'arıza yok' diyor. Ama sen de görüyorsun, karanlık. Biz karanlığa inanıyoruz.\"",
	"Ekip: \"Bu mahalle hep bu saatte gider abi; herkes aynı anda çay demleyince sigorta pes ediyor.\"",
]
const EKIP_CAY: String = "Bakkaldan ekibe dört çay söylettin. Jeneratörlü bakkal bunu \"mahalle adına\" yazdı. Ekip şefi: \"Çaydan sonra elimiz daha hızlı çalışır.\" Gerçekten de çalıştı. (Vicdan +1)"
const EKIP_TUTANAK: String = "\"Aracınız kaldırımda, yaya geçemiyor.\" Ekip şefi: \"Abi elektriği mi getirelim, aracı mı çekelim?\" Tutanağı yazdın; tartışma uzadı, iş durdu. Mahalle kesintinin 8 dakika uzadığını sana borçlu. (Amir +1, Vicdan −1)"

var w = null
var _ek = null                              # elektrik_kesinti3d düğümü
var _mat: StandardMaterial3D = null
var _fener_mat: StandardMaterial3D = null
var _root: Node3D = null
var _arac_root: Node3D = null
var _aktif: bool = false
var _t: float = 0.0
var _an: float = 0.0
var _kisiler: Array = []                    # [d, kip, sd]
var _duyurulan: Dictionary = {}             # kavşak anahtarı → true (karmaşa bildirimi bir kez)
var _arac_dk: int = -1                      # arıza aracının geleceği abs dakika
var _arac_p: Vector2 = Vector2(1e9, 1e9)    # metre
var _yonet_j: Vector2 = Vector2(1e9, 1e9)   # px (yönetilen kavşak)
var _yonet_bas: int = 0
var _yonet_ara: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world, ek_node) -> void:
	w = world
	_ek = ek_node
	TL.SONUK_R = 0.0
	TL.YONETILEN = Vector2(1e9, 1e9)
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.7
	_fener_mat = StandardMaterial3D.new()
	_fener_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_fener_mat.albedo_color = Color(1.0, 1.0, 0.95)
	_fener_mat.emission_enabled = true
	_fener_mat.emission = Color(1.0, 1.0, 0.92)
	_fener_mat.emission_energy_multiplier = 4.0
	_rng.seed = 24911


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _yaya() -> bool:
	return w != null and w.main != null and not bool(w.main.car.driving) and not _icerde()


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	if EK.AKTIF != _aktif:
		if EK.AKTIF:
			_basla()
		else:
			_bitir()
	if not _aktif:
		return
	TL.SONUK_C = EK.MERKEZ * PX
	TL.SONUK_R = EK.YARICAP * PX
	if _arac_dk >= 0 and Game.abs_minute() >= _arac_dk:
		_arac_dk = -1
		_arac_kur()
	_kavsak_takip()


func _basla() -> void:
	_aktif = true
	_duyurulan.clear()
	TL.SONUK_C = EK.MERKEZ * PX
	TL.SONUK_R = EK.YARICAP * PX
	TL.YONETILEN = Vector2(1e9, 1e9)
	_yonet_j = Vector2(1e9, 1e9)
	_root = Node3D.new()
	_root.name = "KesintiEk"
	add_child(_root)
	if not EK.GUNDUZ_K:
		_balkonlar()          # v254: gündüz kesintisinde fenerli balkon yok
	_arac_dk = Game.abs_minute() + (0 if EK.PLANLI else 12)


func _bitir() -> void:
	_aktif = false
	if _yonet_j.x < 1e8:
		_yonetimi_birak()
	TL.SONUK_R = 0.0
	TL.YONETILEN = Vector2(1e9, 1e9)
	_kisiler.clear()
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_arac_root = null
	_arac_dk = -1
	_arac_p = Vector2(1e9, 1e9)


# ---------- kavşak ----------
func _en_yakin_sonuk(r_px: float) -> Vector2:
	var ml = w.main.lights
	if ml == null or not TL.ENABLED:
		return Vector2(1e9, 1e9)
	var pp: Vector2 = w.main.player.position
	var en: float = r_px
	var sonuc: Vector2 = Vector2(1e9, 1e9)
	for j in ml.junctions:
		var jp: Vector2 = j["p"]
		if absf(jp.x - pp.x) > r_px or absf(jp.y - pp.y) > r_px:
			continue
		if jp.distance_to(TL.SONUK_C) >= TL.SONUK_R:
			continue
		var d: float = jp.distance_to(pp)
		if d < en:
			en = d
			sonuc = jp
	return sonuc


func _kavsak_takip() -> void:
	var pp: Vector2 = w.main.player.position
	if _yonet_j.x < 1e8:
		if pp.distance_to(_yonet_j) > 14.0 * PX or not _yaya():
			_yonetimi_birak()
			return
		var gecen: int = Game.abs_minute() - _yonet_bas
		if gecen >= _yonet_ara + 4 and _yonet_ara < 12:
			_yonet_ara = gecen
			Game.toast.emit(String(YONET_ARA[_rng.randi() % YONET_ARA.size()]))
		return
	var jp: Vector2 = _en_yakin_sonuk(28.0 * PX)
	if jp.x > 1e8:
		return
	var anah: String = "%d,%d" % [int(jp.x), int(jp.y)]
	if _duyurulan.has(anah):
		return
	_duyurulan[anah] = true
	Sfx.play("korna", -4.0, 0.95)
	Game.toast.emit(String(KARMASA[_rng.randi() % KARMASA.size()]))


func _yonetimi_birak() -> void:
	var dk: int = Game.abs_minute() - _yonet_bas
	_yonet_j = Vector2(1e9, 1e9)
	TL.YONETILEN = Vector2(1e9, 1e9)
	if dk >= 5:
		Game.apply_fx({"amir": 1, "vicdan": 1})
		Game.toast.emit(YONET_SON % dk)
	else:
		Game.toast.emit(YONET_KISA)


func _yonet(jp: Vector2) -> void:
	_yonet_j = jp
	TL.YONETILEN = jp
	_yonet_bas = Game.abs_minute()
	_yonet_ara = 0
	Sfx.play("duduk", -6.0, 1.0)
	Game.toast.emit(String(YONET_BAS[_rng.randi() % YONET_BAS.size()]))


# ---------- balkondaki fenerli komşular ----------
func _balkonlar() -> void:
	var pm: Vector2 = w.main.player.position / PX
	var aday: Array = []
	var r: float = BALKON_M
	for ty in range(int(floor((pm.y - r) / 6.0)), int(floor((pm.y + r) / 6.0)) + 1):
		for tx in range(int(floor((pm.x - r) / 6.0)), int(floor((pm.x + r) / 6.0)) + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not BH.BALKON.has(k):
				continue
			for e in (BH.BALKON[k] as Dictionary).values():
				var a: Array = e
				if String(a[5]) != String(Game.region):
					continue
				var c: Vector2 = a[0]
				if not EK.karanlik(c):
					continue
				aday.append([c.distance_to(pm), a])
	aday.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	var adet: int = mini(3 + _rng.randi() % 3, aday.size())
	var dolu: Array = []
	var i: int = 0
	for e in aday:
		if i >= adet:
			break
		var a: Array = e[1]
		var c: Vector2 = a[0]
		var yb: float = float(a[4]) + float(a[2]) + 0.15
		var cakis: bool = false
		for q in dolu:
			if (q as Vector3).distance_to(Vector3(c.x, yb, c.y)) < 2.5:
				cakis = true
		if cakis:
			continue
		dolu.append(Vector3(c.x, yb, c.y))
		var di: Vector2 = BH.DIS[int(a[1])]
		_balkon_kisi(String(KOMSU[(i + Game.day) % KOMSU.size()]), c + di * 0.45, yb, di, float(i) * 1.7)
		i += 1


func _balkon_kisi(ad: String, p: Vector2, y: float, di: Vector2, sd: float) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = Vector3(p.x, y, p.y)
	nd.rotation.y = atan2(-di.x, -di.y)
	_kisiler.append([d, "konus", sd])
	# telefon feneri: göğüs hizasında, dışarı dönük küçük parlak kare
	var fm: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.07, 0.12, 0.02)
	fm.mesh = bm
	fm.material_override = _fener_mat
	fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fm.position = Vector3(p.x + di.x * 0.38, y + 1.3, p.y + di.y * 0.38)
	fm.rotation.y = nd.rotation.y
	fm.visibility_range_end = 90.0
	_root.add_child(fm)


# ---------- BOĞAZDAŞ arıza aracı ----------
func _arac_kur() -> void:
	if _root == null or not is_instance_valid(_root) or EK.JEN.is_empty():
		return
	var a: Vector2 = EK.JEN["a"]
	var f: Vector2 = EK.JEN["f"]
	var r: Vector2 = EK.JEN["r"]
	var vp: Vector2 = a - f * 4.4 + r * 5.5          # yola yanaşmış kamyonet
	var pano: Vector2 = a - f * 1.9 + r * 6.2        # kaldırımda dağıtım panosu
	_arac_p = pano
	_arac_root = Node3D.new()
	_root.add_child(_arac_root)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y0: float = TR3.at(vp.x, vp.y)
	var o: Vector3 = Vector3(vp.x, y0, vp.y)
	var r3: Vector3 = Vector3(r.x, 0.0, r.y)
	var f3: Vector3 = Vector3(f.x, 0.0, f.y)
	var beyaz: Color = Color(0.92, 0.93, 0.94)
	var tur: Color = Color(0.95, 0.5, 0.08)
	VM.box(st, o + Vector3(0.0, 1.25, 0.0) - r3 * 0.5, (r3 * 3.6 + f3 * 1.9).abs() + Vector3(0.0, 1.9, 0.0), beyaz)         # kasa
	VM.box(st, o + Vector3(0.0, 0.95, 0.0) + r3 * 1.9, (r3 * 1.4 + f3 * 1.85).abs() + Vector3(0.0, 1.3, 0.0), beyaz)        # kabin
	VM.box(st, o + Vector3(0.0, 1.35, 0.0) + r3 * 2.45, (r3 * 0.3 + f3 * 1.7).abs() + Vector3(0.0, 0.55, 0.0), Color(0.15, 0.2, 0.25))   # ön cam
	VM.box(st, o + Vector3(0.0, 1.0, 0.0) - r3 * 0.5, (r3 * 3.62 + f3 * 1.92).abs() + Vector3(0.0, 0.22, 0.0), tur)        # turuncu şerit
	VM.box(st, o + Vector3(0.0, 2.27, 0.0) + r3 * 0.6, (r3 * 0.5 + f3 * 0.9).abs() + Vector3(0.0, 0.12, 0.0), tur)         # tepe lambası
	for sx in [-1.6, 1.8]:
		for sf in [-0.85, 0.85]:
			VM.box(st, o + r3 * float(sx) + f3 * float(sf) + Vector3(0.0, 0.35, 0.0), (r3 * 0.7 + f3 * 0.25).abs() + Vector3(0.0, 0.7, 0.0), Color(0.08, 0.08, 0.08))
	# dağıtım panosu (kapağı açık) + yerde alet çantası ve ikaz konisi
	var py: float = TR3.at(pano.x, pano.y)
	var po: Vector3 = Vector3(pano.x, py, pano.y)
	VM.box(st, po + Vector3(0.0, 0.7, 0.0), (r3 * 0.9 + f3 * 0.4).abs() + Vector3(0.0, 1.4, 0.0), Color(0.55, 0.58, 0.55))
	VM.box(st, po + Vector3(0.0, 0.75, 0.0) - f3 * 0.21, (r3 * 0.8 + f3 * 0.02).abs() + Vector3(0.0, 1.2, 0.0), Color(0.12, 0.12, 0.12))   # açık iç
	VM.box(st, po + Vector3(0.0, 0.75, 0.0) - f3 * 0.5 + r3 * 0.85, (r3 * 0.03 + f3 * 0.8).abs() + Vector3(0.0, 1.2, 0.0), Color(0.5, 0.53, 0.5))   # kapak
	VM.box(st, po - f3 * 0.9 - r3 * 0.7 + Vector3(0.0, 0.12, 0.0), (r3 * 0.5 + f3 * 0.25).abs() + Vector3(0.0, 0.24, 0.0), Color(0.75, 0.1, 0.08))
	for k in 2:
		var kp: Vector3 = po - f3 * 1.6 + r3 * (float(k) * 2.4 - 1.2)
		VM.box(st, kp + Vector3(0.0, 0.2, 0.0), Vector3(0.28, 0.4, 0.28), tur)
		VM.box(st, kp + Vector3(0.0, 0.28, 0.0), Vector3(0.3, 0.08, 0.3), beyaz)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 120.0
	_arac_root.add_child(mi)
	# yan yazı (kasanın yola bakan ve kaldırıma bakan yüzünde)
	for yon in [-1.0, 1.0]:
		var lb: Label3D = Label3D.new()
		lb.text = "BOĞAZDAŞ\nARIZA EKİBİ"
		lb.font = FONT
		lb.font_size = 64
		lb.pixel_size = 0.006
		lb.modulate = Color(0.95, 0.45, 0.05)
		lb.outline_size = 0
		var n3: Vector3 = f3 * float(yon)
		lb.position = o + Vector3(0.0, 1.55, 0.0) - r3 * 0.5 + n3 * 0.97
		lb.rotation.y = atan2(n3.x, n3.z)
		lb.visibility_range_end = 60.0
		_arac_root.add_child(lb)
	# tepe lambası: turuncu döner ışık
	var ol: OmniLight3D = OmniLight3D.new()
	ol.light_color = Color(1.0, 0.55, 0.1)
	ol.omni_range = 7.0
	ol.light_energy = 1.2
	ol.shadow_enabled = false
	ol.position = o + Vector3(0.0, 2.6, 0.0) + r3 * 0.6
	_arac_root.add_child(ol)
	# ekip: panoda çalışan teknisyen + yanında fenerle bekleyen ikinci
	_ekip_kisi("yaya_amca_2", pano - f * 0.75, f, "izgara", 0.3)
	_ekip_kisi("yaya_genc_1", pano - f * 1.1 - r * 1.0, f + r * 0.6, "konus", 1.4)
	if EK.PLANLI:
		Game.toast.emit("BOĞAZDAŞ'ın turuncu kamyoneti zaten köşede: planlı bakım ekibi dağıtım panosunu açmış, iki kişi el fenerleriyle kabloların arasında.")
	else:
		Game.toast.emit("Turuncu ışıklı bir kamyonet sokağa girdi: BOĞAZDAŞ ARIZA EKİBİ. Balkonlardan alkış koptu; ekip şefi alkışı kafasıyla selamladı, sonra panoya eğildi.")


func _ekip_kisi(ad: String, p: Vector2, bak: Vector2, kip: String, sd: float) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_arac_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	var b: Vector2 = bak.normalized()
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])


# ---------- etkileşim ----------
func _yakin() -> String:
	if not ENABLED or not _aktif or w == null or w.main == null or not _yaya():
		return ""
	var pm: Vector2 = w.main.player.position / PX
	if _arac_root != null and pm.distance_to(_arac_p) < 3.5:
		return "ekip"
	if _yonet_j.x > 1e8 and _en_yakin_sonuk(9.0 * PX).x < 1e8:
		return "kavsak"
	return ""


func hud_prompt() -> Dictionary:
	var y: String = _yakin()
	if y == "ekip":
		return {"prompt": "BOĞAZDAŞ arıza ekibi", "prompt_sub": "E: ekibe sor · çay söylet · araç tutanağı", "prompt_key": "E"}
	if y == "kavsak":
		return {"prompt": "Işıksız kavşak — trafik karıştı", "prompt_sub": "E: el işaretiyle trafiği yönet", "prompt_key": "E"}
	return {}


func key_e() -> bool:
	var y: String = _yakin()
	if y == "":
		return false
	if y == "kavsak":
		var jp: Vector2 = _en_yakin_sonuk(9.0 * PX)
		w.main.menu.open("Trafik ışıkları sönük. Dört yönden araçlar kavşağa burnunu sokmuş, kimse geri adım atmıyor; bir dolmuş şoförü sana umutla bakıyor.", [
			{"t": "El işaretiyle trafiği yönet (kavşakta kal)", "cb": func() -> void: _yonet(jp)},
			{"t": "Vazgeç", "cb": func() -> void: pass},
		])
		return true
	var ops: Array = []
	ops.append({"t": "Ekibe ne zaman geleceğini sor", "cb": _ekip_sor})
	if int(Game.flags.get("kesinti_ekip", -1)) != Game.day:
		ops.append({"t": "Bakkaldan ekibe çay söylet", "cb": _ekip_cay})
		ops.append({"t": "Kaldırıma park eden araca tutanak", "cb": _ekip_tutanak})
	w.main.menu.open("Dağıtım panosu ardına kadar açık; içinden kablo demetleri sarkıyor. Teknisyen ağzında el feneriyle çalışıyor, kamyonetin yarısı kaldırımda.", ops)
	return true


func _ekip_sor() -> void:
	Game.advance_minutes(2)
	Game.toast.emit(String(EKIP_SOR[_rng.randi() % EKIP_SOR.size()]))


func _ekip_cay() -> void:
	Game.flags["kesinti_ekip"] = Game.day
	Game.advance_minutes(4)
	Game.apply_fx({"vicdan": 1})
	Game.toast.emit(EKIP_CAY)


func _ekip_tutanak() -> void:
	Game.flags["kesinti_ekip"] = Game.day
	Game.advance_minutes(6)
	Game.apply_fx({"amir": 1, "vicdan": -1})
	if _ek != null and is_instance_valid(_ek):
		_ek.uzat(8)
	Game.toast.emit(EKIP_TUTANAK)

extends Node2D
# Zabıta Simülatörü - Faz 1 prototip (Godot 4.7)
# main.gd sadece "orkestra şefi": sistemleri kurar, girdiyi doğru sisteme yönlendirir.
# Tuşlar: WASD yürü | E etkileşim/topla | Q uyar | F scooter | P telefon | M/Tab harita | K kaydet | L yükle

const WALK_SPEED := 26.0       # 3.2 m/s (8 px = 1 m) — tempolu yürüyüş, GTA'daki gibi
const RUN_SPEED := 64.0        # Shift: 8 m/s
const SCOOTER_SPEED := 72.0    # 9 m/s
const MOUSE_BUTTONS: bool = true   # v112: sol/sağ tık oyunda iş yapar (_mouse_button); false → yalnız klavye
const NEAR_DIST := 110.0
const FEET := [Vector2(-3, -3), Vector2(3, -3), Vector2(-3, 3), Vector2(3, 3)]   # gövde kutusu (≈0.75 m)

var player := Node2D.new()
var _ignore_solid: bool = false          # v41: yürürken ince engel denetimini bu adım için atla
var body = preload("res://world/player_sprite.gd").new()
var cam := Camera2D.new()
var patrol = preload("res://world/patrol.gd").new()
var npcs = preload("res://world/npc_layer.gd").new()
var missions = preload("res://systems/missions.gd").new()
var yan_gorev = preload("res://systems/yan_gorev.gd").new()   # v150 G1a: mekândan alınan yan görevler (ENABLED)
var envanter = preload("res://systems/envanter.gd").new()   # v434 E6: I ile envanter (ENABLED)
var hareket = preload("res://systems/hareket.gd").new()   # v433 E5: Space zıplama, düşme, ivme (ENABLED)
var yaya_tepki = preload("res://systems/yaya_tepki.gd").new()   # v431 E4: yayalar çarpma/koşma/bakmaya tepki verir (ENABLED)
var diyalog_secim = preload("res://systems/diyalog_secim.gd").new()   # v418 E2: işgalde konuşma seçenekleri (ENABLED)
var oturma = preload("res://systems/oturma.gd").new()   # v419 E3: bankta oturma (ENABLED)
var arac_devriye = preload("res://systems/arac_devriye.gd").new()   # v401 A1-b: araçta J = devriye hattı (ENABLED)
var dialogue = preload("res://ui/dialogue_box.gd").new()
var phone = preload("res://ui/phone.gd").new()
var pazar = preload("res://ui/pazar_panel.gd").new()
var minimap = preload("res://ui/minimap.gd").new()
var map_pins = preload("res://ui/map_pins.gd").new()
var harita_modu = preload("res://ui/harita_modu.gd").new()   # v120 Ö6 GTA tarzı harita modu (ENABLED)
var menu = preload("res://ui/menu_panel.gd").new()
var stall = preload("res://ui/stall_game.gd").new()
var title = preload("res://ui/title_screen.gd").new()
var bubbles = preload("res://world/bubbles.gd").new()
var weather = preload("res://world/weather.gd").new()
var traffic = preload("res://world/vehicles.gd").new()
var car = preload("res://world/player_car.gd").new()
var lights = preload("res://world/traffic_lights.gd").new()   # trafik ışıkları (kapatmak: traffic_lights.gd ENABLED)
var red_fine = preload("res://world/red_light_fine.gd").new()
var siren = preload("res://world/siren.gd").new()        # G: siren (kapatmak: world/siren.gd ENABLED)
var koridor = preload("res://world/tram_koridor.gd").new()   # v368 E1 tramvay hattı/yaya (kapatmak: tram_koridor.gd ENABLED)
var crossings = preload("res://world/crosswalks.gd").new()   # yaya geçitleri (kapatmak: crosswalks.gd ENABLED)
var settings = preload("res://ui/settings.gd").new()   # ayarlar (kapatmak: settings.gd ENABLED)
var flife = preload("res://world/furniture_life.gd").new()   # v42 sokak eşyası: katı eşya, kedi sevme, durak (ENABLED)
var semt_ui = preload("res://ui/semt_adi.gd").new()   # v50 H10b semt adı (ENABLED)
var copd = preload("res://world/cop_denetimi.gd").new()   # v44 H5c konteyner çevresi denetimi (ENABLED)
var bus_stop = preload("res://world/durak_otobusu.gd").new()   # v44 H5c durağa yanaşan otobüs (ENABLED)
var tram = preload("res://world/tramvay.gd").new()   # v55 U1 binilebilir T1 tramvayı (ENABLED)
var vapur = preload("res://world/vapur_hatti.gd").new()   # v64 U3 binilebilir vapur (ENABLED)
var dolmus = preload("res://world/dolmus.gd").new()   # v65 U4a dolmuşa el kaldırma (ENABLED)
var otobus = preload("res://world/otobus_hatti.gd").new()   # v67 U4 cadde durakları, binilebilir otobüs (ENABLED)
var durak_bin = preload("res://world/durak_binis.gd").new()   # v90 U4c durakta bekleyenler cadde otobüsüne biner (ENABLED)
var gece_tr = preload("res://world/gece_trafik.gd").new()   # v91 U6b gece park eden araçlar (ENABLED)
var metrobus = preload("res://world/metrobus.gd").new()   # v80 U4b metrobüs koridoru, üst geçitli istasyonlar (ENABLED)
var metrobus2 = preload("res://world/metrobus.gd").new()   # v125 U4c-2 Mecidiyeköy–Zincirlikuyu kesiti (routes.json "mb2")
var mb_aktarma = preload("res://world/metrobus_aktarma.gd").new()   # v138 U4c-3 köprü seferi (ENABLED)
var esnaf_ihbar = preload("res://world/esnaf_ihbar.gd").new()   # v139 F3e pazar dışı esnaf ihbarı (ENABLED)
var pazar_sikayet = preload("res://world/pazar_sikayet.gd").new()   # v141 F3f düşmanca pazar şikâyeti, gönül alma (ENABLED)
const MB_IKINCI_HAT: bool = true             # v125 KAPATMA: false → ikinci kesit kurulmaz (yol karoları kalır, metrobüsler durmadan gider)
var metrobus_hatlar: Array = []               # v125: tüm hatlar; "metrobus" o an oyuncuya en yakın (etkin) hat
var ust_gecit = preload("res://world/ust_gecit.gd").new()   # v87 U4c-b metrobüs üst geçidinde yürüme (ENABLED)
var simit = preload("res://world/simit_arabasi.gd").new()   # v88 U6b kaldırımda itilen simitçi arabaları (ENABLED)
var kuruyemis = preload("res://world/kuruyemis.gd").new()   # v82 U3m-c Yemiş kuruyemişçileri E menüsü (ENABLED)
var acil_arac = preload("res://world/acil_arac.gd").new()   # v85 U6b ambulans/itfaiye sireni ve yol verme (ENABLED)
var taksi = preload("res://world/taksi.gd").new()   # v69 U5 BiTaksim: telefondan taksi (ENABLED)
var scooter_agi = preload("res://world/scooter_agi.gd").new()   # v93 Ö1 Martaş/BinBen kiralık scooter ağı (ENABLED)
var scooter_surus = preload("res://world/scooter_surus.gd").new()   # v118 Ö5c sürüş hissi (ENABLED)
var street = preload("res://world/street_life.gd").new()   # sokak hayatı (kapatmak: street_life.gd ENABLED)
const CAR_LINES_TRAFFIC := ["Kardeşim zabıta arabasıyla mı çarpılır!", "Tutanağı kim tutacak şimdi, sen mi ben mi?", "Sigortam var ama sabrım yok!"]
const CAR_LINES_PED := ["Ayy! (Kenara sıçradı, iyi.)", "Zabıta bey yavaş!", "Ödüm koptu ama ben iyiyim!"]
var transit: Dictionary = {}
var food: Dictionary = {}
var events: Dictionary = {}
var tv: Dictionary = {}
var npc_lines: Dictionary = {}

var map_layer := CanvasLayer.new()
var map_bg := ColorRect.new()
var map_tex := TextureRect.new()
var map_open := false
var on_scooter := false
var _run_tired: float = 0.0
var _bump_cd: int = 0
const BUMP_LINES: Array = ["Abi dikkat!", "Önüne baksana!", "Zabıta bey, yavaş!", "Pardon pardon.", "Nereye bu acele?",
	"Ayağıma bastın ya!", "Tamam abi geçiyorum."]
const HONK_LINES: Array = ["Ne korna çalıyon be!", "Zabıta değil ambulans sanki.", "Kulağım gitti!", "Tamam, kaçtık!",
	"Bu ne hız amirim?"]
var scooter_start_min := 0
var heading := Vector2.UP
var _gull_t := 6.0
var vl
var w3d = preload("res://world3d/world3d.gd").new()
var hud = preload("res://ui/hud.gd").new()
var notify = preload("res://ui/notify.gd").new()
var last_move: Vector2 = Vector2.ZERO


func _ready() -> void:
	Game.toast.connect(_on_toast)
	Game.chapter_started.connect(_on_chapter)
	Game.day_started.connect(func(_d: int) -> void: patrol.respawn_some(weather.raining))
	transit = Game.load_dict(Game.rpath("transit.json"))
	Game.region_changed.connect(_apply_region)
	food = Game.load_dict("res://data/food.json")
	events = Game.load_dict("res://data/events.json")
	tv = Game.load_dict("res://data/tv.json")
	npc_lines = Game.load_dict("res://data/npc_lines.json")
	Game.minute_passed.connect(_on_minute)
	_build_world()
	_build_ui()
	title.settings = settings
	add_child(settings)
	settings.setup(self)
	missions.setup(dialogue, patrol)
	missions.cila.mis = missions   # v152 G1b
	missions.cila.main = self
	add_child(missions)
	yan_gorev.setup(self)
	add_child(yan_gorev)
	arac_devriye.setup(self)
	diyalog_secim.setup(self)
	yaya_tepki.setup(self)
	hareket.setup(self)
	envanter.setup(self)
	add_child(envanter)
	add_child(hareket)
	add_child(yaya_tepki)
	oturma.setup(self)
	add_child(oturma)
	add_child(diyalog_secim)
	add_child(arac_devriye)
	pazar.inspected.connect(missions.on_pazar_inspected)
	# Oyun başlık ekranıyla açılır; görevler "Yeni Oyun" seçilince akmaya başlar.


func _build_world() -> void:
	vl = preload("res://world/venue_layer.gd").new()
	vl.venues = Game.venues
	vl.world_size = Game.world_size
	vl.focus = player
	add_child(vl)
	vl.visible = false

	add_child(patrol)
	npcs.focus = player
	add_child(npcs)
	traffic.focus = player
	add_child(traffic)
	lights.traffic = traffic
	traffic.lights = lights
	add_child(lights)
	red_fine.main = self                 # kırmızıda geçme cezası (kapatmak: world/red_light_fine.gd ENABLED)
	add_child(red_fine)
	crossings.traffic = traffic
	crossings.npcs = npcs
	crossings.lights = lights
	traffic.crossings = crossings
	add_child(crossings)
	koridor.traffic = traffic
	koridor.npcs = npcs
	if preload("res://world/tram_koridor.gd").ENABLED:
		traffic.koridor = koridor
		npcs.koridor = koridor
	add_child(koridor)
	add_child(car)
	car.crash.connect(_on_car_crash)
	street.main = self
	add_child(street)
	flife.main = self
	add_child(flife)
	_park_car()

	player.add_child(body)
	player.position = _start_position()
	add_child(player)
	w3d.face_open(player.position)

	cam.enabled = false          # 2D kamera kullanılmıyor; görüntü 3D kameradan
	player.add_child(cam)
	add_child(bubbles)
	traffic.honk.connect(bubbles.say)
	koridor.zil.connect(bubbles.say)
	koridor.zil.connect(func(_p: Vector2, _t: String) -> void: Sfx.play("tramvay", -10.0, randf_range(0.95, 1.08)))
	traffic.honk.connect(func(_p: Vector2, _t: String) -> void: Sfx.play("korna", -8.0, randf_range(0.9, 1.1)))
	weather.cam = cam
	add_child(weather)
	# 2D dünya katmanları mantık için çalışır ama çizilmez; görüntü 3D sunum katmanından gelir
	for n in [patrol, npcs, traffic, car, bubbles, weather, body, street]:
		n.visible = false
	add_child(w3d)
	w3d.setup(self)
	add_child(siren)                     # w3d'den sonra: tepe lambasını onun üstüne yazar
	add_child(copd)
	copd.setup(self)
	add_child(bus_stop)
	bus_stop.setup(self)
	add_child(tram)
	tram.setup(self)
	add_child(vapur)
	vapur.setup(self)
	add_child(dolmus)
	dolmus.setup(self)
	add_child(otobus)
	otobus.setup(self)
	add_child(durak_bin)
	durak_bin.setup(self)
	add_child(gece_tr)
	gece_tr.setup(self)
	add_child(metrobus)
	metrobus.setup(self)
	metrobus_hatlar = [metrobus]
	if MB_IKINCI_HAT:
		add_child(metrobus2)
		metrobus2.setup(self, "mb2")
		metrobus_hatlar.append(metrobus2)
	add_child(mb_aktarma)
	mb_aktarma.setup(self)
	add_child(esnaf_ihbar)
	esnaf_ihbar.setup(self)
	add_child(pazar_sikayet)
	pazar_sikayet.setup(self)
	add_child(ust_gecit)
	ust_gecit.setup(self)
	add_child(simit)
	simit.setup(self)
	add_child(kuruyemis)
	kuruyemis.setup(self)
	add_child(acil_arac)
	acil_arac.setup(self)
	add_child(taksi)
	taksi.setup(self)
	phone.taxi_cb = taksi.call_taxi
	phone.taxi_info = taksi.app_info   # v86 U5c BiTaksim uygulaması
	phone.yan = yan_gorev   # v151 G1d Beyaz Hat ihbarları
	add_child(scooter_agi)
	scooter_agi.setup(self)
	scooter_surus.main = self
	siren.setup(self)
	traffic.siren = siren


# Başlangıç noktası: evin yakınında en "açık" yürünebilir karo (dar avlu yerine sokak).
# Etrafındaki 5x5 alanda en çok yürünebilir karo olan yer seçilir; karo merkezine konur.
func _start_position() -> Vector2:
	var home: Vector2 = Game.pos_of(Game.home_id)
	var ht: Vector2i = Vector2i(int(home.x / 48.0), int(home.y / 48.0))
	var best: Vector2 = Vector2.ZERO
	var best_score: int = -1
	for dy in range(-6, 7):
		for dx in range(-6, 7):
			var c: Vector2 = Vector2((ht.x + dx) * 48 + 24, (ht.y + dy) * 48 + 24)
			if not _fits(c):
				continue
			var score: int = 0
			for oy in range(-2, 3):
				for ox in range(-2, 3):
					if Game.is_land(c + Vector2(ox * 48, oy * 48)):
						score += 1
			score = score * 10 - (absi(dx) + absi(dy))     # yakın olanı da tercih et
			if score > best_score:
				best_score = score
				best = c
	if best_score >= 0:
		return best
	for r in range(0, 3000, 15):
		var q: Vector2 = Game.world_size / 2.0 + Vector2(r, 0)
		if Game.is_land(q):
			return q
	return Game.world_size / 2.0


# Oyuncuyu yerleştir ve kamerayı açık yöne çevir.
func _place_player(p: Vector2) -> void:
	player.position = p
	w3d.face_open(p)


func _build_ui() -> void:
	add_child(hud)
	semt_ui.main = self
	add_child(semt_ui)
	add_child(notify)
	hud.add_child(minimap)
	add_child(dialogue)
	add_child(phone)
	add_child(pazar)
	add_child(menu)
	add_child(stall)
	add_child(title)
	title.start_new.connect(_on_new_game)
	title.continue_game.connect(_load)

	map_layer.layer = 10
	map_layer.visible = false
	add_child(map_layer)
	map_bg.color = Color(0.03, 0.05, 0.06, 0.97)
	map_layer.add_child(map_bg)
	map_tex.texture = Game.veri_doku("mapview.png")
	map_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_tex.stretch_mode = TextureRect.STRETCH_SCALE
	map_layer.add_child(map_tex)
	map_pins.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_pins.venues = Game.venues
	map_pins.routes = Game.routes
	map_layer.add_child(map_pins)
	var hint = Label.new()
	hint.text = "M / Tab: kapat    1 2 3: detay seviyesi    Sarı: görev hedefi"
	hint.position = Vector2(16, 10)
	hint.add_theme_font_size_override("font_size", 20)
	map_layer.add_child(hint)
	if harita_modu.ENABLED:
		hint.visible = false                    # v120: ipuçları harita modunun altında
		map_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		harita_modu.main = self
		map_layer.add_child(harita_modu)


func _layout_map() -> void:
	var vp = get_viewport().get_visible_rect().size
	var s = minf(vp.x / Game.map_size.x, vp.y / Game.map_size.y) * 0.94
	var sz: Vector2 = Game.map_size * s
	var rect = Rect2((vp - sz) / 2.0, sz)
	map_bg.size = vp
	map_tex.position = rect.position
	map_tex.size = rect.size
	map_pins.size = vp
	map_pins.map_rect = rect
	map_pins.player_pct = player.position / Game.world_size * 100.0
	map_pins.target = nav_target()
	map_pins.scooters = scooter_agi.list() if scooter_agi.ENABLED else []   # v111 Ö1b
	map_pins.queue_redraw()


# Gidilecek yer: telefonda Harita'dan işaretlenen yer varsa o, yoksa görev hedefi. İşarete varınca kalkar.
func nav_target() -> Variant:
	if phone.waypoint != null:
		var wp: Vector2 = phone.waypoint
		if player.position.distance_to(wp) < 64.0:
			_on_toast("İşaretli yere vardın: %s." % phone.waypoint_name)
			phone.waypoint = null
			phone.waypoint_name = ""
		else:
			return wp
	if arac_devriye.aktif_mi():
		return arac_devriye.target_pos()
	if yan_gorev.aktif_mi():
		var yt = yan_gorev.target_pos()
		if yt != null:
			return yt
	return missions.target_pos()


# ---------- bildirimler ----------
func _on_toast(t: String) -> void:
	notify.push(t)


func _next_toast() -> void:
	pass


# ---------- girdi yönlendirme ----------
func _unhandled_input(event: InputEvent) -> void:
	var mm = event as InputEventMouseMotion
	if mm != null:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			w3d.look(mm.relative)
		return
	var mb = event as InputEventMouseButton
	if mb != null and not mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT and w3d.odak != null:
		if w3d.odak.release():
			_mouse_button(false)               # v122: kısa sağ tık = Q (basılı tutmak odak/nişan)
		return
	if mb != null and mb.pressed:
		if mb.button_index == MOUSE_BUTTON_RIGHT and MOUSE_BUTTONS and w3d.odak != null and w3d.odak.press():
			return                             # v122 Ö7: basılı tutulursa omuz üstü odak (world3d/odak3d.gd)
		if w3d.hayalet != null and w3d.hayalet.on:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				w3d.hayalet.wheel(mb.button_index == MOUSE_BUTTON_WHEEL_UP)   # v168: hayalette tekerlek = hız
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			w3d.zoom(-0.8)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			w3d.zoom(0.8)
		elif mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT:
			_mouse_button(mb.button_index == MOUSE_BUTTON_LEFT)
		return
	var ev = event as InputEventKey
	if ev == null or not ev.pressed or ev.echo:
		return
	_on_key(ev.keycode)


# v112: fare tuşları. Yürürken sol tık = E (etkileşim/konuş/topla/bin), sağ tık = Q (sözlü uyarı).
# Araçta sol = korna, sağ = araç kamerası; toplu taşımada sol = E (in / durak isteği), sağ = V (iç/dış kamera);
# scooterda sağ = V (1./3. kişi). Panel açıkken: konuşmada sol tık ilerletir, sağ tık paneli/haritayı/telefonu kapatır.
func _mouse_button(left: bool) -> void:
	if not MOUSE_BUTTONS or title.active:
		return
	if dialogue.active:
		if left:
			dialogue.handle_key(KEY_E)
		return
	if pazar.active or stall.active or menu.active or phone.active or map_open:
		if not left:
			_on_key(KEY_ESCAPE)
		return
	if car.driving:
		_on_key(KEY_H if left else KEY_V)
	elif tram.riding or vapur.riding or dolmus.riding or otobus.riding or metrobus.riding or taksi.riding:
		_on_key(KEY_E if left else KEY_V)
	elif on_scooter:
		if not left:
			_on_key(KEY_V)
	else:
		if left and w3d.odak != null and w3d.odak.click():
			return                             # v122: odaktaki hedefle etkileş
		_on_key(KEY_E if left else KEY_Q)


func _on_key(k: int) -> void:
	# Açık bir panel varsa girdi ona gider (öncelik sırası önemli).
	if title.active:
		title.handle_key(k)
		return
	if dialogue.active:
		dialogue.handle_key(k)
		return
	if pazar.active:
		pazar.handle_key(k)
		return
	if stall.active:
		stall.handle_key(k)
		return
	if menu.active:
		menu.handle_key(k)
		return
	if phone.active:
		phone.handle_key(k)
		return
	if map_open:
		if harita_modu.ENABLED and harita_modu.handle_key(k):
			return                                 # v120: harita modu (yakınlaştır, kaydır, katman, ara)
		if k == KEY_M or k == KEY_TAB or k == KEY_ESCAPE:
			_toggle_map()
		elif k >= KEY_1 and k <= KEY_3:
			map_pins.level = k - KEY_0
			map_pins.queue_redraw()
		return
	if w3d != null and w3d.hayalet != null and w3d.hayalet.on:
		# v168 P6: hayalet modunda yalnız F7 (çık), T (buraya in), Esc (duraklat) ve F3 (FPS) çalışır
		if k == KEY_F7:
			_on_toast(w3d.hayalet.toggle())
		elif k == KEY_T:
			_on_toast(w3d.hayalet.land())
		elif k == KEY_F6:
			_on_toast(w3d.hayalet.screenshot())    # v169 P6b
		elif k == KEY_ESCAPE or k == KEY_F3:
			pass
		elif (k == KEY_M or k == KEY_TAB) and w3d.hayalet.HARITA_ON:
			pass                                   # v367: hayalette M haritası açılır (tıkla = oraya uç)
		else:
			return
		if k != KEY_ESCAPE and k != KEY_F3 and k != KEY_M and k != KEY_TAB:
			return
	if oturma.oturuyor and oturma.cay_tus(k):
		return                                     # v475 E3: otururken Q = çay söyle
	match k:
		KEY_F6:
			if w3d != null and w3d.hayalet != null:
				var st: String = w3d.hayalet.screenshot()   # v169 P6b: tarama ekran görüntüsü
				if st != "":
					_on_toast(st)
		KEY_F7:
			if w3d != null and w3d.hayalet != null:
				var ht: String = w3d.hayalet.toggle()   # v168 P6 hayalet / gezgin modu
				if ht != "":
					_on_toast(ht)
		KEY_ESCAPE:
			title.open_pause()
		KEY_M, KEY_TAB:
			_toggle_map()
		KEY_I:
			if not car.driving and not _icerde():
				envanter.ac()                      # v434 E6
		KEY_J:
			if car.driving:
				arac_devriye.telsiz()              # v401 A1-b: araçta telsizden devriye hattı
			else:
				_arac_cagir()                      # v395 A1-a: telsizle aracı çağır
		KEY_R:
			missions.cila.yeniden_dene()          # v385: başarısız ana görevi yeniden dene
		KEY_P:
			phone.toggle()
			Sfx.play("tik", -8.0)
		KEY_E:
			_interact()
		KEY_Q:
			if car.driving:
				_camdan_uyar()                     # v396 A1-b: araçtan camdan sözlü uyarı
			else:
				_patrol_act(false)
		KEY_F:
			if tram.riding or vapur.riding or dolmus.riding or otobus.riding or metrobus.riding or ust_gecit.on or taksi.riding:
				return                             # v87: üst geçitteyken araç/scooter yok
			if car.driving:
				_exit_car()
			elif player.position.distance_to(car.position) < 120.0:   # v385: 10 m → 15 m
				_enter_car()
			else:
				_toggle_scooter(false)
		KEY_F3:
			hud.toggle_fps()
		KEY_F8, KEY_F9, KEY_F10, KEY_F11, KEY_F12:
			_dev_key(k)
		KEY_H:
			if car.driving:
				_honk()
		KEY_C:
			if w3d != null and w3d.bakis != null and w3d.bakis.ENABLED:
				_on_toast(w3d.bakis.cycle())          # v105 Ö0: 3. kişi → 1. kişi → sinematik
		KEY_V:
			if car.driving:
				_on_toast(w3d.cycle_car_cam())
			elif dolmus.riding and w3d.dolmus_ici != null and w3d.dolmus_ici.ENABLED:
				_on_toast(w3d.dolmus_ici.toggle_cam())   # v94: dolmuşta içeriden / dışarıdan
			elif otobus.riding and w3d.otobus_ici != null and w3d.otobus_ici.ENABLED:
				_on_toast(w3d.otobus_ici.toggle_cam())   # v95: otobüste içeriden / dışarıdan
			elif metrobus.riding and w3d.metrobus_ici != null and w3d.metrobus_ici.ENABLED:
				_on_toast(w3d.metrobus_ici.toggle_cam())   # v106: metrobüste içeriden / dışarıdan
			elif tram.riding and w3d.tram_ici != null and w3d.tram_ici.ENABLED:
				_on_toast(w3d.tram_ici.toggle_cam())       # v140: tramvayda içeriden / dışarıdan
			elif taksi.riding and w3d.taksi_ici != null and w3d.taksi_ici.ENABLED:
				_on_toast(w3d.taksi_ici.toggle_cam())      # v108: takside arka koltuk / dışarıdan
			elif not (tram.riding or vapur.riding or dolmus.riding or otobus.riding or metrobus.riding or taksi.riding) and w3d != null and w3d.bakis != null and w3d.bakis.ENABLED:
				_on_toast(w3d.bakis.toggle_fp())          # v112: yürürken / scooterda 1. kişi ↔ 3. kişi
		KEY_B:
			if tram.riding and w3d != null and w3d.tram_ici != null and w3d.tram_ici.ENABLED:
				var ty: String = w3d.tram_ici.toggle_yer()   # v141: tramvayda kapı önü ↔ körük
				if ty != "":
					_on_toast(ty)
		KEY_G:
			if car.driving and siren.ENABLED:
				_on_toast(siren.toggle())
		KEY_K:
			_save()
		KEY_L:
			_load()


func _toggle_map() -> void:
	map_open = not map_open
	map_layer.visible = map_open
	if map_open:
		if harita_modu.ENABLED:
			harita_modu.open()
		else:
			_layout_map()


# E tuşu: en anlamlı etkileşimi seç.
# Öncelik: pazar > durak/iskele > özel olaylar > ev > yakındaki işgal nesnesi > yemek/çay.
func _interact() -> void:
	if oturma.oturuyor:
		oturma.kalk()                          # v419 E3: otururken E = kalk
		return
	if taksi.riding:
		taksi.key_e()                          # v108: takside E = şoföre seslen (yoldaki duraklar karışmasın)
		return
	if w3d != null and w3d.mekan != null and w3d.mekan.inside:
		w3d.mekan.key_e()                      # v146 İ1: mekân içinde E yalnız mekâna (çıkış, tezgâh, sohbet)
		return
	if tram.key_e():
		return                                 # v55: tramvaydayken E = durakta in
	if vapur.key_e():
		return                                 # v64: iskelede sefer menüsü / vapurda güverte menüsü, yanaşınca in
	if dolmus.riding and dolmus.key_e():
		return                                 # v65: dolmuşta "İnecek var!"
	if otobus.key_e():
		return                                 # v67: durakta otobüs bekle / otobüste durak isteği, in
	if ust_gecit.key_e():
		return                                 # v87: üst geçitte (kablo satıcısı / bilgi)
	if metrobus.key_e():
		return                                 # v80: metrobüs üst geçidi / peron / yolculuk
	if kuruyemis.key_e():
		return                                 # v82: Yemiş kuruyemişçileri
	if taksi.key_e():
		return                                 # v69: gelen BiTaksim'e bin (pazarlık)
	if w3d.carsi != null and w3d.carsi.key_e():
		return                                 # v75: Mısır Çarşısı kapısı (gir/çık) ve içerideki dükkânlar
	if simit.key_e():
		return                                 # v88: simitçi arabası (al / ruhsat)
	if scooter_agi.key_e():
		return                                 # v93: ikili binen gençleri denetle
	if pazar_sikayet.key_e():
		return                                 # v141 F3f: dilekçeli pazarda tezgâh önünde gönül alma menüsü
	if w3d != null and w3d.pazar_esnaf != null and w3d.pazar_esnaf.key_e():
		return                                 # v126 F3: tezgâhın önünde o esnafı denetle
	if w3d != null and w3d.kopru_insan != null and w3d.kopru_insan.key_e():
		return                                 # v143: köprüde oltacı (selam / istavrit / olta denetimi)
	if w3d != null and w3d.reklam != null and w3d.reklam.key_e():
		return                                 # v185: kaçak afiş / reklam panosu denetimi
	var pos = player.position
	if street.interact(pos):
		return
	if w3d != null and w3d.sokak_tipleri != null and w3d.sokak_tipleri.key_e():
		return                                 # v191 D6: çöpçü, hamal, midyeci, bozacı, müzisyen...
	if w3d != null and w3d.okul_cikisi != null and w3d.okul_cikisi.key_e():
		return                                 # v205 D2b: servis şoförü, hostes, okul önü satıcıları
	if w3d != null and w3d.kurye_motor != null and w3d.kurye_motor.key_e():
		return                                 # v208 D6b: kaldırıma park eden kurye motoru
	if w3d != null and w3d.ek_e():
		return                                 # v210: ek sistemler (şantiye...) world3d.ek_etkilesim
	if w3d != null and w3d.kaldirim != null and w3d.kaldirim.key_e():
		return                                 # v190 D8: açık rögar / kiralık ilanı / değnekçi
	if w3d != null and w3d.pamuk != null and w3d.pamuk.key_e():
		return                                 # v196 D7b: kayıp kedi Pamuk bulundu
	if w3d != null and w3d.kedi_hayat != null and w3d.kedi_hayat.key_e():
		return                                 # v189 D7: gezen kedi sev / kedi teyzesi
	if flife.try_pet(pos):
		return                                 # v42: 1.5 m içinde sokak kedisi / köpeği varsa sev
	if copd.interact(pos):
		return                                 # v44: taşan konteyner / moloz / eski eşya denetimi
	if w3d.eminonu != null and w3d.eminonu.key_e():
		return                                 # v75: balık-ekmek teknesine sipariş
	if oturma.otur():
		return                                 # v419 E3: yakındaki banka otur
	var v: Dictionary = Game.nearest_venue(pos, NEAR_DIST)
	if not v.is_empty():
		var id = int(v["id"])
		var vname = String(v["n"])
		if vname.contains("pazar simülatörü") or vname.ends_with("Pazarı"):
			# hafta sonu gündüz: denetim ya da ek iş olarak tezgâh açma
			if Game.weekday() >= 5 and Game.hour() >= 8.0 and Game.hour() < 18.0:
				menu.open(vname + " (hafta sonu)", [{"t": "Denetim yap (zabıta)", "cb": pazar.open.bind(id)},
					{"t": "Tezgâh aç (ek iş, malzeme %d ₺)" % int(stall.cfg.get("maliyet", 400)), "cb": stall.open}])
			else:
				pazar.open(id)
			return
		if w3d.mekan != null and w3d.mekan.has_method("ic_tur_of") and String(w3d.mekan.ic_tur_of(v)) == "metro" and w3d.mekan.gir(v):
			return                             # v187 K7a: metro girişinde önce bilet holü (turnikede sefer menüsü)
		if _open_transit(id):
			return
		if id == int(Game.regions.get(Game.region, {}).get("hub", -1)):
			_open_intercity()
			return
		if id == 22 and not Game.flags.has("bahis_bufesi_gorusuldu"):
			Game.flags["bahis_bufesi_gorusuldu"] = true
			missions.play_event("bahis_bufesi")
			return
		if (id == 320 or id == 321) and Game.is_match_night() and not Game.flags.has("kavga_%d_%d" % [id, Game.day]):
			Game.flags["kavga_%d_%d" % [id, Game.day]] = true
			missions.play_event("taraftar_kavgasi")
			return
		var ekey = "v%d" % id
		if events.has(ekey):
			var fkey = "olay_%d_%d" % [id, Game.day]
			if Game.flags.has(fkey):
				_on_toast("Bugün buradaki olayla ilgilendin. Yarın yine gel, mutlaka yine olur.")
			else:
				Game.flags[fkey] = true
				Game.stat("olay")
				Game.ihbar_resolved(id)
				missions.play_event(ekey)
			return
		if id == Game.home_id:
			_home()
			return
		if String(v["c"]) == "ev":
			_sleep_as_guest(vname)
			return
	if patrol.nearest(pos) >= 0:
		_patrol_act(true)
		return
	if not v.is_empty() and w3d.mekan != null and w3d.mekan.gir(v):
		return                                 # v146 İ1: kahvehane/lokanta/ocakbaşı/börekçi kapısı → içeri gir
	if not v.is_empty() and _open_food(v):
		return
	if w3d.guvercin != null and w3d.guvercin.key_e():
		return                                 # v74: yemciden yem al / güvercinlere yem at
	if dolmus.key_e():
		return                                 # v65: başka iş yoksa yaklaşan dolmuşa el kaldır
	_chat_ped()


# Yayayla sohbet: tipine göre rastgele laf (data/npc_lines.json).
func _chat_ped() -> void:
	var i: int = npcs.nearest(player.position, 70.0)
	if i < 0:
		return
	chat_ped_at(i)


# v122: belirli yayayla konuş (odak3d uzaktan seslenince de çağırır).
func chat_ped_at(i: int) -> void:
	if i < 0 or i >= npcs.peds.size():
		return
	npcs.peds[i]["v"] = Vector2.ZERO
	npcs.peds[i]["t"] = 3.0
	var types: Array = npc_lines.get("tipler", [])
	var row = int(npcs.peds[i]["row"])
	if types.is_empty():
		return
	var typ = String(types[row % types.size()])
	var lines: Array = npc_lines["laflar"].get(typ, [])
	if lines.is_empty():
		return
	bubbles.say(npcs.peds[i]["p"], String(lines[randi() % lines.size()]))


# Devriye eylemi: sonuç hem bildirime hem esnafın konuşma balonuna gider.
# v388: oyuncu bir iç mekânda (mekân/cami/çarşı) mı — dışarıdaki işgaller ve yazılar o sırada yok sayılır
func _icerde() -> bool:
	if w3d == null:
		return false
	return (w3d.mekan != null and w3d.mekan.inside) or (w3d.carsi != null and w3d.carsi.inside)


# v396 A1-b: araç yavaşken (≤ 5 m/s) 13 m içindeki işgale camdan sözlü uyarı. Toplamak için inmek gerekir.
const CAM_MENZIL: float = 104.0
const CAM_HIZ: float = 40.0


func _camdan_uyar_mumkun() -> bool:
	return car.driving and absf(car.speed) <= CAM_HIZ and patrol.nearest(car.position, CAM_MENZIL) >= 0


func _camdan_uyar() -> void:
	if not car.driving:
		return
	if absf(car.speed) > CAM_HIZ:
		_on_toast("Bu hızda camdan bağırırsan yalnız rüzgâr duyar. Yavaşla.")
		return
	var i: int = patrol.nearest(car.position, CAM_MENZIL)
	if i < 0:
		return
	var ip: Vector2 = patrol.items[i]["pos"]
	var msg: String = patrol.act(car.position, false, CAM_MENZIL)
	Sfx.play("korna", -14.0, 1.4)
	var q = msg.find("\"")
	if q >= 0:
		bubbles.say(ip, msg.substr(q).replace("\"", ""))
	_on_toast("Camdan: " + msg)


func _patrol_act(collect: bool) -> void:
	if _icerde():
		return
	var at: Vector2 = player.position
	if w3d.odak != null:
		var ot: Vector2 = w3d.odak.esnaf_target()
		if ot != Vector2.INF and player.position.distance_to(ot) <= float(patrol.REACH):
			at = ot                            # v122: odaktaki esnaf (en yakındaki değil)
	if not collect and diyalog_secim.ac(at):
		return                                 # v418 E2: sözlü uyarı konuşma seçenekleriyle
	patrol_act_at(at, collect)


func patrol_act_at(at: Vector2, collect: bool) -> void:
	var i: int = patrol.nearest(at)
	if i < 0:
		return
	var ip: Vector2 = patrol.items[i]["pos"]
	var msg: String = patrol.act(at, collect)
	Sfx.play("topla" if collect else "duduk", -4.0)
	var q = msg.find("\"")
	if q >= 0:
		bubbles.say(ip, msg.substr(q).replace("\"", ""))
	_on_toast(msg)


# Bölge (şehir) değişti: zemin, mekânlar, devriye, yaya, trafik, haritalar yeniden kurulur.
func _apply_region(_r: String) -> void:
	w3d.region_changed()
	vl.venues = Game.venues
	vl.world_size = Game.world_size
	patrol.reload()
	arac_devriye.iptal_sessiz()
	npcs.respawn()
	traffic.rebuild()
	minimap.reload()
	map_tex.texture = Game.veri_doku("mapview.png")
	map_pins.venues = Game.venues
	map_pins.routes = Game.routes
	transit = Game.load_dict(Game.rpath("transit.json"))
	_place_player(_start_position())
	_park_car()
	cam.reset_smoothing()


# Zabıta aracı bölgedeki ilk "Zabıta Amirliği"nin önüne park edilir.
func _park_car() -> void:
	if car.driving:
		_exit_car()
	car.hasar = 0.0                            # v400: araç atölyeden onarılmış gelir
	for v in Game.venues:
		if String(v["n"]).contains("Zabıta Amirliği"):
			var base = Game.venue_pos(v)
			# v385: araç yola (ROAD/STREET) ve yolun yönüne paralel park edilir, önü-arkası 6 m boş olmalı
			# (eski: ilk sığan noktaya kuzeye bakarak → dar ara sokakta sıkışıp kalıyordu).
			if _arac_yerlestir(base, 40, 600):
				return
			for r in range(60, 500, 12):
				for a in 12:
					var q = base + Vector2.from_angle(a * TAU / 12.0) * r
					if car._fits_at(q, 0.0):
						car.park_at(q)
						return


# v386/v395: base çevresinde (rmin..rmax px) yola paralel, önü arkası boş park yeri bul ve aracı oraya koy.
func _arac_yerlestir(base: Vector2, rmin: int, rmax: int) -> bool:
	for r in range(rmin, rmax, 12):
		for a in 16:
			var q: Vector2 = base + Vector2.from_angle(a * TAU / 16.0) * float(r)
			var tt: int = Game.tile_type(q)
			if tt != 5 and tt != 1:
				continue
			for yon in [0.0, PI * 0.5, PI, PI * 1.5]:
				var ro: float = yon
				var ax: Vector2 = Vector2.UP.rotated(ro)
				if car._fits_at(q, ro) and car._fits_at(q + ax * 48.0, ro) and car._fits_at(q - ax * 48.0, ro) and car._fits_at(q + ax * 24.0, ro):
					car.park_at(q)
					car.rotation = ro
					return true
	return false


# v395 A1-a: J = telsizle aracı çağır. Nöbetçi memur aracı en yakın uygun yola getirir (oyun saatiyle 8 dk;
# 2 dk gerçek zaman bekleme). İç mekânda, araçta, toplu taşımada çalışmaz. KAPATMA: ARAC_CAGIR = false.
const ARAC_CAGIR: bool = true
var _cagir_t: float = 0.0


func _arac_cagir() -> void:
	if not ARAC_CAGIR or car.driving or _icerde():
		return
	if tram.riding or vapur.riding or dolmus.riding or otobus.riding or metrobus.riding or taksi.riding:
		return
	var dd: float = player.position.distance_to(car.position)
	if dd < 160.0:
		_on_toast("Araç zaten yanında (%d m). F ile bin." % int(dd / 8.0))
		return
	var simdi: float = Time.get_ticks_msec() / 1000.0
	if simdi < _cagir_t:
		_on_toast("Telsiz: \"Az önce getirdik ya amirim, %d saniye sabret.\"" % int(_cagir_t - simdi))
		return
	if not _arac_yerlestir(player.position, 24, 480):
		_on_toast("Telsiz: \"Oraya araç girmez amirim, ana yola çık.\"")
		return
	_cagir_t = simdi + 120.0
	for _i in 8:
		Game._tick()                           # 8 oyun dakikası (gün dönümü ve olaylar normal işler)
	Sfx.play("korna", -12.0, 1.3)
	_on_toast("Telsiz: \"Araç geldi amirim, %d m ilerde.\" Mini haritada beyaz-mavi kare. F ile bin." % int(player.position.distance_to(car.position) / 8.0))


func _enter_car() -> void:
	car.driving = true
	if on_scooter:
		_toggle_scooter()
	Sfx.play("korna", -12.0, 1.3)
	_on_toast("Zabıta aracına bindin. W/S gaz-fren, A/D direksiyon, F in.")


func _exit_car() -> void:
	car.driving = false
	car.speed = 0.0
	for r in range(30, 200, 8):
		for a in 8:
			var q: Vector2 = car.position + Vector2.from_angle(a * TAU / 8.0) * r
			if _fits(q):
				player.position = q
				return


func _on_car_crash(p: Vector2, text: String, hard: bool) -> void:
	Sfx.play("topla", -2.0, 0.7)
	car.hasar = minf(1.0, car.hasar + (0.25 if hard else 0.1))   # v400: kaportada çizik/ezik birikir
	arac_devriye.carpti(hard)
	bubbles.say(p, text)
	if hard:
		Game.apply_fx({"amir": -1})
		_on_toast("Sert çarpışma! Amir Rıza telsizden: \"Araç demirbaş, sen değilsin.\" (Amir -1)")


# Bölüm geçişi: kahramanı evine ışınla, sprite'ı değiştir, başlık kartı göster.
func _on_chapter(n: int, cfg: Dictionary) -> void:
	scooter_agi.cancel()                       # v93: kiralık scooter ücretsiz bırakılır
	on_scooter = false
	body.set_character(Game.hero_sprite)
	_place_player(_start_position())
	cam.reset_smoothing()
	Sfx.play("gunaydin", -4.0)
	_on_toast("BÖLÜM %d: %s — artık %s'sin." % [n, String(cfg.get("ad", "")), Game.hero])


func _on_new_game() -> void:
	Sfx.ambience(true)
	_place_player(_start_position())
	Game.toast.emit("Bölüm 1: Sicilin Başı. P ile telefonuna, M ile haritaya bak, Esc ile duraklat.")


# ---------- geliştirici kısayolları (test için; yayın sürümünde kapatılacak) ----------
const DEV_KEYS := true


func _dev_key(k: int) -> void:
	if not DEV_KEYS:
		return
	match k:
		KEY_F8:
			# sonraki bölümün ilk görevine atla
			for i in range(Game.mission_index + 1, missions.missions.size()):
				if int(missions.missions[i].get("bolum", 1)) > Game.chapter:
					Game.mission_index = i
					Game.mission_step = 0
					missions._entered = false
					_on_toast("[DEV] Bölüm atlanıyor...")
					return
		KEY_F9:
			missions._advance()
			_on_toast("[DEV] Görev adımı atlandı.")
		KEY_F10:
			var tp = missions.target_pos()
			if tp != null:
				var base: Vector2 = tp
				for r in range(0, 400, 12):
					for a in 8:
						var q = base + Vector2.from_angle(a * TAU / 8.0) * r
						if _fits(q):
							player.position = q
							cam.reset_smoothing()
							_on_toast("[DEV] Hedefe ışınlandın.")
							return
		KEY_F11:
			Game.money += 10000
			_on_toast("[DEV] +10.000 ₺")
		KEY_F12:
			Game.advance_minutes(180)
			_on_toast("[DEV] Saat 3 saat ileri: " + Game.clock_text())


# ---------- şehirler arası yolculuk ----------
func _open_intercity() -> void:
	var opts: Array = []
	for o in Game.travel_options():
		var l: Dictionary = o["link"]
		opts.append({"t": "%s → %s  (%d saat, %s ₺)" % [l["arac"], o["ad"], int(l["sure"]) / 60, Game.fmt(int(l["ucret"]))], "cb": _intercity.bind(String(o["bolge"]), l)})
	if opts.is_empty():
		_on_toast("Henüz başka şehir açılmadı. Hikâye ilerledikçe biletler açılır.")
		return
	menu.open("Şehirler arası yolculuk — Cüzdan %s ₺" % Game.fmt(Game.money), opts)


func _intercity(r: String, link: Dictionary) -> void:
	if Game.money < int(link["ucret"]):
		_on_toast("Bilet parası yok. Gişedeki abla 'taksit yok' dedi, gülümsedi.")
		return
	Game.money -= int(link["ucret"])
	Game.stat("harcama", int(link["ucret"]))
	Game.advance_minutes(int(link["sure"]))
	Game.load_region(r)
	var hub = int(Game.regions[r].get("hub", -1))
	if Game.by_id.has(hub):
		var base = Game.pos_of(hub)
		for rr in range(0, 400, 12):
			for a in 8:
				var q = base + Vector2.from_angle(a * TAU / 8.0) * rr
				if _fits(q):
					player.position = q
					cam.reset_smoothing()
					_on_toast("%s %s" % [String(link.get("an", "")), String(Game.regions[r].get("gelis", ""))])
					return


# ---------- toplu taşıma ----------
func _open_transit(station: int) -> bool:
	var opts: Array = vapur.menu_options(station)   # v64: gerçek vapur seferleri (iskele mekânında)
	for line in transit.get("lines", []):
		var stops: Array = line["stops"]
		var idx = stops.find(station)
		if idx < 0:
			continue
		if tram.ENABLED and String(line["n"]) == tram.LINE_NAME:
			opts.append({"t": "T1 tramvayını bekle ve bin — gerçek sefer (%d ₺)" % int(line["ucret"]), "cb": tram.wait_for.bind(station)})
		for j in stops.size():
			if j == idx:
				continue
			var dest = int(stops[j])
			if not Game.by_id.has(dest):
				continue
			var n_stop = 1 if bool(line.get("hepsi", false)) else absi(j - idx)
			var mins = n_stop * int(line["dk"])
			var fare = int(line["ucret"])
			var label = "%s → %s  (%d dk, %d ₺)" % [line["n"], Game.by_id[dest]["n"], mins, fare]
			var cb: Callable = _travel.bind(dest, mins, fare)
			if w3d.metro_giris != null and w3d.metro_giris.underground(String(line["n"])):
				cb = w3d.metro_giris.ride.bind(String(line["n"]), String(Game.by_id[dest]["n"]), fare, cb)   # v63 tünel ekranı
			opts.append({"t": label, "cb": cb})
	if opts.is_empty():
		return false
	menu.open("Nereye gidiyoruz? (İstanbulkard bakiyesi = cebindeki para)", opts)
	return true


func _travel(dest: int, mins: int, fare: int) -> void:
	if Game.money < fare:
		_on_toast("Bakiye yetersiz. Turnike seni reddetti, arkadaki teyze iç çekti.")
		return
	Game.money -= fare
	Game.stat("harcama", fare)
	Game.stat("yolculuk")
	Sfx.play("tramvay", -6.0)
	Game.advance_minutes(mins)
	var base = Game.pos_of(dest)
	for r in range(0, 400, 12):
		var found = false
		for a in 8:
			var q = base + Vector2.from_angle(a * TAU / 8.0) * r
			if _fits(q):
				player.position = q
				found = true
				break
		if found:
			break
	var anlar: Array = transit.get("anlar", [])
	var an = String(anlar[randi() % anlar.size()]) if not anlar.is_empty() else ""
	_on_toast("%s'e vardın. %s" % [Game.by_id[dest]["n"], an])


# ---------- yemek / çay ----------
func _open_food(v: Dictionary) -> bool:
	var vname = String(v["n"])
	var cat = String(v["c"])
	var items: Array = []
	for m in food.get("menus", []):
		if m.has("k") and vname.contains(String(m["k"])):
			items = m["items"]
			break
	if items.is_empty():
		for m in food.get("menus", []):
			if m.has("cat") and String(m["cat"]) == cat:
				items = m["items"]
				break
	if items.is_empty():
		return false
	var opts: Array = []
	for it in items:
		var label = "%s — %d ₺ (enerji %+d)" % [it["n"], int(it["f"]), int(it["e"])]
		opts.append({"t": label, "cb": _buy.bind(String(it["n"]), int(it["f"]), int(it["e"]), int(it.get("dk", 10)))})
	menu.open("%s — Enerji: %d/100   Cüzdan: %s ₺" % [vname, Game.energy, Game.fmt(Game.money)], opts)
	return true


func _buy(n: String, price: int, gain: int, mins: int) -> void:
	if Game.money < price:
		_on_toast("Para yetmedi. Garson anlayışla baktı, sen de anlayışla çıktın.")
		return
	Game.eat(price, gain)
	Sfx.play("para", -6.0)
	Game.advance_minutes(mins)
	_on_toast("%s. Enerji: %d/100" % [n, Game.energy])


# Misafirlik: akraba/arkadaş evinde gündüz çay, yemek, küçük kuzenle oyun.
func _visit_menu(vname: String) -> void:
	var opts: Array = [{"t": "Çay iç, sohbet et (20 dk, enerji +8)", "cb": _visit.bind(vname, "cay")}]
	if not Game.flags.has("ziyaret_yemek_%d" % Game.day):
		opts.append({"t": "Yemeğe kal (60 dk, enerji +40, bedava)", "cb": _visit.bind(vname, "yemek")})
	opts.append({"t": "Küçük kuzenle oyna (30 dk, vicdan +1)", "cb": _visit.bind(vname, "kuzen")})
	menu.open("Misafirlik: %s" % vname, opts)


func _visit(_vname: String, kind: String) -> void:
	match kind:
		"cay":
			Game.advance_minutes(20)
			Game.energy = mini(100, Game.energy + 8)
			_on_toast("Çay içtin. Konu bir şekilde evliliğe geldi, bir şekilde kaçtın.")
		"yemek":
			Game.flags["ziyaret_yemek_%d" % Game.day] = true
			Game.advance_minutes(60)
			Game.energy = mini(100, Game.energy + 40)
			_on_toast("Dolma, börek, pilav, bir de 'az kalmış onu da bitir'. Enerji %d" % Game.energy)
		"kuzen":
			Game.advance_minutes(30)
			Game.apply_fx({"vicdan": 1})
			Game.energy = maxi(0, Game.energy - 5)
			_on_toast("Küçük kuzen seni 'at' yaptı, 30 dk sırtında taşıdın. Vicdan +1, bel -1.")


# Ev kapısı: kira borcu varsa Nurten Hanım devreye girer (kapı kilidi olayı).
func _home() -> void:
	if Game.rent_due <= 0:
		_home_menu()
		return
	var opts: Array = []
	if Game.money >= Game.rent_due:
		opts.append({"t": "Kirayı öde (%s ₺)" % Game.fmt(Game.rent_due), "cb": _home_pay})
	if not Game.flags.has("yalvar_ay_%d" % Game.month()):
		opts.append({"t": "Nurten Hanım'a yalvar (bu ay bir kez)", "cb": _home_beg})
	opts.append({"t": "Vazgeç (arkadaş evinde kal: haritada pembe ev işaretleri)", "cb": _home_leave})
	menu.open("KAPI KİLİTLİ — Kira borcu: %s ₺   Cüzdan: %s ₺" % [Game.fmt(Game.rent_due), Game.fmt(Game.money)], opts)


func _home_pay() -> void:
	Game.pay_rent()
	_on_toast("Nurten Hanım: \"Allah razı olsun. Kombiye de bakarız (bakmayacağız).\"")
	_home_menu()


# Ev menüsü: uyu, TV izle, (air fryer varsa) yemek yap.
func _home_menu() -> void:
	var opts: Array = [{"t": "Uyu (20:00 sonrası / 06:00 öncesi)", "cb": _try_sleep}, {"t": "TV izle (45 dk)", "cb": _tv_menu}]
	if Game.flags.has("has_airfryer"):
		opts.append({"t": "Air fryer'da yemek yap (60 ₺, 30 dk)", "cb": _cook})
	menu.open("Ev — %s  •  Enerji %d" % [Game.clock_text(), Game.energy], opts)


func _tv_menu() -> void:
	var opts: Array = []
	var ch: Array = tv.get("kanallar", [])
	for i in ch.size():
		opts.append({"t": String(ch[i]["n"]), "cb": _watch.bind(i)})
	menu.open("Kumanda elinde. Hangi kanal?", opts)


func _watch(i: int) -> void:
	var c: Dictionary = tv["kanallar"][i]
	var oz: Array = c["ozet"]
	Game.advance_minutes(45)
	Game.energy = mini(100, Game.energy + 5)
	dialogue.play([{"s": "📺 " + String(c["n"]), "t": String(oz[Game.day % oz.size()]) + "\n\n(45 dakika geçti. Kanepe seni biraz dinlendirdi.)"}])


func _cook() -> void:
	if Game.money < 60:
		_on_toast("Malzeme parası yok. Air fryer boş boş döndü.")
		return
	Game.eat(60, 35)
	Game.advance_minutes(30)
	_on_toast("Air fryer'da her şeyi pişirdin: patates, tavuk, bir de yanlışlıkla bir kaşık. Enerji %d" % Game.energy)


func _home_beg() -> void:
	Game.flags["yalvar_ay_%d" % Game.month()] = true
	Game.apply_fx({"vicdan": -1})
	_on_toast("Nurten Hanım: \"Bu seferlik. Kedi bile kirasını zamanında ödüyor, bilesin.\"")
	_try_sleep()


func _home_leave() -> void:
	_on_toast("Kapı kilitli. Nurten Hanım kapıya not yapıştırmış: \"KİRA. Sevgiler.\"")


func _sleep_as_guest(vname: String) -> void:
	if Game.hour() > 6.0 and Game.hour() < 20.0:
		_visit_menu(vname)
		return
	var summary = Game.day_summary()
	Game.sleep_until_morning()
	dialogue.play([{"s": "Günün Özeti", "t": summary}])
	missions.on_sleep()
	_on_toast("Misafir kaldın (%s). Kahvaltıda menemen vardı. Ev sahibi sabah 6'da elektrik süpürgesi çalıştırdı." % vname)


func _try_sleep() -> void:
	if not missions.wants_sleep() and Game.hour() > 6.0 and Game.hour() < 20.0:
		_on_toast("Daha uyku vakti değil. (20:00 sonrası ya da sabah 06:00'dan önce)")
		return
	var summary = Game.day_summary()
	Game.sleep_until_morning()
	Sfx.play("gunaydin", -6.0)
	dialogue.play([{"s": "Günün Özeti", "t": summary}])
	missions.on_sleep()
	Game.player_pos = player.position
	Game.save_game()
	_on_toast("Günaydın! %d. gün, %s. Telefona bakmayı unutma." % [Game.day, Game.weekday_name()])


# force: binerken/kaydederken çağrılır (yasak yer uyarısı yok). F tuşu force = false ile çağırır.
func _toggle_scooter(force: bool = true) -> void:
	if scooter_agi.ENABLED:
		scooter_agi.toggle(force)              # v93: kiralık scooter ağı
		return
	if on_scooter:
		on_scooter = false
		body.set_scooter(false)
		var mins = (Game.minute - scooter_start_min + 1440) % 1440
		var fee = 15 + mins * 4
		Game.money -= fee
		_on_toast("Scooter bırakıldı. %d dk sürdün, ücret: %d ₺ (açılış 15 ₺ + dakikası 4 ₺)" % [mins, fee])
		return
	var v: Dictionary = Game.nearest_venue(player.position, NEAR_DIST, func(x: Dictionary) -> bool: return String(x["c"]) == "scooter")
	if v.is_empty():
		_on_toast("Yakında Martaş/BinBen istasyonu yok.")
		return
	on_scooter = true
	scooter_start_min = Game.minute
	body.set_scooter(true)
	_on_toast("Scooter kiralandı: " + String(v["n"]))


func _save() -> void:
	if on_scooter:
		_toggle_scooter()                      # v93: kaydederken scooter bırakılır, ücret kesilir
	Game.player_pos = player.position
	Game.save_game()


func _load() -> void:
	Sfx.ambience(true)
	if on_scooter:
		_toggle_scooter()                      # v93: yüklemeden önce sürüş biter, ücret kesilir
	if Game.load_game():
		# Eski sürüm kaydı ya da bina içine düşen konum: eve ışınla.
		body.set_character(Game.hero_sprite)
		if Game.player_pos != Vector2.ZERO and _fits(Game.player_pos):
			player.position = Game.player_pos
		else:
			player.position = _start_position()
		missions._entered = false


# ---------- her kare ----------
# v125 U4c-2: üst geçit, kapı/peron ayrıntısı, metrobüs içi ve E/HUD hep "metrobus"u okur; birden çok hat varken
# oyuncu hiçbir hatla meşgul değilse (binmemiş, beklemiyor, üst geçitte değil) en yakın istasyonlu hat etkin olur.
func _mb_sec() -> void:
	if metrobus_hatlar.size() < 2 or metrobus.riding or metrobus.waiting or ust_gecit.on:
		return
	var best = metrobus
	var bd: float = float(metrobus.dist2_to(player.position))
	for h in metrobus_hatlar:
		var d: float = float(h.dist2_to(player.position))
		if d < bd - 1.0:
			bd = d
			best = h
	metrobus = best


func _physics_process(delta: float) -> void:
	_update_daylight()
	_mb_sec()
	_ambient_gulls(delta)
	# fare: oyun sırasında yakalı (kamera), başlık/duraklatma ekranında serbest
	var want_capture: bool = not title.active and not (map_open and harita_modu.ENABLED)   # v120: haritada fare serbest
	if MOUSE_BUTTONS and preload("res://ui/style.gd").CLICK_ROWS and (menu.active or phone.active or pazar.wants_mouse() or stall.wants_mouse() or dialogue.wants_mouse()):
		want_capture = false                   # v121 Ö7: menü/telefon satırları fareyle seçilir
	if want_capture and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif not want_capture and Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var busy: bool = title.active or map_open or dialogue.active or phone.active or pazar.active or menu.active or stall.active
	if not busy:
		if w3d != null and w3d.hayalet != null and w3d.hayalet.on:
			last_move = Vector2.ZERO               # v168: hayalet modunda oyuncu yerinde bekler
		elif vapur.riding:
			vapur.deck_move(delta)                 # v66 U3b: güvertede yürünür; v68 araba vapurunda araç güvertede durur
		elif oturma.adim(delta):
			pass                                   # v419 E3: bankta oturuyor (W/A/S/D kalkar)
		elif car.driving:
			_drive(delta)
		elif tram.riding or dolmus.riding or otobus.riding or metrobus.riding or taksi.riding:
			last_move = Vector2.ZERO               # v55: tramvayda yürünmez, konumu tramvay verir
		else:
			_move(delta)
		missions.update(player.position)
		yan_gorev.update(player.position)
	minimap.player_pos = player.position
	minimap.arac = null if car.driving else car.position   # v391: aracın yeri mini haritada
	minimap.heading = heading
	minimap.cam_fwd = w3d.forward_px()
	minimap.karakter = null
	if w3d != null and w3d.hayalet != null and w3d.hayalet.on and w3d.hayalet.HARITA_ON:
		minimap.player_pos = w3d.hayalet.focus_px()   # v367: hayalette mini harita kamerayla kayar
		minimap.heading = w3d.forward_px()
		minimap.karakter = player.position
	phone.player_pos = player.position
	var mt = nav_target()
	minimap.target = mt
	if Game.ihbar.is_empty():
		minimap.ihbar = null
	else:
		minimap.ihbar = Game.pos_of(int(Game.ihbar["id"]))
	_update_hud()


func _move(delta: float) -> void:
	var fwd_in: float = float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var side_in: float = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	# yön kameraya göre: W kameranın baktığı yöne yürür
	var dir: Vector2 = w3d.forward_px() * fwd_in + w3d.right_px() * side_in
	if on_scooter and scooter_surus.ENABLED:
		scooter_surus.move(delta, dir)         # v118 Ö5c: hızlanma, fren, viraj, sarsıntı, düşme
		return
	last_move = dir
	if dir == Vector2.ZERO:
		return
	heading = dir
	var tired: float = 0.65 if Game.energy < 15 else 1.0
	var spd: float = WALK_SPEED
	if on_scooter:
		spd = SCOOTER_SPEED * scooter_agi.speed_factor()   # v93: şarj azsa yavaş, bitince durur
	elif Input.is_key_pressed(KEY_SHIFT) and Game.energy > 5:
		spd = RUN_SPEED
		_run_tired += delta
		if _run_tired > 20.0:                  # 20 sn koşu = 1 enerji
			_run_tired = 0.0
			Game.energy = maxi(0, Game.energy - 1)
	spd *= preload("res://world3d/terrain3d.gd").walk_factor(player.position, dir)   # v59: yokuş yukarı yavaş
	if not on_scooter:
		spd *= hareket.hiz_carpani()          # v433 E5: hızlanma + iniş sendelemesi
	var step: Vector2 = dir.normalized() * spd * tired * delta
	# Eksen eksen dene: duvara çarpınca kayarak ilerler.
	var p: Vector2 = player.position
	_ignore_solid = Game.solid_at(p, 3.0)      # v41: engelin içinde kaldıysa (sonradan kuruldu) çıkabilsin
	if _fits(p + step):
		p += step
	elif _fits(p + Vector2(step.x, 0)):
		p.x += step.x
	elif _fits(p + Vector2(0, step.y)):
		p.y += step.y
	_ignore_solid = false
	player.position = p
	if not ust_gecit.on:
		_push_peds(p)                          # v87: geçitteyken aşağıdaki yayalara çarpılmaz


# Oyuncu yayanın içinden geçmesin: çok yakındaki yayayı yana kaydır (yaya yürünebilir zeminde kalır).
func _push_peds(p: Vector2) -> void:
	var i: int = npcs.find_near(p, 9.0)
	if i < 0:
		return
	var pp: Vector2 = npcs.peds[i]["p"]
	var away: Vector2 = (pp - p)
	if away.length() < 0.01:
		away = Vector2.RIGHT
	var to: Vector2 = p + away.normalized() * 10.0
	if Game.is_land(to):
		npcs.peds[i]["p"] = to
	if Time.get_ticks_msec() > _bump_cd:
		_bump_cd = Time.get_ticks_msec() + 2500
		bubbles.say(pp, BUMP_LINES[randi() % BUMP_LINES.size()])


# Korna (araçtayken H): yakındaki yayalar kaçışır, önündeki araç laf atar.
func _honk() -> void:
	Sfx.play("korna", -4.0)
	for i in npcs.peds.size():
		var pp: Vector2 = npcs.peds[i]["p"]
		var d: Vector2 = pp - car.position
		if d.length() < 120.0:
			npcs.peds[i]["v"] = d.normalized() * 30.0
			npcs.peds[i]["t"] = 1.5
	var j: int = npcs.find_near(car.position, 120.0)
	if j >= 0:
		bubbles.say(npcs.peds[j]["p"], HONK_LINES[randi() % HONK_LINES.size()])


# Sürüş: araç hareket eder, oyuncu aracın içinde taşınır; trafik ve yayalarla temas kontrolü.
func _drive(delta: float) -> void:
	last_move = Vector2.ZERO
	car.drive(delta)
	player.position = car.position
	heading = Vector2.UP.rotated(car.rotation)
	if absf(car.speed) < 120.0:
		return
	var vks: Array = w3d._veh_kind if w3d != null else []
	for vi in traffic.vehicles.size():
		var v: Dictionary = traffic.vehicles[vi]
		var tp: Vector2 = traffic.position_of(v)
		var hit_r: float = 34.0
		if vks.size() == traffic.vehicles.size():
			var vk: String = String((vks[vi] as Array)[0])
			if vk == "kurye":
				hit_r = 20.0                        # v91: motosiklet ince
			elif vk == "bus" or vk == "metrobus" or vk == "itfaiye" or vk == "cop":
				hit_r = 44.0                        # uzun gövde
		if tp.distance_to(car.position) < hit_r:
			car.speed = -car.speed * 0.4
			bubbles.say(tp, CAR_LINES_TRAFFIC[randi() % CAR_LINES_TRAFFIC.size()])
			Sfx.play("korna", -6.0, 0.9)
			Game.apply_fx({"amir": -1, "vicdan": -1})
			return
	var pi: int = npcs.nearest(car.position, 34.0)
	if pi >= 0:
		var pp: Vector2 = npcs.peds[pi]["p"]
		var car_pos: Vector2 = car.position
		var away: Vector2 = (pp - car_pos).normalized()
		var jump = pp + away * 60.0
		if Game.is_land(jump):
			npcs.peds[pi]["p"] = jump
		bubbles.say(pp, CAR_LINES_PED[randi() % CAR_LINES_PED.size()])


# Ayak hizasındaki kutunun dört köşesi de yürünebilir karoda mı?
func _fits(p: Vector2) -> bool:
	if w3d != null and w3d.mekan != null and w3d.mekan.inside:
		return w3d.mekan.fits(p)               # v146 İ1: mekân içinde yalnız oda yürünür
	if w3d.carsi != null and w3d.carsi.inside:
		return w3d.carsi.fits(p)               # v75: çarşı içinde yalnız koridor yürünür
	if ust_gecit.on:
		return ust_gecit.fits(p)               # v87: üst geçitte yalnız merdiven + döşeme yürünür
	for o in FEET:
		if not Game.is_land(p + o):
			return false
	if not _ignore_solid and Game.solid_at(p, 3.0):
		return false                           # v41: refüj vb. ince engel
	return true


# Yağmurda şemsiye yoksa ıslanırsın: her 30 dakikada ekstra enerji kaybı.
func _on_minute(_d: int, m: int) -> void:
	if m % 30 == 0 and weather.raining and not Game.flags.has("has_semsiye"):
		Game.energy = maxi(0, Game.energy - 1)
		if m % 120 == 0:
			_on_toast("Sırılsıklam oldun. Trendoş'ta şemsiye var, söyleyeyim.")


# Su kenarındaysan ara sıra martı sesi.
func _ambient_gulls(delta: float) -> void:
	if Game.paused:
		return
	_gull_t -= delta
	if _gull_t > 0.0:
		return
	_gull_t = randf_range(7.0, 18.0)
	for o in [Vector2(150, 0), Vector2(-150, 0), Vector2(0, 150), Vector2(0, -150)]:
		if Game.tile_type(player.position + o) == 0:
			Sfx.play("marti", -10.0, randf_range(0.9, 1.15))
			return


# Gün/gece 3D katmanda (world3d.gd _update_daylight).
func _update_daylight() -> void:
	pass


func _update_hud() -> void:
	var st: Dictionary = {
		"time": Game.clock_text(),
		"day": "%s\n%d. gün · %d %s" % [Game.weekday_name(), Game.day, Game.day_of_month(), ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"][preload("res://world3d/agac_ruzgar3d.gd").takvim_ayi() - 1]],   # v246 takvim ayı
		"money": "%s ₺" % Game.fmt(Game.money),
		"energy": Game.energy,
		"stats": "Amir %d   ·   Esnaf %d   ·   Vicdan %d" % [Game.amir, Game.esnaf, Game.vicdan],
		"unread": phone.unread_count(),
		"objective": yan_gorev.hud_hedef(missions),   # v385: başarısız görev kartı (yan_gorev.gd)
	}
	var adt: String = arac_devriye.hud_text()
	if adt != "":
		st["objective"] = adt                   # v401 A1-b: araç devriyesi kartı
	if on_scooter:
		st["stats"] = String(st["stats"]) + "   ·   SCOOTER"
	if car.driving:
		st["prompt"] = "Zabıta aracı"
		st["prompt_sub"] = "W/S gaz-fren · A/D direksiyon · Space el freni · H korna · J devriye · F ile in"
		st["prompt_key"] = "F"
		if _camdan_uyar_mumkun():
			st["prompt"] = "Kaldırım işgali (araçtan)"     # v396 A1-b
			st["prompt_sub"] = "Q: camdan uyar  ·  toplamak için F ile in"
			st["prompt_key"] = "Q"
	elif patrol.nearest(player.position) >= 0:
		st["prompt"] = "Kaldırım işgali"
		st["prompt_sub"] = "E ile topla  ·  Q ile sözlü uyar"
	elif oturma.oturuyor:
		st["prompt"] = "Bankta oturuyorsun"            # v419 E3
		st["prompt_sub"] = "Saat hızlı akar, enerji dolar  ·  Q çay söyle  ·  E ya da W/A/S/D ile kalk"
		st["prompt_key"] = "E"
	elif oturma.otur_mumkun():
		st["prompt"] = "Bank"
		st["prompt_sub"] = "E ile otur"
		st["prompt_key"] = "E"
	else:
		var v: Dictionary = Game.nearest_venue(player.position, NEAR_DIST)
		if not v.is_empty():
			st["prompt"] = String(v["n"])
			st["prompt_sub"] = String(v["d"])
		elif player.position.distance_to(car.position) < 80.0:
			st["prompt"] = "Zabıta aracına bin"
			st["prompt_key"] = "F"
		elif npcs.find_near(player.position, 40.0) >= 0:
			st["prompt"] = "Vatandaş"
			st["prompt_sub"] = "E ile laf at"
	var scp: Dictionary = scooter_agi.hud_prompt()
	if not scp.is_empty():
		st.merge(scp, true)                    # v93: kiralık scooter (yakında / sürüşte)
	if not car.driving and not on_scooter and player.position.distance_to(car.position) < 120.0:
		st["prompt"] = "Zabıta aracına bin"        # v385: araç yanındayken mekân/scooter yazısı onu gizlemesin
		st["prompt_sub"] = "F ile bin  ·  W/S gaz-fren · A/D direksiyon"
		st["prompt_key"] = "F"
	if not car.driving:
		var cpp: Dictionary = copd.hud_prompt(player.position)
		if not cpp.is_empty():
			st.merge(cpp, true)
	var sp: Dictionary = street.hud_prompt(player.position)
	if not sp.is_empty():
		st.merge(sp, true)
	var tp: Dictionary = tram.hud_prompt()
	if not tp.is_empty():
		st.merge(tp, true)                     # v55: tramvay bekleme / yolculuk
	var vpp: Dictionary = vapur.hud_prompt()
	if not vpp.is_empty():
		st.merge(vpp, true)                    # v64: vapur iskelesi / güverte
	var kpp: Dictionary = taksi.hud_prompt()
	if not kpp.is_empty():
		st.merge(kpp, true)                    # v69: BiTaksim geliyor / bekliyor
	var opp: Dictionary = otobus.hud_prompt()
	if not opp.is_empty():
		st.merge(opp, true)                    # v67: otobüs durağı / yolculuk
	var mpp: Dictionary = metrobus.hud_prompt()
	if not mpp.is_empty():
		st.merge(mpp, true)                    # v80: metrobüs üst geçidi / peron / yolculuk
	if w3d != null and w3d.pazar_esnaf != null:
		var pzp: Dictionary = w3d.pazar_esnaf.hud_prompt()
		if not pzp.is_empty():
			st.merge(pzp, true)                # v126 F3: tezgâh başında esnaf
	var gnp: Dictionary = pazar_sikayet.hud_prompt()
	if not gnp.is_empty():
		st.merge(gnp, true)                    # v141 F3f: gönül alma
	if String(st.get("prompt", "")) == "" and w3d != null and w3d.kopru_insan != null:
		var kip: Dictionary = w3d.kopru_insan.hud_prompt()
		if not kip.is_empty():
			st.merge(kip, true)                # v143: köprü oltacısı
	if String(st.get("prompt", "")) == "" and w3d != null and w3d.reklam != null:
		var rkp: Dictionary = w3d.reklam.hud_prompt()
		if not rkp.is_empty():
			st.merge(rkp, true)                # v185: kaçak afiş / pano
	if String(st.get("prompt", "")) == "" and w3d != null and w3d.sokak_tipleri != null:
		var stp: Dictionary = w3d.sokak_tipleri.hud_prompt()
		if not stp.is_empty():
			st.merge(stp, true)                # v191: sokak insan tipleri
	if String(st.get("prompt", "")) == "" and w3d != null and w3d.okul_cikisi != null:
		var okp: Dictionary = w3d.okul_cikisi.hud_prompt()
		if not okp.is_empty():
			st.merge(okp, true)                # v205: okul önü
	if String(st.get("prompt", "")) == "" and w3d != null and w3d.kurye_motor != null:
		var kmp: Dictionary = w3d.kurye_motor.hud_prompt()
		if not kmp.is_empty():
			st.merge(kmp, true)                # v208: kurye motoru
	if String(st.get("prompt", "")) == "" and w3d != null:
		var ekp: Dictionary = w3d.ek_prompt()
		if not ekp.is_empty():
			st.merge(ekp, true)                # v210: ek sistemler (world3d.ek_etkilesim)
	if String(st.get("prompt", "")) == "" and w3d != null and w3d.kaldirim != null:
		var kdp: Dictionary = w3d.kaldirim.hud_prompt()
		if not kdp.is_empty():
			st.merge(kdp, true)                # v190: rögar / ilan / değnekçi
	if String(st.get("prompt", "")) == "" and w3d != null and w3d.pamuk != null:
		var pmp: Dictionary = w3d.pamuk.hud_prompt()
		if not pmp.is_empty():
			st.merge(pmp, true)                # v196: Pamuk
	if String(st.get("prompt", "")) == "" and w3d != null and w3d.kedi_hayat != null:
		var khp: Dictionary = w3d.kedi_hayat.hud_prompt()
		if not khp.is_empty():
			st.merge(khp, true)                # v189: kedi / kedi teyzesi
	var ugp: Dictionary = ust_gecit.hud_prompt()
	if not ugp.is_empty():
		st.merge(ugp, true)                    # v87: üst geçitte yürürken
	if String(st.get("prompt", "")) == "":
		var sap: Dictionary = simit.hud_prompt()
		if not sap.is_empty():
			st.merge(sap, true)                # v88: simitçi arabası (başka yazı yoksa)
	var kyp: Dictionary = kuruyemis.hud_prompt()
	if not kyp.is_empty():
		st.merge(kyp, true)                    # v82: Yemiş kuruyemişçileri
	if _icerde():
		st.erase("prompt")                     # v388: iç mekânda dışarıdaki işgal/mekân/araç yazısı görünmez
		st.erase("prompt_sub")
		st.erase("prompt_key")
	if w3d.carsi != null:
		var cpp2: Dictionary = w3d.carsi.hud_prompt()
		if not cpp2.is_empty():
			st.merge(cpp2, true)               # v75: çarşı kapısı / dükkân
	if w3d.mekan != null:
		var mkp: Dictionary = w3d.mekan.hud_prompt()
		if not mkp.is_empty():
			st.merge(mkp, true)                # v146 İ1: mekân kapısı / tezgâh / sohbet
	if String(st.get("prompt", "")) == "" and w3d.eminonu != null:
		var epp: Dictionary = w3d.eminonu.hud_prompt()
		if not epp.is_empty():
			st.merge(epp, true)                # v75: balık-ekmek teknesi
	if String(st.get("prompt", "")) == "" and w3d.guvercin != null:
		var gpp: Dictionary = w3d.guvercin.hud_prompt()
		if not gpp.is_empty():
			st.merge(gpp, true)                # v74: yemci / güvercinlere yem at
	if dolmus.riding or String(st.get("prompt", "")) == "":
		var dpp: Dictionary = dolmus.hud_prompt()
		if not dpp.is_empty():
			st.merge(dpp, true)                # v65: dolmuş (başka yazı yoksa)
	if dialogue.active:
		st.erase("prompt")                     # v389: konuşma kutusunun arkasında mekân kartı görünmesin
		st.erase("prompt_sub")
		st.erase("prompt_key")
	hud.update_state(st)

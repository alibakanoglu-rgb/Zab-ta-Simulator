extends Node
# Autoload "Game": oyunun tek doğruluk kaynağı.
# Zaman, para, ölçüler (amir/esnaf/vicdan), bayraklar, kayıt/yükleme ve ortak veri burada.

signal minute_passed(day: int, minute: int)
signal day_started(day: int)
signal stats_changed
signal toast(text: String)
signal chapter_started(n: int, cfg: Dictionary)
signal region_changed(region: String)

const WORLD_SCALE := 48.0                 # 1 harita pikseli = 1 karo = 48 dünya pikseli
const BLOK = preload("res://world3d/buyuk_blok.gd")
const KC = preload("res://world3d/kapalicarsi_dis3d.gd")   # v371 L2 koca blok içi
const CAMI = preload("res://world3d/cami_plan.gd")   # v369 L1 gerçek ölçülü camiler
const WALKABLE := [1, 2, 4, 5, 6, 7, 8, 13]    # tilegen.py: sokak, meydan, park, cadde, ray, köprü, rıhtım, kum
const SAVE_PATH := "user://kayit.json"
const SECONDS_PER_GAME_MINUTE := 1.0   # 1 gerçek saniye = 1 oyun dakikası (1 gün = 24 dk)
const SALARY := 42500                  # kurgusal memur maaşı, ayın 15'i
const DAYS_IN_MONTH := 30

var venues: Array = []
var routes: Array = []
var by_id: Dictionary = {}
var land: Image
var blocked_rects: Array = []            # set_blockers() ile
var blocked_bounds: Rect2 = Rect2()
var solid_sets: Dictionary = {}          # v41: ince katı engeller, anahtar → [[a: Vector2, b: Vector2, r: float], ...] (set_solids)
var _solid_grid: Dictionary = {}         # Vector2i(64 px hücre) → kapsül listesi
var _kg: Dictionary = {}                 # v465: anahtar → {hücre → o anahtarın kapsülleri}
var _hucre_k: Dictionary = {}            # v465: hücre → {anahtar: true}
const SOLID_CELL: float = 64.0
var map_size := Vector2(1408, 768)        # karo sayısı (bölgeye göre)
var world_size := map_size * WORLD_SCALE
var regions: Dictionary = {}
var region := "istanbul"
var region_dir := "res://data"

# --- kalıcı durum (kaydedilir) ---
var day := 1
var minute := 8 * 60
var money := 6400
var debt := 18750          # kredi kartı borcu
var amir := 0
var esnaf := 0
var vicdan := 0
var flags: Dictionary = {}
var mission_index := 0
var mission_step := 0
var player_pos := Vector2.ZERO
var energy := 80            # 0-100; yemek ve uyku doldurur
var rent_due := 0           # ödenmemiş kira (kapı kilidi buna bağlı)
var rent := 22000           # aylık kira (bölüme göre değişir), ayın 1'i
var chapter := 1
var hero := "Ahmet"
var hero_sprite := "zabita"
var home_id := 328

var totals: Dictionary = {}     # kalıcı toplam sayaçlar (başarımlar için)
var achievements: Array = []     # data/achievements.json
var orders: Array = []           # bekleyen siparişler: {due, t, e, flag}
var ihbar: Dictionary = {}       # aktif telsiz ihbarı: {id, due, ad}
var event_ids: Array = []        # bu bölgedeki olay mekânları (events.json "v<id>")
var day_stats: Dictionary = {}   # günlük özet: harcama, toplama, uyarı, olay, denetim
var _acc := 0.0
var paused := false


func _ready() -> void:
	achievements = load_dict("res://data/achievements.json").get("liste", [])
	regions = load_dict("res://data/regions.json")
	load_region("istanbul")


# Bölgeye özel dosya yolu; bölgede yoksa ortak data/ klasörüne düşer.
# v441: bölgeye özgü dosyalar ortak data/ klasörüne SESSİZCE düşmez (gerçek ölçekli haritada eski şematik haritanın
# kampüs/blok/devriye verisi yanlış yerde kullanılıyordu). Eksikse uyarı yazılır ve bölge yolu döner (çağıran boş veri alır).
const BOLGE_OZEL: Array = ["venues.json", "routes.json", "tiles.png", "mapview.png", "transit.json", "devriye.json",
	"blok_ac.json", "kampus.json", "height.png", "seyir.json", "bina.png", "kapalicarsi.json"]


# v444: bölge veri resimleri (tiles/bina/height) karo kimliği taşır, bir bit bile değişmemeli. Editörde ham PNG
# doğrudan okunur (Import sekmesindeki sıkıştırma/küçültme ayarından bağımsız); dışa aktarılmış oyunda içe aktarılmış
# doku okunur, sıkıştırılmışsa açılır ve hata yazılır (Ali 13.12: harita sular altında — zemin hiç çizilmiyordu).
func veri_resmi(file: String) -> Image:
	var p: String = rpath(file)
	var img: Image = null
	if FileAccess.file_exists(p) and p.get_extension().to_lower() == "png":
		var bayt: PackedByteArray = FileAccess.get_file_as_bytes(p)   # load_from_file res:// için "export'ta çalışmaz" uyarısı basar
		if bayt.size() > 0:
			img = Image.new()
			if img.load_png_from_buffer(bayt) != OK:
				img = null
	if img == null and ResourceLoader.exists(p):
		var t: Texture2D = load(p) as Texture2D
		if t != null:
			img = t.get_image()
	if img == null:
		return null
	if img.is_compressed():
		push_error("Bölge resmi sıkıştırılarak içe aktarılmış (veri bozulur): " + p + " — Import sekmesinde Compress Mode: Lossless yapıp Reimport et.")
		img.decompress()
	if img.get_format() != Image.FORMAT_RGB8 and img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img


# Görüntü dokusu (mapview.png): içe aktarılmamışsa ham PNG'den kurulur; bölge başına önbellekte.
var _doku_onbellek: Dictionary = {}
func veri_doku(file: String) -> Texture2D:
	var p: String = rpath(file)
	if _doku_onbellek.has(p):
		return _doku_onbellek[p]
	var t: Texture2D = null
	if ResourceLoader.exists(p):
		t = load(p) as Texture2D
	if t == null:
		var img: Image = veri_resmi(file)
		if img != null:
			t = ImageTexture.create_from_image(img)
	if t != null:
		_doku_onbellek[p] = t
	return t


func rpath(file: String) -> String:
	var p = region_dir + "/" + file
	if FileAccess.file_exists(p) or ResourceLoader.exists(p):
		return p
	if region_dir != "res://data" and BOLGE_OZEL.has(file):
		if file != "blok_ac.json" and file != "bina.png" and file != "kapalicarsi.json":
			push_warning("Bölge dosyası yok (ortak data/ kullanılmadı): " + p)
		return p
	return "res://data/" + file


# Bölge (şehir) yükle: harita boyutu, mekânlar, hatlar, karo haritası. Dünya katmanları region_changed ile yeniden kurulur.
func load_region(r: String) -> void:
	var cfg: Dictionary = regions.get(r, {})
	if cfg.is_empty():
		push_error("Bölge bulunamadı: " + r)
		return
	region = r
	region_dir = String(cfg["dir"])
	var ms: Array = cfg.get("map_size", [1408, 768])
	map_size = Vector2(float(ms[0]), float(ms[1]))
	world_size = map_size * WORLD_SCALE
	venues = _load_json(rpath("venues.json"))
	routes = _load_json(rpath("routes.json"))
	by_id.clear()
	for v in venues:
		by_id[int(v["id"])] = v
	land = veri_resmi("tiles.png")
	if land == null or land.get_width() != int(map_size.x) or land.get_height() != int(map_size.y):
		push_error("Bölge karo verisi okunamadı ya da boyu tutmuyor: %s (%s)" % [rpath("tiles.png"), str(map_size)])
	if CAMI.ENABLED:
		CAMI.clear(land, venues, world_size)   # v369 L1: cami harim/avlu altı meydan, mekân noktası avluya
	BLOK.apply(land, rpath("blok_ac.json"))   # v371 L2: koca blokların içine ara sokak + han avlusu (buyuk_blok.gd ENABLED)
	KC.yenile()                             # v393 Kapalıçarşı ayak izi + kapı noktası (kapalicarsi_dis3d.gd ENABLED)
	flags["bolge_" + r] = true      # bir kez gidilen bölge şehirler arası yolculukta açık kalır
	ihbar = {}
	event_ids.clear()
	var evs: Dictionary = load_dict("res://data/events.json")
	for v in venues:
		if evs.has("v%d" % int(v["id"])):
			event_ids.append(int(v["id"]))
	region_changed.emit(r)


func _load_json(path: String) -> Array:
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error(path + " bulunamadı")
		return []
	var data: Variant = JSON.parse_string(f.get_as_text())
	if data is Array:
		return data
	return []


func load_dict(path: String) -> Dictionary:
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error(path + " bulunamadı")
		return {}
	var data: Variant = JSON.parse_string(f.get_as_text())
	if data is Dictionary:
		return data
	return {}


# ---------- yardımcılar ----------
func venue_pos(v: Dictionary) -> Vector2:
	return Vector2(float(v["x"]) / 100.0 * world_size.x, float(v["y"]) / 100.0 * world_size.y)


func pos_of(id: int) -> Vector2:
	if by_id.has(id):
		return venue_pos(by_id[id])
	return Vector2.ZERO


# Yürünebilirlik: dünya noktasının düştüğü karonun türüne bakılır (tiles.png R kanalı).
func tile_type(p: Vector2) -> int:
	var q = p / WORLD_SCALE
	if q.x < 0.0 or q.y < 0.0 or q.x >= land.get_width() or q.y >= land.get_height():
		return -1
	return land.get_pixel(int(q.x), int(q.y)).r8


func is_land(p: Vector2) -> bool:
	if not WALKABLE.has(tile_type(p)):
		return false
	if not blocked_rects.is_empty() and blocked_bounds.has_point(p):
		for r in blocked_rects:
			if (r as Rect2).has_point(p):
				return false
	return true


# Geçici engeller (dünya pikseli dikdörtgenleri): ör. hafta sonu pazar tezgâhları (world3d/pazar3d.gd yazar).
func set_blockers(rects: Array) -> void:
	blocked_rects = rects
	blocked_bounds = Rect2()
	for i in rects.size():
		var r: Rect2 = rects[i]
		blocked_bounds = r if i == 0 else blocked_bounds.merge(r)


# v41: ince katı engeller (refüj, ileride sokak eşyası): her biri a-b doğru parçası çevresinde r yarıçaplı kapsül
# (dünya pikseli). Yalnız oyuncunun yürüme/sürüş denetimi kullanır (main._fits, player_car._fits_at);
# is_land'e girmez, yani yaya/araç doğma ve rota hesapları değişmez. Boş liste o anahtarı siler.
func set_solids(key: String, caps: Array) -> void:
	# v465 akıcılık: eskiden her çağrı BÜTÜN kümelerden ızgarayı baştan kuruyordu (süsleme sistemleri 50-70 m'de bir
	# çağırınca karede ~100 ms); artık yalnız bu anahtarın eski + yeni hücreleri yeniden birleştirilir.
	var eski: Dictionary = _kg.get(key, {})
	var yeni: Dictionary = {}
	for e in caps:
		_grid_put_to(yeni, e)
	if caps.is_empty():
		solid_sets.erase(key)
		_kg.erase(key)
	else:
		solid_sets[key] = caps
		_kg[key] = yeni
	var hucreler: Dictionary = {}
	for gk in eski:
		hucreler[gk] = true
		var ks: Dictionary = _hucre_k.get(gk, {})
		ks.erase(key)
	for gk2 in yeni:
		hucreler[gk2] = true
		if not _hucre_k.has(gk2):
			_hucre_k[gk2] = {}
		(_hucre_k[gk2] as Dictionary)[key] = true
	for gk3 in hucreler:
		_hucre_birlestir(gk3)


# v465: bir hücrenin birleşik listesi (_solid_grid) o hücreye kaydı olan anahtarlardan yeniden kurulur
func _hucre_birlestir(gk: Vector2i) -> void:
	var ks: Dictionary = _hucre_k.get(gk, {})
	if ks.is_empty():
		_hucre_k.erase(gk)
		_solid_grid.erase(gk)
		return
	var lst: Array = []
	for k in ks:
		var kd: Dictionary = _kg.get(k, {})
		if kd.has(gk):
			lst.append_array(kd[gk])
	_solid_grid[gk] = lst


# v42: var olan kümeye kapsül ekle (ızgarayı baştan kurmadan; sokak eşyası parça parça kurulur).
func add_solids(key: String, caps: Array) -> void:
	if caps.is_empty():
		return
	var arr: Array = solid_sets.get(key, [])
	arr.append_array(caps)
	solid_sets[key] = arr
	if not _kg.has(key):
		_kg[key] = {}
	var kd: Dictionary = _kg[key]
	for e in caps:
		for gk in _grid_put_to(kd, e):
			if not _hucre_k.has(gk):
				_hucre_k[gk] = {}
			(_hucre_k[gk] as Dictionary)[key] = true
			if not _solid_grid.has(gk):
				_solid_grid[gk] = []
			(_solid_grid[gk] as Array).append(e)


# Kapsülü hedef sözlüğün hücrelerine koyar; koyduğu hücreleri döndürür.
func _grid_put_to(hedef: Dictionary, e) -> Array:
	var c: Array = e
	var a: Vector2 = c[0]
	var b: Vector2 = c[1]
	var r: float = float(c[2])
	var gx0: int = int(floor((minf(a.x, b.x) - r) / SOLID_CELL))
	var gx1: int = int(floor((maxf(a.x, b.x) + r) / SOLID_CELL))
	var gy0: int = int(floor((minf(a.y, b.y) - r) / SOLID_CELL))
	var gy1: int = int(floor((maxf(a.y, b.y) + r) / SOLID_CELL))
	var out: Array = []
	if (gx1 - gx0 + 1) * (gy1 - gy0 + 1) > 400:
		return out                               # bozuk/aşırı uzun kayıt: ızgarayı şişirmesin
	for gy in range(gy0, gy1 + 1):
		for gx in range(gx0, gx1 + 1):
			var gk: Vector2i = Vector2i(gx, gy)
			if not hedef.has(gk):
				hedef[gk] = []
			(hedef[gk] as Array).append(c)
			out.append(gk)
	return out


# p noktası (pad yarıçaplı daire) bir engel kapsülüne değiyor mu?
func solid_at(p: Vector2, pad: float) -> bool:
	if _solid_grid.is_empty():
		return false
	var gx0: int = int(floor((p.x - pad) / SOLID_CELL))
	var gx1: int = int(floor((p.x + pad) / SOLID_CELL))
	var gy0: int = int(floor((p.y - pad) / SOLID_CELL))
	var gy1: int = int(floor((p.y + pad) / SOLID_CELL))
	for gy in range(gy0, gy1 + 1):
		for gx in range(gx0, gx1 + 1):
			var gk: Vector2i = Vector2i(gx, gy)
			if not _solid_grid.has(gk):
				continue
			var lst: Array = _solid_grid[gk]
			for e in lst:
				var c: Array = e
				var a: Vector2 = c[0]
				var b: Vector2 = c[1]
				var rr: float = float(c[2]) + pad
				var ab: Vector2 = b - a
				var l2: float = ab.length_squared()
				var t: float = 0.0
				if l2 > 0.0001:
					t = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
				if p.distance_squared_to(a + ab * t) < rr * rr:
					return true
	return false


func nearest_venue(p: Vector2, max_d: float, filter: Callable = Callable()) -> Dictionary:
	var best = max_d
	var found: Dictionary = {}
	for v in venues:
		if filter.is_valid() and not filter.call(v):
			continue
		var d = venue_pos(v).distance_to(p)
		if d < best:
			best = d
			found = v
	return found


# ---------- zaman ----------
func _process(delta: float) -> void:
	if paused:
		return
	_acc += delta
	while _acc >= SECONDS_PER_GAME_MINUTE:
		_acc -= SECONDS_PER_GAME_MINUTE
		_tick()


func abs_minute() -> int:
	return (day - 1) * 1440 + minute


func _tick() -> void:
	minute += 1
	_check_orders()
	_check_ihbar()
	if minute % 10 == 0 and energy > 0:
		energy -= 1
		if energy == 20:
			toast.emit("Acıktın. Enerji düşük: bir şeyler ye (yemek mekânında E).")
	if minute >= 24 * 60:
		minute = 0
		_new_day()
	minute_passed.emit(day, minute)


func _new_day() -> void:
	day += 1
	var dom = day_of_month()
	if dom == 1:
		if money >= rent and rent_due == 0:
			money -= rent
			toast.emit("Kira ödendi: -%s ₺. Ev sahibi Nurten Hanım: \"Allah razı olsun.\"" % fmt(rent))
		else:
			rent_due += rent
			flags["kira_gecikti"] = true
			toast.emit("Kira ödenemedi! Borç: %s ₺. Nurten Hanım kapıya not bıraktı..." % fmt(rent_due))
	if dom == 15:
		money += SALARY
		toast.emit("Maaş yattı: +%s ₺. Ay sonuna 15 gün var, dikkat." % fmt(SALARY))
	if dom == 20 and debt > 0:
		var min_pay = int(debt * 0.2)
		money -= min_pay
		debt -= min_pay
		toast.emit("Kredi kartı asgari ödeme: -%s ₺" % fmt(min_pay))
	day_started.emit(day)


# Bölüm geçişi: yeni kahraman, yeni ev, yeni cüzdan. Ölçüler (amir/esnaf/vicdan) bölüme özeldir.
# Şehirler arası yolculuk seçenekleri: açık bölgeler ve bağlantı bilgisi.
func travel_options() -> Array:
	var out: Array = []
	var links: Dictionary = regions.get("_baglantilar", {})
	for r in regions:
		if String(r).begins_with("_") or r == region or bool(regions[r].get("_arac", false)) or not (flags.has("bolge_" + String(r)) or bool(regions[r].get("acik", false))):
			continue
		var link: Dictionary = links.get("%s>%s" % [region, r], {"arac": "Otobüs", "ucret": 1000, "sure": 600, "an": ""})
		out.append({"bolge": String(r), "ad": String(regions[r]["ad"]), "link": link})
	return out


func start_chapter(n: int, cfg: Dictionary) -> void:
	chapter = n
	hero = String(cfg.get("kahraman", hero))
	hero_sprite = String(cfg.get("sprite", hero_sprite))
	home_id = int(cfg.get("home", home_id))
	if cfg.has("bolge") and String(cfg["bolge"]) != region:
		load_region(String(cfg["bolge"]))
	money = int(cfg.get("para", money))
	debt = int(cfg.get("borc", debt))
	rent = int(cfg.get("kira", rent))
	rent_due = 0
	amir = 0
	esnaf = 0
	vicdan = 0
	energy = 90
	minute = int(cfg.get("saat", 8)) * 60
	stats_changed.emit()
	check_achievements()
	chapter_started.emit(n, cfg)


func month() -> int:
	return (day - 1) / DAYS_IN_MONTH + 1


func pay_rent() -> bool:
	if rent_due <= 0 or money < rent_due:
		return false
	money -= rent_due
	rent_due = 0
	flags.erase("kira_gecikti")
	stats_changed.emit()
	return true


func day_of_month() -> int:
	return ((day - 1) % DAYS_IN_MONTH) + 1


func weekday() -> int:
	return (day - 1) % 7   # 0 = Pazartesi


func weekday_name() -> String:
	return ["Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"][weekday()]


func clock_text() -> String:
	return "%02d:%02d" % [minute / 60, minute % 60]


func hour() -> float:
	return minute / 60.0


func is_match_night() -> bool:
	# Maç günü: Pazar akşamı 19:00 sonrası (maç sonrası olaylar)
	return weekday() == 6 and minute >= 19 * 60


# ---------- telsiz ihbarları (açık dünya döngüsü) ----------
const IHBAR_EVERY := 150      # dakikada bir yeni ihbar şansı
const IHBAR_LIMIT := 90       # müdahale süresi (oyun dakikası)
const IHBAR_PRIM := 250


func _check_ihbar() -> void:
	if not ihbar.is_empty() and abs_minute() > int(ihbar["due"]):
		toast.emit("📻 Telsiz: %s ihbarı başka ekibe devredildi." % String(ihbar["ad"]))
		ihbar = {}
	if ihbar.is_empty() and minute % IHBAR_EVERY == 0 and minute >= 8 * 60 and minute <= 23 * 60 and not event_ids.is_empty():
		var id: int = event_ids[randi() % event_ids.size()]
		if by_id.has(id) and not flags.has("olay_%d_%d" % [id, day]):
			ihbar = {"id": id, "due": abs_minute() + IHBAR_LIMIT, "ad": String(by_id[id]["n"])}
			toast.emit("📻 Telsiz: %s — %d dk içinde müdahale et, prim %d ₺ (haritada turuncu)." % [ihbar["ad"], IHBAR_LIMIT, IHBAR_PRIM])


# Olaya müdahale edildi: aktif ihbarsa prim öde.
func ihbar_resolved(id: int) -> void:
	if not ihbar.is_empty() and int(ihbar["id"]) == id:
		money += IHBAR_PRIM
		amir += 1
		stat("ihbar")
		toast.emit("📻 İhbar kapandı. Prim: +%d ₺, Amir +1" % IHBAR_PRIM)
		ihbar = {}


# ---------- online alışveriş (Doyurgan / Trendoş) ----------
func order(price: int, wait_min: int, text: String, gain: int, flag: String) -> bool:
	if money < price:
		return false
	money -= price
	stat("harcama", price)
	orders.append({"due": abs_minute() + wait_min, "t": text, "e": gain, "flag": flag})
	return true


func next_day_10_wait() -> int:
	return day * 1440 + 600 - abs_minute()


func _check_orders() -> void:
	if orders.is_empty():
		return
	var now = abs_minute()
	var left: Array = []
	for o in orders:
		if int(o["due"]) <= now:
			energy = clampi(energy + int(o["e"]), 0, 100)
			if String(o["flag"]) != "":
				flags[String(o["flag"])] = true
				check_achievements()
			toast.emit("📦 " + String(o["t"]))
		else:
			left.append(o)
	orders = left


func advance_minutes(n: int) -> void:
	for i in n:
		_tick()


func eat(price: int, gain: int) -> void:
	money -= price
	stat("harcama", price)
	energy = clampi(energy + gain, 0, 100)
	stats_changed.emit()


func sleep_until_morning() -> void:
	energy = 100
	if minute >= 8 * 60:
		minute = 0
		_new_day()
	minute = 8 * 60
	minute_passed.emit(day, minute)


# ---------- ölçüler ----------
func stat(key: String, n: int = 1) -> void:
	day_stats[key] = int(day_stats.get(key, 0)) + n
	totals[key] = int(totals.get(key, 0)) + n
	check_achievements()


# Başarım kontrolü: koşulu sağlanan ve henüz açılmamış başarımı aç, bildirim gönder.
func check_achievements() -> void:
	for a in achievements:
		var key = "ach_" + String(a["id"])
		if flags.has(key):
			continue
		var ok = false
		match String(a["tur"]):
			"flag":
				ok = flags.has(String(a["anahtar"]))
			"stat":
				ok = int(totals.get(String(a["anahtar"]), 0)) >= int(a["hedef"])
			"bolum":
				ok = chapter >= int(a["anahtar"])
		if ok:
			flags[key] = true
			toast.emit("🏆 Başarım: %s — %s" % [a["ad"], a["acik"]])


func day_summary() -> String:
	var t = "%d. gün bitti (%s).\n\n" % [day, weekday_name()]
	t += "Harcama: %s ₺   Toplanan işgal: %d   Sözlü uyarı: %d\n" % [fmt(int(day_stats.get("harcama", 0))), int(day_stats.get("topla", 0)), int(day_stats.get("uyari", 0))]
	t += "Olaylar: %d   Tezgâh denetimi: %d   Yolculuk: %d\n\n" % [int(day_stats.get("olay", 0)), int(day_stats.get("denetim", 0)), int(day_stats.get("yolculuk", 0))]
	var dom = day_of_month()
	var to_salary = (15 - dom) if dom <= 15 else (DAYS_IN_MONTH - dom + 15)
	t += "Cüzdan: %s ₺  •  Maaşa %d gün  •  Kiraya %d gün" % [fmt(money), to_salary, DAYS_IN_MONTH - dom + 1]
	if rent_due > 0:
		t += "\n⚠ Ödenmemiş kira: %s ₺" % fmt(rent_due)
	day_stats.clear()
	return t


func apply_fx(fx: Dictionary) -> void:
	amir += int(fx.get("amir", 0))
	esnaf += int(fx.get("esnaf", 0))
	vicdan += int(fx.get("vicdan", 0))
	money += int(fx.get("para", 0))
	if fx.has("flag"):
		flags[String(fx["flag"])] = true
	stats_changed.emit()
	check_achievements()


func fmt(n: int) -> String:
	var s = str(absi(n))
	var out = ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


# ---------- kayıt ----------
func save_game() -> void:
	var d = {
		"day": day, "minute": minute, "money": money, "debt": debt,
		"amir": amir, "esnaf": esnaf, "energy": energy, "rent_due": rent_due,
		"rent": rent, "chapter": chapter, "region": region, "orders": orders, "totals": totals, "hero": hero, "hero_sprite": hero_sprite, "home_id": home_id, "vicdan": vicdan, "flags": flags,
		"mission_index": mission_index, "mission_step": mission_step,
		"px": player_pos.x, "py": player_pos.y, "harita": String(regions.get(region, {}).get("harita", "")),
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
		toast.emit("Oyun kaydedildi.")


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		toast.emit("Kayıt bulunamadı.")
		return false
	var d = load_dict(SAVE_PATH)
	if d.is_empty():
		return false
	day = int(d.get("day", 1))
	minute = int(d.get("minute", 480))
	money = int(d.get("money", 0))
	debt = int(d.get("debt", 0))
	amir = int(d.get("amir", 0))
	esnaf = int(d.get("esnaf", 0))
	vicdan = int(d.get("vicdan", 0))
	energy = int(d.get("energy", 80))
	rent_due = int(d.get("rent_due", 0))
	rent = int(d.get("rent", 22000))
	orders = d.get("orders", [])
	totals = d.get("totals", {})
	chapter = int(d.get("chapter", 1))
	hero = String(d.get("hero", "Ahmet"))
	hero_sprite = String(d.get("hero_sprite", "zabita"))
	home_id = int(d.get("home_id", 328))
	var reg = String(d.get("region", "istanbul"))
	if reg != region:
		load_region(reg)
	flags = d.get("flags", {})
	mission_index = int(d.get("mission_index", 0))
	mission_step = int(d.get("mission_step", 0))
	player_pos = Vector2(float(d.get("px", 0)), float(d.get("py", 0)))
	# v441: harita değiştiyse (eski şematik İstanbul kaydı, gerçek ölçekli haritada) eski piksel konumu başka bir yere
	# düşer: oyuncu evinin kapısından başlar. Görev, para, bayraklar ve mekân kimlikleri aynen kalır.
	if String(d.get("harita", "")) != String(regions.get(region, {}).get("harita", "")):
		player_pos = Vector2.ZERO
		toast.emit("Harita yenilendi: evinin önünden devam ediyorsun.")
	stats_changed.emit()
	toast.emit("Kayıt yüklendi.")
	return true

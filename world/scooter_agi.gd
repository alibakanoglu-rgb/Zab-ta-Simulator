extends Node
# v93 Ö1: Martaş/BinBen kiralık scooter ağı (istasyon şartı kalktı).
#  - Oyuncunun çevresinde N scooter serbest park eder: kaldırımda binaya yakın şerit (duvara paralel ya da burnu duvara),
#    meydan/park/rıhtım ve özellikle iskele, durak, scooter noktası (ulasim/scooter mekânları) önünde kümeler.
#    Bazıları yere yatırılmış (F: kaldır), bazıları denize düşmüş (F: Martaş'a bildir), bazılarının gidonunda martı.
#  - Yaklaşınca HUD "F: kirala (açılış 15 ₺, dk 4 ₺, şarj %xx)". Sürüşte HUD'da süre, ücret, şarj; şarj %10'un altında
#    yavaşlar, biterse durur. Bakiye ücreti karşılamazsa Martaş kilitler.
#  - F ile bırakınca scooter O NOKTADA kalır. Yasak yerde (cadde ortası, yaya geçidi, durak önü, ray, köprü) önce uyarı,
#    4 sn içinde tekrar F ile zorla bırakılır: ceza riski (zabıtanın zabıtaya yazdığı ceza).
#  - İkili binen gençler kaldırım şeridinde scooter'la gezer; E ile durdurulup denetlenir.
#  - Telefon Harita uygulaması en yakın scooter'ları gösterir (ui/phone_map_app.gd `parked` okur).
#  - 3D: world3d/scooter3d.gd (park eden scooter'lar, martılar, gençler, sürülen scooter + gece farı).
#  - v111 Ö1b: bıraktığın scooter 45 oyun dakikası "senin" kalır (uzaklaşınca yeniden doğmaz; 3D'de "SENİN SCOOTER'IN"
#    işareti, M haritasında pin), sonra başkası kiralar. Kiralarken kask seçimi: kasklı (selfie onayı) / kasksız
#    (yolda meslektaş görürse ceza). M haritasında çevredeki kiralık scooter'lar marka renginde nokta.
# Kapatmak: ENABLED = false (eski davranış: yalnız scooter mekânı yanında F).
# v111 parçaları: MINE_KEEP = false → "senin scooter'ın" yok; KASK = false → kask sorulmaz.

const ENABLED: bool = true
const SC3 = preload("res://world3d/scooter3d.gd")
const FL = preload("res://world/furniture_life.gd")
const N: int = 32                            # çevredeki park scooter sayısı
const N_PAIR: int = 2                        # ikili binen genç çifti
const SEEN_PX: float = 360.0                # v118 Ö5b: 45 m içindeki en yakın scooter işaretlenir
const NEAR_F: float = 36.0                   # F menzili (4.5 m; v112: 2 m çok dardı, scooter bulunamıyordu)
const FAR_PX: float = 2600.0                 # bu kadar uzaklaşan scooter oyuncunun çevresine yeniden doğar (325 m)
const OPEN_FEE: int = 15
const MIN_FEE: int = 4
const DRAIN: float = 0.22                    # sürerken saniyede şarj kaybı (%)
const FINE: int = 250
const MINE_KEEP: bool = true                 # v111: bıraktığın scooter bir süre senin kalır
const MINE_MIN: int = 45                     # oyun dakikası
const MINE_FAR: float = 16000.0              # 2 km uzaklaşırsan bırakılır
const KASK: bool = true                      # v111: kiralarken kask seçimi
const KASK_FINE: int = 150
const KASK_EVET: Array = ["Uygulama kask selfiesi istedi. Selfie'de kask var, yüz yok. \"Onaylandı.\"",
	"Kaskı taktın. Saçın bozuldu ama kafan yerinde. Annen gurur duyardı.",
	"Kask biraz küçük; gidonun aynasında kendine baktın: mantar gibi. Güvenli mantar."]
const KASK_CEZA: Array = ["Kavşakta bir meslektaşın düdük çaldı: \"Abi kask nerede? Sen zabıtasın!\" Kasksız sürüş %d ₺. Amir -1.",
	"Bir trafik ekibi el kaldırdı: \"Kafayı rüzgâra mı verdik?\" Kasksız scooter cezası %d ₺. Amir -1."]
const PAIR_SPEED: float = 34.0               # px/sn (4.3 m/s)
const PAIR_LANE: float = 16.0
const SIDES: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const BRAND: Array = ["Martaş", "BinBen"]
const BRAND_COL: Array = [Color(0.15, 0.68, 0.38), Color(0.96, 0.5, 0.1)]
const PAIR_LINES: Array = ["Kanka yokuşta in, it biraz!", "Abi kenara, frenimiz yok!", "Şarj %4, yetişiriz yetişiriz!",
	"Tek kişilik mi? Biz tek kişiyiz zaten, kafa olarak.", "Ayağını çek kanka, tekerleğe değiyor!"]
const GULL_LINES: Array = ["Martı scooter'ı kiralamış, süre işliyor.", "Gidondaki martı sana ters ters baktı ve uçtu."]

const REZ_MIN: int = 5                       # v119 Ö5e: telefondan rezervasyon (oyun dakikası, ücretsiz)
static var rez: Dictionary = {}               # v119: rezerve edilen scooter (parked içindeki sözlüğün kendisi)
static var rez_until: int = 0
static var parked: Array = []                # {p, yaw, brand, charge, st (0 dik, 1 yatık, 2 denizde), gull, fly, gone, mine, side, fixed}
var main = null
var ride: Dictionary = {}                    # {brand, charge, start, slot, stop}
var pairs: Array = []                        # {p, q, tile, s, dir, next, face, wait, gone, cool, two, brand}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _v3 = null
var _hubs: Array = []
var _region: String = "?"
var _fresh: bool = true
var _rr: int = 0
var _near_i: int = -1
var _seen_i: int = -1                         # v118 Ö5b: SEEN_PX içindeki en yakın kiralanabilir scooter (3D halka + F)
var _near_pair: int = -1
var _warn_t: float = 0.0
var _warn_p: Vector2 = Vector2.ZERO
var _said_low: bool = false
var _mine_i: int = -1                        # v111: "senin" scooter'ın sırası


func setup(m) -> void:
	main = m
	_rng.seed = 2093
	parked = []
	for i in N:
		parked.append({"p": Vector2.ZERO, "yaw": 0.0, "brand": i % 2, "charge": 80.0, "st": 0, "gull": false, "fly": 0.0,
			"gone": true, "mine": false, "side": true, "fixed": false})
	pairs = []
	for j in N_PAIR:
		pairs.append({"p": Vector2.ZERO, "q": Vector2.ZERO, "tile": Vector2i.ZERO, "s": 0, "dir": Vector2i(1, 0), "next": {},
			"face": Vector2(0, -1), "wait": 0.0, "gone": true, "cool": 0.0, "two": true, "brand": j % 2})


func list() -> Array:
	return parked


# v119 Ö5e: telefon Martaş uygulaması — scooter REZ_MIN oyun dakikası tutulur (yeniden doğmaz, başkası almaz).
static func reserve(c: Dictionary) -> void:
	rez = c
	rez_until = int(Game.day) * 1440 + int(Game.minute) + REZ_MIN


# Örnek üzerinden okuma (world3d/scooter3d.gd: static üyeye örnekten erişmeden).
func rez_dict() -> Dictionary:
	return rez


func rez_mins() -> int:
	return rez_left()


static func unreserve() -> void:
	rez = {}


static func rez_left() -> int:
	if rez.is_empty():
		return 0
	return maxi(0, rez_until - (int(Game.day) * 1440 + int(Game.minute)))


func riding() -> bool:
	return ENABLED and not ride.is_empty()


# ---------------- karo yardımcıları (simit_arabasi.gd ile aynı) ----------------

func _tt(t: Vector2i) -> int:
	return Game.tile_type(_center(t))


func _walk_t(t: Vector2i) -> bool:
	var k: int = _tt(t)
	return k == 1 or k == 5


func _build_t(t: Vector2i) -> bool:
	var k: int = _tt(t)
	return k == 3 or k == 9 or k == 10


func _center(t: Vector2i) -> Vector2:
	return Vector2((float(t.x) + 0.5) * 48.0, (float(t.y) + 0.5) * 48.0)


func _tile_of(p: Vector2) -> Vector2i:
	return Vector2i(int(floor(p.x / 48.0)), int(floor(p.y / 48.0)))


func _side_of(v: Vector2i) -> int:
	for k in 4:
		if SIDES[k] == v:
			return k
	return 0


# Nokta kaldırımda mı (cadde/sokak karosunda binaya bakan 1.4 m'lik şerit)?
func on_sidewalk(p: Vector2) -> bool:
	var t: Vector2i = _tile_of(p)
	var loc: Vector2 = p - _center(t)
	for s in 4:
		if _build_t(t + SIDES[s]) and loc.dot(Vector2(SIDES[s])) > 12.0:
			return true
	return false


# Bırakmak yasak mı? Boş metin = serbest; değilse sebep.
func forbidden(p: Vector2) -> String:
	var k: int = Game.tile_type(p)
	if k == 6:
		return "tramvay rayının üstü"
	if k == 7:
		return "köprünün ortası"
	if k == 5 and not on_sidewalk(p):
		return "caddenin ortası"
	if main != null and main.crossings != null:
		for c in main.crossings.crossings:
			var a: Vector2 = c["a"]
			var b: Vector2 = c["b"]
			if absf(p.x - a.x) > 120.0 and absf(p.x - b.x) > 120.0:
				continue
			var ab: Vector2 = b - a
			var tt: float = clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.01), 0.0, 1.0)
			if p.distance_to(a + ab * tt) < 14.0:
				return "yaya geçidi"
	for s in FL.stops:
		if p.distance_to(Vector2(s[0])) < 26.0:
			return "otobüs durağının önü"
	return ""


# ---------------- yerleştirme ----------------

func _collect_hubs() -> void:
	_hubs = []
	for v in Game.venues:
		var c: String = String(v["c"])
		if c == "ulasim" or c == "scooter":
			_hubs.append(Game.venue_pos(v))


func _try_spot(c: Dictionary, t: Vector2i) -> bool:
	var k: int = _tt(t)
	var ctr: Vector2 = _center(t)
	var st: int = 0
	var side: bool = false
	if k == 1 or k == 5:
		var opts: Array = []
		for s in 4:
			if _build_t(t + SIDES[s]):
				opts.append(s)
		if opts.is_empty():
			return false
		var s2: int = int(opts[_rng.randi() % opts.size()])
		var sv: Vector2 = Vector2(SIDES[s2])
		var along: Vector2 = Vector2(sv.y, sv.x)
		c["p"] = ctr + sv * _rng.randf_range(16.5, 20.0) + along * _rng.randf_range(-18.0, 18.0)
		if _rng.randf() < 0.3:
			c["yaw"] = atan2(-sv.x, -sv.y) + _rng.randf_range(-0.2, 0.2)     # burnu duvara
		else:
			c["yaw"] = atan2(-along.x, -along.y) + _rng.randf_range(-0.35, 0.35)
		side = true
	elif k == 2 or k == 4:
		c["p"] = ctr + Vector2(_rng.randf_range(-16.0, 16.0), _rng.randf_range(-16.0, 16.0))
		c["yaw"] = _rng.randf() * TAU
	elif k == 8:
		var wat: int = -1
		for s3 in 4:
			if _tt(t + SIDES[s3]) == 0:
				wat = s3
		if wat >= 0 and _rng.randf() < 0.25:
			c["p"] = ctr + Vector2(SIDES[wat]) * 27.0
			c["yaw"] = _rng.randf() * TAU
			st = 2                                                          # rıhtımdan denize atılmış
		else:
			c["p"] = ctr + Vector2(_rng.randf_range(-14.0, 14.0), _rng.randf_range(-14.0, 14.0))
			c["yaw"] = _rng.randf() * TAU
	else:
		return false
	if st != 2:
		if not Game.is_land(Vector2(c["p"])) or forbidden(Vector2(c["p"])) != "":
			return false
		if _rng.randf() < 0.12:
			st = 1                                                          # yere yatırılmış
	c["st"] = st
	c["side"] = side
	c["brand"] = _rng.randi() % 2
	c["charge"] = float(_rng.randi_range(3, 100))
	c["gull"] = st == 0 and _rng.randf() < 0.22
	c["fly"] = 0.0
	c["gone"] = false
	c["mine"] = false
	c["fixed"] = false
	return true


func _spawn(c: Dictionary, around: Vector2, rmin: int, rmax: int) -> bool:
	c["mine"] = false                           # v111: yeniden doğan scooter kimsenin değil
	var ct: Vector2i = _tile_of(around)
	for _k in 40:
		var t: Vector2i
		if not _hubs.is_empty() and _rng.randf() < 0.35:
			var h: Vector2 = _hubs[_rng.randi() % _hubs.size()]
			if h.distance_to(around) > float(rmax) * 48.0 or h.distance_to(around) < float(rmin) * 48.0 * 0.5:
				continue
			t = _tile_of(h) + Vector2i(_rng.randi_range(-2, 2), _rng.randi_range(-2, 2))
		else:
			var r: int = _rng.randi_range(rmin, rmax)
			var a: float = _rng.randf() * TAU
			t = ct + Vector2i(int(cos(a) * float(r)), int(sin(a) * float(r)))
		if _try_spot(c, t):
			return true
	return false


# ---------------- döngü ----------------

func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	if _v3 == null and main.w3d != null and main.w3d.player_root != null:
		_v3 = SC3.new()
		_v3.agi = self
		main.w3d.add_child(_v3)
	if Game.region != _region:
		_region = Game.region
		_collect_hubs()
		_fresh = true
		for c0 in parked:
			c0["gone"] = true
			c0["mine"] = false
		rez = {}
		_mine_i = -1
		for pr in pairs:
			pr["gone"] = true
	var pp: Vector2 = main.player.position
	# yeniden doğma: ilk dolumda hepsi yakına, sonra karede en çok iki tane uzak halkaya
	if _fresh:
		for c1 in parked:
			if not _spawn(c1, pp, 3, 30):
				c1["gone"] = true
		_fresh = false
	else:
		for _n in 2:
			_rr = (_rr + 1) % N
			var c2: Dictionary = parked[_rr]
			if bool(c2["gone"]) or Vector2(c2["p"]).distance_to(pp) > FAR_PX:
				if not (ride.has("slot") and int(ride["slot"]) == _rr) and _rr != _mine_i and not is_same(c2, rez):
					if not _spawn(c2, pp, 14, 32):
						c2["gone"] = true
	_warn_t = maxf(0.0, _warn_t - delta)
	# en yakın scooter, martı kaçışı
	_near_i = -1
	_seen_i = -1
	var best: float = NEAR_F
	var best_s: float = SEEN_PX
	var busy: bool = bool(main.car.driving) or main.on_scooter
	for i in N:
		var c: Dictionary = parked[i]
		if bool(c["gone"]):
			continue
		var d: float = Vector2(c["p"]).distance_to(pp)
		if bool(c["gull"]) and d < 30.0 and float(c["fly"]) <= 0.0:
			c["fly"] = 2.5
			Sfx.play("marti", -8.0, randf_range(0.9, 1.2))
			if randf() < 0.3:
				main._on_toast(GULL_LINES[randi() % GULL_LINES.size()])
		if float(c["fly"]) > 0.0:
			c["fly"] = float(c["fly"]) - delta
			if float(c["fly"]) <= 0.0:
				c["gull"] = false
		if not busy and d < best:
			best = d
			_near_i = i
		if not busy and d < best_s and int(c["st"]) == 0 and float(c["charge"]) >= 5.0:
			best_s = d
			_seen_i = i
	if not rez.is_empty():
		if bool(rez["gone"]) or int(rez["st"]) != 0:
			rez = {}
		elif _now() >= rez_until:
			rez = {}
			main._on_toast("Martaş: \"Rezervasyon süreniz doldu. Scooter'ınız sizi bekledi, siz gelmediniz.\" Kırgın bir bildirim.")
	if riding():
		_update_ride(delta)
	_update_mine(pp)
	_update_pairs(delta, pp)


func _now() -> int:
	return int(Game.day) * 1440 + int(Game.minute)


# v111: "senin" scooter'ın süresi dolunca ya da çok uzaklaşınca başkası kiralar.
func _update_mine(pp: Vector2) -> void:
	if _mine_i < 0:
		return
	var c: Dictionary = parked[_mine_i]
	if not bool(c["mine"]) or bool(c["gone"]):
		c["mine"] = false
		_mine_i = -1
		return
	var d: float = Vector2(c["p"]).distance_to(pp)
	var age: int = _now() - int(c.get("mine_t", 0))
	if d > MINE_FAR or (age > MINE_MIN and d > 320.0):
		c["mine"] = false
		c["gone"] = true
		_mine_i = -1
		if d <= MINE_FAR:
			main._on_toast("%s bildirimi: \"Bıraktığın scooter'ı başka biri kiraladı.\" Ayrılık zor; şarjı da %%%d'di." % [BRAND[int(c["brand"])], int(c["charge"])])


# v111: haritada / 3D'de "senin" scooter'ın (yoksa boş).
func mine() -> Dictionary:
	if _mine_i < 0:
		return {}
	return parked[_mine_i]


func _fee() -> int:
	var mins: int = (Game.minute - int(ride["start"]) + 1440) % 1440
	return OPEN_FEE + mins * MIN_FEE


func _update_ride(delta: float) -> void:
	if not main.on_scooter:
		ride = {}                                       # başka bir yol (eski kod) scooter'ı kapattı
		return
	if KASK and not bool(ride.get("kask", true)) and float(ride.get("kask_t", -1.0)) > 0.0 and main.last_move.length() > 0.01:
		ride["kask_t"] = float(ride["kask_t"]) - delta
		if float(ride["kask_t"]) <= 0.0 and _rng.randf() < 0.35:
			var fine: int = mini(KASK_FINE, maxi(Game.money, 0))
			Game.money -= fine
			Game.apply_fx({"amir": -1})
			main._on_toast(String(KASK_CEZA[_rng.randi() % KASK_CEZA.size()]) % fine)
	if main.last_move.length() > 0.01 and float(ride["charge"]) > 0.0:
		ride["charge"] = maxf(0.0, float(ride["charge"]) - DRAIN * delta)
	var ch: float = float(ride["charge"])
	if ch < 10.0 and not _said_low and ch > 0.0:
		_said_low = true
		main._on_toast("Şarj %%%d! %s yavaşladı. Uygulama \"Yakındaki bir scooter'a geçmeyi düşünün\" diyor." % [int(ch), BRAND[int(ride["brand"])]])
	var stop: String = ""
	if ch <= 0.0:
		stop = "sarj"
	elif _fee() > Game.money:
		stop = "bakiye"
	if stop != "" and String(ride["stop"]) == "":
		if stop == "sarj":
			main._on_toast("Şarj bitti. Scooter olduğu yerde durdu; tekerlek dönüyor ama gönül dönmüyor. F ile in.")
		else:
			main._on_toast("Bakiye yetersiz! %s scooter'ı uzaktan kilitledi. Ücret ödenince kilit açılır derler, F ile in." % BRAND[int(ride["brand"])])
	ride["stop"] = stop


func speed_factor() -> float:
	if not riding():
		return 1.0
	if String(ride["stop"]) != "":
		return 0.0
	if float(ride["charge"]) < 10.0:
		return 0.5
	return 1.0


# F tuşu (main._toggle_scooter). force: binerken/kaydederken uyarısız bırak.
func toggle(force: bool) -> void:
	if main.on_scooter:
		_end(force, true)
		return
	if _near_i < 0:
		var pp: Vector2 = main.player.position
		var bi: int = -1
		var bd: float = 1e9
		for i in N:
			var c0: Dictionary = parked[i]
			if bool(c0["gone"]) or int(c0["st"]) == 2:
				continue
			var d0: float = Vector2(c0["p"]).distance_to(pp)
			if d0 < bd:
				bd = d0
				bi = i
		if bi < 0:
			main._on_toast("Yakında kiralık scooter yok. Telefon > Harita'da yeşil/turuncu noktalar en yakınları.")
			return
		var away: Vector2 = Vector2(parked[bi]["p"]) - pp
		var names: Array = ["doğuda", "kuzeydoğuda", "kuzeyde", "kuzeybatıda", "batıda", "güneybatıda", "güneyde", "güneydoğuda"]
		var oi: int = int(round(fposmod(atan2(-away.y, away.x), TAU) / (TAU / 8.0))) % 8
		main._on_toast("En yakın %s %d m %s (M haritasında renkli nokta). Yanına gidip F'ye bas." % [BRAND[int(parked[bi]["brand"])], int(bd / 8.0), names[oi]])
		return
	var c: Dictionary = parked[_near_i]
	var st: int = int(c["st"])
	if st == 2:
		if not bool(c["fixed"]):
			c["fixed"] = true
			Game.apply_fx({"vicdan": 1})
			main._on_toast("Scooter denizde yarı batık. Martaş'a \"Rıhtımda bir tane yüzüyor\" diye bildirdin. Cevap: \"Konumu kapsama alanı dışında.\" (Vicdan +1)")
		else:
			main._on_toast("Bildirdin zaten. Martılar başında nöbet tutuyor.")
		return
	if st == 1:
		c["st"] = 0
		if not bool(c["fixed"]):
			c["fixed"] = true
			Game.apply_fx({"vicdan": 1})
		main._on_toast("Yere yatırılmış scooter'ı kaldırıp kaldırıma yanaştırdın. Zabıta refleksi: düzen her şeydir. (Vicdan +1)")
		return
	if Game.money < OPEN_FEE:
		main._on_toast("Bakiye yetersiz. Uygulama \"Kartınızı güncelleyin\" dedi; kart da sen de yorgunsunuz.")
		return
	if float(c["charge"]) < 5.0:
		main._on_toast("Şarj %%%d. %s: \"Bu scooter şu an dinleniyor.\" Başkasını dene." % [int(c["charge"]), BRAND[int(c["brand"])]])
		return
	if KASK:
		var i: int = _near_i
		main.menu.open("%s — sürüş öncesi" % BRAND[int(c["brand"])], [
			{"t": "Kaskı tak (uygulama selfie ister)", "cb": _rent.bind(i, true)},
			{"t": "Kasksız sür (rüzgâr saçında, ceza riski %d ₺)" % KASK_FINE, "cb": _rent.bind(i, false)},
			{"t": "Vazgeç", "cb": _no_rent},
		])
		return
	_rent(_near_i, true)


func _no_rent() -> void:
	main._on_toast("Vazgeçtin. Scooter'ın ekranı \"Yakında görüşürüz\" dedi; tehdit gibiydi.")


# Kiralama (v111: kask seçimi menüsünden).
func _rent(i: int, kask: bool) -> void:
	if i < 0 or i >= N or main.on_scooter or bool(main.car.driving):
		return
	var c: Dictionary = parked[i]
	if bool(c["gone"]) or int(c["st"]) != 0:
		return
	if is_same(c, rez):
		rez = {}                                        # v119: rezerve ettiğin scooter'a bindin
	if _mine_i >= 0:
		parked[_mine_i]["mine"] = false
		_mine_i = -1
	ride = {"brand": int(c["brand"]), "charge": float(c["charge"]), "start": Game.minute, "slot": i, "stop": "",
		"kask": kask, "kask_t": _rng.randf_range(35.0, 80.0)}
	c["gone"] = true
	c["gull"] = false
	_said_low = false
	main.on_scooter = true
	main.scooter_start_min = Game.minute
	main.body.set_scooter(true)
	main.heading = Vector2.UP.rotated(-float(c["yaw"]))
	Game.stat("scooter_kirala")
	Sfx.play("tik", -6.0)
	var kt: String = ""
	if KASK:
		kt = " " + String(KASK_EVET[_rng.randi() % KASK_EVET.size()]) if kask else " Kasksız: rüzgâr saçında, risk ensende."
	main._on_toast("%s kiralandı · şarj %%%d · açılış %d ₺, dakikası %d ₺. F: bırak.%s" % [BRAND[int(c["brand"])], int(c["charge"]), OPEN_FEE, MIN_FEE, kt])


# Sürüşü bitir: ücret kesilir, scooter oyuncunun durduğu yerde kalır.
func _end(force: bool, charge_fee: bool) -> void:
	var p: Vector2 = main.player.position
	var why: String = "" if force else forbidden(p)
	var fined: String = ""
	if why != "":
		if _warn_t <= 0.0 or p.distance_to(_warn_p) > 24.0:
			_warn_t = 4.0
			_warn_p = p
			main._on_toast("Buraya scooter bırakılmaz: %s. Yine de bırakmak için 4 sn içinde tekrar F (ceza riski)." % why)
			return
		_warn_t = 0.0
		if _rng.randf() < 0.6:
			Game.money -= FINE
			Game.apply_fx({"amir": -1})
			fined = " Üstelik bir meslektaşın gördü: \"Abi sen de mi?\" Yasak park (%s) cezası %d ₺, Amir -1." % [why, FINE]
		else:
			Game.apply_fx({"vicdan": -1})
			fined = " Kimse görmedi. Vicdanın gördü (Vicdan -1)."
	var fee: int = 0
	var mins: int = (Game.minute - int(ride.get("start", Game.minute)) + 1440) % 1440
	if charge_fee and not ride.is_empty():
		fee = mini(_fee(), maxi(Game.money, 0))
		Game.money -= fee
		Game.stat("harcama", fee)
	var slot: int = int(ride.get("slot", -1))
	if slot < 0 or slot >= N:
		slot = _rr
	var c: Dictionary = parked[slot]
	c["p"] = p
	c["yaw"] = atan2(-float(main.heading.x), -float(main.heading.y))
	c["brand"] = int(ride.get("brand", 0))
	c["charge"] = float(ride.get("charge", 50.0))
	c["st"] = 0
	c["gull"] = false
	c["fly"] = 0.0
	c["gone"] = false
	if _mine_i >= 0 and _mine_i != slot:
		parked[_mine_i]["mine"] = false
	c["mine"] = MINE_KEEP
	c["mine_t"] = _now()
	_mine_i = slot if MINE_KEEP else -1
	c["side"] = on_sidewalk(p)
	c["fixed"] = false
	ride = {}
	main.on_scooter = false
	main.body.set_scooter(false)
	if charge_fee:
		main._on_toast("Scooter bırakıldı, olduğu yerde duruyor. %d dk, ücret %d ₺ (açılış %d + dakikası %d).%s" % [mins, fee, OPEN_FEE, MIN_FEE, fined])


# Yükleme / bölüm geçişi: ücretsiz bırak.
func cancel() -> void:
	if not riding():
		return
	_end(true, false)


func hud_prompt() -> Dictionary:
	if not ENABLED or main == null or bool(main.car.driving):
		return {}
	if riding():
		if main.scooter_surus.ENABLED and main.scooter_surus.fallen():
			return {"prompt": "Düştün!", "prompt_sub": "Toparlanıyorsun… (hızlıyken yayaya, arabaya, duvara dikkat)", "prompt_key": "!"}
		var b: String = BRAND[int(ride["brand"])]
		var mins: int = (Game.minute - int(ride["start"]) + 1440) % 1440
		var sub: String = "Şarj %%%d · F: bırak (kaldırıma park et)" % int(ride["charge"])
		if String(ride["stop"]) == "sarj":
			sub = "Şarj bitti · F ile in, yürü"
		elif String(ride["stop"]) == "bakiye":
			sub = "Bakiye yetersiz, kilitlendi · F ile in"
		elif float(ride["charge"]) < 10.0:
			sub = "Şarj %%%d · YAVAŞ MOD · F: bırak" % int(ride["charge"])
		if _warn_t > 0.0:
			sub = "Yasak yer! Tekrar F: yine de bırak (ceza riski)"
		elif KASK and not bool(ride.get("kask", true)):
			sub += " · kasksız!"
		return {"prompt": "%s · %d dk · %d ₺" % [b, mins, _fee()], "prompt_sub": sub, "prompt_key": "F"}
	if _near_i >= 0:
		var c: Dictionary = parked[_near_i]
		var bn: String = BRAND[int(c["brand"])]
		match int(c["st"]):
			1:
				return {"prompt": "Yere yatırılmış %s" % bn, "prompt_sub": "F: kaldır, kenara çek", "prompt_key": "F"}
			2:
				return {"prompt": "Denize düşmüş %s" % bn, "prompt_sub": "F: firmaya bildir", "prompt_key": "F"}
		return {"prompt": "%s scooter" % bn, "prompt_sub": "F: kirala · açılış %d ₺, dk %d ₺ · şarj %%%d" % [OPEN_FEE, MIN_FEE, int(c["charge"])], "prompt_key": "F"}
	if _near_pair >= 0:
		return {"prompt": "İkili binen gençler", "prompt_sub": "E: durdur, denetle", "prompt_key": "E"}
	return {}


# En yakın n kullanılabilir scooter: [[uzaklık px, sözlük], ...] (telefon haritası).
static func nearest_free(p: Vector2, n: int) -> Array:
	var all: Array = []
	for c in parked:
		if bool(c["gone"]) or int(c["st"]) != 0:
			continue
		all.append([Vector2(c["p"]).distance_to(p), c])
	all.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	return all.slice(0, mini(n, all.size()))


# ---------------- ikili binen gençler ----------------

func _pair_ok() -> bool:
	var m: int = int(Game.minute)
	return m >= 7 * 60 and m < 23 * 60


func _plan(c: Dictionary) -> void:
	var t: Vector2i = c["tile"]
	var s: int = int(c["s"])
	var dv: Vector2i = c["dir"]
	var sv: Vector2 = Vector2(SIDES[s])
	var dvf: Vector2 = Vector2(dv)
	var nt: Vector2i = t + dv
	if _build_t(nt):
		c["q"] = _center(t) + sv * PAIR_LANE + dvf * PAIR_LANE
		c["next"] = {"tile": t, "s": _side_of(dv), "dir": -SIDES[s]}
		return
	if _walk_t(nt) and _build_t(nt + SIDES[s]):
		c["q"] = _center(t) + sv * PAIR_LANE + dvf * 24.0
		c["next"] = {"tile": nt, "s": s, "dir": dv}
		return
	var d: Vector2i = nt + SIDES[s]
	if _walk_t(nt) and _walk_t(d) and _build_t(d - dv) and _rng.randf() < 0.8:
		c["q"] = _center(t) + sv * PAIR_LANE + dvf * (48.0 - PAIR_LANE)
		c["next"] = {"tile": d, "s": _side_of(-dv), "dir": SIDES[s]}
		return
	c["q"] = Vector2(c["p"])
	c["next"] = {"tile": t, "s": s, "dir": -dv}


func _spawn_pair(c: Dictionary, around: Vector2) -> bool:
	var ct: Vector2i = _tile_of(around)
	for _k in 40:
		var r: int = _rng.randi_range(8, 26)
		var a: float = _rng.randf() * TAU
		var t: Vector2i = ct + Vector2i(int(cos(a) * float(r)), int(sin(a) * float(r)))
		if not _walk_t(t):
			continue
		var opts: Array = []
		for s in 4:
			if _build_t(t + SIDES[s]):
				opts.append(s)
		if opts.is_empty():
			continue
		var s2: int = int(opts[_rng.randi() % opts.size()])
		var perp: Vector2i = Vector2i(SIDES[s2].y, SIDES[s2].x)
		if _rng.randf() < 0.5:
			perp = -perp
		c["tile"] = t
		c["s"] = s2
		c["dir"] = perp
		c["p"] = _center(t) + Vector2(SIDES[s2]) * PAIR_LANE
		c["face"] = Vector2(perp)
		c["wait"] = 0.0
		c["gone"] = false
		c["two"] = true
		c["brand"] = _rng.randi() % 2
		_plan(c)
		return true
	return false


func _update_pairs(delta: float, pp: Vector2) -> void:
	_near_pair = -1
	var ok: bool = _pair_ok()
	var best: float = 22.0
	for i in pairs.size():
		var c: Dictionary = pairs[i]
		if float(c["cool"]) > 0.0:
			c["cool"] = float(c["cool"]) - delta
			c["gone"] = true
			continue
		if not ok:
			c["gone"] = true
			continue
		if bool(c["gone"]) or Vector2(c["p"]).distance_to(pp) > FAR_PX:
			if _rng.randf() < 0.05:
				_spawn_pair(c, pp)
			if bool(c["gone"]) or Vector2(c["p"]).distance_to(pp) > FAR_PX:
				c["gone"] = true
				continue
		var p: Vector2 = c["p"]
		if float(c["wait"]) > 0.0:
			c["wait"] = float(c["wait"]) - delta
		else:
			var rel: Vector2 = pp - p
			var blocked: bool = rel.length() < 18.0 and rel.dot(Vector2(c["face"])) > 2.0 and not bool(main.car.driving)
			if blocked:
				if randf() < delta * 0.4:
					main.bubbles.say(p, PAIR_LINES[randi() % PAIR_LINES.size()])
			else:
				var q: Vector2 = c["q"]
				var to: Vector2 = q - p
				var stp: float = PAIR_SPEED * delta * (0.8 if bool(c["two"]) else 1.0)
				if to.length() <= stp:
					c["p"] = q
					var nx: Dictionary = c["next"]
					c["tile"] = nx["tile"]
					c["s"] = int(nx["s"])
					c["dir"] = nx["dir"]
					_plan(c)
				else:
					c["p"] = p + to.normalized() * stp
					c["face"] = Vector2(c["face"]).lerp(to.normalized(), clampf(delta * 6.0, 0.0, 1.0)).normalized()
				if randf() < delta * 0.03 and p.distance_to(pp) < 200.0:
					main.bubbles.say(p, PAIR_LINES[randi() % PAIR_LINES.size()])
		var d: float = Vector2(c["p"]).distance_to(pp)
		if d < best and bool(c["two"]) and not main.on_scooter:
			best = d
			_near_pair = i


func key_e() -> bool:
	if not ENABLED or main == null or _near_pair < 0 or bool(main.car.driving) or main.on_scooter:
		return false
	var c: Dictionary = pairs[_near_pair]
	c["wait"] = maxf(float(c["wait"]), 15.0)
	main.menu.open("İkili binen gençler — tek kişilik %s scooter'da iki kişi" % BRAND[int(c["brand"])], [
		{"t": "Uyar: \"Bu scooter tek kişilik, biri insin.\"", "cb": _pair_karar.bind(_near_pair, 0)},
		{"t": "Ceza yaz (ikili binme 500 ₺)", "cb": _pair_karar.bind(_near_pair, 1)},
		{"t": "Kask sor", "cb": _pair_karar.bind(_near_pair, 2)},
	])
	return true


func _pair_karar(i: int, k: int) -> void:
	if i < 0 or i >= pairs.size():
		return
	var c: Dictionary = pairs[i]
	match k:
		0:
			c["two"] = false
			c["wait"] = 2.0
			Game.apply_fx({"vicdan": 1})
			main._on_toast("Arkadaki indi, yürüyerek takip edecek. Öndeki: \"Abi kask da mı takalım, o zaman scooter'ın ne anlamı kaldı?\" (Vicdan +1)")
		1:
			Game.apply_fx({"amir": 1, "vicdan": -1})
			Game.stat("ceza")
			c["cool"] = 120.0
			c["gone"] = true
			main._on_toast("Tutanak yazıldı. İkisi de \"Annem duymasın\" dedi ve scooter'ı iterek uzaklaştı. (Amir +1, Vicdan -1)")
		2:
			c["wait"] = 4.0
			main._on_toast("İkisi de kafasına dokundu. \"Saçımız bozulur abi.\" Kask kavramı yokuşta kayboldu.")

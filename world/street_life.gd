extends Node2D
# Sokak hayatı: cami önünde oturan yaşlılar, köprüde/iskelede mendil-çiçek satan kadınlar,
# kavşakta su-mendil satan çocuklar. Mantık 2D piksel koordinatında; çizim world3d/street_life3d.gd.
# Kural: bu insanlar asla alay konusu değil. Mizah kurallara, bürokrasiye ve zabıtanın ikilemine yönelik.
# Çocuklar için ceza/kovalama seçeneği YOK; yalnızca koruma ve yönlendirme.
# Sorun çıkarsa: ENABLED = false → kimse doğmaz, etkileşim ve çizim kapanır.

const ENABLED: bool = true
const RITIM_ON: bool = true           # v352 D10b: görünen sokak satıcısı sayısı saat tablosuna (sehir_ritmi3d "yaya") ve yağmura bağlı
const SR3 = preload("res://world3d/sehir_ritmi3d.gd")
const YAGMURDA_KACAN: Dictionary = {"cicek_kadin": 0.7, "cocuk_su": 0.75, "cocuk_mendil": 0.5, "dilenci": 0.35, "dilenci_teyze": 0.45, "mendil_kadin": 0.3}
const TILE: float = 48.0
const ROAD: int = 5
const MAX_PEOPLE: int = 28
const SPACING: float = 420.0        # iki nokta arası en az ~52 m
const WALK: float = 15.0            # 1.9 m/s
const CALL_DIST: float = 70.0       # yaya oyuncuya seslenme mesafesi
const TALK_DIST: float = 48.0       # E ile konuşma
const WINDOW_RANGE: float = 150.0   # araç bu kadar yakında yavaşlarsa cama gelir

# kind → ad, oturur mu, çocuk mu, kadın mı, elindeki eşya, saat aralığı, araç camına gelir mi
const KINDS: Dictionary = {
	"dilenci": {"ad": "Yaşlı amca", "sit": true, "child": false, "woman": false, "item": "kupa", "saat": [7.0, 22.0], "cam": false},
	"dilenci_teyze": {"ad": "Yaşlı teyze", "sit": true, "child": false, "woman": true, "item": "kupa", "saat": [7.0, 21.0], "cam": false},
	"mendil_kadin": {"ad": "Mendil satan kadın", "sit": false, "child": false, "woman": true, "item": "mendil", "saat": [8.0, 21.0], "cam": true},
	"cicek_kadin": {"ad": "Çiçek satan kadın", "sit": false, "child": false, "woman": true, "item": "cicek", "saat": [9.0, 22.0], "cam": true},
	"cocuk_su": {"ad": "Su satan çocuk", "sit": false, "child": true, "woman": false, "item": "su", "saat": [10.0, 19.0], "cam": true},
	"cocuk_mendil": {"ad": "Mendil satan çocuk", "sit": false, "child": true, "woman": false, "item": "mendil", "saat": [10.0, 19.0], "cam": true},
}

const CALLS: Dictionary = {
	"dilenci": ["Allah razı olsun evladım...", "Hayırlı işler zabıta bey.", "Bir çorbalık bir şey var mı oğlum?"],
	"dilenci_teyze": ["Kuzum, Allah yardımcın olsun.", "Hayırlı akşamlar yavrum.", "Üşüdüm biraz, bugün rüzgâr sert."],
	"mendil_kadin": ["Mendil al, hayır dua al!", "Üç paket on lira, abim!", "Islak mendil de var, kuru da!"],
	"cicek_kadin": ["Hanıma bir demet götür, yüzü güler!", "Taze bunlar, sabah geldi!", "Zabıta bey, bir gül? Gönül alır."],
	"cocuk_su": ["Abi su? Soğuk soğuk!", "Buz gibi su, beş lira!", "Abi bir tane al, son kaldı!"],
	"cocuk_mendil": ["Abi mendil? Bir tane al!", "Mendil abla, mendil!", "Abi bir paket, hadi!"],
}

const WINDOW_LINES: Dictionary = {
	"mendil_kadin": ["Abim camı aç, mendil!", "Hayırlı yolculuklar, bir mendil?"],
	"cicek_kadin": ["Zabıta bey, araca bir gül!", "Işıkta bekleyene çiçek bedava... değil ama ucuz!"],
	"cocuk_su": ["Abi su? Cam açık mı?", "Abi trafik uzun, su al!"],
	"cocuk_mendil": ["Abi mendil, cama koyayım mı?", "Abi bir paket al, hadi!"],
}

const STORIES: Array = ["Kırk yıl kapıcılık yaptım bu mahallede. Şimdi apartman otomatik kapı oldu, ben oldum boşta.",
	"Oğlum Almanya'da, arar bazen. Pazar günleri. Bazen.",
	"Bu caminin güvercinleri beni tanır. Belediye tanımaz ama güvercinler tanır.",
	"Gençken kayıkçıydım. Boğaz'ın her akıntısını bilirim, kira nasıl ödenir onu bilmem."]
const CHILD_TALK: Array = ["Okula gidiyom abi, öğleden sonra! Sonra buraya geliyom.",
	"Annem şurada, köprünün başında. O da mendil satıyo.",
	"Abi ben büyüyünce zabıta olcam. Sonra kendime ceza yazmıycam.",
	"Matematik iyiyim abi! Para üstünü hep ben veriyom."]

var main                       # main.gd (menü, balon, oyuncu, araç)
var people: Array = []         # {p, home, kind, v, face, cd, gone_day, helped_day, look, window}
var revision: int = 0          # 3D katman bu değişince yeniden kurar
var _spare: Array = []         # boşta kalan noktalar (yer değiştiren buraya gider)
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _scan_t: float = 0.0


func _ready() -> void:
	Game.region_changed.connect(func(_r: String) -> void: respawn())
	respawn()


func _tile_center(q: Vector2) -> Vector2:
	return Vector2(floorf(q.x / TILE) * TILE + TILE * 0.5, floorf(q.y / TILE) * TILE + TILE * 0.5)


func _road_neighbors(q: Vector2) -> int:
	var n: int = 0
	for d in [Vector2(TILE, 0), Vector2(-TILE, 0), Vector2(0, TILE), Vector2(0, -TILE)]:
		var dv: Vector2 = d
		if Game.tile_type(q + dv) == ROAD:
			n += 1
	return n


# Kaldırım: yol olmayan yürünebilir karo (sokak, meydan, rıhtım, köprü).
func _sidewalk(q: Vector2) -> bool:
	var t: int = Game.tile_type(q)
	return t == 1 or t == 2 or t == 7 or t == 8


func _far_enough(p: Vector2, spots: Array) -> bool:
	for s in spots:
		var sp: Vector2 = s["p"]
		if sp.distance_to(p) < SPACING:
			return false
	return true


# Mekânların çevresindeki karolar taranır: cami önü, köprü, iskele, kavşak kenarı.
func _find_spots() -> Array:
	var spots: Array = []
	for v in Game.venues:
		var vd: Dictionary = v
		var vp: Vector2 = Game.venue_pos(vd)
		var vname: String = String(vd.get("n", ""))
		var cami: bool = vname.contains("Cami")
		var iskele: bool = vname.contains("İskele")
		var best_side: Vector2 = Vector2.ZERO
		var best_d: float = 1e9
		for dy in range(-4, 5):
			for dx in range(-4, 5):
				var q: Vector2 = _tile_center(vp + Vector2(dx, dy) * TILE)
				var t: int = Game.tile_type(q)
				if t == 7 and _far_enough(q, spots):
					spots.append({"p": q, "tag": "kopru"})
				elif t == 8 and iskele and _far_enough(q, spots):
					spots.append({"p": q, "tag": "iskele"})
				elif t == ROAD and _road_neighbors(q) >= 3:
					for d in [Vector2(TILE, 0), Vector2(-TILE, 0), Vector2(0, TILE), Vector2(0, -TILE)]:
						var dv: Vector2 = d
						var sq: Vector2 = q + dv
						if _sidewalk(sq) and Game.tile_type(sq) != 7 and _far_enough(sq, spots):
							spots.append({"p": sq, "tag": "isik"})
							break
				if cami and (t == 1 or t == 2):
					var dd: float = q.distance_to(vp)
					if dd < best_d:
						best_d = dd
						best_side = q
		if cami and best_d < 1e8 and _far_enough(best_side, spots):
			spots.append({"p": best_side, "tag": "cami"})
	return spots


func respawn() -> void:
	people.clear()
	_spare.clear()
	revision += 1
	if not ENABLED or Game.venues.is_empty() or Game.land == null:
		return
	_rng.seed = hash(Game.region) + 1923
	var spots: Array = _find_spots()
	# karıştır (tekrarlanabilir)
	for i in range(spots.size() - 1, 0, -1):
		var j: int = _rng.randi() % (i + 1)
		var tmp = spots[i]
		spots[i] = spots[j]
		spots[j] = tmp
	for s in spots:
		var tag: String = String(s["tag"])
		var kind: String = ""
		var r: float = _rng.randf()
		match tag:
			"cami":
				kind = "dilenci" if r < 0.55 else ("dilenci_teyze" if r < 0.85 else "cicek_kadin")
			"kopru":
				kind = "mendil_kadin" if r < 0.5 else ("cocuk_mendil" if r < 0.75 else "cicek_kadin")
			"iskele":
				kind = "cocuk_su" if r < 0.4 else ("cicek_kadin" if r < 0.7 else "mendil_kadin")
			_:
				kind = "cocuk_su" if r < 0.35 else ("mendil_kadin" if r < 0.65 else ("cocuk_mendil" if r < 0.85 else "dilenci"))
		if people.size() >= MAX_PEOPLE:
			_spare.append(s["p"])
			continue
		var p: Vector2 = s["p"]
		people.append({"p": p, "home": p, "kind": kind, "v": Vector2.ZERO, "face": Vector2.from_angle(_rng.randf() * TAU),
			"cd": _rng.randf_range(2.0, 10.0), "gone_day": -1, "helped_day": -1, "look": _rng.randi() % 1000, "window": false})


func _prot_key(i: int) -> String:
	return "sokak_korundu_%s_%d" % [Game.region, i]


func kind_of(i: int) -> Dictionary:
	return KINDS.get(String(people[i]["kind"]), {})


func is_active(i: int) -> bool:
	var s: Dictionary = people[i]
	if int(s["gone_day"]) == Game.day or Game.flags.has(_prot_key(i)):
		return false
	var hr: Array = kind_of(i).get("saat", [8.0, 20.0])
	var h: float = Game.hour()
	if not (h >= float(hr[0]) and h < float(hr[1])):
		return false
	if RITIM_ON:
		# v352: kişi başına sabit karma; tablo düşükken (sabah erken, öğleden sonra arası, Pazar sabahı) bir kısmı yok,
		# yağmurda türüne göre bir kısmı saçak altına/eve gitmiş. Karma sabit olduğu için aynı kişi gün içinde yanıp sönmez.
		var e: float = float(absi(hash(i * 7919 + 13)) % 1000) / 1000.0
		if e > 0.3 + 0.75 * SR3.carpan("yaya", h):
			return false
		if main != null and main.get("weather") != null and bool(main.weather.raining):
			var e2: float = float(absi(hash(i * 104729 + Game.day)) % 1000) / 1000.0
			if e2 < float(YAGMURDA_KACAN.get(String(s["kind"]), 0.4)):
				return false
	return true


func _pick(arr: Array) -> String:
	if arr.is_empty():
		return ""
	return String(arr[randi() % arr.size()])


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	var pp: Vector2 = main.player.position
	var driving: bool = bool(main.car.driving)
	var car_pos: Vector2 = main.car.position
	var slow: bool = driving and absf(float(main.car.speed)) < 8.0
	var car_left: Vector2 = -Vector2.RIGHT.rotated(float(main.car.rotation))   # sürücü tarafı (solda)
	_scan_t -= delta
	var rescan: bool = _scan_t <= 0.0
	if rescan:
		_scan_t = 0.5
	for i in people.size():
		var s: Dictionary = people[i]
		s["cd"] = float(s["cd"]) - delta
		if not is_active(i):
			s["window"] = false
			continue
		var kind: String = String(s["kind"])
		var k: Dictionary = KINDS[kind]
		var home: Vector2 = s["home"]
		var p: Vector2 = s["p"]
		var target: Vector2 = home
		var to_window: bool = bool(k["cam"]) and slow and car_pos.distance_to(home) < WINDOW_RANGE
		var to_traffic: bool = false
		if to_window:
			target = car_pos + car_left * 22.0
		elif bool(k["cam"]):
			# kırmızıda bekleyen trafik aracının sürücü camına
			if rescan:
				s["veh"] = _stopped_vehicle_near(home)
			var vi: int = int(s.get("veh", -1))
			if vi >= 0 and vi < main.traffic.vehicles.size() and bool(main.traffic.vehicles[vi].get("stopped", false)):
				var pose: Array = main.traffic.pose_of(main.traffic.vehicles[vi])
				var vp: Vector2 = pose[0]
				var vd: Vector2 = pose[1]
				target = vp + Vector2(vd.y, -vd.x) * 15.0
				to_traffic = true
		var to: Vector2 = target - p
		if to.length() > 3.0:
			var step: Vector2 = to.normalized() * WALK * (1.25 if to_window else 1.0) * delta
			if step.length() > to.length():
				step = to
			s["p"] = p + step
			s["v"] = step / maxf(delta, 0.001)
			s["face"] = to
			s["window"] = false
		else:
			s["v"] = Vector2.ZERO
			if to_window or to_traffic:
				s["face"] = (car_pos - p) if to_window else (target - home)
				s["window"] = to_window
				if float(s["cd"]) <= 0.0 and p.distance_to(pp) < 400.0:
					s["cd"] = randf_range(9.0, 14.0)
					main.bubbles.say(p, _pick(WINDOW_LINES.get(kind, [])))
			else:
				s["window"] = false
		# yürüyen oyuncuya seslenir
		if not driving and float(s["cd"]) <= 0.0 and p.distance_to(pp) < CALL_DIST:
			s["cd"] = randf_range(14.0, 26.0)
			s["face"] = pp - p
			if randf() < 0.6:
				main.bubbles.say(p, _pick(CALLS.get(kind, [])))


func _stopped_vehicle_near(home: Vector2) -> int:
	if main.traffic == null:
		return -1
	# v465 akıcılık: her satıcı yarım saniyede bir bütün araçları (4.400) geziyordu (karede ~35 ms); artık yakın liste
	var vs: Array = preload("res://world/trafik_lod.gd").liste(main.traffic)
	var best: float = WINDOW_RANGE
	var idx: int = -1
	for j in vs.size():
		var v: Dictionary = vs[j]
		if not bool(v.get("stopped", false)) or bool(v.get("park", false)):
			continue                           # v91: park etmiş (boş) araca satıcı gitmez
		var vp: Vector2 = main.traffic.position_of(v)
		var d: float = vp.distance_to(home)
		if d < best:
			best = d
			idx = int(v.get("_i", j))
	return idx


# Oyuncunun yanındaki (araçtaysa camdaki) kişi; yoksa -1.
func near(pos: Vector2) -> int:
	if not ENABLED:
		return -1
	var driving: bool = main != null and bool(main.car.driving)
	var best: float = TALK_DIST
	var idx: int = -1
	for i in people.size():
		if not is_active(i):
			continue
		if driving and not bool(people[i]["window"]):
			continue
		var sp: Vector2 = people[i]["p"]
		var d: float = sp.distance_to(pos)
		if d < best:
			best = d
			idx = i
	return idx


func hud_prompt(pos: Vector2) -> Dictionary:
	var i: int = near(pos)
	if i < 0:
		return {}
	var ad: String = String(kind_of(i).get("ad", "Vatandaş"))
	if bool(people[i]["window"]):
		ad += " (camda)"
	return {"prompt": ad, "prompt_sub": "E ile konuş", "prompt_key": "E"}


# main._interact en başta çağırır. Yanında biri varsa menüyü açar ve true döner.
func interact(pos: Vector2) -> bool:
	var i: int = near(pos)
	if i < 0:
		return false
	var s: Dictionary = people[i]
	var k: Dictionary = kind_of(i)
	s["face"] = pos - Vector2(s["p"])
	s["v"] = Vector2.ZERO
	var opts: Array = []
	var item: String = String(k["item"])
	if bool(k["child"]):
		if item == "su":
			opts.append({"t": "Su al (10 ₺)", "cb": _buy.bind(i, 10, "Sağ ol abi! Soğuk, bak!", 3)})
		else:
			opts.append({"t": "Bir paket mendil al (10 ₺)", "cb": _buy.bind(i, 10, "Sağ ol abi! Hayırlı işler!", 0)})
		opts.append({"t": "Simit ve ayran ısmarla (30 ₺)", "cb": _treat.bind(i, 30, "Simit mi? Yaşasın! Abi sen iyi zabıtasın.", 1)})
		opts.append({"t": "Okulunu, ailesini nazikçe sor", "cb": _talk.bind(i, CHILD_TALK)})
		opts.append({"t": "Sosyal Destek ekibine haber ver (çocuk koruma)", "cb": _protect.bind(i)})
	elif bool(k["sit"]):
		opts.append({"t": "Bozukluk ver (20 ₺)", "cb": _treat.bind(i, 20, "Allah razı olsun evladım.", 1)})
		opts.append({"t": "Sıcak çorba ısmarla (45 ₺)", "cb": _treat.bind(i, 45, "Mercimek mi? Ciğerime işledi, sağ ol.", 2)})
		opts.append({"t": "Hal hatır sor", "cb": _talk.bind(i, STORIES)})
		opts.append({"t": "Belediyenin sosyal yardım masasına yönlendir", "cb": _refer.bind(i)})
		opts.append({"t": "Yer değiştirmesini rica et (cami girişi açık kalsın)", "cb": _relocate.bind(i)})
	else:
		if item == "cicek":
			opts.append({"t": "Bir demet çiçek al (40 ₺)", "cb": _buy.bind(i, 40, "Hayırlı olsun, kime gidiyorsa sevinsin!", 0)})
		else:
			opts.append({"t": "Mendil al (10 ₺)", "cb": _buy.bind(i, 10, "Bereket versin abim.", 0)})
		opts.append({"t": "Seyyar satış iznini sor", "cb": _permit.bind(i)})
		opts.append({"t": "Belediyenin sosyal yardım masasına yönlendir", "cb": _refer.bind(i)})
		opts.append({"t": "Yer değiştirmesini rica et (yaya yolu açılsın)", "cb": _relocate.bind(i)})
		opts.append({"t": "İyi günler dile, görmezden gel", "cb": _ignore.bind(i)})
	main.menu.open(String(k["ad"]), opts)
	return true


func _say(i: int, text: String) -> void:
	main.bubbles.say(people[i]["p"], text)


func _pay(price: int) -> bool:
	if Game.money < price:
		Game.toast.emit("Cüzdan boş. Zabıta maaşı ayın 15'inde, iyilik her gün.")
		return false
	Game.apply_fx({"para": -price})
	Sfx.play("para", -6.0)
	return true


# Günde bir kez vicdan kazandırır (para basıp vicdan çiftliği kurulmasın).
func _first_today(i: int) -> bool:
	var s: Dictionary = people[i]
	if int(s["helped_day"]) == Game.day:
		return false
	s["helped_day"] = Game.day
	return true


func _buy(i: int, price: int, line: String, energy: int) -> void:
	if not _pay(price):
		return
	_say(i, line)
	if energy > 0:
		Game.energy = mini(100, Game.energy + energy)
	if _first_today(i):
		Game.apply_fx({"vicdan": 1})


func _treat(i: int, price: int, line: String, vicdan: int) -> void:
	if not _pay(price):
		return
	_say(i, line)
	if _first_today(i):
		Game.apply_fx({"vicdan": vicdan})
	else:
		Game.toast.emit("Bugün zaten yardım ettin. Yine de çok makbule geçti.")


func _talk(i: int, arr: Array) -> void:
	_say(i, _pick(arr))
	Game.advance_minutes(5)


func _refer(i: int) -> void:
	var fx: Dictionary = {"amir": 1}
	if _first_today(i):
		fx["vicdan"] = 1
	Game.apply_fx(fx)
	_say(i, "Sıra numarası verirler mi? ...Verirler. Çok verirler.")
	Game.toast.emit("Sosyal yardım masasının adresini yazdın. Dilekçe, ikametgâh, iki fotoğraf. Fotoğrafçı da belediyenin karşısında, tesadüf.")


func _protect(i: int) -> void:
	Game.flags[_prot_key(i)] = true
	Game.apply_fx({"vicdan": 2, "amir": 1})
	_say(i, "Abi, annem de gelsin mi? ...Tamam.")
	Game.toast.emit("Sosyal Destek ekibi geldi. Çocuk ve ailesiyle görüşülecek, okul takibi yapılacak. Bu köşe artık boş; iyi ki boş.")


func _relocate(i: int) -> void:
	var s: Dictionary = people[i]
	Game.apply_fx({"amir": 1, "vicdan": -1})
	_say(i, "Peki evladım. Sen de işini yapıyorsun.")
	s["gone_day"] = Game.day
	if not _spare.is_empty():
		var old: Vector2 = s["home"]
		var np: Vector2 = _spare.pop_front()
		_spare.append(old)
		s["home"] = np
		s["p"] = np
	Game.toast.emit("Toparlanıp gitti. Kaldırım açıldı; içinde bir şey kapandı gibi.")


func _permit(i: int) -> void:
	Game.apply_fx({"amir": 1})
	_say(i, "Formu da mendille mi doldurayım abim?")
	Game.toast.emit("Seyyar satış izni: 14 sayfa form, 3 imza, 1 harç, 0 umut. Belediyeye not düştün: \"Form kısalsın.\"")


func _ignore(i: int) -> void:
	var fx: Dictionary = {"amir": -1}
	if _first_today(i):
		fx["vicdan"] = 1
	Game.apply_fx(fx)
	_say(i, "Sağ ol abim, Allah işini rast getirsin.")

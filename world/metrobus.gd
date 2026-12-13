extends Node
# v80 U4b: Metrobüs (D-100 kesiti, Anadolu yakası: Söğütlüçeşme–Altunizade).
#  - routes.json "mb1" (k = "metrobus", 7 karo geniş yol; tools/metrobus_yol.py). vehicles.gd bu hatta 4 körüklü
#    metrobüs (METROBUS_SRC) ve bariyer dışında iki yönde ikişer şeritli araç trafiği ("mb1_y1/_y2") kurar.
#  - Yolun ortasında bariyerli metrobüs yolu: istasyonlar arasında şeritler ortaya yakın (LANE_IN), istasyonda ada
#    peronun iki yanına açılır (LANE_OUT), hat uçlarında ortada birleşip döner. Şerit her kare buradan yazılır.
#  - Her istasyonda ada peron + saçak, iki yandaki merdiven kulelerinden üst geçit ve perona inen orta merdiven.
#    Üst geçidin dibinde E: İstanbulkard basıp perona in ya da karşı kaldırıma geç (yol bariyerli, karşıya ancak
#    üst geçitten geçilir). Peronda E: yön seç ve bekle, ya da üst geçitten çık. Metrobüste: durakta E ile in.
#  - Çarpışma: yan/orta bariyer ve peron kenarları Game.set_solids("metrobus") kapsülleri (oyuncu ve zabıta aracı).
# KAPATMA: ENABLED = false → koridor çizilmez, istasyon/bariyer yok, metrobüsler durmadan ortada gider
#          (yol karoları kalır; tamamen geri dönmek için data/routes.json'dan "mb1" kaydını sil, tiles.png'yi v79'dan al).

const ENABLED: bool = true
const PATH_ID: String = "mb1"              # ilk hat (main.metrobus); v125: her örnek kendi path_id'sini taşır
const TR = preload("res://world3d/terrain3d.gd")
const UG = preload("res://world/ust_gecit.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const FARE: int = 27
const DWELL: float = 9.0
const APPROACH_PX: float = 1300.0           # beklemeye başlayınca metrobüs bu kadar geriden gelir (~14 sn)
# enine ölçüler (m, yol ekseninden; +x = ileri yönün sağı değil, ex = (f.y, -f.x) tarafı)
const LANE_IN: float = 2.0
const LANE_OUT: float = 4.0
const PLAT_W: float = 2.45                  # ada peron yarı genişliği
const PLAT_L: float = 22.0                  # peron yarı boyu
const PLAT_H: float = 0.35
const SPREAD: float = 40.0                  # şeritlerin açılıp kapandığı geçiş
const END_M: float = 24.0                   # uçta şeritler ortada birleşir
const BAR_X: float = 6.4                    # yan New Jersey bariyeri
const CAR_LINE: float = 11.15               # iki araç şeridi arası kesik çizgi
const EDGE_X: float = 14.6                  # dış kenar çizgisi
const STAIR_X: float = 15.3                 # yan merdiven kulesi ekseni
const STAIR_HW: float = 0.9
const DECK_Y: float = 5.6                   # üst geçit döşemesi (otobüs 3.3 m, kamyon payı)
const STAIR_RUN: float = 9.5
const STEP: float = 3.0                     # şerit örnek aralığı (m)
const CHUNK_N: int = 30                     # parça başına örnek (≈90 m)
const NEAR_STAIR_PX: float = 76.0
const SOZLER: Array = [
	"Anons: \"Lütfen arka kapılardan ilerleyiniz.\" Arka kapı zaten tıklım tıklım.",
	"Körüğün üstünde duran genç virajda döndü, kendisi dönmedi. Ayakta sörf.",
	"Yanındaki amca telefonla bağırıyor: \"Metrobüsteyim, Zincirlikuyu'dayım!\" Daha Uzunçayır'dayız.",
	"Bir öğrenci ayakta uyuyor. Durak gelince uyanıp yine uyudu. Ustalık.",
	"Cam kenarındaki teyze yan şeritteki trafiğe bakıp mutlu mutlu iç çekti: \"Oh, bizim yol boş.\"",
	"Kapı kapanırken biri çantasını sıkıştırdı. Kapı açıldı, alkış koptu, kapı kapandı.",
	"Şoför anons etti: \"Arkadaşlar körüğün üstünde durmayalım.\" Körüğün üstündekiler birbirine baktı.",
]
# v125 U4c-2: Mecidiyeköy–Zincirlikuyu kesitine özgü sözler (mb2'de SOZLER yerine).
const SOZLER2: Array = [
	"Mecidiyeköy'de binen herkes Zincirlikuyu'da aktarma yapacak; kapının önü şimdiden pist gibi.",
	"Plaza çalışanı biri yaka kartını çıkarmayı unutmuş. Metrobüs onu da iş yerine sayıyor.",
	"Yanındaki genç kulaklığından toplantıya bağlanmış: \"Sesim geliyor mu?\" Geliyor, herkese geliyor.",
	"Camdan Büyükdere'nin kuleleri görünüyor. Bir teyze: \"Bunların camını kim siler?\" Sorusu havada kaldı.",
	"İki durak arası kısa; tam oturacak yer buldun, anons geldi. Kalktın.",
]
const REKLAM: Array = ["Turkcel · Çekmiyorsa üst geçide çık", "Trendoş · Yarın kapında (inşallah)",
	"Doyurgan · Aç kalma, aktarmada kalırsın", "Cıvıl · Sıkıştın mı? Yaz bize"]

var main
var path_id: String = PATH_ID                 # v125: "mb1" Anadolu kesiti, "mb2" Şişli kesiti
var riding: bool = false
var waiting: bool = false
var _pi: int = -1
var _st: Array = []                          # {s px, n, c px, f, ex}
var _key: String = ""
var _veh: Dictionary = {}
var _wait_si: int = -1
var _wait_dir: float = 1.0
var _wait_t: float = 0.0
var _prev_s: Dictionary = {}
var _soz_t: float = 0.0
var _root: Node3D
var _mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _plat_i: int = -1                         # oyuncunun durduğu peron (her kare)

static var _cor: Dictionary = {}
static var _cor_key: String = ""


func setup(m, pid: String = PATH_ID) -> void:
	main = m
	path_id = pid


# v125: çarpışma kümesi anahtarı hatta özgü (iki hat birbirinin bariyerini silmesin; ilk hat eski adını korur).
func _solid_key() -> String:
	return "metrobus" if path_id == PATH_ID else "metrobus_" + path_id


# v125: main hangi hattın "etkin" olduğuna (üst geçit, kapı, iç kamera) oyuncuya en yakın istasyonla karar verir.
func dist2_to(p: Vector2) -> float:          # karesi (px²); yalnız karşılaştırma için
	var best: float = 1e18
	for e in _st:
		best = minf(best, p.distance_squared_to(Vector2(e["c"])))
	return best


func _soz() -> String:
	var arr: Array = SOZLER2 if path_id != PATH_ID else SOZLER
	return String(arr[randi() % arr.size()])


# city3d: bu karo metrobüs koridorunda mı (rastgele zebra/rögar çizilmesin)?
static func in_corridor(tx: int, ty: int) -> bool:
	if not ENABLED:
		return false
	var key: String = "%s|%d" % [Game.region, Game.routes.size()]
	if key != _cor_key:
		_cor_key = key
		_cor = {}
		for r in Game.routes:
			if String(r.get("k", "")) != "metrobus":
				continue
			var pts: Array = r["pts"]
			for i in range(1, pts.size()):
				var a: Vector2 = Vector2(float(pts[i - 1][0]), float(pts[i - 1][1]))
				var b: Vector2 = Vector2(float(pts[i][0]), float(pts[i][1]))
				var ab: Vector2 = b - a
				var l2: float = maxf(ab.length_squared(), 0.0001)
				for y in range(int(minf(a.y, b.y)) - 5, int(maxf(a.y, b.y)) + 6):
					for x in range(int(minf(a.x, b.x)) - 5, int(maxf(a.x, b.x)) + 6):
						var q: Vector2 = Vector2(float(x) + 0.5, float(y) + 0.5)
						var t: float = clampf((q - a).dot(ab) / l2, 0.0, 1.0)
						if q.distance_to(a + ab * t) < 3.7:
							_cor[Vector2i(x, y)] = true
	return _cor.has(Vector2i(tx, ty))


func _ensure() -> void:
	var tr0 = main.traffic
	var key: String = "%s|%d|%s" % [Game.region, tr0.paths.size(), path_id]   # v125: hat adı da anahtarda (metrobus_kapi3d yeniden kurar)
	if key == _key:
		return
	_key = key
	_pi = -1
	_st = []
	_prev_s = {}
	riding = false
	waiting = false
	_veh = {}
	if _root != null:
		_root.queue_free()
		_root = null
	Game.set_solids(_solid_key(), [])
	for i in tr0.paths.size():
		if String(tr0.paths[i]["id"]) == path_id and String(tr0.paths[i]["kind"]) == "metrobus":
			_pi = i
	if _pi < 0:
		return
	var route: Dictionary = {}
	for r in Game.routes:
		if String(r.get("id", "")) == path_id:
			route = r
	var p: Dictionary = tr0.paths[_pi]
	var ln: float = float(p["len"])
	for d in route.get("duraklar", []):
		var da: Array = d
		var s: float = clampf(float(da[1]), 0.0, 1.0) * ln
		var fr: Array = _frame(s)
		_st.append({"s": s, "n": String(da[0]), "c": fr[0], "f": fr[1], "ex": fr[2]})
	_build()


# Yol ekseninde s noktası, yumuşatılmış yön ve yan eksen (px).
func _frame(s: float) -> Array:
	var p: Dictionary = main.traffic.paths[_pi]
	var ln: float = float(p["len"])
	var a: Vector2 = main.traffic._sample(p, clampf(s - 24.0, 0.0, ln))[0]
	var b: Vector2 = main.traffic._sample(p, clampf(s + 24.0, 0.0, ln))[0]
	var c: Vector2 = main.traffic._sample(p, clampf(s, 0.0, ln))[0]
	var f: Vector2 = (b - a).normalized()
	return [c, f, Vector2(f.y, -f.x)]


func _st_dist_m(s: float) -> float:
	var best: float = 1e9
	for e in _st:
		best = minf(best, absf(s - float(e["s"])) / 8.0)
	return best


# Metrobüs şeridinin eksenden uzaklığı (m): istasyonda açılır, uçta ortada birleşir.
func lane_m(s: float) -> float:
	var ln: float = float(main.traffic.paths[_pi]["len"])
	var d: float = _st_dist_m(s)
	var lane: float = LANE_IN
	if d < PLAT_L:
		lane = LANE_OUT
	elif d < PLAT_L + SPREAD:
		lane = lerpf(LANE_OUT, LANE_IN, smoothstep(0.0, 1.0, (d - PLAT_L) / SPREAD))
	var e: float = minf(s, ln - s) / 8.0
	if e < END_M:
		lane *= smoothstep(0.0, 1.0, e / END_M)
	return lane


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	_ensure()
	if _pi < 0:
		return
	var vs: Array = main.traffic.vehicles
	for vi in vs.size():
		var v: Dictionary = vs[vi]
		if int(v["path"]) != _pi:
			continue
		var s: float = float(v["s"])
		v["lane"] = lane_m(s) * 8.0
		var ps: float = float(_prev_s.get(vi, s))
		_prev_s[vi] = s
		if float(v.get("hold", 0.0)) > 0.0:
			continue
		v.erase("at")
		for si in _st.size():
			var ss: float = float(_st[si]["s"])
			if (ps < ss and s >= ss) or (ps > ss and s <= ss):
				v["s"] = ss
				v["hold"] = DWELL
				v["at"] = si
				_prev_s[vi] = ss
				if riding and is_same(v, _veh):
					var ek: String = main.mb_aktarma.not_ekle(self, si) if main.get("mb_aktarma") != null and float(v["dir"]) > 0.0 else ""
					main._on_toast("%s istasyonu. Kapılar açıldı — E ile in.%s" % [String(_st[si]["n"]), ek])
				break
	_plat_i = -1 if riding else _plat_index(main.player.position)
	if _lamp_mat != null and main.w3d != null:
		_lamp_mat.emission_energy_multiplier = lerpf(0.3, 3.2, float(main.w3d.night_k))
	if waiting:
		_wait_t += delta
		if _plat_i != _wait_si:
			waiting = false
			main._on_toast("Perondan ayrıldın; metrobüs sensiz gitti. Kart parası da gitti.")
		elif float(_veh.get("hold", 0.0)) > 0.0 and int(_veh.get("at", -1)) == _wait_si and float(_veh["dir"]) == _wait_dir:
			waiting = false
			riding = true
			_soz_t = 6.0
			Sfx.play("tik", -6.0)
			main._on_toast("Metrobüse sıkıştın. %s" % _soz())
		elif _wait_t > 45.0:
			_veh["s"] = float(_st[_wait_si]["s"])       # takıldıysa: metrobüs "geldi"
			_veh["dir"] = _wait_dir
			_veh["hold"] = DWELL
			_veh["at"] = _wait_si
	if riding:
		var pose: Array = main.traffic.pose_of(_veh)
		main.player.position = pose[0]
		main.heading = pose[1]
		main.last_move = Vector2.ZERO
		_soz_t -= delta
		if _soz_t <= 0.0:
			_soz_t = 24.0
			if randf() < 0.6:
				main._on_toast(_soz())


# Oyuncu yerden ne kadar yüksekte (peron) — world3d._update_player.
func plat_y() -> float:
	if not ENABLED or riding:
		return 0.0
	return PLAT_H if _plat_i >= 0 else 0.0


func _local(si: int, p: Vector2) -> Vector2:
	var e: Dictionary = _st[si]
	var rel: Vector2 = p - Vector2(e["c"])
	return Vector2(rel.dot(Vector2(e["ex"])), rel.dot(Vector2(e["f"]))) / 8.0   # (x m, z m)


func _world(si: int, x: float, z: float) -> Vector2:
	var e: Dictionary = _st[si]
	return Vector2(e["c"]) + (Vector2(e["ex"]) * x + Vector2(e["f"]) * z) * 8.0


func _plat_index(p: Vector2) -> int:
	if _pi < 0:
		return -1
	for si in _st.size():
		var l: Vector2 = _local(si, p)
		if absf(l.x) < PLAT_W + 0.2 and absf(l.y) < PLAT_L + 0.2:
			return si
	return -1


# Yan merdiven dibi: [istasyon, taraf ±1] ya da [].
func _stair_near(p: Vector2) -> Array:
	if _pi < 0:
		return []
	for si in _st.size():
		for g in [-1.0, 1.0]:
			if p.distance_to(_world(si, float(g) * STAIR_X, -STAIR_RUN - 2.6)) < NEAR_STAIR_PX:
				return [si, float(g)]
	return []


func _dir_name(dir: float) -> String:
	return String(_st[_st.size() - 1]["n"]) if dir > 0.0 else String(_st[0]["n"])


# dir +1 metrobüsleri pose_of'ta eksenin ex (+x) tarafında akar.
func _side_dir(x: float) -> float:
	return 1.0 if x >= 0.0 else -1.0


func _yon(v: Vector2) -> String:
	var a: float = rad_to_deg(atan2(-v.y, v.x))
	var names: Array = ["doğu", "kuzeydoğu", "kuzey", "kuzeybatı", "batı", "güneybatı", "güney", "güneydoğu"]
	return names[int(round(fposmod(a, 360.0) / 45.0)) % 8]


func _place(q: Vector2, toward: Vector2) -> bool:
	for r in [0.0, 10.0, 20.0, 32.0, 48.0, 70.0]:
		for k in 8:
			var c: Vector2 = q + toward * float(r) if k == 0 else q + Vector2.from_angle(float(k) * TAU / 8.0) * float(r)
			if main._fits(c):
				main.player.position = c
				main.last_move = Vector2.ZERO
				return true
	return false


func key_e() -> bool:
	if not ENABLED or main == null:
		return false
	_ensure()
	if _pi < 0:
		return false
	if riding:
		if float(_veh.get("hold", 0.0)) <= 0.0 or int(_veh.get("at", -1)) < 0:
			main._on_toast("Kapılar ancak istasyonda açılır. Şoför bey camdan \"Yok öyle!\" işareti yaptı.")
			return true
		var si: int = int(_veh["at"])
		var pose: Array = main.traffic.pose_of(_veh)
		var l: Vector2 = _local(si, pose[0])
		riding = false
		var tgt: Vector2 = _world(si, signf(l.x) * (PLAT_W - 0.9), clampf(l.y, -PLAT_L + 2.0, PLAT_L - 2.0))
		if not _place(tgt, Vector2.ZERO):
			main.player.position = tgt
		var anlar: Array = main.transit.get("anlar", [])
		var an: String = String(anlar[randi() % anlar.size()]) if not anlar.is_empty() else ""
		main._on_toast("İndin: %s. Çıkış üst geçitten. %s" % [String(_st[si]["n"]), an])
		return true
	if waiting:
		waiting = false
		main._on_toast("Beklemekten vazgeçtin. Kart parası iade edilmez; sistem öyle.")
		return true
	var pi: int = _plat_index(main.player.position)
	if pi >= 0:
		_plat_menu(pi)
		return true
	var sn: Array = _stair_near(main.player.position)
	if not sn.is_empty():
		_stair_menu(int(sn[0]), float(sn[1]))
		return true
	return false


func _plat_menu(si: int) -> void:
	var opts: Array = []
	var here: float = _side_dir(_local(si, main.player.position).x)
	for d in [1.0, -1.0]:
		var dir: float = float(d)
		if (dir > 0.0 and si >= _st.size() - 1) or (dir < 0.0 and si <= 0):
			continue                                 # hat sonu: o yöne sefer yok
		var side: String = "bu kenar" if dir == here else "karşı kenar"
		opts.append({"t": "%s yönü metrobüsünü bekle (%s)" % [_dir_name(dir), side], "cb": wait_for.bind(si, dir)})
	for g in [-1.0, 1.0]:
		var gx: float = float(g)
		var out: Vector2 = Vector2(_st[si]["ex"]) * gx
		opts.append({"t": "Üst geçitten çık — %s kaldırımı" % _yon(out), "cb": _exit_to.bind(si, gx)})
	if main.get("mb_aktarma") != null:
		main.mb_aktarma.secenek(self, si, opts)      # v138 U4c-3: uç istasyonda köprü seferi
	main.menu.open("%s metrobüs istasyonu" % String(_st[si]["n"]), opts)


func _stair_menu(si: int, side: float) -> void:
	var other: Vector2 = Vector2(_st[si]["ex"]) * -side
	var opts: Array = [
		{"t": "Turnikeden geç, perona in (İstanbulkard %d ₺)" % FARE, "cb": _enter.bind(si)},
		{"t": "Üst geçitten karşıya geç — %s kaldırımı (ücretsiz)" % _yon(other), "cb": _exit_to.bind(si, -side)},
	]
	main.menu.open("%s üst geçidi" % String(_st[si]["n"]), opts)


func _enter(si: int) -> void:
	if Game.money < FARE:
		main._on_toast("Bakiye yetersiz. Turnike kırmızı yandı, arkadaki kuyruk iç çekti.")
		return
	Game.money -= FARE
	Game.stat("harcama", FARE)
	var tgt: Vector2 = _world(si, 0.0, STAIR_RUN + 3.4)
	if not _place(tgt, Vector2.ZERO):
		main.player.position = tgt
	Sfx.play("tik", -8.0)
	main._on_toast("Kartı bastın (%d ₺), üst geçitten perona indin. Peronda E: yön seç." % FARE)


func _exit_to(si: int, side: float) -> void:
	var foot: Vector2 = _world(si, side * STAIR_X, -STAIR_RUN - 2.6)
	var out: Vector2 = Vector2(_st[si]["ex"]) * side
	if not _place(foot + out * 24.0, out):
		_place(foot, out)
	main._on_toast("Üst geçitten %s kaldırımına indin. Basamak sayısı: 32. Kalbin: hızlı." % _yon(out))


func wait_for(si: int, dir: float) -> void:
	if riding or waiting:
		return
	var p: Dictionary = main.traffic.paths[_pi]
	var ss: float = float(_st[si]["s"])
	var best: int = -1
	var best_d: float = 1e18
	var vs: Array = main.traffic.vehicles
	for vi in vs.size():
		if int(vs[vi]["path"]) != _pi:
			continue
		var v: Dictionary = vs[vi]
		var gap: float = (ss - float(v["s"])) * dir      # bu yönde gelen ve henüz geçmemiş olan tercih
		var d: float = gap if gap >= 0.0 and float(v["dir"]) == dir else 1e9 + absf(gap)
		if d < best_d:
			best_d = d
			best = vi
	if best < 0:
		main._on_toast("Hatta metrobüs yok. Hepsi Zincirlikuyu'da sıkışmış olmalı.")
		return
	_veh = vs[best]
	var held_here: bool = float(_veh.get("hold", 0.0)) > 0.0 and int(_veh.get("at", -1)) == si and float(_veh["dir"]) == dir
	if not held_here and (best_d > APPROACH_PX or float(_veh["dir"]) != dir):
		var s0: float = clampf(ss - dir * APPROACH_PX, 0.0, float(p["len"]))
		_veh["s"] = s0
		_veh["dir"] = dir
		_veh["hold"] = 0.0
		_veh.erase("at")
		_prev_s[best] = s0
	_wait_si = si
	_wait_dir = dir
	_wait_t = 0.0
	waiting = true
	Game.stat("yolculuk")
	var here: float = _side_dir(_local(si, main.player.position).x)
	var where: String = "bu kenara" if here == dir else "karşı kenara (peronda karşıya yürü)"
	main._on_toast("%s yönü metrobüsü geliyor; %s yanaşacak. Sarı çizginin gerisinde bekle." % [_dir_name(dir), where])


# v138 U4c-3: köprü seferiyle gelen oyuncu bu hattın si istasyonunda dir yönündeki metrobüse doğrudan biner
# (metrobus_aktarma, ekran kararıkken). En yakın metrobüs istasyona alınır; kapılar ek_bekle kadar fazla açık kalır.
func aktarma_bin(si: int, dir: float, ek_bekle: float) -> bool:
	_ensure()
	if _pi < 0 or si < 0 or si >= _st.size() or riding:
		return false
	var ss: float = float(_st[si]["s"])
	var best: int = -1
	var bd: float = 1e18
	var vs: Array = main.traffic.vehicles
	for vi in vs.size():
		if int(vs[vi]["path"]) != _pi:
			continue
		var d: float = absf(float(vs[vi]["s"]) - ss)
		if d < bd:
			bd = d
			best = vi
	if best < 0:
		return false
	_veh = vs[best]
	_veh["s"] = ss
	_veh["dir"] = dir
	_veh["hold"] = DWELL + ek_bekle
	_veh["at"] = si
	_prev_s[best] = ss
	waiting = false
	riding = true
	_soz_t = 14.0 + ek_bekle
	var pose: Array = main.traffic.pose_of(_veh)
	main.player.position = pose[0]
	main.heading = pose[1]
	main.last_move = Vector2.ZERO
	return true


func hud_prompt() -> Dictionary:
	if not ENABLED or _pi < 0:
		return {}
	if waiting:
		return {"prompt": "Metrobüs bekleniyor", "prompt_sub": "%s yönü · E: vazgeç" % _dir_name(_wait_dir), "prompt_key": "E"}
	if riding:
		var at: int = int(_veh.get("at", -1)) if float(_veh.get("hold", 0.0)) > 0.0 else -1
		if at >= 0:
			return {"prompt": "İstasyon: " + String(_st[at]["n"]), "prompt_sub": "Kapılar açık · E ile in", "prompt_key": "E"}
		var s: float = float(_veh["s"])
		var dv: float = float(_veh["dir"])
		var nxt: String = ""
		var best: float = 1e18
		for e in _st:
			var gap: float = (float(e["s"]) - s) * dv
			if gap > 1.0 and gap < best:
				best = gap
				nxt = String(e["n"])
		if nxt == "":
			nxt = "hat sonu (metrobüs döner)"
		return {"prompt": "34 Metrobüs", "prompt_sub": "Sonraki istasyon: %s · fareyle etrafa bak" % nxt}
	if _plat_i >= 0:
		return {"prompt": "Metrobüs peronu · " + String(_st[_plat_i]["n"]), "prompt_sub": "E: yön seç ve bekle / üst geçitten çık", "prompt_key": "E"}
	var sn: Array = _stair_near(main.player.position)
	if not sn.is_empty():
		return {"prompt": "Metrobüs üst geçidi · " + String(_st[int(sn[0])]["n"]), "prompt_sub": ("Merdivene yürü ya da E: perona in (%d ₺) / karşıya geç" if UG.ENABLED else "E: perona in (%d ₺) / karşıya geç") % FARE, "prompt_key": "E"}
	return {}


# ---------------- 3D ----------------
# Üçgen: yönü n'ye göre düzeltilir (Godot ön yüz: saat yönü, (b-a)x(c-a) = -n; tramvay peronuyla aynı kural).
func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
	var bb: Vector3 = b
	var cc: Vector3 = c
	if (b - a).cross(c - a).dot(n) > 0.0:
		bb = c
		cc = b
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(bb)
	st.add_vertex(cc)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	_tri(st, a, b, c, n, col)
	_tri(st, a, c, d, n, col)


# Eksen hizalı kutu (yerel çerçevede); alt yüz yok.
func _box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	_obox(st, c, Vector3.RIGHT * h.x, Vector3.UP * h.y, Vector3.BACK * h.z, col)


func _obox(st: SurfaceTool, c: Vector3, ax: Vector3, ay: Vector3, az: Vector3, col: Color) -> void:
	var nx: Vector3 = ax.normalized()
	var ny: Vector3 = ay.normalized()
	var nz: Vector3 = az.normalized()
	var top: Color = col
	var sx: Color = Color(col.r * 0.82, col.g * 0.82, col.b * 0.82)
	var sz: Color = Color(col.r * 0.88, col.g * 0.88, col.b * 0.88)
	_quad(st, c + ay - ax - az, c + ay + ax - az, c + ay + ax + az, c + ay - ax + az, ny, top)
	for g in [-1.0, 1.0]:
		var f: float = float(g)
		_quad(st, c + ax * f - ay - az, c + ax * f + ay - az, c + ax * f + ay + az, c + ax * f - ay + az, nx * f, sx)
		_quad(st, c + az * f - ay - ax, c + az * f + ay - ax, c + az * f + ay + ax, c + az * f - ay + ax, nz * f, sz)


# a'dan b'ye kare kesitli kiriş (direk, korkuluk, kol).
func _beam(st: SurfaceTool, a: Vector3, b: Vector3, w: float, col: Color) -> void:
	var d: Vector3 = b - a
	var ln: float = d.length()
	if ln < 0.001:
		return
	var az: Vector3 = d / ln
	var up: Vector3 = Vector3.UP if absf(az.y) < 0.95 else Vector3.RIGHT
	var ax: Vector3 = up.cross(az).normalized()
	var ay: Vector3 = az.cross(ax).normalized()
	_obox(st, (a + b) * 0.5, ax * (w * 0.5), ay * (w * 0.5), az * (ln * 0.5), col)


func _mk(st: SurfaceTool, mat: Material, origin: Vector3, basis: Basis, range_m: float, shadow: bool) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.transform = Transform3D(basis, origin)
	mi.visibility_range_end = range_m
	mi.visibility_range_end_margin = 20.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)
	return mi


func _new_st() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _build() -> void:
	if main.w3d == null:
		return
	_root = Node3D.new()
	_root.name = "Metrobus_" + path_id
	main.w3d.add_child(_root)
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.albedo_color = Color(1.0, 0.97, 0.9)
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(1.0, 0.93, 0.8)
	_lamp_mat.emission_energy_multiplier = 0.3
	var caps: Array = []
	_build_corridor(caps)
	for si in _st.size():
		_build_station(si, caps)
	Game.set_solids(_solid_key(), caps)


# Örnekte (s) yerel nokta → dünya (zemine oturur), o başlangıca göre.
func _wp(fr: Array, x: float, y: float, o: Vector3) -> Vector3:
	var q: Vector2 = Vector2(fr[0]) + Vector2(fr[2]) * (x * 8.0)
	var xm: float = q.x / 8.0
	var zm: float = q.y / 8.0
	return Vector3(xm, TR.at(xm, zm) + y, zm) - o


func _cap(caps: Array, fa: Array, fb: Array, x: float, r_m: float) -> void:
	var a: Vector2 = Vector2(fa[0]) + Vector2(fa[2]) * (x * 8.0)
	var b: Vector2 = Vector2(fb[0]) + Vector2(fb[2]) * (x * 8.0)
	caps.append([a, b, r_m * 8.0])


# Bariyer kesiti (merkeze göre x, y): New Jersey profili.
const NJ: Array = [[-0.3, 0.0], [-0.21, 0.28], [-0.1, 0.82], [0.1, 0.82], [0.21, 0.28], [0.3, 0.0]]


func _profile(st: SurfaceTool, fa: Array, fb: Array, xc: float, sc: float, o: Vector3, col: Color) -> void:
	for k in NJ.size() - 1:
		var p0: Array = NJ[k]
		var p1: Array = NJ[k + 1]
		var x0: float = xc + float(p0[0]) * sc
		var x1: float = xc + float(p1[0]) * sc
		var y0: float = float(p0[1])
		var y1: float = float(p1[1])
		var n2: Vector2 = Vector2(y1 - y0, -(x1 - x0)).normalized() * -1.0   # dışa bakan (kesit soldan sağa)
		var ex3: Vector3 = Vector3(Vector2(fa[2]).x, 0.0, Vector2(fa[2]).y)
		var n3: Vector3 = (ex3 * n2.x + Vector3.UP * n2.y).normalized()
		var shade: float = 1.0 if absf(n2.y) > 0.9 else 0.86
		_quad(st, _wp(fa, x0, y0, o), _wp(fa, x1, y1, o), _wp(fb, x1, y1, o), _wp(fb, x0, y0, o), n3,
			Color(col.r * shade, col.g * shade, col.b * shade))


func _strip(st: SurfaceTool, fa: Array, fb: Array, x0: float, x1: float, y: float, o: Vector3, col: Color) -> void:
	_quad(st, _wp(fa, x0, y, o), _wp(fa, x1, y, o), _wp(fb, x1, y, o), _wp(fb, x0, y, o), Vector3.UP, col)


func _build_corridor(caps: Array) -> void:
	var p: Dictionary = main.traffic.paths[_pi]
	var ln: float = float(p["len"])
	var n: int = int(ln / (STEP * 8.0))
	var frames: Array = []
	for i in n + 1:
		frames.append(_frame(ln * float(i) / float(n)))
	var concrete: Color = Color(0.78, 0.77, 0.73)
	var lane_col: Color = Color(0.36, 0.2, 0.18)       # kırmızı metrobüs asfaltı
	var white: Color = Color(0.92, 0.91, 0.86)
	var fence: Color = Color(0.36, 0.45, 0.4)
	var steel: Color = Color(0.55, 0.57, 0.6)
	var amber: Color = Color(0.95, 0.68, 0.12)
	var i0: int = 0
	while i0 < n:
		var i1: int = mini(i0 + CHUNK_N, n)
		var fo: Array = frames[i0]
		var o: Vector3 = _wp(fo, 0.0, 0.0, Vector3.ZERO)
		var st: SurfaceTool = _new_st()
		var sd: SurfaceTool = _new_st()
		var sl: SurfaceTool = _new_st()
		var has_l: bool = false
		for i in range(i0, i1):
			var fa: Array = frames[i]
			var fb: Array = frames[i + 1]
			var s_a: float = ln * float(i) / float(n)
			var s_m: float = s_a + STEP * 4.0
			var e: float = minf(s_m, ln - s_m) / 8.0
			var dst: float = _st_dist_m(s_m)
			# metrobüs yolu zemini (bariyerler arası) + kenar çizgileri
			_strip(st, fa, fb, -BAR_X + 0.3, BAR_X - 0.3, 0.06, o, lane_col)
			for g in [-1.0, 1.0]:
				var gx: float = float(g)
				_strip(sd, fa, fb, gx * (BAR_X - 0.55) - 0.08, gx * (BAR_X - 0.55) + 0.08, 0.08, o, white)
				_strip(sd, fa, fb, gx * EDGE_X - 0.08, gx * EDGE_X + 0.08, 0.08, o, white)
				_strip(sd, fa, fb, gx * (BAR_X + 0.6) - 0.08, gx * (BAR_X + 0.6) + 0.08, 0.08, o, Color(0.95, 0.8, 0.2))
				if i % 4 < 2:
					_strip(sd, fa, fb, gx * CAR_LINE - 0.08, gx * CAR_LINE + 0.08, 0.08, o, white)   # kesik şerit çizgisi
			if e > 5.0:
				# yan bariyerler + çit
				for g2 in [-1.0, 1.0]:
					var bx: float = float(g2) * BAR_X
					_profile(st, fa, fb, bx, 1.0, o, concrete)
					_cap(caps, fa, fb, bx, 0.35)
					_beam(sd, _wp(fa, bx, 0.82, o), _wp(fa, bx, 2.0, o), 0.06, fence)
					_beam(sd, _wp(fa, bx, 1.95, o), _wp(fb, bx, 1.95, o), 0.05, fence)
					_beam(sd, _wp(fa, bx, 1.35, o), _wp(fb, bx, 1.35, o), 0.04, fence)
					if i % 3 == 0:
						_beam(sd, _wp(fa, bx - float(g2) * 0.12, 0.6, o), _wp(fa, bx - float(g2) * 0.12, 0.7, o), 0.1, amber)   # reflektör
			if dst > PLAT_L + 3.0 and e > END_M + 2.0:
				# orta bariyer (istasyonlar arası) + iki kollu aydınlatma direği
				_profile(st, fa, fb, 0.0, 0.8, o, concrete)
				_cap(caps, fa, fb, 0.0, 0.3)
				if i % 12 == 6:
					var base: Vector3 = _wp(fa, 0.0, 0.8, o)
					var top: Vector3 = base + Vector3.UP * 10.2
					_beam(st, base, top, 0.24, steel)
					for g3 in [-1.0, 1.0]:
						var arm: Vector3 = _wp(fa, float(g3) * 3.0, 0.0, o)
						arm.y = top.y + 0.5
						_beam(st, top, arm, 0.1, steel)
						var hd: Vector3 = _wp(fa, float(g3) * 3.2, 0.0, o)
						hd.y = top.y + 0.42
						_beam(sl, hd - (arm - top).normalized() * 0.35, hd + (arm - top).normalized() * 0.35, 0.22, Color.WHITE)
						has_l = true
		_mk(st, _mat, o, Basis.IDENTITY, 520.0, false)
		_mk(sd, _mat, o, Basis.IDENTITY, 170.0, false)
		if has_l:
			_mk(sl, _lamp_mat, o, Basis.IDENTITY, 520.0, false)
		else:
			sl.clear()
		i0 = i1
	# uçlarda "METROBÜS YOLU" levhası
	for en in [0.0, 1.0]:
		var fr: Array = _frame(ln * float(en))
		var inw: float = 1.0 if en < 0.5 else -1.0
		var q: Vector2 = Vector2(fr[0]) + Vector2(fr[1]) * inw * 9.0 * 8.0
		var lab: Label3D = Label3D.new()
		lab.text = "METROBÜS YOLU\nAraç ve yaya giremez"
		lab.font = FONT
		lab.font_size = 44
		lab.pixel_size = 0.008
		lab.modulate = Color(1, 1, 1)
		lab.outline_size = 8
		lab.outline_modulate = Color(0.1, 0.25, 0.6)
		lab.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		lab.visibility_range_end = 90.0
		lab.position = Vector3(q.x / 8.0, TR.at(q.x / 8.0, q.y / 8.0) + 3.2, q.y / 8.0)
		_root.add_child(lab)


func _label(parent: Node3D, text: String, pos: Vector3, yaw: float, size: int, col: Color, range_m: float) -> void:
	var lab: Label3D = Label3D.new()
	lab.text = text
	lab.font = FONT
	lab.font_size = size
	lab.pixel_size = 0.007
	lab.modulate = col
	lab.outline_size = 0
	lab.double_sided = false
	lab.visibility_range_end = range_m
	lab.position = pos
	lab.rotation.y = yaw
	parent.add_child(lab)


# Basamaklı merdiven (yerel z0'dan z1'e iner, x ekseni ortası xc): üst y_top, alt y_bot.
func _stairs(st: SurfaceTool, xc: float, hw: float, z_top: float, z_bot: float, y_top: float, y_bot: float, col: Color, rail: Color) -> void:
	var nstep: int = 22
	var dz: float = (z_bot - z_top) / float(nstep)
	for k in nstep:
		var yk: float = y_top - (y_top - y_bot) * float(k) / float(nstep)
		var zc: float = z_top + dz * (float(k) + 0.5)
		var hgt: float = maxf(yk - y_bot, 0.05)
		_box(st, Vector3(xc, y_bot + hgt * 0.5, zc), Vector3(hw * 2.0, hgt, absf(dz) + 0.01), col)
	for g in [-1.0, 1.0]:
		var gx: float = xc + float(g) * (hw - 0.05)
		_beam(st, Vector3(gx, y_top + 1.0, z_top), Vector3(gx, y_bot + 1.0, z_bot), 0.06, rail)
		for k2 in 5:
			var t: float = float(k2) / 4.0
			var yy: float = lerpf(y_top, y_bot, t)
			var zz: float = lerpf(z_top, z_bot, t)
			_beam(st, Vector3(gx, yy, zz), Vector3(gx, yy + 1.0, zz), 0.05, rail)


func _build_station(si: int, caps: Array) -> void:
	var e: Dictionary = _st[si]
	var c2: Vector2 = e["c"]
	var f2: Vector2 = e["f"]
	var z3: Vector3 = Vector3(f2.x, 0.0, f2.y).normalized()
	var x3: Vector3 = Vector3.UP.cross(z3).normalized()        # = (f.y, 0, -f.x) = ex
	var c3: Vector3 = Vector3(c2.x / 8.0, TR.at(c2.x / 8.0, c2.y / 8.0), c2.y / 8.0)
	var slope: float = atan2(TR.at(c3.x + z3.x * 15.0, c3.z + z3.z * 15.0) - TR.at(c3.x - z3.x * 15.0, c3.z - z3.z * 15.0), 30.0)
	var basis: Basis = Basis(x3, Vector3.UP, z3).rotated(x3, -slope)
	var node: Node3D = Node3D.new()
	node.transform = Transform3D(basis, c3)
	_root.add_child(node)
	var concrete: Color = Color(0.74, 0.73, 0.7)
	var deck_c: Color = Color(0.66, 0.66, 0.64)
	var yellow: Color = Color(0.95, 0.78, 0.15)
	var steel: Color = Color(0.58, 0.6, 0.63)
	var roof: Color = Color(0.3, 0.34, 0.4)
	var red: Color = Color(0.78, 0.12, 0.14)
	var glass: Color = Color(0.55, 0.68, 0.74)
	var wood: Color = Color(0.55, 0.38, 0.22)
	var navy: Color = Color(0.1, 0.18, 0.38)
	var st: SurfaceTool = _new_st()       # ana kütle (uzaktan görünür, gölge)
	var sd: SurfaceTool = _new_st()       # ayrıntı
	var sl: SurfaceTool = _new_st()       # ışık
	# ada peron
	_box(st, Vector3(0, PLAT_H * 0.5, 0), Vector3(PLAT_W * 2.0, PLAT_H, PLAT_L * 2.0), concrete)
	for g in [-1.0, 1.0]:
		var gx: float = float(g)
		_box(sd, Vector3(gx * (PLAT_W - 0.4), PLAT_H + 0.006, 0), Vector3(0.3, 0.012, PLAT_L * 2.0 - 0.4), yellow)
		_box(sd, Vector3(gx * (PLAT_W - 0.04), PLAT_H + 0.006, 0), Vector3(0.08, 0.014, PLAT_L * 2.0), Color(0.95, 0.95, 0.92))
		for zc in [-19.0, -11.0, -3.0, 5.0, 13.0, 19.5]:
			_box(st, Vector3(gx * 1.75, (PLAT_H + 3.72) * 0.5, float(zc)), Vector3(0.16, 3.72 - PLAT_H, 0.16), steel)   # saçak direği
		_box(st, Vector3(gx * 3.38, 3.62, 0), Vector3(0.06, 0.42, 40.0), red)                                     # saçak alnı
		_box(sl, Vector3(gx * 1.05, 3.66, 0), Vector3(0.12, 0.05, 34.0), Color.WHITE)                              # ışık bandı
		for zb in [-16.0, -7.5]:
			_box(sd, Vector3(gx * 0.85, PLAT_H + 0.45, float(zb)), Vector3(0.45, 0.06, 2.2), wood)                 # bank
			_box(sd, Vector3(gx * 0.85, PLAT_H + 0.22, float(zb) - 0.9), Vector3(0.4, 0.44, 0.08), steel)
			_box(sd, Vector3(gx * 0.85, PLAT_H + 0.22, float(zb) + 0.9), Vector3(0.4, 0.44, 0.08), steel)
		_label(node, "M  " + String(e["n"]).to_upper(), Vector3(gx * 3.42, 3.62, 8.0), gx * PI / 2.0, 46, Color(1, 1, 1), 140.0)
		_label(node, "M  " + String(e["n"]).to_upper(), Vector3(gx * 3.42, 3.62, -12.0), gx * PI / 2.0, 46, Color(1, 1, 1), 140.0)
	for zg in [-1.0, 1.0]:
		_box(sd, Vector3(0, PLAT_H + 0.55, float(zg) * (PLAT_L - 0.05)), Vector3(PLAT_W * 2.0, 0.06, 0.06), steel)   # uç korkuluğu
		for xk in [-2.3, -1.15, 0.0, 1.15, 2.3]:
			_box(sd, Vector3(float(xk), PLAT_H + 0.28, float(zg) * (PLAT_L - 0.05)), Vector3(0.05, 0.56, 0.05), steel)
	_box(st, Vector3(0, 3.8, 0), Vector3(6.8, 0.16, 40.0), roof)                                               # saçak
	_box(sd, Vector3(0, 3.89, 0), Vector3(1.4, 0.03, 36.0), glass)                                               # ışıklık
	_box(sd, Vector3(1.2, PLAT_H + 0.85, -20.0), Vector3(0.7, 1.7, 0.5), navy)                                  # kart dolum
	_box(sd, Vector3(1.2, PLAT_H + 1.15, -19.74), Vector3(0.45, 0.4, 0.02), Color(0.3, 0.75, 0.9))
	_box(sd, Vector3(-1.2, PLAT_H + 1.2, -20.4), Vector3(0.9, 1.4, 0.08), navy)                                 # hat şeması panosu
	# üst geçit: döşeme, korkuluk, çatı, ayaklar (bariyer üstünde ve peronda)
	var half: float = STAIR_X + STAIR_HW
	_box(st, Vector3(0, DECK_Y, 0), Vector3(half * 2.0, 0.45, 3.0), deck_c)
	for zg2 in [-1.0, 1.0]:
		var zz: float = float(zg2) * 1.47
		_box(st, Vector3(0, DECK_Y - 0.05, zz), Vector3(half * 2.0, 0.6, 0.08), Color(0.9, 0.9, 0.88))           # alın
		_box(sd, Vector3(0, DECK_Y + 0.82, zz), Vector3(half * 2.0, 1.15, 0.04), glass)                         # cam korkuluk
		_box(sd, Vector3(0, DECK_Y + 1.42, zz), Vector3(half * 2.0, 0.06, 0.08), steel)
		var xp: float = -half + 0.3
		while xp <= half:
			_box(st, Vector3(xp, DECK_Y + 1.6, zz), Vector3(0.12, 2.8, 0.12), steel)                             # çatı dikmesi
			xp += 4.0
	_box(st, Vector3(0, DECK_Y + 3.05, 0), Vector3(half * 2.0 + 0.4, 0.12, 3.6), roof)
	_box(sl, Vector3(0, DECK_Y + 2.95, 0), Vector3(half * 2.0 - 1.0, 0.05, 0.12), Color.WHITE)
	_box(st, Vector3(0, (PLAT_H + DECK_Y) * 0.5, -0.6), Vector3(0.7, DECK_Y - PLAT_H, 0.7), concrete)          # orta ayak
	for g4 in [-1.0, 1.0]:
		_box(st, Vector3(float(g4) * BAR_X, (0.8 + DECK_Y) * 0.5, 0), Vector3(0.5, DECK_Y - 0.8, 0.9), concrete)   # bariyer üstü ayak
	# üst geçit tabelaları: istasyon adı ortada, reklamlar iki yanda (iki yüz)
	for zg3 in [-1.0, 1.0]:
		var zf: float = float(zg3) * 1.53
		var yaw: float = 0.0 if zg3 > 0.0 else PI
		_box(sd, Vector3(0, DECK_Y - 0.05, zf - float(zg3) * 0.02), Vector3(7.5, 0.55, 0.03), navy)
		_label(node, "34 METROBÜS · " + String(e["n"]).to_upper(), Vector3(0, DECK_Y - 0.05, zf + float(zg3) * 0.01), yaw, 40, Color(1, 1, 1), 240.0)
		for g5 in [-1.0, 1.0]:
			var ad: String = String(REKLAM[(si * 2 + int(g5 > 0.0) + int(zg3 > 0.0)) % REKLAM.size()])
			_box(sd, Vector3(float(g5) * 10.5, DECK_Y - 0.05, zf - float(zg3) * 0.02), Vector3(6.4, 0.55, 0.03), Color(0.95, 0.95, 0.93))
			_label(node, ad, Vector3(float(g5) * 10.5, DECK_Y - 0.05, zf + float(zg3) * 0.01), yaw, 30, Color(0.15, 0.15, 0.2), 160.0)
	# turnikeler (döşemede, orta merdivenin başında)
	for tx in [-1.8, -1.2, 1.2, 1.8]:
		_box(sd, Vector3(float(tx), DECK_Y + 0.72, 0.9), Vector3(0.22, 1.0, 0.7), steel)
		_box(sd, Vector3(float(tx), DECK_Y + 1.24, 0.6), Vector3(0.18, 0.06, 0.22), yellow)
	UG.deck_props(self, sd, si)                # v87: döşemede seyyar kablo satıcısı
	# merdivenler: orta (perona), iki yan kule (kaldırıma)
	_stairs(st, 0.0, 0.7, 1.5, 1.5 + STAIR_RUN, DECK_Y + 0.22, PLAT_H, concrete, steel)
	for g6 in [-1.0, 1.0]:
		var sx: float = float(g6) * STAIR_X
		_stairs(st, sx, STAIR_HW, -1.5, -1.5 - STAIR_RUN, DECK_Y + 0.22, 0.0, concrete, steel)
		_box(st, Vector3(sx, DECK_Y + 2.7, -1.5 - STAIR_RUN * 0.5), Vector3(STAIR_HW * 2.0 + 0.3, 0.1, STAIR_RUN + 0.6), roof)   # merdiven saçağı (v87: baş payı, üstünde yürünüyor)
		for zk in [-2.0, -1.5 - STAIR_RUN]:
			_box(st, Vector3(sx + float(g6) * (STAIR_HW + 0.1), (DECK_Y + 2.7) * 0.5, float(zk)), Vector3(0.12, DECK_Y + 2.7, 0.12), steel)
		_label(node, "M", Vector3(sx + float(g6) * 0.2, DECK_Y + 3.3, -1.5 - STAIR_RUN - 0.4), PI, 96, Color(0.85, 0.12, 0.14), 200.0)
	var range_main: float = 650.0
	var mi: MeshInstance3D = _mk(st, _mat, Vector3.ZERO, Basis.IDENTITY, range_main, true)
	mi.get_parent().remove_child(mi)
	node.add_child(mi)
	var md: MeshInstance3D = _mk(sd, _mat, Vector3.ZERO, Basis.IDENTITY, 170.0, false)
	md.get_parent().remove_child(md)
	node.add_child(md)
	var ml: MeshInstance3D = _mk(sl, _lamp_mat, Vector3.ZERO, Basis.IDENTITY, 400.0, false)
	ml.get_parent().remove_child(ml)
	node.add_child(ml)
	# çarpışma: peron kenarları, uçlar, orta merdiven ve ayak (oyuncu peronda kalır; inmek üst geçitten)
	var ca: Array = []
	for g7 in [-1.0, 1.0]:
		var xe: float = float(g7) * (PLAT_W + 0.05)
		ca.append([_world(si, xe, -PLAT_L), _world(si, xe, PLAT_L)])
		ca.append([_world(si, -PLAT_W, float(g7) * (PLAT_L + 0.05)), _world(si, PLAT_W, float(g7) * (PLAT_L + 0.05))])
	ca.append([_world(si, 0.0, 1.2), _world(si, 0.0, 1.5 + STAIR_RUN)])
	for ci in ca.size():
		var sg: Array = ca[ci]
		var a: Vector2 = sg[0]
		var b: Vector2 = sg[1]
		var rad: float = (0.75 if ci == ca.size() - 1 else 0.25) * 8.0
		var nseg: int = maxi(1, int(a.distance_to(b) / 48.0))
		for k in nseg:
			caps.append([a.lerp(b, float(k) / float(nseg)), a.lerp(b, float(k + 1) / float(nseg)), rad])
	caps.append([_world(si, 0.0, -0.9), _world(si, 0.0, -0.3), 0.45 * 8.0])

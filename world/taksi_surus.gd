extends Node
# v108 Ö2c: Taksi gerçekten gider. Pazarlık bitince taksi (BiTaksim ya da sokakta durdurulan sarı taksi) yol ağı
# üzerinden hedefe sürer; oyuncu arka koltukta (iç mekân: world3d/taksi_ici3d.gd, V ile kamera).
#  * Rota: world/taksi_arama.gd (ağırlıklı A*, kare başına ~5 ms). Ararken şoför "navigasyona adres yazar".
#    Yol bulunamazsa (karşı yaka) eski kararan yolculuk ekranı açılır.
#  * Hız: caddede ~50 km/s, sokakta ~25, virajdan önce yavaşlar; öndeki trafiğe yaklaşınca fren yapar,
#    5 sn sıkışırsa sollar. Trafik de taksiyi (oyuncu içinde) görüp durur ve korna çalar.
#  * v109 Ö2d: kırmızıda durur (world/traffic_lights.gd must_stop); sarıda hızlıysa "sarıda geçeriz abi".
#  * Taksimetre gerçek mesafeyle sayar (açılış + km), trafikte beklerken de tıkır tıkır işler; pazarlıkta
#    anlaşılan fiyat sabittir. Para yetmezse şoför kenara çeker.
#  * E: şoföre seslen — "Bas abi" (×3 hız), "Yavaş git", radyo, klima, "Burada ineyim", "Uyuyakal" (eski ekran).
# Bağlantı: world/taksi.gd _go → start(); taksi._process state 5 → tick(); main V → world3d.taksi_ici.
# KAPATMA: ENABLED = false → v107'deki kararan yolculuk ekranı (ışınlanma).

const ENABLED: bool = true
const Arama = preload("res://world/taksi_arama.gd")
const TRota = preload("res://world/taksi_rota.gd")
const TR = preload("res://world3d/terrain3d.gd")
const PX: float = 8.0
const STREET: int = 1
const V_ROAD: float = 14.0                  # m/sn
const V_STREET: float = 7.0
const V_CORNER: float = 4.5
const ACC: float = 2.4
const DEC: float = 5.0
const FAST_K: float = 3.0
const WAIT_TL: float = 0.35                 # trafikte bekleme ücreti (₺/sn)
const SEARCH_US: int = 5000
const SOFOR: Array = [
	"Şoför: \"Bu saatte köprü kilit abi, ben sana sahilden çekeyim.\" Sahil de kilitti.",
	"Şoför: \"Ben 30 yıllık şoförüm, navigasyon bana yol mu öğretecek?\" Navigasyon sustu.",
	"Şoför radyoyu açtı; spor programında üç kişi aynı anda bağırıyor. Şoför dördüncü oldu.",
	"Şoför dikiz aynasından: \"Zabıta mısın? Benim kayınço da zabıta. Tanırsın belki, Remzi.\"",
	"Şoför: \"Bozuk var mı abi? Yok mu? Ben de yok.\" Bir süre ikiniz de yola baktınız.",
	"Şoför trafikte camdan eğildi: \"Kardeşim ne oluyor orada?\" Kimse bilmiyordu.",
	"Şoför: \"Ben aslında mühendisim.\" Sonraki beş dakika hayat hikâyesi.",
	"Şoför: \"Bu yollar eskiden tarlaydı abi. Babam burada karpuz satardı.\"",
	"Şoför dikiz aynasındaki tespihi düzeltti: \"Hacdan getirdiler, nazar değmesin diye.\"",
	"Şoför: \"Dün bir turist bindi, Taksim dedi, ben de Taksim'e götürdüm. Neden şaşırdı anlamadım.\"",
	"Şoför atkısını gösterdi: \"Bu sene şampiyonuz abi. Geçen sene de öyle demiştim, olsun.\"",
	"Şoför: \"Bu dönemeçte radar var.\" Yavaşladı. Radar yoktu. \"Bugün yok demek.\"",
	"Şoför ön camdaki çam ağacı kokusunu salladı. Koku: yeni araba + mazot.",
]
const KORNA: Array = ["Arkadan korna: \"DIIIT!\" Şoför aynadan el salladı: \"Bekle kardeşim!\"",
	"Şoför kornaya bastı, öndeki de bastı, arkadaki de. İstanbul korosu.",
	"Şoför: \"Bu da mı şoför!\" Direksiyonu kırdı, soldan geçti."]
const SARI: Array = ["Şoför: \"Sarıda geçeriz abi, sarı yeşilin akrabası.\"",
	"Işık sarıya döndü. Şoför yavaşlamak yerine hızlandı: \"Turuncuydu abi, turuncu.\"",
	"Şoför sarıda geçti, arkadan biri de geçti, onun arkasından biri daha. Kavşak bir an bayram yeri."]
const KIRMIZI: Array = ["Kırmızı. Şoför direksiyona vurup ritim tuttu. Radyodaki şarkıyla uymadı.",
	"Kırmızıda bekliyorsunuz. Camdan mendil satan bir çocuk göz kırptı.",
	"Kırmızı ışık. Şoför: \"Bu ışık 3 dakika abi, belediye ayarlamış.\" 20 saniye sürdü.",
	"Kırmızı. Taksimetre beklemede tıkır tıkır işliyor; senin sabrın da."]
const DONUS: String = "Şoför ortada U dönüşü yaptı. Arkadan üç korna, bir el hareketi."

var taksi                                   # world/taksi.gd
var on: bool = false
var searching: bool = false
var fast: bool = false
var route: PackedVector2Array = PackedVector2Array()
var rlen: float = 0.0                       # m
var s: float = 0.0                          # m
var v: float = 0.0                          # m/sn
var pos: Vector2 = Vector2.ZERO
var dir: Vector2 = Vector2.UP
var meter: float = 0.0                      # ₺
var fixed: int = -1                         # pazarlıkta anlaşılan fiyat (-1: taksimetre)
var mult: float = 1.0
var team: int = 0                           # taksi_ici3d atkısı (her yolculukta yeni)
var radio_i: int = 0
var talk: String = ""                       # taksi_ici3d şoför başını çevirir
var talk_t: float = 0.0
var _arama = null
var _mins: int = 0
var _pre: String = ""
var _price: int = 0
var _start: Vector2 = Vector2.ZERO
var _sdir: Vector2 = Vector2.UP
var _lat0: Vector2 = Vector2.ZERO
var _yaw: float = 0.0
var _skip_m: float = 0.0
var _talk_cd: float = 0.0
var _blk_t: float = 0.0
var _ovt_t: float = 0.0
var _search_t: float = 0.0
var _yellow_t: float = 0.0                  # v109: sarıda geçti, kısa süre ışığa bakmaz
var _red_said: bool = false
var _used: Array = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _main():
	return taksi.main


# taksi._go: pazarlık bitti. price: tahmini/anlaşılan, fx: sabit fiyat (-1 taksimetre), mk: taksimetre katsayısı.
# false → çağıran eski yolculuk ekranını açar.
func start(price: int, mins: int, pre: String, fx: int, mk: float) -> bool:
	if not ENABLED or taksi == null or taksi.main == null or taksi._node == null:
		return false
	var m = _main()
	# kalkış: sokakta durdurulan taksinin yeri ya da BiTaksim'in durduğu nokta
	var el = taksi.el
	if el != null and int(el.state) == 2 and not (el._v as Dictionary).is_empty():
		var pose: Array = m.traffic.pose_of(el._v)
		_start = pose[0]
		_sdir = pose[1]
		_send_far(el)                           # v110: trafikteki taksi kendi hattında uzağa geçer (yerini BiTaksim gövdesi alır)
	else:
		_start = taksi._b
		_sdir = taksi._d
	_arama = Arama.new(_start, taksi.dest)
	if int(_arama.status) < 0:
		_arama = null
		return false
	_price = price
	_mins = mins
	_pre = pre
	fixed = fx
	mult = mk
	searching = true
	_search_t = 0.0
	taksi.state = 5
	taksi.riding = true
	pos = _start
	dir = _sdir
	_yaw = m.w3d.yaw_of(_sdir)
	_place()
	taksi._node.visible = true
	if m.on_scooter:
		m._toggle_scooter()
	_rng.randomize()
	team = _rng.randi() % 4
	radio_i = _rng.randi() % 6
	m._on_toast(pre + "Arka koltuğa geçtin. Şoför navigasyona adresi harf harf yazıyor: \"%s...\"" % taksi.dest_name)
	return true


# v110 Ö2e: sokakta durdurulan trafik taksisi, hattı üzerinde oyuncudan ≥250 m uzak bir noktaya alınıp serbest
# bırakılır (silinmez: araç türü dizideki sıraya göre seçiliyor). Uygun nokta yoksa eskisi gibi kalkışta gizli bekler.
func _send_far(el) -> void:
	var m = _main()
	var vv: Dictionary = el._v
	var pth: Dictionary = m.traffic.paths[int(vv["path"])]
	var ln: float = float(pth.get("len", 0.0))
	if ln <= 0.0:
		return
	var s0: float = float(vv["s"])
	var best_s: float = s0
	var best_d: float = 0.0
	for f in [0.25, 0.5, 0.75]:
		vv["s"] = fmod(s0 + ln * float(f), ln)
		var dd: float = Vector2(m.traffic.position_of(vv)).distance_to(_start)
		if dd > best_d:
			best_d = dd
			best_s = float(vv["s"])
	if best_d < 2000.0:
		vv["s"] = s0
		return
	vv["s"] = best_s
	el._release("")


func _begin_drive() -> void:
	var m = _main()
	searching = false
	route = _arama.result()
	_arama = null
	rlen = TRota.length(route) / PX
	if route.size() < 2 or rlen < 30.0:
		_fallback()
		return
	on = true
	s = 0.0
	v = 0.0
	meter = float(taksi.OPEN)
	fast = false
	_skip_m = 0.0
	_blk_t = 0.0
	_ovt_t = 0.0
	_talk_cd = _rng.randf_range(6.0, 10.0)
	_lat0 = _start - route[0]
	var d0: Vector2 = (route[1] - route[0]).normalized()
	_used.clear()
	if d0.dot(_sdir) < -0.3:
		_say(DONUS)
	else:
		m._on_toast("Taksimetre açıldı: %d ₺. %s — %.1f km. (E: şoföre seslen · V: kamera)" % [taksi.OPEN, taksi.dest_name, rlen / 1000.0])


# Yol yok (karşı yaka): eski kararan yolculuk ekranı.
func _fallback() -> void:
	searching = false
	on = false
	_arama = null
	taksi.riding = false
	taksi.state = 3
	var price: int = fixed if fixed >= 0 else int(round(float(_price) * mult))
	taksi._ride_screen(price, _mins, _pre + "Şoför: \"Navigasyon köprüyü bulamadı, ben bilirim.\" ")


func tick(delta: float) -> void:
	if searching:
		_search_t += delta
		if _arama == null or int(_arama.step(SEARCH_US)) != 0:
			if _arama != null and int(_arama.status) == 1:
				_begin_drive()
			else:
				_fallback()
		_follow()
		return
	if not on:
		return
	var rem: float = rlen - s
	# hedef hız: yol türü, ileriki viraj, varış freni
	var cur_t: int = Game.tile_type(pos)
	var vt: float = V_STREET if cur_t == STREET else V_ROAD
	var a0: Vector2 = TRota.sample(route, s * PX)[1]
	var a1: Vector2 = TRota.sample(route, minf(rlen, s + 16.0) * PX)[1]
	var turn: float = acos(clampf(a0.dot(a1), -1.0, 1.0))
	vt = lerpf(vt, V_CORNER, clampf(turn / (PI * 0.5), 0.0, 1.0))
	vt = minf(vt, sqrt(2.0 * DEC * 0.7 * maxf(rem, 0.0)) + 0.4)
	# öndeki trafik
	_ovt_t = maxf(0.0, _ovt_t - delta)
	var kk: float = FAST_K if fast else 1.0
	var gap: float = _gap_ahead()
	if gap < 1e8:
		vt = minf(vt, maxf(0.0, (gap - 6.0) * 1.1 / kk))
	# v109: trafik ışığı
	_yellow_t = maxf(0.0, _yellow_t - delta)
	var lt = taksi.main.traffic.lights
	var by_light: bool = false
	if lt != null and _yellow_t <= 0.0:
		var sd: float = _light_stop(lt, kk)
		if sd >= 0.0:
			var ax: int = 1 if absf(dir.x) > absf(dir.y) else 0
			if int(lt.state(ax)) == 1 and v > 8.0 and sd > 2.0 and sd < v * kk * 1.6:
				_yellow_t = 3.0                # hızlıyken sarı: geçer
				if _rng.randf() < 0.5:
					_say(String(SARI[_rng.randi() % SARI.size()]))
			else:
				vt = minf(vt, sqrt(2.0 * DEC * 0.8 * sd / kk))
				by_light = sd < 3.0
				if sd < 1.0 and v < 0.5 and not _red_said and _rng.randf() < 0.35:
					_red_said = true
					_say(String(KIRMIZI[_rng.randi() % KIRMIZI.size()]))
		elif v > 3.0:
			_red_said = false
	if vt < 0.6 and rem > 3.0:
		meter += WAIT_TL * delta if fixed < 0 else 0.0
		if not by_light:
			_blk_t += delta                    # ışıkta beklemek sıkışmak sayılmaz (sollama yok)
		if _blk_t > 5.0:
			_blk_t = 0.0
			_ovt_t = 3.0
			if _rng.randf() < 0.6:
				_say(String(KORNA[_rng.randi() % KORNA.size()]))
	else:
		_blk_t = 0.0
	if v < vt:
		v = minf(vt, v + ACC * delta * (1.6 if fast else 1.0))
	else:
		v = maxf(vt, v - DEC * delta)
	var k: float = kk
	var ds: float = minf(v * delta * k, maxf(rem, 0.0))
	s += ds
	if fast:
		_skip_m += ds * (1.0 - 1.0 / k)
	if fixed < 0:
		meter += ds / 1000.0 * float(taksi.PER_KM) * mult
	_follow()
	# sohbet
	talk_t = maxf(0.0, talk_t - delta)
	_talk_cd -= delta
	if _talk_cd <= 0.0:
		_talk_cd = _rng.randf_range(24.0, 38.0)
		_say(_line())
	# para yetmiyor
	if fixed < 0 and int(meter) > Game.money:
		_finish(2)
		return
	if rlen - s <= 0.05:
		_finish(0)


# Konum/yön: rota üstünde; kalkıştaki yan kayma 12 m'de söner.
func _follow() -> void:
	if on:
		var sm: Array = TRota.sample(route, s * PX)
		var lat: Vector2 = _lat0 * clampf(1.0 - s / 12.0, 0.0, 1.0)
		pos = Vector2(sm[0]) + lat
		var nd: Vector2 = sm[1]
		if nd.length() > 0.5:
			dir = nd                           # sıfır boylu parçada yön korunur
	var m = _main()
	m.player.position = pos
	m.heading = dir
	m.last_move = Vector2.ZERO
	_place()


func _place() -> void:
	var m = _main()
	var node: Node3D = taksi._node
	if node == null or m.w3d == null:
		return
	_yaw = lerp_angle(_yaw, float(m.w3d.yaw_of(dir)), 0.12)
	var w: Vector3 = m.w3d.p3(pos, 0.0)
	node.global_transform = Transform3D(TR.tilt(w, _yaw, 2.0), w)


# v109: önümüzdeki durma çizgisine uzaklık (m) — fren mesafesi içinde ışık "dur" diyorsa; yoksa -1.
func _light_stop(lt, kk: float) -> float:
	var reach: float = kk * v * v / (2.0 * DEC * 0.8) + 8.0
	var d: float = 0.0
	while d <= reach:
		if bool(lt.must_stop(pos + dir * d * PX, dir)):
			return d
		d += 2.0
	return -1.0


# Önde aynı yöne giden en yakın aracın uzaklığı (m); yoksa 1e9.
func _gap_ahead() -> float:
	if _ovt_t > 0.0:
		return 1e9
	var m = _main()
	var best: float = 1e9
	var held = null
	if taksi.el != null and int(taksi.el.state) != 0:
		held = taksi.el._v
	var side_n: Vector2 = Vector2(-dir.y, dir.x)
	for vv in m.traffic.vehicles:
		if held != null and is_same(vv, held):
			continue
		var p0: Vector2 = m.traffic.position_of(vv)
		var rel: Vector2 = p0 - pos
		if absf(rel.x) > 120.0 or absf(rel.y) > 120.0:
			continue
		var ah: float = rel.dot(dir)
		if ah <= 0.0 or ah > 100.0 or absf(rel.dot(side_n)) > 14.0:
			continue
		var pose: Array = m.traffic.pose_of(vv)
		if Vector2(pose[1]).dot(dir) < 0.3:
			continue
		best = minf(best, ah / PX)
	return best


func _line() -> String:
	if _used.size() >= SOFOR.size():
		_used.clear()
	var i: int = _rng.randi() % SOFOR.size()
	while _used.has(i):
		i = (i + 1) % SOFOR.size()
	_used.append(i)
	return String(SOFOR[i])


func _say(t: String) -> void:
	talk = t
	talk_t = 3.0
	_main()._on_toast(t)


# kind: 0 vardı, 1 "burada ineyim", 2 para yetmedi
func _finish(kind: int) -> void:
	var m = _main()
	on = false
	searching = false
	taksi.riding = false
	var price: int = fixed if fixed >= 0 else int(round(meter))
	if kind == 1 and fixed >= 0:
		price = maxi(taksi.OPEN, int(round(float(fixed) * clampf(s / maxf(rlen, 1.0), 0.0, 1.0) + float(taksi.OPEN) * 0.5)))
	var pay: int = mini(price, maxi(Game.money, 0))
	Game.money -= pay
	Game.stat("harcama", pay)
	Game.stat("yolculuk")
	var skip_min: int = int(round(_skip_m / 1000.0 / 22.0 * 60.0))
	if skip_min > 0:
		Game.advance_minutes(skip_min)
	# oyuncu kaldırım tarafına iner (trafiğin şerit/kaldırım yanı: vehicles.pose_of)
	var right: Vector2 = Vector2(dir.y, -dir.x)
	var placed: bool = false
	for r in range(14, 200, 6):
		var q: Vector2 = pos + right * float(r)
		if m._fits(q):
			m.player.position = q
			placed = true
			break
	if not placed:
		for r2 in range(12, 480, 12):
			for a in 12:
				var q2: Vector2 = pos + Vector2.from_angle(float(a) * TAU / 12.0) * float(r2)
				if not placed and m._fits(q2):
					m.player.position = q2
					placed = true
			if placed:
				break
	# taksi uzaklaşır (taksi.gd state 4)
	taksi._b = pos
	taksi._d = dir
	taksi._s = 0.0
	taksi._node.visible = true
	taksi._drive_off()
	match kind:
		0:
			m._on_toast("%s'e vardın. Taksimetre: %d ₺. Şoför: \"Fiş ister misin?\" Fiş yazıcısı da bozuktu." % [taksi.dest_name, pay])
		1:
			m._on_toast("\"Burada ineyim abi.\" Şoför: \"Emin misin? Burası hiçbir yer.\" Ödedin: %d ₺." % pay)
		_:
			m._on_toast("Taksimetre cüzdanını geçti. Şoför kenara çekti: \"Abi kusura bakma, ben de ekmek parası.\" Son %d ₺'yi verdin." % pay)


# main E (yolculukta): şoföre seslen.
func menu() -> void:
	var m = _main()
	if searching:
		m._on_toast("Şoför hâlâ adresi yazıyor. Bir harfi silip yeniden yazdı.")
		return
	if not on:
		return
	var opts: Array = []
	if fast:
		opts.append({"t": "\"Yavaş git abi, manzarayı izliyorum\" (normal hız)", "cb": _set_fast.bind(false)})
	else:
		opts.append({"t": "\"Bas abi, acelem var\" (×3 hız)", "cb": _set_fast.bind(true)})
	opts.append({"t": "\"Radyoyu değiştirebilir miyiz?\"", "cb": _radio})
	opts.append({"t": "\"Klimayı açar mısın?\"", "cb": _klima})
	opts.append({"t": "\"Burada ineyim abi\" (taksimetre ne gösteriyorsa)", "cb": _finish.bind(1)})
	opts.append({"t": "Arkana yaslan, uyuyakal (varışa atla)", "cb": _sleep})
	opts.append({"t": "Bir şey demedim", "cb": _noop})
	var mt: String = "%d ₺" % int(meter) if fixed < 0 else "anlaşılan %d ₺" % fixed
	m.menu.open("BiTaksim → %s · %s · %.1f km kaldı" % [taksi.dest_name, mt, maxf(rlen - s, 0.0) / 1000.0], opts)


func _noop() -> void:
	pass


func _set_fast(f: bool) -> void:
	fast = f
	if f:
		_say("Şoför: \"Tamam abi.\" Gaza bastı, şerit değiştirdi, sonra bir daha değiştirdi. Tespih yatay sallanıyor.")
	else:
		_say("Şoför: \"Haklısın abi, acele işe şeytan karışır.\" Sağ şeride geçti, dörtlüleri boşuna yaktı.")


func _radio() -> void:
	radio_i += 1
	_say("Şoför radyoyu çevirdi. Dört istasyon geçti, beşincide maç vardı, orada kaldı.")


func _klima() -> void:
	_say("Şoför: \"Klima bozuk abi, camı açayım.\" Camı açtı. İçeri egzoz ve simit kokusu doldu.")


# Uyuyakal: kalan yol hızla geçer, kalan dakikalar saate eklenir.
func _sleep() -> void:
	if not on:
		return
	var rest: float = maxf(rlen - s, 0.0)
	if fixed < 0:
		meter += rest / 1000.0 * float(taksi.PER_KM) * mult
	_skip_m += rest
	s = rlen
	_follow()
	_main()._on_toast("Gözlerin kapandı. Uyandığında şoför: \"Abi geldik, horladın, sorun değil.\"")
	_finish(0)


func hud() -> Dictionary:
	if searching:
		return {"prompt": "BiTaksim — navigasyon", "prompt_sub": "Şoför adresi yazıyor... (%d sn)" % int(_search_t)}
	if not on:
		return {}
	var mt: String = "Taksimetre %d ₺" % int(meter) if fixed < 0 else "Anlaşılan %d ₺" % fixed
	var sp: String = " · ×3" if fast else ""
	return {"prompt": "BiTaksim → %s" % taksi.dest_name, "prompt_sub": "%s · %.1f km kaldı · %d km/s%s · E: şoföre seslen · V: kamera" % [mt, maxf(rlen - s, 0.0) / 1000.0, int(v * 3.6 * (FAST_K if fast else 1.0)), sp], "prompt_key": "E"}


# taksi_ici3d: navigasyon ekranı yazısı (bir sonraki dönüş).
func nav_text() -> String:
	if searching:
		return "Adres: %s_" % taksi.dest_name.substr(0, int(_search_t * 4.0) % (taksi.dest_name.length() + 1))
	if not on:
		return ""
	var acc: float = 0.0
	for i in range(route.size() - 1):
		var sl: float = route[i].distance_to(route[i + 1]) / PX
		if acc + sl > s + 2.0 and i + 2 < route.size():
			var d0: Vector2 = (route[i + 1] - route[i]).normalized()
			var d1: Vector2 = (route[i + 2] - route[i + 1]).normalized()
			var cr: float = d0.cross(d1)
			if absf(cr) > 0.35:
				var dist: int = int(round((acc + sl - s) / 10.0)) * 10
				return "%d m sonra %s" % [maxi(dist, 0), "sağa" if cr > 0.0 else "sola"]
		acc += sl
	return "Varış %d m" % int(maxf(rlen - s, 0.0))

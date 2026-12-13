extends Node
# v87 U4c-b: Metrobüs üst geçidinde gerçekten yürüme.
#  - Yan merdiven kulesinin dibine yürüyünce (ya da peronda orta merdivene yönelince) "üst geçit kipi" açılır:
#    yürünebilir alan istasyon yerel koordinatında üç bant — iki yan merdiven, döşeme, perona inen orta merdiven.
#  - Yükseklik merdiven boyunca doğrusal; world3d oyuncuyu `lift()` kadar kaldırır, kamera saçağın altında kalır.
#  - Orta merdivene döşemeden geçerken turnike: kart basılır (metrobus.FARE). Peronddan çıkan zaten içeride.
#  - Döşemede kablo satıcısı (E), ortada durup aşağı bakınca trafik anı, "32 Basamak" başarımı (stat ust_gecit).
#  - Eski E menüsüyle ışınlanma yedek olarak duruyor (metrobus.gd _stair_menu/_plat_menu).
# Kapatmak: ENABLED = false (eski davranış: merdivenler yalnız görüntü, geçiş E menüsüyle).

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const DECK_TOP: float = 5.825               # metrobus.DECK_Y + döşeme yarı kalınlığı
const BAND: float = 0.72                    # yan merdiven yarı genişliği (korkuluk payı)
const MID_HW: float = 0.6                   # orta merdiven yarı genişliği
const DECK_HZ: float = 1.25                 # döşeme yarı derinliği (cam korkuluk 1.47'de)
const SIDE_BOT: float = -11.0               # yan merdiven dibi (z, m) = -1.5 - STAIR_RUN
const MID_BOT: float = 11.0                 # orta merdiven dibi (perona iner)
const SIDE_EXIT: float = -12.45
const MID_EXIT: float = 12.75
const FEET: Array = [Vector2(-3, -3), Vector2(3, -3), Vector2(-3, 3), Vector2(3, 3)]   # main.FEET ile aynı
const VENDOR_X: float = 7.0                 # kablo satıcısının döşemedeki yeri (x, m)
const MANZARA: Array = [
	"Aşağıda iki şerit araba, bir şerit metrobüs. Hangisi hızlı, belli: ikisi de değil.",
	"Üst geçitten bakınca trafik bir kolye gibi: kırmızı boncuklar bir yönde, beyazlar öbür yönde.",
	"Rüzgâr ceketini havalandırdı. Zabıta olmasan reklam panosu sanırlardı.",
	"Bir metrobüs altından geçti, geçit hafifçe titredi. Mühendislik bu, merak etme. Herhalde.",
	"Karşıdaki plazanın camında güneş batıyor; aşağıda kimse görmüyor, herkes telefonda.",
	"Bir teyze yanında durdu, \"Evladım bu merdivenleri kim yaptıysa çıksın bir\" dedi, devam etti.",
]
const SATICI: Array = [
	"\"Abi orijinal kablo, kutusu yok ama kendisi orijinal.\"",
	"\"Şarj aleti 3 metre, yataktan kalkmadan şarj edersin abi.\"",
	"\"Zabıta abi, ben de geçiyordum aslında, tesadüf.\"",
	"\"Telefon kılıfı alır mısın? Düştüğünde telefon kırılır ama kılıf sağlam kalır.\"",
]

var main = null
var on: bool = false                        # oyuncu üst geçit kipinde mi
var si: int = -1                            # hangi istasyon
var paid: bool = false                      # turnikeden geçti / perondan geldi
var _deck_counted: bool = false
var _still_t: float = 0.0
var _manzara_cd: float = 0.0
var _scooter_warned: bool = false
var _lift: float = 0.0
var _toast_cd: float = 0.0
var _roof_y: float = 0.0


func setup(m) -> void:
	main = m


func _mb():
	return main.metrobus


# Yerel (x, z) noktasındaki yürüme yüksekliği (istasyon düzleminde, m).
func height_local(x: float, z: float) -> float:
	if absf(x) < MID_HW + 0.15 and z > 1.5:
		return lerpf(DECK_TOP, 0.35, clampf((z - 1.5) / (MID_BOT - 1.5), 0.0, 1.0))
	if z < -1.5:
		return lerpf(DECK_TOP, 0.0, clampf((-1.5 - z) / (-1.5 - SIDE_BOT), 0.0, 1.0))
	return DECK_TOP


func _side_band(x: float) -> bool:
	return absf(absf(x) - 15.3) < BAND


func walkable_local(x: float, z: float) -> bool:
	if absf(z) <= DECK_HZ and absf(x) < 15.9:
		return true                                         # döşeme
	if _side_band(x) and z <= -1.2 and z >= SIDE_EXIT - 0.3:
		return true                                         # yan merdiven
	if absf(x) < MID_HW and z >= 1.2 and z <= MID_EXIT + 0.3:
		return true                                         # orta merdiven
	return false


# main._fits yerine (kip açıkken): yalnız bantlar yürünür, aşağıdaki engeller yok sayılır.
func fits(p: Vector2) -> bool:
	if si < 0:
		return false
	var l: Vector2 = _mb()._local(si, p)
	if not walkable_local(l.x, l.y):
		if l.y < SIDE_BOT - 0.3:
			return _ground_fits(p)                          # merdiven önü: kaldırıma yana çıkılabilir
		if l.y > MID_BOT + 0.3:
			return absf(l.x) < 2.3 and absf(l.y) < 21.8      # merdiven dibi: perona çıkılabilir
		return false
	if not paid and absf(l.x) < MID_HW and l.y > 1.35:
		var fare: int = int(_mb().FARE)
		if Game.money < fare:
			if _toast_cd <= 0.0:
				_toast_cd = 4.0
				main._on_toast("Turnike kırmızı yandı: bakiye yetersiz. Arkadaki amca \"Hadi evladım\" dedi.")
			return false
		Game.money -= fare
		Game.stat("harcama", fare)
		paid = true
		Sfx.play("tik", -8.0)
		main._on_toast("Kartı bastın (%d ₺). Turnike dönüp geçti; perona merdivenle in." % fare)
	return true


# main._fits'in kip dışı hâli (kaldırım/karo + ince engel).
func _ground_fits(p: Vector2) -> bool:
	for o in FEET:
		if not Game.is_land(p + o):
			return false
	return not Game.solid_at(p, 3.0)


func _enter(i: int, from_platform: bool) -> void:
	on = true
	si = i
	paid = from_platform
	_deck_counted = false
	_still_t = 0.0


func _leave() -> void:
	on = false
	si = -1
	paid = false
	_lift = 0.0


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	var mb = _mb()
	_manzara_cd = maxf(0.0, _manzara_cd - delta)
	_toast_cd = maxf(0.0, _toast_cd - delta)
	if bool(main.car.driving) or bool(mb.riding) or bool(main.tram.riding) or bool(main.dolmus.riding) or bool(main.otobus.riding) or bool(main.vapur.riding):
		if on:
			_leave()
		return
	if int(mb._pi) < 0 or mb._st.is_empty():
		if on:
			_leave()
		return
	var p: Vector2 = main.player.position
	if not on:
		var mv: Vector2 = main.last_move
		if mv.length() < 0.01:
			return
		for i in mb._st.size():
			var l: Vector2 = mb._local(i, p)
			var fz: float = mv.normalized().dot(Vector2(mb._st[i]["f"]))      # yerel z yönündeki hareket
			var at_side: bool = _side_band(l.x) and l.y >= -12.3 and l.y <= -10.6 and fz > 0.3     # merdivene doğru (altından geçen değil)
			var at_mid: bool = absf(l.x) < MID_HW + 0.1 and l.y >= 11.0 and l.y <= 12.5 and fz < -0.3
			if not (at_side or at_mid):
				continue
			if main.on_scooter:
				if not _scooter_warned:
					_scooter_warned = true
					main._on_toast("Scooter'la merdiven çıkılmaz. Bırak (F) ya da E menüsünden geç.")
				return
			_enter(i, at_mid)
			break
		if not on:
			if mv.length() >= 0.01:
				_scooter_warned = false
			return
	var lc: Vector2 = mb._local(si, p)
	# çıkış: yan merdivenin dibinden kaldırıma ya da orta merdivenden perona
	if lc.y < SIDE_EXIT or lc.y > MID_EXIT or not walkable_local(lc.x, lc.y):
		var out_side: bool = lc.y < 0.0
		var out_dir: Vector2 = Vector2(mb._st[si]["ex"]) * signf(lc.x if absf(lc.x) > 0.01 else 1.0)
		_leave()
		if out_side and not main._fits(p):
			mb._place(p, out_dir)                    # merdiven dibi yolun üstündeyse en yakın kaldırıma
		return
	# yükseklik: istasyon düzlemi eğik (yokuş); oyuncu zemine göre çizildiği için fark kadar kaldır
	var e: Dictionary = mb._st[si]
	var c2: Vector2 = e["c"]
	var f2: Vector2 = e["f"]
	var z3: Vector3 = Vector3(f2.x, 0.0, f2.y).normalized()
	var x3: Vector3 = Vector3.UP.cross(z3).normalized()
	var c3: Vector3 = Vector3(c2.x / 8.0, TR.at(c2.x / 8.0, c2.y / 8.0), c2.y / 8.0)
	var slope: float = atan2(TR.at(c3.x + z3.x * 15.0, c3.z + z3.z * 15.0) - TR.at(c3.x - z3.x * 15.0, c3.z - z3.z * 15.0), 30.0)
	var basis: Basis = Basis(x3, Vector3.UP, z3).rotated(x3, -slope)
	var h: float = height_local(lc.x, lc.y)
	var wy: float = c3.y + (basis * Vector3(lc.x, h, lc.y)).y
	_lift = maxf(0.0, wy - TR.at(p.x / 8.0, p.y / 8.0) - float(mb.plat_y()))
	_roof_y = c3.y + (basis * Vector3(lc.x, 5.6 + 2.45, lc.y)).y      # saçak/çatı altı (kamera sınırı)
	# döşemeye ilk varış: başarım sayacı
	if not _deck_counted and absf(lc.y) <= DECK_HZ:
		_deck_counted = true
		Game.stat("ust_gecit")
	# döşemede durup bakınca manzara anı
	if absf(lc.y) <= DECK_HZ and main.last_move.length() < 0.01:
		_still_t += delta
		if _still_t > 3.0 and _manzara_cd <= 0.0:
			_manzara_cd = 90.0
			main._on_toast(MANZARA[randi() % MANZARA.size()])
	else:
		_still_t = 0.0


# world3d._update_player: oyuncuyu zeminden bu kadar kaldır (peron yüksekliği ayrıca eklenir).
func lift() -> float:
	if not ENABLED or not on:
		return 0.0
	return _lift


# world3d._update_camera: kamera geçidin çatısının altında kalsın, oyuncu görünsün.
func cam_fix(pos: Vector3, target: Vector3) -> Vector3:
	if not on:
		return pos
	var top: float = maxf(_roof_y - 0.35, target.y + 0.2)
	if pos.y > top:
		var d: Vector3 = pos - target
		var hd: Vector2 = Vector2(d.x, d.z)
		var hl: float = maxf(hd.length(), 0.01)
		var want: float = maxf(d.length(), 3.2)
		var ny: float = top - target.y
		var nh: float = sqrt(maxf(want * want - ny * ny, 1.0))
		hd = hd / hl * nh
		pos = Vector3(target.x + hd.x, top, target.z + hd.y)
	return pos


func _near_vendor() -> bool:
	if not on:
		return false
	var l: Vector2 = _mb()._local(si, main.player.position)
	return absf(l.y) <= DECK_HZ + 0.1 and absf(l.x - VENDOR_X) < 2.2


func key_e() -> bool:
	if not ENABLED or main == null or not on:
		return false
	if _near_vendor():
		main.menu.open("Üst geçit tezgâhı", [
			{"t": "Şarj kablosu al (40 ₺)", "cb": _buy.bind(40, "Kablo aldın. Bir hafta dayanırsa efsane.")},
			{"t": "Telefon kılıfı al (60 ₺)", "cb": _buy.bind(60, "Kılıf aldın. Üstünde \"Original Premium Lüks\" yazıyor.")},
			{"t": "Ruhsatı sor (geçit işgali)", "cb": _ruhsat},
			{"t": "Muhabbet et", "cb": func() -> void: main._on_toast(SATICI[randi() % SATICI.size()])},
		])
		return true
	var l: Vector2 = _mb()._local(si, main.player.position)
	if l.y < -9.5 or l.y > 9.0:
		return false                                        # merdiven dibi: metrobüs menüsü (perona in / karşıya geç) çalışsın
	main._on_toast("Üst geçittesin. Merdivenlerden yürüyerek in; orta merdiven perona (turnikeli).")
	return true


func _buy(price: int, msg: String) -> void:
	if Game.money < price:
		main._on_toast("Para yetmedi. Satıcı \"Sonra getirirsin abi\" dedi; sen gene de almadın.")
		return
	Game.money -= price
	Game.stat("harcama", price)
	Game.apply_fx({"esnaf": 1})
	main._on_toast(msg)


func _ruhsat() -> void:
	Game.apply_fx({"amir": 1, "vicdan": -1})
	main._on_toast("Satıcı battaniyenin dört ucunu tek hamlede topladı, merdivenlerde kayboldu. Üç saniye. Rekor.")


func hud_prompt() -> Dictionary:
	if not ENABLED or not on:
		return {}
	if _near_vendor():
		return {"prompt": "Seyyar kablo satıcısı", "prompt_sub": "E: alışveriş / ruhsat sor", "prompt_key": "E"}
	var l: Vector2 = _mb()._local(si, main.player.position)
	var where: String = "Üst geçit"
	if l.y < -DECK_HZ:
		where = "Üst geçit merdiveni"
	elif l.y > DECK_HZ:
		where = "Perona inen merdiven"
	return {"prompt": "%s · %s" % [where, String(_mb()._st[si]["n"])], "prompt_sub": "Yürüyerek in · ortada dur, aşağı bak"}


# metrobus._build_station'dan: döşemede seyyar satıcının battaniyesi ve kendisi (ayrıntı katmanı).
static func deck_props(mb, sd: SurfaceTool, si0: int) -> void:
	if not ENABLED:
		return
	var y: float = DECK_TOP
	var z: float = -0.95 if si0 % 2 == 0 else 0.95
	var x: float = VENDOR_X
	mb._box(sd, Vector3(x, y + 0.01, z), Vector3(1.6, 0.02, 0.9), Color(0.55, 0.12, 0.16))           # battaniye
	for k in 6:
		var cx: float = x - 0.6 + float(k) * 0.24
		var col: Color = [Color(0.95, 0.95, 0.95), Color(0.1, 0.1, 0.12), Color(0.2, 0.45, 0.85), Color(0.9, 0.3, 0.5)][k % 4]
		mb._box(sd, Vector3(cx, y + 0.04, z + 0.15), Vector3(0.14, 0.04, 0.24), col)                    # kablo / kılıf paketleri
	mb._box(sd, Vector3(x + 0.3, y + 0.03, z - 0.25), Vector3(0.3, 0.03, 0.2), Color(0.2, 0.2, 0.22))  # şarj aleti
	var sz: float = z - 0.32 if z < 0.0 else z + 0.32                                                   # battaniyenin korkuluk tarafı
	mb._box(sd, Vector3(x + 1.05, y + 0.18, sz), Vector3(0.32, 0.36, 0.32), Color(0.45, 0.45, 0.48))   # tabure
	mb._box(sd, Vector3(x + 1.05, y + 0.62, sz), Vector3(0.38, 0.55, 0.26), Color(0.22, 0.3, 0.22))    # gövde (mont)
	mb._box(sd, Vector3(x + 1.05, y + 1.02, sz), Vector3(0.22, 0.24, 0.22), Color(0.82, 0.62, 0.48))   # baş
	mb._box(sd, Vector3(x + 1.05, y + 1.16, sz), Vector3(0.25, 0.07, 0.25), Color(0.15, 0.15, 0.18))   # bere
	mb._box(sd, Vector3(x + 0.85, y + 0.25, sz + 0.0), Vector3(0.12, 0.3, 0.12), Color(0.2, 0.22, 0.3))  # bacak
	mb._box(sd, Vector3(x + 1.25, y + 0.25, sz + 0.0), Vector3(0.12, 0.3, 0.12), Color(0.2, 0.22, 0.3))

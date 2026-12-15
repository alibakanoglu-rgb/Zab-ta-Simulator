extends Node3D
# v146 İ1: Girilebilir mekânlar — kahvehane, esnaf lokantası, ocakbaşı, börekçi/fırın.
#  * Referans: art/referans/ic_mekan/*.jpg (kullanıcının Gemini çizimleri; plan + perspektif). Planlar birebir değil,
#    oran ve eşya dizilimi alındı.
#  * data/venues.json'daki "kahve"/"yemek" mekânlarının adı TIP_ANAHTAR'a uyuyorsa kapısında E → içeri girilir.
#    Oda, kapı noktasının DERIN m altında kapalı bir hücre olarak kurulur (çevredeki binalarla iç içe geçmez,
#    duvar/tavan dışarıyı kapatır); pencereler saate göre parlayan "dış ışık" camıdır.
#  * Yerel çerçeve: kapı z = 0'da, oda +z yönünde içeri uzanır (x: x0..x1, z: 0..d). 2D'de oda, kapıdan binaya doğru
#    (karayı değil bina karolarını gören yöne) yerleşir; oyuncu 2D'de bu dikdörtgende yürür (main._fits → fits).
#  * İçeride: oturan müşteriler (karakter3d "koltuk"/"masa"/"okey"), çaycı/garson masalar arasında tepsiyle dolaşır,
#    usta ızgarada, kasada patron; ara ara biri laf atar (Label3D balon). E: tezgâhta menü (yemek/çay + mekâna özgü
#    etkinlik + zabıta denetimi), müşterinin yanında sohbet, kapıda çıkış.
# KAPATMA: ENABLED = false → mekânlara girilmez, kapıda eskisi gibi yemek/çay menüsü açılır.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const MY = preload("res://world3d/mekan_yasam.gd")   # v148 İ3: el kaldıran müşteri, mini-oyunlar, müdavim, kapanış, duman (MY.ENABLED)
const GY = preload("res://world3d/garson_yol.gd")    # v164 G3c: garson masaların arasından dolaşır (GY.ENABLED)
const EK = preload("res://world3d/mekan_ici_ek.gd")   # v372 E7a-1 kafe + meyhane/balıkçı (EK.ENABLED)
const CATI = preload("res://world3d/cati_manzara.gd")   # v378 çatı kafe / restoran camlı teras
const IM = preload("res://world3d/ic_malzeme.gd")    # v438 iç mekân malzemesi (IM.ENABLED)
const MM = preload("res://world3d/mekan_masa.gd")    # v149 İ3b: oturma, masaya servis, kapanışta sandalye çevirme (MM.ENABLED)
const PX: float = 8.0
const DERIN: float = -80.0                  # oda döşemesi (dünya y, m)
const KAPI_MESAFE: float = 4.5              # kapıya bu kadar yakınken (m) "içeri gir"
const EN_COK_MODEL: int = 22
const TIP_ANAHTAR: Array = [
	["kahvehane", ["Kıraathane", "Kahvehane", "Okey", "Kahvesi", "Kahvecisi", "Çay Ocağı"]],
	["borekci", ["Börek", "Pide", "Fırın", "Simit"]],
	["ocakbasi", ["Kebap", "Tantuni", "Döner", "Kokoreç", "Köfte"]],
	["lokanta", ["Lokanta", "Ev Yemekleri", "Pilavcı", "Menü Evi", "Sofrası"]]]
const ACIK_SAAT: Dictionary = {"kahvehane": [7.0, 24.0], "lokanta": [7.0, 22.0], "ocakbasi": [11.0, 26.0], "borekci": [5.0, 20.0]}
const LAF: Dictionary = {
	"kahvehane": ["Taş çek Hüsnü, taş! Sabah oldu.", "Çaycı! Bir tavşan kanı, bir de açık.", "Bu ne biçim istaka dizmek, okey mi tavla mı?",
		"Hakem penaltıyı görmedi, ben gördüm, televizyon gördü!", "Emekli maaşı yatmış, bugün çaylar benden... yarın sizden.",
		"Şeş beş! Gördün mü, zar bile beni seviyor.", "Gazetede yazıyor: yarın hava güzel. Dün de öyle yazıyordu.",
		"Bizim oğlan yine 'baba laptop' dedi. Laptop ne ki?"],
	"lokanta": ["Usta, kuru fasulyenin yanına pilav, üstüne de turşu suyu.", "Ekmek bedava değil mi? Bir sepet daha.",
		"Abla bugünkü çorba ne? Mercimek mi? Her gün mercimek!", "Hesabı deftere yaz Recep abi, ay başı kapatırız.",
		"Bu karnıyarık annemin yaptığına benziyor. Annem daha tuzlu yapar ama.", "Kurye kardeş, bu siparişin adresi bizim dükkân!",
		"Yarım porsiyon olur mu? Olmaz mı? Bir buçuk o zaman."],
	"ocakbasi": ["Usta, acılı olsun ama ağlatmasın.", "Şu közlenmiş biberi uzatır mısın abi?", "Lavaşın içine soğanı bol koy.",
		"Bu adana mı urfa mı? Usta bakmadan söyledi, adana!", "Duman gözüme geldi ama değdi.", "Bir porsiyon daha ciğer, sonra diyete başlıyorum.",
		"Şalgam acılı mı? Hayatım gibi abi."],
	"borekci": ["Su böreği tepsisi çıktı mı abla?", "Bir poğaça, bir çay. Servisi kaçırıyorum!", "Kol böreği kıymalı mı peynirli mi? İkisi de!",
		"Simit sıcak mı? Sıcakmış, iki tane.", "Abi açmanın içinde zeytin var mı? Yoksa sorun yok.", "Bu fırının kokusu sokağın başından geliyor."]}
const SOHBET: Dictionary = {
	"kahvehane": ["\"Zabıta bey, otur bir el at. Dördüncümüz yok, Remzi tansiyon ölçtürmeye gitti.\"",
		"\"Bu kahvehane 1974'ten beri burada. Masalar değişti, biz değişmedik.\"",
		"\"Belediye kaldırımı yine kazdı. Bu sefer ne bulacaklar acaba?\"",
		"\"Gençler kafeye gidiyor, orada çay 90 lira. Burada 15. Hesap kitap bilmiyorlar.\""],
	"lokanta": ["\"Usta 30 yıldır aynı tencereyi kullanıyor. Tencere emekli olmak istiyor ama bırakmıyor.\"",
		"\"Öğle arası 45 dakika. 10 dakika yemek, 35 dakika sıra.\"",
		"\"Burada fiyat değil, porsiyon konuşur abi.\""],
	"ocakbasi": ["\"Usta şişe bakmadan çeviriyor. 25 yıl tecrübe, bir de iki parmak eksik.\"",
		"\"Burası akşam doldu mu iğne atsan şişe takılır.\"",
		"\"Közün ateşi ayarlanmaz zabıta bey, közün ateşine sen ayarlanırsın.\""],
	"borekci": ["\"Sabah 5'te açıyoruz. Simitçiler bizden alıp şehre dağılıyor.\"",
		"\"Su böreği sabır işi. Yufkayı haşla, kat kat diz, sonra bekle.\"",
		"\"Ekmek gramajı tam abi, tartıyı kalibre ettirdik. Kalibre ne bilmiyorum ama ettirdik.\""]}

var _wd = null
var inside: bool = false
var yasam = null                            # v148: mekan_yasam.gd örneği (MY.ENABLED değilse null)
var sahne = null                            # v161 G3: mekan_sahne3d.gd (konuşmada garson + omuz kamerası)
var masa = null                             # v149: mekan_masa.gd örneği (MM.ENABLED değilse null)
var acik_hava: bool = false                 # v147: açık hava mekânı (çay bahçesi) — yağmur yağar
var floor_y: float = DERIN
var tip: String = ""
var _v: Dictionary = {}                     # içinde bulunulan mekân
var _sohbet = preload("res://systems/ic_sohbet_secim.gd").new()   # v478 E2
var _cer: Dictionary = {}                   # mekân id → {"a": Vector2 kapı (m), "f": Vector2 içeri, "r": Vector2 sağ}
var _a: Vector2 = Vector2.ZERO
var _f: Vector2 = Vector2(0, -1)
var _r: Vector2 = Vector2(-1, 0)
var _x0: float = -5.0
var _x1: float = 5.0
var _d: float = 7.0
var _h: float = 3.2
var _blocks: Array = []                     # yürünmez Rect2 (yerel x-z)
var _root: Node3D = null
var _mat: Material                           # v438: ic_malzeme.gd (shader ya da eski StandardMaterial3D)
var _glow: StandardMaterial3D
var _win: StandardMaterial3D
var _cati: bool = false                     # v378 çatı kafe: sağ duvar camlı + panorama (cati_manzara.gd)
var _pano_mat: ShaderMaterial = null
var _kubbe_r: float = 0.0                    # v382 cami: >0 ise tavanda kubbe için kare açıklık (ic_sablon/cami_ici3d.gd)
var _lights: Array = []
var _seats: Array = []                      # {"p": Vector3 kalça, "yaw", "oyun", "m": Vector2 masa}
var _npc: Array = []                        # {"d": karakter durumu, "kip", "sd", "n": Node3D, "p": Vector2 yerel}
var _yol = GY.new()                         # v164: garson yol bulucu (oda kurulunca tembel kurulur)
var _garson: Dictionary = {}                # {"d","n","p","durak": Array, "i", "bekle", "siparis"}
var _tezgah: Vector2 = Vector2.ZERO         # tezgâh önü (yerel, oyuncunun E noktası)
var _tezgah_ad: String = ""
var _soz: Label3D = null
var _soz_t: float = 0.0
var _laf_t: float = 4.0
var _t: float = 0.0
var _chk_t: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = IM.yap()                             # v438 iç mekân malzemesi (IM.ENABLED)
	_glow = StandardMaterial3D.new()
	_glow.vertex_color_use_as_albedo = true
	_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_win = StandardMaterial3D.new()
	_win.albedo_color = Color(0.9, 0.93, 0.95)
	_win.emission_enabled = true
	_win.emission = Color(0.95, 0.96, 0.9)
	_win.emission_energy_multiplier = 1.4
	if MY.ENABLED:
		yasam = MY.new()
	if MM.ENABLED:
		masa = MM.new()
	sahne = preload("res://world3d/mekan_sahne3d.gd").new()


# ---------- mekân tipi / çerçeve ----------
static func tip_of(v: Dictionary) -> String:
	var c: String = String(v.get("c", ""))
	if c != "kahve" and c != "yemek":
		return ""
	var n: String = String(v.get("n", ""))
	var ek: String = EK.tip_of(n)
	if ek != "":
		return ek                              # v372: kafe / meyhane / (kumpir, fast food → börekçi)
	if n.contains("Çay Bahçesi") or n.contains("Starkahve") or n.contains("Kafe") or n.contains("lüks") or n.contains("Fast Food"):
		return ""
	for e in TIP_ANAHTAR:
		for k in (e[1] as Array):
			if n.contains(String(k)):
				return String(e[0])
	return ""


var _tip_cache: Dictionary = {}


func _tip(v: Dictionary) -> String:
	var id: int = int(v.get("id", -1))
	if not _tip_cache.has(id):
		_tip_cache[id] = tip_of(v)
	return String(_tip_cache[id])


func _acik(t: String) -> bool:
	var a: Array = ACIK_SAAT.get(t, EK.SAAT.get(t, [0.0, 24.0]))
	var h: float = Game.hour()
	return (h >= float(a[0]) and h < float(a[1])) or (h + 24.0 >= float(a[0]) and h + 24.0 < float(a[1]))


func _cerceve(v: Dictionary) -> Dictionary:
	var id: int = int(v.get("id", -1))
	if _cer.has(id):
		return _cer[id]
	var ap: Vector2 = Game.venue_pos(v)
	var best: Vector2 = Vector2(0, -1)
	var bs: int = -1
	for dv in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]:
		var dd: Vector2 = dv
		var sc: int = 0
		for k in range(1, 9):
			if not Game.is_land(ap + dd * float(k) * PX):
				sc += 1
		if sc > bs:
			bs = sc
			best = dd
	var e: Dictionary = {"a": ap / PX, "f": best, "r": Vector2(best.y, -best.x)}
	_cer[id] = e
	return e


func _yerel(pm: Vector2) -> Vector2:
	var dd: Vector2 = pm - _a
	return Vector2(dd.dot(_r), dd.dot(_f))


func _dunya(l: Vector2) -> Vector2:
	return _a + _r * l.x + _f * l.y


# ---------- giriş / çıkış ----------
func _kapi_mekan(pm: Vector2) -> Dictionary:
	var v: Dictionary = Game.nearest_venue(pm * PX, KAPI_MESAFE * PX, func(x: Dictionary) -> bool: return _tip(x) != "")
	return v


# main._interact: mekân kapısında E (v = en yakın mekân). Döner: true = içeri girildi.
func gir(v: Dictionary) -> bool:
	if not ENABLED or inside or _wd == null or _wd.main == null or bool(_wd.main.car.driving):
		return false
	var t: String = _tip(v)
	if t == "":
		return false
	var pm: Vector2 = _wd.main.player.position / PX
	if pm.distance_to(Game.venue_pos(v) / PX) > KAPI_MESAFE:
		return false
	if not _acik(t):
		Game.toast.emit("%s kapalı. Camda \"Birazdan geleceğim\" yazıyor; yazının tarihi yok." % String(v["n"]))
		return false
	_kur(v, t)
	_wd.main.player.position = _dunya(Vector2(0.0, 1.3)) * PX
	_set_inside(true)
	var giris: Dictionary = {
		"kahvehane": "%s'ne girdin. Taş sesi, çay kaşığı şıngırtısı ve televizyondaki maç aynı anda karşıladı.",
		"lokanta": "%s'na girdin. Benmarinin buharı gözlüğünü buğuladı; tencereler \"bizi seç\" diye bakıyor.",
		"ocakbasi": "%s'na girdin. Köz kokusu kapıda seni karşıladı, usta başını kaldırmadan \"Buyur abi\" dedi.",
		"borekci": "%s'na girdin. Fırından yeni çıkan su böreğinin kokusu kararlarını senin yerine verdi."}
	var n: String = String(v["n"])
	Game.toast.emit(String(giris.get(t, EK.GIRIS.get(t, "%s"))) % n)
	if yasam != null:
		yasam.ziyaret(self)
	return true


func _cik() -> void:
	var m = _wd.main
	var out: Vector2 = _a
	for k in range(1, 13):
		var q: Vector2 = _a - _f * float(k) * 0.75
		if Game.is_land(q * PX):
			out = q
			break
	m.player.position = out * PX
	_set_inside(false)


func _set_inside(v: bool) -> void:
	inside = v
	if not v:
		_bos()
		_v = {}
		tip = ""
	if _wd != null:
		_wd._cam_snap = true


func _bos() -> void:
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_npc.clear()
	_seats.clear()
	_blocks.clear()
	_yol.sifirla()
	_lights.clear()
	_garson = {}
	_soz = null
	if masa != null:
		masa.temizle()


func _process(delta: float) -> void:
	if _wd == null or _wd.main == null:
		return
	var m = _wd.main
	_t += delta
	if not inside:
		_chk_t -= delta
		if _chk_t <= 0.0:
			_chk_t = 1.0
			_devam_kontrol(m)
		return
	var pm: Vector2 = m.player.position / PX
	var lp: Vector2 = _yerel(pm)
	if bool(m.car.driving) or lp.x < _x0 - 3.0 or lp.x > _x1 + 3.0 or lp.y < -3.0 or lp.y > _d + 3.0:
		_set_inside(false)                   # haritadan ışınlanma, araca binme vb.
		return
	var nk: float = float(_wd.night_k)
	_win.emission_energy_multiplier = 1.5 * (1.0 - nk) + 0.25
	if _pano_mat != null:
		_pano_mat.set_shader_parameter("gece", nk)
	_win.emission = Color(0.95, 0.96, 0.9).lerp(Color(0.95, 0.6, 0.3), nk * 0.8)
	for l in _lights:
		(l as OmniLight3D).light_energy = (0.7 + 1.1 * nk) * float((l as OmniLight3D).get_meta("k", 1.0))   # v390: büyük salonlarda ışık çarpanı
	for ni in range(_npc.size()):
		var e: Dictionary = _npc[ni]
		var d: Dictionary = e["d"]
		KR.poz(d, String(e["kip"]), _t, float(e["sd"]))
		if yasam != null:
			yasam.el_poz(self, ni, e)
	_garson_adim(delta, lp)
	if masa != null:
		masa.adim(self, delta)                  # v149: oturma pozu / kalkma / dinlenme
	if yasam != null and yasam.adim(self, delta):
		return
	_laf_t -= delta
	if _laf_t <= 0.0:
		_laf_t = _rng.randf_range(5.0, 10.0)
		_laf_at()
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0


# Kayıttan mekânın içinde yüklendiyse (oyuncu bina karosunda, odanın dikdörtgeninde) içeri al.
func _devam_kontrol(m) -> void:
	if (_wd.carsi != null and _wd.carsi.inside) or bool(m.car.driving) or bool(m.vapur.riding) or bool(m.tram.riding) or bool(m.dolmus.riding) or bool(m.otobus.riding) \
			or bool(m.metrobus.riding) or bool(m.taksi.riding) or bool(m.on_scooter) or bool(m.ust_gecit.on):
		return
	var p: Vector2 = m.player.position
	if Game.is_land(p):
		return
	var v: Dictionary = Game.nearest_venue(p, 16.0 * PX, func(x: Dictionary) -> bool: return _tip(x) != "")
	if v.is_empty():
		return
	var c: Dictionary = _cerceve(v)
	_a = c["a"]
	_f = c["f"]
	_r = c["r"]
	var lp: Vector2 = _yerel(p / PX)
	if absf(lp.x) < 7.0 and lp.y > 0.3 and lp.y < 9.5:
		_kur(v, _tip(v))
		var cl: Vector2 = Vector2(clampf(lp.x, _x0 + 0.6, _x1 - 0.6), clampf(lp.y, 0.8, _d - 0.6))
		m.player.position = _dunya(cl if fits(_dunya(cl) * PX) else Vector2(0.0, 1.3)) * PX
		_set_inside(true)


# ---------- main kancaları ----------
func fits(p: Vector2) -> bool:
	if masa != null and masa.oturdu >= 0:
		return false                           # v149: otururken yürünmez (yön tuşu kalkar)
	var lp: Vector2 = _yerel(p / PX)
	if lp.x < _x0 + 0.3 or lp.x > _x1 - 0.3 or lp.y < 0.3 or lp.y > _d - 0.3:
		return false
	for b in _blocks:
		if (b as Rect2).grow(0.25).has_point(lp):
			return false
	return true


func cam_fix(want: Vector3, target: Vector3) -> Vector3:
	if _root == null:
		return want
	var dd: Vector3 = want - target
	if dd.length() > 3.0:
		dd = dd.normalized() * 3.0
	var inv: Transform3D = _root.global_transform.affine_inverse()
	var q: Vector3 = inv * (target + dd)
	q.x = clampf(q.x, _x0 + 0.25, _x1 - 0.25)
	q.z = clampf(q.z, 0.25, _d - 0.25)
	q.y = clampf(q.y, 0.9, _h - 0.25)
	return _root.global_transform * q


func key_e() -> bool:
	if not inside or _wd == null:
		return false
	var m = _wd.main
	var lp: Vector2 = _yerel(m.player.position / PX)
	if masa != null and masa.oturdu >= 0:
		_menu()                                # v149: masadan sipariş
		return true
	if lp.y < 1.6 and absf(lp.x) < 1.6:
		_cik()
		var cik: Array = ["Dışarı çıktın. Sokağın gürültüsü kapı kapanınca yeniden yüzüne çarptı.",
			"Mekândan çıktın. Arkandan \"Yine bekleriz zabıta bey!\" sesi geldi.",
			"Çıktın. Kokusu üstüne sindi; yanından geçen kedi seni takip etmeye karar verdi."]
		Game.toast.emit(String(cik[_rng.randi() % cik.size()]))
		return true
	if lp.distance_to(_tezgah) < 1.8:
		_menu()
		return true
	if masa != null:
		var si: int = masa.yakin_bos(self, lp)
		if si >= 0:
			masa.otur(self, si)
			return true
	var en: Dictionary = {}
	var bd: float = 1.7
	for e in _npc:
		var dd: float = lp.distance_to(e["p"])
		if dd < bd:
			bd = dd
			en = e
	var sl: Array = _satirlar("sohbet", SOHBET.get(tip, EK.SOHBET.get(tip, [])))
	if not en.is_empty() and not sl.is_empty():
		var s: String = String(sl[_rng.randi() % sl.size()])
		if _sohbet.ac(self, en, s):                 # v478 E2: seçenekli sohbet (systems/ic_sohbet_secim.gd)
			return true
		_balon(en, s.replace("\"", ""))
		Game.toast.emit(s)
		return true
	_menu()
	return true


func hud_prompt() -> Dictionary:
	if not ENABLED or _wd == null or _wd.main == null or bool(_wd.main.car.driving):
		return {}
	var m = _wd.main
	var pm: Vector2 = m.player.position / PX
	if not inside:
		var v: Dictionary = _kapi_mekan(pm)
		if v.is_empty():
			return {}
		if not _acik(_tip(v)):
			return {"prompt": String(v["n"]), "prompt_sub": "Kapalı", "prompt_key": ""}
		return {"prompt": String(v["n"]), "prompt_sub": "E: içeri gir", "prompt_key": "E"}
	var lp: Vector2 = _yerel(pm)
	if masa != null and masa.oturdu >= 0:
		return masa.hud(self)
	if lp.y < 1.6 and absf(lp.x) < 1.6:
		return {"prompt": String(_v.get("n", "")), "prompt_sub": "E: dışarı çık", "prompt_key": "E"}
	if lp.distance_to(_tezgah) < 1.8:
		var alt: Dictionary = {"kahvehane": "E: çay söyle · okey · tavla · gazete · denetim", "lokanta": "E: yemek seç · veresiye · mutfak denetimi",
			"ocakbasi": "E: şiş söyle · ustayla laf · duman denetimi", "borekci": "E: börek / simit al · gramaj denetimi"}
		return {"prompt": _tezgah_ad, "prompt_sub": String(alt.get(tip, EK.ALT.get(tip, "E"))), "prompt_key": "E"}
	if masa != null and masa.yakin_bos(self, lp) >= 0:
		return {"prompt": "Boş sandalye", "prompt_sub": "E: otur", "prompt_key": "E"}
	for e in _npc:
		if lp.distance_to(e["p"]) < 1.7:
			return {"prompt": String(_v.get("n", "")), "prompt_sub": "E: sohbet et", "prompt_key": "E"}
	return {}


func kapanis_saati() -> float:
	var a: Array = ACIK_SAAT.get(tip, EK.SAAT.get(tip, [0.0, 24.0]))
	return float(a[1])


func _satirlar(tur: String, yedek: Array) -> Array:
	if yasam == null:
		return yedek
	return yasam.satirlar(tur, tip, yedek)


# v148: müdavim indirimi uygulanmış fiyat
func _fiyat(p: int) -> int:
	if yasam == null:
		return p
	return int(round(float(p) * float(yasam.indirim(self))))


# ---------- menüler ----------
func _menu() -> void:
	var m = _wd.main
	var opts: Array = []
	var id: int = int(_v.get("id", 0))
	match tip:
		"kahvehane":
			opts.append({"t": "Çay söyle (çaycı getirir) — 15 ₺", "cb": _cay_soyle})
			opts.append({"t": "Okey masasına dördüncü ol (60 dk)", "cb": _okey})
			opts.append({"t": "Tavla at (30 dk)", "cb": _tavla})
			opts.append({"t": "Gazeteye göz at (10 dk)", "cb": _gazete})
			if Game.is_match_night():
				opts.append({"t": "Maçı burada izle (90 dk)", "cb": _mac})
		"lokanta":
			opts.append({"t": "Günün tabldotu: çorba + kuru fasulye + pilav — %d ₺ (enerji +45)" % _fiyat(160), "cb": m._buy.bind("Tabldot geldi. Ekmek sepeti iki kez doldu, sen saymadın", _fiyat(160), 45, 25)})
			opts.append({"t": "Karnıyarık + cacık — %d ₺ (enerji +40)" % _fiyat(190), "cb": m._buy.bind("Karnıyarık tam kıvamında. Usta tabağı uzatırken \"Annenin yaptığı gibi mi?\" diye sordu", _fiyat(190), 40, 20)})
			opts.append({"t": "Veresiye deftere yazdır", "cb": _veresiye})
		"ocakbasi":
			opts.append({"t": "Acılı Adana + közlenmiş biber — %d ₺ (enerji +55)" % _fiyat(320), "cb": m._buy.bind("Usta şişi lavaşın üstüne sıyırdı, közlenmiş domates yanına düştü. Konuşacak durumda değilsin", _fiyat(320), 55, 30)})
			opts.append({"t": "Ciğer şiş (ara sıcak) — %d ₺ (enerji +25)" % _fiyat(180), "cb": m._buy.bind("Ciğerler küçük küçük, soğan sumaklı. Bir şiş daha söylemek için kendinle pazarlık ettin", _fiyat(180), 25, 15)})
			opts.append({"t": "Ustanın yanında tezgâha otur, laf at (15 dk)", "cb": _usta_laf})
		"borekci":
			opts.append({"t": "Su böreği (porsiyon) + çay — %d ₺ (enerji +30)" % _fiyat(110), "cb": m._buy.bind("Su böreği sıcak sıcak, çay ince belli. Ayakta masada yedin, cam kenarından sokağı izledin", _fiyat(110), 30, 15)})
			opts.append({"t": "Simit + poğaça (paket) — 45 ₺ (enerji +15)", "cb": m._buy.bind("Kesekâğıdı daha kapıda yağ çekmeye başladı. Bu iyiye işaret", 45, 15, 5)})
			opts.append({"t": "Sıcak tepsiyi bekle (15 dk, bedava tadım)", "cb": _tepsi_bekle})
		_:
			EK.menu(self, m, opts)             # v372 kafe / meyhane
	var dk: String = "mekan_denetim_%d_%d" % [id, Game.day]
	if not Game.flags.has(dk):
		var dt: Dictionary = {"kahvehane": "Denetim: ruhsat, fiyat listesi, masada para var mı?", "lokanta": "Denetim: mutfak hijyeni ve fiyat listesi",
			"ocakbasi": "Denetim: baca filtresi ve duman şikâyeti", "borekci": "Denetim: ekmek/simit gramajı tartımı"}
		dt["kafe"] = "Denetim: fiyat listesi ve son kullanma etiketleri"
		dt["meyhane"] = "Denetim: meze dolabı ısısı, balık tazeliği, hesap"
		dt["nargile"] = "Denetim: havalandırma, tek kullanımlık ağızlık, tütün bandrolü"
		opts.append({"t": String(dt.get(tip, "Denetim")) + " (zabıta)", "cb": _denetim.bind(dk)})
	if opts.is_empty():
		return
	if _wd.main.get("missions") != null:
		opts = _wd.main.missions.cila.mekan_secenekleri(self, opts)   # v152 G1b: ana görev "mekan" adımı
	if _wd.main.get("yan_gorev") != null:
		opts = _wd.main.yan_gorev.mekan_secenekleri(self, opts)   # v150 G1a: iş teklifi / görev eylemi
	if masa != null:
		opts = masa.sarmala(self, opts)        # v149: otururken yiyecek/içecek masaya gelir
	m.menu.open("%s — Enerji: %d/100   Cüzdan: %s ₺" % [String(_v.get("n", "")), Game.energy, Game.fmt(Game.money)], opts)


func _cay_soyle() -> void:
	if Game.money < 15:
		Game.toast.emit("Çaycı: \"Abi hesabı sonra alırız ama cüzdanın da sonra mı gelecek?\"")
		return
	if not _garson.is_empty():
		_garson["siparis"] = true
		_garson["bekle"] = 0.0
		Game.toast.emit("\"Çaycı! Bir çay!\" dedin. Çaycı tepsiyi kaptı, yola çıktı.")
	else:
		Game.eat(15, 4)
		Game.toast.emit("Çay geldi. İnce belli bardak, iki şeker, bir kaşık şıngırtısı.")


func _okey() -> void:
	if yasam != null:
		yasam.okey(self)
		return
	Game.advance_minutes(60)
	var r: float = _rng.randf()
	if r < 0.4:
		Game.energy = mini(100, Game.energy + 6)
		Game.stats_changed.emit()
		Game.toast.emit("Okeyi çifte bitirdin! Masadakiler \"zabıta bey taş saklıyor\" diye söylendi, çaylar onlardan.")
	elif r < 0.8:
		Game.eat(60, 4)
		Game.toast.emit("Kaybettin. Kaybeden çayları ısmarlar: 60 ₺. Hüsnü amca \"Okeyi yanında tuttun, biz de gördük\" dedi.")
	else:
		Game.toast.emit("El bitmeden ezan okundu, masa dağıldı. Kimse kazanamadı ama herkes haklıydı.")


func _tavla() -> void:
	if yasam != null:
		yasam.tavla(self)
		return
	Game.advance_minutes(30)
	if _rng.randf() < 0.45:
		Game.toast.emit("Mars ettin! Rakip zarları üfledi, salladı, yine de olmadı. \"Bir el daha\" diye yalvarıyor.")
	else:
		Game.toast.emit("Rakip üst üste iki düşeş attı. \"Zar tutmak yetenek ister\" dedi. Zarın ne tutması?")


func _gazete() -> void:
	Game.advance_minutes(10)
	var l: Array = ["Spor sayfası: \"Transfer bombası!\" Bombanın kim olduğu ikinci sayfada, oradan da yırtılmış.",
		"Bulmacanın yarısı çözülmüş, yanlış. Kalem yanında, kimse dokunmuyor.",
		"Manşet: \"İstanbul'da trafik yoğun.\" Haber bu kadar. Masadakiler onaylarcasına başını salladı.",
		"Köşe yazısı: \"Eskiden simit 25 kuruştu.\" Masadakiler buna yarım saat konuştu."]
	Game.toast.emit(String(l[_rng.randi() % l.size()]))


func _mac() -> void:
	Game.advance_minutes(90)
	Game.energy = maxi(0, Game.energy - 8)
	Game.stats_changed.emit()
	Game.toast.emit("Maç bitti. 90 dakika boyunca 30 teknik direktörle birlikte izledin. Hepsi aynı oyuncuyu oyundan almak istedi.")


func _veresiye() -> void:
	var k: String = "veresiye_%d" % int(_v.get("id", 0))
	if Game.flags.has(k):
		Game.toast.emit("Patron defteri açtı, senin sayfayı gösterdi: \"Önce bunu kapatalım zabıta bey.\"")
		return
	Game.flags[k] = true
	Game.energy = mini(100, Game.energy + 40)
	Game.stats_changed.emit()
	Game.advance_minutes(25)
	Game.toast.emit("Tabldotu yedin, patron deftere yazdı: \"Zabıta — 1 tabldot.\" Sayfanın üstünde 2009'dan kalma bir borç daha var, o senin değil.")


func _usta_laf() -> void:
	Game.advance_minutes(15)
	var l: Array = ["Usta: \"Kebabın sırrı yağda değil, sabırda. Bir de yağda.\"",
		"Usta: \"Bu ocak 40 yıllık. Ben 38 yıllık. Ocak benden kıdemli.\"",
		"Usta sana denemelik bir parça uzattı: \"Bunu müşteriye söyleme.\" Enerji +3",
		"Usta: \"Elektrikli ızgara mı? Abi o ızgara değil, tost makinesi.\""]
	var s: String = String(l[_rng.randi() % l.size()])
	if s.ends_with("+3"):
		Game.energy = mini(100, Game.energy + 3)
		Game.stats_changed.emit()
	Game.toast.emit(s)


func _tepsi_bekle() -> void:
	var k: String = "borek_tadim_%d_%d" % [int(_v.get("id", 0)), Game.day]
	Game.advance_minutes(15)
	if Game.flags.has(k):
		Game.toast.emit("Tepsi çıktı ama tadımlık bugün bitti. Usta göz kırptı: \"Yarın erken gel.\"")
		return
	Game.flags[k] = true
	Game.energy = mini(100, Game.energy + 5)
	Game.stats_changed.emit()
	Game.toast.emit("Fırıncı kürekle yeni tepsiyi çıkardı, köşeden bir parça kesip uzattı: \"Ilk dilim zabıtanın hakkı.\"")


func _denetim(key: String) -> void:
	Game.flags[key] = true
	Game.advance_minutes(10)
	var temiz: Dictionary = {
		"kahvehane": "Ruhsat duvarda, fiyat listesi asılı, masalarda yalnız çay fişi var. Ocakçı gururla ocağı sildi.",
		"lokanta": "Mutfak tertemiz, buzdolabı 4 derece, fiyatlar panoda. Usta önlüğünü düzeltip poz verdi.",
		"ocakbasi": "Baca filtresi yeni değişmiş, fatura bile çerçevelenmiş. Usta: \"Komşu şikâyet etsin diye bekliyorduk.\"",
		"borekci": "Simitler 100 gram, ekmekler 200. Tartı damgalı. Fırıncı: \"Bir gram eksik çıksa kendimi şikâyet ederim.\""}
	var uyari: Dictionary = {
		"kahvehane": "Fiyat listesi 2019'dan kalma, çay 2 ₺ yazıyor. Çaycı: \"Yazıyı kimse okumuyor ki abi.\" Sözlü uyarı verdin.",
		"lokanta": "Fiyat listesi yok, \"Usta söyler\" yazıyor. Usta söylemiyor. Sözlü uyarı verdin.",
		"ocakbasi": "Baca filtresi en son başka bir belediye başkanı döneminde değişmiş. 7 gün süre verdin.",
		"borekci": "Simit 85 gram çıktı. Fırıncı: \"Fırında buharlaştı abi.\" Tutanak yazdın, fırıncı tartıyı kendisi de tarttı."}
	if _rng.randf() < 0.55:
		Game.toast.emit(String(temiz.get(tip, EK.TEMIZ.get(tip, "Her şey yolunda."))))
	else:
		Game.stat("uyari")
		Game.toast.emit(String(uyari.get(tip, EK.UYARI.get(tip, "Sözlü uyarı verdin."))))


# ---------- yaşam ----------
func _laf_at() -> void:
	var l: Array = _satirlar("laf", LAF.get(tip, EK.LAF.get(tip, [])))
	if l.is_empty() or _npc.is_empty():
		return
	var e: Dictionary = _npc[_rng.randi() % _npc.size()]
	_balon(e, String(l[_rng.randi() % l.size()]))


func _balon(e: Dictionary, s: String) -> void:
	if _soz == null or _root == null:
		return
	var p: Vector2 = e["p"]
	_soz.text = s
	_soz.position = Vector3(p.x, 2.0 if bool(e.get("ayakta", false)) else 1.65, p.y)
	_soz_t = 4.5
	_soz.visible = true


func _garson_adim(delta: float, me: Vector2) -> void:
	if _garson.is_empty():
		return
	var g: Dictionary = _garson
	var d: Dictionary = g["d"]
	var n: Node3D = d["n"]
	if sahne != null and sahne.garson_adim(self, delta, me):
		return                                 # v161: konuşmada garson yanına gelip konuşur/dinler
	var p: Vector2 = g["p"]
	var hedef: Vector2
	var dur: Array = g["durak"]
	if bool(g.get("siparis", false)):
		if masa != null and masa.oturdu >= 0:
			hedef = masa.yan_nokta(self)       # v149: oturan oyuncunun sandalyesinin yanı
		else:
			hedef = me + (Vector2(0.0, 0.8) if me.y < _d - 1.2 else Vector2(0.0, -0.8))
	elif yasam != null and yasam.garson_mesgul():
		hedef = yasam.garson_hedefi(self)       # v148: el kaldıran müşteriye / tezgâha
	elif masa != null and masa.garson_isi(self):
		hedef = masa.garson_hedefi(self)        # v149: kapanışta boş masanın sandalyesine
	else:
		hedef = dur[int(g["i"]) % dur.size()]
	if float(g["bekle"]) > 0.0:
		g["bekle"] = float(g["bekle"]) - delta
		d["yuru"] = false
		KR.poz(d, "tepsi", _t, 0.4)
		return
	var dv: Vector2 = hedef - p
	if dv.length() < 0.15:
		if bool(g.get("siparis", false)):
			g["siparis"] = false
			g["bekle"] = 2.0
			Game.eat(15, 4)
			_balon({"p": p, "ayakta": true}, "Buyur abi, tavşan kanı!")
			Game.toast.emit("Çaycı bardağı önüne koydu: \"Afiyet olsun zabıta bey.\" (15 ₺, enerji +4)")
			if masa != null:
				masa.oyuncu_servis(self)
		elif yasam != null and yasam.garson_mesgul():
			var serv: int = int(yasam.cagiran) if int(yasam.asama) == 3 else -1
			yasam.garson_vardi(self)
			if masa != null and serv >= 0:
				masa.npc_servis(self, serv)     # v149: servis edilen müşterinin masasına bardak/tabak
		elif masa != null and masa.garson_isi(self):
			masa.garson_vardi(self)
		else:
			g["i"] = int(g["i"]) + 1
			g["bekle"] = _rng.randf_range(1.5, 4.0)
		return
	var dw: Vector2 = yol_noktasi(p, hedef, delta) - p      # v164: masaların arasından ara nokta
	if dw.length() < 0.01:
		dw = dv
	var st: float = minf(dw.length(), 1.15 * delta)
	p += dw.normalized() * st
	g["p"] = p
	d["yuru"] = true
	n.position = Vector3(p.x, 0.0, p.y)
	n.rotation.y = lerp_angle(n.rotation.y, atan2(-dw.x, -dw.y), clampf(delta * 10.0, 0.0, 1.0))
	KR.poz(d, "tepsi", _t, 0.4)


# v164 G3c: garson p'den hedefe giderken şimdi yöneleceği nokta (engel yoksa hedefin kendisi).
func yol_noktasi(p: Vector2, hedef: Vector2, delta: float) -> Vector2:
	if not GY.ENABLED or _root == null:
		return hedef
	if not _yol.hazir():
		_yol.kur(_x0, _x1, 0.0, _d, _blocks)
	return _yol.nokta(p, hedef, delta)


# ---------- kurulum ----------
func _kur(v: Dictionary, t: String) -> void:
	_bos()
	_v = v
	tip = t
	var c: Dictionary = _cerceve(v)
	_a = c["a"]
	_f = c["f"]
	_r = c["r"]
	_rng.seed = int(v.get("id", 0)) * 7919 + Game.day
	_root = Node3D.new()
	add_child(_root)
	var xb: Vector3 = Vector3(_r.x, 0.0, _r.y)
	var zb: Vector3 = Vector3(_f.x, 0.0, _f.y)
	_root.transform = Transform3D(Basis(xb, Vector3.UP, zb), Vector3(_a.x, floor_y, _a.y))
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gl: SurfaceTool = SurfaceTool.new()
	gl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wn: SurfaceTool = SurfaceTool.new()
	wn.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cati = false
	match t:
		"kahvehane":
			_kahvehane(st, gl, wn)
		"lokanta":
			_lokanta(st, gl, wn)
		"ocakbasi":
			_ocakbasi(st, gl, wn)
		"kafe", "meyhane", "nargile":
			EK.kur(self, st, gl, wn)           # v372
		_:
			_borekci(st, gl, wn)
	_pano_mat = null
	if _cati and CATI.ENABLED:
		_pano_mat = CATI.kur(self)              # v378 çatı kafe panoraması
	_cati = false                               # v382: ic_temel türleri _oda'yı bu bayrak eskimiş hâlde çağırmasın
	IM.ayar(_mat, floor_y)                      # v438 döşeme teması gölgesi bu kota göre
	for pair in [[st, _mat], [gl, _glow], [wn, _win]]:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = (pair[0] as SurfaceTool).commit()
		mi.material_override = pair[1]
		if pair[1] != _mat:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # kabuk gölge atar: güneş tavandan sızmasın
		_root.add_child(mi)
	_soz = Label3D.new()
	_soz.font = FONT
	_soz.font_size = 40
	_soz.pixel_size = 0.0045
	_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_soz.outline_size = 10
	_soz.modulate = Color(1.0, 0.97, 0.85)
	_soz.width = 520.0
	_soz.autowrap_mode = TextServer.AUTOWRAP_WORD
	_soz.visible = false
	_root.add_child(_soz)
	_musteriler()
	if yasam != null:
		yasam.basla(self)


func _yogun() -> float:
	var h: float = Game.hour()
	var ey: float = EK.yogun(tip, h)
	if ey >= 0.0:
		return ey                              # v372 kafe / meyhane
	match tip:
		"lokanta":
			return 1.0 if (h >= 11.5 and h < 14.5) or (h >= 18.0 and h < 20.5) else 0.35
		"ocakbasi":
			return 1.0 if h >= 19.0 or h < 1.0 else 0.4
		"borekci":
			return 1.0 if h >= 6.5 and h < 10.0 else 0.3
	return 0.8 if h >= 10.0 else 0.45


func _musteriler() -> void:
	var yog: float = _yogun()
	var adlar: Array = {
		"kahvehane": ["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_esnaf_1", "yaya_hoduk_2", "yaya_amca_2", "yaya_esnaf_2"],
		"lokanta": ["yaya_esnaf_1", "yaya_genc_1", "yaya_hoduk_1", "yaya_teyze_1", "yaya_amca_1", "yaya_esnaf_3", "yaya_asosyal_1"],
		"ocakbasi": ["yaya_genc_2", "yaya_hoduk_2", "yaya_asosyal_2", "yaya_teyze_2", "yaya_turist_1", "yaya_genc_3", "yaya_esnaf_1"],
		"borekci": ["yaya_teyze_3", "ogrenci", "yaya_esnaf_2", "yaya_genc_1", "yaya_teyze_1"]}.get(tip, ["yaya_amca_1"])
	if not EK.adlar(tip).is_empty():
		adlar = EK.adlar(tip)                  # v372
	var i: int = 0
	for s in _seats:
		var oyun: String = String(s.get("oyun", ""))
		if oyun == "" and _rng.randf() > 0.3 + 0.55 * yog:
			continue
		if _npc.size() >= EN_COK_MODEL:
			break
		var ad: String = String(adlar[(i * 3 + int(_v.get("id", 0))) % adlar.size()])
		i += 1
		var kip: String = "okey" if oyun != "" else ("masa" if tip != "kahvehane" else "koltuk")
		var d: Dictionary = _model(ad)
		if d.is_empty():
			continue
		var yaw: float = float(s["yaw"])
		var b: Basis = Basis(Vector3.UP, yaw)
		var hp: Vector3 = s["p"]
		(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
		if kip == "koltuk":
			var els: Array = ["cay", "gazete", "tespih", "cay", "telefon", "cay"]
			d["el"] = String(els[i % els.size()])
		_npc.append({"d": d, "kip": kip, "sd": float(i) * 1.37, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func _model(ad: String) -> Dictionary:
	if not KR.ENABLED or _root == null:
		return {}
	var n: Node3D = KR.yukle(ad)
	if n == null:
		return {}
	_root.add_child(n)
	var d: Dictionary = KR.hazirla(n)
	if d.get("sk") == null:
		n.queue_free()
		return {}
	return d


func _isci(ad: String, x: float, z: float, yaw: float, kip: String) -> void:
	var d: Dictionary = _model(ad)
	if d.is_empty():
		return
	var n: Node3D = d["n"]
	n.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(x, 0.0, z))
	_npc.append({"d": d, "kip": kip, "sd": x * 3.1 + z, "n": n, "p": Vector2(x, z), "ayakta": true})


func _garson_kur(ad: String, durak: Array) -> void:
	var d: Dictionary = _model(ad)
	if d.is_empty() or durak.is_empty():
		return
	var p: Vector2 = durak[0]
	(d["n"] as Node3D).position = Vector3(p.x, 0.0, p.y)
	_garson = {"d": d, "n": d["n"], "p": p, "durak": durak, "i": 1, "bekle": 1.0, "siparis": false}


# ---------- yapı parçaları (yerel çerçeve) ----------
func _b(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col: Color) -> void:
	VM.box(st, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), col)


func _blk(x0: float, z0: float, x1: float, z1: float) -> void:
	_blocks.append(Rect2(minf(x0, x1), minf(z0, z1), absf(x1 - x0), absf(z1 - z0)))


# Oda kabuğu: karo döşeme, duvarlar (kapı boşluğu x −0.8..0.8), lambri, tavan, ön cephede pencereler.
func _oda(st: SurfaceTool, _gl: SurfaceTool, wn: SurfaceTool, x0: float, x1: float, d: float, h: float,
		zemin: Color, zemin2: Color, duvar: Color, lambri: Color, lambri_h: float, tavan: Color, karo: float = 0.6) -> void:
	_x0 = x0
	_x1 = x1
	_d = d
	_h = h
	var nx: int = int(ceil((x1 - x0) / karo))
	var nz: int = int(ceil(d / karo))
	for ix in range(nx):
		for iz in range(nz):
			var c: Color = zemin if (ix + iz) % 2 == 0 else zemin2
			_b(st, x0 + ix * karo, -0.05, iz * karo, minf(x1, x0 + (ix + 1) * karo), 0.0, minf(d, (iz + 1) * karo), c)
	# v439: karoların altında tek parça koyu derz tabanı — karo kenarlarındaki ince yarıklardan boşluğun beyaz sisi
	# görünüyordu (Godot 4.7.2 ekran görüntüsünde beyaz ızgara çizgileri); artık derz koyu ve gerçekçi.
	_b(st, x0, -0.12, 0.0, x1, -0.004, d, zemin2.darkened(0.55))
	var w: float = 0.2
	_b(st, x0 - w, 0.0, -w, x0, h, d + w, duvar)
	if _cati:
		# v378 kış bahçesi: 1.0 m korkuluk, üst kiriş, 1.6 m'de bir dikme; aralar açık cam (ötesi panorama)
		_b(st, x1, 0.0, -w, x1 + w, 1.0, d + w, duvar)
		_b(st, x1 - 0.05, 1.0, -w, x1 + w, 1.06, d + w, Color(0.2, 0.2, 0.21))
		_b(st, x1, h - 0.3, -w, x1 + w, h, d + w, duvar)
		var nd: int = maxi(2, int(d / 1.6))
		for k in range(nd + 1):
			var mz: float = d * float(k) / float(nd)
			_b(st, x1, 1.0, mz - 0.05, x1 + 0.08, h - 0.3, mz + 0.05, Color(0.2, 0.2, 0.21))
	else:
		_b(st, x1, 0.0, -w, x1 + w, h, d + w, duvar)
	_b(st, x0, 0.0, d, x1, h, d + w, duvar)
	if _kubbe_r > 0.0:
		var dc: float = d * 0.5
		var kr: float = _kubbe_r
		_b(st, x0, h, -w, x1, h + 0.15, dc - kr, tavan)
		_b(st, x0, h, dc + kr, x1, h + 0.15, d + w, tavan)
		_b(st, x0, h, dc - kr, -kr, h + 0.15, dc + kr, tavan)
		_b(st, kr, h, dc - kr, x1, h + 0.15, dc + kr, tavan)
	else:
		_b(st, x0, h, -w, x1, h + 0.15, d + w, tavan)
	# lambri (iç yüzlerde ince kaplama)
	_b(st, x0, 0.0, 0.0, x0 + 0.03, lambri_h, d, lambri)
	_b(st, x1 - 0.03, 0.0, 0.0, x1, lambri_h, d, lambri)
	_b(st, x0, 0.0, d - 0.03, x1, lambri_h, d, lambri)
	# ön cephe: kapı boşluğu + iki yanda büyük vitrin camı
	var ust: float = 2.5
	_b(st, -0.8, ust, -w, 0.8, h, 0.0, duvar)
	for side in [-1.0, 1.0]:
		var sx: float = side
		var a0: float = 0.8 if sx > 0.0 else -0.8
		var a1: float = x1 if sx > 0.0 else x0
		var lo: float = minf(a0, a1)
		var hi: float = maxf(a0, a1)
		_b(st, lo, 0.0, -w, hi, 0.75, 0.0, lambri)                 # vitrin altı
		_b(st, lo, ust, -w, hi, h, 0.0, duvar)                     # vitrin üstü
		_b(st, lo, 0.75, -w, lo + 0.15, ust, 0.0, lambri)          # kayıtlar
		_b(st, hi - 0.15, 0.75, -w, hi, ust, 0.0, lambri)
		var mid: float = (lo + hi) * 0.5
		_b(st, mid - 0.06, 0.75, -w, mid + 0.06, ust, 0.0, lambri)
		_b(wn, lo + 0.15, 0.75, -w * 0.6, hi - 0.15, ust, -w * 0.5, Color.WHITE)     # dış ışık camı
		_b(st, lo + 0.15, 0.75, -0.04, hi - 0.15, 1.45, -0.02, Color(0.93, 0.92, 0.88))  # yarım tül perde
	# kapı: çerçeve + dış ışık (kapı aralığından sokak)
	_b(st, -0.9, 0.0, -w - 0.45, -0.8, ust, 0.02, lambri)               # kapı ağzı yanları + üstü (dışarısı görünmesin)
	_b(st, 0.8, 0.0, -w - 0.45, 0.9, ust, 0.02, lambri)
	_b(st, -0.9, ust, -w - 0.45, 0.9, ust + 0.3, -w, duvar)
	_b(wn, -0.8, 0.0, -w - 0.4, 0.8, ust, -w - 0.3, Color.WHITE)
	_b(st, -0.8, 0.0, -w - 0.4, 0.8, 0.02, 0.0, Color(0.5, 0.5, 0.52))          # eşik
	_b(st, 0.05, 0.0, -0.05, 0.75, 2.4, -0.01, Color(0.75, 0.85, 0.9, 1.0))     # açık kapı kanadı (camlı)
	_b(st, 0.05, 2.3, -0.06, 0.75, 2.45, 0.0, lambri)


func _lamba(st: SurfaceTool, gl: SurfaceTool, x: float, z: float, uzun: bool, renk: Color) -> void:
	if uzun:
		_b(st, x - 0.65, _h - 0.08, z - 0.08, x + 0.65, _h, z + 0.08, Color(0.85, 0.85, 0.85))
		_b(gl, x - 0.6, _h - 0.11, z - 0.04, x + 0.6, _h - 0.08, z + 0.04, renk)
	else:
		_b(st, x - 0.01, _h - 0.6, z - 0.01, x + 0.01, _h, z + 0.01, Color(0.15, 0.15, 0.15))
		_b(gl, x - 0.16, _h - 0.85, z - 0.16, x + 0.16, _h - 0.6, z + 0.16, renk)
	var ol: OmniLight3D = OmniLight3D.new()
	ol.position = Vector3(x, _h - 0.5, z)
	ol.omni_range = 6.5
	ol.light_color = renk.lerp(Color.WHITE, 0.4)
	ol.light_energy = 1.0
	ol.shadow_enabled = false
	_root.add_child(ol)
	_lights.append(ol)


func _yazi(s: String, p: Vector3, yaw: float, fs: int, col: Color) -> void:
	var lb: Label3D = Label3D.new()
	lb.text = s
	lb.font = FONT
	lb.font_size = fs
	lb.pixel_size = 0.004
	lb.modulate = col
	lb.outline_size = 0
	lb.position = p
	lb.rotation.y = yaw
	lb.double_sided = false
	_root.add_child(lb)


# Arka duvara (z = d) asılı levha: fon + yazı
func _levha(st: SurfaceTool, s: String, x: float, y: float, w: float, hh: float, fon: Color, yc: Color, fs: int = 48) -> void:
	_b(st, x - w * 0.5, y - hh * 0.5, _d - 0.05, x + w * 0.5, y + hh * 0.5, _d - 0.01, fon)
	_yazi(s, Vector3(x, y, _d - 0.07), PI, fs, yc)


func _sandalye(st: SurfaceTool, x: float, z: float, yaw: float, tabure: bool, col: Color) -> void:
	var s: float = 0.2
	_b(st, x - s, 0.42, z - s, x + s, 0.47, z + s, col)
	for o in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var q: Vector2 = o
		_b(st, x + q.x * (s - 0.03) - 0.02, 0.0, z + q.y * (s - 0.03) - 0.02, x + q.x * (s - 0.03) + 0.02, 0.42, z + q.y * (s - 0.03) + 0.02, col.darkened(0.3))
	if not tabure:
		# sırtlık: masadan uzak tarafta (yaw yönünün tersi)
		var bx: float = sin(yaw) * s
		var bz: float = cos(yaw) * s
		if absf(bx) > absf(bz):
			_b(st, x + bx - 0.02, 0.47, z - s, x + bx + 0.02, 0.95, z + s, col)
		else:
			_b(st, x - s, 0.47, z + bz - 0.02, x + s, 0.95, z + bz + 0.02, col)


# Masa + yanlarındaki sandalyeler (yanlar: "n" −z, "s" +z, "w" −x, "e" +x; her yana kenar uzunluğuna göre 1-2 kişi)
func _masa(st: SurfaceTool, x: float, z: float, w: float, dd: float, ust: Color, yanlar: String, oyun: String, tabure: bool, sc: Color, cay: bool = true) -> void:
	_b(st, x - w * 0.5, 0.71, z - dd * 0.5, x + w * 0.5, 0.75, z + dd * 0.5, ust)
	_b(st, x - 0.05, 0.0, z - 0.05, x + 0.05, 0.71, z + 0.05, ust.darkened(0.4))
	_b(st, x - 0.25, 0.0, z - 0.25, x + 0.25, 0.03, z + 0.25, ust.darkened(0.4))
	_blk(x - w * 0.5, z - dd * 0.5, x + w * 0.5, z + dd * 0.5)
	for ch in yanlar:
		var nrm: Vector2
		var kenar: float
		match ch:
			"n":
				nrm = Vector2(0, -1)
				kenar = w
			"s":
				nrm = Vector2(0, 1)
				kenar = w
			"w":
				nrm = Vector2(-1, 0)
				kenar = dd
			_:
				nrm = Vector2(1, 0)
				kenar = dd
		var adet: int = 2 if kenar > 1.1 else 1
		var tan0: Vector2 = Vector2(nrm.y, -nrm.x)
		var mesafe: float = (dd if nrm.y != 0.0 else w) * 0.5 + 0.32
		for k in range(adet):
			var off: float = 0.0 if adet == 1 else (float(k) - 0.5) * kenar * 0.5
			var cp: Vector2 = Vector2(x, z) + nrm * mesafe + tan0 * off
			var dv: Vector2 = Vector2(x, z) + tan0 * off - cp
			var yaw: float = atan2(-dv.x, -dv.y)
			var ek: Dictionary = {}
			if masa != null:
				ek = masa.sandalye(self, cp, yaw, tabure, sc, nrm, Vector2(x, z))   # v149: sandalye tek düğüm (çevrilebilir)
			if ek.is_empty():
				_sandalye(st, cp.x, cp.y, yaw, tabure, sc)
			_blk(cp.x - 0.2, cp.y - 0.2, cp.x + 0.2, cp.y + 0.2)
			var hp: Vector2 = cp - nrm * 0.03
			var sd: Dictionary = {"p": Vector3(hp.x, 0.53, hp.y), "yaw": yaw, "oyun": oyun, "m": Vector2(x, z)}
			sd.merge(ek)
			_seats.append(sd)
			if cay:
				var tp: Vector2 = Vector2(x, z) + nrm * ((dd if nrm.y != 0.0 else w) * 0.5 - 0.15) + tan0 * (off + 0.12)
				_cay(st, tp.x, tp.y)
	if oyun == "okey":
		_b(st, x - w * 0.42, 0.75, z - dd * 0.42, x + w * 0.42, 0.76, z + dd * 0.42, Color(0.12, 0.42, 0.22))
		for ch2 in yanlar:
			var n2: Vector2 = {"n": Vector2(0, -1), "s": Vector2(0, 1), "w": Vector2(-1, 0), "e": Vector2(1, 0)}[String(ch2)]
			var t2: Vector2 = Vector2(n2.y, -n2.x)
			var c2: Vector2 = Vector2(x, z) + n2 * ((dd if n2.y != 0.0 else w) * 0.5 - 0.1)
			var a: Vector2 = c2 - t2 * 0.28
			var b2: Vector2 = c2 + t2 * 0.28
			_b(st, minf(a.x, b2.x) - 0.02, 0.76, minf(a.y, b2.y) - 0.02, maxf(a.x, b2.x) + 0.02, 0.8, maxf(a.y, b2.y) + 0.02, Color(0.55, 0.35, 0.18))
			_b(st, minf(a.x, b2.x) - 0.01, 0.8, minf(a.y, b2.y) - 0.01, maxf(a.x, b2.x) + 0.01, 0.84, maxf(a.y, b2.y) + 0.01, Color(0.95, 0.93, 0.85))
		_b(st, x - 0.08, 0.76, z - 0.12, x + 0.08, 0.83, z + 0.12, Color(0.95, 0.93, 0.85))
	elif oyun == "tavla":
		_b(st, x - 0.3, 0.75, z - 0.22, x + 0.3, 0.8, z + 0.22, Color(0.45, 0.25, 0.12))
		_b(st, x - 0.27, 0.8, z - 0.19, x + 0.27, 0.805, z + 0.19, Color(0.85, 0.75, 0.55))
		for k3 in range(6):
			var px: float = x - 0.22 + float(k3) * 0.088
			_b(st, px - 0.015, 0.805, z - 0.19, px + 0.015, 0.81, z - 0.05, Color(0.55, 0.12, 0.1) if k3 % 2 == 0 else Color(0.2, 0.2, 0.2))
			_b(st, px - 0.015, 0.805, z + 0.05, px + 0.015, 0.81, z + 0.19, Color(0.2, 0.2, 0.2) if k3 % 2 == 0 else Color(0.55, 0.12, 0.1))


func _cay(st: SurfaceTool, x: float, z: float) -> void:
	_b(st, x - 0.05, 0.75, z - 0.05, x + 0.05, 0.76, z + 0.05, Color(0.92, 0.92, 0.9))
	_b(st, x - 0.025, 0.76, z - 0.025, x + 0.025, 0.85, z + 0.025, Color(0.62, 0.16, 0.05))


# ---------- mekânlar ----------
# Kahvehane (kahvehane_plan.jpg): 12 x 7.5 m; arka solda L tezgâh (ocak, semaver, demlik), arka ortada TV,
# sağda okey masası, solda tavla masası, ortada gazete/çay masaları. Ahşap kirişli tavan, floresanlar.
func _kahvehane(st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var lam: Color = Color(0.42, 0.26, 0.15)
	_oda(st, gl, wn, -6.0, 6.0, 7.5, 3.2, Color(0.86, 0.81, 0.7), Color(0.8, 0.75, 0.64), Color(0.9, 0.85, 0.72), lam, 1.1, Color(0.5, 0.33, 0.19))
	for k in range(6):
		var kz: float = 0.8 + float(k) * 1.25
		_b(st, -6.0, 2.95, kz - 0.12, 6.0, 3.2, kz + 0.12, Color(0.45, 0.29, 0.16))
	# L tezgâh (ocak)
	_b(st, -5.9, 0.0, 5.3, -2.6, 1.0, 6.1, lam)
	_b(st, -3.3, 0.0, 4.2, -2.6, 1.0, 5.3, lam)
	_b(st, -5.95, 1.0, 5.25, -2.55, 1.05, 6.15, Color(0.6, 0.4, 0.22))
	_b(st, -3.35, 1.0, 4.15, -2.55, 1.05, 5.3, Color(0.6, 0.4, 0.22))
	_blk(-6.0, 4.2, -2.6, 7.5)
	_b(st, -5.6, 1.05, 5.4, -5.1, 1.35, 5.9, Color(0.5, 0.5, 0.52))          # ocak
	_b(st, -5.5, 1.35, 5.5, -5.25, 1.6, 5.75, Color(0.75, 0.75, 0.78))       # çaydanlık alt
	_b(st, -5.45, 1.6, 5.55, -5.3, 1.75, 5.7, Color(0.8, 0.8, 0.82))         # demlik
	_b(st, -4.7, 1.05, 5.45, -4.35, 1.55, 5.8, Color(0.78, 0.55, 0.15))      # semaver
	_b(st, -4.62, 1.55, 5.53, -4.43, 1.65, 5.72, Color(0.7, 0.5, 0.12))
	for k2 in range(5):
		_cay(st, -3.9 + float(k2) * 0.13, 5.6)
	_b(st, -5.9, 1.5, 7.2, -3.0, 1.55, 7.45, lam)                              # raf
	for k3 in range(8):
		_b(st, -5.7 + float(k3) * 0.33, 1.55, 7.25, -5.6 + float(k3) * 0.33, 1.7, 7.4, Color(0.9, 0.9, 0.92))
	_tezgah = Vector2(-2.0, 4.6)
	_tezgah_ad = "Çay ocağı"
	_isci("cayci", -4.2, 6.6, 0.0, "dur")
	# TV
	_b(st, -0.4, 2.0, 7.38, 1.4, 2.95, 7.48, Color(0.08, 0.08, 0.08))
	_b(gl, -0.33, 2.06, 7.36, 1.33, 2.89, 7.38, Color(0.2, 0.55, 0.25))
	_b(gl, 0.3, 2.4, 7.355, 0.36, 2.46, 7.36, Color(0.95, 0.95, 0.95))
	# masalar
	var mc: Color = Color(0.58, 0.38, 0.2)
	var sc: Color = Color(0.5, 0.3, 0.16)
	_masa(st, 3.6, 4.4, 1.0, 1.0, mc, "nswe", "okey", false, sc, true)
	_masa(st, -4.2, 2.2, 1.0, 0.8, mc, "we", "tavla", false, sc, true)
	_masa(st, -1.0, 2.0, 0.8, 0.8, mc, "we", "", false, sc)
	_masa(st, 2.6, 1.6, 0.8, 0.8, mc, "ns", "", false, Color(0.25, 0.45, 0.3))
	_masa(st, 0.6, 5.8, 0.9, 0.8, mc, "nwe", "", false, sc)
	_masa(st, 5.0, 1.6, 0.8, 0.8, mc, "n", "", true, sc)
	# duvar süsleri
	_levha(st, "HESAP ÖDENMEDEN\nOKEY AÇILMAZ", 3.8, 2.1, 1.7, 0.6, Color(0.95, 0.94, 0.88), Color(0.15, 0.12, 0.1), 40)
	_levha(st, String(_v.get("n", "KIRAATHANE")).to_upper(), -1.5, 2.65, 3.0, 0.4, Color(0.55, 0.12, 0.1), Color(0.98, 0.92, 0.75), 44)
	_b(st, 5.96, 1.6, 2.5, 5.99, 2.4, 3.3, Color(0.85, 0.2, 0.18))                  # takım posteri
	_b(st, 5.95, 1.7, 2.6, 5.96, 2.3, 3.2, Color(0.95, 0.85, 0.2))
	_b(st, -5.99, 1.6, 2.6, -5.96, 2.2, 3.2, Color(0.3, 0.45, 0.6))                 # takvim
	_yazi("ÇAY 15 ₺\nOKEY MASA 20 ₺\nTOST 60 ₺", Vector3(-5.94, 1.9, 1.4), PI * 0.5, 36, Color(0.15, 0.12, 0.1))
	_b(st, -5.99, 1.55, 1.0, -5.96, 2.25, 1.8, Color(0.95, 0.94, 0.88))
	_b(gl, 2.9, 2.6, 7.44, 3.3, 3.0, 7.46, Color(0.95, 0.95, 0.9))                  # saat
	for lx in [-3.0, 0.5, 3.8]:
		for lz in [2.0, 5.0]:
			_lamba(st, gl, float(lx), float(lz), true, Color(0.95, 0.97, 1.0))
	_garson_kur("yaya_genc_1", [Vector2(-2.0, 4.9), Vector2(0.8, 3.4), Vector2(2.6, 4.4), Vector2(0.8, 3.4), Vector2(-2.4, 2.2), Vector2(0.8, 0.9), Vector2(2.6, 3.0)])


# Esnaf lokantası (lokanta_plan.jpg): 13 x 8 m; solda L benmari tezgâhı + aşçı, yanında kasa, sağ arkada ayran
# dolabı, ekose örtülü masalar. Duvarlarda omuz hizasına kadar mavi çini.
func _lokanta(st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_oda(st, gl, wn, -7.5, 5.5, 8.0, 3.1, Color(0.92, 0.9, 0.85), Color(0.86, 0.84, 0.78), Color(0.95, 0.9, 0.75), Color(0.3, 0.45, 0.75), 1.35, Color(0.95, 0.95, 0.92))
	for k in range(26):
		var cx: float = -7.5 + float(k) * 0.5
		_b(st, cx + 0.22, 0.2, 7.95, cx + 0.28, 1.3, 7.965, Color(0.92, 0.94, 0.98))   # çini derzleri
	_b(st, -7.5, 1.35, 7.95, 5.5, 1.42, 7.97, Color(0.15, 0.25, 0.55))
	# benmari: sol duvar boyunca + önde
	var inox: Color = Color(0.75, 0.77, 0.8)
	_b(st, -7.4, 0.0, 2.0, -6.6, 0.95, 6.5, inox)
	_b(st, -6.6, 0.0, 2.0, -2.6, 0.95, 2.8, inox)
	_blk(-7.5, 2.0, -2.6, 6.5)
	_blk(-7.5, 2.0, -6.6, 8.0)
	var yemek: Array = [Color(0.6, 0.3, 0.12), Color(0.93, 0.9, 0.8), Color(0.75, 0.35, 0.1), Color(0.45, 0.2, 0.25), Color(0.85, 0.6, 0.15), Color(0.55, 0.4, 0.18)]
	for k2 in range(7):
		var fx: float = -6.4 + float(k2) * 0.55
		_b(st, fx, 0.95, 2.1, fx + 0.48, 0.99, 2.7, yemek[k2 % yemek.size()])
	for k3 in range(6):
		var fz: float = 2.2 + float(k3) * 0.7
		_b(st, -7.3, 0.95, fz, -6.7, 0.99, fz + 0.6, yemek[(k3 + 2) % yemek.size()])
	_b(gl, -6.6, 1.5, 2.15, -2.6, 1.53, 2.65, Color(1.0, 0.85, 0.6))               # ısıtıcı lamba
	_b(st, -6.6, 1.25, 2.0, -2.6, 1.28, 2.05, Color(0.85, 0.92, 0.95))             # cam siperlik
	_b(st, -5.6, 0.95, 2.3, -5.2, 1.35, 2.7, Color(0.7, 0.7, 0.72))                # çorba kazanı
	_isci("yaya_esnaf_3", -4.6, 3.5, 0.0, "izgara")
	# kasa
	_b(st, -2.4, 0.0, 1.8, -1.6, 1.0, 3.2, Color(0.55, 0.36, 0.2))
	_blk(-2.4, 1.8, -1.6, 3.2)
	_b(st, -2.3, 1.0, 2.2, -1.8, 1.25, 2.6, Color(0.2, 0.2, 0.22))
	_isci("bakkal", -2.0, 3.7, 0.0, "kasa")
	_tezgah = Vector2(-4.0, 1.4)
	_tezgah_ad = "Benmari (günün yemekleri)"
	# ayran dolabı
	_b(st, 4.6, 0.0, 4.5, 5.45, 2.1, 7.5, Color(0.85, 0.87, 0.9))
	_b(gl, 4.58, 0.2, 4.6, 4.6, 2.0, 7.4, Color(0.85, 0.95, 1.0))
	_blk(4.6, 4.5, 5.5, 7.5)
	# ekose masalar
	var ortu: Color = Color(0.82, 0.25, 0.22)
	var sc: Color = Color(0.55, 0.34, 0.18)
	for mx in [-5.2, -2.6, 0.0, 2.6]:
		_masa(st, float(mx), 6.8, 1.0, 0.8, ortu, "nw" if float(mx) < -4.0 else "nwe", "", false, sc, false)
	_masa(st, 1.2, 4.4, 1.6, 0.8, ortu, "nse", "", false, sc, false)
	_masa(st, 2.2, 1.6, 0.8, 0.8, ortu, "we", "", false, sc, false)
	_masa(st, 4.3, 1.8, 0.8, 0.8, ortu, "nw", "", false, sc, false)
	_masa(st, -0.6, 4.2, 0.8, 0.8, ortu, "w", "", false, sc, false)
	for s in _seats:
		var mp: Vector2 = s["m"]
		_b(st, mp.x - 0.15, 0.75, mp.y - 0.1, mp.x + 0.15, 0.85, mp.y + 0.1, Color(0.85, 0.65, 0.35))   # ekmek sepeti
	_levha(st, "BEREKET", -1.0, 2.25, 2.0, 0.55, Color(0.95, 0.95, 0.98), Color(0.15, 0.25, 0.6), 56)
	_levha(st, String(_v.get("n", "LOKANTA")).to_upper(), 2.8, 2.6, 3.2, 0.4, Color(0.15, 0.25, 0.55), Color(0.98, 0.95, 0.85), 40)
	_yazi("ÇORBA 60 ₺\nKURU FASULYE 110 ₺\nPİLAV 50 ₺\nKARNIYARIK 150 ₺", Vector3(-7.44, 2.1, 6.9), PI * 0.5, 32, Color(0.15, 0.15, 0.2))
	_b(st, -7.49, 1.6, 6.3, -7.46, 2.6, 7.6, Color(0.98, 0.97, 0.92))
	for lx in [-4.0, -0.5, 3.0]:
		for lz in [2.2, 5.8]:
			_lamba(st, gl, float(lx), float(lz), true, Color(1.0, 0.95, 0.82))
	_garson_kur("yaya_genc_2", [Vector2(-3.2, 1.4), Vector2(-1.0, 5.6), Vector2(1.4, 5.7), Vector2(3.4, 3.0), Vector2(1.0, 3.0), Vector2(-3.0, 4.0)])


# Ocakbaşı (ocakbasi_plan.jpg): 14 x 10 m; arka ortada bakır davlumbazlı ızgara, etrafında U tezgâh (taburelerde
# müşteri), iki yanda 4'lük masalar, solda et dolabı. Taş duvar, bakır tepsiler, sıcak turuncu ışık.
func _ocakbasi(st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var tas: Color = Color(0.62, 0.52, 0.42)
	_oda(st, gl, wn, -7.0, 7.0, 10.0, 3.4, Color(0.55, 0.45, 0.36), Color(0.5, 0.41, 0.33), tas, Color(0.36, 0.22, 0.13), 1.0, Color(0.3, 0.2, 0.13), 0.8)
	for k in range(7):
		_b(st, -7.0, 3.1, 1.0 + float(k) * 1.4 - 0.13, 7.0, 3.4, 1.0 + float(k) * 1.4 + 0.13, Color(0.28, 0.17, 0.1))
	# taş derzleri (arka duvar)
	for row in range(6):
		for col in range(14):
			var off: float = 0.5 if row % 2 == 1 else 0.0
			var bx: float = -7.0 + float(col) + off
			if bx + 0.95 > 7.0:
				continue
			_b(st, bx + 0.03, 1.0 + float(row) * 0.38 + 0.02, 9.95, bx + 0.97, 1.0 + float(row) * 0.38 + 0.36, 9.97, tas.lerp(Color(0.7, 0.6, 0.5), float((row * 7 + col * 3) % 5) / 8.0))
	# ızgara + davlumbaz
	var ahsap: Color = Color(0.5, 0.3, 0.16)
	_b(st, -1.6, 0.0, 7.4, 1.6, 0.85, 8.4, Color(0.55, 0.55, 0.58))
	_b(gl, -1.45, 0.85, 7.5, 1.45, 0.88, 8.3, Color(1.0, 0.4, 0.08))
	for k2 in range(9):
		var sx: float = -1.3 + float(k2) * 0.32
		_b(st, sx - 0.015, 0.92, 7.45, sx + 0.015, 0.95, 8.35, Color(0.7, 0.7, 0.72))
		_b(st, sx - 0.04, 0.95, 7.7, sx + 0.04, 1.0, 8.1, Color(0.55, 0.25, 0.12))
	var bakir: Color = Color(0.78, 0.45, 0.22)
	_b(st, -1.9, 2.3, 7.1, 1.9, 2.5, 8.7, bakir)
	_b(st, -1.3, 2.5, 7.5, 1.3, 2.9, 8.3, bakir.darkened(0.1))
	_b(st, -0.5, 2.9, 7.7, 0.5, 3.4, 8.1, bakir.darkened(0.2))
	_isci("yaya_esnaf_2", -0.5, 8.9, 0.0, "izgara")
	_isci("yaya_esnaf_1", 0.9, 8.9, 0.0, "izgara")
	# U tezgâh
	_b(st, -3.4, 0.0, 5.0, 3.4, 1.0, 5.8, ahsap)
	_b(st, -3.4, 0.0, 5.8, -2.6, 1.0, 9.2, ahsap)
	_b(st, 2.6, 0.0, 5.8, 3.4, 1.0, 9.2, ahsap)
	_b(st, -3.45, 1.0, 4.95, 3.45, 1.05, 5.85, Color(0.62, 0.42, 0.25))
	_b(st, -3.45, 1.0, 5.85, -2.55, 1.05, 9.25, Color(0.62, 0.42, 0.25))
	_b(st, 2.55, 1.0, 5.85, 3.45, 1.05, 9.25, Color(0.62, 0.42, 0.25))
	_blk(-3.4, 5.0, 3.4, 10.0)
	for k3 in range(5):
		var tx: float = -2.4 + float(k3) * 1.2
		_sandalye(st, tx, 4.55, 0.0, true, Color(0.25, 0.2, 0.18))
		_blk(tx - 0.2, 4.35, tx + 0.2, 4.75)
		_seats.append({"p": Vector3(tx, 0.53, 4.5), "yaw": PI, "oyun": "", "m": Vector2(tx, 5.4), "ust": 1.05})
		_b(st, tx - 0.15, 1.05, 5.1, tx + 0.15, 1.07, 5.4, Color(0.95, 0.95, 0.92))
		_b(st, tx - 0.1, 1.07, 5.15, tx + 0.1, 1.1, 5.35, Color(0.7, 0.3, 0.12))
	_tezgah = Vector2(3.9, 5.0)
	_tezgah_ad = "Ocakbaşı tezgâhı"
	# et dolabı
	_b(st, -6.9, 0.0, 6.5, -5.9, 2.0, 9.2, Color(0.75, 0.75, 0.78))
	_b(gl, -5.91, 0.3, 6.6, -5.89, 1.9, 9.1, Color(0.95, 0.85, 0.85))
	_blk(-7.0, 6.5, -5.9, 9.2)
	# masalar
	var mc: Color = Color(0.45, 0.28, 0.15)
	var sc: Color = Color(0.2, 0.17, 0.15)
	_masa(st, -5.0, 2.0, 0.9, 1.4, mc, "we", "", false, sc, false)
	_masa(st, -5.0, 4.6, 0.9, 1.4, mc, "we", "", false, sc, false)
	_masa(st, 5.2, 2.0, 0.9, 1.4, mc, "we", "", false, sc, false)
	_masa(st, 5.2, 4.6, 0.9, 1.4, mc, "we", "", false, sc, false)
	_masa(st, 5.2, 7.4, 0.9, 1.4, mc, "we", "", false, sc, false)
	_masa(st, -2.2, 1.8, 0.9, 0.9, mc, "ns", "", false, sc, false)
	for s in _seats:
		var mp: Vector2 = s["m"]
		_b(st, mp.x - 0.18, 0.75, mp.y - 0.18, mp.x + 0.18, 0.77, mp.y + 0.18, Color(0.95, 0.94, 0.9))
		_b(st, mp.x - 0.12, 0.77, mp.y - 0.05, mp.x + 0.12, 0.8, mp.y + 0.05, Color(0.65, 0.28, 0.1))
	for wz in [2.0, 4.5, 7.0]:
		_b(st, -6.98, 1.7, float(wz) - 0.35, -6.95, 2.4, float(wz) + 0.35, bakir)        # duvar bakır tepsileri
		_b(st, 6.95, 1.7, float(wz) - 0.35, 6.98, 2.4, float(wz) + 0.35, bakir)
	_levha(st, String(_v.get("n", "OCAKBAŞI")).to_upper(), -4.6, 2.6, 3.4, 0.45, Color(0.3, 0.18, 0.1), Color(0.98, 0.82, 0.45), 44)
	_yazi("ADANA 280 ₺\nURFA 280 ₺\nCİĞER 160 ₺\nŞALGAM 30 ₺", Vector3(6.94, 2.1, 9.0), -PI * 0.5, 32, Color(0.98, 0.9, 0.7))
	_b(st, 6.96, 1.6, 8.3, 6.99, 2.6, 9.7, Color(0.2, 0.14, 0.1))
	for lx in [-4.5, 0.0, 4.5]:
		for lz in [2.5, 6.5]:
			_lamba(st, gl, float(lx), float(lz), false, Color(1.0, 0.65, 0.3))
	var izl: OmniLight3D = OmniLight3D.new()
	izl.position = Vector3(0.0, 1.4, 7.9)
	izl.omni_range = 4.0
	izl.light_color = Color(1.0, 0.45, 0.15)
	izl.light_energy = 1.6
	_root.add_child(izl)
	_garson_kur("yaya_genc_3", [Vector2(3.9, 5.0), Vector2(3.9, 2.0), Vector2(0.0, 3.0), Vector2(-3.6, 3.3), Vector2(-3.6, 1.2), Vector2(0.0, 3.0), Vector2(4.0, 6.4)])


# Börekçi / fırın (borekci_plan.jpg): 6 x 6.5 m; ortada L camekân vitrin (börek tepsileri, simit kuleleri), arka sağda
# taş fırın + fırıncı, cam kenarında ayakta masalar, kasa önünde kuyruk. Beyaz fayans, sıcak ışık.
func _borekci(st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_oda(st, gl, wn, -3.0, 3.0, 6.5, 3.0, Color(0.9, 0.88, 0.84), Color(0.84, 0.82, 0.78), Color(0.96, 0.95, 0.92), Color(0.75, 0.55, 0.3), 1.6, Color(0.95, 0.94, 0.9), 0.5)
	for k in range(12):
		_b(st, -3.0 + float(k) * 0.5 + 0.24, 0.1, 6.45, -3.0 + float(k) * 0.5 + 0.26, 1.6, 6.47, Color(0.8, 0.8, 0.78))
	_b(st, -3.0, 1.6, 6.45, 3.0, 1.75, 6.48, Color(0.2, 0.35, 0.6))                 # çini bordür
	# camekân vitrin (L): önde yatay + sağa dönen kol
	var ahsap: Color = Color(0.6, 0.4, 0.22)
	_b(st, -1.6, 0.0, 2.6, 1.0, 0.85, 3.3, ahsap)
	_b(st, 1.0, 0.0, 2.6, 1.7, 0.85, 4.2, ahsap)
	_b(wn, -1.55, 0.85, 2.62, 0.95, 1.3, 2.65, Color.WHITE)
	_b(st, -1.6, 1.3, 2.6, 1.0, 1.33, 3.3, Color(0.85, 0.9, 0.92))
	_blk(-1.6, 2.6, 1.7, 4.2)
	var hamur: Array = [Color(0.9, 0.7, 0.35), Color(0.85, 0.6, 0.28), Color(0.95, 0.8, 0.5), Color(0.75, 0.5, 0.22)]
	for k2 in range(5):
		var tx: float = -1.45 + float(k2) * 0.5
		_b(st, tx, 0.85, 2.7, tx + 0.42, 0.88, 3.2, Color(0.7, 0.7, 0.72))
		_b(st, tx + 0.03, 0.88, 2.73, tx + 0.39, 0.95, 3.17, hamur[k2 % hamur.size()])
	for k3 in range(4):
		_b(st, 1.15, 0.85 + float(k3) * 0.06, 3.5, 1.55, 0.9 + float(k3) * 0.06, 3.9, Color(0.72, 0.42, 0.18))   # simit kulesi
	_b(st, 1.4, 1.0, 1.8, 2.4, 1.05, 2.8, Color(0.92, 0.92, 0.9))                    # börek kesme masası (yuvarlak yerine)
	_b(st, 1.5, 0.0, 1.9, 2.3, 1.0, 2.7, Color(0.55, 0.55, 0.58))
	_b(st, 1.55, 1.05, 1.95, 2.25, 1.1, 2.65, Color(0.92, 0.72, 0.35))
	_blk(1.4, 1.8, 2.4, 2.8)
	_isci("yaya_teyze_1", 1.9, 3.15, 0.0, "izgara")
	# kasa
	_b(st, -2.9, 0.0, 3.6, -1.9, 1.0, 4.3, ahsap)
	_b(st, -2.6, 1.0, 3.8, -2.2, 1.2, 4.1, Color(0.2, 0.2, 0.22))
	_blk(-2.9, 3.6, -1.9, 4.3)
	_isci("bakkal", -2.4, 4.8, 0.0, "kasa")
	# taş fırın
	var tug: Color = Color(0.7, 0.35, 0.2)
	_b(st, 0.6, 0.0, 5.0, 2.95, 2.0, 6.45, tug)
	_b(st, 1.0, 2.0, 5.3, 2.6, 2.6, 6.4, tug.darkened(0.15))
	_b(gl, 1.3, 0.75, 4.98, 2.3, 1.35, 5.0, Color(1.0, 0.55, 0.15))
	_blk(0.6, 5.0, 3.0, 6.5)
	_isci("simitci", 1.8, 4.5, PI, "izgara")
	# raf: un çuvalları / ekmekler
	_b(st, -2.9, 1.8, 5.9, -0.2, 1.85, 6.4, ahsap)
	for k4 in range(5):
		_b(st, -2.8 + float(k4) * 0.52, 1.85, 6.0, -2.4 + float(k4) * 0.52, 2.2, 6.35, Color(0.85, 0.75, 0.55))
	# ayakta masalar (cam kenarı) — taburesiz
	for tz in [1.2, 2.2]:
		_b(st, -2.95, 1.05, float(tz) - 0.35, -2.4, 1.1, float(tz) + 0.35, ahsap)
		_cay(st, -2.65, float(tz))
	_blk(-3.0, 0.85, -2.4, 2.55)
	_tezgah = Vector2(-0.5, 2.0)
	_tezgah_ad = "Camekân (börek, simit, poğaça)"
	_levha(st, String(_v.get("n", "FIRIN")).to_upper(), -1.6, 2.5, 2.6, 0.4, Color(0.35, 0.22, 0.12), Color(0.98, 0.9, 0.7), 40)
	_yazi("SİMİT 15 ₺\nPOĞAÇA 20 ₺\nSU BÖREĞİ 90 ₺\nÇAY 15 ₺", Vector3(-2.94, 2.1, 5.2), PI * 0.5, 30, Color(0.95, 0.92, 0.85))
	_b(st, -2.99, 1.65, 4.6, -2.96, 2.55, 5.8, Color(0.15, 0.15, 0.15))
	_lamba(st, gl, -1.0, 2.0, false, Color(1.0, 0.85, 0.6))
	_lamba(st, gl, 1.2, 4.5, false, Color(1.0, 0.85, 0.6))
	_lamba(st, gl, -1.5, 4.8, false, Color(1.0, 0.85, 0.6))
	# kuyruk: ayakta müşteriler (kalabalık saatte 3, sakin saatte 1)
	var kuyruk: int = 3 if _yogun() > 0.5 else 1
	var kad: Array = ["yaya_teyze_3", "ogrenci", "yaya_esnaf_2"]
	for q in range(kuyruk):
		_isci(String(kad[q]), -0.9 + float(q) * 0.15, 2.05 - float(q) * 0.7, PI, "dur")

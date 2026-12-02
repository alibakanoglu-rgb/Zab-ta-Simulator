extends Node
# v141 F3f: Düşmanca pazarın semtinde şikâyet (F3e/esnaf_ihbar.gd'nin tersi).
# İtibarı "düşmanca" (≤ −3) bir pazarın semtinde (pazar alanının dışında) gezerken ara ara telsizden Amir arar:
# "Pazar esnafı seni şikâyet etmiş, dilekçe 3 sayfa." → bir "gönül alma" görevi açılır (Game.flags "pazar_gonul",
# kayda girer; pazar başına tek). Pazar kurulduğunda (hafta sonu 07-19, world3d/pazar3d.gd) o pazara gidip bir
# tezgâhın önünde E: çay iste (15 dk, enerji +3) ya da tezgâhtan alışveriş yap (40 ₺, enerji +4) → itibar +1,
# Esnaf +1, telsizden "dilekçe geri çekildi". Ya da "yine de denetle" (eski E davranışı). 7 oyun günü içinde
# gönül alınmazsa dilekçe müdürlüğe gider: Amir −1 (tek sefer).
# Bağlar: main.pazar_sikayet (main._ready add_child + setup), main._on_key E → key_e() pazar_esnaf'tan önce,
# main HUD → hud_prompt() pazar_esnaf ipucunun üstüne. Okur: w3d.pazar_tepki.itibar/_itibar_ekle/_vid,
# w3d.pazar_esnaf._near/_rec/_stalls/key_e.
# KAPATMA: ENABLED = false → şikâyet gelmez, tezgâhta E eskisi gibi doğrudan denetim açar.

const ENABLED: bool = true
const SEMT_PX: float = 2600.0               # pazar merkezine ~325 m: "pazarın semti" (esnaf_ihbar ile aynı)
const PAZAR_ICI_PX: float = 520.0
const ILK_SN: float = 45.0                  # semte girdikten sonra ilk şikâyete kadar
const ARA_SN: float = 240.0                 # iki şikâyet telsizi arası
const SURE_GUN: int = 7                     # gönül alma süresi (oyun günü)
const ALIS_TL: int = 40
const SAAT: Array = [8.0, 21.0]
const SIKAYET: Array = [
	"Evladım, %s esnafı seni şikâyet etmiş. Dilekçe 3 sayfa, kenarlarına domates resmi bile çizmişler.",
	"%s esnafından dilekçe geldi: 'Zabıta bizi sevmiyor' diye. Altında 41 imza var, ikisi aynı kişinin.",
	"Müdür beni çağırdı, %s pazarcıları seni anlatmış. 'Kaşları çatık geziyor' diyorlar. Bir git gönüllerini al.",
	"%s esnafı yine yazmış. Dilekçenin sonunda 'Saygılarımızla ama çok da değil' yazıyor. Bir çay iç de barışın.",
]
const SIKAYET_SON: Array = [
	" Hafta sonu pazar kurulunca uğra, bir tezgâhtan alışveriş yap ya da bir çay iç.",
	" Pazar kurulunca git; bir çay, iki laf, mesele kapanır.",
]
const HATIRLAT: Array = [
	"📻 Telsiz (Amir): \"%s dilekçesi hâlâ masamda duruyor. Çayı içtin mi?\"",
	"📻 Telsiz (Amir): \"%s esnafı ikinci dilekçeyi hazırlıyormuş. Bu sefer 5 sayfa. Uğra bir.\"",
]
const CAY: Array = [
	"\"Otur hele amirim.\" Esnaf önce yan baktı, sonra ince belli bardağı uzattı. İkinci çayda güldü bile.",
	"Tabureye oturdun. Esnaf \"Biz de ekmek parası peşindeyiz amirim\" dedi; sen de \"Biliyorum\" dedin. Çay tazeymiş.",
	"Çayı karıştırırken esnaf torununun fotoğrafını gösterdi. Dilekçeden söz eden olmadı; olmasına da gerek kalmadı.",
]
const ALIS: Array = [
	"\"Amirim, sana en iyisinden\" deyip poşete iki fazla koydu. Tartıya baktın; bu sefer lehine hileli.",
	"Alışverişi yaptın. Esnaf yan tezgâha bağırdı: \"Zabıta bizden aldı, haberin olsun!\" Bu, iyi bir şey.",
	"Poşeti uzatırken \"Bir dahakine tutanaktan önce selam ver amirim\" dedi. Anlaştınız.",
]
const BARIS: Array = [
	"📻 Telsiz (Amir): \"%s esnafı dilekçeyi geri çekmiş. Aferin, bak böyle olur.\"",
	"📻 Telsiz (Amir): \"%s esnafından aradılar, 'zabıtamız iyiymiş' diyorlar. Dilekçeyi çöpe attım, iyi ki attım.\"",
]

var main
var _t: float = 0.0
var _cd: float = 0.0
var _hatir_cd: float = 0.0
var _wp_bizim: bool = false
var _son_gun: Dictionary = {}               # vid → son şikâyet günü (günde bir)
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(m) -> void:
	main = m
	_rng.randomize()


func _gorevler() -> Dictionary:
	var d = Game.flags.get("pazar_gonul", {})
	if not (d is Dictionary):
		d = {}
		Game.flags["pazar_gonul"] = d
	return d


func _pazar_ad(vid: int) -> String:
	return String(Game.by_id.get(vid, {}).get("n", "Pazar")).replace(" (pazar simülatörü)", "")


func _itibar(vid: int) -> int:
	var d = Game.flags.get("pazar_itibar", {})
	if not (d is Dictionary):
		return 0
	return int((d as Dictionary).get(str(vid), 0))


# İtibarı ≤ −3 olan, oyuncunun semtinde (ama içinde değil) en yakın pazar: [vid, merkez px] ya da [].
func _pazar_yakin(me: Vector2) -> Array:
	var d = Game.flags.get("pazar_itibar", {})
	if not (d is Dictionary):
		return []
	var best: Array = []
	var bd: float = SEMT_PX
	for k in (d as Dictionary).keys():
		if int((d as Dictionary)[k]) > -3:
			continue
		var vid: int = int(str(k))
		if not Game.by_id.has(vid):
			continue
		var c: Vector2 = Game.pos_of(vid)
		var dist: float = c.distance_to(me)
		if dist < bd:
			bd = dist
			best = [vid, c]
	if best.is_empty() or bd < PAZAR_ICI_PX:
		return []
	return best


func _mesgul() -> bool:
	if main.tram.riding or main.vapur.riding or main.dolmus.riding or main.otobus.riding or main.metrobus.riding or main.taksi.riding:
		return true
	return main.menu.active or main.phone.active or main.pazar.active


func _sikayet(vid: int) -> void:
	var g: Dictionary = _gorevler()
	g[str(vid)] = Game.day
	var ad: String = _pazar_ad(vid)
	var s: String = String(SIKAYET[_rng.randi() % SIKAYET.size()]) % ad
	s += String(SIKAYET_SON[_rng.randi() % SIKAYET_SON.size()])
	main._on_toast("📻 Telsiz (Amir): \"%s\"" % s)
	Sfx.play("tik", -4.0)
	if main.phone.waypoint == null:
		main.phone.waypoint = Game.pos_of(vid)
		main.phone.waypoint_name = "Gönül alma: " + ad
		_wp_bizim = true
	Game.stat("pazar_sikayet")


func _wp_temizle() -> void:
	if _wp_bizim and main.phone.waypoint != null and String(main.phone.waypoint_name).begins_with("Gönül alma"):
		main.phone.waypoint = null
		main.phone.waypoint_name = ""
	_wp_bizim = false


# Şu an önünde durulan tezgâh gönül alınacak pazarda mı? [vid, si, rec] ya da [].
func _burada() -> Array:
	var w = main.w3d
	if w == null or w.pazar_esnaf == null or w.pazar_tepki == null:
		return []
	if int(w.pazar_esnaf._near) < 0 or bool(main.car.driving):
		return []
	var vid: int = int(w.pazar_tepki._vid())
	if vid < 0 or not _gorevler().has(str(vid)):
		return []
	var si: int = int(w.pazar_esnaf._near)
	var rec: Dictionary = w.pazar_esnaf._rec(si)
	if rec.is_empty() or bool(rec.get("kacti", false)):
		return []
	return [vid, si, rec]


func key_e() -> bool:
	if not ENABLED or main == null:
		return false
	var b: Array = _burada()
	if b.is_empty():
		return false
	var vid: int = int(b[0])
	var rec: Dictionary = b[2]
	var es: String = String(rec.get("esnaf", "Esnaf"))
	var ur: String = String(rec.get("urun", "sebze"))
	main.menu.open("%s · gönül alma (dilekçe: %s) — Cüzdan: %s ₺" % [es, _pazar_ad(vid), Game.fmt(Game.money)], [
		{"t": "Bir çay iste, iki laf et (15 dk) — enerji +3", "cb": _gonul.bind(vid, int(b[1]), 0)},
		{"t": "Tezgâhtan %s al (%d ₺) — enerji +4" % [ur.to_lower(), ALIS_TL], "cb": _gonul.bind(vid, int(b[1]), 1)},
		{"t": "Yine de denetle", "cb": _denetle},
		{"t": "Vazgeç", "cb": func() -> void: pass},
	])
	return true


func _denetle() -> void:
	var w = main.w3d
	if w != null and w.pazar_esnaf != null:
		w.pazar_esnaf.key_e()


func _gonul(vid: int, si: int, tur: int) -> void:
	var w = main.w3d
	if w == null or w.pazar_tepki == null:
		return
	if tur == 1:
		if Game.money < ALIS_TL:
			main._on_toast("Cüzdan boş çıktı. Esnaf \"Bırak amirim, sonra verirsin\" dedi; dilekçe yerinde duruyor ama buz biraz eridi.")
			return
		Game.money -= ALIS_TL
		Game.stat("harcama", ALIS_TL)
		Game.energy = mini(100, Game.energy + 4)
		main._on_toast(String(ALIS[_rng.randi() % ALIS.size()]))
	else:
		Game.advance_minutes(15)
		Game.energy = mini(100, Game.energy + 3)
		main._on_toast(String(CAY[_rng.randi() % CAY.size()]))
	w.pazar_tepki._itibar_ekle(vid, 1)
	Game.apply_fx({"esnaf": 1})
	_gorevler().erase(str(vid))
	_wp_temizle()
	Game.stat("gonul_alma")
	var st: Array = w.pazar_esnaf._stalls() if w.pazar_esnaf != null else []
	if si >= 0 and si < st.size():
		var p: Vector3 = (st[si] as Array)[0]
		main.bubbles.say(Vector2(p.x, p.z) * 8.0, "Eyvallah amirim, küslük bitti!")
	var son: String = String(BARIS[_rng.randi() % BARIS.size()]) % _pazar_ad(vid)
	main._on_toast("%s (Pazar itibarı +1, Esnaf +1; şimdi %d)" % [son, _itibar(vid)])


func hud_prompt() -> Dictionary:
	if not ENABLED or main == null:
		return {}
	var b: Array = _burada()
	if b.is_empty():
		return {}
	var rec: Dictionary = b[2]
	return {"prompt": "Gönül alma · " + String(rec.get("esnaf", "")), "prompt_sub": "Dilekçe 3 sayfa · E: çay iç / alışveriş / denetle", "prompt_key": "E"}


func _sure_kontrol() -> void:
	var g: Dictionary = _gorevler()
	for k in g.keys():
		if Game.day - int(g[k]) < SURE_GUN:
			continue
		g.erase(k)
		Game.apply_fx({"amir": -1})
		main._on_toast("📻 Telsiz (Amir): \"%s dilekçesi müdürlüğe gitti, cevap yazmak bana kaldı. Hiç hoş olmadı.\" (Amir −1)" % _pazar_ad(int(str(k))))
		_wp_temizle()
		return


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	_cd -= delta
	_hatir_cd -= delta
	if _cd > 0.0:
		return
	_cd = 0.5                                       # yarım saniyede bir bak
	_sure_kontrol()
	var h: float = Game.hour()
	if h < float(SAAT[0]) or h >= float(SAAT[1]) or _mesgul():
		return
	var me: Vector2 = main.player.position
	var pz: Array = _pazar_yakin(me)
	if pz.is_empty():
		_t = 0.0
		return
	_t += 0.5
	if _t < ILK_SN:
		return
	var vid: int = int(pz[0])
	var g: Dictionary = _gorevler()
	if g.has(str(vid)):
		# açık dilekçe var: ara ara hatırlat
		if _hatir_cd <= 0.0:
			_hatir_cd = ARA_SN * 2.0
			_t = 0.0
			main._on_toast(String(HATIRLAT[_rng.randi() % HATIRLAT.size()]) % _pazar_ad(vid))
		return
	if _hatir_cd > 0.0 or int(_son_gun.get(vid, -1)) == Game.day:
		return
	_son_gun[vid] = Game.day
	_sikayet(vid)
	_hatir_cd = ARA_SN
	_t = 0.0

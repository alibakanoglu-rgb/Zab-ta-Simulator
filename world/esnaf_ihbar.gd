extends Node
# v139 F3e: Pazar dışı esnaf ihbarı — itibarı yüksek ("güler yüzlü", ≥3) bir pazarın semtinde (pazar alanının dışında)
# gezerken o pazarın esnafı ara ara telsizden kaldırım işgali ihbar eder: pazarın çevresindeki bir kaldırıma
# devriye işgal nesnesi (sandalye/masa/tezgâh/kasa/tabela, data/devriye.json kinds) konur, üstünde turuncu "!"
# yanar, telefon işareti boşsa oraya düşer. Q (uyarı) ya da E (topla) ile müdahale edersen pazarın itibarı +1, Amir +1.
# Yetişemezsen nesne sahibince toplanır (ceza yok). main.esnaf_ihbar (main._ready'de add_child + setup).
# Bağlar: main.patrol.items (nesneyi ekler; 3D katman world3d._update_items imzası değişince çizer),
# w3d.pazar_tepki.itibar/_itibar_ekle, w3d.pazar3d._cur (pazarın içindeyken ihbar yok; o iş pazar_itibar3d'de).
# KAPATMA: ENABLED = false → ihbar gelmez (daha önce eklenen nesneler o gün devriye nesnesi olarak kalır).

const ENABLED: bool = true
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const SEMT_PX: float = 2600.0               # pazar merkezine ~325 m: "pazarın semti"
const PAZAR_ICI_PX: float = 520.0           # bu kadar yakında pazarın içi sayılır (orada pazar_itibar3d ihbarı var)
const ILK_SN: float = 35.0                  # semte girdikten sonra ilk ihbara kadar
const ARA_SN: float = 210.0                 # iki ihbar arası
const SURE_SN: float = 300.0                # müdahale süresi (gerçek saniye, ~5 dk)
const GUNLUK: int = 2                       # pazar başına günde en fazla
const HAVUZ: int = 6                        # eklenen nesne sınırı (eskisi yeniden kullanılır)
const SAAT: Array = [8.0, 21.0]
const IHBAR: Array = [
	"Amirim, %s tarafında kaldırımı %s kaplamış, yayalar yola iniyor. Benden duymuş olma.",
	"Amirim, %s önünde biri %s koymuş, bebek arabası geçemiyor. Ben söylemedim ama!",
	"Zabıta bey, %s yakınında %s var; sabahtan beri orada. Pazardakiler selam söyledi.",
	"Amirim, %s köşesine %s koymuşlar. Bizim pazara laf geliyor, bir el atar mısın?",
]
const TAMAM: Array = [
	"Telsiz: \"Eyvallah amirim, o kaldırım açıldı! Pazarda adın iyiye çıktı.\"",
	"Telsiz: \"Gördük amirim, helal olsun. Cumartesi çayımız senden değil, bizden.\"",
	"Telsiz: \"Sağ ol amirim! Teyzeler bebek arabasıyla geçti, sana dua ettiler.\"",
]

var main
var _t: float = 0.0                         # semtte geçen süre (ihbar sayacı)
var _cd: float = 0.0                        # iki ihbar arası bekleme
var _aktif: int = -1                        # patrol.items sırası (−1 yok)
var _aktif_vid: int = -1
var _aktif_t: float = 0.0
var _aktif_ad: String = ""
var _wp_bizim: bool = false
var _gunluk: Dictionary = {}                # "gün|vid" → sayı
var _bizim: Array = []                      # eklediğimiz nesnelerin sırası (havuz)
var _bolge: String = ""
var _n_items: int = -1
var _isaret: Label3D
var _saat: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(m) -> void:
	main = m
	_rng.randomize()


func _isaret_kur() -> void:
	if _isaret != null or main == null or main.w3d == null:
		return
	_isaret = Label3D.new()
	_isaret.font = FONT
	_isaret.font_size = 120
	_isaret.pixel_size = 0.006
	_isaret.text = "!"
	_isaret.modulate = Color(1.0, 0.55, 0.08)
	_isaret.outline_size = 18
	_isaret.outline_modulate = Color(0.15, 0.08, 0.02)
	_isaret.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_isaret.no_depth_test = true
	_isaret.visible = false
	main.w3d.add_child(_isaret)


# İtibarı ≥3 olan ve oyuncunun semtinde (ama içinde değil) olan en yakın pazar: [vid, merkez px] ya da [].
func _pazar_yakin(me: Vector2) -> Array:
	var d = Game.flags.get("pazar_itibar", {})
	if not (d is Dictionary):
		return []
	var best: Array = []
	var bd: float = SEMT_PX
	for k in (d as Dictionary).keys():
		if int((d as Dictionary)[k]) < 3:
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


func _pazar_ici() -> bool:
	var w = main.w3d
	return w != null and w.pazar3d != null and int(w.pazar3d._cur) >= 0


func _mesgul() -> bool:
	if main.tram.riding or main.vapur.riding or main.dolmus.riding or main.otobus.riding or main.metrobus.riding or main.taksi.riding:
		return true
	return main.menu.active or main.phone.active or main.pazar.active


# Pazarın çevresinde (6-13 karo) yürünebilir kaldırım/meydan noktası; oyuncudan en az ~25 m ötede.
func _yer_bul(c: Vector2, me: Vector2) -> Vector2:
	var tile: float = 48.0
	for deneme in 60:
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(6.0, 13.0) * tile
		var q: Vector2 = c + Vector2.from_angle(a) * r
		q = Vector2(floorf(q.x / tile) * tile + tile * 0.5, floorf(q.y / tile) * tile + tile * 0.5)
		var tt: int = Game.tile_type(q)
		if tt != 1 and tt != 2:
			continue
		var yolkomsu: bool = false
		for dv in [Vector2(tile, 0), Vector2(-tile, 0), Vector2(0, tile), Vector2(0, -tile)]:
			if Game.tile_type(q + Vector2(dv)) == 5:
				yolkomsu = true
				q += Vector2(dv) * 0.32          # kaldırımın yol tarafına yakın
				break
		if not yolkomsu and deneme < 40:
			continue
		if q.distance_to(me) < 200.0 or not main._fits(q):
			continue
		return q
	return Vector2.INF


func _yer_adi(p: Vector2, haric: int) -> String:
	var best: float = 1e18
	var ad: String = "pazarın arka sokağı"
	for v in Game.venues:
		var vd: Dictionary = v
		if int(vd.get("id", -1)) == haric:
			continue
		var nm: String = String(vd.get("n", ""))
		if nm == "" or nm.begins_with("Devriye"):
			continue
		var d: float = Game.venue_pos(vd).distance_squared_to(p)
		if d < best:
			best = d
			ad = nm
	return ad


func _ihbar_ver(vid: int, c: Vector2, me: Vector2) -> bool:
	var pt = main.patrol
	if pt.kinds.is_empty():
		return false
	var q: Vector2 = _yer_bul(c, me)
	if q == Vector2.INF:
		return false
	var ki: int = _rng.randi() % pt.kinds.size()
	var k: Dictionary = pt.kinds[ki]
	var it: Dictionary = {"pos": q, "kind": String(k["n"]), "icon": int(k.get("icon", mini(ki, 4))), "color": Color(String(k["c"])),
		"lines": k.get("lines", []), "spot": -1000 - vid, "state": 0, "ihbar": true}
	var idx: int = -1
	if _bizim.size() >= HAVUZ:
		idx = int(_bizim.pop_front())
		if idx >= 0 and idx < pt.items.size():
			pt.items[idx] = it
		else:
			idx = -1
	if idx < 0:
		pt.items.append(it)
		idx = pt.items.size() - 1
	_bizim.append(idx)
	_n_items = pt.items.size()
	pt.queue_redraw()
	_aktif = idx
	_aktif_vid = vid
	_aktif_t = SURE_SN
	_aktif_ad = String(k["n"])
	var gk: String = "%d|%d" % [Game.day, vid]
	_gunluk[gk] = int(_gunluk.get(gk, 0)) + 1
	var pazar_ad: String = String(Game.by_id[vid].get("n", "Pazar")).replace(" (pazar simülatörü)", "")
	var yer: String = _yer_adi(q, vid)
	var soz: String = String(IHBAR[_rng.randi() % IHBAR.size()]) % [yer, _aktif_ad.to_lower()]
	main._on_toast("📻 Telsiz (%s esnafı): \"%s\" — turuncu ! ile işaretli, ~5 dk içinde Q/E." % [pazar_ad, soz])
	Sfx.play("tik", -4.0)
	if main.phone.waypoint == null:
		main.phone.waypoint = q
		main.phone.waypoint_name = "Esnaf ihbarı: " + _aktif_ad
		_wp_bizim = true
	else:
		_wp_bizim = false
	Game.stat("esnaf_ihbar")
	return true


func _bitir() -> void:
	if _wp_bizim and main.phone.waypoint != null and String(main.phone.waypoint_name).begins_with("Esnaf ihbarı"):
		main.phone.waypoint = null
		main.phone.waypoint_name = ""
	_wp_bizim = false
	_aktif = -1
	_aktif_vid = -1
	if _isaret != null:
		_isaret.visible = false


func _sifirla() -> void:
	_bizim.clear()
	_t = 0.0
	_bitir()


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	_isaret_kur()
	_saat += delta
	var pt = main.patrol
	if Game.region != _bolge or (_n_items >= 0 and pt.items.size() < _n_items):
		_bolge = Game.region                     # bölge değişti / devriye yeniden kuruldu: sıralar geçersiz
		_n_items = pt.items.size()
		_sifirla()
	_n_items = pt.items.size()
	if _aktif >= 0:
		if _aktif >= pt.items.size() or not bool((pt.items[_aktif] as Dictionary).get("ihbar", false)):
			_bitir()
			return
		var it: Dictionary = pt.items[_aktif]
		if int(it["state"]) != 0:
			var tepki = main.w3d.pazar_tepki if main.w3d != null else null
			if tepki != null and tepki.has_method("_itibar_ekle"):
				tepki._itibar_ekle(_aktif_vid, 1)
			Game.apply_fx({"amir": 1})
			main._on_toast("%s %s esnafı memnun: pazar itibarı +1, Amir +1." % [String(TAMAM[_rng.randi() % TAMAM.size()]),
				String(Game.by_id.get(_aktif_vid, {}).get("n", "Pazar")).replace(" (pazar simülatörü)", "")])
			_bitir()
			return
		_aktif_t -= delta
		if _aktif_t <= 0.0:
			it["state"] = 2
			pt.queue_redraw()
			main._on_toast("📻 Telsiz: \"Amirim, %s sahibi kendisi topladı; 'zabıta yetişemedi' diye söylendi.\" Olsun, bir dahakine." % _aktif_ad.to_lower())
			_bitir()
			return
		if _isaret != null:
			var ip: Vector2 = it["pos"]
			var w3: Vector3 = main.w3d.p3(ip, 1.9 + sin(_saat * 3.0) * 0.12)
			_isaret.position = w3
			_isaret.visible = true
		return
	_cd -= delta
	var h: float = Game.hour()
	if _cd > 0.0 or h < float(SAAT[0]) or h >= float(SAAT[1]) or _mesgul() or _pazar_ici():
		return
	var me: Vector2 = main.player.position
	var pz: Array = _pazar_yakin(me)
	if pz.is_empty():
		_t = 0.0
		return
	_t += delta
	if _t < ILK_SN:
		return
	var vid: int = int(pz[0])
	if int(_gunluk.get("%d|%d" % [Game.day, vid], 0)) >= GUNLUK:
		return
	if _ihbar_ver(vid, pz[1], me):
		_cd = ARA_SN
		_t = 0.0
	else:
		_cd = 20.0                                   # yer bulunamadı: biraz sonra yine dene

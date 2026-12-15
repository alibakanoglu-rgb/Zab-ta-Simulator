extends Node
# v434 E6: Envanter (I tuşu). Genel seçenek menüsüyle (ui/menu_panel.gd) açılır; 1-9 ile seç.
#  * Ekipman: düdük (çal: 15 m içindeki kalabalık dağılır, işgalci "tamam gidiyoruz" der), telsiz (merkezi ara: açık ihbar
#    ya da merkezin günlük lafı), tutanak defteri (sayfa sayısı; bugünün özeti). Defter her ceza/tutanakta bir sayfa
#    azalır, amirlikte yenilenir.
#  * Yiyecek: her sabah annen çantana poğaça koyar (en çok 3), su şişesi (en çok 2). Ye (enerji) ya da en yakın kişiye ver.
#  * El konan mallar: işgalde el koyduğun her mal (tür adıyla) emanete girer. Zabıta amirliği / belediye binasının
#    40 m yakınında "Teslim et" (her 3 parça amir +1, defter yenilenir); "İhtiyaç sahibine ver" (vicdan +2, amir -2);
#    "Çöpe at" (amir -1, vicdan -1).
# Durum Game.flags["env1"] sözlüğünde, kayıtla birlikte saklanır. Bağlantı: main.gd (değişken, setup, I tuşu).
# KAPATMA: ENABLED = false → I tuşu bir şey yapmaz, sayaçlar eskisi gibi.

const ENABLED: bool = true
const ANAHTAR: String = "env1"
const TESLIM_PX: float = 320.0       # 40 m
const DUDUK_PX: float = 120.0        # 15 m
const DEFTER: int = 30
const YIYECEK: Dictionary = {
	"Annemin poğaçası": {"en": 10, "max": 3, "ver": "Ellerine sağlık, annene selam söyle!"},
	"Su şişesi": {"en": 3, "max": 3, "ver": "Sağ ol amirim, bu sıcakta ilaç gibi geldi."},
	"Ayran": {"en": 6, "max": 3, "ver": "Ayran mı? Amirim sen adamın dilinden anlıyorsun."},       # v436 marketten
	"Paketli kek": {"en": 8, "max": 3, "ver": "Kek! Çocuklara götürürüm, sağ ol."},
	"Gofret": {"en": 5, "max": 4, "ver": "Gofret mi? Bizim zamanımızda bunun kuponu çıkardı!"},
	"Simit": {"en": 4, "max": 3, "ver": "Simit mi? Çayı da sen mi ısmarlıyorsun amirim?"},          # v472 simitçiden
	"Açma": {"en": 5, "max": 2, "ver": "Açma hâlâ sıcak, eline sağlık amirim."},
}
const TELSIZ: Array = [
	"Merkez: \"Anlaşıldı. Bölgende sakinlik var, çayını iç, tamam.\"",
	"Merkez: \"Amir Rıza soruyor: tutanak defterini yine evde mi unuttun? Tamam.\"",
	"Merkez: \"Hat meşgul... (arkada çay kaşığı sesi) ...tamam, dinliyoruz.\"",
	"Merkez: \"Eminönü'nde güvercinler yine iskeleyi işgal etmiş, ama onlara ceza yazamıyoruz. Tamam.\"",
]

var main = null
var _sayac: float = 0.0
var _son_ceza: int = -1
var _duduk_cd: float = 0.0


func setup(m) -> void:
	main = m


func _d() -> Dictionary:
	var v = Game.flags.get(ANAHTAR, null)
	if typeof(v) != TYPE_DICTIONARY:
		v = {"emanet": {}, "yiyecek": {"Annemin poğaçası": 1, "Su şişesi": 2}, "defter": DEFTER, "gun": int(Game.day)}
		Game.flags[ANAHTAR] = v
	return v


func _process(delta: float) -> void:
	if not ENABLED or main == null:
		return
	_duduk_cd -= delta
	_sayac += delta
	if _sayac < 0.5:
		return
	_sayac = 0.0
	var d: Dictionary = _d()
	# her sabah poğaça + su
	if int(d.get("gun", 0)) != int(Game.day):
		d["gun"] = int(Game.day)
		var y: Dictionary = d["yiyecek"]
		y["Annemin poğaçası"] = mini(int(y.get("Annemin poğaçası", 0)) + 1, 3)
		y["Su şişesi"] = 2
		Game.toast.emit("Annen çantana poğaça koymuş. (I: envanter)")
	# el konan mallar emanete
	for it in main.patrol.items:
		if int(it["state"]) == 2 and not it.has("env"):
			it["env"] = true
			var e: Dictionary = d["emanet"]
			var k: String = String(it["kind"])
			e[k] = int(e.get(k, 0)) + 1
	# tutanak defteri: her ceza / tutanak bir sayfa
	var cz: int = int(Game.totals.get("ceza", 0)) + int(Game.totals.get("tutanak", 0))
	if _son_ceza >= 0 and cz > _son_ceza:
		d["defter"] = maxi(0, int(d.get("defter", DEFTER)) - (cz - _son_ceza))
		if int(d["defter"]) == 0:
			Game.toast.emit("Tutanak defterin bitti! Amirliğe uğrayıp yenisini al (I → El konan mallar → Teslim et).")
	_son_ceza = cz


func ac() -> void:
	if not ENABLED or main == null or main.menu.active:
		return
	var d: Dictionary = _d()
	var o: Array = []
	o.append({"t": "Düdük — çal (yakındaki kalabalık dağılır)", "cb": _duduk})
	o.append({"t": "Telsiz — merkezi ara", "cb": _telsiz})
	o.append({"t": "Tutanak defteri (%d sayfa) — bugünün özeti" % int(d.get("defter", DEFTER)), "cb": _defter})
	var y: Dictionary = d["yiyecek"]
	for ad in y:
		if int(y[ad]) > 0:
			o.append({"t": "%s ×%d — ye / ver" % [String(ad), int(y[ad])], "cb": _yiyecek_menu.bind(String(ad))})
	var e: Dictionary = d["emanet"]
	var n: int = _emanet_say(e)
	if n > 0:
		o.append({"t": "El konan mallar: %d parça (%s)" % [n, _emanet_yazi(e)], "cb": _emanet_menu})
	else:
		o.append({"t": "El konan mallar: yok", "cb": _bilgi.bind("Emanette mal yok. İşgalde el koyduğun mallar buraya gelir.")})
	main.menu.open("Envanter — Cüzdan %s ₺ · Enerji %d/100" % [Game.fmt(Game.money), Game.energy], o)


# v436: marketten alınan yiyecek envantere girer; doluysa false.
func ekle(ad: String, n: int) -> bool:
	if not ENABLED:
		return true
	var y: Dictionary = _d()["yiyecek"]
	var mx: int = int((YIYECEK.get(ad, {}) as Dictionary).get("max", 5))
	if int(y.get(ad, 0)) + n > mx:
		return false
	y[ad] = int(y.get(ad, 0)) + n
	return true


func _bilgi(t: String) -> void:
	Game.toast.emit(t)


func _emanet_say(e: Dictionary) -> int:
	var n: int = 0
	for k in e:
		n += int(e[k])
	return n


func _emanet_yazi(e: Dictionary) -> String:
	var parca: Array = []
	for k in e:
		if int(e[k]) > 0:
			parca.append("%s ×%d" % [String(k), int(e[k])])
		if parca.size() >= 3:
			parca.append("...")
			break
	return ", ".join(PackedStringArray(parca))


func _duduk() -> void:
	if _duduk_cd > 0.0:
		return
	_duduk_cd = 3.0
	Sfx.play("duduk", -2.0)
	var me: Vector2 = main.player.position
	var en: int = -1
	var en_d: float = DUDUK_PX
	for i in main.npcs.peds.size():
		var ped: Dictionary = main.npcs.peds[i]
		if ped.has("cross") or ped.has("wait"):
			continue
		var dv: Vector2 = Vector2(ped["p"]) - me
		var l: float = dv.length()
		if l < DUDUK_PX:
			ped.erase("dk")
			ped["v"] = (dv / l if l > 0.1 else Vector2.RIGHT) * 26.0
			ped["t"] = 2.5
			if l < en_d:
				en_d = l
				en = i
	if en >= 0:
		var laf: Array = ["Tamam tamam, gidiyoruz!", "Ne oldu ya, maç mı başladı?", "Kulağım sağır oldu amirim!", "Dağılın dağılın, zabıta geldi!"]
		main.bubbles.say(main.npcs.peds[en]["p"], String(laf[randi() % laf.size()]))
	Game.toast.emit("Düdüğü öttürdün; çevredekiler dağıldı.")


func _telsiz() -> void:
	Sfx.play("tik", -8.0, 1.4)
	if not Game.ihbar.is_empty():
		Game.toast.emit("Merkez: \"%s ihbarı hâlâ açık, ekip bekleniyor. Tamam.\"" % String(Game.ihbar.get("ad", "Açık")))
		return
	Game.toast.emit(String(TELSIZ[randi() % TELSIZ.size()]))


func _defter() -> void:
	var s: Dictionary = Game.day_stats
	Game.toast.emit("Bugün: %d sözlü uyarı, %d ceza, %d el koyma, %d denetim. Defterde %d sayfa kaldı." % [
		int(s.get("uyari", 0)), int(s.get("ceza", 0)), int(s.get("topla", 0)), int(s.get("denetim", 0)),
		int(_d().get("defter", DEFTER))])


func _yiyecek_menu(ad: String) -> void:
	main.menu.open(ad, [
		{"t": "Ye / iç", "cb": _ye.bind(ad)},
		{"t": "En yakındaki kişiye ver", "cb": _ver.bind(ad)},
		{"t": "Geri", "cb": ac},
	])


func _ye(ad: String) -> void:
	var y: Dictionary = _d()["yiyecek"]
	if int(y.get(ad, 0)) <= 0:
		return
	y[ad] = int(y[ad]) - 1
	var en: int = int((YIYECEK.get(ad, {}) as Dictionary).get("en", 5))
	Game.energy = mini(100, Game.energy + en)
	Game.stats_changed.emit()
	Game.toast.emit("%s bitti. (Enerji +%d)" % [ad, en])


func _ver(ad: String) -> void:
	var y: Dictionary = _d()["yiyecek"]
	if int(y.get(ad, 0)) <= 0:
		return
	var i: int = main.npcs.find_near(main.player.position, 40.0)
	if i < 0:
		Game.toast.emit("Yakında verecek kimse yok (5 m içinde biri olmalı).")
		return
	y[ad] = int(y[ad]) - 1
	Game.vicdan += 1
	Game.stats_changed.emit()
	main.bubbles.say(main.npcs.peds[i]["p"], String((YIYECEK.get(ad, {}) as Dictionary).get("ver", "Sağ ol!")))
	Game.toast.emit("%s verdin. (Vicdan +1)" % ad)


func _amirlik_yakin() -> bool:
	var me: Vector2 = main.player.position
	for v in Game.venues:
		var n: String = String(v.get("n", ""))
		if n.contains("Zabıta Amirliği") or n.contains("Belediyesi"):
			if Game.venue_pos(v).distance_to(me) < TESLIM_PX:
				return true
	return false


func _emanet_menu() -> void:
	var o: Array = []
	if _amirlik_yakin():
		o.append({"t": "Amirliğe tutanakla teslim et", "cb": _teslim})
	else:
		o.append({"t": "Teslim et (zabıta amirliği ya da belediyenin 40 m yakınında)", "cb": _bilgi.bind("Teslim için en yakın Zabıta Amirliği'ne ya da Belediye binasına git (M haritası).")})
	o.append({"t": "İhtiyaç sahibine ver (vicdan +2, amir -2)", "cb": _bagisla})
	o.append({"t": "Çöpe at (amir -1, vicdan -1)", "cb": _cope})
	o.append({"t": "Geri", "cb": ac})
	main.menu.open("El konan mallar: %s" % _emanet_yazi(_d()["emanet"]), o)


func _teslim() -> void:
	var d: Dictionary = _d()
	var n: int = _emanet_say(d["emanet"])
	if n <= 0:
		return
	d["emanet"] = {}
	d["defter"] = DEFTER
	var bonus: int = int(n / 3.0)
	Game.amir += bonus
	Game.stat("teslim", n)
	Game.stats_changed.emit()
	Sfx.play("topla", -4.0)
	Game.toast.emit("%d parça mal tutanakla depoya teslim edildi, defterin yenilendi. Depocu: \"Bu çorapları kim giyecek amirim?\" (Amir +%d)" % [n, bonus])


func _bagisla() -> void:
	var d: Dictionary = _d()
	var n: int = _emanet_say(d["emanet"])
	if n <= 0:
		return
	d["emanet"] = {}
	Game.vicdan += 2
	Game.amir -= 2
	Game.stats_changed.emit()
	Game.toast.emit("%d parça malı köşedeki ihtiyaç sahibine verdin. Gönlün rahat, tutanak defterin karışık. (Vicdan +2, Amir -2)" % n)


func _cope() -> void:
	var d: Dictionary = _d()
	var n: int = _emanet_say(d["emanet"])
	if n <= 0:
		return
	d["emanet"] = {}
	Game.vicdan -= 1
	Game.amir -= 1
	Game.stats_changed.emit()
	Game.toast.emit("%d parça emanet malı çöpe attın. Çöpçü Yaşar abi gördü, yarın bütün mahalle bilir. (Amir -1, Vicdan -1)" % n)

extends RefCounted
# v478 E2: Mekân içi sohbette seçenek. İçerideki bir müşteriye E → kısa menü: sohbet et (eski rastgele laf),
# hal hatır sor (kibar), mekânı sor (görev, sert), şaka yap. Cevap kişinin balonunda + bildirimde.
# Etkisi mekân başına günde bir kez: kibar vicdan +1, görev amir +1 / esnaf -1, şaka esnaf +1.
# Mekân türüne göre değişen cümleler "{ad}" ile mekân adını anar. Bağlantı: mekan_ici3d._sohbet_ac (tek satır).
# KAPATMA: ENABLED = false → eski tek satırlık rastgele sohbet.

const ENABLED: bool = true
const CEVAP: Dictionary = {
	"kibar": [
		"İyiyiz amirim, sağ olun. Siz nasılsınız, bu soğukta zor iş sizinki.",
		"Valla emekli maaşı yatınca herkes iyi, ayın sonunu sor bir de.",
		"Çok şükür. Torun üniversiteyi kazandı, ona seviniyoruz.",
		"İyiyim de {ad} çayı bugün biraz demsiz, aramızda kalsın.",
	],
	"gorev": [
		"Ruhsat mı? Ben müşteriyim amirim, sahibine sorun. Ama tabelası duvarda asılı.",
		"Burası temizdir amirim, yirmi yıldır geliyorum, bir kere mide bozmadım.",
		"Aa, denetim mi var? Ben hesabı ödeyip kaçayım o zaman.",
		"Fiyatlar biraz kazık ama tarifeyi asmışlar, haklarını yemeyelim.",
	],
	"saka": [
		"Hahaha! Zabıta da şaka yaparmış, bunu mahallede anlatacağım.",
		"Sizi gidi! Az kalsın çay boğazımda kalıyordu.",
		"Amirim siz yanlış meslekteymişsiniz, stand-up yapın.",
		"Güldürdün beni, hesabı sen öde o zaman! Şaka şaka.",
	],
}
const FX: Dictionary = {"kibar": {"vicdan": 1}, "gorev": {"amir": 1, "esnaf": -1}, "saka": {"esnaf": 1}}

var ic = null            # mekan_ici3d örneği
var _e: Dictionary = {}


func ac(mekan, e: Dictionary, eski: String) -> bool:
	if not ENABLED or mekan == null or mekan._wd == null or mekan._wd.main == null or mekan._wd.main.menu == null:
		return false
	ic = mekan
	_e = e
	var o: Array = [
		{"t": "Sohbet et", "cb": _soyle.bind(eski)},
		{"t": "[Kibar] Hal hatır sor", "cb": _sec.bind("kibar")},
		{"t": "[Görev] Mekânı sor: ruhsat, temizlik, fiyat", "cb": _sec.bind("gorev")},
		{"t": "[Şaka] Bir laf at", "cb": _sec.bind("saka")},
	]
	mekan._wd.main.menu.open("Müşteriyle konuş — %s" % String(mekan._v.get("n", "")), o)
	return true


func _soyle(s: String) -> void:
	if ic == null:
		return
	ic._balon(_e, s.replace("\"", ""))
	Game.toast.emit(s)


func _sec(tur: String) -> void:
	if ic == null:
		return
	var a: Array = CEVAP[tur]
	var s: String = String(a[randi() % a.size()]).replace("{ad}", String(ic._v.get("n", "burası")))
	ic._balon(_e, s)
	var anahtar: String = "ics_%s_%s" % [str(ic._v.get("id", 0)), tur]
	if int(Game.flags.get(anahtar, -1)) != int(Game.day):
		Game.flags[anahtar] = int(Game.day)
		Game.apply_fx(FX[tur])
		Game.toast.emit("\"%s\"" % s)
	else:
		Game.toast.emit("\"%s\" (Bugün burada bu konuyu zaten açtın.)" % s)

extends RefCounted
# v203 D5: İnsan tipleri paketi 1 (hizmet) — iç mekân çalışanlarının kendi modelleri.
# Karakter fabrikası tarifleri data/karakterler.json "karakterler" altında: banka_memuru, banka_memure, guvenlik, ogretmen,
# ogretmen_kadin, nobetci_ogretmen, kantinci, servis_soforu, hostes, eczaci, eczaci_kalfa, antrenor, resepsiyonist, muhtar, emlakci
# (yeni aksesuarlar: yaka kartı, kravat, dosya, düdük, anahtarlık, mühür, yelek şeridi, eşofman şeridi).
# Kullanım: t._isci(PS.ad("guvenlik", "yaya_esnaf_3"), ...) — ENABLED kapalıysa ya da model dosyası yoksa eski yaya modeli döner.
# KAPATMA: ENABLED = false → çalışanlar v202'deki gibi genel yaya modelleriyle çizilir.

const ENABLED: bool = true
const KLASOR: String = "res://art/models/karakterler/"

static var _var: Dictionary = {}


static func ad(yeni: String, eski: String) -> String:
	if not ENABLED:
		return eski
	if not _var.has(yeni):
		_var[yeni] = ResourceLoader.exists(KLASOR + yeni + ".glb") or FileAccess.file_exists(KLASOR + yeni + ".glb")
	return yeni if bool(_var[yeni]) else eski

extends RefCounted
# v159 G1e5: Bölüm kahramanının kendi 3D modeli — Emre (gece, mont, kasketsiz), Salih (Bodrum, açık mavi gömlek,
# güneş gözlüğü), Elif (Antalya, kadın zabıta), Yusuf (Adana, koyu yeşil-lacivert ceket). Modeller karakter
# fabrikasından (data/karakterler.json kahraman_*), iskeletli; yürürken karakter3d "yuru" kipi, dururken "dur".
# v163 G1e6: Ahmet (zabita) için de iskeletli tarif (kahraman_ahmet: lacivert ceket, açık mavi gömlek, kemer + kılıf,
# armalı kasket, kirli sakal). Esc ayarlarında M tuşu yeni/eski (Hunyuan zabita.glb + yürüme shader'ı) arasında geçer
# (settings.gd "ahmet_model" → ahmet_yeni). Bağ: world3d._build_player (kur) + _update_player (adim).
# KAPATMA: ENABLED = false → herkes eski zabita.glb. Yalnız Ahmet'i eski modele döndürmek: AHMET_VARSAYILAN = false.

const ENABLED: bool = true
const AHMET_VARSAYILAN: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const MODEL: Dictionary = {"zabita": "kahraman_ahmet", "emre": "kahraman_emre", "salih": "kahraman_salih", "elif": "kahraman_elif", "yusuf": "kahraman_yusuf"}

static var ahmet_yeni: bool = AHMET_VARSAYILAN   # ayarlardan değişir (ui/settings.gd)

var d: Dictionary = {}
var _t: float = 0.0


# Masada oturan / ara sahnede görünen kahraman modelinin adı (bilinmeyen kahramanda yedek zabıta).
static func model_adi(hero: String) -> String:
	var h: String = _ad(hero)
	if _var_mi(h):
		return String(MODEL[h])
	return "zabita_yedek"


static func _ad(hero: String) -> String:
	return "zabita" if hero == "" else hero


static func _var_mi(h: String) -> bool:
	if not ENABLED or not MODEL.has(h):
		return false
	if h == "zabita" and not ahmet_yeni:
		return false
	return true


# Modeli parent'a ekler; bu kahramanın modeli yoksa (ya da kapalıysa) null döner ve durumu sıfırlar.
func kur(hero: String, parent: Node3D) -> Node3D:
	d = {}
	var h: String = _ad(hero)
	if not _var_mi(h) or parent == null:
		return null
	var n: Node3D = KR.yukle(String(MODEL[h]))
	if n == null:
		return null
	parent.add_child(n)
	d = KR.hazirla(n)
	return n


func adim(delta: float, moving: bool, running: bool) -> void:
	if d.is_empty() or d.get("sk") == null:
		return
	_t += delta * ((2.2 if running else 1.5) if moving else 1.0)
	KR.poz(d, kip if kip != "" else ("yuru" if moving else "dur"), _t, 0.0)


# v419 E3: oturma vb. özel kip ("" = yürü/dur). Kalçanın dik duruştaki yüksekliği (m); model yoksa -1.
var kip: String = ""


func kalca_y() -> float:
	if d.is_empty() or d.get("sk") == null:
		return -1.0
	return float((d["hips0"] as Vector3).y)

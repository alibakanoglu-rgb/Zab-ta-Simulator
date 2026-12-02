extends RefCounted
# v159 G1e5: Bölüm kahramanının kendi 3D modeli — Emre (gece, mont, kasketsiz), Salih (Bodrum, açık mavi gömlek,
# güneş gözlüğü), Elif (Antalya, kadın zabıta), Yusuf (Adana, koyu yeşil-lacivert ceket). Modeller karakter
# fabrikasından (data/karakterler.json kahraman_*), iskeletli; yürürken karakter3d "yuru" kipi, dururken "dur".
# Ahmet (zabita) eski Hunyuan modeliyle (art/models/zabita.glb + yürüme shader'ı) kalır.
# Bağ: world3d._build_player (kur) + _update_player (adim). KAPATMA: ENABLED = false → herkes eski zabita.glb.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const MODEL: Dictionary = {"emre": "kahraman_emre", "salih": "kahraman_salih", "elif": "kahraman_elif", "yusuf": "kahraman_yusuf"}

var d: Dictionary = {}
var _t: float = 0.0


# Masada oturan / ara sahnede görünen kahraman modelinin adı (bilinmeyen kahramanda yedek zabıta).
static func model_adi(hero: String) -> String:
	if ENABLED and MODEL.has(hero):
		return String(MODEL[hero])
	return "zabita_yedek"


# Modeli parent'a ekler; bu kahramanın modeli yoksa (ya da kapalıysa) null döner ve durumu sıfırlar.
func kur(hero: String, parent: Node3D) -> Node3D:
	d = {}
	if not ENABLED or not MODEL.has(hero) or parent == null:
		return null
	var n: Node3D = KR.yukle(String(MODEL[hero]))
	if n == null:
		return null
	parent.add_child(n)
	d = KR.hazirla(n)
	return n


func adim(delta: float, moving: bool, running: bool) -> void:
	if d.is_empty() or d.get("sk") == null:
		return
	_t += delta * ((2.2 if running else 1.5) if moving else 1.0)
	KR.poz(d, "yuru" if moving else "dur", _t, 0.0)

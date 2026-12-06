extends Node
# v345 D-GRAFİK(c) kalan: "kesme taş blok derzi". Taş binaların (buildings3d STONE) bir kısmı kesme taş cepheli olur:
#  * buildings3d: bina başına (karo karması) semt olasılığıyla seçilir (Beyoğlu/Galata/Karaköy taş binaları ağırlıklı);
#    duvar köşe alfası A_KESME (0.27, hâlâ city.gdshader "taş" aralığında) ve rengi bal-kum taş tonuna kayar.
#  * city.gdshader (kesme_tas > 0): üst katlarda 42 cm'lik sıralar, sıra başına değişen boyda, şaşırtmalı bloklar;
#    blok başına ton farkı, koyu ince derz, kabartma açıkken blok kenarları derze doğru eğilir (ışık gerçekten kırılır).
#    60-140 m arasında söner (uzakta pırpır yok). Pencere/silme/alınlık deseni üstüne çizilir.
#  * Bu düğüm yalnız shader katsayısını açar (Düşük kalitede de açık; maliyeti birkaç ALU).
# v355 kalan "zemin katta rustik bloklarla birleşmesi": kesme taş binaların zemin katında vitrin araları genişler
#  (~1 m taş ayak) ve ayaklar + kaide 45 cm sıralı, 1.1 m şaşırtmalı iri bosaj blokla örülür (derin V derz, pahlı kenar,
#  koyu 50 cm kaide). Üst kattaki ince kesme taşla aynı renk ailesinde; mesafe sönümü aynı (60-140 m).
# KAPATMA (yalnız rustik zemin): RUSTIK = false (vitrinler eski genişliğine dönmez; yalnız bosaj söner).
# KAPATMA: ENABLED = false → hiçbir bina kesme taş seçilmez, katsayı 0 (cephe eskisi gibi).

const ENABLED: bool = true
const A_KESME: float = 0.27
const RENK: Color = Color(0.84, 0.76, 0.6)
const RUSTIK: bool = true                # v355
const ORAN: float = 0.45                 # semt bilgisi yoksa taş binaların bu kadarı kesme taş

var w = null
var _mat_son = null
var _t: float = 0.0


# Bina (çapa karosu ax, ay) kesme taş mı? k: buildings3d tür (2 = STONE). Yıpranmış / Moda binası hariç (çağıran eler).
static func is_kesme(city, k: int, ax: int, ay: int) -> bool:
	if not ENABLED or k != 2 or city == null:
		return false
	return city._hash(ax * 5 + 41, ay * 3 + 17) < ORAN


static func duvar(c: Color) -> Color:
	var r: Color = Color(c.r, c.g, c.b).lerp(RENK, 0.45)
	r.a = A_KESME
	return r


func setup(w3d) -> void:
	w = w3d
	if not ENABLED:
		set_process(false)


func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if w == null or w.city == null or w.city.material == null:
		return
	if w.city.material == _mat_son:
		return
	_mat_son = w.city.material
	w.city.material.set_shader_parameter("kesme_tas", 1.0)
	w.city.material.set_shader_parameter("rustik", 1.0 if RUSTIK else 0.0)

extends RefCounted
# v317 D-OLAY2 kalan "zemin kat dükkân tabelalarının da zaman saatiyle sönmesi" (v292 ofis kutularının eşi).
#  shop_signs3d her tabela köküne mekânın kategorisini ("vc") ve adını ("vn") yazar; bu yardımcı gece hangi tabelanın
#  söndüğünü söyler. Kapanış kategoriye göre, her dükkânda adına bağlı ± kayma:
#   kamu 18.30-19.30 · esnaf/sağlık 21.00-22.00 · AVM 22.00-22.30 · market 23.00-00.00 (her dört marketten biri 24 saat)
#   kahve 23.00-00.30 · yemek 23.30-01.00 · eğlence 02.00-03.00. Eczanelerden her gün bazıları nöbetçi (sabaha dek yanar).
#   Her dokuz tabeladan biri "unutulmuş": sabaha dek yanar. Sabah 07.00'de hepsi yeniden yanar (gündüz zaten fark etmez).
#  Sönen tabela: kutuya karartma örtüsü + yazı soluk (night_detail3d), önünde vitrin ışığı yok, ıslak yansıması yok
#  (islak_yansima3d). Elektrik kesintisiyle aynı kancadan geçer: sonuk().
# KAPATMA: ENABLED = false → yalnız elektrik kesintisinde söner (v254 davranışı).

const ENABLED: bool = true
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")
const ECZ = preload("res://world3d/ic_sablon/eczane_ici3d.gd")
const SABAH: float = 7.0
# kategori → [en erken kapanış saati, kayma aralığı (saat)]; 24'ten büyük = gece yarısından sonra
const KAPANIS: Dictionary = {"kamu": [18.5, 1.0], "esnaf": [21.0, 1.0], "saglik": [21.0, 1.0], "avm": [22.0, 0.5],
	"market": [23.0, 1.0], "kahve": [23.0, 1.5], "yemek": [23.5, 1.5], "eglence": [26.0, 1.0]}


static func _h(s: String) -> float:
	return float(absi(hash(s)) % 1000) / 1000.0


# Bu tabela şu an zaman saatiyle kapalı mı (kesinti hariç).
static func saat_sonuk(c: String, ad: String, vid: int = -1) -> bool:
	if not ENABLED or ad == "":
		return false
	var k: Array = KAPANIS.get(c, [23.0, 1.0])
	var hh: float = _h(ad)
	if hh < 0.111:
		return false                                 # unutulmuş tabela
	if c == "market" and _h(ad + "|24") < 0.25:
		return false                                 # 24 saat açık market
	if c == "saglik" and vid >= 0 and ad.to_lower().contains("eczane") and ECZ.nobetci({"id": vid}):
		return false                                 # nöbetçi eczane (eczane_ici3d ile aynı liste)
	var kap: float = float(k[0]) + float(k[1]) * _h(ad + "|k")
	var h: float = Game.hour()
	var t: float = h if h >= 12.0 else h + 24.0      # öğleden sonra 12 → 36 (ertesi 12.00)
	return t >= kap and t < SABAH + 24.0


# night_detail3d / islak_yansima3d kancası: kök düğümün tabelası sönük mü (kesinti ya da kapanış).
static func sonuk(root: Node3D) -> bool:
	var p: Vector2 = Vector2(root.position.x, root.position.z)
	if EKES.tabela_sonuk(p):
		return true
	if not ENABLED or not root.has_meta("vn"):
		return false
	return saat_sonuk(String(root.get_meta("vc", "")), String(root.get_meta("vn", "")), int(root.get_meta("vid", -1)))

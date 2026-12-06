extends RefCounted
# v296 D-ÇEŞİT kalan "kaldırım zemin dokusu": kaldırım (bina önündeki 1,4 m'lik yükseltilmiş şerit) artık her semtte aynı
#  düz gri değil. data/semtler.json → semt başına "kaldirim": [desen, r, g, b]:
#   * karo  — 40×40 cm beton karo, ince koyu derz (Çapa, Balat, Cihangir, Tarlabaşı, eski mahalleler)
#   * parke — 20×10 cm kilit parke, yarım kaydırmalı sıralar, arada koyu taşlar (Eminönü, Kumkapı, Üsküdar, Kadıköy...)
#   * plaka — 90×60 cm büyük taş plaka (İstiklal açık renk, Karaköy bazalt, Sultanahmet andezit, Moda sahil)
#  Desen city.gdshader'da dünya konumundan çizilir (köşe alfası = yüzey türü: 12 karo, 13 parke, 14 plaka); semt tanımı
#  yoksa gri beton karo. Çağıran: city3d.gd kaldırım kutusu. KAPATMA: ENABLED = false (eski düz gri kaldırım).

const ENABLED: bool = true
const SEMT = preload("res://world3d/semt3d.gd")
const VARSAYILAN: Color = Color(0.66, 0.64, 0.60, 1.0)
const ALFA: Dictionary = {"karo": 0.9875, "parke": 0.9905, "plaka": 0.9935}


static func renk(tx: int, ty: int) -> Color:
	if not ENABLED:
		return VARSAYILAN
	var sm: Dictionary = SEMT.at(tx, ty)
	var k = sm.get("kaldirim", null)
	if k == null or not (k is Array) or (k as Array).size() < 4:
		return Color(VARSAYILAN.r, VARSAYILAN.g, VARSAYILAN.b, float(ALFA["karo"]))
	var ka: Array = k
	var a: float = float(ALFA.get(String(ka[0]), ALFA["karo"]))
	return Color(float(ka[1]), float(ka[2]), float(ka[3]), a)

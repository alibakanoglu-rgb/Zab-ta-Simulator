extends RefCounted
# v53 H10c: Esnaf tabelaları. facade_life3d.side() her apartman/taş bina sokak cephesi için çağırır.
# Yoğunluk semtin `tabela` çarpanıyla (data/semtler.json, semt3d.gd) ölçeklenir: Eminönü/İstiklal/Aksaray tabela
# kalabalığı, Süleymaniye/Fenerbahçe sakin. Hepsi ayrıntı mesh'ine (sd) gider; yazılar parsels3d.ads üzerinden
# parça düğümüne Label3D olur (yalnız LABEL_M içinde görünür, gece de okunur).
#  - Zemin kat dükkânının üstünde kutu tabela (zemin rengi + alt şerit + dükkân adı); balkon/cumba önündeyse önüne alınır.
#  - Cephe sadeyse (balkon/cumba yok) bazen yana çıkan bayrak tabela (iki yüzlü kısa yazı) ya da vinil afiş.
#  - Apartman pencerelerinde "KİRALIK" / "SATILIK" levhaları.
# v314 D-GRAFİK kalan "vinil afiş yazısıyla birlikte rüzgârda": vinil afiş iki yatay şeritle salınım işaretli çizilir
#  (city.gdshader salinim, UV2: facade_life._salin); üst kenar sabit, orta kabarır, alt kenar hafif dalgalanır. Yazı
#  (Label3D) afişin 2 cm önünde durur, salınım 1,5 cm'yi aşmaz → yazı kumaşa gömülmez. KAPATMA: AFIS_SALINIM = false.
# KAPATMA: ENABLED = false → v52 cepheleri (yalnız tente).

const ENABLED: bool = true
const SEMT = preload("res://world3d/semt3d.gd")
const BASE_P: float = 0.42                  # çarpan 1.0 iken dükkân yarısının tabelalı olma olasılığı
const BLADE_P: float = 0.16
const BANNER_P: float = 0.07
const PLATE_P: float = 0.1
const LABEL_M: float = 55.0
const SW = preload("res://world3d/salinim3d.gd")
const AFIS_SALINIM: bool = true             # v314
const AFIS_W: Array = [0.07, 0.11, 0.0]      # alt, orta, üst kenar salınım ağırlığı
const NRM: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
# [zemin, yazı]
const BG: Array = [
	[Color(0.75, 0.1, 0.1), Color(1.0, 0.95, 0.85)], [Color(0.1, 0.25, 0.6), Color(1.0, 0.95, 0.4)],
	[Color(0.95, 0.8, 0.15), Color(0.6, 0.05, 0.05)], [Color(0.1, 0.42, 0.22), Color(1.0, 1.0, 0.95)],
	[Color(0.95, 0.95, 0.93), Color(0.12, 0.2, 0.55)], [Color(0.1, 0.1, 0.12), Color(0.95, 0.75, 0.2)],
	[Color(0.95, 0.5, 0.1), Color(1.0, 1.0, 1.0)], [Color(0.45, 0.1, 0.35), Color(1.0, 0.9, 0.95)]]
const NAMES: Array = ["ÖZ BEREKET TUHAFİYE", "YILDIZ KUYUMCULUK", "EFE EMLAK", "KARDEŞLER FIRINI", "ŞAHİN KASAP",
	"GÜVEN OPTİK", "DENİZ KIRTASİYE", "USTA DÖNER", "KARADENİZ PİDE SALONU", "ERKEK KUAFÖRÜ CEMAL", "KUAFÖR NİLÜFER",
	"TELEFONCU MEMO", "AKIN NALBUR", "IŞIK ELEKTRİK", "NUR ZÜCCACİYE", "ÇİĞ KÖFTECİ ÖMER USTA", "ALTIN KURUYEMİŞ",
	"SARAY PASTANESİ", "TERZİ HÜSEYİN", "YENİ MATBAA", "EKİN SİGORTA", "DOĞAN MOBİLYA", "ULUS PERDE", "ANADOLU HALI YIKAMA",
	"CAN ECZA DEPOSU DEĞİL", "BÜFE 24", "SİMİT SARAYI DEĞİL", "ÇAYCI RIZA", "LOSTRA SALONU", "OTO YEDEK PARÇA",
	"BEREKET BAKKALİYE", "TATLICI HACI", "DÖNERCİ BAŞKAN", "ŞİFA AKTAR", "KÖFTECİ YUSUF'UN KOMŞUSU"]
const BLADES: Array = ["KUAFÖR", "DÖNER", "BERBER", "PİDE", "ÇAY", "BÖREK", "OTEL", "TERZİ", "KUYUMCU", "TOST"]
const BANNERS: Array = ["KAPANIYORUZ! (2009'DAN BERİ)", "HER ŞEY 49 TL", "DÜKKÂN DEVREN SATILIK", "AÇILIŞA ÖZEL %50",
	"TAMİRAT YAPILIR", "SAHİBİNDEN KİRALIK DÜKKÂN", "YENİ SEZON GELDİ (GEÇEN SEZON)", "KREDİ KARTINA 12 TAKSİT"]


static func _txt_px(text: String, width: float, max_px: float) -> float:
	return minf(max_px, width / (float(text.length()) * 58.0 + 1.0))


static func side(b, sd: SurfaceTool, s: int, k: int, gh: float, fh: float, n: int, entrance: bool, cu0: float, cu1: float) -> void:
	if not ENABLED:
		return
	var tx: int = int(floor(b._x0 / 6.0))
	var ty: int = int(floor(b._z0 / 6.0))
	var mul: float = 1.0
	var sm: Dictionary = SEMT.at(tx, ty)
	if not sm.is_empty():
		mul = float(sm.get("tabela", 1.0))
	var plain: bool = cu0 > cu1                     # balkon / cumba yok
	# zemin kat dükkân tabelaları
	if k == 0 or k == 2:
		for j in 2:
			if entrance and j == 1:
				continue
			if (j == 0 and b._pc.lo(s) > 0.0) or (j == 1 and b._pc.hi(s) < 6.0):
				continue
			var h1: float = b.city._hash(tx * 31 + s * 7 + j, ty * 17 + 3)
			if h1 > BASE_P * mul:
				continue
			var u0: float = 0.2 + 3.0 * float(j)
			var u1: float = u0 + 2.6
			var h2: float = b.city._hash(tx * 13 + j * 5, ty * 29 + s)
			var pair: Array = BG[int(h2 * 1000.0) % BG.size()]
			var bg: Color = pair[0]
			var fg: Color = pair[1]
			var d0: float = 0.0
			var y0: float = gh + 0.05
			var y1: float = gh + 0.8
			if not plain and u1 > cu0 and u0 < cu1 and n >= 1:
				d0 = 1.02                                    # balkon korkuluğu / cumba önüne asılı
				y0 = gh + 0.2
				y1 = gh + 0.9
			b._fb(sd, s, u0, u1, d0, d0 + 0.16, y0, y1, b._dk(bg, 0.85), b._dk(bg, 0.8), true)
			b._fq(sd, s, u0, u1, d0 + 0.165, y0, y1, bg)
			b._fq(sd, s, u0 + 0.08, u1 - 0.08, d0 + 0.17, y0 + 0.06, y0 + 0.11, fg)
			if h2 < 0.75:
				var nm: String = NAMES[int(h1 * 7919.0 + h2 * 131.0) % NAMES.size()]
				b._pc.ads.append([b._p(s, (u0 + u1) * 0.5, d0 + 0.18, (y0 + y1) * 0.5 + 0.04), NRM[s], nm,
					_txt_px(nm, u1 - u0 - 0.3, 0.0034), fg, LABEL_M, false])
	# bayrak tabela (sade cephe, zemin kat üstü, sol uç)
	if (k == 0 or k == 2) and plain and n >= 1 and b._pc.lo(s) == 0.0:
		var h3: float = b.city._hash(tx * 7 + s, ty * 41 + 11)
		if h3 < BLADE_P * mul:
			var pair2: Array = BG[int(h3 * 997.0) % BG.size()]
			var bg2: Color = pair2[0]
			var fg2: Color = pair2[1]
			var ya: float = gh + 0.9
			var yb2: float = gh + 1.6
			b._fb(sd, s, 0.3, 0.4, 0.0, 0.25, ya + 0.3, ya + 0.38, Color(0.2, 0.2, 0.2), Color(0.2, 0.2, 0.2), true)
			b._fb(sd, s, 0.3, 0.4, 0.2, 1.0, ya, yb2, bg2, bg2, true)
			var bt: String = BLADES[int(h3 * 7717.0) % BLADES.size()]
			var ud: Vector3 = Vector3(0, 0, 1) if s < 2 else Vector3(1, 0, 0)
			var px2: float = _txt_px(bt, 0.7, 0.0032)
			b._pc.ads.append([b._p(s, 0.42, 0.6, (ya + yb2) * 0.5), ud, bt, px2, fg2, LABEL_M, false])
			b._pc.ads.append([b._p(s, 0.28, 0.6, (ya + yb2) * 0.5), -ud, bt, px2, fg2, LABEL_M, false])
	# vinil afiş (sade cephe, birinci kat)
	if (k == 0 or k == 2) and plain and n >= 2:
		var h5: float = b.city._hash(tx * 3 + s * 11, ty * 7 + 23)
		if h5 < BANNER_P * mul:
			var yl: float = gh + fh * 0.12
			var yh: float = gh + fh * 0.88
			var u0b: float = maxf(0.4, b._pc.lo(s) + 0.3)
			var u1b: float = minf(5.6, b._pc.hi(s) - 0.3)
			var yellow: bool = h5 < BANNER_P * mul * 0.5
			var vb: Color = Color(0.97, 0.85, 0.15) if yellow else Color(0.96, 0.96, 0.94)
			var vf: Color = Color(0.75, 0.05, 0.05)
			if AFIS_SALINIM and SW.ENABLED and b.get("_fl") != null and b._fl != null and b._fl.has_method("_salin"):
				var ym: float = (yl + yh) * 0.5
				var ys: Array = [yl, ym, yh]
				for r in 2:
					var ya2: float = float(ys[r])
					var yb3: float = float(ys[r + 1])
					b._fl._salin(sd, b._p(s, u0b, 0.04, ya2), b._p(s, u1b, 0.04, ya2), b._p(s, u1b, 0.04, yb3), b._p(s, u0b, 0.04, yb3),
						NRM[s], vb, float(AFIS_W[r]), float(AFIS_W[r + 1]))
				var k0: float = float(AFIS_W[1]) * 0.12 / maxf(yh - ym, 0.1)
				b._fl._salin(sd, b._p(s, u0b, 0.045, yh - 0.12), b._p(s, u1b, 0.045, yh - 0.12), b._p(s, u1b, 0.045, yh - 0.05),
					b._p(s, u0b, 0.045, yh - 0.05), NRM[s], vf, k0, k0 * 0.4)
			else:
				b._fq(sd, s, u0b, u1b, 0.04, yl, yh, vb)
				b._fq(sd, s, u0b, u1b, 0.045, yh - 0.12, yh - 0.05, vf)
			var bn: String = BANNERS[int(h5 * 4111.0) % BANNERS.size()]
			b._pc.ads.append([b._p(s, (u0b + u1b) * 0.5, 0.06, (yl + yh) * 0.5), NRM[s], bn,
				_txt_px(bn, u1b - u0b - 0.4, 0.006), vf, LABEL_M + 25.0, true])
	# KİRALIK / SATILIK levhası (apartman, üst kat penceresi; balkon önünde değil)
	if k == 0 and n >= 2:
		var h4: float = b.city._hash(tx * 19 + s * 3, ty * 5 + 31)
		if h4 < PLATE_P:
			var fl: int = 1 + int(h4 * 1000.0) % (n - 1)
			var uc: float = 0.75 if h4 < PLATE_P * 0.5 else 5.25
			if (plain or uc < cu0 - 0.5 or uc > cu1 + 0.5) and uc > b._pc.lo(s) + 0.5 and uc < b._pc.hi(s) - 0.5:
				var yb: float = gh + float(fl) * fh + fh * 0.4
				var red: Color = Color(0.78, 0.08, 0.08)
				b._fq(sd, s, uc - 0.45, uc + 0.45, 0.05, yb, yb + 0.6, Color(0.97, 0.97, 0.95))
				b._fq(sd, s, uc - 0.45, uc + 0.45, 0.055, yb + 0.5, yb + 0.6, red)
				var pt: String = "KİRALIK" if int(h4 * 100.0) % 3 != 0 else "SATILIK"
				b._pc.ads.append([b._p(s, uc, 0.07, yb + 0.25), NRM[s], pt, 0.0024, red, LABEL_M, true])

extends RefCounted
# v221 D-KAT2: Sıradan apartmanlarda üst kat ofisleri (mekân kaydı olmadan). facade_life3d.side() → ET.side() ardından çağrılır.
# Gerçek İstanbul'da bina = zemin dükkân + 1-3. katlarda diş kliniği, avukat, etüt merkezi, mali müşavir... en üstte konut.
#  * Her ofis katında pencere üstü şeritte ışıklı kutu tabela ("DT. ZEYNEP KAYA DİŞ KLİNİĞİ • 2. KAT"); cephede balkon/cumba
#    varsa yandaki sade parçaya, sade parça dar ise balkon korkuluğunun önüne asılır.
#  * Aynı katın orta pencerelerinde türün renginde cam folyosu (alt bant + kısa yazı: "LGS-YKS", "İMPLANT", "KASKO").
#  * Diş/etüt/dil/kuaför katlarında cepheye dik dikey tabela (sağ uçta, pencerelerin arasında).
#  * Apartman girişinde, zil panelinin sağında küçük kat panosu ("1  DİŞ KLİNİĞİ / 2  AVUKAT").
#  * Semt karışımı (data/semtler.json "ad"): Aksaray-Laleli toptancı + tercüme + seyahat, Beyazıt dershane + yayınevi,
#    Çapa diş + fizik tedavi, Karaköy mimarlık + fotoğraf stüdyosu. Yoğunluk semtin `tabela` çarpanıyla.
#  * ET (esnaf_tabela3d) ile çakışmaz: zemin tabelası/afiş katı atlanır, KİRALIK levhası olan kenar pencerelere folyo konmaz.
# KAPATMA: ENABLED = false → apartmanlar v220'deki gibi (yalnız zemin dükkân tabelaları).

const ENABLED: bool = true
const SEMT = preload("res://world3d/semt3d.gd")
const ET = preload("res://world3d/esnaf_tabela3d.gd")
const ISH = preload("res://world3d/ic_sablon/ishani_ici3d.gd")
const OI = preload("res://world3d/ofis_isik3d.gd")          # v261 ofis katı akşam ışığı (OI.ENABLED)
const BASE_P: float = 0.2                    # çarpan 1.0 iken bir sokak cephesinin ofisli olma olasılığı
const LABEL_M: float = 50.0
const NRM: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
# tür: [ad kalıbı, zemin, yazı, folyo yazısı, dikey tabela, isim (0 marka, 1 ad soyad, 2 ad), pano kısa adı]
const TUR: Dictionary = {
	"dis": ["Dt. %s Diş Kliniği", Color(0.15, 0.45, 0.75), Color(1, 1, 1), "İMPLANT", "DİŞ", 1, "DİŞ KLİNİĞİ"],
	"avukat": ["Av. %s Hukuk Bürosu", Color(0.12, 0.15, 0.3), Color(0.95, 0.85, 0.55), "AVUKAT", "", 1, "AVUKAT"],
	"dershane": ["%s Etüt Merkezi", Color(0.95, 0.5, 0.1), Color(1, 1, 1), "LGS-YKS", "ETÜT", 0, "ETÜT MERKEZİ"],
	"muhasebe": ["SMMM %s Mali Müşavirlik", Color(0.2, 0.38, 0.32), Color(1, 1, 1), "MÜŞAVİR", "", 1, "MALİ MÜŞAVİR"],
	"sigorta": ["%s Sigorta Aracılık", Color(0.75, 0.15, 0.15), Color(1, 1, 1), "KASKO", "", 0, "SİGORTA"],
	"dil": ["%s Dil Okulu", Color(0.2, 0.3, 0.7), Color(1, 0.9, 0.3), "ENGLISH", "DİL", 0, "DİL OKULU"],
	"diyet": ["Dyt. %s Beslenme Danışmanlığı", Color(0.4, 0.7, 0.3), Color(1, 1, 1), "DİYET", "", 1, "DİYETİSYEN"],
	"fizik": ["%s Fizik Tedavi Merkezi", Color(0.1, 0.55, 0.6), Color(1, 1, 1), "BEL-BOYUN", "", 0, "FİZİK TEDAVİ"],
	"tercume": ["%s Tercüme Bürosu", Color(0.45, 0.15, 0.4), Color(1, 0.95, 0.9), "YEMİNLİ", "", 0, "TERCÜME"],
	"toptan": ["%s Tekstil Toptan Satış", Color(0.1, 0.1, 0.12), Color(0.95, 0.75, 0.2), "TOPTAN", "", 0, "TOPTAN TEKSTİL"],
	"seyahat": ["%s Turizm Seyahat Acentesi", Color(0.05, 0.5, 0.75), Color(1, 1, 1), "VİZE", "", 0, "SEYAHAT"],
	"mimar": ["%s Mimarlık", Color(0.92, 0.92, 0.9), Color(0.15, 0.15, 0.15), "PROJE", "", 0, "MİMARLIK"],
	"kuafor": ["Kuaför %s", Color(0.85, 0.3, 0.55), Color(1, 1, 1), "KERATİN", "KUAFÖR", 2, "KUAFÖR"],
	"foto": ["%s Fotoğraf Stüdyosu", Color(0.15, 0.15, 0.15), Color(1, 0.5, 0.6), "VESİKALIK", "", 0, "FOTOĞRAF"],
	"matbaa": ["%s Matbaacılık", Color(0.55, 0.1, 0.1), Color(1, 0.95, 0.8), "KARTVİZİT", "", 0, "MATBAA"],
	"yayin": ["%s Yayınları", Color(0.9, 0.88, 0.8), Color(0.35, 0.1, 0.1), "YAYINEVİ", "", 0, "YAYINEVİ"],
}
const HAVUZ_VARSAYILAN: Array = ["dis", "dis", "avukat", "dershane", "dershane", "muhasebe", "sigorta", "kuafor", "diyet", "dil", "foto"]
const HAVUZ_SEMT: Dictionary = {
	"Aksaray-Laleli": ["toptan", "toptan", "toptan", "tercume", "seyahat", "dis", "dil", "avukat"],
	"Eminönü": ["toptan", "toptan", "seyahat", "muhasebe", "avukat", "sigorta", "tercume"],
	"Sirkeci": ["seyahat", "seyahat", "tercume", "muhasebe", "avukat", "toptan"],
	"Beyazıt": ["dershane", "dershane", "dil", "yayin", "matbaa", "avukat", "foto"],
	"Çapa-Şehremini": ["dis", "dis", "fizik", "fizik", "diyet", "avukat", "dershane"],
	"Karaköy-Galata": ["mimar", "mimar", "foto", "dil", "seyahat", "avukat"],
	"Kumkapı-Yenikapı": ["toptan", "dis", "muhasebe", "dershane", "kuafor", "seyahat"],
}


static func side(b, sd: SurfaceTool, s: int, k: int, gh: float, fh: float, n: int, entrance: bool, cu0: float, cu1: float) -> void:
	if not ENABLED or not (k == 0 or k == 2) or n < 2 or fh < 2.0:
		return
	var tx: int = int(floor(b._x0 / 6.0))
	var ty: int = int(floor(b._z0 / 6.0))
	var mul: float = 1.0
	var semt_ad: String = ""
	var sm: Dictionary = SEMT.at(tx, ty)
	if not sm.is_empty():
		mul = float(sm.get("tabela", 1.0))
		semt_ad = String(sm.get("ad", ""))
	var h0: float = b.city._hash(tx * 23 + s * 13 + 5, ty * 11 + 41)
	if h0 > BASE_P * mul:
		return
	var havuz: Array = HAVUZ_SEMT.get(semt_ad, HAVUZ_VARSAYILAN)
	var plain: bool = cu0 > cu1
	var ilk: int = 0
	if plain:
		var h5: float = b.city._hash(tx * 3 + s * 11, ty * 7 + 23)          # ET vinil afişi birinci kattaysa o kat atlanır
		if h5 < ET.BANNER_P * mul:
			ilk = 1
	var adet: int = 1 + int(h0 * 1000.0) % mini(3, n - 1)
	var kullanilan: Array = []
	var liste: Array = []
	var dikey: bool = false
	for i in adet:
		var fl: int = ilk + i
		if fl > n - 2:
			break
		var h: float = b.city._hash(tx * 7 + fl * 31 + s, ty * 13 + fl * 3 + 17)
		var hi: int = int(h * 9973.0)
		var tur: String = String(havuz[hi % havuz.size()])
		if kullanilan.has(tur):
			tur = String(havuz[(hi + 1) % havuz.size()])
		if kullanilan.has(tur):
			continue
		var e: Array = TUR[tur]
		var ad: String = _isim(e, h)
		if not _kat(b, sd, s, k, gh, fh, fl, cu0, cu1, plain, e, ad):
			continue
		kullanilan.append(tur)
		liste.append([fl + 1, String(e[6])])
		if not dikey and String(e[4]) != "":
			dikey = _dikey(b, sd, s, k, gh, fh, fl, cu1, plain, e)
	if entrance and not liste.is_empty():
		_pano(b, sd, s, liste)


static func _isim(e: Array, h: float) -> String:
	var i: int = int(h * 104729.0)
	var ad: String = String(ISH.AD[i % ISH.AD.size()])
	var soy: String = String(ISH.SOYAD[(i / 7) % ISH.SOYAD.size()])
	var mk: String = String(ISH.MARKA[(i / 3) % ISH.MARKA.size()])
	match int(e[5]):
		1:
			return String(e[0]) % ("%s %s" % [ad, soy])
		2:
			return String(e[0]) % ad
	return String(e[0]) % mk


# Bir ofis katı: pencere üstü ışıklı tabela + orta pencerelerde folyo. false = yer yok (kat atlanır).
static func _kat(b, sd: SurfaceTool, s: int, k: int, gh: float, fh: float, fl: int, cu0: float, cu1: float, plain: bool, e: Array, ad: String) -> bool:
	var yb: float = gh + float(fl) * fh
	var w_lo: float = 0.3 if k == 0 else 0.18
	var w_hi: float = 0.82 if k == 0 else 0.8
	var y0: float = yb + w_hi * fh + 0.04
	var y1: float = minf(yb + fh + 0.1, y0 + 0.7)
	var lo: float = b._pc.lo(s)
	var hi: float = b._pc.hi(s)
	var u0: float = lo + 0.15
	var u1: float = hi - 0.15
	var d0: float = 0.0
	if not plain:
		var sol: float = cu0 - 0.1 - u0
		var sag: float = u1 - (cu1 + 0.1)
		if sol >= sag and sol >= 1.6:
			u1 = cu0 - 0.1
		elif sag >= 1.6:
			u0 = cu1 + 0.1
		else:
			if fl == 0:
				return false                           # birinci kat balkonunda ET'nin zemin tabelası olabilir
			u0 = maxf(u0, cu0 + 0.1)
			u1 = minf(u1, cu1 - 0.1)
			d0 = 1.04                                  # balkon korkuluğu / cumba önüne asılı
			y0 = yb + 0.2
			y1 = yb + 0.9
	if u1 - u0 < 1.2:
		return false
	var bg: Color = e[1]
	var fg: Color = e[2]
	b._fb(sd, s, u0, u1, d0, d0 + 0.12, y0, y1, b._dk(bg, 0.85), b._dk(bg, 0.8), true)
	b._fq(sd, s, u0, u1, d0 + 0.125, y0, y1, bg)
	b._fq(sd, s, u0 + 0.06, u1 - 0.06, d0 + 0.13, y0 + 0.05, y0 + 0.1, fg)
	var txt: String = "%s  •  %d. KAT" % [ad.to_upper(), fl + 1]
	b._pc.ads.append([b._p(s, (u0 + u1) * 0.5, d0 + 0.14, (y0 + y1) * 0.5 + 0.03), NRM[s], txt,
		ET._txt_px(txt, u1 - u0 - 0.3, 0.0034), fg, LABEL_M, false])
	var tabela_q: Array = [u0 + 0.01, u1 - 0.01, d0 + 0.128, y0 + 0.11, y1 - 0.01]   # v292 ışıklı kutu yüzü (ofis_isik3d)
	# cam folyosu: orta pencereler (kenar pencerelerde KİRALIK levhası olabilir)
	if d0 > 0.0:
		OI.kaydet(b, s, fl, String(e[6]), bg, [], tabela_q)
		return true
	var m: float = 1.5 if k == 0 else 2.0
	var yar: float = (0.3 if k == 0 else 0.2) * m
	var cols: int = int(6.0 / m)
	var fy0: float = yb + w_lo * fh + 0.03
	var fy1: float = fy0 + (w_hi - w_lo) * fh * 0.36
	var yazildi: bool = false
	var pencereler: Array = []                  # v261: akşam ışığı için (ofis_isik3d)
	for j in range(1, cols - 1):
		var uc: float = (float(j) + 0.5) * m
		if not plain and uc + yar > cu0 and uc - yar < cu1:
			continue
		if uc - yar < lo + 0.1 or uc + yar > hi - 0.1:
			continue
		b._fq(sd, s, uc - yar, uc + yar, 0.025, fy0, fy1, bg.lightened(0.1))
		b._fq(sd, s, uc - yar, uc + yar, 0.028, fy1 - 0.05, fy1, fg)
		pencereler.append([uc - yar, uc + yar, fy0, fy1, yb + w_hi * fh - 0.02])
		if not yazildi:
			yazildi = true
			var ft: String = String(e[3])
			b._pc.ads.append([b._p(s, uc, 0.035, (fy0 + fy1) * 0.5 - 0.02), NRM[s], ft,
				ET._txt_px(ft, yar * 2.0 - 0.1, 0.0022), fg, LABEL_M - 10.0, false])
	OI.kaydet(b, s, fl, String(e[6]), bg, pencereler, tabela_q)
	return true


# Cepheye dik dikey tabela (sağ uç, pencere altından üst katın klimasına kadar). true = çizildi.
static func _dikey(b, sd: SurfaceTool, s: int, k: int, gh: float, fh: float, fl: int, cu1: float, plain: bool, e: Array) -> bool:
	if b._pc.hi(s) < 6.0 or (not plain and cu1 > 5.1):
		return false
	var yb: float = gh + float(fl) * fh
	var ya: float = yb + (0.3 if k == 0 else 0.18) * fh + 0.05
	var yu: float = yb + fh + 0.1
	var bg: Color = e[1]
	var fg: Color = e[2]
	b._fb(sd, s, 5.52, 5.58, 0.0, 0.32, yu - 0.12, yu - 0.06, Color(0.2, 0.2, 0.2), Color(0.2, 0.2, 0.2), true)
	b._fb(sd, s, 5.52, 5.58, 0.0, 0.32, ya + 0.06, ya + 0.12, Color(0.2, 0.2, 0.2), Color(0.2, 0.2, 0.2), true)
	b._fb(sd, s, 5.5, 5.6, 0.3, 1.0, ya, yu, bg, bg, true)
	var harf: String = String(e[4])
	var dt: String = ""
	for ch in harf:
		dt += ch + "\n"
	dt = dt.strip_edges()
	var px: float = minf(0.0028, (yu - ya - 0.25) / (float(harf.length()) * 96.0 * 1.25))
	var ud: Vector3 = Vector3(0, 0, 1) if s < 2 else Vector3(1, 0, 0)
	var ym: float = (ya + yu) * 0.5
	b._pc.ads.append([b._p(s, 5.62, 0.65, ym), ud, dt, px, fg, LABEL_M, false])
	b._pc.ads.append([b._p(s, 5.48, 0.65, ym), -ud, dt, px, fg, LABEL_M, false])
	return true


# Girişte kat panosu (zil panelinin sağı). liste: [[kat, kısa ad], ...]
static func _pano(b, sd: SurfaceTool, s: int, liste: Array) -> void:
	var eo: float = -2.6 if b._pc.hi(s) < 6.0 else 0.0           # facade_life3d giriş kaydırmasıyla aynı
	var pu0: float = eo + 4.97
	var pu1: float = eo + 5.57
	if pu0 < b._pc.lo(s) + 0.05 or pu1 > b._pc.hi(s) - 0.05:
		return
	var koyu: Color = Color(0.13, 0.13, 0.15)
	b._fb(sd, s, pu0, pu1, 0.0, 0.03, 1.0, 1.8, Color(0.7, 0.62, 0.35), Color(0.7, 0.62, 0.35), true)
	b._fq(sd, s, pu0 + 0.03, pu1 - 0.03, 0.032, 1.03, 1.77, koyu)
	var t: String = ""
	var uz: int = 4
	for i in range(liste.size() - 1, -1, -1):
		var sat: String = "%d  %s" % [int(liste[i][0]), String(liste[i][1])]
		uz = maxi(uz, sat.length())
		t += sat + "\n"
	var px: float = minf(0.0009, 0.5 / (float(uz) * 58.0))
	b._pc.ads.append([b._p(s, (pu0 + pu1) * 0.5, 0.036, 1.42), NRM[s], t.strip_edges(), px, Color(0.95, 0.88, 0.6), 25.0, false])

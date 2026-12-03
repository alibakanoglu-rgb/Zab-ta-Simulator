extends RefCounted
# v193 D9: Muhtarlık + tek oda dükkân şablonları (ic_temel3d.gd tür modülü; tek dosya, beş tür):
#   "muhtar"    muhtarlık: muhtar masası + mühür, bekleme sandalyeleri, çay ocağı, mahalle haritası, ilan panosu.
#               Muhtar = dedikodu + ihbar kaynağı (yakındaki bir sokak olayını haritana işaretler).
#   "kirtasiye" kırtasiye + fotokopi: defter/dosya rafları, fotokopi makinesi ve öğrenci kuyruğu, ıslak imza kalemi.
#   "terzi"     terzi: askılık, dikiş makinesi (terzi başında oturur), manken, deneme kabini, ayna; paça kısaltma.
#   "kundura"   ayakkabı tamircisi: numaralı ayakkabı rafları, demir pabuç, zımpara-cila makinesi.
#   "cilingir"  çilingir: anahtar taslağı duvarı, kopyalama makinesi, kilit vitrini, çelik kapı numunesi;
#               kapalıyken camdaki "7/24 ACİL" numarası aranabilir.
#  Oda: muhtarlık 8 x 6.5 m, dükkânlar 7 x 6 m (yerel x simetrik, kapı z = 0). Sokakta kapının yanında cepheye dik levha.
# KAPATMA: ENABLED = false → bu beş türe girilmez (kapıları eskisi gibi davranır). Tek tür için ic_temel3d.gd TURLER satırını sil.

const PS = preload("res://world3d/ic_sablon/personel3d.gd")   # v203 D5 çalışan modelleri
const ENABLED: bool = true
const EN_COK: int = 14
# etkileşim noktaları (yerel x, z)
const MUHTAR_MASA: Vector2 = Vector2(-0.4, 3.5)
const MUHTAR_PANO: Vector2 = Vector2(3.3, 2.3)
const MUHTAR_CAY: Vector2 = Vector2(-2.6, 4.9)
const MUHTAR_HARITA: Vector2 = Vector2(3.3, 4.0)
const TEZ_P: Vector2 = Vector2(0.0, 3.4)
const FOTO_P: Vector2 = Vector2(1.7, 2.2)
const MAKINE_P: Vector2 = Vector2(1.9, 2.6)
const AYNA_P: Vector2 = Vector2(-2.7, 1.9)
const ZIMPARA_P: Vector2 = Vector2(-2.1, 2.7)
const VITRIN_P: Vector2 = Vector2(-2.5, 3.2)

const AD: Dictionary = {"muhtar": "Muhtarlık", "kirtasiye": "Kırtasiye", "terzi": "Terzi", "kundura": "Kundura tamircisi", "cilingir": "Çilingir"}
const LEVHA: Dictionary = {"muhtar": "MUHTARLIK", "kirtasiye": "KIRTASİYE\nFOTOKOPİ", "terzi": "TERZİ", "kundura": "KUNDURA\nTAMİR", "cilingir": "ÇİLİNGİR\n7/24"}
const LEVHA_RENK: Dictionary = {"muhtar": Color(0.12, 0.2, 0.45), "kirtasiye": Color(0.8, 0.15, 0.15), "terzi": Color(0.35, 0.2, 0.45),
	"kundura": Color(0.4, 0.25, 0.12), "cilingir": Color(0.95, 0.78, 0.1)}
const LAF: Dictionary = {
	"muhtar": ["Muhtar bey, ikametgâh lazım. — İnternetten alınıyor. — Biliyorum, ama siz mühürleyince daha resmî oluyor.",
		"Bizim sokağın lambası yine yanmıyor. — Yazdım. — Geçen ay da yazmıştınız. — Geçen ay da yanmıyordu.",
		"Çay taze mi? — Muhtarlıkta çay hep tazedir, demlik hep eskidir.",
		"Pamuk'u gören olmuş mu? Beyaz kedi, bir gözü mavi.",
		"Yeni kiracı kim? — Öğrenciymiş. — Kaç kişiler? — Bir dediler, ama sabah dört ayakkabı vardı kapıda."],
	"kirtasiye": ["Abi iki nüsha, arkalı önlü. — Hangisi arka? — Fark etmez abi, ikisi de ön.",
		"Mavi kalem var mı? Islak imza istiyorlar, siyah kurumuş sayılıyormuş.",
		"Spiral 40 lira mı? Ödev 20 sayfa zaten.",
		"Makine yine kâğıt yuttu! — Isınsın biraz, sabahtan beri sınav notu çekiyor.",
		"Kimlik fotokopisi; ön yüz, arka yüz, bir de yedek. Devlet dairesi yedek ister."],
	"terzi": ["Paçayı ne kadar alalım? — Ayakkabıya değsin ama yere değmesin. — Yani tam ölçü. — Yani tam ölçü.",
		"Bu ceket babamdan kaldı, bana olur mu? — Olur. Babanın omuzlarını da alırsak.",
		"Yarın düğün var, bugün yetişir mi? — Yetişir. Siz de yetişin, 18.00'de kapatıyorum.",
		"Fermuar mı değişecek, pantolon mu? Fermuar daha pahalı olabilir, söyleyeyim.",
		"Usta, bel biraz dar. — Bel değil kardeşim, bayram."],
	"kundura": ["Ökçe aşınmış, sol tarafa basıyorsun. Hayatında da öyle misin?",
		"Bu ayakkabıyı geçen kış bırakmışım. — Hâlâ burada, rafta numaran 48.",
		"Pençe mi, yarım pençe mi? — Hangisi daha çok dayanır? — Hangisini daha az yürürsen.",
		"Boya mı istersin, cila mı? İkisini birden ister herkes, sonra 'parlak oldu' der.",
		"Fermuar değişti, artık kilitlenmiyor. — Yani bozuk mu? — Hayır, artık kilitlenmiyor."],
	"cilingir": ["Kapıda mı kaldınız? — Hayır, anahtar kopyası. — Ooo, ne güzel, sakin bir müşteri.",
		"Bu anahtar çelik kapının mı? — Hayır, kömürlüğün. — O zaman beş dakika.",
		"Kopyası tutmazsa getirin, değiştiririm. Tutmayan kopya değil, kapı.",
		"Gece üçte aradılar: 'Kapıda kaldık.' Gittim, kapı açıkmış, itmeyi denememişler.",
		"Kilitler hep aynı; insanlar her gün başka türlü kaybediyor."],
}
const SOHBET: Dictionary = {
	"muhtar": ["\"Zabıta bey, mahalle dediğin bir büyük aile; kavgası da büyük, düğünü de.\"",
		"\"Muhtarlıkta en çok ne istenir biliyor musunuz? İkametgâh değil: 'Şu komşuyla bir konuşur musunuz?'\"",
		"\"Benden önceki muhtar otuz yıl oturdu bu masada. Sandalye hâlâ onun belinin şeklinde.\""],
	"kirtasiye": ["\"Okul açılınca dükkân festival, sınav haftası savaş alanı; arada ben fotokopiyle konuşuyorum.\"",
		"\"Herkes dijital diyor. Sonra gelip her şeyin çıktısını alıyor.\""],
	"terzi": ["\"Zabıta üniforması zor iştir; cebi çok, dikişi çok, sahibi hep koşar.\"",
		"\"Kırk yıldır paça kısaltıyorum. Bir kere uzatmak istediler; o gün kapattım, eve gittim, düşündüm.\""],
	"kundura": ["\"Ayakkabıya bakınca adamı tanırım: sen çok yürüyorsun ama koşmuyorsun. Zabıta değil mi?\"",
		"\"Eskiden herkes tamir ettirirdi. Şimdi atıyorlar, sonra pişman olup buraya getiriyorlar.\""],
	"cilingir": ["\"Kilit insanı dürüst tutar; açmasını bilen ben de dürüst kalayım diye kimlik sorarım.\"",
		"\"Gece aranırım, gündüz unutulurum. Çilingirlik böyle bir meslek.\""],
}


static func acik_ozel(_v: Dictionary) -> bool:
	return false


static func _tur_of(v: Dictionary) -> String:
	var n: String = String(v.get("n", ""))
	if n.contains("Muhtarlığı"):
		return "muhtar"
	if n.contains("Çilingir"):
		return "cilingir"
	if n.contains("Kundura") or n.contains("Ayakkabı Tamir"):
		return "kundura"
	if n.contains("Terzi"):
		return "terzi"
	return "kirtasiye"


var _tur: String = ""


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_tur = String(t.tip)
	match _tur:
		"muhtar":
			_kur_muhtar(t, st, gl, wn)
		"kirtasiye":
			_kur_dukkan(t, st, gl, wn, Color(0.95, 0.95, 0.93), Color(0.72, 0.15, 0.15))
			_kur_kirtasiye(t, st, gl)
		"terzi":
			_kur_dukkan(t, st, gl, wn, Color(0.93, 0.88, 0.8), Color(0.45, 0.3, 0.2))
			_kur_terzi(t, st, gl)
		"kundura":
			_kur_dukkan(t, st, gl, wn, Color(0.86, 0.82, 0.72), Color(0.35, 0.22, 0.12))
			_kur_kundura(t, st, gl)
		_:
			_kur_dukkan(t, st, gl, wn, Color(0.88, 0.88, 0.86), Color(0.3, 0.3, 0.33))
			_kur_cilingir(t, st, gl)


func _kur_muhtar(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var lac: Color = Color(0.12, 0.2, 0.45)
	t._oda(st, gl, wn, -4.0, 4.0, 6.5, 2.9, Color(0.78, 0.74, 0.66), Color(0.72, 0.68, 0.6), Color(0.94, 0.92, 0.86), Color(0.55, 0.42, 0.28), 1.0, Color(0.96, 0.96, 0.94), 0.5)
	# muhtar masası + koltuğu
	var ahsap: Color = Color(0.45, 0.3, 0.18)
	t._b(st, -1.2, 0.0, 4.2, 1.2, 0.73, 5.0, ahsap)
	t._b(st, -1.25, 0.73, 4.15, 1.25, 0.77, 5.05, ahsap.lightened(0.15))
	t._b(st, -1.18, 0.77, 4.25, 1.18, 0.775, 4.95, Color(0.2, 0.35, 0.25))                # yeşil masa çuhası
	t._b(st, 0.45, 0.775, 4.4, 0.6, 0.9, 4.55, Color(0.2, 0.2, 0.22))                     # mühür sapı
	t._b(st, 0.42, 0.775, 4.37, 0.63, 0.8, 4.58, Color(0.7, 0.1, 0.12))                   # ıstampa
	t._b(st, -0.6, 0.775, 4.35, -0.05, 0.8, 4.75, Color(0.92, 0.9, 0.82))                 # açık defter
	t._b(st, -1.05, 0.775, 4.5, -0.8, 0.86, 4.75, Color(0.15, 0.15, 0.16))                # masa telefonu
	t._b(st, 0.85, 0.775, 4.35, 0.92, 0.86, 4.42, Color(0.85, 0.45, 0.2, 1.0))            # ince belli bardak
	t._b(st, 0.75, 0.775, 4.75, 1.15, 0.8, 4.98, Color(0.85, 0.8, 0.55))                  # dosya yığını
	t._b(st, 0.75, 0.8, 4.76, 1.14, 0.83, 4.97, Color(0.35, 0.55, 0.85))
	t._sandalye(st, 0.0, 5.55, 0.0, false, Color(0.25, 0.18, 0.12))
	t._blk(-1.25, 4.15, 1.25, 5.9)
	t._levha(st, String(t._v.get("n", "MUHTARLIK")).to_upper(), 0.0, 2.35, 4.6, 0.38, lac, Color(1, 1, 1), 30)
	t._yazi("Hizmet saatleri 09.00-17.00\nÖğle arası: muhtar çay içiyor", Vector3(-2.6, 1.7, 6.42), PI, 18, Color(0.25, 0.25, 0.28))
	# dosya dolabı (arka sağ)
	t._b(st, 2.6, 0.0, 6.0, 3.95, 1.9, 6.5, Color(0.55, 0.57, 0.6))
	for k in range(4):
		t._b(st, 2.65, 0.15 + float(k) * 0.45, 5.98, 3.9, 0.17 + float(k) * 0.45, 6.0, Color(0.35, 0.36, 0.38))
	t._blk(2.6, 5.95, 4.0, 6.5)
	# çay ocağı (arka sol): tezgâh, çaydanlık, bardak tepsisi
	t._b(st, -3.95, 0.0, 5.6, -2.6, 0.9, 6.5, Color(0.85, 0.85, 0.82))
	t._b(st, -3.7, 0.9, 5.9, -3.3, 0.95, 6.3, Color(0.2, 0.2, 0.2))
	t._b(gl, -3.65, 0.95, 5.95, -3.35, 0.96, 6.25, Color(0.9, 0.3, 0.1))                  # ocak közü
	t._b(st, -3.62, 0.96, 5.97, -3.38, 1.18, 6.23, Color(0.8, 0.8, 0.82))                 # alt demlik
	t._b(st, -3.58, 1.18, 6.01, -3.42, 1.32, 6.19, Color(0.86, 0.86, 0.88))               # üst demlik
	t._b(st, -3.1, 0.9, 5.8, -2.7, 0.92, 6.2, Color(0.7, 0.6, 0.3))                       # tepsi
	for bi in range(4):
		var bx: float = float(bi % 2) * 0.18
		var bz: float = float(bi >> 1) * 0.18
		t._b(st, -3.05 + bx, 0.92, 5.85 + bz, -2.98 + bx, 1.0, 5.92 + bz, Color(0.75, 0.3, 0.15))
	t._blk(-4.0, 5.6, -2.6, 6.5)
	# bekleme sandalyeleri (sol duvar, odaya bakar)
	for zc in [2.2, 2.85, 3.5]:
		t._sandalye(st, -3.55, float(zc), -PI * 0.5, false, Color(0.2, 0.3, 0.5))
	t._blk(-4.0, 1.95, -3.3, 3.75)
	# mahalle haritası (sağ duvar): bej adalar, gri sokaklar, mavi deniz şeridi
	t._b(st, 3.94, 1.1, 3.1, 4.0, 2.3, 4.9, Color(0.35, 0.25, 0.15))
	t._b(st, 3.92, 1.15, 3.15, 3.94, 2.25, 4.85, Color(0.7, 0.7, 0.68))
	var rng: RandomNumberGenerator = t._rng
	for iy in range(4):
		for iz in range(6):
			var y0: float = 1.2 + float(iy) * 0.255
			var z0: float = 3.2 + float(iz) * 0.27
			var c: Color = Color(0.92, 0.86, 0.7) if rng.randf() < 0.8 else Color(0.55, 0.75, 0.45)
			t._b(st, 3.91, y0, z0, 3.92, y0 + 0.2, z0 + 0.22, c)
	t._b(st, 3.905, 1.15, 3.15, 3.91, 1.25, 4.85, Color(0.3, 0.55, 0.8))
	t._b(gl, 3.9, 1.9, 4.1, 3.905, 1.95, 4.15, Color(0.95, 0.15, 0.1))                    # "buradasınız" iğnesi
	t._yazi("MAHALLE HARİTASI", Vector3(3.89, 2.38, 4.0), -PI * 0.5, 20, Color(0.2, 0.2, 0.25))
	# ilan panosu (sağ duvar, ön): mantar pano + kâğıtlar
	t._b(st, 3.94, 1.0, 1.7, 4.0, 2.1, 2.9, Color(0.6, 0.45, 0.28))
	for pi_ in range(6):
		var pz: float = 1.78 + float(pi_ % 3) * 0.37
		var py: float = 1.1 + (0.5 if pi_ >= 3 else 0.0)
		t._b(st, 3.92, py, pz, 3.94, py + 0.38 - rng.randf() * 0.08, pz + 0.3, Color(0.97, 0.96, 0.9) if pi_ != 2 else Color(0.98, 0.9, 0.5))
	t._yazi("İLAN PANOSU\nKAYIP KEDİ: PAMUK", Vector3(3.89, 2.25, 2.3), -PI * 0.5, 18, Color(0.15, 0.15, 0.18))
	t._lamba(st, gl, -1.8, 3.0, true, Color(1.0, 0.97, 0.88))
	t._lamba(st, gl, 1.8, 3.0, true, Color(1.0, 0.97, 0.88))


# 7 x 6 m tek oda dükkân kabuğu + arka tezgâh
func _kur_dukkan(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool, duvar: Color, vurgu: Color) -> void:
	t._oda(st, gl, wn, -3.5, 3.5, 6.0, 3.0, Color(0.6, 0.58, 0.55), Color(0.54, 0.52, 0.5), duvar, vurgu, 0.12, Color(0.95, 0.95, 0.93), 0.5)
	t._b(st, -2.5, 0.0, 4.0, 2.5, 0.95, 4.6, vurgu.lightened(0.25))
	t._b(st, -2.55, 0.95, 3.95, 2.55, 1.0, 4.65, Color(0.85, 0.8, 0.7))
	t._b(st, -2.2, 1.0, 4.2, -1.75, 1.2, 4.5, Color(0.2, 0.2, 0.22))                     # yazar kasa
	t._b(gl, -2.15, 1.2, 4.22, -1.8, 1.28, 4.24, Color(0.4, 0.9, 0.5))
	t._blk(-2.55, 3.95, 2.55, 4.65)
	t._lamba(st, gl, -1.5, 2.8, true, Color(1.0, 0.98, 0.92))
	t._lamba(st, gl, 1.5, 2.8, true, Color(1.0, 0.98, 0.92))


# Duvara dik raf + üstünde renkli kutular (sx: −1 sol duvar, +1 sağ duvar; z0..z1)
func _yan_raf(t, st: SurfaceTool, sx: float, z0: float, z1: float, kat: int, renk: Array, kh0: float, kh1: float) -> void:
	var xw: float = 3.5 * sx
	var xi: float = xw - 0.4 * sx
	t._b(st, minf(xw, xi), 0.0, z0, maxf(xw, xi), 2.3, z1, Color(0.82, 0.8, 0.76))
	var rng: RandomNumberGenerator = t._rng
	for k in range(kat):
		var y: float = 0.3 + float(k) * (2.0 / float(kat))
		t._b(st, minf(xw, xi) - 0.01, y - 0.02, z0, maxf(xw, xi) + 0.01, y, z1, Color(0.7, 0.68, 0.64))
		var z: float = z0 + 0.08
		while z < z1 - 0.18:
			var w: float = rng.randf_range(0.06, 0.2)
			var hh: float = rng.randf_range(kh0, kh1)
			var x0: float = xi - 0.02 * sx
			t._b(st, minf(x0, x0 - 0.3 * sx), y, z, maxf(x0, x0 - 0.3 * sx), y + hh, z + w, renk[rng.randi() % renk.size()])
			z += w + 0.02
	t._blk(minf(xw, xi), z0, maxf(xw, xi), z1)


# Arka duvar (z = 6) boyunca raf + kutular
func _arka_raf(t, st: SurfaceTool, renk: Array, kh0: float, kh1: float, cift: bool) -> void:
	var rng: RandomNumberGenerator = t._rng
	t._b(st, -3.3, 0.0, 5.55, 3.3, 2.5, 6.0, Color(0.8, 0.78, 0.74))
	for k in range(4):
		var y: float = 0.35 + float(k) * 0.52
		t._b(st, -3.3, y - 0.03, 5.5, 3.3, y, 6.0, Color(0.68, 0.66, 0.62))
		var x: float = -3.2
		while x < 3.0:
			var c: Color = renk[rng.randi() % renk.size()]
			var w: float = rng.randf_range(0.07, 0.16)
			var hh: float = rng.randf_range(kh0, kh1)
			if cift:
				# ayakkabı çifti: iki alçak kutu + beyaz fiş
				t._b(st, x, y, 5.6, x + 0.11, y + 0.11, 5.9, c)
				t._b(st, x + 0.13, y, 5.6, x + 0.24, y + 0.11, 5.9, c)
				t._b(st, x + 0.06, y + 0.11, 5.62, x + 0.16, y + 0.17, 5.63, Color(0.97, 0.97, 0.95))
				x += 0.34
			else:
				t._b(st, x, y, 5.65, x + w, y + hh, 5.95, c)
				x += w + 0.025
	t._blk(-3.5, 5.5, 3.5, 6.0)


func _kur_kirtasiye(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	var renk: Array = [Color(0.85, 0.2, 0.2), Color(0.2, 0.45, 0.85), Color(0.95, 0.8, 0.2), Color(0.3, 0.7, 0.4), Color(0.95, 0.95, 0.95),
		Color(0.9, 0.5, 0.2), Color(0.6, 0.35, 0.75)]
	_arka_raf(t, st, renk, 0.22, 0.34, false)
	_yan_raf(t, st, -1.0, 1.6, 3.6, 4, renk, 0.25, 0.35)
	# fotokopi makinesi (sağ ön)
	t._b(st, 2.4, 0.0, 1.8, 3.35, 0.95, 2.7, Color(0.88, 0.88, 0.86))
	t._b(st, 2.4, 0.95, 1.8, 3.35, 1.05, 2.7, Color(0.3, 0.3, 0.32))                     # kapak
	t._b(gl, 2.45, 1.05, 1.85, 2.6, 1.07, 2.0, Color(0.3, 0.95, 0.4))                     # hazır ışığı
	t._b(st, 2.2, 0.55, 1.95, 2.4, 0.6, 2.55, Color(0.97, 0.97, 0.97))                    # çıkış tepsisi + kâğıt
	t._b(st, 2.3, 0.0, 1.85, 2.4, 0.3, 2.65, Color(0.6, 0.6, 0.6))
	t._blk(2.2, 1.8, 3.5, 2.7)
	# kalem standı (tezgâhın önü)
	t._b(st, 0.9, 1.0, 4.05, 1.5, 1.3, 4.3, Color(0.9, 0.9, 0.88))
	for ki in range(8):
		t._b(st, 0.95 + float(ki) * 0.065, 1.3, 4.12, 0.97 + float(ki) * 0.065, 1.45, 4.14, [Color(0.15, 0.3, 0.8), Color(0.1, 0.1, 0.1), Color(0.8, 0.1, 0.1)][ki % 3])
	t._yazi("FOTOKOPİ 3 ₺ · RENKLİ 10 ₺\nSPİRAL 40 ₺ · LAMİNASYON 25 ₺", Vector3(0.0, 2.72, 5.5), PI, 20, Color(0.7, 0.1, 0.1))
	t._yazi("Islak imza için\nMAVİ KALEM burada", Vector3(1.2, 1.62, 4.02), PI, 14, Color(0.15, 0.3, 0.8))
	t._yazi("Makineye\nyumruk atmayınız", Vector3(2.88, 1.35, 1.78), PI, 14, Color(0.25, 0.25, 0.28))


func _kur_terzi(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	var rng: RandomNumberGenerator = t._rng
	# arka duvar askılığı: boru + asılı giysiler (naylon kılıflı)
	t._b(st, -3.2, 2.05, 5.7, 3.2, 2.09, 5.74, Color(0.6, 0.6, 0.62))
	var x: float = -3.1
	var renk: Array = [Color(0.15, 0.15, 0.2), Color(0.3, 0.3, 0.35), Color(0.55, 0.15, 0.2), Color(0.85, 0.85, 0.82), Color(0.2, 0.3, 0.5), Color(0.45, 0.4, 0.3)]
	while x < 3.0:
		var w: float = rng.randf_range(0.08, 0.14)
		var alt: float = rng.randf_range(0.7, 1.25)
		t._b(st, x, alt, 5.55, x + w, 2.0, 5.9, renk[rng.randi() % renk.size()])
		t._b(st, x + w * 0.5 - 0.005, 2.0, 5.72, x + w * 0.5 + 0.005, 2.06, 5.73, Color(0.5, 0.5, 0.5))
		x += w + 0.03
	t._blk(-3.5, 5.5, 3.5, 6.0)
	t._yazi("PAÇA · FERMUAR · DARALTMA · TADİLAT", Vector3(0.0, 2.6, 5.95), PI, 20, Color(0.35, 0.2, 0.45))
	# dikiş makinesi masası (sağ) + terzinin sandalyesi
	t._b(st, 2.2, 0.0, 2.0, 3.3, 0.74, 3.2, Color(0.4, 0.28, 0.18))
	t._b(st, 2.15, 0.74, 1.95, 3.35, 0.77, 3.25, Color(0.5, 0.36, 0.22))
	t._b(st, 2.45, 0.77, 2.3, 3.05, 0.9, 2.55, Color(0.92, 0.92, 0.88))                   # makine gövdesi
	t._b(st, 2.85, 0.9, 2.3, 3.05, 1.15, 2.55, Color(0.92, 0.92, 0.88))
	t._b(st, 2.45, 1.08, 2.33, 3.05, 1.17, 2.52, Color(0.92, 0.92, 0.88))                 # kol
	t._b(st, 2.5, 0.9, 2.38, 2.56, 1.08, 2.46, Color(0.7, 0.7, 0.72))                     # iğne
	t._b(gl, 2.48, 1.02, 2.36, 2.58, 1.06, 2.5, Color(1.0, 0.95, 0.75))                   # makine lambası
	t._b(st, 2.3, 0.77, 2.65, 2.9, 0.79, 3.1, Color(0.75, 0.2, 0.25))                     # dikilen kumaş
	t._sandalye(st, 2.75, 3.6, 0.0, true, Color(0.3, 0.22, 0.15))
	t._blk(2.15, 1.95, 3.5, 3.85)
	# manken (sol orta): ayak, gövde, yarım dikilmiş ceket
	t._b(st, -2.75, 0.0, 2.75, -2.45, 0.05, 3.05, Color(0.2, 0.2, 0.2))
	t._b(st, -2.62, 0.05, 2.88, -2.58, 1.0, 2.92, Color(0.3, 0.3, 0.3))
	t._b(st, -2.8, 1.0, 2.8, -2.4, 1.6, 3.0, Color(0.9, 0.85, 0.75))
	t._b(st, -2.83, 1.1, 2.78, -2.37, 1.58, 2.85, Color(0.2, 0.25, 0.4))
	t._b(st, -2.66, 1.6, 2.86, -2.54, 1.68, 2.94, Color(0.9, 0.85, 0.75))
	t._blk(-2.85, 2.75, -2.35, 3.05)
	# deneme kabini (sol arka): perde
	t._b(st, -3.5, 2.1, 4.6, -2.35, 2.13, 5.5, Color(0.6, 0.6, 0.62))
	t._b(st, -2.4, 0.15, 4.6, -2.36, 2.1, 5.5, Color(0.6, 0.15, 0.2))
	t._b(st, -3.5, 0.15, 4.58, -2.36, 2.1, 4.62, Color(0.6, 0.15, 0.2))
	t._blk(-3.5, 4.55, -2.35, 5.5)
	# boy aynası (sol duvar ön)
	t._b(st, -3.5, 0.2, 1.55, -3.44, 2.1, 2.25, Color(0.4, 0.3, 0.2))
	t._b(gl, -3.44, 0.3, 1.62, -3.42, 2.0, 2.18, Color(0.55, 0.62, 0.68))
	# tezgâhta ütü + mezura
	t._b(st, -0.6, 1.0, 4.15, -0.25, 1.12, 4.35, Color(0.85, 0.85, 0.88))
	t._b(st, 0.3, 1.0, 4.2, 1.6, 1.01, 4.28, Color(0.95, 0.85, 0.2))


func _kur_kundura(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	var renk: Array = [Color(0.12, 0.1, 0.08), Color(0.35, 0.2, 0.1), Color(0.5, 0.32, 0.18), Color(0.15, 0.15, 0.18), Color(0.6, 0.1, 0.12), Color(0.85, 0.82, 0.75)]
	_arka_raf(t, st, renk, 0.1, 0.12, true)
	_yan_raf(t, st, 1.0, 1.6, 3.4, 4, renk, 0.09, 0.13)
	# demir pabuç (örs) + çekiç tezgâhta
	t._b(st, 0.2, 1.0, 4.2, 0.35, 1.35, 4.35, Color(0.25, 0.25, 0.27))
	t._b(st, 0.1, 1.35, 4.15, 0.5, 1.45, 4.4, Color(0.3, 0.3, 0.32))
	t._b(st, 0.7, 1.0, 4.25, 1.0, 1.03, 4.3, Color(0.45, 0.3, 0.2))
	t._b(st, 0.95, 1.0, 4.22, 1.05, 1.06, 4.33, Color(0.35, 0.35, 0.37))
	t._b(st, 1.3, 1.0, 4.15, 1.7, 1.12, 4.45, Color(0.35, 0.2, 0.1))                     # tamir bekleyen bot
	# zımpara-cila makinesi (sol): uzun gövde + iki teker
	t._b(st, -3.45, 0.0, 2.0, -2.65, 0.95, 3.4, Color(0.3, 0.38, 0.35))
	var teker: Array = [Color(0.55, 0.45, 0.3), Color(0.2, 0.2, 0.2), Color(0.75, 0.7, 0.6)]
	for ti in range(3):
		var zc: float = 2.3 + float(ti) * 0.43
		t._b(st, -2.95, 0.95, zc - 0.15, -2.75, 1.25, zc + 0.15, teker[ti])
	t._b(gl, -3.4, 0.6, 2.05, -3.3, 0.68, 2.12, Color(0.95, 0.3, 0.1))
	t._blk(-3.5, 2.0, -2.6, 3.4)
	t._yazi("PENÇE · ÖKÇE · FERMUAR · BOYA", Vector3(0.0, 2.72, 5.5), PI, 20, Color(0.4, 0.22, 0.1))
	t._yazi("30 gün içinde alınmayan ayakkabıdan\ndükkânımız sorumlu değildir.", Vector3(-1.4, 1.62, 3.94), PI, 13, Color(0.25, 0.25, 0.28))


func _kur_cilingir(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	var rng: RandomNumberGenerator = t._rng
	# anahtar taslağı duvarı (arka): delikli pano + yüzlerce taslak
	t._b(st, -3.0, 1.0, 5.9, 3.0, 2.55, 6.0, Color(0.75, 0.72, 0.65))
	for iy in range(8):
		for ix in range(34):
			if rng.randf() < 0.12:
				continue
			var x0: float = -2.9 + float(ix) * 0.172
			var y0: float = 1.07 + float(iy) * 0.18
			var c: Color = Color(0.82, 0.68, 0.3) if rng.randf() < 0.6 else Color(0.75, 0.76, 0.78)
			t._b(st, x0, y0, 5.87, x0 + 0.05, y0 + 0.12, 5.9, c)
	t._b(st, -3.4, 0.0, 5.6, 3.4, 0.95, 6.0, Color(0.5, 0.5, 0.52))                      # alt dolap
	t._blk(-3.5, 5.6, 3.5, 6.0)
	t._yazi("ACİL ÇİLİNGİR 7/24 · ANAHTAR KOPYALAMA · KİLİT DEĞİŞİMİ", Vector3(0.0, 2.75, 5.85), PI, 18, Color(0.6, 0.45, 0.0))
	# kopyalama makinesi (tezgâhta): gövde, iki mengene, freze teker
	t._b(st, 0.4, 1.0, 4.15, 1.3, 1.25, 4.5, Color(0.3, 0.35, 0.45))
	t._b(st, 0.5, 1.25, 4.2, 0.7, 1.35, 4.4, Color(0.7, 0.7, 0.72))
	t._b(st, 1.0, 1.25, 4.2, 1.2, 1.35, 4.4, Color(0.7, 0.7, 0.72))
	t._b(st, 0.78, 1.25, 4.38, 0.92, 1.45, 4.48, Color(0.55, 0.55, 0.58))
	t._b(gl, 1.22, 1.15, 4.14, 1.28, 1.2, 4.15, Color(0.95, 0.2, 0.1))
	# kilit vitrini (sol duvar): cam kasa + içinde kilitler
	t._b(st, -3.5, 0.0, 2.0, -2.9, 0.9, 4.4, Color(0.4, 0.4, 0.42))
	t._b(st, -3.5, 0.9, 2.0, -2.9, 1.6, 2.03, Color(0.4, 0.4, 0.42))
	t._b(st, -3.5, 0.9, 4.37, -2.9, 1.6, 4.4, Color(0.4, 0.4, 0.42))
	t._b(st, -3.5, 1.6, 2.0, -2.9, 1.63, 4.4, Color(0.75, 0.85, 0.9))
	t._b(gl, -3.46, 1.55, 2.1, -3.4, 1.58, 4.3, Color(1.0, 0.97, 0.9))
	for li in range(6):
		var lz: float = 2.15 + float(li) * 0.36
		t._b(st, -3.35, 0.9, lz, -3.1, 1.05 + float(li % 2) * 0.08, lz + 0.18, [Color(0.82, 0.68, 0.3), Color(0.6, 0.6, 0.62), Color(0.2, 0.2, 0.22)][li % 3])
	t._blk(-3.5, 2.0, -2.9, 4.4)
	# çelik kapı numunesi (sağ duvar)
	t._b(st, 3.38, 0.0, 1.9, 3.5, 2.15, 3.0, Color(0.42, 0.26, 0.16))
	t._b(st, 3.34, 1.0, 2.05, 3.38, 1.06, 2.25, Color(0.85, 0.7, 0.3))
	t._b(st, 3.36, 0.2, 2.0, 3.38, 2.0, 2.9, Color(0.38, 0.23, 0.14))
	t._yazi("ÇELİK KAPI\n5 YIL GARANTİ", Vector3(3.33, 2.4, 2.45), -PI * 0.5, 18, Color(0.3, 0.3, 0.32))
	t._b(gl, -0.4, 2.62, 5.84, 0.4, 2.66, 5.86, Color(1.0, 0.85, 0.2))


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var h: float = Game.hour()
	match String(t.tip):
		"muhtar":
			_oturt(t, PS.ad("muhtar", "yaya_amca_3" if rng.randf() < 0.6 else "yaya_amca_1"), 0.0, 5.55, 0.0)
			t._isci("yaya_esnaf_2", -2.95, 5.1, PI * 0.15, "cay")                         # aza / çaycı
			var adet: int = rng.randi() % 4
			var havuz: Array = ["yaya_teyze_1", "yaya_amca_2", "yaya_teyze_3", "yaya_teyze_2", "yaya_amca_1"]
			for i in range(adet):
				_oturt(t, String(havuz[rng.randi() % havuz.size()]), -3.55, 2.2 + float(i) * 0.65, -PI * 0.5)
			if rng.randf() < 0.7:
				t._isci(String(havuz[rng.randi() % havuz.size()]), 0.9, 3.55, PI, "konus")
		"kirtasiye":
			t._isci("yaya_esnaf_1", 0.0, 5.1, 0.0, "kasa")
			var sinav: bool = h >= 8.0 and h < 17.0
			var n: int = (1 + rng.randi() % 3) if sinav else rng.randi() % 2
			for i2 in range(n):
				var qp: Vector2 = [Vector2(1.75, 2.25), Vector2(1.2, 2.85), Vector2(0.85, 3.35)][i2]
				t._isci("ogrenci" if rng.randf() < 0.6 else "yaya_genc_1", qp.x, qp.y, -PI * 0.5 if i2 == 0 else -PI * 0.75, "kasa" if i2 == 0 else "dur")
		"terzi":
			_oturt(t, "yaya_amca_2", 2.75, 3.6, 0.0)
			t._isci("yaya_teyze_2", 0.0, 5.1, 0.0, "izgara")                                # ütüdeki kalfa
			if rng.randf() < 0.6:
				t._isci("yaya_genc_3" if rng.randf() < 0.5 else "yaya_teyze_1", -0.6, 3.3, PI, "konus")
		"kundura":
			t._isci("yaya_amca_1", 0.3, 5.0, 0.0, "izgara")
			if rng.randf() < 0.55:
				t._isci("yaya_amca_2" if rng.randf() < 0.5 else "yaya_genc_2", -0.8, 3.3, PI, "konus")
		_:
			t._isci("yaya_esnaf_3", 0.85, 5.05, 0.0, "izgara")
			if rng.randf() < 0.5:
				t._isci("yaya_genc_2" if rng.randf() < 0.5 else "yaya_teyze_3", -0.3, 3.3, PI, "dur")


# Oturan kişi (kalça koltukta): eczane tansiyon köşesindeki düzenle aynı.
func _oturt(t, ad: String, x: float, z: float, yaw: float) -> void:
	if t._npc.size() >= EN_COK:
		return
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return
	var hp: Vector3 = Vector3(x, 0.53, z)
	var b: Basis = Basis(Vector3.UP, yaw)
	(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = ""
	t._npc.append({"d": d, "kip": "koltuk", "sd": x * 2.3 + z, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func adim(_t, _delta: float, _lp: Vector2) -> void:
	pass


# ---------- etkileşim ----------
func hud(t, lp: Vector2) -> Dictionary:
	match String(t.tip):
		"muhtar":
			if lp.distance_to(MUHTAR_MASA) < 1.2:
				return {"prompt": "Muhtar", "prompt_sub": "E: ikametgâh · dedikodu · ihbar var mı?", "prompt_key": "E"}
			if lp.distance_to(MUHTAR_PANO) < 1.0:
				return {"prompt": "İlan panosu", "prompt_sub": "E: ilanları oku", "prompt_key": "E"}
			if lp.distance_to(MUHTAR_HARITA) < 1.0:
				return {"prompt": "Mahalle haritası", "prompt_sub": "E: bak", "prompt_key": "E"}
			if lp.distance_to(MUHTAR_CAY) < 1.0:
				return {"prompt": "Çay ocağı", "prompt_sub": "E: çay iç (ikram)", "prompt_key": "E"}
		"kirtasiye":
			if lp.distance_to(FOTO_P) < 0.9:
				return {"prompt": "Fotokopi makinesi", "prompt_sub": "E: kendin çek", "prompt_key": "E"}
		"terzi":
			if lp.distance_to(AYNA_P) < 0.9:
				return {"prompt": "Boy aynası", "prompt_sub": "E: üniformana bak", "prompt_key": "E"}
		"kundura":
			if lp.distance_to(ZIMPARA_P) < 0.9:
				return {"prompt": "Cila makinesi", "prompt_sub": "E: bak", "prompt_key": "E"}
		"cilingir":
			if lp.distance_to(VITRIN_P) < 1.0:
				return {"prompt": "Kilit vitrini", "prompt_sub": "E: incele", "prompt_key": "E"}
	if String(t.tip) != "muhtar" and lp.distance_to(TEZ_P) < 1.2:
		return {"prompt": String(AD.get(t.tip, "Usta")), "prompt_sub": "E: alışveriş · sohbet · denetim", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var tur: String = String(t.tip)
	var m = t._wd.main
	var ad: String = String(t._v.get("n", ""))
	var rng: RandomNumberGenerator = t._rng
	if tur == "muhtar":
		if lp.distance_to(MUHTAR_MASA) < 1.2:
			var ops: Array = [
				{"t": "İkametgâh belgesi iste", "cb": _ikametgah},
				{"t": "Mahallede ne var ne yok?", "cb": _dedikodu.bind(t)},
				{"t": "İhbar var mı? (zabıta)", "cb": _ihbar.bind(t)}]
			if t._wd.get("pamuk") != null and bool(t._wd.pamuk.kayip()):
				ops.append({"t": "Kayıp kedi Pamuk'u gören oldu mu?", "cb": _pamuk.bind(t)})
			m.menu.open("%s — Muhtar" % ad, ops)
			return true
		if lp.distance_to(MUHTAR_PANO) < 1.0:
			Game.advance_minutes(2)
			var il: Array = ["İlan: \"KAYIP KEDİ — PAMUK. Beyaz, bir gözü mavi. Adını söyleyince gelmez, mama poşetini hışırdatın.\"",
				"İlan: \"Satılık kanepe, az kullanılmış. Üzerinde yalnız dedem uyudu (12 yıl).\"",
				"İlan: \"SU KESİNTİSİ: Salı 10.00-16.00.\" Altında geçen Salı'nın ilanı da duruyor; o da 10.00-16.00.",
				"İlan: \"Matematik özel ders verilir. Pazarlık payı yok, problem çözümü var.\"",
				"İlan: \"Apartman toplantısı Perşembe 20.00. Gündem: aidat, asansör, 3 numaranın ayakkabılığı.\"",
				"İlan: \"Bulunan anahtar muhtarlıkta. Anahtarlığında minik nazar boncuğu var.\" Altına biri \"Benim olabilir\" yazmış, numara bırakmamış."]
			Game.toast.emit(String(il[rng.randi() % il.size()]))
			return true
		if lp.distance_to(MUHTAR_HARITA) < 1.0:
			Game.advance_minutes(1)
			Game.toast.emit("Haritada kırmızı iğne \"BURADASINIZ\" diyor. Harita 1978 baskısı; bakkalın yerinde hâlâ \"bostan\" yazıyor.")
			return true
		if lp.distance_to(MUHTAR_CAY) < 1.0:
			_cay(t)
			return true
		return false
	if tur == "kirtasiye" and lp.distance_to(FOTO_P) < 0.9:
		Game.advance_minutes(3)
		var fl: Array = ["Kapağı açtın, kimliğini koydun, yeşil tuşa bastın. Makine düşündü, homurdandı, kâğıt yuttu. Kırtasiyeci: \"Isınsın abi, sabahtan beri sınav notu çekiyor.\"",
			"Fotokopi çıktı; kimliğindeki fotoğrafın yalnız kulağın var. Kırtasiyeci: \"Kenara dayamamışsın abi.\"",
			"Arkadaki öğrenci \"Abi 200 sayfam var, bir sayfa sizinkini araya alalım mı?\" dedi. Kibarca reddettin."]
		Game.toast.emit(String(fl[rng.randi() % fl.size()]))
		return true
	if tur == "terzi" and lp.distance_to(AYNA_P) < 0.9:
		Game.advance_minutes(1)
		if int(Game.flags.get("uniforma_paca", -1)) == Game.day:
			Game.toast.emit("Paçalar tam ayakkabıya değiyor, yere değmiyor. Aynadaki zabıta bugün çok resmî.")
		else:
			Game.toast.emit("Aynada sen: yelek bir beden büyük, paçalar ayakkabının üstünde iki katlanmış. Terzi uzaktan: \"Ben bir şey demeyeyim.\"")
		return true
	if tur == "kundura" and lp.distance_to(ZIMPARA_P) < 0.9:
		Game.toast.emit("Cila tekerleri dönüyor, dükkân krem ve yanık lastik kokuyor. Usta: \"Elini yaklaştırma, ayakkabı sanır.\"")
		return true
	if tur == "cilingir" and lp.distance_to(VITRIN_P) < 1.0:
		Game.toast.emit("Vitrinde kilitler: \"Asma kilit 120 ₺\", \"Barel 350 ₺\", \"Çelik kapı göbeği 900 ₺\". Usta: \"Pahalı kilit, ucuz hırsızdan korur; pahalı hırsıza ben bile bir şey diyemem.\"")
		return true
	if lp.distance_to(TEZ_P) < 1.2:
		var ops2: Array = _tezgah_ops(t, tur)
		var dk: String = "dukkan_den_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			ops2.append({"t": "Denetim: ruhsat, fiyat listesi, kaldırım (zabıta)", "cb": _denetim.bind(t, tur, dk)})
		ops2.append({"t": "Sohbet", "cb": _sohbet.bind(t, tur)})
		m.menu.open("%s — Cüzdan: %s ₺" % [ad, Game.fmt(Game.money)], ops2)
		return true
	return false


func _tezgah_ops(_t, tur: String) -> Array:
	match tur:
		"kirtasiye":
			return [
				{"t": "Kimlik fotokopisi (3 nüsha) — 9 ₺", "cb": _al.bind(9, "Üç nüsha kimlik fotokopisi: ön, arka, bir de yedek. Devlet dairesi yedek ister.")},
				{"t": "Mavi tükenmez kalem — 15 ₺", "cb": _al.bind(15, "Mavi kalem aldın. Tutanaklar bundan sonra \"ıslak imzalı\". Kırtasiyeci: \"Siyah kurumuş sayılıyor abi.\"")},
				{"t": "Şeffaf dosya + telli dosya — 25 ₺", "cb": _al.bind(25, "Telli dosya aldın. Bütün ceza makbuzların ilk kez bir arada; kendini düzenli hissettin.")}]
		"terzi":
			return [
				{"t": "Üniforma paçasını kısalt — 60 ₺ (20 dk)", "cb": _paca},
				{"t": "Kopan düğmeyi diktir", "cb": _dugme}]
		"kundura":
			return [
				{"t": "Ökçe yenile — 80 ₺ (15 dk)", "cb": _okce},
				{"t": "Boya + cila — 40 ₺", "cb": _cila}]
		_:
			return [
				{"t": "Anahtar kopyası (zabıta dolabı) — 50 ₺", "cb": _anahtar},
				{"t": "Asma kilit — 120 ₺", "cb": _al.bind(120, "Asma kilit aldın. Usta iki anahtar verdi: \"Birini kaybedersin, öbürünü de buraya getirirsin.\"")}]


func _al(fiyat: int, msg: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺, yetmiyor. Usta: \"Sonra getirirsin.\" Zabıta veresiye almaz; vazgeçtin." % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.advance_minutes(3)
	Game.stats_changed.emit()
	Game.toast.emit("%s (−%d ₺)" % [msg, fiyat])


func _paca() -> void:
	if Game.money < 60:
		Game.toast.emit("60 ₺ yok. Terzi: \"Paça bekler, sen bekleme.\"")
		return
	Game.money -= 60
	Game.stat("harcama", 60)
	Game.advance_minutes(20)
	Game.flags["uniforma_paca"] = Game.day
	Game.stats_changed.emit()
	Game.toast.emit("Deneme kabininde yirmi dakika eşofmanla bekledin. Paçalar tam ayakkabıya değiyor; terzi \"Şimdi zabıta oldun\" dedi. (−60 ₺)")


func _dugme() -> void:
	Game.advance_minutes(5)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Terzi düğmeyi iki dakikada dikti, para almadı: \"Esnafı denetleyenin düğmesi düşmesin.\" İlk kez denetlediğin biri sana iyilik yaptı. (Vicdan +1)")


func _okce() -> void:
	if Game.money < 80:
		Game.toast.emit("80 ₺ yok. Usta: \"Ökçe biraz daha dayanır; sen yokuştan inme.\"")
		return
	Game.money -= 80
	Game.stat("harcama", 80)
	Game.advance_minutes(15)
	Game.energy = mini(100, Game.energy + 4)
	Game.stats_changed.emit()
	Game.toast.emit("Yeni ökçeler çakıldı; ilk adımda tok bir \"tak\" sesi. Yürümek daha az yoruyor. (−80 ₺, +4 enerji)")


func _cila() -> void:
	if Game.money < 40:
		Game.toast.emit("40 ₺ yok. Usta bezle bir kez sildi: \"Bu benden.\"")
		return
	Game.money -= 40
	Game.advance_minutes(8)
	Game.flags["ayakkabi_boyali"] = Game.day
	Game.stats_changed.emit()
	Game.toast.emit("Boya, fırça, cila tekeri: ayakkabıların ayna gibi. Usta: \"Amir bakınca kendini görsün.\" (−40 ₺)")


func _anahtar() -> void:
	if Game.money < 50:
		Game.toast.emit("50 ₺ yok. Usta: \"Anahtar seni bekler, kapı beklemez ama.\"")
		return
	Game.money -= 50
	Game.advance_minutes(6)
	Game.stats_changed.emit()
	var l: Array = ["Makine vızıldadı, kıvılcım saçtı, beş dakikada kopya hazır. Usta kenarını eğeledi: \"Tutmazsa getir, tutar ama.\" (−50 ₺)",
		"Usta anahtarı ışığa tuttu, çentikleri saydı: \"Bu dolabın anahtarı değil, bu bir zarf açacağı.\" Yine de kopyaladı. (−50 ₺)"]
	Game.toast.emit(String(l[randi() % l.size()]))


func _sohbet(t, tur: String) -> void:
	Game.advance_minutes(4)
	var l: Array = SOHBET.get(tur, ["\"Kolay gelsin.\""])
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func _denetim(t, tur: String, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(10)
	if t._rng.randf() < 0.65:
		var iyi: Dictionary = {"kirtasiye": "Ruhsat duvarda, fiyat listesi asılı, fotokopi fiyatı listedekiyle aynı. Kırtasiyeci: \"Denetim için de çıktı alayım mı?\"",
			"terzi": "Ruhsat çerçevede, fiyat listesi elle yazılmış ama okunaklı. Terzi: \"Bir de kemerinizi deldireyim mi, bedava.\"",
			"kundura": "Ruhsat, fiyat listesi, yangın tüpü tamam. Usta: \"Tüp 1994'ten beri burada, hiç lazım olmadı, kontrolleri hep yapıldı.\"",
			"cilingir": "Ruhsat ve kimlik defteri tam: her kapı açışında kimlik yazılmış. Usta: \"Ben kapı açarım, hesap da veririm.\""}
		Game.toast.emit(String(iyi.get(tur, "Belgeler tamam.")))
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.stats_changed.emit()
	var kot: Dictionary = {"kirtasiye": "Kapı önündeki defter standı kaldırımın yarısını kapatmış, fiyat listesi asılmamış. Sözlü uyarı; stand içeri alındı. (Amir +1)",
		"terzi": "Fiyat listesi yok: \"Müşteriye göre\" diyor. Liste astırdın, terzi kalemi kulağının arkasından aldı. Sözlü uyarı. (Amir +1)",
		"kundura": "Kaldırıma tabure ve boya sandığı taşmış, yayalar dolaşıyor. Uyardın; usta \"Güneş içeri girmiyor\" dedi ama içeri aldı. (Amir +1)",
		"cilingir": "\"7/24 ACİL\" tabelası kaldırımın ortasında, ayaklı. Uyardın; usta tabelayı cepheye astı. (Amir +1)"}
	Game.toast.emit(String(kot.get(tur, "Sözlü uyarı. (Amir +1)")))


# ---------- muhtar ----------
func _ikametgah() -> void:
	Game.advance_minutes(10)
	Game.toast.emit("Muhtar gözlüğünü taktı: \"Artık internetten alınıyor evladım, ama madem geldin...\" Kâğıdı çıkardı, mühre hohladı, bastı. Mühür sesi bütün mahallede duyuldu.")


func _dedikodu(t) -> void:
	Game.advance_minutes(8)
	var l: Array = ["\"Üçüncü kattaki Nesrin Hanım'ın oğlu iş bulmuş, bankada. Hangi bankada? Ona daha karar verememişler.\"",
		"\"Köşedeki bakkal fiyatları yazmamış diyorlar. Ben bir şey demedim, siz duydunuz.\"",
		"\"Su idaresi Salı kazı yapacakmış. Geçen Salı da yapacaklardı. Çukur hâlâ orada; mahalle adını 'Salı' koydu.\"",
		"\"Pamuk kaybolmuş, ilanı astık. Üç kişi buldum diye geldi; üçü de başka kedi getirdi. Hepsini besliyoruz şimdi.\"",
		"\"Yeni kiracı geceleri bateri çalıyormuş. Dinledim, fena değil. Ama saat ikide değil.\"",
		"\"Bu mahallede herkes birbirini tanır. Tanımadığımız tek kişi apartman yöneticisi; o da aidat günü görünür.\""]
	Game.toast.emit("Muhtar sesini alçalttı: " + String(l[t._rng.randi() % l.size()]))


# Yakındaki (≤ 900 m) bir sokak olayını (kategori "olay") haritaya işaretler; günde bir kez.
func _ihbar(t) -> void:
	var k: String = "muhtar_ihbar_%d_%d" % [int(t._v.get("id", 0)), Game.day]
	Game.advance_minutes(6)
	if Game.flags.has(k):
		Game.toast.emit("Muhtar: \"Bugün söyleyeceğimi söyledim. Gerisi dedikodu, onu da çay ocağında anlatırım.\"")
		return
	Game.flags[k] = true
	var p: Vector2 = Game.venue_pos(t._v)
	var en: Dictionary = {}
	var bd: float = 900.0 * 8.0
	for v in Game.venues:
		if String(v.get("c", "")) != "olay":
			continue
		var d: float = Game.venue_pos(v).distance_to(p)
		if d < bd:
			bd = d
			en = v
	if en.is_empty() or t._wd == null or t._wd.main == null or t._wd.main.get("phone") == null:
		Game.toast.emit("Muhtar defterine baktı: \"Bu hafta sakin. Bir tek bizim apartmanın kapısı gıcırdıyor, o da zabıtalık değil.\"")
		return
	t._wd.main.phone.waypoint = Game.venue_pos(en)
	t._wd.main.phone.waypoint_name = String(en.get("n", "İhbar"))
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Muhtar defterini açtı: \"%s tarafında bir iş var, mahalle şikâyetçi. Ben söylemedim ama.\" Haritana işaretledin (%d m). (Vicdan +1)" % [String(en.get("n", "")), int(bd / 8.0)])


func _pamuk(t) -> void:
	Game.advance_minutes(5)
	Game.toast.emit(String(t._wd.pamuk.ipucu()))


func _cay(t) -> void:
	Game.advance_minutes(8)
	var k: String = "muhtar_cay_%d" % Game.day
	if Game.flags.has(k):
		Game.toast.emit("İkinci çay da geldi, ince belli bardakta. Aza: \"Muhtarlıkta çay saymayız.\" Sen saydın: üç.")
		return
	Game.flags[k] = true
	Game.energy = mini(100, Game.energy + 5)
	Game.stats_changed.emit()
	var l: Array = ["Aza çayı tavşan kanı doldurdu, iki şekerle uzattı: \"Muhtarlıkta çay bedava, sohbet zorunlu.\" (+5 enerji)",
		"Çay geldi; yanında bir tabak kuru pasta, \"Bakkal Nuri'nin oğlunun nişanından kaldı.\" (+5 enerji)"]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func laf() -> Array:
	return LAF.get(_tur, [])


func sohbet() -> Array:
	return SOHBET.get(_tur, [])


func giris(ad: String) -> String:
	var tur: String = _tur_of({"n": ad})
	match tur:
		"muhtar":
			return "%s. Çay kokusu, mühür mürekkebi, köşede bekleyen iki teyze; muhtar telefonda \"Tamam, yazıyorum\" diyor ama yazmıyor." % ad
		"kirtasiye":
			return "%s. Fotokopi makinesi sıcak, sıra kapıya dayanmış; herkesin elinde kimlik." % ad
		"terzi":
			return "%s. Dikiş makinesi tıkırdıyor; terzi ağzındaki toplu iğnelerle \"Hoş geldin\" diyemedi, başını salladı." % ad
		"kundura":
			return "%s. Deri, boya ve yapıştırıcı kokusu; rafta numaralı ayakkabılar sahiplerini bekliyor." % ad
	return "%s. Duvar boyu anahtar taslağı; makinenin sesi dişçiyi andırıyor." % ad


func cikis() -> String:
	return "Dışarı çıktın; sokak gürültüsü kapıdan içeri dolmaya hazır bekliyordu."


func kapali(_t, v: Dictionary) -> bool:
	if _tur_of(v) != "cilingir":
		return false
	Game.advance_minutes(2)
	Game.toast.emit("%s kapalı; camda sarı kâğıt: \"ACİL 7/24 — ARAYIN\". Aradın. \"Kapıda mı kaldınız?\" — \"Yok, zabıtayım, numara çalışıyor mu diye...\" — \"Çalışıyor abi.\" Kapattı." % String(v.get("n", "Çilingir")))
	return true


func kapali_hud(v: Dictionary) -> String:
	return " · E: acil numarayı ara" if _tur_of(v) == "cilingir" else ""


# ---------- sokak: kapının yanında cepheye dik iki yüzlü levha ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if not ENABLED:
		return []
	var tur: String = _tur_of(v)
	var c: Vector2 = a + f * 2.95 - r * 1.35
	var y0: float = float(t.zemin_y(c.x, c.y))
	var k0: Vector2 = c
	var k1: Vector2 = c - f * 0.8
	t._b(st, minf(k0.x, k1.x) - 0.02, y0 + 3.2, minf(k0.y, k1.y) - 0.02, maxf(k0.x, k1.x) + 0.02, y0 + 3.25, maxf(k0.y, k1.y) + 0.02, Color(0.3, 0.3, 0.32))
	var m0: Vector2 = c - f * 0.9 - r * 0.04
	var m1: Vector2 = c - f * 0.1 + r * 0.04
	var renk: Color = LEVHA_RENK.get(tur, Color(0.3, 0.3, 0.3))
	var isikli: bool = tur == "cilingir" or tur == "kirtasiye"
	t._b(gl if isikli else st, minf(m0.x, m1.x), y0 + 2.5, minf(m0.y, m1.y), maxf(m0.x, m1.x), y0 + 3.15, maxf(m0.y, m1.y), renk)
	var yc: Color = Color(0.1, 0.1, 0.1) if tur == "cilingir" else Color(1, 1, 1)
	for yon in [-1.0, 1.0]:
		var nr: Vector2 = r * float(yon)
		var lb: Label3D = Label3D.new()
		lb.text = String(LEVHA.get(tur, ""))
		lb.font = preload("res://fonts/Inter-Bold.otf")
		lb.font_size = 44
		lb.pixel_size = 0.004
		lb.outline_size = 0
		lb.shaded = false
		lb.modulate = yc
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var cc: Vector2 = c - f * 0.5 + nr * 0.05
		lb.position = Vector3(cc.x, y0 + 2.83, cc.y)
		lb.rotation.y = atan2(nr.x, nr.y)
		lb.double_sided = false
		lb.visibility_range_end = 70.0
		t._dis_root.add_child(lb)
	return []

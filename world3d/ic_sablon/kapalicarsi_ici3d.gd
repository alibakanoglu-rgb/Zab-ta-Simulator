extends RefCounted
# v344 D11+ kalan: Kapalıçarşı içi — "Kuyumcular Caddesi" (ic_temel3d.gd tür modülü). Tarif: docs/detay-gecesi.md §1 (D8 kuyumcu,
#  Kapalıçarşı) + YAPILACAKLAR "D11+ kalan: Kapalıçarşı içinde kuyumcular sokağı".
#  * Kapıdan (Nuruosmaniye kapısı havası) 46 m uzanan tonozlu çarşı sokağı: 4.8 m koridor, iki yanda 4.2 m'lik 10'ar dükkân.
#    Tonoz yarım daire (krem), her dükkân sınırında kırmızı-krem taş kuşaklı kemer, kemer aralarında tepe pencereleri
#    (gündüz ışık), koridorun ortasından sarkan mozaik lambalar. Dükkânların üstünde tabela bandı.
#  * İlk 28 m "KUYUMCULAR CAD.": 12 kuyumcu (kadife tezgâh, ışıl ışıl bilezik sıraları, bilezik panosu, beyaz tavan ışığı);
#    sonra "HALICILAR SOK.": halıcı, mozaik lambacı, seramikçi, çantacı (taklit!), peştemalci, antikacı. Sonda çarşı çeşmesi.
#  * İnsanlar: kuyumcu ustaları ve kapıda "Buyrun abla!" diyen çığırtkanlar, koridorda gezen kalabalık (vitrin önünde durur),
#    tepsiyle dükkân dükkân çay dağıtan çaycı (E: çay iste), "Destuuur!" diye geçen hamal, hafta içi rehberli turist grubu.
#  * E: kuyumcuda vitrin, gümüş yüzük pazarlığı (teklif → karşı teklif → arkandan seslenme), ayar damgası + etiket denetimi
#    (günde bir, dükkân başına); halıcıda çay + halı serme gösterisi; lambacıda mozaik lamba; çantacıda taklit ürün denetimi;
#    seramik/peştemal/antika alışverişi.
#  * Saat 08.30-19.00, Pazar kapalı (data/ic_mekan.json "kapalicarsi"; anahtar "Kapalıçarşı", kategori landmark).
# KAPATMA: ENABLED = false (ya da ic_temel3d.gd TURLER'den "kapalicarsi" satırını sil) → kapı eskisi gibi davranır.

const ENABLED: bool = true
const PS = preload("res://world3d/ic_sablon/personel3d.gd")
const D: float = 46.0
const CW: float = 2.4                 # koridor yarı genişliği
const DX: float = 5.6                 # dükkân arka duvarı
const Z0: float = 3.0                 # ilk dükkân
const DL: float = 4.2                 # dükkân boyu
const N_DUK: int = 10
const Y_KEMER: float = 4.4            # tonoz başlangıcı
const H: float = 7.2
const EN_COK: int = 24
const YURU_HIZ: float = 1.05
const STONE: Color = Color(0.86, 0.8, 0.68)
const STONE2: Color = Color(0.78, 0.71, 0.58)
const RED: Color = Color(0.62, 0.2, 0.14)
const WOOD: Color = Color(0.32, 0.19, 0.11)
const ALTIN: Color = Color(1.0, 0.8, 0.3)
const KADIFE: Color = Color(0.42, 0.06, 0.1)
const SOL: Array = ["k", "k", "k", "k", "k", "k", "hali", "lamba", "canta", "pestemal"]
const SAG: Array = ["k", "k", "k", "k", "k", "k", "lamba", "seramik", "hali", "antika"]
const KUY_AD: Array = ["Sarraf Nuri", "Bilezikçi Ahmet", "Zümrüt Kuyumculuk", "Hilal Altın", "Yakut Sarrafiye", "Kardeşler Kuyumculuk",
	"Çeyrekçi Rıfat", "Gramcı Selim", "Sedef Pırlanta", "Lale Takı", "Has Altın Mahmut", "Ayar Kuyumculuk"]
const DIGER_AD: Dictionary = {"hali": ["Halıcı Kemal", "Kilim Sarayı"], "lamba": ["Mozaik Lamba Orhan", "Işık Dünyası"],
	"canta": ["Çantacı Sefa"], "pestemal": ["Peştemalci Gülsüm"], "seramik": ["Çinici Nevzat"], "antika": ["Antikacı Hayri"]}
const TABELA_FON: Dictionary = {"k": Color(0.12, 0.1, 0.08), "hali": Color(0.45, 0.08, 0.1), "lamba": Color(0.1, 0.25, 0.4),
	"canta": Color(0.3, 0.2, 0.12), "pestemal": Color(0.1, 0.35, 0.35), "seramik": Color(0.1, 0.2, 0.5), "antika": Color(0.25, 0.22, 0.18)}
const CAGRI: Array = ["\"Buyrun abla, bakmak bedava!\"", "\"Abi bilezik var, bilezik! Gramı da bugün uygun!\"", "\"Gelin hanıma set lazım mı?\"",
	"\"Where are you from? Ah, İstanbul! Komşu!\"", "\"Çeyrek, yarım, tam, Ata... hepsi var, hepsi taze!\""]
const LAF: Array = ["Teyze vitrindeki bileziği gösterdi: \"Şu burgulu olan.\" Kuyumcu: \"Hangisi?\" Teyze: \"Hepsi burgulu zaten.\"",
	"İki kuyumcu karşılıklı dükkânlardan gram fiyatını bağırarak teyit ediyor.",
	"Turist parmağıyla halıyı sevdi; halıcı çayı çoktan söylemişti.",
	"\"Bu çarşıda kaybolmayan yok\" diyor bir amca; kendisi otuz yıldır kayboluyor.",
	"Çığırtkan: \"Bakmak bedava!\" Bakan: \"Almak?\" Çığırtkan: \"O da neredeyse bedava!\"",
	"Kemerin altında güvercin değil, serçe dolaşıyor. Esnaf ona bile \"buyrun\" dedi.",
	"Damat adayı: \"Bütçemiz şu kadar.\" Kayınvalide adayı: \"Bütçe değil, gelenek.\""]
const SOHBET: Array = ["\"Zabıta bey, bu çarşının altmış küsur sokağı var. Ben kırk yıldır üçünü biliyorum, yetiyor.\"",
	"\"Altın düşünce müşteri bekler, yükselince koşar. Biz her durumda çay içeriz.\"",
	"\"Eskiden kepenk yoktu burada, kapılar kapanınca çarşı kilitlenirdi. Şimdi de kilitleniyor ama alarm da var.\"",
	"\"Turist pazarlık bilmiyor diye fiyat yükselten olursa bize söyleyin; çarşının adı bir, hepimizin adı bir.\""]
const TUR_LAF: Array = ["Rehber: \"Here, more than four thousand shops. And more than four thousand glasses of tea, every day.\"",
	"Rehber: \"This is the Kuyumcular Caddesi — the street of the goldsmiths. Please, do not touch the glass. The glass is also expensive.\"",
	"Rehber kemeri gösterdi: \"Five hundred years old. The tea is fresh.\" Turistler önce kemeri, sonra çaycıyı fotoğrafladı.",
	"Rehber: \"Bargaining is a tradition. Smile, offer half, drink tea.\" Bir turist hemen çay istedi."]

var _yur: Array = []                 # gezenler {e, hz, x, bekle, durak, tip}
var _cayci: Dictionary = {}
var _hamal: Dictionary = {}
var _rehber: Dictionary = {}
var _takip: Array = []               # rehberin arkasındaki turistler {e, o: Vector2}
var _hamal_t: float = 0.0
var _rehber_t: float = 0.0


static func tip_at(s: int, i: int) -> String:
	if i < 0 or i >= N_DUK:
		return ""
	return String((SAG if s > 0 else SOL)[i])


static func ad_at(s: int, i: int) -> String:
	var tp: String = tip_at(s, i)
	if tp == "k":
		return String(KUY_AD[(i * 2 + (1 if s > 0 else 0)) % KUY_AD.size()])
	var l: Array = DIGER_AD.get(tp, ["Dükkân"])
	return String(l[(i + (1 if s > 0 else 0)) % l.size()])


# Türkçe büyük harf (i → İ, ı → I) tabela için.
static func buyuk(s: String) -> String:
	return s.replace("i", "İ").replace("ı", "I").to_upper()


static func acik_ozel(_v: Dictionary) -> bool:
	return false


# ---------- kurulum ----------
func _bx(t, st: SurfaceTool, xa: float, xb: float, y0: float, y1: float, z0: float, z1: float, col: Color) -> void:
	t._b(st, minf(xa, xb), y0, minf(z0, z1), maxf(xa, xb), y1, maxf(z0, z1), col)


func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	t._oda(st, gl, wn, -DX, DX, D, H, Color(0.7, 0.66, 0.58), Color(0.64, 0.6, 0.52), STONE, RED, 0.25, STONE2, 1.0)
	var rng: RandomNumberGenerator = t._rng
	# giriş geçidi (z 0..3): iki yan dolu taş, ön cephe pencereleri taşla örtülür, kapı üstünde yazı
	for s in [-1.0, 1.0]:
		_bx(t, st, s * CW, s * DX, 0.0, H, 0.0, Z0, STONE2)
		_bx(t, st, s * 0.8, s * CW, 0.0, Y_KEMER, 0.0, 0.08, STONE)
	_bx(t, st, -0.8, 0.8, 2.5, Y_KEMER, 0.0, 0.08, STONE)
	t._yazi("KAPALIÇARŞI", Vector3(0.0, 3.45, 0.1), 0.0, 44, RED)
	t._yazi("Hoş geldiniz · Welcome", Vector3(0.0, 2.95, 0.1), 0.0, 20, Color(0.3, 0.25, 0.2))
	# koridor tonozu (yarım daire, 12 dilim) + kemer kuşakları
	_tonoz(t, st, 0.0, D, CW, STONE, STONE, true)
	for i in range(N_DUK + 1):
		var zk: float = Z0 + float(i) * DL
		_kemer(t, st, zk)
	# tepe pencereleri ve sarkan mozaik lambalar (kemer aralarının ortası)
	var lamba_r: Array = [Color(0.95, 0.55, 0.2), Color(0.3, 0.6, 0.95), Color(0.9, 0.25, 0.3), Color(0.4, 0.85, 0.5)]
	for i2 in range(N_DUK):
		var zc: float = Z0 + (float(i2) + 0.5) * DL
		if i2 % 2 == 0:
			t._b(wn, -0.45, Y_KEMER + CW - 0.12, zc - 0.7, 0.45, Y_KEMER + CW - 0.08, zc + 0.7, Color.WHITE)
		else:
			t._b(st, -0.015, 5.25, zc - 0.015, 0.015, Y_KEMER + CW - 0.05, zc + 0.015, Color(0.2, 0.17, 0.12))
			t._kure(gl, Vector3(0.0, 5.0, zc), Vector3(0.26, 0.3, 0.26), lamba_r[(i2 >> 1) % lamba_r.size()], 5, 8)
			t._b(st, -0.12, 5.27, zc - 0.12, 0.12, 5.33, zc + 0.12, Color(0.55, 0.42, 0.2))
			var ol: OmniLight3D = OmniLight3D.new()
			ol.position = Vector3(0.0, 4.7, zc)
			ol.omni_range = 9.0
			ol.light_color = Color(1.0, 0.85, 0.65)
			ol.light_energy = 1.0
			ol.shadow_enabled = false
			t._root.add_child(ol)
			t._lights.append(ol)
	# dükkânlar
	for s2 in [-1, 1]:
		for i3 in range(N_DUK):
			_dukkan(t, st, gl, s2, i3, rng)
	# sokak levhaları (mavi plaka, pilastr üstünde)
	t._b(st, -CW - 0.02, 2.55, Z0 - 0.75, -CW + 0.03, 2.85, Z0 - 0.25, Color(0.1, 0.25, 0.55))
	t._yazi("KUYUMCULAR CAD.", Vector3(-CW + 0.05, 2.7, Z0 - 0.5), PI * 0.5, 16, Color(1, 1, 1))
	var zh: float = Z0 + 6.0 * DL
	t._b(st, CW - 0.03, 2.55, zh - 0.75, CW + 0.02, 2.85, zh - 0.25, Color(0.1, 0.25, 0.55))
	t._yazi("HALICILAR SOK.", Vector3(CW - 0.05, 2.7, zh - 0.5), -PI * 0.5, 16, Color(1, 1, 1))
	# sonda çarşı çeşmesi (arka duvar ortası)
	t._b(st, -1.1, 0.0, D - 0.5, 1.1, 2.6, D, Color(0.9, 0.88, 0.84))
	t._b(st, -0.9, 0.0, D - 0.9, 0.9, 0.55, D - 0.5, Color(0.82, 0.8, 0.76))
	t._b(gl, -0.8, 0.5, D - 0.85, 0.8, 0.53, D - 0.55, Color(0.55, 0.75, 0.8))
	t._b(st, -0.05, 1.0, D - 0.62, 0.05, 1.08, D - 0.5, Color(0.7, 0.6, 0.3))
	t._yazi("ÇARŞI ÇEŞMESİ\n— hayrına —", Vector3(0.0, 2.0, D - 0.52), PI, 18, RED)
	t._blk(-1.1, D - 0.95, 1.1, D)
	# yürünür alan ve kamera yalnız koridor (dükkânlar tezgâhla kapalı; kamera tonozun dışına çıkmasın)
	t._x0 = -CW + 0.05
	t._x1 = CW - 0.05
	t._h = 5.4                               # kamera tavanı: tonozun yan eteklerinin altında kalsın


# Yarım daire tonoz (normal içe). y0 = Y_KEMER, yarıçap r; za..zb boyunca.
func _tonoz(t, st: SurfaceTool, za: float, zb: float, r: float, c1: Color, c2: Color, bant: bool) -> void:
	var n: int = 12
	for k in range(n):
		var a0: float = PI * float(k) / float(n)
		var a1: float = PI * float(k + 1) / float(n)
		var am: float = (a0 + a1) * 0.5
		var p0: Vector2 = Vector2(r * cos(a0), Y_KEMER + r * sin(a0))
		var p1: Vector2 = Vector2(r * cos(a1), Y_KEMER + r * sin(a1))
		var col: Color = c1 if k % 2 == 0 else c2
		if bant and (k == 0 or k == n - 1):
			col = Color(0.75, 0.55, 0.3)          # tonoz eteğinde boyalı bordür
		t._q(st, Vector3(p0.x, p0.y, za), Vector3(p1.x, p1.y, za), Vector3(p1.x, p1.y, zb), Vector3(p0.x, p0.y, zb),
			Vector3(-cos(am), -sin(am), 0.0), col)


# Dükkân sınırındaki kemer kuşağı: tonozdan 0.22 m sarkan, kırmızı-krem taşlı (z ± 0.2).
func _kemer(t, st: SurfaceTool, zk: float) -> void:
	var n: int = 12
	var r0: float = CW - 0.22
	for k in range(n):
		var a0: float = PI * float(k) / float(n)
		var a1: float = PI * float(k + 1) / float(n)
		var am: float = (a0 + a1) * 0.5
		var col: Color = RED if k % 2 == 0 else STONE
		var i0: Vector2 = Vector2(r0 * cos(a0), Y_KEMER + r0 * sin(a0))
		var i1: Vector2 = Vector2(r0 * cos(a1), Y_KEMER + r0 * sin(a1))
		var o0: Vector2 = Vector2(CW * cos(a0), Y_KEMER + CW * sin(a0))
		var o1: Vector2 = Vector2(CW * cos(a1), Y_KEMER + CW * sin(a1))
		var za: float = zk - 0.2
		var zb: float = zk + 0.2
		t._q(st, Vector3(i0.x, i0.y, za), Vector3(i1.x, i1.y, za), Vector3(i1.x, i1.y, zb), Vector3(i0.x, i0.y, zb),
			Vector3(-cos(am), -sin(am), 0.0), col)
		for zz in [[za, -1.0], [zb, 1.0]]:
			var z: float = float(zz[0])
			t._q(st, Vector3(i0.x, i0.y, z), Vector3(i1.x, i1.y, z), Vector3(o1.x, o1.y, z), Vector3(o0.x, o0.y, z),
				Vector3(0.0, 0.0, float(zz[1])), col)
	# pilastrlar (kemer ayakları)
	for s in [-1.0, 1.0]:
		_bx(t, st, s * (CW - 0.22), s * (CW + 0.2), 0.0, Y_KEMER, zk - 0.22, zk + 0.22, STONE)
		_bx(t, st, s * (CW - 0.26), s * (CW + 0.2), Y_KEMER - 0.18, Y_KEMER, zk - 0.26, zk + 0.26, RED)
		_bx(t, st, s * (CW - 0.26), s * (CW + 0.2), 0.0, 0.3, zk - 0.26, zk + 0.26, STONE2)


func _dukkan(t, st: SurfaceTool, gl: SurfaceTool, s: int, i: int, rng: RandomNumberGenerator) -> void:
	var sf: float = float(s)
	var z0: float = Z0 + float(i) * DL
	var z1: float = z0 + DL
	var zc: float = (z0 + z1) * 0.5
	var tp: String = tip_at(s, i)
	var xi: float = sf * (CW + 0.05)          # dükkân ağzı
	var xo: float = sf * DX
	_bx(t, st, xi, xo, 0.0, 0.1, z0, z1, Color(0.5, 0.42, 0.34))                    # dükkân döşemesi (bir basamak)
	_bx(t, st, xi, xo, 3.4, 3.5, z0, z1, WOOD)                                       # dükkân tavanı
	_bx(t, st, xi, xo, 3.5, H, z0, z1, STONE2)                                       # üstü dolu taş (tabela bandı)
	_bx(t, st, sf * (CW + 0.2), xo, 0.0, 3.5, z0 - 0.06, z0 + 0.06, STONE)          # yan duvar
	if i == N_DUK - 1:
		_bx(t, st, sf * (CW + 0.2), xo, 0.0, H, z1 - 0.06, z1 + 0.06, STONE)
	# tabela
	var fon: Color = TABELA_FON.get(tp, Color(0.2, 0.2, 0.2))
	_bx(t, st, sf * (CW - 0.02), sf * (CW + 0.05), 3.55, 4.15, z0 + 0.35, z1 - 0.35, fon)
	t._yazi(buyuk(ad_at(s, i)), Vector3(sf * (CW - 0.04), 3.85, zc), -sf * PI * 0.5, 30, ALTIN if tp == "k" else Color(0.98, 0.95, 0.85))
	match tp:
		"k":
			_kuyumcu(t, st, gl, sf, z0, z1, zc, rng)
		"hali":
			_hali(t, st, sf, z0, z1, zc, rng)
		"lamba":
			_lambaci(t, st, gl, sf, z0, z1, zc, rng)
		"canta":
			_asili(t, st, sf, z0, z1, [Color(0.35, 0.22, 0.12), Color(0.1, 0.1, 0.1), Color(0.85, 0.75, 0.6), Color(0.55, 0.1, 0.12)], 0.35, 0.3, rng)
			t._yazi("ORİJİNAL\n(neredeyse)", Vector3(sf * (CW + 0.1), 2.6, z0 + 0.5), -sf * PI * 0.5, 16, Color(0.95, 0.9, 0.5))
		"pestemal":
			_asili(t, st, sf, z0, z1, [Color(0.85, 0.2, 0.25), Color(0.2, 0.45, 0.8), Color(0.95, 0.85, 0.75), Color(0.2, 0.6, 0.55)], 0.5, 1.4, rng)
		"seramik":
			_seramik(t, st, sf, z0, z1, zc, rng)
		"antika":
			_antika(t, st, gl, sf, z0, z1, zc, rng)


func _kuyumcu(t, st: SurfaceTool, gl: SurfaceTool, sf: float, z0: float, z1: float, zc: float, rng: RandomNumberGenerator) -> void:
	# ön tezgâh (vitrinli): ahşap gövde, kadife üst, sıra sıra altın
	_bx(t, st, sf * 2.55, sf * 3.15, 0.0, 0.95, z0 + 0.35, z1 - 0.35, WOOD)
	_bx(t, st, sf * 2.55, sf * 3.15, 0.95, 0.98, z0 + 0.35, z1 - 0.35, KADIFE)
	var z: float = z0 + 0.5
	while z < z1 - 0.55:
		for r in range(3):
			var x: float = 2.65 + float(r) * 0.17
			_bx(t, gl, sf * x, sf * (x + 0.11), 0.98, 1.01 + rng.randf() * 0.03, z, z + 0.1, ALTIN)
		z += 0.17
	_bx(t, st, sf * 2.55, sf * 2.58, 0.98, 1.3, z0 + 0.35, z1 - 0.35, Color(0.75, 0.85, 0.9))   # cam ön yüz (ince)
	# arka duvarda kadife bilezik panosu
	_bx(t, st, sf * (DX - 0.08), sf * (DX - 0.02), 0.9, 3.0, z0 + 0.4, z1 - 0.4, KADIFE)
	for row in range(6):
		var y: float = 1.05 + float(row) * 0.32
		var zz: float = z0 + 0.55
		while zz < z1 - 0.6:
			_bx(t, gl, sf * (DX - 0.13), sf * (DX - 0.08), y, y + 0.1, zz, zz + 0.12, ALTIN if (row + int(zz * 3.0)) % 5 != 0 else Color(0.92, 0.92, 0.95))
			zz += 0.2
	# yan vitrin (uzun dolap, ışıklı raflar)
	_bx(t, st, sf * 3.5, sf * (DX - 0.1), 0.0, 2.4, z0 + 0.08, z0 + 0.45, WOOD)
	for k in range(4):
		_bx(t, gl, sf * 3.6, sf * (DX - 0.2), 0.7 + float(k) * 0.42, 0.72 + float(k) * 0.42, z0 + 0.46, z0 + 0.47, Color(1.0, 0.95, 0.85))
	# tavanda beyaz ışık bandı + tezgâh arkasında tabure
	_bx(t, gl, sf * 3.0, sf * 5.0, 3.37, 3.4, zc - 1.4, zc + 1.4, Color(1.0, 0.97, 0.9))
	t._yazi("HAS · 22 AYAR · ÇEYREK", Vector3(sf * (DX - 0.12), 3.15, zc), -sf * PI * 0.5, 16, ALTIN)


func _hali(t, st: SurfaceTool, sf: float, z0: float, z1: float, zc: float, rng: RandomNumberGenerator) -> void:
	var renk: Array = [Color(0.6, 0.1, 0.12), Color(0.15, 0.2, 0.45), Color(0.75, 0.45, 0.15), Color(0.3, 0.12, 0.25), Color(0.55, 0.3, 0.12)]
	# arka duvarda asılı halılar (bordürlü)
	var z: float = z0 + 0.3
	while z < z1 - 0.8:
		var w: float = rng.randf_range(0.9, 1.5)
		var ze: float = minf(z + w, z1 - 0.3)
		var c: Color = renk[rng.randi() % renk.size()]
		var y0: float = rng.randf_range(0.3, 0.7)
		_bx(t, st, sf * (DX - 0.06), sf * (DX - 0.02), y0, 3.2, z, ze, c.darkened(0.3))
		_bx(t, st, sf * (DX - 0.08), sf * (DX - 0.06), y0 + 0.12, 3.08, z + 0.1, ze - 0.1, c)
		_bx(t, st, sf * (DX - 0.09), sf * (DX - 0.08), 1.2, 2.2, z + 0.3, ze - 0.3, Color(0.85, 0.75, 0.5))   # göbek
		z = ze + 0.06
	# yan duvarda kilimler
	for k in range(3):
		var x0: float = 3.0 + float(k) * 0.8
		_bx(t, st, sf * x0, sf * (x0 + 0.7), 0.5, 3.0, z0 + 0.07, z0 + 0.1, renk[(k + 2) % renk.size()])
	# yerde katlı halı yığını
	var y: float = 0.1
	for l in range(9):
		var hh: float = rng.randf_range(0.04, 0.07)
		_bx(t, st, sf * 3.3, sf * 5.0, y, y + hh, zc - 1.0 + rng.randf() * 0.1, zc + 0.9 + rng.randf() * 0.1, renk[rng.randi() % renk.size()])
		y += hh
	# çay masası (bakır sini + iki tabure)
	_bx(t, st, sf * 2.75, sf * 3.15, 0.1, 0.5, z1 - 1.0, z1 - 0.6, WOOD)
	_bx(t, st, sf * 2.7, sf * 3.2, 0.5, 0.52, z1 - 1.05, z1 - 0.55, Color(0.8, 0.45, 0.2))


func _lambaci(t, st: SurfaceTool, gl: SurfaceTool, sf: float, z0: float, z1: float, zc: float, rng: RandomNumberGenerator) -> void:
	var renk: Array = [Color(0.95, 0.45, 0.15), Color(0.2, 0.55, 0.95), Color(0.9, 0.2, 0.35), Color(0.35, 0.85, 0.45),
		Color(0.7, 0.35, 0.9), Color(0.3, 0.85, 0.85), Color(1.0, 0.8, 0.25)]
	for gx in range(4):
		for gz in range(5):
			var x: float = 2.75 + float(gx) * 0.68
			var z: float = z0 + 0.5 + float(gz) * 0.8
			var yy: float = rng.randf_range(2.0, 2.9)
			_bx(t, st, sf * x - 0.01, sf * x + 0.01, yy + 0.2, 3.4, z - 0.01, z + 0.01, Color(0.6, 0.5, 0.25))
			var rr: float = rng.randf_range(0.11, 0.17)
			t._kure(gl, Vector3(sf * x, yy, z), Vector3(rr, rr * 1.25, rr), renk[rng.randi() % renk.size()], 4, 6)
	# yerde masa lambaları
	_bx(t, st, sf * 3.0, sf * 5.2, 0.1, 0.75, z1 - 0.9, z1 - 0.3, WOOD)
	for k in range(4):
		t._kure(gl, Vector3(sf * (3.3 + float(k) * 0.55), 0.95, z1 - 0.6), Vector3(0.13, 0.17, 0.13), renk[(k * 3) % renk.size()], 4, 6)
	var ol: OmniLight3D = OmniLight3D.new()
	ol.position = Vector3(sf * 3.6, 2.4, zc)
	ol.omni_range = 5.5
	ol.light_color = Color(1.0, 0.6, 0.45)
	ol.light_energy = 0.8
	ol.shadow_enabled = false
	t._root.add_child(ol)
	t._lights.append(ol)


func _asili(t, st: SurfaceTool, sf: float, z0: float, z1: float, renk: Array, w: float, hh: float, rng: RandomNumberGenerator) -> void:
	# arka ve ön çubuklara asılı mal (çanta / peştemal): tavandan iki ray
	for xr in [DX - 0.25, 2.75]:
		_bx(t, st, sf * xr - 0.02, sf * xr + 0.02, 3.0, 3.04, z0 + 0.2, z1 - 0.2, Color(0.4, 0.4, 0.42))
		var z: float = z0 + 0.3
		while z < z1 - 0.3 - w:
			var c: Color = renk[rng.randi() % renk.size()]
			var y1: float = 2.95
			_bx(t, st, sf * xr - 0.08, sf * xr + 0.08, y1 - hh, y1, z, z + w, c)
			if hh > 1.0:
				_bx(t, st, sf * xr - 0.085, sf * xr + 0.085, y1 - hh * 0.7, y1 - hh * 0.6, z, z + w, Color(0.95, 0.95, 0.9))   # peştemal çizgisi
			z += w + 0.08


func _seramik(t, st: SurfaceTool, sf: float, z0: float, z1: float, zc: float, rng: RandomNumberGenerator) -> void:
	var renk: Array = [Color(0.15, 0.35, 0.75), Color(0.2, 0.6, 0.65), Color(0.85, 0.25, 0.2), Color(0.95, 0.95, 0.92)]
	for row in range(5):
		var y: float = 0.9 + float(row) * 0.45
		var z: float = z0 + 0.45
		while z < z1 - 0.6:
			var c: Color = renk[rng.randi() % renk.size()]
			_bx(t, st, sf * (DX - 0.06), sf * (DX - 0.02), y, y + 0.34, z, z + 0.34, c)
			_bx(t, st, sf * (DX - 0.07), sf * (DX - 0.06), y + 0.12, y + 0.22, z + 0.12, z + 0.22, Color(0.95, 0.9, 0.7))
			z += 0.42
	# ortada kâse kuleleri
	_bx(t, st, sf * 3.0, sf * 4.8, 0.1, 0.8, zc - 0.8, zc + 0.8, WOOD)
	for k in range(6):
		var x: float = 3.15 + float(k % 3) * 0.55
		var z2: float = zc - 0.5 + (0.9 if k >= 3 else 0.0)
		var y2: float = 0.8
		for l in range(3):
			_bx(t, st, sf * x - 0.15 + float(l) * 0.02 * sf, sf * x + 0.15 - float(l) * 0.02 * sf, y2, y2 + 0.09, z2 - 0.15, z2 + 0.15, renk[(k + l) % renk.size()])
			y2 += 0.09


func _antika(t, st: SurfaceTool, gl: SurfaceTool, sf: float, z0: float, z1: float, zc: float, rng: RandomNumberGenerator) -> void:
	# duvar saatleri, bakır cezveler, gramofon
	for k in range(6):
		var z: float = z0 + 0.5 + float(k) * 0.55
		var y: float = rng.randf_range(1.6, 2.6)
		_bx(t, st, sf * (DX - 0.1), sf * (DX - 0.02), y, y + 0.42, z, z + 0.36, WOOD)
		_bx(t, gl, sf * (DX - 0.11), sf * (DX - 0.1), y + 0.12, y + 0.36, z + 0.06, z + 0.3, Color(0.95, 0.93, 0.85))
	_bx(t, st, sf * 3.0, sf * 5.0, 0.1, 0.85, zc - 0.9, zc + 0.6, WOOD)
	for k2 in range(5):
		t._prizma(st, sf * (3.2 + float(k2) * 0.4), zc - 0.5, 0.85, 1.05 + rng.randf() * 0.1, 0.09, 0.06, Color(0.78, 0.42, 0.18), 8)
	t._prizma(st, sf * 4.4, zc + 0.2, 0.85, 1.05, 0.2, 0.2, Color(0.25, 0.15, 0.08), 8)
	t._prizma(st, sf * 4.4, zc + 0.2, 1.05, 1.45, 0.03, 0.28, Color(0.85, 0.65, 0.25), 10)     # gramofon borusu


# ---------- insanlar ----------
func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var h: float = Game.hour()
	# kuyumcu ustaları (her ikinci dükkân) + çığırtkanlar
	for s in [-1, 1]:
		for i in range(N_DUK):
			if t._npc.size() >= 10:
				break
			var zc: float = Z0 + (float(i) + 0.5) * DL
			var tp: String = tip_at(s, i)
			var sf: float = float(s)
			if tp == "k" and (i + (1 if s > 0 else 0)) % 2 == 0:
				t._isci(["yaya_esnaf_1", "yaya_esnaf_3", "yaya_amca_2"][(i + s + 3) % 3], sf * 3.75, zc, sf * PI * 0.5, "kasa")
			elif tp == "k" and i % 3 == 1:
				t._isci(["yaya_esnaf_2", "yaya_genc_2"][i % 2], sf * (CW - 0.15), zc + 1.1, sf * PI * 0.5, "sat")
			elif tp == "hali":
				t._isci("yaya_amca_3", sf * 2.95, z1_of(i) - 1.4, sf * PI * 0.5 + PI * 0.2, "cay")
	# koridorda gezenler
	var adet: int = 7 if (h >= 10.0 and h < 17.5) else 4
	var havuz: Array = ["yaya_turist_1", "yaya_teyze_1", "yaya_amca_1", "yaya_turist_2", "yaya_genc_3", "yaya_teyze_3", "turist", "yaya_asosyal_2"]
	for k in range(adet):
		var e: Dictionary = _gezen(t, String(havuz[k % havuz.size()]), Vector2(rng.randf_range(-1.6, 1.6), rng.randf_range(2.0, D - 2.0)), "yuru")
		if not e.is_empty():
			_yur.append({"e": e, "hz": rng.randf_range(2.0, D - 2.0), "x": rng.randf_range(-1.6, 1.6), "bekle": rng.randf_range(0.0, 3.0), "durak": false})
	# çaycı (tepsiyle dükkân dükkân)
	var ce: Dictionary = _gezen(t, PS.ad("cayci", "yaya_genc_1"), Vector2(0.6, D - 2.0), "tepsi")
	if not ce.is_empty():
		_cayci = {"e": ce, "hz": 4.0, "x": 0.9, "bekle": 2.0, "durak": false}
	# hafta içi 10-16 rehberli tur grubu
	if Game.weekday() < 5 and h >= 10.0 and h < 16.0 and rng.randf() < 0.6:
		var re: Dictionary = _gezen(t, PS.ad("rehber", "yaya_genc_1"), Vector2(0.0, 4.0), "yuru")
		if not re.is_empty():
			_rehber = {"e": re, "hz": 20.0, "x": -0.3, "bekle": 0.0, "durak": false}
			var ofs: Array = [Vector2(-0.7, -1.3), Vector2(0.6, -1.5), Vector2(-0.2, -2.4), Vector2(0.9, -2.6)]
			for j in range(ofs.size()):
				var te: Dictionary = _gezen(t, ["yaya_turist_1", "yaya_turist_2", "turist", "yaya_turist_1"][j], Vector2(0.0, 2.0), "yuru")
				if not te.is_empty():
					_takip.append({"e": te, "o": ofs[j]})


static func z1_of(i: int) -> float:
	return Z0 + float(i + 1) * DL


func _gezen(t, ad: String, p: Vector2, kip: String) -> Dictionary:
	if t._npc.size() >= EN_COK:
		return {}
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return {}
	var n: Node3D = d["n"]
	n.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(p.x, 0.0, p.y))
	var e: Dictionary = {"d": d, "kip": kip, "sd": p.x * 3.1 + p.y, "n": n, "p": p, "ayakta": true}
	t._npc.append(e)
	return e


# ---------- her kare ----------
func adim(t, delta: float, lp: Vector2) -> void:
	var rng: RandomNumberGenerator = t._rng
	for y in _yur:
		_yuru(t, y, delta, rng, false)
	if not _cayci.is_empty():
		_yuru(t, _cayci, delta, rng, true)
		var cd: Dictionary = (_cayci["e"] as Dictionary)["d"]
		cd["yuru"] = float(_cayci["bekle"]) <= 0.0
	if not _rehber.is_empty():
		_rehber_adim(t, delta, rng)
	_hamal_t -= delta
	if _hamal.is_empty() and _hamal_t <= 0.0:
		_hamal_t = rng.randf_range(35.0, 60.0)
		var he: Dictionary = _gezen(t, PS.ad("hamal", "yaya_amca_2"), Vector2(-0.4, 1.0), "tasi")
		if not he.is_empty():
			_hamal = {"e": he, "dz": 1.0, "bagir": 0.0}
	if not _hamal.is_empty():
		_hamal_adim(t, delta, lp)


func _yuz(e: Dictionary, p: Vector2, yon: Vector2) -> void:
	e["p"] = p
	var yaw: float = atan2(-yon.x, -yon.y) if yon.length() > 0.001 else (e["n"] as Node3D).rotation.y
	(e["n"] as Node3D).transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, 0.0, p.y))


func _yuru(t, y: Dictionary, delta: float, rng: RandomNumberGenerator, cayci: bool) -> void:
	var e: Dictionary = y["e"]
	var n = e.get("n")
	if n == null or not is_instance_valid(n) or not t._npc.has(e):
		return
	var p: Vector2 = e["p"]
	if float(y["bekle"]) > 0.0:
		y["bekle"] = float(y["bekle"]) - delta
		if not cayci:
			e["kip"] = "dur"
		return
	var hedef: Vector2 = Vector2(float(y["x"]), float(y["hz"]))
	var fark: Vector2 = hedef - p
	var adim_m: float = YURU_HIZ * (0.8 if cayci else 1.0) * delta
	if not cayci:
		e["kip"] = "yuru"
	if fark.length() <= adim_m:
		# vardı: ya bir dükkânın önünde durur (vitrine döner) ya da yeni hedef
		var sf: float = signf(hedef.x) if absf(hedef.x) > 0.5 else (1.0 if rng.randf() < 0.5 else -1.0)
		if rng.randf() < (0.85 if cayci else 0.45):
			var vit: Vector2 = Vector2(sf * (CW - 0.45), clampf(p.y, Z0 + 0.6, D - 1.5))
			_yuz(e, vit, Vector2(sf, 0.0))
			y["bekle"] = rng.randf_range(3.0, 6.0) if cayci else rng.randf_range(2.5, 7.0)
		y["hz"] = rng.randf_range(2.0, D - 2.0) if not cayci else clampf(p.y + rng.randf_range(-12.0, 12.0), 3.5, D - 2.0)
		y["x"] = rng.randf_range(-1.6, 1.6)
		return
	_yuz(e, p + fark.normalized() * adim_m, fark)


func _rehber_adim(t, delta: float, rng: RandomNumberGenerator) -> void:
	var e: Dictionary = _rehber["e"]
	var n = e.get("n")
	if n == null or not is_instance_valid(n) or not t._npc.has(e):
		_rehber = {}
		return
	var p: Vector2 = e["p"]
	var hareket: bool = true
	if float(_rehber["bekle"]) > 0.0:
		_rehber["bekle"] = float(_rehber["bekle"]) - delta
		e["kip"] = "konus"
		hareket = false
	else:
		var hedef: Vector2 = Vector2(float(_rehber["x"]), float(_rehber["hz"]))
		var fark: Vector2 = hedef - p
		var adim_m: float = YURU_HIZ * 0.7 * delta
		e["kip"] = "yuru"
		if fark.length() <= adim_m:
			_rehber["bekle"] = rng.randf_range(8.0, 12.0)
			_yuz(e, hedef, Vector2(0.0, -1.0) if hedef.y > 20.0 else Vector2(0.0, 1.0))
			t._balon(e, String(TUR_LAF[rng.randi() % TUR_LAF.size()]))
			_rehber["hz"] = 36.0 if hedef.y < 30.0 else 8.0
			_rehber["x"] = rng.randf_range(-0.6, 0.6)
		else:
			_yuz(e, p + fark.normalized() * adim_m, fark)
	# arkadaki turistler rehberin yönüne göre dizilir
	var rn: Node3D = e["n"]
	var ileri: Vector2 = Vector2(-sin(rn.rotation.y), -cos(rn.rotation.y))
	var yan: Vector2 = Vector2(ileri.y, -ileri.x)
	var rp: Vector2 = e["p"]
	for k in _takip:
		var te: Dictionary = k["e"]
		var tn = te.get("n")
		if tn == null or not is_instance_valid(tn):
			continue
		var o: Vector2 = k["o"]
		var hp: Vector2 = rp + ileri * o.y + yan * o.x
		hp.x = clampf(hp.x, -CW + 0.5, CW - 0.5)
		var tp: Vector2 = te["p"]
		var f: Vector2 = hp - tp
		var adim_t: float = YURU_HIZ * delta
		if f.length() > 0.08:
			te["kip"] = "yuru"
			_yuz(te, tp + f.normalized() * minf(adim_t, f.length()), f)
		else:
			te["kip"] = "dur" if hareket else "konus"
			_yuz(te, tp, rp - tp)


func _hamal_adim(t, delta: float, lp: Vector2) -> void:
	var e: Dictionary = _hamal["e"]
	var n = e.get("n")
	if n == null or not is_instance_valid(n) or not t._npc.has(e):
		_hamal = {}
		return
	var p: Vector2 = e["p"]
	var dz: float = float(_hamal["dz"])
	var np: Vector2 = Vector2(clampf(p.x + (0.9 - p.x) * delta * 0.3, -1.8, 1.8), p.y + dz * 1.35 * delta)
	_yuz(e, np, Vector2(0.0, dz))
	_hamal["bagir"] = float(_hamal["bagir"]) - delta
	if float(_hamal["bagir"]) <= 0.0 and lp.distance_to(np) < 4.0:
		_hamal["bagir"] = 8.0
		t._balon(e, "\"Destuuur! Sağ ol abi, yükle geçiyoruz!\"")
	if np.y > D - 2.0 and dz > 0.0:
		_hamal["dz"] = -1.0
	elif np.y < 1.0 and dz < 0.0:
		t._npc.erase(e)
		(e["n"] as Node).queue_free()
		_hamal = {}


# ---------- etkileşim ----------
func _dukkan_yakin(lp: Vector2) -> Dictionary:
	if absf(lp.x) < CW - 0.9 or lp.y < Z0 or lp.y > Z0 + DL * float(N_DUK):
		return {}
	var s: int = 1 if lp.x > 0.0 else -1
	var i: int = clampi(int(floor((lp.y - Z0) / DL)), 0, N_DUK - 1)
	return {"s": s, "i": i, "tip": tip_at(s, i), "ad": ad_at(s, i)}


func _cayci_yakin(lp: Vector2) -> bool:
	if _cayci.is_empty():
		return false
	var e: Dictionary = _cayci["e"]
	return lp.distance_to(e["p"]) < 1.6


func hud(_t, lp: Vector2) -> Dictionary:
	if _cayci_yakin(lp):
		return {"prompt": "Çarşı çaycısı", "prompt_sub": "E: çay iste (15 ₺)", "prompt_key": "E"}
	var dk: Dictionary = _dukkan_yakin(lp)
	if dk.is_empty():
		if lp.y > D - 2.2:
			return {"prompt": "Çarşı çeşmesi", "prompt_sub": "E: su iç", "prompt_key": "E"}
		return {}
	var alt: Dictionary = {"k": "E: vitrin · gümüş yüzük pazarlığı · ayar/etiket denetimi", "hali": "E: çay iç, halıya bak",
		"lamba": "E: mozaik lamba al", "canta": "E: çantalara bak · taklit ürün denetimi", "pestemal": "E: peştemal al",
		"seramik": "E: çini kâse al", "antika": "E: antikalara bak"}
	return {"prompt": String(dk["ad"]), "prompt_sub": String(alt.get(String(dk["tip"]), "E: bak")), "prompt_key": "E"}


func key_e(t, lp: Vector2) -> bool:
	if _cayci_yakin(lp):
		_cay_al(t)
		return true
	var dk: Dictionary = _dukkan_yakin(lp)
	if dk.is_empty():
		if lp.y > D - 2.2:
			Game.advance_minutes(2)
			Game.toast.emit("Çeşmenin musluğundan avuçladın. Su buz gibi; yanındaki tas zincirle bağlı. Zincir, tastan eski.")
			return true
		return false
	var tp: String = String(dk["tip"])
	var ad: String = String(dk["ad"])
	var anah: String = "kc_%d_%d_%d_%d" % [int(t._v.get("id", 0)), int(dk["s"]), int(dk["i"]), Game.day]
	var m = t._wd.main
	match tp:
		"k":
			var ops: Array = [{"t": "Vitrine bak", "cb": _vitrin.bind(t, ad)},
				{"t": "Gümüş yüzük — etikette 600 ₺ (pazarlık et)", "cb": _pazarlik.bind(t, ad)}]
			if not Game.flags.has(anah + "_den"):
				ops.append({"t": "Denetim: ayar damgası + fiyat etiketi (zabıta)", "cb": _kuy_denetim.bind(t, ad, anah + "_den")})
			m.menu.open("%s — Cüzdan: %s ₺" % [ad, Game.fmt(Game.money)], ops)
		"hali":
			_hali_cay(t, ad, anah)
		"lamba":
			m.menu.open("%s — Cüzdan: %s ₺" % [ad, Game.fmt(Game.money)], [
				{"t": "Küçük mozaik lamba — 750 ₺", "cb": _al.bind(750, "Orhan usta lambayı kâğıda sardı, sonra gazeteye, sonra poşete: \"Evde aç, burada açarsan çarşı kıskanır.\" Evin bir köşesi artık çarşı.")},
				{"t": "Sadece bak", "cb": _bak.bind("Tavandan sarkan yüzlerce cam küre aynı anda yanıyor. Gözünü kapattığında bile renkler duruyor.")}])
		"canta":
			var ops2: Array = [{"t": "Çantalara bak", "cb": _bak.bind("Çantacı: \"Hepsi deri abi.\" Çantanın içindeki etikette \"%100 deri benzeri\" yazıyor. Benzerlik de bir sanattır.")}]
			if not Game.flags.has(anah + "_den"):
				ops2.append({"t": "Taklit ürün denetimi (zabıta)", "cb": _canta_denetim.bind(t, anah + "_den")})
			m.menu.open("%s" % ad, ops2)
		"pestemal":
			m.menu.open("%s — Cüzdan: %s ₺" % [ad, Game.fmt(Game.money)], [
				{"t": "Peştemal — 280 ₺", "cb": _al.bind(280, "Gülsüm Hanım peştemali açıp omzuna attı: \"Hamamda havlu, plajda pareo, evde masa örtüsü. Bir tane al, üç iş gör.\" Zabıtalıkta da işe yarar mı diye düşündün; yağmurda olur.")},
				{"t": "Sadece bak", "cb": _bak.bind("Çizgili, ince, rengârenk. Gülsüm Hanım: \"Pamuk, tezgâh dokuması. Makine de dokuyor ama makine yorulmuyor, o yüzden ruhu yok.\"")}])
		"seramik":
			m.menu.open("%s — Cüzdan: %s ₺" % [ad, Game.fmt(Game.money)], [
				{"t": "Çini kâse — 350 ₺", "cb": _al.bind(350, "Nevzat usta kâseyi baloncuklu naylona üç kat sardı: \"Kırılırsa kendi kırılmıştır, biz sağlam verdik.\"")},
				{"t": "Sadece bak", "cb": _bak.bind("Duvarda lale desenli tabaklar. Usta: \"Bu mavi başka yerde çıkmaz.\" Çıkar mı bilmiyorsun ama inanmak istedin.")}])
		"antika":
			_bak("Hayri Bey bir duvar saatini kurdu; diğer on iki saat ona uymadı. \"Hepsi doğru, sadece farklı zamanlardan\" dedi. Gramofonda eski bir plak cızırdıyor.")
	return true


func _bak(msg: String) -> void:
	Game.advance_minutes(3)
	Game.toast.emit(msg)


func _vitrin(t, ad: String) -> void:
	Game.advance_minutes(4)
	var l: Array = ["%s vitrininde burgu, hasır, Trabzon örgü, Adana bileziği... Usta camı silerken \"Parmak izi bırakmayın, altın alınganlık yapar\" dedi.",
		"%s vitrininde yan yana dizili çeyrekler pul gibi parlıyor. Bir damat adayı vitrine bakıp hesap yapıyor, yüzü her rakamda biraz soluyor.",
		"%s vitrininde bir set: kolye, küpe, bilezik, yüzük. Etiket yok. \"Fiyatı sorana söyleriz, sormayana söylemeyiz\" dedi usta; sordun, söylemedi, çay söyledi."]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]) % ad)


func _pazarlik(t, ad: String) -> void:
	t._wd.main.menu.open("Gümüş yüzük — etiket 600 ₺. Teklifin?", [
		{"t": "600 ₺ (etiket fiyatı, pazarlıksız)", "cb": _teklif.bind(t, ad, 600)},
		{"t": "500 ₺ (\"esnaf hakkı\")", "cb": _teklif.bind(t, ad, 500)},
		{"t": "400 ₺ (\"memur maaşı\")", "cb": _teklif.bind(t, ad, 400)},
		{"t": "300 ₺ (\"turist değilim\")", "cb": _teklif.bind(t, ad, 300)}])


func _teklif(t, ad: String, fiyat: int) -> void:
	var p: float = {600: 1.0, 500: 0.8, 400: 0.4, 300: 0.05}.get(fiyat, 0.5)
	if t._rng.randf() < p:
		if fiyat == 600:
			_al(600, "Usta yüzüğü kutuya koydu, şaşkın: \"Pazarlık etmedin mi? Çarşıda pazarlıksız alan da var demek.\" Yanındaki kuyumcuya seslendi: \"Rıfat, gel bak!\"")
		else:
			_al(fiyat, "Usta derin bir nefes aldı, hesap makinesine baktı, sonra sana: \"Siftah! Siftahta zarar olmaz.\" Yüzük %d ₺'ye senin. Zarar ettiğine kimse inanmadı, sen de." % fiyat)
		return
	var karsi: int = int(round((float(fiyat) + 600.0) * 0.5 / 10.0)) * 10
	t._wd.main.menu.open("Usta: \"%d olmaz abi, ben de çoluk çocuk sahibiyim. %d ₺ olsun, çayı benden.\"" % [fiyat, karsi], [
		{"t": "Kabul — %d ₺" % karsi, "cb": _al.bind(karsi, "El sıkıştınız. Yüzük kadife kesesinde; çay da geldi. Pazarlığın tadı çaydan güzel.")},
		{"t": "Vazgeç ve yürü (çarşının en eski taktiği)", "cb": _yuru_git.bind(t, fiyat, karsi)}])


func _yuru_git(t, fiyat: int, karsi: int) -> void:
	if t._rng.randf() < 0.55:
		var son: int = int(round((float(fiyat) + float(karsi)) * 0.5 / 10.0)) * 10
		t._wd.main.menu.open("Üç adım attın. Arkandan: \"Abi, abi! Gel gel, %d olsun, siftah!\"" % son, [
			{"t": "Dön ve al — %d ₺" % son, "cb": _al.bind(son, "Döndün. Usta yüzüğü çoktan paketlemişti: \"Biliyordum döneceğini.\" Sen de biliyordun.")},
			{"t": "Yürümeye devam et", "cb": _bak.bind("Yürümeye devam ettin. Arkandan bir daha seslenmedi; komşu dükkândan biri \"Bizde 450!\" diye bağırdı. Çarşı böyle.")}])
		return
	Game.toast.emit("Üç adım attın, beş adım attın. Kimse seslenmedi. Usta arkandan yalnızca çayını yudumladı. Bugün çarşı kazandı.")


func _kuy_denetim(t, ad: String, k: String) -> void:
	Game.flags[k] = true
	Game.stat("denetim")
	Game.advance_minutes(12)
	var z: float = t._rng.randf()
	if z < 0.65:
		Game.toast.emit("%s: her bileziğin içinde ayar damgası, vitrindeki her parçada etiket var. Usta gram fiyatını panodan okuttu: \"Biz kırk yıldır burada etiketle satıyoruz.\" Tutanak gerekmedi." % ad)
		return
	if z < 0.88:
		Game.stat("uyari")
		Game.amir += 1
		Game.stats_changed.emit()
		Game.toast.emit("%s: vitrinin arka sırasında etiketsiz beş bilezik. Usta: \"Yeni geldiler, etiket makinesi bozuk.\" Kalemle etiket yazdırdın; sözlü uyarı. (Amir +1)" % ad)
		return
	Game.stat("ceza")
	Game.amir += 2
	Game.esnaf -= 1
	Game.stats_changed.emit()
	Game.toast.emit("%s: \"22 ayar\" diye satılan zincirde 14 ayar damgası. Usta kızardı: \"Karışmış abi.\" Karışmış zincirleri ayırttın, tutanak tuttun. Yan dükkândan biri \"Çarşının adını kötüye çıkarmayın\" dedi; kime dediği belli değildi. (Amir +2, Esnaf −1)" % ad)


func _hali_cay(t, ad: String, anah: String) -> void:
	Game.advance_minutes(25)
	if Game.flags.has(anah + "_cay"):
		Game.toast.emit("%s seni görünce gülümsedi: \"Yine mi zabıta bey? Halılar aynı, çay taze.\" İkinci çay geldi; bu sefer halı açılmadı." % ad)
		return
	Game.flags[anah + "_cay"] = true
	Game.toast.emit("%s seni oturttu, çay söyledi, sonra halıları bir bir yere serdi: Hereke, Uşak, Kars, \"bunu kimseye göstermiyorum\" bir Kayseri. On dördüncü halıda çay bitti. Almadın; halıcı hiç bozulmadı: \"Halı insanı bekler.\" Çarşıda yirmi beş dakikan halıya karıştı." % ad)


func _canta_denetim(t, k: String) -> void:
	Game.flags[k] = true
	Game.stat("denetim")
	Game.advance_minutes(15)
	var m = t._wd.main
	m.menu.open("Ünlü bir İtalyan markasının logosu, bir harfi eksik. Çantacı: \"Abi bu ilham, taklit değil.\"", [
		{"t": "Tutanak + el koyma (taklit ürün)", "cb": _canta_sonuc.bind(true)},
		{"t": "Uyar: \"Logolu olanları kaldır, düz olanları sat\"", "cb": _canta_sonuc.bind(false)}])


func _canta_sonuc(sert: bool) -> void:
	if sert:
		Game.stat("ceza")
		Game.amir += 2
		Game.esnaf -= 1
		Game.stats_changed.emit()
		Game.toast.emit("Logolu kırk iki çanta koliye girdi, tutanak tutuldu. Çantacı koliye bakıp iç çekti: \"Bunlar ilham kaynağıydı.\" Rehberli grup bu sahneyi de fotoğrafladı. (Amir +2, Esnaf −1)")
		return
	Game.stat("uyari")
	Game.esnaf += 1
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Çantacı logolu çantaları arka rafa, düz deri çantaları öne dizdi. \"Aslında düzler daha güzel\" dedi, kendi de şaşırdı. Sözlü uyarı. (Esnaf +1, Vicdan +1)")


func _cay_al(t) -> void:
	if Game.money < 15:
		Game.toast.emit("Cüzdan boş. Çaycı yine de bir bardak uzattı: \"Zabıtaya ilk çay bizden, ikincisi de.\"")
		return
	Game.money -= 15
	Game.stat("harcama", 15)
	Game.advance_minutes(3)
	Game.stats_changed.emit()
	if not _cayci.is_empty():
		t._balon(_cayci["e"], "\"Taze demlendi abi!\"")
	Game.toast.emit("Çaycı tepsiyi tek elle çevirdi, bir bardak ince belli önüne kondu. Tepside on iki bardak daha var; on ikisinin de sahibi belli. (−15 ₺)")


func _al(fiyat: int, msg: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺, yetmiyor. Esnaf: \"Kart da geçer, taksit de olur, gönül de olur.\" Olmadı." % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.advance_minutes(5)
	Game.stats_changed.emit()
	Game.toast.emit(msg + " (−%s ₺)" % Game.fmt(fiyat))


func laf() -> Array:
	var l: Array = LAF.duplicate()
	l.append_array(CAGRI)
	if not _rehber.is_empty():
		l.append_array(TUR_LAF)
	return l


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	return "%s'ya girdin. Kemerlerin altında altın ışığı, çay buharı ve dört dilde pazarlık. İlk sokak Kuyumcular Caddesi." % ad


func cikis() -> String:
	return "Çarşıdan çıktın. Dışarıdaki gün ışığı, içerideki altın ışığından daha az parlak geldi bir an."


func kapali(_t, _v: Dictionary) -> bool:
	return false


func kapali_hud(_v: Dictionary) -> String:
	return ""


func dis(_t, _st: SurfaceTool, _gl: SurfaceTool, _v: Dictionary, _a: Vector2, _f: Vector2, _r: Vector2) -> Array:
	return []

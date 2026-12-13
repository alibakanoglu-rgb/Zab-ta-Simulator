extends RefCounted
# v220 D13: Kamu gişe salonu — Vergi Dairesi ve POSTAŞ (PTT) şubesi (ic_temel3d.gd tür modülü; iki tür tek dosyada).
#  Oda 12 x 9 m (yerel x −6..6, kapı z = 0, arka duvar z = 9), 3.3 m; açık gri karo, krem duvar, flüoresan.
#  * Arkada camlı 3 gişe (numara levhalı), tepede kırmızı LED sıra ekranı, sağ önde sıra numaratörü (kiosk).
#  * Ortada iki sıra metal üçlü bekleme koltuğu (12 kişi), saate göre 3-9 bekleyen; her gişede bir vatandaş işini görür.
#  * Vergi Dairesi: duvarda "Fiş istemek hakkınız" afişi, dosya dolapları; bazı günler "SİSTEM ARIZASI" — memurlar çay
#    içer, sıra ilerlemez, salon söylenir. POSTAŞ: sarı-lacivert bant, sol duvarda posta kutusu (PK) dolapları, arkada
#    koli rafı, gişede kargo terazisi; Pazartesi sabahı ve öğle arası kalabalık.
#  * Sıra: numaratörden numara al (E), ekran ilerler; numaran çağrılınca söylenen gişeye git (45 sn bekler, sonra atlar).
#    Gişede tür işlemleri (vergi ödeme, esnaf levha sorgusu, itiraz / fatura, kargo, tebligat, pul). Zabıta sırasız
#    "resmî yazı" teslim edebilir (günde bir, Amir +1; salon "Torpil!" der).
#  * Sokakta: POSTAŞ kapısının yanında sarı posta kutusu (çarpışmalı); Vergi Dairesi cephesinde pirinç levha.
#  * v335 (YURU_ON): ekran ilerleyince çağrılan vatandaş koltuktan kalkar, koltuk sıraları arasındaki koridordan yürüyüp
#    gişeye gider; gişedeki eski vatandaş işini bitirip sağ koridordan kapıya yürür ve çıkar. Senin numaran çağrılınca da
#    gişedeki kişi yer açar.
# KAPATMA: ic_temel3d.gd TURLER'den "vergi" ve "ptt" satırlarını sil (ya da IC_ENABLED = false).

const PS = preload("res://world3d/ic_sablon/personel3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const EN_COK: int = 22
const GX: Array = [-3.6, -0.6, 2.4]
const GISE_Z: float = 5.85                    # vatandaşın gişe önünde durduğu çizgi
const NUM_P: Vector2 = Vector2(4.7, 1.4)
const SIRA_Z: Array = [2.9, 4.2]
const SIRA_CX: Array = [-2.6, 0.7]
const YURU_ON: bool = true                    # v335
const KORIDOR_X: Array = [-0.95, 3.0]         # koltuk blokları arası ve sağ koridor
const YURU_HIZ: float = 1.0
const MUSTERI: Array = ["yaya_amca_1", "yaya_teyze_1", "yaya_esnaf_1", "yaya_genc_1", "yaya_amca_2", "yaya_teyze_3", "yaya_esnaf_2",
	"yaya_amca_3", "yaya_asosyal_2", "yaya_teyze_2", "yaya_hoduk_1", "yaya_genc_2", "yaya_esnaf_3", "beyaz_yaka"]
const LAF_VERGI: Array = ["Ben sadece bir imza için geldim. İmza için numara mı alınıyor?",
	"Muhasebecim 'git bir sor' dedi. Ne soracağımı söylemedi.", "Geçen ay da sistem çöktü. Sistem de yoruluyor herhalde.",
	"Kızım bu form mavi kalemle mi doldurulur, siyahla mı? — Tükenmez kalem yeter amca.",
	"Vergi levhamı astım, dükkânın arkasına. Görünür yere mi asılacaktı?", "A112 iki numaralı gişeye! — Ben A121'im, daha dokuz var.",
	"Fotokopisi de lazımmış. Fotokopi nerede? Karşıda. Karşı nerede?"]
const LAF_COKUK: Array = ["Sistem gitti mi yine? Gitti.", "Memur bey çay koydu; demek uzun sürecek.",
	"Bir saattir ekranda aynı numara. Ekran da mı çöktü?", "Ankara'dan düzeltiyorlarmış. Ankara uzak.",
	"Ben buraya izin alıp geldim, işten. İzin de bitiyor."]
const LAF_PTT: Array = ["Kargom nerede? Takip numarası var ama kargo yok.", "Emekli maaşı bu hafta mı yatıyor kızım?",
	"Bu koliyi Erzurum'a gönderiyorum, içinde kavanoz var, kırılmasın lütfen. Üç kat bantladım.",
	"Fatura ödemeye geldim, internetten ödenirmiş. İnternetin faturası da burada.",
	"A087 bir numaralı gişeye! — Burada! Burada! (Koşar.)", "Tebligat gelmiş, evde yokmuşum. Evdeydim aslında, zil bozuk.",
	"Pul var mı? Koleksiyon için. Mektup yazan kalmadı, pul toplayan kaldı."]
const SOH_VERGI: Array = ["\"Zabıta bey, siz de mi vergi borcu için? Yok, siz denetimcisiniz; o zaman sizin yüzünüzden buradayım.\"",
	"\"Otuz yıllık esnafım. Her yıl vergi levhası değişiyor, benim dükkân aynı.\"",
	"\"Muhasebeci ayda bin lira alıyor, 'git sen sor' diyor. Ben de soruyorum, sistem çöküyor.\""]
const SOH_PTT: Array = ["\"Eskiden mektup gelirdi, şimdi yalnız fatura ve tebligat. Tebligattan korkar oldum, mektuptan korkmazdık.\"",
	"\"Bu koli Almanya'ya gidiyor, torunuma. İçinde sucuk var, söylemeyin.\"",
	"\"Postacı Hüseyin Efendi'yi tanır mısınız? Yirmi yıl bizim sokağa baktı. Şimdi oğlu bakıyor, o da aynı yerden yürüyor.\""]

var _tur: String = "vergi"
var sira: int = 60
var benim: int = -1
var cagri: int = -1
var _adv_t: float = 6.0
var _bekle_t: float = 0.0
var _cokuk: bool = false
var _acik: Array = []
var _ekran: Label3D = null
var _koltuk: Array = []
var _gise_m: Dictionary = {}                  # v335 gişe no → gişedeki vatandaş (_npc kaydı)
var _yuruyen: Array = []                      # v335 {"e": _npc kaydı, "yol": Array[Vector2], "i": int, "g": int (-1 = çıkış)}


static func acik_ozel(_v: Dictionary) -> bool:
	return false


static func _tur_of(v: Dictionary) -> String:
	var n: String = String(v.get("n", ""))
	if n.contains("Vergi"):
		return "vergi"
	return "ptt"


static func cokuk_mu(v: Dictionary) -> bool:
	var id: int = int(v.get("id", 0))
	return _tur_of(v) == "vergi" and (Game.day * 7 + id) % 4 == 0


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_tur = _tur_of(t._v)
	_cokuk = cokuk_mu(t._v)
	var rng: RandomNumberGenerator = t._rng
	sira = 30 + rng.randi() % 90
	var vurgu: Color = Color(0.2, 0.3, 0.5) if _tur == "vergi" else Color(0.1, 0.18, 0.42)
	t._oda(st, gl, wn, -6.0, 6.0, 9.0, 3.3, Color(0.82, 0.82, 0.8), Color(0.76, 0.77, 0.76), Color(0.93, 0.91, 0.85), vurgu, 0.12, Color(0.95, 0.95, 0.93), 0.5)
	if _tur == "ptt":
		t._b(st, -6.0, 2.55, 8.95, 6.0, 2.85, 9.0, Color(0.98, 0.8, 0.1))                      # sarı bant
	else:
		t._b(st, -6.0, 2.55, 8.95, 6.0, 2.62, 9.0, vurgu)
	# gişe tezgâhı (z 6.4..7.0) + cam bölmeler + arka çalışma alanı
	var hal: float = Game.hour()
	var ogle: bool = hal >= 12.0 and hal < 13.5
	_acik.clear()
	for i in range(3):
		if ogle and i == 2:
			continue
		if _tur == "vergi" and i == 0 and rng.randf() < 0.3:
			continue
		_acik.append(i)
	if _acik.is_empty():
		_acik.append(1)
	t._b(st, -5.2, 0.0, 6.4, 3.9, 1.05, 7.0, vurgu.lightened(0.35))
	t._b(st, -5.25, 1.05, 6.35, 3.95, 1.1, 7.05, Color(0.72, 0.72, 0.7))
	t._b(st, -5.2, 2.15, 6.4, 3.9, 2.25, 6.5, Color(0.92, 0.92, 0.9))
	for px in [-5.2, -2.1, 0.9, 3.9]:
		t._b(st, float(px) - 0.04, 1.1, 6.4, float(px) + 0.04, 2.15, 7.0, vurgu.darkened(0.2))
	t._blk(-5.3, 6.35, 4.0, 9.0)
	for i2 in range(3):
		var gx: float = float(GX[i2])
		t._b(wn, gx - 1.45, 1.1, 6.42, gx + 1.45, 2.15, 6.44, Color.WHITE)                    # gişe camı
		t._b(st, gx - 0.25, 1.1, 6.38, gx + 0.25, 1.18, 6.46, Color(0.3, 0.3, 0.32))          # cam altı evrak aralığı
		t._b(st, gx - 0.3, 2.28, 6.38, gx + 0.3, 2.6, 6.42, vurgu)
		t._yazi(str(i2 + 1), Vector3(gx, 2.44, 6.37), PI, 64, Color(1, 1, 1))
		t._b(st, gx + 0.2, 1.1, 6.75, gx + 0.65, 1.45, 6.8, Color(0.1, 0.1, 0.12))            # monitör
		t._b(gl, gx + 0.23, 1.13, 6.745, gx + 0.62, 1.42, 6.75, Color(0.1, 0.25, 0.7) if _cokuk else Color(0.75, 0.85, 0.95))
		if _tur == "ptt" and i2 == 1:
			t._b(st, gx - 0.75, 1.1, 6.55, gx - 0.35, 1.18, 6.9, Color(0.75, 0.75, 0.78))      # kargo terazisi
			t._b(gl, gx - 0.7, 1.18, 6.56, gx - 0.4, 1.26, 6.6, Color(0.3, 0.9, 0.4))
		if not _acik.has(i2):
			t._yazi("ÖĞLE ARASI" if ogle else "GİŞE KAPALI", Vector3(gx, 1.6, 6.37), PI, 30, Color(0.8, 0.1, 0.1))
		t._sandalye(st, gx - 0.5, 8.0, 0.0, false, Color(0.15, 0.15, 0.17))
	# arka duvar: dosya dolapları (vergi) / koli rafı (ptt)
	if _tur == "vergi":
		for k in range(7):
			var x0: float = -5.6 + float(k) * 1.55
			t._b(st, x0, 0.0, 8.45, x0 + 1.3, 2.0, 8.95, Color(0.62, 0.64, 0.66))
			for k2 in range(4):
				t._b(st, x0 + 0.05, 0.15 + float(k2) * 0.48, 8.43, x0 + 1.25, 0.55 + float(k2) * 0.48, 8.45, Color(0.7, 0.72, 0.74))
				t._b(st, x0 + 0.55, 0.32 + float(k2) * 0.48, 8.41, x0 + 0.75, 0.36 + float(k2) * 0.48, 8.43, Color(0.3, 0.3, 0.32))
		t._b(st, -1.2, 1.15, 7.0, 1.4, 1.45, 7.4, Color(0.9, 0.85, 0.65))                      # tezgâhta dosya yığını
	else:
		for k3 in range(3):
			t._b(st, 1.0, 0.6 + float(k3) * 0.7, 8.3, 5.8, 0.64 + float(k3) * 0.7, 8.95, Color(0.55, 0.45, 0.32))
			var x1: float = 1.1
			while x1 < 5.6:
				var kw: float = rng.randf_range(0.3, 0.6)
				t._b(st, x1, 0.64 + float(k3) * 0.7, 8.4, x1 + kw, 0.64 + float(k3) * 0.7 + rng.randf_range(0.2, 0.5), 8.9, Color(0.72, 0.56, 0.36).darkened(rng.randf() * 0.15))
				x1 += kw + 0.06
		# sol duvar: posta kutusu (PK) dolapları
		t._b(st, -5.97, 0.6, 1.4, -5.6, 2.2, 4.4, Color(0.7, 0.62, 0.3))
		for r in range(5):
			for c2 in range(9):
				t._b(st, -5.62, 0.68 + float(r) * 0.3, 1.5 + float(c2) * 0.32, -5.59, 0.92 + float(r) * 0.3, 1.78 + float(c2) * 0.32, Color(0.78, 0.68, 0.32))
		t._yazi("POSTA KUTULARI (PK)", Vector3(-5.58, 2.35, 2.9), PI * 0.5, 24, Color(0.15, 0.2, 0.4))
		t._blk(-6.0, 1.4, -5.5, 4.4)
	# bekleme koltukları
	_koltuklar(t, st)
	# numaratör kiosku + sıra ekranı
	t._b(st, NUM_P.x - 0.25, 0.0, NUM_P.y - 0.2, NUM_P.x + 0.25, 1.35, NUM_P.y + 0.2, vurgu)
	t._b(gl, NUM_P.x - 0.18, 1.0, NUM_P.y - 0.205, NUM_P.x + 0.18, 1.25, NUM_P.y - 0.2, Color(0.9, 0.95, 1.0))
	t._b(st, NUM_P.x - 0.06, 0.92, NUM_P.y - 0.22, NUM_P.x + 0.06, 0.95, NUM_P.y - 0.2, Color(0.95, 0.95, 0.95))
	t._yazi("SIRA\nNUMARASI", Vector3(NUM_P.x, 1.55, NUM_P.y - 0.21), PI, 22, Color(0.2, 0.22, 0.26))
	t._blk(NUM_P.x - 0.3, NUM_P.y - 0.25, NUM_P.x + 0.3, NUM_P.y + 0.25)
	t._b(st, -1.9, 2.7, 6.15, 1.1, 3.1, 6.3, Color(0.06, 0.06, 0.07))
	_ekran = Label3D.new()
	_ekran.font = FONT
	_ekran.font_size = 64
	_ekran.pixel_size = 0.004
	_ekran.modulate = Color(1.0, 0.18, 0.1)
	_ekran.outline_size = 0
	_ekran.shaded = false
	_ekran.position = Vector3(-0.4, 2.9, 6.14)
	_ekran.rotation.y = PI
	t._root.add_child(_ekran)
	_ekran_yaz(-1)
	# levhalar ve afişler
	var ad: String = "VERGİ DAİRESİ MÜDÜRLÜĞÜ" if _tur == "vergi" else "POSTAŞ — %s" % String(t._v.get("n", "")).replace("PTT", "").strip_edges().to_upper()
	t._yazi(ad, Vector3(-0.4, 3.12, 8.93), PI, 40, vurgu.darkened(0.3) if _tur == "vergi" else Color(0.1, 0.18, 0.42))
	if _tur == "vergi":
		t._b(st, 5.96, 1.2, 2.2, 6.0, 2.2, 3.6, Color(0.95, 0.93, 0.85))
		t._yazi("FİŞ İSTEMEK HAKKINIZ\nVERMEK ÖDEVİNİZ", Vector3(5.95, 1.75, 2.9), -PI * 0.5, 22, Color(0.6, 0.1, 0.1))
		t._b(st, -5.98, 1.2, 5.0, -5.95, 2.0, 5.9, Color(0.98, 0.98, 0.96))
		t._yazi("e-Vergi ile\nsıra beklemeyin!\n(şifre için\nsıra alınız)", Vector3(-5.94, 1.6, 5.45), PI * 0.5, 18, Color(0.15, 0.25, 0.5))
		if _cokuk:
			t._b(st, -0.6, 1.5, 6.36, -0.1, 1.85, 6.37, Color(1.0, 1.0, 1.0))
			t._yazi("SİSTEM\nARIZASI", Vector3(-0.35, 1.67, 6.355), PI, 16, Color(0.8, 0.1, 0.1))
	else:
		t._b(st, 5.96, 1.1, 2.2, 6.0, 2.3, 3.8, Color(0.98, 0.8, 0.1))
		t._yazi("KARGONUZ\nGÜVENDE\n(genellikle)", Vector3(5.95, 1.7, 3.0), -PI * 0.5, 22, Color(0.1, 0.18, 0.42))
	t._yazi("Lütfen numaranızın çağrılmasını bekleyiniz.", Vector3(-0.4, 2.62, 6.14), PI, 18, Color(0.25, 0.25, 0.28))
	# su sebili + çöp kutusu
	t._b(st, 5.3, 0.0, 5.2, 5.7, 1.0, 5.6, Color(0.9, 0.9, 0.92))
	t._b(gl, 5.35, 1.0, 5.25, 5.65, 1.4, 5.55, Color(0.55, 0.75, 0.95))
	t._blk(5.25, 5.15, 5.75, 5.65)
	for lx in [-3.0, 3.0]:
		for lz in [2.5, 5.5]:
			t._lamba(st, gl, float(lx), float(lz), true, Color(0.95, 0.98, 1.0))


func _koltuklar(t, st: SurfaceTool) -> void:
	_koltuk.clear()
	var met: Color = Color(0.55, 0.58, 0.62)
	for rz0 in SIRA_Z:
		var rz: float = float(rz0)
		for cx0 in SIRA_CX:
			var cx: float = float(cx0)
			t._b(st, cx - 0.95, 0.42, rz - 0.22, cx + 0.95, 0.47, rz + 0.22, met)
			t._b(st, cx - 0.95, 0.47, rz - 0.27, cx + 0.95, 0.88, rz - 0.22, met)
			for lx in [-0.9, 0.9]:
				t._b(st, cx + float(lx) - 0.03, 0.0, rz - 0.2, cx + float(lx) + 0.03, 0.42, rz + 0.2, met.darkened(0.4))
			t._blk(cx - 0.95, rz - 0.3, cx + 0.95, rz + 0.25)
			for k in range(3):
				_koltuk.append(Vector3(cx + (float(k) - 1.0) * 0.62, 0.53, rz + 0.02))


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	_gise_m.clear()
	_yuruyen.clear()
	for i in _acik:
		var gx: float = float(GX[int(i)])
		var md: String = PS.ad("banka_memure" if int(i) % 2 == 0 else "banka_memuru", "yaya_genc_3")
		if _tur == "ptt" and int(i) == 1:
			md = PS.ad("postaci", "yaya_esnaf_2")
		t._isci(md, gx, 7.55, 0.0, "cay" if _cokuk else "kasa")
		if not _cokuk and t._npc.size() < EN_COK:
			var once: int = t._npc.size()
			t._isci(String(MUSTERI[rng.randi() % MUSTERI.size()]), gx + rng.randf_range(-0.2, 0.2), GISE_Z, PI, "konus")
			if t._npc.size() > once:
				_gise_m[int(i)] = t._npc[t._npc.size() - 1]
	var h: float = Game.hour()
	var adet: int = 3 + rng.randi() % 4
	if h >= 9.0 and h < 12.0:
		adet = 5 + rng.randi() % 4
	if h >= 12.0 and h < 13.5:
		adet = 7 + rng.randi() % 3
	if _cokuk or (_tur == "ptt" and Game.weekday() == 0 and h < 12.0):
		adet = mini(12, adet + 3)
	var bos: Array = range(_koltuk.size())
	for k in range(adet):
		if bos.is_empty() or t._npc.size() >= EN_COK:
			break
		var j: int = int(bos.pop_at(rng.randi() % bos.size()))
		_oturt(t, String(MUSTERI[rng.randi() % MUSTERI.size()]), _koltuk[j], PI)
	# ayakta bekleyen biri (numaratör yanında söylenen)
	if t._npc.size() < EN_COK and adet >= 7:
		t._isci(String(MUSTERI[rng.randi() % MUSTERI.size()]), 3.6, 2.2, PI * 0.8, "konus")


func _oturt(t, ad: String, hp: Vector3, yaw: float) -> void:
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return
	var b: Basis = Basis(Vector3.UP, yaw)
	(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = ""
	t._npc.append({"d": d, "kip": "koltuk", "sd": hp.x * 2.3 + hp.z, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func _ekran_yaz(g: int) -> void:
	if _ekran == null:
		return
	if _cokuk:
		_ekran.text = "SİSTEM ARIZASI"
	elif g < 0:
		_ekran.text = "A%03d" % sira
	else:
		_ekran.text = "A%03d  →  %d" % [sira, g + 1]


func adim(t, delta: float, _lp: Vector2) -> void:
	if YURU_ON and not _yuruyen.is_empty():
		_yuru_adim(t, delta)
	if _cokuk:
		if _ekran != null:
			_ekran.visible = fposmod(float(t._t), 1.6) < 1.1
		return
	if cagri >= 0:
		_bekle_t -= delta
		if _bekle_t <= 0.0:
			Game.toast.emit("Numaratör: \"A%03d... A%03d?\" Kimse kalkmadı. Ding! Sıra bir sonrakine geçti; numaran yandı. Yeniden numara alman lazım." % [benim, benim])
			benim = -1
			cagri = -1
			_adv_t = 2.0
		return
	_adv_t -= delta
	if _adv_t > 0.0:
		return
	var rng: RandomNumberGenerator = t._rng
	_adv_t = rng.randf_range(7.0, 13.0) * (1.4 if _acik.size() < 3 else 1.0)
	sira += 1
	var g: int = int(_acik[rng.randi() % _acik.size()])
	_ekran_yaz(g)
	if YURU_ON:
		_gise_bosalt(t, g)
		if not (benim >= 0 and sira >= benim):
			_koltuktan_gonder(t, g)
	if benim >= 0 and sira >= benim:
		sira = benim
		cagri = g
		_bekle_t = 45.0
		_ekran_yaz(g)
		Game.toast.emit("Ding! Ekranda A%03d → %d. Sıra sende: %d numaralı gişeye git (E)." % [benim, g + 1, g + 1])


# ---------- v335 yürüyen vatandaşlar ----------
func _gise_bosalt(t, g: int) -> void:
	var e = _gise_m.get(g)
	_gise_m.erase(g)
	if e == null:
		return
	var var_mi: bool = false
	for x in t._npc:
		if is_same(x, e):
			var_mi = true
	if not var_mi:
		return
	var p: Vector2 = e["p"]
	var yol: Array = [Vector2(p.x, 5.2), Vector2(float(KORIDOR_X[1]), 5.2), Vector2(float(KORIDOR_X[1]), 1.0), Vector2(0.0, 0.35)]
	_yuru_basla(e, yol, -1)


func _koltuktan_gonder(t, g: int) -> void:
	var adaylar: Array = []
	for e in t._npc:
		if String(e["kip"]) == "koltuk":
			adaylar.append(e)
	if adaylar.is_empty():
		return
	var e: Dictionary = adaylar[t._rng.randi() % adaylar.size()]
	var p: Vector2 = e["p"]
	var gx: float = float(GX[g])
	var on_z: float = p.y + 0.6
	var yol: Array = [Vector2(p.x, on_z)]
	if p.y < 4.0:
		var kx: float = float(KORIDOR_X[0]) if absf(p.x - float(KORIDOR_X[0])) < absf(p.x - float(KORIDOR_X[1])) else float(KORIDOR_X[1])
		yol.append(Vector2(kx, on_z))
		yol.append(Vector2(kx, 5.0))
	else:
		yol.append(Vector2(p.x, 5.0))
	yol.append(Vector2(gx, 5.0))
	yol.append(Vector2(gx + t._rng.randf_range(-0.2, 0.2), GISE_Z))
	# koltuktan kalk: kalça ofsetsiz ayakta duruş
	(e["n"] as Node3D).transform = Transform3D(Basis(Vector3.UP, PI), Vector3(p.x, 0.0, p.y))
	e["ayakta"] = true
	_yuru_basla(e, yol, g)


func _yuru_basla(e: Dictionary, yol: Array, g: int) -> void:
	for y in _yuruyen:
		if is_same(y["e"], e):
			return
	e["kip"] = "yuru"
	_yuruyen.append({"e": e, "yol": yol, "i": 0, "g": g})


func _yuru_adim(t, delta: float) -> void:
	var liste: Array = _yuruyen
	_yuruyen = []                                # _gise_bosalt yeni yürüyüşü buraya ekleyebilir
	for y in liste:
		var e: Dictionary = y["e"]
		var n = e.get("n")
		if n == null or not is_instance_valid(n) or not t._npc.has(e):
			continue
		var yol: Array = y["yol"]
		var i: int = int(y["i"])
		var p: Vector2 = e["p"]
		var hedef: Vector2 = yol[i]
		var fark: Vector2 = hedef - p
		var ad_m: float = YURU_HIZ * delta
		if fark.length() <= ad_m:
			p = hedef
			i += 1
			y["i"] = i
		else:
			p += fark.normalized() * ad_m
		e["p"] = p
		var yon: float = atan2(-fark.x, -fark.y) if fark.length() > 0.01 else (n as Node3D).rotation.y
		(n as Node3D).transform = Transform3D(Basis(Vector3.UP, yon), Vector3(p.x, 0.0, p.y))
		if i < yol.size():
			_yuruyen.append(y)
			continue
		var g: int = int(y["g"])
		if g < 0:
			t._npc.erase(e)
			(n as Node).queue_free()
			continue
		e["kip"] = "konus"
		(n as Node3D).transform = Transform3D(Basis(Vector3.UP, PI), Vector3(p.x, 0.0, p.y))
		if _gise_m.has(g):
			_gise_bosalt(t, g)               # bu arada gişeye biri geldiyse o çıksın
		_gise_m[g] = e


# ---------- etkileşim ----------
func _gise_yakin(lp: Vector2) -> int:
	for i in range(3):
		if lp.distance_to(Vector2(float(GX[i]), GISE_Z)) < 1.0:
			return i
	return -1


func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(NUM_P) < 1.0:
		if benim >= 0:
			return {"prompt": "Numaran A%03d" % benim, "prompt_sub": "Ekranda A%03d · E: yeni numara al" % sira, "prompt_key": "E"}
		return {"prompt": "Sıra numaratörü", "prompt_sub": "E: numara al", "prompt_key": "E"}
	var g: int = _gise_yakin(lp)
	if g >= 0:
		if not _acik.has(g):
			return {"prompt": "Gişe %d (kapalı)" % (g + 1), "prompt_sub": "", "prompt_key": ""}
		if cagri == g:
			return {"prompt": "Gişe %d — sıra sende" % (g + 1), "prompt_sub": "E: işlemini yap", "prompt_key": "E"}
		return {"prompt": "Gişe %d" % (g + 1), "prompt_sub": "E: soru sor · resmî yazı (sırasız)", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var m = t._wd.main
	if lp.distance_to(NUM_P) < 1.0:
		var bekleyen: int = 3 + t._rng.randi() % 6
		benim = sira + bekleyen
		cagri = -1
		Game.toast.emit("Numaratörden fiş çıktı: A%03d. \"Önünüzde %d kişi var.\" Ekranda A%03d yazıyor.%s" % [benim, bekleyen, sira,
			" Sistem arızalı; fiş yine de çıktı, umut fakirin ekmeği." if _cokuk else ""])
		return true
	var g: int = _gise_yakin(lp)
	if g < 0 or not _acik.has(g):
		return false
	if cagri == g:
		m.menu.open("Gişe %d — memur gözlüğünün üstünden baktı: \"Buyurun, A%03d?\"" % [g + 1, benim], _islem_ops(t))
		return true
	var ops: Array = [{"t": "\"Bir şey soracaktım...\"", "cb": _soru.bind(t)}]
	if int(Game.flags.get("kamu_resmi_" + _tur, -1)) != Game.day:
		ops.append({"t": "Resmî yazı teslim et (Zabıta Müdürlüğü, sırasız)", "cb": _resmi.bind(t)})
	if _cokuk:
		ops.append({"t": "Sistemi bekle (30 dk)", "cb": _sistem_bekle.bind(t)})
	m.menu.open("Gişe %d — memur ekrana bakıyor, sen memura." % (g + 1), ops)
	return true


func _islem_ops(t) -> Array:
	if _tur == "vergi":
		return [{"t": "Motorlu taşıt vergisi taksiti — 1.150 ₺", "cb": _ode.bind(t, 1150, "MTV taksitini yatırdın. Memur dekontu damgaladı, bir de fotokopisini verdi: \"Saklayın, yarın lazım olur.\" Hiç lazım olmadı ama sakladın.")},
			{"t": "Esnaf vergi levhası sorgusu (denetim için)", "cb": _levha.bind(t)},
			{"t": "Gecikme zammına itiraz et", "cb": _itiraz.bind(t)}]
	return [{"t": "Elektrik + su faturası — 640 ₺", "cb": _ode.bind(t, 640, "Faturaları ödedin. Memur: \"İnternetten de ödenir.\" Biliyorsun; internet faturası da burada ödendi.")},
		{"t": "Annene kargo: kolonya + lokum — 95 ₺", "cb": _ode.bind(t, 95, "Koli tartıldı, bantlandı, üstüne kocaman 'KIRILACAK' yazıldı. Kolonya plastik şişe, lokum kutuda; yine de kırılacak.")},
		{"t": "İadeli taahhütlü tebligatı imzala", "cb": _tebligat.bind(t)},
		{"t": "Koleksiyon pulu al — 20 ₺", "cb": _ode.bind(t, 20, "Galata Kulesi pulu aldın. Memur: \"Mektup yazacak mısınız?\" Yazmayacaksın; pul albüme.")}]


func _bitir() -> void:
	benim = -1
	cagri = -1
	_adv_t = 3.0


func _ode(_t, fiyat: int, msg: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺, yetmiyor. Memur: \"Kredi kartı geçmez, nakit ya da banka kartı.\" Sıranı yaktın." % Game.fmt(Game.money))
		_bitir()
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.advance_minutes(6)
	Game.stats_changed.emit()
	Game.toast.emit(msg)
	_bitir()


func _levha(_t) -> void:
	Game.advance_minutes(12)
	if int(Game.flags.get("vergi_levha", -1)) != Game.day:
		Game.flags["vergi_levha"] = Game.day
		Game.amir += 1
		Game.stats_changed.emit()
		Game.toast.emit("Memur mahalle esnafının vergi levhası listesini çıkardı: üç dükkânın kaydı başka adreste, birininki 2011'de kapanmış ama dükkân açık. Denetim defterine yazdın. (Amir +1)")
	else:
		Game.toast.emit("\"Bugün bir liste aldınız zaten, zabıta bey.\" Aldın. Aynı liste.")
	_bitir()


func _itiraz(_t) -> void:
	Game.advance_minutes(20)
	Game.toast.emit("İtiraz dilekçesi yazdın, memur okudu: \"Gerekçe: 'Unuttum.' Bu gerekçe değil, itiraf.\" Yine de kayda aldı; cevap 30 gün içinde posta ile gelecek. Postacı Hüseyin Efendi getirecek.")
	_bitir()


func _tebligat(_t) -> void:
	Game.advance_minutes(5)
	Game.toast.emit("Tebligat: Zabıta Müdürlüğü'nden size, \"Fazla mesai cetvelinizi imzalamayı unuttunuz.\" Postacı kapıda bulamamış; sen de müdürlükte bulunmuyormuşsun. İmzaladın, döngü kapandı.")
	_bitir()


func _soru(t) -> void:
	Game.advance_minutes(3)
	var l: Array = ["Memur: \"Numara aldınız mı?\" Almadın. \"Numaratör orada.\" Arkadan biri: \"Sıra var kardeşim!\"",
		"Memur: \"Soru için de numara alınıyor.\" Sorunu sormadan cevabını aldın.",
		"Memur sorunu dinledi, cevapladı, sonra \"Ama bu bizim değil, karşı binanın işi\" dedi. Karşı bina kapalı."]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func _resmi(_t) -> void:
	Game.flags["kamu_resmi_" + _tur] = Game.day
	Game.advance_minutes(6)
	Game.amir += 1
	Game.stats_changed.emit()
	if _tur == "vergi":
		Game.toast.emit("Müdürlüğün resmî yazısını (kaldırım işgali cezaları listesi) teslim ettin, evrak kaydı aldın. Salondan bir ses: \"Torpil!\" Memur: \"Resmî yazı, amca.\" (Amir +1)")
	else:
		Game.toast.emit("Müdürlüğün iade tebligatlarını teslim ettin; memur tek tek barkod okuttu. Koltuklardan biri: \"Zabıta sıra beklemez mi?\" (Amir +1)")


func _sistem_bekle(t) -> void:
	Game.advance_minutes(30)
	if t._rng.randf() < 0.45:
		_cokuk = false
		_ekran_yaz(-1)
		if _ekran != null:
			_ekran.visible = true
		Game.toast.emit("Yarım saat sonra monitörler maviden beyaza döndü. Salonda alkış. Memurlar çay bardaklarını bıraktı; sıra yeniden ilerliyor.")
	else:
		Game.toast.emit("Yarım saat bekledin. Memur: \"Ankara'dan düzeltiyorlar.\" İkinci çay geldi. Sistem hâlâ arızalı.")


func laf() -> Array:
	if _cokuk:
		return LAF_COKUK
	return LAF_VERGI if _tur == "vergi" else LAF_PTT


func sohbet() -> Array:
	return SOH_VERGI if _tur == "vergi" else SOH_PTT


func giris(ad: String) -> String:
	if _tur_of({"n": ad}) == "vergi":
		return "%s'ne girdin. Flüoresan, kâğıt ve sabır kokusu; ekrandaki numara, salondaki herkesin elindekinden küçük." % ad
	return "%s'ne girdin. Koli bandı sesi, kargo terazisinin bip'i; koltuklarda fatura tutan emekliler." % ad.replace("PTT", "POSTAŞ")


func cikis() -> String:
	return "Gişe salonundan çıktın. Arkandan numaratör: \"Ding!\""


func kapali(_t, v: Dictionary) -> bool:
	if _tur_of(v) == "vergi":
		Game.toast.emit("%s kapalı (08.30-17.00, hafta sonu kapalı). Kapıda: \"İşlemlerinizi e-Vergi'den yapabilirsiniz.\" Şifren yok; şifre için sıra almak lazım." % String(v.get("n", "Vergi Dairesi")))
	else:
		Game.toast.emit("POSTAŞ şubesi kapalı (08.30-17.30, Pazar kapalı). Kapının yanındaki sarı kutuya atılan mektuplar sabah toplanır.")
	return true


func kapali_hud(_v: Dictionary) -> String:
	return " · E: kapıdaki duyuru"


# ---------- sokak: POSTAŞ posta kutusu / vergi dairesi levhası ----------
func dis(t, st: SurfaceTool, _gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if _tur_of(v) == "vergi":
		var c: Vector2 = a + f * 2.97 + r * 1.6
		var y0: float = float(t.zemin_y(c.x, c.y))
		var p0: Vector2 = c - r * 0.45
		var p1: Vector2 = c + r * 0.45 - f * 0.03
		t._b(st, minf(p0.x, p1.x), y0 + 1.6, minf(p0.y, p1.y), maxf(p0.x, p1.x), y0 + 2.2, maxf(p0.y, p1.y), Color(0.78, 0.62, 0.25))
		var lb: Label3D = Label3D.new()
		lb.text = "VERGİ DAİRESİ\nMÜDÜRLÜĞÜ"
		lb.font = FONT
		lb.font_size = 26
		lb.pixel_size = 0.004
		lb.outline_size = 0
		lb.modulate = Color(0.15, 0.1, 0.05)
		var cc: Vector2 = c - f * 0.05
		lb.position = Vector3(cc.x, y0 + 1.9, cc.y)
		lb.rotation.y = atan2(-f.x, -f.y)
		lb.double_sided = false
		lb.visibility_range_end = 40.0
		t._dis_root.add_child(lb)
		return []
	# POSTAŞ posta kutusu: kaldırımda, kapının sağında
	var q: Vector2 = a + f * 2.3 + r * 1.7
	var y1: float = float(t.zemin_y(q.x, q.y))
	var sari: Color = Color(0.98, 0.78, 0.08)
	t._b(st, q.x - 0.05, y1, q.y - 0.05, q.x + 0.05, y1 + 0.75, q.y + 0.05, Color(0.2, 0.2, 0.22))
	t._b(st, q.x - 0.26, y1 + 0.75, q.y - 0.22, q.x + 0.26, y1 + 1.35, q.y + 0.22, sari)
	t._b(st, q.x - 0.28, y1 + 1.35, q.y - 0.24, q.x + 0.28, y1 + 1.42, q.y + 0.24, sari.darkened(0.2))
	var ag: Vector2 = q - f * 0.225
	t._b(st, ag.x - 0.14, y1 + 1.2, ag.y - 0.14, ag.x + 0.14, y1 + 1.24, ag.y + 0.14, Color(0.1, 0.1, 0.1))
	var lb2: Label3D = Label3D.new()
	lb2.text = "POSTAŞ"
	lb2.font = FONT
	lb2.font_size = 30
	lb2.pixel_size = 0.004
	lb2.outline_size = 0
	lb2.modulate = Color(0.1, 0.18, 0.42)
	var cc2: Vector2 = q - f * 0.23
	lb2.position = Vector3(cc2.x, y1 + 1.0, cc2.y)
	lb2.rotation.y = atan2(-f.x, -f.y)
	lb2.double_sided = false
	lb2.visibility_range_end = 40.0
	t._dis_root.add_child(lb2)
	return [[q * 8.0, q * 8.0, 0.32 * 8.0]]

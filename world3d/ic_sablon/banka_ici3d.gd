extends RefCounted
# v178 D1: Banka şubesi içi (ic_temel3d.gd tür modülü). Tarif: docs/detay-gecesi.md §1 D1.
#  Oda 14 x 10 m (yerel x −7..7, kapı z = 0, arka duvar z = 10), yükseklik 3.4 m, açık gri granit döşeme, asma tavan.
#  * Girişte solda camla ayrılmış ATM köşesi (2 Paramatik), sağda güvenlik görevlisi ve sıra numaratörü.
#  * Ortada iki sıra metal üçlü bekleme koltuğu (12 kişi), sağda bireysel müşteri temsilcisi masası, su sebili.
#  * Arkada 4 vezneli tezgâh (cam bölmeler, vezne numaraları), tavandan sarkan kırmızı LED sıra ekranı,
#    sağ arka köşede camlı müdür odası, arka duvarda banka adı ve kurum rengi şerit.
#  * Sıra: numaratör ekranı her birkaç saniyede ilerler; çağrılan müşteri koltuktan kalkıp vezneye yürür, işini görür,
#    dışarı çıkar; bir süre sonra kapıdan yeni biri girip boş koltuğa oturur. Oyuncu numara alır, sırası gelince
#    söylenen vezneye gidip E: kira havalesi, kart borcu kapatma, esnafın harcını yatırma. Numaratör bazen atlar.
#  * Saat: 09-17, hafta sonu kapalı (data/ic_mekan.json). 12.00-13.30 öğle arası iki vezne kapalı, salon dolu;
#    ayın 17'si emekli maaş günü (salon tıklım tıklım). Kapalıyken kapıda E → Paramatik (7/24).
#  * Sokakta: her banka kapısının yanında ATM (kurum renginde başlık, gece parlayan ekran), çarpışma kapsülü.
# KAPATMA: ic_temel3d.gd IC_ENABLED = false (tüm yeni türler) ya da TURLER'den "banka" satırını sil.

const PS = preload("res://world3d/ic_sablon/personel3d.gd")   # v203 D5 çalışan modelleri
const KR = preload("res://world3d/karakter3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const VEZNE_X: Array = [-4.8, -2.4, 0.0, 2.4]
const VEZNE_Z: float = 7.2                     # müşterinin vezne önünde durduğu çizgi
const KORIDOR_X: float = -0.5
const EN_COK: int = 22                         # mekan_ici3d.EN_COK_MODEL ile aynı                  # koltuk sıraları arasındaki geçit
const SIRA_Z: Array = [4.3, 5.7]
const SIRA_CX: Array = [-2.2, 1.2]
const ATM_P: Vector2 = Vector2(-5.85, 1.95)
const NUM_P: Vector2 = Vector2(2.9, 2.2)
const GUV_P: Vector2 = Vector2(1.7, 1.6)
const TEM_P: Vector2 = Vector2(4.0, 2.8)
const MUSTERI: Array = ["yaya_amca_1", "yaya_teyze_1", "yaya_esnaf_1", "yaya_genc_1", "yaya_amca_2", "yaya_teyze_3", "ogrenci",
	"yaya_esnaf_2", "yaya_amca_3", "yaya_asosyal_2", "yaya_teyze_2", "yaya_turist_1", "yaya_hoduk_1", "yaya_genc_2"]
const EMEKLI: Array = ["yaya_amca_1", "yaya_teyze_1", "yaya_amca_2", "yaya_teyze_3", "yaya_amca_3", "yaya_teyze_2", "teyze"]
const VEZNEDAR: Array = ["yaya_genc_3", "yaya_asosyal_1", "yaya_genc_2", "yaya_asosyal_3"]
const LAF: Array = ["Kızım bu numara benim mi, senin mi? Ekranda yazan bizimki değil mi?",
	"Sistem yine yavaş, efendim. Sabahtan beri yavaş. Dün de yavaştı.",
	"Bakın torunum Ankara'da mühendis. Fotoğrafı burada, telefonda... bir dakika...",
	"A052 vezneye! A052! Kimse yok mu? Peki, A053.",
	"Ben sadece bir şey soracaktım. Numara almam lazım mı? — Lazım teyzeciğim.",
	"Kartımı bloke etmişler. Ben bir şey yapmadım. Kart kendi kendine bloke oldu.",
	"Bu dekontun bir fotokopisini alabilir miyim? Islak imzalı olsun.",
	"Şifremi unuttum. Doğum tarihim değil. Doğum tarihimin tersi de değil.",
	"Ding! — Herkes aynı anda başını kaldırdı, ekrana baktı, numarasına baktı, iç çekti.",
	"Öğle arası iki vezne kapalı, salon iki kat dolu. Matematik bu.",
	"Emekli maaşı yatmış mı kızım? Yatmış. Bir de sen söyle, emin olayım."]
const SOHBET: Array = ["\"Zabıta bey, siz de mi sıradasınız? Ben A061'im, 1998'den beri.\"",
	"\"Bankaya kart aidatını geri almaya geldim. Üç yıldır geliyorum, aidat hâlâ onlarda.\"",
	"\"İnternet bankacılığı var diyorlar. Var da, şifre nerede? Şifre burada, şubede.\"",
	"\"Ben esnafım; vergiyi yatırırım, kirayı yatırırım, bir tek ben yatamam.\"",
	"\"Numaratör beni atladı abi. Ben de onu atladım, şimdi kim kimi bekliyor bilmiyoruz.\"",
	"\"Güvenlik çantamı açtırdı. İçinde çanta vardı, onu da açtırdı.\""]
const GUV_LAF: Array = ["Güvenlik: \"Çantanızı açar mısınız? ... Tamam, kapatabilirsiniz. Ne aradığımı ben de bilmiyorum.\"",
	"Güvenlik: \"Şubede cep telefonuyla görüşülmez.\" Telefonu çaldı, açtı: \"Efendim anne.\"",
	"Güvenlik: \"Numara oradan alınıyor, ekran orada, vezne orada. Ben burada.\"",
	"Güvenlik: \"Emekli maaş günü sandalye yetmiyor zabıta bey, ben de ayakta duruyorum, dayanışma.\"",
	"Güvenlik: \"Paramatik kart yuttu diye ATM'ye vuranı gördüm. ATM kazandı.\""]


var marka: Color = Color(0.35, 0.2, 0.55)
var sira: int = 40
var benim: int = -1
var benim_vezne: int = -1
var benim_t: float = 0.0
var _atladi: bool = false
var _acik: Array = []                          # açık vezne indeksleri
var _mesgul: Dictionary = {}                   # vezne → true (önünde biri işlem yapıyor)
var _adv_t: float = 4.0
var _ekran: Label3D = null
var _koltuk: Array = []                        # {"hp": Vector3, "on": Vector2, "e": Dictionary}
var _yuruyen: Array = []                       # {"e", "dur", "yol": Array, "t", "v", "k"}
var _maas: bool = false
var _ogle: bool = false


# Kapalı saatte yine de açık mı (eczane: nöbetçi). Bu türde hep false.
static func acik_ozel(_v: Dictionary) -> bool:
	return false


# ---------- kurulum ----------
static func marka_rengi(ad: String) -> Color:
	var tablo: Array = [["Esnaf", Color(0.1, 0.48, 0.28)], ["Halkın", Color(0.1, 0.3, 0.65)], ["Boğaziçi", Color(0.0, 0.5, 0.55)],
		["Lale", Color(0.68, 0.1, 0.2)], ["Kumbara", Color(0.9, 0.5, 0.1)], ["Martı", Color(0.1, 0.2, 0.42)], ["Çınar", Color(0.38, 0.5, 0.15)]]
	for e in tablo:
		if ad.contains(String(e[0])):
			return e[1]
	return Color(0.4, 0.2, 0.55)


func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var ad: String = String(t._v.get("n", "BANKA"))
	marka = marka_rengi(ad)
	var rng: RandomNumberGenerator = t._rng
	var h: float = Game.hour()
	_ogle = h >= 12.0 and h < 13.5
	_maas = Game.day_of_month() == 17
	sira = 20 + rng.randi() % 60
	var gri: Color = Color(0.3, 0.32, 0.36)
	t._oda(st, gl, wn, -7.0, 7.0, 10.0, 3.4, Color(0.82, 0.82, 0.8), Color(0.77, 0.77, 0.76), Color(0.93, 0.93, 0.9), gri, 0.12, Color(0.95, 0.95, 0.95), 0.8)
	var cam: SurfaceTool = SurfaceTool.new()
	cam.begin(Mesh.PRIMITIVE_TRIANGLES)
	# asma tavan ızgarası
	for k in range(13):
		var x: float = -6.0 + float(k) * 1.0
		t._b(st, x - 0.015, 3.36, 0.0, x + 0.015, 3.4, 10.0, Color(0.78, 0.78, 0.78))
	for k2 in range(9):
		var z: float = 1.0 + float(k2) * 1.0
		t._b(st, -7.0, 3.36, z - 0.015, 7.0, 3.4, z + 0.015, Color(0.78, 0.78, 0.78))
	t._b(st, -1.1, 0.0, 0.05, 1.1, 0.012, 1.3, Color(0.2, 0.2, 0.22))                  # paspas
	_atm_kosesi(t, st, gl, cam)
	_numarator(t, st, gl)
	_koltuklar(t, st)
	_vezneler(t, st, gl, cam, rng)
	_mudur(t, st, cam)
	_temsilci(t, st)
	_suslar(t, st, gl, ad)
	for lx in [-3.6, 0.0, 3.6]:
		for lz in [2.4, 5.8]:
			t._lamba(st, gl, float(lx), float(lz), true, Color(0.96, 0.97, 1.0))
	var cm: StandardMaterial3D = StandardMaterial3D.new()
	cm.albedo_color = Color(0.75, 0.88, 0.92, 0.22)
	cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cm.roughness = 0.05
	cm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = cam.commit()
	mi.material_override = cm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._root.add_child(mi)


func _atm_kosesi(t, st: SurfaceTool, gl: SurfaceTool, cam: SurfaceTool) -> void:
	for z0 in [1.0, 2.15]:
		var z: float = float(z0)
		t._b(st, -6.95, 0.0, z, -6.45, 1.6, z + 0.75, Color(0.27, 0.29, 0.32))
		t._b(st, -6.97, 1.6, z - 0.02, -6.4, 1.9, z + 0.77, marka)
		t._b(gl, -6.45, 1.05, z + 0.17, -6.44, 1.37, z + 0.58, Color(0.35, 0.75, 0.95))      # ekran
		t._b(st, -6.45, 0.92, z + 0.22, -6.33, 0.98, z + 0.53, Color(0.12, 0.12, 0.13))       # tuş takımı
		t._b(gl, -6.45, 0.85, z + 0.55, -6.43, 0.88, z + 0.66, Color(0.3, 0.9, 0.4))         # kart yuvası ışığı
		t._yazi("PARAMATİK", Vector3(-6.39, 1.75, z + 0.375), PI * 0.5, 30, Color(1, 1, 1))
	t._blk(-7.0, 0.95, -6.4, 2.95)
	t._b(cam, -7.0, 0.0, 3.27, -5.3, 2.4, 3.33, Color.WHITE)
	t._b(st, -5.34, 0.0, 3.25, -5.28, 2.4, 3.35, Color(0.7, 0.72, 0.75))
	t._b(st, -7.0, 2.4, 3.25, -5.28, 2.46, 3.35, Color(0.7, 0.72, 0.75))
	t._blk(-7.0, 3.25, -5.3, 3.35)
	t._yazi("7/24 PARAMATİK", Vector3(-6.15, 2.2, 3.24), PI, 26, Color(0.2, 0.25, 0.3))


func _numarator(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	t._b(st, 2.65, 0.0, 2.6, 3.15, 1.35, 2.95, Color(0.85, 0.86, 0.88))
	t._b(st, 2.62, 1.35, 2.58, 3.18, 1.5, 2.97, marka)
	t._b(gl, 2.72, 0.95, 2.585, 3.08, 1.25, 2.6, Color(0.95, 0.95, 0.9))
	t._b(st, 2.82, 0.7, 2.57, 2.98, 0.74, 2.6, Color(0.15, 0.15, 0.15))           # fiş ağzı
	t._b(st, 2.84, 0.66, 2.55, 2.96, 0.7, 2.58, Color(0.98, 0.98, 0.96))           # sarkan fiş
	t._yazi("SIRA NO", Vector3(2.9, 1.42, 2.56), 0.0, 26, Color(1, 1, 1))
	t._blk(2.65, 2.6, 3.15, 2.95)
	t._blk(GUV_P.x - 0.25, GUV_P.y - 0.25, GUV_P.x + 0.25, GUV_P.y + 0.25)


func _koltuklar(t, st: SurfaceTool) -> void:
	var met: Color = Color(0.55, 0.58, 0.62)
	for rz0 in SIRA_Z:
		var rz: float = float(rz0)
		for cx0 in SIRA_CX:
			var cx: float = float(cx0)
			t._b(st, cx - 0.95, 0.42, rz - 0.22, cx + 0.95, 0.47, rz + 0.22, met)
			t._b(st, cx - 0.95, 0.47, rz - 0.27, cx + 0.95, 0.88, rz - 0.22, met)
			t._b(st, cx - 0.95, 0.12, rz - 0.05, cx + 0.95, 0.16, rz + 0.05, met.darkened(0.4))
			for lx in [-0.9, 0.9]:
				t._b(st, cx + float(lx) - 0.03, 0.0, rz - 0.2, cx + float(lx) + 0.03, 0.42, rz + 0.2, met.darkened(0.4))
			for ax in [-0.31, 0.31]:
				t._b(st, cx + float(ax) - 0.02, 0.47, rz - 0.15, cx + float(ax) + 0.02, 0.62, rz + 0.18, met.darkened(0.25))
			t._blk(cx - 0.95, rz - 0.3, cx + 0.95, rz + 0.25)
			for k in range(3):
				var sx: float = cx + (float(k) - 1.0) * 0.62
				_koltuk.append({"hp": Vector3(sx, 0.53, rz + 0.02), "on": Vector2(sx, rz + 0.55), "e": {}})


func _vezneler(t, st: SurfaceTool, gl: SurfaceTool, cam: SurfaceTool, rng: RandomNumberGenerator) -> void:
	var acik_say: int = 2 if _ogle else (4 if _maas or rng.randf() < 0.35 else 3)
	_acik.clear()
	for i in range(acik_say):
		_acik.append(i)
	t._b(st, -6.0, 0.0, 7.6, 3.6, 1.05, 7.75, marka)
	t._b(st, -6.0, 0.0, 7.75, 3.6, 1.05, 8.3, Color(0.88, 0.88, 0.86))
	t._b(st, -6.05, 1.05, 7.55, 3.65, 1.1, 8.35, Color(0.7, 0.7, 0.72))
	t._b(st, -6.0, 2.05, 7.6, 3.6, 2.15, 8.3, Color(0.95, 0.95, 0.95))
	for px in [-6.0, -3.6, -1.2, 1.2, 3.6]:
		t._b(st, float(px) - 0.03, 1.1, 7.6, float(px) + 0.03, 2.05, 8.3, marka.darkened(0.35))
	t._blk(-7.0, 7.6, 4.0, 10.0)
	t._b(st, -6.95, 0.0, 8.0, -6.05, 1.9, 9.8, Color(0.6, 0.62, 0.66))               # dosya dolabı
	for k in range(4):
		t._b(st, -6.06, 0.15 + float(k) * 0.45, 8.3, -6.04, 0.2 + float(k) * 0.45, 9.5, Color(0.4, 0.42, 0.45))
	for i in range(4):
		var vx: float = VEZNE_X[i]
		t._b(cam, vx - 1.15, 1.1, 7.88, vx + 1.15, 2.05, 7.92, Color.WHITE)
		t._b(st, vx - 0.18, 1.1, 7.6, vx + 0.18, 1.13, 7.88, Color(0.5, 0.5, 0.52))        # para gözü
		t._b(st, vx + 0.25, 1.1, 8.05, vx + 0.7, 1.45, 8.1, Color(0.1, 0.1, 0.12))         # monitör
		t._b(gl, vx + 0.28, 1.13, 8.045, vx + 0.67, 1.42, 8.05, Color(0.75, 0.85, 0.95))
		t._b(st, vx - 0.3, 1.1, 7.95, vx + 0.1, 1.13, 8.15, Color(0.2, 0.2, 0.22))         # klavye
		t._b(st, vx - 0.25, 2.15, 7.56, vx + 0.25, 2.45, 7.6, marka)
		t._yazi(str(i + 1), Vector3(vx, 2.3, 7.55), PI, 64, Color(1, 1, 1))
		if _acik.has(i):
			t._isci(PS.ad("banka_memure" if i % 2 == 0 else "banka_memuru", String(VEZNEDAR[i])), vx, 8.85, 0.0, "kasa")
		else:
			t._yazi("VEZNE KAPALI" if not _ogle else "ÖĞLE ARASI", Vector3(vx, 1.55, 7.86), PI, 30, Color(0.8, 0.1, 0.1))
	# sıra ekranı (tavandan sarkar)
	t._b(st, -2.1, 2.6, 7.36, 0.3, 3.05, 7.5, Color(0.06, 0.06, 0.07))
	t._b(st, -1.95, 3.05, 7.42, -1.92, 3.4, 7.45, Color(0.5, 0.5, 0.5))
	t._b(st, 0.12, 3.05, 7.42, 0.15, 3.4, 7.45, Color(0.5, 0.5, 0.5))
	_ekran = Label3D.new()
	_ekran.font = FONT
	_ekran.font_size = 72
	_ekran.pixel_size = 0.004
	_ekran.modulate = Color(1.0, 0.18, 0.1)
	_ekran.outline_size = 0
	_ekran.shaded = false
	_ekran.position = Vector3(-0.9, 2.83, 7.34)
	_ekran.rotation.y = PI
	t._root.add_child(_ekran)
	_ekran_yaz(-1)
	t._yazi("LÜTFEN SIRANIZI BEKLEYİNİZ", Vector3(-0.9, 2.52, 7.35), PI, 24, Color(0.25, 0.25, 0.28))


func _mudur(t, st: SurfaceTool, cam: SurfaceTool) -> void:
	t._b(cam, 4.0, 0.0, 6.28, 7.0, 2.5, 6.32, Color.WHITE)
	t._b(cam, 3.98, 0.0, 6.3, 4.02, 2.5, 10.0, Color.WHITE)
	t._b(st, 3.96, 2.5, 6.26, 7.0, 3.4, 6.34, Color(0.93, 0.93, 0.9))
	t._b(st, 3.94, 2.5, 6.3, 4.04, 3.4, 10.0, Color(0.93, 0.93, 0.9))
	t._b(st, 3.94, 0.0, 6.26, 4.04, 2.5, 6.34, Color(0.6, 0.62, 0.66))
	t._blk(3.9, 6.1, 7.0, 10.0)
	t._b(st, 4.9, 0.71, 8.2, 6.1, 0.76, 8.8, Color(0.35, 0.22, 0.14))
	t._b(st, 4.95, 0.0, 8.25, 6.05, 0.71, 8.3, Color(0.3, 0.19, 0.12))
	t._b(st, 5.2, 0.76, 8.55, 5.7, 1.1, 8.6, Color(0.1, 0.1, 0.12))
	t._b(st, 6.3, 0.0, 9.4, 6.9, 1.8, 9.95, Color(0.5, 0.35, 0.2))                    # dolap
	t._sandalye(st, 5.5, 9.25, 0.0, false, Color(0.12, 0.12, 0.14))
	t._yazi("ŞUBE MÜDÜRÜ", Vector3(5.5, 2.05, 6.26), PI, 28, Color(0.2, 0.22, 0.26))
	_otur(t, "yaya_hoduk_3", Vector3(5.5, 0.53, 9.22), 0.0, "telefon")


func _temsilci(t, st: SurfaceTool) -> void:
	t._b(st, 4.6, 0.71, 3.2, 5.8, 0.76, 4.2, Color(0.9, 0.9, 0.88))
	t._b(st, 4.62, 0.0, 3.22, 4.7, 0.71, 4.18, marka)
	t._b(st, 5.15, 0.76, 3.8, 5.6, 1.1, 3.85, Color(0.1, 0.1, 0.12))
	t._blk(4.6, 3.2, 5.8, 4.2)
	t._sandalye(st, 6.35, 3.7, PI * 0.5, false, Color(0.12, 0.12, 0.14))
	t._sandalye(st, 4.05, 3.7, -PI * 0.5, false, Color(0.12, 0.12, 0.14))
	t._blk(6.15, 3.5, 6.55, 3.9)
	t._blk(3.85, 3.5, 4.25, 3.9)
	t._yazi("BİREYSEL MÜŞTERİ\nTEMSİLCİSİ", Vector3(6.96, 1.9, 3.7), -PI * 0.5, 26, Color(0.2, 0.22, 0.26))
	_otur(t, "yaya_asosyal_3", Vector3(6.32, 0.53, 3.7), PI * 0.5, "")
	if t._rng.randf() < 0.7:
		_otur(t, String(EMEKLI[t._rng.randi() % EMEKLI.size()]), Vector3(4.08, 0.53, 3.7), -PI * 0.5, "")


func _suslar(t, st: SurfaceTool, gl: SurfaceTool, ad: String) -> void:
	t._b(st, -7.0, 2.55, 9.95, 7.0, 2.72, 10.0, marka)                                 # kurum şeridi
	t._levha(st, ad.to_upper(), -1.2, 3.08, 6.4, 0.42, marka, Color(1, 1, 1), 34)
	# su sebili
	t._b(st, 6.6, 0.0, 5.2, 6.95, 1.0, 5.6, Color(0.92, 0.92, 0.94))
	t._b(st, 6.65, 1.0, 5.25, 6.9, 1.45, 5.55, Color(0.45, 0.65, 0.9))
	t._blk(6.55, 5.15, 7.0, 5.65)
	# broşür standı
	t._b(st, -4.75, 0.0, 4.0, -4.35, 1.5, 4.3, Color(0.75, 0.76, 0.78))
	for k in range(4):
		var c: Color = [marka, Color(0.95, 0.75, 0.2), Color(0.85, 0.3, 0.25), Color(0.3, 0.6, 0.85)][k]
		t._b(st, -4.72, 0.5 + float(k) * 0.25, 3.97, -4.38, 0.7 + float(k) * 0.25, 4.0, c)
	t._blk(-4.8, 3.95, -4.3, 4.35)
	# yapay bitkiler
	for p in [Vector2(6.5, 0.55), Vector2(-4.7, 0.55)]:
		var q: Vector2 = p
		t._b(st, q.x - 0.2, 0.0, q.y - 0.2, q.x + 0.2, 0.45, q.y + 0.2, Color(0.25, 0.25, 0.27))
		t._b(st, q.x - 0.32, 0.45, q.y - 0.3, q.x + 0.32, 1.25, q.y + 0.3, Color(0.2, 0.5, 0.25))
		t._b(st, q.x - 0.22, 1.25, q.y - 0.2, q.x + 0.22, 1.55, q.y + 0.2, Color(0.25, 0.55, 0.28))
		t._blk(q.x - 0.25, q.y - 0.25, q.x + 0.25, q.y + 0.25)
	# afişler
	t._b(st, -6.99, 1.3, 5.0, -6.96, 2.3, 6.4, Color(0.97, 0.96, 0.93))
	t._b(st, -6.995, 2.1, 5.0, -6.97, 2.3, 6.4, marka)
	t._yazi("KONUT KREDİSİNDE\nBÜYÜK FIRSAT*", Vector3(-6.95, 1.85, 5.7), PI * 0.5, 30, Color(0.15, 0.15, 0.18))
	t._yazi("*Şartlar geçerlidir. Şartlar şubede değil,\nbaşka bir şubededir.", Vector3(-6.95, 1.42, 5.7), PI * 0.5, 13, Color(0.35, 0.35, 0.38))
	t._b(st, 6.96, 1.3, 1.2, 6.99, 2.3, 2.4, Color(0.97, 0.96, 0.93))
	t._yazi("EMEKLİYE\nPROMOSYON!", Vector3(6.95, 1.85, 1.8), -PI * 0.5, 30, marka.darkened(0.2))
	t._yazi("Şubede cep telefonuyla\ngörüşmeyiniz.", Vector3(6.95, 2.2, 4.7), -PI * 0.5, 20, Color(0.6, 0.1, 0.1))
	# klima (iç ünite)
	t._b(st, -6.98, 2.7, 6.9, -6.75, 3.0, 8.0, Color(0.95, 0.95, 0.95))
	t._b(st, -6.76, 2.72, 6.95, -6.74, 2.76, 7.95, Color(0.6, 0.6, 0.62))
	# duvar saati
	t._b(st, 2.9, 2.75, 9.95, 3.3, 3.15, 9.98, Color(0.95, 0.95, 0.95))
	t._b(gl, 3.09, 2.8, 9.94, 3.11, 3.0, 9.95, Color(0.1, 0.1, 0.1))


# ---------- insanlar ----------
func _otur(t, ad: String, hp: Vector3, yaw: float, el: String) -> Dictionary:
	if t._npc.size() >= EN_COK:
		return {}
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return {}
	var b: Basis = Basis(Vector3.UP, yaw)
	var n: Node3D = d["n"]
	n.transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = el
	var e: Dictionary = {"d": d, "kip": "koltuk", "sd": hp.x * 2.3 + hp.z, "n": n, "p": Vector2(hp.x, hp.z)}
	t._npc.append(e)
	return e


func _oturt(e: Dictionary, k: int, el: String) -> void:
	var s: Dictionary = _koltuk[k]
	var hp: Vector3 = s["hp"]
	var d: Dictionary = e["d"]
	var b: Basis = Basis(Vector3.UP, PI)
	(e["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = el
	e["kip"] = "koltuk"
	e["p"] = Vector2(hp.x, hp.z)
	s["e"] = e


func _yogun() -> float:
	var h: float = Game.hour()
	var y: float = 0.55
	if _ogle:
		y = 0.95
	elif h < 10.0:
		y = 0.75
	elif h >= 16.0:
		y = 0.85
	if _maas:
		y += 0.3
	return minf(1.0, y)


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	t._isci(PS.ad("guvenlik", "yaya_esnaf_3"), GUV_P.x, GUV_P.y, 0.0, "dur")      # güvenlik görevlisi (v203 D5 modeli)
	var yog: float = _yogun()
	var els: Array = ["telefon", "", "gazete", "uyu", "telefon", "", "cam"]
	var sec: Array = []
	for i in range(_koltuk.size()):
		sec.append(i)
	for i in range(sec.size() - 1, 0, -1):
		var j: int = rng.randi() % (i + 1)
		var tmp = sec[i]
		sec[i] = sec[j]
		sec[j] = tmp
	var dolu: int = int(round(float(_koltuk.size()) * yog * rng.randf_range(0.8, 1.0)))
	for i in range(dolu):
		var havuz: Array = EMEKLI if _maas and rng.randf() < 0.7 else MUSTERI
		var hp: Vector3 = _koltuk[sec[i]]["hp"]
		var e: Dictionary = _otur(t, String(havuz[rng.randi() % havuz.size()]), hp, PI, String(els[i % els.size()]))
		if e.is_empty():
			break
		_koltuk[sec[i]]["e"] = e
	# açık veznelerin önünde işini gören müşteriler
	for v in _acik:
		if rng.randf() > 0.4 + 0.4 * yog:
			continue
		var vx: float = VEZNE_X[int(v)]
		if t._npc.size() >= EN_COK:
			break
		var d: Dictionary = t._model(String(MUSTERI[rng.randi() % MUSTERI.size()]))
		if d.is_empty():
			continue
		var n: Node3D = d["n"]
		n.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(vx, 0.0, VEZNE_Z))
		var e2: Dictionary = {"d": d, "kip": "konus", "sd": vx * 1.7, "n": n, "p": Vector2(vx, VEZNE_Z), "ayakta": true}
		t._npc.append(e2)
		_yuruyen.append({"e": e2, "dur": "islem", "yol": [], "t": rng.randf_range(3.0, 10.0), "v": int(v), "k": -1})
		_mesgul[int(v)] = true
	_adv_t = rng.randf_range(3.0, 6.0)


# ---------- her kare ----------
func _ekran_yaz(v: int) -> void:
	if _ekran == null:
		return
	if v < 0:
		_ekran.text = "A%03d" % sira
	else:
		_ekran.text = "A%03d  →  %d" % [sira, v + 1]


func adim(t, delta: float, _lp: Vector2) -> void:
	var rng: RandomNumberGenerator = t._rng
	_adv_t -= delta
	if _adv_t <= 0.0:
		_ilerle(t, rng)
	if benim_vezne >= 0:
		benim_t -= delta
		if benim_t <= 0.0:
			Game.toast.emit("Numaran (A%03d) geçti. Veznedar bir sonrakini çağırdı; senin numaranla işlem yapan bir amca var gibi." % benim)
			_mesgul.erase(benim_vezne)
			benim = -1
			benim_vezne = -1
	var bitti: Array = []
	for w in _yuruyen:
		if _yuruyen_adim(w, delta, rng):
			bitti.append(w)
	for w in bitti:
		_yuruyen.erase(w)


func _ilerle(_t, rng: RandomNumberGenerator) -> void:
	var bos: Array = []
	for vv in _acik:
		if not _mesgul.has(int(vv)):
			bos.append(int(vv))
	if bos.is_empty():
		_adv_t = 2.0
		return
	_adv_t = rng.randf_range(14.0, 22.0) / float(maxi(1, _acik.size()))
	var v: int = int(bos[rng.randi() % bos.size()])
	if benim > 0 and sira + 1 == benim and not _atladi and rng.randf() < 0.12:
		_atladi = true
		sira += 2
		_ekran_yaz(v)
		Game.toast.emit("Ding! Ekran A%03d'ü gösterdi. Senin numaran A%03d'tü... Numaratör seni atladı. Güvenlik: \"Sistem öyle yapıyor abi, yeniden alın.\"" % [sira, benim])
		benim = -1
		return
	sira += 1
	_ekran_yaz(v)
	if sira == benim:
		benim_vezne = v
		benim_t = 45.0
		_mesgul[v] = true
		Game.toast.emit("Ding! A%03d → %d nolu vezne. Sıra sende! (45 saniye içinde vezneye git)" % [benim, v + 1])
		return
	# oturan birini çağır
	var dolu: Array = []
	for k in range(_koltuk.size()):
		if not (_koltuk[k]["e"] as Dictionary).is_empty():
			dolu.append(k)
	if dolu.is_empty():
		return
	var k2: int = int(dolu[rng.randi() % dolu.size()])
	var e: Dictionary = _koltuk[k2]["e"]
	_koltuk[k2]["e"] = {}
	var on: Vector2 = _koltuk[k2]["on"]
	var vx: float = VEZNE_X[v]
	_ayakta(e, on, PI)
	_yuruyen.append({"e": e, "dur": "git", "yol": [Vector2(KORIDOR_X, on.y), Vector2(KORIDOR_X, 6.95), Vector2(vx, 6.95), Vector2(vx, VEZNE_Z)],
		"t": 0.0, "v": v, "k": -1})
	_mesgul[v] = true


func _ayakta(e: Dictionary, p: Vector2, yaw: float) -> void:
	(e["n"] as Node3D).transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, 0.0, p.y))
	e["p"] = p
	e["kip"] = "yuru"
	e["ayakta"] = true
	(e["d"] as Dictionary)["el"] = ""


# Yürüyen/işlem yapan müşterinin durum makinesi; true = listeden çıkar (yerine oturdu).
func _yuruyen_adim(w: Dictionary, delta: float, rng: RandomNumberGenerator) -> bool:
	var e: Dictionary = w["e"]
	var n: Node3D = e["n"]
	var dur: String = String(w["dur"])
	match dur:
		"islem", "disari":
			w["t"] = float(w["t"]) - delta
			if float(w["t"]) > 0.0:
				return false
			if dur == "islem":
				_mesgul.erase(int(w["v"]))
				var vx: float = VEZNE_X[int(w["v"])]
				w["yol"] = [Vector2(vx, 6.95), Vector2(KORIDOR_X, 6.95), Vector2(KORIDOR_X, 1.2), Vector2(0.0, 0.35)]
				w["dur"] = "cik"
				e["kip"] = "yuru"
				return false
			var bos: Array = []
			for k in range(_koltuk.size()):
				if (_koltuk[k]["e"] as Dictionary).is_empty():
					bos.append(k)
			if bos.is_empty():
				w["t"] = 6.0
				return false
			var k2: int = int(bos[rng.randi() % bos.size()])
			_koltuk[k2]["e"] = e                      # yer ayırt
			var on: Vector2 = _koltuk[k2]["on"]
			w["k"] = k2
			w["yol"] = [Vector2(KORIDOR_X, 1.2), Vector2(KORIDOR_X, on.y), on]
			w["dur"] = "gir"
			_ayakta(e, Vector2(0.0, 0.35), PI)
			n.visible = true
			return false
	var yol: Array = w["yol"]
	if yol.is_empty():
		return _vardi(w)
	var p: Vector2 = e["p"]
	var hedef: Vector2 = yol[0]
	var dv: Vector2 = hedef - p
	var adimm: float = 1.05 * delta
	if dv.length() <= adimm:
		p = hedef
		yol.pop_front()
	else:
		p += dv.normalized() * adimm
	e["p"] = p
	var yaw: float = atan2(-dv.x, -dv.y) if dv.length() > 0.01 else n.rotation.y
	n.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, 0.0, p.y))
	if yol.is_empty():
		return _vardi(w)
	return false


func _vardi(w: Dictionary) -> bool:
	var e: Dictionary = w["e"]
	var n: Node3D = e["n"]
	match String(w["dur"]):
		"git":
			w["dur"] = "islem"
			w["t"] = randf_range(6.0, 12.0)
			e["kip"] = "konus"
			var p: Vector2 = e["p"]
			n.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(p.x, 0.0, p.y))
			return false
		"cik":
			n.visible = false
			w["dur"] = "disari"
			w["t"] = randf_range(5.0, 14.0)
			return false
		"gir":
			var els: Array = ["telefon", "", "gazete", "uyu"]
			_oturt(e, int(w["k"]), String(els[randi() % els.size()]))
			e.erase("ayakta")
			return true
	return true


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(ATM_P) < 1.1:
		return {"prompt": "Paramatik", "prompt_sub": "E: bakiye · para çek · kart borcu öde", "prompt_key": "E"}
	if lp.distance_to(NUM_P) < 1.0:
		if benim < 0:
			return {"prompt": "Sıra numaratörü", "prompt_sub": "E: numara al (ekranda A%03d)" % sira, "prompt_key": "E"}
		return {"prompt": "Numaran A%03d · ekranda A%03d" % [benim, sira], "prompt_sub": "E: koltukta bekle (zaman geçir)", "prompt_key": "E"}
	for i in range(4):
		if lp.distance_to(Vector2(float(VEZNE_X[i]), VEZNE_Z)) < 1.1:
			if i == benim_vezne:
				return {"prompt": "%d nolu vezne" % (i + 1), "prompt_sub": "E: işlem yap (A%03d)" % benim, "prompt_key": "E"}
			if _acik.has(i):
				return {"prompt": "%d nolu vezne" % (i + 1), "prompt_sub": "E: veznedara seslen", "prompt_key": "E"}
	if lp.distance_to(GUV_P) < 1.3:
		return {"prompt": "Güvenlik görevlisi", "prompt_sub": "E: laf at · kapı önü denetimi", "prompt_key": "E"}
	if lp.distance_to(TEM_P) < 1.1:
		return {"prompt": "Bireysel müşteri temsilcisi", "prompt_sub": "E: kart aidatı · faiz · borç yapılandırma", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var m = t._wd.main
	var bas: String = "%s — Cüzdan: %s ₺   Kart borcu: %s ₺" % [String(t._v.get("n", "")), Game.fmt(Game.money), Game.fmt(Game.debt)]
	if lp.distance_to(ATM_P) < 1.1:
		_atm_menu(t, bas)
		return true
	if lp.distance_to(NUM_P) < 1.0:
		if benim < 0:
			benim = sira + 3 + t._rng.randi() % 5
			_atladi = false
			Game.toast.emit("Numaratörden fiş aldın: A%03d. Ekranda A%03d var. Önünde %d kişi, arkanda bir teyze \"Ben de onun arkasındayım\" diyor." % [benim, sira, benim - sira])
		elif benim_vezne >= 0:
			Game.toast.emit("Sıra sende: %d nolu vezneye git!" % (benim_vezne + 1))
		else:
			var fark: int = maxi(0, benim - sira - 1)
			Game.advance_minutes(3 + fark * 3)
			sira = benim - 1
			_adv_t = 1.0
			Game.toast.emit("Metal koltukta oturdun, %d dakika bekledin. Bu sürede ekran üç kez ding'ledi, bir amca iki kez uyudu." % (3 + fark * 3))
		return true
	for i in range(4):
		if lp.distance_to(Vector2(float(VEZNE_X[i]), VEZNE_Z)) < 1.1:
			if i == benim_vezne:
				_vezne_menu(t, bas)
				return true
			if _acik.has(i):
				var l: Array = ["Veznedar camın ardından: \"Numaranız var mı efendim? Numarasız işlem yapamıyoruz, sistem kabul etmiyor.\"",
					"Veznedar: \"Bir dakika efendim, sistem açılıyor.\" Sistem açılmadı. \"Numara alın efendim.\"",
					"Veznedar ekrandan başını kaldırmadan numaratörü gösterdi. Parmağı bile kurum renginde."]
				Game.toast.emit(String(l[t._rng.randi() % l.size()]))
				return true
	if lp.distance_to(GUV_P) < 1.3:
		var opts: Array = [{"t": "Laf at", "cb": _guv_laf.bind(t)}]
		var dk: String = "banka_kapi_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			opts.append({"t": "Kapı önü ve ATM çevresi denetimi (zabıta)", "cb": _kapi_denetim.bind(t, dk)})
		m.menu.open("Güvenlik görevlisi", opts)
		return true
	if lp.distance_to(TEM_P) < 1.1:
		var o2: Array = [{"t": "Kart aidatımı geri istiyorum", "cb": _aidat.bind(t)},
			{"t": "Mevduat faizi ne kadar?", "cb": _faiz.bind(t)}]
		if Game.debt > 0:
			o2.append({"t": "Kart borcumu yapılandırın", "cb": _yapilandir.bind(t)})
		m.menu.open("Bireysel müşteri temsilcisi — " + bas, o2)
		return true
	return false


func _atm_menu(t, bas: String) -> void:
	var opts: Array = [{"t": "Bakiye sorgula", "cb": _bakiye.bind(t)}, {"t": "Para çek", "cb": _cek.bind(t)}]
	if Game.debt > 0:
		opts.append({"t": "Kart borcuna asgari ödeme — %s ₺" % Game.fmt(_asgari_tutar()), "cb": _asgari.bind(t)})
	t._wd.main.menu.open("PARAMATİK — " + bas, opts)


func _asgari_tutar() -> int:
	return mini(Game.debt, maxi(500, int(Game.debt / 10.0)))


func _bakiye(_t) -> void:
	Game.advance_minutes(2)
	Game.toast.emit("Paramatik: Hesap bakiyesi %s ₺, kart borcu %s ₺. \"Başka işlem yapmak ister misiniz?\" İstemiyorsun ama ekran ısrar ediyor." % [Game.fmt(Game.money), Game.fmt(Game.debt)])


func _cek(t) -> void:
	Game.advance_minutes(3)
	if t._rng.randf() < 0.08:
		Game.toast.emit("Paramatik kartını yuttu. Ekranda \"Lütfen şubenize başvurunuz\" yazıyor. Kart yarım dakika sonra utanarak geri çıktı.")
		return
	var l: Array = ["Para çektin. Makine 200'lük verdi; simitçi bozamayacak, sen de biliyorsun.",
		"Para çektin. Komisyon yazmadı, ama makine çok uzun düşündü; içinden bir şey hesapladı.",
		"Para çektin, fişi \"Hayır\" dedin, makine yine de fiş verdi. Çevre bilinci sende kaldı."]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func _asgari(_t) -> void:
	var tut: int = _asgari_tutar()
	if tut <= 0:
		Game.toast.emit("Kart borcun yok. Paramatik bu duruma alışkın değil, ekran bir an dondu.")
		return
	if Game.money < tut:
		Game.toast.emit("Cüzdanda %s ₺ var, asgari %s ₺. Paramatik: \"Yetersiz bakiye.\" Sen: \"Biliyorum.\"" % [Game.fmt(Game.money), Game.fmt(tut)])
		return
	Game.money -= tut
	Game.debt -= tut
	Game.advance_minutes(3)
	Game.stats_changed.emit()
	Game.toast.emit("Asgari ödeme yapıldı: %s ₺. Kalan kart borcu %s ₺. Faiz hesaplayıcısı arka planda sessizce döndü." % [Game.fmt(tut), Game.fmt(Game.debt)])


func _vezne_menu(t, bas: String) -> void:
	var opts: Array = []
	if Game.rent_due > 0:
		opts.append({"t": "Kira havalesi yap — %s ₺" % Game.fmt(Game.rent_due), "cb": _islem.bind(t, "kira")})
	if Game.debt > 0:
		opts.append({"t": "Kart borcunun tamamını kapat — %s ₺" % Game.fmt(Game.debt), "cb": _islem.bind(t, "borc")})
		opts.append({"t": "Kart borcuna asgari ödeme — %s ₺" % Game.fmt(_asgari_tutar()), "cb": _islem.bind(t, "asgari")})
	opts.append({"t": "Kapıdaki simitçinin ruhsat harcını yatır (iyilik) — 150 ₺", "cb": _islem.bind(t, "harc")})
	opts.append({"t": "200'lüğü bozdur", "cb": _islem.bind(t, "boz")})
	t._wd.main.menu.open("%d nolu vezne — %s" % [benim_vezne + 1, bas], opts)


func _islem(t, tur: String) -> void:
	match tur:
		"kira":
			var tut: int = Game.rent_due
			if not Game.pay_rent():
				Game.toast.emit("Veznedar: \"Hesabınızda yeterli bakiye görünmüyor efendim.\" Kira %s ₺, cüzdan %s ₺." % [Game.fmt(tut), Game.fmt(Game.money)])
				return
			Game.advance_minutes(15)
			Game.toast.emit("Kira havalesi yapıldı (%s ₺). Açıklamaya \"Kira — Ahmet\" yazdın, veznedar \"Ev sahibi anlar\" dedi. Kapının kilidi artık sorun değil." % Game.fmt(tut))
		"borc":
			if Game.money < Game.debt:
				Game.toast.emit("Veznedar ekrana baktı, sana baktı: \"Kısmi ödeme yapalım isterseniz efendim.\" (Cüzdan yetmiyor)")
				return
			var b: int = Game.debt
			Game.money -= b
			Game.debt = 0
			Game.stats_changed.emit()
			Game.advance_minutes(15)
			Game.toast.emit("Kart borcu kapandı (%s ₺)! Veznedar: \"Hayırlı olsun.\" Arkadaki müdür camdan alkışladı, ya da sinek kovaladı." % Game.fmt(b))
		"asgari":
			_asgari(t)
			Game.advance_minutes(10)
		"harc":
			if Game.money < 150:
				Game.toast.emit("Cüzdan 150 ₺'yi kaldırmıyor. Simitçiye bir dahaki sefere dedin.")
				return
			Game.apply_fx({"esnaf": 1, "vicdan": 1, "para": -150})
			Game.advance_minutes(10)
			Game.toast.emit("Simitçinin ruhsat harcını yatırdın, dekontu cebine koydun. Yarın kapıda sıcak bir simit seni bekliyor olabilir. (Esnaf +1, Vicdan +1)")
		_:
			Game.advance_minutes(5)
			Game.toast.emit("Veznedar: \"Bozuk yok efendim.\" Kasada bozuk para tepsisi gülümsüyor. Sonunda 2 tane 100'lük verdi; yine bozuk değil.")
	_mesgul.erase(benim_vezne)
	benim = -1
	benim_vezne = -1


func _guv_laf(t) -> void:
	Game.toast.emit(String(GUV_LAF[t._rng.randi() % GUV_LAF.size()]))


func _kapi_denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(10)
	var r: float = t._rng.randf()
	if r < 0.35:
		Game.stat("uyari")
		Game.apply_fx({"amir": 1})
		Game.toast.emit("ATM'nin önüne dörtlüleri yakıp park etmiş bir araç: \"Bir dakikalığına abi.\" Bir dakika 25 dakika sürmüş. Tutanak yazdın. (Amir +1)")
	elif r < 0.7:
		Game.apply_fx({"vicdan": 1})
		Game.toast.emit("Kapıda mendil satan bir teyze vardı; bankaya girenlere değil, çıkanlara satıyormuş, \"Onların parası var\" diye. Aşevine yönlendirdin. (Vicdan +1)")
	else:
		Game.toast.emit("Kapı önü temiz, ATM'nin önünde kuyruk düzenli. Güvenlik: \"Ben her sabah süpürüyorum zabıta bey, kimse bilmiyor.\"")


func _aidat(t) -> void:
	if Game.flags.has("kart_aidati_iade"):
		Game.toast.emit("Temsilci dosyanı açtı: \"Aidat iadeniz zaten değerlendirildi efendim.\" Değerlendirme kısmında sadece gülen bir surat var.")
		return
	Game.flags["kart_aidati_iade"] = true
	Game.advance_minutes(20)
	if t._rng.randf() < 0.55:
		Game.apply_fx({"para": 350})
		Game.toast.emit("Temsilci iç çekti, ekrana bir şeyler yazdı: \"Bu seferlik aidatınızı iade ediyoruz.\" Hesabına 350 ₺ yattı. Bu seferlik, her sefer.")
	else:
		Game.toast.emit("Temsilci: \"Sözleşmenin 14. maddesi, b fıkrası...\" 14. madde 6 sayfa. b fıkrası sen okurken değişti.")


func _faiz(t) -> void:
	Game.advance_minutes(5)
	var l: Array = ["Temsilci: \"Mevduat faizi bugün böyle, yarın bilemiyoruz.\" Ekranı sana çevirdi, sonra geri çevirdi.",
		"Temsilci bir broşür uzattı. Faiz oranı büyük harfle, \"yıllık\" kelimesi çok küçük harfle yazılmış.",
		"Yan masadaki teyze temsilciden önce cevap verdi; rakamlar onun kafasında daha güncel."]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func _yapilandir(_t) -> void:
	Game.advance_minutes(20)
	Game.toast.emit("Temsilci 12 taksitli bir plan çıkardı. Sonra 24'lük. Sonra 36'lık. Toplamı görünce \"Peşin ödemeyi düşünmez misiniz?\" dedi. (Kart borcu %s ₺; vezneden kapatılabilir)" % Game.fmt(Game.debt))


func laf() -> Array:
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	var l: Array = ["%s'ne girdin. Klima, numaratörün ding'i ve on iki kişinin aynı anda iç çekişi seni karşıladı.",
		"%s'ne girdin. Güvenlik çantana baktı, zabıta yeleğine baktı, \"Buyurun\" dedi; hiçbir şey açtırmadı.",
		"%s'ne girdin. Herkes ekrandaki kırmızı numaraya bakıyor; kimse kimseye bakmıyor."]
	var s: String = String(l[randi() % l.size()]) % ad
	if _maas:
		s += " Bugün ayın 17'si: emekli maaş günü. Salon tıklım tıklım."
	elif _ogle:
		s += " Öğle arası: iki vezne kapalı, salon iki kat dolu."
	return s


func cikis() -> String:
	var l: Array = ["Bankadan çıktın. Kapının önündeki sıcaklık, içerideki klimanın kıymetini anlattı.",
		"Çıktın. Arkandan numaratör bir kez daha ding'ledi; artık senin derdin değil.",
		"Bankadan çıktın. Güvenlik \"Yine bekleriz\" dedi; sanki bir lokantadan çıkmışsın gibi."]
	return String(l[randi() % l.size()])


func kapali(t, v: Dictionary) -> bool:
	var h: float = Game.hour()
	var neden: String = "Hafta sonu" if Game.weekday() >= 5 else ("Mesai başlamadı" if h < 9.0 else "Mesai bitti")
	Game.toast.emit("%s kapalı (%s). Kepenk inik; yanındaki Paramatik ışıl ışıl, 7/24 çalışıyor." % [String(v.get("n", "Banka")), neden])
	var bas: String = "%s — Cüzdan: %s ₺   Kart borcu: %s ₺" % [String(v.get("n", "")), Game.fmt(Game.money), Game.fmt(Game.debt)]
	_atm_menu(t, bas)
	return true


func kapali_hud(_v: Dictionary) -> String:
	return " · E: Paramatik (7/24)"


# ---------- sokak: ATM ----------
# a: kapı (m), f: içeri (bina yönü), r: sağ. ATM kapının sağında, cephenin dibinde, yüzü sokağa. Döner: çarpışma kapsülleri (px).
func dis(t, st: SurfaceTool, gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	var mk: Color = marka_rengi(String(v.get("n", "")))
	var c: Vector2 = a + f * 2.6 + r * 2.3
	var y0: float = float(t.zemin_y(c.x, c.y))
	var parcalar: Array = [
		[-0.38, 0.38, -0.28, 0.28, 0.0, 1.7, Color(0.27, 0.29, 0.32), false],
		[-0.42, 0.42, -0.3, 0.3, 1.7, 1.95, mk, false],
		[-0.15, 0.15, -0.36, -0.28, 0.95, 1.02, Color(0.12, 0.12, 0.13), false],
		[-0.62, 0.62, -0.5, 0.36, 2.3, 2.36, mk, false],
		[-0.6, -0.56, -0.48, -0.44, 1.95, 2.3, Color(0.55, 0.57, 0.6), false],
		[0.56, 0.6, -0.48, -0.44, 1.95, 2.3, Color(0.55, 0.57, 0.6), false],
		[-0.2, 0.2, -0.3, -0.28, 1.1, 1.4, Color(0.35, 0.75, 0.95), true],
		[-0.38, 0.38, -0.31, -0.3, 1.74, 1.9, mk.lightened(0.35), true],
		[0.18, 0.28, -0.3, -0.29, 0.85, 0.88, Color(0.3, 0.9, 0.4), true]]
	for p in parcalar:
		var q: Array = p
		var u0: Vector2 = c + r * float(q[0]) + f * float(q[2])
		var u1: Vector2 = c + r * float(q[1]) + f * float(q[3])
		var hedef: SurfaceTool = gl if bool(q[7]) else st
		t._b(hedef, minf(u0.x, u1.x), y0 + float(q[4]), minf(u0.y, u1.y), maxf(u0.x, u1.x), y0 + float(q[5]), maxf(u0.y, u1.y), q[6])
	var lb: Label3D = Label3D.new()
	lb.text = "PARAMATİK"
	lb.font = FONT
	lb.font_size = 30
	lb.pixel_size = 0.004
	lb.outline_size = 0
	lb.modulate = Color(1, 1, 1)
	lb.position = Vector3(c.x - f.x * 0.32, y0 + 1.82, c.y - f.y * 0.32)
	lb.rotation.y = atan2(-f.x, -f.y)
	lb.double_sided = false
	lb.visibility_range_end = 60.0
	t._dis_root.add_child(lb)
	var px: float = 8.0
	return [[(c - r * 0.25) * px, (c + r * 0.25) * px, 0.4 * px]]

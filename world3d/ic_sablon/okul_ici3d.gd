extends RefCounted
# v179 D2: Okul içi (ic_temel3d.gd tür modülü). Tarif: docs/detay-gecesi.md §1 D2.
#  Oda 16 x 12 m (yerel x −8..8, kapı z = 0), yükseklik 3.3 m. Yağlı boya yeşil lambri, mozaik karo döşeme.
#  * Önde boydan boya koridor (z 0..4): pano (gezi fotoğrafları, "Sessiz olalım"), kupa dolabı, yangın tüpü,
#    "Öğretmenler Odası" ve "Müdür Yardımcısı" kapıları, düdüklü nöbetçi öğretmen.
#  * Sol arkada kantin (koridora açık): tezgâh, tost makinesi, ayran dolabı, fiyat listesi, iki masa.
#  * Sağ arkada sınıf (camlı duvar + kapı): 12 çift kişilik sıra, akıllı tahta + yeşil tebeşir tahtası yan yana, öğretmen masası.
#  * Zil saatleri (ZIL): derste öğrenciler sıralarda, öğretmen tahtada; teneffüste koridor ve kantin dolar, öğrenciler
#    koşturur; öğle arası kantin kuyruğu; 15.40'tan sonra okul boşalır. İçerideyken zil çalınca bildirim gelir.
#  * E: kantin (tost/ayran/simit, fiyat denetimi), nöbetçi öğretmen (okul önü seyyar denetimi, servis işgali),
#    sınıfta öğretmen (derste: zabıtalığı anlat — günde bir), öğrencilerle sohbet.
#  * İlkokul/ortaokulda küçük öğrenciler (yaya_afacan), lisede genç öğrenciler (ogrenci); çocuklar yalnız okul hayatı içinde.
# KAPATMA: ic_temel3d.gd TURLER'den "okul" satırını sil (ya da IC_ENABLED = false: tüm yeni türler).

const PS = preload("res://world3d/ic_sablon/personel3d.gd")   # v203 D5 çalışan modelleri
const ZIL: Array = [[8.5, 9.1667], [9.3333, 10.0], [10.1667, 10.8333], [11.0, 11.6667], [11.8333, 12.5],
	[13.3333, 14.0], [14.1667, 14.8333], [15.0, 15.6667]]     # ders saatleri (saat, ondalık)
const OGLE: Array = [12.5, 13.3333]
const KANTIN_P: Vector2 = Vector2(-5.0, 8.4)
const NOBET_P: Vector2 = Vector2(-1.8, 2.2)
const OGRETMEN_P: Vector2 = Vector2(3.2, 11.3)
const SINIF_KAPI: Vector2 = Vector2(1.5, 3.4)
const SIRA_X: Array = [1.2, 3.6, 6.0]
const SIRA_Z: Array = [6.2, 7.5, 8.8, 10.1]
const EN_COK: int = 22
const LAF_DERS: Array = ["Öğretmenim, tahtadaki yazı okunmuyor! — Gözlüğünü tak Emre. — Takılı öğretmenim.",
	"Öğretmenim tuvalete gidebilir miyim? — Az önce teneffüstün! — Teneffüste aklıma gelmedi.",
	"Akıllı tahta yine donmuş. Tebeşir tahtası hiç donmadı, 40 yıldır.",
	"Sınav kâğıtları perşembe. — Hangi perşembe öğretmenim? — Her perşembe.",
	"Sessiz olalım! ... Arka sıra, sana da dedim.", "Defterlerinizi açın. Kitabını unutan arkadaşının kitabına baksın, kitabı olanı ben bilirim."]
const LAF_TENEFFUS: Array = ["Topu kim attı duvarın öbür yanına? Herkes aynı anda tavana baktı.",
	"Kantinde tost bitti, ayran var! Ayran tost değil ama ayran.", "Ebelemece! Sen ebesin! Hayır, sen!",
	"Öğretmenim o beni itti! — Ben itmedim, rüzgâr itti.", "Abi zabıta mısın? Okulumuza ceza mı yazacaksın? Kantine yaz!",
	"Nöbetçi öğretmen düdüğü öttürdü; koridor iki saniye dondu, sonra kaldığı yerden devam etti.",
	"Sıra bende! Hayır, ben sıradaydım, sadece yerimi çantam tutuyordu."]
const SOHBET_KUCUK: Array = ["\"Abi sen polis misin? — Zabıtayım. — O ne? — Şehri düzene sokan. — Benim odamı da sokar mısın?\"",
	"\"Biz büyüyünce zabıta olacağız! Ama önce astronot. Sonra zabıta.\"",
	"\"Abi bugün matematik var, ama ben teneffüse hazırlandım.\"",
	"\"Kantinin tostu en güzel tost. Evdeki tost da güzel ama kantindeki tost kantinde.\""]
const SOHBET_LISE: Array = ["\"Abi okul çıkışında çiğköfteci yine kapıda, şikâyet etmeyin ne olur, tek mutluluğumuz.\"",
	"\"Sınav haftası abi. Konuşursam unuturum.\"", "\"Servisi kaçırırsam annem beni kaçırır.\"",
	"\"Öğretmen 'bu konu sınavda çıkmaz' dedi, çıktı. Artık kimseye güvenmiyoruz.\""]


var lise: bool = false
var durum: String = ""                         # "erken", "ders", "teneffus", "ogle", "cikis"
var _ogrenci: Array = []                       # {"e": npc kaydı, "k": sınıf sırası, "hedef": Vector2, "yol": Array, "bekle": float}
var _sira_yer: Array = []                      # sınıftaki oturma kalça noktaları (Vector3)
var _ogretmen: Dictionary = {}
var _kantinci: Dictionary = {}
var _kontrol_t: float = 0.0


static func durum_of(h: float) -> String:
	if h < ZIL[0][0]:
		return "erken"
	for z in ZIL:
		if h >= float(z[0]) and h < float(z[1]):
			return "ders"
	if h >= OGLE[0] and h < OGLE[1]:
		return "ogle"
	if h >= float(ZIL[ZIL.size() - 1][1]):
		return "cikis"
	return "teneffus"


# Kapalı saatte yine de açık mı (eczane: nöbetçi). Bu türde hep false.
static func acik_ozel(_v: Dictionary) -> bool:
	return false


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var ad: String = String(t._v.get("n", "OKUL"))
	lise = ad.contains("Lise")
	var yesil: Color = Color(0.45, 0.62, 0.5)
	t._oda(st, gl, wn, -8.0, 8.0, 12.0, 3.3, Color(0.78, 0.74, 0.68), Color(0.7, 0.66, 0.6), Color(0.94, 0.93, 0.86), yesil, 1.3, Color(0.96, 0.96, 0.94), 0.5)
	var cam: SurfaceTool = SurfaceTool.new()
	cam.begin(Mesh.PRIMITIVE_TRIANGLES)
	var duvar: Color = Color(0.94, 0.93, 0.86)
	# sınıf duvarı (z = 4, x −1..8) — kapı x 1.0..2.0, üst yarı camlı
	for seg in [[-1.0, 1.0], [2.0, 8.0]]:
		var x0: float = float(seg[0])
		var x1: float = float(seg[1])
		t._b(st, x0, 0.0, 3.9, x1, 1.0, 4.1, yesil)
		t._b(st, x0, 2.2, 3.9, x1, 3.3, 4.1, duvar)
		t._b(cam, x0, 1.0, 3.98, x1, 2.2, 4.02, Color.WHITE)
		t._blk(x0, 3.9, x1, 4.1)
	for px in [-1.0, 2.0, 4.0, 6.0, 8.0]:
		t._b(st, float(px) - 0.05, 1.0, 3.88, float(px) + 0.05, 2.2, 4.12, Color(0.6, 0.45, 0.3))
	t._b(st, 1.0, 2.2, 3.9, 2.0, 3.3, 4.1, duvar)
	t._b(st, 0.95, 0.0, 3.86, 1.0, 2.2, 4.14, Color(0.6, 0.45, 0.3))
	t._b(st, 2.0, 0.0, 3.86, 2.05, 2.2, 4.14, Color(0.6, 0.45, 0.3))
	t._b(st, 1.0, 0.0, 4.1, 1.08, 2.15, 4.95, Color(0.62, 0.42, 0.25))      # açık kapı kanadı
	t._yazi("6-B", Vector3(1.5, 2.45, 3.88), PI, 40, Color(0.2, 0.2, 0.25))
	# sınıf/kantin ara duvarı (x = −1, z 4..12)
	t._b(st, -1.1, 0.0, 4.0, -0.9, 3.3, 12.0, duvar)
	t._b(st, -1.13, 0.0, 4.0, -0.87, 1.3, 12.0, yesil)
	t._blk(-1.1, 4.0, -0.9, 12.0)
	_koridor(t, st, gl)
	_kantin(t, st, gl)
	_sinif(t, st, gl)
	for lx in [-4.5, 0.5, 4.8]:
		t._lamba(st, gl, float(lx), 2.0, true, Color(0.95, 0.97, 1.0))
	t._lamba(st, gl, -4.5, 8.0, true, Color(1.0, 0.96, 0.88))
	t._lamba(st, gl, 3.6, 7.0, true, Color(0.95, 0.97, 1.0))
	t._lamba(st, gl, 3.6, 10.0, true, Color(0.95, 0.97, 1.0))
	var cm: StandardMaterial3D = StandardMaterial3D.new()
	cm.albedo_color = Color(0.78, 0.88, 0.9, 0.25)
	cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = cam.commit()
	mi.material_override = cm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._root.add_child(mi)


func _koridor(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	# pano (sınıf duvarının koridor yüzü)
	t._b(st, 4.3, 1.2, 3.86, 7.6, 2.1, 3.9, Color(0.62, 0.45, 0.28))
	t._b(st, 4.4, 1.28, 3.85, 7.5, 2.02, 3.86, Color(0.85, 0.72, 0.55))
	var renk: Array = [Color(0.9, 0.4, 0.3), Color(0.35, 0.6, 0.9), Color(0.95, 0.85, 0.3), Color(0.5, 0.8, 0.45), Color(0.95, 0.95, 0.95), Color(0.8, 0.5, 0.8)]
	for k in range(8):
		var x: float = 4.55 + float(k % 4) * 0.75
		var y: float = 1.4 + floorf(float(k) / 4.0) * 0.33
		t._b(st, x, y, 3.84, x + 0.5, y + 0.26, 3.85, renk[k % renk.size()])
	t._yazi("GEZİ FOTOĞRAFLARIMIZ", Vector3(5.95, 2.17, 3.84), PI, 24, Color(0.2, 0.2, 0.25))
	t._yazi("SESSİZ OLALIM", Vector3(3.0, 2.45, 3.88), PI, 26, Color(0.7, 0.15, 0.1))
	# kupa dolabı (koridor sol duvarı önü)
	t._b(st, -7.95, 0.0, 1.2, -7.5, 1.9, 2.8, Color(0.55, 0.38, 0.22))
	for k2 in range(3):
		t._b(st, -7.5, 0.5 + float(k2) * 0.45, 1.25, -7.48, 0.52 + float(k2) * 0.45, 2.75, Color(0.5, 0.35, 0.2))
		for k3 in range(3):
			var z: float = 1.45 + float(k3) * 0.5
			t._b(st, -7.85, 0.52 + float(k2) * 0.45, z - 0.06, -7.7, 0.75 + float(k2) * 0.45, z + 0.06, Color(0.85, 0.7, 0.2))
	t._blk(-8.0, 1.2, -7.45, 2.8)
	t._yazi("KUPALARIMIZ\n(Okullar arası\nmasa tenisi 3.lük)", Vector3(-7.46, 2.15, 2.0), PI * 0.5, 18, Color(0.2, 0.2, 0.25))
	# kapılar: öğretmenler odası (sol duvar), müdür yardımcısı (sağ duvar)
	t._b(st, -7.99, 0.0, 3.0, -7.95, 2.1, 3.8, Color(0.55, 0.38, 0.22))
	t._yazi("ÖĞRETMENLER\nODASI", Vector3(-7.94, 2.3, 3.4), PI * 0.5, 20, Color(0.2, 0.2, 0.25))
	t._b(st, 7.95, 0.0, 1.6, 7.99, 2.1, 2.4, Color(0.55, 0.38, 0.22))
	t._yazi("MÜDÜR\nYARDIMCISI", Vector3(7.94, 2.3, 2.0), -PI * 0.5, 20, Color(0.2, 0.2, 0.25))
	# yangın tüpü + zil butonu
	t._b(st, 7.85, 0.6, 3.1, 7.98, 1.15, 3.25, Color(0.85, 0.1, 0.1))
	t._b(gl, -0.95, 2.4, 3.8, -0.88, 2.55, 3.9, Color(0.9, 0.2, 0.2))
	t._blk(NOBET_P.x - 0.25, NOBET_P.y - 0.25, NOBET_P.x + 0.25, NOBET_P.y + 0.25)


func _kantin(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	var ah: Color = Color(0.62, 0.44, 0.27)
	t._b(st, -7.6, 0.0, 9.0, -2.4, 1.0, 9.6, ah)
	t._b(st, -7.65, 1.0, 8.95, -2.35, 1.05, 9.65, Color(0.85, 0.85, 0.82))
	t._blk(-8.0, 9.0, -1.0, 12.0)
	t._b(st, -7.2, 1.05, 9.15, -6.6, 1.25, 9.5, Color(0.2, 0.2, 0.22))           # tost makinesi
	t._b(gl, -7.15, 1.12, 9.14, -6.65, 1.15, 9.15, Color(0.95, 0.35, 0.1))
	t._b(st, -6.3, 1.05, 9.2, -5.7, 1.4, 9.5, Color(0.9, 0.8, 0.55))             # simit tepsisi + cam fanus
	t._b(st, -3.6, 0.0, 11.3, -2.4, 2.0, 11.95, Color(0.85, 0.85, 0.88))         # ayran dolabı
	t._b(gl, -3.5, 0.2, 11.29, -2.5, 1.9, 11.3, Color(0.85, 0.93, 1.0))
	for k in range(4):
		for k2 in range(5):
			t._b(st, -3.45 + float(k2) * 0.2, 0.35 + float(k) * 0.42, 11.27, -3.33 + float(k2) * 0.2, 0.55 + float(k) * 0.42, 11.28, Color(0.97, 0.97, 0.97))
	t._b(st, -7.5, 1.6, 11.95, -4.4, 2.6, 11.99, Color(0.15, 0.15, 0.15))
	t._yazi("TOST (kaşarlı) 60 ₺\nAYRAN 20 ₺\nSİMİT 25 ₺\nSU 10 ₺", Vector3(-5.95, 2.1, 11.94), PI, 30, Color(1.0, 1.0, 0.9))
	t._yazi("KANTİN", Vector3(-5.0, 2.85, 11.94), PI, 44, Color(0.7, 0.2, 0.1))
	for mx in [-6.4, -3.4]:
		var x: float = float(mx)
		t._b(st, x - 0.5, 0.71, 5.6, x + 0.5, 0.75, 6.4, Color(0.9, 0.9, 0.86))
		t._b(st, x - 0.04, 0.0, 5.96, x + 0.04, 0.71, 6.04, Color(0.4, 0.4, 0.42))
		t._blk(x - 0.5, 5.6, x + 0.5, 6.4)
		for sz in [5.2, 6.8]:
			t._b(st, x - 0.16, 0.42, float(sz) - 0.16, x + 0.16, 0.46, float(sz) + 0.16, Color(0.85, 0.3, 0.2))
			t._b(st, x - 0.03, 0.0, float(sz) - 0.03, x + 0.03, 0.42, float(sz) + 0.03, Color(0.4, 0.4, 0.42))


func _sinif(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	# akıllı tahta + tebeşir tahtası (arka duvar)
	t._b(st, 0.8, 1.0, 11.9, 3.2, 2.4, 11.97, Color(0.1, 0.1, 0.12))
	t._b(gl, 0.9, 1.08, 11.89, 3.1, 2.32, 11.9, Color(0.35, 0.55, 0.8))
	t._b(st, 3.6, 0.95, 11.92, 7.4, 2.4, 11.98, Color(0.55, 0.38, 0.22))
	t._b(st, 3.7, 1.05, 11.91, 7.3, 2.3, 11.92, Color(0.15, 0.32, 0.22))
	t._yazi("Bugünün konusu:\nKesirler (½ + ¼ = ?)", Vector3(5.5, 1.85, 11.9), PI, 26, Color(0.92, 0.92, 0.88))
	t._b(st, 3.7, 0.95, 11.8, 7.3, 0.98, 11.92, Color(0.55, 0.38, 0.22))          # tebeşirlik
	# öğretmen masası
	t._b(st, 5.3, 0.73, 10.9, 6.7, 0.77, 11.5, Color(0.5, 0.33, 0.2))
	t._b(st, 5.35, 0.0, 10.95, 6.65, 0.73, 11.0, Color(0.45, 0.3, 0.18))
	t._blk(5.3, 10.9, 6.7, 11.5)
	# dolap + pencere kenarı saksılar (sağ duvar)
	t._b(st, 7.5, 0.0, 4.4, 7.95, 1.8, 6.0, Color(0.7, 0.55, 0.35))
	t._blk(7.45, 4.4, 8.0, 6.0)
	for pz in [7.0, 8.4, 9.8]:
		t._b(st, 7.6, 0.9, float(pz) - 0.12, 7.9, 1.1, float(pz) + 0.12, Color(0.7, 0.35, 0.2))
		t._b(st, 7.55, 1.1, float(pz) - 0.18, 7.95, 1.4, float(pz) + 0.18, Color(0.25, 0.55, 0.25))
	t._b(st, 7.5, 0.0, 6.6, 8.0, 0.9, 10.6, Color(0.85, 0.85, 0.82))                # kalorifer önü raf
	t._blk(7.45, 6.6, 8.0, 10.6)
	# sıralar (çift kişilik) + sandalyeler; öğrenciler +z'ye (tahtaya) bakar
	for zr in SIRA_Z:
		for xr in SIRA_X:
			var x: float = float(xr)
			var z: float = float(zr)
			t._b(st, x - 0.6, 0.7, z - 0.2, x + 0.6, 0.74, z + 0.2, Color(0.75, 0.6, 0.4))
			t._b(st, x - 0.58, 0.0, z - 0.18, x - 0.54, 0.7, z + 0.18, Color(0.3, 0.3, 0.32))
			t._b(st, x + 0.54, 0.0, z - 0.18, x + 0.58, 0.7, z + 0.18, Color(0.3, 0.3, 0.32))
			t._b(st, x - 0.58, 0.45, z + 0.14, x + 0.58, 0.7, z + 0.18, Color(0.45, 0.62, 0.5))
			t._blk(x - 0.6, z - 0.2, x + 0.6, z + 0.2)
			for sx in [-0.3, 0.3]:
				t._sandalye(st, x + float(sx), z - 0.45, PI, false, Color(0.3, 0.45, 0.65))
				t._blk(x + float(sx) - 0.2, z - 0.65, x + float(sx) + 0.2, z - 0.25)
				_sira_yer.append(Vector3(x + float(sx), 0.53, z - 0.47))
				if t._rng.randf() < 0.5:
					t._b(st, x + float(sx) - 0.12, 0.74, z - 0.12, x + float(sx) + 0.12, 0.76, z + 0.05, Color(0.95, 0.95, 0.92))   # defter


# ---------- insanlar ----------
func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	t._isci(PS.ad("nobetci_ogretmen", "yaya_teyze_2" if rng.randf() < 0.5 else "yaya_amca_3"), NOBET_P.x, NOBET_P.y, 0.0, "dur")   # nöbetçi öğretmen
	t._isci(PS.ad("kantinci", "yaya_esnaf_2"), -5.0, 10.3, 0.0, "kasa")                                                  # kantinci
	_kantinci = t._npc[t._npc.size() - 1] if t._npc.size() > 0 else {}
	var ok: bool = rng.randf() < 0.5
	var od: Dictionary = t._model(PS.ad("ogretmen_kadin" if ok else "ogretmen", "yaya_teyze_1" if ok else "yaya_esnaf_1"))
	if not od.is_empty():
		var n: Node3D = od["n"]
		n.transform = Transform3D(Basis(Vector3.UP, 0.0), Vector3(OGRETMEN_P.x, 0.0, OGRETMEN_P.y))
		_ogretmen = {"d": od, "kip": "konus", "sd": 2.2, "n": n, "p": OGRETMEN_P, "ayakta": true}
		t._npc.append(_ogretmen)
	var havuz: Array = ["ogrenci"] if lise else ["yaya_afacan_1", "yaya_afacan_2", "yaya_afacan_3"]
	var sec: Array = []
	for i in range(_sira_yer.size()):
		sec.append(i)
	for i in range(sec.size() - 1, 0, -1):
		var j: int = rng.randi() % (i + 1)
		var tmp = sec[i]
		sec[i] = sec[j]
		sec[j] = tmp
	var adet: int = 16
	for i in range(adet):
		if t._npc.size() >= EN_COK:
			break
		var d: Dictionary = t._model(String(havuz[i % havuz.size()]))
		if d.is_empty():
			break
		var e: Dictionary = {"d": d, "kip": "koltuk", "sd": float(i) * 1.91, "n": d["n"], "p": Vector2.ZERO}
		t._npc.append(e)
		_ogrenci.append({"e": e, "k": int(sec[i]), "yol": [], "bekle": 0.0})
	durum = ""
	_guncelle(t, false)


func _guncelle(t, bildir: bool) -> void:
	var yeni: String = durum_of(Game.hour())
	if Game.weekday() >= 5:
		yeni = "cikis"
	if yeni == durum:
		return
	var eski: String = durum
	durum = yeni
	var rng: RandomNumberGenerator = t._rng
	if not _ogretmen.is_empty():
		(_ogretmen["n"] as Node3D).visible = durum == "ders"
	var bos: int = 0
	for i in range(_ogrenci.size()):
		var o: Dictionary = _ogrenci[i]
		var e: Dictionary = o["e"]
		var n: Node3D = e["n"]
		o["yol"] = []
		o["bekle"] = rng.randf_range(0.0, 3.0)
		match durum:
			"ders":
				n.visible = true
				var hp: Vector3 = _sira_yer[int(o["k"])]
				var b: Basis = Basis(Vector3.UP, PI)
				n.transform = Transform3D(b, hp - b * Vector3((e["d"] as Dictionary)["hips0"]))
				(e["d"] as Dictionary)["el"] = ["", "", "cam", "uyu", ""][i % 5]
				e["kip"] = "koltuk"
				e["p"] = Vector2(hp.x, hp.z)
				e.erase("ayakta")
			"cikis":
				n.visible = false
				bos += 1
			_:
				var gor: bool = durum != "erken" or i < 6
				n.visible = gor
				var p: Vector2 = _rastgele(rng, durum == "ogle" and i % 2 == 0)
				n.transform = Transform3D(Basis(Vector3.UP, rng.randf_range(-PI, PI)), Vector3(p.x, 0.0, p.y))
				e["p"] = p
				e["kip"] = "konus"
				e["ayakta"] = true
				(e["d"] as Dictionary)["el"] = ""
	if not bildir or eski == "":
		return
	match durum:
		"ders":
			Game.toast.emit("Zil çaldı: ders başladı! Koridor on saniyede boşaldı; son giren öğrenci kapıyı \"ben değilim\" diye kapattı.")
		"teneffus":
			Game.toast.emit("Zil çaldı: teneffüs! Sınıf kapısından bir dalga halinde öğrenci çıktı. Nöbetçi öğretmen düdüğü hazırladı.")
		"ogle":
			Game.toast.emit("Öğle arası zili! Kantinin önünde kuyruk değil, kalabalık oluştu. Kantinci tost makinesine \"dayan\" dedi.")
		"cikis":
			Game.toast.emit("Son zil! Okul üç dakikada boşaldı. Dışarıda servisler kornaya, çiğköfteci tezgâha başladı.")


# Teneffüs noktası: koridor şeridi ya da kantin önü (kantin = true → tezgâh kuyruğu / masalar çevresi).
func _rastgele(rng: RandomNumberGenerator, kantin: bool) -> Vector2:
	if kantin or rng.randf() < 0.3:
		if rng.randf() < 0.55:
			return Vector2(rng.randf_range(-7.0, -2.8), rng.randf_range(8.2, 8.6))
		return Vector2(rng.randf_range(-7.4, -1.6), rng.randf_range(4.4, 5.0))
	return Vector2(rng.randf_range(-7.0, 7.4), rng.randf_range(0.9, 3.4))


func adim(t, delta: float, _lp: Vector2) -> void:
	_kontrol_t -= delta
	if _kontrol_t <= 0.0:
		_kontrol_t = 1.0
		_guncelle(t, true)
	if durum != "teneffus" and durum != "ogle" and durum != "erken":
		return
	var rng: RandomNumberGenerator = t._rng
	for o in _ogrenci:
		var e: Dictionary = o["e"]
		var n: Node3D = e["n"]
		if not n.visible:
			continue
		var yol: Array = o["yol"]
		if yol.is_empty():
			o["bekle"] = float(o["bekle"]) - delta
			if float(o["bekle"]) > 0.0:
				continue
			if rng.randf() < 0.45:
				o["bekle"] = rng.randf_range(2.0, 6.0)          # yerinde konuşmaya devam
				continue
			var p0: Vector2 = e["p"]
			var h: Vector2 = _rastgele(rng, durum == "ogle" and rng.randf() < 0.5)
			if (p0.y > 4.0) != (h.y > 4.0):
				var kx: float = clampf(h.x if h.y > 4.0 else p0.x, -7.2, -1.6)
				yol.append(Vector2(kx, 3.2))
			yol.append(h)
			e["kip"] = "yuru"
			continue
		var p: Vector2 = e["p"]
		var hedef: Vector2 = yol[0]
		var dv: Vector2 = hedef - p
		var hiz: float = (2.2 if (durum == "teneffus" and int(e["sd"] * 10.0) % 3 == 0) else 1.1) * delta   # bazıları koşar
		if dv.length() <= hiz:
			p = hedef
			yol.pop_front()
			if yol.is_empty():
				e["kip"] = "konus"
				o["bekle"] = rng.randf_range(2.0, 7.0)
		else:
			p += dv.normalized() * hiz
		e["p"] = p
		if dv.length() > 0.01:
			n.transform = Transform3D(Basis(Vector3.UP, atan2(-dv.x, -dv.y)), Vector3(p.x, 0.0, p.y))


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(KANTIN_P) < 1.3:
		return {"prompt": "Kantin", "prompt_sub": "E: tost · ayran · simit · fiyat denetimi", "prompt_key": "E"}
	if lp.distance_to(NOBET_P) < 1.3:
		return {"prompt": "Nöbetçi öğretmen", "prompt_sub": "E: laf at · okul önü seyyar denetimi", "prompt_key": "E"}
	if durum == "ders" and lp.distance_to(OGRETMEN_P) < 1.6:
		return {"prompt": "Sınıf öğretmeni", "prompt_sub": "E: derse konuk ol — zabıtalığı anlat", "prompt_key": "E"}
	if durum == "ders" and lp.distance_to(SINIF_KAPI) < 0.9:
		return {"prompt": "6-B sınıfı (ders var)", "prompt_sub": "Kapı aralık; sessizce girebilirsin", "prompt_key": ""}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var m = t._wd.main
	var ad: String = String(t._v.get("n", ""))
	if lp.distance_to(KANTIN_P) < 1.3:
		var opts: Array = [{"t": "Kaşarlı tost — 60 ₺ (enerji +15)", "cb": _tost.bind(t)},
			{"t": "Ayran — 20 ₺ (enerji +5)", "cb": m._buy.bind("Kantinci ayranı uzattı: \"Pipet yok, kafana dik.\" Diktin. Bıyık oldu", 20, 5, 2)},
			{"t": "Simit — 25 ₺ (enerji +8)", "cb": m._buy.bind("Simit sabahtan kalma ama kantin simidi böyledir; sertliği karakterinden", 25, 8, 3)}]
		var dk: String = "okul_kantin_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			opts.append({"t": "Kantin fiyat ve hijyen denetimi (zabıta)", "cb": _kantin_denetim.bind(t, dk)})
		m.menu.open("%s kantini — Enerji: %d/100   Cüzdan: %s ₺" % [ad, Game.energy, Game.fmt(Game.money)], opts)
		return true
	if lp.distance_to(NOBET_P) < 1.3:
		var o2: Array = [{"t": "Laf at", "cb": _nobet_laf.bind(t)}]
		var dk2: String = "okul_onu_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk2):
			o2.append({"t": "Okul önü seyyar ve servis denetimi (zabıta)", "cb": _okul_onu.bind(t, dk2)})
		m.menu.open("Nöbetçi öğretmen", o2)
		return true
	if durum == "ders" and lp.distance_to(OGRETMEN_P) < 1.6:
		_ders_konuk(t)
		return true
	return false


func _tost(t) -> void:
	if t._rng.randf() < 0.3:
		Game.toast.emit("Kantinci: \"Tost bitti, ayran var.\" Tost makinesi açık, kaşar paketi açık, ama tost bitti. Felsefe.")
		return
	t._wd.main._buy("Kaşarlı tost geldi, kenarları çıtır, ortası lav. Bir öğrenci \"Abi yarısını verir misin\" diye baktı", 60, 15, 8)


func _kantin_denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(15)
	if t._rng.randf() < 0.6:
		Game.toast.emit("Fiyat listesi asılı, tost makinesi temiz, ayranların tarihi ileri. Kantinci: \"Burası okul abi, müfettiş her hafta geliyor; sen müfettişten kolaysın.\"")
	else:
		Game.stat("uyari")
		Game.toast.emit("Listede tost 60, kasada 70. Kantinci: \"Kaşar zamlandı, liste zamlanmadı.\" Listeyi güncelletip sözlü uyarı verdin. Öğrenciler alkışladı.")


func _nobet_laf(t) -> void:
	var l: Array = ["Nöbetçi öğretmen: \"Koşmayın! ...Yürüyerek koşun!\"",
		"Nöbetçi öğretmen: \"Zabıta bey, okul çıkışı çiğköfteciyle simitçi kapının önünde yarışıyor. Kim kazanıyor biliyor musunuz? Diş hekimleri.\"",
		"Nöbetçi öğretmen düdüğünü gösterdi: \"Yirmi yıldır aynı düdük. Çocuklar değişiyor, düdük değişmiyor.\"",
		"Nöbetçi öğretmen: \"Servis şoförleri kaldırıma park ediyor, veliler servislerin arkasına park ediyor, ben de aralarından çocuk çıkarıyorum.\""]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func _okul_onu(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(20)
	var h: float = Game.hour()
	if h < 14.5 or h > 17.0:
		Game.apply_fx({"amir": 1})
		Game.toast.emit("Okul önü şimdi sakin. Kaldırıma yaslanmış bir \"Çiğköfte — Okul Çıkışı\" tezgâhı buldun, sahibi yok. Tezgâha 100 metre kuralını yazan bir not bıraktın. (Amir +1)")
		return
	var r: float = t._rng.randf()
	if r < 0.5:
		Game.stat("uyari")
		Game.apply_fx({"amir": 1, "esnaf": -1})
		Game.toast.emit("Okul kapısının dibinde çiğköfteci, oyuncakçı ve pamuk şekerci sıra olmuş. \"Okul önü 100 metre\" kuralını hatırlattın; üçü de 100 metreyi farklı ölçtü. Tezgâhları köşeye çektirdin. (Amir +1, Esnaf −1)")
	else:
		Game.apply_fx({"vicdan": 1})
		Game.toast.emit("İki servis kaldırımı kapatmış, çocuklar yola iniyordu. Şoförlere yer gösterdin, hostes abla çocukları tek tek saydı: \"On dört... on beş... Mert nerede? Ha, buradaymış.\" (Vicdan +1)")


func _ders_konuk(t) -> void:
	var dk: String = "okul_ders_%d_%d" % [int(t._v.get("id", 0)), Game.day]
	if Game.flags.has(dk):
		Game.toast.emit("Öğretmen: \"Bugün zaten anlattınız, çocuklar hâlâ şapkanızı konuşuyor. Yarın yine bekleriz!\"")
		return
	Game.flags[dk] = true
	Game.advance_minutes(30)
	Game.apply_fx({"vicdan": 1, "amir": 1})
	var l: Array = ["Tahtanın önünde zabıtalığı anlattın. İlk soru: \"Maaşınız ne kadar?\" İkinci soru: \"Hiç hırsız yakaladınız mı?\" Üçüncü soru: \"Şapkayı deneyebilir miyim?\" Ders bitti, şapka hâlâ arka sırada. (Vicdan +1, Amir +1)",
		"Derse konuk oldun. \"Zabıta ne yapar?\" diye sordun. Ön sıradan biri: \"Simitçiyi kovalar!\" Ona simitçiyle aslında çay içtiğini anlattın. Bütün sınıf hayal kırıklığına uğradı. (Vicdan +1, Amir +1)",
		"Çocuklara kaldırımın kime ait olduğunu sordun. Cevaplar: \"Arabalara\", \"Kedilere\", \"Esnafa\". Sonunda biri \"Bize!\" dedi; alkış aldı. (Vicdan +1, Amir +1)"]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func laf() -> Array:
	return LAF_DERS if durum == "ders" else LAF_TENEFFUS


func sohbet() -> Array:
	return SOHBET_LISE if lise else SOHBET_KUCUK


func giris(ad: String) -> String:
	match durum_of(Game.hour()):
		"ders":
			return "%s'na girdin. Koridor sessiz; bir sınıftan öğretmenin sesi, bir başkasından tebeşir gıcırtısı geliyor." % ad
		"teneffus", "ogle":
			return "%s'na girdin. Teneffüs! Koridor bir futbol sahası, bir pazar yeri ve bir konser salonu aynı anda." % ad
		"cikis":
			return "%s'na girdin. Okul boşalmış; hizmetli koridoru siliyor, \"Islak zemin\" levhası yalnız başına nöbette." % ad
	return "%s'na girdin. Sabah: kantinde ilk tostlar, koridorda yetişmeye çalışan uykulu öğrenciler." % ad


func cikis() -> String:
	var l: Array = ["Okuldan çıktın. Arkandan bir öğrenci \"Zabıta abi, yine gel!\" diye bağırdı; öğretmen \"Koşma!\" diye.",
		"Okuldan çıktın. Kapıda bir veli \"Zabıta mı geldi, ne oldu?\" diye sordu. Hiçbir şey olmadı; ama artık herkes konuşacak."]
	return String(l[randi() % l.size()])


func kapali(_t, v: Dictionary) -> bool:
	var s: String = "Hafta sonu okul kapalı; bahçede iki çocuk kapalı kapının önünde top oynuyor." if Game.weekday() >= 5 \
		else "Okul kapalı; bahçe kapısı kilitli, hizmetli içeride son ışıkları kapatıyor."
	Game.toast.emit("%s — %s" % [String(v.get("n", "Okul")), s])
	return true


func kapali_hud(_v: Dictionary) -> String:
	return ""


# ---------- sokak: okul tabelası ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	var c: Vector2 = a + f * 2.55 - r * 2.4
	var y0: float = float(t.zemin_y(c.x, c.y))
	var parca: Array = [[-0.95, -0.89, -0.03, 0.03, 0.0, 2.4, Color(0.55, 0.57, 0.6), false],
		[0.89, 0.95, -0.03, 0.03, 0.0, 2.4, Color(0.55, 0.57, 0.6), false],
		[-1.0, 1.0, -0.05, 0.05, 1.6, 2.5, Color(0.1, 0.25, 0.55), false],
		[-0.95, 0.95, -0.06, -0.05, 1.65, 2.45, Color(0.95, 0.95, 0.95), false]]
	for p in parca:
		var q: Array = p
		var u0: Vector2 = c + r * float(q[0]) + f * float(q[2])
		var u1: Vector2 = c + r * float(q[1]) + f * float(q[3])
		t._b(st, minf(u0.x, u1.x), y0 + float(q[4]), minf(u0.y, u1.y), maxf(u0.x, u1.x), y0 + float(q[5]), maxf(u0.y, u1.y), q[6])
	var ad: String = String(v.get("n", "")).replace(" (kurgusal)", "")
	var lb: Label3D = Label3D.new()
	lb.text = "T.C.\n" + ad.to_upper()
	lb.font = preload("res://fonts/Inter-Bold.otf")
	lb.font_size = 26
	lb.pixel_size = 0.004
	lb.outline_size = 0
	lb.modulate = Color(0.1, 0.2, 0.5)
	lb.width = 420.0
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD
	lb.position = Vector3(c.x - f.x * 0.07, y0 + 2.05, c.y - f.y * 0.07)
	lb.rotation.y = atan2(-f.x, -f.y)
	lb.double_sided = false
	lb.visibility_range_end = 60.0
	t._dis_root.add_child(lb)
	return [[(c - r * 0.92) * 8.0, (c - r * 0.92) * 8.0, 0.12 * 8.0], [(c + r * 0.92) * 8.0, (c + r * 0.92) * 8.0, 0.12 * 8.0]]

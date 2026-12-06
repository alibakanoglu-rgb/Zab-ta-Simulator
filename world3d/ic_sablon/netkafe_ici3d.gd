extends RefCounted
# v230 D17: İnternet kafe + PS salonu ve mahalle kütüphanesi (ic_temel3d.gd tür modülü, iki tür tek dosyada).
#  Tarif: docs/detay-gecesi.md §1 (D17 "sessizlik, öğrenciler, PS salonu bağırışı").
#  * İNTERNET KAFE (netkafe): 10 x 8 m loş salon; sol duvarda altı bilgisayar (mavi ekran ışığı, oyuncu koltuğu),
#    sağda iki PS köşesi (büyük ekran + kanepe), tavanda mor LED şerit, önde kasa + kola dolabı + fiyat levhası.
#    E: bilgisayar (1 saat), PS maçı (rakip mahalleli genç, sonuç rastgele), tost + kola, zabıta denetimi
#    (okul saatinde 18 yaş altı, ruhsat), sohbet; PS köşesinde E: maça bak (bağırış).
#  * KÜTÜPHANE (kutuphane): 12 x 9 m; sol ve arka duvar boyu renkli kitap sırtlı raflar, ortada yeşil abajurlu okuma
#    masaları (ders çalışan öğrenciler, gazete okuyan amca, uyuklayan biri), gazete standı, ödünç masası, "SESSİZ" levhası.
#    E: kütüphaneciyle kitap ödünç al / üye ol, masada otur oku (dinlenme), yüksek sesle sohbet = "şşşt".
#  * Sokakta: internet kafede kapı üstünde mor neon "NET · PS", kütüphanede taş renkli levha.
# v285 D11+ kütüphane devamı: (MASAL_ON) Cumartesi 10.30-12.00 masal saati — ön sol köşede renkli minder, alçak
#  sandalyede kitap okuyan masalcı, yerde oturup el kaldıran çocuklar, kapıda bekleyen veli; E: dinle (Vicdan +1, günde
#  bir) / kurdun sesini sen yap. Sol duvarda her zaman "MASAL SAATİ · CUMARTESİ 11.00" yazısı. (SINAV_ON) Sınav
#  haftaları (takvim Ocak ve Haziran'ın ilk 15 günü): masalar tamamen dolu, sağ duvardaki tek prizin önünde çoklu
#  priz + kablo yumağı ve sırası için tartışan iki öğrenci; E: sıraya koy (Vicdan +1) / kütüphaneciden uzatma iste
#  (Amir +1) / sen de telefonunu tak. Günde bir.
# KAPATMA: ENABLED = false (ya da ic_temel3d.gd TURLER'den "netkafe" / "kutuphane" satırlarını sil). Yalnız ekler:
#  MASAL_ON = false, SINAV_ON = false.

const ENABLED: bool = true
const EN_COK: int = 11
const MASAL_ON: bool = true                 # v285
const SINAV_ON: bool = true                 # v285
const AR = preload("res://world3d/agac_ruzgar3d.gd")   # v285 takvim ayı
const MASAL_C: Vector2 = Vector2(-3.3, 2.2)   # masalcının sandalyesi
const MASAL_P: Vector2 = Vector2(-3.0, 0.9)   # E noktası (çocukların önü, kapı tarafı)
const PRIZ_P: Vector2 = Vector2(4.6, 6.8)
const MASAL: Array = [
	"Masalcı abla sesini kalınlaştırdı: \"Kim yedi benim yulaf lapamı?\" Ön sıradaki çocuk: \"Ben yemedim!\" Kimse sormamıştı.",
	"\"...ve tilki kargaya dedi ki, ne güzel sesin var!\" Arkadan bir çocuk: \"Karganın sesi güzel değil ki!\" Masal beş dakika bu konuda tartışıldı.",
	"Masalın ortasında bir çocuk elini kaldırdı: \"Kurt neden konuşabiliyor?\" Masalcı: \"Çünkü masal.\" Çocuk tatmin olmadı ama el indi.",
	"Keloğlan padişahın kızıyla evlenirken bir çocuk sordu: \"Düğün salonu neresi?\" Masalcı: \"Gül Düğün Salonu.\" Herkes tanıdı."]
const KURT: String = "\"Kurt nasıl uluyor, bilen var mı?\" dendi; elini kaldırmadan sen uludun. Kütüphanede bir saniye sessizlik oldu, sonra çocuklar kahkahayla yerlerinden fırladı. Okuma masalarından on kişi aynı anda \"şşşt!\" dedi; masalcı abla gözünü kırptı. (Vicdan +1)"
const PRIZ_SIRA: String = "\"Arkadaşlar, yarımşar saat, sırayla.\" İkisi de saatine baktı; biri \"benim yüzde iki\", öteki \"benim yüzde üç\" dedi. Yüzde ikiye öncelik verildi. Yüzde üç kitabına döndü, şarjını değil sınavını düşünerek. (Vicdan +1)"
const PRIZ_UZATMA: String = "Kütüphaneciye fısıldadın; çekmeceden tozlu bir çoklu priz çıktı: \"1998'den beri burada, kimse sormadı.\" Altı prizlik uzatma takıldı; salonda sessiz bir bayram havası. (Amir +1)"
const PRIZ_SEN: String = "Telefonunu da prize takmak istedin; on bir kablonun arasında boş yer yoktu. Biri kendi kablosunu çekip sana yer açtı: \"Abi zabıtaya yer var.\" Telefon yüzde dört şarj oldu, sen beş dakika mahcup oldun."
const LAF_SINAV: Array = ["Sınav haftası: masalarda boş sandalye yok, boş priz hiç yok. Bir öğrenci elinde powerbank'le bekliyor; powerbank de şarjda.",
	"Arka masada biri fısıltıyla formül ezberliyor: \"Sinüs kare artı kosinüs kare...\" Yanındaki uykusunda tamamlıyor: \"...bir.\""]
const KASA_P: Vector2 = Vector2(3.0, 1.2)
const PS_P: Vector2 = Vector2(2.6, 5.2)
const ODUNC_P: Vector2 = Vector2(3.4, 1.4)
const MASA_P: Vector2 = Vector2(0.0, 4.5)
const FIY_PC: int = 40
const FIY_PS: int = 80
const FIY_TOST: int = 90
const MOR: Color = Color(0.55, 0.2, 0.95)
const LAF_N: Array = ["PS köşesinden: \"PENALTI DEĞİL O! KOL BOZUK ABİ, KOL!\"",
	"Bilgisayar başındaki çocuk kulaklığa: \"Sağdan gel, sağdan! ... Benim sağım!\"",
	"Kasadaki abi ekrana bakmadan: \"Dört numaranın süresi bitti, uzatıyor musun?\" Dört numara uzatıyor.",
	"Bir öğrenci e-Devlet'ten transkript çıkarmaya çalışıyor; yazıcı üçüncü kez \"kağıt sıkıştı\" diyor.",
	"Kanepedeki iki genç rövanşı konuşuyor: \"Barcelona'yı sen alırsan ben ne alacağım?\""]
const SOHBET_N: Array = ["\"Eskiden burası tıklım tıklımdı abi, herkes oyun için gelirdi. Şimdi herkesin evinde var; gelenler arkadaş için geliyor.\"",
	"\"PS kolu ayda iki tane değişiyor. Kaybeden kola kızıyor, kol kimseye kızmıyor.\"",
	"\"Okul saatinde çocuk almıyorum zabıta bey, yemin ederim. Bunlar üniversiteli. — Önlüklü üniversiteli mi? — ... Mezuniyet töreninden geldiler.\"",
	"\"Gece yarısı en çok başvuru formu dolduranlar gelir. İş başvurusu, burs, askerlik. Ben de onların yazıcısıyım.\""]
const LAF_K: Array = ["Arka masada biri sayfayı çevirdi; çıt çıkmayan salonda gök gürledi sanki.",
	"Kütüphaneci gözlüğünün üstünden bakıyor; bakışı bir \"şşşt\" kadar etkili.",
	"Gazete okuyan amca bulmacada takıldı: \"Altı harfli, sessizlik... KÜTÜPH... yok.\"",
	"Sınava çalışan kız fosforlu kalemle kitabın tamamını boyadı; boyanmayan tek satır sayfa numarası.",
	"Köşede bir öğrenci kitabın üstünde uyuyakalmış; kitap da yorgun görünüyor."]
const SOHBET_K: Array = ["\"Kütüphaneye en çok sınav haftası gelirler. Kitaba değil, prize. Telefon şarjı da bir tür okuma.\"",
	"\"Bu raftaki ansiklopediyi 1994'ten beri kimse açmadı. Ben açıyorum, yalnız kalmasın diye.\"",
	"\"Zabıta bey, kitap iade gecikmesi için ceza kesebiliyor musunuz? — Hayır. — Yazık, bizim bir okuyucu dokuz yıldır getirmiyor.\""]
const KITAP: Array = ["\"Kaldırımın Felsefesi — Bir Zabıtanın Anıları (1987)\". Kütüphaneci: \"Yazarı sizin müdürlükte çalışmış, bilmem bilir misiniz.\"",
	"\"İstanbul'un Kayıp Sokak Kedileri — Resimli Atlas\". Kapakta Pamuk'a benzeyen bir kedi var.",
	"\"100 Soruda Zabıta Mevzuatı\". Sayfa kenarlarına biri kurşun kalemle \"yok artık\" yazmış.",
	"\"Simitçinin Yolculuğu\" (roman). Arka kapak: \"Bir tepsi, bir şehir, bin martı.\""]


static func acik_ozel(_v: Dictionary) -> bool:
	return false


static func _kutup(v: Dictionary) -> bool:
	return String(v.get("n", "")).contains("Kütüphane")


var _k: bool = false
# v339 D17 kalan "masal sonunda veliler gelip çocukları alsın": 11.40'tan sonra kapıdan veliler birer birer girer,
#  çocuğunun yanına yürür, çocuk kalkar, el ele kapıdan çıkarlar (her ~4 oyun dakikasında bir). Kapıda bekleyen anne
#  da ilk sırada çocuğunu alır. Yeniden girişte saate göre kalan çocuk sayısı kurulur. KAPATMA: VELI_ON = false.
const VELI_ON: bool = true
const VELI_BAS: float = 11.66
const VELI_ARA: float = 0.065              # saat cinsinden (~4 dk)
const VELI_HIZ: float = 1.15
const KAPI: Vector2 = Vector2(0.0, 0.35)
const VELI_TIP: Array = ["yaya_teyze_1", "yaya_amca_1", "yaya_esnaf_1", "yaya_teyze_3", "yaya_amca_2"]
const VELI_LAF: Array = ["Hadi kuzum, baban arabayı dörtlüye aldı, koşalım!", "Teşekkür ettin mi ablaya? Et bakalım.",
	"Ne anlattı bugün? Kurt mu? Yine mi kurt?", "Montunu giy, dışarısı soğuk. Kitabı da bırak, kütüphanenin o.",
	"Abla haftaya da gelir miyiz? — Gelirsiniz canım, Cumartesi 11.00."]
const COCUK_LAF: Array = ["Anne kurt konuşuyordu!", "Baba ben de masalcı olacağım!", "Bir daha ne zaman? Yarın mı?",
	"Kurdun sesini zabıta amca yaptı!"]
var _cocuklar: Array = []                  # masal çocuklarının _npc kayıtları (oturuş sırasıyla)
var _anne: Dictionary = {}                 # kapıda bekleyen veli kaydı
var _veli_yuru: Array = []                 # {"e": kayıt, "yol": Array, "i": int, "bitis": String, "es": kayıt}
var _alinan: int = 0


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_k = _kutup(t._v)
	if _k:
		_kur_kutup(t, st, gl, wn)
	else:
		_kur_net(t, st, gl, wn)


func _kur_net(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	t._oda(st, gl, wn, -5.0, 5.0, 8.0, 3.0, Color(0.2, 0.2, 0.23), Color(0.17, 0.17, 0.2), Color(0.25, 0.24, 0.3), Color(0.12, 0.12, 0.14), 1.0, Color(0.15, 0.15, 0.17), 0.5)
	# tavanda mor LED şerit (üç kenar)
	t._b(gl, -4.98, 2.9, 0.2, -4.94, 2.95, 7.95, MOR)
	t._b(gl, 4.94, 2.9, 0.2, 4.98, 2.95, 7.95, MOR)
	t._b(gl, -4.95, 2.9, 7.94, 4.95, 2.95, 7.98, MOR)
	# sol duvar: altı bilgisayar
	t._b(st, -5.0, 0.0, 1.8, -4.3, 0.75, 7.6, Color(0.1, 0.1, 0.11))
	for i in range(6):
		var z: float = 2.0 + float(i) * 0.93
		t._b(st, -4.95, 0.75, z + 0.1, -4.85, 1.25, z + 0.75, Color(0.05, 0.05, 0.06))
		t._b(gl, -4.86, 0.8, z + 0.14, -4.84, 1.2, z + 0.71, Color(0.25, 0.55, 1.0) if i % 2 == 0 else Color(0.3, 0.9, 0.5))
		t._b(st, -4.65, 0.75, z + 0.2, -4.45, 0.78, z + 0.65, Color(0.15, 0.15, 0.16))         # klavye
		t._b(gl, -4.6, 0.0, z + 0.12, -4.55, 0.05, z + 0.73, Color(0.9, 0.2, 0.3))            # kasa altı RGB
		t._yazi(str(i + 1), Vector3(-4.83, 1.38, z + 0.43), PI * 0.5, 22, Color(0.8, 0.8, 0.9))
	t._blk(-5.0, 1.8, -4.3, 7.6)
	# sağ: iki PS köşesi (dev ekran + kanepe)
	for zp in [3.6, 6.4]:
		var z0: float = float(zp)
		t._b(st, 4.85, 1.0, z0 - 0.9, 4.95, 2.0, z0 + 0.9, Color(0.04, 0.04, 0.05))
		t._b(gl, 4.83, 1.05, z0 - 0.85, 4.85, 1.95, z0 + 0.85, Color(0.2, 0.7, 0.35))          # yeşil saha
		t._b(gl, 4.82, 1.45, z0 - 0.02, 4.83, 1.55, z0 + 0.02, Color(1, 1, 1))
		t._b(st, 2.3, 0.0, z0 - 0.9, 2.9, 0.45, z0 + 0.9, Color(0.45, 0.12, 0.12))           # kanepe
		t._b(st, 2.2, 0.45, z0 - 0.9, 2.4, 0.9, z0 + 0.9, Color(0.4, 0.1, 0.1))
		t._blk(2.2, z0 - 0.9, 2.9, z0 + 0.9)
	# ön: kasa + kola dolabı + fiyat levhası
	t._b(st, 2.0, 0.0, 1.6, 4.4, 1.0, 2.2, Color(0.15, 0.15, 0.18))
	t._b(gl, 2.0, 0.95, 1.58, 4.4, 1.0, 1.6, MOR)
	t._b(st, 2.6, 1.0, 1.8, 3.0, 1.35, 2.1, Color(0.08, 0.08, 0.09))
	t._b(gl, 2.63, 1.05, 1.79, 2.97, 1.32, 1.8, Color(0.3, 0.6, 1.0))
	t._blk(2.0, 1.6, 4.4, 2.2)
	t._b(st, -3.4, 0.0, 0.2, -2.6, 1.9, 0.75, Color(0.75, 0.1, 0.1))
	t._b(gl, -3.38, 0.15, 0.76, -2.62, 1.8, 0.78, Color(0.9, 0.95, 1.0))
	t._blk(-3.4, 0.2, -2.6, 0.75)
	t._levha(st, "PC SAATİ %d ₺ · PS 4 KOL %d ₺\nSİGARA İÇİLMEZ · OKUL SAATİNDE 18 YAŞ ALTI ALINMAZ" % [FIY_PC, FIY_PS], 0.0, 2.3, 5.2, 0.6, Color(0.08, 0.08, 0.1), Color(0.85, 0.7, 1.0), 22)
	t._lamba(st, gl, 0.0, 2.5, false, Color(0.75, 0.6, 1.0))
	t._lamba(st, gl, 0.0, 6.0, false, Color(0.75, 0.6, 1.0))


func _kur_kutup(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var ahsap: Color = Color(0.42, 0.28, 0.16)
	t._oda(st, gl, wn, -6.0, 6.0, 9.0, 3.6, Color(0.55, 0.4, 0.28), Color(0.5, 0.36, 0.25), Color(0.9, 0.87, 0.78), ahsap, 1.0, Color(0.95, 0.93, 0.88), 0.6)
	var sirt: Array = [Color(0.6, 0.12, 0.12), Color(0.12, 0.25, 0.5), Color(0.15, 0.4, 0.2), Color(0.75, 0.6, 0.2), Color(0.35, 0.2, 0.4), Color(0.85, 0.82, 0.75), Color(0.2, 0.2, 0.22)]
	# sol duvar ve arka duvar boyu raflar
	t._b(st, -6.0, 0.0, 1.0, -5.55, 2.6, 8.9, ahsap)
	t._b(st, -5.5, 0.0, 8.55, 4.0, 2.6, 9.0, ahsap)
	var n: int = 0
	for k in range(5):
		var y: float = 0.15 + float(k) * 0.5
		var z: float = 1.1
		while z < 8.8:
			var w: float = 0.05 + float((n * 7) % 5) * 0.015
			t._b(st, -5.56, y, z, -5.52, y + 0.3 + float(n % 3) * 0.05, z + w, sirt[n % sirt.size()])
			z += w + 0.01
			n += 1
		var x: float = -5.4
		while x < 3.9:
			var w2: float = 0.05 + float((n * 3) % 5) * 0.015
			t._b(st, x, y, 8.51, x + w2, y + 0.3 + float(n % 3) * 0.05, 8.55, sirt[n % sirt.size()])
			x += w2 + 0.01
			n += 1
	t._blk(-6.0, 1.0, -5.55, 8.9)
	t._blk(-5.5, 8.55, 4.0, 9.0)
	# ortada iki uzun okuma masası + yeşil abajurlar
	for zm in [3.6, 6.0]:
		var z0: float = float(zm)
		t._b(st, -3.2, 0.0, z0 - 0.45, 2.2, 0.75, z0 + 0.45, ahsap)
		t._b(st, -3.25, 0.75, z0 - 0.5, 2.25, 0.79, z0 + 0.5, ahsap.darkened(0.2))
		for xi in range(3):
			var lx: float = -2.2 + float(xi) * 1.8
			t._b(st, lx - 0.02, 0.79, z0 - 0.02, lx + 0.02, 1.15, z0 + 0.02, Color(0.75, 0.65, 0.3))
			t._b(gl, lx - 0.2, 1.12, z0 - 0.1, lx + 0.2, 1.22, z0 + 0.1, Color(0.2, 0.65, 0.35))
			t._b(st, lx - 0.45, 0.79, z0 - 0.4, lx - 0.15, 0.83, z0 - 0.2, sirt[(xi + int(z0)) % sirt.size()])   # açık kitap
		t._blk(-3.2, z0 - 0.45, 2.2, z0 + 0.45)
		for xs in range(4):
			t._sandalye(st, -2.7 + float(xs) * 1.5, z0 - 0.85, 0.0, false, ahsap)
			t._sandalye(st, -2.7 + float(xs) * 1.5, z0 + 0.85, PI, false, ahsap)
	# ön sağ: ödünç masası + gazete standı
	t._b(st, 2.4, 0.0, 1.9, 4.6, 0.95, 2.5, ahsap)
	t._b(st, 3.0, 0.95, 2.0, 3.4, 1.25, 2.3, Color(0.12, 0.12, 0.13))
	t._b(gl, 3.03, 1.0, 1.99, 3.37, 1.22, 2.0, Color(0.85, 0.9, 1.0))
	t._blk(2.4, 1.9, 4.6, 2.5)
	t._b(st, 5.2, 0.0, 3.5, 5.95, 1.4, 5.5, ahsap)
	for i in range(6):
		t._b(st, 5.18, 0.4 + float(i % 3) * 0.32, 3.6 + (0.95 if i >= 3 else 0.0), 5.2, 0.68 + float(i % 3) * 0.32, 4.4 + (0.95 if i >= 3 else 0.0), Color(0.9, 0.88, 0.82))
	t._yazi("GÜNLÜK GAZETELER", Vector3(5.17, 1.6, 4.5), -PI * 0.5, 18, Color(0.3, 0.2, 0.1))
	t._blk(5.2, 3.5, 5.95, 5.5)
	t._levha(st, "SESSİZ OLUNUZ", 2.0, 3.0, 2.6, 0.45, Color(0.2, 0.3, 0.25), Color(0.95, 0.92, 0.8), 30)
	t._lamba(st, gl, -1.0, 3.6, true, Color(1.0, 0.95, 0.85))
	t._lamba(st, gl, -1.0, 6.0, true, Color(1.0, 0.95, 0.85))
	t._lamba(st, gl, 3.5, 2.0, false, Color(1.0, 0.92, 0.8))
	if MASAL_ON:
		_masal_kose(t, st)
	if SINAV_ON and sinav_haftasi():
		_priz_kose(t, st)


# ---------- v285 masal saati + sınav haftası ----------
static func masal_vakti() -> bool:
	var h: float = Game.hour()
	return MASAL_ON and Game.weekday() == 5 and h >= 10.5 and h < 12.0


static func sinav_haftasi() -> bool:
	var ay: int = AR.takvim_ayi()
	return SINAV_ON and (ay == 1 or ay == 6) and Game.day_of_month() <= 15


func _masal_kose(t, st: SurfaceTool) -> void:
	# renkli minder (her zaman), masal saatinde masalcının alçak sandalyesi
	var renk: Array = [Color(0.85, 0.3, 0.25), Color(0.95, 0.75, 0.2), Color(0.3, 0.6, 0.85), Color(0.4, 0.7, 0.35)]
	for i in range(4):
		var x0: float = -4.8 + float(i) * 0.75
		t._b(st, x0, 0.0, 0.7, x0 + 0.75, 0.03, 1.9, renk[i])
	t._yazi("MASAL SAATİ\nCUMARTESİ 11.00", Vector3(-5.5, 2.95, 1.8), PI * 0.5, 22, Color(0.85, 0.3, 0.25))
	if masal_vakti():
		t._sandalye(st, MASAL_C.x, MASAL_C.y, PI, false, Color(0.85, 0.3, 0.25))


func _priz_kose(t, st: SurfaceTool) -> void:
	t._b(st, 5.96, 0.32, 6.7, 6.0, 0.46, 6.9, Color(0.92, 0.92, 0.9))              # duvar prizi
	t._b(st, 5.3, 0.0, 6.5, 5.9, 0.06, 6.62, Color(0.95, 0.95, 0.93))             # yerde çoklu priz
	var kablo: Color = Color(0.1, 0.1, 0.11)
	t._b(st, 5.88, 0.02, 6.55, 5.98, 0.36, 6.58, kablo)                          # duvara çıkan kablo
	for i in range(6):
		var x1: float = 2.4 - float(i) * 0.9                                     # masalara uzanan kablolar
		var z1: float = 3.6 if i % 2 == 0 else 6.0
		var zk: float = lerpf(6.55, z1 + 0.5, 0.5)
		t._b(st, x1, 0.0, zk - 0.01, 5.3, 0.012, zk + 0.01, kablo if i % 3 != 1 else Color(0.92, 0.92, 0.9))
		t._b(st, x1 - 0.01, 0.0, minf(zk, z1 + 0.45), x1 + 0.01, 0.012, maxf(zk, z1 + 0.45), kablo if i % 3 != 1 else Color(0.92, 0.92, 0.9))
		t._b(st, 5.29, 0.0, minf(zk, 6.5), 5.31, 0.012, maxf(zk, 6.5), kablo)      # çoklu prizden yana


func _oturt(t, ad: String, x: float, z: float, yaw: float, el: String) -> void:
	if t._npc.size() >= EN_COK:
		return
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return
	var hp: Vector3 = Vector3(x, 0.53, z)
	var b: Basis = Basis(Vector3.UP, yaw)
	(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = el
	t._npc.append({"d": d, "kip": "koltuk", "sd": x * 2.3 + z, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var h: float = Game.hour()
	if _k:
		t._isci("yaya_teyze_3", 3.2, 2.95, 0.0, "kasa")                                    # kütüphaneci
		var yerler: Array = [[-2.7, 2.75, PI], [-1.2, 2.75, PI], [0.3, 4.45, 0.0], [1.8, 2.75, PI], [-2.7, 5.15, PI], [-1.2, 6.85, 0.0], [1.8, 6.85, 0.0]]
		var adlar: Array = ["yaya_genc_1", "yaya_genc_3", "yaya_asosyal_1", "yaya_amca_2", "yaya_genc_2", "yaya_asosyal_2", "yaya_amca_1"]
		var eller: Array = ["gazete", "telefon", "gazete", "gazete", "uyu", "gazete", "uyu"]
		var oran: float = 0.75 if (h >= 13.0 and h < 20.0) else 0.45
		var sinav: bool = sinav_haftasi()
		if sinav:
			oran = 1.0
			eller = ["telefon", "gazete", "telefon", "gazete", "uyu", "telefon", "gazete"]
			adlar = ["yaya_genc_1", "yaya_genc_3", "ogrenci", "yaya_genc_2", "yaya_asosyal_1", "yaya_asosyal_2", "ogrenci"]
			t._isci("yaya_genc_2", 5.25, 6.35, -PI * 0.5 - 0.5, "konus")             # priz kavgası (birbirine dönük)
			t._isci("yaya_asosyal_3", 5.25, 7.25, -PI * 0.5 + 0.5, "konus")
		_cocuklar.clear()
		_anne = {}
		_veli_yuru.clear()
		_alinan = 0
		if masal_vakti():
			_oturt(t, "ogretmen_kadin", MASAL_C.x, MASAL_C.y, 0.0, "gazete")         # masalcı, kitapla
			var cocuk: Array = ["yaya_afacan_1", "yaya_afacan_2", "yaya_afacan_3", "ogrenci", "yaya_afacan_2"]
			var gitti: int = _veli_hedef() if VELI_ON else 0
			for i in range(5):
				var a: float = -0.9 + float(i) * 0.45
				var cp: Vector2 = MASAL_C + Vector2(sin(a), -cos(a)) * 1.15
				var yon: Vector2 = MASAL_C - cp
				if i < gitti:
					_cocuklar.append({})                                            # bu çocuk çoktan alındı
					continue
				var n0: int = t._npc.size()
				t._isci(String(cocuk[i]), cp.x, cp.y, atan2(-yon.x, -yon.y), "otur")
				_cocuklar.append(t._npc[n0] if t._npc.size() > n0 else {})
			_alinan = gitti
			if gitti == 0:
				var n1: int = t._npc.size()
				t._isci("bebek_anne", -1.4, 0.8, PI + 0.6, "tel")                      # kapıda bekleyen veli
				if t._npc.size() > n1:
					_anne = t._npc[n1]
		for i in range(yerler.size()):
			if rng.randf() < oran:
				var y: Array = yerler[i]
				_oturt(t, String(adlar[i]), float(y[0]), float(y[1]), float(y[2]), String(eller[i]))
		return
	t._isci("yaya_esnaf_3", 3.2, 2.85, 0.0, "kasa")                                       # kasadaki abi
	var okul: bool = Game.weekday() < 5 and h >= 9.0 and h < 15.5
	var dolu: float = 0.35 if okul else 0.75
	for i in range(6):
		if rng.randf() < dolu:
			var ad: String = ["yaya_genc_1", "yaya_genc_2", "yaya_genc_3", "yaya_afacan_1", "yaya_asosyal_3", "yaya_afacan_2"][i]
			if okul and ad.begins_with("yaya_afacan") and rng.randf() < 0.6:
				ad = "yaya_genc_2"
			_oturt(t, ad, -3.95, 2.43 + float(i) * 0.93, PI * 0.5, "telefon")
	for zp in [3.6, 6.4]:
		if rng.randf() < (0.45 if okul else 0.85):
			_oturt(t, "yaya_genc_3" if rng.randf() < 0.5 else "yaya_afacan_3", 2.6, float(zp) - 0.35, -PI * 0.5, "telefon")
			_oturt(t, "yaya_genc_1", 2.6, float(zp) + 0.35, -PI * 0.5, "telefon")


func adim(t, delta: float, _lp: Vector2) -> void:
	if not _k or not VELI_ON:
		return
	if not _veli_yuru.is_empty():
		_veli_adim(t, delta)
	if masal_vakti() and _veli_yuru.is_empty() and _alinan < _cocuklar.size() and _alinan < _veli_hedef():
		_veli_gonder(t)


# Saate göre şimdiye kadar alınmış olması gereken çocuk sayısı (0..5).
func _veli_hedef() -> int:
	var h: float = Game.hour()
	if h < VELI_BAS:
		return 0
	return mini(5, int(floor((h - VELI_BAS) / VELI_ARA)) + 1)


func _veli_gonder(t) -> void:
	var i: int = _alinan
	_alinan += 1
	var c = _cocuklar[i]
	if typeof(c) != TYPE_DICTIONARY or (c as Dictionary).is_empty() or not t._npc.has(c):
		return
	var cp: Vector2 = c["p"]
	var yan: Vector2 = cp + (KAPI - cp).normalized() * 0.55
	var e: Dictionary = {}
	var bas: Vector2 = KAPI
	if not _anne.is_empty() and t._npc.has(_anne):
		e = _anne
		bas = _anne["p"]
		_anne = {}
	else:
		var n0: int = t._npc.size()
		t._isci(String(VELI_TIP[t._rng.randi() % VELI_TIP.size()]), KAPI.x, KAPI.y, PI, "yuru")
		if t._npc.size() <= n0:
			return
		e = t._npc[n0]
	e["kip"] = "yuru"
	var yol: Array = [Vector2(bas.x, maxf(bas.y, 1.1)), Vector2(cp.x + 0.9, 1.1), yan]
	_veli_yuru.append({"e": e, "yol": yol, "i": 0, "bitis": "al", "es": c})


func _veli_adim(t, delta: float) -> void:
	var liste: Array = _veli_yuru
	_veli_yuru = []
	for y in liste:
		var e: Dictionary = y["e"]
		var n = e.get("n")
		if n == null or not is_instance_valid(n) or not t._npc.has(e):
			continue
		var yol: Array = y["yol"]
		var i: int = int(y["i"])
		var p: Vector2 = e["p"]
		var fark: Vector2 = (yol[i] as Vector2) - p
		var ad_m: float = VELI_HIZ * (0.85 if String(y["bitis"]) == "cocuk" else 1.0) * delta
		if fark.length() <= ad_m:
			p = yol[i]
			i += 1
			y["i"] = i
		else:
			p += fark.normalized() * ad_m
		e["p"] = p
		var yon: float = atan2(-fark.x, -fark.y) if fark.length() > 0.01 else (n as Node3D).rotation.y
		(n as Node3D).transform = Transform3D(Basis(Vector3.UP, yon), Vector3(p.x, 0.0, p.y))
		if i < yol.size():
			_veli_yuru.append(y)
			continue
		match String(y["bitis"]):
			"al":
				# veli çocuğun yanında: çocuk kalkar, ikisi kapıya yürür
				var c: Dictionary = y["es"]
				t._balon(e, String(VELI_LAF[t._rng.randi() % VELI_LAF.size()]))
				var cyol: Array = [Vector2(p.x + 0.35, maxf(p.y, 1.1)), Vector2(0.35, 1.0), KAPI]
				_veli_yuru.append({"e": e, "yol": [Vector2(p.x, maxf(p.y, 1.1)), Vector2(0.0, 1.05), KAPI], "i": 0, "bitis": "cik", "es": {}})
				if t._npc.has(c):
					c["kip"] = "yuru"
					c["ayakta"] = true
					_veli_yuru.append({"e": c, "yol": cyol, "i": 0, "bitis": "cocuk", "es": {}})
			_:
				if String(y["bitis"]) == "cocuk" and t._rng.randf() < 0.5:
					t._balon(e, String(COCUK_LAF[t._rng.randi() % COCUK_LAF.size()]))
				t._npc.erase(e)
				(n as Node).queue_free()
				if _alinan >= _cocuklar.size() and _veli_yuru.is_empty() and _hepsi_cikti(liste, y):
					Game.toast.emit("Son çocuk da annesinin elini tutup çıktı. Masalcı abla minderleri üst üste koydu, kitabı rafa kaldırdı: \"Haftaya Keloğlan.\" Okuma masalarından biri rahat bir nefes verdi.")


# Bu karede başka yürüyen kalmadıysa true (liste: bu karenin işlenen kayıtları).
func _hepsi_cikti(liste: Array, son: Dictionary) -> bool:
	var sonra: bool = false
	for y in liste:
		if is_same(y, son):
			sonra = true
			continue
		if sonra:
			return false
	return true


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if _k:
		if masal_vakti() and lp.distance_to(MASAL_P) < 1.4:
			return {"prompt": "Masal saati", "prompt_sub": "E: dinle · kurdun sesini sen yap", "prompt_key": "E"}
		if sinav_haftasi() and lp.distance_to(PRIZ_P) < 1.4:
			return {"prompt": "Sınav haftası: tek priz, on bir şarj kablosu", "prompt_sub": "E: sıraya koy · uzatma iste · telefonunu tak", "prompt_key": "E"}
		if lp.distance_to(ODUNC_P) < 1.2:
			return {"prompt": "Ödünç masası", "prompt_sub": "E: kitap ödünç al · üye ol · sohbet", "prompt_key": "E"}
		if lp.distance_to(MASA_P) < 1.6:
			return {"prompt": "Okuma masası", "prompt_sub": "E: otur, biraz oku", "prompt_key": "E"}
		return {}
	if lp.distance_to(KASA_P) < 1.2:
		return {"prompt": "Kasa", "prompt_sub": "E: PC · PS maçı · tost-kola · denetim · sohbet", "prompt_key": "E"}
	if lp.distance_to(PS_P) < 1.2:
		return {"prompt": "PS köşesi", "prompt_sub": "E: maça bak", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	if _k:
		if masal_vakti() and lp.distance_to(MASAL_P) < 1.4:
			var mo: Array = [{"t": "Arkada dur, dinle (10 dk)", "cb": _masal_dinle.bind(t)}]
			if not Game.flags.has("masal_kurt_%d" % Game.day):
				mo.append({"t": "Kurt sahnesinde sesi sen yap", "cb": _masal_kurt})
			t._wd.main.menu.open("Masal saati: minderde beş çocuk, alçak sandalyede kitabı açık bir masalcı. Kapıda bir anne telefonla \"geliyorum\" diyor.", mo)
			return true
		if sinav_haftasi() and lp.distance_to(PRIZ_P) < 1.4:
			var po: Array = []
			if not Game.flags.has("kutup_priz_%d" % Game.day):
				po.append({"t": "Araya gir: yarımşar saat, sırayla", "cb": _priz.bind("sira")})
				po.append({"t": "Kütüphaneciden çoklu priz iste", "cb": _priz.bind("uzatma")})
			po.append({"t": "Sen de telefonunu tak", "cb": _priz.bind("sen")})
			t._wd.main.menu.open("Sağ duvarda tek priz; önünde çoklu priz, çoklu prizde on bir kablo. İki öğrenci fısıltıyla kavga ediyor: \"Ben önce geldim!\" — \"Sen dün de önce geldin!\"", po)
			return true
		if lp.distance_to(ODUNC_P) < 1.2:
			var ops: Array = []
			if Game.flags.has("kutuphane_uye"):
				ops.append({"t": "Kitap ödünç al", "cb": _odunc.bind(t)})
			else:
				ops.append({"t": "Üye ol (ücretsiz, kimlikle)", "cb": _uye})
			ops.append({"t": "Kütüphaneciyle (fısıltıyla) sohbet", "cb": _sohbet.bind(t, SOHBET_K)})
			ops.append({"t": "Yüksek sesle sohbet", "cb": _sst})
			t._wd.main.menu.open(String(t._v.get("n", "Kütüphane")), ops)
			return true
		if lp.distance_to(MASA_P) < 1.6:
			_oku(t)
			return true
		return false
	if lp.distance_to(KASA_P) < 1.2:
		var ops2: Array = [
			{"t": "Bilgisayar, 1 saat — %d ₺" % FIY_PC, "cb": _pc.bind(t)},
			{"t": "PS maçı (rakip mahalleli genç) — %d ₺" % FIY_PS, "cb": _ps.bind(t)},
			{"t": "Tost + kola — %d ₺" % FIY_TOST, "cb": _tost}]
		if turnuva_vakti() and not Game.flags.has(_turnuva_bayrak()):
			ops2.insert(2, {"t": "PS TURNUVASI (8 kişi, 3 tur, ödül %d ₺) — katılım %d ₺" % [TURNUVA_ODUL, FIY_TURNUVA], "cb": _turnuva.bind(t)})
		var dk: String = "netkafe_den_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			ops2.append({"t": "Denetim: yaş sınırı + çalışma ruhsatı (zabıta)", "cb": _denetim.bind(t, dk)})
		ops2.append({"t": "Sohbet", "cb": _sohbet.bind(t, SOHBET_N)})
		t._wd.main.menu.open("%s — Cüzdan: %s ₺" % [String(t._v.get("n", "İnternet kafe")), Game.fmt(Game.money)], ops2)
		return true
	if lp.distance_to(PS_P) < 1.2:
		Game.advance_minutes(3)
		if turnuva_vakti():
			Game.toast.emit("Turnuva akşamı: kanepede sekiz kişi, ayakta beş kişi daha. Kasanın camında el yazısı tablo, %s. Kupa tost makinesinin üstünde parlıyor." % ("adının yanında bir yıldız var" if Game.flags.has("ps_kupa") else "yazılmak için kasaya git"))
			return true
		Game.toast.emit(String(LAF_N[t._rng.randi() % 2]))
		return true
	return false


func _ode(fiyat: int) -> bool:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺. Kasadaki abi: \"Veresiye defteri doldu abi, yenisini almadım.\"" % Game.fmt(Game.money))
		return false
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	return true


func _pc(t) -> void:
	if not _ode(FIY_PC):
		return
	Game.advance_minutes(60)
	Game.stats_changed.emit()
	var l: Array = ["Bir saat boyunca e-Devlet'e girmeye çalıştın; şifre değiştirdin, SMS bekledin, sonunda girdin: borcun yok. Saat de bitti. (−%d ₺)",
		"Bilgisayarda belediyenin sitesinden nöbet çizelgene baktın; sonra kendini otuz dakika eski bir futbol menajerlik oyununda buldun. Takımın küme düştü. (−%d ₺)",
		"Yan bilgisayardaki çocuk oyununu durdurup sana nasıl dosya yazdırılacağını anlattı. Yazıcı kağıdı sıkıştırdı; çocuk ona da baktı. (−%d ₺)"]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]) % FIY_PC)


# v334: PS maçı penaltı mini oyununa döner (ui/ps_penalti.gd). KAPATMA: PS_MINI_ON = false (eski rastgele sonuç).
const PS_MINI_ON: bool = true
const RAKIPLER: Array = ["Kasımpaşalı Emre", "Tarlabaşılı Berk", "Mahallenin Kerem'i", "Kolu bırakmayan Onur"]
static var _penalti = null


func _ps_sonuc(sonuc: int) -> void:
	Game.advance_minutes(25)
	if sonuc > 0:
		Game.energy = mini(100, Game.energy + 5)
		Game.stat("ps_galibiyet")
		Game.toast.emit("PS maçını penaltılarla kazandın. Kanepedekiler \"Zabıta abi rövanş!\" diye bağırıyor. (−%d ₺, enerji +5)" % FIY_PS)
	elif sonuc < 0:
		Game.energy = maxi(0, Game.energy - 3)
		Game.toast.emit("PS maçını penaltılarda kaybettin. Kolu bir sonraki gence uzattın; kol hâlâ sıcak. (−%d ₺, enerji −3)" % FIY_PS)
	else:
		Game.toast.emit("PS maçı elektrikle bitti: beraberlik. (−%d ₺)" % FIY_PS)
	Game.stats_changed.emit()


# ---------- v336 rövanş + Cuma/Cumartesi akşamı PS turnuvası ----------
# KAPATMA: ROVANS_ON = false (rövanş seçeneği çıkmaz), TURNUVA_ON = false (kasada turnuva satırı çıkmaz).
const ROVANS_ON: bool = true
const TURNUVA_ON: bool = true
const FIY_TURNUVA: int = 150
const TURNUVA_ODUL: int = 600
const TUR_AD: Array = ["Çeyrek final", "Yarı final", "FİNAL"]
const TUR_ZOR: Array = [0.25, 0.55, 0.9]
const TUR_RAKIP: Array = [["Okuldan kaçmayan Mert", "Kanepe kralı Furkan", "Annesi arayan Yiğit"],
	["Kolu kendi getiren Barış", "Kulaklıklı Arda", "Lakabı 'Hoca' olan Sinan"],
	["Üç dönemdir şampiyon Kasım Abi", "Kafenin efsanesi 'Kol' Cemil"]]
const TUR_GIRIS: Array = ["Turnuva tablosu kasanın camına bantlanmış. Çeyrek final, maç 0-0 bitti; penaltılar. Kanepe tıklım tıklım.",
	"Yarı final! Kasadaki abi müziği kıstı, tost makinesini kapattı. Rakibin kolu kendi getirmiş, ısıtıyor.",
	"FİNAL. Kapının önüne bile insan birikti; biri telefonla canlı yayın açtı. Rakip üç dönemdir kupayı kimseye vermiyor."]
static var _tur: int = 0


static func turnuva_vakti() -> bool:
	var h: float = Game.hour()
	var g: int = Game.weekday()
	return TURNUVA_ON and PS_MINI_ON and (g == 4 or g == 5) and h >= 19.0 and h < 23.5


func _turnuva_bayrak() -> String:
	return "ps_turnuva_%d" % Game.day


func _ps_rovans() -> bool:
	return _ode(FIY_PS)


func _turnuva(t) -> void:
	if _penalti != null and is_instance_valid(_penalti) and bool(_penalti.active):
		return
	if not _ode(FIY_TURNUVA):
		return
	Game.flags[_turnuva_bayrak()] = true
	Game.stats_changed.emit()
	if _penalti == null or not is_instance_valid(_penalti):
		_penalti = preload("res://ui/ps_penalti.gd").new()
		t._wd.main.add_child(_penalti)
	_tur = 0
	_tur_ac(t._rng)


func _tur_ac(rng: RandomNumberGenerator) -> void:
	var adlar: Array = TUR_RAKIP[_tur]
	_penalti.ac(String(adlar[rng.randi() % adlar.size()]), _tur_sonuc.bind(rng),
		{"zor": float(TUR_ZOR[_tur]), "baslik": "TURNUVA %s" % String(TUR_AD[_tur]).to_upper(), "giris": String(TUR_GIRIS[_tur])})


func _tur_sonuc(sonuc: int, rng: RandomNumberGenerator) -> void:
	Game.advance_minutes(30)
	if sonuc == 0:
		# elektrik gitti: kura atılır
		sonuc = 1 if rng.randf() < 0.5 else -1
		Game.toast.emit("Elektrik gitti, maç kurayla bitti: kasadaki abi bozuk parayı havaya attı. %s" % ("Yazı geldi, turdasın!" if sonuc > 0 else "Tura geldi, elendin."))
	if sonuc < 0:
		var l: Array = ["%s turunda elendin. Kanepeden teselli: \"Abi kol sağa çekiyordu, herkes biliyor.\"",
			"%s turunda elendin. Rakip seninle selfie istedi: \"Zabıtayı yendim\" diye paylaşacakmış.",
			"%s turunda elendin. Kasadaki abi bedava bir çay koydu; turnuva çayı diye bir şey varmış."]
		Game.energy = maxi(0, Game.energy - 3)
		Game.toast.emit(String(l[rng.randi() % l.size()]) % TUR_AD[_tur])
		Game.stats_changed.emit()
		return
	if _tur < TUR_AD.size() - 1:
		_tur += 1
		Game.toast.emit("%s geçildi! Kanepe tezahürat yapıyor: \"ZA-BI-TA! ZA-BI-TA!\" Sıradaki: %s." % [TUR_AD[_tur - 1], TUR_AD[_tur]])
		_tur_ac(rng)
		return
	Game.money += TURNUVA_ODUL
	Game.energy = mini(100, Game.energy + 15)
	Game.flags["ps_kupa"] = int(Game.flags.get("ps_kupa", 0)) + 1
	Game.stat("ps_kupa")
	Game.stats_changed.emit()
	Game.toast.emit("ŞAMPİYONSUN! Kupa (plastik, sapı bantlı) senin; kasadan %d ₺ ödül. Adın kasanın camındaki tabloya keçeli kalemle yazıldı. Kasım Abi: \"Gelecek hafta rövanş, kaçma.\" (enerji +15)" % TURNUVA_ODUL)


func _ps(t) -> void:
	if not _ode(FIY_PS):
		return
	if PS_MINI_ON and t._wd != null and t._wd.main != null:
		if _penalti == null or not is_instance_valid(_penalti):
			_penalti = preload("res://ui/ps_penalti.gd").new()
			t._wd.main.add_child(_penalti)
		if not bool(_penalti.active):
			if ROVANS_ON:
				_penalti.ac(String(RAKIPLER[t._rng.randi() % RAKIPLER.size()]), _ps_sonuc, {"rovans": _ps_rovans})
			else:
				_penalti.ac(String(RAKIPLER[t._rng.randi() % RAKIPLER.size()]), _ps_sonuc)
			return
	Game.advance_minutes(25)
	var g: int = t._rng.randi() % 3
	if g == 0:
		Game.energy = mini(100, Game.energy + 5)
		Game.toast.emit("Doksanıncı dakikada kafa golü! Rakip genç kolu kanepeye bıraktı: \"Abi siz zabıta değil miydiniz? Ceza sahasını iyi biliyorsunuz.\" Kazandın. (−%d ₺, enerji +5)" % FIY_PS)
	elif g == 1:
		Game.toast.emit("Maç 2-2 bitti, penaltılara gitti, elektrik gitti. Kasadaki abi: \"Jeneratör yok, beraberlik say.\" (−%d ₺)" % FIY_PS)
	else:
		Game.energy = maxi(0, Game.energy - 3)
		Game.toast.emit("Rakip 4-0 yendi. Her golde kanepeden kalkıp dans etti. Sen kolu suçladın; kol cevap vermedi. (−%d ₺, enerji −3)" % FIY_PS)
	Game.stats_changed.emit()


func _tost() -> void:
	if not _ode(FIY_TOST):
		return
	Game.advance_minutes(8)
	Game.energy = mini(100, Game.energy + 12)
	Game.stats_changed.emit()
	Game.toast.emit("Klavyelerin arasında tost ve kutu kola; internet kafe mutfağının klasiği. Peçete yok, mouse altlığı var. (−%d ₺, enerji +12)" % FIY_TOST)


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(12)
	var okul: bool = Game.weekday() < 5 and Game.hour() >= 9.0 and Game.hour() < 15.5
	if not okul or t._rng.randf() < 0.45:
		Game.toast.emit("Çalışma ruhsatı asılı, filtre programı çalışıyor, içeride okul çağında çocuk yok. Kasadaki abi: \"Biz düzgün işletmeyiz abi; sadece PS kolları düzgün değil.\"")
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit("Saat %02d.00, okul saati; üç numarada okul eşofmanlı iki çocuk. \"Abi beden dersi boştu!\" Velilerine haber verildi, kasaya \"okul saatinde 18 yaş altı alınmaz\" uyarısı tekrar yazıldı. Tutanak + uyarı. (Amir +1)" % int(Game.hour()))


func _sohbet(t, l: Array) -> void:
	Game.advance_minutes(4)
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func _uye() -> void:
	Game.flags["kutuphane_uye"] = true
	Game.advance_minutes(6)
	Game.toast.emit("Kütüphaneci kimliğini aldı, kartını plastikle kapladı, fotoğraf yerine \"sonra getirirsiniz\" yazdı. Üyesin; kitap ödünç alabilirsin.")


func _odunc(t) -> void:
	var gk: String = "kutuphane_kitap_%d" % Game.day
	if Game.flags.has(gk):
		Game.toast.emit("Kütüphaneci: \"Bugün bir kitap aldınız. Önce onu okuyun, sonra bir tane daha. Biz kütüphaneyiz, kitapçı değil.\"")
		return
	Game.flags[gk] = true
	Game.advance_minutes(5)
	Game.toast.emit("%s İade tarihi iki hafta sonra; kartın arkasına mühür basıldı." % String(KITAP[t._rng.randi() % KITAP.size()]))


func _sst() -> void:
	Game.advance_minutes(1)
	Game.toast.emit("Daha ilk cümlende salondaki yirmi kişi aynı anda \"ŞŞŞŞT!\" dedi. Ses dalgası seni kapıya kadar itti sanki. Kütüphaneci sadece gülümsedi.")


func _oku(t) -> void:
	var ok: String = "kutuphane_oku_%d" % Game.day
	Game.advance_minutes(30)
	if Game.flags.has(ok):
		Game.toast.emit("Bir yarım saat daha okudun; sayfalar yavaşladı, göz kapakların hızlandı.")
		return
	Game.flags[ok] = true
	Game.energy = mini(100, Game.energy + 6)
	Game.stats_changed.emit()
	Game.toast.emit("%s Yarım saat yeşil abajurun altında oturdun; şehrin gürültüsü kapıda kaldı. (enerji +6)" % String(LAF_K[t._rng.randi() % LAF_K.size()]))


func laf() -> Array:
	if _k and sinav_haftasi():
		return LAF_K + LAF_SINAV
	return LAF_K if _k else LAF_N


func _masal_dinle(t) -> void:
	Game.advance_minutes(10)
	var mk: String = "masal_dinle_%d" % Game.day
	var ek: String = ""
	if not Game.flags.has(mk):
		Game.flags[mk] = true
		Game.vicdan += 1
		Game.stats_changed.emit()
		ek = " (Vicdan +1)"
	Game.toast.emit(String(MASAL[t._rng.randi() % MASAL.size()]) + ek)


func _masal_kurt() -> void:
	Game.flags["masal_kurt_%d" % Game.day] = true
	Game.advance_minutes(5)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit(KURT)


func _priz(k: String) -> void:
	Game.advance_minutes(3)
	if k == "sen":
		Game.toast.emit(PRIZ_SEN)
		return
	Game.flags["kutup_priz_%d" % Game.day] = true
	if k == "sira":
		Game.vicdan += 1
		Game.toast.emit(PRIZ_SIRA)
	else:
		Game.amir += 1
		Game.toast.emit(PRIZ_UZATMA)
	Game.stats_changed.emit()


func sohbet() -> Array:
	return SOHBET_K if _k else SOHBET_N


func giris(ad: String) -> String:
	if _k:
		return "%s. Kapı arkandan yavaşça kapandı; içeride yalnızca sayfa hışırtısı ve bir floresanın vızıltısı var." % ad
	return "%s. Loş salonda ekranlar parlıyor, tavanda mor LED; PS köşesinden bir gol sevinci, klavyelerden yağmur sesi." % ad


func cikis() -> String:
	if _k:
		return "Kütüphaneden çıktın; sokak birden çok gürültülü geldi."
	return "İnternet kafeden çıktın; gün ışığı gözünü kamaştırdı, saat sandığından iki saat ileri."


func kapali(_t, v: Dictionary) -> bool:
	Game.advance_minutes(1)
	if _kutup(v):
		Game.toast.emit("%s kapalı. Kapının önündeki iade kutusunda \"Kitapları buraya bırakınız\" yazıyor; kutunun içinde kitap değil bir şemsiye var." % String(v.get("n", "Kütüphane")))
	else:
		Game.toast.emit("%s kapalı. Camda: \"Gece 00.00'dan sonra PS yok, komşular uyuyor.\" İçeriden yine de bir kol sesi geliyor." % String(v.get("n", "İnternet kafe")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	return " · E: kapıya bak"


# ---------- sokak: neon "NET · PS" ya da taş renkli kütüphane levhası ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if not ENABLED:
		return []
	var k: bool = _kutup(v)
	var c: Vector2 = a + f * 2.95
	var y0: float = float(t.zemin_y(c.x, c.y))
	var p0: Vector2 = c - r * 1.4
	var p1: Vector2 = c + r * 1.4 - f * 0.06
	t._b(st, minf(p0.x, p1.x), y0 + 2.7, minf(p0.y, p1.y), maxf(p0.x, p1.x), y0 + 3.25, maxf(p0.y, p1.y), Color(0.82, 0.78, 0.68) if k else Color(0.06, 0.05, 0.08))
	if not k:
		var g0: Vector2 = c - r * 1.42 - f * 0.06
		var g1: Vector2 = c + r * 1.42 - f * 0.08
		t._b(gl, minf(g0.x, g1.x), y0 + 2.68, minf(g0.y, g1.y), maxf(g0.x, g1.x), y0 + 2.72, maxf(g0.y, g1.y), MOR)
		t._b(gl, minf(g0.x, g1.x), y0 + 3.23, minf(g0.y, g1.y), maxf(g0.x, g1.x), y0 + 3.27, maxf(g0.y, g1.y), MOR)
	var lb: Label3D = Label3D.new()
	lb.text = "HALK KÜTÜPHANESİ" if k else "İNTERNET · PS"
	lb.font = preload("res://fonts/Inter-Bold.otf")
	lb.font_size = 40 if k else 52
	lb.pixel_size = 0.004
	lb.outline_size = 0
	lb.shaded = false
	lb.modulate = Color(0.25, 0.2, 0.12) if k else Color(0.85, 0.6, 1.0)
	var lc: Vector2 = c - f * 0.08
	lb.position = Vector3(lc.x, y0 + 2.97, lc.y)
	lb.rotation.y = atan2(-f.x, -f.y)
	lb.double_sided = false
	lb.visibility_range_end = 70.0
	t._dis_root.add_child(lb)
	return []

#!/usr/bin/env python3
"""v178 D1 / v179 D2: yeni mekânları (banka şubeleri, okullar; ileride eczane, spor salonu...) haritaya ekler.

Kullanım (proje kökünden):  python3 tools/mekan_ekle.py [--dene]
  --dene: dosyalara yazmaz, yalnız nereye konacağını yazdırır.

Her mekân bir semte (venues.json "z" alanı) bağlanır. Yer seçimi:
  * semtteki mevcut mekânların ortası (scooter hariç) çapa noktasıdır;
  * aday karo: haritanın büyük yürünebilir ağına (≥3000 karo) bağlı, bir yanı BİNA olan sokak/meydan/cadde karosu
    (kapı yola bakar, bina içi derinliği ≥4 karo: iç mekân odası binaya oturur);
  * başka her mekândan ≥4 karo (24 m) uzak; çapaya en yakın aday seçilir.
İstanbul (data/venues.json) ve tarihi yarımada (data/yarimada/venues.json, id + 5000, "kaynak") ayrı ayrı yerleşir;
yarımadada o semt yoksa yalnız İstanbul'a eklenir. Adı zaten olan mekân atlanır (tekrar çalıştırmak güvenli).
osm_bolge.py yeniden çalıştırılırsa yarımada kopyaları İstanbul kaydından yeniden üretilir.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

KOK = Path(__file__).resolve().parent.parent
WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
WALK = [STREET, PLAZA, PARK, ROAD, RAIL, BRIDGE, QUAY, SAND]
KAPI = [STREET, PLAZA, ROAD]
ID_OFS = 5000

# (ad, semt, açıklama) — parodi banka adları (gerçek kurum adı yok)
YENI = [
	("Esnaf Bankası Aksaray Şubesi", "Aksaray-Laleli", "Toptancıların şubesi; vezne önünde koli, numaratörde sabır."),
	("Halkın Bankası Beyazıt Şubesi", "Beyazıt", "Emekli maaş günü kuyruk kapıdan taşar, güvenlik sandalye dağıtır."),
	("Boğaziçi Katılım Sirkeci Şubesi", "Sirkeci", "Turist döviz bozdurur, veznedar üç dilde \"sistem yavaş\" der."),
	("Lale Bank Karaköy Şubesi", "Karaköy-Galata", "Bankalar Caddesi'nin torunu; mermer merdiven, plastik numaratör."),
	("Kumbara Bankası İstiklal Şubesi", "İstiklal-Tünel", "ATM önünde sokak müzisyeni, içeride kredi kartı kampanyası."),
	("Martı Bank Taksim Şubesi", "Taksim", "Paramatik kartı yutar, şube kartı geri verir; arada üç gün."),
	("Esnaf Bankası Kadıköy Şubesi", "Kadıköy Çarşı", "Balıkçılar öğle arası gelir, vezne camı hafif balık kokar."),
	("Halkın Bankası Beşiktaş Şubesi", "Beşiktaş", "Öğrenci kartı kuyruğu; herkesin elinde fotokopi, kimsede kalem yok."),
	("Çınar Katılım Mecidiyeköy Şubesi", "Mecidiyeköy", "Plaza çalışanları öğle arası koşarak gelir, 13.29'da çıkar."),
	("Kumbara Bankası Bahariye Şubesi", "Bahariye-Caddebostan", "Teyzeler mevduat faizini veznedardan iyi bilir."),
	("Halkın Bankası Üsküdar Şubesi", "Üsküdar", "Vapur saatine göre dolar boşalır; numaratör vapurdan önce öter."),
	("Lale Bank Çapa Şubesi", "Çapa-Şehremini", "Hastane faturası, okul aidatı, kira: hepsi aynı vezneye."),
	("Esnaf Bankası Fatih Şubesi", "Edirnekapı-Karagümrük", "Mahalle şubesi; güvenlik herkesin adını bilir."),
	("Martı Bank Kumkapı Şubesi", "Kumkapı-Yenikapı", "Meyhaneciler sabah ciro yatırır, akşam bozuk ister."),
	("Boğaziçi Katılım Zincirlikuyu Şubesi", "Zincirlikuyu-Esentepe", "Cam cephe, sessiz salon; tek ses numaratörün ding'i."),
]
# v179 D2: okullar (kurgusal adlar; mevcut okullar "saglik" kategorisinde, yenileri "kamu")
OKUL = [
	("Süleymaniye İlkokulu (kurgusal)", "Süleymaniye-Vefa", "Teneffüste top medrese duvarını aşar; öğretmenler odasında çay hiç bitmez."),
	("Balat Ortaokulu (kurgusal)", "Fener-Balat", "Renkli evlerin arasında; okul çıkışı simitçiyle pamuk şekerci kapı önünde yarışır."),
	("Samatya İlkokulu (kurgusal)", "Samatya-Yedikule", "Servisler sur dibinde sıraya girer; hostes ablalar çocukları tek tek sayar."),
	("Kumkapı Lisesi (kurgusal)", "Kumkapı-Yenikapı", "Okul çıkışı çiğköfteci kapıda; 100 metre kuralı her gün yeniden ölçülür."),
	("Beyazıt Ortaokulu (kurgusal)", "Beyazıt", "Kantin tostu semtin en ucuzu; sıra kantinden sahaflara uzanır."),
	("Aksaray İlkokulu (kurgusal)", "Aksaray-Laleli", "Toptancı çarşısının ortasında; zil sesi koli bandı sesine karışır."),
	("Beşiktaş Ortaokulu (kurgusal)", "Beşiktaş", "Maç günü teneffüste herkes forma giyer; nöbetçi öğretmen tarafsız."),
	("Kadıköy Lisesi (kurgusal)", "Kadıköy Çarşı", "Okul çıkışı Moda yokuşu öğrenciyle dolar; dondurmacı servis saatini bilir."),
]
# v180 D3: spor salonları (parodi adlar)
SPOR = [
	("Demir Fitness", "Kadıköy Çarşı", "Bodrum katta; ayna duvarı, bas sesi ve hep aynı aleti kullanan abi."),
	("FormAl Spor Merkezi", "Aksaray-Laleli", "Toptancılar öğle arası koli taşımayı antrenman sayıyor; hoca saymıyor."),
	("Kasımpaşa Gym", "Kasımpaşa-Tepebaşı", "Kayıtlar başladı %50, 2019'dan beri."),
	("Bahariye Fitness", "Bahariye-Caddebostan", "Sabahları bantta emekliler, akşamları aynada selfie kuyruğu."),
	("Beşiktaş Spor Salonu", "Beşiktaş", "Maç akşamı boşalır, maçtan sonra hırsla dolar."),
	("Vefa Gym", "Süleymaniye-Vefa", "Bozacının üst katı; antrenmandan sonra boza, bozadan sonra pişmanlık."),
	("Şehremini Spor Salonu", "Çapa-Şehremini", "Hastane çalışanları nöbet çıkışı gelir; antrenör herkese \"hocam\" der."),
	("Taksim Fitness Club", "Taksim", "Gece yarısına kadar açık; komşular müzik sesini ezbere biliyor."),
	("Kumkapı Gym", "Kumkapı-Yenikapı", "Balıkçılar sabah kasaları taşıyıp gelir: \"Ben ısındım hocam.\""),
]
# v182 D4: eczaneler (nöbet sırası gün + id ile; bkz. world3d/ic_sablon/eczane_ici3d.gd)
ECZANE = [
	("Şifa Eczanesi", "Eminönü", "Çarşı esnafının eczanesi; kolonya kasayla satılır."),
	("Laleli Eczanesi", "Aksaray-Laleli", "Turistler güneş kremi, toptancılar ağrı kesici sorar."),
	("Beyazıt Eczanesi", "Beyazıt", "Öğrenciler vitamin, sahaflar göz damlası alır."),
	("Vefa Eczanesi", "Süleymaniye-Vefa", "Boza içip midesi ekşiyen turistlerin ilk durağı."),
	("Balat Eczanesi", "Fener-Balat", "Eczacı mahallenin herkesini tanır, reçeteden önce hal hatır sorar."),
	("Kumkapı Eczanesi", "Kumkapı-Yenikapı", "Gece nöbetinde en çok \"yol nereye\" sorulur."),
	("Samatya Eczanesi", "Samatya-Yedikule", "Kedilere su kabı kapının önünde, müşterilere kolonya içeride."),
	("Karaköy Eczanesi", "Karaköy-Galata", "Galata turuna çıkanlar yara bandı alır; yokuş acımaz."),
	("Kadıköy Merkez Eczanesi", "Kadıköy Çarşı", "Çarşının ortasında; balıkçı önlüklü müşteriler sıraya girer."),
	("Beşiktaş Eczanesi", "Beşiktaş", "Maç akşamı sesi kısılan taraftarlar pastil alır."),
	("Taksim Eczanesi", "Taksim", "Gece nöbetinde kuyruğun yarısı turist, yarısı taksici."),
]

# v183 D-KAT: çok katlı iş hanları / iş merkezleri (kat planı binanın yüksekliğinden; bkz. world3d/ic_sablon/ishani_ici3d.gd)
ISHANI = [
	("Mahmutpaşa İş Hanı", "Eminönü", "Zemin kat koli, üst katlar atölye; asansör 1985 model, kapıcı 1992 model."),
	("Aksaray Ticaret Merkezi", "Aksaray-Laleli", "Diş hekimi, avukat, etüt merkezi aynı asansörde; herkes 'kaçıncı kat?' diye sorar."),
	("Sirkeci İş Hanı", "Sirkeci", "Gar yolcularının sorduğu tek şey: 'Tuvalet var mı?' Yok."),
	("Beyazıt İş Merkezi", "Beyazıt", "Öğrenciler etüt merkezine, sahaflar mali müşavire çıkar."),
	("Karaköy Kemeraltı İş Hanı", "Karaköy-Galata", "Gümrükçüler, sigortacılar, bir de denize bakan bir terzi."),
	("Çapa Tıp İş Merkezi", "Çapa-Şehremini", "Hastanenin karşısı: her katta bir klinik, girişte bir simitçi."),
	("Kumkapı Çarşı Hanı", "Kumkapı-Yenikapı", "Konfeksiyon atölyeleri; dikiş makinesi sesi sokağa kadar."),
	("Kadıköy Söğütlü İş Merkezi", "Kadıköy Çarşı", "Dershane katında sınav telaşı, diş katında freze, çatı katında kediler."),
	("Beşiktaş Çarşı İş Merkezi", "Beşiktaş", "Maç günü asansör taraftar marşıyla iner."),
	("Mecidiyeköy Kule İş Merkezi", "Mecidiyeköy", "Plazanın küçük kardeşi; kartlı turnike yok, kapıcı var."),
	("Taksim Sıraselviler İş Hanı", "Taksim", "Avukatlar, emlakçılar ve gece yarısına kadar çalışan bir terzi."),
]

# v193 D9: muhtarlıklar + tek oda dükkânlar (world3d/ic_sablon/dukkan_ici3d.gd)
MUHTAR = [
	("Mollafenari Mahallesi Muhtarlığı", "Eminönü", "Mühür masada, çaydanlık ocakta; mahallenin bütün haberi buradan geçer."),
	("Mimar Kemalettin Mahallesi Muhtarlığı", "Aksaray-Laleli", "İkametgâh almaya gelen toptancı, kalırken üç dedikodu öğrenir."),
	("Balat Mahallesi Muhtarlığı", "Fener-Balat", "Duvarda 1970'lerden mahalle haritası; ilan panosunda kayıp kedi Pamuk."),
	("Kumkapı Mahallesi Muhtarlığı", "Kumkapı-Yenikapı", "Muhtar balıkçıların hepsini adıyla bilir, martıları da yüzünden."),
	("Süleymaniye Mahallesi Muhtarlığı", "Süleymaniye-Vefa", "Bozacı akşam uğrar, muhtar 'bugün kim ne dedi' defterini kapatır."),
	("Kemankeş Mahallesi Muhtarlığı", "Karaköy-Galata", "Turistler yol sorar, muhtar haritayı açar, bir saat anlatır."),
	("Kocamustafapaşa Mahallesi Muhtarlığı", "Samatya-Yedikule", "Emekliler sabah gazetesini burada okur; muhtar sayfaları sırayla dağıtır."),
]

DUKKAN = [
	("Vefa Kırtasiye ve Fotokopi", "Süleymaniye-Vefa", "Fotokopi makinesi sınav haftası hiç soğumaz."),
	("Çapa Kırtasiye", "Çapa-Şehremini", "Hastane formu, okul defteri, ıslak imza mürekkebi: hepsi aynı rafta."),
	("Kumkapı Terzisi", "Kumkapı-Yenikapı", "Paça kısaltma yirmi dakika, 'yarın gel' iki gün."),
	("Sirkeci Kundura Tamircisi", "Sirkeci", "Pençe, ökçe, fermuar; tezgâhta otuz yıllık demir pabuç."),
	("Beyazıt Kundura Tamir", "Beyazıt", "Sahaf öğrencilerinin eskiyen botları burada ikinci baharını yaşar."),
	("Aksaray Çilingir 7/24", "Aksaray-Laleli", "Kapıda kalana gece yarısı da gelir; anahtar kopyası beş dakika."),
	("Eminönü Çilingir ve Anahtar", "Eminönü", "Duvarda bin anahtar taslağı, ustada bir tek tornavida."),
	("Balat Çilingir", "Fener-Balat", "Eski evlerin kocaman kilitlerini bilen son usta."),
]

# v198 D9b: nalbur, çamaşırhane/kuru temizleme, emlakçı, döviz bürosu (world3d/ic_sablon/esnaf2_ici3d.gd)
ESNAF2 = [
	("Tahtakale Nalbur ve Hırdavat", "Eminönü", "Dört yüz çeşit vida, bir usta; tarif ettiğin parçayı el hareketinden bulur."),
	("Aksaray Nalburiye", "Aksaray-Laleli", "Kapının önü kova, kürek, el arabası; zabıtanın en sık uğradığı kaldırım."),
	("Balat Nalbur", "Fener-Balat", "Eski evlerin menteşesi, yeni evlerin silikonu; usta ikisini de sever."),
	("Beyazıt Kuru Temizleme", "Beyazıt", "Cübbeler, takım elbiseler, bir de kebap lekeli zabıta yelekleri."),
	("Vefa Çamaşırhane", "Süleymaniye-Vefa", "Öğrenciler dört haftalık çamaşırı tek makineye basar; tambur sabırla döner."),
	("Kumkapı Kuru Temizleme", "Kumkapı-Yenikapı", "Balıkçı önlüğü de gelir, gelinlik de; ikisinin kokusu ayrı makinede çıkar."),
	("Aksaray Emlak", "Aksaray-Laleli", "Vitrinde yirmi ilan, hiçbirinde fiyat yok; içeride çay hep taze."),
	("Samatya Emlak", "Samatya-Yedikule", "Denize yakın evler; ilanlarda deniz her zaman biraz daha yakın."),
	("Sirkeci Döviz", "Sirkeci", "Turistler kuyrukta, kur panosu kıpır kıpır; memur dört dilde \"board price\" der."),
	("Kapalıçarşı Döviz ve Altın", "Beyazıt", "Gram altın soranların çoğu yalnız bakmaya gelmiştir."),
	("Laleli Döviz", "Aksaray-Laleli", "Toptancıların kasası; para sayma makinesi akşama kadar susmaz."),
]


# v224 D11: kuyumcu (world3d/ic_sablon/kuyumcu_ici3d.gd)
KUYUMCU = [
	("Nuruosmaniye Kuyumcusu", "Beyazıt", "Vitrinde bilezikler ışıl ışıl; usta gram altını gözüyle tartar, teraziyle onaylar."),
	("Mahmutpaşa Kuyumculuk", "Eminönü", "Düğün sezonunda kuyruk kapıya taşar; takı seti \"bütçeye göre\" hazırlanır."),
	("Aksaray Kuyumcu", "Aksaray-Laleli", "Toptancının çeyrek altını, öğrencinin gümüş yüzüğü; aynı camekânda."),
	("Samatya Kuyumcusu", "Samatya-Yedikule", "Mahallenin bütün nişan yüzükleri buradan; usta herkesin parmak ölçüsünü ezbere bilir."),
]

# v225 D9: hamam (world3d/ic_sablon/hamam_ici3d.gd) — kurgu adlar
HAMAM = [
	("Vefa Çifte Hamamı", "Süleymaniye-Vefa", "Üç yüz yıllık kubbe, yeni kazan. Sabah erkekler, öğleden sonra kadınlar; kese her saat."),
	("Kubbeli Hamam", "Sultanahmet", "Turist ile mahalleli aynı göbek taşında: biri fotoğraf çeker, öteki horlar."),
	("Balat Mahalle Hamamı", "Fener-Balat", "Natır abla bütün mahallenin gelin hamamını yaptı; kurnalar hâlâ türkü söyler."),
	("Yeldeğirmeni Eski Hamam", "Yeldeğirmeni", "Kadıköy yakasının son mahalle hamamı; tellak hem keseci hem filozof."),
	("Kasımpaşa Kurna Hamamı", "Kasımpaşa-Tepebaşı", "Peştemaller ipte, nalınlar rafta, çay semaverde. Fiyat listesi tek dilde (şimdilik)."),
]

# v227 D16: benzinlik market (world3d/ic_sablon/benzinlik_ici3d.gd) — parodi markalar
BENZIN = [
	("Opat Benzin İstasyonu (Aksaray)", "Aksaray-Laleli", "Gece üçte bile ışıklı: taksiciler, kuryeler ve sınav haftası öğrencileri burada buluşur."),
	("Şel Benzin İstasyonu (Barbaros)", "Beşiktaş", "Pompacı herkesi \"abi\" diye karşılar; tost makinesi hiç soğumaz."),
]

# v228 D11+: oto tamirci (world3d/ic_sablon/oto_tamir_ici3d.gd)
OTO = [
	("Dolapdere Oto Tamir", "Tarlabaşı-Dolapdere", "Sanayinin en eski ustası; arızayı motor sesinden, müşteriyi ayak sesinden tanır."),
	("Kumkapı Oto Elektrik", "Kumkapı-Yenikapı", "Akü, marş, far; usta telefonu bile kablo ile şarj etmeyi reddeder: \"Akü varken neden?\""),
	("Karagümrük Oto Tamir", "Edirnekapı-Karagümrük", "Önündeki kaldırım üç araçlık otopark; biri iki yıldır parça bekliyor."),
]

# v230 D17: internet kafe / PS salonu ve mahalle kütüphanesi (world3d/ic_sablon/netkafe_ici3d.gd)
NETKAFE = [
	("Çapa İnternet Kafe", "Çapa-Şehremini", "Tıp öğrencilerinin gece yarısı çıktı aldığı, mahalle gençlerinin PS rövanşı yaptığı yer."),
	("Samatya PS Salonu", "Samatya-Yedikule", "İki kanepe, iki ekran, bir efsane: mahallede kimse Hüseyin'i yenemedi."),
]
KUTUPHANE = [
	("Süleymaniye Mahalle Kütüphanesi", "Süleymaniye-Vefa", "Sınav haftası prizler kapışılır; kütüphaneci herkesin adını bilir, kimse onun adını bilmez."),
	("Beyazıt Öğrenci Kütüphanesi", "Beyazıt", "Üniversite öğrencilerinin ikinci evi; sessizlik kuralı yalnız fotokopi makinesini bağlamaz."),
	("Kadıköy Halk Kütüphanesi", "Kadıköy Çarşı", "Gazete köşesinde emekliler, masalarda öğrenciler; çocuk bölümünde masal saati Cumartesi."),
]

# v233 D11: kapalı halı saha (world3d/ic_sablon/halisaha_ici3d.gd)
HALISAHA = [
	("Samatya Kapalı Halı Saha", "Samatya-Yedikule", "Sur dibinde çadır saha; Salı akşamları on iki yıldır aynı iki takım, aynı kavga."),
	("Kumkapı Kapalı Halı Saha", "Kumkapı-Yenikapı", "Meyhanecilerle balıkçıların gece maçı; kaybeden takım rakıyı değil çayı ısmarlar."),
	("Karagümrük Kapalı Halı Saha", "Edirnekapı-Karagümrük", "Mahallenin gelecekteki yıldızları ve geçmişteki yıldızları aynı sahada."),
	("Kadıköy Kapalı Halı Saha", "Kadıköy Çarşı", "Ofis çalışanlarının \"bu hafta kesin geliyorum\" dediği saha."),
]

def yukle(bolge_dir):
	vp = KOK / bolge_dir / "venues.json"
	T = np.array(Image.open(KOK / bolge_dir / "tiles.png").convert("RGB"))[:, :, 0].astype(np.int32)
	return vp, json.loads(vp.read_text(encoding="utf-8")), T


def adaylar(T):
	H, W = T.shape
	walk = np.isin(T, WALK)
	lab, n = ndimage.label(walk)
	sz = ndimage.sum(np.ones_like(walk), lab, range(1, n + 1))
	good = np.isin(lab, [i + 1 for i, s in enumerate(sz) if s >= 3000])
	kapi = good & np.isin(T, KAPI)
	# bina içi derinlik: kapının dört yanından biri için art arda BİNA karosu sayısı
	bina = T == BUILD
	derin = np.zeros((H, W), np.int32)
	for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
		say = np.zeros((H, W), np.int32)
		hepsi = np.ones((H, W), bool)
		for k in range(1, 7):
			kay = np.zeros((H, W), bool)
			ys0, ys1 = max(0, -dy * k), H - max(0, dy * k)
			xs0, xs1 = max(0, -dx * k), W - max(0, dx * k)
			kay[ys0:ys1, xs0:xs1] = bina[ys0 + dy * k:ys1 + dy * k, xs0 + dx * k:xs1 + dx * k]
			hepsi &= kay
			say += hepsi
		derin = np.maximum(derin, say)
	return kapi & (derin >= 4)


def yerlestir(T, venues, semt, ad):
	H, W = T.shape
	pts = [(v["x"] / 100 * W, v["y"] / 100 * H) for v in venues if v.get("z") == semt and v.get("c") != "scooter"]
	if not pts:
		return None
	cx = sum(p[0] for p in pts) / len(pts)
	cy = sum(p[1] for p in pts) / len(pts)
	ok = adaylar(T)
	for v in venues:
		x, y = int(v["x"] / 100 * W), int(v["y"] / 100 * H)
		ok[max(0, y - 4):y + 5, max(0, x - 4):x + 5] = False
	ys, xs = np.nonzero(ok)
	if len(xs) == 0:
		return None
	d = np.hypot(xs + 0.5 - cx, ys + 0.5 - cy)
	i = int(d.argmin())
	if d[i] > 60:
		return None              # semtin 360 m ötesine taşma
	return int(xs[i]), int(ys[i]), float(d[i])


def main():
	dene = "--dene" in sys.argv
	ip, iv, it = yukle("data")
	yp, yv, yt = yukle("data/yarimada")
	nid = max(v["id"] for v in iv) + 1
	ek_i = ek_y = 0
	liste = [(a, s_, d_, "esnaf", 3) for a, s_, d_ in YENI] + [(a, s_, d_, "kamu", 2) for a, s_, d_ in OKUL] + [(a, s_, d_, "eglence", 3) for a, s_, d_ in SPOR] + [(a, s_, d_, "saglik", 3) for a, s_, d_ in ECZANE] + [(a, s_, d_, "esnaf", 2) for a, s_, d_ in ISHANI] + [(a, s_, d_, "kamu", 2) for a, s_, d_ in MUHTAR] + [(a, s_, d_, "esnaf", 3) for a, s_, d_ in DUKKAN] + [(a, s_, d_, "esnaf", 3) for a, s_, d_ in ESNAF2] + [(a, s_, d_, "esnaf", 3) for a, s_, d_ in KUYUMCU] + [(a, s_, d_, "eglence", 3) for a, s_, d_ in HAMAM] + [(a, s_, d_, "ulasim", 2) for a, s_, d_ in BENZIN] + [(a, s_, d_, "esnaf", 2) for a, s_, d_ in OTO] + [(a, s_, d_, "eglence", 2) for a, s_, d_ in NETKAFE] + [(a, s_, d_, "kamu", 2) for a, s_, d_ in KUTUPHANE] + [(a, s_, d_, "eglence", 2) for a, s_, d_ in HALISAHA]
	for ad, semt, acik, kat, onem in liste:
		if any(v["n"] == ad for v in iv):
			continue
		r = yerlestir(it, iv, semt, ad)
		if r is None:
			print("İstanbul'da yer yok:", ad)
			continue
		x, y, d = r
		H, W = it.shape
		e = {"id": nid, "c": kat, "t": onem, "n": ad, "d": acik, "z": semt, "r": 0,
			"x": round((x + 0.5) / W * 100, 3), "y": round((y + 0.5) / H * 100, 3)}
		iv.append(e)
		ek_i += 1
		print("İstanbul  #%d %-40s karo (%d,%d), semt ortasına %.0f m" % (nid, ad, x, y, d * 6))
		r2 = yerlestir(yt, yv, semt, ad)
		if r2 is not None:
			x2, y2, d2 = r2
			H2, W2 = yt.shape
			e2 = dict(e)
			e2["id"] = nid + ID_OFS
			e2["kaynak"] = nid
			e2["x"] = round((x2 + 0.5) / W2 * 100, 3)
			e2["y"] = round((y2 + 0.5) / H2 * 100, 3)
			yv.append(e2)
			ek_y += 1
			print("Yarımada  #%d %-40s karo (%d,%d), semt ortasına %.0f m" % (nid + ID_OFS, ad, x2, y2, d2 * 6))
		nid += 1
	print("eklenen: İstanbul %d, yarımada %d" % (ek_i, ek_y))
	if dene:
		return
	ip.write_text(json.dumps(iv, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
	yp.write_text(json.dumps(yv, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")


if __name__ == "__main__":
	main()

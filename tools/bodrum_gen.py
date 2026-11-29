# Kullanım (proje kökünden): python tools/bodrum_gen.py && python tools/tilegen.py bodrum
# Bodrum yerleşim taslağı (kuzey yukarı, 640x400 karo). Gerçek coğrafyaya kabaca sadık:
# batıda Gümbet koyu, yel değirmenleri tepesi, marina koyu, ortada kale yarımadası, doğuda Kumbahçe koyu.
import json
from PIL import Image, ImageDraw
W, H = 640, 400
land = Image.new('L', (W, H), 0); d = ImageDraw.Draw(land)
d.rectangle([0, 0, W, 296], fill=255)                       # kıyı hattı
d.ellipse([140, 240, 222, 352], fill=255)                    # Gümbet-Bodrum arası burun (yel değirmenleri)
d.ellipse([312, 262, 360, 370], fill=255)                    # kale yarımadası
d.ellipse([500, 250, 660, 336], fill=255)                    # doğu burnu
d.ellipse([-30, 250, 40, 330], fill=255)                     # batı burnu
d.ellipse([40, 268, 140, 348], fill=0)                       # Gümbet koyu
d.ellipse([210, 270, 312, 352], fill=0)                      # marina koyu
d.ellipse([362, 266, 502, 360], fill=0)                      # Kumbahçe koyu
d.rectangle([228, 272, 235, 306], fill=255)                  # marina mendireği
land.save('tools/kaynak/bodrum_land.png')

Z = {
 'gumbet': {'rect': [30, 190, 150, 300], 'ad': 'Gümbet', 'stil': 4},
 'yeldegirmeni': {'rect': [150, 200, 222, 352], 'ad': 'Yel Değirmenleri Tepesi', 'stil': 4},
 'marina': {'rect': [205, 200, 318, 300], 'ad': 'Marina', 'stil': 4},
 'kale': {'rect': [312, 250, 360, 370], 'ad': 'Kale Önü', 'stil': 4},
 'carsi': {'rect': [318, 190, 400, 252], 'ad': 'Çarşı', 'stil': 4},
 'kumbahce': {'rect': [370, 200, 520, 300], 'ad': 'Kumbahçe', 'stil': 4},
 'dogu': {'rect': [500, 200, 610, 300], 'ad': 'Kumbahçe Doğu', 'stil': 4},
 'kuzey': {'rect': [180, 120, 420, 200], 'ad': 'Kuzey Mahalleler', 'stil': 4},
 'otogar': {'rect': [320, 130, 390, 175], 'ad': 'Otogar', 'stil': 4},
}
json.dump(Z, open('tools/bodrum_zones.json', 'w'), ensure_ascii=False, indent=1)

R = [
 {"id": "b_yol1", "n": "Neyzen Tevfik Caddesi (marina)", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[205, 256], [240, 250], [272, 248], [300, 252], [318, 262]], "d": "Marina boyunca, yatlar ve dondurmacılar.", "dash": False},
 {"id": "b_yol2", "n": "Kıbrıs Şehitleri Caddesi (Kumbahçe)", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[360, 258], [392, 248], [432, 242], [472, 246], [508, 256]], "d": "Barlar Sokağı'na paralel sahil caddesi.", "dash": False},
 {"id": "b_yol3", "n": "Atatürk Caddesi", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[318, 262], [330, 232], [360, 214], [400, 210], [440, 212], [505, 222]], "d": "Merkezin omurgası.", "dash": False},
 {"id": "b_yol4", "n": "Gümbet Yolu", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[35, 238], [90, 236], [140, 228], [190, 222], [240, 214], [300, 208], [330, 232]], "d": "Tepeden Gümbet'e iner.", "dash": False},
 {"id": "b_yol5", "n": "Otogar Bağlantısı", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[330, 232], [338, 190], [350, 152]], "d": "Otogar ve havalimanı yönü.", "dash": False},
 {"id": "b_yol6", "n": "Turgutreis Yolu (kilitli yön)", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[300, 208], [262, 170], [205, 125], [150, 70]], "d": "Turgutreis ve Yalıkavak yönü (yakında).", "dash": False},
 {"id": "b_dis1", "n": "Milas-Bodrum Havalimanı bağlantısı", "k": "dis", "c": "#ffffff", "w": 3, "pts": [[350, 152], [420, 100], [560, 40]], "d": "Havalimanı harita dışında (35 km).", "dash": True, "lbl": [470, 70, "Havalimanı"]},
 {"id": "b_dis2", "n": "İstanbul otobüsleri (otogar)", "k": "dis", "c": "#ffffff", "w": 3, "pts": [[350, 152], [380, 60], [400, 10]], "d": "Gece otobüsü, 12 saat, 3 mola, 1 kavga.", "dash": True, "lbl": [380, 40, "İstanbul"]},
 {"id": "b_vapur1", "n": "Su taksisi: Gümbet–Marina–Kale", "k": "vapur", "c": "#3ac0ff", "w": 3, "pts": [[70, 290], [120, 340], [190, 372], [240, 330], [262, 300], [290, 330], [312, 372], [336, 384]], "d": "Küçük tekne, büyük fiyat.", "dash": True},
 {"id": "b_vapur2", "n": "Mavi Yolculuk teknesi", "k": "vapur", "c": "#3ac0ff", "w": 3, "pts": [[345, 378], [400, 392], [480, 385], [560, 360], [620, 380]], "d": "Gün boyu koy turu, öğlen makarna.", "dash": True}
]
json.dump(R, open('data/bodrum/routes.json', 'w'), ensure_ascii=False, indent=1)

V = []
def a(c, t, n, d, x, y, z):
    V.append({"id": 1000 + len(V), "c": c, "t": t, "n": n, "d": d, "z": z, "r": 0, "x": round(x / W * 100, 3), "y": round(y / H * 100, 3)})
# simge yapılar ve plajlar
a('landmark', 1, "Bodrum Kalesi", "Sualtı Arkeoloji Müzesi. Taşlar 600 yaşında, kuyruk 2 saatlik.", 336, 338, 'Kale Önü')
a('landmark', 1, "Yel Değirmenleri", "Tepedeki değirmenler. Gün batımında 400 kişi aynı fotoğrafı çeker.", 186, 266, 'Yel Değirmenleri Tepesi')
a('landmark', 2, "Antik Tiyatro", "Halikarnas'ın tiyatrosu. Akustik mükemmel, bilet satıcısı daha mükemmel.", 300, 186, 'Kuzey Mahalleler')
a('landmark', 2, "Mozole Kalıntıları", "Dünyanın yedi harikasından birinin kalanı. Şu an bir buçuk harika.", 302, 232, 'Marina')
a('landmark', 2, "Gümbet Plajı", "Şezlong yoğunluğu: metrekareye 1,4. Kum yoğunluğu: tartışmalı.", 90, 264, 'Gümbet')
a('landmark', 2, "Kumbahçe Plajı", "Şehrin plajı. Şezlonglar kimin? Herkes biliyor, kimse söylemiyor.", 428, 262, 'Kumbahçe')
a('landmark', 1, "Bodrum Marina (kurgusal işletme)", "Yatlar, kaptanlar, 'kaptan' olduğunu söyleyenler.", 262, 256, 'Marina')
# kamu
a('kamu', 1, "Bodrum Zabıta Amirliği (kurgusal)", "Amir Hülya'nın yönetiminde. Sezon dışı sakin, sezon içi efsane.", 362, 222, 'Çarşı')
a('kamu', 2, "Halikarnas Belediyesi (kurgusal)", "Belediye binası. Klima var, çalışmıyor, mesele değil.", 352, 238, 'Çarşı')
a('kamu', 2, "Bodrum Karakolu", "Sezon boyunca kayıp telefon, kayıp terlik, kayıp turist.", 372, 238, 'Çarşı')
a('kamu', 2, "PTT Bodrum", "Kartpostal hâlâ gönderiliyor. Kime, belli değil.", 344, 246, 'Çarşı')
a('saglik', 2, "Bodrum Devlet Hastanesi (kurgusal)", "Güneş çarpması, deniz kestanesi, 'bir şey olmaz' diyenler.", 380, 168, 'Kuzey Mahalleler')
# ulaşım
a('ulasim', 1, "Bodrum Otogarı", "İstanbul otobüsleri buraya iner. Uykusuz yüzler, simit ve boyoz.", 350, 152, 'Otogar')
a('ulasim', 2, "Gümbet dolmuş durağı", "Dolmuş 'birazdan' kalkar. Birazdan, Ege saatiyle.", 112, 236, 'Gümbet')
a('ulasim', 2, "Kumbahçe dolmuş durağı", "Kumbahçe'den merkeze, merkezden her yere.", 412, 244, 'Kumbahçe')
a('ulasim', 2, "Merkez dolmuş durağı", "Otogar dolmuşlarının buluşma noktası.", 336, 222, 'Çarşı')
a('ulasim', 2, "Marina iskelesi", "Su taksisi ve tekne turları.", 240, 270, 'Marina')
a('ulasim', 1, "Kale iskelesi (Kos feribotu, yakında)", "Yunan adalarına feribot. Bölge kilidi açılınca.", 336, 360, 'Kale Önü')
a('ulasim', 2, "Gümbet su taksisi", "Gümbet'ten marinaya deniz yolu.", 70, 272, 'Gümbet')
a('scooter', 2, "Martaş Bodrum (merkez)", "Yokuşta scooter: cesaret ister.", 304, 212, 'Kuzey Mahalleler')
a('scooter', 2, "Martaş Kumbahçe", "Sahil boyu scooter.", 420, 248, 'Kumbahçe')
a('scooter', 2, "BinBen Gümbet", "Plajdan bara, bardan plaja.", 124, 242, 'Gümbet')
# evler
a('ev', 1, "Salih'in evi (Kumbahçe, arka sokak)", "Zabıta Salih'in evi. Balkonda üç saksı fesleğen, bir şezlong (yasal).", 448, 226, 'Kumbahçe')
a('ev', 2, "Mavi Kapı Pansiyon", "Misafir kuzenin kaldığı pansiyon. Kahvaltı 9'a kadar, ev sahibi 7'de uyandırır.", 330, 202, 'Kuzey Mahalleler')
a('ev', 2, "Zehra Teyze'nin evi", "Salih'in teyzesi. Kapıda bugünvil, içeride dolma.", 172, 232, 'Yel Değirmenleri Tepesi')
# yemek
a('yemek', 1, "Balık Pazarı Lokantaları", "Balığı seç, pişirtsinler. Fiyatı sorma, gönlün bilsin.", 358, 246, 'Çarşı')
a('yemek', 2, "Tavacı Receb'in Kuzeni", "Tava, kuzenin kuzeninden kalma tarif.", 372, 214, 'Çarşı')
a('yemek', 2, "Atakan Fast Food (Bodrum şubesi)", "Mega Dürger, deniz manzaralı (biraz).", 386, 230, 'Çarşı')
a('yemek', 2, "Gümbet Döner Ustası", "Gece 4'te en kalabalık mekân. Sabah 4'te de.", 104, 250, 'Gümbet')
a('yemek', 2, "Midyeci Ahmet (o Ahmet değil)", "İsim benzerliği tamamen tesadüf. Midye limonlu.", 418, 254, 'Kumbahçe')
a('yemek', 2, "Marina Steakhouse (lüks)", "Et 3.000 ₺, manzara bedava, garson soğuk.", 246, 246, 'Marina')
a('yemek', 2, "Gözlemeci Teyze", "Tepe yolunda gözleme. Teyze herkesin teyzesi.", 196, 220, 'Yel Değirmenleri Tepesi')
a('yemek', 2, "Boyoz & Kumru Ege Büfesi", "İzmir'den gelmiş, Bodrum'da kalmış.", 322, 212, 'Kuzey Mahalleler')
a('yemek', 3, "Kumbahçe Balıkçısı", "Akşam rakı, sabah çay, öğlen kestirme.", 470, 236, 'Kumbahçe')
a('yemek', 3, "Mandalinalı Dondurmacı", "Bodrum mandalinasından dondurma. Turist 3 top alır, 2'si erir.", 280, 244, 'Marina')
# kahve
a('kahve', 2, "Çarşı Kahvesi", "Emekli kaptanlar ve tavla. Sezon dışı Bodrum burada.", 346, 226, 'Çarşı')
a('kahve', 2, "Gümbet Kıraathanesi", "Gümbet'in tek sakin yeri. Okey taşları bile fısıltıyla.", 92, 228, 'Gümbet')
a('kahve', 2, "Marina Kafe Üçüncü Dalga", "Kahve 220 ₺, Wi-Fi şifresi 'yatımvar123'.", 272, 240, 'Marina')
a('kahve', 2, "Yel Değirmeni Çay Bahçesi", "Gün batımı + çay + rüzgâr = şapka kaybı.", 196, 254, 'Yel Değirmenleri Tepesi')
a('kahve', 3, "Emekli Kaptanlar Kahvesi", "Herkes kaptan, tekne kimsede yok.", 326, 262, 'Kale Önü')
# market
a('market', 1, "Bodrum Salı Pazarı", "Dev pazar: sandalet, mandalina, 'orijinal' çanta, zeytin. Pazarlık ana dil.", 332, 176, 'Otogar')
a('market', 2, "Gümbet Cuma Pazarı", "Küçük ama inatçı pazar.", 110, 214, 'Gümbet')
a('market', 2, "BUM Bodrum", "İndirim günü kuyruk, Bodrum'da bile.", 392, 220, 'Çarşı')
a('market', 2, "A-102 Gümbet", "Bira, su, güneş kremi. Sezon üçlüsü.", 128, 228, 'Gümbet')
a('market', 2, "Mikros Kumbahçe", "Küçük market, büyük fiyat.", 460, 230, 'Kumbahçe')
a('market', 3, "Şık Market (lüks)", "Su 90 ₺, 'İsviçre Alpleri'nden', şişe yerli.", 250, 226, 'Marina')
a('avm', 1, "Vaha AVM (kurgusal)", "Bodrum'un AVM'si. Klima için gelenler, kalanlar.", 236, 176, 'Kuzey Mahalleler')
# esnaf
a('esnaf', 2, "Mandalinacı Hüsnü", "Bodrum mandalinası, kasası 120 ₺. 'Kış mandalinası' yazın da var (?).", 340, 236, 'Çarşı')
a('esnaf', 2, "Deri Sandalet Ustası Vedat", "El yapımı sandalet. Ayağına göre değil, sana göre.", 366, 230, 'Çarşı')
a('esnaf', 2, "Sünger Avcısı Hatıra Dükkânı", "Gerçek sünger, gerçek fiyat, sahte avcı hikâyesi.", 352, 254, 'Çarşı')
a('esnaf', 3, "Kaptan Cemil Tekne Turları", "Mavi Yolculuk 'bugünlük indirimli'. Her gün bugünlük.", 266, 262, 'Marina')
# eğlence
a('eglence', 1, "Barlar Sokağı", "Bodrum'un gece kalbi. Kalp ritmi: 128 BPM.", 432, 252, 'Kumbahçe')
a('eglence', 1, "Halikarnaz Club", "Efsanevi açık hava kulübü (kurgusal). Lazerler uzaydan görünür (iddia).", 490, 262, 'Kumbahçe')
a('eglence', 2, "Gümbet Bar Sokağı", "Gümbet'in gürültü fabrikası.", 100, 262, 'Gümbet')
a('eglence', 2, "Açık Hava Sineması", "Yıldızların altında film. Sivrisinekler ücretsiz.", 304, 200, 'Kuzey Mahalleler')
a('eglence', 1, "Beach Club Şezlong Sultan", "Kumbahçe'nin 'özel' plaj kulübü. Şezlonglar kimin? Necdet'in.", 452, 262, 'Kumbahçe')
a('park', 2, "Kumbahçe Parkı", "Çocuk parkı, bank, gölge. Bodrum'da gölge altındır.", 410, 228, 'Kumbahçe')
# olaylar ve devriye noktaları
a('olay', 2, "Kaçak tekne turu satıcısı", "Marina'da 'en ucuz tur' diyen adam. Teknesi yok.", 254, 262, 'Marina')
a('olay', 2, "Barlar Sokağı gürültü şikâyeti", "Komşu: 'Saat 4!' Bar: 'Daha 4!'", 440, 248, 'Kumbahçe')
a('olay', 2, "Gümbet köpük partisi taşması", "Köpük sokağa taştı. Bir dolmuş köpükte kayboldu (bulundu).", 108, 260, 'Gümbet')
a('olay', 2, "Kale önünde kaçak fotoğrafçı", "'Bir poz 500 ₺, kale bedava.'", 330, 326, 'Kale Önü')
a('olay', 2, "[BUG] Yel değirmeni ters dönüyor", "Değirmen saat yönünün tersine dönüyor. Zaman da geri gidiyor mu? Hayır. Sadece değirmen.", 180, 258, 'Yel Değirmenleri Tepesi')
a('olay', 2, "Mandalina tırı devrildi", "Kimse yaralı değil. Yol turuncu. Mahalle mutlu.", 332, 226, 'Çarşı')
a('olay', 2, "Devriye: Gümbet şezlong işgali", "Kumsal halkındır. Şezlonglar başka fikirde.", 80, 264, 'Gümbet')
a('olay', 2, "Devriye: Kumbahçe şezlong ve masa", "Masalar denize, şezlonglar yola taşmış.", 410, 260, 'Kumbahçe')
a('olay', 2, "Devriye: Barlar Sokağı tabela turu", "Her bar 3 tabela, sokak 1 metre.", 436, 244, 'Kumbahçe')
a('olay', 2, "Devriye: Marina tezgâh turu", "Hatıra tezgâhları yatların önüne kadar.", 280, 252, 'Marina')
json.dump(V, open('data/bodrum/venues.json', 'w'), ensure_ascii=False, separators=(',', ':'))
json.dump({"ad": "Bodrum", "land": "tools/kaynak/bodrum_land.png", "zones": "tools/bodrum_zones.json", "venues": "data/bodrum/venues.json",
           "routes": "data/bodrum/routes.json", "out": "data/bodrum", "city_margin": 40, "cut_bottom": 0,
           "beaches": [[40, 240, 140, 300], [370, 240, 500, 300], [500, 250, 600, 330]]}, open('tools/regions/bodrum.json', 'w'), ensure_ascii=False, indent=1)
print('mekân:', len(V), 'ilk id', V[0]['id'], 'son id', V[-1]['id'])

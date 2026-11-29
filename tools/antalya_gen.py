# Kullanım (proje kökünden): python tools/antalya_gen.py && python tools/tilegen.py antalya
# Antalya yerleşim taslağı (kuzey yukarı, 720x420 karo): batıda Konyaaltı, ortada Kaleiçi ve limanı,
# falez boyunca park, doğuda Lara ve Düden Şelalesi, kuzeyde otogar.
import json
from PIL import Image, ImageDraw
W, H = 720, 420
land = Image.new('L', (W, H), 0); d = ImageDraw.Draw(land)
d.polygon([(0, 0), (W, 0), (W, 318), (640, 312), (560, 300), (470, 292), (430, 296), (400, 290), (330, 288), (260, 300), (180, 320), (100, 336), (0, 350)], fill=255)
d.ellipse([404, 284, 440, 312], fill=0)        # Kaleiçi Roma limanı (yat limanı)
d.rectangle([414, 300, 420, 312], fill=255)    # mendirek
land.save('tools/kaynak/antalya_land.png')
Z = {
 'konyaalti': {'rect': [40, 230, 260, 340], 'ad': 'Konyaaltı', 'stil': 5},
 'muze': {'rect': [240, 220, 340, 300], 'ad': 'Müze ve Falez', 'stil': 5},
 'kaleici': {'rect': [380, 240, 460, 296], 'ad': 'Kaleiçi', 'stil': 0},
 'merkez': {'rect': [340, 170, 480, 245], 'ad': 'Merkez (Kalekapısı)', 'stil': 5},
 'karaalioglu': {'rect': [455, 235, 540, 300], 'ad': 'Karaalioğlu Parkı', 'stil': 5},
 'lara': {'rect': [540, 220, 700, 318], 'ad': 'Lara', 'stil': 5},
 'otogar': {'rect': [300, 90, 420, 170], 'ad': 'Otogar ve Kuzey', 'stil': 5},
 'kepez': {'rect': [420, 110, 600, 220], 'ad': 'Kepez Mahalleleri', 'stil': 5},
}
json.dump(Z, open('tools/antalya_zones.json', 'w'), ensure_ascii=False, indent=1)
R = [
 {"id": "a_yol1", "n": "Konyaaltı Caddesi", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[50, 300], [120, 290], [190, 280], [260, 270], [330, 262], [380, 250]], "d": "Plaj boyunca uzanan cadde.", "dash": False},
 {"id": "a_yol2", "n": "Atatürk Caddesi", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[380, 250], [400, 232], [430, 222], [470, 228], [520, 240]], "d": "Kalekapısı'ndan Hadrian Kapısı'na.", "dash": False},
 {"id": "a_yol3", "n": "Lara Caddesi", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[520, 240], [570, 255], [620, 270], [690, 285]], "d": "Lara'ya, otellere, Düden'e.", "dash": False},
 {"id": "a_yol4", "n": "Otogar Bulvarı", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[400, 232], [380, 190], [360, 140], [350, 110]], "d": "Kuzeye, otogara.", "dash": False},
 {"id": "a_yol5", "n": "Kepez Bağlantısı", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[430, 222], [470, 180], [530, 150], [590, 130]], "d": "Mahallelere.", "dash": False},
 {"id": "a_ray1", "n": "Nostaljik Tramvay (Müze–Kaleiçi–Zerdalilik)", "k": "ray", "c": "#ff7a45", "w": 3, "pts": [[260, 262], [330, 255], [380, 244], [420, 236], [470, 236], [510, 244]], "d": "Tek vagon, çok turist.", "dash": False},
 {"id": "a_ray2", "n": "Antray (Otogar–Merkez)", "k": "ray", "c": "#ff7a45", "w": 3, "pts": [[352, 112], [366, 160], [385, 205], [400, 236]], "d": "Otogardan şehre hafif raylı.", "dash": False},
 {"id": "a_dis1", "n": "Antalya Havalimanı bağlantısı", "k": "dis", "c": "#ffffff", "w": 3, "pts": [[590, 130], [660, 90], [710, 40]], "d": "Havalimanı doğuda, harita dışı.", "dash": True, "lbl": [640, 70, "Havalimanı"]},
 {"id": "a_vapur1", "n": "Kaleiçi tekne turları", "k": "vapur", "c": "#3ac0ff", "w": 3, "pts": [[422, 304], [440, 340], [520, 360], [600, 340], [612, 318]], "d": "Düden Şelalesi'ni denizden gören tur.", "dash": True},
]
json.dump(R, open('data/antalya/routes.json', 'w'), ensure_ascii=False, indent=1)
V = []
def a(c, t, n, d, x, y, z):
    V.append({"id": 2000 + len(V), "c": c, "t": t, "n": n, "d": d, "z": z, "r": 0, "x": round(x / W * 100, 3), "y": round(y / H * 100, 3)})
a('landmark', 1, "Hadrian Kapısı", "İmparator geçmiş, turist geçiyor, zabıta bakıyor.", 452, 236, 'Kaleiçi')
a('landmark', 1, "Saat Kulesi ve Kalekapısı", "Buluşma noktası: 'Saat Kulesi'nin altında' diyen 4.000 kişi.", 404, 246, 'Merkez (Kalekapısı)')
a('landmark', 1, "Yivli Minare", "Şehrin simgesi. Selfie açısı tartışmalı.", 396, 256, 'Kaleiçi')
a('landmark', 1, "Kaleiçi Yat Limanı", "Roma limanı, şimdi tekne turu limanı.", 422, 290, 'Kaleiçi')
a('landmark', 2, "Hıdırlık Kulesi", "Gün batımı noktası. Rüzgâr şapka toplar.", 440, 282, 'Kaleiçi')
a('landmark', 1, "Düden Şelalesi (Lara)", "Su falezden denize dökülür, turist falezden telefona.", 612, 304, 'Lara')
a('landmark', 2, "Konyaaltı Plajı", "Çakıllı uzun plaj. Ayakkabısız yürüyen herkes ağlar.", 150, 306, 'Konyaaltı')
a('landmark', 2, "Lara Plajı", "Kumlu plaj, otel duvarları, şezlong denizi.", 660, 304, 'Lara')
a('park', 1, "Karaalioğlu Parkı", "Falez üstünde park. Banklar dolu, martılar doymuş.", 490, 270, 'Karaalioğlu Parkı')
a('park', 2, "Atatürk Parkı", "Konyaaltı falezinde yeşil alan.", 300, 272, 'Müze ve Falez')
a('landmark', 2, "Antalya Müzesi", "Heykeller, lahitler, klima. Sıcakta en çok ziyaret edilen yer (klima için).", 262, 262, 'Müze ve Falez')
a('kamu', 1, "Antalya Zabıta Amirliği (kurgusal)", "Amir Kenan'ın yönetiminde. Klima 16 derece, kimse kapatmaz.", 380, 214, 'Merkez (Kalekapısı)')
a('kamu', 2, "Akdeniz Belediyesi (kurgusal)", "Sezon toplantıları burada. Gündem: şezlong.", 410, 208, 'Merkez (Kalekapısı)')
a('kamu', 2, "Kaleiçi Karakolu", "Kayıp turist, kayıp cüzdan, kayıp yön duygusu.", 430, 262, 'Kaleiçi')
a('saglik', 2, "Akdeniz Devlet Hastanesi (kurgusal)", "Sıcak çarpması servisi: Haziran-Eylül tam kapasite.", 460, 170, 'Kepez Mahalleleri')
a('ulasim', 1, "Antalya Otogarı", "Bodrum'dan, İstanbul'dan, her yerden. Klimasız bekleme salonu efsanesi.", 352, 112, 'Otogar ve Kuzey')
a('ulasim', 2, "Antray Merkez durağı", "Hafif raylı, ağır kalabalık.", 386, 210, 'Merkez (Kalekapısı)')
a('ulasim', 2, "Nostaljik Tramvay Müze durağı", "Tek vagon, uzun kuyruk.", 262, 258, 'Müze ve Falez')
a('ulasim', 2, "Nostaljik Tramvay Kalekapısı durağı", "Şehrin ortası.", 408, 238, 'Merkez (Kalekapısı)')
a('ulasim', 2, "Nostaljik Tramvay Zerdalilik durağı", "Son durak, ilk dondurmacı.", 508, 242, 'Karaalioğlu Parkı')
a('ulasim', 2, "Konyaaltı dolmuş durağı", "Plaja inen dolmuş.", 120, 288, 'Konyaaltı')
a('ulasim', 2, "Lara dolmuş durağı", "Otellere ve Düden'e.", 600, 266, 'Lara')
a('ulasim', 2, "Yat Limanı tekne iskelesi", "Tekne turları buradan kalkar.", 418, 286, 'Kaleiçi')
a('scooter', 2, "Martaş Kaleiçi", "Arnavut kaldırımında scooter: masaj dahil.", 392, 236, 'Merkez (Kalekapısı)')
a('scooter', 2, "Martaş Konyaaltı", "Sahil boyu.", 200, 282, 'Konyaaltı')
a('scooter', 2, "BinBen Lara", "Otel önünden plaja.", 580, 262, 'Lara')
a('ev', 1, "Elif'in evi (Kepez, 4. kat asansörsüz)", "Zabıta Elif'in evi. Asansör yok, kondisyon var.", 470, 150, 'Kepez Mahalleleri')
a('ev', 2, "Anneanne Fatma'nın evi", "Elif ve Salih'in anneannesi. Bahçede limon, mutfakta piyaz.", 520, 190, 'Kepez Mahalleleri')
a('ev', 2, "Kaleiçi Butik Pansiyon", "Misafirler burada kalır. Taş duvar, cırcır böceği, Wi-Fi yok.", 432, 250, 'Kaleiçi')
a('yemek', 1, "Piyazcı Sami'nin Torunu", "Antalya piyazı: tahin, sirke, gurur.", 392, 220, 'Merkez (Kalekapısı)')
a('yemek', 2, "Şiş Köfteci Ramazan", "Şiş köfte + piyaz. Klasik ikili.", 420, 214, 'Merkez (Kalekapısı)')
a('yemek', 2, "Atakan Fast Food (Antalya şubesi)", "Mega Dürger, 42 derecede.", 440, 226, 'Merkez (Kalekapısı)')
a('yemek', 2, "Kaleiçi Balık Restoranı (lüks)", "Manzara 5 yıldız, hesap 6 yıldız.", 426, 278, 'Kaleiçi')
a('yemek', 2, "Konyaaltı Gözlemecisi", "Plaj dönüşü gözleme ritüeli.", 170, 286, 'Konyaaltı')
a('yemek', 2, "Lara Döner (otel çıkışı)", "Her şey dahil otelden çıkıp döner yiyen turistler burada.", 620, 262, 'Lara')
a('yemek', 3, "Tantuni Express (Mersinli Hakan)", "Mersin'den geldi, Antalya'da kaldı.", 470, 214, 'Merkez (Kalekapısı)')
a('kahve', 2, "Kalekapısı Kahvesi", "Emekliler ve tavla. Gölge koltukları rezerve (yasal değil).", 412, 228, 'Merkez (Kalekapısı)')
a('kahve', 2, "Kaleiçi Üçüncü Dalga", "Soğuk demleme 240 ₺, sıcak bakışlar bedava.", 418, 258, 'Kaleiçi')
a('kahve', 2, "Karaalioğlu Çay Bahçesi", "Falez üstünde çay, aşağıda deniz, yanında martı.", 480, 280, 'Karaalioğlu Parkı')
a('kahve', 2, "Konyaaltı Kıraathanesi", "Plaj sezonu bitince dolar.", 140, 278, 'Konyaaltı')
a('market', 1, "Kepez Cuma Pazarı", "Domates, biber, muz (yerli, kısa). Pazarlık serbest.", 500, 160, 'Kepez Mahalleleri')
a('market', 2, "BUM Antalya", "Klimalı market: insanlar sadece serinlemeye giriyor.", 400, 196, 'Merkez (Kalekapısı)')
a('market', 2, "A-102 Konyaaltı", "Su, krem, bira, şapka.", 210, 276, 'Konyaaltı')
a('market', 2, "Mikros Lara", "Turist fiyatı / yerli fiyatı (gizli tarife).", 640, 270, 'Lara')
a('avm', 1, "MarkAnt AVM (kurgusal)", "Şehrin dev AVM'si. Yazın nüfusun yarısı içeride.", 330, 200, 'Otogar ve Kuzey')
a('esnaf', 2, "Halıcı Mustafa (Kaleiçi)", "'Sadece bakın, satın almayın' der. 3 saat sonra halı sizin.", 410, 266, 'Kaleiçi')
a('esnaf', 2, "Tur Satıcısı Baran", "'Pamukkale, Kapadokya, Mars! Bugün indirimli!'", 414, 282, 'Kaleiçi')
a('esnaf', 2, "Portakal Suyu Tezgâhı Hüseyin", "Taze sıkma. Ne kadar taze? Çok taze. Ne kadar? Sorma.", 452, 244, 'Kaleiçi')
a('eglence', 1, "Lara Otel Şeridi (her şey dahil)", "Animatörler sabah 9'da başlar, gece 2'de bitmez.", 650, 280, 'Lara')
a('eglence', 2, "Kaleiçi Bar Sokağı", "Taş sokakta canlı müzik. Komşular canlı şikâyet.", 436, 270, 'Kaleiçi')
a('eglence', 2, "Açık Hava Tiyatrosu (Aspendos değil)", "Aspendos'a gidemeyenler için şehir içi alternatif.", 320, 240, 'Müze ve Falez')
a('olay', 2, "Devriye: Konyaaltı kaçak şezlong", "Çakıla şezlong dizilmiş, sahibi yok, parası var.", 110, 300, 'Konyaaltı')
a('olay', 2, "Devriye: Kaleiçi tezgâh ve tabela", "Dar sokakta 4 tabela, 2 tezgâh, 1 turist sıkıştı.", 420, 266, 'Kaleiçi')
a('olay', 2, "Devriye: Lara otel önü işgali", "Otel şemsiyeleri kamu plajına göç etmiş.", 640, 296, 'Lara')
a('olay', 2, "Düden selfie kalabalığı", "Falez kenarında 60 kişi, 1 korkuluk.", 604, 296, 'Lara')
a('olay', 2, "Sıcak çarpması teyze", "Teyze 42 derecede yün hırka giymiş. 'Üşürüm' diyor.", 400, 240, 'Merkez (Kalekapısı)')
a('olay', 2, "Animatör gürültüsü", "Otel animatörü megafonla 'Su topu!' bağırıyor, saat 23.", 662, 276, 'Lara')
a('olay', 2, "[BUG] Turist her yerde aynı turist", "Aynı turist 5 farklı yerde aynı anda. Klonlandı mı? Hayır. Sadece çok gezdi.", 470, 236, 'Karaalioğlu Parkı')
json.dump(V, open('data/antalya/venues.json', 'w'), ensure_ascii=False, separators=(',', ':'))
json.dump({"ad": "Antalya", "land": "tools/kaynak/antalya_land.png", "zones": "tools/antalya_zones.json", "venues": "data/antalya/venues.json",
           "routes": "data/antalya/routes.json", "out": "data/antalya", "city_margin": 40, "cut_bottom": 0,
           "beaches": [[30, 270, 270, 360], [540, 280, 710, 330]]}, open('tools/regions/antalya.json', 'w'), ensure_ascii=False, indent=1)
print('mekân:', len(V), V[0]['id'], '-', V[-1]['id'])

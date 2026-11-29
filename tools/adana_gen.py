# Kullanım (proje kökünden): python tools/adana_gen.py && python tools/tilegen.py adana
# Adana yerleşim taslağı (kuzey yukarı, 640x420 karo): Seyhan Nehri şehri ikiye böler, kuzeyde baraj gölü.
# Doğu yakası eski merkez (Taşköprü, Büyük Saat, Kazancılar, Tepebağ), batı yakası modern (Ziyapaşa, Merkez Park).
import json
from PIL import Image, ImageDraw
W, H = 640, 420
land = Image.new('L', (W, H), 255); d = ImageDraw.Draw(land)
d.ellipse([60, -90, 560, 70], fill=0)                                                   # Seyhan Baraj Gölü
d.line([(330, 40), (322, 120), (334, 190), (318, 260), (326, 330), (316, 420)], fill=0, width=16, joint='curve')   # Seyhan Nehri
land.save('tools/kaynak/adana_land.png')
Z = {
 'ziyapasa': {'rect': [150, 110, 300, 250], 'ad': 'Ziyapaşa ve Kurtuluş', 'stil': 5},
 'merkezpark': {'rect': [262, 150, 316, 320], 'ad': 'Merkez Park', 'stil': 5},
 'tasköprü': {'rect': [338, 200, 420, 280], 'ad': 'Taşköprü ve Sabancı', 'stil': 5},
 'kazancilar': {'rect': [400, 200, 500, 300], 'ad': 'Kazancılar ve Büyük Saat', 'stil': 0},
 'tepebag': {'rect': [340, 280, 440, 360], 'ad': 'Tepebağ', 'stil': 0},
 'gar': {'rect': [380, 100, 500, 200], 'ad': 'Adana Garı', 'stil': 5},
 'otogar': {'rect': [60, 250, 160, 340], 'ad': 'Otogar', 'stil': 5},
 'resatbey': {'rect': [160, 250, 300, 340], 'ad': 'Reşatbey', 'stil': 5},
 'baraj': {'rect': [150, 60, 300, 110], 'ad': 'Baraj Kıyısı', 'stil': 5},
}
json.dump(Z, open('tools/adana_zones.json', 'w'), ensure_ascii=False, indent=1)
R = [
 {"id": "ad_yol1", "n": "Atatürk Caddesi", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[100, 220], [180, 214], [260, 208], [310, 206]], "d": "Batı yakasının omurgası.", "dash": False},
 {"id": "ad_kopru1", "n": "Seyhan Köprüsü", "k": "kopru", "c": "#ff5a4a", "w": 4, "pts": [[300, 170], [330, 170], [350, 170]], "d": "Modern köprü.", "dash": False},
 {"id": "ad_kopru2", "n": "Taşköprü (Roma köprüsü, yaya)", "k": "kopru", "c": "#ff5a4a", "w": 4, "pts": [[300, 236], [326, 236], [348, 236]], "d": "Dünyanın hâlâ kullanılan en eski köprülerinden. Şimdi yaya.", "dash": False},
 {"id": "ad_kopru3", "n": "Regülatör Köprüsü", "k": "kopru", "c": "#ff5a4a", "w": 4, "pts": [[300, 305], [322, 305], [344, 305]], "d": "Güney geçişi.", "dash": False},
 {"id": "ad_yol2", "n": "Abidinpaşa Caddesi", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[350, 170], [400, 176], [450, 190], [500, 210]], "d": "Doğu yakası ana caddesi.", "dash": False},
 {"id": "ad_yol3", "n": "Kuruköprü–Gar yolu", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[420, 230], [430, 190], [440, 150], [440, 120]], "d": "Gar'a çıkan yol.", "dash": False},
 {"id": "ad_yol4", "n": "Otogar Bulvarı", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[100, 220], [100, 260], [110, 300]], "d": "Otogara.", "dash": False},
 {"id": "ad_yol5", "n": "Ziyapaşa Bulvarı", "k": "yol", "c": "#ffd54a", "w": 4, "pts": [[180, 120], [190, 170], [200, 214], [210, 280], [220, 330]], "d": "Kuzey-güney bulvar.", "dash": False},
 {"id": "ad_ray1", "n": "Adana Metrosu (yer altı)", "k": "ray", "c": "#ff7a45", "w": 3, "pts": [[200, 120], [260, 160], [300, 180]], "d": "Yer altında.", "dash": True},
 {"id": "ad_dis1", "n": "Çukurova Havalimanı bağlantısı", "k": "dis", "c": "#ffffff", "w": 3, "pts": [[440, 120], [520, 80], [630, 40]], "d": "Havalimanı harita dışında.", "dash": True, "lbl": [560, 60, "Havalimanı"]},
]
json.dump(R, open('data/adana/routes.json', 'w'), ensure_ascii=False, indent=1)
V = []
def a(c, t, n, d, x, y, z):
    V.append({"id": 3000 + len(V), "c": c, "t": t, "n": n, "d": d, "z": z, "r": 0, "x": round(x / W * 100, 3), "y": round(y / H * 100, 3)})
a('landmark', 1, "Taşköprü", "1.900 yaşında Roma köprüsü. Arabalar artık geçmiyor, köprü emekliliğini hak etti.", 352, 240, 'Taşköprü ve Sabancı')
a('landmark', 1, "Sabancı Merkez Camii", "Nehir kıyısında altı minare. Gün batımında şehir buraya bakar.", 362, 210, 'Taşköprü ve Sabancı')
a('landmark', 1, "Büyük Saat Kulesi", "Türkiye'nin en yüksek saat kulelerinden. Saat doğru, Adana sıcağı da.", 438, 246, 'Kazancılar ve Büyük Saat')
a('landmark', 2, "Ulu Cami", "Eski merkezin kalbi. Avlusu serin, esnafı sıcak.", 452, 262, 'Kazancılar ve Büyük Saat')
a('landmark', 2, "Tepebağ Höyüğü ve eski evler", "Taş evler, dar sokaklar, 8.000 yıllık höyük.", 388, 316, 'Tepebağ')
a('landmark', 1, "Seyhan Baraj Gölü kıyısı", "Gün batımı, çekirdek, mangal (yasak bölge değilse).", 230, 84, 'Baraj Kıyısı')
a('park', 1, "Merkez Park", "Nehir boyu dev park. Akşam serinliği için tüm şehir burada.", 290, 220, 'Merkez Park')
a('park', 2, "Atatürk Parkı", "Ziyapaşa'da gölge, bank ve emekliler.", 220, 180, 'Ziyapaşa ve Kurtuluş')
a('kamu', 1, "Adana Zabıta Amirliği (kurgusal)", "Amir Selma'nın yönetiminde. Kapıda şalgam ikram edilir (resmi değil).", 410, 222, 'Kazancılar ve Büyük Saat')
a('kamu', 2, "Adana Merkez Belediyesi (kurgusal)", "Gündem: kebap dumanı ve acı sos.", 392, 236, 'Taşköprü ve Sabancı')
a('kamu', 2, "Kuruköprü Karakolu", "Sıcakta tartışma, serinde barışma.", 430, 214, 'Kazancılar ve Büyük Saat')
a('saglik', 2, "Çukurova Devlet Hastanesi (kurgusal)", "Acil serviste 'acı yedim' vakaları özel masada.", 470, 170, 'Adana Garı')
a('ulasim', 1, "Adana Garı", "Tarihi gar binası. Toros Ekspresi efsanesi.", 440, 120, 'Adana Garı')
a('ulasim', 1, "Adana Otogarı", "İstanbul'dan, Antalya'dan, her yerden. Şalgam büfesi 7/24.", 100, 300, 'Otogar')
a('ulasim', 2, "Merkez Park dolmuş durağı", "Batı yakası.", 270, 200, 'Merkez Park')
a('ulasim', 2, "Kuruköprü dolmuş durağı", "Doğu yakası.", 420, 196, 'Kazancılar ve Büyük Saat')
a('ulasim', 2, "Ziyapaşa metro durağı", "Yer altı serin. Metroya serinlik için binilir.", 200, 150, 'Ziyapaşa ve Kurtuluş')
a('scooter', 2, "Martaş Merkez Park", "Nehir boyu scooter.", 280, 250, 'Merkez Park')
a('scooter', 2, "Martaş Kuruköprü", "Esnaf arasından scooter: cesaret.", 418, 206, 'Kazancılar ve Büyük Saat')
a('ev', 1, "Yusuf'un evi (Reşatbey)", "Zabıta Yusuf'un evi. Balkonda biber kurur, klima kurumaz.", 230, 290, 'Reşatbey')
a('ev', 2, "Hala Hatice'nin evi", "Yusuf'un halası. Kapıdan girene ilk soru: 'Acıktın mı?'", 180, 280, 'Reşatbey')
a('ev', 2, "Seyhan Misafirhanesi", "Misafir kuzenler burada kalır. Klima: var. Uzaktan kumanda: kayıp.", 380, 190, 'Taşköprü ve Sabancı')
a('yemek', 1, "Kebapçı Mahmut'un Oğlu", "Zırh kıyması, közde biber, sumaklı soğan. Acı soru sorulmaz, acı seçilir.", 446, 228, 'Kazancılar ve Büyük Saat')
a('yemek', 1, "Ciğerci Hacı'nın Yeğeni", "Sabah 7'de ciğer kahvaltısı. Adana'nın gerçek kahvaltısı.", 468, 240, 'Kazancılar ve Büyük Saat')
a('yemek', 2, "Şalgamcı Kenan", "Acılı mı acısız mı? İkisi de acı.", 426, 258, 'Kazancılar ve Büyük Saat')
a('yemek', 2, "Bici Bici Tezgâhı", "Buz, nişasta, gül şerbeti. Sıcakta kurtarıcı.", 300, 236, 'Merkez Park')
a('yemek', 2, "Atakan Fast Food (Adana şubesi)", "Adana'da hamburger yemek cesaret ister. Menüde acılı Mega Dürger var.", 240, 214, 'Ziyapaşa ve Kurtuluş')
a('yemek', 2, "Dürümcü Yusuf (kuzen değil)", "İsim benzerliği tamamen tesadüf. Dürüm acılı.", 210, 230, 'Ziyapaşa ve Kurtuluş')
a('yemek', 2, "Halil Usta Ocakbaşı", "Ocakbaşında oturmak: sauna + kebap.", 466, 270, 'Kazancılar ve Büyük Saat')
a('yemek', 3, "Şırdancı Reşat", "Gece 2'de şırdan. Gece 3'te de.", 400, 300, 'Tepebağ')
a('kahve', 2, "Kazancılar Kahvesi", "Bakırcı çekiçleri arasında tavla.", 420, 270, 'Kazancılar ve Büyük Saat')
a('kahve', 2, "Taşköprü Çay Bahçesi", "Nehir kenarında çay. Sinekler de çay seviyor.", 340, 252, 'Taşköprü ve Sabancı')
a('kahve', 2, "Merkez Park Çay Bahçesi", "Akşam 9'da masa bulmak imkânsız.", 284, 270, 'Merkez Park')
a('kahve', 3, "Ziyapaşa Üçüncü Dalga", "Soğuk kahve 210 ₺. Adana'da sıcak kahve içen yok.", 196, 196, 'Ziyapaşa ve Kurtuluş')
a('market', 1, "Adana Salı Pazarı", "Acı biber, patlıcan, pamuk ve pazarlık. Biber çeşidi: 14.", 470, 290, 'Kazancılar ve Büyük Saat')
a('market', 2, "BUM Adana", "Klimalı market. Sıcakta en kalabalık mekân.", 250, 240, 'Ziyapaşa ve Kurtuluş')
a('market', 2, "A-102 Reşatbey", "Su, şalgam, buz.", 250, 300, 'Reşatbey')
a('market', 2, "Mikros Kuruköprü", "Küçük ama acılı.", 440, 200, 'Kazancılar ve Büyük Saat')
a('avm', 1, "Optimist AVM (kurgusal)", "Şehrin büyük AVM'si. Klima için gelinir, kebap için çıkılır.", 140, 170, 'Ziyapaşa ve Kurtuluş')
a('esnaf', 2, "Acı Biberci Gülizar", "Biberin acısını 'şalgam birimi' ile ölçer (kendi icadı).", 458, 282, 'Kazancılar ve Büyük Saat')
a('esnaf', 2, "Bakırcı Rıza (Kazancılar)", "Bakır kazan, bakır sabır, bakır ses.", 412, 280, 'Kazancılar ve Büyük Saat')
a('esnaf', 2, "Pamukçu Hasan", "Çukurova pamuğu. 'Bunu giyen terlemez' (terler).", 392, 262, 'Taşköprü ve Sabancı')
a('esnaf', 2, "Şişçi Demirci Bekir", "Kebap şişi ustası. Şiş uzunluğu: tartışma konusu.", 404, 290, 'Tepebağ')
a('eglence', 1, "Lezzet Festivali Alanı", "Kebap, şalgam, bici bici. Bu yıl: 'Acı Ligi' finali.", 260, 300, 'Merkez Park')
a('eglence', 2, "Türkü Bar 'Ağlama'", "Sahnede uzun hava, masada acılı kebap: herkes ağlıyor, nedeni belirsiz.", 380, 300, 'Tepebağ')
a('eglence', 2, "Merkez Park Açık Hava Sineması", "Film Adana sıcağında: kısa versiyon.", 296, 290, 'Merkez Park')
a('olay', 2, "Kebap dumanı şikâyeti", "Ocakbaşı dumanı 4. kata çıktı, 4. kat ağlıyor.", 456, 234, 'Kazancılar ve Büyük Saat')
a('olay', 2, "Acı sos gözyaşı vakası", "'Acı Ligi' sosu yüzünden üç turist ağlayarak sokağa çıktı.", 448, 252, 'Kazancılar ve Büyük Saat')
a('olay', 2, "Kaldırımda mangal", "Apartman önünde mangal. Duman 3 sokak öteye.", 240, 280, 'Reşatbey')
a('olay', 2, "Düğün konvoyu korna", "Gece 1'de 22 araçlık konvoy. Korna Adana marşını çalıyor.", 230, 210, 'Ziyapaşa ve Kurtuluş')
a('olay', 2, "[BUG] Şalgam yukarı akıyor", "Bir şişe şalgam yerçekimine karşı akıyor. Bilim bunu açıklayamaz.", 430, 266, 'Kazancılar ve Büyük Saat')
a('olay', 2, "Devriye: Kazancılar tezgâh turu", "Bakır kazanlar kaldırıma, esnaf kazanın içine.", 418, 276, 'Kazancılar ve Büyük Saat')
a('olay', 2, "Devriye: Kebap sokağı masa turu", "Masalar yola, yol nereye bilmiyor.", 452, 236, 'Kazancılar ve Büyük Saat')
a('olay', 2, "Devriye: Merkez Park seyyar", "Bici bici, çekirdek, mısır: hepsi seyyar, hepsi yolda.", 292, 254, 'Merkez Park')
json.dump(V, open('data/adana/venues.json', 'w'), ensure_ascii=False, separators=(',', ':'))
json.dump({"ad": "Adana", "land": "tools/kaynak/adana_land.png", "zones": "tools/adana_zones.json", "venues": "data/adana/venues.json",
           "routes": "data/adana/routes.json", "out": "data/adana", "city_margin": 40, "cut_bottom": 0, "beaches": []},
          open('tools/regions/adana.json', 'w'), ensure_ascii=False, indent=1)
print('mekân:', len(V), V[0]['id'], '-', V[-1]['id'])

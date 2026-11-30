# Yapılacaklar

Otonom oturumlar her seferinde **SIRADAKİ** listesinin en üstündeki işi alır. Sırayı değiştirmek ya da iş eklemek için bu dosyayı düzenle.

## ACİL (kullanıcının bildirdiği hatalar — önce bunlar)
_(boş)_

## SIRADAKİ
12. **Eski rastgele zebralar:** `city3d.gd`'deki karma (hash) ile çizilen eski zebra şeritleri artık anlamsız; v14 geçitleri test edildikten sonra kaldır.
17. **Siren açıkken yayalar:** siren yaklaşınca yoldaki/geçitteki yayalar kaldırıma kaçsın, bazıları balkondan bakar gibi durup izlesin (baloncuk replikleri).
18. **Oyuncuya şemsiye:** Trendoş'tan alınan şemsiye (`has_semsiye` bayrağı) yağmurda oyuncunun elinde 3D görünsün (`rain_look3d.gd` şemsiye mesh'i yeniden kullanılabilir).

## BEKLEYEN (kullanıcı gerektirir)
- Sokak hayatı karakter çizimleri (dilenci, su satan çocuk, mendil satan kadın): kullanıcı Gemini'de üretecek → `art/concept/`.
- Diğer karakter modelleri (Hunyuan3D, hy3d.tencent.ai — kullanıcının e-posta girişi lazım). Çizimler `art/concept/`.
- v5–v16 testi: kullanıcı F5 ile deneyip ekran görüntüsü atacak.

## BİTENLER
- v1–v8: 3D şehir, Inter font + yeni arayüz, akıllı telefon, bildirim kartları, başlangıç noktası düzeltmesi, simge yapılar, semt cepheleri, Hunyuan zabıta modeli + iskeletsiz yürüme, prosedürel yayalar ve araçlar, sokak lambaları, yol şeritleri, işgal eşyaları, dönen minimap, trafik sırası, korna, kaldırımda yürüyen yayalar.
- v9: F3 FPS sayacı (FPS, ms, çizim çağrısı).
- v10: Uçan mekân tabelaları uzaklığa göre küçülür ve solar.
- v11: Araç kamerası (V: arkadan / kaput üstü) + hıza göre FOV.
- v12: Sokak hayatı (cami önünde yaşlılar, mendil/çiçek satan kadınlar, su/mendil satan çocuklar; E menüsü, araç camına gelme, çocuk koruma).
- v13: Trafik ışıkları (kavşak direkleri, 20 sn döngü, araçlar kırmızıda durur ve kuyruk olur; satıcılar bekleyen araç camına gider).
- v14: Yaya geçitleri (zebra çizgileri, yayalar geçitten karşıya geçer, araçlar yol verir).
- v15: Yaya tipleri (kasket, başörtüsü, sırt çantası, fotoğraf makinesi, kulaklık, önlük, simit tablası; afacan çocuk boyu).
- v16: Ayarlar (Esc: fare hassasiyeti, ana/efekt sesi, gölge, sis, görüş mesafesi; user://ayarlar.cfg).
- v17: Dükkân tabelaları (mekân adları zemin kat cephesinde, kategori renginde kutu).
- v18: Yağmur görünümü (ıslak zemin + birikinti, gri gök, şemsiyeli yayalar).
- v19: Adım sesleri (zemine göre) ve hıza göre motor uğultusu, scooter vınlaması.
- v20: Pazar yeri 3D (hafta sonu tenteli tezgâh sıraları, esnaf ve kalabalık).
- v21: Minimap rota çizgisi (AStarGrid2D, kaldırımı tercih eder, uzak hedefe ara nokta).
- v22: Performans LOD (küçük ayrıntılar 150 m'de kaybolur, gölgeye girmez; uzak pencere deseni yok).
- v23: Kırmızıda geçme cezası (amir −1, mizahi bildirim, bekleme süreli).
- v24: Yaşlı yayalara (amca/teyze) gri saç, %20'si boyalı.
- v25: Telefonda Harita uygulaması (çevre haritası, en yakın 9 mekân, hedef işaretleme).
- v26: Pazar tezgâhları katı (Game.set_blockers, is_land engel listesi).
- v27: Siren (G): ses, kırmızı-mavi tepe lambası, trafik sağa çekilir, kırmızı ışık cezası yok, ihbarsız siren kötüye kullanımı.

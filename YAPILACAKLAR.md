# Yapılacaklar

Otonom oturumlar her seferinde **SIRADAKİ** listesinin en üstündeki işi alır. Sırayı değiştirmek ya da iş eklemek için bu dosyayı düzenle.

## ACİL (kullanıcının bildirdiği hatalar — önce bunlar)
_(boş)_

## SIRADAKİ
3. **Yayalara tip ve eşya:** `npc_lines.json` tipleri (simitçi, teyze, öğrenci, turist, esnaf...) için ayrı görünüm: simitçide baştaki simit tablası, teyzede başörtüsü + poşet, öğrencide sırt çantası, turistte fotoğraf makinesi. `people_mesh.gd`'de tip başına mesh varyantı, `world3d.gd`'de tip başına MultiMesh.
4. **Ayarlar menüsü:** Duraklatma ekranına (Esc) fare hassasiyeti, ana ses / efekt sesi, grafik kalitesi (gölge, sis, görüş mesafesi VIEW 3-6) ayarları; `user://ayarlar.cfg`'ye kaydet.
5. **Dükkân tabelaları:** Mekân (venue) adlarını binanın zemin kat cephesine yatay tabela olarak koy (Label3D + arka plan kutusu), kategori rengiyle. (Uçan tabelaların uzaklıkla küçülmesi v10'da yapıldı.)
6. **Yağmur görünümü:** Yağarken zemin ıslak (city.gdshader'da `wet` uniform: daha koyu + düşük pürüzlülük), gökyüzü gri, yayaların %30'unda şemsiye (people mesh varyantı).
7. **Adım ve motor sesleri:** `Sfx` ile yürürken adım sesi (zemine göre: kaldırım/çim), araçta hıza göre perdesi değişen motor uğultusu (AudioStreamGenerator ya da mevcut sfx'ten).
8. **Pazar yeri 3D:** Pazar venue'lerinde hafta sonu tenteli tezgâh sıraları ve kalabalık (props_mesh.stall + yoğun yaya).
9. **Minimap rota çizgisi:** Görev hedefine giden yürünebilir yolu (karo ızgarasında A*) minimapte sarı çizgi olarak göster; her 1 sn yeniden hesapla.
10. **Performans:** Uzak şehir parçaları için basit LOD (pencere detayı yok, birleşik bloklar), MultiMesh'lerde `visibility_range_end`. (FPS sayacı v9'da yapıldı; F3 ile ölçerek ilerle.)
11. **Kırmızıda geçme cezası:** oyuncu zabıta aracıyla kırmızıda kavşaktan geçerse amir −1 ve mizahi bildirim ("Zabıta da olsan ışık ışıktır"); siren yoksa. `traffic_lights.gd` `state()` + `junctions` hazır.
12. **Eski rastgele zebralar:** `city3d.gd`'deki karma (hash) ile çizilen eski zebra şeritleri artık anlamsız; v14 geçitleri test edildikten sonra kaldır.
13. **Telefona Harita uygulaması:** Telefonda mini harita + yakındaki mekân listesi, seçince hedef işaretlensin.

## BEKLEYEN (kullanıcı gerektirir)
- Sokak hayatı karakter çizimleri (dilenci, su satan çocuk, mendil satan kadın): kullanıcı Gemini'de üretecek → `art/concept/`.
- Diğer karakter modelleri (Hunyuan3D, hy3d.tencent.ai — kullanıcının e-posta girişi lazım). Çizimler `art/concept/`.
- v5–v14 testi: kullanıcı F5 ile deneyip ekran görüntüsü atacak.

## BİTENLER
- v1–v8: 3D şehir, Inter font + yeni arayüz, akıllı telefon, bildirim kartları, başlangıç noktası düzeltmesi, simge yapılar, semt cepheleri, Hunyuan zabıta modeli + iskeletsiz yürüme, prosedürel yayalar ve araçlar, sokak lambaları, yol şeritleri, işgal eşyaları, dönen minimap, trafik sırası, korna, kaldırımda yürüyen yayalar.
- v9: F3 FPS sayacı (FPS, ms, çizim çağrısı).
- v10: Uçan mekân tabelaları uzaklığa göre küçülür ve solar.
- v11: Araç kamerası (V: arkadan / kaput üstü) + hıza göre FOV.
- v12: Sokak hayatı (cami önünde yaşlılar, mendil/çiçek satan kadınlar, su/mendil satan çocuklar; E menüsü, araç camına gelme, çocuk koruma).
- v13: Trafik ışıkları (kavşak direkleri, 20 sn döngü, araçlar kırmızıda durur ve kuyruk olur; satıcılar bekleyen araç camına gider).
- v14: Yaya geçitleri (zebra çizgileri, yayalar geçitten karşıya geçer, araçlar yol verir).

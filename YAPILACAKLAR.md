# Yapılacaklar

Otonom oturumlar her seferinde **SIRADAKİ** listesinin en üstündeki işi alır. Sırayı değiştirmek ya da iş eklemek için bu dosyayı düzenle.

## ACİL (kullanıcının bildirdiği hatalar — önce bunlar)
_(boş)_

## SIRADAKİ
1. **Karakter fabrikası (kullanıcı isteği, 30.11 — öncelikli):** Karakterler dış platform (Gemini/Hunyuan) olmadan doğrudan oyuna girebilecek dosya olarak üretilsin. `tools/karakter_fabrikasi.py` (yalnız standart kütüphane + numpy): `data/karakterler.json`'daki tariften (boy, kilo, ten, saç/bıyık, kıyafet katmanları ve renkleri, aksesuar: kasket, başörtüsü, simit tablası, su kasası, mendil, poşet, sırt çantası, fotoğraf makinesi, tespih) **iskeletli .glb** üretir. Gövde düşük poligonlu ama yuvarlatılmış (silindir/küre/kapsül birleşimi, ~2-4k üçgen), vertex color ile boyalı (doku gerekmez), iskelet: hips, spine, chest, neck, head, upperarm/forearm/hand L-R, thigh/shin/foot L-R; her köşe tek kemiğe bağlı (rigid skin). `art/models/karakterler/<ad>.glb` olarak kaydedilir. Godot'ta `world3d/character_anim.gd` ile iskelet kemikleri koddan döndürülerek yürüme/durma/el sallama/çay içme animasyonu (`const ENABLED`). İlk parti: zabıta yedek modeli, simitçi, bakkal, teyze, öğrenci, taksici, turist, dilenci, su satan çocuk, mendil satan kadın. Konsept çizimler `art/concept/` renk/kıyafet referansı. Glb doğrulaması: Python ile glTF JSON + buffer tutarlılığını kontrol eden küçük test (`tools/glb_kontrol.py`). Yayalarda MultiMesh yerine yakındaki ~40 yaya için bu modeller (LOD: uzakta eski kutu modeller).
12. **Eski rastgele zebralar:** `city3d.gd`'deki karma (hash) ile çizilen eski zebra şeritleri artık anlamsız; v14 geçitleri test edildikten sonra kaldır.
19. **Pazar esnafıyla yüz yüze:** v20 tezgâhındaki esnafa yaklaşıp E'ye basınca o tezgâhın `pazar.json` kaydıyla denetim açılsın (şu an pazar denetimi mekân noktasından açılıyor).

## BEKLEYEN (kullanıcı gerektirir)
- Sokak hayatı karakter çizimleri (dilenci, su satan çocuk, mendil satan kadın): kullanıcı Gemini'de üretecek → `art/concept/`.
- Diğer karakter modelleri (Hunyuan3D, hy3d.tencent.ai — kullanıcının e-posta girişi lazım). Çizimler `art/concept/`.
- v5–v30 testi: kullanıcı F5 ile deneyip ekran görüntüsü atacak.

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
- v28: Oyuncuya şemsiye (has_semsiye, yağmurda yürürken elinde).
- v29: Yayalar sirene tepki verir (yoldan kaçar, izler, laf atar).
- v30: Tek katlı binalardaki dükkânlara kaldırımda ayaklı, iki yüzlü tabela.

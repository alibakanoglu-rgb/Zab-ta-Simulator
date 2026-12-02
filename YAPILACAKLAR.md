# Yapılacaklar

Otonom oturumlar her seferinde **SIRADAKİ** listesinin en üstündeki işi alır. Sırayı değiştirmek ya da iş eklemek için bu dosyayı düzenle.

## ACİL (kullanıcının bildirdiği hatalar — önce bunlar)
_(boş)_

## SIRADAKİ

> **Yol haritası (kullanıcı kararı, 30.11 23:43):** önce **HARİTA** tam anlamıyla bitecek (GTA 4/5 havasında gerçekçi İstanbul sokakları), sonra **ULAŞIM**, ancak ondan sonra oynanış/karakter işleri. Sırayla en üstten al. Her iş büyük ve tek başına anlamlı olsun; yeni görsel sistem ayrı dosyada, `const ENABLED: bool = true` ile eski görünüme dönülebilsin.
> **Referans:** `art/referans/` klasöründeki ekran görüntülerine (kullanıcının Street View'dan aldığı) Read ile bak; yoksa WebSearch ile semt mimarisini metin olarak araştır. Street View görselleri oyuna **doku/görsel olarak konmaz** (Google lisansı); yalnızca biçim, oran, renk ve detay gözlemi için kullanılır. Doku gerekiyorsa koddan ya da Python+numpy ile üret (≤512 px, `art/textures/`).
> **Kalite çıtası:** her harita işinden sonra `docs/3d-prototip-durumu.md`'ye bir satır ekle; uzaktan siluet, yakından detay, gece görünümü — üçünü de düşün. FPS bütçesi: yakın detay `visibility_range_end` ile sınırlı, gölgeye küçük parçalar girmez (v22 LOD kuralı).

> **AÇIK DÜNYA İLKESİ (kullanıcı, 01.12):** Oyun yalnız menü seçenekleri ve görevlerden ibaret değil; görev dışında da yaşayan bir açık dünya var. Her iş yapılırken sor: oyuncu görev almadan burada ne yapabilir, ne görür, kime/neye karışabilir? Sistemler (trafik, yaya, esnaf, toplu taşıma, hava, gece-gündüz) birbirini etkilesin; rastgele sokak olayları, kendi işine giden NPC'ler, oyuncunun serbestçe gezip müdahale edebileceği durumlar öncelikli.

### ÖNE ÇEKİLENLER-2 (kullanıcı isteği 01.12 akşam — bunlar bitince karakterlere geçilecek; sırayla)
**Ö5. Scooter gerçekten kullanılabilsin (kullanıcı: "artık kullanılabilsin").** v112'de F menzili 4.5 m; v118'de (b) halka + "[F] KİRALA" yazısı, (c) sürüş hissi (`world/scooter_surus.gd`), (d) yaya/araç/duvar çarpışması, v119'da (e) Martaş uygulaması + 5 dk rezervasyon bitti. Kalan: (a) kullanıcıdan hangi adımda takıldığı öğrenilecek (BEKLEYEN'e bakın); test geri bildirimine göre sürüş sabitleri (`scooter_surus.gd` ACCEL/TURN) ayarlanır.
(Ö0–Ö2e bitti, v105–v110; Ö1b v111.)

### FAZ 1 — HARİTA (öncelik)
_(FAZ 1 işleri bitti — test geri bildirimi gelirse buraya eklenir.)_

### FAZ 2 — ULAŞIM (harita bitince)
_(FAZ 2 işleri bitti — U6b kalan kısmı gözlem bekliyor, BEKLEYEN'e taşındı.)_


### FAZ 3 — SONRASI
**F1b. Karakter modellerini yaygınlaştır (v128 devamı):** v128'de fabrika (`tools/karakter_fabrikasi.py`, `data/karakterler.json`, `tools/glb_kontrol.py`, `world3d/karakter3d.gd`) ve sokak satıcıları bitti. v129'da (1) yakındaki 40 yaya, v130'da (2) pazar kalabalığı + simit arabası satıcısı bitti. v132'de (2b) taksi şoförü, v133'te (2c) dolmuş/otobüs/metrobüs içi şoför + yolcular bitti. v134'te (2d) vapur salonu, v136'da (2e) vapur çaycısı + ocakçı, v140'ta (2f) tramvayın içi, v143'te (2h) köprü oltacıları + Galata lokanta müşterileri, v144'te (2i) rıhtım oltacıları, simit atan, bank amcası, çay bahçesi müşterileri, v145'te (2j) Mısır Çarşısı içi kalabalık + esnaf bitti. Kalan: (3) dilenci_2..4 çizimleri gelince tarif ekle. Test geri bildirimiyle `karakter3d.poz` açıları ayarlanır.
**F1 (eski tarif, başvuru için):** Karakterler dış platform (Gemini/Hunyuan) olmadan doğrudan oyuna girebilecek dosya olarak üretilsin. `tools/karakter_fabrikasi.py` (yalnız standart kütüphane + numpy): `data/karakterler.json`'daki tariften (boy, kilo, ten, saç/bıyık, kıyafet katmanları ve renkleri, aksesuar: kasket, başörtüsü, simit tablası, su kasası, mendil, poşet, sırt çantası, fotoğraf makinesi, tespih) **iskeletli .glb** üretir. Gövde düşük poligonlu ama yuvarlatılmış (silindir/küre/kapsül birleşimi, ~2-4k üçgen), vertex color ile boyalı (doku gerekmez), iskelet: hips, spine, chest, neck, head, upperarm/forearm/hand L-R, thigh/shin/foot L-R; her köşe tek kemiğe bağlı (rigid skin). `art/models/karakterler/<ad>.glb` olarak kaydedilir. Godot'ta `world3d/character_anim.gd` ile iskelet kemikleri koddan döndürülerek yürüme/durma/el sallama/çay içme animasyonu (`const ENABLED`). İlk parti: zabıta yedek modeli, simitçi, bakkal, teyze, öğrenci, taksici, turist, dilenci, su satan çocuk, mendil satan kadın. Konsept çizimler `art/concept/` renk/kıyafet referansı. Glb doğrulaması: Python ile glTF JSON + buffer tutarlılığını kontrol eden küçük test (`tools/glb_kontrol.py`). Yayalarda MultiMesh yerine yakındaki ~40 yaya için bu modeller (LOD: uzakta eski kutu modeller).

### FAZ 4 — İÇ MEKÂNLAR (kullanıcı kararı 02.12)
> Kullanıcı (02.12): mekânlar bitince içlerindeki etkinlikler, menüler, konuşmalar, garson/çalışanlar derinleştirilsin; o da bitince **görevlere** yoğunlaş, oyuna son halini ver (GTA 4 havası). Kredi harcayan hiçbir servis kullanılmaz.
**İ3c. Masa hayatı ince ayar (v149 sonrası, test geri bildirimiyle):** oturan zabıta şimdilik `zabita_yedek` modeliyle; oyuncunun asıl üniformalı modeli iskeletli olursa o kullanılsın. Garson gün içinde de boş masalardaki eski bardakları toplasın; ters sandalye/sabit çay bardağı çakışması görülürse `_cevir` ofseti (0,52) ayarlanır.
**İ4. Berber:** kullanıcıdan görsel bekleniyor (BEKLEYEN); gelirse aynı sistemle (`_berber`), tıraş ol (görünüm yok, enerji/itibar), dedikodu kanalı (ihbar ipucu).
**G1. Görevlere geçiş (İ3'ten sonra):** `data/missions.json` + `systems/missions.gd` gözden geçirilip bölüm bölüm GTA 4 tarzı (ara sahne konuşması, hedef işareti, başarısızlık koşulu) cilalanacak; mekân içleri görev mekânı olarak kullanılsın (kahvehanede muhbir, lokantada hijyen baskını, fırında gramaj operasyonu).

## BEKLEYEN (kullanıcı gerektirir)
- **Berber görseli (02.12):** kahvehane, çay bahçesi, lokanta, ocakbaşı, börekçi görselleri geldi (`art/referans/ic_mekan/`). Berber (perspektif + plan) gelirse İ4 başlar.
- **U6b gözlem (02.12):** ara sokaklarda statik park arabaları (street_furniture3d) ile trafik araçları üst üste biniyor mu? v116 `world3d/park_yer.gd` şeritten 27 px uzak tutuyor; görürsen ekran görüntüsü at, `CLEAR_PX` büyütülür.
- **Scooter (01.12):** kullanıcı scooter'ı kullanamadığını söyledi; v112 ile tekrar denesin, takılırsa hangi adımda (scooter bulunamıyor mu, F tepki vermiyor mu, binince hareket etmiyor mu) yazsın.
- **Taksi testi (v108-v110):** kavşakta dönerken ışığı düz yönün eksenine göre okuyabilir; 3D'de kaldırım tarafı (`vehicles.pose_of` şerit işareti) ile taksi iç mekânı/iniş tarafı ve otobüs sol kapısı doğru mu — test gözlemiyle düzeltilir.
- **Ö3c. Semt köşe/ağaç gözlemi (v104 testinden sonra):** çınar tacının balkonla iç içe geçmesi ve Moda FPS'i test geri bildirimiyle ayarlanır; gerçek Street View gelirse kavisli balkon yarıçapı ve çınar aralığı düzeltilir. Ö3 (GOZLEM.md 8 madde + Ö3b artıkları) v96–v104 arasında bitti.
- Sokak hayatı karakter çizimleri: her tipin 1. çeşidi geldi (`art/concept/dilenci_1`, `su_satan_cocuk_1`, `mendil_satan_kadin_1`, 01.12). Kullanıcı tip başına 3 çeşit daha üretecek (`_2.._4`). F1 karakter fabrikası bunları tarif olarak kullanır.
- Diğer karakter modelleri (Hunyuan3D, hy3d.tencent.ai — kullanıcının e-posta girişi lazım). Çizimler `art/concept/`.
- **Street View referansları:** kullanıcı semt başına 3-5 ekran görüntüsü alıp `art/referans/<semt>/` klasörüne koyabilir (her biri <1 MB). Yalnızca gözlem için, oyuna konmaz. **01.12: 7 semt Gemini referansı geldi (balat, cihangir, tarlabasi, moda, uskudar, eminonu, besiktas). Gerçek Street View gelirse aynı klasörlere eklenir.**
- **GitHub Models iş akışı:** `.github/workflows/model-onerileri.yml` her gün 10:40'da NPC replik önerisi üretir. İlk denemeyi kullanıcı GitHub > Actions > "Model önerileri" > **Run workflow** ile elle başlatabilir; hata verirse ekran görüntüsü at. Gemini bağlanınca aynı düzenle ikinci bir öneri iş akışı eklenecek.
- v5–v30 testi: kullanıcı F5 ile deneyip ekran görüntüsü atacak.

## BİTENLER
- v149: İ3b masa hayatı (`world3d/mekan_masa.gd` ENABLED, mekan_ici3d `masa`): boş sandalyeye E ile otur (zabita_yedek koltuk pozu, menü masadan, yürüyünce kalk, dinlenme), servis edilen siparişe göre masaya çay/fincan/tabak/şiş/semaver, kapanışta garson boş masaların sandalyelerini ters çevirir; sandalyeler tek tek düğüm.
- v148: İ3 kısmi mekân yaşamı (`world3d/mekan_yasam.gd` ENABLED, mekan_ici3d `yasam`): el kaldıran müşteri → garson aşamaları, okey (4 tur taş seç) / tavla (3 el zar) menü mini-oyunları, müdavim (Game.flags mudavim_<id>, `_fiyat`), kapanış uyarısı + çıkış, duman/buhar parçacığı, `data/mekan_lafi.json` ek replikler.
- v147: İ2 açık hava çay bahçesi (`world3d/cay_bahcesi3d.gd` BAHCE_ENABLED, mekan_ici3d alt sınıfı; world3d `mekan` bu sınıftan): kapı noktasının 220 m üstünde bahçe sahnesi + 4 km deniz düzlemi + karşı kıyı, çınar/çardak/kulübe/13 masa/ampul zinciri, çaycı, simitçi turu, 3 kedi, vapur + martı; menü, simit/ruhsat, kedi, manzara; `acik_hava` ile yağmur.
- v146: İ1 girilebilir mekânlar (`world3d/mekan_ici3d.gd` ENABLED): kahvehane/lokanta/ocakbaşı/börekçi; kapı noktasının 80 m altında kapalı oda hücresi, 2D'de binaya doğru dikdörtgen (`_cerceve`), main `_interact`/`_fits`/HUD + world3d oyuncu y/kamera/yağmur kancaları; çaycı siparişi, okey/tavla/gazete/maç, veresiye, denetimler; karakter3d yeni kipler "okey", "izgara".
- v145: F1b-2j Mısır Çarşısı içi (`world3d/carsi_ici3d.gd` `MODEL_ACIK`): ikinci yaya_model3d örneği `_ym`; `_step_walkers` basla/ciz/bitir, esnaf/çaycı sıra 1000+j "sat" kipi; dışarı çıkınca/yeniden kurulunca `hepsini_birak`.
- v144: F1b-2i rıhtım insanları: shore_life3d → `water3d.kspots`/`krev`, kopru_insan3d iki kaynağı birleştirir; tur "simit" (karakter3d "simit" kipi), "bank" (koltuk kipi, el "tespih" yeni / "cay"); rıhtım oltacısı da E menüsü.
- v143: F1b-2h köprü insanları (`world3d/kopru_insan3d.gd` ENABLED): bridge_life3d `spots` kaydı (olta/masa), uzakta MultiMesh, 32 m içinde model (`yaya_oltaci_1..3` yeni tarif), karakter3d "olta"/"masa" kipleri, balık çekme + kova, E: selam / istavrit / olta denetimi.
- v142: F1b-2g tramvay içi ince ayar (`world3d/tramvay_ici3d.gd`): B ile körüğe geç (`toggle_yer`, `_me_k` orta körükte), durakta kapı önü yolcuları iner/biner (`_slots` A/B tutucu, `KAPI_DEGIS`), `arac_yolcu3d.son_kayit`.
- v141: F3f düşmanca pazarın semtinde Amir telsiz şikâyeti + gönül alma (`world/pazar_sikayet.gd` ENABLED): Game.flags "pazar_gonul", tezgâh önünde E menüsü (çay 15 dk / alışveriş 40 ₺ / denetle), 7 günde alınmazsa Amir −1.
- v140: F1b-2f T1 tramvayının içi (`world3d/tramvay_ici3d.gd` ENABLED): modül modül kıvrılan iç mekân, körükler, karşılıklı koltuklarda model yolcular, vatman, LED, kapılar; `tram3d.hide_v` + tram_kapi3d gizleme.
- v139: F3e pazar dışı esnaf telsiz ihbarı (`world/esnaf_ihbar.gd` ENABLED): itibar ≥3 pazarın semtinde patrol.items'a ihbar nesnesi + turuncu !, müdahale → itibar +1, Amir +1.
- v138: U4c-3 metrobüs köprü seferi (`world/metrobus_aktarma.gd` ENABLED): Zincirlikuyu↔Altunizade uç peronlarında E → kararma + köprü anlatısı → karşı kesitte metrobüste; routes.json `dis4` harita çizgisi.
- v137: F3d haritada pazar itibarı halkası + "Pazar: güler yüzlü/düşmanca" yazısı (`ui/map_pins.gd` PAZAR_ITIBAR).
- v136: F1b-2e vapur çaycısı (karakter3d "tepsi" kipi, tepsi sağ elde) ve ocakçı ("cay") yeni `cayci` tarifiyle (`arac_yolcu3d.kisi`).
- v135: F3c pazar itibarının sonuçları (`world3d/pazar_itibar3d.gd` ENABLED): düşmanca pazarda esnaf seni görünce etiket asar / tartı ayarlar / kaçar (sahipsiz tezgâh → E el koyma); güler yüzlü pazarda esnaf hileli tezgâhı ihbar eder (kırmızı "!").
- v134: F1b-2d vapur salonu oturan yolcuları modelle (`vapur_salon3d._yolcu`, kutu tipi korunur: gazete/çay/telefon/teyze; `arac_yolcu3d` en_cok, ad_zorla, el_zorla; karakter3d koltuk "cay").
- v133: F1b-2c araç içi yolcular (`world3d/arac_yolcu3d.gd` ENABLED): dolmuş/otobüs/metrobüs şoförü ("dolmuscu", "otobus_soforu" yeni tarif, kip "sur"), oturanlar "koltuk" (telefon/gazete/uyu/cam), ayaktakiler "tutun"; model yoksa kutu kişi.
- v132: F1b-2b taksi içi şoför `taksici` modeli (`taksi_ici3d._sofor`, karakter3d "sur" kipi: d["dir"] direksiyon, d["bas_y"] baş); yüklenemezse eski kutu şoför.
- v131: F3b pazar tepkisi (`world3d/pazar_tepki3d.gd` ENABLED): tutanaklı tezgâh toplanır (tente y 1→0.35), esnaf "kasa"→"tasi" ile gider, müşteri dağılır; pazar başına itibar `Game.flags.pazar_itibar` (±8), karşılama/laf/çay, düşükte el sallamama; pazar3d people[5] = tezgâh sırası; karakter3d "tasi" kipi.
- v130: F1b-2 pazar3d esnaf ("sat") + müşteri/gezen ve simit arabası satıcısı (`simitci_araba` tarifi, karakter3d "it" kipi) `yaya_model3d` örnekleriyle; `ciz(..., yuru_kip, dur_kip)`, `hepsini_birak()`.
- v129: F1b-1 yakındaki ≤40 yaya iskeletli modelle (`world3d/yaya_model3d.gd` ENABLED, tarif havuzu, hız oranlı adım); karakterler.json "yayalar" 8 tip × varyant → 23 yaya_*.glb; fabrika: ters_kep, gunes_sapkasi, kapuson, kulaklik, baston, onluk, telefon, gozluk, uzun saç.
- v128: F1 karakter fabrikası: 13 iskeletli .glb (vertex color, ~2k üçgen, rigid skin), glb_kontrol, `world3d/karakter3d.gd` kod animasyonu (dur/yuru/sat/kasa/otur/cay), street_life3d yakın 10 kişi modelle (ENABLED).
- v127: F2 eski rastgele kavşak zebraları kapatıldı (`city3d.gd` `OLD_ZEBRA = false`).
- v126: F3 pazar esnafıyla yüz yüze (`world3d/pazar_esnaf3d.gd` ENABLED): tezgâh önünde HUD + E ile o tezgâhın kaydı (`pazar_panel.open_rec`), fiyat kartları (etiketsizde yok), günlük karar damgası; pazar.json +10 İstanbul esnafı.
- v125: U4c-2 Mecidiyeköy–Zincirlikuyu metrobüs kesiti (`routes.json` "mb2", `tools/metrobus_yol.py mb2`); `world/metrobus.gd` artık hat başına örnek (`path_id`), `main.metrobus` oyuncuya en yakın etkin hat (`main._mb_sec`). Kapatma: `main.gd` `MB_IKINCI_HAT`.
- v124: U6b kısmi: gece park eden binek araçlarda dörtlü (turuncu, %35) ve torpido alarm LED'i (%40) (`world3d/park_isik3d.gd` ENABLED; 90 m, en fazla 48 araç).
- v123: H12 kuzey kenarın ötesi sahte uzak şehir (`world3d/kuzey_sehir3d.gd` ENABLED): tepeler, apartman yığınları, Levent kule kümesi, gece pencereleri.
- v122: Ö7 bitti: sağ tık basılı omuz üstü odak (`world3d/odak3d.gd` ENABLED; hedef vurgusu, sol tık hedefle etkileş, Q odaktaki esnafı uyarır, kısa sağ tık = Q); pazar/tezgâh/diyalog seçenekleri `S.clickable` satırları.
- v121: Ö7 kısmi: menü (menu_panel) ve telefon (`_row`, ana ekran simgeleri) satırları fareyle seçiliyor (`ui/style.gd` `clickable`, CLICK_ROWS); menü/telefon açıkken fare serbest.
- v120: Ö6 harita modu (`ui/harita_modu.gd` ENABLED): tekerlek yakınlaştırma, sağ sürükle kaydırma, sol tık hedef (phone.waypoint → route_line + 3D işaret), 1-6 katman (map_pins show_*), semt/cadde/mekân adları zoom'a göre, yön oku, kuzey, ölçek, F ile mekân arama (Türkçe harf katlama).
- v119: Ö5e telefon Martaş uygulaması (ui/phone.gd `martas`): en yakın 6 scooter, 1-6 rezerve (5 oyun dk, `scooter_agi.rez`) + waypoint/rota, 0 iptal; rezerve scooter yeniden doğmaz, 3D'de "REZERVE" yazısı.
- v118: Ö5b-d scooter: 45 m halka + `[F] KİRALA` (scooter3d `_ring`, `_f_lab`; scooter_agi `_seen_i`), sürüş hissi `world/scooter_surus.gd` ENABLED (momentum, fren, viraj yatışı, kaldırım sarsıntısı, yaya/araç/duvar düşmesi).
- v117: Ö4-kalan: `yol_kontrol.py --yaz` uç artıkları (kalan gövde ihlali bina/kilitli → yol, 7 karo, mb1 uçları dahil); rapor 0/0/0.
- v116: Ö4c park araçlar şeride taşmıyor (`world3d/park_yer.gd` ENABLED: street_furniture3d `_park_ok` dik→paralel→motor; gece_trafik `_spot_ok` gövde + kaldırım payı karo kontrolü).
- v115: Ö4d kavşak kilidi (`world/kavsak_kilit.gd` ENABLED; vehicles.gd `kilit.check` geçit kontrolünden sonra): kavşak içinde tek cadde grubu, `_turn` sırası, MAX_HOLD adalet, acil/park hariç.
- v114: Ö4a-b cadde çakışması: `tools/yol_kontrol.py` (rapor + `--yaz`): yol/köprü köşeleri fillet R 2.5 karo (routes "kurp"), `clear_cores` (AKM, Boğa, Sultanahmet, stat tezgâhları), eğriye ≤1.2 karo BİNA/KİLİTLİ→YOL (893), SU→KÖPRÜ (249), ray/meydan kesişmesi → yol (4 yeni ışıklı kavşak); tilegen aynı koridor; arazi yeniden. İhlal 28.465 → 28.
- v113: U4c-1 harita kuzeye büyüdü: Şişli (Mecidiyeköy + Zincirlikuyu-Esentepe; zones/semtler rect [940..1150, 12..112], stil 1), yol11 Büyükdere, yol12 Barbaros, yol13 Halaskargazi; `tools/harita_genislet.py` (dikdörtgen + `YOLLAR` koridoru aktarımı, arazi yeniden), arazi_uret iki tepe + seyir 8; `world3d/gokdelen3d.gd` (Safir Kulesi, İkiz Kule; `Game.set_solids("gokdelen")`), semtler `plaza_kat` (buildings3d `_floors`), venues 361-374; tilegen doğrudan .json bölge yolu kabul eder.
- v111: Ö1b scooter: M haritasında çevredeki scooter'lar (`map_pins.SCOOTER_PINS`, main `_layout_map`), "senin scooter'ın" 45 oyun dk kalıcı + 3D işaret (`scooter_agi.MINE_KEEP`, `_update_mine`, `mine()`; scooter3d `_mine_lab`), kask seçimi menüsü + kasksız ceza + 3D kask (`KASK`, `_rent`, scooter3d `_helmet`).
- v110: Ö2e sokakta durdurulan trafik taksisi binince hattında ≥250 m uzağa alınıp serbest bırakılır (`taksi_surus._send_far`; silinmez çünkü araç türü dizi sırasına bağlı).
- v109: Ö2d taksi kırmızıda durur (`taksi_surus._light_stop`: fren mesafesi içinde 2 m adımla `lights.must_stop`, ×3 hızda mesafe ×3; sarıda hızlıysa geçer, ışıkta bekleme sollama sayılmaz) + otobüs içi sol orta kapı (`otobus_ici3d.gd` LEFT_DOOR, `_stop_face` = otobus_kapi3d face hesabı, `_left_segs`).
- v108: Ö2c taksi gerçekten gidiyor + taksi içi (`world/taksi_surus.gd` ENABLED: state 5, A* rota `world/taksi_arama.gd` (cadde 1/ray 1,6/sokak 2,5/meydan 3,5; kare başına 5 ms; RDP sadeleştirme + 3,5 m pah `taksi_rota._shape`), viraj/varış/öndeki araç freni, sollama, taksimetre (km + bekleme), E menüsü (×3 hız, in, uyuyakal), yol yoksa eski ekran; `world3d/taksi_ici3d.gd` ENABLED: arka koltuk kamerası, taksimetre/radyo/navigasyon Label3D, atkı, tespih, dönen direksiyon ve şoför başı). Sokakta durdurulan taksi yolculukta gizli bekletilir (`taksi.hidden_vehicle`).
- v107: ACİL tramvay/vapur binalardan geçiyordu (`tools/ray_yol.py --yaz` tek sefer: ray1/6/7 + vapur köşeleri fillet (Bezier, T1 R 3.5 karo), simge yapı köşesi iç tarafa `avoid_landmarks`, koridor karo merkezi eğriye ≤1.6 karo → BUILD→PLAZA, eğrinin geçtiği karolar RAIL; routes "kurp": true bayrağı; tilegen aynı koridoru çizer; arazi_uret yeniden. 3D: `world3d/tramvay3d.gd` ENABLED 4 modül + 3 körük, `span_xf/module_xf/body_point`, `hide_v`; world3d "tram" MultiMesh gizli; tram_kapi3d modül kökleri; `world3d/ray3d.gd` ENABLED raylar path üstünde (ray1 ±14 px çift hat), city3d karo rayı kapalı; vehicles ray1 lane 14; tramvay.gd PLAT_OFF 1.5, inişte önce sağ. `data/arac_ici.json` + `world3d/arac_ici.gd` iç mekân kancası). Kök neden: (1) ray 1 karo genişlikte çizilmiş, PIL çizgisi oyundaki hattan yarım karo kayık → hat karo sınırında, yarısı binada; (2) 30 m tek parça gövde kurpta dönmüyordu; (3) 3D raylar karo başına düz çubuktu.
- v106: Ö2c metrobüs içi (`world3d/metrobus_ici3d.gd` ENABLED): dönen körük + döner tabla, kalabalık, perona göre kapı, LED, anons; metrobus_kapi3d siluetleri binilen araçta gizli.
- v105: Ö0 bakış açısı (`world3d/bakis3d.gd` ENABLED; C tuşu): 1. kişi (yürüyüş/scooter + sürücü gözü), sinematik (4 çekim, 10-20 sn), 0.4 sn karartma.
- v104: Ö3b köşe artıkları (`world3d/kose3d.gd` ENABLED): Moda/Beşiktaş kavisli köşe balkonu, Üsküdar köşe cumbası, çınar sırası, mavi branda tezgâh (semtler.json `kavisli_kose`, `cinar`, `branda`).
- v103: Ö3-8 Eminönü çarşı zemin katı (`world3d/carsi3d.gd` ENABLED; semtler.json `carsi`). GOZLEM.md 8 maddenin hepsi uygulandı.
- v102: Ö3-7 Üsküdar ahşap evi (`world3d/ahsap_ev3d.gd` ENABLED + city.gdshader `wood`; semtler.json `ahsap_ev` 0.85 iki Üsküdar kaydında). Köşeyi kesen köşe cumbası yapılmadı.
- v101: Ö3-6 Beşiktaş kapalı cam balkon (`world3d/kapali_balkon3d.gd` ENABLED; semtler.json `kapali_balkon`: besiktas 0.6, bahariye 0.45). Kalan Beşiktaş ayrıntıları (köşede yuvarlak balkon dizisi, mavi branda tezgâh) yapılmadı.
- v100: Ö3-5 Kadıköy/Moda apartmanı (`world3d/moda3d.gd` ENABLED + city.gdshader `moda`; semtler.json `moda_cephe`). Çınar sırası ve köşede kavisli balkon yapılmadı → Ö3 notuna eklendi.
- v99: Ö3-4 Tarlabaşı yıpranması (`world3d/yipranma3d.gd` ENABLED + city.gdshader `worn_wall`; semtler.json `yipranma`: tarlabasi 0.9, kasimpasa 0.45).
- v98: Ö3-3 Beyoğlu taş apartmanı (`world3d/tas_apartman3d.gd` ENABLED: `_stone` → `TA.floors/lightwells/corner/crown`).
- v97: Ö3-2 sokak babaları (`world3d/babalar3d.gd` ENABLED, street_furniture3d `strip` sonunda `BB.strip`; `kind` artık if dışında tanımlı). Çarpışma kaydı yok.
- v96: Ö3-1 Balat cumbası (`world3d/cumba3d.gd` ENABLED: buildings3d `_old` → `CB.plan/ground/bands/cumba`, palet `CB.wall_color`, `CB.apt_brackets`). GOZLEM.md sırası: sıradaki 2. madde (babalar).
- v95: Ö2b otobüs içi (`world3d/otobus_ici3d.gd` ENABLED, w3d.otobus_ici; dolmus_ici kancaları + otobus_kapi3d binilen otobüsü atlar; LED `oh._next_stop`/`_req`; kalabalık `Game.hour` 7-10, 17-20; ayaktakiler ivme `_lean`). Taksi/metrobüs içi Ö2c'ye.
- v94: Ö2 dolmuş içi (`world3d/dolmus_ici3d.gd` ENABLED, w3d.dolmus_ici: `_xf` = world3d araç çerçevesi (p3 + TR.tilt), `cam_on/camera(cam)` world3d `_update_camera` kaput kamerasından sonra, `hidden_vehicle` `_update_vehicles`; main V tuşu `toggle_cam`; yaw dolmuş dönüşüyle `_prev_vy` farkı kadar döner, pitch 0.55 merkezli; para animasyonu 6 noktalı yol 3.6 sn).
- v93: Ö1 kiralık scooter ağı (`world/scooter_agi.gd` ENABLED: static `parked` N=32 {p,yaw,brand,charge,st 0/1/2,gull}, kaldırım şeridi 16.5-20 px + ulasim/scooter mekânı kümeleri, `forbidden()` ray/köprü/cadde ortası/geçit/durak, `toggle(force)` main `_toggle_scooter(force)` üzerinden, `speed_factor` main `_move`, `cancel` bölüm geçişi; ikili binen gençler `_plan` simitçi şeridi + E menüsü; `world3d/scooter3d.gd` ENABLED: marka başına MultiMesh, martı, Label3D, sürülen model player_root çocuğu + gece SpotLight; phone_map_app `SA.nearest_free`). Kalan: büyük haritada (M) scooter noktaları yok.
- v92: U3m-b Haliç tipi vapur (`world3d/halic_vapur3d.gd` ENABLED: pruva ucu etrafında KX 0.86 × KZ 0.74 yatay ölçek `xf/ship_xf`, plan koordinatları değişmez; world3d tür "halic_vapur" + HV.mesh; vapur3d slot kökü, place_player, martı `plan_z`; vapur_salon3d `_ship_xf`; vehicles paths "halic").
- v91: U6b gece park (`world/gece_trafik.gd` ENABLED: `park_frac(saat)` en çok %45, araç başına sabit `_roll`; `_spot_ok` yan yol/geçit/durak/aralık; vehicles.gd `park` bayrağı → blocked + KERB_PULL, gap döngüsü atlar, korna yok, position_of kaldırım; vehicle.gdshader INSTANCE_CUSTOM.a 0.5-0.85 far sönük; street_life atlar) + main `_drive` türe göre çarpışma yarıçapı.
- v90: U4c durakta biniş (`world/durak_binis.gd` ENABLED: v67 durakları FLIFE.stops'a 4 alanlı ayna, 25 m içindeki sokak durakları `FLIFE.v67_of` ile bağlı → v44 atlar; araç "bus_at"+"hold" kenarında `flife.board_stop` ön kapıya, hold en uzak yolcuya göre +≤9 sn; `FLIFE.gen` reset sayacı).
- v89: U4c-e otobüs kapıları (`world3d/otobus_kapi3d.gd` ENABLED, w3d çocuğu: BUS_SRC araçlarına 3 havuz yolcu/lamba/kapı katmanı, `bus_at` durağın `p` noktasına göre yan, inen yolcu MultiMesh 8 kişi; araca `uid` anahtarı yazar).
- v88: U6b simitçi arabaları (`world/simit_arabasi.gd` ENABLED: kaldırım şeridi karo/yan/yön durum makinesi `_plan` — düz, iç köşe, dış köşe, geri dönüş; PT.build(7) MultiMesh simitçi; E menüsü al/ruhsat; gündüz 06-21).
- v87: U4c-b üst geçitte yürüme (`world/ust_gecit.gd` ENABLED: istasyon yerel bantları yan merdiven/döşeme/orta merdiven, main `_fits` kancası, world3d `lift()` + `cam_fix`, turnike `paid`, `deck_props` metrobus `_build_station`'dan; dolmus `ignore_focus` + `ust_gecit.on`; başarım `ust_gecit_10`).
- v86: U5c BiTaksim uygulaması (phone `home_page`/PAGE=9, 0 sayfa çevirir; `taxi_info` = taksi.app_info; `_render_bitaksim/_bitaksim_key`) + yol ağında geliş (`world/taksi_rota.gd` ENABLED: karo BFS 7-14, köşe pahı, sağ şerit; taksi `_route/_rlen/_rs`).
- v85: U6b acil araçlar (`world/acil_arac.gd` ENABLED: `yield_for` vehicles.gd her kare, acil pull −0.6, önündekiler 260 px içinde pull 1 + dur, acil ışık ve kuyruk atlar; hi-lo siren AudioStreamPlayer; `v["acil"]` arac_cesit.pick koyar).
- v84: U6 araç çeşitliliği (`world3d/arac_cesit.gd` ENABLED; world3d `_vehicle_kind` taksi kontrolünden sonra `AC.pick` (h/13 %100), VEH_KINDS +6, `meshes.merge(AC.meshes())`; vehicle.gdshader köşe alfası 0.9 = çakar; hız çarpanı `v["ac_sp"]` ile bir kez). Kalan: U6b.
- v83: U4c-a/d metrobüs yolcu siluetleri, perona bakan kapılar, peron kalabalığı (`world3d/metrobus_kapi3d.gd` ENABLED; metrobus `_st/_key/_pi/_plat_i` okunur; istasyon çerçevesi `_station_xf` = metrobus `_build_station`). Kalan: U4c b, c, e.
- v82: U3m-c Yemiş kuruyemiş menüsü (`world/kuruyemis.gd` ENABLED; pier + yerel tezgâh merkezi) + U5c taksi kaldırıma yanaşma (vehicles "kerb" → pull KERB_PULL; `taksi_el.KERB`).
- v81: U3m-a Haliç Metro Köprüsü (`world3d/halic_metro3d.gd` ENABLED; ray2 su geçişi otomatik; tilegen M2 BRIDGE basmıyor, 7 sahipsiz karo su). Kalan: U3m b, c.
- v80: U4b metrobüs (`world/metrobus.gd` ENABLED; routes `mb1` k="metrobus" + duraklar, `tools/metrobus_yol.py` karo yaması; vehicles METROBUS_SRC + "mb" araç şeritleri; VM.metrobus; city3d `MBX.in_corridor`). Kalan: U4c.
- v79: U5b sokakta taksiye el kaldırma (`world/taksi_el.gd` ENABLED, `taksi.gd` `el`/`quote`/`street_offer`/`_offer_menu`; taksi.key_e/hud_prompt state 0'da el'e sorar). Kalan: U5c.
- v78: U3j Haliç hattı (`land.png` Unkapanı kara dili su; venues 356-360 + "pier" `tools/iskele_yerlestir.py`; `world3d/halic_iskele3d.gd` ENABLED; routes vapur9-12 "halic"; `vapur_hatti.HALIC` halic_anlar + `_aktarma`).
- v77: U3l çarşı köşe nişi çay ocağı (`carsi_ici3d._tea_nooks`: kesiksiz iç karonun iç olmayan köşegen çeyreği, `_blocks` ile katı tezgâh, `_shops` k=5 → `_tea_menu`).
- v76: U3k çarşı kalabalığı (`carsi_ici3d.gd` `_make_crowd/_step_walkers`: PT.build tipleri, karo komşuluğu `_adj` ortak kenar noktasından iki bacaklı yürüyüş, CROWD=26; esnaf SELLER_VAR=7 MultiMesh). Kalan: U3l köşe nişi.
- v75: U3i `world3d/carsi_ici3d.gd` (ENABLED; eminonu3d `bz_tiles/bz_gate_*/bz_node` verisinden iç koridor, `fits()` main `_fits`'e, `floor_y` world3d `_update_player`'a, `cam_fix` `_update_camera`'ya bağlı; dükkân menüsü tadım/alışveriş/etiket denetimi) + eminonu3d tekneye E sipariş (`key_e/hud_prompt`) + achievements `guvercin_10/50`. Kalan: U3j Yemiş iskelesi, U3k çarşı kalabalığı.
- v74: U3h güvercin yemi (`guvercin3d.key_e/hud_prompt`, main `_interact` dolmuş öncesi + HUD boşsa; site "feed"/"fp" 15 sn toplanma, ürkme kapalı; `w3d.guvercin` üye oldu). Kalan: U3i.
- v73: U3g `world3d/eminonu3d.gd` (Mısır Çarşısı: `landmark_polys` → LANDMARK taban, taşma doldurma ile karo başına kubbeli kütle + dış cephe; balık-ekmek tekneleri yalpalama + CPUParticles duman, rıhtım masaları). `tools/tilegen.py` bölge `landmark_polys`. Kalan: U3h etkileşimler.
- v72: U3f Eminönü meydanı (`tools/tilegen.py` bölge `plazas` çokgenleri → PLAZA; land.png kıyı 4-8 karo geri dolduruldu; venues 354 Yeni Camii, 355 Mısır Çarşısı; iskele 20 yeni kıyıda) + `world3d/guvercin3d.gd` (cami/meydan güvercin sürüleri, ürkme-tur-konma, yemci tezgâhı). Kalan: U3g.
- v71: U3e vapur salonu (`world3d/vapur_salon3d.gd` ENABLED + `vapur_hatti.SALON`, `SALON_Y`; `deck_h(x, z, cy)` çok katlı; world3d `cam_fix`/`hidden_vehicle` kancaları; çay ocağı, tost, 6 oturma yeri). Kalan: salonda NPC replikleri, gece salon ışığı dışarıdan pencerelerde görünmüyor (gövde camı sabit renk).
- v70: U3d Haliç ağzı (`tools/kaynak/land.png` iki oyuk: Galata altı + Tophane önü şeridi; tilegen/arazi_uret/vapur_rota yeniden), Eminönü İskelesi (20) ve Atakan (279) kıyıya, `vapur7` Eminönü–Kadıköy, `vapur8` Eminönü–Üsküdar, `vapur6` Sirkeci ucu Sirkeci'ye; `bridge_life3d` Galata kümesi `kopru1` ortasından. Kalan: U3e salon, U3f Eminönü meydanı.
- v69: U5 BiTaksim (`world/taksi.gd`): telefon Harita + T ile çağırma, taksinin gelişi, pazarlık menüsü, taksi içi yolculuk ekranı. Kalan: U5b sokakta el kaldırma.
- v68: U3c araba vapuru Harem–Sirkeci (`vapur6` "araba", `VM.car_ferry`, `vapur_hatti` with_car/car_boat/CAR_FERRY), araçla binip inme. Kalan: U3d (Eminönü suyu, salon içi).
- v67: U4 cadde otobüs durakları + binilebilir otobüs (`world/otobus_hatti.gd`), otobüsler durakta duruyor, durak isteği; dolmuş yavaşlayarak yanaşıyor. Kalan: U4b metrobüs.
- v66: U3b vapur güvertesinde yürüme (`vapur_hatti.deck_move/deck_h`, `DECK_WALK`), kıç→üst güverte merdiveni, banka oturma (enerji), kemancı üst güvertede, yere göre E menüsü; Karaköy/Kadıköy/Beşiktaş iskele mekânları kıyıya taşındı. Kalan: U3c (araba vapuru, Eminönü suyu, salon içi).
- v65: U4a dolmuş (`world/dolmus.gd`: yaklaşan DOLMUS_SRC aracına E ile el kaldırma, vehicles "hold" ile durma, oyuncu gizli yolculuk, E "İnecek var!"; `vehicles.ignore_focus` dolmuştayken araçlar oyuncu için durmaz; main `_interact` sonunda, HUD başka yazı yoksa).
- v64: U3 vapur (`tools/vapur_rota.py` su rotaları + routes "uc/uc_ad/inis", `world/vapur_hatti.gd` iskelede yanaşma/kalkış manevrası + binme + güverte menüsü, `world3d/vapur3d.gd` yüzer iskele, güverte, martılar; vehicles.pose_of "face"). Kalan: vapurda yürünemiyor (oyuncu kıç güvertesinde sabit), iskele mekânları kıyıdan uzak.
- v63: U2 yer altı hat girişleri ve tünel geçiş ekranı (`world3d/metro_giris3d.gd`, main `_open_transit` → `ride`). Kalan: istasyon içi (peron, yürüyen merdiven) gerçek iniş yok — ekranla geçiliyor.
- v62: U1b T1 durak mekânları raya taşındı (tilegen), `world3d/tram_kapi3d.gd` yolcu siluetleri + durakta açılan kapılar.
- v61: H6c Antalya falezi (`tools/arazi_uret.py` CLIFF + `kaide3d.cliff/_rock_face/cliff_rail`, shader traverten deseni).
- v60: H6c istinat kaidesi (`world3d/kaide3d.gd`: parsel başına sabit taban UV2 ile shader'a, moloz taş kaide, giriş basamakları, kalkan duvarı/tabela taban uyumu).
- v59: H6c yokuşta hız (`terrain3d.walk_factor` main yürüyüşünde, `grade_px` player_car sürüşünde; `SLOPE_SPEED`).
- v58: H6c seyir terasları (`world3d/seyir3d.gd`; yerler `tools/arazi_uret.py` → `<bölge>/seyir.json`; yaklaşınca manzara anı).
- v57: H6d Bodrum, Antalya, Adana yükseklik haritaları (`tools/arazi_uret.py <bölge>`; kenar 25 karoda merdiven yok).
- v56: H6b arazi ve yokuşlar (`world3d/terrain3d.gd` + `data/height.png` ← `tools/arazi_uret.py`; city.gdshader köşe yükseltme, `p3()` ve katman katman `TR.at`, araç yunuslama, merdivenli yaya sokakları, simge terasları, kıyı/iskele/köprü 0 m).
- v55: U1 binilebilir T1 (`world/tramvay.gd`: ray1 duraklara izdüşüm, `vehicles.gd` "hold" ile 7 sn durak bekleme, peronda E ile bekle-bin, yolculukta oyuncu gizli + kamera tramvayda, durakta E ile in; 3D peron + turnike + tabela; main `_open_transit` menü satırı).
- v54: H10d Üsküdar simgeleri (venues 351 Üsküdar İskelesi, 352 Mihrimah Sultan Camii — iki minare tek şerefe, 353 Kız Kulesi — `landmark_detail3d.maiden_tower`, fener "keep"); tilegen yeniden çalıştırıldı (62 karo, yalnız Üsküdar).
- v53: H10c esnaf tabelaları (`world3d/esnaf_tabela3d.gd`, facade_life3d.side'dan; semt `tabela` çarpanı semt3d'ye eklendi; yazılar parsels3d.ads → Label3D, girişte 6./7. alan = görünürlük/shaded). Üsküdar (2 dikdörtgen) ve Yamaçtepe semt tabloları (alan zaten yapılıydı, tilegen gerekmedi).
- v52: H9b köprü ve iskele hayatı (`world3d/bridge_life3d.gd`: Eminönü–Karaköy iskelelerinin ortasına en yakın köprü kümesi iki katlı — alt kat balık lokantaları, üst kat oltacı + fener; diğer köprülerde oltacı ve fener; `landmark_detail3d`: iskele önü turnike + simitçi `PIER_FRONT`, cami avlusu en açık yöne `ORIENT`).
- v51: H11b bölgesel cephe (`world3d/region_facade3d.gd`: Bodrum pancur + begonvil, Adana balkon gölgelik bezi + sık klima, Antalya otel cam korkuluk; facade_life3d'den çağrılır). Antalya otel havuzu yapılmadı (parsel/avlu verisi yok).
- v50: H10b semt adı (`ui/semt_adi.gd`: semte girince sağ altta ad + not, 30 sn tekrar engeli).
- v49: H11 Antalya (8), Bodrum (9), Adana (9) semt tabloları `data/semtler.json`'da (yeni paletler: beyaz, otel, tas_ev, adana).
- v48: H10 semt kimlikleri (`data/semtler.json` 23 semt + `world3d/semt3d.gd`; buildings3d `_pick`/`_floors`/duvar paleti semt tablosunu kullanır).
- v47: H9 simge yapılar (`world3d/landmark_detail3d.gd`: selatin camisi + avlu + şadırvan + şerefeli minare, Galata Kulesi, oyun saatini gösteren saat kulesi, vapur iskelesi binası, saray cephesi; `landmarks._merge` renk başına birleştirme).
- v46: H8b gece ayrıntısı (`world3d/night_detail3d.gd`: vitrin ışığı lekesi, neon titremesi, simge yapılara projektör; refüj direklerine ışık havuzu `atmosphere3d.MED_LIGHTS` + `medians3d.lamps`). (H6c gereksiz çıktı: simge yapılar zaten bütün haritada çiziliyor.)
- v45: H6a uzak şehir silueti (`world3d/far_city3d.gd` + `far_city.gdshader`: bütün harita kaba LOD, yakın alan shader'da atılır, gece saate göre pencere ışığı, sis 0.0026).
- v44: H5c konteyner denetimi (`world/cop_denetimi.gd`: taşan çöp / moloz / eski eşya yığınları + E menüsü) ve durağa yanaşan otobüs (`world/durak_otobusu.gd`: bekleyenler biner, trafik arkasında bekler; `vehicles.obstacles`).
- v43: H7b kıyı hayatı (`world3d/shore_life3d.gd`: oltacı + kova, simit atan yolcu + martılar, bank + amca, çay bahçesi, uzak tanker/şilep, vapur köpük izi).
- v42: H5b sokak eşyası etkileşimi (`world/furniture_life.gd`: katı eşyalar Game "esya" kapsülleri, kedi/köpek sevme + miyav, durakta bekleyen yayalar).
- v41: H4c refüj çarpışması (`Game.set_solids`/`solid_at` kapsül ızgarası; medians3d `SOLID`; main._fits + player_car._fits_at).
- v40: H1c parsel ince ayarı (`parcels3d.gd`: 3 karoluk geniş apartman + ortada giriş, köşe dükkânı sütun + cam kapı, taş binada köşegen korniş; köşede boru/kablo/tente düzeltmesi).
- v39: H8 atmosfer ve ışık (`world3d/atmosphere3d.gd`: ACES + renk düzeltme, sabah/akşam altın saat, gece en yakın lambalara OmniLight havuzu, Esc → G grafik kalitesi Düşük/Orta/Yüksek: glow, SSAO, FXAA/MSAA, gölge mesafesi).
- v38: H7 su ve kıyı (`world3d/water3d.gd` + `water.gdshader` + `gull.gdshader`: dalgalı deniz, kıyı köpüğü, gece yansıması, granit rıhtım + baba + usturmaça + halat, sallanan balıkçı tekneleri, martılar).
- v37: H5 sokak mobilyası (`world3d/street_furniture3d.gd` + `data/sokak_esyasi.json`: konteyner, beton direk + kablo, durak, büfe, ATM, çay ocağı, bariyer, park araba/motor, kedi, köpek, mama kabı).
- v36: H4b refüj ve rampalar (`world3d/medians3d.gd`: yol çizgisi ortasında siyah-sarı/granit bordürlü refüj, kireçli ağaç, çift kollu direk, şimşir; kaldırım ucu rampası + sarı kabartmalı yüzey, köşede kaldırım dönüşü).
- v35: H1b bina parselleri (`world3d/parcels3d.gd`: 2 karoluk parsel birleştirme + mahyalı kırma çatı, köşe pahı + üçgen köşe balkonu, kalkan duvarına boyalı parodi reklam `data/duvar_reklamlari.json`).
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
- v34: H4 sokak zemini (`world3d/street_ground3d.gd`: arnavut kaldırımı, granit bordür, rögar, yağmur ızgarası, park çizgileri) + gece parlayan zemin/ağaç hatası.
- v33: H3 malzeme dokuları (`world3d/doku3d.gd` + `tools/doku_uret.py`: sıva, kesme taş, pencere altı kir izi, grafiti/afiş, asfalt çatlak/yama).
- v32: H2 cephe hayatı (`world3d/facade_life3d.gd`: klima, çiçeklik, tente, apartman girişi + kapı numarası, balkon saksı/çamaşır, sokak üstü kablo ve çamaşır ipi, gece kepenk).
- v31: H1 tipolojili binalar (`world3d/buildings3d.gd`: apartman cumba/balkon, Balat eski ev çıkma + beşik çatı, Beyoğlu taş apartman korniş + Fransız balkon, kaçak kat filiz demiri, plaza cam cephe, kalkan duvarı).

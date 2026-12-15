# Sürüm Notları

En yeni sürüm en üstte. "test bekliyor" = kullanıcı henüz Godot'ta denemedi.

## v483 — 15.12.2026 (test bekliyor)
- Düz çatılı apartmanların yaklaşık yarısında geri çekilmiş bir çatı katı var: cepheden 1,8 m içeride, pencereli, önünde teras. Çatı silueti artık tek düze kutu değil.
- Çatı katlı binada çatıda depo ve güneş paneli yok (teras temiz); kombi bacaları parapet kenarında kalır.
- Riskler: çok girintili binada çatı katı parçalı görünebilir; kamera çarpışması çatı katını bilmiyor (havadan kamera içinden geçebilir).
- Kapatma: `world3d/bina_kimlik3d.gd` CATI_KATI = false.

## v482 — 15.12.2026 (test bekliyor)
- Dükkân camlarının ardında artık dükkânın içi görünüyor: raflı market (rengârenk paketler), askılı giyim, ahşap lambrili kafe ya da beyaz raflı eczane; arkada tezgâh.
- Tavan lambaları gündüz de yanar; gece vitrin ışığı içerinin yüzeylerine göre parlar.
- Vitrinler alüminyum doğramalı, cam gökyüzünü yansıtır. 120 m ötesinde eski düz vitrin çizilir.
- Kapatma: `world3d/derin_pencere3d.gd` ENABLED = false (pencere ve vitrin birlikte kapanır).

## v481 — 15.12.2026 (test bekliyor)
- Gündüz güneş daha güçlü, gök ışığı daha zayıf: güneşli cepheler sıcak ve parlak, gölgeler daha derin ve serin. Görüntü eskisi kadar düz ve soluk değil.
- Gök tepesi daha koyu mavi; orta mesafedeki pus inceldi (şehrin kenarı yine göğe erir).
- Meydan, rıhtım ve taş döşeme biraz koyulaştı, güçlü güneşte bembeyaz kalmasın diye. Gece ve mekân içinde değişiklik yok.
- Riskler: sabah ve akşam güneşi daha parlak; gölgeler fazla karanlık gelirse `ORTAM_K` yükseltilir.
- Kapatma: `world3d/isik_dengesi3d.gd` ENABLED = false (pus eğrisi `berrak_hava3d.gd` EGRI = 1.3).

## v480 — 15.12.2026 (test bekliyor)
- Pencereler artık cepheye boyanmış mavi dikdörtgen değil: duvarın içine girintili. Bakış açısına göre yan pervaz, lento altı ve denizlik görünür.
- Camın ardında oda var: arka duvar, yan duvarlar, tavan, parke ya da karo; bazı odalarda kanepe, tablo, gardırop. Kimi pencerede tül, yan perde ya da yarı inik stor. Gündüz içerisi dışarıdan karanlık görünür, gece yanan odada tavan ve duvar farklı parlar.
- Doğrama binaya göre beyaz PVC, ahşap ya da antrasit; cam gökyüzünü yansıtır (Ultra'da karşı cepheyi de).
- Her binanın kendi pencere aralığı (1,5 / 2 / 3 m) ve cephe tonu var (krem, aşı boyası, açık gri, toz pembe, açık sarı, adaçayı). 150 m ötesinde eski düz pencere çizilir.
- Kapatma: `world3d/derin_pencere3d.gd` ENABLED = false (v479 düz pencereler).

## v479 — 15.12.2026 (test bekliyor)
- Gerçek İstanbul haritasında her bina artık tek parça: OSM'deki bir binanın bütün 6 m karoları aynı tipi, rengi, kat sayısını ve tabanı alır. Eskiden her karo ayrı bina gibi çiziliyordu; çatı çizgisi her 6 m'de kırılıyor, renkler yamalı görünüyordu ("piksel" görünümün asıl sebebi).
- Kırma çatılı binalarda çatı bütün binayı tek parça örter (mahya, kırma, dere), saçak taşar, altı gölgeli, alın tahtası var. Eskiden her karoya ayrı küçük piramit oturuyordu.
- Binanın tek giriş kapısı sokağa bakan cephenin ortasında; eskiden her 6 m'de bir kapı vardı.
- Kiremitler daha küçük sıralı, kiremit başına ton farkı var; uzakta desen titremesin diye söner. Bacalar yeni çatının üstüne oturur.
- Riskler: büyük binalar yokuşta tek tabanla kalkar, alçak ucunda kaide görünebilir; çapraz sokaklarda bina kenarları hâlâ 6 m'lik basamaklı.
- Kapatma: `world3d/bina_kimlik3d.gd` ENABLED = false (v478 karo başına bina).

## v478 — 15.12.2026 (test bekliyor)
- Mekân içinde (kafe, lokanta, çay bahçesi...) bir müşterinin yanında E artık küçük bir menü açar: sohbet et, hal hatır sor, mekânı sor (ruhsat/temizlik/fiyat), şaka yap.
- Müşteri seçtiğin tona göre cevap verir (balonda ve bildirimde); bazı cevaplar mekânın adını anar.
- Etkisi mekân başına günde bir kez: kibar vicdan +1, görev sorusu amir +1 / esnaf -1, şaka esnaf +1. Aynı gün tekrar sorarsan "bugün açtın" der.
- Kapatma: `systems/ic_sohbet_secim.gd` ENABLED = false (eski tek satırlık sohbet).

## v477 — 15.12.2026 (test bekliyor)
- Kiliselerin yan pencereleri ve batı cephesindeki gül pencere artık vitray: kurşun çubuklarla ayrılmış yakut, kobalt, kehribar, zümrüt cam parçaları.
- Gündüz dışarıdan koyu ve parlak görünür (gerçekte de öyledir); akşam 18.30'dan sonra içerideki ışıkla renkli yanar, sabah söner.
- Uzaktan bakınca desen tek renge yumuşar (titreşme olmasın diye).
- Kapatma: `world3d/kilise3d.gd` VITRAY_ON = false (düz koyu cam).

## v476 — 15.12.2026 (test bekliyor)
- Erkek berberlerinin sokak cephesinde, kapının yanında duvara kollu, dönen kırmızı-beyaz-mavi berber direği var (kuaförlerde yok).
- Direk cam kılıflı gibi parlar, hafif içten aydınlıktır; akşam sokağın ucundan seçilir. 80 m ötede çizilmez.
- Riskler: direğin konumu kapı yönüne göre hesaplanıyor; bazı köşe dükkânlarda kapının öbür yanına düşebilir.
- Kapatma: `world3d/ic_sablon/berber_ici3d.gd` DIREK = false.

## v475 — 15.12.2026 (test bekliyor)
- Otururken Q ile çay söyleyebilirsin. Çay bahçesinde garson 12-20 saniyede getirir (20 ₺, enerji +3).
- Park, cami ya da durak bankındaysan seyyar çaycıya seslenirsin: gündüz çoğu zaman duyar (15 ₺); gece ya da şanssızsan bir güvercin bakar sadece.
- Çay gelince parası yetmezse çaycı veresiye bırakır, vicdan -1. Üçüncü çaydan sonra garson "demlik ayıralım mı?" der.
- Kapatma: `systems/oturma.gd` CAY = false (yalnız çay), ENABLED = false (oturmanın tamamı).

## v474 — 15.12.2026 (test bekliyor)
- Kiliselerin kiremit çatıları artık düz turuncu değil: sıra sıra alaturka kiremit, kiremit başına farklı ton, bindirme gölgesi, oluklarda kir, yer yer yosun.
- Sıvalı kiliseler (Kumkapı Meryem Ana, Panayia İsodion, Ermeni kiliseleri...) kesme taş gibi görünmüyor; kireç badana: dipte nem, yağmur izi, yer yer kavlamış sıva. Her kilisenin sıva tonu biraz farklı.
- Yakından bakınca kiremit oluklarında kabartma var (ışık oluklara göre düşer).
- Kapatma: `world3d/cami_malzeme.gd` KILISE_MALZEME = false (v455 görünümü).

## v473 — 15.12.2026 (test bekliyor)
- Esnafla konuşmanın (Q) sonucu artık mahallede duyuluyor: 15 m içindeki en çok 3 yaya dönüp bakar, biri yorum yapar.
- Sert konuşursan ya da el koyarsan homurdanırlar ("Bu kadar bağırmaya gerek var mıydı?"), şaka yaparsan gülerler, kibar ya da rüşvete kapalı konuşursan takdir ederler.
- İkramı alıp göz yumarsan fısıldaşırlar: "Gördün mü? Çayı aldı, gitti."
- Kapatma: `systems/yaya_tepki.gd` ENABLED = false.

## v472 — 15.12.2026 (test bekliyor)
- Simitçi arabasında iki yeni seçenek: "Simit al, cebe koy" ve "Açma al, cebe koy". Hemen yemek zorunda değilsin; envantere girer (en çok 3 simit, 2 açma).
- I envanterinde simit/açmayı sonra yiyebilir (enerji) ya da yakındaki birine verebilirsin; ikisinin de kendi teşekkür sözü var.
- Cep doluysa para alınmaz, simitçi "önce onları ye" der.
- Kapatma: `systems/envanter.gd` ENABLED = false (seçenekler de kaybolur).

## v471 — 15.12.2026 (test bekliyor)
- Dolapdere'deki Panayia Evangelistria Kilisesi gerçek ölçüsüyle (29,5 x 17 m): yüksek kasnaklı kubbe, batı köşelerinde iki sivri külahlı çan kulesi, taş cephe.
- Kalyoncukulluğu'ndaki Aya Konstantin ve Eleni Kilisesi: kubbeli, iki çan kuleli, yüksek duvarlı avlu içinde.
- Galatasaray Balık Pazarı'nın arkasındaki Panayia İsodion Kilisesi: kubbesiz uzun bazilika, tek çan kulesi.
- Riskler: Evangelistria dışındaki ölçüler kaynakta yok, bina izinden tahmini; kule ve kubbe yükseklikleri tahmini.
- Kapatma: `world3d/kilise3d.gd` ENABLED = false.

## v470 — 14.12.2026 (test bekliyor)
- Taksim'deki Aya Triada Kilisesi gerçek yerinde: yüksek kasnaklı kubbe (12 pencere), giriş cephesinin iki yanında çinko kubbeli iki çan kulesi, kesme taş.
- İstiklal'deki Sent Antuan Kilisesi: kırmızı tuğla, taş bantlı, 50 m'lik nef ve batıda yüksek çan kulesi; caddeden apartmanların arasından görünür.
- Kumkapı Panayia Elpida Kilisesi: kubbeli, iki çan kuleli taş kilise, meyhanelerin hemen arkasında.
- Kilise modeline iki kule ve kubbeli kule seçeneği eklendi; önceki kiliseler değişmedi.
- Riskler: ölçüler (Sent Antuan dışında) kaynakta yok, bina izinden tahmini; Ataşehir'deki iki adsız iz ve Beşiktaş Panayia, Overture'da adı çelişkili olduğu için bu sürümde yok.
- Kapatma: `world3d/kilise3d.gd` ENABLED = false (bütün kiliseler eski taş bloğa döner).

## v469 — 14.12.2026 (test bekliyor)
- Denizdeki dama deseni gitti: beş düzgün dalganın girişimi havadan bakınca 20-30 m'lik açık/koyu kareler yapıyordu; dalga cepheleri artık düzensiz, dalga yüksekliğinin renge etkisi yarıya indi.
- Ultra'da gölgede kalan cepheler simsiyah çıkıyordu (senin kartındaki v466 görüntüsünde Yüksek daha iyi görünüyordu). Sebep SDFGI; Ultra'da kapatıldı. Ultra'nın keskin gölge, tam çözünürlüklü SSAO/SSIL, sürekli yansıma ve FSR 2 kenar yumuşatması duruyor, ekran kartı yükü de azaldı.
- Kapatma: `world3d/ultra3d.gd` SDFGI_ON = true (eskiye döner); su için `world3d/su2.gdshader` içinde `pw` yerine `p`.

## v468 — 14.12.2026 (test bekliyor)
- Yürürken kalan kısa takılmalar azaldı: yaya geçidi sistemi yarım saniyede bir haritadaki 4.400 aracın hepsini tarıyordu (senin kartında ~27 ms); artık yalnız yakındakileri.
- Reklam, çeşme, şantiye, kaldırım gibi 12 süsleme sistemi her saniye aynı karede yoklanıyordu; birkaçı aynı anda yeniden kurulunca kare uzuyordu. Artık her biri saniyenin farklı anında bakıyor.
- Kırmızı ışıkta bekleyen her araç haritadaki bütün kavşakları (338) geziyordu; artık yalnız çevresindekileri (trafik betiği bulutta 4,8 → 4,0 ms, sıkışık trafikte fark daha büyük).
- Kapatma yok (hata düzeltmesi); geri alınacak dosyalar: `world/crosswalks.gd`, `world/traffic_lights.gd`.

## v467 — 14.12.2026 (test bekliyor)
- İki Ermeni kilisesi daha yerinde: Üsküdar Surp Garabed ve Beşiktaş çarşısının yanındaki Surp Asdvadzadzin (çan kuleli, beşik çatılı).
- Konumlar Overture ibadet yeri noktası ve OSM bina iziyle doğrulandı; ölçüler kaynakta olmadığı için tahmini.
- Test: F7 hayalet modu → Üsküdar Doğancılar tarafı ve Beşiktaş çarşı içi.
- Kapatma: `data/camiler.json` ilgili kaydı sil (mekânlar 7176-7177).

## v466 — 14.12.2026 (test bekliyor)
- Ağaçlar artık "piksel piksel" değil: park ve refüj ağaçlarının kutu taçları yuvarlak, düzensiz taçlara döndü. Kışın yaprak dökümü eskiden tacı 43 cm'lik küplerle deliyordu; artık doğal boşluklar. Yapraklarda açık-koyu kümeler, yakından kabartma var, güneş yapraktan süzülüyor.
- Berrak hava: 180 m'ye kadar hiç sis yok, şehrin kenarı (1,1 km) gökyüzüne yavaşça eriyor. Öğlen hacimsel pus yarıya indi. Yağmurda sis yine yaklaşıyor.
- Meydanlar, rıhtımlar ve taş döşemeler güneşte bembeyaz parlamıyor, gerçek taş tonunda.
- Denizde havadan görünen kare kare açık/koyu lekeler gitti: Haliç ve koylardaki su rengi artık yumuşak geçiyor.
- Kapatma: `world3d/agac_tac.gd` ENABLED (eski kutu taçlar), `world3d/berrak_hava3d.gd` ENABLED (eski sis), `world3d/water3d.gd` içindeki `kapali_hazir` satırı (eski su).

## v465 — 14.12.2026 (test bekliyor)
- Yürürken, araçla giderken ya da hayalet modda uçarken yaşanan yarım saniyelik donmalar gitti. Sebep: reklam panosu, çeşme, şantiye, kaldırım, LED ekran gibi süsleme sistemleri her 50-70 metrede bir kendini yeniden kuruyor ve her biri çarpışma ızgarasını bütün şehir için (24.000 engel) baştan hesaplıyordu. Artık yalnız değişen hücreler güncelleniyor.
- Ölçüm (bulut, uçuş testi): en kötü kare 865 → 164 ms, ortalama 86 → 47 ms. Senin kartında yaklaşık 2,5 kat daha hızlı.
- Sokak satıcıları kırmızıda bekleyen arabayı ararken artık yalnız yakındaki araçlara bakıyor (yarım saniyede bir 35 ms'lik takılma gitti); cadde tabelaları/ağaçları kurulurken bütün haritanın caddeleri gezilmiyor.
- Çarpışma doğrulaması: yeni ızgara 400 rastgele noktada eskisiyle birebir aynı sonucu veriyor.
- Kapatma yok (hata düzeltmesi); sorun çıkarsa geri alınacak dosyalar: `systems/game_state.gd` set_solids, `world3d/sokak_kimlik3d.gd`, `world/street_life.gd`.

## v464 — 14.12.2026 (test bekliyor)
- Trafik daha da hafifledi: her karede yalnız yakındaki (350 m) araçlar tam hesaplanıyor ve çiziliyor; uzaktaki ~4.000 araç yarım saniyede bir yeniden sınıflanıyor, aradaki karelerde hiç gezilmiyor.
- Ölçüm (bulut işlemcisi): trafik betiği 13 → 5 ms, araç çizimi 4 → 0,7 ms. Hayalet modda araçlar artık kameranın çevresinde görünüyor.
- Risk: uzaktan yaklaşan bir araç en geç 0,5 sn içinde tam benzetime geçer; sınırda bir an duraksayabilir.
- Kapatma: `world/trafik_lod.gd` ENABLED (v461 ile birlikte kapanır) ya da `world3d/world3d.gd` SIKISTIR (yalnız çizim).

## v463 — 14.12.2026 (test bekliyor)
- Şehir parçaları artık karelere bölünerek kuruluyor: yürürken, araçla ya da hayalet modda hızlı giderken yeni sokak yüklenince oyun takılmıyor (eskiden yoğun bir semt parçası tek karede ~28 ms yiyordu).
- Ekran kartı yükü azaldı: haritadaki bütün camiler ve simge yapılar tek bir 4 milyon üçgenlik parçaydı (biri görününce hepsi çiziliyor, gölgede tekrar işleniyordu); artık 256 m'lik bölgelere ayrılmış, yalnız görünenler çiziliyor. Görünmeyen ~4.400 trafik aracı da artık hiç çizilmiyor.
- Pus azaldı: kuru havada uzak manzara daha net (sis 0.0026 → 0.0017, öğlen hacimsel sis yarıya indi); alçak güneşte ışık huzmeleri duruyor.
- Denizdeki açık/koyu kareler (dama deseni) gitti: kıyıya yakın su rengi yumuşak geçiyor.
- Ultra düzeltmesi: gölgedeki cepheler kararmıyor, sis süt beyazı olmuyor; otomatik pozlama şimdilik kapalı.
- Kapatma: `world3d/city3d.gd` DILIM_ON, `world3d/landmarks.gd` MERGE_HUCRE = 0, `world3d/world3d.gd` SIKISTIR, `world3d/ultra3d.gd` SDFGI_ON.

## v462 — 14.12.2026 (test bekliyor)
- Yeni grafik kademesi **Ultra** (Esc → G: Düşük / Orta / Yüksek / Ultra), güçlü ekran kartları için: güneş ve gök ışığı duvardan duvara seker (SDFGI), cam ve cilalı taş kuru havada da yansıtır, gölgeler 8192 atlasla yumuşak, kapalı yerden aydınlığa çıkınca göz kısa süre kamaşır (otomatik pozlama), 24 sokak lambası ışığı.
- Ultra'da kenar yumuşatma "otomatik"te FSR 2 doğal çözünürlükte: ince çizgiler, korkuluklar ve pencere kenarları kıpırdamaz. Esc → O satırı "otomatik" oldu (eski "kapalı"); elle TAA/FSR seçimi aynı.
- Her kademede zemin dokuları net: asfalt, kaldırım taşı ve sıva yere yatık bakışta bulanıklaşmaz (anizotropik süzme Düşük 2x … Ultra 16x). Ekran kenarındaki renk kayması azaldı, Ultra'da film greni hafif.
- Test: Esc → G ile Ultra seç, F3 ile FPS'e bak. Gündüz dar sokakta gölgedeki duvarlar sıcak yansıma almalı; Kapalıçarşı'dan çıkarken görüntü bir an parlamalı; iç mekâna girince ışık bozulmamalı.
- Risk: SDFGI ilk saniyelerde ve hızlı uçarken ışığı geç toparlayabilir; Ultra genel parlaklığı biraz değiştirebilir (göz uyumu ±0,7 EV ile sınırlı).
- Kapatma: `world3d/ultra3d.gd` ENABLED = false (Ultra seçili kalsa da Yüksek gibi çizer).

## v461 — 14.12.2026 (test bekliyor)
- Oyun daha akıcı: gerçek ölçekli İstanbul'da ~4.400 trafik aracı var ve her karede hepsi tam hesaplanıyordu. Artık oyuncudan (ya da hayalet kameradan) 375 m'den uzak araçlar sekiz karede bir, yalnız yolları boyunca ilerliyor; yaklaşınca ışıkta durma, kuyruk, kavşak gibi tam davranışa dönüyor.
- 3D'de uzak araçlar her karede yeniden konumlanmıyor, bir kez gizleniyor. Taksi/dolmuş "geliyor" yazısı ve otobüs, tramvay, metrobüs, vapur kapı katmanları yalnız yakındaki ya da toplu taşıma araçlarını tarıyor.
- Ölçüm (bulut işlemcisinde, kare başına): HUD güncellemesi 34 → 5 ms, araç çizimi 30 → 4 ms. Yeni ölçüm araçları: `tools/qa/olcum.tscn` (gerçek ekran kartında FPS/GPU), `tools/qa/profil.tscn` (betik profili).
- Test: F3 ile FPS sayacını aç; İstiklal/Taksim'de yürü, araçla geniş caddede hızlı sür. Işıkta araçlar durmalı, taksiye el kaldırma (E) ve dolmuş çalışmalı.
- Risk: uzaktan gelen araç yaklaşırken bir an öndekine çok yakın görünebilir (kuyruk mesafesi uzakta hesaplanmıyor).
- Kapatma: `world/trafik_lod.gd` ENABLED = false.

## v460 — 14.12.2026 (test bekliyor)
- Üç kilise daha yerinde: Kuzguncuk Surp Krikor Lusavoriç (ana caddede, çan kulesiyle), Arnavutköy Taksiarhis (Rum Ortodoks, taş), Üsküdar Selamsız Surp Haç.
- Konumlar Overture ibadet yeri noktası ve OSM bina iziyle doğrulandı; biçim ve ölçüler kaynakta olmadığı için Ermeni/Rum kiliselerinin ortak düzeninden tahmini (tek nef, beşik çatı, çan kulesi).
- Test: F7 hayalet modu → Kuzguncuk çarşısı, Arnavutköy iskelesinin arkası, Üsküdar Selamsız.
- Kapatma: `data/camiler.json` ilgili kaydı sil (mekânlar 7173-7175) ya da `world3d/kilise3d.gd` ENABLED = false.

## v459 — 14.12.2026 (test bekliyor)
- Yavuz Sultan Selim Camii beşinci tepede, Haliç'e bakan yerinde gerçek ölçüsüyle: 24,5 m kare harim, 24,5 m basık kubbe (32,5 m), iki yanda kubbeli tabhane kanatları, kanat köşelerinde iki 38 m minare, revaklı avlu, kıble yönünde türbe bahçesi.
- Haritadaki taş blok kalktı; çevresi cami meydanı olarak açıldı.
- Test: F7 hayalet modu → Fener-Balat'ın yukarısındaki tepe (Çarşamba); Haliç'ten bakınca kubbe siluette görünmeli.
- Kapatma: `data/camiler.json` "Yavuz Sultan Selim Camii" kaydını sil (mekân 7172).

## v458 — 14.12.2026 (test bekliyor)
- Gerçek haritada 13 tarihî cami eksikti, yerlerinde taş blok vardı; artık modelleriyle duruyorlar: Rüstem Paşa (Tahtakale'de dükkânların üstündeki teras), Kılıç Ali Paşa (Tophane), Arap Camii (Karaköy, kare kuleli eski Ceneviz kilisesi), Küçük Ayasofya (Kadırga, tuğla).
- Ayrıca Zeyrek Molla, Mahmut Paşa, Murat Paşa, Hırka-i Şerif, Gazi Atik Ali Paşa, Mesih Ali Paşa, Davutpaşa, Cerrahpaşa ve Hafız Ahmet Paşa camileri.
- Ölçüler eski Tarihi Yarımada haritasındaki OSM tabanlı kayıtlardan; konumlar OSM bina izinin merkezinde. Her birinin M haritasında adı ve kısa tanıtımı var.
- Test: F7 hayalet modu → Eminönü Tahtakale (Rüstem Paşa), Tophane meydanı (Kılıç Ali Paşa), Karaköy Perşembe Pazarı (Arap Camii), Kadırga sahil (Küçük Ayasofya) üzerinden uç.
- Kapatma: tek cami için `data/istanbul_gercek/venues.json` mekânını sil (7159-7171).

## v457 — 14.12.2026 (test bekliyor)
- Üsküdar iskele meydanında Yeni Valide Camii: dört yarım kubbeli kare harim, kasnakta 24 pencere, iki şerefeli iki minare, revaklı avlu.
- Toptaşı sırtında Atik Valide Camii (Mimar Sinan): 12,7 m kubbe, yanlara genişletilmiş harim, çift son cemaat revakı, kubbeli avlu, iki minare.
- Harem'de, kışlanın yanında Selimiye Camii (III. Selim, 1805): 15 m kare harim, ağırlık kuleleri, kuzeyde hünkâr mahfili, iki köşesinde minareler.
- Üç caminin yeri Overture ve ansiklopedi koordinatıyla doğrulandı (sapma 30 m altında); kubbe dışındaki bazı ölçüler izden tahmini, kaynak notu camiler.json'da.
- Test: F7 hayalet modu → Üsküdar iskelesi (Yeni Valide hemen karşısında), oradan 700 m doğuya yokuş yukarı (Atik Valide), sonra güneyde Harem otogarının kuzeyi (Selimiye).
- Kapatma: tek cami için `data/camiler.json` kaydını sil (mekânlar 7156-7158).

## v456 — 14.12.2026 (test bekliyor)
- Ortaköy Camii (Büyük Mecidiye) Boğaz Köprüsü dibindeki burunda gerçek ölçüsüyle: 12 m kare harim, 13,85 m kubbe, köşelerde ağırlık kuleleri, önde iki katlı hünkâr kasrı, kasrın iki ucunda ince minareler.
- Dolmabahçe Camii Kabataş kıyısında: yüksek kare harim, iki köşesinde 40 m minare olan L kanatlı hünkâr kasrı.
- Beşiktaş Sinan Paşa Camii (Mimar Sinan, 1555) iskele meydanının üstünde: enine harim, 12,6 m kubbe, kasnakta 12 pencere, son cemaat revakı, tek minare.
- Camilere yeni yapı parçası: 19. yüzyıl camilerinin "hünkâr kasrı" (U planlı iki katlı giriş binası, ortada merdivenli giriş).
- Test: F7 hayalet modu → Ortaköy iskelesi, Kabataş (Dolmabahçe Sarayı'nın güneyi) ve Beşiktaş iskelesine uç; kasrı, minarelerin yerini ve kubbe ölçüsünü çevredeki binalarla karşılaştır.
- Kapatma: tek cami için `data/camiler.json` kaydını sil (mekânlar 7153-7155); kasır için kayıttaki "kasir" alanını silmek yeter.

## v455 — 14.12.2026 (test bekliyor)
- Haritaya kilise yapı türü geldi: bazilika gövdesi, kiremit ya da kurşun çatı, çokgen apsis, kemerli pencere sıraları, batı kapısı ve gül pencere, gerekirse çan kulesi, kubbe ve revaklı atrium.
- Aya İrini (Topkapı Sarayı birinci avlusu) gerçek ölçüsüyle: tuğla ve taş bantlı 57 x 32 m gövde, 15 m çaplı yüksek kasnaklı kubbe (20 pencere), batıda basık ikinci kubbe ve 43 m'lik atrium.
- Kumkapı Meryem Ana (Ermeni Patrikhanesi) kilisesi batı girişindeki çan kulesiyle, Ortaköy Surp Krikor Lusavoriç kilisesi yamaçta yerinde (ikisinin ölçüsü kaynakta yok, izden tahmini).
- Kiliseler de camiler gibi çevresi açılmış avluda durur, M haritasında mekân olarak görünür, içlerine henüz girilemez.
- Test: F7 hayalet modu → Topkapı Sarayı girişinin yanına (Ayasofya'nın kuzeydoğusu), Kumkapı'ya ve Ortaköy'e uç; çatıya, kubbeye, çan kulesine ve apsise bak.
- Kapatma: `world3d/kilise3d.gd` ENABLED = false (kiliseler eski taş bloğa döner); tek kilise için `data/camiler.json` kaydını sil (mekânlar 7150-7152).

## v454 — 14.12.2026 (test bekliyor)
- Altunizade'deki Marmara İlahiyat Camii gerçek ölçüsüyle: 35 m çaplı ve 35 m yüksekliğinde beyaz kubbe, kıble tarafında 57,8 m'lik iki minare, önünde avlu.
- Ümraniye Atakent Alparslan Camii ve Şişli Kuştepe Merkez Camii mahalle camisi olarak yerinde (adlar harita kayıtlarıyla doğrulandı; ölçüleri bulunamadığı için gövde izden tahmini).
- Böylece gerçek haritadaki büyük cami izlerinin hepsi modelli; kubbesiz taş blok cami kalmadı (sırada kiliseler var).
- Test: F7 hayalet modu → M haritasından Altunizade (Bağlarbaşı, Marmara İlahiyat Fakültesi), Ümraniye Atakent ve Mecidiyeköy arkasındaki Kuştepe'ye uç; kubbe ve minarelere bak, Marmara'da iki minarenin kubbenin kıble tarafında durduğunu gör.
- Kapatma: `data/camiler.json` içindeki ilgili kayıt silinirse model kurulmaz (mekânlar 7147-7149); yeni minare yerleşimi `world3d/cami3d.gd` "kible2".

## v453 — 14.12.2026 (test bekliyor)
- Ataşehir Mimar Sinan Camii gerçek ölçüsüyle yerinde: 27 m çaplı, 42 m yüksekliğinde kubbe, yarım kubbeler, 72 m'lik üçer şerefeli dört minare ve avlu.
- Büyük Ümraniye Camii (belediyenin karşısı, 29 Mayıs Üniversitesi yanı) tek büyük kubbe ve köşelerde dört minareyle kuruldu.
- Çamlıca Nurbaba Camii Küçük Çamlıca yamacında mahalle camii olarak yerini aldı (adı harita kayıtlarıyla doğrulandı; ölçüsü bulunamadığı için gövde izden tahmini).
- Üçü de M haritasında mekân olarak görünür; önceden kubbesiz taş blok duran izleri meydan olarak açılır.
- Test: F7 hayalet modu → M haritasından Ataşehir (çevre yolu kavşağı yanı), Ümraniye merkezi ve Çamlıca yamacına uç; kubbe ve minarelere, yakına inince avluya bak.
- Kapatma: `data/camiler.json` içindeki ilgili kayıt silinirse model kurulmaz (mekânlar 7144-7146); iz açma `world3d/cami_plan.gd` IZ_TEMIZLE.

## v452 — 14.12.2026 (test bekliyor)
- Yüksekten bakınca (tepe, köprü, hayalet modu) ~500 m ötesi deniz gibi görünüyordu: uzak şehir silueti deniz seviyesine kurulduğu için gerçek haritanın 40-260 m'lik tepelerinin altında kalıyordu. Artık uzak zemin ve bina kütleleri arazi yüksekliğine oturuyor.
- Uzak bloklar artık kameranın o anki yerine en yakın olandan başlayarak kuruluyor; hayalet modda uçunca önce bakılan yer dolar.
- Test: F7 hayalet modu → Çamlıca Tepesi'ne ya da Galata Kulesi üstüne çık, 100-150 m yükselip çevrene bak; ufka kadar sisin içinde şehir görünmeli, yakınla uzak arasında kopukluk ya da gömülü/havada blok olmamalı.
- Kapatma: `world3d/far_city3d.gd` ARAZI = false (eski düz siluet), ENABLED = false (uzak şehir tamamen kapanır).

## v451 — 14.12.2026 (test bekliyor)
- Büyük Çamlıca Camii artık gerçek haliyle tepede: 34 m çaplı, 72 m yüksekliğinde ana kubbe, dört yarım kubbe, 107 m'lik dört ve 90 m'lik iki minare, geniş avlu.
- Düzeltme: harita verisinde bu cami 10 katlı bir blok ve minarelerin yerinde 30-36 katlık cam kuleler olarak duruyordu (OSM yüksekliği kat sayısına çevrilmişti). İz artık dinî yapı olarak işaretli, çevresi meydan olarak açılıyor.
- M haritasında mekân olarak görünür, sokaktan yürüyerek avluya çıkılır.
- Test: F7 hayalet modu → M haritasından Üsküdar'ın doğusundaki Çamlıca Tepesi'ne uç; altı minare ve kubbeye, yakına inince avluya bak.
- Kapatma: `data/camiler.json` "Büyük Çamlıca Camii" kaydını silmek modeli kaldırır (mekân 7143); iz açma `world3d/cami_plan.gd` IZ_TEMIZLE.

## v450 — 14.12.2026 (test bekliyor)
- Eyüp Sultan Camii gerçek ölçüsüyle (26x34 m gövde, 17,5 m kubbe, iki minare, hazire) Eyüp'te yerinde.
- Şakirin Camii (Karacaahmet girişi) çağdaş tek kubbe, bol pencereli cephe ve tek ince minareyle kuruldu.
- Levent Camii (Büyükdere Cd.) dört minareli büyük kütle ve avlusuyla gökdelenlerin arasında yerini aldı.
- Üçü de M haritasında mekân olarak görünür; çevredeki OSM izi meydan olarak açılır, sokaktan yürüyerek ulaşılır.
- Test: F7 hayalet modu → Eyüp iskelesinin kuzeyi, Üsküdar Karacaahmet, Levent metro çevresine uç; kubbe/minare ve avluya bak.
- Kapatma: `data/camiler.json` içindeki ilgili kayıt silinirse model kurulmaz (mekânlar 7140-7142); iz açma `world3d/cami_plan.gd` IZ_TEMIZLE.

## v449 — 14.12.2026 (test bekliyor)
- **Üç cami daha gerçek ölçüsüyle yerinde:** Edirnekapı Mihrimah Sultan Camii (20 m kubbe, 37 m, tek minare, 57 x 21,5 m uzun avlu), Taksim Camii (24,5 m kubbe, 64,8 m iki şerefeli iki minare, meydana açık) ve Kasımpaşa'daki Piyale Paşa Camii (Sinan'ın altı kubbeli camii: iki sıra üçer 9 m kubbe, minare giriş duvarının ortasında).
- Bu yapılar önceden harita verisinde kubbesiz taş blok olarak duruyordu; adları ve konumları OSM tabanlı ibadet yeri kayıtlarıyla eşlendi.
- Çok kubbeli camiler artık birden fazla sıra kubbe alabiliyor; minare giriş duvarının ortasına da konabiliyor.
- **Test:** F7 → M haritasından Edirnekapı (surların dibi), Taksim Meydanı ve Kasımpaşa'ya uç; her birinde caminin kubbesi ve minaresi görünmeli, Taksim Camii'nin iki uzun minaresi meydandan seçilmeli.
- **Kapatma:** ilgili caminin `data/camiler.json` girdisini silmek modeli genel mahalle camisi ölçüsüne döndürür; mekânı kaldırmak için iki venues.json'dan 7137-7139.

## v448 — 14.12.2026 (test bekliyor)
- **Fatih, Şehzade ve Nuruosmaniye camileri artık gerçek cami.** Yeni haritada bu üç büyük selatin camii kubbesiz taş blok olarak duruyordu; şimdi OSM'deki yerlerinde, gerçek ölçüleriyle kubbe, yarım kubbe, minare ve avluyla kuruluyor.
- Fatih Camii: 26 m kubbe, dört yarım kubbe, iki minare ikişer şerefeli, avlu ve arkada hazire. Şehzade Camii: 38 x 38 m harim, 19 m kubbe, dört yarım kubbe, eş büyüklükte avlu, 55 m iki minare. Nuruosmaniye: 25,75 m tek kubbe (yerden 43,5 m), iki şerefeli iki minare; Kapalıçarşı kapısının yanında.
- Üçü de haritada simge yapı olarak görünür, avlusundan E ile etkileşilir; Godot'ta yürüyerek sokaktan avluya ulaşılabildiği denetlendi.
- **Test:** F7 → M haritasından Fatih'e (Fevzi Paşa Caddesi), Şehzadebaşı'na (Vezneciler) ve Çemberlitaş'a (Kapalıçarşı Nuruosmaniye kapısı) uç; her birinde kubbeli cami ve önünde avlu görmelisin.
- **Kapatma:** `data/camiler.json` içinde ilgili caminin girdisini silmek modeli genel mahalle camisi ölçüsüne döndürür; mekânı tamamen kaldırmak için iki venues.json'dan 7134-7136.

## v447 — 14.12.2026 (test bekliyor)
- **Sultanahmet Camii'nin iki yanındaki gökdelen gibi cam kuleler kalktı.** Harita verisinde caminin yüksekliği (minare tepesi 64 m) kat sayısına çevrilip 22 katlık "gökdelen" sanılıyordu; cami modelinin kenarında iki cam blok çıkıyordu. Dinî yapıda yükseklikten kat türetilmiyor, caminin harita izi modelin çevresinde de meydana açılıyor.
- **Beyazıt Camii artık gerçek bir cami.** Önceden ortasında 15 katlık cam blok olan taş apartman kümesiydi. Yeni model gerçek ölçüde: 40 x 40 m harim, 16,8 m kubbe (dışta 44 m), kıble ekseninde iki yarım kubbe, harim kadar avlu, iki yanda tabhane kanatları ve kanatların ucunda aralarında 79 m olan iki minare, arkada hazire.
- "Sular altında" kontrolü: Eminönü, Sultanahmet, Kadıköy, Galata ve Beyazıt havadan Godot'ta gözden geçirildi; zemin, kıyı ve binalar yerinde.
- **Test:** F7 hayalet modu → M haritasından Sultanahmet'e tıkla: caminin yanında cam kule olmamalı. Sonra Beyazıt Meydanı'na uç: meydanın güneydoğusunda kubbeli, iki minareli cami, önünde avlu görmelisin.
- **Kapatma:** `world3d/cami_plan.gd` `IZ_TEMIZLE = false` (iz açma); Beyazıt modeli için `data/camiler.json` "Beyazıt Camii" girdisini sil. Veri düzeltmesi `tools/harita/dini_duzelt.py` (bina.png).

## v446 — 13.12.2026 (test bekliyor)
- **Hayalet kamera (F7) artık yokuşlarda zeminin altına inmiyor.** Gerçek haritada arazi yüksek (Taksim, Cihangir, Süleymaniye tepesi 40-80 m); yükseklik deniz seviyesinden sayıldığı için kamera tepelerin içine girip alttan yalnız denizi gösterebiliyordu ("harita sular altında" görüntüsü). Kamera artık en az zeminin 0,6 m üstünde durur, alttaki yazı "yerden N m" gösterir; M haritasından uçunca yerden en az 40 m'de kalır.
- Harita resimleri (v444) artık Godot'un "Loaded resource as image file, this will not work on export" uyarısını basmıyor; dışa aktarılmış oyunda da aynı yoldan okunur.
- Yeni haritada Süleymaniye, Yeni Camii, Taksim, Kadıköy Rıhtımı ve Beşiktaş iskelesi havadan Godot'ta gözden geçirildi; bozuk yer görülmedi.
- **Test:** F7 ile hayalet moduna geç, Taksim'e uç (M haritasından tıkla), Ctrl ile alçal: kamera zemine değince durmalı, denizi alttan görmemelisin. **Kapatma:** `world3d/hayalet3d.gd` içindeki `var zemin` satırında `HTR.active()` yerine `false` yaz.

## v445 — 13.12.2026 (test bekliyor)
- **Debugger'daki binlerce kırmızı hata bitti:** arazi yüksekliği kapalıyken (düz harita) her şehir parçası kurulurken balkon çamaşırı ve cephe tekstili için `facade_life3d.gd _salin(): ARRAY_FORMAT_TEX_UV2` hatası basılıyordu (bulutta 400 karede 20.275 hata). Şehir parçası mesh'i artık bu bilgiyi her zaman taşıyor; hata 0, çamaşırlar rüzgârda yine sallanıyor.
- **Test:** oyunu aç, haritada biraz gez; Debugger → Errors sekmesinde `_salin` ya da `TEX_UV2` satırı çıkmamalı. Balkon çamaşırları sallanmalı.
- **Kapatma:** yok (düzeltme; `world3d/city3d.gd` _build_chunk set_uv2 satırları).

## v444 — 13.12.2026 (test bekliyor)
- **Harita artık "sular altında" açılmıyor.** Zemin, sıradan binalar ve yükseklik, harita resimlerinden (karo, bina, yükseklik) okunuyor. Bu resimler Godot'un içe aktarma (Import) adımından geçmemişse ya da sıkıştırılarak içe aktarılmışsa oyun karo verisini okuyamıyor, her karoyu su sayıyordu: geriye yalnız mekân listesinden kurulan simge yapılar (Kapalıçarşı kubbeleri, camiler) denizin üstünde kalıyordu. Artık bu resimler editörde doğrudan PNG dosyasından okunuyor; Import ayarı ne olursa olsun harita aynı çıkıyor.
- **M haritası ve küçük harita** da aynı yoldan okunuyor; içe aktarılmamış haritada küçük harita her karede hata basmıyor.
- Bir resim sıkıştırılmış gelirse Output'a "Bölge resmi sıkıştırılarak içe aktarılmış" diye açıklamalı hata yazılır ve resim açılarak kullanılır.
- **Test:** Godot'ta projeyi aç, Pull et, oyunu başlat; F7 hayalet moduyla Kapalıçarşı üstüne çık (Space ile yüksel): zemin, sokaklar, binalar görünmeli. M haritası dolu olmalı. **Kapatma:** yok (yalnız okuma yolu değişti; geri almak için `systems/game_state.gd` `veri_resmi` yerine eski `load(...).get_image()` satırı).

## v443 — 13.12.2026 (test bekliyor)
- **İstanbul artık gerçek ölçekte ve gerçek haritadan.** Fatih, Beyoğlu, Beşiktaş, Şişli, Üsküdar ve Kadıköy'ün tamamı (17,3 × 18,6 km) OpenStreetMap verisinden kuruldu: kıyı çizgisi, yollar (gerçek genişlikte ya da sınıfından), köprüler, tramvay/metro/Marmaray, parklar, meydanlar ve 250 bin binanın gerçek taban izi. Uydurma bina yok; boş kalan yer yaya alanı ya da bahçe oldu. Kadıköy–Karaköy vapuru artık gerçek 5 km.
- **Kapalıçarşı gerçek sınırında ve gerçek iç sokaklarıyla:** OSM'deki çarşı poligonu kubbe alanını, kapıları ve yapı yasağını belirliyor; içindeki 66 kapalı sokak yürünür, kubbelerin altında apartman yok. Statlar tribün + saha + iki giriş tüneliyle, Hipodrom anıtları ve Topkapı Sarayı ekseni gerçek koordinatta, Kız Kulesi denizdeki gerçek yerinde.
- **Duraklar ve girişler korunuyor:** otobüs durağı, peron, iskele, metro istasyonu ve 186 metro/tramvay yüzey girişinin çevresine bina dikilmez (tampon metreleri `data/istanbul_gercek/qa/rapor.md`'de).
- **Mekânlar korunuyor:** 569 mekânın hepsi duruyor, kimlikleri aynı (görevler, ev, devriye bozulmaz). 57'si OSM'deki gerçek yerinde, 34'ü elle girilmiş gerçek koordinatta, kurgusal dükkânlar kendi semtlerinde en yakın cepheye yerleşti.
- **Eski kayıt:** kayıt yüklenince haritanın değiştiğini görür ve seni evinin önünden başlatır (para, görev, bayraklar aynen). Eski şematik harita `istanbul_eski` adıyla arşivde, silinmedi.
- **Riskler:** harita büyüdü (Godot'ta bölge yüklemesi ~4-5 sn, bellek ~1 GB). Birkaç eski özellik eski haritaya göre ayarlıydı (sokak satıcıları, cami avlusu açma); tuhaf bir yer görürsen fotoğrafla bildir. Yemiş iskelesi bugün OSM'de yok; Yemiş–Kasımpaşa vapuru iki köprünün arasında kaldığı için seferi yok. **Test:** Yeni oyun aç, M haritasında kıyıya, Kadıköy Rıhtımı, Üsküdar, Sultanahmet-Kapalıçarşı, Beşiktaş-Dolmabahçe, Mecidiyeköy'e bak; Kadıköy'den Karaköy'e vapura bin; Kapalıçarşı'nın içinden yürü; eski kaydını yükle. **Kapatma:** `data/regions.json` içinde "istanbul" girdisinin `dir`'ini `res://data`, `map_size`'ını [1408, 768] yap ve `harita`/`semt` satırlarını sil (eski harita döner).

## v442 — 13.12.2026 (test bekliyor)
- **Tramvay artık yolcusunu engel sanmıyor:** T1'e binince tramvay seni rayın önündeki bir yaya gibi görüp kilitleniyor, vatman durmadan "Zabıta bey, rayın üstündesiniz!" diye zil çalıyordu. Dolmuş ve otobüste bu durum zaten kapalıydı, tramvay, taksi ve metrobüste unutulmuştu.
- **Peronda beklerken** de tramvay sana zil çalıp yavaşlamıyor, durağa normal yanaşıyor.
- **Test:** bir T1 peronunda E ile tramvay bekle, bin; tramvay duraktan durağa gitmeli, zil yazısı çıkmamalı. BiTaksim taksisiyle bir yolculuk yap.
- **Kapatma:** yok (düzeltme; satır `world/dolmus.gd` ignore_focus).

## v441 — 13.12.2026 (test bekliyor)
- **Çökme düzeldi:** Esc menüsünde M ile Ahmet'in modeli değiştirilince (ya da bölüm/kahraman değişince) oyun her karede "previously freed" hatası verip kilitleniyordu. Kiralık scooter'ın sürücü parçası eski oyuncu modeliyle birlikte siliniyordu; artık yeni modele taşınıyor.
- **Hata/uyarı listesi temizlendi:** Godot Debugger'daki 171 sarı uyarı (kullanılmayan değişken, gölgeleme, ternary tip uyumsuzluğu vb.) 0'a indi. Tamsayı bölmesi bilinçli kullanıldığı için o uyarı proje ayarından kapatıldı. Lastik izi shader ve çeşme hatası v439'da zaten düzelmişti.
- **Test:** Esc → M ile modeli birkaç kez değiştir, Esc ile devam et; oyun akmalı. Kiralık scooter'a bin, gece farına bak. Araçtan in, J ile aracı çağır (M haritadır). Debugger → Errors sekmesi boş olmalı.
- **Kapatma:** yok (düzeltme).

## v440 — 13.12.2026 (test bekliyor)
- **Zabıta Amirliği'ne girilebiliyor (E7, görev üssü), 7/24 nöbetçi var.** Danışma bankosu (ALO 153, telsiz şarj ünitesi), bekleme bankında şikâyetçi vatandaşlar, dört çalışma masası, personel dolapları, çay ocağı, camlı amir odası (bayrak, imza dosyası), tel örgülü emanet deposu.
- **Danışmada E:** günlük raporu yaz (bugünkü denetim/uyarı/ceza/olay; yeterliyse Amir +1), ihbar defterine bak.
- **Emanet gişesinde E:** el konan malları tutanakla teslim et; mal yoksa yeni tutanak defteri al. **Amir odasında E:** amirle konuş (Amir puanına göre). **Çay ocağı:** günde bir çay (enerji +3).
- **Test:** M haritasında Tarihi Yarımada Zabıta Amirliği'ne git, kapıda E. Günün sonunda danışmada rapor yaz; envanterde el konan mal varken emanet gişesine git.
- **Kapatma:** `world3d/ic_sablon/amirlik_ici3d.gd` ENABLED = false.

## v439 — 13.12.2026 (test bekliyor)
- **Godot 4.7.2 ile gerçek açılış testi:** oyun artık her sürümden önce bulutta Godot 4.7.2 ile açılıp 297 betik derleniyor, iç mekânlara girilip ekran görüntüsü alınıyor. Bu testte bulunanlar düzeltildi:
- **Lastik izleri hiç görünmüyordu:** izin shader'ı derlenmiyordu (Godot "INSTANCE_CUSTOM" hatası). Düzeldi; sert fren/drift izleri yola çıkacak.
- **İç mekân döşemelerinde karo aralarında beyaz çizgiler** vardı: karoların altına koyu derz tabanı kondu.
- **Berber aynası beyaz pano gibiydi:** koyu, parlamalı ayna oldu. Çeşme suyundaki eski Godot 3 ayarı (sarı uyarı) da düzeltildi.
- **Test:** araçla hızlı gidip sert fren yap → asfaltta iz; bir berbere gir → ayna ve döşeme.
- **Kapatma:** yok (düzeltme).

## v438 — 13.12.2026 (test bekliyor)
- **Gerçekçilik turu: bütün iç mekânların malzemesi yenilendi.** Kahvehaneden markete, bankadan berbere her içeride duvar ve eşyalar artık düz boya değil: hafif lekeli, ince pürüzlü yüzey.
- **Cilalı döşeme:** karo ve parke lambaların altında yer yer parlıyor, yürüme yolunda hafif kir izi var. Halı/kilim mat kalıyor.
- **Temas gölgesi:** duvar dipleri, tezgâhlar, koltuklar ve dolaplar döşemeye değdiği yerde koyulaşıyor (süpürgelik kiri dahil); eşyalar artık havada duruyormuş gibi görünmüyor. Tavan bir ton koyu.
- **Test:** bir kahvehaneye, bir markete ve bir berbere gir; döşemedeki parlaklığa ve duvar diplerine bak. Fazla karanlık ya da "kirli" görünen yer olursa yaz.
- **Kapatma:** `world3d/ic_malzeme.gd` ENABLED = false (eski düz malzeme).

## v437 — 13.12.2026 (test bekliyor)
- **Berberlere ve bayan kuaförlerine girilebiliyor (E7).** Siyah-beyaz dama karo, boydan ayna, üç hidrolik koltuk, kolonya şişeleri, mavi dezenfektanlı tarak kavanozu, kanepede gazete, televizyonda maç özeti, köşede çay ocağı, vitrinde berber direği. Kuaförde yıkama lavaboları, kask fön ve ürün rafı.
- **Haritaya 56 yeni berber/kuaför yayıldı** (İstanbul 32, Tarihi Yarımada 24; semt başına en fazla 2, birbirinden uzak).
- **Boş koltukta E:** saç, sakal (sıcak havlu + ustura), saç+sakal, ense; kuaförde fön, kesim, iple kaş. Para + süre, enerji +5; haftada bir "Tıraşlı zabıta" Amir +1. Günde bir **fiyat tarifesi ve jilet hijyeni denetimi**. Kanepede sıra bekleyip mahalle dedikodusu dinle, kalfadan bedava çay. Berberler Pazartesi kapalı.
- **Yeni karakter modelleri:** berber ustası (yelek, bıyık), kalfa, kuaför; marketlerde artık kendi kasiyer ve reyoncu modelleri var.
- **Test:** M haritasında Hocapaşa Berberi ya da yakındaki bir "Berber" pinine git, kapıda E; boş koltuğun arkasında E ile tıraş ol. Moda Kuaförü'ne de gir. Koltuğa gömülen müşteri ya da duvara giren eşya görürsen yaz.
- **Kapatma:** `world3d/ic_sablon/berber_ici3d.gd` ENABLED = false (yeni berber pinleri kalır, yalnız içine girilmez).

## v436 — 13.12.2026 (test bekliyor)
- **Marketlere ve bakkallara girilebiliyor (E7).** BUM, BAM, A-102, MİGREN, Mikros, ŞOK-EDİCİ şubeleri: kapıda E ile içeri gir. Kapının yanında iki kasa bandı, kolili gondol raflar, arkada süt-peynir dolabı, sağ arkada aktüel paletleri. Zincirin rengi levhada ve lambride.
- **Salı ve Cuma sabahı (09-12) aktüel günü:** kasada kuyruk uzar, paletin başında kalabalık; zabıta olarak kuyruğu düzenleyebilirsin (Esnaf +1).
- **Kasada alışveriş:** su, ayran, paketli kek, gofret; aldığın yiyecek envantere girer (I ile ye ya da ver). Günde bir kez "raf etiketi ile kasa fiyatı" denetimi (uyarı ya da ceza çıkabilir).
- **Bakkal** (Hamdi, Moda, Yeldeğirmeni Bakkalı): tezgâh, ekmek dolabı, içecek dolabı ve okunabilen veresiye defteri.
- **Test:** M haritasında BUM Eminönü ya da Hamdi Bakkal'a git, kapıda E; kasada bir ayran al, I ile iç. Salı sabahı bir markete gir. Duvara gömülen raf ya da kasiyer görürsen yaz.
- **Kapatma:** `world3d/ic_sablon/ic_temel3d.gd` TURLER'den "market" ve "bakkal" satırlarını sil.

## v435 — 13.12.2026 (test bekliyor)
- **Topkapı Sarayı köşkleri kireç badanalı (gerçekçilik turu).** Beyaz köşk duvarları artık kesme taş bloklu görünmüyor; gerçekteki gibi düz kireç badana: kat kat badana tonu, hafif yatay fırça izi, yağmur izleri.
- Duvar diplerinde sıçrama kiri ve yeşilimsi nem, yer yer kavlamış badananın altından görünen kirli sıva. Sur, kapı ve bacalar kesme taş kaldı.
- **Test:** Topkapı Sarayı'nın ikinci avlusuna gir (Babüsselam'dan), köşk duvarlarına 5-10 m'den bak; dipteki nem ve kavlak yerleri gör.
- **Kapatma:** `world3d/topkapi3d.gd` `BADANA = false` (v423 taş desenine döner).

## v434 — 13.12.2026 (test bekliyor)
- **Envanter (E6): I tuşu.** Yürürken I'ya bas, 1-9 ile seç: düdük, telsiz, tutanak defteri, yiyecek ve el konan mallar.
- **Düdük:** öttürünce 15 m içindeki kalabalık dağılır, biri laf atar. **Telsiz:** merkez açık ihbarı ya da günün lafını söyler. **Tutanak defteri:** bugünkü uyarı, ceza, el koyma sayın; her cezada bir sayfa azalır.
- **Yiyecek:** her sabah annen çantana poğaça koyar, su şişesi dolar; ye (enerji) ya da yanındaki kişiye ver (vicdan +1).
- **El konan mallar** artık kaybolmuyor, emanete giriyor. Zabıta Amirliği ya da Belediye binasının 40 m yakınında "Teslim et" (her 3 parçaya amir +1, defter yenilenir); ya da ihtiyaç sahibine ver / çöpe at (itibar etkili).
- **Test:** I'ya bas, düdüğü çal; bir işgalde E ile el koy, I → El konan mallar; Tarihi Yarımada Zabıta Amirliği'ne yürüyüp teslim et. Poğaçayı ye.
- **Kapatma:** `systems/envanter.gd` `ENABLED = false`.

## v433 — 13.12.2026 (test bekliyor)
- **Zıplama (E5): Space.** Yürürken ya da dururken Space ile ~55 cm zıplarsın, havadayken yön verebilirsin. Araçta, scooterda, oturmuşken ve konuşma açıkken zıplanmaz.
- **Düşme:** zemin bir anda alçalınca (üst geçit kenarı, peron, yokuş) karakter yere ışınlanmıyor, yerçekimiyle düşüyor. 2,5 m üstünden inersen sendeleyip bir an yavaşlarsın; 4 m üstü enerji -3.
- **Daha yumuşak hızlanma:** duruştan yürümeye ya da koşmaya anında değil, kısa bir hızlanmayla geçersin (yaklaşık 0,2 sn).
- **Test:** Sokakta Space'e bas (durarak ve koşarak); bir üst geçidin merdiveninden in; araçta Space'in hâlâ el freni olduğunu kontrol et. Zıplama çok alçak/yüksek ya da hızlanma ağır gelirse yaz.
- **Kapatma:** `systems/hareket.gd` `ENABLED = false`.

## v432 — 13.12.2026 (test bekliyor)
- **İnsanlar daha gerçekçi görünüyor (gerçekçilik turu).** Yakındaki yayaların, esnafın ve sokak tiplerinin malzemesi ayrıldı: ten hafif yarı saydam (güneşe karşı kulak ve el kenarı kızarır), kumaş mat ve kenarında yumuşak parlama, saç ve deri ayakkabı yarı parlak.
- Ayak dibine doğru hafif gölgelenme: insanlar zemine daha iyi oturuyor, "yapıştırılmış" durmuyor.
- **Yüksek ve Ultra gölge kalitesinde insanlar artık güneş gölgesi atıyor** (yakındaki ~40 kişi). Düşük/Orta'da eskisi gibi yalnız ayak altı gölgesi.
- **Test:** Ayarlar'da gölge kalitesini Yüksek yap, öğlen kalabalık bir sokakta yayalara yaklaş: yerde gövde gölgeleri olmalı; güneşe karşı bakınca kulak/el kenarında hafif kızıllık. FPS belirgin düşerse yaz.
- **Kapatma:** `world3d/karakter_malzeme.gd` `ENABLED = false` (hepsi); yalnız gölgeyi kapatmak için `GOLGE_MIN = 9`.

## v431 — 13.12.2026 (test bekliyor)
- **Yayalar sana tepki veriyor (E4).** Yürürken birine çarparsan durur, sana döner ve söylenir ("Hop! Önüne baksana amirim!"); koşarken çarparsan "Yangın mı var?" der.
- **Koşarak (Shift) yanından geçersen** yaya irkilip durur, arkandan bakar, bazen laf atar.
- **Dik dik bakma:** kamerayı 8 m içindeki bir yayaya 3 saniye sabit tutarsan "Ne bakıyon?"; bakmaya devam edersen "Tamam ya, gidiyorum" deyip uzaklaşır.
- **Meraklı kalabalık:** bir esnafla konuşurken çevredeki birkaç kişi durup izler, biri yorum yapar ("Zabıta yine birini yakaladı."). Konuşma bitince dağılırlar.
- **Test:** Kalabalık bir sokakta yayanın içine yürü; sonra Shift ile koşarak yanlarından geç; bir yayaya kamerayla 3 sn bak; bir işgalde Q ile konuşma açıp çevreye bak. Tepkiler çok sık ya da çok seyrekse yaz.
- **Kapatma:** `systems/yaya_tepki.gd` `ENABLED = false`.

## v430 — 13.12.2026 (test bekliyor)
- **Esnaf seni hatırlıyor (E2).** Bir dükkânın işgaline Q ile konuştuktan sonra aynı dükkâna tekrar gelince esnaf aynı adla karşılar ve geçen seferi anar: kibarsan "geçen sefer güzel konuşmuştun", el koyduysan "yine mi götüreceksin?", göz yumduysan "çayın demlendi, her zamanki gibi?".
- **Geçmiş ikramı değiştirir:** göz yumduğun esnaf çoğunlukla ikramla karşılar, el koyduğun hiç ikram etmez, rüşvete kapalı olduğunu bilen nadiren dener.
- Aynı gün tekrar gelirsen "bugün 3. gelişin, kira mı ödeyeyim?" gibi laflar; üçüncü gelişten sonra yeni seçenek: "Kaçıncı geliyorum, bu sefer tutanak!" (el koyar, amir itibarı artar).
- Hafıza oyun kaydıyla birlikte saklanır.
- **Test:** Yürürken bir işgale Q bas, bir seçenek seç. Başka işgallere bakıp aynı dükkânın önündeki bir sonraki işgale (aynı esnaf adı) yine Q bas; açılış lafı geçen seçimini ansın. Üçüncüde "Kaçıncı geliyorum" seçeneğini ara.
- **Kapatma:** `systems/esnaf_hafiza.gd` `ENABLED = false` (her konuşma ilk tanışma olur).

## v429 — 13.12.2026 (test bekliyor)
- **Ayasofya'nın dış sıvası gerçekçi (L1-f).** Duvarlar artık tek renk değil: somon-pembe ile sarı okra arasında duvar duvar değişen kireç badanası, yer yer soluk kırmızı-okra yatay bantlar (1840'lardaki Fossati onarımının boyası).
- **Yıpranma:** saçaklardan inen yağmur izleri, dipte nem ve sıçrama kiri, sıvanın döküldüğü yerlerde altından görünen ince Bizans tuğlası ve kalın harç (yakında kabartmalı).
- Uzaktan (90 m ötesi) eski düz renge yumuşakça döner; gece projektör ışığı aynı.
- **Test:** Sultanahmet'e git, Ayasofya'nın dibine yürü; duvara 5-10 m'den bak (bantlar, yağmur izi, dökük sıva), sonra 150 m uzaklaş. Sıva fazla lekeli ya da çok pembe görünürse yaz.
- **Kapatma:** `world3d/cami_malzeme.gd` `AYASOFYA_SIVA = false` (v370 düz sıvaya döner).

## v428 — 13.12.2026 (test bekliyor)
- **Çay bahçesinde otur (E3).** Çay bahçelerindeki katlanır sandalye ve taburelerin yanında E → masaya dönük oturursun; parktaki bank gibi saat hızlı akar, enerji yavaşça dolar, W/A/S/D ya da E ile kalkarsın.
- **Otobüs durağında otur.** Durak saçağının altındaki bankta da E ile oturulur (otobüs beklerken).
- Oturak kaydı hücre ızgarasına geçti; çok sayıda sandalye olsa da arama hızlı.
- **Test:** Bir çay bahçesine git, kapıdan biraz uzak bir masanın sandalyesine yaklaş, E'ye bas. Sonra bir durağın bankında dene. Sandalyeye ters dönük ya da havada oturursan yaz.
- **Kapatma:** `systems/oturma.gd` `ENABLED = false` (tüm oturma).

## v427 — 13.12.2026 (test bekliyor)
- **Hastane, üniversite ve okullar kampüs oldu (L2-a).** İstanbul Üniversitesi, Çapa Tıp, Haseki, Kadıköy Şifa ortada ana bina, çevresinde ağaçlı bahçe ve yollar; 7 okulun çevresinde asfalt okul bahçesi, kenarında ağaç şeridi. Apartmanlar okulun duvarına yapışmıyor.
- **Kampüs çiti:** sınır boyunca alçak taş duvar, üstünde demir parmaklık, her 6 m'de taş ayak; her kenarın ortasında kapı. Duvar katı, kapıdan girilir.
- Sıkışık yerdeki 6 okul/kurum (çevresinde çok dükkân olan) kampüse çevrilmedi.
- **Test:** M haritasında Çapa Tıp Fakültesi ya da Kadıköy Lisesi'ne git; bahçe, çit ve kapıyı gör, kapıdan içeri yürü. Kapı bulamazsan ya da içeride kalırsan yaz.
- **Kapatma:** çit `world3d/kampus_cit3d.gd` `ENABLED = false`; bahçe karoları: `git checkout c41d34d -- data/tiles.png data/mapview.png` (araç `tools/kampus.py`).

## v426 — 13.12.2026 (test bekliyor)
- **Haritada olmayan gerçek parklar eklendi.** Saraçhane Parkı (Atatürk Bulvarı'nın batısı), Gezi Parkı (Taksim Meydanı'nın kuzeyi), Abbasağa Parkı (Beşiktaş), Yoğurtçu Parkı (Kadıköy güneyi): yeşil alan, ortada meydancık, çapraz yollar, bankta oturulabilir.
- **Barbaros Meydanı:** Beşiktaş iskelesinin yanında ağaçlı kenarlı açık meydan.
- Beşi de M haritasında ve mekân listesinde görünüyor (yeni mekân id 478-482).
- **Test:** M haritasında Gezi Parkı'nı işaretle, Taksim'den yürü; Kadıköy'de Yoğurtçu Parkı'na git.
- **Geri alma:** `git checkout ed9a525 -- data/tiles.png data/mapview.png data/venues.json` (araç `tools/park_ekle.py`).

## v425 — 13.12.2026 (test bekliyor)
- **Parklar ve meydanlar gerçek boyutta (Ali, 12.12 "her boş alana bina dikme").** Cihangir, Tepebaşı, Fenerbahçe, Esentepe, Yeldeğirmeni parkları ve Yedikule Bostanı artık apartman arasında birkaç karo değil; sokak ızgarasına hizalı yeşil alan, ortada meydancık ve yürüyüş yolları.
- **Meydanlar açıldı:** Taksim, Galatasaray, Beyazıt, Kumkapı, Karaköy, Sultanahmet, Kadıköy Boğa Heykeli meydanları ve Yenikapı Etkinlik Alanı geniş, kenarları ağaçlı. Beşiktaş, Kadıköy, Üsküdar, Karaköy, Kabataş iskelelerinin önünde iskele meydanı.
- **Moda Sahili ve Parkı** kıyıdan 770 m içerideydi; Kadıköy'ün güneyindeki kıyıya taşındı.
- Harita denetimi: hata 13 → 12, uyarı 19 → 17 (parkta yeşil yok uyarıları kalktı).
- **Test:** M haritasında Kadıköy, Beşiktaş ve Taksim'e bak; Beşiktaş iskelesinden çıkınca önünde meydan olmalı. Cihangir Parkı'nda yürü.
- **Geri alma:** veri değişikliği (`tools/park_meydan.py`); `git checkout 27bdb83 -- data/tiles.png data/mapview.png data/venues.json`.

## v424 — 13.12.2026 (test bekliyor)
- **Hipodrom'un anıtları geldi.** Sultanahmet Camii'nin yanındaki uzun meydanın ortasında, kuzeydoğudan güneybatıya: sekizgen, yeşil sütunlu, bakır kubbeli Alman Çeşmesi; mermer kaideli 20 m'lik pembe granit Dikilitaş (yüzlerinde hiyeroglif şeritleri); çukurda korkuluklu bronz Yılanlı Sütun; 32 m'lik kaba taş Örme Dikilitaş.
- Kaideler katı, çevreleri demir korkuluklu; gece projektörle aydınlanıyor.
- **Test:** Sultanahmet Meydanı'ndan Hipodrom'a yürü, dört anıtı sırayla gör; F7 ile üstten bak. Bir anıt yola ya da binaya taşıyorsa yaz.
- **Kapatma:** `world3d/hipodrom3d.gd` `const ENABLED: bool = true` → false.

## v423 — 13.12.2026 (test bekliyor)
- **Topkapı Sarayı gerçek planıyla (Ali, 12.12 "hiç olmamış").** Beyaz saray kutusu gitti. Ayasofya'nın arkasındaki Bab-ı Hümayun'dan girip ağaçlı 1. avludan (Aya İrini kilisesi solda) iki sivri külahlı kuleli Babüsselam'a yürüyorsun.
- **2. avlu:** servi sıraları, sağda 10 kubbeli ve bacalı uzun saray mutfakları (revaklı), solda Kubbealtı ve sivri külahlı Adalet Kulesi, arkasında kubbeli Harem köşkleri.
- **3. ve 4. avlu:** geniş saçaklı Babüssaade kapısı, Arz Odası, III. Ahmed Kütüphanesi, iki yanda kubbecikli Enderun revakları, Has Oda ve Hazine; en uçta Bağdat ve Revan köşkleri, yaldızlı İftariye çardağı, Mecidiye Köşkü.
- Duvarlar ve köşkler katı (içinden geçilmez), kapı geçitleri açık. Kubbeler kurşun, gece projektörle aydınlanıyor. v422 haritası Harem ve Aya İrini altını da meydan yaptı (ağaç binanın içinden çıkmasın).
- **Test:** M haritasında Topkapı Sarayı'nı işaretle, yürüyerek Bab-ı Hümayun → Babüsselam → Babüssaade sırasıyla geç; F7 ile üstten bak. Kapılardan geçemezsen ya da bir köşk havada/gömük duruyorsa yaz.
- **Kapatma:** `world3d/topkapi3d.gd` `const ENABLED: bool = true` → false (eski beyaz saray kutusu döner).

## v422 — 13.12.2026 (test bekliyor)
- **Tarihi yarımada gerçek plana göre açıldı (Ali, 12.12).** Topkapı Sarayı artık apartman arasında değil: Sarayburnu'na kadar sur içi bahçe, ortada eksen boyunca saray avluları. Batısında Gülhane Parkı (çınarlı ana yol, havuz meydanı, Sarayburnu'na inen yol).
- **Sultanahmet:** Ayasofya ile Sultanahmet Camii arasında park ve şadırvan meydanı, caminin kuzeybatısında uzun Hipodrom meydanı; Ayasofya'nın çevresi açık meydan.
- **Landmark camiler Yeni Camii gibi:** Sultanahmet, Süleymaniye, Ayasofya, Mihrimah Sultan, Nusretiye ve Aksaray Valide çevresinde kıbleye hizalı meydan + ağaçlı bahçe kuşağı. **Süleymaniye** Atatürk Bulvarı'nın üstündeydi; gerçekteki gibi bulvarın doğusuna, Haliç'e bakan sırta taşındı.
- **Kıyılar:** suya bitişik bina yok; 2 karo sahil yolu + ağaçlı şerit. Kennedy Caddesi'nin deniz tarafı (Sarayburnu–Ahırkapı) baştan sona sahil parkı. Kapalıçarşı'nın çevresinde sokak halkası.
- M haritası ve minimap aynı düzeni gösteriyor (yeşil Gülhane/Topkapı, Sultanahmet meydanları).
- **Test:** M haritasında Sultanahmet'e bak (Google haritasıyla karşılaştır). Sonra F7 ile Topkapı Sarayı, Ayasofya, Sultanahmet ve Süleymaniye üstünden uç: camilerin çevresi açık mı, yol-bina-cami kesişmesi kaldı mı? Sirkeci Orient Pansiyon gar yanına taşındı.
- **Risk / kapatma:** karo değişikliği veri dosyasında (`data/tiles.png`, `data/mapview.png`, araç `tools/sehir_plan.py`); geri almak için `git checkout ca6e622 -- data/tiles.png data/mapview.png data/venues.json`. Saray avlularında şimdilik eski beyaz saray kutusu duruyor (Topkapı modeli sıradaki sürüm).

## v421 — 13.12.2026 (test bekliyor)
- **Tarihi bölgede gökdelen kalmadı (Ali, 12.12).** Karaköy-Galata, Aksaray-Laleli ve Çapa'daki cam kuleler kaldırıldı; yerlerine taş apartman ve eski ev geliyor. Semt tablosu dışında kalan Beyoğlu dokusunda da plaza çıkmıyor, Kadıköy'de çok seyrek. Plazalar yalnız Taksim, Beşiktaş, Mecidiyeköy, Zincirlikuyu ve Bahariye'de kaldı.
- **Kapalıçarşı'nın çevresi alçak han sırası.** Çarşının 6 karo (36 m) çevresindeki binalar 4-5 katlı apartman yerine 1-2 katlı taş han; apartmanlar artık çarşının damına yapışmıyor.
- **Test:** F7 hayalet modla Galata Kulesi'nin üstüne çık, çevrede gri cam kule görmemelisin. Kapalıçarşı'nın üstünden bak: kurşun kubbeler alçak taş hanlarla çevrili olmalı.
- **Kapatma:** gökdelen: `data/semtler.json` plaza değerleri ve `world3d/buildings3d.gd` `PLAZA_P`; çarşı çevresi: `world3d/kapalicarsi_dis3d.gd` `CEVRE_ALCAK = false`.

## v420 — 12.12.2026 (test bekliyor)
- **İç mekân lambaları gölge atıyor (gerçekçilik işi).** Dükkân, kahvehane, lokanta ya da cami içindeyken gölge kalitesi Yüksek ise sana en yakın tavan lambası, Ultra ise en yakın iki lamba gerçek gölge düşürüyor: masa, sandalye, tezgâh ve insanların gölgesi yere ve duvara vuruyor.
- İçeride yürüdükçe gölge atan lamba sana yakın olana geçiyor; sınırda pırpır etmesin diye yeni lamba belirgin şekilde yakın olunca değişiyor.
- Düşük ve Orta kalitede ve dışarıda değişiklik yok (FPS bütçesi).
- **Test:** Esc → gölge kalitesini (Y) Yüksek yap, bir kahvehaneye ya da lokantaya gir; masaların altında ve oturanların arkasında gölge görmelisin. FPS belirgin düşerse yaz.
- **Kapatma:** `world3d/ic_golge3d.gd` `const ENABLED: bool = true` → false.

## v419 — 11.12.2026 (test bekliyor)
- **Bankta oturma (E3).** Park banklarının ve cami çevresindeki bankların yanında alttaki kart "Bank · E ile otur" diyor. E'ye basınca karakter bankın ortasına, sırtı arkalığa dönük oturuyor: eller dizlerde, ara sıra öne eğilip etrafı seyrediyor.
- Otururken saat 3 kat hızlı akıyor, enerji yavaşça doluyor, ara sıra martı, kedi ya da yoldan geçen biriyle küçük bir an yaşanıyor.
- W/A/S/D ya da E ile kalkılıyor; karakter bankın önüne çıkıyor. Mekân kapısının dibindeki bankta E yine mekâna girer.
- **Test:** bir parka ya da Yeni Camii çevresine git, banka yaklaş, E'ye bas. Karakter havada kalıyor ya da bankın içine gömülüyorsa ekran görüntüsü at (oturma yüksekliği `systems/oturma.gd` `OTURAK_Y`).
- **Kapatma:** `systems/oturma.gd` `const ENABLED: bool = true` → false.

## v418 — 11.12.2026 (test bekliyor)
- **Esnafla seçenekli konuşma (E2).** Yürürken bir kaldırım işgaline Q'ya basınca artık anında uyarı yapılmıyor; esnafla konuşma penceresi açılıyor. Esnafın adı (Bakkal Remzi, Çaycı Necdet...) ve işgal türü yazıyor, esnaf bir laf ediyor, sen 1-4 ile cevap seçiyorsun: **Kibar**, **Sert**, **Şaka** ya da **el koy**.
- Her seçimin esnaf cevabı ve itibar etkisi ayrı: kibar esnafı sevindiriyor, sert amiri memnun edip esnafı küstürüyor, şaka vicdanına iyi geliyor, el koymak malı topluyor.
- Bazen (%30) esnaf ikram teklif ediyor (çay, kolonya, çekirdek, tişört). O zaman iki "rüşvete kapalı" cevap ve bir "ikramı al, göz yum" seçeneği çıkıyor; göz yumarsan işgal yerinde kalıyor, vicdan -3, amir -1.
- Araçtan camdan uyarı, zaten uyarılmış işgal ve E ile toplama eskisi gibi anında. Görev sayaçları konuşmadan sonra eskisi gibi ilerliyor.
- **Test:** bir sandalye ya da tezgâh işgaline yürü, Q'ya bas; pencere açılmalı, 1-4 ile seç, esnafın cevabı gelmeli, işgalin çerçevesi yeşile dönmeli. Birkaç kez dene, ikram çıkınca seçenekler değişmeli. Replikler `data/diyalog_secenek.json`'da.
- **Kapatma:** `systems/diyalog_secim.gd` `const ENABLED: bool = true` → false (Q eskisi gibi anında uyarır).

## v417 — 11.12.2026 (test bekliyor)
- **Taş binalarda köşe taşı dişlemesi (L1-d, gerçekçilik).** İki cephesi de sokağa bakan taş apartmanların köşelerinde, zemin kat silmesinden saçağa kadar iri kesme taş bloklar: bir sıra uzun kol bir yüzde, kısa kol öbür yüzde, sonraki sırada yer değiştiriyor (Beyoğlu, Galata ve Karaköy kâgir binalarındaki "dişli" köşe).
- Bloklar cepheden 3,5 cm taşıyor, duvardan bir ton açık, aralarında ince derz var. Gün ışığında köşe kabartması gölge yapıyor.
- **Test:** Galata ya da Karaköy'de bir sokak kavşağında taş binanın köşesine bak: köşeden yukarı merdiven gibi dişli açık renk bloklar görmelisin. Pencere ya da balkonla çakışan köşe olursa ekran görüntüsü at.
- **Kapatma:** `world3d/kose_tasi3d.gd` `const ENABLED: bool = true` → false.

## v416 — 11.12.2026 (test bekliyor)
- **Kadınlar mahfili (L1-a).** Camilerin giriş duvarı boyunca, kapının üstünden geçen ahşap döşemeli üst galeri: altında ahşap kirişli tavan, önünde mermer kaideli ve başlıklı payeler, galerinin önünde ahşap kafes korkuluk.
- Sol uçta duvar boyunca galeriye çıkan mermer merdiven. Galeriye çıkılmıyor (yalnız görünüm); payeler ve merdivenin içinden geçilmiyor.
- Kapı önü boş: içeri girince payelere çarpmadan düz yürünüyor. Ayasofya'da yok (onun galeri katı ayrı iş).
- **Test:** herhangi bir camiye gir, arkana dön: kapının üstünde kafesli galeri ve solda merdiven görmelisin. Pencereyi, görevliyi ya da müezzin mahfilini kapatıyorsa ekran görüntüsü at.
- **Kapatma:** `world3d/ic_sablon/cami_mahfil_ic.gd` `const ENABLED: bool = true` → false.

## v415 — 11.12.2026 (test bekliyor)
- **Cami içinde yarım kubbeler (L1-a).** Dışarıdan yarım kubbeli görünen camilerin içinde de artık büyük kemerlerin arkasında yarım kubbe var: Yeni Camii ve Sultanahmet'te dört yanda, Süleymaniye ve Ayasofya'da kıble ekseninde iki tane.
- Yarım kubbelerin içi kalem işi: tepeden eteğe ışınsal dilimler, rumi motifleri, eteğinde sivri kemerli pencere dizisi (gündüz aydınlık, gece sönük). Ayasofya'da altın mozaik tonunda.
- Ağız kenarında taş silme, her yarım kubbenin altında iki ince taşıyıcı paye (altları çini, içinden geçilmez).
- **Test:** Yeni Camii'ye gir, kubbenin altına geç ve dört yana bak: her kemerin ardında yukarı doğru kavislenen bir yarım kubbe görmelisin. Payeler kapıyı, mihrabı ya da minberi kapatıyorsa ekran görüntüsü at.
- **Kapatma:** `world3d/ic_sablon/cami_yarim_ic.gd` `const ENABLED: bool = true` → false.

## v414 — 11.12.2026 (test bekliyor)
- **Ayasofya'nın duvarları renkli mermer (gerçekçilik işi).** Ayasofya'nın içinde İznik çinisi ve kesme taş yerine, galeri hizasına kadar Bizans usulü "kitap açılımlı" mermer levhalar var. Aynı bloktan kesilmiş iki levha ayna gibi yan yana durduğu için damarlar simetrik.
- Levha sıraları beyaz (Prokonnesos), pembe ve yeşil mermer, aralarında koyu yeşil çerçeve şeritleri. Cilalı yüzey avize ışığını yansıtıyor.
- Galerinin üstünde yaşlanmış, yer yer altın mozaik kalıntılı sıva var. Fil ayakları da aynı mermerle kaplı. Diğer camiler değişmedi.
- **Test:** Ayasofya'ya gir, duvarlara yakından bak: simetrik damarlı büyük levhalar görmelisin.
- **Kapatma:** `world3d/ic_sablon/cami_malzeme_ic.gd` `const MERMER_ON: bool = true` → false.

## v413 — 11.12.2026 (test bekliyor)
- **Kandil geceleri camiler süsleniyor (L1-b).** Diyanet takvimine göre Regaip (10 Aralık), Miraç (4 Ocak), Berat (22 Ocak) ve Kadir (5 Mart) gecelerinde şerefe kandilleri her zamankinden çok daha parlak yanıyor.
- İki minareli camilerde o gece mahya da geriliyor ve "KANDİLİNİZ MÜBAREK" yazıyor; minareler arası kısaysa "MÜBAREK GECE". Ramazan'da mahya yine Ramazan yazısını gösteriyor.
- **Test:** Oyunun 10. günü (10 Aralık, Regaip Kandili) akşam 20:00'den sonra Yeni Camii ya da Süleymaniye'ye bak; mahya ve parlak şerefeler görünmeli. Ertesi gece sönmeli.
- **Kapatma:** `world3d/cami_kandil3d.gd` `MAHYA_ON` (mahya) ya da `ENABLED` (hepsi) → false.

## v412 — 11.12.2026 (test bekliyor)
- **Ayasofya'nın içi kendine özgü oldu (L1-a).** Kubbe artık Osmanlı kalem işi değil, Bizans altın mozaiği: binlerce küçük sırlı taş, her biri ışığı biraz farklı yansıtıyor. Kubbe eteğinden tepeye 40 kaburga uzanıyor, tepede yeşil zeminli altın halkalı yazı madalyonu var.
- **Sekiz dev hat levhası:** dört fil ayağının harime bakan yüzlerinde, galeri hizasında asılı. Koyu yeşil zemin, altın çerçeve, altın hat kıvrımları var. Gerçekteki levhalar 7,5 m çapında, 1850'lerde asıldı.
- Diğer camilerin içi değişmedi.
- **Test:** Ayasofya'ya gir, yukarı bak. Kubbe altın gibi parlamalı, ayakların üstünde yuvarlak yeşil levhalar olmalı. Levha ayağın içine gömülü ya da havada kalmışsa ekran görüntüsü at.
- **Kapatma:** `world3d/ic_sablon/ayasofya_ic.gd` `const ENABLED: bool = true` → false.

## v411 — 11.12.2026 (test bekliyor)
- **Cami avlusu taş döşeme (gerçekçilik işi).** Avluların zemini artık şehir meydanı karosu değil. 1,4 × 0,9 m'lik mermer ve küfeki plakalar sıra sıra şaşırtmalı dizili, aralarında ince koyu derz var, kenarları hafif yuvarlatılmış.
- Plakaların her birinin tonu biraz farklı, yer yer mermer damarı görünüyor. Kapıdan harime giden orta aks ve şadırvanın çevresi yıllarca basılmaktan parlamış, köşelerde kir birikmiş.
- Döşeme yokuşta araziyi izliyor; kaideli camilerde düz terasta kalıyor. Avlu güvercinleri de döşemenin üstüne oturtuldu.
- **Test:** Süleymaniye ya da Yeni Camii avlusuna gir, yere bak. Döşeme bir yerde titreşirse (şehir zeminiyle çakışma) ya da havada kalırsa ekran görüntüsü at.
- **Kapatma:** `world3d/avlu_zemin3d.gd` `const ENABLED: bool = true` → false.

## v410 — 11.12.2026 (test bekliyor)
- **Minare şerefelerinde kandiller (L1-b).** Her minarenin her şerefesinin korkuluğunda bir sıra sıcak sarı ampul var. Akşam karanlığında yanıyor, sabah sönüyor; gece Haliç'ten bakınca minareler ışık halkalarıyla görünüyor.
- **Ramazan'da mahya:** iki ya da daha çok minaresi olan camilerde en uzak iki minarenin arasına sarkık bir ampul ipi geriliyor, altında ışıklı yazı asılı ("ORUÇ SABIRDIR", "KOMŞUNU UNUTMA", "PAYLAŞ"...). Yazı minarelerin arası uzunsa daha uzun seçiliyor. Yalnız oyun takviminde 8 Şubat - 9 Mart (2027 Ramazanı) gecelerinde görünüyor.
- **Test:** Akşam 20:00'den sonra Yeni Camii, Süleymaniye ya da Sultanahmet'e uzaktan bak; şerefelerde sarı halkalar olmalı. Mahyayı görmek için oyunda Şubat'a gelmek gerekiyor; ondan önce görünmemesi doğru.
- **Kapatma:** `world3d/cami_kandil3d.gd` `const ENABLED: bool = true` → false. Yalnız mahya için `MAHYA_ON`.

## v409 — 11.12.2026 (test bekliyor)
- **Namaz vaktinde camide cemaat var (L1-a).** Beş vakitte (sabah 06:45, öğle 13:05, ikindi 15:20, akşam 17:40, yatsı 19:10) vakitten 5 dakika önceden 22 dakika sonrasına kadar harimde imam mihrabın önünde, cemaat arkasında saf saf duruyor.
- Saflar birlikte kıyam, rükû, secde ve oturuş yapıyor. Herkes aynı anda eğilip kalkıyor, iki rekatta bir oturuşa geçiyor.
- Cuma öğlesi 6 saf dolu, sabah tek saf, diğer vakitlerde 2 saf. Fil ayaklarının ve minberin olduğu yere kimse durmuyor.
- Namaz sırasında fısıltılar kesiliyor, yerine sessiz gözlem satırları çıkıyor. Kapının dibinde bekleyen bir turist var.
- **Test:** Saati 13:00'e getir ve Yeni Camii'ye gir (Cuma günü daha kalabalık). Secdede kafa yere gömülüyor ya da dizler havada kalıyorsa ekran görüntüsü at; açılar `world3d/karakter3d.gd` NAMAZ_* satırlarında.
- **Kapatma:** `world3d/ic_sablon/cami_ici3d.gd` `const NAMAZ_ON: bool = true` → false.

## v408 — 11.12.2026 (test bekliyor)
- **Ayasofya'nın payandaları gerçek biçiminde (L1-f).** Yan duvarlardaki 8 dev destek artık düz kutu değil. Duvar dibinde tam yükseklikte başlıyorlar, dışa doğru iki eğimle alçalıyorlar, ortada kısa bir dik basamak var. Mimar Sinan'ın 16. yüzyılda yapıyı ayakta tutmak için eklediği kademeli Osmanlı payandaları gibi duruyorlar.
- Siluet uzaktan da değişti: Sultanahmet Meydanı'ndan bakınca Ayasofya'nın yanları basamak basamak iniyor.
- **Test:** Sultanahmet Meydanı'ndan Ayasofya'nın uzun yanına bak; payandalar eğimli inmeli. Bir payanda havada kalır ya da içinden geçilirse ekran görüntüsü at.
- **Kapatma:** `world3d/cami3d.gd` `const PAYANDA_EGIK: bool = true` → false (eski kutular döner).

## v407 — 11.12.2026 (test bekliyor)
- **Kapalıçarşı'da tonozun altına yağmur yağmıyor (L2-b).** Çarşı sokaklarına girince yağmur damlaları kesiliyor. Dışarıda yağmur sürerken tonozun altındaki zemin kuru kalıyor: birikinti yok, taşlar koyulaşmıyor.
- **Kapılarda gerçek ad levhası:** her kapının yeşil levhasında altın harflerle "KAPALIÇARŞI", altında kapının adı ve numarası. Adlar kapının yönüne göre: batıda Beyazıt, doğuda Nuruosmaniye, kuzeydoğuda Mahmutpaşa, kuzeybatıda Örücüler, güneyde Çarşıkapı / Fesçiler / Kalcılar Hanı, kuzeyde Mercan.
- **Test:** Yağmurlu bir günde (ya da yağmur başlayınca) Kapalıçarşı'ya batı kapısından gir; içeride damla görmemelisin, zemin kuru olmalı. Kapının üstündeki levhayı içeriden ve dışarıdan oku.
- **Kapatma:** `world3d/kapalicarsi_dis3d.gd` `const YAGMUR_ON: bool = true` (yağmur/kuru zemin) ve `const LEVHA_ON: bool = true` (levhalar) → false; hepsi `ENABLED`.

## v406 — 11.12.2026 (test bekliyor)
- **Camiye pencereden gün ışığı süzülüyor (L1-a, gerçekçilik işi).** Gündüz, güneşin vurduğu yandaki duvar pencerelerinden, kıble duvarından ve kubbe kasnağındaki pencerelerden eğik ışık huzmeleri iniyor. Yönleri dışarıdaki güneşle aynı ve gün içinde dönüyor.
- Huzmelerde yavaşça dönen toz ve arada parlayan zerreler var. Işığın halıya düştüğü yerde yumuşak kenarlı sıcak bir leke oluşuyor.
- Sabah ve akşam huzmeler uzun ve turuncu, öğlen kısa ve beyaz. Yağmurda çok sönük, gece hiç yok.
- **Test:** Gündüz (10:00-16:00 arası iyi) Yeni Camii ya da Süleymaniye'ye gir. Kubbenin altında çapraz inen ışık sütunları görmelisin. Işık duvardan dışarı taşarsa ya da ekran bembeyaz parlarsa ekran görüntüsü at.
- **Kapatma:** `world3d/ic_sablon/cami_isik_ic.gd` `const ENABLED: bool = true` → false.

## v405 — 11.12.2026 (test bekliyor)
- **Cami çarpışma denetimi gerçek ölçüde (L1-e, araç işi; oyunda görünür değişiklik yok).** `tools/carpisma_denetim.py` camileri artık 20×20 m kutu saymıyor: `data/camiler.json`'daki harim, son cemaat revakı ve avlu ölçüleriyle, kıble yönüne döndürülmüş olarak ölçüyor.
- Denetim cami ayak izinin altına cadde, su ya da ray düşünce uyarı veriyor. Yarımadada 3 cami çıktı: Aksaray Valide Sultan (20 karo cadde), Mesih Ali Paşa (12), Gazi Atik Ali Paşa (1).
- **Test:** Oyunda Aksaray Valide Sultan Camii'ne bak (Aksaray kavşağı). Avlu ya da duvar caddenin üstüne taşmışsa ekran görüntüsü at.
- **Kapatma:** yok; yalnız denetim aracı değişti.

## v404 — 11.12.2026 (test bekliyor)
- **Camilerin çevresi yeşillendi (L1-c).** Gerçek ölçülü her caminin duvarlarının 6-7 m dışında, meydan zemininde yaşlı çınarlar var: kalın alacalı gövde, 5,5 m'de dallanma, ~11 m genişliğinde taç. Taçlar cadde ağaçları gibi rüzgârda sallanıyor, Aralık'ta sararmış.
- **Duvar diplerinde banklar:** dökme demir ayaklı ahşap banklar camiye bakıyor (1,8 m, oturak 45 cm). Taç kapının, yan kapıların ve dükkân kapılarının önü boş bırakıldı.
- Ağaçlar ve banklar katı: oyuncu da yayalar da içinden geçmiyor.
- **Avluda güvercinler:** şadırvanın çevresinde 14-25 güvercin gagalıyor; 3 m'ye yaklaşınca sekerek kenara kaçıyorlar, hava kararınca çekiliyorlar. Avlusu olmayan camide kapının önündeler.
- **Test:** Süleymaniye, Sultanahmet ya da Yeni Camii'nin çevresinde dolaş. Ağaç bir binanın, yolun ya da kapının içine düştüyse veya bank duvara gömüldüyse ekran görüntüsü at. Avluda güvercinlerin arasından yürü.
- **Kapatma:** `world3d/cami_cevre3d.gd` `const ENABLED: bool = true` → false.

## v403 — 11.12.2026 (test bekliyor)
- **Cami içi malzeme (L1-a, Ali'nin Yeni Camii isteği).** Duvarların alt 2,6 metresi artık İznik çinisi: 25 cm'lik sırlı karolar, kobalt mavi ve firuze çiçek göbekleri, karolar birleşince köşelerde yeni motif, üstte lacivert yazı kuşağı. Sırlı yüzey avize ışığında parlıyor.
- **Üst duvarlar kesme taş:** şaşırtmalı sıralar, ince derzler, taştan taşa hafif renk farkı; tavana 1 m kala kırmızı-lacivert kalem işi kuşak. Fil ayakları da altta çini, üstte taş.
- **Kubbeyi taşıyan dört büyük kemer:** fil ayağından fil ayağına, kırmızı-beyaz almaşık kemer taşları, üstü tavana kadar taş dolgu. Harim artık tek kutu oda gibi değil, kubbe altı ayrı bir mekân gibi görünüyor.
- Ön duvardaki dükkân vitrini ve tül perde cami içinde artık görünmüyor (çini ve taşın arkasında kaldı).
- **Test:** Yeni Camii'ye avludaki kapıdan gir (E); duvar diplerinde mavi çini, yukarıda taş blokları, kubbenin dört yanında çizgili kemerler görmelisin. Kemer ya da çini bir yerde havada kalırsa ya da titreşirse ekran görüntüsü at.
- **Kapatma:** `world3d/ic_sablon/cami_malzeme_ic.gd` `const ENABLED: bool = true` → false.

## v402 — 11.12.2026 (test bekliyor)
- **Cami kapıları artık düz siyah değil (Ali 10.12).** Taç kapı: mermer çerçeve içinde çift kanatlı ceviz kapı, her kanatta üç göbekli pano, pirinç tokmaklar, üstte yeşil zeminli kitabe şeridi.
- **Cami pencereleri cam oldu:** gündüz gökyüzünü hafifçe yansıtıyor, akşam 18.30'dan sonra içeriden sarı ışıkla yanıyor. Her pencerede mermer söve, lento ve denizlik; zemin sırasında demir parmaklık. Kasnak ve minare kaidesi pencereleri de camlı.
- **Hayalet modundan inince (T) karakter duvar dibine konmuyor:** önce çevresinde 2,5 m boşluk olan yer aranıyor, yoksa eskisi gibi en yakın yürünebilir nokta.
- **Test:** Yeni Camii ya da Süleymaniye'nin taç kapısına yaklaş; kapıda ahşap panolar seçilmeli. Akşamı bekle, pencereler yanmalı. F7 ile hayalete geç, bir bina köşesine yakın T'ye bas; karakter duvardan biraz açıkta inmeli.
- **Kapatma:** kapı/pencere `world3d/cami3d.gd` `const KAPI_PENCERE: bool = true` → false; iniş `world3d/hayalet3d.gd` `const BOSLUK: float = 20.0` → 0.0.

## v401 — 11.12.2026 (test bekliyor)
- **Araçla devriye (A1-b).** Zabıta aracındayken **J** (telsiz) amirlikten 4 noktalı bir devriye hattı ister. Noktalar 200-500 m arayla, araç girebilen yollarda seçilir; sarı hedef mini haritada ve ışık sütunuyla gösterilir, üstteki görev kartında kalan metre ve saniye yazar.
- Üç tür nokta var: **kontrol** (araçla yanından geç), **işgal** (Q ile camdan uyar ya da inip E ile topla), **acil** (kısa süre; G ile siren açık varırsan amir ayrıca memnun).
- Her nokta +60 ₺; hat bitince Amir +1 (acile sirenle yetiştiysen +2), hiç sert çarpışma yoksa +100 ₺ prim. Süre biterse ya da 3 sert çarpışmada devriye başarısız olur, kırmızı kart 6 sn sonra kapanır. Günde en çok 3 devriye; devriyeyi bırakmak için J'ye 3 sn içinde iki kez bas (Amir -1).
- **Test:** amirliğin önündeki araca bin (F), J'ye bas; bandı ve sarı hedefi gör, noktalara sür. İşgal noktasında yavaşla, Q'ya bas; sayaç ilerlemeli. Bir ayakta oyalanıp süreyi bitir; kart kırmızı olup kapanmalı.
- **Kapatma:** `systems/arac_devriye.gd` `const ENABLED: bool = true` → false.

## v400 — 11.12.2026 (test bekliyor)
- **Zabıta aracında hasar görünümü (A1-c).** Duvara ya da araca her çarpışta kaportada hasar birikir: ince açık çizikler, ezik gölgeleri ve tampon köşelerinde boya atığı (hafif çarpma %10, sert çarpma %25). Hasar yalnız senin aracında; trafikteki araçlar etkilenmez.
- Araç her sabah amirlikteki park yerine atölyeden onarılmış olarak gelir.
- **Test:** aracı birkaç kez duvara sür; kaportada çizik ve koyu lekeler belirmeli. Yeni günde temiz olmalı.
- **Kapatma:** `main.gd` `_on_car_crash` içindeki `car.hasar` satırı silinirse hasar birikmez.

## v399 — 11.12.2026 (test bekliyor)
- **Lastik cıyaklaması (A1-c).** El freniyle ya da savrularak giderken lastik sesi çıkıyor: kayma ne kadar sertse o kadar yüksek, hızlandıkça perdesi biraz artıyor; kayma bitince çeyrek saniyede sönüyor. Ses Python ile üretildi (`sfx/lastik.wav`, 50 KB).
- Ses ayarlarındaki efekt düzeyine uyuyor.
- **Test:** düz yolda hızlan, A/D ile birlikte Space'e bas; iz çıkarken cıyaklama duyulmalı, durunca kesilmeli.
- **Kapatma:** `world3d/lastik_izi3d.gd` `const SES: bool = true` → false (iz kalır, ses gider).

## v398 — 10.12.2026 (test bekliyor)
- **Lastik izi (A1-c).** Zabıta aracı el freniyle ya da savrularak giderken arka tekerlerin altında asfalta koyu, 22 cm genişliğinde iz kalıyor; kayma ne kadar sertse iz o kadar koyu. İzler 90 saniyede silikleşiyor (en çok 360 parça, eskiler sırayla yerini yenisine bırakır).
- **Test:** düz yolda hızlan, A/D ile birlikte Space'e bas; aracın arkasında yay çizen iki koyu iz görmelisin.
- **Kapatma:** `world3d/lastik_izi3d.gd` `const ENABLED: bool = true` → false.

## v397 — 10.12.2026 (test bekliyor)
- **El freni ve savrulma (A1-c, gerçekçilik).** Araçta Space el freni: arka teker kilitlenir, araç saniyede ~15 m/sn² yavaşlar; direksiyonla birlikte çekersen kuyruk savrulur ve araç bir süre yana kayarak döner (dar sokakta 90° dönüş).
- Hızlı virajda (yaklaşık 70 km/s üstü) araç artık raydaymış gibi dönmüyor: hızın bir kısmı yanal kayma olarak kalıp yavaşça toparlanıyor. Duvara çarpınca kayma sıfırlanıyor.
- Araç kartında "Space el freni" yazıyor.
- **Test:** Kennedy Caddesi gibi düz yolda hızlan, A/D ile birlikte Space'e bas; araç savrulmalı. Yavaşken normal dönüş eskisi gibi olmalı.
- **Kapatma:** `world/player_car.gd` `const KAYMA: bool = true` → false.

## v396 — 10.12.2026 (test bekliyor)
- **Araçtan camdan uyarı (A1-b).** Zabıta aracıyla yavaş giderken (5 m/sn altı) 13 m içinde kaldırım işgali varsa alttaki kart "Kaldırım işgali (araçtan) · Q: camdan uyar" der. Q'ya basınca hafif korna, esnafın cevabı balonla çıkar, görev sayacı (ör. Sicilin Başı 4 işgal) ilerler.
- Hızlı giderken Q: "Bu hızda camdan bağırırsan yalnız rüzgâr duyar." Toplamak için araçtan F ile inmek gerekiyor (uyarı esnafı az kızdırır, toplamak amiri sevindirir; denge aynı).
- **Test:** Sicilin Başı'nın Eminönü adımında araçla iskele meydanının kenarında yavaşla, Q ile işgalleri camdan uyar; sayaç artmalı.
- **Kapatma:** `main.gd` KEY_Q satırında `_camdan_uyar()` yerine eski `_patrol_act(false)`.

## v395 — 10.12.2026 (test bekliyor)
- **J: telsizle aracı çağır (A1-a).** Zabıta aracından uzaktaysan J'ye bas: nöbetçi memur aracı sana en yakın uygun yola, yolun yönüne paralel ve önü arkası boş park eder (oyun saatiyle 8 dakika geçer). Mini haritadaki beyaz-mavi kareye yürü, F ile bin.
- Araç 20 m içindeyse "zaten yanında" der; iki çağrı arası 2 dakika (gerçek zaman). İç mekânda, toplu taşımada ve araçtayken çalışmaz; yol yoksa "ana yola çık" der.
- Başlık ekranındaki tuş listesine J ve R (başarısız görevi yeniden dene) eklendi.
- **Test:** amirlikten uzaklaş (ya da hayaletle başka semte in), J'ye bas, mini haritada aracı bul, bin.
- **Kapatma:** `main.gd` `const ARAC_CAGIR: bool = true` → false.

## v394 — 10.12.2026 (test bekliyor)
- **Gece sokak lambaları dengelendi.** Lamba ışığı eskiden dibindeki yüzeyi (beyaz masa, araç tavanı, açık renk duvar) bembeyaz patlatıp hale saçıyor, 5 m ötede karanlığa düşüyordu. Şimdi menzil 10 m'den 13 m'ye çıktı, sönüm yumuşadı, parlaklık %40 azaldı: ışık sokağa yayılıyor, dibinde patlama yok.
- Lamba ışığının parlak yüzeylerdeki beyaz yansıması kısıldı. Hale (bloom) artık yalnız gerçekten parlayan şeylerde (lamba başı, far, neon) çıkıyor.
- **Pencereler artık dev beyaz dikdörtgen değil.** Gece yanan pencerelerin parlaklığı her hanede farklı ve loş (%30-65), iç ışık sıcak sarı; LED avizeli evler hafif soğuk beyaz.
- **Test:** akşam 18-20 arası dar bir ara sokakta dur: lamba altındaki masa ve araçlar seçilebilmeli, pencereler loş ve farklı tonlarda olmalı.
- **Kapatma:** `world3d/atmosphere3d.gd` lamba ayarları (omni_range, attenuation, energy) ve glow_hdr_threshold eski değerlere döndürülebilir; pencere parlaklığı `city.gdshader` "v394" satırları.

## v393 — 10.12.2026 (test bekliyor)
- **Kapalıçarşı yapıldı ve girilebiliyor.** Eskiden çarşının kapı noktası koca bina bloğunun ortasında kalıyordu (varılamıyordu); etraf da 4-5 katlı apartman cepheli sokaklardı. Şimdi gerçek alanına yakın 204 x 156 m'lik bir ayak izi (gerçekte ~30.700 m², 66 sokak) tek katlı taş dükkân sıralarına dönüştü.
- **Sokakların üstü kapalı.** Çarşı sokaklarının üstünde beşik tonoz var: içi krem, her 6 m'de kırmızı-krem taşlı kemer kuşağı, tepeden sarkan mozaik fenerler (gece yanar). Kavşaklarda düz örtü. Kamera tonozun altında kalıyor.
- Damda kurşun kubbecikler, ortada Cevahir Bedesteni havasında daha büyük, kasnaklı kubbe kümesi.
- **Kapılar:** çarşıya dış sokaktan girilen her yerde taş kapı var (kırmızı-krem kemer, korniş, yeşil-altın tuğra levhası). Batıdaki kapı (Beyazıt tarafı) çarşının noktası: kapıda E ile Kuyumcular Caddesi içi açılıyor.
- **Test:** haritada Kapalıçarşı'yı seç, batı kapısına git, tonozlu sokaklarda dolaş; kapıda E. F7 ile üstten kubbeleri gör.
- **Risk:** tonozun altında yağmur damlası düşebilir; kapı ayakları sokak kenarına biraz taşabilir. **Kapatma:** `world3d/kapalicarsi_dis3d.gd` `const ENABLED: bool = true` → false.

## v392 — 10.12.2026 (test bekliyor)
- **Kubbeler artık yumurta değil, yarım küre.** Tüm camilerde ve simge yapılarda (ana kubbe, yarım kubbe omuzları, köşe ve revak kubbecikleri, ağırlık kuleleri) kubbeler gerçek boyunun iki katı yüksekti; Godot'nun yarım küre ölçüsü yanlış okunuyordu. Şimdi kubbe yüksekliği yarıçapına eşit, alem tam tepede.
- Süleymaniye, Sultanahmet ve Yeni Camii'nin silueti gerçeğe yaklaştı: basık, geniş kubbe kademeleri.
- **Test:** F7 hayalet modla Süleymaniye ve Sultanahmet'in üstünden geç; kubbeler basık yarım küre olmalı, alemler kubbenin üstünde.
- **Kapatma:** `world3d/landmarks.gd` `_dome()` içinde `s.height = r` → `r * 2.0`.

## v391 — 10.12.2026 (test bekliyor)
- **Zabıta aracı mini haritada.** Araç park hâlindeyken mini haritada beyaz-mavi kare olarak görünüyor; uzaktaysa haritanın kenarında yönünü gösteriyor. Aracın nerede kaldığını artık arayıp bulmak gerekmiyor.
- Araç kullanımını genişletme işi (telsizle aracı çağırma, araçtan işgale müdahale, el freni ve kayma) yapılacaklara A1 olarak en üste eklendi.
- **Test:** amirlikten uzaklaş, mini haritada kareyi takip ederek araca dön, F ile bin.
- **Kapatma:** `main.gd` içinde `minimap.arac = ...` satırını sil.

## v390 — 10.12.2026 (test bekliyor)
- **Cami içi aydınlandı.** Eskiden 40 m'lik harimi dört uzak lamba aydınlatmaya çalışıyordu; gece zemin simsiyah, duvarlar koyu kahve görünüyordu. Şimdi 5.5 m yükseklikte yaklaşık 10 m arayla sıcak dolgu ışıkları, kubbeye yukarıdan dolgu ve avize çemberinin altını gerçekten aydınlatan ışık var. Krem duvarlar, mavi çini kuşağı, mihrap ve minber seçiliyor.
- **Halı ızgara görünümü kalktı.** Halı 1.2 m'lik damalı karolardan oluşuyordu, karo kenarları ışık alıp kırmızı-siyah ızgara çiziyordu; artık tek parça kırmızı halı, üstünde koyu kırmızı saf şeritleri ve ince altın kenar.
- **Test:** gece Yeni Camii'ye gir; zemin kırmızı halı, duvarlar açık renk olmalı, yukarı bakınca kubbe ve avize görünmeli.
- **Kapatma:** ışık çarpanı `world3d/ic_sablon/cami_ici3d.gd` içinde `set_meta("k", ...)` değerleri; eski hal için `data/ic_mekan.json`'dan "cami" kaydı silinir.

## v389 — 10.12.2026 (test bekliyor)
- **Yayalar artık birbirinin içinden geçmiyor.** 0.75 m'den yakın iki yaya yana çekiliyor; oyuncunun ve görev kişilerinin (Amir Rıza, nöbetçi memur) içine girmiyor, 1 m'de yön değiştiriyor. Bank, direk, kulübe gibi sokak eşyasının içine de yürümüyorlar.
- **Görev kişileri yan yana duruyor.** Amirlik önündeki Amir Rıza ile nöbetçi memur eskiden 1 m arayla, yer bulamayınca aynı noktada iç içe doğuyordu; artık en az 1.75 m arayla, boş yer bulana kadar halkayı büyütüyor.
- İsim etiketleri yan yana kişilerde farklı yükseklikte; "Amir Rıza" ve "Nöbetçi memur" yazıları üst üste binmiyor.
- Konuşma kutusu açıkken arkada mekân kartı ("Zabıta Amirliği...") görünmüyor.
- **Test:** yeni oyunda amirliğe git: iki kişi ayrı durmalı, adlar okunmalı. Kalabalık Eminönü'nde yayaların içinden geçmeye çalış.
- **Kapatma:** `world/yaya_ayrik.gd` `const ENABLED: bool = true` → false (yaya ayrımı).

## v388 — 10.12.2026 (test bekliyor)
- **Kaldırım işgalleri yalnız uygun yerde çıkıyor.** Masa, sandalye, tezgâh artık yalnız kaldırım/sokak, meydan ve rıhtımda; araç yolu, park, ray, köprü ve kumda çıkmaz. Engellerin (direk, bank, duvar) içine düşmez.
- **Cami içinde ve avlusunda işgal yok.** v369'da cami harimi ve avlusu haritada meydan sayıldığı için işgaller Yeni Camii'nin içine düşüyordu; artık her caminin harim, son cemaat yeri, avlu ve kaide alanı 3 m payla dışarıda tutuluyor, anıt karolarına 9 m'den yakın işgal çıkmıyor.
- **İç mekândayken dışarının yazıları görünmüyor.** Camide, kahvehanede, çarşıda dışarıdaki "Kaldırım işgali", mekân adı ya da araç yazısı çıkmaz; Q ile uyarı da çalışmaz.
- **Test:** Yeni Camii'ye gir, alttaki kartta yalnız caminin kendi yazıları olmalı; Eminönü meydanında işgaller caminin dışında, meydanda.
- **Kapatma:** `world/patrol.gd` `const SINIF: bool = true` → false.

## v387 — 10.12.2026 (test bekliyor)
- **Kamerayla yukarı bakılabiliyor.** Fareyi yukarı itince kamera eskiden yatay çizgide duruyordu; artık yere yakın kalıp başını kaldırıyor (yaklaşık 70°'ye kadar): minareler, kubbeler, cami içinde kubbe ve avize görülebilir.
- Birinci şahıs bakışta (V) yukarı bakış sınırı ~77°'ye çıktı; omuz üstü nişan bakışında da biraz yukarı bakılabiliyor.
- **Test:** Yeni Camii avlusunda fareyi yukarı it, minare ucunu gör; cami içinde kubbeye bak.
- **Kapatma:** `world3d/world3d.gd` `const PITCH_MIN: float = -0.75` → 0.05.

## v386 — 10.12.2026 (test bekliyor)
- **Zabıta aracı gerçekten sürülebiliyor.** Araç amirliğin yakınında artık ilk boş köşeye kuzeye bakarak değil, yola ve yolun yönüne paralel, önü arkası 6 m boş olacak şekilde park ediliyor (eskiden dar ara sokakta sıkışıp kalıyordu).
- Duvara sürtünce araç geri sekip durmak yerine duvar boyunca kayıyor; köşeyi sıyırırsan yoluna devam edersin. Dar yerde gaz/geri + direksiyonla yavaş manevra yapılabiliyor; sıkışık doğarsa her yöne çıkabiliyor.
- Araca 15 m'den F ile binilir (eskiden 10 m, uzaktaysan scooter kiralıyordu). Aracın yanındayken alttaki kart mekân/scooter yerine "Zabıta aracına bin" yazıyor.
- Amir Rıza ilk konuşmada aracın kapının önünde olduğunu ve F ile binileceğini söylüyor.
- **Kapatma:** `world/player_car.gd` `const SURTUN: bool = true` → false (eski sekme).

## v385 — 10.12.2026 (test bekliyor)
- **Başarısız görev artık gerçekten biter.** Süreli bir ana görev adımında süre dolunca görev eskisi gibi anında yeniden başlamıyor: durur, haritadaki hedef işareti ve rota kalkar, üstteki görev kartı kırmızı **"GÖREV BAŞARISIZ"** olur ve nedenini yazar.
- **R: yeniden dene.** Başarısız ana görevi istediğin an R ile baştan (ya da görevin "geri" adımından) başlatırsın; o zamana kadar serbest dolaşırsın.
- Yan görev başarısız olunca kart 10 saniye kırmızı kalıp nedenini ve "yarın aynı yerden yeniden alabilirsin" notunu gösteriyor; sonra ana göreve dönüyor (eskiden anında ana görev yazısına dönüyordu, görev sürüyormuş gibi görünüyordu).
- **Test:** bir yan görev al (kahvehanede tezgâhta E → "İş: ...") ve süresini doldur; kart kırmızı olmalı. Süreli ana görevde (Bölüm 2+) süreyi kaçır, R'ye bas.
- **Kapatma:** `systems/gorev_cila.gd` `const DURDUR: bool = true` → false (eski anında yeniden başlama).

## v384 — 10.12.2026 (test bekliyor)
- **Yağmurdaki süt beyazı sis açıldı.** Sağanakta sis eskiden 100 m'de manzaranın yarısını siliyordu; şimdi 100 m'de yaklaşık üçte biri. Kuru havada sis uzak siluet ayarıyla aynı (eskiden yağmur sistemi bunu her kare biraz koyulaştırıyordu).
- Yüksek grafik ayarında yağmurdaki hacimsel sis de üçte birine indi.
- Gece ıslak zeminde birikintilerin gökyüzü yansıması kısıldı (yukarıdan bakınca bej oval parlamalar).
- **Test:** yağmurda Eminönü meydanında dur, karşı kıyıyı ve camileri görebilmelisin; F7 hayalet modda 50 m yükselip bak.
- **Kapatma:** `world3d/rain_look3d.gd` `_apply_sky()` son satırı (fog_density) eski değere döndürülebilir.

## v383 — 10.12.2026 (test bekliyor)
- **Yerdeki tekrar eden oval lekeler kalktı.** Yağmur sonrası su birikintileri artık düzenli bir ızgara gibi her 7-8 metrede bir aynı oval değil; çukur ve kenar diplerine rastgele dağılan, farklı boyda düzensiz su birikintileri.
- **Gece yerde yanan sarı ovaller kalktı.** Birikintiler kendi kendine ışık saçıyordu; artık yalnız sokak lambasını ve gökyüzünü yansıtıyor.
- **Test:** yağmurlu ya da yağmur sonrası bir gecede meydanda dolaş; yerde aynı aralıkla tekrar eden leke ya da sarı parlama görmemelisin.
- **Kapatma:** `world3d/islak_yansima3d.gd` başındaki ENABLED (yansımalar); zemin deseni `world3d/city.gdshader` içinde `birikinti()`.

## v382 — 10.12.2026 (test bekliyor)
- **Camilere içeri girilebiliyor (L1-a).** Süleymaniye, Sultanahmet, Yeni Camii, Ayasofya, Rüstem Paşa ve öteki camilerde avludaki kapı noktasında E. Ölçüler gerçek (data/camiler.json): Süleymaniye'de 27.4 m çaplı kubbenin tepesi yerden 49.5 m.
- İçeride: dört fil ayağı, pandantif halkası, pencereli kasnak ve kalem işli kubbe (göbek madalyonu, 16 dilim rumi motifi, etekte yazı kuşağı); kıble duvarında mukarnaslı mermer mihrap ve iki şamdan, 14 basamaklı minber ve külahlı köşkü, vaaz kürsüsü, müezzin mahfili, kapıda ayakkabılık.
- Kırmızı halıda saf çizgileri, alt duvarda çini kuşağı, iki sıra pencere; kubbenin altında 4.2 m'de cam kandilli avize çemberi.
- Kapı yanında görevli: E ile dinlen (enerji +10), kubbe bilgisi (gerçek ölçüler), bağış kutusu. Birkaç ziyaretçi dolaşıyor. Saat 05-23 açık.
- **Test:** Süleymaniye ya da Yeni Camii avlusunda kapı noktasında E; içeride yukarı bak, mihraba yürü.
- **Risk:** kubbe çok yüksek; kamera tavanda takılırsa bildir. **Kapatma:** `data/ic_mekan.json`'da "cami" kaydını sil ya da `world3d/ic_sablon/ic_temel3d.gd` TURLER'den "cami" satırını kaldır.

## v381 — 10.12.2026 (test bekliyor)
- **Tek katlı yeme-içme mekânlarına da vitrin camı (E7a-4, E7a bitti).** Cephesine tabela sığmayan alçak binalarda (önünde ayaklı tabela duran) da artık v374'teki doğramalı cam vitrin ve camın ardında iç mekân görünüyor; cam, tabelanın 1 m gerisindeki cephede.
- 3.2 m'den alçak kulübe ve büfelere cam konmuyor (sığmaz).
- Bu sürümle kullanıcı önceliği E7a (yeme-içme mekânları girilebilir ve haritaya yayılsın) tamamlandı: kafe, restoran/meyhane/balıkçı, nargile, çatı kafe, 26 çay bahçesi; yarımadada 108, öteki haritalarda 148 yeni mekân.
- **Test:** Bodrum ya da Adana'da tek katlı bir lokantanın önünde (ayaklı tabelalı) cama bak.
- **Kapatma:** `world3d/vitrin_ic3d.gd` → `ENABLED = false`.

## v380 — 10.12.2026 (test bekliyor)
- **Çay bahçelerinin dışı gerçekçileşti (gerçekçilik işi + E7a-2).** Masaların üstünde asma çardağı var: ahşap dikmeler, 2.55 m'de kirişler, çıtalar, üstte yaprak örtüsü ve sarkan üzüm salkımları. Güneşte masalara benekli gölge düşüyor.
- Masalar artık kuşaklı ve dört ayaklı (60x60 cm, 72 cm). Etrafında katlanır ahşap sandalyeler var (oturak 44 cm, arkalık 82 cm), bazı masalarda plastik tabure. İnce belli bardaklar tabağıyla duruyor.
- En yakın çay bahçesinde (45 m) sabah 7'den gece yarısına kadar çaycı tepsiyle kulübe ile masalar arasında gidip geliyor, 2-4 müşteri oturup çay içiyor.
- Ampuller artık çardak kirişlerinden sarkıyor; gece yanıyor, elektrik kesintisinde sönüyor.
- **Test:** Kumkapı sahili ya da Beyazıt parkı kenarındaki bir çay bahçesine gündüz yürü; çardak gölgesine ve çaycıya bak.
- **Kapatma:** `world3d/cay_bahcesi_dis3d.gd` → `ENABLED = false` (hepsi), `NPC_ON = false` (yalnız çaycı/müşteri).

## v379 — 10.12.2026 (test bekliyor)
- **Girilebilir yeme-içme mekânları öteki haritalara da yayıldı (E7a-4).** Eski İstanbul haritasına 55, Antalya'ya 33, Bodrum'a 31, Adana'ya 29 yeni mekân; semt başına 4-5, aralarında 70-85 m. Hepsine kapıdan E ile girilir.
- Türler: kıraathane, esnaf lokantası, kebapçı/dönerci/köfteci, börekçi/pideci, kafe/pastane, meyhane/balıkçı.
- Şehre özgü olanlar: Adana'da ciğer kebap salonu, Adana kebap ocağı, bici bici kafe; Antalya'da piyazlı şiş köfte, tandır pide fırını, Kaleiçi kahve kafe; Bodrum'da Ege meyhanesi, ahtapot balıkçısı, beyaz ev kafe.
- **Test:** Antalya, Bodrum ya da Adana'yı seç; çarşı sokaklarında tabelalı bir mekânın kapısında E.
- **Kapatma:** veri: ilgili `venues.json`'da `"yay":3` olanları sil (`tools/yeme_icme_bolge.py` yeniden üretir). Harita denetimi değişmedi (14 hata).

## v378 — 10.12.2026 (test bekliyor)
- **Çatı kafe ve çatı restoranlarda camlı teras ve manzara (E7a-1b).** Galata Çatı Kafe, Turistik Çatı Restoran ve 4 yeni çatı kafede (Karaköy, Tahtakale, Balat, Samatya; v373 kafelerinden çevrildi) bir duvar boydan cam: 1 m korkuluk, ince dikmeler.
- Camın ötesinde manzara: Galata/Karaköy/Tahtakale/Balat'tan Haliç ve tepelerinde kubbeli, minareli camileriyle Tarihi Yarımada; Sultanahmet ve Samatya'dan Marmara, karşı yakanın tepeleri ve denizde küçük bir kule. Suda ağır ağır bir vapur geçiyor.
- Gök saate göre değişiyor: gündüz mavi, akşamüstü turuncu, gece lacivert; gece karşı kıyıda pencere ışıkları, camilerde projektör, suda ışık yansıması.
- Not: balık-ekmek teknesi zaten v73'ten beri Eminönü'nde var (tekneden alınıp rıhtımda tabureye oturuluyor, gerçekte de öyle); listeden düşüldü.
- **Test:** Galata Çatı Kafe ya da Karaköy Çatı Kafe'ye gir, sağ duvardaki cama yürü; gece tekrar bak.
- **Kapatma:** `world3d/cati_manzara.gd` → `ENABLED = false` (çatı mekânları normal salon olur).

## v377 — 10.12.2026 (test bekliyor)
- **Cami taşı ve kurşun örtüde kabartma (gerçekçilik işi, L1-d).** Kesme taş duvarlarda derzler artık 1.5 cm içeride: güneş yandan vurunca her blok gölgesiyle ayrı görünüyor, taş kenarları hafif yuvarlak, yüzeyde keski ve aşınma pürüzü var.
- Almaşık tuğla duvarlarda (Zeyrek, Küçük Ayasofya) tuğla ve kalın harç arası kabarık; sıvalı yüzeylerde yalnız ince pürüz.
- Kubbe ve külahlardaki kurşun levhalarda kabarık dikişler, levhaların birbirinin üstüne bindiği basamak ve levha ortasında hafif çukurluk görünüyor.
- Derz içleri biraz daha gölgeli (ortam kapanması). Kabartma yalnız yakında (taş 60 m, kurşun 70 m) hesaplanıyor, uzakta eskisi gibi düz.
- **Test:** Süleymaniye ya da Yeni Cami duvarına sabah/akşamüstü yakından bak; kubbeye yakın bir yerden (Galata Köprüsü, avlu) bak.
- **Kapatma:** `world3d/cami_malzeme.gd` → `ENABLED = false` (v369 düz malzemesine döner).

## v376 — 10.12.2026 (test bekliyor)
- **Nargile salonlarına girilebiliyor (E7a-3).** Tophane Nargile Salonu ve yarımadada 6 yeni salon (Beyazıt "Medrese Avlusu", Laleli, Kumkapı, Sirkeci, Tophane Yokuşu, Karagümrük; v373'ün bazı kafeleri salona çevrildi).
- İçeride: duvar boyunca kırmızı sedirler ve renkli yastıklar, kilimler, bakır tepsili alçak sehpalar, her sehpada nargile (cam fanus, pirinç gövde, köz), köşede köz ocağı ve davlumbaz, rafta hazır nargileler, renkli cam fenerler, duvarda maç yayını. Közcü sehpadan sehpaya dolaşıyor.
- Menü: nargile + çay (40 dk), sade çay + tavla, maçın ikinci yarısı; denetim: havalandırma, tek kullanımlık ağızlık, bandrol. Akşam 20'den sonra kalabalık.
- Nargile salonlarının camında da v374 iç mekân görüntüsü var.
- **Test:** Kumkapı ya da Laleli'de "Nargile Salonu" tabelalı kapıda E.
- **Kapatma:** `world3d/mekan_ici_nargile.gd` → `ENABLED = false` (salonlar kafe içine açılır).

## v375 — 10.12.2026 (test bekliyor)
- **Yarımadaya 23 yeni çay bahçesi (E7a-2); hepsine girilebiliyor.** Önce yalnız 3 tane vardı (Güvercin, Gülhane, Samatya). Şimdi her semtte 1-2 tane: sahil/rıhtım kenarında ("Kumkapı Sahil Çay Bahçesi", "Rıhtım Çay Bahçesi (Fener Sahil)"), park kenarında ("Aile Çay Bahçesi", "Edirnekapı Parkı Çay Bahçesi") ve geniş meydan köşesinde ("Şadırvan Çay Bahçesi").
- Sahildekilerin içinde deniz ve vapur, parktakilerin içinde çim ve mahalle silueti görünür (v147 çay bahçesi sistemi adına bakıyor).
- **Dışarıdan da görünüyorlar:** kapının önünde 60x60 cm ahşap masalar (yarısında ekose örtü, üstünde ince belli bardak), 42 cm'lik renkli tabureler, sac çatılı çay ocağı kulübesi (semaver, tezgâh, "ÇAY" levhası) ve direkler arasında sarkık ampul zinciri; gece yanar, elektrik kesintisinde söner.
- **Test:** Kumkapı ya da Fener sahilinde, Beyazıt/Aksaray park kenarında masaları gör, kapıda E ile gir.
- **Kapatma:** dış görünüm `world3d/cay_bahcesi_dis3d.gd` → `ENABLED = false`; yeni mekânlar veri: `venues.json`'da `"yay":2` olanları sil. Harita denetimi değişmedi (14 hata).

## v374 — 10.12.2026 (test bekliyor)
- **Yeme-içme mekânlarının cephesinde gerçek vitrin camı (gerçekçilik işi).** Girilebilir kahvehane, lokanta, ocakbaşı, börekçi, kafe ve meyhanelerin tabelasının altında artık alüminyum doğramalı cam vitrin ve cam kapı var (kapı ~1 m genişlik, vasistas kaydı, alt dolu pano, çekme kolu).
- Camın ardında içerisi görünüyor: yürürken açı değiştikçe zemin, tavan, duvarlar, arka tezgâh ve raflar, masalar, sandalyeler ve oturan müşteriler gerçek derinlikle kayıyor (oda aslında yok; "iç mekân eşleme" gölgelendiricisi).
- Her türün kendi içi var: kahvehanede floresan, yeşil çuhalı masa ve duvarda televizyon; lokantada vitrin dibinde çelik benmari ve beyaz fayans; kafede tuğla duvar ve sarkıt lambalar; meyhanede loş sarı ışık ve beyaz örtüler; ocakbaşında köz parıltısı.
- Gündüz cam koyu ve yansıtıcı, içi loş; gece iç ışık sokağa vurur. Kapanış saatinde ya da elektrik kesintisinde içerisi kararır.
- **Test:** Gece Eminönü ya da Balat'ta bir lokanta/kafe önünde yürü, cama farklı açılardan bak.
- **Risk:** MultiMesh örneğinde `MODEL_MATRIX` tersiyle kamera hesaplanıyor; içerisi kaymış ya da düz görünürse bildir. **Kapatma:** `world3d/vitrin_ic3d.gd` → `ENABLED = false`.

## v373 — 10.12.2026 (test bekliyor)
- **Yarımadaya 108 yeni yeme-içme mekânı yayıldı (E7a-4); hepsine girilebiliyor.** Önce 44 mekân vardı, çoğu Eminönü, Karaköy ve Kumkapı'daydı; Balat, Karagümrük, Çapa, Samatya gibi semtlerde 1-3 tane kalıyordu. Şimdi her semtte 7-10 yeni mekân var, aralarında en az ~100 m mesafe.
- Mekânlar işlek sokak cephelerinde (caddeye 3 karo içinde, bina dibinde): kıraathane ve okey salonu, esnaf lokantası, kebapçı, dönerci, kokoreççi, börekçi, taş fırın pide, kafe, pastane, meyhane ve balıkçı. Her birinin cephesinde tabelası var, kapısında E ile içeri girilir.
- Adlar parodi ve semtli ("Balat Kıraathanesi", "Vefa Kafe", "Cankurtaran Meyhanesi", "Gece Kokoreç"...), açıklamaları kısa mahalle gözlemi.
- Düzeltme: v372 notunda çay bahçeleri kapalı yazıyordu; yanlıştı, Güvercin, Gülhane ve Samatya çay bahçelerine v147'den beri giriliyor. Yarımadada artık 152 yeme-içme mekânından 149'una girilebiliyor.
- **Test:** Balat ya da Samatya ara sokaklarında yürü; tabelası olan bir lokanta ya da kafenin kapısında E.
- **Kapatma:** yeni mekânlar veri: geri almak için `data/yarimada/venues.json`'da `"yay":1` olanları sil (ya da `tools/yeme_icme_yay.py` içinde HEDEF'leri 0 yapıp çalıştır). Harita denetimi değişmedi (14 hata).

## v372 — 10.12.2026 (test bekliyor)
- **Kafelere girilebiliyor (E7a-1).** Starkahve, Galata Çatı Kafe, Kafein & Duman, Eski Boza Evi gibi mekânlarda kapıda E: ahşap döşeme, tuğla duvar, taş tezgâhlı bar, espresso makinesi ve değirmen, ışıklı pasta vitrini, tebeşir menü, sokağa bakan bar (laptopçular), 2'lik masalar, ortak masa, koltuk köşesi, sarkıt sıcak lambalar. Barista ve masa toplayan garson var.
- **Meyhane, restoran ve balıkçılara girilebiliyor:** beyaz örtülü masalar (sürahi, ince bardak, meze tabakları), girişte ışıklı meze dolabı, eski İstanbul fotoğrafları; balıkçıda buz tezgâhında balıklar ve duvarda ağ, meyhanede fasıl köşesi (saz, darbuka, fasıl heyeti).
- Menüler: filtre kahve + cheesecake, Türk kahvesi, boza; meze tabağı, günün balığı, fasıla şarkı isteği, prize yakın masada rapor yazmak. Her mekânda günlük zabıta denetimi (fiyat listesi, meze dolabı ısısı, servis ücreti).
- **Kumpirci, fast food ve ekmek arası** mekânlarına da girilebiliyor (börekçi tezgâhı şablonu). Yarımadada girilebilir yeme-içme mekânı 27'den 39'a çıktı (44 mekândan; kalan 3 çay bahçesi, balık-ekmek teknesi ve nargile salonu).
- **Test:** Karaköy Starkahve, Kumkapı Meyhane Sokağı, Samatya Balıkçısı kapısında E; içeride tezgâha yaklaşıp E, boş sandalyede E (otur).
- **Kapatma:** `world3d/mekan_ici_ek.gd` → `ENABLED = false`. Sıradaki: çay bahçeleri (açık hava).

## v371 — 10.12.2026 (test bekliyor)
- **Koca dolu bloklar açıldı (L2).** Kapalıçarşı–Mahmutpaşa–Beyazıt arasındaki bina bloğu sokaktan 78 m içeriye kadar tek dolu kütleydi; şimdi içinden her ~36 m'de bir dar çarşı/han sokağı geçiyor, uçları dış sokaklara bağlı ve yürünebilir.
- Ara sokakların çevirdiği adacıkların ortasında **12 × 12 m han avluları** var; binalar bu sokaklara ve avlulara cephe, kapı ve pencere veriyor (yukarıdan bakınca dama gibi han çatıları).
- Yarımadanın diğer derin blokları da aynı yolla açıldı: en derin bina artık sokaktan 24 m içeride (önce 78 m). Toplam 1353 sokak, 284 avlu karosu.
- **Test:** Kapalıçarşı'nın kuzeyinden (Mahmutpaşa yokuşu) içeri yürü; hayalet modunda (F7) yukarıdan avlulara bak.
- **Riskler:** ara sokaklar ızgara düzeninde (gerçek çarşı dokusu daha eğri); bazı bloklarda sokak bir binayı ikiye bölebilir. **Kapatma:** `world3d/buyuk_blok.gd` → `ENABLED = false`. Veri: `tools/blok_ac.py` → `data/yarimada/blok_ac.json`.

## v370 — 10.12.2026 (test bekliyor)
- **Camilerin taşı artık kesme taş (gerçekçilik turu).** Duvar, minare, kasnak ve avlu revakları 52 cm'lik sıralar hâlinde şaşırtmalı bloklarla örülü görünüyor: blok başına ton farkı, koyu derz, yağmur izi ve kir lekesi.
- **Zeyrek ve Küçük Ayasofya Bizans usulü almaşık duvarlı** (tuğla sıraları arasında taş hatıl, kalın açık harç); **Ayasofya lekeli sıva.**
- **Kubbeler ve külahlar kurşun levha kaplı:** 0,9 × 1,6 m levhalar, açık renkli bindirme dikişleri, beyazımsı oksit lekeleri ve yarı metal parıltı. Bu bütün simge yapıların kurşun örtüsüne uygulanıyor.
- **Gece projektör aydınlatması:** akşam 18.30-20.00 arası yavaşça yanıyor, sabah sönüyor; duvarlar sıcak beyaz, kubbeler hafif altın tonda.
- Desen yakında görünür, 90-220 m arasında düz renge geçer (uzakta titreme yok). **Test:** öğlen Süleymaniye avlusunda duvara yaklaş, sonra akşamı bekle (ya da saati ilerlet) ve Haliç'ten bak.
- **Riskler:** eğri yüzeylerde (kasnak, minare) blok sıraları yer yer kayık görünebilir. **Kapatma:** `world3d/cami_malzeme.gd` → `ENABLED = false`.

## v369 — 10.12.2026 (test bekliyor)
- **Camiler artık gerçek ölçüde (L1).** Süleymaniye'nin kubbesi 27,4 m çapında, 49,5 m yüksekte; dört minaresi 76 ve 56 m, toplam 10 şerefe. Sultanahmet 6 minare (16 şerefe), 23,5 m kubbe, dört yarım kubbe. Yeni Cami, Ayasofya, Rüstem Paşa ve yarımadanın 15 mahalle camisi de kendi ölçüsünde (OSM bina izinden). Önceden hepsi aynı kalıptan ve yarı boyuttaydı.
- **Camiler kıbleye dönük, avlu arkada:** revaklı avlu (üç kapı, kubbecik sırası, şadırvan) yürünebilir; E ile caminin etkileşimi artık avludan ya da kapının önünden.
- **Daha gerçek siluet:** gerçek yarım kubbeler (önceki tam küreler yerine), eksedralar, ağırlık kuleleri, pencereli kasnak, pencere sıraları, mihrap çıkıntısı, taç kapı, son cemaat revakı. Süleymaniye'nin arkasında mezar taşlı ve servili hazire, Rüstem Paşa dükkânların üstünde yüksek terasta, Arap Camii kare kuleli ve kırma çatılı, Zeyrek/Küçük Ayasofya tuğla.
- Caminin altına düşen bina ve sokak karoları oyun açılırken meydana çevriliyor (yola/suya binmeyen konum seçiliyor; yarımadada hiçbir cami yola binmiyor).
- **Test:** Haliç'ten/Galata'dan Süleymaniye–Yeni Cami siluetine bak; Süleymaniye avlusunda yürü; Sultanahmet'in 6 minaresini say. Kalan: cami içi, gece kubbe ışığı/mahya.
- **Riskler:** eğimli zeminde avlu revakı havada/gömülü görünebilir; yeni avluya taşınan mekân noktası. **Kapatma:** `world3d/cami_plan.gd` → `ENABLED = false` (eski camiler ve karolar).

## v368 — 10.12.2026 (test bekliyor)
- **Yayalar artık tramvay rayında yürümüyor (E1).** Kaldırımdaki insanlar tramvay yatağına adım atmıyor; rayın üstünde kalmış biri varsa en yakın kenara çekiliyor.
- **Tramvay hattına hemzemin yaya geçitleri geldi** (~60 m arayla, raylar beyaz şeritlerin üstünde görünür). İnsanlar karşıya buradan geçiyor; tramvay yalnız geçitte biri varken duruyor, arabalar bu geçitlerde durmuyor.
- **Vatman zile basıyor:** önünde biri varsa "Dıııın dıııın!" balonu ve zil sesi, yaya kaçıyor, tramvay en çok 6 sn bekleyip yoluna devam ediyor — artık kilitlenmiyor. Sen raydaysan korna yerine zil çalıyor.
- **Kilitlenme kök nedeni düzeltildi:** yaya geçidinin "dolu" sayacı yayalar yeniden doğunca düşmüyordu, geçit sonsuza dek dolu kalıp araçları ve tramvayı durduruyordu; ayrıca tramvay duraktaki otobüse takılıyordu. Geçit boşalınca 2,5 sn ara: bekleyen araç geçebiliyor.
- **Test:** Sultanahmet/Eminönü T1 hattında yürü; yayaların raydan uzak durduğuna, geçitten geçtiğine, tramvayın zil çalıp beklemeden aktığına bak. Rayın ortasında dur: zil + "Zabıta bey, rayın üstündesiniz!".
- **Riskler:** dar sokakta iki yanı bina olan rayda yaya eskisi gibi kalabilir. **Kapatma:** `world/tram_koridor.gd` → `ENABLED = false` (geçit sayacı düzeltmesi açık kalır).

## v367 — 09.12.2026 (test bekliyor)
- **Hayalet modunda (F7) mini harita artık kamerayla birlikte kayıyor.** Sol alttaki harita uçtuğun yeri gösteriyor, ok kameranın baktığı yönü; karakterin kaldığı yer ayrı **mavi nokta** (uzaktaysa haritanın kenarına sabitlenir).
- **Hayalette M (ya da Tab) ile büyük harita açılıyor.** Kamera turkuaz halka + bakış çizgisiyle "Kamera" diye işaretli. **Sol tık = oraya uç:** harita kapanır, kamera o noktanın 40 m (ya da daha) yukarısına geçer. Arama (F), yakınlaştırma, kaydırma eskisi gibi; Boşluk kameraya döner. Harita açıkken WASD yalnız haritayı kaydırır.
- **F7 ile çıkınca artık başladığın yere dönmüyorsun:** karakter kameranın altındaki en yakın yürünebilir noktaya iniyor ("85 metreden süzülüp buraya indin"). Altı su/bina ise ya da araçtaysan eskisi gibi bıraktığın yerde kalır.
- **Test:** F7 → Shift+W ile uç, sol alttaki haritanın kaydığına bak → M → uzak bir semte sol tık → oraya ışınlanan kameradan Ctrl ile alçal → F7 (oraya inmelisin).
- **Riskler:** düşük. **Kapatma:** `world3d/hayalet3d.gd` → `HARITA_ON = false` (harita eski hâli), `CIKIS_IN = false` (F7 eski yerine döner).

## v366 — 06.12.2026 (test bekliyor)
- **İş hanında asansör bekleyen kişi artık gerçekten binip gidiyor (D-KAT2 d kalan).** Asansörle üst kata çıkınca kapının önünde biri bekliyorsa, 7-12 sn sonra asansör geliyor: "ding" sesi (kapıdan gelen 3D ses), metal kapı kanatları iki yana kayarak açılıyor, içeride sıcak ışıklı kabin görünüyor.
- Bekleyen kişi yürüyerek kabine giriyor, kapılar kapanıyor ve gidiyor; kat girişindeki "bekleyen" lafı da onunla birlikte düşüyor.
- Asansör kapıları artık ayrı parça (metalik), kabin içi ve tavan ışığı eklendi; bekleyen yokken kapılar kapalı durur, görünüm eskisi gibi.
- **Test:** bir iş hanına girip asansörle 2.-3. kata çık (mesai saatinde ya da konut katında); kapının yanında biri varsa birkaç saniye bekle.
- **Riskler:** kabin içi düz renk (derinlik yok); kişi kabine girerken oyuncu kapının tam önündeyse içinden geçer. **Kapatma:** `world3d/ic_sablon/ishani_ici3d.gd` → `BINIS_ON = false`.

## v365 — 06.12.2026 (test bekliyor)
- **Elektrik kesintisinde LED ekranlar artık tamamen kararıyor (D-OLAY2 kalan).** Önceden yalnız kayan yazı kayboluyordu, panel kehribar renkte parlamaya devam ediyordu; şimdi kesinti bölgesindeki ekranın camı koyulaşıyor, parıltısı sönüyor.
- Elektrik geri gelince ekran ~1 saniye titreyip (yanıp sönerek) yeniden yanıyor, yazı ondan sonra kaymaya başlıyor. Kesinti dışındaki ekranlar etkilenmiyor (her panel ayrı).
- **Eminönü balık-ekmek tekneleri gerçek dalgayla sallanıyor (G-GRAFİK g kalan).** Üç süslü tekne artık suyun shader dalgasıyla eş zamanlı iner-kalkar, dalga geçtikçe sırayla yalpalar; rıhtım halatı hafifçe çeker. Yağmurlu havada sallantı biraz büyür.
- **Test:** akşam kesintisinde (elektrik_kesinti) bir kavşaktaki LED ekrana bak; elektrik gelişini bekle. Eminönü'nde Balık-Ekmek teknelerinin yanında dalgaları izle.
- **Kapatma:** `world3d/led_ekran3d.gd` → `PANEL_SONER = false`; `world3d/eminonu3d.gd` → `DALGA_ON = false`.

## v364 — 06.12.2026 (test bekliyor)
- **Zabıta aracı artık yıpranıyor, sanayi bakımı işe yarıyor (D11+ kalan).** Aracın 0-100 arası bir durumu var (ilk oyunda 72): sürdükçe (km başına 1,5) ve çarptıkça (−3, sert çarpışmada −8) düşüyor.
- **50'nin altında** araç ağırlaşıyor (hızlanma ve azami hız biraz düşük), egzozdan ince gri duman çıkıyor. **30'un altında** fren de zayıflıyor, gaza basarken arada bir motor "öksürüyor" (hız bir anlığına düşer, "Pöh-pöh!" balonu), duman koyulaşıyor; 15'in altında kapkara.
- Oto tamircide "aracına baktır" (300 ₺) durumu 100'e çıkarıyor; bakımlı araç bir tık daha çevik ("motor kedi gibi mırlıyor"). Ustanın seçeneğinde aracın güncel durumu yazıyor.
- Araca binince durum kötüyse günde bir uyarı; 30'un altındaysa sabah Amir Rıza telsizden "sanayiye götür" diyor.
- **Test:** bir süre sürüp birkaç kez duvara çarp; oto tamircide ustaya E → durum yazısına bak. Durumu hızlı düşürmek için sert çarpışmalar yeterli. Bakımdan sonra araca bin.
- **Kapatma:** `world3d/arac_yipranma3d.gd` → `ENABLED = false` (araç eski performansa döner, duman yok).

## v363 — 06.12.2026 (test bekliyor)
- **Üniformanın hâli artık esnafı ve amiri etkiliyor (D8b/D9c/D11+ kalan).** Denetim, uyarı, ceza ya da tutanak yaptığında muhatabın üstüne başına bakıyor:
- **Lekeliysen** (güvercin pisliği / halı tozu): "Önce omzunu sil abi, sonra bana ceza yaz!" → Esnaf −1. Lekeyle ikinci bir iş yaparsan fotoğrafın mahalle grubuna düşüyor, Amir Rıza telsizden söyleniyor → Amir −1.
- **Temizsen** (çamaşırhanede ütületmiş, terzide paça yaptırmış ya da hamamdan çıkmış): esnaf saygıyla geri çekiliyor → Esnaf +1. Üçü birden ise "takım elbise gibi" övgüsü telsizden → Amir +1.
- **Kınalı elle** ceza yazarsan esnaf gülüp düğünü soruyor (ölçü değişmez).
- **Gün sonu 17.00:** hâlâ lekeliysen Amir "akşam toplantısına o omuzla gelme" (Amir −1); üçü birden temizse "yarın başkan yardımcısıyla fotoğrafta seni öne koyuyorum" (Amir +1). Her tepki günde bir kez.
- **Test:** meydanda güvercin sürüsünün içinden geçip omzuna leke al, sonra bir tezgâhı denetle/uyar; 2-3 sn sonra lafı gör. Ertesi gün çamaşırhane + terzi + hamam yapıp bir denetim yap.
- **Kapatma:** `world3d/uniforma_tepki3d.gd` → `ENABLED = false`; yalnız 17.00 telsizi `GUN_SONU = false`.

## v362 — 06.12.2026 (test bekliyor)
- **Esc ayarlarında ayrı "gölge kalitesi" satırı (G-GRAFİK f kalan).** Esc → **Y** tuşu: Otomatik (grafik kalitesiyle aynı) → Düşük → Orta → Yüksek → Ultra. Artık grafiği Orta'da tutup yalnız gölgeleri Yüksek'e alabilir ya da zayıf makinede tersini yapabilirsin.
- **Yeni Ultra gölge:** 8192'lik gölge haritası, en yumuşak filtre, güneşin yarı gölgesi daha belirgin (bank, direk, ağaç gölgesi uca doğru yumuşar), gölge 1,35 kat daha uzağa çiziliyor, en yakın kademe ~8 m (karakter gölgeleri çok keskin).
- Seçim kaydedilir (`user://ayarlar.cfg`, "golge_k"). "7" ile gölgeyi tamamen kapatma eskisi gibi çalışıyor.
- **Test:** Esc → Y'ye birkaç kez bas, satırdaki yazıyı izle; öğlen bir ağacın/direğin gölgesine Düşük ve Ultra'da bak. Ultra'da FPS'i F3 ile kontrol et.
- **Riskler:** Ultra eski ekran kartlarında FPS düşürebilir (8192 atlas, 16 bit ≈ 128 MB ekran kartı belleği). **Kapatma:** `world3d/golge_kalite3d.gd` → `SECIM_ON = false` (hep grafik kalitesine göre, v338 davranışı).

## v361 — 06.12.2026 (test bekliyor)
- **Her sepetli teyzenin artık kendi veresiye sayfası var (D8c kalan).** Bakkal defteri balkon balkon tutuluyor: "Nermin Tz. (3. kat, sepetli)", "Hayriye Tz. (5. kat)"... Bir teyzenin borcunu kapatınca yalnız onun sayfası kapanıyor, "Borcumu kim kapattı?!" diye de yalnız o teyze sesleniyor.
- Teyzenin adı ve katı balkonuna göre sabit; çırak "Deftere yazdım Nermin teyze!" diye bağırıyor, "Ben götürürüm" metinleri de o adı kullanıyor.
- Defterde iki ya da daha çok borçlu sayfa varsa Cemal mahallenin toplamını da söylüyor ("Bu sokakta 3 sepet var abi, toplam 240 lira...").
- **Aynı balkonda iki kişi iç içe durmuyor (D6b/D8c kalan).** Sepet indiren teyze ya da hurdacıya seslenen teyze bir balkona çıkınca balkon hayatı (halı silkeleyen, çaycı amca...) oraya ikinci kişi koymuyor; tersine de onlar dolu balkonu seçmiyor.
- **Test:** 08.00-12.00 / 16.00-19.00 apartmanlı bir sokakta iki farklı sepetin inmesini bekle; çırak geldikten sonra E → "veresiye defterini sor": sayfa adları ve katlar farklı olmalı. Eski kayıtta tek sayfalık borç varsa ilk gördüğün teyzeye devredilir.
- **Riskler:** teyze adı balkon konumundan geldiği için harita değişirse ad da değişebilir. **Kapatma:** teyze başına defter `world3d/sepet3d.gd` → `TEYZE_BASI = false`; balkon paylaşımı önleme `world3d/balkon_hayat3d.gd` → `REZERVE_ON = false`.

## v360 — 06.12.2026 (ACİL düzeltme, test bekliyor)
- **Oyun açılırken "Function step() not found" hatasıyla duruyordu (ofis_isik3d.gd:120) — düzeltildi.** Dershanenin bozuk floresanının çıtırtısında shader dilindeki `step()` fonksiyonu GDScript içinde kullanılmıştı; GDScript'te böyle bir fonksiyon yok. Aynı işi yapan `(0.65 if ... >= 0.5 else 0.0)` yazıldı, görünüm aynı.
- `tools/gdlint.py` artık GDScript içinde shader'a özgü fonksiyon çağrısını (step, mix, fract, vec3, dot, length...) da yakalıyor. Tüm projede başka örnek çıkmadı.
- **Test:** Pull → F5. Oyun açılıp şehir yüklenmeli.

## v359 — 06.12.2026 (ACİL düzeltme, test bekliyor)
- **Oyun açılmıyordu ("Failed to load script main.gd", "Could not resolve script elektrik_kesinti3d.gd" vb.) — düzeltildi.** Beş dosyada (elektrik kesintisi, kesintide esnaf, ATM kuyruğu, okul cipi, kütüphane/netkafe masalcısı) replik içindeki alıntı tırnakları kaçışsız yazılmıştı (`"... "Geldi!" ..."`), GDScript bunu metnin sonu sanıp parse hatası veriyordu; bu dosyaları yükleyen `world3d.gd` ve dolayısıyla `main.gd` hiç açılmıyordu. 33 satırda iç tırnaklar `\"` yapıldı, metinler aynı.
- `tools/gdlint.py` artık bu hatayı yakalıyor ("kaçışsız iç tırnak?"); sonraki sürümler bu yüzden açılmama riskiyle çıkmayacak.
- **Test:** Pull → Godot'ta F5; oyun açılmalı. Hata listesi hâlâ dolu görünürse Godot'u kapatıp yeniden aç (eski önbellek).

## v358 — 06.12.2026 (test bekliyor)
- **Hurdacı Cengiz yolu karşıya geçerken araçlar duruyor (v353 kalanı).** Balkon yolun karşısındaysa Cengiz kamyonetten inip yürürken bulunduğu noktada gelen araçlar ondan önce duruyor; artık arabalar onun içinden geçmiyor.
- Sırtında eşyayla dönerken de aynı: kaldırıma çıkınca ya da sahne bitince yol açılıyor.
- **Test:** v353'teki gibi hurdacının balkon pazarlığını bekle; Cengiz yolu geçerken trafiği izle.
- **Riskler:** Cengiz yavaş yürüdüğü için kısa bir kuyruk oluşabilir (amaçlanan). **Kapatma:** `world3d/hurdaci3d.gd` → `YAYA_ENGEL = false`.

## v357 — 06.12.2026 (test bekliyor)
- **Sepetli teyzenin veresiye defteri (D8c kalan).** Bakkal çırağı sepete ekmeği/peyniri koyunca teyzenin borcu bakkalın veresiye defterine yazılıyor; çırak dönerken "Deftere yazdım teyze!" diye bağırıyor. Listede para olan gün peşin ödeniyor, "dünkü borcu da al" yazan gün borç düşüyor.
- Sepet yerdeyken **E**: "Bakkala veresiye defterini sor" — yağlı kapaklı defterde teyzenin sayfası, üstü çizilmiş ödeme tarihleri ("Bayramda", "Emekli ikramiyesinde", "Torun gelince").
- Paran yetiyorsa "Teyzenin veresiyesini kapat": para gider, Vicdan +2; bir sonraki sepette teyze balkondan "Cemaaal! Borcumu kim kapattı?!" diye sesleniyor.
- **Test:** 08.00-12.00 ya da 16.00-19.00 arası apartmanlı bir sokakta sepetin inmesini bekle; çırak birkaç kez gelip gittikten sonra sepetin yanında E'ye bas.
- **Riskler:** borç tek bir teyze gibi tutuluyor (tüm sepetli teyzeler aynı sayfayı paylaşıyor). **Kapatma:** `world3d/sepet3d.gd` → `VERESIYE_ON = false`.

## v356 — 06.12.2026 (test bekliyor)
- **10 Kasım 09.05'te şehir bir dakika duruyor (D-GRAFİK kalan).** Saat 09.05 olunca her yandan sabit tonlu sirenler yükseliyor (yeni sentez ses, uzak ve yankılı koro), uzaktan iki kez vapur düdüğü.
- Çevrendeki arabalar, tramvay ve metrobüs olduğu yerde duruyor; kaldırımdaki yayalar yürümeyi bırakıyor. Ambulans/itfaiye geçmeye devam ediyor.
- Bu bir dakika gerçekten bir dakika sürüyor: oyun saati 09.05'te bekliyor (normalde 1 sn = 1 oyun dakikası).
- Sirenler susunca kıpırdamadan durduysan Vicdan +1 ve yanındaki birinden "Ruhu şad olsun." balonu; sonra trafik ve yayalar kaldığı yerden devam ediyor. İçerideysen sirenler kısık duyuluyor.
- **Test:** 10 Kasım'a gelen bir günde (oyun takvimi) 09.00 civarı sokakta bekle; ya da kaydı o güne getir. Siren sesi: `sfx/saygi_siren.wav`.
- **Riskler:** saat durduğu için o dakikada başka zamanlı olaylar (otobüs saati, sipariş süresi) 60 sn ertelenir. **Kapatma:** `world3d/saygi_durusu3d.gd` → `ENABLED = false`; saati durdurmadan: `SAAT_DUR = false`.

## v355 — 06.12.2026 (test bekliyor)
- **Kesme taş binaların zemin katı artık rustik bosajlı (D-GRAFİK c kalan).** Üst katları kesme taş olan (Beyoğlu/Galata/Karaköy ağırlıklı) binaların dükkân katında vitrinlerin arası ~1 m'lik taş ayaklara dönüştü.
- Bu ayaklar ve 50 cm'lik kaide, 45 cm sıralı, şaşırtmalı iri taş bloklarla örülü: derin koyu derz, pahlı kenarlar (güneş açısıyla ışık-gölge), blok blok ton farkı, dipte daha koyu kaide.
- Uzaktan (60-140 m) desen yumuşakça söner; diğer taş binalar eskisi gibi.
- **Test:** Galata/Karaköy'de taş bir apartmanın dükkân katına yaklaş; vitrin araları ve kaideye öğlen ve akşamüstü bak.
- **Riskler:** vitrinler biraz daraldı (kesme taş binalarda); vitrin tabelası/kepenk modelleri bunu bilmiyor, kenarda 20-30 cm taşma görünebilir. **Kapatma:** `world3d/kesme_tas3d.gd` → `RUSTIK = false` (yalnız bosaj), `ENABLED = false` (tüm kesme taş).

## v354 — 06.12.2026 (test bekliyor)
- **Okul servisleri artık şeridi gerçekten kapatıyor (D2c kalan).** Kapıda bekleyen, yol boyunca yanaşan ve kalkan servis minibüslerinin bulunduğu şeritte arkadan gelen araçlar duruyor, servisin arkasında kuyruk oluşuyor, sabırsızlar korna çalıyor.
- Karşı şerit akmaya devam ediyor; servisler gidince (sabah 08.24, akşam 16.30) ya da sen okuldan uzaklaşınca yol açılıyor.
- **Test:** hafta içi 07.40-08.30 ya da 15.20-16.35 arası bir okulun önünde bekle; servislerin arkasına takılan araçları ve kornayı izle.
- **Riskler:** dar sokakta servis yolun ortasına yakın durursa iki yön birden tıkanabilir; servis 16.30'da gidince kuyruk birden çözülür. **Kapatma:** `world3d/okul_cikisi3d.gd` → `SERVIS_ENGEL = false`.

## v353 — 06.12.2026 (test bekliyor)
- **Balkondan "Hurdacııı!" diye seslenilince kamyonet duruyor (D6b kalan).** Cengiz'in hurdacı kamyoneti geçerken yakındaki bir balkona teyze çıkıp el sallıyor; kamyonet kaldırıma yanaşıp duruyor, arkasında kuyruk ve korna.
- Cengiz iniyor, balkonun altına yürüyor, yukarı-aşağı pazarlık balonları ("Yüz elli mi? Ben onu yirmi yıl önce maaşımla aldım!"), apartmana girip sırtında eski çamaşır makinesi / tüplü TV / soba ile çıkıyor; eşya tavandaki yığına ekleniyor ve kamyonet yoluna devam ediyor.
- Bu sırada Cengiz'in ya da kamyonetin yanında **E**: "Pazarlığa aracı ol" (pazarlık hemen biter, Vicdan +1) ya da "Şeridi kapattın, çabuk ol!" (Cengiz koşar, Amir +1).
- **Test:** hafta içi 10.00-18.00 arası apartmanlı bir caddede bekle (hurdacı 3-6 dk'da bir gelebilir, günde en çok 2); seslenme yolculuk başına %60 şansla ve yakında gerçek bir balkon varsa olur.
- **Riskler:** balkon yolun karşı tarafındaysa Cengiz yolu yürüyerek karşıya geçer (araçlar ona çarpmaz, içinden geçebilir); eşya kutusu tavandaki yığınla biraz iç içe görünebilir. **Kapatma:** `world3d/hurdaci3d.gd` → `SESLEN_ON = false` (tüm hurdacı: `ENABLED = false`).

## v352 — 06.12.2026 (test bekliyor)
- **Sokak satıcıları şehrin saatine uyuyor (D10b kalan "sokak satıcıları sayısının tabloya bağlanması").** Mendilci, çiçekçi, su satan çocuk ve dilenciler artık hep aynı yerde aynı kalabalıkta değil: sabah erken ve öğleden sonra durgun saatlerde bir kısmı yok, öğle ve akşam iş çıkışında hepsi sokakta. Pazar sabahı da daha az.
- **Yağmurda** çiçekçilerin ve su satan çocukların çoğu, mendilcilerin bir kısmı ortadan kalkıyor (saçak altına, eve); dilenci amca/teyzelerin bir kısmı da.
- Kim olduğu kişi başına sabit: aynı satıcı gün içinde bir görünüp bir kaybolmuyor; bir kere yerine geçince akşama kadar orada.
- Etkileşimler (konuşma, koruma, tutanak) yalnız sokakta görünenlerle; kaybolan satıcıya uzaktan seslenilmiyor.
- **Test:** 09.00 ile 12.30'da aynı caddede (İstiklal, Eminönü) satıcı sayısını karşılaştır; yağmurlu bir günde aynı yere bak.
- **Riskler:** saat değişirken (ör. 12.00'ye girerken) uzaktaki bir satıcı birden belirebilir. **Kapatma:** `world/street_life.gd` → `RITIM_ON = false`.

## v351 — 06.12.2026 (test bekliyor)
- **Megafonlu hurdacı kamyoneti trafikte (D6b kalan "eskicinin oğlunun hurdacı kamyoneti").** Pazar hariç 10.00-18.00 arası bir caddenin yakınındaysan günde en çok iki kez paslı mavi bir panel kamyonet ağır ağır geçiyor: tavanında bağlı eski buzdolabı, çamaşır makinesi, soba boruları, kalorifer peteği ve ters çevrilmiş sandalye; kabin üstünde gri megafon, yanlarında elle boyanmış "HURDACI — ESKİ EŞYA ALINIR".
- Çok yavaş gidiyor, arkasında trafik birikiyor; arada arkadaki sürücü korna çalıp laf atıyor ("Abi buzdolabı düşecek, bağla şunu!").
- Yakındayken megafon anonsu balonları: "Hurdacııı! Eski buzdolabı, çamaşır makinesi, kombi alıyoruuuz!"
- **Kamyonetin yanında E:** sürücü Cengiz'le (eskici Hüsnü Amca'nın oğlu) sohbet, "Megafonu kıs" (anons seyrekleşir, Amir +1), belge ve tavandaki yükün bağını denetle (gevşekse birlikte bağlarsınız, Vicdan +1).
- **Test:** Hafta içi öğlen bir caddenin kenarında (Vatan, Ordu, Halaskârgazi) birkaç dakika bekle; çıkmazsa saati ileri al.
- **Riskler:** kamyonet trafik sistemine eklenip çıkarılıyor (araç listesi yeniden kuruluyor, düğün konvoyuyla aynı yöntem); yan yazı ve tavan yükü dik yokuşta gövdeden hafif ayrık görünebilir. Gerçek megafon sesi yok (ses kaydı gerekir). **Kapatma:** `world3d/hurdaci3d.gd` → `ENABLED = false`.

## v350 — 06.12.2026 (test bekliyor)
- **Çatı gönderleri ve kule bayrakları (D-GRAFİK kalan "saat kuleleri ve kamu binası çatı gönderleri").** Belediye, hastane, karakol ve vergi dairesi binalarının çatısında, cephe tarafında 4,5 m'lik gönder ve 1,2 m'lik dalgalanan bayrak var; uzaktan şehir siluetinde kamu binaları seçiliyor.
- Saat kulelerinin üst terasının köşesinde gönder + bayrak; vapur iskelesi binalarının saat kulesinin sivri çatısında da bayrak. Hepsi rüzgârın estiği yöne açılıyor (öbür bayraklarla aynı rüzgâr).
- **10 Kasım:** kamu binalarının (yerdeki ve çatıdaki) gönderlerinde bayraklar gün boyu yarıda; okul bayrağı da yarıdan yukarı çıkmıyor. 09.05'ten sonra bir kamu binasının yakınındaysan kısa bir not düşüyor.
- **Test:** Fatih/Beyoğlu belediye binası, bir karakol ya da hastane çevresinde yukarı bak; Sirkeci/Kadıköy iskelesine ve bir saat kulesine (Dolmabahçe, Tophane) bak. 10 Kasım'ı görmek için takvimi 10 Kasım'a getir.
- **Riskler:** bina yüksekliği haritadaki karodan okunuyor; bazı kamu binalarında gönder çatı korkuluğunun biraz üstünde ya da çatı içinde başlayabilir; çok geniş binalarda gönder çatı ortasına değil cepheye yakın durur. **Kapatma:** çatı gönderi `world3d/bayrak3d.gd` → `CATI_ON = false`, yarıya inme `YARIYA_ON = false`; kule bayrakları `world3d/landmark_detail3d.gd` → `KULE_BAYRAK = false`.

## v349 — 06.12.2026 (test bekliyor)
- **Okul servisleri artık gelip yanaşıyor (D2c kalan "servislerin geliş hâlâ statik").** Okul kapısının yakınındaysan servis minibüsleri birden belirmiyor: sabah 07.42'den, öğleden sonra 15.22'den itibaren birer birer, yol boyunca yavaşlayarak gelip kapının önüne yanaşıyor.
- Şoför ve hostes abla servis durunca kapının yanında beliriyor; o servis yanaşmadan ona çocuk koşmuyor, sabah da ondan çocuk inmiyor.
- Kalkış (v331) aynı yönde sürüyor: servisler bir uçtan gelip öbür uçtan gidiyor, sokak akışı tutarlı.
- Sahne bu saatlerden sonra kurulursa (oyuncu geç gelirse) servisler eskisi gibi yerinde bekliyor.
- **Test:** Hafta içi 07.35 ya da 15.15 civarı bir ilkokulun önünde bekle (Fatih, Kadıköy, Beşiktaş okulları); birkaç dakika içinde servislerin sırayla yanaştığını gör.
- **Riskler:** servis geldiği yolda park araç/cip varsa içinden geçebilir (çarpışma yok); oyun saati hızına göre gelişler sık/seyrek görünebilir. **Kapatma:** `world3d/okul_cikisi3d.gd` → `SERVIS_GEL = false` (tüm okul sahnesi `ENABLED = false`).

## v348 — 06.12.2026 (test bekliyor)
- **Kapıcının sabah ekmek turu artık görünüyor (D6b kalan "kapıcının apartman kapısına ekmek bırakması").** Her sabah 06.00-07.00 arası dışarıdaysan yakındaki bir kaldırımda kapıcı Remzi Efendi elinde ekmek dolu fileyle kapı kapı dolaşıyor.
- Yalnız o sabah ekmek isteyen apartmanlara sapıyor, kapı koluna 1-3 poşet asıyor; file asıldıkça hafifliyor. Astığı poşetler orada kalıyor; 07.00'den sonra gördüğün kapı kolundaki ekmekler tam o poşetler.
- Arada balkondan komşu sesleniyor ("Remzi Efendiii! Bugün bir tane fazla, misafir var!"), Remzi Efendi dönüp cevap veriyor; yürürken de laf atıyor ("Altı numara yine unuttu.").
- **Yanında E:** günaydın/sohbet, "Bu sıradakileri ben asayım" (günde bir; hattaki kalan kapılara poşetler hemen asılıyor, Vicdan +1), "Bana da bir ekmek kaldı mı?" (12 TL, Enerji +6; file boşsa yok).
- Kapı kolundaki ekmek poşetleri artık 06.30 yerine 07.00'de beliriyor (tur bitmeden kapıda ekmek olmasın diye).
- **Test:** Sabah 06.00-07.00 arası apartmanlı bir sokakta (Cihangir, Kurtuluş, Fatih ara sokakları) dışarıda bekle, 1 dakika içinde 15-40 m ötede kapıcı belirir.
- **Riskler:** kapıcı kaldırımda kapı önüne dönerken araçların arasından geçebilir (çarpışma yok); kapı kayıtlı değilse (dükkân kapısı) sapmaz. **Kapatma:** `world3d/kapici_tur3d.gd` → `ENABLED = false` (istenirse `apartman_kapi3d.gd` `EKMEK_BAS` tekrar 6.5).

## v347 — 06.12.2026 (test bekliyor)
- **Gece çöp kamyonu gerçekten geliyor (D10b kalan).** 01.30-03.30 arası bir çöp konteynerine 70 m yakınsan gecede bir kez: kamyon sokağın bir ucundan ağır ağır yanaşıyor, turuncu tepe lambası dönüp etrafı yalıyor, konteynerin yanında duruyor.
- İki turuncu yelekli görevli arkadan inip konteynere yürüyor; biri konteyneri kamyona itiyor, öteki poşetleri taşıyor. Hidrolik ve konteyner tangırtısı kamyonun olduğu yerden geliyor. Sonra görevliler basamağa çıkıyor, kamyon öbür uçtan çıkıp gidiyor.
- Kamyon dururken şeridi kapatıyor, arkadaki araçlar bekliyor. O konteynerin dibinde "taşan çöp" ihlali varsa toplanıyor, o gün temiz sayılıyor.
- **E (kamyon dururken):** görevlilere "Kolay gelsin" (Vicdan +1).
- **Test:** Gece 01.30 civarı konteynerli bir sokakta (Tarlabaşı, Kumkapı ara sokakları) bekle (gece evde uyuyup alarmı erken kurmak yerine 01.00 civarı sokakta kalmak yeterli).
- **Riskler:** konteyner kaldırım tarafına çok yakınsa kamyon kaldırıma biraz taşabilir; görevliler kamyon gövdesinin içinden geçebilir (çarpışma yok). **Kapatma:** `world3d/cop_kamyonu3d.gd` → `ENABLED = false`.

## v346 — 06.12.2026 (test bekliyor)
- **Düğün konvoyu artık gerçekten geçiyor (D10b kalan).** Cumartesi-Pazar 15.00-20.00 (Cuma 18-20) bir caddenin yakınındaysan günde bir kez trafiğe 4-5 araçlık bir konvoy katılıyor: önde kaputunda çiçek aranjmanı ve kırmızı kurdeleler olan beyaz gelin arabası (arkasında "MUTLULUKLAR"), arkada dörtlüleri yanıp sönen arabalar, birinin camından bayrak sallanıyor.
- Konvoy yavaş gidiyor, ışıkta ve kuyrukta normal araçlar gibi bekliyor; yakındayken "dıt dıt dıııt" korna dizisi ve balonlar ("Gelin geliyooor!").
- **Gelin arabasının yanında E:** el salla, tebrik et (lokum ikramı, Vicdan +1) ya da "Kornayı kısın, mahallede hasta var" uyarısı (kornalar seyrekleşir, Amir +1).
- Konvoy yanından geçip uzaklaşınca trafikten çıkıyor. Eski "sadece korna sesi" bildirimi aynı gün tekrar çalmıyor.
- **Test:** Cumartesi 15.00 sonrası bir cadde kenarında (Vatan Cad., Ordu Cad., Kennedy...) birkaç dakika bekle.
- **Riskler:** konvoy araçları trafiğe eklenip çıkarılıyor (araç sayısı değişince 3D araç listesi yeniden kuruluyor); kurdele/çiçek yüksekliği araç modeline göre biraz havada ya da gömük durabilir. **Kapatma:** `world3d/dugun_konvoy3d.gd` → `ENABLED = false`.

## v345 — 06.12.2026 (test bekliyor)
- **Kesme taş binalar (D-GRAFİK kalan "kesme taş blok derzi").** Taş binaların yaklaşık yarısının cephesi artık kesme taş: 42 cm'lik sıralar, her sırada farklı boyda şaşırtmalı bloklar, blok blok hafif ton farkı ve ince koyu derzler. Renkleri bal-kum taş tonuna kaydı; Beyoğlu, Galata, Karaköy'deki taş apartmanlar aynı kalıptan çıkmış gibi durmuyor.
- Kabartma açıkken (Orta/Yüksek kalite) blok kenarları derze doğru eğiliyor: alçak güneşte ve sokak lambası altında her taşın kenarı ayrı ışık alıyor.
- Pencereler, kat silmeleri ve alınlıklar desenin üstünde eskisi gibi; desen 60-140 m arasında yumuşakça kayboluyor (uzakta titreşim yok).
- **Test:** Beyoğlu/Galata'da taş apartmanların önünden yürü; akşamüstü güneşe karşı ve gece lamba altında cepheye yakından bak.
- **Riskler:** gölgelendiriciye eklenen kod derlenemezse şehir pembe/gri görünür (o durumda kapatma satırı yeter). **Kapatma:** `world3d/kesme_tas3d.gd` → `ENABLED = false`.

## v344 — 06.12.2026 (test bekliyor)
- **Kapalıçarşı'nın içine girilebiliyor (D11+ kalan "kuyumcular sokağı").** Beyazıt'taki Kapalıçarşı kapısında E → 46 m uzunluğunda, tonozlu bir çarşı sokağı: kırmızı-krem taşlı kemerler, tepe pencerelerinden gün ışığı, koridorun ortasından sarkan renkli mozaik lambalar.
- İlk sokak **Kuyumcular Caddesi**: iki yanda 12 kuyumcu (kadife tezgâhta sıra sıra altın, arka duvarda bilezik panosu, beyaz ışık), kapıda "Buyrun abla, bakmak bedava!" diyen çığırtkanlar. Sonra **Halıcılar Sokağı**: halıcı, ışıl ışıl mozaik lambacı, çinici, çantacı, peştemalci, antikacı; en sonda çarşı çeşmesi.
- Koridorda gezen kalabalık vitrinlerin önünde duruyor; tepsiyle dükkân dükkân çay dağıtan **çaycı** (E: çay iste), arada yüküyle "Destuuur!" diye geçen **hamal**, hafta içi 10-16 arası İngilizce anlatan **rehber + turist grubu**.
- **Kuyumcuda pazarlık:** gümüş yüzüğe teklif ver → usta karşı teklif yapar → "Vazgeç ve yürü" dersen bazen arkandan "Gel gel, siftah!" diye seslenir. Ayar damgası + etiket denetimi (etiketsiz bilezik → uyarı, 22 ayar diye 14 ayar → tutanak).
- Halıcıda çay ve 14 halılık gösteri (25 dakika gider), çantacıda "bir harfi eksik logolu" taklit çanta denetimi (tutanak ya da uyarı), lamba/peştemal/çini kâse alışverişi, çeşmeden su.
- **Test:** Hafta içi 10.00-16.00 Beyazıt'ta Kapalıçarşı'nın kapısına git (M haritasında "Kapalıçarşı"), E ile gir; koridorda yürü, dükkân önlerinde E'ye bas. Pazar kapalı.
- **Riskler:** büyük bir iç mekân (çok kutu + 7 ışık); dükkânların içine girilmiyor (tezgâh önünden etkileşim); kamera tavanı alçak tutuldu, yüksek açıda tonozun içine sürtebilir. **Kapatma:** `world3d/ic_sablon/kapalicarsi_ici3d.gd` → `ENABLED = false`.

## v343 — 06.12.2026 (test bekliyor)
- **Pazar yerinin sesi (D10b kalan).** Hafta sonu kurulan pazarın tezgâh sıralarının ortasından artık pazar uğultusu geliyor: kalabalık mırıltısı, arada uzun uzun bağıran pazarcılar (kelimesiz, "Domateees!" havası) ve poşet hışırtısı. 70 m'de tamamen kayboluyor.
- Saate göre değişiyor: sabah erken seyrek, 10-14 arası kalabalık, **17.00-18.30 "son saat"** en gürültülü (pazarcı malı bitirmek istiyor), 19.00'a doğru sönüyor.
- **Halı sahada maç sesi.** Açık sahada maç sürerken kenardan hafif bir uğultu, her golde kısa bir "oooo!" tezahüratı + el çırpma. Gece 23.30'dan sonraki maçlarda tezahürat kısık (apartmanlar uyuyor).
- İçeri (dükkân, mekân) girince sesler susuyor. Sesler koddan üretildi (`tools/kalabalik_sesi2.py` → `sfx/pazar.wav`, `sfx/tezahurat.wav`).
- **Test:** Cumartesi/Pazar 10.00 ve 17.30 civarı bir pazara (adı "...Pazarı" olan) git, yaklaşıp uzaklaş. Akşam bir açık halı sahanın yanında gol bekle.
- **Riskler:** ilk açılışta Godot iki yeni wav'ı içe aktarır. **Kapatma:** `world3d/kalabalik_ses3d.gd` → `ENABLED = false` (ya da `PAZAR_ON` / `SAHA_ON` / `GOL_ON`).

## v342 — 06.12.2026 (test bekliyor)
- **Cuma çıkışında kalabalığın sesi (D10b kalan).** Cami önündeki kalabalığın ortasından gelen bir uğultu: anlaşılır kelimesi olmayan, üst üste konuşan bir kalabalık sesi. Yaklaştıkça artıyor, 45 m'de tamamen kayboluyor.
- Gelişte (12.30-13.00) orta, vakit içinde (dışarıda birkaç kişi kaldığında) çok kısık, çıkışta (13.35-14.00) en yüksek.
- Ses koddan üretildi (`tools/kalabalik_sesi.py` → `sfx/kalabalik.wav`, 4 sn kesintisiz döngü).
- **Test:** Cuma 12.30-14.00 arası bir caminin (Süleymaniye, Yeni Cami...) önüne git; uzaklaşıp yaklaşarak sesi dinle.
- **Riskler:** ilk açılışta Godot yeni wav'ı içe aktarır; ses ayarındaki efekt seviyesi kurulum anında uygulanır. **Kapatma:** `world3d/cuma_cikisi3d.gd` → `SES_ON = false`.

## v341 — 06.12.2026 (test bekliyor)
- **Galata Kulesi'nde bayrak (D-GRAFİK kalan).** Kulenin seyir galerisinin güney tarafına dik bir gönder ve tepesinde büyük, rüzgârla dalgalanan Türk bayrağı eklendi; rüzgâr yönüne dönüyor (Kız Kulesi'ndeki gibi). Büyük olduğu için Eminönü'nden, Karaköy'den, Haliç'ten siluette okunuyor (400 m'ye kadar görünür).
- **Elektrik gelince iş hanı kâğıdı kalkıyor (D-OLAY2 kalan).** Kesintide holde asansörün üstüne asılan "ELEKTRİK YOK — ASANSÖR ÇALIŞMAZ" kâğıdı, elektrik gelince sökülüyor; kapıcı Hasan Efendi bandı cebine koyuyor: "Bir dahakine lazım."
- **Test:** Galata'ya Karaköy rıhtımından ya da köprüden bak. İş hanı için akşam elektrik kesintisinde bir iş hanının holünde bekle.
- **Riskler:** bayrak çok kuvvetli rüzgârda kuleye doğru dönerse külaha yakın geçer (hesapta değmiyor). **Kapatma:** `world3d/landmark_detail3d.gd` → `GALATA_BAYRAK = false`; `world3d/ic_sablon/ishani_ici3d.gd` → `KAGIT_KALK = false`.

## v340 — 06.12.2026 (test bekliyor)
- **ATM önüne park eden aracın sahibi artık koşarak geliyor (D1b kalan).** Dörtlüleri yanan araca E → "Sahibine seslen" dediğinde araç anında kaybolmuyor: ATM'nin önünden biri (takım elbiseli, esnaf, genç ya da amca) koşarak aracın kaldırım tarafına geliyor ve biniyor.
- Dörtlüler sönüyor, motor bir saniye çalışıyor, araç yavaşça kalkıp yol boyunca uzaklaşıyor; araç kıpırdadığı an kapattığı şerit açılıyor ve trafik akıyor.
- Uyarı kâğıdı ve tutanak seçenekleri eskisi gibi.
- **Test:** 08.00-22.00 arası bir banka şubesinin (Eminönü/Karaköy) önünde dörtlüsü yanan araç ara, yanında E → Sahibine seslen.
- **Riskler:** koşan kişinin çarpışması yok; araç kalkarken önündeki trafikle çakışabilir (içinden geçebilir). **Kapatma:** `world3d/atm_park3d.gd` → `KOS_ON = false`.

## v339 — 06.12.2026 (test bekliyor)
- **Masal saati bitince veliler çocuklarını almaya geliyor (D17 kalan).** Cumartesi 11.40'tan sonra kütüphanenin kapısından birer birer veliler giriyor, minderdeki çocuğunun yanına yürüyor; çocuk kalkıyor ve ikisi kapıdan çıkıyor (yaklaşık her 4 oyun dakikasında bir).
- Kapıda telefonla bekleyen anne ilk sırada kendi çocuğunu alıyor. Velilerin ve çocukların konuşma balonları: "Kurdun sesini zabıta amca yaptı!", "Montunu giy, kitabı bırak, kütüphanenin o."
- Son çocuk da çıkınca masalcı abla minderleri topluyor: "Haftaya Keloğlan."
- Kütüphaneden çıkıp tekrar girersen saate göre kalan çocuk sayısı kadar çocuk oturuyor.
- **Test:** Cumartesi 11.30 civarı bir kütüphaneye (Beyazıt) gir, masal köşesinin yanında bekle.
- **Riskler:** yürüyenlerin çarpışması yok (masa/insan içinden geçebilirler). **Kapatma:** `world3d/ic_sablon/netkafe_ici3d.gd` → `VELI_ON = false`.

## v338 — 06.12.2026 (test bekliyor)
- **Gölgeler daha net ve duruma göre ayarlı (G-GRAFİK f).** Güneş gölgesinin yakın kademesi oyuncunun çevresine sıkıştırıldı: karakter, bank, direk, tente gölgeleri ayağının dibinde daha keskin.
- **Kaliteye göre:** Düşük 2 kademe + küçük gölge haritası (FPS kazancı), Orta 4 kademe (yakın 0-10 m), Yüksek 4 kademe + kademe geçişlerinde yumuşak karışım + temas noktasında keskin, uzağa doğru yumuşayan gölge.
- **Duruma göre:** mekân ve çarşı içinde gölge alanı 40 m'ye iner (iç mekânda çok net gölge), hızlı araç sürerken uzar (önündeki yol gölgesiz kalmaz), sabah/akşam alçak güneşte uzun gölgelerdeki tırtıklı "gölge sivilcesi" giderildi, gece ay ışığında gölge alanı küçülür.
- **Test:** G ile kaliteyi değiştir; öğlen ve 18.00 civarı kaldırımda kendi gölgene, bir kahvehaneye girince masa gölgelerine bak; F3 ile FPS'i karşılaştır.
- **Riskler:** eski kartlarda Yüksek'teki yumuşak gölge FPS düşürebilir. **Kapatma:** `world3d/golge_kalite3d.gd` → `ENABLED = false` (v337 gölgesi).

## v337 — 06.12.2026 (test bekliyor)
- **Asansörün artık sesi var (D-KAT2 d kalan).** Kapılar kapanınca kabinin motor uğultusu ve rayda iki tık; kata gelince kapılar açılırken iki tonlu "ding". Merdivende ses yok. Sesler koddan üretildi (`tools/asansor_sesi.py` → `sfx/asansor_ding.wav`, `sfx/asansor_ugultu.wav`).
- **Kapı açılınca bekleyen biri.** İş hanında asansörle üst kata çıktığında (mesai saatinde ya da konut katında) çoğu zaman kapının önünde asansör bekleyen biri duruyor; kat türüne göre lafı var: diş kliniğinde yanağı şiş amca, dershanede düğmeye beş kez basan öğrenciler, mali müşavirde beyanname telaşı, konut katında poşetli teyze.
- Aynı kattan yine asansörle inersen bekleyen seninle biniyor ("ikiniz de kat göstergesine bakıyorsunuz").
- **Test:** Sirkeci/Kadıköy'de bir iş hanına gir, asansörle 2-3. kata çık; sesi ve kapı önünü kontrol et.
- **Riskler:** ilk açılışta Godot yeni wav'ları içe aktarır. Bekleyen kişi kapı önünde durur, çarpışması yok (içinden geçilebilir). **Kapatma:** `world3d/asansor_gecis.gd` → `SES_ON = false`; `world3d/ic_sablon/ishani_ici3d.gd` → `BEKLEYEN_ON = false`.

## v336 — 06.12.2026 (test bekliyor)
- **PS maçında rövanş (D17 kalan).** Penaltı serisi bitince **R** tuşu: "Rövanş iste". Ücret (80 ₺) yeniden kasaya gider, aynı rakiple yeni seri başlar. En çok iki rövanş; seni yenen rakip havaya girer, kalecisi daha dikkatli oynar.
- **Cuma ve Cumartesi akşamı PS turnuvası.** 19.00-23.30 arası internet kafenin kasasında yeni satır: "PS TURNUVASI — katılım 150 ₺". Çeyrek final, yarı final, final: her turda rakip kaleci köşeleri daha iyi okuyor, rakip atıcı huyunu daha az belli ediyor.
- Elektrik giderse (ani ölümde eşitlik) kura atılıyor. Elenince teselli lafları; şampiyon olursan 600 ₺ ödül, enerji +15 ve plastik kupa (`ps_kupa`). Turnuva günde bir kez.
- PS köşesinde E: turnuva akşamı kalabalığı ve kasa camındaki tablo lafı.
- **Test:** Cuma ya da Cumartesi akşamı bir internet kafeye gir (Beyazıt/Kadıköy), kasada E → PS TURNUVASI. Normal maçta seri bitince R.
- **Riskler:** turlar arka arkaya açılır (pencere kapanıp hemen yenisi gelir). **Kapatma:** `world3d/ic_sablon/netkafe_ici3d.gd` → `ROVANS_ON = false` / `TURNUVA_ON = false`.

## v335 — 06.12.2026 (test bekliyor)
- **Gişe salonunda insanlar artık yürüyor (D13 kalan).** Vergi dairesi ve POSTAŞ şubesinde ekranda numara ilerleyince bekleme koltuklarından biri kalkıyor, koltuk sıralarının arasındaki koridordan yürüyüp çağrılan gişeye gidiyor.
- O gişede işini bitiren vatandaş da sağ koridordan kapıya yürüyüp çıkıyor; salon zamanla seyreliyor.
- Senin numaran çağrılınca gişedeki kişi yer açıyor, gişe boş kalıyor.
- **Test:** Cağaloğlu Vergi Dairesi ya da PTT Sirkeci/Kadıköy'e gir, numara al ve ekranı izle (her 7-13 sn'de bir ilerler).
- **Riskler:** yürüyenler koltuklara/insanlara çarpmaz, köşede birbirinin içinden geçebilir. **Kapatma:** `world3d/ic_sablon/kamu_ici3d.gd` → `YURU_ON = false`.

## v334 — 06.12.2026 (test bekliyor)
- **PS maçı artık oynanıyor: penaltı atışları mini oyunu (D17 kalan).** İnternet kafede kasadan "PS maçı" deyince maç 1-1 bitmiş sayılıyor ve penaltılara gidiliyor: ekranda kale, kaleci ve top çizimi.
- **Atarken:** 1 sol köşe · 2 ortaya sert · 3 sağ köşe · 4 Panenka (kaleci yana atlarsa gol, yerinde kalırsa kanepe yerlere yatar). Aynı köşeye üst üste atarsan rakip kaleci okuyup o tarafa atlıyor; arada bir top auta gidiyor.
- **Kaleciyken:** 1 sola · 2 ortada kal · 3 sağa atla. Rakip gencin huyu var: sağ köşeyi seviyor, bazen direğe çarptırıyor.
- Beşer atış, eşitlikte üç ani ölüm; o da eşitse "elektrik gitti, beraberlik say". Kazanınca enerji +5, kaybedince −3. Esc: kolu bırak (hükmen mağlup).
- **Test:** bir internet kafeye gir (Beyazıt/Kadıköy civarı), kasada E → PS maçı.
- **Riskler:** yeni arayüz; açıkken oyun duraklar, yalnız klavye (1-4, E, Esc). **Kapatma:** `world3d/ic_sablon/netkafe_ici3d.gd` → `PS_MINI_ON = false` (eski rastgele sonuç).

## v333 — 06.12.2026 (test bekliyor)
- **Yeni grafik ayarı: ölçekleme ve kenar yumuşatma (G-GRAFİK d).** Esc → ayarlar ekranında **O** tuşu sırayla değiştirir:
  - **kapalı** (eskisi gibi), **TAA** (doğal çözünürlük + zamansal kenar yumuşatma: korkuluk, tel, ağaç dalı titremesi azalır),
  - **FSR 1 (%77)** (3D sahne daha düşük çözünürlükte çizilip keskinleştirilerek büyütülür; FPS artar),
  - **FSR 2 (%67)** (en çok FPS kazancı, kendi zamansal yumuşatmasıyla; hızlı dönüşlerde hafif iz olabilir).
- HUD ve menüler her kipte keskin kalır; ayar kaydedilir, oyun açılınca hatırlanır.
- **Test:** Esc → O'ya bas, F3 FPS sayacıyla karşılaştır; Eminönü'nde ağaçlı caddede kenar titremesine bak.
- **Riskler:** eski ekran kartlarında FSR 2 desteklenmeyebilir (Godot otomatik düşer). TAA'da hareketli nesnelerde hafif bulanıklık normaldir. **Kapatma:** `world3d/olcekleme3d.gd` → `ENABLED = false` (ayar hiçbir şey değiştirmez).

## v332 — 06.12.2026 (test bekliyor)
- **Hamamda rehberli turist grubu (D11+ kalan).** Hafta içi 10.00-14.30 arası bazen sıcaklığın girişinde bir rehber ve 4-6 turist: kubbeyi, göbek taşını, pirinç tasları fotoğraflıyorlar. Konuşma balonlarına tur lafları karışıyor ("Fil gözü — elephant eye. No, no elephant.").
- **Perşembe gelin hamamı:** Perşembe kadınlar saatinde (15.00-22.00) kapıya gelince "Bugün gelin hamamı (darbuka sesi)" yazıyor; E ile kapıya bakınca içeriden darbuka ve zılgıt, kına tepsili teyzeden uğur lokumu.
- **Test:** hafta içi 11.00 civarı bir hamama gir (Çemberlitaş/Cağaloğlu civarı); Perşembe 16.00'da hamam kapısına git.
- **Riskler:** çok düşük. **Kapatma:** `world3d/ic_sablon/hamam_ici3d.gd` → `REHBER_ON = false` / `GELIN_ON = false`.

## v331 — 06.12.2026 (test bekliyor)
- **Okul servisleri sırayla kalkıp gidiyor (D2c kalan).** Çıkışta 16.30'da servis minibüsleri artık bir anda yok olmuyor: şoför ve hostes biniyor, servisler birer buçuk saniye arayla motor çalıştırıp yol boyunca yavaşça hızlanarak uzaklaşıyor.
- Sabah da aynısı: 08.24'te, çocuklar indikten sonra servisler sırayla kalkıyor (eskiden 08.35'te hepsi birden kayboluyordu).
- **Test:** hafta içi 16.25'te bir okulun (Süleymaniye İlkokulu, Kadıköy Lisesi...) önünde bekle.
- **Riskler:** servis giderken trafikteki araçlarla çarpışmaz, içlerinden geçebilir; yol bitince (50 m) silinir. **Kapatma:** `world3d/okul_cikisi3d.gd` → `SERVIS_GIT = false`.

## v330 — 06.12.2026 (test bekliyor)
- **Vapurların kıçındaki bayrak artık gerçek Türk bayrağı (v326 devamı).** Eskiden düz kırmızı bir kutuydu; şimdi hilal-yıldızlı, kumaş gibi dalgalanan bayrak, vapurun gidişine göre kıça doğru açılıyor ve direkle birlikte sallanıyor.
- **Kız Kulesi'nin tepesindeki bayrak** da aynı dalgalanan bayrağa geçti; rüzgârın yönüne dönüyor, uzaktan (400 m) görünüyor.
- **Test:** Eminönü/Karaköy/Kadıköy iskelesinde yanaşan bir vapurun kıçına bak; Üsküdar sahilinden Kız Kulesi'ne bak.
- **Riskler:** düşük; vapur bayrağı direğin 0,5 m arkasına taşabilir. **Kapatma:** `world3d/bayrak3d.gd` → `ENABLED = false` (vapur ve kule eski kırmızı kutuya döner).

## v329 — 06.12.2026 (test bekliyor)
- **Kuyumcuda bozdurma ve tartı (D11+ kalan).** Cebinde kutulu çeyrek varsa ustaya "Cebindeki çeyreği bozdur" diyebiliyorsun: panodaki alış fiyatından nakit ("kutusu bizden olsun").
- **Teyzenin bilezik bozdurmasına şahit ol** (dükkân başına günde bir): çoğu zaman tartı dürüst; bazen terazinin darası kaymış → sıfırlatırsın, teyze tam parasını alır (Vicdan +1, Esnaf −1); bazen usta "eskime payı" diye fazla kesinti düşer → panodaki fiyatı gösterip uyarırsın (Amir +1).
- **Düğün sezonu kuyruğu:** takvimde Mayıs-Eylül, Cuma-Cumartesi-Pazar günleri kapıdan tezgâha 3-5 kişilik kuyruk; çeyrek deste sayan damat babası, "daha ağır görünsün" diyen kayınvalide. Sezonda çeyrekte %2 "sezon farkı".
- **Test:** herhangi bir kuyumcuya gir, tezgâhta E. Bozdurma için önce çeyrek al. Kuyruk için oyunda Mayıs'tan sonraki bir hafta sonu (oyun Aralık'ta başlar).
- **Riskler:** düşük. **Kapatma:** `world3d/ic_sablon/kuyumcu_ici3d.gd` → `BOZDUR_ON = false` / `SEZON_ON = false`.

## v328 — 06.12.2026 (test bekliyor)
- **Postacı kutuya yürüyerek geliyor, yürüyerek gidiyor (v325 devamı).** 16.30'da postacı artık kutunun önünde birden belirmiyor: kaldırım boyunca ~9 m öteden yürüyüp geliyor, sonra kapağı açıp çuvalı yere koyuyor ve boşaltıyor.
- 17.00'de kapağı kapatıp çuvalı alıyor, öbür yöne yürüyerek uzaklaşıyor.
- Yürürken E yok; kutunun önünde dururken eskisi gibi mektubunu elden verebilirsin.
- **Test:** hafta içi 16.25'te Eminönü/Sirkeci'de sarı bir posta kutusunun yanında bekle; 17.00'ye kadar kal.
- **Riskler:** postacı duvara paralel düz yürür; köşede binanın içinden geçebilir (çarpışma yok). **Kapatma:** `world3d/posta_kutusu3d.gd` → `YURUME_ON = false` (eski davranış: kutunun önünde sabit).

## v327 — 06.12.2026 (test bekliyor)
- **ATM kuyruğunda sıra sana gelince kuyruk gerçekten kısalıyor (D1b kalan).** "Sıraya gir" dedikten sonra bekleme bitince önündekiler işini bitirip gitmiş oluyor: sen Paramatik'in önüne (kuyruk başının yerine) geçiyorsun, arkanda yalnız sen beklerken gelen 0-1 kişi duruyor. Tartışma ya da kart yutma olayı da o arada bitmiş oluyor.
- Paramatik menüsünü kapatıp tekrar E'ye basarsan "Paramatik — sıra sende" çıkıyor; arkandaki teyze omzunun üstünden ekrana bakıyor.
- Yarım saatlik dilim değişince kuyruk her zamanki gibi yeniden oluşuyor.
- **Test:** gündüz bir bankanın dışındaki Paramatik kuyruğuna git (ayın 1-3'ü ya da 17'si kalabalık), E → "Sıraya gir"; menüyü kapatınca kuyruğa bak.
- **Riskler:** düşük; oyuncu ATM'nin 75 cm önüne ışınlanır (yalnız 5 m içindeyse). **Kapatma:** `world3d/atm_kuyruk3d.gd` → `KISALMA_ON = false`.

## v326 — 06.12.2026 (test bekliyor)
- **Rüzgârda dalgalanan Türk bayrakları (D-GRAFİK kalan).** Okul, lise, karakol, belediye, vergi dairesi, muhtarlık, POSTAŞ ve hastanelerin kapısının yanında 7 m'lik gri gönder ve altın topun altında bayrak. Bayrak ağaçlarla aynı rüzgârla dalgalanıyor: estiği yöne açılıyor, rüzgâr düşünce ucu sarkıyor, yağmurda sertleşiyor. Hilal ve yıldız kanundaki oranlarla shader'da çiziliyor (doku dosyası yok).
- **Balkon bayrakları:** bazı balkonların korkuluk köşesinde çapraz kısa gönderde küçük bayrak. Milli bayramlarda (23 Nisan, 19 Mayıs, 30 Ağustos, 29 Ekim; iki gün önce-bir gün sonra) balkonların ~%40'ında, diğer günler ~%5'inde. Rüzgâr duvara doğru esse de bayrak duvarın içine girmiyor.
- **Okul bayrak töreni:** Pazartesi 08.20-08.40 okul gönderinde bayrak yavaşça yükseliyor, Cuma 15.20-15.40 iniyor; hafta sonu gönder boş. Tören sırasında okulun yakınındaysan kapının üstünde "İSTİKLAL MARŞI" yazısı ve küçük bir not.
- **Test:** herhangi bir okul/karakol/muhtarlık önüne git (ör. Süleymaniye İlkokulu, Sultanahmet Karakolu); Pazartesi 08.15'te okulun önünde bekle.
- **Riskler:** gönder kapıdan 3,2 m yana ve cepheye 1,4 m yakına konuyor; dar sokakta duvara gömülebilir ya da kaldırımın ortasında kalabilir (çarpışması yok). Shader yeni: Godot'ta açılışta hata verirse bayraklar pembe görünür. **Kapatma:** `world3d/bayrak3d.gd` → `ENABLED = false` (yalnız balkonlar `BALKON_ON`, yalnız tören `TOREN_ON`).

## v325 — 06.12.2026 (test bekliyor)
- **Postacı posta kutusunu boşaltıyor (v315 devamı).** Hafta içi 16.30-17.00 arası yakınındaki sarı POSTAŞ kutusunun önünde lacivert gömlekli postacı duruyor: kutunun kapağı yana açık, yerde lacivert posta çuvalı, eğilip zarfları boşaltıyor. Balonunda "Toplama!", "Biri yine çekirdek atmış!", "Pul yok bunda, pul!".
- **E (postacının yanında):** annene kartpostalı elden ver ya da sohbet et (kutudan çıkan takma diş, kabuğunda adresi yazılı kaplumbağa...).
- 17.00'den sonra kutuların levhası "BUGÜN TOPLANDI" diyor (v315).
- **Test:** hafta içi 16.30'da Eminönü/Sirkeci ara sokaklarında sarı kutuların yanına git.
- **Riskler:** düşük; postacı kutunun 60 cm önünde sabit durur, yayalar içinden geçebilir. **Kapatma:** `world3d/posta_kutusu3d.gd` → `TOPLAMA_ON = false`.

## v324 — 06.12.2026 (test bekliyor)
- **ATM önüne dörtlü yakıp park eden araç (D1b kalan).** Bazı bankaların Paramatik'inin tam önüne, yolun kaldırım şeridine bir araç çekilmiş oluyor: dörtlüleri yanıp sönüyor, ön camda "1 dk" kâğıdı. Arkadan gelen trafik şeridi zorla geçiyor, yavaşlıyor.
- **E (aracın yanında):** sahibine seslen (kuyruktan biri kartını kapıp koşar, "bir dakikalığına abi!"), sarı uyarı kâğıdı bırak (Amir +1) ya da park cezası tutanağı (Amir +1, Esnaf −1; sahibi cezayı ödemek için ATM'ye geri döner). Sonra araç gider; o banka önüne o gün bir daha park edilmez.
- Olay 08.00-22.00 arası, her bankada iki saatlik dilimlerde ~%30 olasılıkla.
- **Test:** gündüz birkaç banka şubesinin (Eminönü, Kadıköy çarşı) önünden geç; ATM'nin önünde dörtlüsü yanan araç ara.
- **Riskler:** aracın yeri ATM'nin önünden yola doğru ilk yol karosuna göre; dar sokakta yolun ortasına yakın düşebilir. Trafik engeli kuyruğa sebep olabilir. **Kapatma:** `world3d/atm_park3d.gd` → `ENABLED = false`.

## v323 — 06.12.2026 (test bekliyor)
- **Kesintide eski mekânların müşterileri de karanlığı konuşuyor (D-OLAY2 kalan).** Elektrik kesintisi sürerken kahvehane, lokanta, ocakbaşı ve börekçide müşterilerin konuşma balonları artık karanlığa dair: okeyci taşları "ezberden" dizip yanlış taş atıyor, köşedeki amca pilli radyo çıkarıp maçı açıyor, lokantada hesap deftere yazılıyor, ocakbaşı ustası kebabın piştiğini "sesinden" anlıyor, börekçide "son tepsi" kuyruğu iki katına çıkıyor.
- Genel karanlık lafları ("telefonun fenerini aç, ayağıma bastın!") da karışıyor; elektrik gelince mekânın kendi lafları geri dönüyor.
- **Test:** akşam elektrik kesintisi olan semtte bir kahvehaneye/lokantaya gir, birkaç balon bekle.
- **Riskler:** çok düşük (yalnız laf havuzu). **Kapatma:** `world3d/ic_sablon/ic_kesinti3d.gd` → `ESKI_LAF = false`.

## v322 — 06.12.2026 (test bekliyor)
- **Elektrik kesintisinde çay bahçesinde mum ışığı (D-OLAY2 kalan).** Çay bahçesi kesinti alanındaysa ampul zincirleri, fenerler ve kapı lambaları sönüyor; her masada cam kavanozun içinde bir mum yanıyor, ışığı titreşiyor. Semaver tüpte fokurdamaya devam ediyor.
- İçerideyken kesinti başlarsa bahçede bir "Ooo!" yükseliyor, çaycı mumları masalara dağıtıyor; elektrik gelince ampuller pırpır edip yanıyor, bahçe alkışlıyor, mumlar "yakıştı" diye bırakılıyor.
- Girişte kesintiye özel not ("Romantik oldu abi, fiyat aynı").
- **Test:** akşam kesintisi olan bir semtte (kesinti duyurusu çıkınca) Moda / Gülhane / Cihangir gibi bir çay bahçesine gir.
- **Riskler:** her iki masadan birinde küçük bir ışık (7 ışık); düşük donanımda FPS'e etkisi az. **Kapatma:** `world3d/cay_bahcesi3d.gd` → `MUM_ON = false`.

## v321 — 06.12.2026 (test bekliyor)
- **Kınalı el lafı (v319 devamı).** Kına gecesinde avucuna kına yaktırdıysan o gece ve ertesi gün sokakta laf yiyorsun: simitçi "Ne zaman evlendin?" diye soruyor, bakkal kınanın kimin elinden çıktığını tahmin ediyor, bir çocuk "Zabıta amca gelin mi olacak?" diye fısıldıyor, esnaf "kınalı elle ceza yazılmaz" diye uyduruyor; telsizden amir bile kameradan görmüş.
- Lafların sıklığı üniforma lekesiyle aynı (70-130 sn'de bir, günde en çok 3); üniforma lekeliyse önce leke lafı gelir.
- **Test:** Perşembe kına gecesinde kına tepsisinden "avucuna kına yaktır", sonra dışarıda 07.00-22.00 arası dolaş.
- **Riskler:** çok düşük (yalnız toast). **Kapatma:** `world3d/uniforma_leke3d.gd` → `KINA_LAF = false`.

## v320 — 06.12.2026 (test bekliyor)
- **Sonbaharda yaprak hışırtısı (D-ÇEŞİT kalan).** Ağaçlı caddelerde yerdeki yaprakların üstünde yürürken adımların çıtır çıtır hışırdıyor. Ses yerdeki yaprak miktarına bağlı: Kasım'da her adımda gür, Eylül'de arada bir; çöpçünün sabah süpürdüğü kaldırımda neredeyse sessiz, akşama doğru yapraklar birikince geri geliyor.
- **Yaprak yığınına basınca** büyük bir hışırtı + savrulma sesi; günün ilk dalışında küçük bir laf (çöpçü "Yarım saattir topluyorum onu!" diye bağırıyor ya da balkondan çocuk ihbar ediyor).
- Yağmurda yapraklar ıslak: ses yok. Araçta, scooterda ve içeride çalmaz.
- Sesler koddan sentez (`tools/yaprak_sesi.py` → `sfx/yaprak.wav`, `sfx/yaprak_yigin.wav`).
- **Test:** Ekim-Mart arası (HUD'daki takvim ayı) ağaçlı bir caddede kaldırımda yürü; sabah 07-10 arası çöpçünün bıraktığı yığına bas.
- **Riskler:** düşük; tek AudioStreamPlayer, adım başına bir ağaç taraması. **Kapatma:** `world3d/yaprak_ses3d.gd` → `ENABLED = false`.

## v319 — 06.12.2026 (test bekliyor)
- **Perşembe akşamı kına gecesi (D11+ kalan).** Düğün salonları artık Perşembe 19.00-00.30 arası da açık: salon kına gecesine dönüyor. Pistin ortasında altın direkli kırmızı tül çadır, altında sandalyede **kırmızı duvaklı gelin**, yanında mumlu kına tepsisi sehpası; sahnenin üstünde "Kına Gecesi" yazıyor.
- 20.00'den sonra gelinin çevresinde **elleri mum tepsili kadınlar** ağır ağır dönüyor (her tepside üç yanan mum); masalar kadın ağırlıklı. Damat 22.00'de kına yakmaya geliyor.
- **E (kına tepsisi):** avucuna kına yaktır (kırmızı eldiven, "nazar değmez"), gelinin avucuna 200 ₺ ya da cebindeki çeyreği koy, ya da "Allah mesut etsin" de. Orkestradan **kına havası** iste: gelenek yerine gelir, gelin ağlar, teyzeler mendil dağıtır.
- Perşembe 19.00'dan önce kapıda "bu akşam kına gecesi var" notu; Cuma-Pazar düğünler aynen sürüyor.
- **Test:** Perşembe akşamı 19.00 sonrası bir "Düğün Salonu" mekânına gir (saat ilerletmek için bekle).
- **Riskler:** gelin modeli oturma pozunda; duvak yarı saydam kırmızı bir kutu (başı tam örtmeyebilir). **Kapatma:** `world3d/ic_sablon/dugun_ici3d.gd` → `KINA_ON = false`.

## v318 — 06.12.2026 (test bekliyor)
- **Balkon kavgasında taraf tutabilirsin, mahalle unutmaz (D5b kalan).** Üst-alt kat balkon kavgasında (17.00-20.30) artık iki yeni seçenek var: **"Alt katın tarafını tut"** ve **"Üst katın tarafını tut"**. Kazanan kollarını kavuşturur, öbürü "Sen kimin zabıtasısın?" diye kapıyı çarpar.
- Sonraki günlerde (09.00-21.30) o balkonun altından geçince komşular hatırlıyor: tarafını tuttuğun komşu sepetle **börek ya da çay** indiriyor (enerji +6), öbürü perdeyi sertçe kapatıyor, saksıyı önüne sulamaya başlıyor ya da yüksek sesle "belediyeye şikâyet" telefonu açıyor.
- Arabulucu olduysan iki komşu birlikte el sallıyor ("Sayende barıştık!"); tutanak tuttuysan ikisi de seni görünce içeri giriyor — ilk kez bir konuda anlaşmışlar: sen.
- Her kavga en çok iki farklı günde, bir hafta boyunca hatırlanıyor.
- **Düzeltme (v317):** gece yanık kalan nöbetçi eczane tabelası artık eczane içindeki nöbet listesiyle aynı (kapıdaki "en yakın nöbetçi" bilgisiyle çelişmez).
- **Test:** akşam 17-20.30 arası apartmanlı sokaklarda üst üste iki balkonda bağıran komşuları bul, taraf tut; ertesi gün aynı yerden geç.
- **Riskler:** düşük; yalnız toast + enerji. **Kapatma:** `world3d/balkon_hafiza3d.gd` → `ENABLED = false` (taraf seçenekleri de kalkar).

## v317 — 06.12.2026 (test bekliyor)
- **Dükkân tabelaları kapanış saatinde sönüyor (D-OLAY2 kalan).** Gece sokaklar artık hep aynı parlaklıkta değil: her dükkânın tabelası türüne göre kendi saatinde sönüyor — kamu binaları 18.30-19.30, esnaf ve sağlık 21.00-22.00, AVM 22.00-22.30, market 23.00-00.00, kafeler 23.00-00.30, lokantalar 23.30-01.00, eğlence yerleri 02.00-03.00.
- Sönen tabelanın kutusu kararıyor, yazısı soluyor; önündeki vitrin ışığı ve yağmurda ıslak asfalttaki yansıması da kalkıyor.
- İstisnalar: her dört marketten biri 24 saat açık, her gün bazı eczaneler **nöbetçi** (sabaha dek yanar), her dokuz tabeladan biri "unutulmuş" — sabaha kadar yanıyor. Sabah 07.00'de hepsi yeniden yanar.
- Gece yarısı yürüyüşünde caddenin yavaş yavaş karardığını, geriye büfe, nöbetçi eczane ve birkaç unutulmuş tabelanın kaldığını göreceksin.
- **Test:** akşam 21.00'den sonra Eminönü/Kadıköy çarşıda dükkân tabelalarına bak; saati ilerletip (uyuma yok, bekle) 00.30 civarı tekrar bak.
- **Riskler:** düşük; elektrik kesintisinin kullandığı karartma kancasıyla aynı yol. **Kapatma:** `world3d/tabela_saat3d.gd` → `ENABLED = false`.

## v316 — 06.12.2026 (test bekliyor)
- **Paramatik kuyruğuna sen de girebilirsin (D1b kalan).** Banka yanındaki ATM'de kuyruk varken **E → "Sıraya gir (≈N dk)"**: kişi başı ~2 dakika bekleyip sıranı alıyorsun, sonra Paramatik menüsü açılıyor (bakiye, para çek, kart borcuna asgari ödeme).
- Bekleme kuyruğun hâline göre uzuyor: tartışma varsa +6 dk (öndeki "bir de doğalgaz" faturasını da ödüyor), kart yutulduysa +4 dk (amca "sen dene, belki seni sever" diyor), ayın 17'si emekli günüyse +4 dk.
- Kuyruk yokken ATM'nin önüne geçince doğrudan **E: Paramatik (7/24)** — banka açıkken de, içeri girmeden.
- Kuyruk yazısında kaç kişi olduğu görünüyor ("Paramatik kuyruğu (3 kişi)").
- **Test:** bir banka şubesinin kapısının sağındaki ATM'ye git; öğle arası ya da ayın 1-3'ü kuyruk daha uzun.
- **Riskler:** düşük; ATM menüsü banka içindekiyle aynı kod. Kapı ile ATM önü ~2,9 m ayrık; kapalı bankada kapı E'si de aynı menüyü açar. **Kapatma:** `world3d/atm_kuyruk3d.gd` → `SIRA_ON = false`.

## v315 — 06.12.2026 (test bekliyor)
- **Sarı POSTAŞ posta kutuları (D8b kalan).** Bina duvarlarına vidalı sarı posta kutuları: mavi şerit, eğimli yağmurluk, mektup ağzı, "POSTAŞ / MEKTUP" yazısı, altında "TOPLAMA 10.00 - 17.00" levhası (17.00'den sonra "BUGÜN TOPLANDI"). Eminönü, Sirkeci, İstiklal, Kadıköy çarşı gibi merkezlerde sık, mahallelerde seyrek.
- Her gün kutuların bir kısmının üstüne **kaçak ilan** yapışıyor ("ÖZEL DERS MATEMATİK", "TESİSATÇI 7/24"...) ya da **ağzı simit poşeti/çekirdek kabuğuyla tıkanıyor**.
- **E:** ilanı sök (günün ilki Amir +1, kâğıt gerçekten kalkar), ağzını temizle (günün ilki Vicdan +1), kutuyu incele, **annene kartpostal at** (pul 15 TL) → iki gün sonra annen arıyor (Vicdan +1).
- **Test:** Eminönü/Sirkeci ara sokaklarında bina duvarlarında göğüs hizasında sarı kutuya yaklaş.
- **Riskler:** kutu duvar yüzüne 30 cm çıkıntılı; bina kapısı ya da kat tabelasıyla üst üste gelebilir (dükkân kapısından 4 m uzak tutuluyor, çeşmenin dibine konmuyor). **Kapatma:** `world3d/posta_kutusu3d.gd` → `ENABLED = false`.

## v314 — 06.12.2026 (test bekliyor)
- **Vinil afişler rüzgârda dalgalanıyor (D-GRAFİK kalan).** Sade cephelere asılı sarı/beyaz vinil afişler ("KAPANIYORUZ! (2009'DAN BERİ)", "HER ŞEY 49 TL", "DÜKKÂN DEVREN SATILIK"...) artık kumaş gibi: üst kenar sabit, ortası rüzgârla kabarıp iniyor, alt kenarı hafif dalgalanıyor; üstteki kırmızı şerit de birlikte hareket ediyor.
- Salınım rüzgâr hamlesine bağlı (çamaşır ve tentelerle aynı): sakin anda neredeyse durgun, yağmurda daha hareketli.
- Yazı kumaşın önünde kalıyor, içine gömülmüyor.
- **Test:** Eminönü, Aksaray, Kadıköy çarşı gibi tabela yoğun semtlerde birinci kat hizasında sarı/beyaz afişlere yakından bak.
- **Riskler:** çok düşük; afiş en çok ~1,5 cm oynar. **Kapatma:** `world3d/esnaf_tabela3d.gd` → `AFIS_SALINIM = false`.

## v313 — 06.12.2026 (test bekliyor)
- **Belediye mama otomatı (D7c kalan).** Parkların sokağa bakan kenarında yeşil-beyaz bir mama otomatı: "MAMA OTOMATI" başlığı, pati izi, yeşil yazılı ekran ("ŞİŞE AT — MAMA ÇIKSIN"), pet şişe ağzı, altta mama oluğu ve tepsi.
- **E:** "Etraftan pet şişe topla, at" (3 dk) → makine tepsiye mama döker, avuçlayıp çantana koyarsın: **+2 porsiyon mama** (mahalledeki boş kedi/köpek kaplarını doldurmak için; v302 çantasıyla ortak). Günde bir kez.
- Bazı günler otomat **arızalı** (ekran kırmızı, "ARIZALI — Alo 153"): kapağın yanına vur (bazen çalışır, "Teknoloji de Türk usulü tamir olur") ya da telsizden arızayı bildir (Amir +1).
- **Test:** bir parkın (ör. Gülhane, Yıldız, Maçka) sokak kenarına git; otomat parkın girişine yakın kenarda.
- **Riskler:** yer seçimi karo düzeyinde (parkın sokağa komşu karosu, kenardan 0,8 m içeride); park bankı ya da sokak eşyasıyla çakışabilir. **Kapatma:** `world3d/mama_otomati3d.gd` → `ENABLED = false`.

## v312 — 06.12.2026 (test bekliyor)
- **Köpek mama kabı (D7c kalan).** Kaldırımda uyuyan, kulağı sarı küpeli sokak köpeklerinin metal mama kabı da artık bazen boş: kabın yalanmış dibi görünüyor, yaklaşınca köpek "Hav?" diyor, kuyruğu yere vuruyor.
- Boş kabın yanında **E**: kedi kaplarıyla aynı menü — çantadaki mamadan doldur ya da yakındaki bakkaldan paket al. Dolunca "Hav! Hav!" ve sevimli bir not ("Köpeğe kedi maması verdin. Burun kıvırmadı: sokakta seçici olan yaşamaz.").
- Günün ilk doldurması (kedi ya da köpek fark etmez) Vicdan +1; boş kaplar sabah/akşam değişiyor (~üçte biri).
- **Test:** ara sokaklarda yatan köpeklerin yanındaki gri metal kaba yaklaş.
- **Riskler:** düşük; boş kap dibi, sabit çizili mamanın 1,5 mm üstüne konan ince bir levha. **Kapatma:** `world3d/mama_kabi3d.gd` → `KOPEK_ON = false`.

## v311 — 06.12.2026 (test bekliyor)
- **Vapurların arkasında köpük izi (G-GRAFİK g kalan).** Seyirdeki vapurun kıçından arkaya, giderek genişleyip sönen kaynar beyaz bir pervane köpüğü uzanıyor; köpüklü su turkuaza açılıyor.
- Pruvadan iki yana açılan **V biçimli dalga kolları** (Kelvin izi, ~19,5°): üzerinde kıpır kıpır beyaz sırtlar, dalga yüzeyi de kırılıyor (ışık yansıması değişir). Pruvanın iki yanında baş dalgası kabarıyor.
- İz vapurun hızına göre: iskelede duran vapurda yok, kalkarken yavaş yavaş uzuyor. Haliç vapurunun izi daha kısa gövdeye göre.
- **Test:** Eminönü/Karaköy rıhtımında ya da bir vapurla seyir halindeyken arkaya bak (gündüz daha belirgin).
- **Riskler:** düşük; kamera 320 m içindeki en çok 8 vapur hesaplanır. Su shader'ına piksel başına küçük bir döngü eklendi (Düşük kalitede de çalışır).
- **Kapatma:** `world3d/su_kalite3d.gd` → `IZ_ON = false`.

## v310 — 06.12.2026 (test bekliyor)
- **Sahil çaycısının semaverli tezgâhı (v301 devamı).** Çaycı artık rıhtımda bir bankın yanına tezgâh kuruyor: katlanır masa, buharı tüten krom semaver, üstünde demlik, sıra sıra ince belli bardaklar, şeker kutusu, bozuk para tabağı, masanın altında tüp, yanında tabure ve "ÇAY 10 ₺" kartonu.
- Her tur bitince çaycı tezgâha dönüp demliği tazeliyor ("Demlik tazeleniyor, iki dakika!"), sonra yeniden bankların önünde dolaşıyor.
- Çaycı turdayken tezgâhın yanında **E**: semaverden kendin doldur, **parayı tabağa bırak** (10 ₺; çaycı uzaktan "Helal olsun amirim!") ya da **bırakmadan iç** (Vicdan −1; banktaki teyze ya da martı görür). Günde bir kez.
- **Test:** sahil molası saatlerinde (hafta sonu 08.00-12.30; hafta içi 07.00-09.30 / 16.30-19.30) en az iki bankın dolu olduğu rıhtıma git.
- **Riskler:** tezgâh ilk bankın 2,4 m yanına kuruluyor; çok sık bank dizilen yerde komşu bankın ucuna değebilir. **Kapatma:** `world3d/sahil_mola3d.gd` → `TEZGAH_ON = false`.

## v309 — 06.12.2026 (test bekliyor)
- **Bankalara kepenk (D1b kalan).** Banka şubelerinin kapısında artık metal kepenk kutusu ve yan raylar var; şube kapalıyken (hafta sonu, 09.00 öncesi, 17.00 sonrası) oluklu kepenk inik duruyor, altta asma kilitler.
- Kepengin üstünde bantlı bir kâğıt: "Mesai saatlerimiz — Hafta içi 09.00-17.00 — Paramatik 7/24 →". Yanındaki ATM açık kalıyor.
- Saat 17.00 ve 09.00'da kepenk 3,5 saniyede iniyor/kalkıyor; yakındaysan güvenliğin lafı: "Yarın dokuzda abi! Paramatik yanda."
- **Test:** bir bankanın önünde 16.55 civarı bekle ya da hafta sonu bankaya git.
- **Riskler:** kepenk cephe çizgisini kapı önü noktasından 2,86 m sayarak buluyor (ATM ile aynı hesap); bazı binalarda duvarın birkaç santim önünde/içinde kalabilir. Tentenin altına denk gelirse kutu tenteyle kesişebilir.
- **Kapatma:** `world3d/banka_kepenk3d.gd` → `ENABLED = false`.

## v308 — 06.12.2026 (test bekliyor)
- **Tentelerin kaldırıma gölgesi (D-GRAFİK c, v303 devamı).** Dükkân tentelerinin altındaki kaldırım artık hafifçe kararıyor: duvar dibinden tentenin ucuna kadar yumuşak bir gölge, iki yanı ve dış kenarı sönerek bitiyor. Tenteli dükkân sıraları "yere oturmuş" görünüyor.
- Gölge gündüz belirgin, akşam-gece yarı yarıya zayıflıyor (lamba ışığında sert gölge olmaz).
- Çarşı sokaklarında art arda tenteler kesintisiz bir gölge bandı oluşturuyor.
- **Test:** gündüz bir ana caddede (Beyoğlu, Kadıköy, Eminönü çarşı sokakları) tenteli dükkânların önüne yaklaş; akşamüstü tekrar bak.
- **Riskler:** düşük-orta; kaldırımı olmayan bir cephede gölge yoldan 17 cm yukarıda süzülebilir; çok eğimli sokakta gölgenin bir köşesi kaldırıma gömülebilir. Yarı saydam katman parça başına tek mesh (FPS etkisi küçük, 90 m'den uzakta çizilmez).
- **Kapatma:** `world3d/balkon_golge3d.gd` → `ZEMIN_ON = false`.

## v307 — 06.12.2026 (test bekliyor)
- **Güvercin "hediyesi" (D8b kalan).** Meydanda güvercin sürüsünün ortasından geçip bir anda 8+ kuşu havalandırırsan, bazen (günde en çok bir kez) omzuna sıcak bir hediye düşüyor: sağ omzunda beyaz leke ve önden inen damla görünür. Yemci teyze: "Uğurdur evladım, uğur!"
- **Balkon halı tozu da artık görünür:** tepene toz yağınca iki omzun gri tozla kaplanıyor.
- Lekeli gezerken yoldan geçenler laf atıyor (günde en çok 3): "Kısmet açılır, hemen piyango al!", "Good luck!", "Kepekli şampuan reklamı gibi olmuşsun."
- **Temizlik:** tarihi çeşmede yeni seçenek **"Omzundaki lekeyi yıka"** (leke gider ama üniforma "temiz" sayılmaz); çamaşırhanede yıkat-ütület → leke de gider, üniforma tertemiz. Leke gün dönünce kendiliğinden kalkar.
- **Test:** gündüz Yeni Cami önü / Beyazıt'ta sürünün tam ortasından birkaç kez koş (her büyük kalkışta %30). Sonra bir çeşmeye git, E.
- **Riskler:** leke modelin omzuna sabit konumla oturuyor; bazı kahraman modellerinde omzun biraz üstünde/içinde kalabilir (`uniforma_leke3d.gd` `OMUZ`). **Kapatma:** `world3d/uniforma_leke3d.gd` → `ENABLED = false` (yalnız güvercin tetiği: `meydan_guvercin3d.gd` → `PISLIK_ON = false`).

## v306 — 06.12.2026 (test bekliyor)
- **Martı simidi elden kapıyor (v298 sahil molasının devamı).** Rıhtım bankında simit koparan birinin önünde bekleyen martı artık bazen sabrını yitiriyor: kucağa süzülüyor, simidi gagalayıp kanat çırparak denize doğru kaçıyor.
- Simidi kaptırılan şaşırıyor ("Hooop! Simidimi aldı!"), yanındaki gülüyor ("Söylemiştim, alışıyor diye!"); tek başına oturuyorsa çevreden kahkaha.
- Her bankta günde en çok bir kez olur; o bankta "martıya simit atmayın" uyarısı yaptıysan hiç olmaz.
- Kapma olduysa bankın menüsünde yeni seçenek: **"Bir simit de benden" (15 ₺, Vicdan +1)** — kaptırana yeni simit gelir, yine koparmaya başlar.
- **Test:** hafta sonu sabahı (08.00-12.30) ya da hafta içi 07.00-09.30 / 16.30-19.30 arası rıhtımda dolu bir bankın yakınında (22 m içinde) birkaç dakika bekle.
- **Riskler:** düşük; martı kucağa giderken bankın arkalığına biraz girebilir. **Kapatma:** `world3d/sahil_mola3d.gd` → `KAP_ON = false`.

## v305 — 06.12.2026 (test bekliyor)
- **Kedi teyzesi ile mama kapları bağlandı (v302 devamı).** Saadet Hanım (sabah 07.00-09.30, akşam 17.30-19.30 kedi köşelerini dolaşan teyze) bir köşede mama döktüğünde o köşedeki boş mama kabı da doluyor; yanındaki kedi yemeye başlıyor.
- O gün en az bir boş kabı sen doldurduysan, Saadet Hanım'ın menüsünde yeni seçenek: **"Ben de birkaç boş kabı doldurdum teyze."** Teyze sevinir, yarım paketini sana verir (çantaya +3 porsiyon mama, Vicdan +1; günde bir).
- **Test:** sabah bir kedi köşesinde boş kabı doldur, sonra Saadet Hanım'ı bul ve konuş; ya da teyzenin uğradığı köşedeki boş kabın dolmasını izle.
- **Riskler:** çok düşük; teyze köşeye 0,7 m yaklaşınca 2,5 m içindeki kaplar dolar.
- **Kapatma:** `world3d/mama_kabi3d.gd` → `ENABLED = false` (teyze bağlantısı da susar).

## v304 — 06.12.2026 (test bekliyor)
- **Meydanda yem alan turist (v299 güvercinlerin devamı).** Yemci teyze tezgâhdayken 40-80 saniyede bir bir turist geliyor, teyzeden yem alıyor ("One please! Bir!"), meydanın ortasına yürüyüp avucunu açıyor.
- Sürü turistin ayağının dibine üşüşüyor; üç güvercin sırayla omzuna ve kollarına konup kanat çırpıyor. Turist "Oh my god!", "Kafama kondu!", "Take a photo, quick!" diye bağırıp gülüyor.
- Sonra kaçar gibi uzaklaşıyor; çevresindeki güvercinler de havalanıyor.
- Sen o sırada yem veriyorsan sürü seni seçiyor.
- **Test:** gündüz 08.00-18.00 arası Yeni Cami önü ya da Beyazıt'ta yemci teyzenin yakınında bir iki dakika bekle.
- **Riskler:** turist geldiği noktaya (meydanın ~20 m dışı) dönüp orada kayboluyor; o noktaya bakıyorsan bir anda yok olur. Kola konan güvercinler model eline tam oturmayabilir (sabit konum).
- **Kapatma:** `world3d/meydan_guvercin3d.gd` → `TURIST_ON = false`.

## v303 — 06.12.2026 (test bekliyor)
- **Dükkân tentelerinin altına duvar gölgesi (D-GRAFİK c).** Apartman ve taş binaların zemin kat tentelerinin duvara bağlandığı çizginin altında artık yumuşak bir karartma var; tente duvardan "kopuk" durmuyor, vitrinin üst bandı hafif gölgede kalıyor.
- **Apartman cumbasının altı da gölgeli:** iki pencereli apartman cumbalarının (birinci kattan yukarı çıkma) altında, dükkân bandının üstünde temas gölgesi (taş apartman cumbasında v289'dan beri vardı).
- İkisi aynı yerde çakışırsa tente gölgesi önde çizilir, titreme olmaz.
- **Test:** gündüz bir ana caddede (Beyoğlu, Şişli, Kadıköy) tenteli dükkân sırasına ve cumbalı apartmanlara yakından bak.
- **Riskler:** düşük; yalnız duvarın 1-2 cm önüne ince şerit ekleniyor. Bazı tentelerde tabela ile tente arasındaki duvar biraz daha koyu görünebilir.
- **Kapatma:** `world3d/balkon_golge3d.gd` → `TENTE_ON = false` / `APT_CUMBA_ON = false`.

## v302 — 06.12.2026 (test bekliyor)
- **Boş mama kabını doldur (D7c kediler).** Sokak kedisi köşelerindeki mavi mama kaplarının bir kısmı artık boş: kabın dibi görünüyor, yanında bir kedi oturmuş kaba bakıyor, yaklaşınca "Miyav?" diyor.
- Boş kabın yanında **E**: çantanda mama varsa doldur; yoksa 150 m içinde market/bakkal varsa "koşup bir paket al" (60 ₺, 6 dakika; paket 5 porsiyon, 4'ü çantada kalır, sonraki kaplara yeter).
- Dolunca kedi başını kaba gömüp yemeye başlıyor; günün ilk doldurması Vicdan +1. Doldurduğun kap o sabah/akşam boyunca dolu kalır.
- Hangi kapların boş olduğu sabah ve akşam (14.00'te) değişiyor; yaklaşık üçte biri.
- **Test:** mahalle aralarında kedi köşelerine (mama + su kabı) yaklaş; boş olana E.
- **Riskler:** kabın dibini gösteren ince levha, bazı eğimli sokaklarda kabın içinde biraz yüksek/alçak kalabilir. Sabit (eski) kedilerin yanına ek bir kedi gelir.
- **Kapatma:** `world3d/mama_kabi3d.gd` → `ENABLED = false`.

## v301 — 06.12.2026 (test bekliyor)
- **Sahil çaycısı (v298 simit-çay molasının devamı).** Rıhtımda en az iki bank doluyken tepsili bir çaycı bankların önünde sırayla dolaşıyor: her bankta durup bankta oturanlara döner, bardak bırakır (eli boş olan artık çay yudumluyor), sonra sıradaki banka geçiyor.
- Ara ara "Çaylar taze, çaylar!", "Tavşan kanı!" diye sesleniyor.
- Çaycının yanında **E**: bir çay al (10 ₺), sohbet. Bank ile çaycı yan yanaysa önce çaycı menüsü açılır.
- **Test:** hafta sonu sabahı ya da akşam 20.00 sonrası, birkaç bankı dolu bir rıhtımda bekle.
- **Riskler:** çaycı banklar arasında düz çizgide yürüyor; rıhtım köşe dönüyorsa kısa bir an suyun üstünden geçebilir (bankların en çok 40 m uzağına gider). Tepsi elin biraz önünde yüzer gibi durabilir.
- **Kapatma:** `world3d/sahil_mola3d.gd` → `CAYCI_ON = false` (tüm sistem: `ENABLED = false`).

## v300 — 06.12.2026 (test bekliyor)
- **Pahlı köşe balkonlarının altına gölge (D-GRAFİK c).** Köşesi kesik (pahlı) apartmanların köşedeki üçgen balkonlarının altında, köşegen duvarda artık yumuşak bir temas gölgesi var; döşemenin hemen üstünde de ince bir köşe gölgesi.
- Kavisli köşe balkonlarında (v294) ve düz cephe balkonlarında (v284) olan derinlik hissi artık köşe binalarında da tutarlı: balkonlar duvara "yapıştırılmış" gibi değil, oturmuş görünüyor.
- Zemin kat dükkân bandına dokunmuyor; en üstteki saçağın altı da gölgeli.
- **Test:** Beyoğlu/Şişli tarafında köşe apartmanlarına aşağıdan, öğle ve akşam ışığında bak.
- **Riskler:** çok düşük; yalnız geometri ekliyor. Gölge şeridi pencereye denk gelirse pencere hafif koyulaşır (diğer balkonlardaki gibi).
- **Kapatma:** `world3d/balkon_golge3d.gd` → `PAH_ON = false`.

## v299 — 06.12.2026 (test bekliyor)
- **Meydanlarda güvercin sürüsü (D8b).** Yeni Cami önü, Beyazıt, Sultanahmet, Kadıköy (Boğa ve rıhtım), Taksim ve Üsküdar iskelesi meydanlarında gündüz 28-42 güvercinlik sürü: gagalıyor, sekerek yer değiştiriyor.
- İçlerinden yürüyünce ürkenler zincirleme havalanıyor, meydanın üstünde 4-6 m'de tur atıp başka bir yere konuyor. Ortadan geçersen bütün sürü kalkıyor.
- Meydanın kenarında **yemci teyze** (08.00-18.00): katlanır masa, tepside kâğıt bardak yemler, "YEM 20 ₺" tabelası, "Yem var yem!" diye sesleniyor.
- Teyzenin yanında **E**: yem al (20 ₺; 25 saniye boyunca sürü ayağının dibine üşüşür), sohbet, "izinsiz satış" uyarısı (Amir +1, Vicdan −1; teyze o gün tezgâhı toplar, güvercinler kalır).
- **Test:** gündüz Eminönü Yeni Cami önüne ya da Beyazıt Meydanı'na git, sürünün içinden koş; teyzeden yem al.
- **Riskler:** meydan ortası venue noktasına en yakın PLAZA karosundan bulunuyor; bazı meydanlarda sürü kenara kayabilir. Güvercinler yerden 3 cm (meydan) / 15 cm (kaldırım) yüksekte; kaldırım kenarında gömülme/havada durma olabilir.
- **Kapatma:** `world3d/meydan_guvercin3d.gd` → `ENABLED = false`.

## v298 — 06.12.2026 (test bekliyor)
- **Rıhtım bankında simit-çay molası (D10b şehir ritmi).** Kıyıdaki boş banklara artık insanlar oturuyor: biri ince belli bardaktan çay yudumluyor, öbürü simit koparıyor; bankın ortasında kâğıt üstünde simitler ve iki çay bardağı.
- Saatler: hafta sonu 08.00-12.30 bankların çoğu dolu, hafta içi sabah ve iş çıkışı daha seyrek; her akşam 20.00-22.30 çekirdek-çay molası. Yağmurda kimse oturmuyor.
- Bankın önünde bir martı bekliyor; başını sallıyor, cıyaklıyor, ara ara atılan simit parçasını zıplayıp kapıyor.
- Bankın yanında **E**: "Afiyet olsun" deyip sohbet, "Martıya simit atmayın" uyarısı (martı küsüp uçar, o bank o gün atmaz), yanlarına oturup bir çay iç (günde bir).
- **Test:** hafta sonu sabahı Eminönü/Karaköy/Kadıköy rıhtımında boş banklara bak; akşam 20.00 sonrası çekirdekçiler.
- **Riskler:** oturan modelin bank üstünde biraz yüksek/alçak durması (tespihli amcayla aynı yerleşim kullanıldı); martı kutu modelden.
- **Kapatma:** `world3d/sahil_mola3d.gd` → `ENABLED = false`.

## v297 — 06.12.2026 (test bekliyor)
- **Hafta sonu sabahı sahil kalabalığı (D10b şehir ritmi).** Cumartesi ve Pazar 08.00-12.30 arası rıhtıma yakınsan koşucular, köpek gezdirenler, kol kola yaşlı çiftler, bebek arabalılar ve fotoğrafçılar su kenarından 2 m içeride kıyı boyunca yürüyor.
- Aynı anda 5 kişiye kadar, 10-22 saniyede bir yenisi geliyor; hat bitince kıyı boyunca bir sonraki rıhtım parçasına geçiyorlar.
- Hepsiyle her zamanki gibi E ile etkileşim var (köpeği sev, koşucuya selam, bebek arabasına yol aç...).
- Sahile o gün ilk gelişinde kısa bir not. Yağmurda olmaz.
- **Test:** hafta sonu sabahı Eminönü/Karaköy/Kadıköy rıhtımında bir iki dakika dolaş.
- **Riskler:** düşük; rıhtım hattı bulunamazsa sistem eskisi gibi mahallede çalışır.
- **Kapatma:** `world3d/mahalle_tipleri3d.gd` → `SAHIL_ON = false`.

## v296 — 06.12.2026 (test bekliyor)
- **Kaldırımlar semte göre farklı döşeli (D-ÇEŞİT).** Bina önündeki kaldırım artık her yerde aynı düz gri değil: üç desen ve semt başına renk.
- **Beton karo** (40×40 cm, ince derz): Çapa, Balat, Süleymaniye, Cihangir, Tarlabaşı, Yeldeğirmeni gibi eski mahalleler. **Kilit parke** (küçük taşlar, arada koyu olanlar): Eminönü, Kumkapı, Samatya, Üsküdar, Beşiktaş, Kadıköy — kırmızımsı ya da gri. **Büyük taş plaka**: İstiklal ve Moda'da açık renk, Karaköy'de koyu bazalt, Sultanahmet'te andezit.
- Desen dünya konumundan çizildiği için karo sınırlarında kesilmiyor; uzakta (280 m+) düz renge döner.
- Tanımsız semtlerde (Antalya, Bodrum, Adana) gri beton karo.
- **Test:** İstiklal'den Tarlabaşı'na, Eminönü'nden Süleymaniye'ye yürü; kaldırım değişimini gör.
- **Riskler:** düşük; shader'a yeni üç yüzey türü (köşe alfası 0.985-0.995). Kaldırım tuhaf görünürse kapat.
- **Kapatma:** `world3d/kaldirim_zemin3d.gd` → `ENABLED = false` (eski düz gri).

## v295 — 06.12.2026 (test bekliyor)
- **Martı kemiği kapıp çatıya kaçıyor (D7c kedi/çöp devamı).** Sabah kedinin dağıttığı çöpün başında toplanan martılardan biri her 20-35 saniyede bir tavuk kemiğini gagasına alıp konteynerin arkasındaki binanın saçağına uçuyor.
- Saçakta sokağa dönük oturup kemiği gagalıyor; aşağıdaki martılar bağırmaya devam ediyor. Yakındaysan kısa bir not ve martı sesi.
- Çatı kenarı binanın gerçek yüksekliğinden bulunuyor (yokuşta da doğru); arkada bina yoksa bu olay o konteynerde olmuyor.
- Çöpçü süpürünce ya da sahne bitince martı ve kemik kaybolur.
- **Test:** sabah 06.00-07.00 arası kedinin dağıttığı bir konteynerin yanında yarım dakika bekle.
- **Riskler:** düşük; martı çatının içine gömülü görünürse (`_cati_kenari` 0.2 m içeri) değeri azalt.
- **Kapatma:** `world3d/kedi_cop3d.gd` → `KEMIK_ON = false`.

## v294 — 06.12.2026 (test bekliyor)
- **Kavisli köşe balkonlarının altında yumuşak gölge (D-GRAFİK).** Moda, Nişantaşı tarzı yuvarlak köşeli apartmanlarda her balkon döşemesinin altında, pahlı köşe duvarında koyu → duvar rengi geçişli temas gölgesi var. En üstteki örtü döşemesinin altında da.
- Cephe balkonlarıyla (v284) aynı yöntem; köşe artık "yapıştırılmış" gibi değil, kat kat derinlikli görünüyor.
- Zemin kat dükkân bandı gölgelenmiyor.
- **Test:** kavisli köşeli bir apartman köşesine öğle saatinde bak (Moda sahil tarafı ya da `kavisli_kose` semtleri).
- **Riskler:** çok düşük.
- **Kapatma:** `world3d/balkon_golge3d.gd` → `KOSE_ON = false`.

## v293 — 06.12.2026 (test bekliyor)
- **Kesintide kahvehane, lokanta, ocakbaşı ve börekçi de karanlık (D-OLAY2 devamı).** Eski iç mekânlarda da lambalar sönük, kapı yanında ve dipte şarjlı fener yanıyor.
- Girişte türe özel not: kahvehanede semaver tüpe bağlı ve okey el yordamıyla; lokantada "ocak tüplü, kasa elektrikli"; börekçide fırın sustu, son ılık tepsiler.
- Ocakbaşında mangal közü parlamaya devam ediyor: içerinin tek ışığı köz.
- Çay bahçesi (açık hava) etkilenmiyor.
- **Test:** akşam kesintisi olan mahallede bir kahvehaneye ve bir kebapçıya gir.
- **Riskler:** düşük.
- **Kapatma:** `world3d/ic_sablon/ic_kesinti3d.gd` → `ESKI_ON = false` (tüm kesinti karanlığı: `ENABLED = false`).

## v292 — 06.12.2026 (test bekliyor)
- **Üst kat ofis tabelaları artık gerçekten ışıklı kutu (D-OLAY2/D-KAT2 devamı).** Apartmanların 1-3. katlarındaki "DT. ... DİŞ KLİNİĞİ • 2. KAT" gibi kutu tabelalar hava kararınca arkadan aydınlanıyor; kenarlara doğru hafif ışık düşüşü var.
- Ofis kapansa da tabela yanmaya devam ediyor; her tabela 22.45 ile 00.00 arasında kendi zaman saatiyle sönüyor. Bazılarının saati bozuk: sabaha dek yanıyor.
- Bazı eski kutularda floresanlardan biri yanmıyor: tabelanın üst yarısı karanlık.
- Elektrik kesintisi alanında tabelalar hiç yanmıyor (pencereler gibi).
- **Test:** akşam 20.00 sonrası Beyazıt/Çapa gibi ofisli bir caddede yukarı bak; 23.30 civarı tabelaların tek tek söndüğünü gör.
- **Riskler:** düşük (ofis ışığı mesh'ine birkaç dörtgen).
- **Kapatma:** `world3d/ofis_isik3d.gd` → `TABELA_ON = false`.

## v291 — 06.12.2026 (test bekliyor)
- **Kesintide bütün iç mekânlar karanlık (D-OLAY2 devamı).** v290'da iş hanına gelen karanlık artık banka, okul, spor salonu, eczane, mahalle dükkânları, kuyumcu, hamam, benzinlik, oto tamirci, halı saha, internet kafe, kütüphane, düğün salonu, vergi dairesi ve POSTAŞ'ta da var.
- Jeneratörlü yerler (banka, eczane, benzinlik, düğün salonu, kuyumcu, döviz bürosu): lambalar yarım güçte ve jeneratörün devrine göre hafif titriyor; girişte "jeneratör gürüldüyor" notu.
- Ötekiler: tavan lambaları, ekranlar, parlayan tabelalar sönük; kapının yanında ve odanın dibinde şarjlı fener.
- Her türe özel karanlık lafları: netkafede maçın son dakikasında kararan ekranlar, vergi dairesinde "sistem yok ama sıra numaranız geçerli", hamamda "kazan odunla", halı sahada topun kimde olduğu tartışması, okulda "tebeşir devri geri döndü".
- Elektrik içerideyken gelirse ışıklar yanar, fenerler kalkar.
- **Test:** akşam kesintisi olan bir mahallede (sokak lambaları sönük) bir eczaneye ve bir internet kafeye/kırtasiyeye gir, farkı karşılaştır.
- **Riskler:** düşük; iç mekân çok karanlıksa `ic_kesinti3d.gd` içindeki fener enerjisi (1.1) artırılır.
- **Kapatma:** `world3d/ic_sablon/ic_kesinti3d.gd` → `ENABLED = false`.

## v290 — 06.12.2026 (test bekliyor)
- **Kesintide iş hanının içi karanlık (D-OLAY2 devamı).** Elektrik kesintisi olan mahallede bir iş hanına girince tavan lambaları sönük; lamba panelleri, asansör göstergesi, bilgisayar ekranları kararmış.
- Holde kapıcının yanında titreşen şarjlı fener, posta kutularının üstünde tabakta mum; asansörün kapısında "ELEKTRİK YOK — ASANSÖR ÇALIŞMAZ — Yönetim" kâğıdı. Üst katlarda kapının yanında ve odanın dibinde birer şarjlı fener.
- Karanlıkta ofislerde yeni laflar: kaydedilmemiş dosya, BOĞAZDAŞ'ın "ekiplerimiz çalışıyor"u, pili azalan fener, mum ışığında demlenen çay.
- Elektrik gelince lambalar kendiliğinden yanar, fenerler kaybolur: "Işıklar geldi! Koridordan bir alkış sesi."
- **Test:** akşam kesintisi olan mahallede iş hanına gir; merdivenle bir kat çık (asansör zaten çalışmıyor, v288).
- **Riskler:** düşük. İç mekân çok karanlık görünürse fener enerjisini (`_mum_koy` içinde 1.1) artır.
- **Kapatma:** `world3d/ic_sablon/ishani_ici3d.gd` → `KESINTI_KARANLIK = false`.

## v289 — 06.12.2026 (test bekliyor)
- **Cumba ve çıkma altında yumuşak gölge (D-GRAFİK).** Balat/Fatih'in eski evlerinde üst katların sokağa taşan çıkmasının altında zemin kat cephesi artık hafifçe kararıyor; çıkması olmayan evlerde ahşap cumbanın hemen altında da aynı gölge var. Kapı söveleri, pencereler, kepenk gölgenin önünde kalıyor.
- Beyoğlu'nun taş apartmanlarında birinci kattan başlayan cumbanın altında, zemin katın pencere üstleri de gölgede (v284 balkon gölgesiyle aynı yöntem: duvar rengi → koyu geçiş, iki yanda yumuşak sönüm).
- Binalar daha "oturmuş", tepeden düz ışıklı plastik görünümü azalıyor; özellikle öğle saatinde fark edilir.
- **Test:** Balat/Fenerhane sokaklarında renkli ahşap evlerin önünde dur, çıkmanın altına bak; Beyoğlu'nda cumbalı taş apartmanı bul.
- **Riskler:** düşük (yalnız mesh'e birkaç dörtgen). Zemin katta z-çakışması (titreşen şerit) görürsen kapat.
- **Kapatma:** `world3d/balkon_golge3d.gd` → `CUMBA_ON = false` (tüm gölgeler: `ENABLED = false`).

## v288 — 06.12.2026 (test bekliyor)
- **Elektrik kesintisinde iş hanının asansörü çalışmıyor (D-OLAY2 kesinti devamı).** Kesinti alanındaki çok katlı bir binada (iş hanı / ofisli apartman) asansöre E dediğinde düğme yanmıyor; menü "Elektrik kesik, asansör çalışmıyor — merdivenle hangi kat?" diye açılıyor ve kat değişimi merdivenden (zaman + yukarı çıkarken enerji) oluyor.
- Asansörün önünde kesintiye özel laflar: mum ışığında kapıcı Hasan Efendi ("Jeneratör yalnız benim çaydanlığa yetiyor"), kapıdaki el yazısı kâğıt, ağzı uyuşuk inen diş hastası.
- Elektrik gelince asansör kendiliğinden yine çalışıyor.
- **Test:** akşam elektrik kesintisi olan bir mahallede (sokak lambaları sönük) bir iş hanına gir, asansöre E.
- **Riskler:** çok düşük (yalnız menü koşulu).
- **Kapatma:** `world3d/ic_sablon/ishani_ici3d.gd` → `KESINTI_ASANSOR = false`.

## v287 — 06.12.2026 (test bekliyor)
- **Siyah cipin sahibi koşarak geliyor (D2c okul önü devamı).** Okul kapısına çift sıra yanaşan siyah cipe tutanak yazınca ya da kornaya basınca cip artık bir anda kaybolmuyor: takım elbiseli baba okul kapısından koşarak çıkıyor, cipin yanına gelip biniyor.
- Dörtlüler sönüyor, motor bir saniye çalışıyor, cip yavaşça kalkıp hızlanarak yol boyunca uzaklaşıyor (~10 saniye). Bu sırada arkadaki şerit kapalı kalıyor, cip gidince açılıyor.
- **Test:** hafta içi 07.50-08.20 ya da 15.25-15.55 arası bir okulun önünde siyah cipin yanında E → tutanak ya da korna; kapıya bak.
- **Riskler:** düşük. Koşan baba yol üzerindeki servis minibüslerinin içinden geçebilir (çarpışma yok); cip giderken önündeki araçların içinden geçebilir.
- **Kapatma:** `world3d/okul_cikisi3d.gd` → `CIP_KOS = false` (eski anında kaybolma).

## v286 — 06.12.2026 (test bekliyor)
- **Metro girişinde yürüyen merdivenler gerçekten akıyor (K7a3 metro girişi ince ayar — grafik turu).** Cam saçaklı "M" girişlerindeki iki yürüyen merdivenin oluklu çelik basamakları artık kayıyor: girişe bakarken sağdaki aşağı iniyor, soldaki yukarı çıkıyor (sağdan gidilir).
- Basamakların arasında koyu boşluk, her basamağın ön kenarında ve iki yanda sarı güvenlik şeridi var; içeri doğru eskisi gibi kararıyor, metalik parlıyor.
- Gece metro kapalıyken (00.30-06.00, kepenk inik) merdivenler duruyor.
- **Test:** gündüz bir metro girişine (kırmızı "M" totemli cam saçak) yaklaş, merdiven ağzına bak.
- **Riskler:** düşük. Basamak düzlemi statik basamakların 3 mm üstünde; desenin yönü ters çıkarsa (içerisi aydınlık, ağız karanlık görünürse) shader'da `UV.y` yerine `1.0 - UV.y` yazılır.
- **Kapatma:** `world3d/yuruyen_merdiven3d.gd` → `ENABLED = false`.

## v285 — 06.12.2026 (test bekliyor)
- **Kütüphanede Cumartesi masal saati (D11+ kütüphane devamı).** Cumartesi 10.30-12.00 kütüphanenin ön sol köşesindeki renkli minderlerde beş çocuk oturuyor, alçak sandalyede kitabıyla masalcı abla okuyor; kapıda telefonla konuşan bir anne bekliyor. Sol duvarda her gün "MASAL SAATİ · CUMARTESİ 11.00" yazısı.
- **E (minderin önünde):** arkada dur, dinle (10 dk, günde bir Vicdan +1; Keloğlan'ın düğünü Gül Düğün Salonu'nda) · kurt sahnesinde sesi sen yap (Vicdan +1, okuma masalarından toplu "şşşt").
- **Sınav haftası priz kavgası.** Takvimde Ocak ve Haziran'ın ilk 15 günü kütüphanenin bütün okuma masaları dolu; sağ duvardaki tek prizin önünde çoklu priz, masalara uzanan kablolar ve sırası için fısıltıyla tartışan iki öğrenci. E: sıraya koy (Vicdan +1) · kütüphaneciden 1998'den kalma çoklu priz iste (Amir +1) · sen de telefonunu tak. Sınav haftası lafları da ekli.
- **Test:** Cumartesi 11.00'de bir kütüphaneye gir (ör. adında "Kütüphane" geçen kamu mekânı). Sınav haftası için oyun takviminde Ocak ya da Haziran başına gelmek gerekir (HUD'daki ay).
- **Riskler:** düşük. Yerde oturan çocukların kolu öne uzanık (dilenci "otur" pozu; burada el kaldırma gibi duruyor).
- **Kapatma:** `world3d/ic_sablon/netkafe_ici3d.gd` → `MASAL_ON = false` / `SINAV_ON = false` (hepsi: `ENABLED = false`).

## v284 — 06.12.2026 (test bekliyor)
- **Balkonların altında yumuşak temas gölgesi (D-GRAFİK (c) — grafik turu).** Açık balkon döşemelerinin hemen altındaki cephe duvarı artık hafifçe kararıyor ve bu karanlık aşağı doğru yaklaşık bir metrede duvar rengine eriyor; iki yanda da yumuşak sönüyor. Balkonlar duvara "yapıştırılmış" gibi değil, gerçekten çıkma gibi görünüyor.
- Balkon döşemesinin üstünde, duvarla birleştiği yerde de ince bir köşe gölgesi var.
- Gölge duvarla aynı yüzey türünü kullanıyor: sıva/taş dokusu, pencere ızgarası ve gece ışıkları bozulmuyor; balkonun hemen altındaki pencere de doğal olarak biraz daha koyu.
- **Test:** gündüz ve akşam apartmanlı bir caddede balkonlara yakından ve uzaktan bak; özellikle güneşin vurduğu cephelerde balkon altlarına.
- **Riskler:** düşük. Çok uzaktan bakınca duvarın 1 cm önündeki şerit titreşebilir (z-fighting); olursa `D` değeri büyütülür. Kapalı (camekânlı) balkonlarda ve köşe balkonlarında yok.
- **Kapatma:** `world3d/balkon_golge3d.gd` → `ENABLED = false`.

## v283 — 06.12.2026 (test bekliyor)
- **Balkondan düşen çamaşır (detay defteri §3 sokak olayı).** Gündüz 09.00-18.00, yağmursuz günlerde, çevrendeki çamaşır ipli balkonlardan birinden ara sıra (günde en çok 3) bir çamaşır savrularak, dönerek kaldırıma süzülüyor: çiçekli nevresim, amcanın atleti, tek çorap, okul gömleği, bebek tulumu, eşofman altı.
- Balkona teyze çıkıp el sallıyor, tepesinde sesleniyor ("Çorabın teki! Hep teki gidiyor zaten!").
- **E (çamaşırın yanında):** yukarı seslen, teyze sepet sarkıtsın (Vicdan +1) · apartmana çıkıp kapıya teslim et (12 dk, Vicdan +2, börek: enerji +4) · dokunma, teyze insin.
- Kimse almazsa birkaç dakika sonra teyze terlikle inip alıyor; yakındaysan bir de laf ediyor.
- **Test:** gündüz, yağmursuz bir günde apartmanlı (balkonlarında çamaşır ipi olan) bir sokakta birkaç dakika dolaş; düşüş anında yakındaysan bildirim gelir.
- **Riskler:** düşük. Teyze balkondaki çamaşırların içinde durabilir; çamaşır park etmiş bir aracın içinden geçerek yere inebilir (araçlarla çarpışma yok).
- **Kapatma:** `world3d/camasir_dus3d.gd` → `ENABLED = false`.

## v282 — 06.12.2026 (test bekliyor)
- **Hafta sonu sabahı kaldırıma taşan kahvaltı (D10b haftalık ritim).** Pazar 09.00-12.30 (Cumartesi 09.30-11.30, daha sakin) kafe, kahvaltıcı, börekçi, pastane, lokanta önlerinde kaldırıma 2-4 masa taşıyor: örtülü plastik masalar, renkli sandalyeler, masada serpme kahvaltı tabakları, sucuklu yumurta sahanı, çaydanlık ve ince belli bardaklar.
- Masalarda oturan aileler yiyip sohbet ediyor; tepsili garson kapıyla masalar arasında dolaşıyor. Pazar 09.30-12.00 kapının yanında sıra bekleyenler var, tepelerinde sıra replikleri ("Rezervasyon yaptırmıştık..."). Kapıda "SERPME KAHVALTI" ayaklı kara tahta.
- **E (masaların yanında):** göz yum (Esnaf +1), masaları duvara çektir (Amir +1, Vicdan +1; masalar duvar dibine iner), tutanak: kaldırım işgali (Amir +2, Esnaf −1, Vicdan −1; iki masa içeri alınır, sıra uzar), sıraya kulak ver, sen de otur (450 ₺, enerji +35, 40 dk; günde bir).
- Yağmurda masalar içeride; dışarıda yalnız şemsiyeli sıra.
- **Test:** Pazar sabahı 10.00 civarı adında "Kafe", "Kahvaltı", "Börek", "Lokanta" ya da "Pastane" geçen bir mekâna git (ör. Karaköy Börekçisi, Galata Çatı Kafe).
- **Riskler:** orta-düşük. Masalar dar sokakta yola taşabilir ya da cepheye fazla yaklaşabilir (yalnız yürünebilir karoya konuyor); oturan modellerin kalçası sandalyeye tam oturmayabilir.
- **Kapatma:** `world3d/pazar_kahvalti3d.gd` → `ENABLED = false`.

## v281 — 06.12.2026 (test bekliyor)
- **Yağmurda şemsiyeli veliler ve cemaat (D2c devamı).** Yağmur yağarken okul önündeki veliler (çıkışta bekleyenler ve sabah çocuğunu kapıya getirenler) ile Cuma cami önü kalabalığının çoğu artık açık şemsiye taşıyor; yaklaşık her on kişiden yedisi, kalanı kapüşonuna güveniyor.
- Şemsiyeler sokaktaki yayaların şemsiyeleriyle aynı biçimde; renkler kişiye göre (siyah, lacivert, bordo, yeşil, hardal, mor, gri, krem, petrol). Gölge düşürüyorlar.
- Veli çocuğunu alıp yürürken şemsiye de onunla gidiyor.
- **Test:** yağmurlu bir hafta içi sabah 08.00 civarı ya da 15.30-16.30 arası bir okulun önüne git; yağmurlu bir Cuma 12.30-14.00 cami önüne bak.
- **Riskler:** düşük. Şemsiye sahne kurulurken yağıyorsa takılır; yağmur sonradan başlarsa o sahnede şemsiye çıkmaz (sonraki kurulumda gelir). Kol pozu şemsiyeyi tutmuyor (sokak yayalarındaki gibi).
- **Kapatma:** `world3d/semsiye_ek3d.gd` → `ENABLED = false`.

## v280 — 06.12.2026 (test bekliyor)
- **Su birikintisinde ışık yansıması ayna gibi keskin (D-GRAFİK (a) — grafik turu).** Yağmurlu gecede asfalttaki lamba, far, stop, trafik ışığı, vitrin ve reklam yansımaları artık birikintinin üstüne gelince daralıp parlıyor ve neredeyse kıpırdamıyor; birikintiden çıkınca yine ıslak asfaltın geniş, dalgalı ışık şeridine dönüşüyor.
- Birikinti deseni zemin shader'ıyla aynı formülden hesaplandığı için keskin yansıma tam görünen su birikintisinin içinde kalıyor; tek bir ışık şeridi asfalttan birikintiye geçerken bulanıktan keskine dönüyor.
- **Test:** yağmurda ya da yağmurdan hemen sonra gece bir caddede dur; sokak lambası ve geçen araçların asfalttaki yansımasına bak, özellikle su birikintilerinin üstünden geçen kısımlarına.
- **Riskler:** düşük (yalnız tek bir shader'a birkaç satır). Tepelerde (zeminin 0,5 m üstü) birikinti olmadığı için orada eskisi gibi bulanık.
- **Kapatma:** `world3d/islak_yansima3d.gd` → `BIRIKINTI = false`.

## v279 — 06.12.2026 (test bekliyor)
- **Pamuk'u kucağında sahibine götürüyorsun (D7c devamı).** Kayıp beyaz kedi Pamuk'u bulunca E artık onu kucağına alıyor; anında teslim yok. Gülten Hanım telefonda adres veriyor, apartmanı (60-170 m ötede bir dükkânın yanı) haritanda hedef olarak işaretleniyor.
- Yürürken Pamuk göğüs hizasında kucağında: hafifçe kıpırdıyor, ara ara mırlıyor; yoldan geçenler laf atıyor ("Aaa, zabıtanın kedisi mi var?"). Araca binersen ön koltuğa geçiyor (görünmüyor).
- Eve 40 m kala Gülten Hanım terlikle kapının önüne çıkıp seni bekliyor; yanında E → teslim (Vicdan +2, +5 enerji, bir kutu lokum).
- 2 oyun saatinden uzun oyalanırsan Pamuk kollarından süzülüp eski köşesine dönüyor; yeniden bulunabilir.
- **Test:** muhtara "Pamuk'u gören oldu mu?" diye sor, işaretli yere git, Pamuk'u bul, E; hedefe yürü, Gülten Hanım'ın yanında E.
- **Riskler:** düşük. Kedinin kucaktaki duruşu oyuncu modelinin kol pozuyla birebir oturmayabilir (göğsün önünde süzülüyor gibi görünebilir).
- **Kapatma:** `world3d/pamuk3d.gd` → `KUCAK = false` (eski anında teslim).

## v278 — 06.12.2026 (test bekliyor)
- **Halı sahada top çitin dışına kaçıyor (D11+ halı saha devamı).** Kaleyi ıskalayan sert şutlar ara sıra çitin üstünden kavis çizerek dışarı uçuyor; maç duruyor, oyuncular çite dönüp bakıyor, biri "Abi topu atar mısın?!" diye sesleniyor.
- Topun yanına gidip **E: topu geri at** (Vicdan +1; içeriden "Zabıta abi transfer!"). Atmazsan 15 saniye sonra kenardaki bir çocuk atıyor, maç kaldığı yerden devam ediyor.
- **Maç sonu tartışması.** Rezervasyon saatinin son 6 dakikasında skor başa başsa iki oyuncu ortada burun buruna geliyor ("Faul değildi o!", "Saha saat dokuza kadar bizim!", "Rövanş! Haftaya aynı saat!"), ötekiler etraflarında halka oluyor. Yumruk yok, yalnız laf.
- Çitin dibinde E: **araya gir** (Amir +1, Vicdan +1), **saha sahibini çağır** ("Kavganın ücreti ayrı, saatlik." Esnaf +1) ya da **karışma** (hep birlikte dönerciye giderler).
- **Test:** hafta içi 17.00 sonrası / hafta sonu 10.00 sonrası açık halı sahanın çitinde maç izle; top dışarı düşünce yanına git, E. Saat :54'ten sonra tartışmayı bekle (her saat çıkmayabilir, ~%45).
- **Riskler:** düşük. Top çitin ötesinde bina/duvar varsa içine düşebilir (yine E ile alınır, ya da çocuk atar).
- **Kapatma:** `world3d/acik_saha3d.gd` → `TOP_DISARI = false`, `KAVGA = false`.

## v277 — 06.12.2026 (test bekliyor)
- **Tekneler ve vapurlar gördüğün dalgayla sallanıyor (G-GRAFİK (g) — grafik turu).** Su yüzeyindeki uzun dalgaların aynısı artık teknelere de işliyor: dalga tepesi altından geçerken tekne yükseliyor, pruva ile kıç arasındaki farkla baş vuruyor, iki yanı arasındaki farkla yalpa yapıyor.
- Rıhtıma yan yana bağlı tekneler eskiden hep birlikte aynı ritimde sallanırdı; şimdi dalga geçtikçe sırayla kalkıp iniyorlar.
- Trafikteki vapurlar, araba vapurları ve Haliç vapurları da hafifçe iner-kalkar ve baş vurur (büyük gövde olduğu için sakin). Binmiş olduğun vapur ve yakınındakiler oynamaz (güverte sabit kalsın diye).
- Yağmurlu/ıslak havada sallantı biraz büyüyor.
- **Test:** Eminönü / Karaköy rıhtımında bağlı teknelere bir süre bak; sonra iskeleden geçen vapuru izle. Yağmurda tekrar bak.
- **Riskler:** düşük. Vapur iskeleye yanaşırken birkaç santim iner-kalkar; iskele tahtasıyla arada küçük oynama görünebilir.
- **Kapatma:** `world3d/dalga3d.gd` → `ENABLED = false` (eski sinüs sallantısı geri gelir, vapurlar düz gider).

## v276 — 06.12.2026 (test bekliyor)
- **Cuma çift sıra parkına müdahale (D10b devamı).** Cami önündeki ikinci sıra araçların yanına gidince artık E ile seçenek çıkıyor:
  - **Ön cama uyarı kâğıdı:** iki aracın camında "5 dk" kâğıdının yanında sarı uyarı kâğıdı beliriyor (Amir +1).
  - **Tutanak:** sahipleri koşarak çıkıyor, araçlar çekiliyor, şerit açılıyor; arkadaki minibüs selektör yapıyor (Amir +2, Vicdan −1).
  - **Kalabalığa seslen** (yalnız çıkışta, 13.58 sonrası): "Gri sedanla beyaz sedan kimin?" — biri anahtarını arar, öteki ayakkabısını yarım giymiş koşar; araçlar tutanaksız çekilir (Amir +1, Vicdan +1).
- Cami başına günde bir kez; sonra "Park durumuna bak" yeni duruma göre konuşuyor. Uyarıdan sonra tutanak/seslenme hâlâ seçilebiliyor.
- **Test:** Cuma 12.30-14.00 arası adında "Cami" geçen bir caminin önüne git, ikinci sıradaki dörtlülü araçların yanında E'ye bas; üç seçeneği ayrı Cumalarda dene, trafiğin akışına bak.
- **Riskler:** düşük. İşlemden sonra sahne bir an yeniden kurulur (kalabalık yerinde yeniden belirir).
- **Kapatma:** `world3d/cuma_cikisi3d.gd` → `PARK_E = false`.

## v275 — 06.12.2026 (test bekliyor)
- **Akşam kesintisinde mum ışığında kapı önü (D-OLAY2 devamı).** Artık akşam elektrik gidince de (23.30'a kadar) esnaf tabureyi kapı önüne çekiyor: her grubun yanında meyve kasasının üstünde tabağa dikilmiş bir mum, kahvehanenin önünde pirinç gaz lambası. Alevler titreyen sıcak bir ışık saçıyor; karanlık sokakta küçük turuncu adacıklar oluşuyor.
- Mum ışığına özel sohbetler: "Mum ışığında para iki kat görünüyor", kepengi inmeyen esnafın mum nöbeti, lokantada "fine dining", gaz lambası babadan kalma çaycı...
- **Çaycı çırağı kapı kapı çay taşıyor (gündüz ve akşam).** Kahvenin önünde kesinti grubu varsa çırak tepsiyle aynı kaldırımdaki ya da karşıdaki esnafa çay götürüyor; bardağı bırakınca oturan esnafın elinde çay beliriyor, çırak kahveye dönüp sıradaki dükkâna gidiyor. Yakınındaysan: "Usta yolladı abi, elektrik yok ama çay var!"
- **Test:** akşam 18.30-22.30 arası kesinti çıkana kadar bekle (ya da saati ilerlet); kesinti alanındaki kahve/bakkal önüne git, mumlara ve çırağa bak. Gündüz kesintisinde de çırak dolaşmalı.
- **Riskler:** orta-düşük. Çırak iki grup arasında düz yürür; karşı kaldırıma geçerken yolun ortasından geçer (araç çarpışması yok, içinden geçer). Gruplar farklı sokaktaysa çırak çıkmaz.
- **Kapatma:** `world3d/kesinti_esnaf3d.gd` → `AKSAM_ON = false` (mumlar), `DAGIT_ON = false` (çırak); hepsi `ENABLED = false`.

## v274 — 06.12.2026 (test bekliyor)
- **Haritada ara sokak adları (D-ÇEŞİT devamı).** M ile haritayı açıp 6× ve üstüne yakınlaşınca adsız ara sokakların üstüne, sokağın yönünde, köşe levhasında yazan adın aynısı çıkıyor ("Menekşe Sk.", "Kuyulu Sk.", "Molla Şeref Sk."...). Levha, sağ alttaki HUD yazısı ve harita artık üçü aynı adı söylüyor.
- Yazılar adlı cadde yazılarının üstüne binmiyor; aynı ad yakın aralıkta tekrar edilmiyor; sokaktan uzun gelen yazı biraz daha yakınlaşınca beliriyor.
- "3 Caddeler" katmanı kapatılınca ara sokak adları da gizleniyor.
- **Test:** yarımadada M → fare tekerleğiyle Süleymaniye/Zeyrek/Balat arkalarına iyice yakınlaş; sonra o sokağa gidip köşe levhasına bak, ad aynı olmalı.
- **Riskler:** düşük. Haritayı ilk kez çok yakın açarken bir anlık takılma olabilir (sokak taraması; sonra önbellekten gelir). Eğri sokaklarda ad, sokağın en düz parçasına yazılır.
- **Kapatma:** `ui/harita_ara_sokak.gd` → `ENABLED = false`.

## v273 — 06.12.2026 (test bekliyor)
- **Araçlar artık asfalta basıyor (D-GRAFİK — grafik turu).** Trafikteki ve park etmiş her aracın altına yumuşak kenarlı koyu bir temas gölgesi geldi: tekerlek hizasında en koyu, gövde dışına doğru soluyor. Gece, yağmurda ve bulutlu havada araçlar eskisi gibi "yüzmüyor".
- Leke her aracın kendi ölçüsünde: otobüs/metrobüs uzun, dolmuş orta, kurye motoru ince. Yokuşta araç yatıksa leke de yere yatıyor.
- Gündüz açık havada hafif (güneş gölgesi zaten düşüyor), gece ve ıslak havada daha belirgin. Senin zabıta aracının altında da var.
- Vapurlarda ve T1 tramvayında yok; iç mekândayken çizilmez. 85 m'ye kadar, uzaklaştıkça siliniyor; tek çizim çağrısı, FPS'e etkisi çok az.
- **Test:** gece bir caddede dur, geçen araçların ve kaldırım kenarında park edenlerin altına bak; sonra gündüz yokuşta (Süleymaniye, Cihangir) park etmiş araçlara bak.
- **Riskler:** düşük. Bir araç türünün modeli ters eksenliyse leke yan dönük görünebilir (söylersen tür bazında düzeltilir).
- **Kapatma:** `world3d/arac_golge3d.gd` → `ENABLED = false` (yalnız oyuncu aracı: `OYUNCU = false`).

## v272 — 06.12.2026 (test bekliyor)
- **Ara sokakların adı da ekranda (D-ÇEŞİT devamı).** Adı olan caddelerde sağ altta beliren cadde adı artık adsız ara sokaklarda da çıkıyor: sokağa girince köşedeki mavi levhada yazan adın aynısı ("Menekşe Sk.", "Ayva Sk."...) birkaç saniye görünüp sönüyor.
- Altında küçük bir ara sokak notu: "ara sokak · çamaşır ipi sokak üstünden", "ara sokak · kediler yerli", "ara sokak · araç girmez (girer)"...
- Ad, sokak hattı boyunca aynı (levhalarla aynı kural): bir sokağı baştan sona yürürken ad değişmez, kavşakta ya da kısa parçada önceki ad korunur. Aynı sokağa 25 sn içinde dönersen tekrar gösterilmez.
- **Test:** yarımadada ana caddeden bir ara sokağa sap (Süleymaniye, Zeyrek, Balat arkaları); köşedeki levhaya ve sağ alttaki yazıya bak, ikisi aynı olmalı.
- **Riskler:** düşük. Çok kısa, eğri sokaklarda ad çıkmayabilir; iki ara sokağın kesiştiği yerde ad yön değişince değişir.
- **Kapatma:** `world3d/sokak_kimlik3d.gd` → `ARA_HUD = false`.

## v271 — 06.12.2026 (test bekliyor)
- **Uzaktaki kalabalık da yere basıyor (D-GRAFİK — grafik turu).** 30 m ötesinde basit gövdeyle çizilen yayaların ayağına da yumuşak temas gölgesi geldi (70 m'ye kadar, uzaklaştıkça siliniyor). İstiklal, Eminönü, pazar gibi kalabalık yerlerde uzaktaki insanlar artık asfaltın üstünde "yüzmüyor".
- Gölgeler yakın karakterlerdeki gibi güneşin tersine kayıyor, sabah-akşam uzuyor, gece silikleşiyor.
- **Yokuşta gölge zemine yatıyor:** Galata, Cihangir, Süleymaniye yokuşlarında karakter gölgeleri artık düz bir disk gibi yamaca gömülmüyor ya da havada kalmıyor; arazinin eğimine göre yatırılıyor.
- Kalite: tek çizim çağrısı (aynı MultiMesh, üst sınır 160 → 280 leke).
- **Test:** gündüz kalabalık bir caddede uzağa bak; sonra bir yokuşta yürüyen yayaların ayağına yakından bak.
- **Riskler:** düşük. Çok kalabalık sahnede yakın modeller önce çizilir, uzak lekeler sınırdan sonra kesilir. Merdiven basamağında leke basamak kenarında hafif eğik görünebilir.
- **Kapatma:** `world3d/ayak_golge3d.gd` → `UZAK_KALABALIK = false` (uzak kalabalık) / `EGIM = false` (yatırma); tümü `ENABLED = false`.

## v270 — 06.12.2026 (test bekliyor)
- **Cuma cami önündeki çift sıra park artık görünür (D10b devamı).** Cuma 12.30-14.00 arası camiye en yakın caddede kaldırım şeridine dizilmiş 4 araç, yanlarında ikinci sırada 2 araç daha: dörtlüleri yanıp sönüyor, ön camlarında küçük beyaz "5 dk" kâğıdı. İkinci sıra şeridi kapatıyor, arkada trafik birikip korna çalıyor (v265 sistemi); öteki yön akmaya devam ediyor.
- **Çıkışta cemaat kapıdan gerçekten çıkıyor:** 13.35'ten itibaren birer ikişer kapıdan çıkan amcalar ilk metrede ayakkabısını giyer gibi ağır ağır, sonra kaldırım boyunca iki yana dağılıp uzaklaşıyor.
- Mizah yine yalnız park ve kalabalık üstüne; ibadetin kendisi konu edilmiyor.
- **Test:** Cuma 12.30-14.00 arası adında "Cami" geçen bir mekânın önüne git (harita M); en yakın caddede park sırasına ve arkasındaki trafiğe bak, 13.35'ten sonra kapıyı izle.
- **Riskler:** orta-düşük. Cadde yönü karo komşuluğundan tahmin ediliyor; kavşak karosunda araçlar yan yola dönük dizilebilir. Caminin 36 m çevresinde cadde yoksa park sırası kurulmaz.
- **Kapatma:** `world3d/cuma_cikisi3d.gd` → `PARK_ON = false` (park sırası) / `DAGIL_ON = false` (dağılma); tümü `ENABLED = false`.

## v269 — 06.12.2026 (test bekliyor)
- **Velilerin şikâyet ettiği siyah cip artık gerçekten orada (D2c devamı).** Hafta içi sabah 07.50-08.20 ve öğleden sonra 15.25-15.55 arası, okul kapısının tam önüne, servislerin bir dış sırasına parlak siyah, koyu camlı bir cip yanaşıyor; dörtlüleri yanıp sönüyor ve şeridi kapatıyor (arkasında araçlar kuyruk olup korna çalıyor, v265 sistemi).
- **E (cipin yanında):** tutanak yaz ("Ben veliyim! İki dakika dedim!" — Amir +1; o gün velinin şikâyetini dinlediysen kapıdaki veliler alkışlar, Vicdan +1) ya da kamyonetin kornasına basıp sahibini çağır (tutanaksız, beslenme çantalı baba koşarak gelir). İkisinde de cip gidiyor, kuyruk çözülüyor ve o okulun önüne o gün bir daha gelmiyor.
- **Sabah girişte veliler:** ilkokul ve ortaokulda 07.45-08.25 arası 4-7 veli çocuğunu yanında yürüterek kaldırım boyunca kapıya getiriyor; çocuk kapıdan giriyor, veli arkasından bakıp geldiği yöne dönüyor.
- **Test:** hafta içi 07.50-08.20 ya da 15.25-15.55 arası bir ilkokul/ortaokulun (harita M, "İlkokulu"/"Ortaokulu") önüne git; cipi bul, arkasındaki trafiğe bak, E ile dene. Sabah 07.45'ten itibaren kaldırımdan gelen velileri izle.
- **Riskler:** düşük-orta. Cip, servislerin bir dışındaki şeride konuyor; çok dar sokakta karşı kaldırıma yakın durabilir. Okulun önünde cadde yoksa cip sokak karosuna konur ve trafik engeli eklenmez.
- **Kapatma:** `world3d/okul_cikisi3d.gd` → `CIP_ON = false` (cip) / `GIRIS_VELI = false` (sabah velileri); tüm okul önü: `ENABLED = false`.

## v268 — 06.12.2026 (test bekliyor)
- **Refüj direklerinin ışığı gece gerçekten görünüyor (D-GRAFİK h — grafik turu).** Geniş caddelerin ortasındaki çift kollu aydınlatma direklerinin iki lamba başından da şeritlere inen uzun, geniş, yumuşak ışık konisi (7,5 m; sokak lambası konisinden daha beyaz, LED armatür tonu). Yağmurda ve sisli gecede belirginleşiyor.
- Aynı lamba başları merceğe düşen küçük yıldız parıltısı veriyor (v231 sokak lambalarındaki gibi).
- **Islak asfaltta:** yağmurlu gecede refüj lambalarının yansıması da asfaltta kameraya doğru uzanıyor; yüksekte oldukları için şerit sokak lambasınınkinden daha geniş ve uzun.
- **Tutarlılık:** elektrik kesintisinde kesinti alanındaki refüj direkleri de artık sönüyor (önceden ışık havuzu yanmaya devam ediyordu).
- Kalite: Düşük kapalı; Orta 8, Yüksek 14 refüj lamba başı konisi.
- **Test:** gece (yağmurluysa daha iyi) refüjlü geniş bir caddede (ör. Vatan Bulvarı, Millet Caddesi gibi orta refüjlü yollar) yürü ya da araç kullan; direklerin altına ve asfalta bak.
- **Riskler:** düşük. Refüjü olmayan bölgelerde hiçbir şey değişmez. Çok uzun refüjde 14 koni üst üste görünebilir (toplamalı, parlaklık hafif).
- **Kapatma:** koni: `world3d/isik_konisi3d.gd` → `REFUJ = false`; parıltı: `world3d/lamba_parilti3d.gd` → `REFUJ = false`; yansıma: `world3d/islak_yansima3d.gd` → `REFUJ = false`.

## v267 — 06.12.2026 (test bekliyor)
- **Gündüz kesintisinde esnaf kapı önüne çıkıyor (D-OLAY2 devamı).** Gündüz elektrik gidince (v254) kesinti alanındaki en yakın üç dükkânın önüne tabureler çıkıyor: dükkân sahibi oturup sokağı seyrediyor, komşu esnaf ayakta el kol hareketiyle anlatıyor, biri telefonundan "elektrik ne zaman gelir" diye bakıyor.
- **Kahvede tüpte çay:** kahvehanenin önünde çaycı mavi tüpe bağlı üç ayaklı ocakta ikili çaydanlıkla çay demliyor (buhar tütüyor, tepside ince belli bardaklar), taburedeki müşteriler çay yudumluyor.
- Market ve esnafın camında elle yazılmış karton: "POS YOK / NAKİT".
- **E (grubun yanında):** sohbet (dükkâna göre: veresiye defterinin geri dönüşü, açılmayan elektrikli kasa, eriyen dondurma dolabı, "Planlı olan sadece SMS"), kahvede 5 ₺'ye çay (Enerji +8), kaldırımda açık alev uyarısı (Amir +1, Esnaf −1; çaycı ocağı kapı eşiğine çeker).
- Elektrik gelince tabureler toplanır, herkes içeri girer.
- **Test:** gündüz kesintisi rastgele (akşam kesintisi olmayan günlerin ~%22'si, 09.30-14.00 arası başlar; sabah 08.00'de BOĞAZDAŞ SMS'i gelirse o gün planlıdır). Kesinti başlayınca jeneratörlü bakkalın çevresindeki dükkân önlerine, özellikle kahvehaneye bak.
- **Riskler:** düşük. Dükkân kapısının yönü mekân noktasından tahmin ediliyor (iç mekân kapısıyla aynı yöntem); köşe dükkânda tabureler yan sokağa dönük çıkabilir.
- **Kapatma:** `world3d/kesinti_esnaf3d.gd` → `ENABLED = false`.

## v266 — 06.12.2026 (test bekliyor)
- **Kedinin gece dağıttığı çöp sabaha kalıyor (D7c devamı).** Gece kedinin konteynerden çekip yırttığı poşetin dağınığı (v260) artık 08.00'de sihirle kaybolmuyor: sabah 10.00'a kadar kaldırımda duruyor.
- **Şafakta martılar:** 06.00'dan itibaren kedi çekiliyor, dağınığa 2-4 martı iniyor; gagalıyor, birbirini kovalıyor. 4 m'ye yaklaşınca çığlık atıp havalanıyorlar, yarım dakika sonra geri iniyorlar.
- **Sabah çöpçüsü:** 07.00-09.10 arası her dağınığa kendi saatinde turuncu yelekli çöpçü abi geliyor: kaldırım boyunca yanaşıyor, süpürüyor (toz kalkıyor), çöpü yığıp yeni poşete dolduruyor ve gidiyor; martılar onu görünce dağılıyor. Yanındayken **E:** faraşı tutup yardım et (iş hemen biter, Vicdan +1) ya da sohbet ("Bu kedi her gece aynı konteyner. Ben ona Necati diyorum.").
- Dağınığı gece kendin topladıysan sabah ne martı ne çöpçü gelir; sabah toplarsan martılar sana çatıdan kırgın kırgın bağırır.
- **Test:** 19.00'dan sonra konteynerli bir sokakta kedi sahnesini izle (v260), sonra bekleyerek (1 oyun dakikası = 1 sn) sabah 06.00-09.30'a gel ve aynı konteynere dön.
- **Riskler:** düşük. Çöpçü kaldırım boyunca konteynerin yanından yürür; dar kaldırımda bir direğin içinden geçebilir (çarpışma yok). Sahne yalnız gece gerçekten oynamışsa sabaha kalır.
- **Kapatma:** `world3d/kedi_cop3d.gd` → `MARTI_ON = false` (martılar) / `SABAH_ON = false` (çöpçü); ikisi de kapalıysa eski gibi 08.00'de kaybolur. Tümü: `ENABLED = false`.

## v265 — 06.12.2026 (test bekliyor)
- **Yolu kapatan mikser ve tanker artık trafiği gerçekten durduruyor (D-İNŞAAT b + D8b).** Şantiye önüne yanaşan beton mikseri (10.00-15.00) ve su kesintisinde çeşme önüne gelen SUDAŞ tankeri durdukları şeridi kapatıyor: o şeritteki arabalar arkalarında durup kuyruk oluyor (öteki şerit akmaya devam ediyor), araçların içinden geçme bitti.
- Kuyruktakiler yakındaysan korna çalıp söyleniyor: "Çek şu kamyonu!", "Beş dakika dedin, yarım saat oldu!", "Ver şu betonu da gidelim!"
- **Senin müdahalen yolu açıyor:** tankerde "tanker yolu kapatmış" uyarısı (v252) şoförü kaldırıma yanaştırır, şerit o an açılır; mikserde tutanak (v217) mikserin erken gitmesini sağlar, gidince kuyruk çözülür.
- **Test:** hafta içi 10.00-15.00 bir şantiyenin önünde mikseri bekle (günde bir kez gelir) ya da su kesintisi olan bir çeşmenin önündeki caddede tankerin arkasına bak.
- **Riskler:** orta-düşük. Engel aracın şerit konumuna göre denetleniyor; çok dar sokakta iki yön de durabilir (sokak zaten tek şerit). Mikser kaldırımdaysa (yol karosu değilse) engel konmaz.
- **Kapatma:** `world/vehicles.gd` → `EK_ENGEL_ON = false` (araçlar eskisi gibi içinden geçer).

## v264 — 06.12.2026 (test bekliyor)
- **Islak asfaltta LED ekran ve reklam panosu yansıması (D-GRAFİK a — grafik turu).** Yağmurlu gecede kavşaklardaki belediye LED ekranlarının kehribar ışığı ve cadde kenarındaki ışıklı reklam panolarının (CLP / megalight) kendi fon renginde (mavi, kırmızı, yeşil...) geniş, dalgalı yansıması asfaltta kameraya doğru uzanıyor — GTA gecelerindeki renkli ışık çizgileri artık sokak lambası ve arabalarla sınırlı değil.
- Yansıma yalnız ekran/pano yanıyorken: elektrik kesintisi alanında söner.
- Kalite: Düşük kapalı, Orta 4, Yüksek 7 en yakın kaynak (öncelik araç ve trafik ışığında; şerit bütçesi aynı).
- **Test:** yağmurlu bir gecede (Esc → hava ya da yağmur bekle) geniş bir caddede reklam panosuna ve kavşaktaki LED ekrana doğru yürü; asfalta bak.
- **Riskler:** düşük. Pano yansıması lamba yansımalarıyla aynı şerit bütçesini paylaşır; çok kalabalık kavşakta uzaktaki sokak lambası yansımaları biraz azalabilir.
- **Kapatma:** yalnız bu ek: `world3d/islak_yansima3d.gd` → `REKLAM = false`; tüm yansımalar: `ENABLED = false`.

## v263 — 06.12.2026 (test bekliyor)
- **Sepet gerçek bakkala iniyor (D8c devamı).** Balkondan sepet sarkıtan teyzenin çırağı artık rastgele yönden değil, 70 m içindeki en yakın gerçek bakkal/marketin (haritadaki market mekânları: Hamdi Bakkal, Vefa Manavı, BAM Beyazıt...) tarafından geliyor ve o tarafa dönüyor; dükkân yakınsa kısa, uzaksa uzun yürüyor. Teyze bazen dükkânın adıyla sesleniyor: "Hamdi Bakkal! Sepet iniyor, ekmek!"
- **Sabah simitçisi:** 11.00'e kadar sepetlerin üçte biri simitçiye iniyor: "Simitçiii! Üç simit, bir de poğaça!" — tablalı simitçi geliyor, sepete susamlı simitleri koyuyor; teyze "Simitçi, yarın da gel!" diye sepeti çekiyor.
- "Ben götürürüm" seçeneğinin metni de gidilen dükkânın adını ya da simitçiyi anlatıyor.
- **Test:** sabah 08.00-11.00 ve öğleden sonra 16.00-19.00 arası, market mekânı olan bir sokakta (ör. Vefa, Beyazıt) birkaç dakika dolaş; sepet inince çırağın hangi yönden geldiğine bak.
- **Riskler:** düşük. Dükkân binanın arkasındaki sokaktaysa çırak yine aynı cephe boyunca o yönden gelir (kestirme yürüme yok).
- **Kapatma:** yalnız bu ek: `world3d/sepet3d.gd` → `GERCEK_BAKKAL = false`; tüm sepet: `ENABLED = false`.

## v262 — 06.12.2026 (test bekliyor)
- **Okul çıkışında veli kalabalığı (D2c).** İlkokul ve ortaokul çıkışında 15.20'den zile kadar kapının iki yanında 6-10 veli bekliyor: bebek arabalı anne-baba, iş çıkışı beyaz yakalı, teyzeler, amcalar; kimi sohbet ediyor, kimi kapıya bakıyor. Lisede veli yok.
- **Zilden sonra** (15.30) her veli kendi saatinde çocuğunu yanına alıp kaldırım boyunca yürüyerek uzaklaşıyor; 15.45 civarında kapı önü boşalıyor.
- **E (veli):** sohbet ("Sınıfın WhatsApp grubunda 214 okunmamış mesaj var...", "Dün gece üç saat volkan maketi yaptım; benim volkan ikinci oldu") ve kapı önüne çift sıra park eden siyah cip şikâyeti (günde bir, Vicdan +1).
- **Test:** hafta içi 15.20-15.45 arası bir ilkokul/ortaokulun (harita M, "İlkokulu"/"Ortaokulu") kapısına git; zili bekle, velilerin çocuklarla dağılmasına bak.
- **Riskler:** düşük. Yürüyen veli bir direğin/ağacın içinden geçebilir (çarpışma yok); çocuk modeli velinin yanında değil biraz önünde görünebilir.
- **Kapatma:** `world3d/okul_cikisi3d.gd` → `VELI_ON = false` (yalnız veliler); tüm okul önü: `ENABLED = false`.

## v261 — 06.12.2026 (test bekliyor)
- **Ofis katları akşam türüne göre yanıyor (D-KAT2 b).** Apartmanların üst katlarındaki diş kliniği, etüt merkezi, avukat bürosu, kuaför... (v221 tabelalı katlar) hava kararınca mesai bitene kadar kendi ışığıyla yanıyor: etüt merkezi, diş kliniği, dil okulu, fizik tedavi **soğuk beyaz floresan** (tavanda armatür çizgisi), avukat, mali müşavir, tercüme bürosu, yayınevi, mimar **sıcak sarı masa lambası**, kuaför pembemsi sıcak.
- Pencerelerin bir kısmında masa başında oturan kişi silueti; camdaki folyo ("LGS-YKS", "İMPLANT") arkadan aydınlanıyor. Etüt merkezinin bir floresanı bozuk: ara ara çıtırdayıp sönüyor.
- **Kapanış saatleri:** etüt 22.00, dil okulu 21.30, kuaför 21.00, diş 20.30, fizik tedavi 20.00, öteki ofisler 19.30 civarı (her ofis biraz farklı, bazıları erkenden kaçıyor). Kapanınca pencere sıradan apartman penceresine döner. Elektrik kesintisinde yanmazlar.
- **Test:** akşam 18.00-21.00 arası Beyazıt/Aksaray/Çapa civarında tabelalı ofis katı olan apartmanlara bak; 22.00'de yalnız etüt merkezleri yanık kalmalı.
- **Riskler:** düşük-orta. Işık dörtgeni pencere oyuğuyla tam örtüşmeyebilir (pencere ızgarası shader'da, dörtgen tabela hesabından) — kayma görürsen bildir. Yokuşlu sokakta bina tabanı farkı doğru eklendi ama denenmedi.
- **Kapatma:** `world3d/ofis_isik3d.gd` → `ENABLED = false`.

## v260 — 06.12.2026 (test bekliyor)
- **Kedi çöp poşetini çekip dağıtıyor (D7c, kediler devamı).** Akşam 19.00'dan sabah 08.00'e kadar çevrendeki çöp konteynerlerinin bazılarında kapağın üstünde bir kedi oturuyor. Yaklaşınca (26 m) sahne oynuyor: kedi poşete eğiliyor, "miyav" diye yere atlıyor, siyah poşeti dişleriyle geri geri kaldırıma sürüklüyor, poşet yırtılıyor; portakal kabuğu, köfte kâğıdı, yoğurt kabı etrafa saçılıyor, kedi oturup ziyafete başlıyor.
- **E (dağılmış çöpün yanında):** topla ve konteynere at (3 dk, Vicdan +1 — kedi kapağa çıkıp sana sırtını dönüyor), poşete bak: saatsiz çöpün sahibi kargo etiketinden/faturadan çıkıyor (günde bir, Amir +1), kediyi sev.
- Taşma yığını (çöp denetimi) olan konteynerde sahne çıkmıyor; aynı gece geri döndüğünde sahne baştan oynamıyor, dağılmış hâli duruyor.
- **Test:** akşam 20.00'den sonra yarımadada konteynerli bir sokakta yürü (konteynerlerin ~%35'inde kedi var), kapağın üstündeki kediye yaklaş.
- **Riskler:** düşük. Yokuşlu sokakta poşet/kedi zemine biraz gömük ya da havada görünebilir; kedinin atladığı yer bir direğe/araca denk gelebilir.
- **Kapatma:** `world3d/kedi_cop3d.gd` → `ENABLED = false`.

## v259 — 06.12.2026 (test bekliyor)
- **Işığı sönük kavşakta trafik karmaşası (D-OLAY2, elektrik kesintisi devamı).** Kesinti alanındaki kavşaklarda araçlar artık durmadan geçmiyor: her sürücü durma çizgisinde 1-3 saniye durup bakınıyor, sonra geçiyor. Arkada kuyruk birikiyor, kimin önce geçeceği belli değil; yakındaysan kornalar ve balonlar: "Işık yok diye yol senin mi oldu!", "Sağdan gelen önce! Hangi sağ?", "Bir zabıta yok mu şurada!"
- **El işaretiyle yönetmenin farkı:** oyuncu kavşağı düdükle yönetirken (v249) o kavşakta bakınma ve korna biter, araçlar senin döngüne uyar.
- **Asansörde mahsur kalanlar:** kesinti alanında 4+ katlı bir apartmanda asansör katlar arasında kalıyor: kapının üstünde titreyen "İMDAAAT! ASANSÖRDE KALDIK!" bağırışı, kapının önünde telaşlı kapıcı Remzi Efendi.
- **E (o apartmanın kapısında):** acil anahtarıyla asansörü aç (8 dk, Vicdan +2, Amir +1 — içeriden önce bir file portakal, sonra teyze, sonra yönetici çıkıyor), içeridekilere moral ver (yedi yıllık komşular asansörde tanışıyor), Remzi Efendi'ye sor. Kurtarmazsan elektrik gelince asansör kendiliğinden iner.
- **Test:** akşam elektrik kesintisi başlayınca (v245; kesinti alanı haritada/HUD'da duyurulur) bir kavşağa git, araçların durup kalkmasına bak; sonra çevredeki apartman girişlerinde bağırışı ara.
- **Riskler:** düşük-orta. Sönük kavşakta kuyruk uzarsa (çok araçlı caddede) trafik kesinti boyunca yavaş akar — bilerek. Kapıcı kapı önündeki başka eşyayla (kargo kutusu) iç içe görünebilir.
- **Kapatma:** kavşak: `world/sonuk_kavsak.gd` → `ENABLED = false`; asansör: `world3d/asansor_mahsur3d.gd` → `ENABLED = false`.

## v258 — 06.12.2026 (test bekliyor)
- **Deniz baştan güzelleşti (G-GRAFİK g — grafik turu).** Boğaz ve Haliç artık gökyüzünü gerçekten yansıtıyor: öğlen mavi, altın saatte turuncu-pembe, yağmurda gri. Yansıma bakış açısına göre güçleniyor (alçaktan bakınca su ayna gibi, tepeden bakınca koyu ve derin).
- **Güneş yolu:** güneşe doğru bakınca dalgaların üstünde pırıl pırıl kıvılcımlar ve parlak bir yol; gece ay doğunca suda **ayın gümüş yolu** (yağmurda kaybolur).
- **Kıyıda dalga:** rıhtıma ve sahile doğru yürüyen ince köpük şeritleri (dalga gelip çekiliyor), kıyı çizgisi artık karo karo kırık değil, dalgalı. Yakında rüzgâr kırışıkları (uzakta titreme yapmasın diye sönüyor).
- **Haliç ve dar koylar** açık denizden farklı: yeşilimsi, bulanık su rengi. Dalga sırtlarında güneş altında hafif turkuaz ışık geçişi.
- **Yağmurda** suya düşen damla halkaları ve açıkta beyaz köpüklü dalga sırtları.
- **Test:** Eminönü/Karaköy rıhtımında gün batımı (17.00-18.00) güneşe dön; gece 22.00 sonrası Boğaz'a bak (ay); yağmurlu günde rıhtıma yaklaş; Haliç ile Boğaz'ı karşılaştır. Esc → G ile Düşük kalitede kırışık/halka kapanır.
- **Riskler:** orta-düşük. Yeni shader Godot'ta ilk kez derleniyor; hata olursa deniz pembe/görünmez olur → kapat ve bildir. Güneş pırıltısı fazla parlak gelirse `su2.gdshader` içinde `piril * ... 6.0` değerini düşür.
- **Kapatma:** `world3d/su_kalite3d.gd` → `ENABLED = false` (v38 suyu aynen döner).

## v257 — 06.12.2026 (test bekliyor)
- **Şantiye kumunda oynayan çocuklar (D-İNŞAAT b).** Mesai dışında (hafta içi 18.00'den sonra, Pazar bütün gün) gün ışığında, en yakın iki şantiyeden birinin kum yığınında: dibinde oturup kumdan kale yapan çocuk (yanında sarı kova, mavi kürek, kuleli küçük kale) ve kum tepesinde kollar havada zıplayan ikincisi (kumda uyuyan kedi yoksa), her düşüşte kum tozu.
- **Yaprak yığınına atlayan çocuk (D-ÇEŞİT, v256 devamı):** Cumartesi-Pazar 09.30-12.30 arası çöpçünün bıraktığı yaprak yığınlarından birine çocuk koşup kollar havada dalıyor; her seferinde yapraklar havalanıyor.
- **E (kum başında):** "Burası şantiye, çıkın" (Vicdan +1), güvenlik bandı yok — müteahhide tutanak (Amir +1), kaleye kule ekle ("ZABITA KALESİ"). **E (yaprakta):** sen de atla (Enerji −2, Vicdan +1) ya da "çöpçü abi topladı, dağıtma" ricası.
- **Test:** Pazar öğleden sonra bir şantiyenin (iskeleli bina, kaldırımda kum-tuğla) önüne git; Cumartesi sabahı ağaçlı bir caddede yaprak yığını ara.
- **Riskler:** düşük. Kum başındaki çocuk tuğla paletine yakın oturabilir; zıplayan çocuk kum yığınının içine biraz gömülü görünebilir.
- **Kapatma:** `world3d/cocuk_oyun3d.gd` → `ENABLED = false`.

## v256 — 06.12.2026 (test bekliyor)
- **Çöpçü sabahları yaprak süpürüyor (D-ÇEŞİT, v246 yapraklarının devamı).** Cadde ağaçları 30 m'lik parçalara ayrıldı; her parçanın çoğu her sabah kendi saatinde (06.30-10.30 arası) süpürülüyor. Süpürülen kaldırımda yaprak neredeyse kalmıyor, öğleden sonra ağaçlar döktükçe yavaş yavaş geri geliyor (akşama yarısı kadar). Bazı ara parçalar hiç süpürülmüyor; Pazar ekip yarım.
- Süpürme sırasında turuncu yelekli çöpçü ağaçların dibinde ileri geri yürüyerek süpürüyor, süpürgenin ucundan sarı-kahve yaprak tozu kalkıyor; kaldırım kenarında yeşil el arabası.
- Süpürülen yerde kaldırım kenarında **yaprak yığını + ağzı bağlı siyah torba** öğlene kadar bekliyor (kışın yığın kahveleşmiş).
- **E (çöpçünün yanında):** süpürgeyi al, sen süpür (o parça hemen temizlenir; Vicdan +1, Enerji −5) ya da sohbet (çınar-akasya yaprağı, yığına atlayan çocuklar...).
- **Test:** sonbahar/kış ayında (oyun Aralık'ta başlıyor) sabah 06.30-10.30 arası ağaçlı bir caddede yürü; çöpçüyü bul, süpürdüğü yerle öteki parçayı karşılaştır.
- **Riskler:** düşük. Yerdeki yapraklar artık saat başı yeniden kuruluyor (süpürme saat başında görünür hâle geliyor; çöpçü giderken yapraklar bir süre daha durabilir). Uçuşan yapraklar da saat başı baştan başlar.
- **Kapatma:** `world3d/yaprak_supur3d.gd` → `ENABLED = false` (yapraklar v246'daki gibi süpürülmez).

## v255 — 06.12.2026 (test bekliyor)
- **Açık halı sahalar artık gerçek saha (D11+ halı saha devamı).** Haritadaki yeşil saha alanlarına (özellikle Tarihi Yarımada'da onlarcası var) beyaz çizgiler (kenar, orta çizgi, orta yuvarlak, ceza alanları, penaltı noktası), ağlı iki kale, küçük sahalarda 4,5 m yeşil tel örgü çit, büyük çim sahalarda alçak korkuluk, köşelerde projektör direkleri ve çitte saha adı ("GOLCÜ HALI SAHA — Rezervasyon: 0 555 GOL 00 00") geldi.
- **Rezervasyon saatinde maç:** hafta içi 17.00-01.00, hafta sonu 10.00-01.00 en yakın sahada (saat başı ~%80 dolu) küçükte 5'e 5, büyükte 7'ye 7 maç: top fiziği, pas, şut, kaleciler topu takip ediyor, gol olunca golcünün başında "GOOOOL!" balonu, çitte turuncu skor tabelası. Skor her saat başı (yeni rezervasyon) sıfırlanıyor.
- **Gece projektörleri** yanıyor; saha ışık altında, uzaktan seçiliyor.
- **E (çitin dibinde):** maçı izle (15 dk), "Eksik var mı?" — kaleye geç (Enerji −12), gece 23.00'ten sonra gürültü şikâyeti (Amir +1, Vicdan −1; ışıklar söner, maç biter).
- **Test:** akşam 18.00'den sonra haritada yeşil (saha) bir alana git; M haritasında yeşil dikdörtgenler. Hafta sonu öğlen de maç var.
- **Riskler:** orta-düşük. Saha alanı düzensizse (%70'ten az dolu) çizilmiyor; bazı OSM sahaları bina/ağaçla iç içe olabilir. Çitin çarpışması yok (içinden geçilebilir). 14 oyuncu modeli + top her karede güncelleniyor (yalnız en yakın 1 saha).
- **Kapatma:** `world3d/acik_saha3d.gd` → `ENABLED = false`.

## v254 — 06.12.2026 (test bekliyor)
- **Kesintide tabelalar da söner (D-OLAY2).** Akşam elektrik gidince kesinti alanındaki dükkân tabelaları kararıyor (yazı soluk), önlerindeki vitrin ışığı lekesi kayboluyor, ıslak asfalttaki vitrin ve neon yansıması da gidiyor. Yalnız jeneratörlü bakkalın tabelası yanık kalıyor — karanlık sokakta tek ışık.
- **Gündüz kesintisi:** akşam kesintisi olmayan günlerin ~%22'sinde gündüz (09.30-14.00 arası başlar, 45 dk - 2 saat) elektrik gidiyor; çoğu planlı, SMS sabah 08.00'de ("Buzdolabınızı açmayın."). Trafik ışıkları sönüyor (el işaretiyle yönetme çalışıyor), jeneratörlü bakkal ve BOĞAZDAŞ arıza ekibi geliyor; balkona fenerli komşu çıkmıyor.
- Gündüze özel replikler: yarım sakalda susan berber makinesi, tüpe geçen kahvehane semaveri, online sınavı yarıda kalan genç, "Buzdolabını kimse açmasın!" teyze, elektrikli ekmek kesme makinesi çalışmayan fırın. Jeneratör menüsünde gündüz modem + tıraş makinesi şarjda.
- **Test:** akşam kesintisinde (18.30-22.30) dükkânlı bir caddeye bak: tabelalar sönük, bakkal yanık. Gündüz kesintisi için birkaç gün 09.30-14.00 arası dışarıda kal (SMS gelirse saat yazıyor).
- **Riskler:** düşük. Tabela karartması neon titremesinin örtüsünü kullanıyor; kesinti bitince tabela bir sonraki karede eski hâline dönüyor.
- **Kapatma:** `world3d/elektrik_kesinti3d.gd` → `GUNDUZ = false` (gündüz kesintisi yok), `TABELA = false` (tabelalar kesintide de yanar); tümü `ENABLED = false`.

## v253 — 06.12.2026 (test bekliyor)
- **Kendi aracının ıslak asfalttaki yansıması (D-GRAFİK a, grafik turu).** Yağmurlu/ıslak gecede zabıta kamyonetini sürerken arkadan bakan kamerada iki kırmızı stop şeridi asfaltta sana doğru uzanıyor; fren yapınca (ya da dururken) parlıyor, gaza basınca sönükleşiyor. Kamerayı öne çevirince (ya da araç sana dönünce) beyaz far şeritleri.
- **Tepe lambası yansıması:** araç sürülürken tepedeki turuncu-mavi lamba asfaltta geniş, renk değiştirerek yanıp sönen bir şerit bırakıyor — GTA gecesi havası.
- **Neon tabela yansıması:** dükkân vitrininin sıcak yansımasının yanına, tabelanın kendi renginde (kategori rengi: eczane yeşili, kırmızı, mavi...) dar ikinci bir şerit eklendi; ıslak caddede tabelalar renk renk yere akıyor.
- **Test:** yağmurlu bir gece (ya da yağmur sonrası) araca bin, ışıklı dükkânların olduğu bir caddede sür; fren yap, kamerayı V ile değiştir. Grafik kalitesi Düşük'te kapalı.
- **Riskler:** düşük. Yansıma şerit bütçesi aynı (Orta 40 / Yüksek 72); oyuncu aracı 5 şeride kadar yer aldığı için uzak sokak lambalarından biri-ikisi eksilebilir.
- **Kapatma:** `world3d/islak_yansima3d.gd` → `OYUNCU = false` (araç), `NEON = false` (tabela rengi); tümü `ENABLED = false`.

## v252 — 06.12.2026 (test bekliyor)
- **Çeşme başında güvercinler (D8b).** Gündüz kuru havada tarihi çeşmelerin önünde 3-6 güvercin gagalıyor, zıplıyor; biri yalağın kenarında su içiyor. Üstlerine yürüyünce kanat çırparak kaçışıp havalanıyorlar, ~40 saniye sonra geri konuyorlar.
- **Su içen kedi:** bazı günler (çeşmeye göre ~%35) 07.00-21.00 arası sarman bir kedi yalağın kenarına çıkmış, başını eğip su içiyor; o gün güvercinler kediden uzak, çeşmenin öbür ucunda.
- **SUDAŞ su tankeri:** planlı su kesintisi olan semtte (çeşme kuyruğu olan gün) 11.00-17.30 arası, en yakın kesinti çeşmesinin önündeki ilk araç yoluna kaldırım tarafından beyaz-mavi "SUDAŞ İÇME SUYU" tankeri yanaşıyor: arka musluk + hortum, ikaz konisi, bidonlu 3-5 kişilik kuyruk, kabinin yanında telefonla konuşan şoför.
- **E (tankerin arkasında):** teyzenin bidonlarını taşı (Vicdan +1, Enerji −4), şoförle konuş, "tanker yolu kapatmış" uyarısı (Amir +1, Vicdan −1).
- **Test:** gündüz tarihi bir semtte (Sultanahmet, Süleymaniye-Vefa, Balat) mermer duvar çeşmesi bul, güvercinlerin üstüne yürü. Tanker için çeşmede "PLANLI SU KESİNTİSİ" kâğıdı olan bir gün 11.00-17.30 arası gel.
- **Riskler:** düşük. Tanker yalnız yol karosu bulunursa ve gövdesi binaya değmiyorsa kuruluyor; trafik araçları tankerin içinden geçebilir (görünür araç değil, dekor).
- **Kapatma:** `world3d/cesme_ek3d.gd` → `ENABLED = false`.

## v251 — 06.12.2026 (test bekliyor)
- **Piknikten geriye kalanlar (D-GRAFİK, v250 mangalının devamı).** Cumartesi ve Pazar 19.00'dan sonra, gün içinde piknik yapılan park köşelerinde: örtünün sararmış izi, mangal yerinde köz yanığı ve kül, ağzı bağlanmış poşetler, pet şişe, karton tabak, ayran kabı, çekirdek kabuğu öbeği; yazın karpuz kabuğu. Piknik yerleri mangal sistemiyle birebir aynı (öğlen piknik gördüğün yerde akşam çöpü görürsün).
- **Taşan çöp kutusu:** her piknik alanının kenarında yeşil belediye kutusu; Pazar 15.00'ten itibaren kapağı kalkık, tepeleme dolu, dibine torbalar yığılmış.
- **Martılar:** gün ışığında çöplerin arasında 1-3 martı gagalıyor, arada zıplıyor.
- **Sabah çöpçüsü:** ertesi sabah (Pazar/Pazartesi) 06.50-09.50 arası her alan kendi saatinde temizleniyor; öncesindeki yarım saatte turuncu yelekli çöpçü yeşil el arabası ve dev çuvalıyla başında. Temizlenen yerde yalnız soluk çim izi kalıyor, kutu boşalıyor.
- **E:** kendin topla (Vicdan +1, Enerji −5), Temizlik İşleri'ne bildir (Amir +1; ertesi sabah ekip yarım saat erken), çöp kutusuna bak, martılara bırak; çöpçü oradaysa bir çuval da sen tut (Vicdan +1) ya da sohbet.
- **Test:** Cumartesi/Pazar 19.00'dan sonra ya da Pazar/Pazartesi 07.00-09.30 arası bir parka git (kışın piknik olasılığı %35, birkaç park dene).
- **Riskler:** düşük. Çöp kutusu alanın 3,7 m yanına konuyor; park kenarında yol/kaldırıma ya da bir ağaca yakın düşebilir.
- **Kapatma:** `world3d/piknik_cop3d.gd` → `ENABLED = false`.

## v250 — 03.12.2026 (test bekliyor)
- **Hafta sonu parkta piknik (D-GRAFİK + D5b).** Cumartesi-Pazar 11.30-19.00 arası kuru havada, parkların ağaçsız iç kısımlarında en çok 4 piknik grubu: yere serilmiş renkli örtü, soğutucu çanta, termos, ekmek poşeti, ayaklı mangalda kızaran köz ve köfteler; başında közü yelpazeleyen amca, örtüde oturan teyze/genç/çocuk, ayakta çay içen biri.
- **Köz dumanı:** mangallardan yükselen, rüzgârla sürüklenen gri duman (gece köze yakın kısmı turuncu); köz gece daha parlak.
- **Pazar akşamı balkon mangalı:** Pazar 17.30-22.00 (Cumartesi daha seyrek) çevredeki 1-2 açık balkonda küçük mangal ve başında biri, duman cepheyi yalıyor. Yakından geçince "Çamaşırlarım!" bildirimi.
- **E (piknikte):** "Afiyet olsun" (köfte-ekmek ikramı, Enerji +10), çimde mangal yasak uyarısı (Amir +1, Vicdan −1) ya da mangal alanını göster (Vicdan +1). **E (balkon altında):** yukarı seslen (Amir +1), alt kat komşusunu dinle, "Komşu, bir şiş de bize!" (sepetle dürüm iner, Enerji +5).
- Mevsime göre olasılık: yaz tam, bahar/güz %70, kış %35 ("kış güneşinde termoslu piknik"). Oyun Aralık'ta başladığı için ilk haftalarda seyrek ama görünür.
- **Test:** Cumartesi/Pazar öğleden sonra bir parka (yeşil alan) git; Pazar akşamı 18.00'den sonra apartmanlı bir sokakta yukarı bak.
- **Riskler:** düşük. Piknik grubu park ağaçlarını city3d ile aynı formülle atlıyor ama park bankıyla üst üste binebilir; balkon mangalı balkon_hayat kişisiyle aynı balkona düşebilir.
- **Kapatma:** `world3d/mangal3d.gd` → `ENABLED = false`.

## v249 — 03.12.2026 (test bekliyor)
- **Kesintide trafik ışıkları söner (D-OLAY2).** Akşam elektrik gidince kesinti alanındaki kavşakların lambaları kararıyor; ışık direğinin parıltısı ve ıslak asfalttaki yansıması da gidiyor. Araçlar artık o kavşaklarda kırmızıda durmuyor; ilk yaklaştığında korna ve "kavşak karıştı" bildirimi. Sönük kavşakta kırmızıdan geçen oyuncuya ceza yok.
- **El işaretiyle trafik yönet:** yayayken sönük kavşağın ortasına git, E → "El işaretiyle trafiği yönet". Sen orada durdukça o kavşak eski düzenine döner (araçlar sırayla durur), arada şoförlerden/balkonlardan replikler. 5 oyun dakikası dayanıp ayrılınca Amir +1, Vicdan +1.
- **Balkona çıkan komşular:** kesinti başlayınca çevredeki 3-5 açık balkona telefon fenerli komşular çıkıyor.
- **BOĞAZDAŞ arıza ekibi:** plansız kesintide 12 dk sonra (planlıda hemen) jeneratörlü bakkalın biraz ilerisine turuncu ışıklı beyaz kamyonet yanaşıyor; kaldırımda kapağı açık dağıtım panosu, ikaz konileri, çalışan iki teknisyen. E: ekibe sor, bakkaldan çay söylet (Vicdan +1) ya da "kaldırıma park" tutanağı (Amir +1, Vicdan −1; tartışma yüzünden kesinti 8 dk uzar).
- Belediye LED ekranlarının kayan yazısı kesinti alanında kayboluyor.
- **Test:** 2. günden sonra akşam 18.30-22.30 arası sokakta bekle (günlerin ~%40'ında kesinti olur); bir kavşağa yürü.
- **Riskler:** orta-düşük. Kamyonet kaldırıma göre konumlandığı için dar sokakta binaya ya da trafik şeridine taşabilir; trafik araçları içinden geçebilir. Balkon kişisi balkon_hayat'ın kişisiyle aynı balkona düşebilir.
- **Kapatma:** `world3d/kesinti_ek3d.gd` → `ENABLED = false` (ışıklar kesintide de yanar).

## v248 — 03.12.2026 (test bekliyor)
- **Cuma öğlesi cami önü (D10b haftalık ritim, nötr ortam).** Cuma 12.30-14.00 arası camilerin (Süleymaniye, Sultanahmet, Yeni Camii…) önündeki meydanda: 12.30'da gelen gruplar, vakitte sakin bir ön (yalnız satıcılar bekliyor) ve kapı önünde ayakkabı sırası, 13.35'ten sonra çıkış kalabalığı: sohbet eden, el sallayan, tokalaşan gruplar.
- **Üç seyyar tezgâh:** "Süzme bal · köy peyniri", "Takke · tespih · misvak", "3 çift çorap 100 ₺" — katlanır masa, kavanozlar, karton tabela.
- **E (tezgâhlarda):** göz yum (Esnaf +1; "arı bizzat kendisi getirdi"), kaldırımı açmalarını söyle (Amir +1) ya da izinsiz satış tutanağı (Amir +2, Esnaf −1, Vicdan −1). **Kalabalıkta:** ayakkabısını bulamayan amcaya yardım et (Vicdan +1), çift sıra park durumuna bak.
- Mizah yalnız satıcılar, park ve ayakkabı karmaşası üzerine; ibadetin kendisi konu edilmiyor.
- **Test:** Cuma günü 12.30-14.00 arası Süleymaniye ya da Sultanahmet Camii meydanına git.
- **Riskler:** düşük-orta. Kalabalık, caminin en yakın açık (meydan/sokak) karosuna kuruluyor; bazı camilerde bu yan kapı ya da arka sokak olabilir.
- **Kapatma:** `world3d/cuma_cikisi3d.gd` → `ENABLED = false`.

## v247 — 03.12.2026 (test bekliyor)
- **Paramatik önünde kuyruk (D1b).** Banka kapısının yanındaki sokak ATM'sinin önünde, kaldırım boyunca dizilen kuyruk: baştaki makineye eğilmiş tuşlara basıyor, arkadakiler telefonla bekliyor. Sayı saate ve takvime göre: gece boş, gündüz 1-2 kişi, öğle arası ve Cuma akşamüstü kalabalık, ayın 1-3'ü (maaş günleri) uzun, **ayın 17'si emekli maaş günü** 4-6 teyze-amca.
- **ATM kuyruğunda tartışma (detay defteri olayı):** bazen öndeki "bütün apartmanın faturasını" ödüyor, ikinci sıradaki bağırıyor; replikler havada yazıyor. E: araya girip sırayı düzenle (Vicdan +1) ya da ikisine de uyarı (Amir +1).
- **"Paramatik kartımı yuttu!":** baştaki makineye vuruyor. E: teselli et ya da bankayı çağır — mesai saatindeyse güvenlik çıkıp kartı kurtarır (Vicdan +1), değilse "beş iş günü" esprisi.
- Her kuyrukta E ile "kuyruğu dinle": 50'lik veren makine, komisyon için üç sokak yürüyenler; maaş gününde "Yattı mı?" sohbeti.
- **Test:** gündüz bir bankanın (Esnaf Bankası, Halkın Bankası…) kapısına git, sağındaki Paramatik'in önüne bak; ayın 17'sinde ya da 1-3'ünde tekrar gel.
- **Riskler:** düşük. Kuyruk cepheye paralel dizildiği için köşe binalarda son kişiler köşeyi dönmeden duvara yakın durabilir.
- **Kapatma:** `world3d/atm_kuyruk3d.gd` → `ENABLED = false`.

## v246 — 03.12.2026 (test bekliyor)
- **Dökülen yapraklar (D-ÇEŞİT + grafik turu).** Cadde ağaçlarının dibinde ve kaldırım boyunca yassı yaprak kümeleri: ağaç çukurunda yoğun, cadde boyunca seyrelen, rüzgâr altına doğru kaymış. Sarı, turuncu, kızıl, kahve tonlar karışık.
- **Mevsimle değişir:** Eylül'de birkaç sarı yaprak, Ekim-Kasım'da halı gibi, Aralık'ta (oyunun başladığı ay) hâlâ bol ama kahveleşmiş, Ocak-Şubat'ta çürümüş koyu kalıntı, bahar-yaz boyunca yok. Gün gün bir sonraki aya kayıyor (ağaç taçlarının rengiyle aynı takvim).
- **Uçuşan yapraklar:** en yakın birkaç ağacın tacından dönerek süzülen yapraklar, şehirdeki rüzgârın yönüne savruluyor. Yağmurda yerdeki yapraklar koyulaşıp parlıyor, düşenler daha hızlı iniyor. Palmiyeden yaprak dökülmüyor.
- **HUD'da takvim ayı:** gün kutusunda artık "ayın 3'ü" yerine "3 Aralık" yazıyor.
- **Test:** ağaçlı bir caddede (Bağdat Caddesi, Moda, Nişantaşı gibi çınarlı/ıhlamurlu) yürü; yere ve taçlara bak. Grafik kalitesi Düşük'te kapalı.
- **Riskler:** düşük. Yapraklar kaldırım yüksekliğine konuyor; yokuşta ya da dar kaldırımda bir kısmı hafif havada/yolda görünebilir. Uzak yaprak kümeleri 75 m'den sonra çizilmez.
- **Kapatma:** `world3d/yaprak3d.gd` → `ENABLED = false` (hiç yaprak yok), yalnız uçuşanlar `UCUSAN = false`. HUD ay adı `main.gd` `_update_hud` satırında.

## v245 — 03.12.2026 (test bekliyor)
- **Mahallede elektrik kesintisi (detay defteri "olaylar": elektrik kesintisinde sokak karanlığı).** Günlerin yaklaşık %40'ında akşam 18.30-22.30 arası, çevrende (~110 m) elektrik gidiyor: pencereler, vitrinler ve sokak lambaları sönüyor; lamba ışık havuzları, ışık konileri, lamba parıltısı ve ıslak asfalttaki lamba şeritleri de o bölgede kayboluyor. Birkaç pencerede titreyen turuncu **mum / şarjlı lamba** ışığı kalıyor.
- Kesinti 35-80 dakika sürüyor. Yarısı **planlı**: aynı gün 10.00'da "BOĞAZDAŞ" (kurgusal dağıtım şirketi) SMS'i geliyor; diğerleri habersiz ("Bizde de mi gitti?"). Elektrik gelince bütün mahalleden "Oleeey!".
- **Jeneratörlü bakkal:** kesinti merkezine en yakın bakkal/esnafın önünde takır takır çalışan sarı jeneratör, egzoz dumanı, kapıda mahallede yanan tek sıcak ışık; uzatma kablosuna telefonlarını takmış 2-4 komşu ve kapıda bakkal. **E:** telefonunu şarj et, şarj sırasını düzenle (Vicdan +1), gürültü/egzoz uyarısı (Amir +1, Vicdan −1), arıza hattını ara (bekleme müziği; kesinti 10 dk kısalır).
- **Test:** akşam 18.30'dan sonra sokakta dolaş (birkaç gün dene; F-tuşlarıyla saat ilerletme varsa kullan). Işıklar gidince en yakın bakkal önünde jeneratörü bul, E'ye bas.
- **Riskler:** orta. Şehir shader'ına (city.gdshader) küçük bir ek yapıldı (derleme hatası olursa şehir görünmez olur; dikkatle kontrol ettim). Tabelalar, LED ekranlar ve araç farları kesintide de yanar (jeneratörlü kabul edildi). Jeneratör, mekânın kapı yönü tahminine göre kaldırıma konur; bazı köşelerde duvara yakın durabilir.
- **Kapatma:** `world3d/elektrik_kesinti3d.gd` → `ENABLED = false` (kesinti hiç olmaz, shader eklentisi devre dışı kalır).

## v244 — 03.12.2026 (test bekliyor)
- **Balkonlarda üç yeni sahne (D5b balkon tipleri devamı).** 10-13 arası **cam silen teyze**: kırmızı plastik taburenin üstünde, yanında kova, elindeki gazete kâğıdı balkon kapısının camında gidip geliyor. E: "Teyze, düşeceksiniz!" uyarısı (Vicdan +1, "gazete + sirke, Avrupa'da yok bu teknoloji") ya da "Kolay gelsin".
- **Hafta sonu balkon kahvaltısı** (Cumartesi-Pazar 08.30-11.30): balkonda küçük masa, iki plastik sandalye, karşılıklı oturan iki kişi; çaydanlık-demlik, beyaz peynir, zeytin, domates, bal tabakları, ince belli bardaklar. E: "Afiyet olsun!" → günde bir kez ipe bağlı sepetle simit + peynir iner (Enerji +8).
- **Üst-alt kat balkon kavgası** (17.00-20.30): üst üste iki balkonda iki komşu el kol hareketleriyle bağırışıyor, aralarında bağırılan replik havada yazıyor (çamaşır suyu, sigara dumanı, saksı çamuru, mangal kokusu, halı tozu). E: arabulucu ol (Vicdan +1), gürültü tutanağı (Amir +1, Vicdan −1) ya da dinle.
- Aynı balkona iki sahne düşmüyor; her yeni türden çevrede en çok bir tane.
- **Test:** saati 10-13 arası ya da Cumartesi sabahı / akşam 17-20 yap, balkonlu bir mahalle sokağında (Kadıköy, Cihangir) yürü; balkonun altında E'ye bas.
- **Riskler:** düşük-orta. Oturan kişilerin dizleri masaya biraz girebilir; kavgada üst balkon eşleşmesi cephe kaydına bağlı, bazı binalarda hiç kavga çıkmayabilir.
- **Kapatma:** `world3d/balkon_hayat3d.gd` → `EK_TIPLER = false` (yalnız v240 tipleri kalır), tamamı `ENABLED = false`.

## v243 — 03.12.2026 (test bekliyor)
- **Asansör kapısı geçişi (D-KAT2 d).** İş hanlarında asansörle kat değiştirirken ekranın iki yanından fırçalanmış çelik kapı kanatları kapanıyor, ortada kırmızı kat göstergesi katları sayıyor ("↑ 1… 2… 3"), sonra kapılar yeni katta açılıyor. Kat, kapılar tam kapalıyken kuruluyor (artık ani "zıplama" yok).
- **Merdivenle** çıkınca kısa bir karartma ve ortada "3. kat" yazısı.
- **Test:** bir iş hanına (adında "İş Hanı / İş Merkezi" geçen mekân) gir, asansörde E ile birkaç kat yukarı çık; sonra merdiveni dene.
- **Riskler:** düşük. Geçiş ~1-2,5 sn sürer; bu sırada oyuncu hareket edebilir (yeni katta kapı önünde başlar).
- **Kapatma:** `world3d/asansor_gecis.gd` → `ENABLED = false` (kat anında değişir).

## v242 — 03.12.2026 (test bekliyor)
- **Park ve refüj ağaçları da rüzgârda, mevsimiyle (v238 devamı, tutarlılık).** v238'de yalnız cadde ağaçları sonbahara dönmüştü; parklardaki ve yol ortası refüjlerdeki ağaçlar yaz yeşili kalıyordu. Artık hepsi aynı rüzgârla sallanıyor, aynı mevsim tonunu alıyor (Aralık altın-kahve, kışın seyrek dallar).
- Rüzgâr yönü ve hamleleri bütün şehirde ortak: bir caddeden parka baktığında ağaçlar aynı yöne yatıyor.
- **Test:** Yenikapı/Vatan Caddesi refüjüne ve bir parka bak; taçların cadde ağaçlarıyla aynı renkte olduğunu ve sallandığını gör.
- **Riskler:** orta. Şehir shader'ına (city.gdshader) dokunuldu; derleme hatası olursa şehir görünmez olur (kodu dikkatle kontrol ettim). Refüj ağaçları kutu biçimli olduğu için seyrekleşince "pikselli" görünebilir.
- **Kapatma:** `world3d/agac_ruzgar3d.gd` → `ENABLED = false` (taçlar işaretlenmez, shader eklentisi devre dışı kalır).

## v241 — 03.12.2026 (test bekliyor)
- **Sepetli teyze artık gerçek balkondan sarkıtıyor (D8c).** Bina cephesine sonradan eklenen "sahte" balkon yerine, sokaktaki gerçek açık balkonlardan biri seçiliyor (ikinci kattan beşinciye kadar; çamaşır ipi olmayan, altında düz kaldırım olan). Yüksek kattan inen sepet daha uzun yolculuk ediyor.
- Uygun gerçek balkon bulunamazsa eski usul (cepheye küçük balkon ekleyip) sürüyor; oyun akışı aynı: "Cemaaal! Bir ekmek!", bakkal çırağı, E ile "Ben götürürüm".
- **Test:** 08-12 ya da 16-19 arası balkonlu bir sokakta 2-4 dakika bekle; sepetin binanın kendi balkonundan indiğini, balkonun cepheden taşmadığını gör.
- **Riskler:** düşük. Gerçek balkonda saksının yanında teyze iç içe görünebilir; aynı anda balkon_hayat3d'nin bir kişisi aynı balkona düşerse iki kişi yan yana durur.
- **Kapatma:** `world3d/sepet3d.gd` → `GERCEK_BALKON = false` (eski sahte balkon), tamamı `ENABLED = false`.

## v240 — 03.12.2026 (test bekliyor)
- **Balkonlarda insanlar (D6 balkon tipleri).** Oyuncunun çevresindeki açık balkonlarda saate göre: 09.00-12.30 **halı silkeleyen teyze** (korkuluktan sarkan desenli kilim, kısa hamlelerle silkelenir, aşağı toz bulutu süzülür), sabah/öğle/akşam **çay-sigara molasındaki amca** (korkulukta ince belli bardak, ince duman), gündüz **telefonla konuşan** komşu. Yağmurda kimse çıkmaz; Orta kalitede en çok 4, Yüksek'te 6 kişi.
- **Halının altından geçersen** tozu yersin: "Aaa, kusura bakma yavrum!" — üniforma kirlenir (çamaşırhanede temizlenir; günde bir).
- **Balkonun altında E:** teyzeyi uyar ("Kırk yıldır silkelerim, yönetmelik dün çıktı!" — Amir +1) ya da tutanak tut (Amir +1, Vicdan −1), yukarı seslen; amcaya selam ver ya da izmarit uyarısı yap (ton balığı konservesinden küllüğünü gösterir); telefoncuya kulak misafiri ol.
- Altyapı: binalar çizilirken açık balkonlar kaydediliyor (`BH.yakin_balkon()`); sepetli teyze gibi sistemler gerçek balkona oturabilecek.
- **Test:** sabah 9-12 arası balkonlu apartmanların olduğu bir sokakta (Moda, Cihangir, yarımadada Aksaray çevresi) gez, yukarı bak; halının altına gir.
- **Riskler:** orta. Balkona konan kişi saksı ya da kapalı balkon camıyla iç içe geçebilir; dar balkonlarda (1,6 m altı) kimse çıkmaz. Toz parçacıkları gölge atmaz.
- **Kapatma:** `world3d/balkon_hayat3d.gd` → `ENABLED = false`.

## v239 — 03.12.2026 (test bekliyor)
- **Postacı artık gerçek apartman kapılarına gidiyor (D5b).** Kaldırımda yürürken önünden geçtiği her apartman girişine sapıyor, kapının önünde durup binaya dönüyor, mektubu/tebligatı bırakıyor (4,5 sn), sonra kaldırım hattına geri dönüp yoluna devam ediyor. Eskiden rastgele duvar önlerinde duruyordu; kapısız cephelerde eski davranış sürüyor.
- Kapıda yeni sesler: "*zırrr* Postaaa!", "Dört numara! Tebligat!", "Zil çalışmıyor, kapıyı çalıyorum!", "Kapıcı efendi? Yine yok."
- Altyapı: `apartman_kapi3d.gd`'ye bir kaldırım hattına bakan kapıları sıralı veren `kapilar_hat()` eklendi (kapıcı, kurye, kargo için de kullanılabilir).
- **Test:** hafta içi 09.30-13.00 ya da 14.00-16.30 arası apartmanlı bir sokakta bekle; postacı çıkınca peşine takıl, mavi numaralı kapıların önünde durduğunu gör.
- **Riskler:** düşük. Basamaklı girişte postacı basamağın birkaç cm içinde durabilir; E ile konuşurken kapıdaysa konuşma bitince kaldırıma döner.
- **Kapatma:** postacının kapıya sapması `world3d/apartman_kapi3d.gd` `ENABLED = false` ile (liste boş döner, eski rastgele duraklar geri gelir); postacının tamamı `world3d/postaci3d.gd` `ENABLED = false`.

## v238 — 03.12.2026 (test bekliyor)
- **Cadde ağaçları rüzgârda sallanıyor (D-ÇEŞİT + D-GRAFİK).** Çınar, ıhlamur ve akasya taçları rüzgâr yönünde hafifçe yatıp sallanıyor, yapraklar titriyor; palmiye yaprakları daha çok oynuyor. Komşu ağaçlar aynı anda sallanmaz; rüzgâr hamlelerle güçlenip diniyor, yağmurda sertleşiyor, yönü dakikalar içinde dönüyor.
- **Mevsim:** oyun Aralık'ta başlıyor sayıldı. Aralık'ta çınarlar altın-kahve ve yarı seyrek (yer yer çıplak dallar görünür), Ocak-Şubat neredeyse çıplak, Mart körpe yeşil, yaz gür yeşil, Eylül'de sararma, Ekim-Kasım altın/turuncu. Ay içinde gün gün yumuşak geçiş. Palmiye her mevsim yeşil.
- Seyrelen taçların gölgesi de seyreliyor (güneşte kaldırıma benekli gölge).
- **Test:** Vatan Caddesi gibi ağaçlı bir caddede dur, taçları birkaç saniye izle; yağmur yağınca salınımın arttığını gör. Mevsimi görmek için uyuyarak 30+ gün ilerlet (Ocak'ta daha çıplak).
- **Riskler:** düşük. Taçlar kuvvetli rüzgârda 10-15 cm kayar, gövdenin tepesi ince bir an görünebilir; seyrek taçta delikler 40 cm'lik "piksel" kümeleri gibi görünebilir (beğenilmezse `MEVSIM` tablosunda seyrek değeri düşürülür). Refüj ve park ağaçları henüz eski (durağan).
- **Kapatma:** `world3d/agac_ruzgar3d.gd` → `ENABLED = false`.

## v237 — 03.12.2026 (test bekliyor)
- **Apartman girişleri yaşıyor (D-KAT2 c + D6b kapıcı ekmeği).** Sıradan apartman kapılarının önünde E: **rastgele bir daireye zil çal** (12 gündüz, 4 gece tepkisi: "Biz bir şey sipariş etmedik!", sorgusuz vızıldayarak açılan kapı, "Ayşe sen misin?" diyen teyze...), **kapıcının ziline bas** (Remzi Efendi'den apartman dedikodusu), **camdaki ilanı oku**.
- Kapı camlarında apartman yönetiminin ilanları: "KAPIYI SERT KAPATMAYINIZ!!", "ASANSÖR ARIZALIDIR (3. gün)", "KAYIP KEDİ — TEKİR, ADI BOŞVER"... Her ilanın altına mahallelinin eklediği notlar okununca çıkar.
- Sabah 06.30-10.00 kapı kollarında asılı ekmek poşetleri; 07.00-09.30 en yakın apartmanın önünde ayak dibinde ekmek dolu fileyle kapıcı.
- Gündüz bazı kapıların önünde bırakılmış kargo kutusu (turuncu bantlı); E ile kapıcıya teslim et (günde bir, Vicdan +1).
- Altyapı: binalar çizilirken her apartman girişinin yeri kaydediliyor (`AK.yakin_kapi()`); sonraki işlerde postacı/kurye/kapıcı gerçek kapıya yürüyebilecek.
- **Test:** yarımadada ya da İstanbul'da bir apartman kapısının (mavi numaralı, saçaklı kapı) önünde dur, E'ye bas. Sabah 7-9 arası gezerek kapıcıyı ve ekmek poşetlerini gör.
- **Riskler:** düşük-orta. Basamaklı (yüksek kaideli) binalarda kapı eşyası birkaç cm havada/gömük görünebilir; dükkân kapısına 4 m'den yakın girişlerde etkileşim yok.
- **Kapatma:** `world3d/apartman_kapi3d.gd` → `ENABLED = false`.

## v236 — 03.12.2026 (test bekliyor)
- **Ara sokaklarda da levha (D-ÇEŞİT devamı).** v232'de yalnız ana caddelerde olan mavi emaye sokak levhası artık adsız ara sokaklarda da var: "Kuyulu Sk.", "Hacı Ahmet Sk.", "Tavukhane Sk.", "Su Terazisi Sk."... 50 yöresel ad havuzundan.
- Ad sokağın eksenine bağlı: aynı düz sokak boyunca yürüdükçe hep aynı adı okursun, köşeyi dönünce başka sokak. Tarihi semtlerde levha kahverengi.
- Oyuncunun 90 m çevresinde, ~42 m'lik hücrelerin yaklaşık yarısında bir levha (düz duvar önünde, köşe/kavşak değil).
- **Test:** Balat ya da Kumkapı ara sokaklarında yürü; aynı sokakta iki levhanın aynı adı taşıdığını, kesişen sokakta adın değiştiğini gör.
- **Riskler:** düşük. Paralel iki komşu sokak (aynı sütun) aynı adı alabilir; çok kısa sokakta levha hiç çıkmayabilir.
- **Kapatma:** `world3d/sokak_kimlik3d.gd` → `ARA_LEVHA = false`.

## v235 — 03.12.2026 (test bekliyor)
- **Tarihi duvar çeşmeleri (D8 kaldırım detayı).** Sultanahmet, Süleymaniye, Balat, Beyazıt, Karagümrük, Samatya, Kumkapı, Eminönü (ve eski haritada Üsküdar, Eyüp...) sokaklarında bina duvarına yaslı mermer Osmanlı çeşmeleri: yan pilastrlar, kemerli niş, yeşil zemin üstünde yaldızlı kitabe, kiremit örtülü saçak, pirinç musluktan akan ince su, önünde mermer yalak. Bazıları yıllanmış, kararmış mermer. Yanında levha: "TARİHİ ÇEŞME (17xx) — Suyu içilmez. Herkes içer." Diğer semtlerde seyrek.
- **Su kesintisi günleri:** bazı günler bir semtte 10.00-18.00 planlı kesinti olur; o semtte en yakın çeşmenin önünde elinde bidonla 3-5 kişilik kuyruk (beyaz damacana, mavi bidon) ve duvarda kırmızı yazılı "PLANLI SU KESİNTİSİ" kâğıdı.
- **Çeşmede E:** su iç (enerji +2), kitabeyi oku (mahallelinin birbirini tutmayan "tercümeleri"), kesinti günü **kuyruğu düzenle** (günde bir, Vicdan +1), sohbet.
- Dükkân kapısı önüne ve köşelere çeşme konmaz; gövde ve yalak çarpışır.
- **Test:** yarımadada Süleymaniye ya da Balat ara sokaklarında yürü, duvardaki çeşmeyi bul, E ile kitabeyi oku. Kuyruğu görmek için birkaç farklı gün 10.00-18.00 arası tarihi semtleri gez.
- **Riskler:** düşük-orta. Aynı kaldırım yuvasına düşen sokak eşyasıyla (konteyner, bank) iç içe geçebilir; kuyruktaki kişiler yokuşta bir iki santim havada görünebilir.
- **Kapatma:** `world3d/cesme3d.gd` → `ENABLED = false`.

## v234 — 03.12.2026 (test bekliyor)
- **Araç farlarında parıltı (D-GRAFİK h devamı).** Gece karşıdan gelen araçların iki ön farında merceğe düşen sıcak beyaz "yıldız" (v231 lamba parıltısının aynısı); araç sana ne kadar dönükse o kadar parlak. Uzaklaşan araçların stop lambalarında küçük kırmızı yıldız. Park etmiş araçlar sönük kalır. Yağmurda ışınlar uzar.
- **Bulut geçince güneş parlaması kısılır (v226 devamı).** Günün bulut karakterine göre (açık / parçalı / yağmurlu) güneşin önünden geçen bulut lens parlamasını yumuşakça söndürüp geri açar; yağmurlu günde neredeyse hiç parlama yok.
- Kalite: Orta en çok 32, Yüksek 54 parıltı (lamba + trafik ışığı + far); Düşük kapalı.
- **Test:** gece bir caddede kaldırımda dur, karşıdan gelen trafiğe bak; sonra giden araçların arkasına bak. Gündüz açık bir günde güneşe dönüp birkaç oyun saati bekle (parlama zaman zaman kısılmalı).
- **Riskler:** düşük. Far yüksekliği tür başına sabit (otobüs 0,95 m, diğerleri 0,72 m); bazı modellerde parıltı farın birkaç santim üstünde/altında görünebilir.
- **Kapatma:** `world3d/lamba_parilti3d.gd` → `FAR_ON = false`; bulut kısılması `world3d/lens_parlama3d.gd` → `BULUT_ON = false`.

## v233 — 03.12.2026 (test bekliyor)
- **Kapalı halı saha (D11).** Yeni mekânlar: Samatya, Kumkapı, Karagümrük ve Kadıköy Kapalı Halı Saha (yarımadada ilk üçü). 18 x 26 m çadır salon: girişte kasa, semaver ve ince belli bardaklar, soyunma odası kapısı, fiyat panosu, yedek bankı ve asılı yelekler; tel çitin ardında yeşil şeritli çim, beyaz çizgiler, iki kale (direk + file), projektörler, arka duvarda skor tabelası ve parodi reklam bantları. 10.00-24.00.
- **Canlı maç:** akşam 10 kişi (iki kaleci), hafta içi gündüz 6 kişilik "işten kaçanlar" maçı. Top yuvarlanır, duvardan seker; her takımdan topa en yakın olan koşar, diğerleri dizilişte kayar; pas, şut, aut ve **GOL** (oyuncunun üstünde "GOOOOL!" balonu, skor tabelası güncellenir).
- **"Abi bir kişi eksik!"** Lobide çitin yanında bekleyen gence E → maç berabere bitti, penaltılar: nişan çubuğu sağa sola gider, E ile vurursun; kaleci rastgele köşeye atlar, kenara çok yakın vuruş direk/aut olabilir. 5'er atış, sonuç + enerji −12.
- **Kasada E:** çay (maç sonu çay bizden), sohbet, **denetim**: 23.00 sonrası komşu gürültü şikâyeti (Amir +1, Esnaf −1) ya da acil çıkış önüne konmuş yedek kale. Çitte E: maçı izle (spiker esprileri).
- Sokakta kapı üstünde yeşil "KAPALI HALI SAHA · DUŞ · KAFE" tabelası.
- **Test:** akşam 21.00'de yarımadada Samatya Kapalı Halı Saha'ya gir, maçı izle, gol bekle; lobideki gence E ile penaltı at. Gece 23.30'da kasada denetim yap.
- **Riskler:** düşük-orta. Oyuncular birbirinin içinden geçebilir (çarpışma yok); top kalecinin içinden geçebilir; 6 m tavandaki ışıklar zemini loş bırakırsa `omni_range` artırılmalı.
- **Kapatma:** `world3d/ic_sablon/halisaha_ici3d.gd` → `ENABLED = false`.

## v232 — 03.12.2026 (test bekliyor)
- **Sokak kimliği (D-ÇEŞİT).** Ana caddelerin her biri artık kendine özgü: kimlik kartı `data/sokak_kimlik.json` (genel < semt < cadde). Vatan Bulvarı çınar tüneli, Turgut Özal Millet Cd. ve Atatürk Bulvarı ıhlamur, Kennedy Cd. sahilde palmiye + bank, Meşrutiyet Cd. klasik siyah fener + saksı, Karaköy akasya, Tarlabaşı Bulvarı çıplak ve gürültülü.
- **Mavi sokak levhaları:** her caddede ~70 m'de bir kaldırımda direkli emaye levha ("KENNEDY CD.", üstte semt adı), iki yüzlü. Sultanahmet, Süleymaniye, Beyazıt ve Vefa'da kahverengi "tarihi alan" levhası.
- Ağaçların dibinde ızgaralı ağaç çukuru; belediye saksılarında kış süsü (mor-beyaz süs lahanası + menekşe); klasik fenerlerin camı gece sarı yanar.
- **Cadde adı:** adlı bir caddeye girince sağ altta (semt adının altında) küçük cadde adı ve bir satırlık tarifi belirir ("Fevzipaşa Cd. — gelinlikçiler, vitrin vitrin tül").
- Eşyalar yalnız düz duvar önündeki kaldırıma konur (köşe, kavşak ve dükkân kapısı önü boş kalır); ağaç gövdesi, fener, levha, saksı ve bank çarpışır.
- **Test:** yarımadada Vatan Bulvarı, Kennedy Cd. (Yenikapı sahili), Fevzipaşa Cd. ve Karaköy'de Necatibey Cd. boyunca yürü; levhayı oku, sağ alttaki cadde adını gör; gece fenerlere bak.
- **Riskler:** orta-düşük. Eşya kaldırım hattı tahminiyle (duvardan 1 m) konduğu için dar kaldırımda bir ağaç yaya yoluna taşabilir; kose3d çınarlarıyla yan yana düşen ağaçlar kümelenebilir; levha yazısı uzun adda küçülür.
- **Kapatma:** `world3d/sokak_kimlik3d.gd` → `ENABLED = false` (yalnız HUD: `HUD_ON`, yalnız levha: `LEVHA_ON`).

## v231 — 03.12.2026 (test bekliyor)
- **Gece ışık parıltısı (D-GRAFİK h devamı).** Gece yakındaki sokak lambalarının başında ve trafik ışıklarının yanan lambasında merceğe düşen küçük bir "yıldız" belirir: yumuşak parlak çekirdek, hafif hale ve ince dört ışın. Trafik ışığında renkli (kırmızı / sarı / yeşil, ışık değişince o da değişir).
- **Yağmurda** ışınlar uzar (ıslak cam etkisi); v229'daki asfalt yansımalarıyla birlikte ıslak gece sokağı GTA havasına yaklaşır.
- Binaların arkasında kalan lambaların parıltısı görünmez (derinlik testi); 60 m ötesi çizilmez. Gündüz ve iç mekânda kapalı.
- Kalite: Düşük kapalı, Orta 24, Yüksek 40 parıltı; tek çizim çağrısı.
- **Test:** gece 23.00'te bir caddede yürü, kavşağa yaklaş; yağmurlu bir gecede tekrar bak (ışınlar uzamalı).
- **Riskler:** düşük. Lamba başı modeli farklı yükseklikteyse parıltı birkaç santim kayık görünebilir; çok yakında (2 m) kartın kenarı fark edilebilir.
- **Kapatma:** `world3d/lamba_parilti3d.gd` → `ENABLED = false`.

## v230 — 03.12.2026 (test bekliyor)
- **İnternet kafe + PS salonu (D17).** Aksaray ve Bahariye'deki mevcut internet kafelere artık girilebiliyor; yeni: Çapa İnternet Kafe, Samatya PS Salonu. Loş salon, tavanda mor LED, solda altı bilgisayar (mavi/yeşil ekran ışığı, RGB kasa), sağda iki PS köşesi (dev ekranda yeşil saha + kırmızı kanepe), önde kasa, kola dolabı ve "OKUL SAATİNDE 18 YAŞ ALTI ALINMAZ" levhası. 09.00-24.00.
- **Kasada E:** bilgisayar 1 saat (e-Devlet macerası), **PS maçı** (rakip mahalleli genç; kazanma / elektrik kesintisiyle beraberlik / 4-0 yenilgi), tost + kola, zabıta **denetimi** (hafta içi okul saatinde eşofmanlı çocuk yakalanırsa Amir +1), sohbet. PS köşesinde E: maça bak ("PENALTI DEĞİL O!"). Okul saatinde salon tenha, akşam dolu.
- **Mahalle kütüphanesi (D17):** Süleymaniye, Beyazıt (öğrenci), Kadıköy. Sol ve arka duvar boyu renkli kitap sırtlı raflar, ortada iki uzun masa ve yeşil abajurlar, ders çalışan öğrenciler, gazete okuyan amca, uyuklayan biri, gazete standı, ödünç masası ve "SESSİZ OLUNUZ". 08.30-21.00.
- **Kütüphanede E:** ücretsiz üye ol → günde bir kitap ödünç al (parodi kitaplar: "Kaldırımın Felsefesi — Bir Zabıtanın Anıları"), okuma masasında otur (30 dk, enerji +6), fısıltıyla sohbet; yüksek sesle sohbet = salon boyu "ŞŞŞŞT!".
- Sokakta: internet kafede mor neon çerçeveli "İNTERNET · PS", kütüphanede taş renkli "HALK KÜTÜPHANESİ" levhası.
- **Test:** hafta içi 11.00'de Çapa İnternet Kafe'ye (yarımada, Çapa-Şehremini) git, kasada denetim yap; akşam 20.00'de tekrar gir (dolu). Beyazıt Öğrenci Kütüphanesi'nde üye ol, kitap al, masada otur.
- **Riskler:** düşük. Oturan modellerin kalçası masa/ekran hizasında biraz kayık görünebilir; oda 10×8 / 12×9 m.
- **Kapatma:** `world3d/ic_sablon/netkafe_ici3d.gd` → `ENABLED = false` ya da `ic_temel3d.gd` TURLER'den `"netkafe"` / `"kutuphane"` satırları.

## v229 — 03.12.2026 (test bekliyor)
- **Islak asfaltta trafik ışığı yansıması (D-GRAFİK a devamı).** Yağmurlu gecede kavşaklardaki trafik ışıklarının yanan lambası asfaltta kameraya doğru uzanan, titreyen renkli bir şerit bırakır: kırmızıda kırmızı, yeşilde yeşil, sarıda sarı — ışık değişince yansıma da anında değişir (her direğin iki kafası ayrı).
- **Vitrin yansıması:** yakındaki dükkân vitrinlerinin (cephe tabelası olan dükkânlar) önünde geniş, sıcak beyaz bir ışık lekesi asfalta/kaldırıma uzanır.
- Öncelik sırası: araç farı/stop > trafik ışığı > vitrin > sokak lambası; toplam şerit sayısı değişmedi (Orta 40, Yüksek 72), FPS yükü aynı.
- **Test:** gece 22.00'de yağmur yağarken (ya da hemen sonra) bir kavşağa yürü, kamerayı alçalt; kırmızı-yeşil değişimini asfaltta izle. Dükkânlı bir caddede vitrin önlerine bak.
- **Riskler:** düşük. Vitrin yansıması bazı tabelalarda binanın iç tarafına düşebilir (tabela yönü ters kaydedilmişse); kuru zeminde ve gündüz hiçbir şey görünmez.
- **Kapatma:** yalnız bu ek: `world3d/islak_yansima3d.gd` → `ISIK = false`; bütün ıslak yansıma: `ENABLED = false`.

## v228 — 03.12.2026 (test bekliyor)
- **Oto tamirci / sanayi dükkânı (D11+).** Üç yeni atölye: Dolapdere Oto Tamir, Kumkapı Oto Elektrik, Karagümrük Oto Tamir (son ikisi yarımadada da); eski haritadaki "Oto Sanayi Tamircisi"ne de artık girilebiliyor. Pazar kapalı, 08.30-19.00.
- **İçeride:** ortada iki sarı direkli **lift** üstünde 1,3 m kaldırılmış kırmızı araç (altından geçebilirsin; plakası 34 ZB 1453), solda üst üste lastik yığınları, sağda mengeneli tezgâh + takım panosu + radyo, arkada mavi/kırmızı **atık yağ** varilleri ve kompresör, sol arkada tüplü çay ocağı ve tabureler, duvarda üç yıl önceki ayda kalmış "TURKCEL" takvimi, betonda yağ lekeleri, "VERESİYE YOK" levhası.
- **Usta (E):** zabıta aracına baktır (300 ₺, günde bir; teşhis esprileri), çaya otur (ikram, kapkara sanayi çayı), zabıta **denetimi**: kaldırım işgali + atık yağ (işgal çıkarsa Amir +1, Esnaf −1), sohbet. Liftin altında E: aracın altına bak.
- İçeride usta, tezgâhta çırak, önde "abi akşama yetişir mi?" diye bekleyen müşteri, öğlen komşu usta çaya gelir.
- **Sokakta:** kapının üstünde sarı zemin siyah yazılı "OTO TAMİR · ELEKTRİK" tahtası ve kaldırıma taşan **lastik yığını** (içinden geçilmez — denetimin konusu gözle görülür).
- **Test:** hafta içi 11.00'de yarımadada Kumkapı Oto Elektrik'e git; dışarıdaki lastik yığınına çarp, içeri gir, liftin altına ve ustaya E.
- **Riskler:** düşük. Kaldırımdaki lastik yığını dar sokakta yolu daraltabilir (tek kapsül, 0,8 m); iç oda 10×9 m.
- **Kapatma:** `world3d/ic_sablon/oto_tamir_ici3d.gd` → `ENABLED = false` ya da `ic_temel3d.gd` TURLER'den `"oto_tamir"` satırını sil.

## v227 — 03.12.2026 (test bekliyor)
- **Benzinlik market (D16).** Haritadaki üç benzin istasyonunun (Şel Sahil Yolu, Opat Tarlabaşı, BeP Kadıköy) marketine artık girilebiliyor; iki yeni istasyon eklendi: Opat (Aksaray, yarımadada da) ve Şel (Barbaros). **7/24 açık.**
- **İçeride:** solda dört kapılı ışıklı içecek dolabı (sıra sıra renkli kutular, "SOĞUK İÇECEK"), ortada iki sıra cips-bisküvi reyonu, arkada motor yağı / antifriz rafı ve yerde cam suyu bidonları, köşede "WC — ANAHTAR KASADA" kapısı, kasada turuncu ışıklı tost makinesi, "ÇAY 7/24" semaveri, araç kokusu standı, arkada şarj kablosu panosu; sağ duvarda LED **akaryakıt fiyat panosu** (benzin / motorin / LPG, her gün biraz kıpırdar).
- **Saate göre insanlar:** gündüz dolap önünde anne-çocuk, akşamdan sonra içeride çay içen pompacı, gece kasada taksici, gece yarısı cips seçen öğrenci.
- **Kasada E:** "Kızgın Boğa" enerji içeceği (enerji +12; günün üçüncü kutusunda enerji yok, sadece çarpıntı), kaşarlı tost + ayran (+18), çay, **tuvalet anahtarı** (yarım metrelik tahta küreğe zincirli), zabıta **denetimi** (son kullanma tarihi geçmiş sandviç çıkarsa Amir +1), sohbet. Dolaba ve fiyat panosuna da E.
- Sokakta kapının yanında cepheye yaslı **fiyat totemi**: üstte kırmızı ışıklı marka adı (ŞEL / OPAT / BEP), altında günün fiyatları.
- **Test:** gece 01.00'de yarımadada Şel Benzin İstasyonu'na (Kumkapı-Yenikapı sahil yolu) git, içeri gir; kasada enerji içeceğini üç kez al. Gündüz tekrar gir (insanlar değişir).
- **Riskler:** düşük-orta. Eski istasyonlar yol kenarında olduğundan dış totem yalnız kapının arkası bina olan yerlerde çıkar; iç mekân her durumda çalışır. İstasyon E'si artık market kapısıdır (önceden etkileşimi yoktu).
- **Kapatma:** `world3d/ic_sablon/benzinlik_ici3d.gd` → `ENABLED = false` ya da `ic_temel3d.gd` TURLER'den `"benzinlik"` satırını sil.

## v226 — 03.12.2026 (test bekliyor)
- **Güneş lens parlaması (D-GRAFİK h).** Güneş ekrandayken etrafında sıcak bir hale, yatay ince bir ışık çizgisi ve güneşten ekran ortasına uzanan hatta beş renkli "mercek yansıması" (halka ve diskler) belirir — GTA'daki kameraya vuran güneş hissi.
- **Örtülme:** bina, ağaç, köprü, uzak şehir silueti ya da iç mekân duvarı güneşi kapatınca parlama söner; güneş bir kornişin arkasından çıkarken yumuşakça doğar (derinlik dokusundan okunur, fizik gerekmez).
- Gün batımında güneşin rengini alır (turuncu), gece / alacakaranlık sonu / yağmurda (güneş zayıfken) görünmez; ekran kenarına yaklaşınca söner.
- Kalite: Düşük kapalı, Orta yumuşak, Yüksek tam (Esc → G).
- **Test:** sabah 08.00-09.00 ya da akşamüstü 17.00 civarı açık havada kamerayı güneşe çevir (fareyle), sonra bir binanın arkasına geç; parlama binanın kenarında kaybolup tekrar belirmeli.
- **Riskler:** düşük-orta. Ekran kartı derinlik dokusunu farklı tutarsa (ters Z dışında) parlama hiç görünmeyebilir ya da hep görünür; ekranın baş aşağı bir yere çıkması (y ekseni) olası tek görsel hata — o zaman kapat ve haber ver.
- **Kapatma:** `world3d/lens_parlama3d.gd` → `ENABLED = false` (ya da `world3d.gd`'deki `lens` üç satırını sil).

## v225 — 03.12.2026 (test bekliyor)
- **Hamam (D9).** Haritaya beş mahalle hamamı eklendi: Vefa Çifte Hamamı, Kubbeli Hamam (Sultanahmet), Balat Mahalle Hamamı, Yeldeğirmeni Eski Hamam, Kasımpaşa Kurna Hamamı (yarımadada ilk üçü). Kapıda E ile içeri girilir.
- **Camekân (soyunmalık):** ortada pirinç lüleli mermer şadırvan, solda minderli seki ve ipte kırmızı/mavi/mor çizgili peştemaller (sekide çay içen, gazete okuyan, uyuklayan amcalar ve turistler), sağda numaralı ahşap soyunma kabinleri, kapı yanında nalın rafı, kasada semaver ve **iki fiyat panosu** (Türkçe ₺, İngilizce "PRICE LIST" €).
- **Sıcaklık:** kemerli kapıdan geçince sekizgen mermer **göbek taşı**, duvar diplerinde pirinç musluklu kurnalar ve taslar, tavanda yıldız yıldız **fil gözü** ışıkları, yavaşça yükselen **buhar**; başında tellak.
- **Etkileşim:** kasada hamam (350 ₺, enerji +10) / **kese-köpük** (650 ₺, 1 saat, enerji +35) / çay / sohbet / zabıta **denetimi** (iki fiyat listesi yakalanırsa Amir +1). Bilet aldıysan göbek taşına uzan (günde bir, enerji +15); kurnada tasla su dök.
- **Saatler:** 07-15 erkekler; 15-22 **kadınlar saati** — kapıda natır abla nazikçe geri çevirir (mahremiyet: içeride yalnız erkekler saati oynanır). Sokakta kapı üstünde küçük kubbe + alemli "HAMAM" levhası ve saat tabelası.
- **Test:** sabah 10.00'da yarımadada Vefa Çifte Hamamı'na (Süleymaniye-Vefa, harita M) git, içeri gir; kasada E → kese-köpük, sonra sıcaklıkta göbek taşına ve kurnaya E. 16.00'da kapıya tekrar git (kadınlar saati).
- **Riskler:** orta-düşük. Buhar kartları (36 yarı saydam parçacık) zayıf ekran kartında hafif yük; içerideki oda 12×13 m, dar parselde komşu binaya taşmış görünebilir (iç mekânlar ayrı sahne). Dış levha tente kenarına değebilir.
- **Kapatma:** `world3d/ic_sablon/hamam_ici3d.gd` → `ENABLED = false` ya da `ic_temel3d.gd` TURLER'den `"hamam"` satırını sil.

## v224 — 03.12.2026 (test bekliyor)
- **Kuyumcu (D11).** Haritaya dört kuyumcu eklendi: Nuruosmaniye (Kapalıçarşı yanı), Mahmutpaşa, Aksaray, Samatya. Kapıda E ile içeri girilir: önde krom çerçeveli camekânlı tezgâh (kadife zemin üstünde ışıl ışıl bilezik, künye, yüzük sıraları, arada gümüş), sol duvarda üç raflı boy vitrini, arkada kadife tepsi panosu + ayna + "HAYIRLI OLSUN", köşede çevirmeli çelik kasa, tezgâhta yeşil ekranlı hassas terazi.
- **Canlı altın fiyat panosu:** gram, çeyrek, yarım, tam, cumhuriyet, 22 ayar bilezik; birkaç saniyede bir kıpırdar (yeşil ↑ / kırmızı ↓).
- **Ustayla:** kutulu **çeyrek altın al** (cebe girer), gümüş yüzük, bileziklere bak, ayar damgası + fiyat etiketi **denetimi** (günde bir; etiketsiz camekân çıkarsa Amir +1), sohbet. Panoda E: fiyatlar.
- **Düğün salonuyla bağ:** cebinde kuyumcudan aldığın çeyrek varsa düğünün takı masasında "Cebindeki çeyreği tak" seçeneği çıkar (para düşmez, anons "kutusuyla bir çeyrek!").
- İçeride usta, arkada parlatma yapan çırak, öğleden sonra nişan yüzüğüne bakan genç çift, bileziğini tarttıran teyze; Cumartesi sıra. Sokakta siyah zemin altın harfli ışıklı dikey "KUYUMCU" levhası. Pazar kapalı (kepenkte "ALTIN ALINIR" yazısı).
- **Test:** hafta içi 14.00'te yarımadada Nuruosmaniye Kuyumcusu'na (Beyazıt) git (harita M), içeri gir, panoya ve tezgâha E. Çeyrek al, sonra bir düğün salonuna gidip takı masasında dene.
- **Riskler:** orta-düşük. Dar parselde oda komşu binaya taşmış görünebilir (diğer iç mekânlar gibi ayrı sahne); dış levha bazı cephelerde tente kenarına değebilir.
- **Kapatma:** `world3d/ic_sablon/kuyumcu_ici3d.gd` → `ENABLED = false` ya da `ic_temel3d.gd` TURLER'den `"kuyumcu"` satırını sil. Düğün bağlantısı yalnız `cep_ceyrek` bayrağı varsa görünür.

## v223 — 03.12.2026 (test bekliyor)
- **Cepheye asılı dev brandalar (D-REKLAM2 e).** Dört ve daha çok katlı, balkonsuz düz cepheli apartman ve taş binaların bir kısmında 2. kattan 3-4. kata kadar cepheyi kaplayan vinil branda: üstte/altta metal boru çerçeve ve duvara bağlantı kolları.
- İçerik: parodi marka reklamları (Turkcel, Trendoş, Doyurgan...) ya da "MÜTEAHHİTTEN SATILIK DAİRELER — metroya 5 dk (koşarak)", "BU BİNADA GÜÇLENDİRME YAPILMAKTADIR", "DEVREN KİRALIK KATLAR", "BÜYÜK KAPANIŞ İNDİRİMİ (her yıl olduğu gibi)", "KENTSEL DÖNÜŞÜM PROJESİ (2 yıl → 5 yıl)". Büyük başlık uzaktan (140 m) okunur, gece de görünür.
- **Rüzgârda:** brandanın ortası hafifçe şişip iner (çamaşır ve tente ile aynı rüzgâr; yağmurda sert), kenarları çerçevede sabit.
- Yoğunluk semtin tabela çarpanıyla (Aksaray/Eminönü daha çok); v221 ofis tabelalı cephelerde branda yok, klima ve çiçeklikler brandanın arkasında kalır.
- **Test:** Aksaray, Eminönü ve Beyazıt'ta caddelerde yüksek apartmanlara bak; rüzgârlı/yağmurlu havada brandanın ortasına dikkat et.
- **Riskler:** düşük. Sokak üstü kablo/çamaşır ipi brandadan çıkabilir; çok dar parselde başlık küçük kalabilir. Yalnız görsel.
- **Kapatma:** `world3d/cephe_branda3d.gd` → `ENABLED = false` (yalnız salınım: `SALINIM = false`, yoğunluk `P`).

## v222 — 03.12.2026 (test bekliyor)
- **Islak asfaltta ışık çizgileri (D-GRAFİK a devamı).** Yağmurlu gecelerde (ve yağmur dindikten sonra zemin kuruyana kadar) sokak lambalarının, sana doğru gelen arabaların farlarının ve önünden uzaklaşan arabaların stop lambalarının asfaltta **kameraya doğru uzanan, hafifçe dalgalanan ışık şeritleri** — GTA'nın yağmurlu gece görüntüsü.
- Şerit ışığın yere yansıdığı noktadan başlar (yüksek lamba uzakta, alçak far yakında), ıslaklık arttıkça uzar ve parlar; kameranın dibine kadar gelmez, binaların arkasında kalanı görünmez. Araç yan döndükçe far yansıması söner, stop yansıması belirir.
- Kuru zeminde, gündüz ve iç mekânda tamamen kapalı. Düşük kalitede yok; Orta 40, Yüksek 72 şerit (tek çizim çağrısı).
- **Test:** gece 22.00'de yağmur yağarken (ya da yağmurdan hemen sonra) bir caddede dur; karşıdan gelen arabalara ve lamba dizisine bak, sonra arabaların arkasından bak (kırmızı şeritler). Aracı sür ve kamerayı çevir.
- **Riskler:** düşük. Dik yokuşta şerit zemine birkaç cm gömülüp kesik görünebilir; kaldırım basamağında şerit kenarı keskin bitebilir; çok yakın lambada şerit kısa kalır.
- **Kapatma:** `world3d/islak_yansima3d.gd` → `ENABLED = false`.

## v221 — 03.12.2026 (test bekliyor)
- **Apartmanların üst katlarında ofisler (D-KAT2 a/b).** Mekân kaydı olmayan sıradan apartman ve taş binaların bir kısmında 1-3. katlar artık ofis: pencere üstünde ışıklı kutu tabela ("DT. ZEYNEP KAYA DİŞ KLİNİĞİ • 2. KAT", "BAŞARI ETÜT MERKEZİ • 1. KAT", "SMMM ... MALİ MÜŞAVİRLİK"). Cephede balkon/cumba varsa tabela yandaki düz duvara, yer yoksa balkon korkuluğunun önüne asılı.
- **Cam folyosu:** ofis katının orta pencerelerinde türün renginde alt bant ve kısa yazı (LGS-YKS, İMPLANT, KASKO, VİZE, VESİKALIK, TOPTAN...).
- **Dikey tabela:** diş kliniği, etüt merkezi, dil okulu ve kuaförde cephenin sağ ucunda cepheye dik "D/İ/Ş", "E/T/Ü/T" tabelası.
- **Kat panosu:** ofisli apartmanın girişinde, zil panelinin sağında küçük pirinç çerçeveli pano ("2  AVUKAT / 1  DİŞ KLİNİĞİ").
- **Semt kimliği:** Aksaray-Laleli'de toptan tekstil + tercüme + seyahat acentesi, Eminönü/Sirkeci'de toptancı ve acente, Beyazıt'ta etüt merkezi + yayınevi + matbaa, Çapa'da diş + fizik tedavi + diyetisyen, Karaköy'de mimarlık + fotoğraf stüdyosu. Yoğunluk semtin tabela çarpanıyla (Aksaray yoğun, Süleymaniye sakin).
- **Test:** yarımadada Aksaray, Beyazıt ve Çapa'da bir caddede 1-3. kat hizasına bak (gündüz ve gece; tabela yazıları gece de okunur). Bir apartman girişinde kat panosunu bul.
- **Riskler:** düşük-orta. Klima/çiçeklik ile tabela kutusu yer yer iç içe görünebilir; köşe pahlı binada tabela kısa kalabilir; çok uzun isimlerde yazı küçülür. Yalnız görsel (çarpışma yok).
- **Kapatma:** `world3d/kat_tabela3d.gd` → `ENABLED = false` (yoğunluk: `BASE_P`).

## v220 — 03.12.2026 (test bekliyor)
- **Vergi Dairesi ve POSTAŞ şubesi içi (D13).** "Vergi Dairesi (Cağaloğlu)" ve "PTT Sirkeci" kapısında E ile içeri girilir: 12 x 9 m gişe salonu, arkada camlı 3 gişe (numara levhalı), tavandan kırmızı LED sıra ekranı, sağ önde sıra numaratörü, ortada iki sıra metal bekleme koltuğu (saate göre 3-9 kişi oturur, öğle arası ve Pazartesi sabahı dolu), su sebili.
- **Sıra sistemi:** numaratörden numara al, ekran 7-13 sn'de bir ilerler; numaran gelince "Ding! A047 → 2" — 45 sn içinde o gişeye gitmezsen numaran yanar. Öğle arası bir gişe kapalı.
- **Vergi Dairesi:** dosya dolapları, "Fiş istemek hakkınız" afişi, "e-Vergi ile sıra beklemeyin (şifre için sıra alınız)". Bazı günler **SİSTEM ARIZASI**: monitörler mavi, memurlar çay içer, ekran yanıp söner, salon söylenir; gişede "sistemi bekle (30 dk)". İşlemler: MTV taksiti, esnaf vergi levhası sorgusu (denetim defterine; Amir +1, günde bir), gecikme zammına itiraz.
- **POSTAŞ (PTT'nin parodisi):** sarı bant, posta kutusu (PK) dolapları, arkada koli rafları, gişede kargo terazisi; memurlardan biri postacı üniformalı. İşlemler: fatura, annene kargo, iadeli taahhütlü tebligat (v214 postacısının "fazla mesai cetveli" tebligatı burada kapanır), koleksiyon pulu. Sokakta kapının yanında **sarı posta kutusu** (çarpışmalı); Vergi Dairesi cephesinde pirinç levha.
- Her iki salonda zabıta **sırasız resmî yazı** teslim edebilir (günde bir, Amir +1) — koltuklardan "Torpil!" sesi gelir. Kapalı saatte kapıda E: duyuru.
- **Test:** hafta içi 10.00'da Cağaloğlu'ndaki Vergi Dairesi'ne ve Sirkeci'deki PTT'ye gir; numara al, ekranı izle, çağrılınca gişeye git ve E. Birkaç farklı gün dene (sistem arızası günü).
- **Riskler:** orta-düşük. Oda 12 m genişliğinde; dar parsellerde komşu binanın içine taşmış gibi görünebilir (diğer iç mekânlar gibi ayrı sahne). Koltuktaki modeller koltuk hizasında birkaç cm kayık oturabilir. Posta kutusu kaldırım eşyalarıyla çakışabilir.
- **Kapatma:** `world3d/ic_sablon/ic_temel3d.gd` → TURLER'den `"vergi"` ve `"ptt"` satırlarını sil.

## v219 — 03.12.2026 (test bekliyor)
- **Şehrin nefesi: yaya ve trafik saat tablosuna bağlandı (D10b).** v200'deki şehir ritmi tablosu artık yalnız toplu taşıma içlerini değil sokağı da yönetiyor. Sokaktaki yaya sayısı saate göre değişir: sabah 07-09 işe gidiş kalabalığı, 12.00 öğle arası zirvesi, 17-19 akşam dönüşü dolu; öğleden önce biraz seyrek, gece 23'ten sonra azalır, 03-05 arası sokaklar neredeyse boş (eskiden 00-06 arası sabit %40'tı, gündüz hep aynıydı).
- **Gündüz de park eden araçlar:** trafiğin sakin olduğu saatlerde (öğleden önce, öğleden sonra 14-15) caddedeki arabaların bir kısmı kaldırım kenarına yanaşıp park eder, zirve saatlerde (08-09, 17-19) hepsi yola çıkar; Pazar sabahı yollar boş, kenarlar dolu. Gece park düzeni eskisi gibi.
- **Test:** saati 08.30, 11.00, 12.15, 15.00, 18.00, 23.30 ve 04.00'e alıp (uyku/bekleme ile) aynı caddede yaya ve araç sayısını karşılaştır. 11.00'de kaldırım kenarında farları sönük park araçları olmalı.
- **Riskler:** düşük. Saat değişirken uzaktaki bazı yayalar bir anda kaybolup belirebilir (yakınındakiler de nadiren). Gündüz park eden araçlar oyuncuya 60 m'den yakında park etmez, 40 m'den yakında çıkmaz (gece kuralı).
- **Kapatma:** yaya `world3d/world3d.gd` → `RITIM_YAYA = false`; gündüz parkı `world/gece_trafik.gd` → `RITIM_GUNDUZ = false`.

## v218 — 03.12.2026 (test bekliyor)
- **Cephe kabartması (D-GRAFİK c).** Bina cepheleri artık ışığı düz bir duvar gibi değil, kabartmalı bir yüzey gibi kırıyor: pencere pervazları kabarık silme (iç kenarı cama, dış kenarı duvara bakar; güneş yandan vurunca bir kenarı parlar, öbürü gölgede), camın girintisinin yan ve üst yüzleri, her kat arasındaki **kat silmesi** (üstü ışık, altı gölge), taş apartmanlarda pencere alınlığı ve zemin kattaki rustik taş derzleri, tuğla binalarda her tuğlanın kenarı, ahşap evlerde tahta bindirmeleri, inik **kepenklerin oluğu**.
- Geometri eklenmedi; yalnız ışık normali eğiliyor (tek shader, ek çizim yok). 40-90 m arasında yumuşakça söner, uzakta titreşim olmaz. Düşük kalitede kapalı.
- **Rüzgârda tente ve tekstil:** dükkân tentelerinin dış kenarı hafifçe inip kalkıyor, saçak bezi sallanıyor; çarşı dükkânlarında tente kenarından sarkan kumaşlar rüzgârda dalgalanıyor (v195 çamaşır salınımıyla aynı rüzgâr: yağmurda daha sert).
- **Test:** sabah 08.00 ya da akşam 17.00'de (güneş alçak, yandan vururken) yarımadada bir apartman cephesine 10-20 m'den bak: pervaz ve silmelerde ışık-gölge çizgileri. Tuğla ve ahşap evlere yakından bak. Gece kepenk inik dükkânın önünde oluk çizgileri. Çarşı sokağında tentelere bak.
- **Riskler:** orta-düşük. Çok yakından (2-3 m) pervaz kenarında ince parlak/koyu şerit "çizilmiş" gibi görünebilir; arka yüzden bakılan duvarlarda eğim ters görünebilir. Tente saçağı ile tente kenarı arasında rüzgârda 2-3 cm aralık açılabilir.
- **Kapatma:** kabartma `world3d/kabartma3d.gd` → `ENABLED = false` (ya da `GUC` ile şiddet); tente `world3d/facade_life3d.gd` → `TENTE_SALINIM = false`; çarşı tekstili `world3d/carsi3d.gd` → `TEKSTIL_SALINIM = false`.

## v217 — 03.12.2026 (test bekliyor)
- **Şantiye olayları (D-İNŞAAT b).** v210 şantiyeleri artık yaşıyor:
- **Sabah yedide gürültü:** hafta içi ve Cumartesi 07.00-08.00 arası yakındaki bir şantiyede usta erkenden iskelede matkapla başlar ("VIIIZZZ!", "TAK TAK TAK!"), yan binanın ikinci kat balkonunda komşu teyze bağırır ("Saat yedi! Çocuk uyuyor!", yanına gidersen "Aa, zabıta buradaymış!"). Şantiye önünde **E**: gürültü tutanağı (Amir +1), ustayı sekize kadar çaya gönder (Vicdan +1) ya da teyzeyi dinle. Sekizde kendiliğinden biter: "Artık yasal gürültü!".
- **Beton mikseri:** mesaide 10.00-15.00 arası günde bir kez turuncu tamburlu "ÖZ-BETON" mikseri şantiyenin önüne yanaşıp şeridi (dar sokakta tüm sokağı) kapatır; tambur döner, "Bip bip bip", arkadan taksi kornası. 3 dk kalır, çarpışması var. **E**: izin sor, tutanak (Amir +1), trafiği tek şeritten yönlendir (Vicdan +1).
- **Düşen sıva:** mesaide iskelenin dibinden geçerken (şantiye başına günde %25) "Dikkaaat!" diye yukarıdan sıva parçası düşer, toz bulutu kalkar. İsabet ederse Enerji −5 ve 60 sn içinde E ile iş güvenliği tutanağı (Amir +1); kaçarsa usta "Pardon abi, kazara!".
- **Kumda kedi:** mesai dışında yakındaki şantiyelerin kum yığınının tepesinde kıvrılıp uyuyan kedi.
- **Test:** saat 07.10'da (hafta içi) yarımadada şantiye (yeşil fileli iskele) ara, 45 m'ye yaklaş; teyze ve matkap sesi gelsin, E menüsünü dene. 10.30'da başka bir şantiyeden 25 m+ uzakta dolaş, sonra dön: mikser. Mesaide iskele dibinde birkaç kez yürü. Akşam kum yığınına bak.
- **Riskler:** orta-düşük. Komşu balkonu cepheye 5 cm gömük/ayrık durabilir, yan bina yoksa teyze kaldırımda durur. Mikser trafik araçlarıyla etkileşmez (araçlar içinden geçebilir; yalnız oyuncu çarpışır). Kedi kum yığınına havada/gömük oturabilir (yığın yüksekliği 0.75 m varsayıldı).
- **Kapatma:** `world3d/santiye_olay3d.gd` → `ENABLED = false`.

## v216 — 03.12.2026 (test bekliyor)
- **Mahalle ve şehirli yürüyüşçüler (D6).** Dışarıdayken 35-75 sn'de bir yakındaki bir kaldırımda saate ve güne göre yeni bir tip belirir (aynı anda en çok 2): **koşucu** (sabah/akşam, şort-tayt, nefes nefese "Sağdan abi, sağdan!"), **bebek arabası iten anne ya da baba** (ara ara durup arabayı sallar, "Bu kaldırıma araba sığmıyor ki!"), **köpek gezdiren genç** (tasmalı köpek; koklar, kuyruk sallar, bazen ağaç dibinde "işini görür"), **kol kola yaşlı çift** (ağır adım, "Şemsiye al demedim mi Hayri?"), **beyaz yakalı** (hafta içi işe gidiş/öğle/dönüş; laptop çantası, "Kahve Âlemi" bardağı, telefonla toplantı yürürken), **fotoğrafçı** (durup sehpa kurar, sokağı çeker; önüne girersen "Kadrajdasın!", akşam flaş patlar).
- Yanlarında **E**: bebeği sev, kaldırımı kapatan aracı kaldırt (Vicdan +1), köpeği sev, **"Kardeşim, kakasını topla"** (Vicdan +1), yaşlı çifti karşıya geçir (Vicdan +1), fotoğrafını çektir (Esnaf +1, günde bir), beyaz yakalıya yol sor...
- 8 yeni karakter modeli (koşucu ×2, bebek arabalı anne/baba, köpekli genç, beyaz yaka ×2, fotoğrafçı); fabrikaya şort/tayt, kahve bardağı, laptop çantası, bel çantası aksesuarları; karakter animasyonuna **koşu** ve **yürürken telefonla konuşma** kipleri eklendi.
- **Test:** sabah 07.30'da (hafta içi) ve akşam 18.30'da apartmanlı sokaklarda 2-3 dakika dolaş; koşucu, köpekli genç ve beyaz yakalıyı bul. Öğleden önce 10.30'da bebek arabası ve yaşlı çift, öğleden sonra fotoğrafçı. Köpek durduğunda kaka bırakırsa sahibine E ile topla de.
- **Riskler:** düşük-orta. Bebek arabası ve köpek kaldırım eşyalarının içinden geçebilir; köpek modelin sağ önünde sabit mesafede yürür (köşe dönüşlerinde zıplar). "tel" kipinde el kulağa tam oturmayabilir (açı ayarı `karakter3d.gd` "tel"). Yaşlı çiftin ikinci modeli kaldırım kenarına 0.5 m taşar.
- **Kapatma:** `world3d/mahalle_tipleri3d.gd` → `ENABLED = false`.

## v215 — 03.12.2026 (test bekliyor)
- **Karakterlere ayak altı gölgesi (D-GRAFİK "kalabalıkta gölgeler").** İskeletli karakter modelleri performans için gölge düşürmediğinden yerde "yüzüyor" gibi duruyordu. Artık kameranın 45 m çevresindeki her görünür karakterin (yayalar, esnaf, sokak tipleri, işçiler, eskici, postacı, kahvehane/banka/düğün salonu içindekiler, Ahmet...) ayak altına yumuşak kenarlı koyu bir **temas gölgesi** çizilir.
- Gündüz gölge güneşin tersine kayar; öğlen kısa ve koyu, sabah-akşam uzun ve silik. Gece ve iç mekânda ortada, yuvarlak ve yumuşak. Uzaklaştıkça sönerek kaybolur (pırpır yok).
- Tek MultiMesh, tek çizim çağrısı (en çok 160 gölge); karakter3d.hazirla() her hazır modeli kaydeder, silinen modeller 2 sn'de bir listeden temizlenir.
- **Test:** Eminönü'nde kalabalıkta yürü; insanların ayak altında gölge olmalı. Saat 08.00 ve 17.00'de gölgenin uzayıp yön değiştirdiğini, gece ve kahvehane içinde yuvarlak kaldığını kontrol et.
- **Riskler:** düşük. Araç içindeki yolcuların (taksi/dolmuş içi) koltuğunda hafif koyu leke görünebilir; oturan modellerde gölge oturak hizasında kalır. Merdiven/yokuşta gölge model kökünün 3 cm üstünde düz durur (eğimde kenarı gömülebilir).
- **Kapatma:** `world3d/ayak_golge3d.gd` → `ENABLED = false`.

## v214 — 03.12.2026 (test bekliyor)
- **Postacı mahallede (D5c, kamu tipi).** Hafta içi 09.30-13.00 ve 14.00-16.30 arası ara ara yakındaki bir cephe boyunca kaldırımdan postacı yürür: lacivert gömlek, sarı yelek, lacivert kasket, omuz çantası, sarı ipli yaka kartı, elinde mektup destesi (parodi kurum "POSTAŞ").
- 5-9 m'de bir durup binaya döner, kapıya mektup/tebligat bırakır; arada seslenir: "Postaaa!", "Ayşe Yılmaz? İmza lazım!", "Kargo değil abla, tebligat!", "Üçüncü kat, zil çalışmıyor yine!". Köşede yeni cepheye geçer, uzaklaşınca kaybolur.
- Yanında **E**: "Bana mektup var mı?" (Zabıta Müdürlüğü'nden fazla mesai cetveli, belediyeden "Zabıtadan memnun musunuz?" anketi, adressiz kartpostal...), **tebligatta yardım** (kapıyı açmayan daireye haber ver: Vicdan +1, günde bir), sohbet. Yeni model: `postaci`.
- **Test:** hafta içi saat 10.00'da apartmanlı sokaklarda 2-4 dakika dolaş; sarı baloncukla seslenen postacıyı bul, kapı önünde durup mektup bıraktığını gör, E menüsünü dene.
- **Riskler:** düşük. Postacı kaldırım eşyalarının (şantiye malzemesi, kiralık ilanı) içinden geçebilir; "kapıya bırakma" gerçek kapı konumuna değil cepheye dönüktür.
- **Kapatma:** `world3d/postaci3d.gd` → `ENABLED = false`.

## v213 — 03.12.2026 (test bekliyor)
- **Balkondan sepet sarkıtan teyze (D8c).** Sabah (08-12) ve akşamüstü (16-19) ara ara yakındaki üç katlı ya da daha yüksek bir binanın ikinci katında balkona bir teyze çıkar, "Cemaaal! Bir ekmek, yarım peynir!" diye seslenip ipli hasır sepeti yavaşça kaldırıma indirir (balkon: döşeme, demir korkuluk, saksı, balkon kapısı).
- Sepette kâğıda yazılmış liste ve para var. Bir süre sonra **bakkal çırağı** kaldırım boyunca gelir, sepete ekmek ve poşeti koyar, döner; teyze sepeti çeker ("Allah razı olsun evladım!"), içeri girer.
- Sepet yerdeyken **E**: listeyi oku ("Yarım kilo beyaz peynir, Ezine olsun, Cemal bilir"...), teyzeye seslen, ya da **"Teyze, ben götürürüm!"** — bakkala sen gidersin (10 dk, **Vicdan +2**), sepet dolu çıkar.
- **Test:** sabah 09.00'da yarımadanın apartmanlı sokaklarında 2-4 dakika dolaş; mavi baloncukla seslenen teyzeyi bul, sepetin inişini ve çırağı izle, E menüsünü dene.
- **Riskler:** düşük. Balkon mevcut cephe balkonları/cumbalarıyla üst üste binebilir; teyze modeli balkon korkuluğunun arkasında yarım görünür. Çırak kaldırımda düz yürür, kaldırım eşyalarının içinden geçebilir.
- **Kapatma:** `world3d/sepet3d.gd` → `ENABLED = false`.

## v212 — 03.12.2026 (test bekliyor)
- **Ocakbaşı ve ızgara dumanı (D-GRAFİK).** Adı ızgara/mangal çağrıştıran yemek mekânlarının (köfteci, kebapçı, balıkçı, dönerci, tantunici, ocak, pide, meyhane...) cephesinde kapının yanında **paslanmaz çelik davlumbaz kanalı**: duvardan çıkan dirsek, 2 m dikey boru, kelepçeler, yağmur şapkası. Şapkanın ağzından sıcak gri-kahve **ızgara dumanı** yükselir, rüzgârla yatar, dağılır.
- Gece dumanın çıkış ağzı ızgara ateşinin turuncusunu alır; yoğunluk saate göre: öğle (11-15) ve akşam (18-23) dolu, ikindi yarı, gece söner. Balık-ekmek teknesi gibi cephesi olmayan mekânlarda duman ızgara hizasından (1.2 m) çıkar, balıkçılar 10-22 tüter.
- **Çöpçünün süpürge tozu:** sabah süpüren çöpçü yürürken süpürgesinin ucundan bej toz bulutu kalkar, arkasında iz bırakır; durunca biter.
- Duman tek MultiMesh ve tamamen shader'da (baca dumanı yöntemi); en yakın 16 mekân, mekân başına 8 topak.
- **Test:** öğlen Eminönü (Köfteci Yavuz, balık-ekmek teknesi) ve Aksaray Kebapçısı önüne git; kanalı ve dumanı gör, akşam 20.00'de turuncu ağzı kontrol et. Sabah 07-10 arası çöpçüyü bul.
- **Riskler:** düşük. Cephe arama mekân noktasından karo düzeyinde yapılır; kanal birkaç santim duvardan ayrık ya da gömük görünebilir. Duman katmanı baca dumanıyla aynı şeffaflık sırasında, çakışırsa önde/arkada titreme olabilir.
- **Kapatma:** `world3d/ocak_dumani3d.gd` → `ENABLED = false`; toz: `world3d/sokak_tipleri3d.gd` → `COPCU_TOZ = false`.

## v211 — 03.12.2026 (test bekliyor)
- **Eskici geldi (D6c, İstanbul'un sesi).** 07.30-19.00 arası (Pazar hariç) ara ara 30-60 m ötede kasketli bir eskici, önünde iki tekerli tahta el arabasıyla kaldırım boyunca cepheyi takip ederek yürür. Arabada tüplü televizyon, ters çevrilmiş sandalye, hurda borular, çuval ve bozuk bir kombi; yanında "ESKİ EŞYA ALINIR" kartonu.
- 8-14 sn'de bir seslenir (baloncuk, 45 m içinde): "Eskiciii!", "Eski eşya alıyoruuum!", "Bozuk kombi, çalışmayan çamaşır makinesi alıyoruuum!", "Hurdacııı! Demir, bakır, alüminyum!"...
- Bazen **balkondan bir teyze seslenir** (mavi baloncuk, ikinci kat hizasında: "Eskici, dur! Bir buzdolabı var!"); eskici durup binaya döner, pazarlık eder ("Yüz lira, son söz. Tamam yüz elli."), sonra yoluna devam eder. Köşede kısa mola verip yeni bir cephe boyunca sürer (en çok 4 hat), uzaklaşınca kaybolur.
- Yanında **E**: ne alıp verdiğini sor, atık toplama belgesini sor (yarısında lamine 2009 tarihli kart var), **tutanak** (Amir +1, Vicdan −1; o gün bir daha gelmez), sohbet. Yeni model: `eskici`.
- **Test:** gündüz yarımadanın ara sokaklarında 2-3 dakika dolaş; eskiciyi bulup arabayı ittiğini ve seslendiğini gör, E menüsünü dene.
- **Riskler:** düşük. Eskici şantiye malzemesinin ya da kaldırım eşyasının içinden geçebilir (çarpışma denetimi yok). Kol pozu simit arabası "it" kipinden; kulp hizası gözle ayarlanabilir (`_mesh()` kulp z=−0.62).
- **Kapatma:** `world3d/eskici3d.gd` → `ENABLED = false`.

## v210 — 03.12.2026 (test bekliyor)
- **Kaldırıma taşan şantiye (yeni sokak olayı, zabıta işi).** Bazı düz cepheli binaların önünde tadilat şantiyesi: cephe boyunca boru iskele + tahta platformlar, ikinci kattan yukarı yeşil file, filede firma brandası ("YILDIRIM YAPI — Biz Yaparız!", "SAĞLAM-İŞ İNŞAAT — Teslim tarihi: Yakında"...).
- Kaldırımda ve yol kenarında kum yığını (küreği saplı), streçli tuğla paleti, çimento torbaları, harç dolu el arabası, turuncu betoniyer; dubalar + kırmızı-beyaz şerit ve "DİKKAT! ŞANTİYE — KALDIRIM KAPALI" levhası. Gece orta dubada turuncu uyarı lambası yanıp söner. Malzemelere ve iskele dikmelerine çarpılır.
- **Yeni insan tipleri:** baretli inşaat işçisi (2 çeşit) ve beyaz baretli şantiye şefi (karakter fabrikasına `baret` başlığı eklendi). Mesaide (08-18, Pazar hariç) en yakın iki şantiyede biri iskelede sıva yapar, biri kum başında harç karıştırır, biri çimento torbasında oturup çay içer, şef telefonla konuşur. Altından geçerken "Aşağıdakiler dikkaaat!" baloncuğu.
- Şantiye önünde **E**: ruhsat/kaldırım işgal iznini sor, **tutanak** (Amir +1), **sözlü uyarı** (Vicdan +1), şefle sohbet. Denetimden sonra o gün kaldırım boşalır (yalnız iskele ve iki duba kalır), ertesi gün malzeme yine taşar.
- Altyapı: yeni E etkileşimli sistemler artık `world3d.gd` içindeki `ek_etkilesim` listesine eklenir; `main.gd`'de tek kanca (`w3d.ek_e()` / `w3d.ek_prompt()`).
- **Test:** yarımadada (Aksaray, Laleli, Vefa) ara sokaklarda dolaş; 48 m'lik hücrelerin ~%20'sinde şantiye var. Gündüz işçileri, gece lambayı gör; E menüsünü dene.
- **Riskler:** düşük-orta. Malzeme yol karosunun kaldırım çizgisinin dışına taşıyor (bilerek) — trafik araçları dubanın içinden geçebilir. Bina 6 m'den kısaysa şantiye kurulmaz; iskele bina yüksekliğine göre (en çok ~16 m). Çapraz destekler kademeli kutu taklidi.
- **Kapatma:** `world3d/santiye3d.gd` → `ENABLED = false`.

## v209 — 03.12.2026 (test bekliyor)
- **Kavşaklarda kayan yazılı LED ekran (D-REKLAM2 e).** Çevredeki cadde kavşaklarının bazılarında köşe kaldırımına 4 m'lik direğe asılı siyah çerçeveli belediye ekranı; iki yüzünde kehribar renkli **kayan yazı**: saat, hava ("Yağmurlu, şemsiyenizi unutmayınız"), duyurular ("Çöplerinizi 19.00-23.00 arası çıkarınız", "Kaldırım yayanındır", "Zabıta Alo 153", planlı su kesintisi, semt pazarı, Karagöz gecesi...).
- Duyurular güne ve yarım saate göre değişir; gece ekran parlar. Ekranlar 48 m'lik hücre başına en fazla bir tane, toplam en fazla 5; direğe çarpılır.
- **Test:** Aksaray/Vatan Caddesi kavşaklarında dolaş; ekranı bul, yazının aktığını ve saati doğru gösterdiğini kontrol et.
- **Riskler:** düşük. Yazı Inter yazı tipiyle kaydığı için harf genişliği yüzünden hafif titreyebilir; ekran kaldırım ağacı/lambayla çakışırsa ekran görüntüsü at.
- **Kapatma:** `world3d/led_ekran3d.gd` → `ENABLED = false`.

## v208 — 03.12.2026 (test bekliyor)
- **Kurye motoru kaldırımdan geliyor (D6b).** 11.00-23.30 arası dışarıdayken ara ara yakındaki bir lokantanın önüne kırmızı "DOYURGAN" kutulu bir kurye motoru **kaldırımdan** gelir, kapının önüne kaldırıma park eder; kurye inip telefonuna bakarak siparişi bekler, 25-40 sn sonra yine kaldırımdan gider. Öğle (12-14) ve akşam (19-22) yemek saatinde daha sık.
- Dibinden vızır geçerse baloncuk: "Kenara abi! Paket soğuyor!"
- Park hâlindeki motorun yanında E: **tutanak** (kaldırım işgali — Amir +1, Vicdan −1; kurye derdini anlatır), **sözlü uyarı** (motoru yola indirir — Vicdan +1) ya da sohbet. Zabıtanın küçük vicdan sınavı.
- Motor kodla çizildi: iki teker, kırmızı gövde, sele, gidon, far, arkada taşıma kutusu; kurye "sür" pozunda biner, parkta yan ayağında hafif yatık.
- **Test:** öğlen 12.30'da Sirkeci/Eminönü lokantalarının çevresinde 1-2 dakika bekle; motor kaldırımdan gelip park etmeli, E menüsünü dene.
- **Riskler:** düşük. Kaldırım hattı kontrolü karo düzeyinde; dar sokakta motor yol ile kaldırım sınırında gidebilir. Lokanta yoksa motor gelmez.
- **Kapatma:** `world3d/kurye_motor3d.gd` → `ENABLED = false`.

## v207 — 03.12.2026 (test bekliyor)
- **Trafikteki araçların farları yanıyor (D-GRAFİK).** Gece kameraya en yakın araçların (otomobil, taksi, dolmuş, otobüs, metrobüs, kamyonet, servis, kurye, çöp kamyonu, ambulans, itfaiye) önünde iki ince far hüzmesi ve asfaltta önde uzanan sarımsı ışık havuzu; arkada kısa kırmızı stop yansıması.
- Park etmiş araçların farı sönük (gece trafiğinin park işaretini okur). Yağmurda hüzme belirginleşir, ıslak asfaltta ışık havuzu daha parlak ve uzun.
- Gün batımında yavaş yavaş belirir; iç mekândayken çizilmez.
- Performans: Düşük kalitede kapalı, Orta 10, Yüksek 18 araç; 85 m'den uzak araç yok, hesap saniyede ~8 kez.
- **Test:** saat 22.00'de bir caddede (Vatan/Millet, Kennedy) dur ya da araçla gez; yaklaşan arabaların önünde yolda ışık havuzu ve havada hafif hüzme görünmeli; yağmur yağınca daha belirgin.
- **Riskler:** düşük. Yokuşta havuz asfalta biraz gömülebilir/havada kalabilir (araç eğimiyle döner); büyük araçlarda far yüksekliği yaklaşık.
- **Kapatma:** `world3d/trafik_far3d.gd` → `ENABLED = false`.

## v206 — 03.12.2026 (test bekliyor)
- **Düğün salonuna girilebiliyor (D11).** Gül Düğün Salonu (Edirnekapı) Cuma-Pazar 18.00-00.30 açık: mor-pembe LED'li salon, parlak dans pisti, sahnede orgcu ve kırmızı yelekli sazcı, iki yanda kolon hoparlörler, çiçek kemerinin altında **gelin** (beyaz gelinlik, buket) ve **damat** (siyah takım), kurdeleli takı masası, beyaz örtülü yuvarlak masalarda misafirler.
- Akşamın akışı: 18-19.30 misafir geliyor, 19.30-23.30 pistte 6-9 kişilik **halay** halkası ağır ağır döner (halaybaşı el sallar, kenarda kollar havada oynayanlar), 23.30 sonrası gelin-damat kapıda uğurlar.
- E ile: **takı tak** (çeyrek altın 2.400 ₺ / iğneyle banknot 200 ₺ — anons edilirsin, Vicdan +1 Esnaf +1) ya da tebrik et; orkestradan **istek parça** (halay hızlanır), 23.00 sonrası **ses denetimi** (şikâyet varsa tutanak, Amir +1); masada **düğün yemeği** (et-pilav, +8 enerji, günde bir); pistte **halaya katıl** (Esnaf +1, günde bir).
- Hafta içi kapıda "rezervasyon" afişi, hafta sonu 18.00 öncesi ses provası mesajı. Sokakta kapının üstünde ışıklı bordo levha.
- Yeni modeller: gelin, damat, sazcı; karakterlere yeni "halay" ve "oyna" hareketleri.
- **Düzeltme (v205):** okul önünde öğretmen, satıcılar ve çocuklar artık cephe tarafındaki kaldırımda (önceden yola taşabiliyorlardı).
- **Test:** Cumartesi 20.00'de Edirnekapı'daki Gül Düğün Salonu'na gir; halayı, takı masasını, orkestrayı dene.
- **Riskler:** düşük-orta. Halay kollarının açısı modelde garip durabilir (ekran görüntüsü at, `karakter3d.gd` "halay" kipindeki 1.2 değeri ayarlanır).
- **Kapatma:** `world3d/ic_sablon/ic_temel3d.gd` TURLER'den `"dugun"` satırını sil (kapı eskisi gibi davranır).

## v205 — 03.12.2026 (test bekliyor)
- **Okul önü yaşıyor (D2b).** Hafta içi bir okulun 90 m yakınındaysan: sabah 07.40-08.35 servislerden inen öğrenciler kapıya yürür; öğleden sonra 15.20-16.30 kapının önündeki caddede 2-3 **servis minibüsü** (beyaz, sarı şerit, tavanda "OKUL TAŞITI" levhası) bekler.
- Zil (15.30) çalınca öğrenciler kapıdan servislere akar (lisede öğrenci modeli, ilk/ortaokulda afacanlar); **hostes abla** kapıda liste okur, **servis şoförü** zilden önce çayını içer; kapıda düdüklü **nöbetçi öğretmen**. 16.30'da servisler kalkar.
- Kapının iki yanında **çiğköfteci** (kırmızı tenteli camlı araba) ve **pamuk şekerci** (pembe bulutlu makine) — önlerinde 0-2 çocuk müşteri.
- E ile: şoföre servis izin belgesi denetimi (çift sıra park / süresi geçmiş belge → tutanak, Amir +1), hostesle ve öğretmenle sohbet, çiğköfte dürüm (70 TL) ve pamuk şeker (30 TL) al, satıcılara ruhsat denetimi.
- **Test:** hafta içi bir gün saati 15.15'e getirip bir ilkokul/lise önüne git; 15.30 zilinden sonra çocukların servislere yürüdüğünü, satıcıları ve E menülerini dene; 16.30'da servisler gitmeli.
- **Riskler:** orta-düşük. Okul kapısı dar sokağa bakıyorsa servis sokak ortasına konur, yaya/trafikle üst üste binebilir (trafik sistemine bağlı değil, statik araç). Yer bulunamazsa servis konmaz, yalnız satıcılar/öğretmen çıkar.
- **Kapatma:** `world3d/okul_cikisi3d.gd` → `ENABLED = false`.

## v204 — 03.12.2026 (test bekliyor)
- **Çatılarda baca, bacalarda duman (D-GRAFİK).** Eski evlerde ve kaçak katlarda tuğla/briket soba bacası (dört ayaklı beton şapkalı; ahşap evde koyu sac şapka), düz çatılı apartmanlarda parapet kenarı boyunca dizili 2-5 ince galvaniz kombi borusu (T başlıklı), taş apartmanlarda sıvalı ocak bacası.
- Bacalardan duman tütüyor: soba dumanı gri ve kalın, kombi buharı beyaz ve ince. Duman yükseldikçe büyür, rüzgârla yatar, söner; rüzgâr yönü dakikalar içinde yavaşça döner (lodos/poyraz hissi).
- Şehrin ritmine bağlı: sabah 06-10 ve akşam 17'den sonra yoğun, öğlen seyrek, gece 02-06 kısık. Yağmurda buhar daha görünür. Gece duman koyulaşıp silik siluete döner. Bazı evlerde soba hiç yanmıyor.
- Performans: duman tek MultiMesh, hareket tamamen shader'da; kameraya en yakın 10/22/34 baca (Düşük/Orta/Yüksek kalite), 170 m'den uzak çizilmez.
- **Test:** sabah 07.00'de Fatih/Balat eski ev sokaklarına ve apartman bloklarına tepeden bak (C sinematik ya da tepeye çık); çatılarda baca + duman görünmeli. Öğlen azalmalı.
- **Riskler:** orta-düşük. Bazı taş apartmanların mansard çatısı bacayı örtebilir; çatı yüksekliği farklı tiplerde baca havada ya da gömük görünürse ekran görüntüsü at.
- **Kapatma:** `world3d/baca_dumani3d.gd` → `ENABLED = false` (baca da duman da kalkar).

## v203 — 03.12.2026 (test bekliyor)
- **Hizmet insanları kendi kıyafetlerinde (D5).** Karakter fabrikasına 15 yeni tip: banka memuru (lacivert takım, kravat, yaka kartı) ve memure (etekli), güvenlik görevlisi (koyu üniforma, telsiz, kemer), öğretmen + kadın öğretmen (hırka, dosya), nöbetçi öğretmen (boynunda düdük), kantinci (beyaz önlük), eczacı + kalfa (beyaz önlük), antrenör (lacivert eşofman, yan şerit, düdük), spor salonu resepsiyonisti, muhtar (kasket, mühür, tespih), emlakçı (anahtarlık, telefon), servis şoförü + hostes abla (turuncu yelek).
- Bankada veznedarlar memur/memure, kapıda güvenlik; metro bilet holünde ve döviz bürosunda güvenlik; okulda öğretmen, nöbetçi öğretmen, kantinci; spor salonunda antrenör + resepsiyonist; eczanede eczacı + kalfa; muhtarlıkta muhtar; emlakçıda emlakçı artık kendi modelinde (önceden genel yaya modelleri).
- Yeni aksesuarlar: yaka kartı, kravat, dosya, düdük, anahtarlık, mühür, yelek şeridi, eşofman şeridi.
- Servis şoförü ve hostes modelleri hazır; okul çıkışı servis kuyruğu (D2b) gelince sokağa çıkacaklar.
- **Test:** bir bankaya, okula, eczaneye, spor salonuna ve muhtarlığa gir; çalışanların kıyafeti işine uyuyor mu? (İlk açılışta Godot yeni .glb'leri içe aktarır, birkaç saniye sürebilir.)
- **Riskler:** düşük. Model dosyası bulunamazsa eski yaya modeli kullanılır.
- **Kapatma:** `world3d/ic_sablon/personel3d.gd` → `ENABLED = false` (çalışanlar eski genel modellerine döner).

## v202 — 03.12.2026 (test bekliyor)
- **Metro gece kapanıyor (K7a3).** Cam saçaklı metro girişlerinin ağzına gece **00.30-06.00** arası galvaniz kepenk iniyor: lameller, alt profil, yan kızaklar, asma kilit ve üstünde "SEFERLER 06.00'DA BAŞLAR · Gece: otobüs / taksi" kâğıdı.
- Kapalıyken girişte E: "kepenk inik, merdivenin dibinden temizlik makinesinin uğultusu geliyor" — bilet holüne inilmez; sabah 06.00'da kepenk kalkar.
- Kepenk saatle kendiliğinden iner/kalkar (saniyede bir kontrol, tüm girişler birlikte).
- **Test:** 00.45'te Vezneciler metro girişine git (kepenk inik, E ile kapalı mesajı), saati 06.00'ya ilerlet (kepenk kalkar, E ile bilet holüne iniş çalışır).
- **Riskler:** düşük. Metro iç mekânının açılış saati `data/ic_mekan.json` içinde [6, 24.5] oldu; kapıdaki "Kapalı (06.00-00.00)" yazısı kapanışı 00.00 gösterir (gerçek kapanış 00.30).
- **Kapatma:** `world3d/metro_sacak3d.gd` → `KEPENK_ON = false` (kepenk hiç inmez); metroyu gece de açık tutmak için `data/ic_mekan.json` metro `"saat": [0.0, 24.0]`.

## v201 — 03.12.2026 (test bekliyor)
- **Sokak tipleri semtine göre (D6b, çeşitlilik).** v191'in sokak insanları artık her semtte aynı karışımda çıkmıyor; bulunduğun semte göre kim çıkacağı değişiyor:
- **Hamal** yalnız Eminönü, Sirkeci, Aksaray, Karaköy ve Kadıköy Çarşı'da (Moda'da sırtında 90 kilo koli taşıyan hamal yok artık). **Rehber + turist grubu** yalnız Sultanahmet, Galata, Eminönü, Beyazıt, İstiklal, Süleymaniye ve Balat'ta.
- **Midyeci** kıyı semtlerinde sık (Kumkapı, Eminönü, Karaköy, Kadıköy, Beşiktaş, Taksim gecesi), iç mahallelerde nadir. **Sokak müzisyeni** İstiklal, Galata, Kadıköy, Moda'da sık; **ayakkabı boyacısı** ve **kestaneci** çarşı/meydan semtlerinde.
- **Kapıcı** apartman semtlerinde (Cihangir, Moda, Yeldeğirmeni, Süleymaniye, Samatya), çarşıda az; **bozacı** eski mahallelerde (Süleymaniye, Balat, Samatya, Çapa, Üsküdar) sık, plaza semtlerinde nadir.
- Antalya, Bodrum, Adana eskisi gibi (semt tablosu yalnız İstanbul + yarımada).
- **Test:** öğleden sonra Sultanahmet'te 3-4 dakika dolaş (rehber grubu sık), sonra Moda/Cihangir'e geç (hamal ve rehber çıkmamalı, kapıcı sık). Gece 21.00'de Kumkapı (midyeci, bozacı).
- **Riskler:** çok düşük. Semt, 500 m içindeki en yakın mekânın semtinden okunuyor; iki semt sınırında karışık çıkabilir.
- **Kapatma:** `world3d/sokak_tipleri3d.gd` → `SEMT_AGIRLIK_ON = false` (eski düz ağırlıklar).

## v200 — 03.12.2026 (test bekliyor)
- **Şehrin ritmi (D10).** Şehir artık saatle nefes alıyor; tek bir saat/gün tablosu (toplu taşıma, yaya, trafik, fırın) kuruldu ve anlar ona göre geliyor.
- **Okul zili:** hafta içi 08.30, 10.10, 12.30, 13.20 ve 15.30'da 200 m içindeki okuldan elektrikli zil duyulur (uzaklaştıkça kısık). 15.30'da okul önündeysen çıkış anı: önlüklü sel, servis kornaları, simitçi.
- **Fırın kuyruğu:** her sabah 06.30-08.30 (Pazar kahvaltısı için 08.00-10.30, akşam 18.00-19.00 kısa) en yakın fırının kapısında kapıya dönük 2-6 kişilik ekmek kuyruğu.
- **Akşam kepenkleri** (21.00-23.00, dükkân yanında; takır takır... güm), **gece çöp kamyonu** (01.30-03.30; geri vites bip, hidrolik, konteyner tangırtısı) ve **hafta sonu düğün konvoyu** (Cumartesi-Pazar 15.00-20.00, cadde yakınında; korna dizisi "dıt dıt dıııt"). Yeni sesler koddan sentezlendi (`tools/ritim_sesleri.py`).
- Otobüs, metrobüs ve tramvayın içindeki "iş saati kalabalığı" artık bu tablodan: **Cumartesi-Pazar sabahı araçlar tıklım tıklım değil**, Pazar genel olarak sakin.
- **Test:** hafta içi 08.25'te bir okulun yanında bekle (zil); 07.00'de yarımadada bir fırın/simitçi önüne git (kuyruk); 21.30'da çarşıda dolaş (kepenk); 02.00'de sokakta 2-3 dakika bekle (çöp kamyonu); Cumartesi 16.00'da bir caddede bekle.
- **Riskler:** düşük. Sesler ilk açılışta Godot'un içe aktarmasını bekler (sfx/zil.wav, kepenk.wav, cop_kamyonu.wav). Kuyruk kişileri kapının yanındaki kaldırım karosuna dizilir; dar sokakta 2 kişiye düşebilir, nadiren bir tezgâhla iç içe görünebilir.
- **Kapatma:** `world3d/sehir_ritmi3d.gd` → `ENABLED = false` (anlar ve kuyruk olmaz, toplu taşıma içleri eski 07-10 / 17-20 kuralına döner).

## v199 — 03.12.2026 (test bekliyor)
- **Gece sokak lambalarının ışık konisi (grafik turu, D-GRAFİK h).** Akşam karanlığı çökerken kameraya yakın sokak lambalarının başından kaldırıma inen yumuşak, sıcak sarı bir ışık konisi beliriyor; kenarları bakış açısıyla eriyor, lambaya yakın parlak, yere doğru sönük.
- **Yağmurda belirgin:** yağmur yağarken koniler ~%70 daha görünür (havadaki su zerreciği hissi); gün batımında yavaş yavaş açılıyor.
- **Araç farları:** gece araç kullanırken aracın önünde yola uzanan iki ince, soğuk beyaz far hüzmesi; yağmurda sisli gece sürüşü havası.
- Kalite: Düşük'te kapalı, Orta'da 20, Yüksek'te 36 koni (Yüksek'te hacimsel sis zaten var, koniler biraz daha hafif). Tek çizim çağrısı, FPS etkisi çok küçük.
- **Test:** saat 21.00 sonrası bir cadde/sokakta yürü, sonra yağmurlu bir gecede tekrar bak; araca bin, farları izle. Lambanın dibine girince koni kaybolmalı (yakın sönme), 45-60 m ötede de sönmeli.
- **Riskler:** düşük. Koni kaldırım lambalarının yerini atmosphere3d ile aynı kuralla buluyor; refüj direklerinde koni yok. Far hüzmesinin ucu yokuşta yere gömülebilir (görünmez olur, sorun değil).
- **Kapatma:** `world3d/isik_konisi3d.gd` → `ENABLED = false` (yalnız farları kapatmak için `FAR = false`).

## v198 — 03.12.2026 (test bekliyor)
- **Dört yeni mahalle dükkânı, içine girilebilir (D9b).** Nalbur, çamaşırhane/kuru temizleme, emlakçı ve döviz bürosu; 11 yeni mekân (hepsi yarımadada da var) + eski **Vefa Emlak** ve **Karaköy Hırdavatçısı** artık girilebiliyor.
- **Nalbur:** tavana kadar çekmeceli vida dolabı, askıda hortum-kürek-zincir, boya kovası piramidi + renk kartelası (40 ton beyaz), tezgâhta terazi. E: vida, ampul, silikon al ya da ustaya **el hareketiyle parça tarif et** ("Dübel." — "Hayır, öbür türlüsü." — "Kelebek dübel.").
- **Çamaşırhane:** dört makine, **tamburlar gerçekten dönüyor** (biri boş: "dinleniyor"), naylon kılıflı teslim askısı, ütü presi, bekleme bankında öğrenciler. E: üniformayı yıkat-ütület (40 dk), kebap lekesi çıkart, dönen çamaşırı izle (+2 enerji).
- **Emlakçı:** masa + müşteri koltukları, "FİYAT SORUNUZ" ilan panosu, anahtar panosu. E: kiralık 1+1 sor, çay, ilanları oku; **kapalıyken de vitrindeki ilanlar okunur**.
- **Döviz bürosu:** gişe camı, kırmızı sıra bandı, kapıda güvenlik, turist kuyruğu; arka duvarda **canlı kur panosu** (birkaç saniyede bir yeşil ↑ / kırmızı ↓ kıpırdar). E: kurlara bak, yüzlüğü bozdur, gram altın sor. Zabıta denetimi: panodaki kur gişedekiyle aynı mı?
- Her dükkânın sokakta cepheye dik levhası var (döviz ve kuru temizleme gece ışıklı); her birinde zabıta denetimi (kaldırım işgali, fiyat listesi, ilanda fiyat).
- **Test:** hafta içi 10.00-18.00 yarımadada Sirkeci Döviz, Tahtakale Nalbur ve Hırdavat, Vefa Çamaşırhane, Aksaray Emlak; akşam 21.00'de Aksaray Emlak kapısında E (vitrin ilanları).
- **Riskler:** düşük. Yeni dosya, eski dükkânlara dokunmaz. Kur panosu yazısı uzun olursa panodan taşabilir; tambur parçaları lombozdan biraz dışarı görünebilir.
- **Kapatma:** `world3d/ic_sablon/esnaf2_ici3d.gd` → `ENABLED = false` (dört türe girilmez, levhalar kalkar).

## v197 — 03.12.2026 (test bekliyor)
- **Otobüs durağı camında reklam (D-REKLAM2 c).** Durakların arka ucundaki ışıklı panoda artık parodi marka afişi var: büyük renkli marka adı + iki satır slogan; gece pano ile birlikte okunur.
- 8 afiş, durağın konumuna göre seçilir (her durak hep aynı afişi gösterir): **Turkcel** ("Her yerde çeker. (Tünelde hariç)"), **Trendoş** ("Kargo yarın kapında! Yarın da yarın."), **Doyurgan**, **Kahve Âlemi** (salep, salep, salep), **Cıvıl**, **Şehirkart**, **Martaş** ("Kaldırıma değil, parka bırak."), **Hiç Bankası** ("3 taksit, 3 dert").
- Tutarlılık: kaçak afişlerdeki kayıp kedi ilanı Pamuk'un yeni tarifine uyduruldu (beyaz, bir gözü mavi).
- **Test:** herhangi bir cadde durağının yol tarafındaki ışıklı panosuna bak (gündüz + gece); yazı panonun içinde kalmalı, taşmamalı.
- **Riskler:** çok düşük. Yazılar şehir parçasıyla birlikte kurulur; yokuşta pano yazısı birkaç cm kayabilir.
- **Kapatma:** `world3d/street_furniture3d.gd` → `DURAK_REKLAM_ON = false`.

## v196 — 03.12.2026 (test bekliyor)
- **Kayıp kedi Pamuk (D7b).** İlan panolarındaki Pamuk (beyaz, bir gözü mavi) artık gerçekten kayıp: her 3 günde bir kaçıp bir mahalle dükkânının önüne saklanıyor.
- **Nasıl bulunur:** bir muhtarlığa gir, muhtar masasında **"Kayıp kedi Pamuk'u gören oldu mu?"** → muhtar en son görüldüğü yeri söyler ve haritana **yaklaşık** işaretler (20-60 m sapmalı). Oraya gidince etrafı dinle: Pamuk 25 m içinde ara ara **miyavlıyor**; 30 m'ye girince görünüyor (mavi gözü hafif parlar).
- Yanına gidip **E** → sahibi Gülten Hanım terlikle koşarak gelir, lokum tutuşturur (**Vicdan +2, +5 enerji**). O dönem bir daha kaybolmaz; üç gün sonra yine kaçar.
- **Gece kedi kavgası:** 23.00-04.00 arası dışarıdayken ve yakında kedi köşesi varken gecede bir kez iki kedinin kavgası duyulur (üst üste miyavlar + "Kışt!" diyen balkon).
- **Test:** 09-17 arası bir muhtarlıkta Pamuk'u sor, işaretli yere git, sesi takip et, E. Gece 23.30'da kedi köşesi olan bir ara sokakta 2-3 dakika dolaş.
- **Riskler:** düşük. Pamuk'un yeri bir dükkânın 2 m yanında yürünebilir karo; nadiren bir tabure/tezgâhın içine düşebilir.
- **Kapatma:** `world3d/pamuk3d.gd` → `ENABLED = false` (Pamuk kaybolmaz, kavga olmaz, muhtar seçeneği çıkmaz).

## v195 — 03.12.2026 (test bekliyor)
- **Çamaşırlar rüzgârda sallanıyor (grafik turu, D8b).** Balkon iplerindeki ve dar sokakların üstüne gerilmiş iplerdeki çamaşırlar artık durağan değil: ipe bağlı kenar sabit, alt uç dalgalanıyor; komşu çamaşırlar aynı anda değil, sırayla sallanıyor.
- **Rüzgâr değişken:** hafif esinti ile dakikalık "hamleler" arasında gidip geliyor (bir süre sakin, sonra bütün sokak birden dalgalanıyor); **yağmurda** rüzgâr belirgin sertleşiyor.
- Maliyet yok denecek kadar az: hesap şehir shader'ında, yalnız çamaşır köşelerinde (CPU tarafı her saniyede bir sayı).
- **Test:** Balat/Fener ya da Tarlabaşı tarzı dar bir sokakta yukarı bak, balkonlardaki çamaşırlara yaklaş; bir dakika izle (hamle gelince sallanma artmalı). Yokuşlu sokakta çamaşırlar ipten kopuk görünmemeli.
- **Riskler:** düşük. Yokuşta çamaşırın yükseklik tabanı parsel tabanından alınıyor (kaide3d), eskisiyle aynı olmalı; bir sorun görülürse kapat.
- **Kapatma:** `world3d/salinim3d.gd` → `ENABLED = false` (çamaşırlar eski durağan haliyle kurulur).

## v194 — 03.12.2026 (test bekliyor)
- **Metro girişleri yenilendi (K7a2, kullanıcının Vezneciler referansına göre).** Metro durağı olan sokaklarda artık 6 m boyunda, 4 m genişliğinde **cam saçaklı giriş**: kaldırımdan iki basamakla çıkılan açık gri granit platform, iki yanda ~1 m granit duvar ve üstünde metal çerçeveli cam paneller, arkası camla kapalı, önü açık.
- **İçeride iki yürüyen merdiven** (paslanmaz yan paneller içeri doğru alçalır, siyah kauçuk küpeşte, oluklu basamaklar) ve ortada sabit merdiven; derinlik hissi için basamaklar içeri doğru koyulaşıyor.
- **Hafif eğimli cam çatı** (önde 3 m, arkada 2,75 m), altında iki **LED şerit**; ön alında beyaz zemin üstüne lacivert **istasyon adı** (VEZNECİLER, ŞİŞHANE...). Gece alın ve LED'ler aydınlık.
- Sağ önde 4,6 m direk üstünde yuvarlak **"M" totemi** (beyaz zemin, mavi halka, kırmızı M), iki yüzlü ve gece aydınlık — uzaktan metroyu bulmak kolaylaştı.
- Füniküler (F), Tünel (T) ve Marmaray girişleri eski görünümde.
- **Test:** yarımadada Vezneciler metro girişine git (gündüz + gece); E ile bilet holüne inmek eskisi gibi çalışmalı.
- **Riskler:** düşük (yalnız görsel). Platform 30 cm yüksek, çarpışması yok: oyuncu basamakları "içinden" yürür gibi görünebilir. Giriş karosu yokuştaysa platform bir ucunda zemine gömülebilir.
- **Kapatma:** `world3d/metro_sacak3d.gd` → `ENABLED = false` (v63 merdiven ağzı görünümü).

## v193 — 03.12.2026 (test bekliyor)
- **Muhtarlık + mahalle dükkânları (D9).** Yarımadaya (ve eski İstanbul haritasına) 7 **muhtarlık** ve 8 yeni dükkân eklendi; mevcut "Fotokopici ve kırtasiye", "Karagümrük Terzisi" de artık girilebilir. Kapıda cepheye dik levha (MUHTARLIK lacivert, KIRTASİYE kırmızı ışıklı, ÇİLİNGİR 7/24 sarı ışıklı...).
- **Muhtarlık içi:** yeşil çuhalı masa, mühür ve ıstampa, bekleme sandalyelerinde teyzeler, köşede çay ocağı ve aza, sağ duvarda 1978 baskı mahalle haritası, ilan panosu (kayıp kedi Pamuk, satılık kanepe, su kesintisi...). E: **ikametgâh**, **dedikodu**, **"İhbar var mı?"** → yakındaki bir sokak olayını haritana işaretler (günde bir, Vicdan +1), çay ikramı (+5 enerji).
- **Kırtasiye-fotokopi** (öğrenci kuyruğu, ıslak imza için mavi kalem), **terzi** (dikiş makinesinde oturan usta, manken, deneme kabini; üniforma paçası kısaltılır, aynada fark görülür; düğme bedava → Vicdan +1), **kundura tamircisi** (numaralı ayakkabı rafları, demir pabuç, cila makinesi; ökçe +4 enerji, boya-cila), **çilingir** (anahtar taslağı duvarı, kopyalama makinesi, kilit vitrini, çelik kapı numunesi; kapalıyken camdaki 7/24 numarayı arayabilirsin).
- Her dükkânda **denetim** (ruhsat, fiyat listesi, kaldırım işgali) ve sohbet; içeride türüne özel laf baloncukları.
- **Test:** M haritasında "Muhtarlığı" adlı bir mekâna git (ör. Mollafenari, Eminönü), 09-17 arası E ile gir, masada "İhbar var mı?" → harita hedefi; Sirkeci Kundura Tamircisi, Aksaray Çilingir 7/24 (gece kapıda E).
- **Riskler:** düşük (yeni mekân verisi + yeni tür modülü). Muhtar oturan modelin koltuğa oturuşu eczane tansiyon köşesiyle aynı düzende; Pazar/Cumartesi muhtarlık kapalı.
- **Kapatma:** `world3d/ic_sablon/dukkan_ici3d.gd` → `ENABLED = false` (beş tür birden; kapılar eskisi gibi). Mekân kayıtları `tools/mekan_ekle.py` MUHTAR/DUKKAN listeleriyle eklendi.

## v192 — 03.12.2026 (test bekliyor)
- **Şehir akşam yavaş yavaş yanıyor (grafik turu).** Pencere ışıkları artık saate bağlı: her hane akşam 16.50-19.10 arası kendi saatinde ışığını yakar, gece 22.00-02.10 arası kendi saatinde yatar; sabah 05.30-07.50 arası bir saatliğine **mutfak ışıkları** yanar. Gece yarısından sonra şehir belirgin şekilde kararır.
- **Ev ev farklı ışık:** sıcak sarı ampul, beyaz LED avize, saat 19.00'dan sonra bazı evlerde **televizyonun mavi titreşimi** (sahne değiştikçe parlaklık oynar), yatmadan önce bazı evlerde yalnız loş gece lambası.
- **Test:** akşam 17.00'den gece 02.00'ye kadar bir apartman sırasına bak (zamanı hızlandırarak): pencereler tek tek yanmalı, gece yarısından sonra tek tek sönmeli; sabah 06.00 civarı birkaç pencere yeniden yanmalı.
- **Riskler:** çok düşük (yalnız şehir shader'ında pencere ışığı kararı). Uzak (280 m+) cepheler eskisi gibi ortalama parıltıda.
- **Kapatma:** `world3d/pencere3d.gd` → `ENABLED = false` (eski sabit desen).

## v191 — 03.12.2026 (test bekliyor)
- **Sokağın yeni insanları (D6).** Karakter fabrikasıyla 10 yeni model üretildi ve saatine göre sokağa çıkıyor (oyuncunun 75 m çevresinde en fazla 7 kişi):
  - **Yürüyenler:** turuncu yelekli, süpürgeli **çöpçü** (06-11), ekmek poşetli **kapıcı** (07-10), sırtında semer ve kolilerle **hamal** (08-18), sırtında kırmızı kutuyla aceleci **kurye** (11-23), sırtında bakır güğümle **bozacı** (20-01, başının üstünde "Boozaaa!" baloncuğu), sarı bayraklı **rehber** ve peşinde 5 kişilik **turist grubu** (09-17).
  - **Duranlar:** tepsili **midyeci** (18-02), közü parlayan, bacası tüten arabasıyla **kestaneci** (10-22), yerde oturan **ayakkabı boyacısı** (09-18, önünde sandık), bağlamalı **sokak müzisyeni** (12-22, önünde açık kılıf).
- **E ile:** her birine özel menü: boza/midye/kestane satın al (para ↔ enerji), ayakkabı boyat, müzisyene bahşiş (Vicdan +1), turistlere yol tarif et (Vicdan +1), sohbet; midyeci/kestaneci/müzisyen/rehber için **denetim** (soğuk zincir, seyyar ruhsatı, amfi izni, rehber kokartı) → çoğu belgeli, bazıları tutanak (Amir +1, Esnaf −1).
- **Test:** sabah 8'de ara sokaklarda çöpçü/kapıcı, öğlen hamal/kurye/rehber, akşam midyeci/kestaneci, gece bozacı ara. Bir kişiye yaklaşınca "E: konuş" çıkmalı.
- **Riskler:** yürüyenler yol karolarında yolun ortasından yürüyebilir (kaldırıma oturtma henüz yok); kestane arabası yola göre döndürülmüyor (eksen hizalı). Yeni .glb'ler ilk açılışta Godot içe aktarana kadar çalışma anında GLTF ile yüklenir (bir kez kısa takılma).
- **Kapatma:** `world3d/sokak_tipleri3d.gd` → `ENABLED = false`.

## v190 — 03.12.2026 (test bekliyor)
- **Kaldırım detayı (D8).** Yollarda yaklaşık her 36 m'de bir **rögar kapağı** (ızgara desenli döküm); bazıları **açık**: kapak yana kaymış, kara kuyu, çevresinde üç turuncu duba ve kırmızı-beyaz şerit. E → Alo 153'e ihbar (Vicdan +1, günde bir).
- **Yangın musluğu:** kaldırımlarda kırmızı musluk, pirinç yan ağızlarıyla (çarpışması var).
- **"SAHİBİNDEN KİRALIK / SATILIK" pankartları:** birinci kat pencerelerinde sarı zemin, kırmızı yazı, telefon ("Emlakçılar aramasın"). Bazı binaların zemin katında kapı camına yapışık **"KİRALIK DÜKKAN"** kâğıdı → E: numarayı ara (depozito üç kira, "zabıta mısın?!" diye kapatılan telefon, mülakat gibi çay daveti...).
- **Değnekçi (korsan otopark):** 09.00-23.00 arası yakındaki bir caddede elinde değnek, yola dönüp "gel gel" diye arabaları çağıran adam. E → **tutanak** (Amir +1, "Ne değneği abi, bu baston"), **uyar** (Vicdan +1, köşeyi döner) ya da **"Kaç para?"** sohbeti. Tutanak/uyarı sonrası o köşe bugün boş kalır.
- **Test:** yarımadada geniş bir caddede yürü; yol ortasında rögarlara, kaldırımda kırmızı musluklara, birinci kat pencerelerinde sarı ilanlara bak. Gündüz değnekçiyi bul (yakındaki caddelerden birinde), E ile konuş.
- **Riskler:** pankart cumba/balkonlu cephede balkonun arkasında kalabilir; rögar nadiren refüjün altına düşebilir. Yalnız oyuncunun 110 m çevresi kurulur (60 m yürüyünce yenilenir).
- **Kapatma:** `world3d/kaldirim3d.gd` → `ENABLED = false`.

## v189 — 03.12.2026 (test bekliyor)
- **Kediler canlandı (D7).** Kedi köşelerinin (mama kabı, kedi evi olan yerler) çevresinde artık **dolaşan kediler** var: yuvası çevresinde gezer, oturur, bekler; yanından geçince bazen ayağına sokulur. Oyuncunun ~55 m çevresinde en fazla 6 kedi.
- **Sev → peşine takılır:** gezen kedinin yanında E → sev (eski ödül: günün ilk sevgileri enerji/vicdan) ve kedi çoğu zaman 25 saniye **peşinden gelir**, sonra durduğu yerde yeni köşesini kurar.
- **Kedi teyzesi Saadet Hanım:** sabah 07.00-09.30 ve akşam 17.30-19.30 arasında yakındaki kedi köşelerini sırayla dolaşır, turuncu mama poşetiyle her köşede eğilip mama döker; **peşinde üç kedi** kuyruk olur, durunca çevresinde halka olurlar. E → **yardım et** (günde bir: +3 enerji, Vicdan +1), **sohbet** (mahalle dedikodusu), ya da "kaldırıma mama dökmek yönetmeliğe aykırı" (azar yersin, Vicdan −1).
- **Kaputta uyuyan kedi:** park etmiş arabaların yaklaşık beşte birinin kaputunda kıvrılmış kedi; E ile sevilir.
- **Test:** Sabah 8 civarı ara sokaklarda dolaş; mama kabı olan köşelerde gezen kedileri ve teyzeyi ara. Bir kediye E → peşinden gelmeli. Park arabalarının kaputlarına bak.
- **Riskler:** kediler yuva çevresinde 2,6 m dolaşır, yol şeridine kayabilir (kaldırım yüksekliği yolda 0'a iner); teyze yalnız aralarında bina olmayan köşeleri dolaşır, yine de duvar köşesini sıyırabilir. Teyze modeli bulunamazsa rutin sessizce kapanır.
- **Kapatma:** `world3d/kedi_hayat3d.gd` → `ENABLED = false` (gezen kedi, teyze ve kaput kedisi birlikte kapanır).

## v188 — 03.12.2026 (test bekliyor)
- **Islak yollar artık parlıyor (grafik turu, D-GRAFİK a).** Yağmur başlayınca asfalt hafifçe, **su birikintileri ayna gibi** gökyüzünü ve güneşi yansıtıyor; kuruyunca parlaklık yavaşça kayboluyor.
- **Damla halkaları:** birikintilerin içinde yağmur damlalarının açtığı küçük halkalar dalgalanıyor (yakın 45 m), oyuncunun çevresindeki zemine düşen damlalar da açılan halkalar bırakıyor.
- **Yüksek kalitede (Esc → G) ekran-uzayı yansıması:** gece sokak lambaları, vitrinler ve araç farları ıslak yolda uzayan yansıma bırakıyor (GTA gecesi havası). Zemin kuruyunca bu efekt kendini kapatıyor (FPS).
- **Kuru havada da:** cam plazalar (kind 4 cam cephe) güneşi ve göğü hafifçe yansıtıyor; ıslak sıva/kiremit hafif parlıyor.
- **Test:** yağmur yağmasını bekle (ya da hava değişene kadar dolaş), birikintilere yakından bak; gece Yüksek kalitede bir caddede lambaların yoldaki yansımasına bak. FPS'i F3 ile kuru/ıslak karşılaştır.
- **Riskler:** şehir shader'ında `specular_disabled` kalktı (SPECULAR varsayılan 0 olduğu için kuru zemin/duvar eskisi gibi görünmeli); cam plazalar öğlen fazla parlarsa `city.gdshader`'daki `spec = 0.32` düşürülür. Halkalar yokuşta zeminden birkaç cm kopuk görünebilir.
- **Kapatma:** `world3d/islak3d.gd` → `ENABLED = false` (her şey eskiye döner); yalnız SSR için `SSR_ON = false`.

## v187 — 03.12.2026 (test bekliyor)
- **Metro bilet holü (K7a, kullanıcının referans görseline göre).** Metro girişlerinde (Vezneciler, Şişhane, Taksim, Kadıköy) E artık önce merdivenden **bilet holüne** indiriyor: krem seramik duvarlar ve gri yatay şerit, açık gri granit zemin, metal ızgara asma tavan ve iki uzun LED şerit, solda Şehirkart dolum makinesi + "Tourist ticket" tabelası, ortada 6 paslanmaz turnike (yeşil ok) ve cam paneller, sağda engelli geçişi, sağ duvarda istasyona göre renkli **çini pano**, tavandan asılı lacivert yön tabelaları ("PERONLAR ↓", "← ÇIKIŞ / EXIT"), turnikelerin ardında perona inen yürüyen merdiven ağzı.
- **Hayat:** güvenlik görevlisi, makinede uğraşan yolcu, tabelaya bakan turist, turnikelerin ardında gidip gelen yolcular; sabah 07-09.30 ve akşam 17-19.30 turnike kuyruğu ve kalabalık. Ortam anonsları ("sarı çizginin gerisinde...").
- **E ile:** makinede bakiye sorgula / kaybolan turistlere yardım (Vicdan +1); turnikede **kart bas → sefer menüsü** (eskisi gibi tünel ekranıyla yolculuk); turnike nöbeti (zabıta).
- **Test:** yarımadada Vezneciler metrosunun girişinde E → hol; turnikede E → "Kart bas" → bir istasyon seç, yolculuk eskisi gibi çalışmalı.
- **Riskler:** girişte E artık doğrudan sefer menüsü açmıyor (bir adım fazla). Peron ve tren içi henüz yok (görsel bekliyor, K7b).
- **Kapatma:** `world3d/ic_sablon/ic_temel3d.gd` → TURLER'deki `"metro"` satırını sil (girişte E yine doğrudan sefer menüsü).

## v186 — 03.12.2026 (test bekliyor)
- **Nöbetçi eczaneler haritada (D4b).** M haritasında bugünün nöbetçi eczaneleri **yeşil artı** ile işaretli (her gün değişir); yakınlaşınca "Nöbetçi: ... Eczanesi" yazısı çıkar. Mekânlar katmanıyla (1) açılıp kapanır.
- **Navigasyon:** kapalı bir eczanenin kapısında E ya da eczacıya "bugünkü nöbetçiler" sorusu → en yakın nöbetçi eczane otomatik **hedef** olur (minimapte yürüme yolu + 3D hedef işareti), "Haritana işaretledin" der.
- **Test:** akşam 21.00'de bir eczanenin kapısında E, sonra M haritasına bak: yeşil artılar ve hedef çizgisi görünmeli; yolu izleyip nöbetçiye gir.
- **Riskler:** çok düşük (yalnız harita çizimi ve hedef atama). Var olan hedefin üstüne yazar.
- **Kapatma:** `ui/harita_modu.gd` → `NOBET_ENABLED = false` (işaretler); otomatik hedef için `eczane_ici3d.gd` içindeki `_hedef(...)` çağrılarını sil.

## v185 — 03.12.2026 (test bekliyor)
- **Cadde reklam panoları (D-REKLAM b).** Geniş caddelerin kaldırım kenarında, yaklaşık her 100 m'de bir reklam panosu: çoğu insan boyu **CLP** (1,2 × 1,8 m), bazıları iki ayak üstünde dev **megalight** (3,2 × 2,4 m). İki yüzlü, arkadan ışıklı (gece parlıyor), parodi markalar (Turkcel, Trendoş, Doyurgan, Cıvıl Market...) ve sloganlar; reklamlar haftada bir değişir. Panolar yola paralel, kavşakta/köşede, sokak lambasının dibinde ve mekân kapısının önünde durmaz; çarpışmaları var.
- **Pano denetimi:** panonun önünde E → ruhsat etiketi ve ölçü kontrolü. Çoğunun köşesinde sarı ruhsat etiketi var; yaklaşık dörtte biri ruhsatsız → tutanak + söküm süresi (Amir +1).
- **Kaçak afiş ve ilanlar (D-REKLAM f).** Bina duvarlarında yer yer 3-6 kâğıtlık ilan kümeleri (kayıp kedi "Pamuk", evden eve nakliyat, özel ders, arabesk gecesi, 2019 tarihli su kesintisi duyurusu, "tepsi taşıma yeteneği şart" iş ilanı...). E → **sök** (Vicdan +1) ya da **tutanak** (numarayı ara, ceza; Amir +1, Esnaf −1). Söktüğün duvar 3 gün temiz kalır, sonra yeni ilanlar gelir.
- **Test:** Aksaray ya da Vatan Caddesi gibi geniş bir caddede yürü; kaldırım kenarındaki panoya yaklaş, E ile denetle. Ara sokaklarda duvar dibinde renkli kâğıtları ara, E ile sök. Gece panoların ışıklı olduğunu gör.
- **Riskler:** pano, aynı karodaki otobüs durağı/büfe ile nadiren üst üste gelebilir; afiş kümesi cephe girintili binalarda duvardan birkaç cm önde kalabilir. Yalnız oyuncunun ~240 m çevresi kurulur (70 m yürüyünce yenilenir).
- **Kapatma:** `world3d/reklam3d.gd` → `ENABLED = false`.

## v184 — 03.12.2026 (test bekliyor)
- **Yeni gökyüzü (grafik turu, D-GRAFİK b).** Düz renk geçişli gök yerine **hareketli bulutlar**: rüzgârla yavaşça kayar, her gün farklı (bir gün açık, bir gün parçalı bulutlu), güneşe yakın bulut kenarları parlar, altın saatte bulutlar turuncu-pembe.
- **Güneş:** küçük parlak disk + çevresinde hale; yağmurda kaybolur.
- **Gece:** kırpışan **yıldızlar**, **ay** (18.00'de doğudan doğar, gece yarısı tepede; 30 günlük evre döngüsü: hilal → dolunay), ufukta şehir ışıklarının turuncu parlaması, bulutların altı şehir ışığıyla turuncu.
- **Yağmur:** gök kapanır, bulutlar griye döner ve koyulaşır; yağmur durunca yavaşça açılır.
- **Test:** öğlen gökyüzüne bak (C sinematik kamera ya da F7 hayalet modu kolaylaştırır), 18.30'da batıya, 23.00'te yukarı bak (yıldız + ay). Yağmurlu bir günde gök kapanmalı.
- **Riskler:** gökyüzü artık her 0.1 sn güncelleniyor; yansıma/ortam ışığı birkaç karede güncellenir (INCREMENTAL). Çok zayıf bilgisayarda FPS düşerse kapatın. Ay ve yıldız konumu gerçek gökbilim değil, sahne için.
- **Kapatma:** `world3d/gokyuzu3d.gd` → `ENABLED = false` (eski gökyüzü birebir döner).

## v183 — 03.12.2026 (test bekliyor)
- **Çok katlı binalar: iş hanları ve iş merkezleri (D-KAT).** 11 yeni bina (Mahmutpaşa İş Hanı, Aksaray Ticaret Merkezi, Sirkeci İş Hanı, Beyazıt İş Merkezi, Karaköy Kemeraltı İş Hanı, Çapa Tıp İş Merkezi, Kumkapı Çarşı Hanı, Kadıköy Söğütlü, Beşiktaş Çarşı, Mecidiyeköy Kule, Taksim Sıraselviler; 7'si yarımadada). Bir binada birden çok mekân var: **kat sayısı binanın dışarıdan görünen yüksekliğiyle aynı**.
- **Giriş holü:** mermer zemin, posta kutuları, "Aidat ödemeyenler" listesi, kat panosu (hangi katta kim var), kapıcı Hasan Efendi, asansör ve mermer merdiven. Bazı günler girişe koli yığılmış (E: kaldırt).
- **Katlar:** diş kliniği (bekleme salonu, sekreter, buzlu cam arkasında diş ünitesi), hukuk bürosu (kitaplık, dosya dolapları, müvekkil), etüt merkezi/dershane ("YKS'ye N gün", tahtada deneme, akşam sınıf dolu; E ile deneme sorusu çöz), mali müşavir (klasör rafı, çay ocağı, ayın 20-26'sı beyanname telaşı), sigorta/emlak ofisi, konfeksiyon atölyesi (8 dikiş makinesi, "Teslim: dün"); en üstte konut katları (iki daire kapısı, ayakkabılık; zile bas → komşu tepkileri). Ofisler mesai dışında kapalı ve boş.
- **Asansör ve merdiven:** asansör anında (bazen esprili asansör anları), merdiven her kat için 1 dakika + çıkarken enerji. Asansörün periyodik kontrol etiketi var (yeşil/mavi/sarı/kırmızı); kırmızıysa **mühürleyebilirsin** → 3 gün herkes merdiven.
- **Sokakta:** kapının yanında kat panosu, cephede her ticari katın hizasında renkli kat tabelası ("DT. ... DİŞ KLİNİĞİ · 2. KAT"), ilk ticari katta cepheye dik ışıklı dikey tabela. Zabıta denetimleri: kat panosu/tabela ruhsatı, ofis denetimi (tür başına ayrı kusurlar), asansör etiketi, girişteki koliler.
- **Test:** hafta içi 10.00-17.00 arası yarımadada Mahmutpaşa İş Hanı ya da Aksaray Ticaret Merkezi'ne gir; kat panosunu oku, asansörde E ile bir kata çık, kapıya (asansör önü) dönüp E ile başka kata geç. Dışarıda binaya bakıp kat tabelalarının pencere hizasında durduğunu kontrol et.
- **Riskler:** kat tabelaları cepheye 5 cm önde; bina cephesi kapıdan farklı uzaklıktaysa havada/gömülü görünebilir (eczane E levhasıyla aynı yerleşim). Kat değişiminde oda yeniden kurulur (kısa takılma olabilir).
- **Kapatma:** `world3d/ic_sablon/ic_temel3d.gd` → TURLER'deki `"ishani"` satırını sil (binalara eskisi gibi girilemez, tabelalar kalkar).

## v182 — 03.12.2026 (test bekliyor)
- **Eczaneler ve nöbetçi eczane sistemi (D4).** 11 yeni eczane (Şifa, Laleli, Beyazıt, Vefa, Balat, Kumkapı, Samatya, Karaköy, Kadıköy, Beşiktaş, Taksim; 8'i yarımadada) + eski Hastane ve Cihangir eczaneleri. Her birinin cephesinden sokağa uzanan, gece yanan yeşil **"E"** levhası var.
- **İçeride:** iki duvar boyunca rengârenk ilaç/kozmetik rafları, çekmeceli ilaç dolabı, tezgâh + reçete ekranı, eczacı ve kalfa, sırada bekleyen müşteriler, ortada "Güneş kremi 2 al 1 öde" standı, tansiyon köşesi (bazen bir amca oturuyor), baskül.
- **Nöbetçi eczane:** eczaneler 08.30-19.00 açık, Pazar kapalı; ama her gün eczanelerin yaklaşık üçte biri **nöbetçi** ve 24 saat açık (her gün değişir). Kapalı bir eczanenin kapısında E → camdaki listeden **en yakın nöbetçinin adı, uzaklığı ve yönü** ("Vefa Eczanesi, 420 m kuzeybatı"). Tezgâhta da "bugünkü nöbetçiler" sorulabilir.
- **E ile:** kolonya (eczacı eline döker), mendil, güneş kremi; tansiyon ölçtürme ve baskül (esprili sonuçlar); zabıta denetimi (kaldırıma taşan güneş kremi standı).
- **Test:** akşam 21.00'de yarımadada bir eczanenin kapısına git (ör. Beyazıt Eczanesi), E ile en yakın nöbetçiyi öğren, oraya yürü ve gece içeri gir.
- **Riskler:** düşük; nöbet sırası herkes için aynı formülle hesaplanır. Haritada nöbetçi işareti henüz yok (sıradaki iş olarak yazıldı).
- **Kapatma:** `world3d/ic_sablon/ic_temel3d.gd` → TURLER'deki `"eczane"` satırını sil; tüm yeni türler için `IC_ENABLED = false`.

## v181 — 03.12.2026 (test bekliyor)
- **Saate göre renk derecelendirme (grafik turu, D-GRAFİK e).** Görüntünün renk karakteri gün boyu değişiyor: şafakta şeftali ışık + mor gölge, öğlen nötr ve berrak, altın saatte (17.30-19.00) turuncu ışık + mor-mavi gölgeler, gece sodyum lamba turuncusu + lacivert gölgeler (sinematik gece İstanbul'u), yağmurda soğuk ve soluk.
- Parlaklık değişmiyor, yalnız renk tonu; etki bilerek hafif (ekran görüntüsünü yan yana koyunca fark edilir, oynarken "hava" olarak hissedilir).
- **Test:** Esc → G ile kalite Orta ya da Yüksek olsun; saati 12.00, 18.00 ve 23.00'e getirip (uyku/bekle) aynı sokağa bak.
- **Ayar:** çok hafif/çok güçlü gelirse `world3d/renk_derece3d.gd` → `GUC_CARPAN` (0.5 hafif, 1.5 sinematik).
- **Kapatma:** `world3d/renk_derece3d.gd` → `ENABLED = false` (görüntü v180 ile birebir aynı). Risk: çok düşük (yalnız son görüntü işleme katmanı).

## v180 — 03.12.2026 (test bekliyor)
- **Spor salonları (D3).** 9 yeni salon (Demir Fitness, FormAl Spor Merkezi, Kasımpaşa Gym, Vefa Gym, Kumkapı Gym...; 4'ü yarımadada). Her gün 06.00-24.00 açık. Kapının önünde kaldırıma taşmış sarı "Kayıtlar başladı %50" tabelası (zabıtanın klasik işgal konusu; çarpışması var).
- **İçeride:** resepsiyon + turnike + renkli içecek dolabı, cama bakan 4 koşu bandı ve tavanda müzik kanalı açık TV, boydan boya ayna duvarı ve dambıl rafı, bench press, squat kafesi, kablo istasyonu, soyunma odası kapısı, hoparlörler, "BUGÜN BACAK GÜNÜ" levhası, siyah kauçuk zemin, sarı-siyah şerit, tavanda mor neon.
- **Saate göre kalabalık:** sabah bantlarda emekliler (biri telefonda "Yürüyorum işte"), öğlen beyaz yakalılar, akşam 18-22 tıklım tıklım; aynada dambıl çalışanlar, aynaya selfie çeken genç, bench'in yanında sohbet eden "hep aynı aleti kullanan abi"; antrenör aletlerin arasında dolaşıp durur.
- **Antrenman = ritim mini oyunu:** resepsiyondan günlük giriş (150 ₺) ya da aylık üyelik (1.200 ₺) al; bir aletin yanında E → ekranda "ŞİMDİ!" yazdığı anda E'ye bas (8 tekrar). Erken basarsan o tekrar yanar. İyi ritim daha az enerji harcatır ve "form" kazandırır. Resepsiyonda protein shake ve zabıta denetimi (gündüz kaldırım tabelası, gece 22'den sonra yüksek müzik şikâyeti).
- **Test:** akşam 19.00 civarı yarımadada Vefa Gym ya da Kumkapı Gym'e gir; resepsiyondan giriş al, koşu bandının yanında E ve ritmi tut.
- **Riskler:** ritim penceresi (±0.22 sn) kare hızına bağlı değil ama yavaş bilgisayarda dar gelebilir (`spor_ici3d.gd` → `PENCERE`). Koşu bandındakiler yürüyüş pozunda.
- **Kapatma:** `world3d/ic_sablon/ic_temel3d.gd` → TURLER'deki `"spor"` satırını sil; tüm yeni türler için `IC_ENABLED = false`.

## v179 — 03.12.2026 (test bekliyor)
- **Okullara girilebiliyor (D2).** Mevcut 5 okul (Çapa, Kasımpaşa, Moda lisesi, Tarlabaşı Ortaokulu, Yeldeğirmeni İlkokulu) ve 8 yeni kurgusal okul (Süleymaniye, Balat, Samatya, Kumkapı, Beyazıt, Aksaray, Beşiktaş, Kadıköy; 6'sı yarımadada da var). Kapının yanında lacivert "T.C. ... OKULU" tabelası.
- **İçeride:** boydan boya koridor (gezi fotoğrafları panosu, "Sessiz olalım", kupa dolabı: "masa tenisi 3.lüğü", Öğretmenler Odası kapısı, düdüklü nöbetçi öğretmen), koridora açık kantin (tost makinesi, ayran dolabı, fiyat listesi, masalar) ve camlı duvarlı 6-B sınıfı (12 çift kişilik sıra, akıllı tahta ile yeşil tebeşir tahtası yan yana, öğretmen masası, pencere önünde saksılar).
- **Zil saatleri gerçek:** 08.30'da ders başlar, 40 dakika ders, 10 dakika teneffüs, 12.30-13.20 öğle arası, 15.40'ta son zil. Derste öğrenciler sıralarda (biri uyuyor, biri camdan bakıyor), öğretmen tahtada; zil çalınca koridor ve kantin dolar, bazıları koşturur; son zilden sonra okul boşalır. İçerideyken zil çalınca haber verir.
- **E ile:** kantinden tost/ayran/simit ("Tost bitti, ayran var"), kantin fiyat denetimi; nöbetçi öğretmenle okul önü denetimi (çiğköfteci-oyuncakçı 100 metre kuralı, kaldırımı kapatan servisler); derste öğretmenin yanında "zabıtalığı anlat" (günde bir, Vicdan +1, Amir +1). İlkokul/ortaokulda küçük öğrenciler, lisede gençler.
- **Test:** hafta içi 08.30-15.40 arası bir okula gir (yarımadada Çapa Lisesi ya da Süleymaniye İlkokulu), ders sırasında sınıfa gir, öğretmende E; saati teneffüse denk getir (ör. 09.10) ve koridorun dolmasını izle.
- **Riskler:** çocuk modelleri (yaya_afacan) sandalyede ayakları sarkık oturur; teneffüste öğrenciler kantin masalarının içinden geçebilir. Model sınırı 22.
- **Kapatma:** `world3d/ic_sablon/ic_temel3d.gd` → TURLER'deki `"okul"` satırını sil (okullar eskisi gibi girilemez olur); hepsini kapatmak için `IC_ENABLED = false`.

## v178 — 03.12.2026 (test bekliyor)
- **Bankalara girilebiliyor (D0 + D1).** İstanbul'a 15, Tarihi Yarımada'ya 8 yeni banka şubesi eklendi (Esnaf Bankası, Halkın Bankası, Boğaziçi Katılım, Lale Bank, Kumbara Bankası, Martı Bank, Çınar Katılım; parodi adlar). Eski "Hiç Bankası Eminönü Şubesi"ne de girilebiliyor.
- **İçeride:** camla ayrılmış Paramatik köşesi, kapıda güvenlik görevlisi, sıra numaratörü, iki sıra metal bekleme koltuğu, 4 vezne, tavandan sarkan kırmızı LED sıra ekranı ("A047 → 3"), camlı müdür odası, müşteri temsilcisi masası, su sebili, broşür standı, "*Şartlar geçerlidir" afişi.
- **Sıra gerçekten işliyor:** ekran ding'ledikçe oturan biri kalkıp söylenen vezneye yürüyor, işini görüp çıkıyor; kapıdan yeni müşteri girip boş koltuğa oturuyor. Sen de numara al; sıran gelince vezneye git: **kira havalesi** (ev kapısı kilidi buna bağlı), **kart borcunu kapatma / asgari ödeme** (kart borcu artık ödenebiliyor!), kapıdaki simitçinin ruhsat harcını yatırma. Numaratör bazen seni atlar.
- **Saat ve gün:** 09.00-17.00, hafta sonu kapalı. Öğle arası iki vezne kapalı ve salon dolu; ayın 17'si emekli maaş günü (tıklım tıklım). Kapalıyken kapıda E → dışarıdaki Paramatik 7/24 çalışır. Her bankanın kapısının yanında sokakta kurum renginde bir ATM var.
- **Zabıta işi:** güvenlikle kapı önü ve ATM çevresi denetimi (ATM önüne park eden araç, kapıda mendilci); temsilciden kart aidatı iadesi istemek (bir kez, şansına).
- **Test:** saat 09-17 arası bir hafta içi günü bankaya git (ör. Eminönü'ndeki Hiç Bankası ya da haritada M ile yeni şubeler), içeri gir, numaratörde E, koltukların yanında bekle ya da numaratörde tekrar E (zaman atla), sıran gelince vezneye git. Akşam gidip kapıdaki Paramatik'i dene.
- **Riskler:** yeni iç mekân tabanı mevcut mekânların (kahvehane, lokanta, çay bahçesi) alt sınıfı olarak bağlandı; onların davranışı değişmemeli. Model sayısı en çok 22. Dış ATM cephe hizasını tahmin ediyor (bazı köşelerde binaya gömülebilir ya da kaldırımda kalabilir).
- **Kapatma:** `world3d/ic_sablon/ic_temel3d.gd` → `IC_ENABLED = false` (bankalara girilmez, ATM'ler kurulmaz; diğer mekânlar aynen çalışır). Tamamen geri almak için `world3d/world3d.gd` içinde `mekan = preload(...)` satırını `cay_bahcesi3d.gd`'ye döndür.

## v177 — 03.12.2026 (test bekliyor)
- **Kullanıcı hatası: simge yapıların yerinde düz, içinden geçilemeyen boşluk (yarımada).** Kök neden: harita üreticisi her büyük simge mekânına 20-45 m'lik "geçilmez simge karosu" dairesi koyuyordu; 3D modeli olmayanlarda (Sultanahmet Meydanı, Beyazıt Meydanı, Karaköy Meydanı, Kapalıçarşı) daire bomboş kalıyordu, camilerde ve Galata Kulesi'nde de model daireden küçük olduğu için çevresinde görünmez bir duvar halkası oluşuyordu.
- Artık bu daireler yürünebilir meydan. Camilerin, kulenin, sarayın, garın duvarı yine katı (v166 sistemi modelin kendi parçalarından çarpışma kuruyor), yani yapının içinden geçilmez ama çevresinde boş görünmez duvar yok.
- Kapalıçarşı mekân noktası çarşının yanındaki sokağa taşındı.
- **Bilinen eksik:** yapıların ölçüsü ve biçimi hâlâ gerçeğe oturmuyor (Sultanahmet Camii modeli ~20 m, gerçeği ~64 m). Bunun için kullanıcının Gemini referans görselleri bekleniyor (K2).
- **Test:** yarımadada Sultanahmet Meydanı, Ayasofya ve Galata Kulesi'nin çevresinde yürü: görünmez duvara çarpmamalısın, yapının kendisine çarpmalısın.
- **Kapatma:** `tools/osm_bolge.py` → `SIMGE_KARO = True` ve `python3 tools/osm_bolge.py`. Risk: düşük. Eski İstanbul haritası değişmedi (Mısır Çarşısı tabanı orada simge karosuna bağlı).

## v176 — 03.12.2026 (test bekliyor)
- **Yarımadada Haliç iskeleleri doğru yerde:** Yemiş, Kasımpaşa ve Balat'ın ahşap köşklü küçük iskeleleri eski haritanın koordinatlarını taşıyordu (yarımadada karada, alakasız yerlerde çıkıyordu). Artık her biri gerçek kıyıda, köşk ve duba suyun üstünde.
- **Haliç Hattı: Kasımpaşa–Balat:** yarımadanın ilk vapur hattı. İskelede bekle, Haliç vapuru yanaşınca bin; yolculukta Haliç'e özgü güverte anları (Balat'ın renkli evleri, durgun su). Ücret eski haritadaki gibi.
- Yemiş İskelesi iki köprü arasındaki havzada tek kaldığı için hattı yok (vapur köprü altından geçemiyor, eski haritadaki kural).
- **Test:** yarımadada Balat İskelesi'ne git (haritada M), köşkün sudan taştığını gör, vapuru bekle ve Kasımpaşa'ya geç; Yemiş İskelesi'nde köşkün yanında kuruyemiş tezgâhları olmalı.
- **Kapatma:** `tools/vapur_rota.py` içinde `'yarimada'` hattını silip `python3 tools/osm_bolge.py` → hat kalkar. Haliç köşkleri için `world3d/halic_iskele3d.gd` → `ENABLED = false`. Risk: düşük (Haliç sistemi eski haritada test edildi; yalnız veri eklendi).

## v175 — 03.12.2026 (test bekliyor)
- **Simge yapıların içine giren binalar kaldırıldı:** Topkapı Sarayı, Aksaray Valide Sultan Camii, Dolmabahçe Sarayı, Adana Garı (16 karo!), Bodrum Kalesi, Hıdırlık Kulesi ve birkaç vapur iskelesinin içinden apartman çıkıyordu; o karolar artık meydan (5 bölgede toplam 59+25 karo).
- **Yarımadada kıyı mantığı:** Balat, Kasımpaşa, Kabataş iskeleleri ve Samatya Sahil Çay Bahçesi, "Sahil Yolu" benzinliği artık gerçekten suyun kenarında (önceden 100-300 m içerideydi). Anadolu yakasına ait "Fenerbahçe Parkı" Balat'tan kaldırıldı; harita kenarında yarısı kilitli şeritte kalan 3 cami çıkarıldı.
- **Kapalıçarşı'ya girilebiliyor:** yarımadada çarşı, han bloğunun ortasında kapalı kalmıştı; Beyazıt tarafından çarşı kapısına iki karoluk geçit açıldı.
- Yeni geliştirici aracı `tools/harita_denetim.py`: her oturum haritayı tarıyor (simge–bina çakışması, ulaşılamayan mekân, kıyıdan uzak iskele, kopuk cadde...). Bu sürümde yarımada **0 hata**; eski İstanbul haritasında 13 hata kaldı (5 ulaşılamayan mekân, 8 kıyıdan uzak sahil/iskele) → YAPILACAKLAR'a yazıldı.
- **Test:** Adana Garı ve Topkapı Sarayı çevresinde dolaş: yapının içinden apartman çatısı çıkmamalı. Yarımadada Balat İskelesi'ne git: iskele binası suyun kenarında olmalı. Kapalıçarşı'ya yürü.
- **Kapatma:** yalnız harita verisi değişti; geri almak için ilgili `tiles.png` dosyasını GitHub Desktop'ta v174'e döndür (History → dosyaya sağ tık). Risk: düşük.

## v174 — 03.12.2026 (test bekliyor)
- **Tarihi Yarımada'nın yedi tepesi:** deneme bölgesi artık dümdüz değil. Gerçek rakımlara yakın: Sultanahmet–Ayasofya ~35 m, Beyazıt ~53 m, Fatih ~60 m, Edirnekapı (Mihrimah) ~69 m; Aksaray, Unkapanı ve Kasımpaşa vadide, Eminönü–Karaköy kıyıda deniz seviyesinde.
- Camiler tepelerin üstünde: Haliç'ten ya da Galata Köprüsü'nden bakınca Süleymaniye, Fatih, Yavuz Selim siluetinin basamak basamak yükseldiğini görmelisin. Galata Kulesi kendi tepesinde, Cihangir sırtı Kabataş'a iniyor.
- Dik yaya sokaklarında **merdivenli sokaklar** (312 karo), yokuşta yürüme/araç hızı değişir (eski haritadaki gibi). Simge yapıların çevresi düz teras.
- Fıskiye ve küçük havuzlar (Sultanahmet, Gülhane) haritada çim/meydan oldu: arazide deniz seviyesine çukur açıyorlardı.
- **Test:** yarımadada Eminönü'nden Süleymaniye'ye, Aksaray'dan Fatih'e yürü/sür; Galata Köprüsü'nden yarımadaya bak. Havada kalan bina, yoldan kopuk kaldırım ya da bina tabanında boşluk görürsen F6 ile kaydet.
- **Kapatma:** `data/yarimada/height.png` dosyasını silersen bölge eski düz haline döner (diğer şehirlerin tepeleri etkilenmez); tüm arazi için `world3d/terrain3d.gd` → `ENABLED = false`. Risk: orta-düşük (arazi sistemi İstanbul'da test edildi; yarımadada yoğun OSM sokak ağıyla ilk kez).

## v173 — 03.12.2026 (test bekliyor)
- **Tarihi Yarımada'da gerçekçi ada dokusu (K5):** büyük bina adaları artık içi dolu tek blok değil; sokaktan ~18 m içerisi **ağaçlı arka bahçe / iç avlu**. Yukarıdan (F7 hayalet) bakınca Fatih–Aksaray adalarının ortasında yeşil avlular görünür, binaların avluya bakan arka cepheleri pencereli ve balkonlu.
- **Parseller yola dönük:** binalar artık 3×3 karoluk ızgarayla bölünmüyor; her bina cephesi sokağa bakan 12-18 m'lik şerit, arkaya doğru uzanıyor. Köşelerde L biçimli köşe binası oluşuyor; aynı binanın tüm parçaları aynı kat ve renkte → sokak boyunca bina bina değişen siluet.
- Kavşaklarda kalan 1-2 karoluk "kule bina" kırıntıları (yolların arasında sıkışmış 6 m'lik apartmanlar) kaldırıldı, yerine kaldırım/meydan.
- Başlık ekranında "Harita verisi © OpenStreetMap katkıcıları (ODbL)" künyesi.
- **Test:** Sirkeci Garı → E → yarımada. Aksaray/Laleli'de F7 ile 60-80 m'ye çık, ada içlerine bak; sokakta yürürken bina yüksekliklerinin şerit şerit değiştiğine bak. Kapalıçarşı çevresi bilerek dolu (han dokusu).
- **Kapatma:** `tools/osm_bolge.py` içinde `AVLU = False`, `PARSEL = False` → `python3 tools/osm_bolge.py` ile v172 haritası geri gelir. Risk: düşük (yalnız harita verisi değişti, oyun kodu değişmedi). Hayalet modunda T ile bir adanın üstünde inersen avluya inebilirsin (çıkışı yok); F7 → başka yere in.

## v172 — 02.12.2026 (test bekliyor)
- **Gerçek ölçekli Tarihi Yarımada (deneme bölgesi):** Sirkeci Garı'nda şehirler arası menüsünde (E) yeni seçenek: **"Tarihi Yarımada (gerçek ölçek, deneme)"** — ücretsiz, 10 dakika. Harita OpenStreetMap'ten: gerçek kıyı çizgisi, gerçek cadde ve sokak ağı (ara sokaklar, merdivenli yollar dahil), parklar, mezarlıklar, spor sahaları, Galata ve Atatürk köprüleri, gerçek T1 tramvay güzergâhı.
- Alan: Samatya–Yedikule'den Sarayburnu'na, Haliç kıyısı ve karşıda Karaköy–Galata–Kabataş (6,6 × 4,5 km, 1 karo = 6 m, eski haritadan daha gerçekçi ölçek).
- Simge yapılar gerçek yerinde (Ayasofya, Sultanahmet, Topkapı, Süleymaniye, Yeni Cami, Mısır Çarşısı, Kapalıçarşı, Galata Kulesi, Sirkeci Garı...), ayrıca OSM'deki 17 büyük cami (Fatih, Laleli, Şehzade, Rüstem Paşa...) otomatik eklendi → gerçek yarımada silueti. İstanbul'un bu semtlerdeki 194 mekânı taşındı; T1 durakları rayın üstünde.
- Ana caddelerde trafik gerçek yol çizgisinde; **tek yönlü yollar artık tek yönde akıyor** (yeni: `world/vehicles.gd` `TEK_YON_ENABLED`).
- Dönmek için Sirkeci Garı'nda yine şehirler arası menüsü → İstanbul.
- **Test:** Sirkeci Garı'na git, E → yarımadaya geç; Sultanahmet, Eminönü, Kapalıçarşı çevresinde yürü, araçla ana caddelerde dolaş, T1'e bin. Haritayı (M) aç: gerçek İstanbul gibi görünmeli.
- **Bilinen eksikler (deneme):** görevler ve telefon ihbarları bu bölgede çalışmaz, evin yok (uyku/kayıt İstanbul'da), arazi düz (7 tepe sonraki iş), vapur/metro yok, binalar hâlâ eski bina üreticisinden (parsel ~18 m).
- **Kapatma:** bölgeyi gizlemek için `data/regions.json` içinde `yarimada` girdisinde `"acik": false`; tek yön akışı için `world/vehicles.gd` → `TEK_YON_ENABLED = false`. Risk: orta (yeni harita ilk kez Godot'ta açılıyor; sorun olursa İstanbul'a dönüş menüsü çalışır).
- Harita verisi © OpenStreetMap katkıcıları (ODbL). Üretici: `tools/osm_bolge.py`.

## v171 — 02.12.2026 (test bekliyor)
- **Grafik katmanı (`world3d/grafik_ek3d.gd`):** Orta ve Yüksek kalitede son görüntü işleme: hafif vinyet (kenarlar koyu), ince film greni, lens kenarında renk sapması, yumuşak S eğrisi (daha sinematik kontrast). Gece vinyet biraz güçlenir, yağmurda biraz koyulur.
- **Hava perspektifi:** uzaktaki binalar mavimsi sisle eriyor (derinlik hissi) — Orta ve Yüksek.
- **Yüksek kalite (Esc → G):** SSIL (ışığın yüzeylerden sekmesi, köşeler daha doğal) + hacimsel sis ve güneş ışınları (alçak güneşte, sabah ve akşam belirgin).
- **Test:** Esc → G ile Düşük/Orta/Yüksek arasında dolaş; Yüksek'te FPS'e bak (F3). Akşam güneş alçalırken ışın demetleri görünmeli.
- **Kapatma:** `world3d/grafik_ek3d.gd` → `ENABLED = false` (hepsi kapanır); yalnız ağır efektler (SSIL + hacimsel sis, FPS düşürürse): `AGIR = false`. Riskler: Yüksek'te FPS düşüşü; post katmanı Godot'ta ilk kez deneniyor (ekran siyah/bozuksa ENABLED=false).

## v170 — 02.12.2026 (test bekliyor)
- **Gülhane çay bahçesi artık deniz görmüyor** (kullanıcı hatası: parkın içinde Boğaz, vapur ve martı vardı). Neden: tek bir bahçe şablonu vardı, her çay bahçesine deniz + karşı kıyı + vapur + martı ekliyordu.
- Deniz yalnız gerçekten kıyıdaki bahçelerde kaldı (Samatya Sahil, Moda, Kadıköy, Beşiktaş, Cihangir). **Gülhane, Güvercin (Yeni Cami meydanı)** gibi diğerlerinde korkuluğun ötesi: çim, ağaçlar, park yolu, bank ve lambalar, uzakta mahalle apartmanları ve cami silueti.
- Park bahçesinde vapur/martı/Boğaz geçen replikler ve manzara metinleri değişti ("Park manzarası", güvercinler, tavla zarları).
- **Test:** Gülhane Çay Bahçesi'ne gir, çite doğru yürü: çim ve ağaç görmelisin, su yok; Moda Çay Bahçesi'nde deniz eskisi gibi.
- **Kapatma:** `world3d/cay_bahcesi3d.gd` içinde `DENIZLI_AD` listesine mekân adının bir parçasını eklersen o bahçe yine deniz görür. Riskler: düşük.

## v169 — 02.12.2026 (test bekliyor)
- **F6: ekran görüntüsü (P6b):** hem normal oyunda hem hayalet modunda F6'ya basınca o anki görüntü `tarama` klasörüne kaydedilir (dosya adında gün, saat ve harita konumu var); ekranda tam yolu yazar.
- Amaç: hayalet moduyla semt semt gezerken bozuk gördüğün yerleri (havada nesne, yol kopukluğu, bina içine giren araç) kaydetmek; dosya adındaki konumla oraya doğrudan dönülebilir.
- Windows'ta klasör genelde `%APPDATA%\Godot\app_userdata\Zabita Simulatoru 3D v169\tarama` (sürüm adı proje adıyla değişir).
- **Test:** F6'ya bas, çıkan yazıdaki klasörü aç, PNG'yi kontrol et. Hayalette (F7) de dene.
- **Kapatma:** `world3d/hayalet3d.gd` → `ENABLED = false` (F6 ve F7 birlikte kapanır). Riskler: çok düşük.

## v168 — 02.12.2026 (test bekliyor)
- **F7: Hayalet (gezgin) modu (P6):** kamera serbestçe uçar — WASD bakılan yöne, Space yükselir, Ctrl alçalır, Shift 4 kat hızlı, fare tekerleği hızı artırıp azaltır, fareyle bakılır. Binaların ve duvarların içinden geçer; şehir uçtuğun yere göre yüklenir.
- Oyun duraklamaz (trafik, saat, yayalar akar); karakterin olduğu yerde bekler, görev/itibar/kayıt etkilenmez. **F7** ile çıkınca kamera karakterin arkasına döner.
- **T: buraya in** — kameranın altındaki en yakın yürünebilir noktaya ışınlanırsın (hızlı yolculuk; araçta/scooterda değilken).
- Ekranın altında hız ve yükseklik yazar. Toplu taşıma/taksi yolculuğunda, mekân/çarşı içinde ve üst geçitte açılmaz.
- **Test:** sokakta F7 → Space ile 60-80 m'ye çık, Shift+W ile Boğaz'a uç, tekerlekle hız dene; bir meydanın üstünde T'ye bas (oraya inmelisin); başka yerde F7 (karakterin eski yerine dönmeli). Haritayı tararken gördüğün bozuklukların (havada nesne, üst üste bina, yol kopukluğu) ekran görüntüsünü at → P7 listesine girer.
- **Kapatma:** `world3d/hayalet3d.gd` → `ENABLED = false`. Riskler: düşük; F7 hiçbir şey yapmıyorsa başka bir panel açık olabilir (Esc ile kapat).

## v167 — 02.12.2026 (test bekliyor)
- **Kamera artık caminin, sarayın, garın içine girmiyor (P1b):** oyuncu bir caminin ya da Galata Kulesi'nin dibinde dolaşırken kamera duvarın içine dalmak yerine öne yaklaşıyor (apartmanlarda olduğu gibi). Sinematik kamera (C) ve omuz kamerası da aynı bilgiyi kullanıyor.
- **Yayalar simge yapıların duvarından geçmiyor:** kalabalık caminin/sarayın içinde doğmuyor, yürürken duvara gelince dönüyor. İçinde kalmış biri varsa dışarı çıkabiliyor.
- Kök neden v166 ile aynı: bu yapılar karo verisinde "bina" değildi. v166'da kurulan katı kapsüllere artık yükseklik de yazılıyor; kamera ve yaya yürüyüşü bunlara bakıyor.
- **Test:** Yeni Camii / Sultanahmet önünde kamerayı fareyle caminin arkasına çevir: kamera duvara yaklaşıp durmalı. Camii avlusu önündeki kalabalığı izle: duvardan geçen yaya olmamalı.
- **Kapatma:** `world3d/yapi_carpisma.gd` → `ENABLED = false` (v166 ile birlikte kapanır). Riskler: düşük; kamera bir yapının yanında sürekli "zıplıyorsa" ekran görüntüsü at.

## v166 — 02.12.2026 (test bekliyor)
- **Camilerin, sarayların, garların içinden artık geçilmiyor (P1):** Nusretiye, Yeni Camii, Süleymaniye gibi camiler (avlu duvarı ve minare dipleri dahil), Topkapı ve Dolmabahçe Sarayı, Sirkeci/Haydarpaşa/Adana Garı, Galata ve Hıdırlık Kulesi, saat kuleleri, Bodrum Kalesi, yel değirmenleri ve anıtlar artık duvar gibi davranıyor — yürürken, scooterda ve arabayla.
- Kök neden: şehir binaları karo karo çiziliyor ve karo zaten "bina" olduğu için çarpışma doğruydu; ama simge yapılar mekân noktasının çevresine metre ölçüsüyle kuruluyor, altlarındaki karo çoğu zaman sokak/meydan. Çarpışma yalnız karoya baktığı için içlerinden geçiliyordu. Artık her yapının yere değen parçaları kuruldukları anda ölçülüp katı engele çevriliyor.
- Vapur iskele binaları bilerek geçilebilir kaldı (vapura biniş). Yapı, mekâna etkileşim mesafesinden ulaşmayı engelleyecekse o yapı katı yapılmaz (görev kilitlenmesin).
- Yeni araç: `python3 tools/carpisma_denetim.py --bolge hepsi` — simge yapıların altındaki yürünebilir karo oranını ve kapsanıp kapsanmadığını raporlar (4 bölge, 35 yapı; açık 0).
- **Test:** Eminönü'nde Yeni Camii'ye, Karaköy-Tophane'de Nusretiye Camii'ye, Sirkeci Garı'na yürü ve arabayla çarp; duvarda durmalısın. Caminin önünde E ile etkileşim hâlâ çalışmalı.
- **Kapatma:** `world3d/yapi_carpisma.gd` → `ENABLED = false`. Riskler: orta-düşük; bir görev noktası yapı duvarının ardında kalırsa (E çıkmıyorsa) ekran görüntüsü at, o mekân `skip()` listesine eklenir. Yayalar ve trafik hâlâ bu yapıların içinden geçebilir (P1b).

## v165 — 02.12.2026 (test bekliyor)
- **Beyaz Hat'a 6 yeni ihbar** (telefon, P → Beyaz Hat; ~2 oyun saatinde bir sıradaki gelir): *Kaldırımın Ortasında Scooter* (Martaş istasyonu), *Meydanda Kostümlü Fotoğrafçı* (pembe tavşan), *Okul Önünde Seyyar Dönerci* (lise kapısı, 07:30-17:00), *Maç Önü Korsan Forma* (stat önü), *Gece Yarısı Halı Saha* (20:00 sonrası), *Kule Kuyruğunda Karaborsa Bilet* (Galata Kulesi).
- Her birinde hedefte 3 kişi modeliyle bekliyor, kendi konuşması ve 3 seçenekli kararı var (tutanak / gönül alarak çözüm / mizahi yol); ödül ve Amir/vicdan/esnaf etkileri farklı.
- Saati uymayan ihbarda hedefe gidince "şu saatte gel" mesajı çıkar (ör. halı saha akşam).
- **Test:** İstanbul'da oyna, telefona ihbar düşünce kabul et; önceki 5 ihbarı bitirdiysen sıra bunlara gelir.
- **Kapatma:** yalnız veri; sorun çıkarsa `data/yan_gorevler.json` sonundaki 6 görev silinir; tüm telefon ihbarları için `systems/yan_gorev.gd` → `TELEFON_ENABLED = false`. Riskler: düşük.

## v164 — 02.12.2026 (test bekliyor)
- **Garson/çaycı artık masaların içinden geçmiyor:** kahvehane, lokanta, ocakbaşı, börekçi ve çay bahçesinde garson masa, sandalye, tezgâh ve ocağın etrafından dolaşarak yürüyor; yol açıksa yine dümdüz gidiyor.
- Konuşma başlayınca yanına gelirken de aynı şekilde masaların arasından geliyor; dönüşleri yumuşadı (ara noktada birden dönmüyor).
- Yol bulunamazsa (sıkışık köşe) eski düz yürüyüşe döner, takılıp kalmaz.
- **Test:** Kahvehanede çay söyle, garsonu izle (okey masasının çevresinden dolaşmalı); bir masaya otur, el kaldıran müşteriye gidişini izle.
- **Kapatma:** `world3d/garson_yol.gd` → `ENABLED = false`. Riskler: düşük; garson bir noktada ileri geri titrerse `PAY` (0.18) küçültülür.

## v163 — 02.12.2026 (test bekliyor)
- **Ahmet'in yeni modeli:** diğer kahramanlar gibi Ahmet de artık iskeletli modelle yürüyor: lacivert ceket, açık mavi gömlek, kemer + iki yanda kılıf, armalı kasket, telsiz, üç günlük sakal (konsept çizimdeki gibi). Kolları/bacakları gerçekten adım atıyor, masada oturunca da kendi modeli oturuyor (eskiden yedek zabıta).
- **Karşılaştırma:** Esc → **M** tuşu Ahmet'in modelini *yeni (iskeletli)* ↔ *eski* (Hunyuan zabita.glb) arasında değiştirir, anında görünür ve kaydedilir. Hangisini beğendiğini yaz; eskiyi seçersen varsayılan ona çevrilir.
- **Test:** Ahmet'le oyuna gir → yürü/koş → Esc, M, Esc → eski modelle karşılaştır; kahvehanede masaya otur.
- **Kapatma:** yalnız Ahmet için `world3d/kahraman_model.gd` → `AHMET_VARSAYILAN = false`; tüm kahraman modelleri için `ENABLED = false`. Riskler: düşük (model yoksa eski modele düşer).

## v162 — 02.12.2026 (test bekliyor)
- **Masada otururken konuşma:** mekânda masaya oturmuşken bir konuşma açılırsa garson masanın yanına gelir; sen konuşurken kamera garsonun omzunun üstünden **oturan** karakterine bakar (önceden gizli ayakta gövdenin boşluğuna bakıyordu).
- Otururken karakterin gövdesi döndürülmez (sandalyeden kaymaz).
- **Test:** Kahvehanede bir masaya otur (E) → masadayken menüden görev seçeneğini ya da sohbeti aç → kamera garsonla oturan karakterin arasında kessin.
- **Kapatma:** `world3d/mekan_sahne3d.gd` → `ENABLED = false`. Riskler: düşük.

## v161 — 02.12.2026 (test bekliyor)
- **Mekân içindeki konuşmalar da ara sahne gibi:** kahvehanede, lokantada, ocakbaşında ya da çay bahçesinde bir konuşma açılınca garson/çaycı yanına gelir, sana döner; ocakçı, usta, Köfteci Yavuz gibi esnaf konuşurken el kol hareketiyle anlatır, sen konuşurken dinler.
- Kamera oda içinde omuz üstü çekime geçer (duvarın dışına çıkmaz), konuşmacı değişince keser; konuşma bitince garson işine döner.
- Görev adımları (*Kaçak Bahis Büfesi*'nde ocakçıya soru, Yavuz'da öğle yemeği, Bodrum-Antalya-Adana kahvehaneleri) bununla daha sinematik.
- **Test:** Bölüm 1 *Kaçak Bahis Büfesi* görevinde en yakın kahvehaneye gir → tezgâhta E → "► Ocakçıya büfeyi sor (görev)" → çaycı yanına gelsin, kamera omzunun üstünden ona baksın.
- **Kapatma:** `world3d/mekan_sahne3d.gd` → `ENABLED = false`. Riskler: orta-düşük — masaya oturmuşken konuşma açılırsa ters çekim oyuncunun gizli gövdesine bakabilir; garson masaların içinden yürüyebilir.

## v160 — 02.12.2026 (test bekliyor)
- **Görev konuşmaları artık ara sahne gibi çekiliyor:** görev kişilerinin yanında (14 m) konuşma başlayınca kamera omuz üstü çekime geçer — kişi konuşurken senin omzunun üstünden ona, sen konuşurken onun omzunun üstünden sana bakar; konuşmacı değişince kamera keser (GTA ara sahnesi gibi). Konuşma bitince kamera eski yerine döner.
- Konuşma sırasında karakterin konuşan kişiye döner.
- Görev kişileri arasında görünen eski kahramanlar (Emre, Salih, Elif, Yusuf) artık kendi modelleriyle: Bodrum otogarında Emre, finalde Sirkeci Garı'nda dördü birden.
- **Test:** Bölüm 1 *Taksi ve Simit Arabası*'nda Sirkeci durağına yürü → olay konuşması başlayınca kamera Muammer'e, sonra Hayri'ye, sonra sana kessin; seçim yapınca normale dönsün.
- **Kapatma:** yalnız kamera için `world3d/gorev_kisi3d.gd` → `SAHNE = false`. Riskler: orta-düşük — kişi duvara yakın durursa omuz kamerası duvarın içine girebilir (ekran görüntüsü at, mesafe 1.5 m kısaltılır).

## v159 — 02.12.2026 (test bekliyor)
- **Her bölümün kahramanı artık kendisi gibi görünüyor:** Emre (Bölüm 2) gece montu ve dağınık saçla kasketsiz, Salih (Bodrum) açık mavi yazlık gömlek, bıyık ve güneş gözlüğüyle, Elif (Antalya) kadın zabıta üniformasıyla, Yusuf (Adana) koyu yeşil-lacivert ceket ve bıyıkla. Önceden hepsi Ahmet'in modeliyle geziyordu.
- Bu dört model iskeletli: yürürken kollar ve bacaklar gerçekten adım atıyor, koşunca tempo artıyor, dururken nefes alıp etrafa bakıyor.
- Mekânda masaya oturunca da o bölümün kahramanı oturuyor. Ahmet (Bölüm 1 ve final) eski modeliyle aynı.
- **Test:** Bölüm 2'ye geç (ya da kayıttan Emre'yle başla) → F5, karakterin montlu Emre olduğunu, yürürken bacaklarının hareket ettiğini gör; şehirler arası yolculukla Bodrum'a geçince Salih görünsün.
- **Kapatma:** `world3d/kahraman_model.gd` → `ENABLED = false` (herkes eski zabita.glb'ye döner). Riskler: orta-düşük — modelin yönü ters çıkarsa (karakter geri geri yürürse) `kur` içinde `n.rotation.y = PI` eklenir.

## v158 — 02.12.2026 (test bekliyor)
- **Amirler artık amirliğin önünde seni bekliyor:** Amir Rıza (gözlüklü, bıyıklı, göbekli), Amir Nermin, Amir Hülya, Amir Kenan (sakallı) ve Amir Selma kendi lacivert ceketli üniformalarıyla; yanlarında nöbetçi memur. Konuşma başlayınca amir sana dönüp el kol hareketiyle talimat veriyor.
- **Kadın zabıta modeli:** Elif artık kendi modeliyle görünüyor (Adana otogarında misafir, finalde Sirkeci Garı'nda); Antalya bölümünde mekânda masaya oturduğunda da kadın zabıta modeli oturuyor.
- 6 yeni iskeletli karakter modeli (her biri ~115 KB), karakter fabrikasından üretildi.
- **Test:** Yeni oyun → ilk görevde amirliğe yürü → 70 m'de Amir Rıza ve nöbetçi memuru gör, yaklaş; el sallasın, konuşmada el kol hareketi yapsın.
- **Kapatma:** kişiler için `world3d/gorev_kisi3d.gd` → `ENABLED = false`. Riskler: düşük — amirlik kapısı dar sokaktaysa kişiler duvara yakın durabilir.

## v157 — 02.12.2026 (test bekliyor)
- **Garson gün içinde de masaları topluyor:** kalktığın ya da boşalan masada kalan çay bardağı, fincan, tabak ve şiş tabağı bir dakikadan eskiyse garson/çaycı boş vaktinde masaya gidip hepsini topluyor ("Bardaklar mutfağa!", "Masa temiz, buyurun oturun!").
- Oturduğun masaya ve müşterisi olan masalara dokunmuyor; el kaldıran müşteri her zaman önce gelir.
- **Test:** Kahvehaneye gir, bir masaya otur (E), çay söyle, bardak masaya gelsin → kalk, bir dakika bekle → çaycı masaya gidip bardağı alsın.
- **Kapatma:** `world3d/mekan_masa.gd` → `TOPLA_ENABLED = false`. Riskler: düşük — garson kapı tarafındaki bir masaya giderken duvara sürtünebilir.

## v156 — 02.12.2026 (test bekliyor)
- **Bodrum, Antalya ve Adana görevleri de mekânların içinde geçiyor:** *Kaptan Cemil'in Turu*'nun sonunda Emekli Kaptanlar Kahvesi'nde kaptanlara Cemil'i soruyorsun; *Kaleiçi'nde Halı*'da Kalekapısı Kahvesi'nde Halıcı Mustafa'yla barış çayı; *Kuzen Geldi*'de misafirleri Kazancılar Kahvesi'ne götürüp Adana çayı (ve ezmesi) ısmarlıyorsun; *Duman*'da Kebapçı Mahmut'un Oğlu'nun içinde ustayla bacayı konuşuyorsun.
- **Dört görev artık süreli:** Barlar Sokağı gürültüsü (30 dk), sıcakta bayılmak üzere olan yün hırkalı teyze (15 dk), Düden falezindeki selfie kalabalığı (20 dk), Kazancılar'daki gözyaşı vakası (20 dk). Geç kalırsan kırmızı GÖREV BAŞARISIZ bandı, amir puanı −1, adım baştan.
- Mekân kapalıysa (ocakbaşı 11:00'den önce gibi) konuşma kepenk önünde oynar; görev kilitlenmez.
- **Test:** Bölüm 3'te *Kaptan Cemil'in Turu*'nu bitir → Emekli Kaptanlar Kahvesi'ne gir, tezgâhta E → "► Emekli kaptanlara Cemil'i sor (görev)". Bölüm 4'te *Yün Hırkalı Teyze*'yi al, HUD'da "[15 dk kaldı]" görünsün.
- **Kapatma:** süre ve mekân içi için `systems/gorev_cila.gd` → `ENABLED = false` (mekân adımı kapıda konuşmaya döner). Riskler: düşük — yalnız veri (missions.json) değişti; eski kayıtta bu görevlerin ödül adımındaysan bir kez mekân adımına düşebilirsin.

## v155 — 02.12.2026 (test bekliyor)
- **Görev kişileri canlandı:** yanlarına 7 m yaklaşınca sana dönüp el sallıyorlar, yakındayken başlarıyla seni izliyorlar.
- **Konuşan konuşuyor:** konuşma kutusunda adı yazan kişi sana dönüp iki eliyle anlatıyor, başını sallıyor; diğerleri dönüp seni dinliyor. Oturan/olta tutan kişiler yalnız başını çevirir.
- **24 ana görevde daha kişiler olay yerinde:** Nurten Hanım, Kumkapı'da meyhaneci yeğeni Cemil, Balıkçı Tahsin Abi, Saadet Teyze, iki taraftar, Barista Kaan, Taksim kalabalığı; Bodrum'da 'Kaptan' Cemil, Melek teyze, Necdet ve otogarda seni karşılayan Emre ile Ahmet; Antalya'da Halıcı Mustafa ile Klaus, Animatör Cengo, selfie kalabalığı, Anneanne Fatma; Adana'da Ciğerci yeğeni, Teyze Sevim, Ingrid, Halil Usta; finalde Sirkeci Garı'nda dört eski kahraman ve Köfteci Yavuz'daki veda yemeği kalabalığı.
- **Test:** Bölüm 1'de *Kumkapı* görevini al, hedefe yürü → 7 m'de Cemil el sallasın; konuşma başlayınca onun satırlarında elleri hareket etsin, Ahmet'in satırında dursun.
- **Kapatma:** yalnız canlılık için `world3d/gorev_kisi3d.gd` → `CANLI = false`; kişilerin hepsi için `ENABLED = false`. Riskler: düşük — baş dönüş yönü ters çıkarsa (kişi başını senden öteye çeviriyorsa) `_canlandir` içindeki `bas` işareti çevrilir.

## v154 — 02.12.2026 (test bekliyor)
- **Ana görevlerin kişileri de olay yerinde:** *Taksi ve Simit Arabası*'nda Taksici Muammer ile Simitçi Hayri Sirkeci durağında, *Kaçak Bahis Büfesi*'nde Büfeci Turan ve kuponcu amca, *Kafa Atma Ligi*'nde iki genç, *Kule Kuyruğu*'nda malını gösteren 'Biletçi' Cevat ve turistler, *Nostaljik Tramvay*'da Vatman Şükrü bekliyor (adları başlarının üstünde).
- Yan görev *Kahvehanede Muhbir*'de Kapalıçarşı'daki sahte saatçi ve saate bakan turist de artık orada.
- Kişiler hedefe varıp konuşma/olay sahnesi oynarken yerinde kalır, sahne bitince kalkar.
- **Test:** Taksi ve Simit Arabası görevinde Sirkeci taksi durağına yürü → 70 m'den iki kişiyi gör → yaklaş, olay konuşması başlasın.
- **Kapatma:** `world3d/gorev_kisi3d.gd` → `ENABLED = false`. Riskler: düşük — eski kutu yaya kalabalığıyla aynı noktaya düşebilirler.

## v153 — 02.12.2026 (test bekliyor)
- **Beyaz Hat görevlerinin kişileri artık sokakta duruyor:** hedefe 70 m yaklaşınca kaldırımda görev kişileri 3D karakter olarak belirir, başlarının üstünde sarı adları yazar — Rukiye teyze, İşletmeci Ferhat ve çayını yudumlayan amca (çay bahçesi), Yönetici Cevdet ile Saniye teyze (park; mama tepsisini getirince yine oradalar), Gülten hanım ile malını gösteren Pazarcı Necmi, Midyeci Rıza ile acele eden yolcu (iskele), Çorapçı Kemal ve çorap bakan genç (T1 durağı).
- Kişiler birbirine dönük, nefes alıp baş çevirerek duruyor; satıcılar elini uzatıp mal gösteriyor. Yanlarına gelince konuşma başlar.
- Yer, hedefin çevresinde yürünebilir ilk kaldırım noktası olarak seçilir (bina içine gömülmez); adım bitince ya da 90 m uzaklaşınca kalkarlar.
- **Test:** P → Beyaz Hat → bir ihbarı kabul et (ya da bekle) → hedefe yürü; 70 m'de kişileri ve adlarını gör, yaklaşıp konuşmayı başlat.
- **Kapatma:** `world3d/gorev_kisi3d.gd` → `ENABLED = false` (kişiler çıkmaz, görevler yine çalışır). Riskler: düşük — yokuşta ya da dar sokakta kişiler duvara yakın düşebilir; isim etiketi 25 m'den sonra görünmez.

## v152 — 02.12.2026 (test bekliyor)
- **Ana görevler artık GTA 4 gibi açılıp kapanıyor:** her görev başında ekranın ortasında mavi "BÖLÜM n · GÖREV" + başlık bandı, bitince altın sarısı **GÖREV TAMAMLANDI** bandı (art arda gelirse sırayla gösterilir).
- **Süreli ana görev adımları:** *Taksi ve Simit Arabası* (kaza yerine 20 dk), *Kaçak Bahis Büfesi* (kepenk inmeden 30 dk), *Kafa Atma Ligi* (25 dk), *Kule Kuyruğu* (30 dk). Hedef satırında "[12 dk kaldı]" sayar; süre dolarsa kırmızı **GÖREV BAŞARISIZ** bandı, Amir -1 ve adım baştan (bahis büfesinde kahvehaneden yeniden iz sürersin).
- **Ana görev mekânların içinde:** *Öğle Arası* ve *Kuzen Buluşması* artık Köfteci Yavuz'un içinde geçer (tezgâhta E → "► Yavuz'un masasına otur (görev)"). *Kaçak Bahis Büfesi* önce en yakın kahvehanede ocakçıyla konuşmayla başlar (yeni replikler).
- Mekân o saatte kapalıysa görev kilitlenmez: kapıya gelince "Mekân kapalı; kepengin önünde konuştunuz" der ve konuşma dışarıda oynar.
- **Test:** yeni oyun → Sicilin Başı bitince "Öğle Arası" bandını gör, Köfteci Yavuz'a gir, tezgâhta E. Süre için Taksi ve Simit Arabası'nda kaza yerine gitmeyip 20 dk bekle → başarısız bandı → tekrar git.
- **Kapatma:** `systems/gorev_cila.gd` → `ENABLED = false` (bant/süre kalkar; "mekan" adımları kapıya varınca dışarıda konuşma olarak oynar). Riskler: orta-düşük — eski kayıtta Öğle Arası / Kuzen Buluşması'nın son adımındaysan görev kendiliğinden tamamlanır (adım sayısı kısaldı); süreli adımın sayacı kayıttan yüklenince baştan başlar.

## v151 — 02.12.2026 (test bekliyor)
- **Telefonda yeni uygulama: Beyaz Hat (ilk sayfada ilk ikon).** Oyunda yaklaşık iki saatte bir (08:00-22:00 arası) "📱 Beyaz Hat: yeni ihbar" bildirimi gelir. Telefonu aç (P) → Beyaz Hat → **1 Kabul et** / **2 Reddet**. Kabul edince YAN GÖREV bandı çıkar, hedef haritada ve HUD'da görünür. Süren işi buradan **9** ile bırakabilirsin.
- **Beş yeni sokak görevi (mekân dışı, açık havada):** *Kaldırımda Çay Bahçesi* (masalar kaldırımı kapatmış; 45 dk), *Kedi Maması Krizi* (akşamüstü parkta yönetici ile kedici teyzeyi barıştır, fırından eski tepsi al, parka dönüp mama noktası kur), *Terazi Hilesi* (pazar 08-18 arası, terazisi "umut" tartan pazarcı), *İskelede Güneşte Midye* (buzsuz midye tezgâhı; 40 dk), *Rayda Çorap Tezgâhı* (T1 durağında raya tezgâh açan çorapçı; 30 dk). Her birinde seçimli cevaplar Amir/Esnaf/Vicdan'ı etkiler.
- **Mekân görevlerine ipucu:** Beyaz Hat'ta henüz yapılmamış mekân görevleri "İpucu: ..." olarak listelenir; seçince en yakın uygun kahvehane/lokanta/ocakbaşı/fırın haritada işaretlenir.
- Yer saatte kapalıysa (pazar akşam, park öğlen) yanına gidince ne zaman gelmen gerektiğini söyler; görev beklemeye devam eder.
- **Test:** yeni oyun aç, ~1 oyun saati dolaş (ya da uyuyup sabah 08:00'den sonra) → bildirim gelince P → Beyaz Hat → 1. Hedefe git, konuşmayı bitir, ödül bandını gör. Telefon simge sayacı da bekleyen ihbarı sayar.
- **Kapatma:** yalnız telefon ihbarı için `systems/yan_gorev.gd` → `TELEFON_ENABLED = false`; tüm yan görevler için `ENABLED = false` (Beyaz Hat ikonu da kalkar). Riskler: düşük-orta — telefon ana ekranında uygulamalar bir sıra kaydı (Başarımlar ikinci sayfaya geçti, 0 ile sayfa çevrilir); "yer" hedefi bölgedeki en yakın isim eşleşmesiyle bulunur, çok uzak düşebilir.

## v150 — 02.12.2026 (test bekliyor)
- **Yan görevler mekânlardan geliyor (GTA 4 usulü):** kahvehane, börekçi, ocakbaşı ve lokantada tezgâhta (ya da masada otururken) E menüsünün en üstünde "► İş: ..." çıkar. Seçince ekranın ortasında **YAN GÖREV** bandı belirir, ara sahne konuşması başlar (seçimli cevaplar Amir/Esnaf/Vicdan'ı etkiler).
- **Dört yan görev:** *Kahvehanede Muhbir* (Hüsnü amcanın ihbarıyla Kapalıçarşı'daki "Rolaks" saatçiye 35 dk içinde yetiş, sonra kahvehaneye dönüp haber ver), *Hijyen Baskını* (fırıncının ihbarı: 30 dk içinde en yakın lokantaya gir, mutfağa habersiz baskın), *Gramaj Operasyonu* (ocakbaşı ustası şikâyetçi: sabah 05:30-10:00 arası bir fırında simit tart), *Duman Şikâyeti* (lokantadaki Nermin teyze: akşam 19:00'dan sonra ocakbaşının davlumbazını denetle).
- **Hedef işareti ve süre:** yan görev sürerken üstteki hedef satırı ve haritadaki / 3D'deki hedef işareti yan görevi gösterir; süreli adımlarda "[23 dk kaldı]" sayar. Süre dolarsa kırmızı **GÖREV BAŞARISIZ** bandı; aynı işi ertesi gün yeniden isteyebilirsin. Bitince altın sarısı **YAN GÖREV TAMAMLANDI** + ödül (para, Amir/Esnaf).
- Ana görev zinciri etkilenmez; yan görev bitince hedef satırı ana göreve döner.
- **Test:** bir kahvehaneye gir, tezgâhta E → "► İş: Kahvehanede Muhbir" → konuşmayı bitir → hedef işaretini takip edip Kapalıçarşı'ya git (35 dk) → kahvehaneye dön, E → "► Hüsnü amcaya haber ver". Süre dolsun diye bekleyip başarısızlık bandını da gör.
- **Kapatma:** `systems/yan_gorev.gd` → `ENABLED = false` (menüde iş teklifi çıkmaz, hedef satırı ana göreve döner). Riskler: orta-düşük — yan görev sürerken ana görevin hedef satırı gizlenir (ana görev arka planda ilerlemeye devam eder); kayıttan yüklenince süreli adımın sayacı baştan başlar; yan görevler yalnız İstanbul'da, başka şehirdeyken bekler.

## v149 — 02.12.2026 (test bekliyor)
- **Masaya oturabiliyorsun:** kahvehane, lokanta, ocakbaşı, börekçi ve çay bahçesinde boş bir sandalyenin yanına gel, ekranda "Boş sandalye — E: otur" çıkar. E ile zabıta sandalyeye oturur (müşterilerle aynı oturma pozu). Otururken E = menü doğrudan masadan; "Çay söyle" dersen çaycı tepsiyle sandalyenin yanına gelir. Yürümeye başlayınca (W/A/S/D) kalkarsın. Otururken yavaşça dinlenirsin (enerji 70'e kadar yarım dakikada +1).
- **Sipariş masaya gerçekten geliyor:** çaycı sana ya da el kaldıran müşteriye servis edince masaya çay bardağı (tabağı, kaşığıyla) konur; otururken yemek seçersen tabak (lokanta/börekçi), ocakbaşında lavaşlı şiş tabağı + ayran, kahve falında lokumlu fincan, çay bahçesinde semaver gelir. Boş bardaklar masada birikir (koltuk başına en çok 3).
- **Kapanışta sandalyeler masaya:** kapanmaya 20 dk kala garson boş masaları tek tek dolaşıp sandalyeleri ters çevirip masaların üstüne koyar, o masadaki bardak/tabakları da toplar ("Paspas geliyor, ayaklar yukarı!"). Dolu masalara ve okey/tavla masalarına dokunmaz.
- **Test:** bir kahvehaneye gir, boş sandalyeye yaklaş → E: otur → E: çay söyle → çaycı gelip bardağı önüne koymalı, zabıta çay yudumlamalı; W ile kalk. Ocakbaşında otur, Adana söyle (tabak). Kahvehanede saat 23:40'ı bekle (sandalyeler masaya).
- **Kapatma:** `world3d/mekan_masa.gd` → `ENABLED = false` (sandalyeler eski toplu mesh'e döner; oturma, masaya servis, sandalye çevirme olmaz; v148 davranışı). Riskler: orta — oturan zabıta modeli `zabita_yedek` (eski yedek model, üniforma farklı görünebilir); ters sandalyenin sırtlığı masa kenarından sarkar, çok dar masada masa üstündeki sabit çay bardağıyla iç içe geçebilir; dört yanlı masalarda yalnız uzun kenardakiler çevrilir; sandalyeler artık gölge atmıyor.

## v148 — 02.12.2026 (test bekliyor)
- **Müşteriler garson çağırıyor:** kahvehane, lokanta, ocakbaşı, börekçi ve çay bahçesinde ara ara biri elini kaldırıp "Çaycı, bakar mısın!" der; garson masaya gider, siparişi alır, tezgâha dönüp tepsiyle geri getirir ("Buyur abi, afiyet olsun"). Senin siparişin her zaman önce gelir.
- **Tavla ve okey artık oynanıyor:** kahvehanede "Okey masasına dördüncü ol" → 4 tur boyunca soldakinin attığı / ortadaki taş / yerden kapalı taş arasından seç, aynı sayının dört rengini toplarsan "Okey!"; "Tavla at" (kahvehane ve çay bahçesi) → üç elden iki alan kazanır, zarlar Türkçe adlarıyla (şeş beş, düşeş, hep yek...), istersen zarı üfleyerek at. Kaybeden çayları ısmarlar.
- **Müdavimlik:** aynı mekâna farklı günlerde 3. gelişte patron "Her zamankinden mi?" der ve hesaplarda %10, 7. gelişte %20 indirim başlar (menüde fiyatlar indirimli yazar).
- **Kapanış:** kapanmaya 20 dk kala garson "Son siparişler!" der; kapanış saatinde nazikçe kapıya kadar geçirilirsin.
- Ocakbaşında ızgaradan davlumbaza duman, kahvehanede demlikten, çay bahçesinde semaverden buhar yükselir. Mekânlara yeni replikler eklendi (`data/mekan_lafi.json`).
- **Test:** bir kahvehaneye gir, 30 sn bekle (biri el kaldırıp garson gelmeli); tezgâhta E → okey / tavla; aynı mekâna üç farklı oyun gününde gir (indirim); ocakbaşında ızgaraya bak; kahvehanede 23:40'ı bekle.
- **Kapatma:** `world3d/mekan_yasam.gd` → `ENABLED = false` (v147 davranışı: tek satırlık okey/tavla sonucu, indirim/çağrı/kapanış/duman yok). Riskler: düşük-orta — garson masaya düz çizgide yürür, sandalyeye sürtünebilir; el kaldıran müşterinin kolu oturma pozuna göre biraz geride kalabilir (`el_poz` 2.6 rad); gece yarısı kapanan kahvehanede 00:00'da dışarı çıkarılırsın.

## v147 — 02.12.2026 (test bekliyor)
- **Çay bahçelerine girebiliyorsun (açık hava):** Moda, Beşiktaş, Kadıköy, Cihangir, Gülhane, Samatya ve Güvercin (Eminönü) çay bahçelerinin kapısında E → dökme demir kapıdan arnavut taşlı bahçeye girersin. Açık saat 07-24.
- **Bahçede:** beş koca çınar (benekli gövde, gölge yapan taç), asma çardağı ve üzüm salkımları, ahşap çay kulübesi (bakır semaver, tost makinesi, "TAZE ÇAY" levhası), ekose örtülü aile masaları, laptoplu öğrenciler, taburelerde yaşlı çiftler, tavla oynayan amcalar; çınarlar arasında ampul zincirleri ve fenerler (gece yanar), duvar dibinde begonvil ve sardunyalar.
- **Manzara:** taş korkuluğun ötesi Boğaz: karşı kıyıda yamaca dizilmiş evler (gece pencereleri yanar), cami silueti, servi ağaçları; denizde vapurlar geçer, bahçenin üstünde martılar döner.
- **Yaşayan bahçe:** çaycı tepsiyle masalar arasında dolaşır, simitçi ara ara bahçeye girip "Simiiit!" diye tur atar, üç kedi gezinir (bazen ayağına gelir). Kulübede E: çay (çaycı getirir), semaver, kaşarlı tost, kahve falı, tavla, **zabıta denetimi** (fiyat listesi / kaldırım işgali / bardak hijyeni). Simitçiye E: simit al ya da ruhsat sor; kediye E: sev; korkulukta E: manzaraya dal; müşteriye E: sohbet. Yağmurda bahçeye yağmur yağar.
- **Test:** haritada Moda Çay Bahçesi ya da Beşiktaş Çay Bahçesi'ne git, kapıda E. İçeride korkuluğa yürü (deniz tarafı), kulübeye yaklaş, simitçiyi bekle; akşam 19'dan sonra bir daha gir (ışıklar).
- **Kapatma:** `world3d/cay_bahcesi3d.gd` → `BAHCE_ENABLED = false` (çay bahçeleri kapıda eski çay menüsüne döner; diğer mekân içleri etkilenmez). Riskler: orta — bahçe sahnesi gerçek konumun 220 m üstünde kurulduğu için korkuluktan aşağı bakınca deniz düzlemi görünür, şehir görünmez (kasıtlı); deniz düzlemi 1200 m kamera menzilinde biter, ufukta sis rengiyle birleşmeyebilir; karşı kıyı sis yoğunsa çok soluk kalabilir (`_kiyi` noktalarını yakınlaştır); masa sandalye çarpışması kutu, çaycı/simitçi rotası çınarın kenarına sürtünebilir.

## v146 — 02.12.2026 (test bekliyor)
- **Mekânlara girebiliyorsun:** kıraathaneler/kahvehaneler, esnaf lokantaları, kebapçı-ocakbaşı-köfteciler ve börekçi/pideciler artık birer iç mekân. Kapıda HUD'da "E: içeri gir" yazar; kapalı saatte "Kapalı" (kahvehane 07-24, lokanta 07-22, ocakbaşı 11-02, börekçi 05-20).
- **Kahvehane:** L tezgâhta semaver ve demlik, arkada çaycı; sağda dört amcanın oynadığı okey masası, solda tavla, duvarda maç açık TV, "Hesap ödenmeden okey açılmaz" levhası. Garson tepsiyle masalar arasında dolaşır. Tezgâhta E: **çay söyle** (çaycı tepsiyle yanına yürüyüp getirir), **okeye dördüncü ol**, **tavla at**, gazete, maç gecesi maç izle.
- **Lokanta, ocakbaşı, börekçi:** benmari ve aşçı, kasada patron, ekose örtülü masalar; bakır davlumbazlı ızgarada iki usta, U tezgâhta taburede müşteriler; taş fırında fırıncı, camekânda börek tepsileri, sabah kuyruğu. Her birinin kendi menüsü (tabldot, veresiye defteri, acılı Adana, ustayla laf, sıcak tepsiyi bekle).
- **Zabıta işi:** her mekânda günde bir **denetim** (kahvehanede fiyat listesi/masada para, lokantada mutfak, ocakbaşında baca filtresi, fırında simit gramajı). Uyarı çıkarsa istatistiğe işlenir.
- Müşteriler saate göre dolup boşalır (lokanta öğlen, ocakbaşı akşam, fırın sabah); ara ara biri laf atar (başının üstünde balon). Müşterinin yanında E → sohbet.
- **Test:** Eminönü'nde Hasırcılar Kıraathanesi ya da Tahtakale Okey Salonu, Karaköy Börekçisi, Aksaray Kebapçısı, Ev Yemekleri Lokantası (Tarlabaşı) kapısına git, E → içeride dolaş, tezgâha yaklaşıp E; çıkmak için kapıya dönüp E.
- **Kapatma:** `world3d/mekan_ici3d.gd` → `ENABLED = false` (kapıda eskisi gibi yemek/çay menüsü açılır). Riskler: orta — oda yönü kapının hangi tarafının bina olduğuna bakılarak seçiliyor, bazı mekânlarda oda yolun üstüne taşabilir (içeride sorun yok, yalnız 2D'de); güneşli saatte içerisi loş görünürse lamba gücü `_process` içindeki `0.7 + 1.1 * nk`; oturan müşterinin kalçası sandalyede birkaç cm havada/gömük olabilir (kalça y 0.53); oda kapının 80 m altında kurulduğu için içeriden dışarı yalnız ışıklı cam olarak görünür.

## v145 — 02.12.2026 (test bekliyor)
- **Mısır Çarşısı'nın içi gerçek insanlarla dolu:** koridorda gezinen teyzeler, amcalar, gençler, turistler yakından artık iskeletli karakter modeli; yürürken adım atıp kol sallar, dükkân önünde durunca etrafa bakınır.
- **Tezgâh arkasında önlüklü esnaf:** baharatçılar ve köşedeki çaycı yakından model; mal gösterir gibi elini uzatır, ara ara el sallar ("Buyrun abla, bakmak bedava!" çağrıları zaten vardı, şimdi kim çağırdığını görüyorsun).
- Uzaktaki (30 m ötesi) kalabalık hafif kutu gövdeyle kalır; çarşıdan çıkınca modellerin hepsi bırakılır.
- **Test:** Eminönü'nde Mısır Çarşısı'nın taç kapısında E ile içeri gir, koridorda yürü; yakındaki insanlara ve tezgâh arkasına bak.
- **Kapatma:** `world3d/carsi_ici3d.gd` → `MODEL_ACIK = false` (çarşı içi eski kutu gövdelere döner). Riskler: düşük — esnafın modeli tezgâhın arkasında tezgâha biraz gömülü görünebilir; model sınırı 40 (yaya_model3d).

## v144 — 02.12.2026 (test bekliyor)
- **Rıhtımlar da canlandı:** Eminönü, Karaköy, Kadıköy, Üsküdar gibi kıyılarda rıhtım kenarındaki oltacılar artık gerçek model; Galata'dakiler gibi oltayı silkeler, balık çeker, kovaları dolar. Yanlarına gidip **E** ile aynı sohbet/istavrit/olta denetimi menüsü açılır.
- **Martıya simit atan:** rıhtımda bir elinde poşet, öbür koluyla geriye kurulup simidi suya savuran yolcular (martılar yine önünde döner).
- **Bankta tespih çeken amcalar:** denize bakan banklarda oturan amcalar tespih çeker, ara ara başını çevirip denizi seyreder.
- **Çay bahçesinde müşteri:** şemsiyeli kıyı çay bahçelerinin taburelerinde artık oturanlar var; masaya dönük, ince belli bardaktan ara ara yudumluyorlar.
- **Test:** Eminönü ya da Kadıköy rıhtımında yürü; oltacılara, banklara ve çay bahçesine 30 m'den yakın bak (uzakta hafif kutu gövdeler kalır); bir oltacının yanında E.
- **Kapatma:** hepsi `world3d/kopru_insan3d.gd` → `ENABLED = false` (rıhtım ve köprü eski kutu insanlara döner). Riskler: düşük-orta — tabure/bank yüksekliğinde kalça birkaç cm havada ya da gömülü görünebilir (`shore_life3d` kalça y: bank 0.6, tabure 0.5), simit atanın elinde simit yok (yalnız hareket), model sınırı köprüyle ortak 18.

## v143 — 02.12.2026 (test bekliyor)
- **Köprüde yaşayan oltacılar:** Galata'nın üst katındaki ve diğer köprülerin korkuluğundaki oltacılar artık kutu değil; kasketli, montlu, yelekli gerçek karakter modelleri. İki eliyle oltayı tutar, gözü suda, ara ara oltayı silkeler.
- **Balık tutuyorlar:** her oltacı 25-70 sn'de bir oltayı çeker; kollar kalkar, misinanın ucunda gümüş bir istavrit sudan kıvranarak yükselir ve kovaya girer. Yakındaysan "Hah! Geldi!", "Akşama tava!" diye sevinir; bazen de "Yemi yedi kaçtı..." Kovadaki balık sayısı gerçekten artar.
- **Balık lokantası müşterileri:** Galata'nın alt katındaki masalarda oturanlar da model: sandalyede oturur, çatalı ağzına götürür, karşısındakiyle konuşur. Uzakta tek çizimli hafif gövdeler kalır.
- **Oltacıyla konuş (E):** oltacının yanına git (Galata'da köprünün kenarına) → "Rastgele!" de (kova sayısı + laf), bir istavrit iste (kovada 2+ balık varsa, enerji +2), ya da **olta denetimi** yap. Bazıları kurala aykırı (oltayı arkaya savuruyor, kova/tabure yaya yolunda, yemi korkuluğa dizmiş): nazikçe uyar (vicdan +1) ya da tutanak tut (Amir +1, vicdan −1).
- **Test:** Eminönü–Karaköy arasındaki Galata Köprüsü'ne yürü, korkuluğa yaklaş; oltacılara ve alttaki lokanta masalarına bak, bir dakika bekleyip balık çekişini izle; HUD'da "Oltacı · Kemal Abi" yazınca E.
- **Kapatma:** `world3d/kopru_insan3d.gd` → `ENABLED = false` (köprüye eski kutu oltacı/müşteriler geri gelir). Riskler: orta — model eli olta sapına tam oturmayabilir (pozu `karakter3d.gd` "olta" kipi, mesafe `bridge_life3d.TUTUS`), Galata'da E menzili köprü kenarında (4 m) dar gelebilir, en çok 18 model (takılma olursa `EN_COK` düşürülür).

## v142 — 02.12.2026 (test bekliyor)
- **Tramvayda körüğe geç:** tramvaydayken **B** tuşu → orta körüğün döner tablasının üstüne geçersin; virajda iki modülün ayaklarının altında ayrı ayrı döndüğünü tam ortadan görürsün. B ile kapı önüne geri dönersin.
- **Durakta gerçekten inen-binen var:** kapı önünde tutunan yolcular durakta kapıdan dışarı yürüyüp iner, birkaç saniye sonra yerlerine yeni yüzler binip tavan borusuna tutunur.
- Kalabalık saatte (07-10, 17-20) kapı önlerinin çoğu değişir, ara sıra "klasik İstanbul düellosu" lafı gelir; sakin saatte birkaç kişi iner, az kişi biner (kapı önü boşalabilir).
- Küçük ek: M haritasında açık dilekçesi olan düşmanca pazarın yazısına "· DİLEKÇE: gönül al" eklenir (v141 şikâyetinin hatırlatıcısı).
- **Test:** T1 durağında E ile bin → B'ye bas (körük), virajda etrafa bak; B ile geri dön → bir sonraki durakta kapılara bak.
- **Kapatma:** körük + inen-binen birlikte `world3d/tramvay_ici3d.gd` → `ENABLED = false` (tüm iç mekân); yalnız inen-binen için `KAPI_DEGIS = false`. Riskler: düşük-orta — yürüyen yolcu kapıdan çıkarken peron yüksekliğini bilmiyor (taban hizasında yürür), körükteki kamera tavana yakın akordeon duvara değebilir; model sınırı 70'e çıktı (açılışta hafif takılma olursa `_ay.en_cok` düşürülür).

## v141 — 02.12.2026 (test bekliyor)
- **Pazar sana küsse telsizden duyarsın:** itibarı "düşmanca" olan bir pazarın semtinde (pazarın dışında, ~300 m içinde) gezerken Amir telsizden arar: "Evladım, Ortaköy esnafı seni şikâyet etmiş. Dilekçe 3 sayfa, kenarlarına domates resmi bile çizmişler." Telefon haritanda işaret boşsa pazara düşer.
- **Gönül alma:** pazar kurulduğunda (hafta sonu 07-19) o pazara git, kaçmamış bir tezgâhın önünde E: **çay iste** (15 dk geçer, enerji +3) ya da **tezgâhtan alışveriş yap** (40 ₺, enerji +4). Esnaf barışır: pazar itibarı +1, Esnaf +1, telsizden "dilekçe geri çekildi". İstersen "yine de denetle" ile eski denetim açılır.
- Dilekçe açıkken semtte gezersen Amir ara ara hatırlatır ("ikinci dilekçe 5 sayfa olacakmış"). 7 oyun günü içinde gönül almazsan dilekçe müdürlüğe gider: Amir −1.
- Pazar başına günde en fazla bir şikâyet, saat 08-21; araçta yolcuyken, menü/telefon açıkken gelmez. Açık dilekçe kayda girer.
- **Test:** bir pazarda haksız tutanaklarla itibarı "düşmanca"ya indir (kırmızı halka) → pazardan çıkıp 100-300 m uzaklaş, ~45 sn gez → telsiz. Sonra hafta sonu pazara gidip bir tezgâhta E.
- **Kapatma:** `world/pazar_sikayet.gd` → `ENABLED = false` (tezgâhta E eskisi gibi doğrudan denetler). Riskler: düşük — düşmanca pazarda esnafların çoğu kaçmış olabilir, kaçmamış bir tezgâh bulmak gerekebilir; "çay" seçeneği saati 15 dk ileri alır.

## v140 — 02.12.2026 (test bekliyor)
- **T1 tramvayının içi artık var:** tramvaya binince içeride, tavan borusuna tutunmuş ayakta duruyorsun (V: dışarıdan kamera).
- Tramvay içeriden de kurpta kıvrılıyor: dört modül ve aralarındaki körükler (döner tabla, akordeon duvarlar) virajda ayrı ayrı dönüyor; ön modülün açıyla saptığını görürsün.
- Karşılıklı dörtlü turkuaz koltuklarda gerçek yolcular (telefon, gazete, cama bakan, uyuklayan), kapı önlerinde ve koridorda ayakta duranlar; 07-10 ve 17-20 arası tıklım tıklım, frende hep birlikte öne eğiliyorlar.
- Ön kabinde cam bölmenin arkasında vatman kumanda masasında; tavanda turuncu LED "SONRAKİ: SULTANAHMET", pencere üstünde parodi reklamlar ve T1 hat şeridi. Durakta iki yandaki kapılar içeriden kayarak açılıyor; gece tavan lambaları yanıyor.
- Ara sıra tramvay hayatından laflar (turist haritası, okul gezisi, "Eminönü'nde durur mu?").
- **Test:** bir T1 durağında E → tramvaya bin; içeriden etrafa bak, virajda körüğe doğru bak, V ile dışarı/içeri geç.
- **Kapatma:** `world3d/tramvay_ici3d.gd` → `ENABLED = false` (yolculuk eskisi gibi dışarıdan). Riskler: orta — koltuk/oturma yüksekliği kafadan hesaplandı (diz koltuğa gömülebilir → `_build_mod` içinde `FLOOR + 0.52`), körük duvarı modül ucuyla hafif üst üste binebilir; binerken ilk sefer kısa takılma olabilir (60'a kadar model oyun başında yükleniyor, kasarsa `_ay.en_cok = 60` küçültülür).

## v139 — 02.12.2026 (test bekliyor)
- **Pazar seni seviyorsa sokakta da arkanda:** itibarı "güler yüzlü" olan bir pazarın semtinde (pazarın dışında, ~300 m içinde) gezerken o pazarın esnafı ara ara telsizden ihbar eder: "Amirim, Hamdi Bakkal tarafında kaldırımı masa kaplamış, yayalar yola iniyor. Benden duymuş olma."
- İhbar edilen yerde gerçekten bir işgal nesnesi (sandalye, masa, tezgâh, kasa ya da tabela) belirir; üstünde turuncu **!** yanar, telefon haritanda işaret boşsa oraya düşer (M haritası ve mini harita gösterir).
- ~5 dakika içinde gidip Q ile uyarırsan ya da E ile toplarsan: pazarın itibarı +1, Amir +1, telsizden teşekkür. Yetişemezsen sahibi kendisi toplar, ceza yok.
- Pazar başına günde en fazla 2 ihbar, saat 08-21 arası; araçta yolcuyken, menü/telefon açıkken ihbar gelmez.
- **Test:** bir pazarda doğru kararlarla itibarı "güler yüzlü"ye çıkar (yeşil halka) → pazardan çıkıp 100-300 m uzaklaş, ~35 sn gez.
- **Kapatma:** `world/esnaf_ihbar.gd` → `ENABLED = false`. Riskler: düşük — nesne bazen dar bir ara sokağa ya da duvar dibine düşebilir; işaret yerden 1.9 m yukarıda.

## v138 — 02.12.2026 (test bekliyor)
- **Metrobüsle Boğaz'ı geç:** iki metrobüs kesiti artık bağlı. Zincirlikuyu peronunda E → "Köprü seferi: Boğaz'ı geç → Altunizade"; Altunizade peronunda da tersi (Zincirlikuyu, Avrupa yakası). Ek ücret yok, aynı kartla.
- Seçince ekran kararır, "Boğaz Köprüsü" yazısının altında köprüdeki metrobüsten küçük bir an anlatılır (telefonlarını cama dayayan yolcular, klima kavgası, Ortaköy'e iç çeken teyze...), sonra karşı yakada metrobüsün içinde açılırsın. Metrobüs içeri doğru devam eder; kapılar açıkken E ile inebilir ya da yolculuğa devam edebilirsin.
- Metrobüsle hat sonuna varınca istasyon anonsu "köprü seferi için peronda E" diye hatırlatır.
- Haritada (M) iki kesit arasında kesikli kırmızı "metrobüs köprü seferi" çizgisi var.
- **Test:** Mecidiyeköy'den metrobüse bin → Zincirlikuyu'da in → peronda E → Köprü seferi. Altunizade'de metrobüsün içinde olmalısın, Söğütlüçeşme yönüne gidiyor.
- **Kapatma:** `world/metrobus_aktarma.gd` → `ENABLED = false` (seçenek kaybolur, kesitler eskisi gibi ayrı). Riskler: düşük — karşı hattaki en yakın metrobüs istasyona "ışınlanır" (ekran karanlıkken); kararmada E'ye basarsan peronda inersin.

## v137 — 02.12.2026 (test bekliyor)
- **Haritada pazarların havası:** M haritasında (ve harita modunda) her pazar pininin çevresinde bir halka: yeşil = güler yüzlü, gri = temkinli, kırmızı = düşmanca.
- Güler yüzlü ve düşmanca pazarların altında küçük "Pazar: güler yüzlü / düşmanca" yazısı; hangi pazara ihbar almaya, hangisine dikkatli gitmen gerektiğini haritadan görürsün.
- **Kapatma:** `ui/map_pins.gd` → `PAZAR_ITIBAR = false`. Riskler: çok düşük — yalnız çizim.

## v136 — 02.12.2026 (test bekliyor)
- **Vapurun çaycısı artık gerçek:** beyaz gömlekli, siyah yelekli, bıyıklı çaycı koridorda ağır ağır yürüyor; sağ elinde tepsi, tepside dört ince belli bardak, sol kolu adımla sallanıyor.
- **Çay ocağındaki ocakçı** da aynı modelle tezgâhın arkasında durup arada bir kendi çayından yudumluyor.
- Salondaki yolcu sınırı 70'e çıktı (çaycılar kutuya düşmesin diye).
- **Kapatma:** `world3d/arac_yolcu3d.gd` → `ENABLED = false` (eski kutu çaycı + tepsi döner). Riskler: düşük — tepsi elin biraz üstünde/altında kalabilir → `vapur_salon3d.gd` `ty` (1.32) ve `tx` (0.2) ayarlanır.

## v135 — 02.12.2026 (test bekliyor)
- **Pazar sana küsünce esnaf saklanıyor:** itibar düşükken ("düşmanca") seni ~14 m'den gören esnaf açığını kapatıyor: etiketsiz tezgâhın sahibi ya arkasını dönüp aceleyle etiket yazıyor ("Etiket hep oradaydı, rüzgâr uçurmuştu!") ya da tezgâhı bırakıp kalabalığa karışıyor; tartısı eksik olan bazen tartıyı "ayarlıyor". Yani kötü itibarla hileyi yakalamak zorlaşıyor.
- **Kaçan esnafın tezgâhı sahipsiz kalır:** önüne gelince "Sahipsiz tezgâh · E: el koyma tutanağı". E ile mallara el koyarsın (Amir +1), tente iner.
- **Pazar seni severse ihbar gelir:** itibar yüksekken ("güler yüzlü") pazara girdikten ~15 sn sonra yanındaki esnaf kulağına fısıldıyor: "Amirim, Domatesçi Remzi tartısı eksik tartıyor. Benden duymuş olma." Hedef tezgâhın üstünde 2 dakika kırmızı **!** duruyor (denetleyince kaybolur). Günde pazar başına bir ihbar.
- **Test:** pazarda haksız tutanaklarla itibarı düşür (−3'er) → bir sonraki pazar ziyaretinde etiketsiz tezgâhlara yaklaş; ya da doğru kararlarla yükselt (+1'er, "güler yüzlü" için +3) → pazarda tezgâhların yanında bekle.
- **Kapatma:** `world3d/pazar_itibar3d.gd` → `ENABLED = false` (v131 davranışına döner). Riskler: düşük — kaçan esnafın tezgâhına el koyunca komşu tezgâhtan "toplanın" lafı gelebilir; tepki durumu kayda girmez, oyun yeniden açılınca o günün tepkileri sıfırlanır.

## v134 — 02.12.2026 (test bekliyor)
- **Vapur salonu da gerçek insanlarla:** ahşap sıralardaki ~50 kutu yolcu iskeletli modellere döndü.
- Salonun klasik tipleri korundu: gazetesini açmış amca, elinde ince belli bardakla ara ara çayını yudumlayan yolcu, telefona gömülmüş genç, kucağında poşetiyle başörtülü teyze; kimisi cama dönüp Boğaz'a bakıyor, kimisi uyukluyor.
- Yolcular yalnız sen salondayken kıpırdar (güvertedeyken hesap yapılmaz, FPS korunur).
- **Kapatma:** `world3d/arac_yolcu3d.gd` → `ENABLED = false` (dolmuş/otobüs/metrobüs ile birlikte vapur salonu da eski kutu yolculara döner). Riskler: düşük-orta — salon başına en fazla 64 model; çok kasarsa `vapur_salon3d.gd` içindeki `_ay.en_cok = 64` küçültülür (kalanlar kutu çizilir). Çay bardağı ayrıca çizilmedi, yalnız el hareketi var.

## v133 — 02.12.2026 (test bekliyor)
- **Dolmuş, otobüs ve metrobüsün içi artık gerçek insanlarla dolu:** kutu yolcuların yerine teyzeler, amcalar, öğrenciler, kapüşonlu gençler, esnaf — sokaktaki yayalarla aynı iskeletli modeller koltuklarda oturuyor.
- Oturanlar boş durmuyor: kimi telefona gömülmüş, kimi gazete okuyor, kimi cama dönmüş dışarı bakıyor, kimi uyuklayıp arada bir silkinip uyanıyor.
- Ayaktakiler kolunu kaldırıp tavan kayışına tutunuyor; frende/virajda eskisi gibi öne-arkaya sallanıyorlar (dolmuşta tavan alçak, kol yarı kalkık).
- **Yeni şoförler:** dolmuşta güneş gözlüklü, tespihli, bıyıklı "dolmuşçu"; otobüs ve metrobüste açık mavi gömlekli şoför. Direksiyonu virajla çeviriyorlar; dolmuşçu para elden ele gelince başını çevirip alıyor.
- Model yüklenemezse o koltukta eski kutu yolcu çizilir; araç başına en fazla 48 model.
- **Kapatma:** `world3d/arac_yolcu3d.gd` → `ENABLED = false` (araç içleri eski kutu kişilere döner; sokaktaki yayalar etkilenmez). Riskler: orta — oturma/tutunma pozları kafadan hesaplandı; diz koltuğa gömülebilir, kayışa uzanan el tavandan taşabilir → ekran görüntüsü at, `karakter3d.gd` "koltuk"/"tutun" kiplerindeki sayılar ve `arac_yolcu3d` kalça yüksekliği (+0.52..0.56) ayarlanır. Binerken ilk sefer kısa bir takılma olabilir (modeller oyun başında araç içlerine yükleniyor).

## v132 — 02.12.2026 (test bekliyor)
- **Taksiye binince şoför gerçek karakter:** kutu şoför yerine bıyıklı, mavi gömlekli, tespihli "taksici" modeli koltukta oturuyor; iki eli direksiyonda, virajda kolları direksiyonla birlikte dönüyor.
- Laf atarken başını arkaya, ara ara aynaya çeviriyor (eskisi gibi, artık modelin başı dönüyor).
- Model yüklenemezse eski kutu şoför çizilir.
- **Kapatma:** `world3d/karakter3d.gd` → `ENABLED = false` (tüm karakter modelleri kapanır). Riskler: orta — oturma pozu kafadan hesaplandı; eller direksiyondan uzak/içinde, ayaklar tabandan aşağıda görünebilir → ekran görüntüsü at, `karakter3d.gd` "sur" kipindeki sayılar ayarlanır.

## v131 — 02.12.2026 (test bekliyor)
- **Tutanak yazılan esnaf tezgâhı toplar:** kararı verince esnaf arkasını dönüp kasaları toplar, tente yavaş yavaş iner; ~12 sn sonra elinde kasa koridordan çıkıp gider. O tezgâhın önündeki müşteri de dağılır. Tezgâh o gün toplanmış kalır.
- **Her pazarın kendi esnaf itibarı:** doğru "uygun" ve uyarı itibarı artırır, hileliye tutanak biraz, haksız tutanak çok düşürür (kayda girer). Değişince "Pazarın havası değişti" bildirimi gelir.
- **Pazar sana göre davranır:** girerken karşılama (el sallayıp çay teklifi ya da "Zabıta geldi, etiketleri asın!" fısıltısı); tezgâh önünden geçerken esnaf laf atar; itibar düşükse esnaf el sallamaz, yarı sırtını döner; yüksekse günde bir kez çay ikramı (+3 enerji).
- Tezgâh ipucunda pazarın havası yazar (güler yüzlü / temkinli / düşmanca).
- **Kapatma:** `world3d/pazar_tepki3d.gd` → `const ENABLED: bool = true` → `false`. Riskler: düşük-orta — toplanan tezgâhın görünmez engeli yerinde kalır (alçak masa); giden esnaf başka tezgâhın içinden geçebilir.

## v130 — 02.12.2026 (test bekliyor)
- **Pazar canlandı:** pazara yaklaşınca tezgâh arkasındaki önlüklü esnaf ve tezgâhı süzen teyzeler/amcalar iskeletli modelle; esnaf malı öne uzatıp ara ara el sallıyor, koridorda gezenler ağır ağır yürüyor.
- **Simit arabası satıcısı:** kırmızı kasketli, beyaz önlüklü yeni model; arabayı iki eliyle tutup itiyor, durunca simit gösterip el sallıyor.
- Modeller yakında (≈30 m) devreye girer, uzakta eski hafif gövde kalır; pazardan uzaklaşınca modeller havuza döner.
- **Kapatma:** `world3d/yaya_model3d.gd` → `const ENABLED: bool = true` → `false` (yaya, pazar ve simitçi modelleri birlikte kapanır). Riskler: düşük-orta — itme pozunda eller sapa tam değmeyebilir; pazar dar koridorda model ile tezgâh iç içe görünürse ekran görüntüsü at.

## v129 — 02.12.2026 (test bekliyor)
- **Sokaktaki yayalar artık gerçek karakter:** yanına ~30 m yaklaştığın en fazla 40 yaya kutu gövde yerine iskeletli modelle çizilir; yürürken adım atıp kol sallıyor, dururken nefes alıp etrafa bakıyor. Uzaktakiler eskisi gibi hafif gövde (FPS korunur).
- **23 yeni yaya modeli, 8 tip × 2-3 renk:** kasketli bıyıklı hödük, ters kepli afacan, başörtülü poşetli teyze, bastonlu yelekli amca, sırt çantalı/telefonlu gençler (uzun saçlı kızlar dahil), hasır şapkalı güneş gözlüklü turist, kapüşonlu kulaklıklı asosyal, önlüklü esnaf; simitçi yayalar başında tablayla.
- Adım hızı yayanın gerçek hızına göre; aynı yaya her seferinde aynı kıyafetle görünür.
- Karakter fabrikasına yeni parçalar: ters kep, hasır şapka, kapüşon, kulaklık, baston, önlük, telefon, güneş gözlüğü, uzun saç (`python3 tools/karakter_fabrikasi.py` → `data/karakterler.json` "yayalar").
- **İlk açılışta** editör 23 yeni .glb dosyasını içe aktarır (birkaç saniye).
- **Kapatma:** `world3d/yaya_model3d.gd` → `const ENABLED: bool = true` satırını `false` yap (yalnız yayalar eskiye döner). Riskler: orta — yayanın yüz yönü MultiMesh'le aynı varsayıldı; modeller geri geri yürüyorsa ekran görüntüsü at.

## v128 — 02.12.2026 (test bekliyor)
- **İlk gerçek karakter modelleri (F1):** sokakta yaklaştığın (≈35 m) dilenci amca, dilenci teyze, mendil satan kadın, çiçekçi kadın, su satan ve mendil satan çocuklar artık kutu gövde değil; başörtüsü, palto, bere, kasket, bıyık, sakal, kulak, burun olan **iskeletli modeller** (konsept çizimlerin renkleriyle).
- **Canlı duruyorlar:** nefes alıyor, başını çevirip etrafa bakıyor; mendilci kadın paketleri öne uzatıp ara ara el sallıyor, su satan çocuk kasayı iki eliyle tutuyor, yerde oturan dilenci bacakları önde, kupasını arada sana uzatıyor; yürürken adım atıp kol sallıyorlar.
- Uzaktakiler eskisi gibi hafif kutu gövdeyle çizilir (FPS korunur; aynı anda en fazla 10 model).
- Fabrikada 13 model hazır (`art/models/karakterler/`): yukarıdakilere ek olarak simitçi (başında tabla), teyze (poşetli), öğrenci, taksici (tespihli), turist (fotoğraf makineli), bakkal, yedek zabıta. Henüz yalnız sokak satıcıları kullanıyor; diğerleri sıradaki işlerde yerine takılacak.
- **İlk açılışta** Godot editörü yeni .glb dosyalarını içe aktarır (birkaç saniye). Model görünmezse oyun eski kutu gövdeyle devam eder.
- **Kapatma:** `world3d/karakter3d.gd` → `const ENABLED: bool = true` satırını `false` yap. Riskler: orta — kol/bacak dönüş yönleri kodda kafadan hesaplandı; kol ters dönüyorsa ya da oturan dilenci yere gömülüyorsa ekran görüntüsü at, tek sayı değişir.

## v127 — 02.12.2026 (test bekliyor)
- **Anlamsız zebralar silindi (F2):** kavşakların ortasına rastgele boyanmış, hiçbir kaldırıma çıkmayan eski yaya geçidi çizgileri kalktı. Gerçek yaya geçitleri (ışıklı, kaldırımdan kaldırıma, v14'ten beri) aynen duruyor.
- Kavşaklar daha temiz görünür; asfalt üstünde artık yalnız anlamı olan çizgiler var.
- **Kapatma (eskiyi geri getirmek):** `world3d/city3d.gd` → `const OLD_ZEBRA: bool = false` satırını `true` yap. Riskler: çok düşük.

## v126 — 02.12.2026 (test bekliyor)
- **Pazarda esnafla yüz yüze (F3):** hafta sonu pazarında bir tezgâhın önüne gel — ekranda o tezgâhın esnafı ve ürünü yazar ("Tezgâh · Domatesçi Remzi — Domates · 45 ₺/kg"). **E** ile denetim tam o tezgâhın kaydıyla açılır; her tezgâhın hep aynı esnafı var.
- **Mukavva fiyat kartları:** yakındaki tezgâhların önünde ürün ve fiyat yazan kartlar. **Kartı olmayan tezgâhta etiket yok** — dikkatli zabıtaya ipucu.
- Denetlediğin tezgâhın kartına o günün kararı düşer: **DENETLENDİ** (yeşil), **UYARILDI** (turuncu), **TUTANAK** (kırmızı). Aynı gün ikinci kez denetlemeye kalkarsan esnaf laf atar.
- İstanbul pazarlarına 10 yeni esnaf geldi (kirazcı, zeytinci, çorapçı, yumurtacı, tulum peynircisi...) — 18 farklı tezgâh.
- Pazar mekânının ortasında E eskisi gibi çalışıyor (denetim / tezgâh açma menüsü).
- **Kapatma:** `world3d/pazar_esnaf3d.gd` → `const ENABLED: bool = true` satırını `false` yap. Riskler: düşük; kart yazısı çok küçük/büyük görünürse `pixel_size` ayarlanır.

## v125 — 02.12.2026 (test bekliyor)
- **Avrupa yakasına metrobüs geldi (U4c-2):** Şişli'de, Büyükdere Caddesi'nin güneyinde D-100'ün ortasından giden ikinci metrobüs kesiti: **Mecidiyeköy** ve **Zincirlikuyu** istasyonları, aralarında ≈420 m bariyerli yol, iki yanda ikişer şeritli araç trafiği.
- Anadolu yakasındaki hat neyse bu da o: yan merdivenden üst geçide çık, turnikede kart bas (27 ₺), orta merdivenden perona in, peronda **E** ile yön seç; körüklü metrobüs gelir, kapılar açılır, binersin. İçeriden/dışarıdan kamera (V) ve peron kalabalığı burada da çalışır.
- Bu hatta yolculara özgü yeni sözler (plaza çalışanları, aktarma pisti, "sesim geliyor mu?").
- "Köprü altı kılıf tezgâhı" görev noktası metrobüs yolunun içinde kalıyordu; birkaç metre güneye, üst geçidin dibindeki kaldırıma taşındı.
- **Kapatma:** `main.gd` → `const MB_IKINCI_HAT: bool = true` satırını `false` yap (yol karoları kalır, metrobüsler durmadan gider). Her iki hattı birden kapatmak için eskisi gibi `world/metrobus.gd` → `ENABLED`.
- Riskler: orta. Üst geçit, kapı ve metrobüs içi ayrıntıları aynı anda tek hatta çalışır; oyun hangisinin "etkin" olduğunu oyuncuya en yakın istasyona bakarak seçer (binmişken/beklerken değişmez). İki yaka arası gidip gelince peron kalabalığı bir kez yeniden kurulur (küçük takılma olabilir).

## v124 — 02.12.2026 (test bekliyor)
- **Park etmiş araçlar artık canlı (U6b):** gece kaldırıma park eden arabaların bir kısmı **dörtlüleri yakıp** bekliyor — dört köşede turuncu, tık tık yanıp sönen sinyal ("iki dakikalığına bıraktım abi").
- Diğerlerinin bir kısmında torpido üstünde **kırmızı alarm ışığı** iki saniyede bir göz kırpıyor; geri kalanı sessizce park etmiş.
- Yalnız binek araçlar (araba, klasik, taksi), 90 m içinde; uzaktakiler çizilmez (FPS etkisi yok denecek kadar az).
- **Kapatma:** `world3d/park_isik3d.gd` → `const ENABLED: bool = true` satırını `false` yap.
- Riskler: düşük. Işıklar araç gövdesine göre yerleşiyor; yokuşta park eden araçta hafif kayma görülürse not edin.

## v123 — 02.12.2026 (test bekliyor)
- **Kuzeye bakınca artık deniz değil, şehir (H12):** haritanın kuzey kenarının ötesine ≈1,3 km derinliğinde uzak bir şehir şeridi geldi. Şişli'den, Mecidiyeköy'den ya da Haliç'in ucundan kuzeye bakınca sis içinde apartman yığınları ve yavaşça yükselen sırtlar görünür.
- **Levent-Maslak kuleleri:** Büyükdere Caddesi'nin kuzey ucu yönünde cam gökdelen kümesi (70-230 m) yükselir; aralarda yüksek konutlar. Batıya (Eyüp/Kağıthane yönü) doğru şehir alçalır, aralarda yeşil boşluklar var.
- **Gece:** uzak pencereler saate göre yanar (akşam çoğu, gece yarısından sonra azı) — yakındaki uzak-şehir siluetiyle aynı desen.
- Bu şerit yalnız uzaktan görülmek için; içine girilemez (harita kenarı aynen duruyor).
- **Kapatma:** `world3d/kuzey_sehir3d.gd` → `const ENABLED: bool = true` satırını `false` yap.
- Riskler: düşük. Açılışta birkaç karede parça parça kurulur (oyuncuya yakın dilim önce); FPS'e etkisi uzak şehir kadar (gölge yok). Harita kenarına çok yakın durunca ilk sıranın boş "cadde" şeridi görünebilir.

## v122 — 02.12.2026 (test bekliyor)
- **Odak / nişan bakışı (Ö7):** yürürken **sağ fare tuşunu basılı tut** → kamera sağ omzunun üstüne yaklaşır, karakter baktığın yöne döner, ekranın ortasında küçük bir nişangâh çıkar.
- **Baktığın şey vurgulanır:** nişangâhı bir yayaya, kaldırımı işgal eden esnafa ya da bir mekâna (22 m'ye kadar) getirince ayağında sarı halka, başının üstünde adı ve ne yapabileceğin yazar ("Teyze — [Sol tık] Seslen", "Kaldırım tezgâhı — [Sol tık] Topla · [Q] Uyar", "Mısır Çarşısı — 34 m · yaklaş").
- **Odaktayken sol tık o hedefle etkileşir:** yayaya uzaktan seslenebilirsin (durup cevap verir); esnafa ve mekâna yaklaşman gerekir. **Q** artık en yakındaki değil, **odaktaki esnafı** uyarır — kalabalık tezgâh sırasında doğru kişiyi seçmek kolay.
- Sağ tuşa **kısa basmak** eskisi gibi sözlü uyarı (Q). 1. kişi bakışta kamera değişmez, yalnız nişangâh ve vurgu çıkar.
- **Pazar denetimi, pazar tezgâhı ve konuşma seçenekleri fareyle:** seçenekler artık tuş kapaklı satırlar; imleç görünür, satıra tıklamak seçer (1-4 / E tuşları da çalışır).
- **Kapatma:** odak için `world3d/odak3d.gd` → `const ENABLED: bool = true` satırını `false` yap. Satır tıklama `ui/style.gd` → `CLICK_ROWS` (v121 ile ortak).
- Riskler: orta-düşük. Çarşı içi ve vapur salonunda kamera omuza geçmez (dar mekân). Konuşmada seçenekler çıkınca imleç görünür, seçince kamera yeniden fareyi yakalar.

## v121 — 02.12.2026 (test bekliyor)
- **Menüler ve telefon fareyle (Ö7):** seçenek menüsü (yemek, ulaşım, kask seçimi, taksi…) ya da telefon açıkken fare imleci görünür; satırın üstüne gelince parlar, **sol tık seçer** (1-9 tuşları da çalışmaya devam ediyor). Telefonda ana ekrandaki uygulama simgelerine ve listelerdeki satırlara (Harita hedefleri, Martaş scooter'ları, Doyurgan, Trendoş, sohbetler…) tıklanabilir. **Sağ tık** menüyü/telefonu kapatır.
- **Kapatma:** `ui/style.gd` → `const CLICK_ROWS: bool = true` satırını `false` yap (fare yine yakalı kalır, yalnız tuşlar).
- Riskler: düşük. Menü/telefon açılınca imleç ekranın ortasında belirir; kapatınca kamera yeniden fareyi yakalar.

## v120 — 02.12.2026 (test bekliyor)
- **Yeni harita modu (Ö6, M / Tab):** harita artık oyuncunun çevresine yakınlaşmış açılıyor ve fare serbest. **Fare tekerleği** imlecin altındaki noktaya doğru yakınlaştırır/uzaklaştırır (1×–12×; + / − ya da E / Q da olur), **sağ tık basılı sürükle** ya da WASD/oklar kaydırır, **Boşluk** seni ortalar.
- **Sol tık = hedef:** haritada bir yere ya da mekânın üstüne tıkla → hedef konur; minimapte yürüme yolu çizilir, 3D'de hedef işareti çıkar. Hedefin üstüne tekrar tıklamak ya da **0** hedefi kaldırır. Sol üstte "HEDEF: Mısır Çarşısı · 420 m".
- **Katmanlar (1-6):** mekânlar, toplu taşıma hatları (tramvay, vapur, metrobüs), caddeler, scooter'lar, görev/ihbar/hedef, semt adları — sol kenardaki listeden açık/kapalı görünür.
- **Ada göre ayrıntı:** uzaktan semt adları büyük (EMİNÖNÜ, MODA, MECİDİYEKÖY…); yakınlaşınca cadde ve hat adları yol boyunca, daha da yakınlaşınca küçük mekânların adları. İmlecin altındaki mekânın adı ve semti görünür.
- **Arama:** **F** (ya da /) → mekân adını yaz (Türkçe harfsiz yazmak yeter: "misir" → Mısır Çarşısı), ↑↓ seç, **Enter** hedef yapar ve haritayı oraya götürür.
- Oyuncunun baktığı yöne dönen mavi ok, kuzey işareti ve ölçek çubuğu (50 m – 2 km).
- **Kapatma:** `ui/harita_modu.gd` → `const ENABLED: bool = true` satırını `false` yap (v119'daki sabit harita döner).
- Riskler: orta. Harita açıkken fare imleci görünür; kapatınca kamera yeniden fareyi yakalar. Haritada E/Q/F/1-6 tuşları harita için çalışır (oyundaki anlamları harita kapalıyken aynen duruyor).

## v119 — 02.12.2026 (test bekliyor)
- **Telefonda Martaş uygulaması (Ö5e):** P → yeşil "Ma" simgesi. Çevredeki en yakın 6 kiralık scooter listelenir: marka, şarj, uzaklık, yön (ör. "kuzeydoğu yönünde"), ücret. **1-6** ile birini seçince scooter **5 oyun dakikası rezerve** edilir ve hedef olarak işaretlenir: minimapte ve haritada yürüme yolu çizilir. **0** rezervasyonu iptal eder.
- **Rezerve scooter kaybolmaz:** uzaklaşınca yeniden doğmaz, başkası almaz; başında "REZERVE · 120 m · 4 dk" yazısı ve yerde parlayan halka uzaktan görünür. Süre dolarsa kırgın bir bildirim gelir ("Scooter'ınız sizi bekledi, siz gelmediniz.").
- Binince rezervasyon kendiliğinden kapanır.
- **Kapatma:** uygulama scooter ağıyla birlikte (`world/scooter_agi.gd` `ENABLED`); yalnız rezervasyonu kapatmak için `REZ_MIN` değerini 0 yap (hemen düşer).
- Riskler: düşük. Telefon ana ekranında bir uygulama daha var (sayfa çevirme 0 tuşu).

## v118 — 02.12.2026 (test bekliyor)
- **Scooter'ı bulmak kolay (Ö5b):** 45 m içindeki en yakın kiralanabilir scooter'ın altında marka renginde **nabız gibi atan bir halka**, üstünde binaların arkasından da görünen "MARTAŞ · 23 m" yazısı var. Yanına (4,5 m) gelince yazı **"[F] KİRALA"** olur.
- **Gerçek sürüş hissi (Ö5c):** scooter artık yürüyüşün hızlı hâli değil. W'ye basınca ~1,8 sn'de tam hıza (32 km/s) çıkar, bırakınca süzülerek yavaşlar; kameranın tersine (S) basınca **fren** yapar. Yön anında dönmez: hızlıyken geniş, yavaşken dar döner ve virajda **içe yatar**. Yokuş yukarı yavaşlar.
- **Kaldırım sarsıntısı:** hızlıyken kaldırıma çıkıp inerken scooter sarsılır, "tık" sesi gelir ve biraz yavaşlar.
- **Düşme:** hızlıyken (5 m/s üstü) **yayaya** çarparsan ikiniz de düşersiniz (yaya laf atar, Vicdan -1); **trafikteki araca** sürtersen korna ve yere kapaklanma; **duvara/direğe** hızlı girersen devrilirsin. Yerde 1,8 sn kalırsın (HUD: "Düştün!"), sonra devam. Yavaşken yayaları yine kibarca yana itersin.
- **Kapatma:** sürüş hissi `world/scooter_surus.gd` → `const ENABLED: bool = true` satırını `false` yap (eski anında hız döner). Halka ve yazı `world3d/scooter3d.gd` içinde (scooter ağıyla birlikte kapanır: `world/scooter_agi.gd` `ENABLED`).
- Riskler: orta. Sürüş artık momentumlu; dar sokakta dönmek ilk başta zor gelebilir (dururken yön anında döner). Trafik çarpışması araç gövdesine göre (4,5×1,9 m) hesaplanıyor; tramvaya da çarpılabiliyor.

## v117 — 02.12.2026 (test bekliyor)
- **Son çakışma artıkları temizlendi (Ö4-kalan):** cadde uçlarında ve Kadıköy D-100 metrobüs kesitinin iki ucunda araç gövdesinin hâlâ değdiği 7 bina karosu yola çevrildi. `tools/yol_kontrol.py` raporu artık **0 ihlal, 0 çakışan hat, 0 ışıksız kesişme** veriyor (v113'te 28.465 ihlal noktası vardı).
- Geri alma: yalnız veri (`data/tiles.png`, `mapview.png`, `height.png` v116'dan).
- Riskler: çok düşük (7 karo, hat uçlarında).

## v116 — 02.12.2026 (test bekliyor)
- **Park etmiş arabaların içinden trafik geçmiyor (Ö4c):** cadde kenarına dik park etmiş arabalar dar caddelerde trafik şeridine taşıyordu; hareketli araç park arabanın içinden geçiyordu. Artık her park yeri cadde eksenine uzaklığıyla denetleniyor: şeride taşıyan dik park **paralel parka**, o da sığmıyorsa kaldırımda **motosiklete** dönüyor. Örnek ölçümde cadde kenarı park yerlerinin ~%17'si paralele, ~%21'i motosiklete döndü; geniş caddelerde dik park aynen duruyor.
- **Gece park eden araçlar binaya gömülmüyor:** gece kaldırıma yanaşan arabanın (22:00–06:30) gövdesi ve 1,5 m kaldırım payı yol üstünde kalmıyorsa o yere park etmiyor, uygun bir sonraki yeri arıyor.
- **Kapatma:** `world3d/park_yer.gd` → `const ENABLED: bool = true` satırını `false` yap (gündüz ve gece park denetimi birlikte kapanır).
- Riskler: düşük. Kenar mobilyası rastgeleliği biraz değişti: bazı sokaklarda eşyaların yeri (kedi, konteyner) öncekinden farklı olabilir. Gece park eden araç sayısı dar caddelerde azalabilir.

## v115 — 02.12.2026 (test bekliyor)
- **Kavşakta araçlar birbirinin içinden geçmiyor (Ö4d):** iki caddenin kesiştiği her kavşakta (trafik ışığı olan yerler) artık "kavşak kilidi" var. Kavşağın içinde bir caddenin aracı varken öbür caddeden gelen araç çizgide bekliyor; boşalınca sırayla geçiyor. Aynı caddenin iki yönü yine birlikte akar.
- **Neden gerekliydi:** ışıklar yalnız yöne bakıyordu (kuzey-güney / doğu-batı). Dar açıyla kesişen iki cadde (ör. Taksim yokuşu ile Halaskargazi) aynı anda yeşil yanabiliyordu; ışık değişirken içeride kalan araçla karşı yolun ilk aracı da iç içe geçiyordu.
- **Sıra ve adalet:** bekleyen cadde boşalan kavşağa ilk girer (fermuar gibi). Kırmızıda ya da geçitte duran araç sıra almaz, yeşildeki caddeyi boşuna durdurmaz. Kavşağın içinde kuyrukta kalan araç (önü tıkalı) kavşağı tutmaya devam eder: "kavşağı kilitleme" İstanbul usulü gerçekçi.
- Ambulans ve itfaiye kilide bakmaz; park etmiş araçlar ve metrobüs bariyerli yolu dahil değil.
- **Kapatma:** `world/kavsak_kilit.gd` → `const ENABLED: bool = true` satırını `false` yap.
- Riskler: düşük-orta. Yoğun kavşakta kısa beklemeler trafiği biraz yavaşlatabilir; bir araç kavşağın içinde takılı kalırsa (oyuncu önüne park ederse) öbür cadde de bekler — oyuncu çekilince açılır.

## v114 — 02.12.2026 (test bekliyor)
- **Arabalar artık binaların içinden geçmiyor (Ö4a-b):** ana caddelerde ve köprülerde araç gövdesinin bina, simge yapı, tezgâh ya da denize taştığı nokta sayısı ölçüldü: **28.465 → 28** (kalanlar hat uçlarında tek tük köşe). Sebep: yollar haritaya yarım karo kayık çizilmişti; şerit yolun kenarına, yarısı binaya denk geliyordu. Yol bandı artık cadde ekseninin tam ortasında (~890 bina karosu yola döndü; Sahil Yolu'nun su üstündeki kısımlarında viyadük genişledi).
- **Virajlarda ışınlanma yok:** caddelerin köşeleri 15 m yarıçaplı yumuşak kavisle çizildi; araçlar dönerken şerit değiştirip sıçramıyor, kavisi takip ediyor.
- **Simge yapılardan kaçış:** Taksim'de AKM'nin, Kadıköy'de Boğa Heykeli'nin içinden geçen yollar yapının yanından dolanıyor; Sultanahmet Meydanı, Kartaltaş ve Atabahçe stadı tezgâhlarına giren yol uçları geri çekildi.
- **Yeni ışıklı kavşaklar:** iki caddenin tramvay rayı ya da meydan üstünde kesiştiği 4 yer (Eminönü köprü ayağı, Karaköy, Taksim, Kadıköy Boğa) önceden ışıksızdı; şimdi kavşak sayılıyor (trafik ışığı, durma).
- **Yeni araç:** `tools/yol_kontrol.py` — rapor (`python3 tools/yol_kontrol.py`, `-v` karoları listeler) ve tek seferlik düzeltme (`--yaz`). Metrobüs (D-100) iki yan şeritte 23 nokta kaldı, dokunulmadı.
- **Geri alma:** kod değişmedi, yalnız veri. Sorun çıkarsa `data/routes.json`, `tiles.png`, `mapview.png`, `height.png` dosyalarını v113'ten al.
- Riskler: düşük-orta. Yol köşeleri artık çok noktalı (kavşak ışıkları, refüjler, yaya geçitleri, otobüs durakları hattan kendiliğinden kurulur — kavisli yerlerde refüj parçalı görünebilir). Taksim (yol7), Boğa (yol8) çevresinde hat en çok ~4 karo kaydı: oradaki eski geçit/durak yeri değişebilir.

## v113 — 01.12.2026 (test bekliyor)
- **Harita kuzeye büyüdü: Şişli (U4c-1):** Beşiktaş'ın ve Taksim'in kuzeyindeki kilitli gri alan artık şehir. İki yeni semt: **Mecidiyeköy** (yoğun apartman, AVM, kavşak işportası) ve **Zincirlikuyu-Esentepe** (Büyükdere Caddesi gökdelenleri). Sokaklar, binalar, yokuşlar (yayla ~30 m) ve semt adı tabelası diğer semtlerle aynı sistemden geliyor.
- **Üç yeni ana yol, trafikle:** Büyükdere Caddesi (Mecidiyeköy–Zincirlikuyu), Barbaros Bulvarı (Beşiktaş sahilinden Zincirlikuyu'ya tırmanır), Halaskargazi Caddesi (Taksim yokuşundan ayrılıp Mecidiyeköy'e çıkar). Kavşaklarda ışık, refüj ve araç trafiği kendiliğinden kuruluyor.
- **Gökdelen silueti:** iki simge kule — **Safir Kulesi** (~220 m ince cam kule, ortadan yarık, gökyüzü bahçeleri, çelik taç, tepede yanıp duran kırmızı ikaz lambası) ve **Büyükdere İkiz Kulesi** (iki kare kule, 60. metrede cam köprü, piramit başlık). Büyük yol kenarındaki plazalar bu semtlerde 12–41 kat (önceden en çok 16): Boğaz'dan, köprüden, Taksim sırtından bakınca GTA tarzı bir iş merkezi silueti görünür.
- **14 yeni mekân:** Cevahirli AVM, Mecidiyeköy Kokoreççisi, Plaza Önü Çay Ocağı, Köprü altı kılıf tezgâhı, BUM Mecidiyeköy, Kestane kebap tezgâhı, Şişli Zabıta Ek Amirliği, Esentepe Parkı, Detoks Salata Bar, Üçüncü Dalga Kahvecisi, broşür standı, seyyar saat-gözlük tezgâhı + iki kule. Mecidiyeköy'de yeni bir seyir terası (İstiklal terası da yerinde; teras sayısı 7 → 8).
- **Yeni araç:** `tools/harita_genislet.py` — haritaya yeni semt eklemenin güvenli yolu: tilegen'i geçici klasörde çalıştırır, yalnız verilen dikdörtgen + yeni yolların koridoru içindeki karoları aktarır (eski semtlerdeki elle yapılmış farklar korunur), sonra yükseklik haritasını yeniden üretir.
- **Kapatma:** kuleler `world3d/gokdelen3d.gd` → `ENABLED = false` (iki mekân boş meydan kalır); uzun plazalar `data/semtler.json`'da iki semtten `plaza_kat` satırını sil. Haritanın kendisini geri almak için `data/tiles.png`, `mapview.png`, `height.png`, `seyir.json`'u v111'den al.
- Riskler: orta. Beşiktaş'ın kuzey ucunda (Barbaros'un geçtiği yerde) zemin ≤1,5 m değişti; o çevredeki eski yapılar (durak, lamba) zemini çalışırken okur. Yeni bölge haritanın kuzey kenarına 8 karo kalana dek uzanıyor; kenarda arazi denize iner (kuzeye bakınca deniz görünür). Trafik ~35 araç arttı (FPS'e bak). Kule gövdeleri `Game.set_solids("gokdelen")` ile katı.

## v112 — 01.12.2026 (test bekliyor)
- **Fare tuşları iş yapıyor:** yürürken **sol tık = E** (konuş, topla, bin, etkileşim), **sağ tık = Q** (sözlü uyarı). Araçta sol tık korna, sağ tık araç kamerası. Toplu taşımada sol tık in/durak isteği, sağ tık içeriden/dışarıdan kamera. Konuşmada sol tık ilerletir; menü, telefon ve harita açıkken sağ tık kapatır.
- **V ile 1. kişi / 3. kişi:** yürürken ve scooterda V artık bakış açısını değiştirir (C sinematik için duruyor). Araçta V eskisi gibi araç kamerası.
- **Scooter bulmak kolaylaştı:** F menzili 2 m'den 4.5 m'ye çıktı; yakında scooter yokken F'ye basınca "En yakın Martaş 60 m kuzeyde" der.
- **Kapatma:** fare tuşları `main.gd` `const MOUSE_BUTTONS: bool = true` → `false`.
- Riskler: düşük. Sağ tık yürürken artık sözlü uyarı yapıyor; yanlışlıkla basınca yakındaki seyyara uyarı gidebilir.

## v111 — 01.12.2026 (test bekliyor)
- **Haritada scooter'lar (Ö1b):** M ile açılan büyük haritada çevrendeki kiralık scooter'lar marka renginde küçük noktalar (Martaş yeşil, BinBen turuncu).
- **"Senin scooter'ın":** bıraktığın scooter 45 oyun dakikası senin kalır: uzaklaşsan da yeniden doğup kaybolmaz, üstünde binaların arkasından da görünen "SENİN SCOOTER'IN · 120 m" yazısı, haritada beyaz çerçeveli büyük pin. Süre dolunca (sen 40 m'den uzaktayken) başkası kiralar: "Bıraktığın scooter'ı başka biri kiraladı. Ayrılık zor." 2 km'den fazla uzaklaşırsan da bırakılır.
- **Kask seçimi:** kiralarken menü: "Kaskı tak (uygulama selfie ister)" ya da "Kasksız sür". Kasklıyken başında marka renginde kask görünür ("Selfie'de kask var, yüz yok. Onaylandı."). Kasksızken yolda bir kez meslektaşın görebilir: %35 ihtimalle 150 ₺ ceza ve Amir -1 ("Abi kask nerede? Sen zabıtasın!"). HUD'da "kasksız!" uyarısı.
- **Kapatma:** `world/scooter_agi.gd` → `MINE_KEEP = false` (senin scooter'ın yok), `KASK = false` (kask sorulmaz); harita noktaları `ui/map_pins.gd` → `SCOOTER_PINS = false`. Tüm ağ: `ENABLED = false`.
- Riskler: düşük. Kask oyuncu başının (1.82 m) üstüne yarım küre; Elif'in at kuyruğu ya da kasket kaskın altından taşabilir. Scooter'lar yalnız çevrende (≈325 m) var olduğu için haritadaki noktalar da yakın çevreyle sınırlı.

## v110 — 01.12.2026 (test bekliyor)
- **Sokakta durdurduğun taksi artık trafiği tıkamıyor (Ö2e):** v108-v109'da el kaldırıp bindiğin trafik taksisi yolculuk boyunca kalkış yerinde gizli bekletiliyordu; arkasındaki araçlar orada kuyruk oluyordu. Şimdi bindiğin an o taksi kendi hattında senden en az 250 m uzak bir noktaya geçip yoluna devam ediyor; senin taksin (BiTaksim gövdesi) aynı yerden kalkıyor, geçiş görünmüyor.
- Hat çok kısaysa (uzak nokta yoksa) eski davranış: taksi kalkışta gizli bekler, varınca serbest kalır.
- **Kapatma:** `world/taksi_surus.gd` içindeki `_send_far(el)` satırını sil (ya da tüm sürüş için `ENABLED = false`).
- Riskler: düşük. Araç silinmiyor (renk/tür dizideki sıraya bağlı), yalnız hat üstündeki yeri değişiyor.

## v109 — 01.12.2026 (test bekliyor)
- **Taksi kırmızıda duruyor (Ö2d):** BiTaksim artık trafik ışıklarına uyuyor: kırmızıda durma çizgisinde fren yapıp bekliyor (taksimetre beklerken de işliyor), yeşilde kalkıyor. Sarıya hızlı yakalanırsa şoför "Sarıda geçeriz abi, sarı yeşilin akrabası" deyip geçiyor. Kırmızıda beklerken ara sıra şoför/sokak lafı ("Bu ışık 3 dakika abi, belediye ayarlamış").
- Işıkta beklemek artık "sıkıştık, sollayalım" sayılmıyor (v108'de 5 sn bekleyince kornaya basıp sollayabilirdi). ×3 hızda fren mesafesi de üçe katlanıyor, çizgiyi geçmiyor.
- **Otobüs içinde kapı tarafı:** durak otobüsün solunda kalırsa (bazı hatlarda yolun karşı kenarı) orta kapı solda açılıyor — dışarıdaki kapı katmanıyla (otobus_kapi3d) aynı tarafta. Sol orta kapı tekerlekli sandalye alanının karşısında; yaslanma barı ve engelli işareti kapının iki yanına alındı. Ön kapı hep sağda (solda şoför oturuyor).
- **Kapatma:** taksi ışık davranışı `world/taksi_surus.gd` içinde (tüm sürüş: `ENABLED = false`). Otobüs sol kapısı `world3d/otobus_ici3d.gd` → `const LEFT_DOOR: bool = true` → `false` (eski: hep sağ kapı).
- Riskler: düşük-orta. Işık sorgusu taksi düz giderken önündeki çizgiye bakar; rota kavşakta dönüyorsa bazen dönülen yolun ışığına göre değil düz yönün ışığına göre durabilir. Otobüs sol duvarına kapı boşluğu açıldı; o yanda pencere dikmesi atlandı (sağ kapılarla aynı kural).

## v108 — 01.12.2026 (test bekliyor)
- **Taksi gerçekten gidiyor (Ö2c):** BiTaksim'le çağırdığın ya da sokakta el kaldırıp durdurduğun taksiye binip pazarlığı bitirince artık ekran kararmıyor: taksi yol ağında hedefe kadar sürüyor. Şoför önce navigasyona adresi "harf harf yazıyor" (rota hesaplanırken 1-3 sn), sonra caddeleri tercih ederek, sıkışınca ara sokağa dalarak gidiyor; virajlarda yavaşlıyor, öndeki trafiğe yaklaşınca fren yapıyor, 5 sn sıkışırsa korna çalıp sollıyor. Arkandaki araçlar da sana korna çalıyor.
- **Arka koltuk:** sarı kaput ön camdan görünüyor; torpidoda kırmızı rakamlı taksimetre (gerçek mesafeyle sayar, trafikte beklerken de tıkır tıkır işler; pazarlıkta anlaştıysan "KAPALI" yanıp söner), kayan yazılı radyo, telefon tutucuda navigasyon ("120 m sonra sağa"), virajda dönen direksiyon, dikiz aynasında sallanan tespih + nazar boncuğu + çam ağacı koku, yolcu tarafında her yolculukta başka parodi takımın atkısı (Martıspor, Simitspor, Vapurspor, Çınarspor), ön koltuk arkalarında "Kapıyı yavaş kapatınız — buzdolabı değil" çıkartması. Kasketli, bıyıklı şoför laf atarken başını arkaya çeviriyor.
- **E: şoföre seslen:** "Bas abi, acelem var" (×3 hız) / "Yavaş git", radyoyu değiştir, klima (bozuk), "Burada ineyim" (taksimetre ne gösteriyorsa), "Uyuyakal" (varışa atla, dakikalar saate eklenir). Para taksimetreye yetmezse şoför kenara çekip indiriyor.
- **V:** arka koltuk ↔ dışarıdan kamera. Varınca kaldırım tarafına iniyorsun, taksi tepe lambasını yakıp uzaklaşıyor.
- Karşı yakaya (yol bağlantısı olmayan yere) giderken eski kararan yolculuk ekranı açılır.
- **Kapatma:** sürüş `world/taksi_surus.gd` → `const ENABLED: bool = true` → `false` (eski ışınlanan yolculuk ekranı). İç mekân `world3d/taksi_ici3d.gd` → `ENABLED = false` (takside dışarıdan kamera).
- Riskler: orta. Rota karo ağında hesaplanır (cadde 1, sokak 2,5 maliyet); taksi trafik ışığına uymaz ve dar sokaklarda kaldırım kenarına yakın geçebilir. Rota ararken kare başına ~5 ms harcanır (en çok ~2-3 sn). Sokakta durdurulan taksi yolculuk boyunca kalkış yerinde gizli bekletilir; arkasındaki trafik orada birikebilir (sen uzaktayken). İç mekân ölçüleri VM.sedan'a göre; kamera başlıkların arasından bakar, çok uzun boylu görünürse `ME`/`camera` yüksekliğini bildir.

## v107 — 01.12.2026 (test bekliyor) — ACİL düzeltme
- **Tramvay artık binaların içinden geçmiyor:** T1, İstiklal ve Moda tramvay hatlarının köşeleri yumuşak kurplara (yay) çevrildi. Ray boyunca ~19 m genişliğinde taş döşemeli bir koridor açıldı; hattın üstündeki ve dibindeki binalar kaldırıldı. Sirkeci Garı ile Sultanahmet köşesinde hat yapının önünden dolaşıyor, içinden geçmiyor.
- **T1 kıvrılıyor:** 30 m'lik tek parça kutu yerine 4 modüllü, körüklü Citadis tarzı tramvay geldi. Her modül rayın üstüne ayrı oturuyor, virajda gerçekten bükülüyor. Kabinlerde eğik ön cam, hat göstergesi (gece yanar), ön farlar / arka stoplar; orta modüllerde pantograf; her modülde bir çift kapı. Yolcular ve açılan kapılar da modülle birlikte dönüyor.
- **Çift hat:** T1 iki rayda gidiyor (yöne göre sağdaki), iki tramvay artık birbirinin içinden geçmiyor. Peronlar raydan biraz dışarı alındı; inince yolculuk yönünün sağındaki perona iniyorsun.
- **Raylar eğriyi izliyor:** eskiden karo başına düz çubuktu (çaprazda merdiven gibi). Şimdi koyu granit ray yatağına gömülü, oluklu iki çelik ray; yokuşta zemine oturur.
- **Vapurlar:** Karaköy ve Moda iskelelerinde gövde rıhtıma/binaya taşıyordu; iskele noktası suya doğru geri çekildi, hat köşeleri yumuşatıldı.
- **İç mekânlar için hazırlık:** `data/arac_ici.json` (T1, nostaljik tramvay, vapur, Haliç vapuru: zemin, tavan, kapılar, koltuk blokları, ayakta alanlar, sürücü yeri, merdivenler) + `world3d/arac_ici.gd` (plan noktasını dünyaya çeviren kanca). İç mekânlar sonraki işlerde bu planla dolacak.
- **Kapatma:** eklemli gövde `world3d/tramvay3d.gd`, yeni raylar `world3d/ray3d.gd` → `const ENABLED: bool = true` → `false`. Hat eğrileri ve koridor veri değişikliği (routes.json / tiles.png); geri almak için git'te v106 veri dosyaları.
- Riskler: orta. Koridor açılırken T1 boyunca ~1500 bina karosu meydana döndü (sokak görünümü değişti); bazı dükkân tabelaları komşu binası gittiği için başka cepheye geçebilir. Yokuşta modüller arasında küçük açı kırılmaları görünebilir. Hat uçlarında dönüşte arka modüller ray ucunun biraz ötesine uzanır.

## v106 — 01.12.2026 (test bekliyor)
- **Metrobüsün içi (Ö2c):** metrobüse binince artık içeridesin: ön bölümde orta kapının arkasında ayakta, direğe tutunuyorsun. Fareyle etrafa bak; V ile içeriden ↔ dışarıdan kamera.
- **Körük gerçekten dönüyor:** virajda ve istasyona girerken şerit değiştirirken arka bölüm körük ekseninde döner, kauçuk kıvrımlar dönüşü paylaşır, ortada döner tabla. Körükte duran yolcular da sallanır.
- **Hep kalabalık:** 15 ayakta yolcu, sabah 07-10 ve akşam 17-20 arası 24 (sardalye kutusu). Frende herkes öne-arkaya eğilir. Az koltuk, sarı direkler, tavan boruları ve askı kayışları, kırmızı koltuklar.
- **Kapılar perona göre:** istasyonda yalnız ada perona bakan taraftaki üç kapı açılır. Ön üstte turuncu LED: "SIRADAKİ: …", istasyonda istasyon adı. Ara sıra parodi anons ve yolcu halleri, parodi reklam şeridi (Trendoş, Turkcel, Doyurgan, Cıvıl).
- **Kapatma:** `world3d/metrobus_ici3d.gd` `const ENABLED: bool = true` → `false` (eski dışarıdan kamera).
- Riskler: orta-düşük. Körük açısı aracın yön değişiminden hesaplanır; yön sıçrarsa (hat ucunda dönüş) arka bölüm bir an fazla dönebilir (en çok 0.32 rad). Peron tarafı istasyon merkezine göre seçilir; hat uçlarında yanlış taraf açılırsa bildir.

## v105 — 01.12.2026 (test bekliyor)
- **C tuşu = bakış açısı (Ö0):** 3. kişi → 1. kişi → sinematik → 3. kişi döngüsü; geçişte kısa karartma ve "Bakış: …" bildirimi.
- **1. kişi:** oyuncunun gözünden (1.62 m), gövde görünmez, fareyle doğrudan bakış, yürürken hafif sağa-sola sallanma. Scooter'da da çalışır.
- **Sürücü gözü:** araç sürerken 1. kişi, ön camın önünden sol koltuk hizasında bakar; fareyle yana bakabilirsin (±80°), bırakınca bakış yavaşça yola döner. V tuşu (arka/kaput kamerası) 3. kişide aynen çalışır.
- **Sinematik:** dar açılı, yavaş takip eden kamera; 10-20 saniyede bir kendiliğinden çekim değişir: geniş arka, yan profil, alçak açı, sabit sokak kamerası (sen yaklaşıp geçersin, uzaklaşınca ileride yeniden kurulur, uzaktayken yakınlaştırır). Binaların içine girmez.
- Tramvay/dolmuş/otobüs/metrobüs yolculuğunda o aracın kendi kamerası geçerli; Mısır Çarşısı içinde ve vapur salonunda sinematik yerine normal kamera. Bakış kayda yazılmaz, oyun hep 3. kişide açılır.
- **Kapatma:** `world3d/bakis3d.gd` `const ENABLED: bool = true` → `false`.
- Riskler: düşük-orta. Sürücü gözü bazı araç modellerinde kaputa çok yakın/uzak görünebilir (`_driver` içindeki `fwd * 1.25`, `1.2` yükseklik); 1. kişide yokuş ve üst geçitte göz yüksekliği oyuncu konumundan gelir.

## v104 — 01.12.2026 (test bekliyor)
- **Kavisli köşe balkonları (Ö3b):** Moda, Fenerbahçe, Bahariye, Kadıköy ve Beşiktaş'ta köşesi pahlı apartmanların köşe balkonu artık üçgen değil; köşeyi yumuşakça dönen çeyrek daire balkon dizisi, iki cephedeki balkona bağlanıyor. Moda'da ince ferforje + bembeyaz döşeme altı, Beşiktaş'ta çoğunlukla dolu beyaz parapet; bazı katlarda saksı.
- **Üsküdar köşe cumbası:** köşedeki ahşap evlerin çoğunda köşeyi 45° kesen, iki sokağa birden taşan ahşap cumba — üç yüzünde beyaz çerçeveli pencere, altında oymalı payandalar.
- **Çınar sırası:** Moda, Bahariye ve Fenerbahçe caddelerinde (Kadıköy ve Beşiktaş'ta seyrek) kaldırımda ağaç çukuru, alacalı çınar gövdesi ve yola doğru taşan topak yeşil taç. Ağaç gövdesine çarpılır.
- **Mavi branda tezgâh:** Beşiktaş ve Kadıköy çarşısında boş kaldırımlarda manav tezgâhı: meyve kasaları, mavi branda sundurma, malın yarısı brandayla örtülü, kartondan fiyat tabelası.
- Oranlar `data/semtler.json`: `"kavisli_kose"`, `"cinar"`, `"branda"`.
- **Kapatma:** `world3d/kose3d.gd` `const ENABLED: bool = true` → `false` (hepsi birden v103 görünümüne döner).
- Riskler: orta-düşük. Çınar tacı balkon/cumba ile hafifçe iç içe geçebilir; ağaçlar ana mesh'te (gölge atar), Moda'da sahne üçgen sayısı biraz artar — FPS düşerse `data/semtler.json` içindeki `cinar` değerlerini küçült.

## v103 — 01.12.2026 (test bekliyor)
- **Eminönü çarşısı (Ö3, referans görsellerden):** Eminönü, Sirkeci, Aksaray, Kadıköy Çarşı ve Beşiktaş'ta dükkânlı binaların zemin katında artık kesintisiz tente dizisi var — bordo, bej, koyu yeşil, cephe boyunca boşluksuz ve daha derin.
- **Dükkân önüne taşan mal:** koli yığınları, üstü renkli mallarla dolu sergi tezgâhları (bazısı mavi brandayla örtülü), kova/çuval sıraları; tentelerin kenarından sarkan renkli tekstil.
- **Bayrak tabelalar:** tentenin üstünde sokağa dik çıkan renkli panolar.
- Oran `data/semtler.json` içindeki `"carsi"` alanıyla (Eminönü 0.9, Sirkeci ve Aksaray 0.6, Kadıköy Çarşı 0.5, Beşiktaş 0.35).
- **Kapatma:** `world3d/carsi3d.gd` `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Mallar ve tezgâhlar çarpışmaya kayıtlı değil (içinden geçilir); dar kaldırımda yayalar tezgâhın içinden yürüyebilir. Bayrak tabelada yazı yok.

## v102 — 01.12.2026 (test bekliyor)
- **Üsküdar ahşap evleri (Ö3, referans görsellerden):** Üsküdar'ın iç mahallelerinde ve sahilinde eski evlerin çoğu artık alçak, yayvan ahşap ev: zemin kat kâgir (moloz taş ya da tuğla renginde düz duvar), üstte 1-2 kat.
- **Yatay ahşap kaplama:** üst katlar kahve/okra tonlarında belirgin bindirme tahtalı (tahtadan tahtaya ton farkı); bazıları krem sıvalı. Pencerelerin yanında neredeyse hep açık ahşap kepenk (yeşil ya da kahve).
- **Geniş saçak:** 0.9 m taşan kiremit saçak, altında koyu ahşap saçak tablası ve alın tahtası.
- Cumba, ahşap kapı, göbekli parmaklık v96'dan gelir. Oran `data/semtler.json` içindeki `"ahsap_ev"` alanıyla (Üsküdar 0.85).
- **Kapatma:** `world3d/ahsap_ev3d.gd` `const ENABLED: bool = true` → `false`.
- Riskler: orta-düşük. city.gdshader küçük bir dal daha aldı. Çatıya kadar çıkan cumbanın sundurması geniş saçağın altından biraz görünebilir; ahşap evler eski 3 katlı evlerden alçak olduğu için yan duvarda boş kalkan duvar artabilir.

## v101 — 01.12.2026 (test bekliyor)
- **Kapalı cam balkonlar (Ö3, Beşiktaş referansı):** "camekânla kapatılmış" balkonlar artık duvar renkli kutu değil — alt yarısı sıvalı parapet, üstü boydan koyu cam, beyaz PVC kayıtlar (dikey bölmeler + vasistas hizasında yatay kayıt), üstte sıvalı kuşak; camların ardında tül perde, yarıya inmiş storlar, arada açık bir kanat.
- **Beşiktaş'ta çok, Bahariye'de sık:** Beşiktaş'ta balkonların %60'ı, Bahariye-Caddebostan'da %45'i kapatılmış; diğer semtlerde eskisi gibi %25. Oran `data/semtler.json` içindeki `"kapali_balkon"` alanından.
- **Kapatma:** `world3d/kapali_balkon3d.gd` `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Kapalı balkon gece içeriden ışık yakmaz; perdeler gündüz de aynı görünür.

## v100 — 01.12.2026 (test bekliyor)
- **Kadıköy/Moda apartmanları (Ö3, referans görsellerden):** Moda, Fenerbahçe, Bahariye, Kadıköy Çarşı ve Yeldeğirmeni'nde apartmanların bir kısmı artık 1950-70 Moda apartmanı: pastel düz sıva (hardal, krem, açık mavi, bej, adaçayı, gül kurusu).
- **Yatay geniş pencereler:** 3 m'lik, üç bölmeli beyaz doğramalı pencereler; her pencerenin üstünde beyaz dış sarmal panjur kutusu, panjurların bir kısmı yarıya ya da sonuna kadar inik.
- **Balkonlar:** cumba ve camla kapatılmış balkon yok; her katta ortada açık, ince ferforje korkuluklu balkon. Düşük eğimli kırma kiremit çatı daha sık.
- **Kafeler:** zemin kat tenteleri krem, yeşil ya da kahve; çoğunun altında kaldırımda iki küçük masa ve sandalyeler.
- Semt başına oran `data/semtler.json` içindeki `"moda_cephe"` alanıyla ayarlanır.
- **Kapatma:** `world3d/moda3d.gd` `const ENABLED: bool = true` → `false`.
- Riskler: orta. city.gdshader yine değişti (yeni pencere türü); shader hatası olursa binalar pembe görünür. Kafe masaları çarpışmaya kayıtlı değil; ortadaki balkon iki pencerenin arasına denk gelir (balkon kapısı gibi okunur).

## v99 — 01.12.2026 (test bekliyor)
- **Tarlabaşı yıpranmış görünüyor (Ö3, referans görsellerden):** Tarlabaşı-Dolapdere'de taş ve apartman binalarının çoğu, Kasımpaşa'da yarısı artık yorgun: sıva yer yer büyük lekeler hâlinde dökülmüş, altından kırmızı tuğla örgü görünüyor; kopmuş sıva kenarları, yukarıdan inen su izleri, dipte kir. Duvar rengi solgun bej-gri.
- **Pencereler:** pervazlar solmuş, bazı pencereler tahtayla kapatılmış (gece ışık yanmaz), pencere yanlarında soyulmuş yeşil boyalı panjurlar; zemin kattaki inik kepenkler de soyulmuş yeşil.
- **Hayat:** bu binalarda kapalı çıkma iki kat daha sık; sokağın üstünden karşı binaya çamaşır ipleri ve balkonlarda asılı çamaşır neredeyse her yerde.
- Yıpranma oranı semt başına `data/semtler.json` içindeki `"yipranma"` alanıyla ayarlanır (0 yok, 1 her bina).
- **Kapatma:** `world3d/yipranma3d.gd` `const ENABLED: bool = true` → `false` (shader etkisi de kendiliğinden kalkar).
- Riskler: orta. Gölgelendiriciye (city.gdshader) yeni gürültü fonksiyonu eklendi; Godot shader derleme hatası verirse binalar pembe/beyaz görünür — o durumda bu sürümü bildir. Tuğla lekesi pencere modülünü bilmez, bazen pencerenin hemen kenarından geçer.

## v98 — 01.12.2026 (test bekliyor)
- **Beyoğlu/Cihangir taş apartmanları (Ö3, referans görsellerden):** cephenin ortasındaki pencere aksında artık her katta gerçek bir balkon var — 0.9 m dışa çıkan döşeme, ferforje korkuluk ve altında iki taş konsol (payanda). Diğer pencerelerde ara sıra sığ Fransız balkonu (en çok birinci katta).
- **Köşe binalar:** pahlı köşede 1. ve 2. katta köşeyi dolaşıp iki sokağa da taşan dökme demir balkon kuşağı; üst katlarda köşegen yüzde konsollu küçük balkonlar.
- **Köşe kulesi başlığı:** köşe binanın çatısında, köşegen yüzde kornişin üstüne yükselen taş atika ve koyu madalyon penceresi — sokaktan bakınca köşe binayı belli eder.
- **Bodrum ışıklıkları:** kaldırım hizasında parmaklıklı dar bodrum pencereleri.
- **Kapatma:** `world3d/tas_apartman3d.gd` `const ENABLED: bool = true` → `false` (eski Fransız balkonlar ve üçgen köşe balkonları).
- Riskler: düşük-orta. Köşe kuşağının uç korkuluğu ile cephedeki klima/tabela nadiren iç içe geçebilir; iki karoluk parselde orta aks balkonu cephe ortasında değil giriş karosunun ortasında durur.

## v97 — 01.12.2026 (test bekliyor)
- **Sokak babaları (Ö3, referans görsellerden):** eski semtlerin kaldırımlarında, bordürün hemen içinde 1.5 m arayla dizili babalar — arabalar kaldırıma çıkamasın diye.
- **Semte göre tip:** Balat/Fatih'te kubbe başlı beton babalar (dipleri kirli, arada bir tanesi sökülmüş), Beyoğlu'nda beton ve siyah dökme demir karışık, Kadıköy/Moda'da halka bantlı topuzlu siyah demir babalar; Ege kasabasında ve güney apartmanlarında seyrek, kenar mahallede hiç yok.
- Dar sokaklarda sık, caddelerde daha seyrek. Büfe, çay ocağı, park etmiş motor ve elektrik direğinin önü boş bırakılır; otobüs durağı ve bariyer olan kaldırımda baba yok.
- **Kapatma:** `world3d/babalar3d.gd` `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Babalar çarpışmaya kayıtlı değil (yaya ve oyuncu içinden geçer); bazen kiralık scooter ya da sokak durağıyla aynı yere denk gelebilir.

## v96 — 01.12.2026 (test bekliyor)
- **Balat evleri yenilendi (Ö3, referans görsellerden):** eski evlerin (Balat, Fener, tarihi yarımada) duvarları artık doygun, hafif solmuş Balat renklerinde — terrakota, hardal, gök mavisi, çam yeşili, gri-mavi, turkuaz, somon.
- **Koyu ahşap cumbalar:** eski evlerin çoğunda cephenin ortasından 0.8 m taşan ahşap cumba var; ya çatıya kadar çıkıyor (üstünde küçük kiremit sundurma) ya da 1-2 kat sürüp üstünde saksılı, ferforje korkuluklu bir balkon oluyor. Altında üçgen oymalı ahşap payandalar, katlar arasında ahşap bantlar. Bazı cumbalar duvar rengine boyalı. Gece cumba pencerelerinde ışık yanar.
- **Zemin kat elle çizildi:** taş subasman, krem söveli ahşap çift kanat kapı ve camlı tepe penceresi (bazısında kapı lambası), iki pencere ve önlerinde Balat'ın **göbekli (dışa bombeli) demir parmaklıkları**; bazı evlerde bir pencerenin yerinde gri kepenkli küçük dükkân.
- Üst katlarda krem kat silmeleri, tuğla bacalar daha sık. Apartman cumbalarının altına da payanda eklendi.
- **Kapatma:** `world3d/cumba3d.gd` `const ENABLED: bool = true` → `false` (v31 eski ev görünümü).
- Riskler: düşük-orta. Çatıya kadar çıkan cumbanın kiremit sundurması saçağın içinden hafifçe taşabilir; eski evlerin zemin kat pencereleri gece ışık yakmaz; köşe evlerde iki cephede de kapı olur.

## v95 — 01.12.2026 (test bekliyor)
- **Otobüsün içi (Ö2b):** cadde otobüsüne binince orta kapının önünde ayakta, kayışa tutunmuş olarak içeriden bakarsın (yukarı bakınca kendi kolunu görürsün). Fareyle etrafa bak, V ile dışarıdan kamera.
- **Belediye otobüsü ayrıntıları:** sarı dikey direkler ve kırmızı durak düğmeleri, tavan boruları ve sallanan kayışlar, mavi plastik koltuklar (çoğu dolu), orta kapı karşısında tekerlekli sandalye alanı, arkada basamaklı yüksek bölüm, cam bölmeli şoför kabini, ön kapıda yanıp sönen kart okuyucu, pencere üstünde parodi reklamlar (Trendoş, Doyurgan, Turkcel, Cıvıl).
- **Ön üstte turuncu LED:** "SONRAKİ: <durak adı>"; E ile durak isteği yapınca "DURACAK" yanıp söner, durakta durağın adı yazar.
- **Kalabalık saate göre:** 07-10 ve 17-20 arası tıklım tıklım (14 kişi ayakta), diğer saatlerde seyrek. Fren ve kalkışta ayaktakiler hep birlikte öne-arkaya eğilir; durakta kapılar içeriden açılır. Şoför ara sıra "Arkaya doğru ilerleyelim!" der.
- **Kapatma:** `world3d/otobus_ici3d.gd` `const ENABLED: bool = true` → `false` (dışarıdan başlamak için `DEFAULT_IN = false`).
- Riskler: orta-düşük. Kapılar içeriden hep sağ yanda açılır (durak sol yandaysa dışarıdaki kapı animasyonuyla uyuşmaz). Bazı ayaktaki yolcular koltuk kenarına hafif girebilir. Metrobüs ve taksi içi henüz yok.

## v94 — 01.12.2026 (test bekliyor)
- **Dolmuşun içindesin (Ö2):** dolmuşa binince kamera artık senin koltuğunda — ikinci sırada, koridor yanında oturuyorsun; aşağı bakınca lacivert üniformalı gövdeni ve dizlerini görürsün. Fareyle etrafa bakarsın, dolmuş dönünce bakışın da onunla döner.
- **İçeride ne var:** bıyıklı şoför elleri direksiyonda, dikiz aynasında viraja göre sallanan kırmızı tespih + nazar boncuğu, torpidoda dantel örtü ve mendil kutusu, kayan yazılı radyo ("ARABESK FM · Batsın bu dünyaaa", "TRAFİK RADYO · E-5 kilit..."), arkaya bakan ilk sırada gazeteli amca ve teyze (sana bakıyorlar), kapı yanında tavandaki tutamağa tutunup sallanan ayaktaki yolcular, dolu arka sıra.
- **Para elden ele:** bindiğinde paran yolcuların elinden geçerek şoföre gider; yolculuk boyunca ara sıra arkadan para gelir ("İki tam bir öğrenci!").
- **V tuşu:** içeriden ↔ dışarıdan kamera. İçeriden bakarken dolmuşun dış gövdesi gizlenir, camlardan şehir görünür. Gece tavan lambası yanar.
- **Kapatma:** `world3d/dolmus_ici3d.gd` `const ENABLED: bool = true` → `false` (eski dışarıdan yolculuk). Binince dışarıdan başlamak için aynı dosyada `DEFAULT_IN = false`.
- Riskler: orta-düşük. Yokuşta gövde eğikken bakış yatay kalır (hafif kayma hissi). İnerken kamera bir kare koltukta kalıp oyuncunun arkasına zıplar. Çok yakındaki bina duvarları camdan içeri girmiş gibi görünebilir.

## v93 — 01.12.2026 (test bekliyor)
- **Kiralık scooter ağı (Ö1):** artık istasyon aramana gerek yok. Kaldırımlarda, meydanlarda, iskele/durak önlerinde etrafında ~30 yeşil **Martaş** ve turuncu **BinBen** scooter park etmiş duruyor. Yanına gidince "F: kirala (açılış 15 ₺, dk 4 ₺, şarj %xx)"; üstünde marka + şarj yazısı çıkar.
- **Sürerken HUD:** marka, geçen dakika, biriken ücret ve şarj. Şarj %10'un altına inince "yavaş mod", biterse scooter durur; bakiyen ücreti karşılamazsa firma kilitler. F ile inersin.
- **Bıraktığın yerde kalır:** F ile bırakınca scooter tam orada park eder, sonra dönüp yine binebilirsin. Cadde ortası, yaya geçidi, durak önü, tramvay rayı ya da köprüde bırakmaya kalkarsan uyarı gelir; 4 sn içinde tekrar F ile zorla bırakırsan bir meslektaşın görüp 250 ₺ ceza yazabilir ("Abi sen de mi?").
- **Sokak mizahı:** bazı scooter'lar yere yatırılmış (F ile kaldırırsın, Vicdan +1), bazıları rıhtımdan denize atılmış (F: firmaya bildir), gidonlarına martılar konmuş (yaklaşınca havalanır). Kaldırımda **ikili binen gençler** gezer: E ile durdur → uyar / 500 ₺ ceza / kask sor.
- **Telefon > Harita:** yakındaki kiralık scooter'lar yeşil/turuncu noktalarla, en yakınının uzaklığı yazılı. Gece sürerken scooter'ın farı yolu aydınlatır. Yeni başarım: "Kaldırımın Efendisi" (10 kiralama).
- **Kapatma:** `world/scooter_agi.gd` `const ENABLED: bool = true` → `false` (eski davranış: yalnız scooter mekânında F). Yalnız 3D görünüm için `world3d/scooter3d.gd` ENABLED.
- Riskler: orta. Kaydederken/yüklerken ve dolmuş/otobüs/taksi/araca binerken scooter ücreti kesilip bırakılır. Uzaklaşınca (325 m) scooter'lar yakına yeniden dağılır, senin bıraktığın da dahil. Dar ara sokaklarda kaldırım şeridi bina dibine çok yakın düşebilir.

## v92 — 01.12.2026 (test edildi ✓ 01.12, sorun yok)
- **Haliç'e kendi vapuru (U3m-b):** Haliç hatlarındaki vapurlar artık Boğaz vapurunun kopyası değil; daha kısa (~27 m) ve dar "Haliç tipi" gövde: lacivert alt gövde, mavi şerit, beyaz-mavi baca, kısa üst kat ve küçük köprü üstü, pruvada babalar.
- Bordada "HALİÇ", "AYVANSARAY", "FENER", "HASKÖY", "SÜTLÜCE" gibi adlar yazar.
- Güvertede yürüme, merdivenler, salon, banklar, kemancı ve çaycı aynen çalışır — hepsi küçük gövdeye sığacak biçimde ölçeklenir; iskeleye yanaşma ve iskele tahtası pruva ucuna göre hizalı kalır.
- **Kapatma:** `world3d/halic_vapur3d.gd` `const ENABLED: bool = true` → `false` (Haliç vapurları yine Boğaz vapuru boyunda).
- Riskler: orta. Küçük gövdede güverte yolcuları, banklar ve salon sıraları %15-25 daralmış görünür (insan modelleri de biraz incelir; oyuncu değişmez). Güvertede ileri-geri yürüme hissi biraz yavaşlar. Gece seyir fenerleri ölçekle birlikte içeri kayar.

## v91 — 01.12.2026 (test edildi ✓ 01.12, sorun yok)
- **Gece trafiği seyrelir (U6b):** saat 22'den sonra cadde arabalarının bir kısmı kaldırım kenarına yanaşıp park eder, farları söner; 01:00-05:00 arası arabaların yarıya yakını park hâlinde, sokaklar sakinleşir. Sabah 06:30'dan sonra birer birer çıkıp trafiğe karışırlar.
- Park edenler kavşağa, yaya geçidine, otobüs durağına ve birbirine çok yakın durmaz; gözünün önünde aniden durmazlar (en az 60 m uzakta park ederler).
- Park etmiş araç şeridi tıkamaz: arkadakiler takılmadan yanından geçer, sana korna çalmaz, satıcılar boş arabanın camına gitmez.
- **Çarpışma boyu türe göre:** sürerken motosikletli kuryeye artık daha yakından geçebilirsin; otobüs, metrobüs, itfaiye ve çöp kamyonu daha uzun gövdeyle çarpışır.
- **Kapatma:** `world/gece_trafik.gd` `const ENABLED: bool = true` → `false` (çarpışma boyu değişikliği `main.gd` `_drive` içinde, ayrı kapatma yok).
- Riskler: orta-düşük. Çok geniş caddelerde park aracı kaldırıma biraz taşmış görünebilir; bölge değişince park edenler sıfırlanıp yarım dakikada yeniden dağılır.

## v90 — 01.12.2026 (test edildi ✓ 01.12, sorun yok)
- **Cadde duraklarında artık insanlar bekliyor (U4c):** gündüz her camlı cadde durağında 1-3 kişi bekler; sabah ve akşam iş saatinde kalabalık artar, gece durak boşalır.
- **Bekleyenler gerçek otobüse biner:** trafikteki otobüs durağa yanaşıp kapılarını açınca bekleyenler ön kapıya yürüyüp biner; en uzaktaki yolcu yetişene kadar otobüs birkaç saniye fazladan bekler (arkadaki trafik de bekler).
- **İki durak sistemi birleşti:** cadde durağının 25 m yakınındaki eski sokak duraklarına artık "hayalet" otobüs gelmiyor; oradaki bekleyenler de hattın gerçek otobüsüne biner. Ara sokak duraklarına eski otobüs eskisi gibi gelir.
- Yakındaysan ya da otobüsteysen ara sıra biniş anı ("Duraktan 3 kişi bindi; kart okuyucu 'Tekrar okutunuz' dedi...").
- **Kapatma:** `world/durak_binis.gd` `const ENABLED: bool = true` → `false`.
- Riskler: orta-düşük. Yolcu kapıya yürürken bir an yola iner; otobüs kalkarken geç kalan biri kapı noktasında kaybolabilir. Cadde durağıyla sokak durağı çok yakınsa ikisinin bekleyenleri aynı otobüse yürür.

## v89 — 01.12.2026 (test bekliyor)
- **Cadde otobüsleri artık dolu ve kapılı (U4c-e):** yakındaki otobüslerin camlarında pencere kenarında oturanlar (bazısı telefonda), orta kapı önünde boruya tutunan ayaktakiler, ön camda şoför; gece tavan lambası yanar.
- **Durakta kapılar açılır:** otobüs durağa yanaşınca durağa bakan yandaki ön ve orta kapının kanatları önce dışa çıkar, sonra yana kayar; boşlukta sarı direk, basamak, ön kapıda kart okuyucu ve kapıdaki yolcu görünür. Kalkmadan önce kapanır.
- **İnen yolcular:** kapı açılınca orta kapıdan 1-3 kişi iner, kaldırıma çıkıp yürüyerek uzaklaşır.
- **Kapatma:** `world3d/otobus_kapi3d.gd` `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Yalnız görsel; otobüs mantığına dokunmaz. Yokuşta kapı kanatları gövdeden birkaç cm kayık görünebilir; inen yolcu bir durak direğinin içinden geçebilir.

## v88 — 01.12.2026 (test bekliyor)
- **Simitçi arabaları (U6b):** gündüz (06:00-21:00) çevrende 5 kırmızı camlı simit arabası kaldırımda itiliyor: vitrinde üst üste simitler, açma tepsisi, iki bisiklet tekerleği, bazılarında kırmızı-beyaz şemsiye, arkada önlüklü simitçi.
- Arabalar binaya bakan kaldırım şeridini izler: köşede döner, bina bitince ucundan dolaşır, çıkmazda geri döner. Arada durup "Simiiit! Taze simiiit!" diye bağırır; önünü kesersen bekler ("Pardon abi, bir müsaade").
- **E:** simit (15 ₺, enerji +4), açma (20 ₺, enerji +5) ya da **ruhsatına bak** — ruhsatsızsa: uyar / el koy (amir +2, vicdan −2) / görmezden gelip simit al.
- **Kapatma:** `world/simit_arabasi.gd` `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Arabalar çarpışmasız (içinden geçebilirsin); köşe dönüşünde bir an yola taşabilir. Uzaklaşınca yakınına yeniden doğar — bazen gözünün önünde belirebilir.

## v87 — 01.12.2026 (test bekliyor)
- **Metrobüs üst geçidi artık gerçekten yürünüyor (U4c-b):** yan merdiven kulesine doğru yürüyünce basamakları tek tek çıkarsın; döşemede yolun üstünden karşıya geçer, öbür kuleden inersin. Işınlanma yok (eski E menüsü yedek olarak duruyor).
- **Turnike:** döşemenin ortasından perona inen merdivene girerken kart basılır (27 ₺). Perondan merdivenle çıkan zaten içeride sayılır, karşı kaldırıma ücretsiz iner.
- Döşemede durup 3 sn aşağı bakınca trafik anı ("Trafik bir kolye gibi…"); her istasyonda battaniyesinde **seyyar kablo satıcısı** — E: kablo/kılıf al, muhabbet et ya da ruhsat sor (satıcı rekor sürede toplanır).
- Kamera geçitteyken çatının altında kalır; merdiven saçağı baş payı için yükseltildi. Yeni başarım: **"32 Basamak"** (geçide 10 kez yürüyerek çık).
- **Kapatma:** `world/ust_gecit.gd` `const ENABLED: bool = true` → `false` (merdivenler yalnız görüntü olur, geçiş eskisi gibi E menüsüyle).
- Riskler: orta. Merdiven dibi kaldırımda değil de yolun üstündeyse inince en yakın kaldırıma alınırsın; yokuştaki istasyonlarda oyuncu basamağın birkaç cm üstünde/altında görünebilir. Takılırsan (yürüyemiyorsan) ekran görüntüsü at.

## v86 — 01.12.2026 (test bekliyor)
- **BiTaksim artık telefonda ayrı uygulama (U5c):** ana ekran iki sayfa oldu — **0** tuşu sayfa çevirir; 2. sayfada **1 Harita**, **2 BiTaksim**. (Dikkat: Harita artık ana ekranda 0 değil, 0 → 1.)
- BiTaksim ekranı: taksinin durumu (yolda / kapıda), işaretli hedef, tahmini ücret ve süre. **1** taksi çağır, **2** hedef seç (Harita'yı açar), **3** şoföre yaz ("Köşedeyim." — hangi köşe olduğu belirtilmedi), **4** iptal nasıl olur.
- **Taksi köşe dönerek gelir:** çağrılan taksi artık tek eksende düz değil, yol karoları üzerinden 40-85 m uzaktan sokakları izleyip köşelerde yumuşakça dönerek, şeridin sağından gelir. Uygun yol bulunamazsa eskisi gibi düz gelir.
- **Kapatma:** taksinin yol ağından gelişi → `world/taksi_rota.gd` `const ENABLED: bool = true` → `false`. (Uygulama sayfası kapatılamaz ama yalnız telefon arayüzü.)
- Riskler: orta. Telefon tuş düzeni değişti; kısa yollar alışkanlığı bozulabilir. Taksi çok dar/çıkmaz sokakta garip dönerse ekran görüntüsü at.

## v85 — 01.12.2026 (test bekliyor)
- **Ambulansa yol ver (U6b):** trafikteki ambulans ve itfaiye artık gerçekten "acil": önündeki ~30 m içindeki araçlar sağa çekilip durur, acil araç şeridin ortasından sollayarak geçer, kırmızı ışıkta beklemez (sana ve yaya geçidindeki yayaya yine durur).
- **Siren sesi:** yakından geçen ambulans/itfaiyeden iki tonlu (hi-lo) siren duyulur; uzaklaştıkça kısılır, ~140 m'de susar.
- Yanından geçerse arada bir laf: "Çakarı gören herkes bir anda örnek sürücü oldu. 10 saniyeliğine."
- **Kapatma:** `world/acil_arac.gd` `const ENABLED: bool = true` → `false` (yol verme ve ses kapanır; araçlar yine görünür).
- Riskler: düşük-orta. Acil araç kenara çekilen araçların içinden geçmez, yanından geçer; dar köprülerde üst üste biniyormuş gibi görünürse ekran görüntüsü at.

## v84 — 01.12.2026 (test bekliyor)
- **Trafik artık sadece sedan değil (U6):** sıradan arabaların bir kısmı yerine kasklı kurye ve kırmızı "Doyurgan" kutulu **kurye motosikletleri** (en sık), turuncu "Trendoş Kargo" bantlı **panel kamyonetler**, önünde sarı SERVİS levhası yanan **servis minibüsleri**, yeşil sıkıştırıcılı, arkasında basamakta turuncu yelekli görevli taşıyan **çöp kamyonları**, **112 ambulanslar** ve tavanında merdiven olan **itfaiye araçları**.
- Ambulans ve itfaiyenin tavan çakarları kırmızı-mavi yanıp söner, çöp kamyonunda turuncu döner lamba; gece daha parlak.
- Hızlar türüne göre: kurye ve ambulans hızlı, çöp kamyonu ağır — arkasında doğal kuyruk oluşur.
- **Kapatma:** `world3d/arac_cesit.gd` `const ENABLED: bool = true` → `false` (herkes yine sedan/taksi).
- Riskler: düşük. Yalnız 3D görünüm ve bir kerelik hız çarpanı; 2D'de çarpışma boyu hâlâ sedan kadar (motosiklet de araba kadar yer kaplar).

## v83 — 01.12.2026 (test bekliyor)
- **Metrobüs tıklım tıklım (U4c-a):** yakındaki metrobüslerin camlarında ayakta sıkışmış kalabalık, cam kenarında oturanlar (bazısı telefonda), tavanda sarı tutunma kayışları. Gece tavan lambası şeridi yanar.
- **Kapılar açılıyor:** istasyonda yalnız **perona bakan** taraftaki 3 çift kapı kayarak açılır; kapı boşluğunda içerisi ve kapıya yığılmış yolcular görünür, kalkmadan kapanır.
- **Peron kalabalığı (U4c-d):** ada peronlarda sarı çizginin gerisinde yola bakıp bekleyen yolcular (uç istasyonlarda daha kalabalık). Metrobüs gelince önce inenler çıkıp orta merdivenden üst geçide tırmanır, sonra bekleyenler en yakın kapıya koşturur; kapı kapanırken yetişemeyen peronda kalır. Boşalan peron, üst geçitten inenlerle yavaş yavaş dolar.
- Sen de perondaysan arada bir laf: "Arkadaşlar ilerleyin, içerisi bomboş!" vb.
- **Kapatma:** `world3d/metrobus_kapi3d.gd` `const ENABLED: bool = true` → `false` (eski düz gövde, boş peron).
- Riskler: orta. Kapı tarafı metrobüsün istasyon eksenine göre konumundan hesaplanır; yanlış tarafta açılırsa ekran görüntüsü at. Peron yolcuları yalnız görsel (çarpışma yok, içinden geçebilirsin).

## v82 — 01.12.2026 (test bekliyor)
- **Yemiş kuruyemişçileri (U3m-c):** Yemiş İskelesi'nin yanındaki üç kuruyemiş tezgâhına ~15 m yaklaşınca "E: kuruyemiş al". Menüde kavrulmuş fındık, Antep fıstığı, leblebi-üzüm, vapur için karışık çerez külahı (enerji verir, biraz zaman geçer), **tadımlık iste** (bazen bir tutam fındık, bazen "tadımlık bitti") ve zabıta işi olarak **fiyat etiketi denetimi** (günde bir kez amir +1).
- **El kaldırılan taksi kaldırıma yanaşır (U5c'nin bir parçası):** taksi yavaşlarken şeridin ortasında değil, yolun sağına ~2,5 m çekilerek durur; bıraktığında yavaşça şeride döner.
- **Kapatma:** kuruyemiş → `world/kuruyemis.gd` `const ENABLED: bool = true` → `false`; taksi yanaşması → `world/taksi_el.gd` `const KERB: bool = true` → `false`.
- Riskler: düşük. Tezgâh konumu iskelenin "pier" kaydından hesaplanır; ipucu çıkmazsa tezgâha biraz daha yaklaş.

## v81 — 01.12.2026 (test bekliyor)
- **Haliç Metro Köprüsü (U3m-a):** Haliç'in ortasında suda duran 3-4 karoluk anlamsız "köprü parçaları" kalktı (su oldu; vapurlar serbest). Yerine M2 metrosunun gerçek köprüsü: suyun 13 m üstünde iki hatlı beyaz tabliye, iki adet 64 m'lik H-pilon ve yelpaze askı halatları, suya inen ayaklar (Haliç vapuru rotalarından uzak tutulur), katener direkleri ve rayları, iki uçta kıyıda yeşil çatılı tünel ağzı (M2 yer altına girer).
- Arada bir **gümüş-yeşil M2 treni** tünelden çıkıp köprüden geçer, öbür uçta tünele girer; bir süre sonra karşı hattan geri gelir (2,5 dakikalık tur).
- Gece korkuluk lambaları ve pilon tepelerinde kırmızı ikaz ışıkları yanar. Uzaktan (2,5 km'ye kadar) pilon silueti görünür.
- **Kapatma:** `world3d/halic_metro3d.gd` → `const ENABLED: bool = true` → `false` (köprü çizilmez; su karoları kalır).
- Test: Galata Köprüsü'nden ya da Haliç vapurundan (Balat–Hasköy hattı köprünün altından geçer) batıya bak. Riskler: düşük. Köprüde yürünmez (karo yok); tünel ağzı blokları kıyıda 16 m'lik alanı kapatır.

## v80 — 01.12.2026 (test bekliyor)
- **Metrobüs (U4b):** Anadolu yakasında yeni bir D-100 kesiti: **Söğütlüçeşme–Fikirtepe–Uzunçayır–Acıbadem–Altunizade** (~1.3 km, Bahariye kavşağından kuzeye). 42 m genişliğinde otoyol: ortada beton New Jersey bariyerli, kırmızı asfaltlı metrobüs yolu; iki yanda ikişer şeritli araç trafiği, kesik şerit çizgileri, bariyer üstünde yeşil tel çit, ortada iki kollu yüksek aydınlatma direkleri (gece yanar).
- **Körüklü metrobüsler:** 18.5 m, iki gövde + körük, iki yanda kapılar, "34" LED tabela. İstasyonlar arasında şeritler ortaya yakın akar, istasyona gelirken ada peronun iki yanına açılır, hat uçlarında ortada birleşip geri döner. Her istasyonda 9 sn durur.
- **Üst geçitli istasyonlar:** ada peron (sarı kabartma şerit, bank, kart dolum makinesi, kırmızı alınlı saçak ve ışık bandı, "M FİKİRTEPE" levhaları), yolun iki yanındaki merdiven kulelerinden çıkılan camlı, çatılı üst geçit, perona inen orta merdiven, turnikeler; üst geçidin alnında istasyon adı ve parodi reklamlar (Turkcel, Trendoş, Doyurgan, Cıvıl).
- **Nasıl binilir:** yan merdivenin dibinde **E** → "Turnikeden geç, perona in (27 ₺)" ya da "karşıya geç" (yol bariyerli; karşı kaldırıma ancak üst geçitten geçilir). Peronda **E** → yön seç (Altunizade / Söğütlüçeşme) ve bekle; metrobüs gelince binersin, yolculukta sonraki istasyon yazar, istasyonda **E** ile inersin. Peronda zemin 35 cm yüksek.
- **Kapatma:** `world/metrobus.gd` → `const ENABLED: bool = true` → `false` (istasyon, bariyer, çarpışma kalkar; metrobüsler ortada durmadan gider). Yolu da tamamen kaldırmak için `data/routes.json`'dan `"mb1"` kaydını sil ve `data/tiles.png`'yi v79'dan geri al.
- Test: Kadıköy'e vapurla geç, telefon Harita'dan "Kadıköy Şifa Hastanesi"ni işaretle (koridorun güney ucu, Bahariye kavşağı) ya da taksiyle git; koridor oradan kuzeye uzanır. Riskler: orta. Godot'ta denenmedi; peron/merdiven yokuşta biraz gömülebilir, şehir mobilyası koridor kenarında merdiven dibine denk gelebilir, metrobüs şeritleri yol çizgisine göre birkaç cm kayabilir.

## v79 — 01.12.2026 (test bekliyor)
- **Sokakta taksiye el kaldır (U5b):** caddenin kenarında dururken sana doğru gelen trafikteki sarı taksi 60 m içindeyse ekranda "Taksi geliyor — E: el kaldır" yazar. **E** → "Taksiii!": taksi yavaşlayarak yanına gelip durur.
- Durunca şoför camı indirir: **"Nereye abi?"** — haritadaki işaretin (varsa), Ev ve şehrin bilinen yerleri (Eminönü, Karaköy, Kabataş, Beşiktaş, Kadıköy, Üsküdar iskeleleri). Seçince telefondaki BiTaksim'in pazarlık menüsü (taksimetre / pazarlık / "kısa yoldan gidelim") ve taksi içi yolculuk ekranı aynen gelir.
- Çok kısa mesafede şoför söylenir; menüyü kapatırsan taksi 40 sn bekler (E ile menüyü tekrar aç), sonra korna seslerine dayanamayıp gider. Varışta taksi görünür şekilde uzaklaşır.
- **Kapatma:** `world/taksi_el.gd` → `const ENABLED: bool = true` → `false` (yalnız telefondan BiTaksim kalır).
- Riskler: düşük-orta. Godot'ta denenmedi. Taksi kaldırıma yanaşmaz, şeritte durur (arkasındaki araçlar bekler — gerçekçi). Durakta otobüs bekleme menüsü varsa E önce onu açar.

## v78 — 01.12.2026 (test bekliyor)
- **Haliç vapuru (U3j):** Galata Köprüsü'nün batısındaki Haliç artık tek parça su: Unkapanı hizasında Haliç'i bölen, üstünde bina olan garip kara dili kaldırıldı. Haliç'te dört bacaklı zikzak hat: **Yemiş → Kasımpaşa → Balat → Hasköy → Ayvansaray**. Her bacakta bir vapur gidip geliyor; iskelede **E** ile sefer seç, aynı turnike/bilet (30 ₺), güverte, çay-simit, salon — hepsi Boğaz vapuru gibi.
- **Küçük Haliç iskeleleri:** büyük saat kuleli Boğaz iskelesi yerine kazıklar üstünde suya taşan tek katlı ahşap köşk (krem tahta, yeşil pervaz, kiremit çatı), suya bakan sundurma ve banklar, korkuluklu iskele köprüsü, lastik usturmaçalı yüzer duba, babalar, can simidi, gece yanan iki duba feneri. Ad tabelası hem karadan hem vapurdan okunur.
- **Yemiş iskelesinin yanında kuruyemişçiler:** kazıklı güvertede üç tenteli tezgâh, çuvallarda fındık, fıstık, kayısı, leblebi tepeleri ve satıcılar.
- Vapur iskelenin ekseninden gelip pruvasını dubaya yanaştırıyor; aynı iskeleyi kullanan ikinci hat dubanın yanına yanaşıyor. Ara iskeleye varınca **aktarma** bildirimi ("aynı iskeleden Balat vapuru kalkıyor"). Haliç bacaklarında güverte anları Haliç'e özgü (durgun su, Balat'ın renkli evleri, kürekçiler, fındık ikram eden yolcu...).
- **Kapatma:** iskele görünümü `world3d/halic_iskele3d.gd` → `const ENABLED: bool = true` → `false` (Haliç iskeleleri büyük iskele binasıyla çizilir). Haliç anları ve aktarma ipucu `world/vapur_hatti.gd` → `const HALIC: bool = true` → `false`. Hatların kendisi veridir (`data/routes.json` vapur9-12).
- Riskler: orta. Godot'ta denenmedi. Haliç havzası küçük (~700 m), bacaklar 30-60 sn sürüyor; iki bacağın rotası kesişiyor, vapurlar nadiren birbirinin içinden geçebilir. Kara dili kalktığı için Galata Köprüsü'nün batısındaki eski yürüme kestirmesi yok (Haliç'in batı ucundaki köprü duruyor). Kasımpaşa ve Hasköy'ün ikinci yanaşma yeri iskele ekseninden ~15° açılı.

## v77 — 01.12.2026 (test bekliyor)
- **Çarşıda çay ocağı (U3l):** Mısır Çarşısı'nın L koridorunun dönüş köşesindeki boş nişte artık Kadir Usta'nın çay ocağı var: L tezgâh, pirinç semaver, tezgâhta dizili ince belli bardaklar, önünde iki tabure, üstünde "ÇAY OCAĞI" levhası ve sıcak lamba.
- Nişin önünde **E**: ince belli çay (20 ₺), çay + simit (45 ₺) ya da **esnafa çay ısmarla** (120 ₺, koridordan "Eksik olma!" sesleri).
- Tezgâh katı: içinden geçilmiyor; gezinen kalabalık da tezgâhın önünde hedef seçmiyor.
- **Kapatma:** v75 ile aynı (`world3d/carsi_ici3d.gd` → `ENABLED`).
- Riskler: düşük. Godot'ta denenmedi. Gezinen biri köşeden geçerken nadiren tezgâhın ucundan geçebilir.

## v76 — 01.12.2026 (test bekliyor)
- **Mısır Çarşısı'nın içi kalabalık (U3k):** koridorda 26 kişi geziniyor: başörtülü teyzeler, kasketli amcalar, sırt çantalı gençler, fotoğraf makineli turistler. Yürürken kolları-bacakları sallanıyor, dükkân önlerinde durup tezgâha dönüp bakıyor, sonra L koridorun başka bir köşesine yürüyorlar.
- Dükkân tezgâhlarının arkasındaki kutu esnaflar yerine sokaktaki gibi beyaz önlüklü esnaf modelleri.
- Kalabalık yalnız sen içerideyken hareket ediyor (dışarıdayken hiç işlemci harcamıyor).
- **Kapatma:** v75 ile aynı satır: `world3d/carsi_ici3d.gd` → `const ENABLED: bool = true` → `false`. Yalnız kalabalığı kapatmak için aynı dosyada `const CROWD: int = 26` → `0`.
- Riskler: düşük. Godot'ta denenmedi. Kalabalığın içinden geçebilirsin (çarpışma yok); iki kişi aynı noktada durup birbirinin içine girebilir.

## v75 — 01.12.2026 (test bekliyor)
- **Mısır Çarşısı'nın içi (U3i):** taç kapının önünde "Mısır Çarşısı (taç kapı)" yazınca **E → içeri gir**. L biçimli kapalı çarşı koridoru: iki yanda dükkânlar, tezgâhlarda baharat tepeleri, lokum tepsileri, kuruyemiş sepetleri, kahve kavanozları; arka raflarda renkli kavanozlar, tavandan sarkan kurutulmuş biber ve patlıcan dizileri, rengârenk mozaik lambalar, yeşil levhalı yaldızlı tabelalar (Baharatçı Hilmi, Lokumcu Nazım Efendi, Kayısıcı Malatyalı Eşref...). Kademeli tonoz tavan, kırmızı-krem kemer bantları; gündüz tepe pencerelerinden ışık süzülüyor, içerisi sıcak lambalarla aydınlık.
- Esnaf ara ara laf atıyor ("Gel abi, tadına bak, almasan da olur!"). Dükkânın önünde **E**: günde bir bedava tadımlık, alışveriş (baharat, lokum, kayısı-leblebi, kahve, nazarlık), **fiyat etiketi denetimi** (zabıta işi; eksik etiket çıkarsa sözlü uyarı sayılır) ve sohbet. Kapıya dönüp **E → dışarı çık**.
- **Balık-ekmek teknesine sipariş:** teknelerin önündeki rıhtımda **E** → balık-ekmek, balık-ekmek + turşu suyu, sadece turşu suyu ya da ustayla laf atma.
- **Başarımlar:** "Güvercinlerin Muhtarı" (10 tabak yem), "Kanatlı Seçmen" (50 tabak yem).
- **Kapatma:** çarşı içi `world3d/carsi_ici3d.gd` → `const ENABLED: bool = true` → `false` (çarşıya girilmez, bina eskisi gibi dolu). Tekne siparişi `world3d/eminonu3d.gd` ENABLED ile birlikte kapanır.
- Riskler: orta. Godot'ta denenmedi. İçeride kamera dar koridorda 3 m'ye kadar yaklaşıyor; köşe birleşiminde küçük bir boş köşe (niş) var. Kayıt çarşının içindeyken alınırsa yüklemede otomatik olarak içeride başlarsın. Haliç'teki Yemiş iskelesi bu sürüme sığmadı (U3j olarak listede).

## v74 — 01.12.2026 (test bekliyor)
- **Güvercinlere yem (U3h):** cami/meydan sürülerinin yanındaki şemsiyeli yemciye yaklaş, ekranda "Güvercin yemcisi" yazınca **E → bir tabak yem (10 ₺)**; en çok 3 tabak taşıyabilirsin.
- Elinde yem varken sürünün yanında (16 m) **E → yem at**: güvercinler 15 saniye boyunca ayağının dibine koşuşup gagalıyor, bu sürede senden ürkmüyorlar. Sonra yavaş yavaş eski yerlerine dağılıyorlar.
- Esprili bildirimler (ayakkabına konan güvercin, öne geçen şişman güvercin...). İstatistiğe "guvercin_yem" sayacı eklendi (ileride başarım için).
- **Kapatma:** `world3d/guvercin3d.gd` → `ENABLED = false` (sürüler, yemci, E ve ekran yazısı birlikte kapanır).
- Riskler: düşük. Godot'ta denenmedi. Yemci bir mekânın çok yakınına düştüyse E önce mekân menüsünü açar.

## v73 — 01.12.2026 (test bekliyor)
- **Mısır Çarşısı binası (U3g):** Yeni Camii meydanının batısında L biçimli, kurşun kubbeli taş çarşı. Dış cephede kemerli dükkân ağızları, renkli tenteler, önlerinde baharat çuvalları; üstte kemerli pencereler ve korniş. Meydana bakan yüzde yüksek taç kapı ve "MISIR ÇARŞISI" yazısı. Bina dolu (içinden geçilmez), mekân kapısı taç kapının önünde.
- **Balık-ekmek tekneleri:** Sallantı Balık-Ekmek mekânının önündeki kıyıda üç süslü tekne (yaldızlı küpeşte, kırmızı/yeşil/mavi gövde, saçaklı tente, "SALLANTI · DALGA REİS · UZUN HAMSİ" tabelaları). Dalgayla yalpalıyorlar, ızgaradan duman tütüyor, önlüklü balıkçı uskumru çeviriyor; rıhtımda alçak masalar, tabureler ve balık-ekmek yiyenler. Gece tente lambaları yanıyor.
- **Kapatma:** `world3d/eminonu3d.gd` → `const ENABLED: bool = true` → `false` (çarşı tabanı yine yürünmez kalır; tamamen kaldırmak için `tools/regions/istanbul.json` → `landmark_polys` silinip `python3 tools/tilegen.py istanbul`).
- Riskler: düşük-orta. Godot'ta denenmedi. Kıyı kıvrımlıysa uçtaki tekne karaya biraz binebilir. Çarşı eğimli zeminde en alçak noktaya oturur, yüksek kenarda taban 1.5 m gömülü.

## v72 — 01.12.2026 (test bekliyor)
- **Eminönü meydanı (U3f):** Eminönü'nün kıyısı artık geniş bir taş meydan: Kennedy Caddesi'nin deniz tarafında rıhtım boyunca yürüyüş alanı, yol tarafında Yeni Camii'ye açılan büyük meydan. Eminönü İskelesi yeni kıyı çizgisine taşındı (vapurlar oraya yanaşıyor).
- **Yeni Camii ve Mısır Çarşısı:** meydanın güneyinde büyük, iki minareli Yeni Camii; batısında Mısır Çarşısı (haritada ve mekân listesinde).
- **Güvercinler:** cami ve büyük meydan önlerinde (Yeni Camii, Sultanahmet, Süleymaniye, Taksim...) güvercin sürüleri. Yerde gagalayıp dolaşıyorlar; yanlarına yürüyünce (araçla daha uzaktan) hep birlikte havalanıp meydanın üstünde tur atıyor, sen uzaklaşınca yerlerine konuyorlar.
- **Yemci:** her sürünün yanında şemsiyeli küçük yem tezgâhı ve taburede oturan yemci amca.
- **Kapatma:** güvercinler `world3d/guvercin3d.gd` → `const ENABLED: bool = true` → `false`. Meydan: `tools/regions/istanbul.json` içindeki `plazas` silinip `python3 tools/tilegen.py istanbul` çalıştırılırsa eski hâline döner.
- Riskler: düşük-orta. Godot'ta denenmedi. Caminin avlusu meydana taşarsa birkaç güvercin avlu zemininin altında kalabilir. Güvercinler kaldırım yüksekliğini bilmez, birkaç santim gömülebilir.

## v71 — 01.12.2026 (test bekliyor)
- **Vapur salonu (U3e):** yolcu vapurlarında artık 1. kattaki kapalı salona inilebiliyor. Kıç güvertesinin **sol arka köşesinde** "SALON · AŞAĞI" tabelalı merdiven ağzı var; oraya yürüyüp W ile in.
- **İçeride:** ortada kırmızı yolluklu koridor, iki yanda ahşap sıralar ve oturan yolcular (gazete okuyan amca, elinde çay tutan, telefona bakan genç, kucağında poşetle teyze), pencere bandından deniz ve karşı kıyı görünüyor, tavanda floresanlar ve turuncu can yeleği dolapları, önde gidilecek iskelenin adı yazıyor.
- **Çay ocağı:** ön sol köşede semaver, tavşan kanı çaylar, tost makinesi ve ocakçı; koridorda tepsiyle gidip gelen çaycı. Salonda E: **çay (15 ₺)**, **kaşarlı tost + ayran (45 ₺, daha çok enerji)**, simit, cam kenarından denize bakma. Boş sıralara oturabilirsin (6 yer).
- Salondayken kamera içeride kalıyor ve vapurun dış gövdesi gizleniyor; merdivenden yukarı çıkınca normale dönüyor. Kıçtaki sol bank merdivene yer açmak için biraz sağa kaydı.
- **Kapatma:** salonu tamamen kapatmak için `world/vapur_hatti.gd` → `const SALON: bool = true` → `false`. Yalnız çizimi kapatmak için `world3d/vapur_salon3d.gd` → `ENABLED`.
- Riskler: orta. Godot'ta denenmedi. Salon tavanı 2.5 m; kamera dar yerde oyuncuya çok yaklaşabilir (fare tekerleğiyle uzaklaştır). Merdivende inerken kamera bir an gövdenin içinden geçebilir. Araba vapurunda salon yok.

## v70 — 01.12.2026 (test bekliyor)
- **Haliç ağzı açıldı (U3d):** Galata Köprüsü artık gerçekten suyun üstünde. Karaköy ile Eminönü arasındaki kara parçası kalktı; Haliç, köprünün altından Boğaz'a ve Marmara'ya bağlanıyor. Köprüde iki katlı balık lokantaları ve oltacılar bu yeni köprüye taşındı; T1 tramvayı da köprünün üstünden geçiyor.
- **Eminönü iskelesi kıyıda:** Eminönü İskelesi köprünün güney ayağının doğusunda, Haliç ağzına bakan rıhtımda. Atakan Fast Food'un iskele şubesi de yanına taşındı.
- **İki yeni vapur hattı:** **Eminönü–Kadıköy** ve **Eminönü–Üsküdar**. Eminönü'nde yüzer iskeleye vapur yanaşıyor, binip karşıya geçebilirsin (eski "ışınlanma" menü seferi de duruyor).
- **Boğaz ile Marmara birleşti:** Karaköy–Tophane önündeki ince kara şeridinde vapurların geçeceği bir boğaz açıldı.
- **Araba vapuru Sirkeci'de:** Harem–Sirkeci araba vapurunun Avrupa ucu Karaköy'den gerçek yerine, Sirkeci Garı'nın kuzeyindeki kıyıya taşındı.
- **Kapatma:** bu bir harita verisi değişikliği, tek satırlık anahtar yok. Köprü lokantaları için `world3d/bridge_life3d.gd` → `ENABLED`; yeni hatlar sorun çıkarırsa `data/routes.json` içinden `vapur7`/`vapur8` kayıtları silinir. Haritanın tamamen eski hâli: `git checkout c531a9c -- tools/kaynak/land.png data/tiles.png data/mapview.png data/height.png data/venues.json data/routes.json`.
- Riskler: orta. Godot'ta denenmedi. Eminönü rıhtımı yalnız 1 karo genişlikte (arkasında Kennedy Caddesi); iskele köprüsü yola taşabilir. Yükseklik haritası yeniden üretildi (Galata/Eminönü çevresinde birkaç metre fark). Galata Köprüsü çapraz olduğu için lokanta sırası basamaklı görünebilir.

## v69 — 01.12.2026 (test bekliyor)
- **BiTaksim (U5):** telefonda (P) Harita uygulamasında 1-9 ile bir hedef işaretle, sonra **T** → "BiTaksim ile taksi çağır". Telefon kapanır, şoför ve plaka bilgisi gelir ("Recep, 4.2 ★"), tahmini ücret yazar.
- **Taksi geliyor:** en yakın caddeden (45 m içinde) sarı, tepesinde "BiTaksim" lambası olan taksi yolda yavaşlayarak gelip duruyor; HUD kaç metre kaldığını gösteriyor. 90 sn binmezsen şoför iptal ediyor.
- **Pazarlık:** taksiye yaklaşıp E → "Taksimetre açılsın" (bazen taksimetre "kafasına göre" hızlı sayıyor), "Abi X olur mu?" (şoför kabul edebilir ya da kızıp pahalıya götürür), "Kısa yoldan gidelim" (navigasyonu dinlerse ucuz ve hızlı, "Ben bu şehri bilirim" derse pahalı ve uzun), "Vazgeç".
- **Yolculuk:** ekran kararıp taksi içine geçiyor: ön camdan akan şehir ışıkları, sayan kırmızı taksimetre, dikiz aynasında sallanan tespih ve bir şoför sözü. Hedefin yanında iniyorsun, saat yol süresi kadar ilerliyor, taksi uzaklaşıyor.
- **Kapatma:** `world/taksi.gd` → `const ENABLED: bool = true` → `false` (telefonda T satırı kalır ama taksi gelmez; tamamen gizlemek için `ui/phone.gd`'deki `taxi_cb` satırları).
- Riskler: düşük-orta. Godot'ta denenmedi. Taksi yalnız düz yol boyunca gelir (köşe dönmez); dar sokakta karşıdaki binanın içinden "doğabilir". Yolculuk ekranında oyuncu birkaç saniye yürüyebilir. Fiyat kuş uçuşu mesafe × 1.35.

## v68 — 01.12.2026 (test bekliyor)
- **Araba vapuru (U3c):** yeni hat **Araba Vapuru: Harem–Sirkeci**. Harem iskelesi Üsküdar ile Kadıköy arasındaki Anadolu kıyısında, Sirkeci iskelesi Karaköy iskelesinin hemen batısında (haritada Sirkeci'nin yanında su olmadığı için). Haritada (M) açık mavi kesikli çizgi.
- **Aracınla karşıya geç:** zabıta aracıyla araba vapuru iskelesine yaklaş, "E: aracı vapura sür (60 ₺)". Vapur yanaşınca araç rampadan güverteye çıkıyor, yolculuk boyunca aracın güvertede park hâlinde vapurla birlikte gidiyor. E: cama gelen çaycı, kestir. Karşıda yanaşınca E → aracınla rampadan inersin.
- **Yeni gemi:** araba vapuru yolcu vapurundan farklı: lacivert alçak gövde, açık araç güvertesi ve sarı şerit çizgileri, iki uçta rampa, sancak tarafında köprü üstü ve sarı baca, güvertede park etmiş arabalar. İskele saçağında "HAREM · ARABA VAPURU" yazıyor.
- Yaya olarak da binilebilir (30 ₺): açık araç güvertesinde arabaların arasında yürüyebilirsin.
- **Kapatma:** araçla binme `world/vapur_hatti.gd` → `const CAR_FERRY: bool = true` → `false`. Hat tamamen kalksın istenirse `data/routes.json` içindeki `vapur6` kaydı silinir.
- Riskler: orta. Godot'ta denenmedi. Harem iskelesi Harem semtinden ~150 m kuzeyde; Sirkeci iskelesi Karaköy vapur iskelesine yakın, iki ponton yan yana görünebilir. Araç vapurda hafif dalga yatışını izlemez (dümdüz durur). İnerken araç kıyıdaki dar yere sığmazsa iskele noktasına konur.

## v67 — 01.12.2026 (test bekliyor)
- **Cadde durakları (U4):** Sahil Yolu, Ordu Caddesi, Tarlabaşı, Boğaz hattı, Kadıköy ve Bağdat Caddesi gibi ana caddelerde her iki yönde yaklaşık 400 metrede bir otobüs durağı var: camlı arka pano, bank, beyaz saçak, mavi "OTOBÜS" direği, hat kodu (28T, 34S, EM1…) ve durak adı (yakındaki mekândan ya da "Kadıköy Çeşme" gibi). Gece saçak ışığı yanıyor.
- **Otobüsler durakta duruyor:** trafikteki belediye otobüsleri durağa yaklaşınca yavaşlıyor, 7 sn durup kalkıyor; arkadaki arabalar bekliyor (evet, korna da çalıyorlar).
- **Otobüse bin:** durağın yanında "E: otobüs bekle (20 ₺)" çıkıyor. Bekle, otobüs gelip durunca binersin ("ŞehirKart'ı bastın: Dıt!"). Otobüs zaten duraktaysa E ile hemen binilir. Yolculukta "Sıradaki durak: …" anonsu ve ara sıra otobüs anı var.
- **Durak isteği:** otobüsteyken E → "Dıt! Durak isteği yandı", bir sonraki durakta iniyorsun. Otobüs bir durakta dururken E'ye basarsan o durakta inersin.
- **Dolmuş yanaşması:** el kaldırınca dolmuş artık yanında birden durmuyor, yavaşlayarak yanaşıyor; "İnecek var!" deyince de yavaşlayıp kenara çekiyor.
- **Kapatma:** `world/otobus_hatti.gd` → `const ENABLED: bool = true` → `false` (durak, otobüs durması ve binme kapanır). Dolmuş yavaşlaması `world/dolmus.gd` içinde (dolmuş `ENABLED`).
- Riskler: orta. Godot'ta denenmedi. Durak bazen kaldırımda bir sokak eşyasıyla ya da ağaçla iç içe görünebilir. Durakta duran otobüs arkasında kısa trafik sıkışması yapar. Durak 8 m çevresinde E önce otobüse gider (yakındaki dükkânla konuşmak için birkaç adım uzaklaş). Hat ucunda otobüs dönüp geri gelir (gerçek ring yok).

## v66 — 01.12.2026 (test bekliyor)
- **Vapurda gezinme (U3b):** vapura binince artık kıç güvertesine çakılı değilsin; WASD ile güvertede yürüyebilirsin (Shift: hızlı yürüme). Vapur dönerken sen de onunla dönüyorsun.
- **Merdiven ve üst güverte:** kıç güvertesinin sağ arka köşesinde basamaklı bir merdiven var; W ile çıkınca tahta zeminli üst güvertedesin. Bacanın etrafından dolaşılıyor, korkuluktan düşülmüyor.
- **Banklara otur:** bir bankın boş yarısına yaklaşınca "E: banka otur" çıkıyor. Otururken enerji yavaşça doluyor; yürümeye başlayınca kalkıyorsun ("Yerin hemen bir teyze tarafından kapıldı").
- **Yere göre E menüsü:** çaycı kıç güvertesinde (çay/simit orada), kemancı üst güvertede korkuluğun yanında, açık keman kutusuyla — bahşiş için yanına gitmek lazım. Üst güvertede "Boğaz'ın fotoğrafını çek" seçeneği var.
- **İskele mekânları kıyıda:** Karaköy, Kadıköy ve Beşiktaş iskele mekânları artık vapurun yanaştığı iskele köprüsünün hemen kara tarafında (eskiden 200-500 m içerideydi). Haritadaki iskele işareti de oraya taşındı.
- **Kapatma:** güvertede yürüme `world/vapur_hatti.gd` → `const DECK_WALK: bool = true` → `false` (eski sabit kıç güvertesi). Bütün vapur binme sistemi yine `const ENABLED`. Mekân taşıması veri değişikliği (`data/venues.json` id 123, 220, 209).
- Riskler: orta-düşük. Godot'ta denenmedi. Kamera üst güvertede baca/köprü üstüne girebilir. Üst güvertedeki oturan yolcularla aynı banka oturursan iç içe görünebilirsin. Vapur dalgada yattığında oyuncu güverteden birkaç cm yüksek/alçak görünebilir. Kabataş (T1 son durağı) ve Eminönü taşınmadı.

## v65 — 01.12.2026 (test bekliyor)
- **Dolmuşa el kaldır (U4a):** caddede kaldırımda dururken sana doğru gelen bir dolmuş 50 m içindeyse ekranda "Dolmuş geliyor — E: el kaldır (25 ₺)" çıkıyor (başka bir etkileşim yazısı yoksa). E'ye basınca dolmuş yanına gelip duruyor, biniyorsun; para "elden ele" şoföre ulaşıyor.
- **Yolculuk:** kamera dolmuşta, fareyle etrafa bakabilirsin; ara sıra dolmuş anı ("Abla biraz sıkışalım…", "Müsait bir yerde!" diyen yolcu, radyoda arabesk). Hat sonunda dolmuş dönüp devam ediyor.
- **"İnecek var!":** E'ye basınca dolmuş 1-2 sn sonra kenara yanaşıyor ve kaldırıma iniyorsun. Dolmuştayken karşıdan gelen araçlar artık senin için durmuyor.
- **Kapatma:** `world/dolmus.gd` → `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Godot'ta denenmedi. Dolmuş yavaşlamadan yanında birden duruyor. Arkadaki araçlar durmuş dolmuşa korna çalabilir. Kaldırım bulunamazsa (köprü ortası) yol kenarında inersin.

## v64 — 01.12.2026 (test bekliyor)
- **Vapurlar artık denizde (U3):** eski vapur hatları haritada karanın ve binaların üstünden geçiyordu. Beş İstanbul hattı (Karaköy–Kadıköy, Karaköy–Moda, Kabataş–Kadıköy, Beşiktaş–Üsküdar, yeni **Üsküdar–Karaköy**) ve Bodrum/Antalya tekne hatları suyun ortasından, kıyıdan uzak gidiyor. Eminönü'nün yakınında harita suyu olmadığı için gerçek sefer Karaköy'den kalkıyor (Eminönü'ne menüdeki eski kısa yolculuk duruyor).
- **Yüzer iskeleler:** her iskelede pontonlu yanaşma yeri, lastik usturmaçalar, babalar, beyaz saçak üstünde "KADIKÖY · VAPUR İSKELESİ" yazısı, kıyıya uzanan korkuluklu iskele köprüsü, turnikeler ve jeton gişesi; gece fenerler yanıyor.
- **Vapura binme:** iskele mekânında E → "Vapur: Karaköy → Kadıköy — gerçek sefer". İskele uzaktaysa haritada işaretleniyor; iskele köprüsünde E → sefer seç, vapur gelip pruvadan yanaşıyor, binince kıç güvertesindesin. Vapur iskelede 14 sn bekliyor, kalkarken geri geri çıkıp dönüyor; yanaşınca düdük çalıyor ve E ile iniliyor.
- **Güverte hayatı:** E menüsü: çay (15 ₺, enerji), simit (20 ₺), **martıya simit at** (bir martı kıça dalıp simidi kapıyor), kemancıya bahşiş, "kestir" (iskeleye kadar uyu). Yolculukta ara sıra güverte anı ("Kaptan düdüğü çaldı, karşı vapur cevap verdi…"). Vapurlarda korkuluk, banklar, ayakta ve oturan yolcular, can simitleri, bordada vapur adı (MARTI KAPTAN, SİMİTÇİ REİS…), dalgalanan bayrak, seyir fenerleri ve tepsiyle gidip gelen çaycı; martı sürüsü vapurun kıçını izliyor.
- **Kapatma:** binme ve iskelede bekleme `world/vapur_hatti.gd` → `const ENABLED: bool = true` → `false`; iskele/güverte/martı görünümü `world3d/vapur3d.gd` → `const ENABLED`. Su rotaları veri değişikliği (`data/routes.json` vapur satırları; eskiye dönmek için v63 dosyası).
- Riskler: orta. Godot'ta denenmedi. İskeleler mekândan 200-500 m uzakta olabiliyor (Kadıköy ~400 m: harita işareti yardımcı). Kamera güvertede üst kat duvarına girebilir (fareyle çevir). Köpük izi kalkışta geri giderken pruva tarafında kalmıyor. Bodrum/Antalya üretici betikleri (`tools/bodrum_gen.py` vb.) yeniden çalıştırılırsa sonra `python3 tools/vapur_rota.py <bölge> --yaz` da çalıştırılmalı.

## v63 — 01.12.2026 (test bekliyor)
- **Metro, füniküler, Tünel ve Marmaray girişleri (U2):** Yenikapı, Vezneciler, Şişhane, Taksim, Kabataş, Karaköy Tünel, Beyoğlu Tünel ve Sirkeci Marmaray duraklarında sokakta yer altına inen giriş var: merdiven ağzı, iki yanda taş korkuluk, cam saçak, hat renginde direk (kırmızı **M**, yeşil **F**, kahverengi **T**, lacivert **MARMARAY**) ve istasyon adı.
- **Tünel geçişi:** bu hatlarla yolculukta (E → durak menüsü) ekran kararıyor, vagon penceresinden karanlık tünel ve geçen ışıklar akıyor, "Sonraki istasyon: …" ve bir vagon anonsu ("Yürüyen merdivende sağda durulur. Herkes solda durdu.") çıkıyor; ekran açılınca varış istasyonunun girişindesin.
- Tramvay ve vapur yolculukları eskisi gibi (T1 gerçek sefer v55).
- **Kapatma:** `world3d/metro_giris3d.gd` → `const ENABLED: bool = true` → `false` (girişler kurulmaz, yolculuk anında olur).
- Riskler: düşük-orta. Godot'ta denenmedi. Giriş yapısı durak karosunun ortasına kurulur; dar meydancıkta komşu binanın kaidesine/dükkân tentesine değebilir. Tünel ekranındayken oyuncu yürüyebilir (2.8 sn; varışta konum zaten yenilenir).

## v62 — 01.12.2026 (test bekliyor)
- **T1 durakları rayın başında (U1b):** Karaköy, Sirkeci, Sultanahmet, Aksaray ve Çapa durakları artık raydan 250-400 m uzakta değil, peronun hemen yanında. Haritada (M) ve E menüsünde durak noktası perona gidiyor.
- **Tramvayda yolcular:** yakındaki T1 tramvaylarının camlarında oturan yolcular (telefona bakan da var), kapı önlerinde ayakta tutunanlar ve sarı tutunma direkleri görünüyor.
- **Kapılar açılıyor:** tramvay durağa girince dört çift kapı yana kayarak açılıyor, içeride sarı eşik, direk ve kapıda bekleyen yolcu görünüyor; kalkmadan önce kapanıyor.
- Harita dosyası yeniden üretildi: yalnız eski durak noktalarındaki 8 karo değişti (başka yer değişmedi).
- **Kapatma:** `world3d/tram_kapi3d.gd` → `const ENABLED: bool = true` → `false` (yolcular ve kapılar). Durak yerleri veri değişikliği: geri almak için `data/venues.json`, `tiles.png`, `mapview.png` v61'den.
- Riskler: düşük-orta. Siluetler camın önüne boyanmış düz yüzeyler (çok yakından bakınca düz görünür). Kapı kanatları gövdenin dışından kayar (gerçekteki gibi "dışa açılır sürgülü"). Görevlerde/olaylarda bu durakların eski konumuna yazılmış bir yer varsa uzak kalabilir.

## v61 — 01.12.2026 (test bekliyor)
- **Antalya falezi (H6c):** Konyaaltı ile Kaleiçi arasında ve Kaleiçi'nin doğusunda (Karaalioğlu Parkı önü) şehir artık denize yumuşak bir yamaçla inmiyor: kıyı **12-27 m'lik dik kaya yarıyla** bitiyor. Kaya sarımsı traverten: katman katman, çatlaklı, dibi denizde ıslak ve koyu, yer yer yeşillik.
- Yarın tepesindeki kıyı yolu bir **seyir gezintisi**: denize bakan kenarda demir korkuluk (babalar ve bağlı tekneler yalnız deniz seviyesindeki rıhtımlarda kaldı). Seyir terasları da yeni yükseklikle yeniden seçildi ("Karaalioğlu Parkı", "Müze ve Falez").
- Kaleiçi limanının çevresi ve Konyaaltı/Lara plajları eskisi gibi deniz seviyesinde; şehir oralara %11'lik yokuşlarla iniyor.
- **Kapatma:** `world3d/kaide3d.gd` → `const CLIFF: bool = true` → `false` (kaya yüzü çizilmez). Tam geri dönüş için `data/antalya/height.png` ve `seyir.json` dosyalarını v60'tan geri al.
- Riskler: orta. Godot'ta denenmedi. Bakılacaklar: yarın üst kenarı ile zemin arasında aralık, falezin uçlarında havada kalan eski kıyı duvarı parçası, kayanın gece görünümü. `CLIFF = false` yapılırsa yükseklik verisi yine yüksek kalır ve kıyı duvarı havada görünebilir.

## v60 — 01.12.2026 (test bekliyor)
- **Binalar yokuşta dik duruyor (H6c):** eskiden yokuştaki binanın her köşesi ayrı yükseliyordu; duvarlar eğime yatıyor, pencere sıraları yokuşla birlikte eğri gidiyordu. Artık her bina (parsel) tek bir tabana oturuyor: **kat sıraları, balkonlar ve dükkân bantları yatay**.
- **Taş istinat kaidesi:** yokuş aşağı taraftaki boşluğu kesme taştan bir kaide dolduruyor (0-2 m, üstünde açık renk başlık taşı, dipte nem lekesi). Cihangir, Galata, Balat sokaklarında binalar artık "basamak basamak" sıralanıyor.
- **Giriş basamakları:** apartman kapısı kaidenin üstünde kalıyorsa kapının önünde taş basamaklar var.
- Yokuşta yan yana iki bina farklı yükseklikte oturuyorsa aradaki sağır kalkan duvarı doğru boyda çiziliyor; duvar reklamları, esnaf tabelaları ve dükkân tabelaları binayla birlikte yükseliyor.
- Düz yerlerde (ve Bodrum/Antalya/Adana'nın düz kesimlerinde) hiçbir şey değişmedi.
- **Kapatma:** `world3d/kaide3d.gd` → `const ENABLED: bool = true` → `false` (v59 görünümüne döner). Kaide yüksekliği sınırı: `MAX_KAIDE`.
- Riskler: orta. Godot'ta denenmedi. Bakılacaklar: yokuşta bina dibinde aralık ya da kaidenin kaldırımı örtmesi, tabelaların cepheden kopması, gece kaide rengi. Yokuş yukarı tarafta 2 m'den dik parsellerde zemin kat biraz toprağa gömülür (bilerek: Cihangir'deki yarı bodrum). Köşe dükkânlarına basamak yok.

## v59 — 01.12.2026 (test bekliyor)
- **Yokuş hissi:** yokuş yukarı yürürken/koşarken yavaşlıyorsun (%11 eğimde ~%28 yavaş), inerken biraz hızlanıyorsun. Scooter da aynı.
- Zabıta aracı yokuşta gaz verirken zorlanıyor, inişte kendiliğinden hızlanıyor (yerçekimi bileşeni). Dururken araç kaymaz.
- **Kapatma:** `world3d/terrain3d.gd` → `const SLOPE_SPEED: bool = true` → `false` (yalnız hız etkisi kapanır, tepeler kalır).
- Riskler: düşük. Kenar durum: arazi kapalıysa (ENABLED=false) etki yok.

## v58 — 01.12.2026 (test bekliyor)
- **Seyir terasları (H6c'nin ilk parçası):** tepelerde, denize bakan yaya noktalarında küçük teraslar: taş zemin, denize bakan demir korkuluk, iki ahşap bank, **jetonlu dürbün** ve "Seyir Terası · semt adı" tabelası.
- İstanbul'da 7 tane (Tarlabaşı sırtı, Taksim, İstiklal-Tünel, Süleymaniye, Yamaçtepe, Üsküdar...), Bodrum ve Antalya'da 7'şer, Adana'da 2 (Tepebağ höyüğü, baraj kıyısı). Yerler yükseklik haritasından otomatik seçilir (yüksek + suya 50-420 m + araç yolu değil).
- Terasa yürüyünce kısa bir **manzara anı** çıkar ("Dürbüne jeton attın. Karşı apartmanın balkonundan bir teyze de sana bakıyor."); aynı terasta 3 dakikada bir.
- **Kapatma:** `world3d/seyir3d.gd` → `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Teras 6x4 m; dar sokakta yan binanın duvarına biraz girebilir.

## v57 — 01.12.2026 (test bekliyor)
- **Diğer şehirlerin arazisi (H6d):** v56'daki tepeler artık Bodrum, Antalya ve Adana'da da var.
  - **Bodrum:** beyaz evler koylardan yamaca amfi tiyatro gibi tırmanıyor (arka tepeler ~45 m); Yel Değirmenleri sırtı Gümbet ile Bodrum koyunu ayırıyor; kale burnu ve çarşı alçakta, plajlar deniz seviyesinde. Dar yokuşlarda merdivenli sokaklar.
  - **Antalya:** şehir deniz üstünde ~28 m düzlükte, kuzeye (otogar, Kepez) doğru hafif yükseliyor; Kaleiçi limana doğru basamaklanıyor; Konyaaltı ve Lara plajları düz.
  - **Adana:** Çukurova düz (3-5 m); **Tepebağ** çevresinden ~10 m yüksek bir höyük; baraj kıyısı hafif yamaç.
- Harita kenarlarındaki yapay inişte artık merdiven çıkmıyor (İstanbul dahil).
- **Kapatma:** v56 ile aynı: `world3d/terrain3d.gd` → `ENABLED`. Tek bir şehri düzleştirmek için `data/<bölge>/height.png` dosyasını sil.
- Riskler: düşük (yalnız veri; kod v56'nın aynısı). Antalya falezi gerçekte dik yar; burada en fazla %11 eğimle iniyor.

## v56 — 01.12.2026 (test bekliyor)
- **Yokuşlu İstanbul (H6b):** şehir artık dümdüz değil. Beyoğlu sırtı (İstiklal, Taksim), Cihangir'in Kabataş'a inen dik yamaçları, Galata yokuşu, tarihi yarımadanın tepeleri (Süleymaniye, Beyazıt, Edirnekapı, Çapa), Üsküdar ve Moda sırtları 10-40 m yükseliyor; kıyılar, rıhtımlar, köprüler ve iskeleler deniz seviyesinde kalıyor.
- Sokaklar, kaldırımlar, binalar, lambalar, refüjler, zebra çizgileri, trafik ışıkları, dükkân tabelaları, pazar tezgâhları, yayalar, araçlar ve sen eğime oturuyorsun. **Arabalar yokuşta burnunu kaldırıyor**, tramvay peronları ray boyunca eğime yatıyor.
- **Merdivenli sokaklar:** dik yaya sokaklarında (araç yoluna değmeyen) taş basamaklar ve iki yanda demir korkuluk — Cihangir, Galata, Balat havası. Basamaklar uzaktan (150 m+) çizilmez.
- Camiler, kule ve saraylar tepede düz bir terasa oturuyor; binaların zemin kat dükkânları ve pencere sıraları yokuşta da sokak seviyesinden başlıyor. Gece lamba ışık havuzları direğin başında.
- Yalnız görüntü: 2D oyun mantığı (yürüme, çarpışma, trafik) değişmedi. Bodrum, Antalya ve Adana şimdilik düz.
- **Kapatma:** `world3d/terrain3d.gd` → `const ENABLED: bool = true` → `false` (her şey eski düz zemine döner). Yalnız basamaklar için `const STAIRS`.
- Riskler: **yüksek** (her 3D katmana dokunuyor, Godot'ta denenmedi). Bakılacaklar: zeminin içine gömülen/havada kalan nesne var mı (özellikle simge yapıların kenarı, peron uçları), uzaktaki parçalar kameraya göre kayboluyor mu, bölge değişince (İstanbul ↔ Bodrum) zemin düzeliyor mu. Yükseklik haritası `python3 tools/arazi_uret.py` ile yeniden üretilir (deterministik).

## v55 — 01.12.2026 (test bekliyor)
- **Binilebilir T1 tramvayı (U1):** T1 duraklarında rayın iki yanında **peron** var: sarı kabartmalı şerit, cam saçak, rüzgârlık, bank, "T1 · Eminönü" tabelası, **İstanbulkard turnikeleri** ve kart dolum makinesi.
- Perona gelince HUD'da "T1 peronu" yazar: **E** → kart basılır (27 ₺), tramvay ~15 sn içinde gelip durur ve binersin. Durak mekânında E menüsünün başında da "T1 tramvayını bekle ve bin" var (peron uzaksa yönünü ve mesafesini söyler).
- Yolculukta oyuncu gizlenir, kamera tramvayı izler (fareyle etrafa bakılır), HUD'da **sonraki durak** yazar. Tramvay her durakta 7 sn durur; kapılar açıkken **E** ile perona inersin. Arada vagon sözleri ("Lütfen kapılardan uzak durunuz." Kimse uzak durmadı.).
- Bütün T1 tramvayları artık duraklarda gerçekten duruyor; eski hızlı "ışınlanma" seferleri menüde duruyor.
- **Kapatma:** `world/tramvay.gd` → `const ENABLED: bool = true` → `false`.
- Riskler: orta. Godot'ta denenmedi. Bazı T1 durak mekânları haritada raydan uzakta (Karaköy, Sirkeci, Sultanahmet, Aksaray, Çapa: 250-360 m) — peron rayın en yakın noktasına kurulur. Yolculukta F/E dışındaki tuşlar normal çalışır; tramvaydayken araç çağırmak kapalı.

## v54 — 01.12.2026 (test bekliyor)
- **Üsküdar simgeleri (H10d):** Anadolu yakasının kuzeyinde, Üsküdar semtinin kıyısında üç yeni yer:
  - **Üsküdar İskelesi:** vapur iskelesi binası (v52'deki turnike sırası ve simitçiyle birlikte).
  - **Mihrimah Sultan Camii:** iskelenin hemen arkasında, meydanlı, **iki minareli** cami (diğer büyük selatinlerden farklı olarak tek şerefe).
  - **Kız Kulesi:** kıyıdan ~120 m açıkta kayalık ada üstünde taş yapı, kare gövdeli kule, seyir galerisi, gece yanan fener odası, kurşun külah ve bayrak. Yürüyerek ulaşılamaz (manzara için).
- Harita (`data/tiles.png`) bu üç mekân için yeniden üretildi: yalnız Üsküdar kıyısında 62 karo değişti (camii meydanı), başka yer değişmedi.
- **Kapatma:** Kız Kulesi ve cami biçimi `world3d/landmark_detail3d.gd` `ENABLED` ile (v47 ile ortak); mekânları kaldırmak için `data/venues.json`'dan 351-353 kimliklerini silip `python3 tools/tilegen.py` çalıştır.
- Riskler: düşük. Telefon haritasında Kız Kulesi "ulaşılamayan" mekân; rota çizgisi oraya kıyıya kadar gider.

## v53 — 01.12.2026 (test bekliyor)
- **Esnaf tabelaları (H10c):** apartman ve taş binaların zemin kat dükkânlarının üstünde renkli kutu tabelalar ve dükkân adları ("Öz Bereket Tuhafiye", "Telefoncu Memo", "Dönerci Başkan", "Köfteci Yusuf'un Komşusu"...). Balkon ya da cumba varsa tabela korkuluğun önüne asılır. Yazılar gece de okunur.
- Sade cephelerde bazen **yana çıkan bayrak tabela** (KUAFÖR, DÖNER, ÇAY...) ve birinci kata asılmış **vinil afiş** ("KAPANIYORUZ! (2009'DAN BERİ)", "YENİ SEZON GELDİ (GEÇEN SEZON)"); apartman pencerelerinde **KİRALIK / SATILIK** levhaları.
- **Yoğunluk semte göre:** İstiklal, Aksaray, Eminönü, Kadıköy çarşı tabela dolu; Süleymaniye, Fenerbahçe, Tarlabaşı sakin (`data/semtler.json` `tabela` çarpanı).
- **Yeni semtler:** Anadolu yakasının kuzeyinde **Üsküdar** (ahşap ev + apartman karışımı, sıcak renkler) ve batı ucunda **Yamaçtepe** (gecekondudan apartmanlaşmış, kaçak katlı, beton gri). Semt adı girişte sağ altta çıkar.
- **Kapatma:** `world3d/esnaf_tabela3d.gd` → `const ENABLED: bool = true` → `false`. Yeni semtler: `data/semtler.json`'dan `uskudar`, `uskudar_sahil`, `yamactepe` kayıtlarını sil.
- Riskler: düşük-orta. Yazılar 55 m içinde görünür; FPS düşerse `LABEL_M` (55) küçültülür ya da `BASE_P` azaltılır. Tabela balkonla çakışırsa ekran görüntüsü at.

## v52 — 01.12.2026 (test bekliyor)
- **İki katlı Galata köprüsü (H9b):** Eminönü ile Karaköy iskeleleri arasındaki köprünün iki yanında suyun hemen üstünde **balık lokantası sırası**: çizgili tenteler, beyaz örtülü masalar, yemek yiyenler, tezgâh, ışıklı tabelalar ("Hamsi Sarayı", "İstavrit Kardeşler", "Balık Ekmek Plus"...). Gece tente altındaki ışık şeridi yanar.
- Lokantaların üstünde korkuluklu **üst kat**: sıra sıra **oltacılar** (olta, misina, kova) ve köprü fenerleri. Uzaktan bakınca köprü iki katlı görünür.
- **Diğer İstanbul köprüleri:** tabliyede korkuluğa yaslanmış oltacılar. Bütün köprülerde iki karoda bir gece yanan fener.
- **Vapur iskelesi önü:** kara tarafında 6'lı **İstanbulkard turnikesi** ("BAS GEÇ" tabelası) ve camlı kırmızı **simit arabası** + simitçi.
- **Cami avluları** artık hep kuzeye bakmıyor: dört yönden en açık (meydan/sokak/park) olan seçilir, avlu binaların ya da denizin içine girmez.
- **Kapatma:** köprü `world3d/bridge_life3d.gd` → `const ENABLED: bool = true` → `false`; cami yönü `world3d/landmark_detail3d.gd` → `const ORIENT`; iskele önü aynı dosyada `const PIER_FRONT`.
- Riskler: orta. Godot'ta denenmedi. Lokanta katı merdiven biçimli köprü kenarında köşelerde boşluk/üst üste binme yapabilir (ekran görüntüsü at); üst kat tabliye kenarında 2.1 m yükseklikte bir saçak gibi durur, köprüden suya bakış o saçağın altından olur.

## v51 — 01.12.2026 (test bekliyor)
- **Bodrum cepheleri (H11b):** beyaz evlerin pencere yanlarında **mavi (bazen yeşil) ahşap pancurlar**, cephe köşesinde yerden zemin kat üstüne tırmanan **mor-pembe begonvil**.
- **Adana cepheleri:** balkonlarda **çizgili gölgelik bezleri** (yeşil, turuncu, mavi), pencerelerde klima dış ünitesi çok daha sık — Adana sıcağına uygun.
- **Antalya otelleri:** Lara ve Konyaaltı'nda balkonlarda **cam korkuluk**.
- İstanbul cepheleri değişmedi.
- **Kapatma:** `world3d/region_facade3d.gd` → `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Pancurlar pencerelerle hizalı değilse (shader penceresiyle kayık) ekran görüntüsü at; `side()` içindeki 0.36/0.62 ve `0.3 * fh` değerleri ayarlanır.

## v50 — 01.12.2026 (test bekliyor)
- **Semt adı (H10b):** yeni bir semte girince sağ altta büyük harflerle semt adı (ör. "Fener-Balat", "Kadıköy Çarşı", "Kaleiçi") ve altında kısa bir karakter notu belirir, 4-5 saniyede solar. Aynı semte 30 saniye içinde dönünce tekrar çıkmaz.
- Dört şehrin 49 semtinde çalışır (`data/semtler.json`).
- **Kapatma:** `ui/semt_adi.gd` → `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Yazı başka bir HUD öğesinin üstüne binerse `_box.position` içindeki 150 değerini değiştir / bildir.

## v49 — 01.12.2026 (test bekliyor)
- **Diğer şehirlerin semtleri (H11):** v48 semt tablosu Antalya, Bodrum ve Adana'ya da genişledi (26 semt).
- **Antalya:** Kaleiçi alçak taş ve cumbalı evler (sıcak taş renkleri); Lara ve Konyaaltı'nda 7-11 katlı **beyaz otel blokları** ve plazalar; Kepez'de kaçak katlı kenar mahalle; Kalekapısı'nda yoğun çarşı.
- **Bodrum:** bütün semtler **bembeyaz** alçak kübik evler; Kale önü ve Çarşı'da arada eski taş evler.
- **Adana:** Ziyapaşa ve Reşatbey'de geniş bulvar boyunca 6-10 katlı apartmanlar; Kazancılar ve Tepebağ'da taş konaklı eski çarşı dokusu.
- **Kapatma:** v48 ile aynı: `world3d/semt3d.gd` → `ENABLED = false`; ya da `data/semtler.json`'dan ilgili şehri sil.
- Riskler: düşük. Şehirlerarası yolculukla (gar/otogar) bölge değiştirip bak.

## v48 — 01.12.2026 (test bekliyor)
- **Semt kimlikleri (H10):** İstanbul'un 23 semtine ayrı karakter (`data/semtler.json`): bina tipi karışımı, apartman kat sayısı, plaza olasılığı ve duvar paleti.
- Örnekler: **Balat** renkli cumbalı alçak evler; **Süleymaniye / Sultanahmet** ahşap evli alçak siluet (camiler öne çıkar); **Aksaray-Laleli** 6-8 katlı otel/tekstil apartmanları; **İstiklal / Karaköy** taş cepheler; **Taksim / Bahariye** yüksek bloklar ve plazalar; **Moda / Cihangir** pastel apartmanlar; **Tarlabaşı** yorgun taş ev + kaçak kat; **Fenerbahçe** alçak bahçeli apartmanlar.
- Uzak siluet de (v45) bu yüksekliklerle kurulur; semtler uzaktan da ayırt edilir.
- **Kapatma:** `world3d/semt3d.gd` → `const ENABLED: bool = true` → `false` (v47 bina dağılımı). Tabloyu kod yazmadan `data/semtler.json`'dan değiştirebilirsin.
- Riskler: düşük. Bir semt fazla yüksek/alçak ya da renk tuhaf görünürse semtin `kat` / `palet` satırını söyle.

## v47 — 01.12.2026 (test bekliyor)
- **Selatin camileri (H9):** köşe payanda kuleleri, pencereli kubbe kasnağı, ana kubbe + altın alem, yarım kubbeler ve yanlarında küçük eksedra kubbeleri. Önde **revaklı avlu** (kubbecik sırası, taç kapı) ve ortasında **sekizgen şadırvan**. Minareler artık **şerefeli** (büyük camilerde 3 şerefe, mukarnaslı), kurşun külah + alem; Sultanahmet 6, Süleymaniye 4 minareli (avlu köşelerindekiler daha kısa).
- **Galata Kulesi:** taş bantlar, pencere halkaları, kemerli seyir galerisi ve korkuluk, sivri külah + alem.
- **Saat kulesi:** üç kademeli gövde, dört yüzünde **oyun saatini gösteren** akrep ve yelkovan.
- **Vapur iskeleleri:** Eminönü, Karaköy, Kadıköy, Beşiktaş, Kabataş... suya uzanan iki katlı beyaz bekleme salonu, kırma çatı, saat kuleli giriş, büyük ad tabelası (ör. "KADIKÖY") ve iskele babaları.
- **Saraylar:** uzun beyaz cephede pilastr dizisi ve pencereler, korniş, kubbeli tören salonu.
- Yüzlerce küçük parça renk başına tek parçaya birleştiriliyor (FPS düşmesin).
- **Kapatma:** `world3d/landmark_detail3d.gd` → `const ENABLED: bool = true` → `false` (v46 simge yapıları).
- Riskler: orta. Cami avlusu (kuzeye 30 m) çevre binalarla iç içe geçebilir; iskele binası yanlış yöne (karaya) bakarsa ya da ad tabelası ters okunursa ekran görüntüsü at.

## v46 — 01.12.2026 (test bekliyor)
- **Vitrin ışığı (H8b):** gece dükkân tabelalarının önünde kaldırıma sıcak, turuncu bir ışık lekesi düşer; yağmurda ıslak zeminde biraz daha parlar.
- **Neon titremesi:** bazı dükkânların tabelası (hep aynı dükkânlar) arada bir kısa kısa söner-yanar, yazısı da onunla birlikte.
- **Simge yapılar gece aydınlatılır:** cami kubbe ve minareleri, Galata Kulesi, saat kulesi, saray, gar... gece altın sarısı projektör ışığıyla parlar; uzaktan da seçilir.
- **Refüj direkleri de yanar:** geniş caddelerin ortasındaki çift kollu direkler artık gece yola gerçek ışık havuzu düşürür (sokak lambalarıyla aynı havuzdan, grafik kalitesine göre).
- **Kapatma:** `world3d/night_detail3d.gd` → `const ENABLED: bool = true` → `false`; refüj ışığı ayrıca `world3d/atmosphere3d.gd` → `MED_LIGHTS`.
- Riskler: düşük. Işık lekesi binanın içine ya da ters yöne (yola değil binaya) düşüyorsa bildir; simge yapılar gündüz parlak görünürse (olmamalı) `_update_landmarks` içindeki 0.55'i düşür.

## v45 — 01.12.2026 (test bekliyor)
- **Uzak şehir silueti (H6a):** artık görüş mesafesinin ötesi boş deniz değil; bütün haritanın kaba bir kopyası (36 m'lik hücrelerde apartman kütleleri, plazalar, zemin rengi) sis içinde siluet olarak görünür. Kıyıdan karşı yakaya, köprüden şehre bakınca fark edilir.
- **Gece pencereleri:** uzak binalarda pencereler gece yanar; oran saate göre değişir (akşam 18-22 çoğu yanık, gece 2'de çok azı, sabaha karşı yeniden artar).
- Sis biraz inceltildi (0.0035 → 0.0026), uzak siluet seçilsin diye. Ayarlardan sisi kapatınca bütün şehir görünür.
- Harita açılışta (ve bölge değişince) oyuncuya yakın bloklardan başlayarak birkaç saniyede parça parça kurulur.
- **Kapatma:** `world3d/far_city3d.gd` → `const ENABLED: bool = true` → `false` (v44 görünümü, sis de eski haline döner).
- Riskler: orta. Yakın şehirle uzak siluet arasında üst üste binen kutu ya da boşluk görürsen ekran görüntüsü at; bölge açılışında kısa takılma olursa `BLOCK` (24) değerini 16 yap. Gerçek yokuşlu arazi (H6b) sonraki iş.

## v44 — 01.12.2026 (test bekliyor)
- **Konteyner çevresi denetimi (H5c):** her gün bazı çöp konteynerlerinin dibinde ihlal olur: **taşan çöp** (poşetler, ezik koli, sızıntı lekesi), **moloz dökümü** (beyaz çuvallar, kırık fayans, dayalı eski kapı) ya da **eski eşya** (kanepe/buzdolabı + dayalı yatak). 30 m içinden turuncu **"!"** görünür.
- Yanına git, **E** → menü: apartmana tutanak, Temizlik İşleri'ni çağır, kendin topla, kapı kapı sahibini ara, eşya alım hattı, ya da eski koltukta bir dakika dinlen. Çözülen yığın o gün kaybolur; günün 5. konteynerinde mahalle sana "Çöp Şerifi" der.
- **Durağa otobüs gelir:** çevrendeki bir durağa arada bir belediye otobüsü yavaşlayarak yanaşır (önünde hat tabelası), kapılarını açar, durakta bekleyenler kapıya yürüyüp **biner**, kapılar kapanır, otobüs kalkar. Yakındaysan şoförün/yolcunun lafı balonda çıkar.
- Otobüs dururken **arkasındaki trafik bekler** (korna dahil) ve içinden yürüyemezsin.
- **Kapatma:** çöp → `world/cop_denetimi.gd`, otobüs → `world/durak_otobusu.gd` → `const ENABLED: bool = true` → `false`.
- Riskler: orta. Otobüs yanlış şeritte/kaldırımda görünürse `durak_otobusu.gd` `LANE_M` (2.0) değerini değiştir; ters yöne gidiyorsa `_try_spawn` içindeki `d` işaretini çevir. Yığınlar konteynerden kopuk duruyorsa bildir.

## v43 — 01.12.2026 (test bekliyor)
- **Kıyı hayatı (H7b):** rıhtımda **oltacılar** (eğik olta, suya inen misina, mavi/turuncu kova, tabure); denize bakan **banklar**, bazılarında kasketli, tespihli amca; arada bir **çay bahçesi** (masa, tabure, kırmızı-beyaz şemsiye, ince belli bardaklar).
- **Martıya simit atan yolcu:** elinde simit, kolu uzanmış; martılar onun önünde alçaktan dönüyor.
- **Uzakta geçen gemiler:** 300-600 m açıkta yavaşça ilerleyen **tanker** ve renkli konteyner yüklü **şilep** siluetleri (kıyıya yaklaşınca dönüp açılırlar).
- **Vapur köpük izi:** hareket eden vapurun arkasında V biçiminde beyaz iz, uca doğru solar.
- **Kapatma:** `world3d/shore_life3d.gd` → `const ENABLED: bool = true` → `false` (v42 kıyısı).
- Riskler: düşük. Köpük izi vapur modelinin içinden başlıyorsa ya da yanlış yöne uzuyorsa `_update_wakes` içindeki `back * 9.0` değerini değiştir / bildir.

## v42 — 01.12.2026 (test bekliyor)
- **Sokak eşyaları katı (H5b):** çöp konteyneri, büfe, ATM, elektrik direği, park etmiş araba ve motosiklet, durağın arka camı ve reklam panosu artık içinden geçilmiyor — yürürken de zabıta aracıyla da. Durağın çatısının altından yürünebilir.
- **Kedi sev:** sokak kedisinin (ya da kulağı küpeli köpeğin) yanına git, **E** → miyav sesi + komik bir satır. Günün ilk 3 sevgisi **+2 enerji**, günün ilki **+1 vicdan**.
- **Durakta bekleyenler:** çevrendeki otobüs duraklarına 1-3 yaya yürüyüp gelir, yola dönük bekler (işe gidiş/dönüş saatinde bir kişi fazla, gece boş); bir süre sonra "otobüs geldi" sayılıp dağılırlar.
- Yeni ses: `sfx/miyav.wav` (kodla üretildi).
- **Kapatma:** `world/furniture_life.gd` → `const ENABLED: bool = true` → `false` (eşyalar görünür ama katı değil, kedi sevilmez, durakta bekleyen olmaz).
- Riskler: düşük-orta. Dar sokakta park araba + konteyner yolu kapatırsa araçla geçemeyebilirsin (gerçekçi ama sinir bozucu olabilir) — bildirirsen park aracı engelini kaldırırım. Bölge değiştirince eski eşya engelleri silinir; silinmezse bildir.

## v41 — 01.12.2026 (test bekliyor)
- **Refüj artık katı (H4c):** geniş caddelerin ortasındaki refüjden (ağacı, direği, çalısıyla) ne yürüyerek ne de zabıta aracıyla geçilebiliyor. Karşıya geçmek için yaya geçidini, U dönüşü için kavşağı kullan — tıpkı gerçek hayattaki gibi.
- Hızla refüje bindirirsen araç seker ve tanıdık "Duvar kazandı" esprisi gelir.
- Refüj sonradan kurulduğunda (bölge yüklenirken) içinde kalırsan sıkışmazsın: dışarı çıkış hareketine izin verilir.
- Altyapı: `Game.set_solids(anahtar, kapsüller)` / `Game.solid_at(p, pad)` — ince engeller için genel ızgara; H5b'de konteyner, büfe, durak da buraya bağlanacak. Yaya/araç doğma ve rota hesapları (is_land) değişmedi.
- **Kapatma:** `world3d/medians3d.gd` → `const SOLID: bool = true` → `false` (refüj yalnız görsel, v40 davranışı).
- Riskler: düşük. Dar bir yerde refüjle bina arasında araç sıkışırsa SOLID=false yap ve yerini bildir.

## v40 — 01.12.2026 (test bekliyor)
- **Geniş apartmanlar (H1c):** sokak cephesinde bazen **üç karoluk (18 m) apartman**: tek renk, tek kat sayısı, balkonlar bir uçtan öbür uca, apartman kapısı ortada; kiremit çatılıysa mahya üç karo boyunca uzanır. Diğerleri v35'teki gibi 2 karoluk ya da tek.
- **Köşe dükkânı:** pahlı köşeli binalarda artık zemin kat da pahlı: köşede bir **taşıyıcı sütun**, köşegen yüzde **cam kapı** (gece içi ışık yanar), önünde mermer basamak; taş binalarda kapı üstünde renkli tabela zemini. Tenteler ve apartman kapısı köşenin önünü kapatmıyor.
- **Taş apartman köşe kornişi:** Beyoğlu taş binalarının büyük kornişi artık köşegen yüzde de devam ediyor (yanlardakiyle gönye birleşiyor); apartmanlarda çatı silmesi de köşeden dönüyor.
- Düzeltme: pahlı köşede havada asılı duran yağmur borusu ve cephe kablosu artık köşeye taşmıyor.
- **Kapatma:** `world3d/parcels3d.gd` → `const WIDE_P: float = 0.35` → `0.0` yalnız geniş parselleri kapatır; `const CORNER_SHOP: bool = true` → `false` köşe dükkânını kapatır (v39 görünümü); `ENABLED = false` tüm parsel sistemini kapatır.
- Riskler: düşük. Çarpışma değişmedi (2D karo kare); köşe dükkânının girintisine yürünemez, köşe sütunu çarpışma köşesinde durur.

## v39 — 01.12.2026 (test bekliyor)
- **Atmosfer (H8):** sinematik ton eşleme (ACES), biraz daha canlı renkler; sabah güneşi pembe-turuncu, akşamüstü **altın saat** (güneş, gök ufku ve sis ısınır).
- **Gece sokak lambaları gerçekten aydınlatıyor:** oyuncuya en yakın lambaların altında kaldırımda sarı **ışık havuzları** (Orta: 8, Yüksek: 16 lamba).
- **Grafik kalitesi:** Esc menüsünde **G** tuşu → Düşük / Orta / Yüksek. Düşük: glow yok, lamba ışığı yok, kısa gölge mesafesi (zayıf bilgisayar). Yüksek: SSAO (köşe ve bina diplerinde yumuşak gölge), 2x MSAA, uzun gölge. Ayar `user://ayarlar.cfg`'ye kaydedilir.
- **Kapatma:** `world3d/atmosphere3d.gd` içindeki `const ENABLED: bool = true` → `false` (v38 ışığı).
- Riskler: düşük-orta. Yüksek kalite FPS düşürebilir (SSAO + MSAA); F3 ile bak. Gece pozlaması biraz artırıldı; çok aydınlık gelirse `update()` içindeki `tonemap_exposure` değerini düşür.

## v38 — 01.12.2026 (test bekliyor)
- **Su (H7):** Boğaz ve Haliç artık düz mavi karo değil: dalgalanan yüzey, güneşte parıltı, ufka doğru gökyüzü yansıması; kıyıya yakın su daha açık ve bulanık, rıhtım dibinde çırpınan **köpük**. Yağmurda deniz daha dalgalı.
- **Gece:** kıyı ışıklarının suda titreyen sarı yansımaları.
- **Rıhtım:** suya bakan kenarda granit kenar taşı, demir **babalar**, kıyı duvarında eski **lastik usturmaçalar**.
- Rıhtıma halatla bağlı **balıkçı tekneleri** (beyaz gövde, mavi bant, küçük kaptan köşkü) dalgada sallanıyor.
- Su üstünde daire çizip kanat çırpan **martılar**.
- **Kapatma:** `world3d/water3d.gd` içindeki `const ENABLED: bool = true` → `false` (eski düz su karoları; tekne ve martı yok).
- Riskler: orta. Yeni su shader'ı (`water.gdshader`) Godot'ta ilk kez derleniyor; derleme hatası olursa su görünmez/pembe olur → ENABLED=false ile eski suya dön ve hatayı bildir. Su artık tek büyük düzlem (haritanın altında); kara karolarının üstü onu örter.

## v37 — 01.12.2026 (test bekliyor)
- **Sokak mobilyası (H5):** kaldırımlar artık boş değil: taşan poşetli **çöp konteynerleri**, kenar mahallede **beton elektrik direkleri** (travers, izolatör, trafo kutusu, binalara sarkan abone kabloları), caddelerde **otobüs durakları** (cam arka, bank, gece yanan reklam panosu, sarı-lacivert tabela).
- **Büfe** (gazete standı, gece yanan vitrin), **ATM köşkü** (banka renkli başlık, yanan ekran), **çay ocağı köşesi** (alçak masa, tabureler, demlik, ince belli bardaklar, mavi tüp).
- Caddede turuncu-beyaz **delineatörler**, sokakta gri **yaya bariyeri**; park çizgili yerlerde dik, geniş sokaklarda kaldırıma paralel **park etmiş arabalar**, kaldırımda **motosikletler** (kimisinin arkasında kırmızı kurye kutusu).
- **Sokak kedileri** (oturan ve güneşlenen), mama ve su kapları, arada bir tahta kedi evi; kulağında sarı belediye küpesiyle yatan **sokak köpekleri**. Sevgiyle.
- Semt başına yoğunluk ve eşya ağırlıkları `data/sokak_esyasi.json`'da (ör. Beyoğlu'nda direk yok, kenar mahallede çok).
- **Kapatma:** `world3d/street_furniture3d.gd` içindeki `const ENABLED: bool = true` → `false`.
- Riskler: düşük-orta. Hepsi görsel (çarpışma yok; yayalar ve oyuncu içinden geçebilir). Küçükler 150 m'de kaybolur; parça başına üçgen sayısı artar, FPS'i F3 ile kontrol et.

## v36 — 01.12.2026 (test bekliyor)
- **Refüj (H4b):** geniş caddelerin ortasında bordürlü refüj: çoğunda Türkiye usulü **siyah-sarı boyalı bordür**, kiminde granit; çim, şimşir çalıları, **alt yarısı kireç badanalı genç ağaçlar** ve iki şeridin üstüne kol uzatan **çift kollu aydınlatma direkleri** (gece yanar).
- Refüj araçların izlediği yol çizgisinin tam ortasında: trafik içinden geçmez. Kavşakta, yaya geçidinde, tramvay/başka hatla çakışan yerde, keskin dönemeçte ve araçların geri döndüğü hat uçlarında kesilir.
- **Kaldırım rampaları:** kaldırım şeridinin bittiği yerde eğimli iniş ve **sarı kabartmalı (hissedilebilir) yüzey**; blok köşelerinde kaldırım artık köşeyi dönüyor, rampalar iki yöne iniyor.
- **Kapatma:** `world3d/medians3d.gd` içindeki `const ENABLED: bool = true` → `false` (refüj ve rampa yok).
- Riskler: orta-düşük. Refüj yalnız görsel (oyuncunun aracı içinden geçebilir). Bölge değişiminden 0.5 sn sonra bir kez kurulur (kısa takılma olabilir). Ağaç tepeleri 3.5 m'den başlar, otobüs 3.2 m.

## v35 — 01.12.2026 (test bekliyor)
- **Bina parselleri (H1b):** sokak boyunca yan yana iki karo artık çoğu zaman tek bina: aynı renk, aynı kat sayısı, tek apartman kapısı. Kırma çatılar sıra sıra piramit yerine iki karoya yayılan **mahyalı çatı** oldu.
- **Köşe binaları:** iki sokağın kesiştiği köşelerde üst katlar **pahlı** (köşegen cephe), her katta köşeyi dolduran **üçgen köşe balkonu** ve demir korkuluk, en üstte saçak. Zemin kat kare kaldı (köşe dükkânı, çarpışma değişmedi).
- **Kalkan duvarı reklamları:** alçak bir binanın üstünde kalan sağır yan duvarlara arada bir boyanmış dev reklam: Turkcel, Trendoş, Doyurgan, Kardeşler Nakliyat, Kraliçe Kolonya... Bazıları yıllardır güneş yemiş, soluk. Metinler `data/duvar_reklamlari.json`'da (eklemesi kolay).
- Balat/Fatih eski evleri birleşmez: dar ve rengârenk kalır.
- **Kapatma:** `world3d/parcels3d.gd` içindeki `const ENABLED: bool = true` → `false` (v34 görünümü: her karo ayrı bina, kare köşe, reklam yok).
- Riskler: orta-düşük. Bina tipi/yüksekliği artık parsel çapasından okunur (kamera çarpışması da aynı yüksekliği kullanır). Reklam yazıları parça başına birkaç Label3D (260 m'de kaybolur).

## v34 — 01.12.2026 (test bekliyor)
- **Arnavut kaldırımı (H4):** tarihi yarımada (Eminönü, Sultanahmet, Balat...) ve Beyoğlu ara sokakları artık yarım kaydırmalı sıralarda yuvarlak taş döşeli; yağmurda taşlar parlar.
- Kaldırımların yola bakan kenarında **granit bordür taşı**.
- Yollarda ve sokaklarda **rögar kapakları**, bordür dibinde **yağmur suyu ızgaraları**, cadde kenarlarında beyaz **park çizgileri**.
- **Hata düzeltmesi:** bazı zemin karoları, ağaç tepeleri ve eski çatı depoları gece lamba gibi parlıyordu. Kök neden: renk koyulaştırılırken (`renk * 0.9`) alfa da küçülüyordu; shader alfa 0.85-0.95'i "sokak lambası" sayıyor. Artık alfa korunuyor (`_dim`).
- **Kapatma:** `world3d/street_ground3d.gd` içindeki `const ENABLED: bool = true` → `false` (düz zemin, bordürsüz kaldırım).
- Riskler: düşük. Hepsi ayrıntı mesh'inde, zemine yapışık ince yüzeyler.

## v33 — 01.12.2026 (test bekliyor)
- **Malzeme ve doku (H3):** duvarlar artık tek renk değil: sıva lekeleri ve nem izleri, Beyoğlu taş binalarında kesme taş blok deseni, tuğlada hafif ton farkı.
- **Pencere altlarından süzülen kir izleri** ve duvar diplerinde zemin hizası kir (yağmur sıçraması).
- **Zemin katta grafiti ve yırtık, solmuş afişler**; gece inen kepenklerin bir kısmında da grafiti var.
- **Asfalt:** yollarda tane dokusu, kıvrımlı çatlaklar ve koyu asfalt yamaları; kaldırım ve meydanlarda hafif taş tanesi.
- Dokular kodla üretildi: `tools/doku_uret.py` (numpy + PIL) → `art/textures/` (4 küçük PNG, toplam ≈170 KB). Godot ilk açılışta bunları içe aktarır (birkaç saniye).
- **Kapatma:** `world3d/doku3d.gd` içindeki `const ENABLED: bool = true` → `false` (shader eski düz renklerle çizer).
- Riskler: düşük. Yalnızca 280 m içinde çalışır. Dokular bulunamazsa uyarı yazar ve katmanı hiç açmaz.

## v32 — 01.12.2026 (test bekliyor)
- **Cephe hayatı (H2):** pencere altlarında klima dış üniteleri, pencere önlerinde sardunyalı çiçeklikler, yağmur boruları, cephe boyunca giden telefon kabloları.
- Dükkânların üstünde renkli **tenteler**; apartmanların bir cephesinde **giriş kapısı**, beton saçak, gece yanan kapı lambası, **mavi kapı numarası** ve zil paneli.
- Açık balkonlarda saksılar, **çamaşır ipi** (rengârenk çamaşırlarla), arada bir çanak anten.
- Dar sokaklarda karşı binaya uzanan **sarkık elektrik kabloları** ve sokak üstünden geçen çamaşır ipleri (en çok Balat, Tarlabaşı ve kenar mahallelerde).
- **Gece kepenkler iner:** hava karardıkça dükkânların çoğu oluklu kepenk indirir; bakkal, büfe, lokanta gibi bir kısmı ışıklı kalır.
- **Kapatma:** `world3d/facade_life3d.gd` içindeki `const ENABLED: bool = true` → `false` (eşyalar çizilmez, gece kepenk inmez).
- Riskler: düşük-orta. Hepsi ayrıntı mesh'inde (150 m ötesi çizilmez, gölge yok); parça üretimi biraz daha uzar. Kablolar 5.5 m üstünde, araçlara değmez.

## v31 — 01.12.2026 (test bekliyor)
- **Binalar artık düz kutu değil (H1):** her semtin kendi bina karışımı var. Apartmanlarda zemin kat dükkân, kat silmesi, **cumba** ya da demir korkuluklu **balkonlar** (bir kısmı camla kapatılmış), bazılarında kiremitli kırma çatı; düz çatılarda su deposu, güneş enerjili termosifon, çanak anten, merdiven kulesi.
- **Fatih/Balat eski evleri:** renkli cephe, üst katlar ahşap payandalı **çıkma** ile sokağa taşar, saçaklı kiremit beşik çatı, ahşap tahta kaplama, açık panjurlar, tuğla baca.
- **Beyoğlu taş apartmanları:** yüksek tavanlı katlar, rustik zemin kat, her katta silme, pencere alınlıkları, **Fransız balkonlar**, gölge atan büyük korniş, çatıda bacalar.
- **Kaçak kat / gecekondu** (en çok kenar mahallelerde): sıvasız tuğla, beton hatıllar, korkuluksuz balkon, tepede yarım kalmış kolonlar ve **paslı filiz demirleri**, yarım örülmüş duvar, mavi su deposu.
- **Plazalar** yalnızca büyük yol kenarında 3x3 karoluk bloklar halinde: cam giydirme cephe, gece ofis ışıkları, giriş saçağı, çatıda teknik kat ve kırmızı uçlu anten.
- Bitişik nizam: alçak komşuya bakan yüzler artık pencereli değil, sağır **kalkan duvarı** (ara sıra küçük bir pencere). Gece pencerelerin bir kısmında mavi televizyon ışığı.
- **Kapatma:** `world3d/buildings3d.gd` içindeki `const ENABLED: bool = true` → `false` (eski kutu binalar ve eski yükseklikler geri gelir; shader eski alfa 0.5 duvarları yine pencereli çizer).
- Riskler: orta. `city.gdshader` duvar bölümü yeniden yazıldı (türü köşe alfasından okur, korkulukta `discard`). Bina yükseklikleri değişti (kamera çarpışması ve tabelalar aynı fonksiyonu kullanıyor). Parça (chunk) üretimi biraz daha ağır; ilk yüklemede kısa takılma olursa haber ver.

## v30 — 30.11.2026 (test bekliyor)
- **Ayaklı tabelalar:** tek katlı binalardaki dükkânların (v17'de tabelası çıkmayanlar) adı artık kaldırımda, duvardan 1 m önde iki ayaklı tabelada duruyor.
- Ayaklı tabela daha dar (en fazla ≈2.4 m), iki yüzünde de yazı var; kutu yine kategori renginde.
- Önce cephe tabelası aranır; yalnızca uygun cephe yoksa ayaklı tabela konur. Cadde (araç yolu) üstüne konmaz.
- **Kapatma:** `world3d/shop_signs3d.gd` içindeki `const STANDS: bool = true` → `false` (yalnız cephe tabelaları). Hepsi için `ENABLED`.
- Riskler: düşük. Yalnızca `shop_signs3d.gd` değişti (yeni yedek yerleşim + tabela ayakları).

## v29 — 30.11.2026 (test bekliyor)
- **Yayalar sirene tepki veriyor:** siren açıkken aracın önündeki (≈20 m, şerit genişliğinde) yayalar yolun kenarına doğru kaçar.
- Yakındaki diğer yayalar durup izler; arada biri laf atar: "Hayırdır, nereye yangın var?", "Çekil oğlum, devlet geçiyor!", "Videoya al, videoya!" (7 replik, 5 sn'de bir).
- Yaya geçidinden karşıya geçmekte olanlara dokunulmaz (geçişlerini bitirirler).
- **Kapatma:** `world/siren.gd` içindeki `const PEDS_REACT: bool = true` → `false` (siren kalır, yayalar tepki vermez).
- Riskler: düşük. Yalnızca `world/siren.gd`'ye 40 satır.

## v28 — 30.11.2026 (test bekliyor)
- **Oyuncuya şemsiye:** telefondan Trendoş'ta şemsiye aldıysan, yağmurlu günde yürürken zabıtanın elinde lacivert şemsiye görünür (yayalarınkiyle aynı model).
- Araçta ya da scooter'dayken şemsiye kapanır (görünmez); zemin ıslanmaya başlayınca (~4 sn) açılır.
- Kahraman değişince (yeni bölüm) şemsiye yeni modele kendiliğinden takılır.
- Şemsiyesiz ıslanma bildirimleri eskisi gibi; şemsiye alınca kesilir.
- **Kapatma:** `world3d/rain_look3d.gd` `ENABLED` (tüm yağmur görünümüyle birlikte kapanır).
- Riskler: çok düşük. Yalnızca `rain_look3d.gd`'ye 25 satır.

## v27 — 30.11.2026 (test bekliyor)
- **Siren (araçtayken G):** yükselip alçalan siren sesi, tepe lambası hızlı kırmızı-mavi yanıp söner ve çevreyi renkli ışıkla boyar. Araçtan inince kendiliğinden kapanır.
- **Trafik kenara çekilir:** siren açıkken önündeki (≈30 m içi, aynı yöne giden) araçlar sağa ≈1.5 m kayıp durur; tramvay kayamaz, sadece durur. Siren kapanınca yollarına devam ederler.
- Siren açıkken kırmızıda geçme cezası (v23) kesilmez.
- Mizah: telsiz ihbarı yokken sireni 40 sn'den uzun açık tutarsan amir fark eder: −1 ve "Sireni çay ocağına yetişmek için açmıyoruz evladım" (2 dakikada en fazla bir kez).
- Değişiklik: siren kapalıyken tepe lambası artık yanmıyor (önceden araçta hep yanıp sönüyordu).
- **Kapatma:** `world/siren.gd` başındaki `const ENABLED: bool = true` → `false` (G çalışmaz, lamba eskisi gibi hep yanıp söner).
- Riskler: düşük-orta. Yeni dosya `world/siren.gd`; `vehicles.gd`'ye çekilme (12 satır), `main.gd` 7 satır, `red_light_fine.gd` 2 satır, başlık ekranı yardım metni.

## v26 — 30.11.2026 (test bekliyor)
- **Pazar tezgâhları artık katı:** hafta sonu pazarı kurulduğunda (v20) tezgâhların içinden yürünemez; oyuncu, zabıta aracı ve yayalar tezgâha takılır, koridordan dolaşır.
- Araçla pazara dalarsan tezgâha çarpma tepkisi verir (duvara çarpma gibi).
- Pazar kurulurken tam bir tezgâhın üstünde duruyorsan o tezgâh sana engel olmaz (sıkışma olmasın).
- Pazar toplanınca (19:00 ya da hafta içi) ve bölge değişince engeller kalkar.
- **Kapatma:** `world3d/pazar3d.gd` içindeki `const BLOCK: bool = true` → `false` (tezgâhlar yine yalnız görüntü). Tüm pazar görüntüsü için `ENABLED`.
- Riskler: düşük-orta. `systems/game_state.gd` `is_land` artık engel listesine de bakıyor (liste boşken eski hızında). Bir yerde sıkışırsan bildir.

## v25 — 30.11.2026 (test bekliyor)
- **Telefona Harita uygulaması:** P → ana ekranda **0** (10. uygulama, yeşil "H"). Üstte çevrenin küçük haritası (kuzey yukarıda, beyaz nokta sensin), altta en yakın 9 mekân: kategori, semt ve uzaklık (m/km).
- Haritadaki renkli noktalar listedeki numaralarla eşleşir; **1-9** ile mekânı hedef olarak işaretle, **0** işareti kaldırır.
- İşaretlenen yer görev hedefinin önüne geçer: minimapte sarı nokta + rota çizgisi (v21), şehirde sarı ışık sütunu, büyük haritada (M) işaret.
- Hedefe ~8 m yaklaşınca "İşaretli yere vardın" bildirimi gelir ve işaret kalkar; sonra görev hedefi geri döner.
- **Kapatma:** `ui/phone_map_app.gd` başındaki `const ENABLED: bool = true` → `false` (uygulama ana ekrandan kalkar).
- Riskler: düşük. Yeni dosya `ui/phone_map_app.gd`; `phone.gd` uygulama listesi `apps` değişkenine taşındı, `main.gd`'ye `nav_target()` (14 satır), `world3d.gd` 1 satır.

## v24 — 30.11.2026 (test bekliyor)
- **Yaşlı yayalara gri saç:** amca ve teyze tipindeki yayaların saçı (ve amcaların bıyığı) gri; her beş kişiden biri "boyatmış", koyu saçlı.
- Pazar kalabalığındaki (v20) amca ve teyzeler de aynı kurala uyar.
- Ten rengi dağılımı değişmedi; yalnızca saç rengi seçimi.
- **Kapatma:** `world3d/world3d.gd` içindeki `const GRAY_HAIR: bool = true` → `false`.
- Riskler: çok düşük. `world3d.gd` `_update_npcs` içinde 3 satır, `pazar3d.gd`'de 3 satır.

## v23 — 30.11.2026 (test bekliyor)
- **Kırmızıda geçme cezası:** zabıta aracıyla kırmızı ışıkta kavşağa girersen amir −1, düdük sesi ve mizahi bildirim ("Zabıta da olsan ışık ışıktır", "Kavşaktaki simitçi bile durdu, sen durmadın"... 6 replik).
- Sarıda geçmek serbest; kavşakta çok yavaş (≈3 m/s altı) sürünürken ceza yok.
- Aynı kavşak için 30 sn, genel olarak 8 sn içinde ikinci ceza gelmez (ceza yağmuru olmasın).
- Oyunda henüz siren olmadığı için ceza her zaman geçerli (siren eklenirse dosyada not var).
- **Kapatma:** `world/red_light_fine.gd` başındaki `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Yeni dosya `world/red_light_fine.gd`, `main.gd`'ye 3 satır. Kavşak merkezine 7 m yaklaşınca algılar; geniş caddede kenardan geçince ceza kaçabilir, haksız ceza görürsen bildir.

## v22 — 30.11.2026 (test bekliyor)
- **Performans (LOD):** şehir parçalarındaki küçük ayrıntılar (çatıdaki su depoları/klimalar, kaldırım taşları, yol şeritleri, zebralar, park bankları, raylar) ayrı bir katmana alındı; kameradan ~150 m ötede çizilmez ve gölge hesabına hiç girmez.
- Binaların pencere ve vitrin deseni 280 m ötede hesaplanmaz; uzak duvarlar düz renkte, gece hafifçe ışıldar (uzak binalardaki titreşim de azalır).
- Sokak lambaları, ağaçlar ve bina gövdeleri uzaktan görünmeye devam eder.
- F3 ile önce/sonra karşılaştır: özellikle gölgeler açıkken ve görüş mesafesi 5-6 iken FPS artmalı.
- **Kapatma:** `world3d/city3d.gd` içindeki `const LOD_ENABLED: bool = true` → `false` (ayrıntılar eskisi gibi tek mesh'te; pencere uzaklık sınırı shader'da kalır, onu kapatmak için `city.gdshader`'da `280.0`'ı `99999.0` yap).
- Riskler: orta-düşük. Ayrıntılar 150 m'de birden kaybolur (sis çoğunu gizler); yakında eksik kaldırım/şerit görürsen bildir. Yaya ve araç MultiMesh'leri zaten 170 m'de tek tek gizleniyor, onlara dokunulmadı.

## v21 — 30.11.2026 (test bekliyor)
- **Minimap rota çizgisi:** görev hedefi varken minimapte oyuncudan hedefe giden yürünebilir yol sarı çizgiyle (siyah kenarlı) gösterilir; binaların içinden değil, sokak, meydan, köprü ve rıhtımlardan geçer.
- Yol her saniye ve hedef değişince hemen yeniden hesaplanır; yürüdükçe çizgi kısalır.
- Yayalar gibi düşünür: kaldırım ve meydanı cadde ortasına, rayı her şeye tercih eder (cadde 1.6x, ray 3x maliyet).
- Hedef çok uzaksa (≈180 karo üstü) çizgi hedef yönündeki bir ara noktaya kadar çizilir, yaklaştıkça tamamlanır.
- **Kapatma:** `ui/route_line.gd` başındaki `const ENABLED: bool = true` → `false` (minimap yalnız hedef noktasını gösterir).
- Riskler: orta-düşük. Yeni dosya `ui/route_line.gd` (Godot AStarGrid2D), `ui/minimap.gd`'ye 12 satır. Rota penceresi (256x256 karo) yeniden kurulurken çok kısa bir takılma olabilir; F3'te sıçrama görürsen bildir.

## v20 — 30.11.2026 (test bekliyor)
- **Pazar yeri 3D:** Cumartesi ve Pazar 07:00-19:00 arası, "...Pazarı" ve "pazar simülatörü" mekânlarının çevresindeki sokak/meydan karolarına karşılıklı iki sıra tenteli tezgâh kurulur (en fazla 10 karo, 40 tezgâh).
- Tente renkleri karışık (kırmızı, mavi, sarı, yeşil, beyaz, turuncu); bazı tezgâhların yanında ürün kasaları.
- Her tezgâhın arkasında beyaz önlüklü esnaf durur; tezgâh önünde ürünleri süzen müşteriler, ortadaki koridorda ağır ağır gezinen kalabalık (teyze ağırlıklı, amca, genç, turist).
- Yalnızca oyuncuya en yakın (250 m içi) pazar çizilir; hafta içi ve akşam tezgâhlar toplanır.
- Denetim / tezgâh açma eskisi gibi E menüsünden.
- **Kapatma:** `world3d/pazar3d.gd` başındaki `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Yeni dosya `world3d/pazar3d.gd`, `world3d.gd`'ye 6 satır. Tezgâhlar yalnız görüntü: oyuncu ve yayalar içinden geçebilir. Test: günü Cumartesi'ye getir, Samatya/Karagümrük/Kasımpaşa Pazarı'na git.

## v19 — 30.11.2026 (test bekliyor)
- **Adım sesleri:** yürürken her adımda ses; zemine göre değişir: kaldırım/asfalt sert "tık", park, kum ve sahada yumuşak hışırtı, köprü ve rıhtımda tok tahta sesi, yağmurlu günde ıslak şıpırtı. Shift ile koşarken daha yüksek ve sık.
- **Motor sesi:** zabıta aracındayken hıza göre perdesi yükselen motor uğultusu (rölantide alçak, gaza basınca tizleşir). Araçtan inince yavaşça susar.
- **Scooter:** sürerken ince elektrik vınlaması.
- Tüm sesler kodla üretiliyor (yeni ses dosyası yok); Esc ayarlarındaki efekt sesi düzeyine uyar.
- **Kapatma:** `world3d/move_sounds.gd` başındaki `const ENABLED: bool = true` → `false`.
- Riskler: düşük-orta. Yeni dosya `world3d/move_sounds.gd`, `world3d.gd`'ye 3 satır. Motor sesi AudioStreamGenerator ile her kare dolduruluyor; cızırtı ya da kesik ses olursa bildir (tampon 0.15 sn).

## v18 — 30.11.2026 (test bekliyor)
- **Yağmur görünümü:** yağmurlu günde (günlerin ~%30'u) zemin yavaş yavaş ıslanır: asfalt ve kaldırım koyulaşır, yer yer gökyüzünü yansıtan su birikintileri çıkar. Gece birikintilerde lamba ışığı parlar.
- Gökyüzü griye döner, güneş zayıflar, sis koyulaşır; duvar ve çatılar da hafif koyu görünür.
- **Şemsiyeler:** yağmur başlayınca yayaların yaklaşık %30'u renkli şemsiyeyle yürür (siyah, lacivert, bordo...). Çocuk boyundaki yayaların şemsiyesi de küçük.
- Yağmur durunca zemin ~40 saniyede kurur (ıslanma ~12 sn).
- **Kapatma:** `world3d/rain_look3d.gd` başındaki `const ENABLED: bool = true` → `false` (zemin kuru, gök mavi, şemsiye yok; yağmur damlaları eskisi gibi yağar).
- Riskler: düşük. Yeni dosya `world3d/rain_look3d.gd`, `city.gdshader`'a `wet` parametresi (0 iken eski görünüm), `world3d.gd`'ye 3 satır. Test için yağmurlu bir gün beklemek gerekebilir (günü atla).

## v17 — 30.11.2026 (test bekliyor)
- **Dükkân tabelaları:** 75 m içindeki lokanta, kahveci, market, AVM, eczane/sağlık, eğlence, esnaf ve kamu mekânlarının adı, en yakın binanın zemin kat cephesinde (≈3.3 m yükseklikte) yatay tabela olarak duruyor.
- Tabela kutusu kategori renginde, yazı beyaz; uzun adlar iki satıra bölünür, sığmazsa küçülür. Gece hafif ışıldar.
- Aynı cepheye iki tabela binmez; en fazla 18 tabela aynı anda görünür (yakından uzağa).
- Uçan tabelalar eskisi gibi duruyor (uzaktan yön bulmak için).
- **Kapatma:** `world3d/shop_signs3d.gd` başındaki `const ENABLED: bool = true` → `false`.
- Riskler: düşük. Yeni dosya `world3d/shop_signs3d.gd`; `world3d.gd`'ye 6 satır (kurulum + bölge değişince önbellek sıfırlama). Tabela tek katlı binalara asılmaz; yanlış yüze binerse ekran görüntüsü at.

## v16 — 30.11.2026 (test bekliyor)
- **Ayarlar** duraklatma ekranında (Esc): 1/2 fare hassasiyeti (0.3x-2.5x), 3/4 ana ses (eski +/- da çalışır), 5/6 efekt sesi, 7 gölge aç/kapa, 8 sis aç/kapa, 9/0 görüş mesafesi (3-6 parça = 288-576 m).
- Her değişiklik anında uygulanır ve `user://ayarlar.cfg`'ye kaydedilir; oyun açılınca geri yüklenir.
- Yavaş bilgisayarda: gölgeyi kapat (7) ve görüş mesafesini 3-4'e indir (9); F3 ile FPS farkına bak.
- **Kapatma:** `ui/settings.gd` başındaki `const ENABLED: bool = true` → `false` (eski duraklatma ekranı, kayıtlı ayarlar uygulanmaz).
- Riskler: düşük. `city3d.gd`'de VIEW sabiti yerine `view` değişkeni, `world3d.gd` fare çarpanı, `sfx.gd` efekt ses kaydırması, `title_screen.gd` duraklatma metni.

## v15 — 30.11.2026 (test bekliyor)
- **Yayalar tipine göre görünüyor** (konuşma replikleriyle aynı tip): hödük kasketli ve bıyıklı, afacan ters kepli ve çocuk boyunda, teyze başörtülü, uzun etekli, elinde pazar poşeti; amca kasket + yelek + baston.
- Genç sırt çantalı, turist güneş şapkalı ve göğsünde fotoğraf makinesi, asosyal kulaklıklı ve kapüşonlu, esnaf beyaz önlüklü; esnafların üçte biri simitçi: başında bezli tabla, üstünde simitler.
- Başörtüsü ve sırt çantası rengi kişiden kişiye değişir; poşet ve baston kolla birlikte sallanır.
- Performans: yayalar yine toplu çiziliyor (9 tip = 9 çizim çağrısı, önceden 1). F3 ile kontrol edilebilir.
- **Kapatma:** `world3d/people_types.gd` başındaki `const ENABLED: bool = true` → `false` (herkes eski düz modele döner).
- Riskler: düşük-orta. `world3d.gd` `_update_npcs` yeniden yazıldı (tip başına MultiMesh ve yuva sırası), `people_mesh.gd` gövdeyi `add_body`'ye ayırdı, `people.gdshader`'a 4 aksesuar rengi eklendi.

## v14 — 30.11.2026 (test bekliyor)
- **Yaya geçitleri:** trafik hatları boyunca her ~75 m'de bir ve ışıklı kavşakların iki yanında yolu boydan boya kesen beyaz zebra çizgileri.
- Yakındaki yayalar ara sıra geçide yürüyüp karşıya geçer; geçitte yaya varken gelen araçlar geçidin önünde durur, arkadakiler kuyruk olur.
- Yayalar yoldan rastgele dalmayı neredeyse bıraktı (%1.5 → %0.4); karşıya geçmek için geçidi kullanıyorlar.
- Geçidin tam üstünde araç varken yaya geçmeye başlamaz. Gece 00-06 kimse geçmez.
- **Kapatma:** `world/crosswalks.gd` başındaki `const ENABLED: bool = true` → `false` (çizgiler, geçen yayalar ve araçların durması kapanır).
- Riskler: orta-düşük. `npc_layer.gd` 4 satır (geçen yayayı atla), `vehicles.gd` 3 satır, `main.gd` 6 satır, `world3d.gd` 3 satır; yeni dosyalar `world/crosswalks.gd`, `world3d/crosswalks3d.gd`. Oyuncunun aracı geçitte durmak zorunda değil (yayaya çarpınca eskisi gibi kenara sıçrar).

## v13 — 30.11.2026 (test bekliyor)
- **Trafik ışıkları:** trafik hatlarının kesiştiği ve birleştiği kavşaklarda köşe direkleri, tepede iki ışık kafası (biri kuzey-güney, biri doğu-batı akışına bakar). Lambalar gece de parlar.
- 20 saniyelik tek döngü: 8 sn yeşil, 2 sn sarı, sonra öbür yön. Araçlar kırmızı/sarıda kavşağa ~1.5 karo kala durur; arkadakiler kuyruk olur (önceden yavaş araç duran aracın içinden geçebiliyordu, düzeldi).
- Su/mendil satan çocuklar ve mendil/çiçek satan kadınlar artık kırmızıda bekleyen araçların da sürücü camına gidiyor.
- Not: kavşaklar `routes.json` hatlarından bulunur; İstanbul'da 6-7, diğer şehirlerde 3-4 kavşak var. Oyuncunun aracı ışığa uymak zorunda değil (henüz ceza yok).
- **Kapatma:** `world/traffic_lights.gd` başındaki `const ENABLED: bool = true` → `false` (direkler çizilmez, araçlar eskisi gibi akar).
- Riskler: orta-düşük. `vehicles.gd`'de 4 satır (ışıkta dur + "stopped" bayrağı), `main.gd` 4 satır, `world3d.gd` 3 satır; yeni dosyalar `world/traffic_lights.gd`, `world3d/traffic_lights3d.gd`. Direk bir binanın içine denk gelirse o köşe atlanır.

## v12 — 30.11.2026 (test bekliyor)
- **Sokak hayatı:** cami önlerinde kartona oturmuş yaşlı amca/teyzeler, köprü ve iskelelerde mendil/çiçek satan kadınlar, kavşak kenarlarında su ve mendil satan çocuklar (bölge başına en fazla 28 kişi, saatlerine göre: çocuklar yalnızca 10-19 arası sokakta).
- Yanlarından geçerken seslenirler ("Mendil al, hayır dua al!"). Zabıta aracıyla yanlarında yavaşlayınca/durunca sürücü camına gelirler.
- Yanlarına gidip (araçtaysan camdayken) **E**: yaşlılara bozukluk/çorba, hal hatır sorma, sosyal yardım masasına yönlendirme ya da yer değiştirmesini rica etme; satıcılardan alışveriş, seyyar satış izni sorma, görmezden gelme.
- Çocuklarda ceza/kovalama yok: su-mendil al, simit-ayran ısmarla, okulunu sor ya da **Sosyal Destek ekibine haber ver** (çocuk o köşeden kalıcı olarak kaybolur, vicdan +2).
- Vicdan günde bir kez artar (para basıp vicdan toplanmasın); "yer değiştir" amir +1, vicdan −1.
- Görünüm şimdilik prosedürel: başörtüsü, uzun etek, mendil kutusu, su kasası, çiçek kovası, karton + kâğıt bardak; çocuklar %72 boy. Çizimler gelince modelle değişecek.
- **Kapatma:** `world/street_life.gd` başındaki `const ENABLED: bool = true` → `false` (kimse doğmaz, E/ipucu/çizim kapanır).
- Riskler: orta. Yeni dosyalar `world/street_life.gd`, `world3d/street_life3d.gd`; `main.gd`'de 6 satır (E önceliği: yanında sokak satıcısı varsa mekân menüsünden önce o açılır), `world3d.gd`'de 3 satır. Nokta bulma mekân çevresindeki karoları tarar; hiç nokta çıkmazsa kimse görünmez.

## v11 — 30.11.2026 (test bekliyor)
- Araçtayken **V** tuşu kamera modunu değiştirir: arkadan takip / kaput üstü (sürücü gözü). Modun adı bildirim olarak çıkar.
- Araç hızlandıkça görüş açısı 70°'den 82°'ye yumuşakça açılır; yüksek hızda yol daha hızlı akıyor hissi verir. Araçtan inince normale döner.
- Başlık ekranındaki tuş listesine "V: araç kamerası" eklendi.
- Küçük iş seçildi: v5–v10 henüz test edilmedi; trafik ışıkları ve yaya geçidi test sonrasına bırakıldı.
- Riskler: düşük (`world3d.gd` kamera fonksiyonu + `main.gd`'de V tuşu). Kaput kamerası aracın içini/tepe lambasını gösterirse yükseklik `_hood_camera` içinde ayarlanır.

## v10 — 30.11.2026 (test bekliyor)
- Mekân tabelaları artık uzaklığa göre küçülür ve solar: 30 m içindekiler tam boy, ~137 m'dekiler yarı boy ve yarı saydam. Ekran daha az kalabalık görünür.
- Tabela çerçeve rengi (kategori rengi) de uzaklıkla birlikte soluklaşır.
- Küçük iş seçildi: v5–v9 henüz test edilmedi; büyük sistemler (trafik ışıkları) test sonrasına bırakıldı.
- Riskler: çok düşük (yalnızca `world3d.gd` `_update_signs` içinde boyut/saydamlık hesabı).

## v9 — 30.11.2026 (test bekliyor)
- F3: sağ altta FPS sayacı (kare süresi ms ve çizim çağrısı sayısıyla). 50+ yeşil, 30-50 sarı, 30 altı kırmızı.
- Başlangıç ekranındaki kısayol listesine F3 eklendi.
- Küçük iş seçildi: v5–v8 henüz test edilmedi. Sayaç, test ederken performans sorunlarını görmeyi kolaylaştırır.
- Riskler: çok düşük (yalnızca `hud.gd` içinde yeni etiket ve `_process`).

## v8 — 29.11.2026 (test bekliyor)
- Trafik sırası: araçlar öndekinin arkasında durur, kuyruk oluşur.
- Yayalar kaldırımda yürür (%1.5'i yoldan geçer), gece 00-06 sokaklar boşalır.
- Araçtayken H: korna, yayalar kaçışır. Yayaya çarpınca kenara itilir ve laf atar.
- Riskler: `vehicles.gd` takip döngüsü (is_same), yeni `find_near`.

## v7 — 29.11.2026 (test bekliyor)
- Zabıta modeli bacak/kol sallayarak yürür (`body_walk.gdshader`, iskeletsiz).
- Kaldırım işgali eşyaları gerçek model: sandalye, masa, tenteli tezgâh, kasa, A tabela.

## v6 — 29.11.2026 (test bekliyor)
- Sokak lambaları (gece yanar), yol şeritleri, kavşakta zebra, iki katlı ağaçlar, banklar.
- Minimap kamerayla döner (K = kuzey). Gece araç farı. Yürüme 3.2 m/s.

## v5 — 29.11.2026 (test bekliyor)
- Prosedürel yürüyen yayalar; taksi, dolmuş, otobüs, tramvay, vapur, zabıta pikabı modelleri; 3D scooter; fare tekerleğiyle yakınlaştırma; araçtan inince beliren 2D sprite hatası giderildi.

## v4 — 29.11.2026 (test edildi kısmen)
- Hunyuan3D zabıta modeli oyuncu olarak.

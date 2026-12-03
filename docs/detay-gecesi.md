# Detay Gecesi — tasarım defteri (kullanıcı isteği 02.12 gece)

> Kullanıcı: "Gece boyu oyunu iyice detaylandır: yeni mekân türleri (banka, okul, spor salonu...), yeni insan tipleri, tonla detay.
> En kötü ihtimalle sadece tasarla; görsel kısmı ben gelince çözeriz."
> Kural: her oturum bu defterden **bir maddeyi kodlar** (ayrı dosya + `const ENABLED: bool = true`), kodlayamıyorsa maddeyi
> burada ayrıntılandırır (yerleşim ölçüleri, replikler, rutin tablosu). Görsel referans gerekiyorsa "GÖRSEL İSTE" listesine yazar.
> Çıta: taksi içi (kullanıcının beğendiği detay seviyesi). Mizah: sevecen gözlem, kimseyi aşağılamaz, siyaset/din tarafı tutmaz.
> Gerçek marka yok: parodi adlar (Turkcel, Trendoş, Doyurgan, Cıvıl, Martaş, Elmafon, Manisas, Naykı...).

## 0. Ortak altyapı (önce bu: D0)
Bugün içine girilebilen yerler: kahvehane, lokanta, ocakbaşı, börekçi (`world3d/mekan_ici3d.gd` TIP_ANAHTAR), çay bahçesi,
çarşı içi, taksi/otobüs/dolmuş/metrobüs/tramvay/vapur içi. Yeni türler aynı kalıba oturmalı:
- `world3d/ic_sablon/` altında tür başına bir dosya (`banka_ici3d.gd`, `okul_ici3d.gd`...). Ortak taban `ic_temel3d.gd`:
  oda kabuğu (zemin, duvar, tavan, floresan/LED şerit), kapı, pencere, ışık, `mekan_yasam.gd` ile çalışan/müşteri yerleştirme,
  `mekan_sahne3d.gd` kamera, çıkış.
- Eşleme: `data/ic_mekan.json` → `{"tur": "banka", "anahtar": ["Bankası", "Katılım", "ATM"], "saat": [9, 17], "kapali_gun": [6, 7]}`.
  Venue adı anahtara uyarsa kapıda E → içeri. Kapalı saatte kepenk + "Kapalıyız" tabelası (P3: kapalı olan açıkça kapalı görünsün).
- Tür başına 1-3 düzen çeşidi (tohum = venue id) → aynı türden iki yer birbirinin kopyası olmasın.
- Her iç mekânda en az: 1 çalışan rutini, 2-6 müşteri/ziyaretçi (yürür, bekler, konuşur), 1 zabıta etkileşimi (denetim/ceza/yardım),
  4+ ortam repliği, saatle değişen bir durum (sabah kalabalık, öğle arası, kapanış).

## 1. Yeni mekân türleri
Her satır: dış görünüş · iç düzen · insanlar · zabıta/oyuncu etkileşimi · mizah notu.

**D1 Banka şubesi** ("Esnaf Bankası", "Boğaziçi Katılım", "Halkın Bankası" parodileri) — ✔ v178 kodlandı (`world3d/ic_sablon/banka_ici3d.gd`)
- Dış: cam cephe, kurum renginde şerit tabela, yanında 2-3 ATM ("Paramatik") ve önünde kuyruk; güvenlik kamerası, kapı önünde sigara içen memur.
- İç: sıra numaratörü (kâğıt fiş + tavanda kırmızı LED ekran "A047 → 3 nolu vezne"), bekleme koltukları (metal, üçlü), 4-6 vezne camlı bölme,
  bireysel müşteri masaları, köşede müdür odası (cam), broşür standı, su sebili, saksıda yapay bitki, klima uğultusu.
- İnsanlar: güvenlik görevlisi (kapıda, X-ray yok, "çantanızı açar mısınız" ritüeli), veznedar ×3, bireysel müşteri temsilcisi, müdür,
  emekli maaş günü kalabalığı (ayın 17'si gibi bir gün kalabalık), elinde dosyayla esnaf, numarasını kaçıran amca.
- Etkileşim: ATM'den para çek (oyuncu parası zaten var → nakit/kart ayrımı yok, yalnız animasyon + "komisyon" esprisi), kuyrukta bekle
  (numara gelince vezne: "Esnaf ruhsat harcı yatır" → görevlerdeki harç ödemeleri burada), kapıda dilenci/mendilci şikâyeti (zabıta işi),
  ATM önüne park etmiş araç → ceza.
- Mizah: numaratör senin numarayı atlar; "Sistem şu an yavaş, efendim"; emekli teyze veznedara torun fotoğrafı gösterir.

**D2 Okul** (ilkokul / ortaokul / lise; "Yeldeğirmeni İlkokulu (kurgusal)" gibi mevcut mekânlar) — ✔ v179 kodlandı (`okul_ici3d.gd`; dış servis kuyruğu D2b)
- Dış: bahçe duvarı + demir parmaklık, Atatürk büstü yerine nötr "okul tabelası + bayrak direği", basketbol potası, servis minibüsleri sırası,
  kapıda nöbetçi öğretmen, okul çıkışında simitçi/çiğköfteci/oyuncakçı seyyar (zabıta için klasik!).
- İç: koridor (pano, gezi fotoğrafları, "Sessiz olalım" levhası), sınıf (sıralar, akıllı tahta + tebeşir tahtası birlikte, dolap, pencere kenarında
  saksı), kantin (tost makinesi, ayran dolabı, tezgâh, fiyat listesi), öğretmenler odası (çay ocağı!), müdür odası.
- Saat: 08:30 zil + bahçede toplanma, teneffüs (bahçe çocuk dolar, top), 12:30 öğle, 15:30 çıkış (servis kuyruğu, trafik kilitlenir), akşam boş.
- İnsanlar: öğretmen (kadın/erkek), nöbetçi öğretmen (düdük), müdür yardımcısı, kantinci, hizmetli, servis şoförü + hostes abla, veli (kapıda bekleyen),
  öğrenciler (önlüklü ilkokul / formalı lise; çocuk modelleri yalnız masum okul hayatı içinde).
- Etkileşim: okul çevresi seyyar denetimi (gıda güvenliği, "okul önü 100 m kuralı"), servis aracı kaldırım işgali, kantin fiyat denetimi,
  kayıp çocuk/servis kaçıran öğrenci olayı (yardım), veli toplantısı esprisi.
- Mizah: kantinci "tost bitti, ayran var"; teneffüste top duvarın öbür yanına kaçar, sen getirirsin.

**D3 Spor salonu** ("Demir Fitness", "Kasımpaşa Gym", "FormAl Spor Merkezi") — ✔ v180 kodlandı (`spor_ici3d.gd`)
- Dış: bodrum ya da üst kat, cama yapıştırılmış "Kayıtlar başladı %50", kapıda protein tozu reklamı.
- İç: koşu bantları sırası (TV'de müzik kanalı), dambıl rafı + ayna duvarı, bench, squat kafesi, kablo istasyonu, soyunma odası kapısı,
  resepsiyon (turnike, smoothie dolabı), hoparlörde yüksek müzik.
- İnsanlar: antrenör (eşofmanlı, düdük boynunda), "ayna önünde selfie" genç, sabah emekli yürüyüşçüler, öğlen beyaz yakalı, akşam kalabalık,
  kas yapmış ama hep aynı aleti kullanan abi.
- Etkileşim: oyuncu enerji/itibar için antrenman (mini oyun: tuşa ritimle bas), işgal denetimi (kaldırıma taşmış tabela), yüksek ses şikâyeti (gece).
- Mizah: "Bugün bacak günü" diyen ama hiç bacak çalışmayan; koşu bandında telefonla konuşan.

**D4 Eczane** (nöbetçi eczane sistemi; ✔ v182 `eczane_ici3d.gd`, harita işareti D4b): dış yeşil "E" levhası (gece yanar), "Nöbetçi Eczaneler" listesi camda; iç raflar, tezgâh, kan basıncı
ölçme köşesi, terazi. Eczacı + kalfa. Gece kapalıysa camda en yakın nöbetçi eczane yazar (haritada işaretlenir!).
**D5 Muhtarlık:** tek oda, muhtar masası, mühür, duvarda mahalle haritası, ilan panosu (kayıp kedi, satılık kanepe), çay. Muhtar = dedikodu ve ihbar kaynağı.
**D6 Kuaför / Berber:** (İ4 bekliyor — berber görseli gelince).
**D7 Kırtasiye + fotokopi:** okul yakınında; fotokopi makinesi kuyruğu, "Islak imza" esprisi, dosya-poşet duvarı.
**D8 Döviz bürosu / kuyumcu (Kapalıçarşı):** camekân ışıkları, kur panosu (yeşil-kırmızı LED), kapıda güvenlik.
**D9 Hamam (✔ v225 `hamam_ici3d.gd`):** göbek taşı, kurna, natır, peştemal; turist + mahalleli; sabah erkek, öğleden sonra kadın saati (iç sahne kapalı alanla sınırlı, mahremiyet gözetilir).
**D10 Oto sanayi / lastikçi (✔ v228 `oto_tamir_ici3d.gd`):** hidrolik kriko, lastik yığını, çırak; kaldırım işgali + yağ akıtma denetimi.
**D11 Halı saha:** gece projektör ışığı, "abi bir kişi eksik" → oyuncu davet edilir (mini maç), maç sonu kavga/ses şikâyeti.
**D12 Düğün salonu (mevcut "Gül Düğün Salonu"):** gece halay müziği, araba konvoyu korna olayı, takı töreni.
**D13 Nüfus/vergi dairesi (mevcut Vergi Dairesi):** sıra fişi + "Bugün sistem çöktü" günleri; bankayla aynı numaratör kodu.
**D14 Emlakçı:** vitrinde "Satılık 1+1 — Fiyat sorunuz", içeride çay; kira artışı dedikodusu.
**D15 Çamaşırhane / terzi / ayakkabı tamircisi / çilingir / nalbur:** tek oda dükkân şablonları (D0 tabanıyla bir oturumda 3'ü birden).
**D16 Benzinlik market + oto yıkama (✔ v227 market `benzinlik_ici3d.gd`; oto yıkama kalan):** gece açık, enerji içeceği dolabı, pompacı.
**D17 Kütüphane / internet kafe (✔ v230 `netkafe_ici3d.gd`):** sessizlik, öğrenciler, PS salonu bağırışı.

## 2. Yeni insan tipleri (karakter fabrikası tarifleri, `data/karakterler.json`)
Her tip: kıyafet katmanı + renk + aksesuar + varsayılan animasyon + 3-6 replik (`data/npc_lines.json`).
- **Hizmet:** banka memuru (takım/etek, yaka kartı), güvenlik görevlisi (lacivert üniforma, telsiz), öğretmen (hırka, dosya), nöbetçi öğretmen (düdük),
  kantinci (önlük), okul servis şoförü + hostes abla (yelek), eczacı (beyaz önlük), antrenör (eşofman), kuaför, muhtar (kasket, mühür), emlakçı (gömlek, anahtarlık).
- **Sokak:** hamal (Eminönü, sırtında küfe/kasa yükü), kurye motorcu (kask, sırt çantası "Doyurgan"), çöpçü/temizlik işçisi (turuncu yelek, süpürge),
  kapıcı (ekmek poşetleriyle), inşaat işçisi (baret), seyyar midyeci (tepsi), kestaneci (mangal arabası), bozacı (gece, "Bozaaa!" sesi),
  turşucu arabası, ayakkabı boyacısı (sandık), balık ekmekçi, sokak müzisyeni (bağlama/keman), ressam (Galata, şövale), rehber + turist grubu (bayraklı rehber).
- **Mahalle:** kedi besleyen teyze (mama poşeti; kedi sürüsü peşinde), köpek gezdiren genç, bebek arabalı anne/baba, yaşlı çift (kol kola),
  tavla oynayan emekliler, balkondan sepet sarkıtan teyze (bakkala), cam silen kadın, halı silkeleyen (balkon), seçim yok — siyaset yok.
- **Genç/şehirli:** beyaz yaka (laptop çantası, kahve bardağı "Kahve Âlemi"), üniversiteli (tote çanta), gamer (kulaklık), scooter'lı genç, bisikletli,
  koşucu (sabah sahil), fotoğrafçı (tripod), influencer (selfie çubuğu — "bir daha çekelim").
- **Çocuk:** önlüklü ilkokul öğrencisi, top oynayan çocuklar (sokak), su satan çocuk (mevcut). Çocuk modelleri yalnız okul/oyun/aile bağlamında.
- **Kamu:** polis (parodi "Emniyet" üniforması, devriye), itfaiyeci, ambulans ekibi, PTT postacısı (sarı-lacivert parodi), belediye otobüs şoförü (mevcut).

## 3. Sokak ve dünya detayı (sistem olarak; her biri bir oturumluk "detay paketi")
- **Kediler** (İstanbul'un simgesi): kedi evleri, mama/su kapları, kaputta uyuyan kedi, kedi besleyen teyze rutini, oyuncu sevebilir (+itibar).
- **Apartman detayı:** zil paneli, apartman kapısı açılır-kapanır, kapıcı ekmek dağıtır, balkonda çamaşır ipi + çamaşır (rüzgârla sallanır),
  saksılar, kombi bacası, klima dış ünitesi damlaması, "Kiralık" kâğıdı camda.
- **Kaldırım:** rögar kapakları, yangın musluğu, posta kutusu, çöp konteyneri (çevresinde poşet + kedi), dubalar, değnekçi (korsan otopark → zabıta işi),
  kaldırıma park edilmiş araçlar, bisiklet park yeri, belediye bankı, su sebili/tarihi çeşme.
- **Zaman ritmi:** 06:00 fırın kuyruğu + servisler; 08:00 okul zili ve trafik; 12:00 öğle arası lokanta kalabalığı; 15:30 okul çıkışı;
  18:00 trafik + ışıklar; 20:00 çay bahçeleri, halı saha; 23:00 bozacı, nöbetçi eczane, kapanan kepenkler; 02:00 ıssız sokak, çöp kamyonu.
- **Haftalık ritim:** Pazartesi pazar yeri (mevcut pazar sistemiyle), Cuma öğlen cami avlusu kalabalığı (nötr, ortam), Cumartesi düğün konvoyları,
  Pazar sabahı kahvaltı salonları ve sahil.
- **Sesler:** simitçi, eskici ("Eskiciii!"), bozacı, hurdacı megafonu, kapı zili, okul zili, martı, vapur düdüğü (mevcut), korna dili.
- **Olaylar (görev değil, açık dünya):** ATM kuyruğunda tartışma, okul çıkışı servis kilidi, eczane önünde gece kuyruk, kayıp kedi ilanı,
  balkondan düşen çamaşır, kaldırıma taşan inşaat, su kesintisi (çeşme kuyruğu), elektrik kesintisinde sokak karanlığı.

## 4. Metro (K7) — kullanıcının referansı (03.12, `art/referans/metro/`)
`giris_vezneciler.jpg` (sokak girişi) gözlemi:
- Giriş Arnavut kaldırımlı yaya sokağında, taş bina cephesinin dibinde. **Cam saçak**: metal çerçeve, 4 yanı cam, hafif eğimli çatı, ~6 m uzun × 3,5 m geniş × 3 m yüksek.
  Ön alında beyaz-lacivert ad tabelası ("VEZNECİLER" — istasyon adı mekân adından).
- Saçağın içinde iki yürüyen merdiven (paslanmaz yan panelli) + aralarında/yanında sabit merdiven; paslanmaz korkuluklar.
- Giriş, kaldırımdan 2 basamakla yükselen granit platform; yan duvarlar açık gri granit, ~1 m yüksek.
- Önde 4-5 m'lik direk üstünde yuvarlak **"M" totemi** (kırmızı M, mavi halka, beyaz zemin).
`bilet_holu_turnike.jpg` (bilet holü) gözlemi:
- Krem/bej büyük seramik duvar karoları, ortada gri yatay şerit; açık gri granit zemin; asma tavan (metal ızgara), iki uzun LED şerit.
- Solda **bilet/kart dolum makinesi** (mavi-yeşil gövde, ekran, para/kart yuvası) + "Turist bilet" bilgi tabelası.
- Ortada 6 paslanmaz **turnike** (üstte kart okuyucu ekranı, yeşil ok ışığı), aralarında cam paneller; geniş engelli kapısı.
- Duvarda **İznik çinisi pano** (lacivert-kırmızı lale/karanfil) — istasyon başına farklı motif; yön tabelaları
  "← Metro / Exit" ve "Beyazıt / Tramvay →" (lacivert zemin, beyaz yazı, piktogramlar).
- Turnikelerin ardında uzun koridor, uzakta yürüyen yolcular.
Uygulama (K7): `world3d/metro_giris3d.gd` (var) bu ölçülere göre saçak + totem; istasyon içi `world3d/metro_ici3d.gd` (yeni): hol (turnike, makine,
çini pano, tabelalar) → yürüyen merdiven → peron (peron kapısı yok, sarı şerit, tren gelişi). Bilet: İstanbulkart parodisi "Şehirkart".

## 5. GÖRSEL İSTE (kullanıcıya; gelince `art/referans/<konu>/`)
Öncelik sırasıyla (her biri 1-2 görsel; tercihen bir dış + bir iç):
1. Metro peronu + tren içi (K7'nin ikinci yarısı).
2. Banka şubesi içi (numaratör, vezneler, bekleme koltukları) + dışı (ATM'li cephe).
3. Devlet ilkokulu: bahçe/giriş + sınıf içi + kantin.
4. Mahalle spor salonu içi (bodrum katta, aynalı duvar).
5. Eczane içi + gece nöbetçi eczane cephesi.
6. Berber içi (bekleniyor, İ4).
7. Muhtarlık odası.
8. Simge yapılar (K2): Sultanahmet, Ayasofya, Süleymaniye, Yeni Cami, Galata Kulesi, Sirkeci Garı — 45° kuşbakışı + sokak seviyesi.
9. İnsan tipleri: tam boy, önden ve yandan, düz arka plan (karakter fabrikası tarifine çevrilir): hamal, kurye, öğretmen, güvenlik görevlisi,
   banka memuru, kedi besleyen teyze, servis hostesi, bozacı.
10. Hamam (v225 kodlandı, görsel gelirse iyileşir): camekân içi (şadırvan, seki) + sıcaklık kubbesi içten (fil gözleri) + peştemalli tellak/müşteri tam boy (karakter fabrikası "peştemal" aksesuarı).

## 6. Çok amaçlı bina ve reklam (kullanıcı 03.12 gece eklemesi; ayrıntı YAPILACAKLAR "D-KAT", "D-REKLAM")
- Gerçek İstanbul'da bir bina = birden çok işlev: zemin dükkân/banka, üst katlar klinik, avukat, dershane, ofis, en üstte konut. Kat panosu girişte, her pencerede farklı perde/film/ışık; dikey kat tabelaları ("Dr. Ayşe Yılmaz Diş Kliniği — 2. Kat").
- Zabıta bakışı: ruhsatsız tabela, kaldırıma taşan esnaf, kat panosu eksikliği, apartman girişine yığılmış koli.
- Reklam dili: parodi markalar, megalight panolar (gece arkadan ışıklı), kavşak LED ekranı, durak camı, kalkan duvarı boyalı reklam; kaçak afiş zabıta işi.
- Tutarlılık ilkesi: kapı yola bakar, tabela cepheye oturur, pano görüş üçgenini ve yaya geçidini kapatmaz; yeni her ekleme denetçilerle (harita_denetim, carpisma_denetim) doğrulanır.

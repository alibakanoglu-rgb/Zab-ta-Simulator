# Gerçek ölçekli İstanbul — QA raporu (v441)

Kaynak: Overture Maps Foundation — OpenStreetMap verisinin dağıtımı, sürüm 2026-11-18.0, indirme 2026-12-13. Lisans: OpenStreetMap ODbL 1.0 (© OpenStreetMap katkıcıları).
Projeksiyon: `+proj=tmerc +lat_0=41.03 +lon_0=29.015 +k=1 +x_0=0 +y_0=0 +ellps=WGS84 +units=m +no_defs`, 1 karo = 6 m, harita 2885 × 3101 karo (17.3 × 18.6 km).

## Projeksiyon ölçümü (kabul 2)

En kötü ileri-geri hata 1.1e-09 m; jeodezik mesafeye göre en kötü oran hatası 3.08e-07.

| Çift | Gerçek (m) | Oyun (m) |
|---|---|---|
| Galata Kulesi – Kız Kulesi | 2568.02 | 2568.02 |
| Bâb-ı Hümâyûn – Arz Odası | 529.32 | 529.32 |
| Alman Çeşmesi – Örme Dikilitaş | 254.74 | 254.74 |
| Kapsam KB köşesi – Kapsam GD köşesi | 25428.08 | 25428.09 |

## İlçeler ve katmanlar

| İlçe | OSM | km² | bina karo | yol karo | park/bahçe | kat gerçek | kat türetilmiş | katsız | OSM dışı (ML) bina |
|---|---|---|---|---|---|---|---|---|---|
| Fatih | r1766104@40 | 16.3 | 137137 | 186474 | 114611 | %1.7 | %0.1 | %98.2 | %2.8 |
| Üsküdar | r1276889@95 | 35.44 | 220498 | 371234 | 382162 | %4.3 | %0.2 | %95.5 | %23.9 |
| Şişli | r1765896@46 | 10.7 | 75923 | 131824 | 85904 | %14.7 | %0.5 | %84.8 | %16.3 |
| Beşiktaş | r1765893@44 | 18.12 | 92138 | 196616 | 209045 | %4.1 | %0.0 | %95.9 | %27.3 |
| Beyoğlu | r1765892@33 | 8.96 | 68375 | 114831 | 60850 | %3.8 | %0.5 | %95.7 | %10.3 |
| Kadıköy | r1276548@78 | 25.19 | 169682 | 261698 | 252433 | %26.7 | %0.4 | %72.9 | %6.3 |

Eksik OSM verisi: binaların çoğunda kat (building:levels) yok; 3D bu binalarda semt kuralıyla kat seçer (türetilmiş). Kaldırım genişliği OSM'de yok, yol sınıfından türetildi. Boş kalan kara karoları prosedürel bina olmadı: yola bitişikse yaya alanı, değilse bahçe (türetilmiş).

## Kapalıçarşı (kabul 4)

Tek kaynak poligon: OSM w303807317@47, 39991 m², 1133 karo. 3D kubbe alanı, apartman bastırma ve rezerv bu poligondan okunur (kapalicarsi.json). İçteki 66 kapalı OSM sokağı yürünür kaldı (810 yürünür karo); poligon içinde çarşı dokusu dışında bina (apartman) karosu: 0.

## Koruma (kabul 3)

Bina ile çakışan karo: su 0, yol 0, ray 0, ulaşım tamponu 0. Prosedürel bina karosu 0. Park içindeki gerçek OSM binası 15145 karo (izin verildi, raporlandı).
Ulaşım tamponları (m): otobüs durağı 4, peron 3, otobüs terminali 8, iskele binası 15, tren garı 12, metro istasyonu 10, metro/tramvay yüzey girişi 5 (186 giriş + terminal, Ali'nin OSM ana API çekiminden).

## Mekânlar (kabul 6)

Toplam 569 (eski 569, düşen yok). Konum: gerçek 57, elle 35, türetilmiş 477. Kontrol noktaları taşınmadı; gerçek konumlu hiçbir mekân 60 m'den fazla oynamadı.

OSM'de karşılığı bulunmayan kampüs: Çapa Tıp Fakültesi, Haseki Hastanesi, Kadıköy Şifa Hastanesi (kurgusal), Aksaray İlkokulu (kurgusal), Beşiktaş Ortaokulu (kurgusal). İskele: Yemiş İskelesi (bugün OSM'de yok).

## Ali'nin OSM referansıyla çapraz kontrol

| Simge | OSM | Durum | Sınıra (m) |
|---|---|---|---|
| Kapalıçarşı | way/303807317 | uyumlu | 0.0 |
| Ayasofya | way/109862851 | uyumlu | 0.0 |
| Topkapı Sarayı | way/335415778 | uyumlu | 0.0 |
| Sultanahmet Camii | relation/18055570 | uyumlu | 0.0 |
| Süleymaniye Camii | relation/1564032 | uyumlu | 0.0 |
| Yeni Camii | relation/7574356 | uyumlu | 0.0 |
| Galata Kulesi | way/23236783 | uyumlu | 0.0 |
| Dolmabahçe Sarayı | way/24826707 | uyumlu | 0.0 |
| Kız Kulesi | relation/4429796 | uyumlu | 0.0 |
| Mısır Çarşısı | way/24234971 | uyumlu | 0.0 |
| Taksim Meydanı / Gezi Parkı | relation/4473230 | uyumlu | 0.0 |
| Haydarpaşa Garı | way/473151877 | oyunda mekânı yok |  |
| Beylerbeyi Sarayı | way/61736367 | oyunda mekânı yok |  |
| Çırağan Sarayı | way/498861861 | oyunda mekânı yok |  |
| Rumeli Hisarı | relation/7318154 | oyunda mekânı yok |  |

## Hatlar

Toplam 196; eksik: dis1, dis2, dis3, dis4 (şehir dışı bağlantılar kapsam dışında).

## Atlanan OSM nesneleri

- M2 Seyrantepe - Çırçır Metro Hattı (w951483328@8): ray: yapım aşamasında/proje (Overture class unknown)
- M2 Seyrantepe - Çırçır Metro Hattı (w951483327@6): ray: yapım aşamasında/proje (Overture class unknown)
- T (w1346070763@1): ray: yapım aşamasında/proje (Overture class unknown)
- - (w1124082312@4): ray: yapım aşamasında/proje (Overture class unknown)
- M13 Yenidoğan - Söğütlüçeşme Metro Hattı (w809589799@32): ray: yapım aşamasında/proje (Overture class unknown)
- İstanbul Kuzey Demiryolu Geçişi (INRAIL) (w1289167656@5): ray: yapım aşamasında/proje (Overture class unknown)
- T (w1346058130@1): ray: yapım aşamasında/proje (Overture class unknown)
- T (w1346058136@1): ray: yapım aşamasında/proje (Overture class unknown)
- M14 - Altunizade - Ümraniye Spor Köyü Metro Hattı (w1382591181@4): ray: yapım aşamasında/proje (Overture class unknown)
- Haydarpaşa Tren Feribotu Yolu (w1218841090@17): ray: yapım aşamasında/proje (Overture class unknown)
- M20 TÜYAP-İncirli Metro Hattı (w1276782985@1): ray: yapım aşamasında/proje (Overture class unknown)
- - (w958808442@2): ray: yapım aşamasında/proje (Overture class unknown)
- T (w1346070767@1): ray: yapım aşamasında/proje (Overture class unknown)
- F Yıldız - Ortaköy Füniküler Hattı (w1217317875@1): ray: yapım aşamasında/proje (Overture class unknown)
- Hayrdarpaşa Garı Manevra Hattı (w1218377361@16): ray: yapım aşamasında/proje (Overture class unknown)
- - (w1548980503@4): ray: yapım aşamasında/proje (Overture class unknown)
- M2 İncirli-Yenikapı Uzatması (w1276782984@2): ray: yapım aşamasında/proje (Overture class unknown)
- - (w968845397@5): ray: yapım aşamasında/proje (Overture class unknown)
- - (w969298761@4): ray: yapım aşamasında/proje (Overture class unknown)
- M34 (w1482298940@1): ray: yapım aşamasında/proje (Overture class unknown)
- M34 (w1482298938@1): ray: yapım aşamasında/proje (Overture class unknown)
- - (w1218377349@4): ray: yapım aşamasında/proje (Overture class unknown)
- İstanbul-Ankara Demiryolu (w1278781277@12): ray: yapım aşamasında/proje (Overture class unknown)
- T7 Eminönü - Bayrampaşa Tramvay Hattı (w1558381397@1): ray: yapım aşamasında/proje (Overture class unknown)
- M Vezneciler - Fenertepe Metro Hattı (w1319880885@1): ray: yapım aşamasında/proje (Overture class unknown)
- M İncirli - Söğütlüçeşme Metro Hattı (r18946818@3): ray: yapım aşamasında/proje (Overture class unknown)
- M34 (w1482298937@1): ray: yapım aşamasında/proje (Overture class unknown)
- - (w1218377340@4): ray: yapım aşamasında/proje (Overture class unknown)
- M14 - Altunizade - Ümraniye Spor Köyü Metro Hattı (w1312208486@4): ray: yapım aşamasında/proje (Overture class unknown)
- T (w1346070765@1): ray: yapım aşamasında/proje (Overture class unknown)
- - (w830322310@6): ray: yapım aşamasında/proje (Overture class unknown)
- İstanbul-Ankara demiryolu (w43942872@27): ray: yapım aşamasında/proje (Overture class unknown)
- - (w969298763@5): ray: yapım aşamasında/proje (Overture class unknown)
- - (w830322311@6): ray: yapım aşamasında/proje (Overture class unknown)
- T7 Eminönü - Bayrampaşa Tramvay Hattı (w1558381398@1): ray: yapım aşamasında/proje (Overture class unknown)
- M İTÜ - Kağıthane Metro Hattı (w1217274774@3): ray: yapım aşamasında/proje (Overture class unknown)
- M7 Mahmutbey - Kabataş Metro Hattı (w864151255@13): ray: yapım aşamasında/proje (Overture class unknown)
- M34 (w1482298942@1): ray: yapım aşamasında/proje (Overture class unknown)
- M2 Seyrantepe - Çırçır Metro Hattı (w951483323@7): ray: yapım aşamasında/proje (Overture class unknown)
- - (w1314732600@7): ray: yapım aşamasında/proje (Overture class unknown)

## Harita denetimi

```
== İstanbul (gerçek ölçek) (2885x3101 karo, 569 mekân)
  bilgi: bina karosu 1391633, tek karo kalınlıkta %11.8, kapalı avlu/bahçe karosu 44486
  [uyarı] U2 bina kırıntısı (1-2 karo): 1
      17501 parça
  [uyarı] U3 erişilemez bina adası: 1
      75 ada
  [uyarı] U6 suda simge yapı (adacık modeli kendi çizer, tekneyle): 1
      #353 Kız Kulesi (1280,1684)
  istanbul_gercek: hata 0, uyarı 3
toplam hata 0, uyarı 3
```

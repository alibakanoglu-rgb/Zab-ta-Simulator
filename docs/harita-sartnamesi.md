# Gerçek ölçekli İstanbul haritası: şartname (Ali, 13.12.2026)

Bu belge kullanıcının kesin kuralıdır. Harita işi bitene kadar oynanış ve görev akışı ikinci planda; tek öncelik şehrin fiziksel iskeleti.
Üretici: `tools/istanbul_gercek.py` → `data/istanbul_gercek/`. Veri: OSM yolları (`art/referans/osm/yollar.json.gz`) + Overture (OSM türevi) kıyı/yeşil/ray (`tools/overture_cek.py`).

## 1. Fiziksel iskelet ve ölçek
- Beyoğlu, Beşiktaş, Üsküdar, Kadıköy kıyıları Tarihi Yarımada gibi gerçek OSM verisiyle birebir ölçekli (1 karo = 6 m).
- Ana arter, ara sokak, yaya yolu ve kaldırım gerçek genişlik ve güzergâhta. Hiçbir bina/nesne yol veya kaldırım sınırını ihlal etmez.
- Park, meydan ve kamusal boşluklar prosedürel bina üretiminden kesin hariç.

## 2. Ulaşım ağları (kritik)
- Metro istasyonları, metrobüs, otobüs terminal/durakları, iskeleler plana dahil (özellikle Kadıköy: rıhtım otobüs peronları, M4 girişleri, vapur iskeleleri).
- Durak, peron ve istasyon girişlerinin dibinde bina doğmaz; çevrelerinde yaya sirkülasyon alanı, meydan ve durak cebi kalır.
- Modeli/içi olmayan ulaşım yapılarının gerçek taban alanı boş ve korumalı olarak rezerve edilir.

## 3. Landmarklar
- Kapalıçarşı: kubbe/örtü altındaki tüm prosedürel apartman ve apartman altı dükkânlar silinir; landmark sınırı tüm kubbe altını kapsar ve gerçek ölçeğe oranlanır.
- Ayasofya, Topkapı, Galata Kulesi, Dolmabahçe, Kız Kulesi vb.: yapı + avlu + bağlantı yolları + kaldırım + boş meydan tek bir kampüs/parsel olarak hesaplanır.
- İçi henüz yapılmayan büyük yapıların (çarşılar, istasyonlar, kamu binaları) parselleri şimdiden ayrılıp kilitlenir; sonraki sürümlerde bina yıkmadan doldurulur.

## 4. Katman sırası (üstteki alttakinin alanına bina doğmasını engeller)
1. Kıyı şeridi ve deniz/su sınırları
2. Ana yollar, sokaklar, raylı sistem hatları ve kaldırımlar
3. Meydanlar, yeşil alanlar, boş kamusal alanlar
4. Ulaşım merkezleri (metro girişleri, otobüs terminalleri, durak cepleri, iskeleler)
5. Landmarklar ve özel parseller (Kapalıçarşı vb.)
6. Standart prosedürel binalar (yalnız 1-5'ten geriye kalan imar parsellerinde)

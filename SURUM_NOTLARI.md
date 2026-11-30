# Sürüm Notları

En yeni sürüm en üstte. "test bekliyor" = kullanıcı henüz Godot'ta denemedi.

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

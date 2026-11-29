# Zabıta Simülatörü 3D: prototip v1 (Godot 4.7)

2D sürümden ayrı bir proje. Hikâye, görevler, telefon, ekonomi, mekânlar 2D sürümle aynı; görüntü 3D.

## Kurulum
1. Zip'i YENİ bir klasöre ayıkla (ör. Masaüstü\zabita-3d). İçinde art, data, sfx, systems, ui, world, world3d klasörleri olmalı.
2. Godot → Import → bu klasördeki project.godot → Import & Edit.
3. İçe aktarma bitince F5.

## Kontroller
| Tuş | İş |
|---|---|
| Fare | kamerayı döndür |
| WASD | yürü (kameraya göre) |
| Shift | koş |
| E / Q | etkileşim, topla / sözlü uyarı |
| F | zabıta aracı (amirlik önünde) / scooter |
| P / M | telefon / harita |
| Esc | duraklat (fare serbest kalır) |
| F8-F12 | test kısayolları |

## Nasıl çalışıyor
- Şehir `data/<bölge>/tiles.png` karo haritasından otomatik üretilir (1 karo = 6 m): bina yükseklikleri semte göre, gece pencereler yanar, kaldırımlar, köprü korkulukları, parklarda ağaçlar.
- Oyuncunun çevresindeki ~480 m parça parça yüklenir; uzak parçalar silinir.
- Yeşil/sarı dev ışın: görev hedefi. Turuncu ışın: telsiz ihbarı.

## Hata olursa
Godot'un altındaki Debugger / Output panelindeki kırmızı satırın ekran görüntüsünü gönder.

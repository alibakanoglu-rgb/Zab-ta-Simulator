# Araçlar (Python 3 + numpy, scipy, Pillow)

Proje kökünden çalıştır: `python tools/<betik>.py`

| Betik | İşi |
|---|---|
| `tilegen.py` | `tools/kaynak/land.png` + `data/venues.json` + `data/routes.json` + `tools/zones.json` → `data/tiles.png` (karo haritası) ve `data/mapview.png` (minimap/harita) |
| `sprites.py`, `items.py` | `art/` içindeki piksel art'ı üretir |
| `validate.py data` | JSON çapraz kontrol: görev/olay/mesaj/durak kimlikleri |
| `gdlint.py` | GDScript için basit statik kontrol (girinti, parantez, `:=` tuzağı, `Game.` üyeleri) |
| `shader_preview.py X Y G Y PPT cikti.png` | `world/city.gdshader`'ın Python kopyası; Godot açmadan bölge önizlemesi |

`zones.json`: semt dikdörtgenleri (harita pikseli). Semt dokusunu değiştirmek için `tilegen.py` içindeki `STY` (açı, blok boyu, eğrilik).
Gerçek sokak verisi (OpenStreetMap) gelince `tilegen.py` sokak ızgarası yerine OSM yollarını rasterleştirecek.

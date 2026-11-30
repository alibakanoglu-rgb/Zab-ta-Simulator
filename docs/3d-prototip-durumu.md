# 3D Prototip Mimarisi (Godot 4.7.2)

- Oyun mantığı 2D piksel koordinatında (`main.gd`, `world/*`), 8 px = 1 m. 3D katman (`world3d/world3d.gd`) bu durumu okuyup çizer.
- Şehir: `world3d/city3d.gd` (`data/<bölge>/tiles.png`'den 16 karoluk parçalar; R=karo türü 0 su,1 sokak,2 meydan,3 bina,4 park,5 yol,6 ray,7 köprü,8 rıhtım,9 kilitli,10 stant,11 simge,12 saha,13 kum; G=varyant; B=semt stili 0-5) — semt cephe paletleri, Fatih beşik çatıları, kaldırım, sokak lambaları, yol şeritleri, zebra, ağaç, bank. `city.gdshader`: pencere (COLOR.a<0.75 duvar), dükkân vitrini/tente, korniş, gece ışıkları, lamba (a≈0.9).
- Simge yapılar: `world3d/landmarks.gd` (mekân adına göre cami/minare, Galata Kulesi, saray, gar, kale, yel değirmeni, Saat Kulesi, Hadrian Kapısı).
- Yayalar: `people_mesh.gd` + `people.gdshader` — tek MultiMesh; köşe rengi COLOR.r = malzeme, COLOR.g = sallanan uzuv; INSTANCE_CUSTOM = (gömlek, pantolon, ten/saç, yürüme fazı). Mantık: `world/npc_layer.gd` (`find_near` durdurmaz, `nearest` durdurur).
- Araçlar: `vehicle_mesh.gd` + `vehicle.gdshader` — köşe alfa 0 gövde rengi (INSTANCE_CUSTOM), 0.5 sabit, 1 parlayan. Türler: car, classic, taxi, dolmus, bus, tram, nostalji, vapur; oyuncu aracı = pickup. Trafik mantığı: `world/vehicles.gd` (yol üzerinde s parametresi, öndekini takip).
- Sokak hayatı: `world/street_life.gd` (mantık, `ENABLED`) + `world3d/street_life3d.gd` (iki MultiMesh: ayakta/oturan + eşya kutuları).
- Trafik ışıkları: `world/traffic_lights.gd` (hat kesişimlerinden kavşak, global 20 sn saat, `must_stop`) + `world3d/traffic_lights3d.gd` (direkler).
- Yaya geçitleri: `world/crosswalks.gd` (hat boyunca + kavşak yanı geçitler, geçen yayalar `ped["cross"]`, `must_yield`) + `world3d/crosswalks3d.gd`.
- Yaya tipleri: `world3d/people_types.gd` (row → 9 mesh varyantı, aksesuar malzeme kodları 0.6-0.9), `world3d.gd` tip başına MultiMesh + `_ped_slot`.
- Ayarlar: `ui/settings.gd` (ConfigFile `user://ayarlar.cfg`; `title_screen` duraklatmada `key()`/`text()` çağırır).
- İşgal eşyaları: `props_mesh.gd` (sandalye, masa, tezgâh, kasa, tabela) — `world/patrol.gd`.
- Oyuncu: `art/models/zabita.glb` (Hunyuan3D). `body_walk.gdshader` iskeletsiz yürüme; model uzayı yukarı -Z (boy 1.15), ön +Y; ölçek 1.8/1.15, Y'de 180°.
- UI: `ui/style.gd` (Inter font, renkler, kart kutusu), `hud.gd`, `notify.gd` (bildirim kartları, metin önekine göre tür), `phone.gd`, `dialogue_box.gd`, `menu_panel.gd`, `pazar_panel.gd`, `stall_game.gd`, `minimap.gd` (kamerayla döner), `title_screen.gd`.
- Veri: `data/*.json` (mekânlar, telefon, mağaza, görevler, replikler, devriye), bölgeler `data/regions.json` (İstanbul, Bodrum, Antalya, Adana).
- Autoload: `Game` (`systems/game_state.gd`), `Sfx`.

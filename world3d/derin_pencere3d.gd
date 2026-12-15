extends RefCounted
# v480 Derin pencereler (city.gdshader derin_cam): pencere camı artık düz mavi boya değil.
#  - Girinti: görüş açısına göre yan pervaz, lento altı ve denizlik görünür (kabartma açıkken ışığa göre gölgelenir).
#  - Camın ardında oda (iç mekân haritalama): arka duvar, yan duvar, tavan, parke/karo; kanepe, tablo, gardırop;
#    tül, yan perde ya da yarı inik stor. Gündüz içerisi karanlık görünür, gece yanan odanın yüzeyleri farklı parlar.
#  - Doğrama (beyaz PVC, ahşap, antrasit) ve gökyüzünü yansıtan cam (Ultra'da karşı cepheyi de yansıtır, SSR).
#  - Binaya göre pencere aralığı (1,5 / 2 / 3 m) ve cephe tonu (krem, aşı boyası, gri, toz pembe...) değişir;
#    buildings3d.build_tile köşelere bina tohumunu UV olarak yazar.
# Kapatma: ENABLED = false → v479 düz pencereleri (shader'daki derin_pencere = 0).

const ENABLED: bool = true


static func apply(mat: ShaderMaterial) -> void:
	if mat != null:
		mat.set_shader_parameter("derin_pencere", 1.0 if ENABLED else 0.0)

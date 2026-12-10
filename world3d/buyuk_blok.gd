extends RefCounted
# v371 L2: Koca bina bloklarının içi açılır. Yarımadada Kapalıçarşı–Mahmutpaşa–Beyazıt arası tek parça bina bloğu
# sokaktan 13 karo (78 m) içeri dolu kutuydu; çevresindeki birkaç blok da 4-5 karo. tools/blok_ac.py bu blokların
# içinde her 6 karoda (36 m) bir ara sokak (çarşı/han pasajı, dış sokağa bağlı, yürünebilir) ve ara sokakların
# çevirdiği hücrelerin ortasında 12 × 12 m han avlusu çıkarır → data/<bölge>/blok_ac.json.
# Bölge yüklenirken (game_state.load_region) bu karolar Game.land üstünde sokak/meydan yapılır; 3D binalar
# (buildings3d) yeni sokağa ve avluya cephe, kapı, pencere verir. En derin bina artık 4 karo (24 m).
# KAPATMA: ENABLED = false → bloklar eskisi gibi dolu.

const ENABLED: bool = true


static func apply(land: Image, path: String) -> void:
	if not ENABLED or land == null or land.is_empty() or land.is_compressed() or not FileAccess.file_exists(path):
		return
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if not (data is Dictionary):
		return
	var dd: Dictionary = data
	for pair in [["sokak", 1], ["avlu", 2]]:
		var ps: Array = dd.get(String(pair[0]), [])
		var tv: int = int(pair[1])
		for q0 in ps:
			var q: Array = q0
			var x: int = int(q[0])
			var y: int = int(q[1])
			if x < 0 or y < 0 or x >= land.get_width() or y >= land.get_height():
				continue
			var c: Color = land.get_pixel(x, y)
			if c.r8 == 3:
				c.r8 = tv
				land.set_pixel(x, y, c)

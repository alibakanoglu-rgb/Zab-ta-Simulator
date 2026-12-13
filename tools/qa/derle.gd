extends Node
# Derleme denetimi (v447): bütün .gd dosyalarını autoload açıkken yükler. Kullanım: godot --headless --debug --path . res://tools/qa/derle.tscn
func _ready() -> void:
	var n: int = 0
	var bad: int = 0
	var st: Array = ["res://"]
	while not st.is_empty():
		var d: String = st.pop_back()
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				n += 1
				var s = load(d.path_join(f))
				if s == null:
					bad += 1
					print("DERLEME HATASI ", d.path_join(f))
		for sd in DirAccess.get_directories_at(d):
			if not sd.begins_with("."):
				st.append(d.path_join(sd))
	print("DERLEME toplam ", n, " hata ", bad)
	get_tree().quit()

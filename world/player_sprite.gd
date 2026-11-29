extends Node2D
# Oyuncu görseli: 3 kare x 4 yön sprite sayfası (aşağı, sol, sağ, yukarı).
# Hareket varken kareler arasında döner, durunca ayakta kalır.

const FRAME_TIME := 0.14
var sprite := Sprite2D.new()
var walk_tex: Texture2D = preload("res://art/zabita.png")
var scooter_tex: Texture2D = preload("res://art/zabita_scooter.png")
var _t := 0.0
var _frame := 0
var _row := 0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.texture = walk_tex
	sprite.hframes = 3
	sprite.vframes = 4
	sprite.scale = Vector2(1.5, 1.5)   # 36 px: 48 px karoda kaldırıma sığar
	add_child(sprite)


func set_scooter(on: bool) -> void:
	sprite.texture = scooter_tex if on else walk_tex


# Bölüm kahramanı değişince sprite sayfasını değiştir (art/<ad>.png ve art/<ad>_scooter.png).
func set_character(sheet: String) -> void:
	var w = "res://art/%s.png" % sheet
	var sc = "res://art/%s_scooter.png" % sheet
	if ResourceLoader.exists(w):
		walk_tex = load(w)
	if ResourceLoader.exists(sc):
		scooter_tex = load(sc)
	sprite.texture = walk_tex


func animate(dir: Vector2, delta: float) -> void:
	if dir == Vector2.ZERO:
		_frame = 0
	else:
		if absf(dir.x) > absf(dir.y):
			_row = 1 if dir.x < 0.0 else 2
		else:
			_row = 3 if dir.y < 0.0 else 0
		_t += delta
		if _t >= FRAME_TIME:
			_t = 0.0
			_frame = 1 + (_frame % 2)   # 1 ve 2 arasında gidip gel
	sprite.frame = _row * 3 + _frame

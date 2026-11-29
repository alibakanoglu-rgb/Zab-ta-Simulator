extends Node2D
# Hava durumu: bazı günler yağmurlu. Yağmur kamerayı takip eden parçacıklarla çizilir.
# Yağmurlu günde yaya azalır, devriye nesneleri daha az geri gelir (esnaf da ıslanmak istemez).

var raining := false
var drops: Array = []
var _rng := RandomNumberGenerator.new()
var cam: Camera2D


func _ready() -> void:
	z_index = 50
	Game.day_started.connect(_roll)
	_roll(Game.day)


func _roll(d: int) -> void:
	_rng.seed = 900 + d
	raining = _rng.randf() < 0.3
	drops.clear()
	if raining:
		for i in 260:
			drops.append(Vector2(_rng.randf_range(-900, 900), _rng.randf_range(-600, 600)))
		Game.toast.emit("Bugün yağmurlu. Esnaf tezgâhı naylonla örttü, sen de şemsiyeyi unuttun.")


func _process(delta: float) -> void:
	if not raining or Game.paused:
		return
	for i in drops.size():
		var d: Vector2 = drops[i] + Vector2(-120, 900) * delta
		if d.y > 600:
			d = Vector2(_rng.randf_range(-900, 900), -600)
		drops[i] = d
	queue_redraw()


func _draw() -> void:
	if not raining or cam == null:
		return
	var c = cam.get_screen_center_position()
	for d in drops:
		var p: Vector2 = c + d
		draw_line(p, p + Vector2(-4, 18), Color(0.7, 0.8, 1.0, 0.45), 1.5)

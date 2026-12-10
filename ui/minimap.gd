extends Control
# Sol alt köşe minimap (GTA tarzı): kameranın baktığı yön hep yukarıda, harita kamerayla döner.
# Görev hedefi (sarı) ve telsiz ihbarı (turuncu) ekran dışındaysa kenara sabitlenir; "K" kuzeyi gösterir.
const S = preload("res://ui/style.gd")

const SIZE := Vector2(300, 200)
const SPAN := 40.0               # görünen alan genişliği (karo)
var tex: Texture2D
var player_pos := Vector2.ZERO
var target = null                # Vector2 ya da null
var ihbar = null                 # telsiz ihbarı konumu (turuncu)
var heading := Vector2.UP
var cam_fwd := Vector2.UP        # kamera ileri yönü (dünya pikseli)
var route = null                 # ui/route_line.gd (hedefe yürüme yolu)
var arac = null                  # v391: park hâlindeki zabıta aracı (beyaz-mavi kare; ekran dışındaysa kenarda)
var karakter = null              # v367: hayalet modunda karakterin yeri (mavi nokta; harita kamerayı izler)


func _ready() -> void:
	reload()
	route = preload("res://ui/route_line.gd").new()
	add_child(route)
	clip_contents = true


func reload() -> void:
	tex = load(Game.rpath("mapview.png"))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_d: float) -> void:
	if route != null:
		route.update_route(player_pos, target, _d)
	var vp: Vector2 = get_viewport_rect().size
	position = Vector2(20, vp.y - SIZE.y - 20)
	size = SIZE
	queue_redraw()


# Dünya konumu → minimap pikseli (döndürülmüş).
func _to_map(w: Vector2, c: Vector2, k: float, rot: float) -> Vector2:
	return SIZE / 2.0 + ((w / Game.WORLD_SCALE - c) * k).rotated(rot)


func _draw() -> void:
	var c: Vector2 = player_pos / Game.WORLD_SCALE          # karo cinsinden
	var k: float = SIZE.x / SPAN                            # minimap pikseli / karo
	var rot: float = -(cam_fwd.angle() + PI / 2.0)          # kamera ileri → ekranda yukarı
	var tk: float = tex.get_width() / Game.map_size.x       # önizleme pikseli / karo
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(0.05, 0.07, 0.09, 0.92))
	var big: float = SPAN * 1.3                             # döndürünce köşeler boş kalmasın
	draw_set_transform(SIZE / 2.0, rot)
	var src: Rect2 = Rect2((c - Vector2(big, big) / 2.0) * tk, Vector2(big, big) * tk)
	draw_texture_rect_region(tex, Rect2(-Vector2(big, big) * k / 2.0, Vector2(big, big) * k), src, Color(1, 1, 1, 0.92))
	draw_set_transform(Vector2.ZERO, 0.0)
	var inner: Rect2 = Rect2(Vector2(10, 10), SIZE - Vector2(20, 20))
	if route != null and target != null and route.points.size() > 1:
		var pts: PackedVector2Array = PackedVector2Array()
		var src_pts: PackedVector2Array = route.points
		for i in src_pts.size():
			pts.append(_to_map(src_pts[i], c, k, rot))
		draw_polyline(pts, Color(0, 0, 0, 0.6), 6.0, true)
		draw_polyline(pts, S.ACCENT, 3.5, true)
	if target != null:
		var tp: Vector2 = _to_map(target, c, k, rot)
		var inside: bool = inner.has_point(tp)
		tp = tp.clamp(inner.position, inner.end)
		draw_circle(tp, 9.0 if inside else 7.0, Color.BLACK)
		draw_circle(tp, 7.0 if inside else 5.0, S.ACCENT)
	if ihbar != null:
		var ip: Vector2 = _to_map(ihbar, c, k, rot).clamp(inner.position, inner.end)
		draw_circle(ip, 8.0, Color.BLACK)
		draw_circle(ip, 6.0, Color("f0813a"))
	if arac != null:
		var ap: Vector2 = _to_map(arac, c, k, rot).clamp(inner.position, inner.end)
		draw_rect(Rect2(ap - Vector2(8, 8), Vector2(16, 16)), Color.BLACK)
		draw_rect(Rect2(ap - Vector2(6, 6), Vector2(12, 12)), Color(0.92, 0.95, 1.0))
		draw_rect(Rect2(ap - Vector2(6, 1.5), Vector2(12, 3)), Color(0.15, 0.4, 0.95))
	# kuzey işareti
	var npos: Vector2 = (SIZE / 2.0 + Vector2(0, -1).rotated(rot) * 200.0).clamp(Vector2(12, 14), SIZE - Vector2(12, 8))
	draw_circle(npos, 10.0, Color(0, 0, 0, 0.75))
	draw_string(S.font("Bold"), npos + Vector2(-5, 5), "K", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	# v367: hayalet modunda karakter ayrı (mavi nokta, ekran dışındaysa kenara sabitlenir)
	if karakter != null:
		var kp: Vector2 = _to_map(karakter, c, k, rot).clamp(inner.position, inner.end)
		draw_circle(kp, 7.0, Color.BLACK)
		draw_circle(kp, 5.0, Color(0.35, 0.75, 1.0))
	# oyuncu oku
	var mid: Vector2 = SIZE / 2.0
	var h: Vector2 = (heading.normalized() if heading != Vector2.ZERO else Vector2.UP).rotated(rot)
	var side: Vector2 = Vector2(-h.y, h.x)
	var arrow: PackedVector2Array = PackedVector2Array([mid + h * 11, mid - h * 7 + side * 8, mid - h * 3, mid - h * 7 - side * 8])
	draw_colored_polygon(arrow, Color.WHITE)
	draw_polyline(arrow + PackedVector2Array([arrow[0]]), Color(0, 0, 0, 0.8), 1.5)
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(1, 1, 1, 0.35), false, 2.0)

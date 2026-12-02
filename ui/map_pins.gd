extends Control
# GTA tarzı tam harita katmanı: hatlar + mekân işaretleri + görev hedefi + oyuncu.
const Cats = preload("res://cats.gd")
var venues: Array = []
var routes: Array = []
var level := 2
var player_pct := Vector2.ZERO
var target = null       # dünya koordinatı (Vector2) ya da null
var map_rect := Rect2()
const SCOOTER_PINS: bool = true   # v111 Ö1b: çevredeki kiralık scooter'lar + "senin" scooter'ın (false: çizilmez)
const SC_COLS: Array = [Color(0.15, 0.68, 0.38), Color(0.96, 0.5, 0.1)]
const PAZAR_ITIBAR: bool = true   # v137 F3d: pazar pininin çevresinde itibar halkası + "güler yüzlü/temkinli/düşmanca" (false: eskisi gibi)
var scooters: Array = []          # main doldurur (world/scooter_agi.gd parked)
# v120 Ö6 katmanlar (ui/harita_modu.gd yazar; kapalıyken hepsi açık kalır)
var show_venues: bool = true
var show_transit: bool = true
var show_roads: bool = true
var show_task: bool = true


func _to_screen_px(p: Vector2) -> Vector2:
	# harita pikseli (1408x768) -> ekran
	return map_rect.position + p / Game.map_size * map_rect.size


# v137 F3d: pazar (c == "market") itibarı → "iyi" / "orta" / "kotu" (pazar_tepki3d.ton ile aynı eşikler); pazar değilse "".
static func _pazar_ton(v: Dictionary) -> String:
	if String(v.get("c", "")) != "market":
		return ""
	var d = Game.flags.get("pazar_itibar", {})
	var it: int = 0
	if d is Dictionary:
		it = int((d as Dictionary).get(str(int(v.get("id", 0))), 0))
	if it >= 3:
		return "iyi"
	if it <= -3:
		return "kotu"
	return "orta"


static func _ton_renk(t: String) -> Color:
	match t:
		"iyi":
			return Color(0.2, 0.8, 0.35)
		"kotu":
			return Color(0.9, 0.18, 0.15)
	return Color(0.6, 0.6, 0.62)


func _draw() -> void:
	var font = ThemeDB.fallback_font
	for r in routes:
		var rk: String = String(r["k"])
		if (rk == "yol" or rk == "kopru") and not show_roads:
			continue
		if (rk == "ray" or rk == "vapur" or rk == "metrobus" or rk == "dis") and not show_transit:
			continue
		var pts = PackedVector2Array()
		for q in r["pts"]:
			pts.append(_to_screen_px(Vector2(float(q[0]), float(q[1]))))
		if pts.size() >= 2:
			var col = Color(String(r["c"]))
			col.a = 0.75
			draw_polyline(pts, col, maxf(2.0, float(r["w"]) * 0.6), true)
	for v in venues:
		var tier = int(v["t"])
		if tier > level or not show_venues:
			continue
		var p = map_rect.position + Vector2(float(v["x"]) / 100.0 * map_rect.size.x, float(v["y"]) / 100.0 * map_rect.size.y)
		var rad = 9.0 if tier == 1 else (6.0 if tier == 2 else 4.0)
		var pz_ton: String = _pazar_ton(v) if PAZAR_ITIBAR else ""
		if pz_ton != "":
			draw_circle(p, rad + 5.5, Color(0, 0, 0, 0.7))
			draw_circle(p, rad + 4.0, _ton_renk(pz_ton))
		draw_circle(p, rad + 2.0, Color.WHITE)
		draw_circle(p, rad, Cats.color_of(String(v["c"])))
		if tier == 1:
			draw_string(font, p + Vector2(rad + 5.0, 5.0), String(v["n"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
		if pz_ton != "" and pz_ton != "orta":
			var ys: String = "Pazar: " + ("güler yüzlü" if pz_ton == "iyi" else "düşmanca")
			var gd = Game.flags.get("pazar_gonul", {})       # v142: açık dilekçe (world/pazar_sikayet.gd)
			if pz_ton == "kotu" and gd is Dictionary and (gd as Dictionary).has(str(int(v.get("id", -1)))):
				ys += " · DİLEKÇE: gönül al"
			draw_string_outline(font, p + Vector2(rad + 6.0, 20.0), ys, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.85))
			draw_string(font, p + Vector2(rad + 6.0, 20.0), ys, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, _ton_renk(pz_ton).lightened(0.25))
	if SCOOTER_PINS:
		for c in scooters:
			if bool(c["gone"]) or int(c["st"]) != 0:
				continue
			var sp: Vector2 = _to_screen_px(Vector2(c["p"]) / Game.WORLD_SCALE)
			var scol: Color = SC_COLS[int(c["brand"]) % 2]
			if bool(c.get("mine", false)):
				draw_circle(sp, 8.0, Color.WHITE)
				draw_circle(sp, 6.0, scol)
				draw_string(font, sp + Vector2(10, 5), "SCOOTER'IN", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
			else:
				draw_circle(sp, 3.5, Color(0, 0, 0, 0.6))
				draw_circle(sp, 2.6, scol)
	if target != null:
		var tw: Vector2 = target
		var tp = _to_screen_px(tw / Game.WORLD_SCALE)
		draw_circle(tp, 15.0, Color.BLACK)
		draw_circle(tp, 12.0, Color("ffd54a"))
		draw_string(font, tp + Vector2(16, -10), "HEDEF", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffd54a"))
	if not Game.ihbar.is_empty() and show_task:
		var ipos = _to_screen_px(Game.pos_of(int(Game.ihbar["id"])) / Game.WORLD_SCALE)
		draw_circle(ipos, 13.0, Color.BLACK)
		draw_circle(ipos, 10.0, Color("f0813a"))
		draw_string(font, ipos + Vector2(14, 6), "İHBAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("f0813a"))
	_legend(font)
	var pp = map_rect.position + Vector2(player_pct.x / 100.0 * map_rect.size.x, player_pct.y / 100.0 * map_rect.size.y)
	draw_circle(pp, 11.0, Color.BLACK)
	draw_circle(pp, 8.0, Color.WHITE)



# Sağ üstte şehir adı ve kategori lejantı
const LEGEND := [["yemek", "Yemek"], ["kahve", "Kahve/Çay"], ["market", "Market/Pazar"], ["avm", "AVM"], ["ulasim", "Ulaşım"],
	["scooter", "Scooter"], ["kamu", "Kamu"], ["ev", "Ev"], ["eglence", "Eğlence"], ["olay", "Olay/Devriye"], ["landmark", "Simge yapı"]]


func _legend(font: Font) -> void:
	var x = size.x - 230.0
	var y = 50.0
	draw_rect(Rect2(x - 12, y - 30, 226, 40 + LEGEND.size() * 22), Color(0, 0, 0, 0.6))
	var rname = String(Game.regions.get(Game.region, {}).get("ad", Game.region))
	draw_string(font, Vector2(x, y), rname.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("ffd54a"))
	for i in LEGEND.size():
		var yy = y + 26.0 + i * 22.0
		draw_circle(Vector2(x + 8, yy - 5), 7.0, Cats.color_of(String(LEGEND[i][0])))
		draw_string(font, Vector2(x + 22, yy), String(LEGEND[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)

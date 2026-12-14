extends CanvasLayer
const S = preload("res://ui/style.gd")
# Başlangıç ekranı: Yeni Oyun / Devam Et. Ayrıca Esc ile açılan duraklatma + tuş yardımı.

signal start_new
signal continue_game

var active := true
var settings                  # ui/settings.gd (main bağlar)
var paused_mode := false
var _bg := ColorRect.new()
var _title := Label.new()
var _text := Label.new()


func _ready() -> void:
	layer = 30
	_bg.color = Color(0.02, 0.03, 0.05, 0.72)      # arkada 3D şehir görünsün
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)
	_title.text = "ZABITA SİMÜLATÖRÜ 3D"
	_title.add_theme_font_size_override("font_size", 72)
	_title.add_theme_font_override("font", S.font("ExtraBold"))
	_title.add_theme_color_override("font_color", S.ACCENT)
	_title.add_theme_color_override("font_outline_color", Color.BLACK)
	_title.add_theme_constant_override("outline_size", 12)
	_title.position = Vector2(80, 80)
	add_child(_title)
	_text.add_theme_font_size_override("font_size", 20)
	_text.add_theme_font_override("font", S.font("Medium"))
	_text.add_theme_constant_override("line_spacing", 6)
	_text.position = Vector2(84, 190)
	add_child(_text)
	_show_title()
	Game.paused = true


func _show_title() -> void:
	paused_mode = false
	var t = "Bölüm 1: Sicilin Başı (Fatih)  •  Bölüm 2: Gece Kuşu (Beyoğlu)  •  Bölüm 3: Şezlong Mafyası (Bodrum)\nBölüm 4: Sezon (Antalya)  •  Bölüm 5: Acı (Adana)  •  Final: Düğün (İstanbul)\n\n"
	t += "1) Yeni Oyun\n"
	if FileAccess.file_exists(Game.SAVE_PATH):
		t += "2) Devam Et (kayıttan)\n"
	t += "\n\n" + _help()
	t += "\nTekerlek: kamera yakınlaştır   H: korna   V: 1./3. kişi (araçta: araç kamerası)   C: sinematik   G: siren   J: telsizle aracı çağır (araçta: devriye iste)   R: başarısız görevi yeniden dene   Space: zıpla   I: envanter   F3: FPS sayacı   F6: ekran görüntüsü   F7: hayalet modu\n\n3D Prototip v449 (Mihrimah Sultan, Taksim, Piyale Paşa camileri) • Replikler taslak\nHarita verisi © OpenStreetMap katkıcıları (ODbL 1.0) • Overture Maps Foundation"
	_text.text = t


func _help() -> String:
	return "Fare: kamera · sol tık: E · sağ tık: Q (araçta korna / kamera)   WASD: yürü   Shift: koş   E: etkileşim / topla / ye / bin   Q: sözlü uyarı\nF: araç/scooter   P: telefon   M/Tab: harita   K/L: kaydet/yükle   Esc: duraklat"


func open_pause() -> void:
	active = true
	paused_mode = true
	visible = true
	Game.paused = true
	_title.text = "DURAKLATILDI"
	_render_pause()


func _render_pause() -> void:
	var vol = AudioServer.get_bus_volume_db(0)
	var full = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	var head: String = "Esc: devam   K: kaydet   Q: oyundan çık\n+/-: ses (%d dB)   F: tam ekran (%s)\n\n" % [int(vol), "açık" if full else "kapalı"]
	if settings != null and String(settings.text()) != "":
		head = "Esc: devam   K: kaydet   Q: oyundan çık   F: tam ekran (%s)\n\n" % ["açık" if full else "kapalı"] + String(settings.text()) + "\n"
	_text.text = head + _help() + "\n\n%s • %d. gün • %s • Para %s ₺" % [Game.hero, Game.day, Game.clock_text(), Game.fmt(Game.money)]


func close() -> void:
	active = false
	visible = false
	Game.paused = false


func handle_key(k: int) -> void:
	if paused_mode:
		if settings != null and settings.key(k):
			_render_pause()
			return
		match k:
			KEY_ESCAPE:
				close()
			KEY_K:
				Game.save_game()
				close()
			KEY_Q:
				get_tree().quit()
			KEY_EQUAL, KEY_PLUS, KEY_KP_ADD:
				AudioServer.set_bus_volume_db(0, minf(6.0, AudioServer.get_bus_volume_db(0) + 3.0))
				_render_pause()
			KEY_MINUS, KEY_KP_SUBTRACT:
				AudioServer.set_bus_volume_db(0, maxf(-40.0, AudioServer.get_bus_volume_db(0) - 3.0))
				_render_pause()
			KEY_F:
				var full = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
				_render_pause()
		return
	if k == KEY_1 or k == KEY_ENTER:
		close()
		start_new.emit()
	elif k == KEY_2 and FileAccess.file_exists(Game.SAVE_PATH):
		close()
		continue_game.emit()

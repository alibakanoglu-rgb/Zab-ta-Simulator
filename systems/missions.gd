extends Node
# Görev yöneticisi: data/missions.json'daki adımları sırayla yürütür.
# Adım türleri: chapter, goto, talk, msg, patrol, pazar, event, time, sleep, reward; v152: mekan (systems/gorev_cila.gd).
# Durum (görev/adım indeksi) Game'de tutulur, böylece kayıt dosyasına girer.

signal objective_changed(text: String)

const GOTO_RADIUS := 130.0
var missions: Array = []
var chapters: Dictionary = {}
var events: Dictionary = {}
var dialogue          # ui/dialogue_box.gd (tipsiz: özel metotlarına erişiyoruz)
var patrol            # world/patrol.gd
var pazar_counts: Dictionary = {}   # venue id -> denetlenen tezgâh
var _entered := false
var _waiting_dialogue := false
var _base := 0
var cila = preload("res://systems/gorev_cila.gd").new()   # v152 G1b: bant, süre/başarısızlık, mekan adımı (cila.ENABLED)


func setup(dlg: Node, ptr: Node) -> void:
	dialogue = dlg
	patrol = ptr
	var md: Dictionary = Game.load_dict("res://data/missions.json")
	missions = md.get("missions", [])
	chapters = md.get("chapters", {})
	events = Game.load_dict("res://data/events.json")
	dialogue.finished.connect(_on_dialogue_done)


func current_mission() -> Dictionary:
	if Game.mission_index < missions.size():
		return missions[Game.mission_index]
	return {}


func current_step() -> Dictionary:
	var m = current_mission()
	if m.is_empty():
		return {}
	var steps: Array = m["steps"]
	if Game.mission_step < steps.size():
		return steps[Game.mission_step]
	return {}


func objective_text() -> String:
	var m = current_mission()
	if m.is_empty():
		return "Serbest dolaşım. (Tüm prototip görevleri bitti)"
	if cila.durdu():
		return cila.durdu_metin()              # v385: başarısız görev durdu
	var s = current_step()
	var t = String(s.get("obj", ""))
	match String(s.get("type", "")):
		"patrol":
			t += "  [%d/%d]" % [mini(patrol.count_at(int(s["id"])) - _base, int(s["count"])), int(s["count"])]
		"pazar":
			t += "  [%d/%d]" % [mini(int(pazar_counts.get(int(s["id"]), 0)) - _base, int(s["count"])), int(s["count"])]
	t += cila.sure_ek(s)
	if t == "":
		t = "..."
	var need = mission_region(m)
	if need != Game.region:
		t += "  — Bu görev %s'da: istasyon/otogardan şehirler arası yolculukla dön." % String(Game.regions.get(need, {}).get("ad", need))
	return "%s: %s" % [String(m["title"]), t]


# Görevin geçtiği bölge: bölümün "bolge" alanı (yoksa İstanbul).
func mission_region(m: Dictionary) -> String:
	var c: Dictionary = chapters.get(str(int(m.get("bolum", 1))), {})
	return String(c.get("bolge", "istanbul"))


func target_pos() -> Variant:
	if cila.durdu():
		return null                            # v385: başarısız görevde hedef işareti yok
	var s = current_step()
	var t = String(s.get("type", ""))
	if t in ["goto", "patrol", "pazar"]:
		if not Game.by_id.has(int(s["id"])):
			return null
		return Game.pos_of(int(s["id"]))
	if t == "sleep":
		return Game.pos_of(Game.home_id)
	if t == "mekan":
		return cila.mekan_hedef(s)
	return null


func _enter_step() -> void:
	_entered = true
	var s = current_step()
	match String(s.get("type", "")):
		"patrol":
			_base = patrol.count_at(int(s["id"]))
		"pazar":
			_base = int(pazar_counts.get(int(s["id"]), 0))
		_:
			_base = 0
	cila.adim_basladi(current_mission(), s)
	objective_changed.emit(objective_text())


func _advance() -> void:
	_entered = false
	Game.mission_step += 1
	var m = current_mission()
	if not m.is_empty() and Game.mission_step >= (m["steps"] as Array).size():
		Game.toast.emit("Görev tamamlandı: " + String(m["title"]))
		cila.tamamlandi(m)
		Sfx.play("para", -4.0, 0.9)
		Game.mission_index += 1
		Game.mission_step = 0
		var nm = current_mission()
		if not nm.is_empty():
			Game.toast.emit("Yeni görev: " + String(nm["title"]))


# main.gd her karede çağırır.
func update(player_pos: Vector2) -> void:
	cila.tick()
	if dialogue.active or _waiting_dialogue:
		return
	if cila.durdu():
		return                                 # v385: başarısız; R ile yeniden denenene kadar ilerlemez
	var s = current_step()
	if s.is_empty():
		if not current_mission().is_empty():
			_advance()                         # v152: eski kayıtta adım sayısı kısalan görevde takılma
		return
	if not _entered:
		_enter_step()
	if String(s["type"]) != "chapter" and mission_region(current_mission()) != Game.region:
		return   # görev başka şehirde; oyuncu dönene kadar bekle
	if cila.kontrol(s):
		return
	match String(s["type"]):
		"goto":
			if player_pos.distance_to(Game.pos_of(int(s["id"]))) < GOTO_RADIUS:
				_advance()
		"talk":
			_waiting_dialogue = true
			dialogue.play(s["lines"])
		"event":
			_waiting_dialogue = true
			var ev: Dictionary = events.get(String(s["id"]), {})
			dialogue.play(ev.get("lines", []))
		"msg":
			Game.flags["msg_" + String(s["id"])] = true
			Game.toast.emit("📱 Yeni mesaj var (P ile telefonu aç)")
			Sfx.play("bildirim", -4.0)
			_advance()
		"chapter":
			var n = int(s["bolum"])
			Game.start_chapter(n, chapters.get(str(n), {}))
			_advance()
		"time":
			if Game.hour() >= float(s["after"]):
				_advance()
		"reward":
			Game.apply_fx(s.get("fx", {}))
			if s.has("energy"):
				Game.energy = clampi(int(s["energy"]), 0, 100)
			if s.has("msg"):
				Game.toast.emit(String(s["msg"]))
			_advance()
		"patrol":
			if patrol.count_at(int(s["id"])) - _base >= int(s["count"]):
				_advance()
		"pazar":
			if int(pazar_counts.get(int(s["id"]), 0)) - _base >= int(s["count"]):
				_advance()
		"sleep":
			pass   # on_sleep() ile ilerler
		"mekan":
			cila.mekan_guncelle(s, player_pos)


func _on_dialogue_done(_choice: String) -> void:
	if _waiting_dialogue:
		_waiting_dialogue = false
		_advance()


func on_sleep() -> void:
	if cila.durdu():
		return
	if String(current_step().get("type", "")) == "sleep":
		_advance()


func on_pazar_inspected(venue_id: int) -> void:
	pazar_counts[venue_id] = int(pazar_counts.get(venue_id, 0)) + 1


func wants_sleep() -> bool:
	return String(current_step().get("type", "")) == "sleep"


func play_event(id: String) -> void:
	var ev: Dictionary = events.get(id, {})
	if not ev.is_empty():
		dialogue.play(ev.get("lines", []))


func chapter_title() -> String:
	var c: Dictionary = chapters.get(str(Game.chapter), {})
	return "Bölüm %d: %s" % [Game.chapter, String(c.get("ad", ""))]

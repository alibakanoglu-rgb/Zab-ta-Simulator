extends RefCounted
# v152 G1b: Ana görev zinciri cilası (GTA 4 tarzı) — systems/missions.gd bu dosyayı çağırır.
#  * Görev başı bandı ("BÖLÜM n · GÖREV" + başlık) ve görev sonu bandı ("GÖREV TAMAMLANDI"); bant yan_gorev.bant ile
#    aynı katman (yan görev kapalı olsa da bant düğümleri _init'te kurulduğu için çalışır).
#  * Adımlarda isteğe bağlı "sure" (oyun dakikası): HUD'da "[12 dk kaldı]"; dolarsa kırmızı GÖREV BAŞARISIZ bandı,
#    "basarisiz_fx" uygulanır, görev "geri" adımından (yoksa aynı adımdan) yeniden başlar. Ana zincir atlanmaz.
#  * Yeni adım türü "mekan": "id" (belirli mekân) ya da "tip" (en yakın kahvehane/lokanta/ocakbasi/borekci), "eylem",
#    "lines". Mekânın içinde tezgâhta E menüsünün en üstünde "► eylem (görev)". Mekân kapalıysa ya da iç mekânlar
#    kapalıysa (mekan_ici3d.ENABLED=false) kapının önüne gelince konuşma dışarıda oynar → görev hiç kilitlenmez.
# v385 (kullanıcı 10.12 "başarısız olunca görev hâlâ devam ediyor"): süre dolunca görev artık hemen yeniden başlamaz;
#  DURUR (Game.flags.ana_dur): hedef işareti ve rota kalkar, HUD kartı kırmızı "GÖREV BAŞARISIZ" olur ve
#  "R: yeniden dene" der. R'ye basınca görev "geri" adımından baştan başlar. Kapatma: DURDUR = false (eski davranış).
# KAPATMA: ENABLED = false → bant/süre yok, "mekan" adımı kapıya varınca dışarıda konuşma olarak oynar (goto+talk gibi).

const ENABLED: bool = true
const MI = preload("res://world3d/mekan_ici3d.gd")
const KAPI_R: float = 70.0
const DURDUR: bool = true

var mis = null          # systems/missions.gd
var main = null
var _hedef_id: int = -1
var _kuyruk: Array = []     # üst üste binen bantlar sırayla gösterilir ([ust, alt, renk])


func _bant(ust: String, alt: String, renk: Color) -> void:
	if not ENABLED or main == null or main.get("yan_gorev") == null:
		return
	_kuyruk.append([ust, alt, renk])
	tick()


# missions.update'in başında her kare: önceki bant söndüyse sıradakini göster
func tick() -> void:
	if _kuyruk.is_empty() or main == null:
		return
	if float(main.yan_gorev._bant_t) > 0.9:
		return
	var b: Array = _kuyruk.pop_front()
	main.yan_gorev.bant(String(b[0]), String(b[1]), b[2])


func _simdi() -> int:
	return Game.day * 1440 + int(Game.minute)


# missions._enter_step'ten
func adim_basladi(m: Dictionary, s: Dictionary) -> void:
	_hedef_id = -1
	Game.flags["ana_t0"] = _simdi()
	if m.is_empty():
		return
	var st: Array = m.get("steps", [])
	var ilk: bool = Game.mission_step == 0 and String(s.get("type", "")) != "chapter"
	if ilk and not (st.size() > 0 and String((st[0] as Dictionary).get("type", "")) == "chapter"):
		_bant("BÖLÜM %d · GÖREV" % int(m.get("bolum", 1)), String(m.get("title", "")), Color(0.55, 0.85, 1.0))


func tamamlandi(m: Dictionary) -> void:
	Sfx.play("para", -6.0, 1.1)
	_bant("GÖREV TAMAMLANDI", String(m.get("title", "")), Color(1.0, 0.82, 0.3))


func kalan_dk(s: Dictionary) -> int:
	if not ENABLED or not s.has("sure"):
		return -1
	return int(s["sure"]) - (_simdi() - int(Game.flags.get("ana_t0", _simdi())))


func sure_ek(s: Dictionary) -> String:
	var k: int = kalan_dk(s)
	return "  [%d dk kaldı]" % maxi(k, 0) if k >= 0 else ""


# true dönerse missions.update bu kare başka bir şey yapmaz
func kontrol(s: Dictionary) -> bool:
	if not ENABLED or not s.has("sure"):
		return false
	if kalan_dk(s) >= 0:
		return false
	var m: Dictionary = mis.current_mission()
	Game.apply_fx(s.get("basarisiz_fx", {}))
	var geri: int = int(s.get("geri", Game.mission_step))
	Game.mission_step = clampi(geri, 0, maxi(0, (m.get("steps", []) as Array).size() - 1))
	mis._entered = false
	Sfx.play("duduk", -8.0, 0.8)
	_bant("GÖREV BAŞARISIZ", String(s.get("basarisiz", "Süre doldu.")), Color(0.95, 0.25, 0.2))
	if DURDUR:
		Game.flags["ana_dur"] = true
		Game.flags["ana_dur_neden"] = String(s.get("basarisiz", "Süre doldu."))
		Game.toast.emit("Görev durdu. Yeniden denemek için R.")
	else:
		Game.toast.emit("Yeniden dene: %s" % String(m.get("title", "")))
	return true


# v385: başarısız görev durdu mu (hedef/HUD/ilerleme kapalı)
func durdu() -> bool:
	return ENABLED and DURDUR and bool(Game.flags.get("ana_dur", false))


func durdu_metin() -> String:
	var m: Dictionary = mis.current_mission()
	return "!%s: %s  —  R: yeniden dene" % [String(m.get("title", "")), String(Game.flags.get("ana_dur_neden", "Süre doldu."))]


# main._on_key(KEY_R); true dönerse tuş kullanıldı
func yeniden_dene() -> bool:
	if not durdu():
		return false
	Game.flags["ana_dur"] = false
	mis._entered = false
	Sfx.play("tik", -6.0)
	_bant("YENİDEN DENE", String(mis.current_mission().get("title", "")), Color(0.55, 0.85, 1.0))
	return true


# ---------- "mekan" adımı ----------
func _hedef_bul(s: Dictionary, pp: Vector2) -> void:
	_hedef_id = -1
	if s.has("id"):
		_hedef_id = int(s["id"])
		return
	var tip: String = String(s.get("tip", ""))
	var v: Dictionary = Game.nearest_venue(pp, 1.0e12, func(x: Dictionary) -> bool: return MI.tip_of(x) == tip)
	if not v.is_empty():
		_hedef_id = int(v["id"])


func mekan_hedef(s: Dictionary) -> Variant:
	if _hedef_id < 0 and main != null:
		_hedef_bul(s, main.player.position)
	if _hedef_id >= 0 and Game.by_id.has(_hedef_id):
		return Game.pos_of(_hedef_id)
	return null


static func _acik(tip: String) -> bool:
	var a: Array = MI.ACIK_SAAT.get(tip, [0.0, 24.0])
	var h: float = Game.hour()
	return (h >= float(a[0]) and h < float(a[1])) or (h + 24.0 >= float(a[0]) and h + 24.0 < float(a[1]))


# missions.update içinden her kare ("mekan" adımında). Kapıda + (mekân kapalı ya da iç mekân yok) → dışarıda oynat.
func mekan_guncelle(s: Dictionary, pp: Vector2) -> void:
	var hp: Variant = mekan_hedef(s)
	if hp == null:
		if _hedef_id >= 0 or s.has("id"):
			return
		_oynat(s)                                    # bölgede uygun mekân yok: konuşma yine de oynar
		return
	if pp.distance_to(hp) > KAPI_R:
		return
	var v: Dictionary = Game.by_id.get(_hedef_id, {})
	var tip: String = MI.tip_of(v)
	if not ENABLED or not MI.ENABLED or tip == "" or not _acik(tip):
		if tip != "" and MI.ENABLED and ENABLED:
			Game.toast.emit("Mekân kapalı; kepengin önünde konuştunuz.")
		_oynat(s)


func _oynat(s: Dictionary) -> void:
	mis._waiting_dialogue = true
	mis.dialogue.play(s.get("lines", []))


# mekan_ici3d._menu kancası
func mekan_secenekleri(mk, opts: Array) -> Array:
	if not ENABLED or mis == null:
		return opts
	var s: Dictionary = mis.current_step()
	if String(s.get("type", "")) != "mekan" or mis.mission_region(mis.current_mission()) != Game.region:
		return opts
	var vid: int = int(mk._v.get("id", -1))
	var uygun: bool = vid == int(s["id"]) if s.has("id") else mk.tip == String(s.get("tip", ""))
	if not uygun:
		return opts
	var r: Array = [{"t": "► %s (görev)" % String(s.get("eylem", "Görev")), "cb": _oynat.bind(s)}]
	r.append_array(opts)
	return r

extends Node
# Ayarlar: fare hassasiyeti, ana ses, efekt sesi, gölge, sis, görüş mesafesi. user://ayarlar.cfg'ye kaydedilir.
# Duraklatma ekranında (Esc) sayı tuşlarıyla değişir: title_screen.gd bu düğümün key() ve text() işlevlerini çağırır.
# Sorun çıkarsa: ENABLED = false → ayar satırları gösterilmez, kayıtlı ayarlar uygulanmaz (eski davranış).

const ENABLED: bool = true
const PATH: String = "user://ayarlar.cfg"
const SECTION: String = "ayar"

var main                          # main.gd
var mouse: float = 1.0            # 0.3 - 2.5 çarpan
var master_db: float = 0.0        # -40 .. +6
var fx_db: float = 0.0            # -30 .. +6
var shadows: bool = true
var fog: bool = true
var view: int = 5                 # city3d parça yarıçapı 3-6
var quality: int = 1              # v39 grafik kalitesi: 0 Düşük, 1 Orta, 2 Yüksek, 3 Ultra (v462; atmosphere3d.gd, ultra3d.gd)
const KHM = preload("res://world3d/kahraman_model.gd")
const OL = preload("res://world3d/olcekleme3d.gd")   # v333 TAA/FSR ölçekleme (O tuşu)
var olcek: int = 0                # v333: 0 kapalı, 1 TAA, 2 FSR 1, 3 FSR 2
const GK = preload("res://world3d/golge_kalite3d.gd")   # v362 ayrı gölge kalitesi (Y tuşu)
var golge_k: int = -1             # v362: -1 otomatik (grafikle aynı), 0 Düşük, 1 Orta, 2 Yüksek, 3 Ultra
var ahmet_yeni: bool = KHM.AHMET_VARSAYILAN   # v163: Ahmet'in modeli — true iskeletli (kahraman_ahmet), false eski Hunyuan zabita.glb


func setup(m) -> void:
	main = m
	if not ENABLED:
		return
	var cf: ConfigFile = ConfigFile.new()
	if cf.load(PATH) == OK:
		mouse = clampf(float(cf.get_value(SECTION, "fare", mouse)), 0.3, 2.5)
		master_db = clampf(float(cf.get_value(SECTION, "ana_ses", master_db)), -40.0, 6.0)
		fx_db = clampf(float(cf.get_value(SECTION, "efekt_ses", fx_db)), -30.0, 6.0)
		shadows = bool(cf.get_value(SECTION, "golge", shadows))
		fog = bool(cf.get_value(SECTION, "sis", fog))
		view = clampi(int(cf.get_value(SECTION, "gorus", view)), 3, 6)
		quality = clampi(int(cf.get_value(SECTION, "grafik", quality)), 0, 3)   # v462: 3 Ultra
		ahmet_yeni = bool(cf.get_value(SECTION, "ahmet_model", KHM.AHMET_VARSAYILAN))
		olcek = clampi(int(cf.get_value(SECTION, "olcek", olcek)), 0, 3)
		golge_k = clampi(int(cf.get_value(SECTION, "golge_k", golge_k)), -1, 3)
	else:
		master_db = AudioServer.get_bus_volume_db(0)
	apply()


func apply() -> void:
	if not ENABLED or main == null:
		return
	AudioServer.set_bus_volume_db(0, master_db)
	Sfx.fx_db = fx_db
	var w = main.w3d
	if KHM.ahmet_yeni != ahmet_yeni:
		KHM.ahmet_yeni = ahmet_yeni
		if w != null:
			w._hero = "#"                    # oyuncu modeli bir sonraki karede yeniden kurulur
	if w != null:
		w.mouse_k = mouse
		if w.sun != null:
			w.sun.shadow_enabled = shadows
		if w.env != null:
			w.env.fog_enabled = fog
		if w.city != null:
			w.city.view = view
		if w.atmo != null:
			w.atmo.set_quality(quality)
	OL.uygula(main.get_viewport(), olcek, quality)   # v333: atmo'nun kenar yumuşatma ayarından sonra
	GK.SECIM = golge_k                                 # v362: golge_kalite3d bir sonraki adımında (0,25 sn) uygular


func save() -> void:
	var cf: ConfigFile = ConfigFile.new()
	cf.set_value(SECTION, "fare", mouse)
	cf.set_value(SECTION, "ana_ses", master_db)
	cf.set_value(SECTION, "efekt_ses", fx_db)
	cf.set_value(SECTION, "golge", shadows)
	cf.set_value(SECTION, "sis", fog)
	cf.set_value(SECTION, "gorus", view)
	cf.set_value(SECTION, "grafik", quality)
	cf.set_value(SECTION, "ahmet_model", ahmet_yeni)
	cf.set_value(SECTION, "olcek", olcek)
	cf.set_value(SECTION, "golge_k", golge_k)
	cf.save(PATH)


# Duraklatma ekranındaki ayar satırları.
func text() -> String:
	if not ENABLED:
		return ""
	return ("AYARLAR\n1/2: fare hassasiyeti  %.1fx\n3/4: ana ses  %d dB      5/6: efekt sesi  %d dB\n" % [mouse, int(master_db), int(fx_db)]) + \
		("7: gölge  %s      8: sis  %s      9/0: görüş mesafesi  %d (%d m)\n" % ["açık" if shadows else "kapalı", "açık" if fog else "kapalı", view, view * 96]) + \
		("G: grafik kalitesi  %s      M: Ahmet'in modeli  %s\n" % [["Düşük", "Orta", "Yüksek", "Ultra"][quality], "yeni (iskeletli)" if ahmet_yeni else "eski"]) + \
		("O: ölçekleme / kenar yumuşatma  %s      Y: gölge kalitesi  %s\n" % [OL.ad(olcek), GK.ad(golge_k)])


# Tuşu işlediyse true döner (title_screen yeniden çizer).
func key(k: int) -> bool:
	if not ENABLED:
		return false
	match k:
		KEY_1:
			mouse = maxf(0.3, snappedf(mouse - 0.1, 0.1))
		KEY_2:
			mouse = minf(2.5, snappedf(mouse + 0.1, 0.1))
		KEY_3, KEY_MINUS, KEY_KP_SUBTRACT:
			master_db = maxf(-40.0, master_db - 3.0)
		KEY_4, KEY_EQUAL, KEY_PLUS, KEY_KP_ADD:
			master_db = minf(6.0, master_db + 3.0)
		KEY_5:
			fx_db = maxf(-30.0, fx_db - 3.0)
		KEY_6:
			fx_db = minf(6.0, fx_db + 3.0)
		KEY_7:
			shadows = not shadows
		KEY_8:
			fog = not fog
		KEY_9:
			view = maxi(3, view - 1)
		KEY_0:
			view = mini(6, view + 1)
		KEY_G:
			quality = (quality + 1) % 4            # v462: Düşük → Orta → Yüksek → Ultra
		KEY_M:
			ahmet_yeni = not ahmet_yeni
		KEY_O:
			olcek = (olcek + 1) % 4
		KEY_Y:
			golge_k = golge_k + 1 if golge_k < 3 else -1     # v362: Otomatik → Düşük → Orta → Yüksek → Ultra
		_:
			return false
	apply()
	save()
	if k == KEY_5 or k == KEY_6:
		Sfx.play("tik", 0.0)                  # yeni efekt sesini duyur
	return true

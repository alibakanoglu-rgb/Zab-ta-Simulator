extends Node
# v138 U4c-3: Metrobüs köprü seferi — iki metrobüs kesiti (mb2 Mecidiyeköy–Zincirlikuyu, mb1 Söğütlüçeşme–Altunizade)
# arasında Boğaz Köprüsü üzerinden "dış bağlantı". Köprü haritada yok; hat sonu peronunda E menüsüne
# "Köprü seferi" seçeneği eklenir, seçince ekran kararır, köprü geçişi birkaç satırla anlatılır, oyuncu karşı
# kesitin uç istasyonunda içeri doğru giden metrobüsün içinde uyanır (yolculuk sürer, E ile inilir).
# main.mb_aktarma (main._ready'de add_child + setup). metrobus.gd: _plat_menu → secenek(), istasyon tostu → not_ekle(),
# karşı hatta binme → aktarma_bin().
# KAPATMA: ENABLED = false → seçenek görünmez, iki kesit eskisi gibi bağımsız (haritadaki kesikli çizgi kalır;
# onu da kaldırmak için data/routes.json "dis4" kaydını sil).

const ENABLED: bool = true
const BAGLANTI: Dictionary = {"mb2": "mb1", "mb1": "mb2"}   # uç istasyondan karşı hattın uç istasyonuna
const YAKA: Dictionary = {"mb1": "Anadolu", "mb2": "Avrupa"}
const KARAR: float = 0.55                   # kararma süresi (sn)
const KOPRU: float = 4.2                    # karanlıkta köprü anlatısı
const ACIL: float = 0.9                     # açılma
const SOZLER: Array = [
	"Metrobüs köprüye çıktı. Aşağıda Boğaz, yanda araç kuyruğu; metrobüs şeridi bomboş. Yan şeritteki taksici camdan sana küs küs baktı.",
	"Köprünün ortasında herkes aynı anda telefonunu cama dayadı. Fotoğraflarda kırk kafa, bir yalı, bir martı.",
	"Ortaköy aşağıda göründü; yanındaki teyze \"Kumpir yiyeli kaç yıl oldu\" diye iç çekti. Kimse cevap vermedi, herkes aynı şeyi düşündü.",
	"Kıtalararası yolculuk: bir buçuk kilometre, ayakta, tek elle tutunarak. Avrupa'dan Asya'ya geçerken çantan da yerini değiştirdi.",
	"Köprüde rüzgâr metrobüsü hafifçe salladı. Körüğün üstündeki genç dengesini kaybetmedi; yolcular ona saygıyla baktı.",
	"Arkadan biri bağırdı: \"Şoför bey klimayı açar mısın!\" Şoför açtı. Öndeki biri bağırdı: \"Şoför bey üşüyoruz!\"",
]

var main
var _t: float = -1.0                        # <0 boşta; 0..KARAR kararıyor; ..+KOPRU karanlık; ..+ACIL açılıyor
var _hedef = null                           # karşı hat (metrobus.gd örneği)
var _hedef_si: int = -1
var _bindi: bool = false
var _kat: CanvasLayer
var _perde: ColorRect
var _yazi: Label
var _alt: Label


func _init() -> void:
	_kat = CanvasLayer.new()
	_kat.layer = 16                          # HUD (5) ve telefonun (15) üstü; menü (17) ve tostlar (25) altında
	_kat.visible = false
	add_child(_kat)
	_perde = ColorRect.new()
	_perde.color = Color(0.02, 0.03, 0.05, 0.0)
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kat.add_child(_perde)
	_yazi = Label.new()
	_yazi.set_anchors_preset(Control.PRESET_FULL_RECT)
	_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_yazi.add_theme_font_size_override("font_size", 30)
	_yazi.add_theme_color_override("font_color", Color(0.95, 0.3, 0.32))
	_yazi.offset_top = -60.0
	_yazi.offset_bottom = -60.0
	_yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kat.add_child(_yazi)
	_alt = Label.new()
	_alt.set_anchors_preset(Control.PRESET_FULL_RECT)
	_alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_alt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_alt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_alt.add_theme_font_size_override("font_size", 19)
	_alt.add_theme_color_override("font_color", Color(0.93, 0.92, 0.88))
	_alt.offset_left = 160.0
	_alt.offset_right = -160.0
	_alt.offset_top = 40.0
	_alt.offset_bottom = 40.0
	_alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kat.add_child(_alt)


func setup(m) -> void:
	main = m


func mesgul() -> bool:
	return _t >= 0.0


# Karşı hat: bu hattın uç (son) istasyonundaysa bağlı hattı döndürür, değilse null.
func _karsi(hat, si: int):
	if not ENABLED or main == null or hat == null:
		return null
	var pid: String = String(hat.path_id)
	if not BAGLANTI.has(pid) or si != hat._st.size() - 1 or si < 0:
		return null
	for h in main.metrobus_hatlar:
		if h != hat and String(h.path_id) == String(BAGLANTI[pid]):
			h._ensure()
			if h._pi >= 0 and not h._st.is_empty():
				return h
	return null


# metrobus._plat_menu: uç istasyonda menüye köprü seferi seçeneği ekler.
func secenek(hat, si: int, opts: Array) -> void:
	var k = _karsi(hat, si)
	if k == null:
		return
	var uc: String = String(k._st[k._st.size() - 1]["n"])
	opts.insert(0, {"t": "Köprü seferi: Boğaz'ı geç → %s (%s yakası, aynı kartla)" % [uc, String(YAKA.get(String(k.path_id), ""))], "cb": basla.bind(hat, si)})


# metrobus istasyon tostu: hat sonuna varınca köprü seferini hatırlat.
func not_ekle(hat, si: int) -> String:
	var k = _karsi(hat, si)
	if k == null:
		return ""
	return " Hat sonu — köprü seferi için peronda E."


func basla(hat, si: int) -> void:
	if mesgul():
		return
	var k = _karsi(hat, si)
	if k == null:
		main._on_toast("Köprü seferi şu an yok. Anons: \"Teknik bir arıza nedeniyle...\" Gerisi duyulmadı.")
		return
	if hat.riding or hat.waiting:
		return
	_hedef = k
	_hedef_si = k._st.size() - 1
	_bindi = false
	_t = 0.0
	_yazi.text = "Boğaz Köprüsü"
	_alt.text = String(SOZLER[randi() % SOZLER.size()])
	_yazi.modulate.a = 0.0
	_alt.modulate.a = 0.0
	_kat.visible = true
	Game.stat("yolculuk")
	Sfx.play("tik", -6.0)


func _process(delta: float) -> void:
	if _t < 0.0:
		return
	_t += delta
	var a: float = 1.0
	if _t < KARAR:
		a = _t / KARAR
	elif _t > KARAR + KOPRU:
		a = 1.0 - clampf((_t - KARAR - KOPRU) / ACIL, 0.0, 1.0)
	_perde.color.a = a
	var ya: float = clampf((_t - KARAR) / 0.5, 0.0, 1.0) * clampf((KARAR + KOPRU - _t) / 0.4, 0.0, 1.0)
	_yazi.modulate.a = ya
	_alt.modulate.a = ya
	if not _bindi and _t >= KARAR:
		_bindi = true
		var ok: bool = false
		if _hedef != null and is_instance_valid(_hedef):
			ok = _hedef.aktarma_bin(_hedef_si, -1.0, KOPRU + ACIL)
		if ok:
			main.metrobus = _hedef                 # v125 etkin hat: HUD, E, iç kamera artık bu kesiti okur
		else:
			_t = KARAR + KOPRU                     # olmadıysa hemen aç, olduğun perondasın
			main._on_toast("Köprü seferi iptal: hatta metrobüs kalmamış. Perondasın.")
	if _t >= KARAR + KOPRU + ACIL:
		_t = -1.0
		_kat.visible = false
		if _bindi and _hedef != null and is_instance_valid(_hedef) and _hedef.riding:
			var uc: String = String(_hedef._st[_hedef_si]["n"])
			main._on_toast("Köprüyü geçtin: %s (%s yakası). Metrobüs %s yönüne devam ediyor — kapılar açıkken E ile in." % [uc, String(YAKA.get(String(_hedef.path_id), "")), String(_hedef._st[0]["n"])])
		_hedef = null

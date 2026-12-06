extends CanvasLayer
# v243 D-KAT2 (d): Çok katlı binada kat değişimine kısa geçiş (ishani_ici3d → ic_temel3d.ic_kat_degis).
#  * Asansör: ekranın iki yanından paslanmaz çelik kapı kanatları kapanır (0.4 sn), ortada kırmızı LED kat göstergesi
#    yukarı/aşağı ok ile sayarak hedef kata gelir ("↑ 3"), hafif "ding", kapılar açılır. Kapılar tam kapalıyken kat kurulur.
#  * Merdiven: kısa karartma (0.25 sn kapan, aç); karartmanın ortasında "3. kat" yazısı.
#  * Kullanım: AG.oynat(t, eski_kat, yeni_kat, merdiven, Callable(t, "ic_kat_degis").bind(k)).
# KAPATMA: ENABLED = false → kat anında değişir (v242'deki gibi).
# v337: gerçek ses: kabin hareket ederken motor uğultusu (sfx/asansor_ugultu.wav), kapılar açılırken iki tonlu "ding"
#  (sfx/asansor_ding.wav; tools/asansor_sesi.py üretir). Merdivende ses yok. KAPATMA: SES_ON = false.

const ENABLED: bool = true
const SES_ON: bool = true
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const KAPAN: float = 0.4
const SAY: float = 0.22                     # kat başına gösterge süresi (en çok 1.6 sn)
const CELIK: Color = Color(0.62, 0.64, 0.66)
const CELIK_K: Color = Color(0.45, 0.47, 0.5)

var _sol: ColorRect = null
var _sag: ColorRect = null
var _led: Label = null
var _kara: ColorRect = null
var _merdiven: bool = false
var _eski: int = 0
var _yeni: int = 0
var _cb: Callable
var _t: float = 0.0
var _faz: int = 0                           # 0 kapanıyor, 1 sayıyor, 2 açılıyor
var _say_sure: float = 0.0
var _ses: AudioStreamPlayer = null


func _cal(ad: String, db: float) -> void:
	if not SES_ON or _merdiven:
		return
	var a = load("res://sfx/%s.wav" % ad)
	if a == null:
		return
	if _ses == null:
		_ses = AudioStreamPlayer.new()
		add_child(_ses)
	_ses.stream = a
	_ses.volume_db = db + float(Sfx.fx_db)
	_ses.play()


static func oynat(parent: Node, eski: int, yeni: int, merdiven: bool, cb: Callable) -> void:
	if not ENABLED or parent == null or not parent.is_inside_tree():
		cb.call_deferred()
		return
	var g = load("res://world3d/asansor_gecis.gd").new()
	g._merdiven = merdiven
	g._eski = eski
	g._yeni = yeni
	g._cb = cb
	parent.get_tree().root.add_child(g)


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	var boy: Vector2 = get_viewport().get_visible_rect().size
	if _merdiven:
		_kara = ColorRect.new()
		_kara.color = Color(0, 0, 0, 0)
		_kara.size = boy
		_kara.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_kara)
	else:
		_sol = _kanat(boy)
		_sag = _kanat(boy)
		_sol.position = Vector2(-boy.x * 0.5, 0.0)
		_sag.position = Vector2(boy.x, 0.0)
	_led = Label.new()
	_led.add_theme_font_override("font", FONT)
	_led.add_theme_font_size_override("font_size", 46)
	_led.add_theme_color_override("font_color", Color(1.0, 0.2, 0.12) if not _merdiven else Color(0.95, 0.95, 0.9))
	_led.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_led.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_led.size = Vector2(240.0, 80.0)
	_led.position = Vector2(boy.x * 0.5 - 120.0, boy.y * 0.32)
	_led.modulate.a = 0.0
	add_child(_led)
	_say_sure = minf(1.6, SAY * float(maxi(1, absi(_yeni - _eski))))
	_yazi(_eski)


func _kanat(boy: Vector2) -> ColorRect:
	var k: ColorRect = ColorRect.new()
	k.color = CELIK
	k.size = Vector2(boy.x * 0.5, boy.y)
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(k)
	# fırçalanmış çelik çizgileri + ortada lastik conta
	for i in 14:
		var c: ColorRect = ColorRect.new()
		c.color = CELIK_K if i % 2 == 0 else CELIK.lightened(0.08)
		c.size = Vector2(boy.x * 0.5, 2.0)
		c.position = Vector2(0.0, boy.y * float(i + 1) / 15.0)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.add_child(c)
	return k


func _yazi(k: int) -> void:
	var ok: String = "↑" if _yeni > _eski else "↓"
	if _merdiven:
		_led.text = "Zemin" if _yeni == 0 else "%d. kat" % _yeni
	else:
		_led.text = "%s %s" % [ok, "Z" if k == 0 else str(k)]


func _process(delta: float) -> void:
	_t += delta
	var boy: Vector2 = get_viewport().get_visible_rect().size
	var kap: float = KAPAN * (0.6 if _merdiven else 1.0)
	match _faz:
		0:
			var f: float = clampf(_t / kap, 0.0, 1.0)
			var e: float = f * f * (3.0 - 2.0 * f)
			_ayarla(e, boy)
			_led.modulate.a = e
			if f >= 1.0:
				_faz = 1
				_t = 0.0
				_cal("asansor_ugultu", -10.0)
				if _cb.is_valid():
					_cb.call()                        # kapılar kapalıyken kat kurulur
		1:
			var sure: float = _say_sure if not _merdiven else 0.35
			if not _merdiven:
				var adim: int = int(floor(_t / maxf(_say_sure, 0.01) * float(absi(_yeni - _eski))))
				var k: int = _eski + (adim if _yeni > _eski else -adim)
				if (_yeni > _eski and k > _yeni) or (_yeni < _eski and k < _yeni):
					k = _yeni
				_yazi(k)
			if _t >= sure:
				_yazi(_yeni)
				_faz = 2
				_t = 0.0
				_cal("asansor_ding", -6.0)
		2:
			var f2: float = clampf(_t / kap, 0.0, 1.0)
			var e2: float = 1.0 - f2 * f2 * (3.0 - 2.0 * f2)
			_ayarla(e2, boy)
			_led.modulate.a = e2
			if f2 >= 1.0:
				if _ses != null and _ses.playing:
					_ses.reparent(get_tree().root)          # ding yarıda kesilmesin
					_ses.finished.connect(_ses.queue_free)
				queue_free()


# e: 0 açık .. 1 tam kapalı
func _ayarla(e: float, boy: Vector2) -> void:
	if _merdiven:
		_kara.color = Color(0, 0, 0, e)
		return
	_sol.position = Vector2(-boy.x * 0.5 + boy.x * 0.5 * e, 0.0)
	_sag.position = Vector2(boy.x - boy.x * 0.5 * e, 0.0)

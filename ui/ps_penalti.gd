extends CanvasLayer
# v334 D17 kalan "PS maçının gerçek mini oyuna dönmesi": internet kafenin PS köşesinde penaltı atışları mini oyunu.
#  * Maç 1-1 bitmiş, penaltılara gidiliyor: beşer atış (eşitlikte en çok 3 ani ölüm). Sırayla sen atarsın, sen kurtarırsın.
#  * Atış: 1 sol · 2 orta · 3 sağ · 4 Panenka (kaleci yana atlarsa gol, yerinde kalırsa rezil). Rakip kaleci
#    çoğunlukla bir yana atlar; aynı köşeye üst üste atarsan "okur" ve o tarafa daha sık atlar.
#  * Kaleciyken: 1 sola · 2 ortada kal · 3 sağa atla. Rakip gencin huyu var: sağ köşeyi sever, bazen direğe nişanlar.
#  * Üstte basit çizim: kale, kaleci, top. Altta yorumcu (kanepedeki ahali) lafları.
#  * Klavye 1-4 / E (Esc: kolu bırak = hükmen mağlup); seçenek satırları fareyle de tıklanır. Açıkken oyun duraklar (Game.paused).
# Bağlar: world3d/ic_sablon/netkafe_ici3d.gd (_ps, PS_MINI_ON) bu düğümü main'e ekler ve bitince sonucu alır.
# KAPATMA: netkafe_ici3d.gd → PS_MINI_ON = false (eski rastgele sonuç).

const S = preload("res://ui/style.gd")
const SOL: int = 0
const ORTA: int = 1
const SAG: int = 2
const PANENKA: int = 3
const YON_AD: Array = ["sol", "orta", "sağ", "Panenka"]
const GOL_LAF: Array = ["Kanepeden: \"AĞLARA! AĞLARA!\"", "Kasadaki abi bile başını kaldırdı: \"Gol mü o?\"", "Yan bilgisayardaki çocuk: \"Abi bir daha at, kaydetmedim!\""]
const KAC_LAF: Array = ["Kanepeden: \"Kaleci kol kırıyor abi, kol!\"", "\"Ayağına mı çarptı, kola mı?\" — \"Kola.\"", "Rakip genç: \"Kalecimin adı duvar.\""]
const PANENKA_REZIL: String = "Panenka... kaleci yerinden kıpırdamadı, topu göğsüyle aldı. Kanepe yerlere yattı; biri video çekti."
const KURTAR_LAF: Array = ["KURTARDIN! Rakip kolu yere koyup ellerini başına aldı.", "Parmak ucuyla! Kasadaki abi: \"Zabıta kaleci olmuş, bu mahalle düzelir.\""]
const YEDIN_LAF: Array = ["Gol. Rakip formasını çıkarır gibi yapıp sustu; kasadaki abi bakıyordu.", "Köşeye. Kanepe \"OOOO!\" dedi, sen \"kol bozuk\" dedin."]
const DIREK: String = "DİREK! Top direkten döndü. Rakip kolu sallıyor: \"Bu kol sağa çekiyor abi!\""

var active: bool = false
var _cb: Callable = Callable()
var _panel: PanelContainer = PanelContainer.new()
var _text: Label = Label.new()
var _opts: VBoxContainer = null
var _saha: Control = Control.new()
var _rakip: String = "Mahalleli genç"
var _biz: Array = []                  # atış sonuçları (true gol)
var _onlar: Array = []
var _sira: String = "at"              # "at" | "tut" | "bitti"
var _son: Array = []                  # son atış yönlerimiz (kaleci okur)
var _yorum: String = ""
# çizim durumu
var _kaleci_x: float = 0.5            # 0 sol .. 1 sağ
var _top_x: float = 0.5
var _top_y: float = 1.0               # 1 penaltı noktası, 0 kale çizgisi
var _top_gol: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	layer = 18
	_rng.randomize()
	_panel.add_theme_stylebox_override("panel", S.box(Color(0.05, 0.04, 0.09, 0.96), 18, 20, Color(0.75, 0.55, 1.0, 0.6), 1))
	_panel.position = Vector2(290, 70)
	_panel.custom_minimum_size = Vector2(700, 520)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vb: VBoxContainer = S.vbox(8)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_saha.custom_minimum_size = Vector2(660, 190)
	_saha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_saha.draw.connect(_ciz)
	vb.add_child(_saha)
	_text.add_theme_font_size_override("font_size", 18)
	_text.add_theme_font_override("font", S.font("Medium"))
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(660, 0)
	vb.add_child(_text)
	_opts = S.vbox(4)
	_opts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_opts)
	_panel.add_child(vb)
	add_child(_panel)
	_panel.visible = false


# cb(sonuc: int): 1 kazandın, 0 berabere (elektrik gitti), -1 kaybettin.
func ac(rakip: String, cb: Callable) -> void:
	_rakip = rakip
	_cb = cb
	_biz.clear()
	_onlar.clear()
	_son.clear()
	_sira = "at"
	_yorum = "Maç 1-1 bitti. Kasadaki abi: \"Penaltılar, sonra kalkıyorsunuz, sıra bekleyen var.\" Önce sen atıyorsun."
	_sifirla_cizim()
	active = true
	_panel.visible = true
	Game.paused = true
	_render()


func _sifirla_cizim() -> void:
	_kaleci_x = 0.5
	_top_x = 0.5
	_top_y = 1.0
	_top_gol = false


func _input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		_tus((event as InputEventKey).keycode)
		get_viewport().set_input_as_handled()


func _tus(k: int) -> void:
	if _sira == "bitti":
		if k == KEY_E or k == KEY_ENTER or k == KEY_SPACE or k == KEY_ESCAPE:
			_kapat()
		return
	if k == KEY_ESCAPE:
		_yorum = "Kolu bıraktın. %s: \"Hükmen mağlup abi, kusura bakma.\"" % _rakip
		_sira = "bitti"
		_panel.set_meta("sonuc", -1)
		_render()
		return
	var sec: int = -1
	match k:
		KEY_1:
			sec = 0
		KEY_2:
			sec = 1
		KEY_3:
			sec = 2
		KEY_4:
			sec = 3
	if sec < 0:
		return
	if _sira == "at":
		_at(sec)
	elif _sira == "tut" and sec <= 2:
		_tut(sec)


func _at(yon: int) -> void:
	# rakip kaleci: üst üste aynı köşeye atıldıysa o tarafa eğilir
	var p_sol: float = 0.45
	var p_sag: float = 0.45
	if _son.size() >= 2 and int(_son[_son.size() - 1]) == int(_son[_son.size() - 2]):
		var tekrar: int = int(_son[_son.size() - 1])
		if tekrar == SOL:
			p_sol = 0.7
			p_sag = 0.25
		elif tekrar == SAG:
			p_sol = 0.25
			p_sag = 0.7
	var z: float = _rng.randf()
	var kaleci: int = SOL if z < p_sol else (SAG if z < p_sol + p_sag else ORTA)
	_son.append(ORTA if yon == PANENKA else yon)
	var gol: bool = false
	var aut: bool = false
	if yon == PANENKA:
		gol = kaleci != ORTA
		_yorum = "Panenka! Kaleci %s tarafa uçtu, top yavaşça ortadan süzüldü. Kanepe ayağa kalktı." % YON_AD[kaleci] if gol else PANENKA_REZIL
	else:
		aut = _rng.randf() < 0.07
		gol = not aut and kaleci != yon
		if aut:
			_yorum = "Top auta! Kol titredi; rakip genç: \"Stres abi, stres.\""
		elif gol:
			_yorum = "%s köşe, GOL! %s" % [String(YON_AD[yon]).capitalize(), String(GOL_LAF[_rng.randi() % GOL_LAF.size()])]
		else:
			_yorum = "Kaleci %s köşeyi okudu, kurtardı. %s" % [YON_AD[yon], String(KAC_LAF[_rng.randi() % KAC_LAF.size()])]
	_biz.append(gol)
	_kaleci_x = [0.15, 0.5, 0.85][kaleci]
	_top_x = 0.5 if yon == PANENKA else ([0.12, 0.5, 0.88][yon] if not aut else 1.08)
	_top_y = 0.08 if gol else 0.25
	_top_gol = gol
	Sfx.play("tik", -6.0)
	_sira = "tut"
	_kontrol()
	_render()


func _tut(yon: int) -> void:
	# rakip huyu: sağı sever, bazen direk
	var z: float = _rng.randf()
	var atis: int = SAG if z < 0.45 else (SOL if z < 0.8 else ORTA)
	var direk: bool = _rng.randf() < 0.1
	var gol: bool = not direk and yon != atis
	if direk:
		_yorum = DIREK
	elif gol:
		_yorum = "Sen %s tarafa uçtun, %s top %s köşeye. %s" % [YON_AD[yon], _rakip, YON_AD[atis], String(YEDIN_LAF[_rng.randi() % YEDIN_LAF.size()])]
	else:
		_yorum = String(KURTAR_LAF[_rng.randi() % KURTAR_LAF.size()])
	_onlar.append(gol)
	_kaleci_x = [0.15, 0.5, 0.85][yon]
	_top_x = [0.12, 0.5, 0.88][atis] if not direk else 0.98
	_top_y = 0.08 if gol else 0.25
	_top_gol = gol
	_sira = "at"
	_kontrol()
	_render()


func _say(a: Array) -> int:
	var n: int = 0
	for g in a:
		if bool(g):
			n += 1
	return n


# Seri bitti mi? Beşer atışta matematiksel bitiş; sonrasında eşit sayıda atışta fark varsa ani ölüm biter.
func _kontrol() -> void:
	var b: int = _say(_biz)
	var o: int = _say(_onlar)
	var nb: int = _biz.size()
	var no: int = _onlar.size()
	var sonuc: int = 2                    # 2 = sürüyor
	if nb <= 5 and no <= 5:
		if b > o + (5 - no):
			sonuc = 1
		elif o > b + (5 - nb):
			sonuc = -1
		elif nb == 5 and no == 5 and b == o:
			sonuc = 2
	if nb > 5 or (nb == 5 and no == 5):
		if nb == no and b != o:
			sonuc = 1 if b > o else -1
		elif nb == no and nb >= 8:
			sonuc = 0                     # üç ani ölümden sonra hâlâ eşit: elektrik gitti
	if sonuc == 2:
		return
	_sira = "bitti"
	match sonuc:
		1:
			_yorum += "\n\nKAZANDIN %d-%d! %s kolu kanepeye bıraktı: \"Abi siz zabıta değil miydiniz? Ceza sahasını iyi biliyorsunuz.\"" % [b, o, _rakip]
		-1:
			_yorum += "\n\nKAYBETTİN %d-%d. %s kanepeden kalkıp dans etti. Sen kolu suçladın; kol cevap vermedi." % [b, o, _rakip]
		0:
			_yorum += "\n\nHâlâ %d-%d... ve elektrik gitti. Kasadaki abi: \"Jeneratör yok, beraberlik say.\"" % [b, o]
	_panel.set_meta("sonuc", sonuc)


func _kapat() -> void:
	active = false
	_panel.visible = false
	Game.paused = false
	var sonuc: int = int(_panel.get_meta("sonuc", 0))
	if _cb.is_valid():
		_cb.call(sonuc)


func _isaret(a: Array, n: int) -> String:
	var s: String = ""
	for i in range(maxi(n, a.size())):
		if i < a.size():
			s += "● " if bool(a[i]) else "✕ "
		else:
			s += "○ "
	return s.strip_edges()


func _render() -> void:
	var t: String = "PS PENALTI — Sen vs %s\n" % _rakip
	var n: int = maxi(5, maxi(_biz.size(), _onlar.size()))
	t += "Sen:   %s   (%d)\nRakip: %s   (%d)\n\n" % [_isaret(_biz, n), _say(_biz), _isaret(_onlar, n), _say(_onlar)]
	t += _yorum
	_text.text = t
	S.clear(_opts)
	var o: Array = []
	if _sira == "bitti":
		o.append([KEY_E, "Kolu bırak"])
	elif _sira == "at":
		o.append([KEY_1, "Sol köşeye vur"])
		o.append([KEY_2, "Ortaya sert"])
		o.append([KEY_3, "Sağ köşeye vur"])
		o.append([KEY_4, "Panenka (kaleci yerinde kalırsa rezil)"])
	else:
		o.append([KEY_1, "Sola atla"])
		o.append([KEY_2, "Ortada kal"])
		o.append([KEY_3, "Sağa atla"])
	for it in o:
		var a: Array = it
		var k: int = int(a[0])
		var row: HBoxContainer = S.hbox(10)
		row.add_child(S.keycap("E" if k == KEY_E else str(k - KEY_0)))
		row.add_child(S.wrap(S.label(String(a[1]), 18, S.TEXT, "SemiBold"), 600))
		_opts.add_child(row)
		S.clickable(row, _tus.bind(k))
	_saha.queue_redraw()


# Basit TV görüntüsü: yeşil saha, beyaz kale, kaleci (sarı forma), top.
func _ciz() -> void:
	var sz: Vector2 = _saha.size
	if sz.x < 10.0:
		sz = _saha.custom_minimum_size
	_saha.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.12, 0.42, 0.16))
	for i in 6:
		if i % 2 == 0:
			_saha.draw_rect(Rect2(Vector2(0.0, sz.y * float(i) / 6.0), Vector2(sz.x, sz.y / 6.0)), Color(0.14, 0.47, 0.18))
	var kx0: float = sz.x * 0.2
	var kx1: float = sz.x * 0.8
	var ky0: float = sz.y * 0.1
	var ky1: float = sz.y * 0.55
	_saha.draw_rect(Rect2(Vector2(kx0, ky0), Vector2(kx1 - kx0, ky1 - ky0)), Color(1, 1, 1, 0.12))
	_saha.draw_line(Vector2(kx0, ky1), Vector2(kx0, ky0), Color.WHITE, 4.0)
	_saha.draw_line(Vector2(kx0, ky0), Vector2(kx1, ky0), Color.WHITE, 4.0)
	_saha.draw_line(Vector2(kx1, ky0), Vector2(kx1, ky1), Color.WHITE, 4.0)
	_saha.draw_line(Vector2(0.0, ky1), Vector2(sz.x, ky1), Color(1, 1, 1, 0.7), 2.0)
	# kaleci
	var gx: float = lerpf(kx0, kx1, _kaleci_x)
	var dalis: float = (_kaleci_x - 0.5) * 2.0
	var govde: Vector2 = Vector2(gx, ky1 - 30.0)
	_saha.draw_line(govde + Vector2(-dalis * 6.0, 18.0), govde + Vector2(dalis * 22.0, -14.0), Color(0.98, 0.85, 0.1), 12.0)
	_saha.draw_circle(govde + Vector2(dalis * 26.0, -22.0), 7.0, Color(0.85, 0.65, 0.5))
	# top
	var tx: float = lerpf(kx0, kx1, _top_x)
	var ty: float = lerpf(ky0 + 12.0, sz.y - 16.0, _top_y)
	_saha.draw_circle(Vector2(tx, ty), 7.0, Color.WHITE)
	_saha.draw_circle(Vector2(tx, ty), 3.0, Color(0.1, 0.1, 0.1))
	# penaltı noktası
	_saha.draw_circle(Vector2(sz.x * 0.5, sz.y - 14.0), 3.0, Color(1, 1, 1, 0.8))

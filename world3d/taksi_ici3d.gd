extends Node3D
# v108 Ö2c: Taksinin içi. Yalnız oyuncu BiTaksim'de (world/taksi.gd state 5) ve içeriden kamera açıkken çizilir.
#  * Kabuk: kapı panelleri (kol dayama, kapı kolu), tavan döşemesi, A/B/C direkleri, camlar; ön camdan sarı
#    kaput, arka camdan bagaj görünür (dış gövde içeriden bakarken gizlenir).
#  * Torpido: gösterge kümesi, direksiyon (virajda döner), ortada kırmızı rakamlı taksimetre (gerçek mesafeyle
#    sayar; pazarlıkta "KAPALI"), radyo (parodi istasyonlar kayar), ön camda telefon tutucuda navigasyon
#    ("200 m sonra sağa"), yolcu tarafında parodi takım atkısı (her yolculukta başka takım).
#  * Dikiz aynasında sallanan tespih + nazar boncuğu + çam ağacı koku; ön koltuk arkalarında çıkartmalar
#    ("Kapıyı yavaş kapatınız — buzdolabı değil").
#  * Şoför: kasket, bıyık, eller direksiyonda; laf atınca başını arkaya çevirir.
#  * Oyuncu arka sağ koltukta (gövde ve dizler görünür, başı yok: kamera orada). V: içeriden ↔ dışarıdan.
# Yerel eksenler VM.sedan ile aynı: x sağ, y yukarı (yol 0), -z ileri. Gövde: world/taksi.gd _node.
# KAPATMA: ENABLED = false → takside dışarıdan kamera (sürüş world/taksi_surus.gd'de sürer).

const ENABLED: bool = true
const DEFAULT_IN: bool = true
const KR = preload("res://world3d/karakter3d.gd")   # v132 F1b: şoför iskeletli "taksici" modeli (KR.ENABLED kapatır)
const VM = preload("res://world3d/vehicle_mesh.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const FLOOR: float = 0.3
const BELT: float = 0.98
const ROOF: float = 1.48
const HX: float = 0.84
const ZF: float = -0.95
const ZB: float = 1.15
const ME: Vector3 = Vector3(0.22, 0.62, 0.72)     # oyuncunun kalçası (arka sağ, başlıkların arasından görsün)
const DRV: Vector3 = Vector3(-0.4, 0.62, -0.05)   # şoförün kalçası
const WHEEL: Vector3 = Vector3(-0.4, 1.0, -0.52)
const YELLOW: Color = Color(0.98, 0.78, 0.1, 1.0)
const RADYO: Array = ["ARABESK FM · Gönül yarası taksimetreyle ölçülmez", "TRAFİK RADYO · Köprü kilit, sahil kilit, sabır kilit",
	"SPOR HATTI · Hakem kararı tartışılıyor (3. saat)", "TÜRKÜ FM · Ah İstanbul, trafiğin de güzel",
	"HABER · Benzine zam yok (henüz)", "NOSTALJİ 45'LİK · Bir taksi, bir sen, bir de ben"]
const TEAMS: Array = [["MARTISPOR", Color(0.98, 0.82, 0.1), Color(0.08, 0.12, 0.38)],
	["SİMİTSPOR", Color(0.85, 0.12, 0.1), Color(0.98, 0.78, 0.15)],
	["VAPURSPOR", Color(0.05, 0.05, 0.05), Color(0.95, 0.95, 0.95)],
	["ÇINARSPOR", Color(0.5, 0.08, 0.15), Color(0.35, 0.65, 0.9)]]

var _wd = null
var _root: Node3D
var _mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _light: OmniLight3D
var _tespih: Node3D
var _wheel: Node3D
var _head: Node3D
var _sofor: Dictionary = {}                        # v132: karakter3d durumu (boşsa eski kutu şoför)
var _scarf: MeshInstance3D
var _scarf_lab: Label3D
var _meter: Label3D
var _radio: Label3D
var _nav: Label3D
var _in: bool = DEFAULT_IN
var _was: bool = false
var _prev_vy: float = 0.0
var _prev_yaw: float = 0.0
var _turn: float = 0.0
var _t: float = 0.0
var _team: int = -1
var _radio_t: float = 0.0
var _radio_last: int = -1


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat = StandardMaterial3D.new()
	_glass_mat.albedo_color = Color(0.5, 0.6, 0.66, 0.12)
	_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_root = Node3D.new()
	_root.name = "TaksiIci"
	_root.visible = false
	add_child(_root)
	_build()


func _c(r: float, g: float, b: float) -> Color:
	return Color(r, g, b, 1.0)


func _lb(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col: Color) -> void:
	VM.box(st, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), col)


func _new_st() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _mesh(parent: Node3D, st: SurfaceTool, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _label(txt: String, at: Vector3, size: int, px: float, col: Color, w: float) -> Label3D:
	var l: Label3D = Label3D.new()
	l.font = FONT
	l.font_size = size
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.position = at
	l.text = txt
	if w > 0.0:
		l.width = w
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(l)
	return l


# Ön koltuk (ileri bakar). x: orta.
func _front_seat(st: SurfaceTool, x: float) -> void:
	var fab: Color = _c(0.16, 0.16, 0.18)
	_lb(st, x - 0.25, FLOOR, -0.3, x + 0.25, 0.52, 0.12, _c(0.1, 0.1, 0.1))
	_lb(st, x - 0.26, 0.52, -0.34, x + 0.26, 0.62, 0.14, fab)
	_lb(st, x - 0.26, 0.6, 0.14, x + 0.26, 1.24, 0.24, fab)                # sırtlık
	_lb(st, x - 0.12, 1.26, 0.15, x + 0.12, 1.42, 0.23, fab)               # başlık
	_lb(st, x - 0.03, 1.22, 0.18, x - 0.02, 1.27, 0.2, _c(0.6, 0.6, 0.62))  # başlık çubukları
	_lb(st, x + 0.02, 1.22, 0.18, x + 0.03, 1.27, 0.2, _c(0.6, 0.6, 0.62))
	_lb(st, x - 0.2, 0.68, 0.24, x + 0.2, 0.98, 0.26, _c(0.12, 0.12, 0.13))   # arka cep


# Oturan kişi (ileri bakar). hip: kalça. head=false: oyuncu (kamera başında).
func _person(st: SurfaceTool, hip: Vector3, shirt: Color, trou: Color, head: bool) -> void:
	VM.box(st, hip + Vector3(0, 0.3, 0.04), Vector3(0.4, 0.5, 0.22), shirt)              # gövde
	VM.box(st, hip + Vector3(0, 0.0, -0.2), Vector3(0.34, 0.14, 0.42), trou)            # uyluklar
	VM.box(st, hip + Vector3(0, -0.17, -0.42), Vector3(0.3, 0.36, 0.12), trou)          # baldırlar
	VM.box(st, hip + Vector3(0, -0.33, -0.48), Vector3(0.28, 0.07, 0.22), _c(0.07, 0.07, 0.07))
	if not head:
		VM.box(st, hip + Vector3(-0.16, 0.12, -0.2), Vector3(0.09, 0.09, 0.3), shirt)    # eller dizde
		VM.box(st, hip + Vector3(0.16, 0.12, -0.2), Vector3(0.09, 0.09, 0.3), shirt)
		VM.box(st, hip + Vector3(0.1, 0.1, -0.36), Vector3(0.07, 0.015, 0.13), _c(0.05, 0.05, 0.06))   # telefon elde


func _build() -> void:
	var st: SurfaceTool = _new_st()
	var dark: Color = _c(0.1, 0.1, 0.11)
	var panel: Color = _c(0.26, 0.26, 0.28)
	var liner: Color = _c(0.72, 0.7, 0.64)
	# döşeme + orta tünel
	_lb(st, -HX, FLOOR - 0.04, ZF, HX, FLOOR, ZB, _c(0.15, 0.15, 0.16))
	_lb(st, -0.12, FLOOR, ZF, 0.12, 0.42, 0.5, _c(0.13, 0.13, 0.14))
	# kapı panelleri: kol dayama, kapı kolu, cam kolu
	for sx in [-1.0, 1.0]:
		var x0: float = float(sx) * HX
		var x1: float = float(sx) * (HX + 0.04)
		_lb(st, minf(x0, x1), FLOOR, ZF, maxf(x0, x1), BELT, ZB, panel)
		var xa: float = float(sx) * (HX - 0.05)
		for zz in [-0.35, 0.62]:
			_lb(st, minf(xa, x0), 0.72, float(zz) - 0.25, maxf(xa, x0), 0.78, float(zz) + 0.2, dark)          # kol dayama
			_lb(st, minf(xa, x0), 0.86, float(zz) - 0.32, maxf(xa, x0), 0.9, float(zz) - 0.2, _c(0.65, 0.65, 0.67))   # kapı kolu
		# direkler
		for pz in [ZF, 0.1, ZB]:
			_lb(st, minf(x0, x1), BELT, float(pz) - 0.05, maxf(x0, x1), ROOF, float(pz) + 0.05, liner)
	# tavan döşemesi + tavan lambası + güneşlikler
	_lb(st, -HX - 0.04, ROOF, ZF - 0.05, HX + 0.04, ROOF + 0.04, ZB + 0.05, liner)
	_lb(st, -0.1, ROOF - 0.02, 0.0, 0.1, ROOF, 0.14, _c(0.9, 0.9, 0.85))
	for gx in [-0.42, 0.42]:
		_lb(st, float(gx) - 0.2, ROOF - 0.03, ZF + 0.02, float(gx) + 0.2, ROOF, ZF + 0.2, liner)
	# torpido + gösterge kümesi + orta konsol + vites
	_lb(st, -HX, FLOOR, ZF, HX, BELT - 0.02, ZF + 0.38, dark)
	_lb(st, -HX, BELT - 0.04, ZF, HX, BELT, ZF + 0.22, _c(0.14, 0.14, 0.15))
	_lb(st, -0.62, BELT - 0.02, ZF + 0.18, -0.18, BELT + 0.08, ZF + 0.34, dark)      # gösterge siperi
	_lb(st, -0.58, BELT - 0.06, ZF + 0.33, -0.22, BELT + 0.04, ZF + 0.34, _c(0.05, 0.12, 0.08))   # göstergeler
	_lb(st, -0.14, 0.4, ZF + 0.36, 0.14, BELT - 0.04, ZF + 0.42, _c(0.12, 0.12, 0.13))     # orta konsol
	VM.box(st, Vector3(0.0, 0.52, -0.25), Vector3(0.04, 0.2, 0.04), dark)                 # vites
	VM.box(st, Vector3(0.0, 0.64, -0.25), Vector3(0.07, 0.07, 0.07), _c(0.3, 0.18, 0.08))
	_lb(st, -0.12, 0.42, 0.18, 0.12, 0.62, 0.48, _c(0.12, 0.12, 0.13))                    # kol dayama kutusu
	VM.box(st, Vector3(0.0, 0.64, 0.36), Vector3(0.1, 0.03, 0.14), _c(0.7, 0.68, 0.6))     # üstünde unutulmuş fiş tomarı
	# taksimetre kutusu, radyo yuvası, telefon tutucu
	VM.box(st, Vector3(0.08, BELT + 0.04, ZF + 0.28), Vector3(0.24, 0.08, 0.1), _c(0.03, 0.03, 0.03))
	VM.box(st, Vector3(0.0, 0.84, ZF + 0.43), Vector3(0.26, 0.1, 0.02), _c(0.04, 0.04, 0.05))
	VM.box(st, Vector3(-0.1, 1.12, ZF + 0.1), Vector3(0.1, 0.17, 0.015), _c(0.04, 0.04, 0.05))
	VM.box(st, Vector3(-0.1, 1.02, ZF + 0.07), Vector3(0.02, 0.06, 0.04), _c(0.04, 0.04, 0.05))
	# koltuklar
	_front_seat(st, DRV.x)
	_front_seat(st, 0.4)
	var bf: Color = _c(0.16, 0.16, 0.18)
	_lb(st, -HX + 0.04, FLOOR, 0.5, HX - 0.04, 0.52, 0.95, _c(0.1, 0.1, 0.1))
	_lb(st, -HX + 0.04, 0.52, 0.48, HX - 0.04, 0.62, 0.98, bf)
	_lb(st, -HX + 0.04, 0.62, 0.98, HX - 0.04, 1.2, 1.1, bf)                              # arka sırtlık
	_lb(st, -HX + 0.04, 1.2, 1.06, HX - 0.04, 1.24, 1.14, _c(0.12, 0.12, 0.13))           # arka raf
	VM.box(st, Vector3(-0.45, 1.26, 1.1), Vector3(0.22, 0.04, 0.16), _c(0.85, 0.15, 0.1))   # rafta peçete kutusu
	VM.box(st, Vector3(-0.1, 0.64, 0.7), Vector3(0.32, 0.03, 0.24), _c(0.86, 0.84, 0.76))   # koltukta katlanmış gazete
	# dışarı: sarı kaput, bagaj, yan aynalar (dış gövde içeriden gizli)
	_lb(st, -0.86, 0.9, -2.15, 0.86, 1.02, ZF - 0.02, YELLOW)
	_lb(st, -0.88, 0.62, -2.15, 0.88, 0.9, ZF - 0.02, YELLOW)
	_lb(st, -0.86, 0.9, ZB + 0.02, 0.86, 1.02, 2.15, YELLOW)
	for mx in [-1.0, 1.0]:
		VM.box(st, Vector3(float(mx) * 1.0, 1.08, -0.85), Vector3(0.14, 0.1, 0.08), YELLOW)
		VM.box(st, Vector3(float(mx) * 1.0, 1.08, -0.805), Vector3(0.12, 0.08, 0.01), _c(0.55, 0.62, 0.68))
	VM.box(st, Vector3(0.0, 1.0, ZB + 0.6), Vector3(0.5, 0.03, 0.12), _c(0.95, 0.95, 0.9))   # bagajda "BiTaksim" şeridi
	# şoför: v132'de iskeletli "taksici" modeli (tespihli, bıyıklı); yüklenemezse eski kutu şoför
	var sn: Node3D = KR.yukle("taksici")
	if sn != null:
		_root.add_child(sn)
		_sofor = KR.hazirla(sn)
		if _sofor.get("sk") == null:
			sn.queue_free()
			_sofor = {}
		else:
			var h0: Vector3 = _sofor["hips0"]
			sn.position = DRV - Vector3(0.0, h0.y, 0.0)
			KR.poz(_sofor, "sur", 0.0, 1.3)
	if _sofor.is_empty():
		# şoför: koyu yelek, kasket, bıyık; kollar direksiyonda
		_person(st, DRV, _c(0.2, 0.22, 0.26), _c(0.2, 0.2, 0.22), true)
		VM.box(st, DRV + Vector3(0.0, 0.33, 0.03), Vector3(0.3, 0.42, 0.23), _c(0.78, 0.76, 0.7))   # gömlek yakası (yelek altında)
		VM.box(st, DRV + Vector3(0.0, 0.3, 0.04), Vector3(0.42, 0.46, 0.2), _c(0.2, 0.22, 0.26))
		for hx in [-0.17, 0.17]:
			VM.box(st, Vector3(DRV.x + float(hx), 0.96, -0.3), Vector3(0.09, 0.09, 0.4), _c(0.78, 0.76, 0.7))
	# oyuncu: zabıta lacivert, başsız
	_person(st, ME, _c(0.16, 0.2, 0.34), _c(0.14, 0.15, 0.2), false)
	_mesh(_root, st, _mat)
	# şoförün başı (laf atınca arkaya döner)
	_head = Node3D.new()
	_head.position = DRV + Vector3(0.0, 0.67, 0.04)
	_root.add_child(_head)
	var sh: SurfaceTool = _new_st()
	VM.box(sh, Vector3(0, 0, 0), Vector3(0.21, 0.24, 0.22), _c(0.8, 0.6, 0.46))
	VM.box(sh, Vector3(0, 0.14, 0.01), Vector3(0.24, 0.06, 0.25), _c(0.22, 0.2, 0.18))          # kasket
	VM.box(sh, Vector3(0, 0.12, -0.15), Vector3(0.22, 0.02, 0.1), _c(0.22, 0.2, 0.18))          # siperlik
	VM.box(sh, Vector3(0, -0.05, -0.115), Vector3(0.13, 0.03, 0.02), _c(0.12, 0.09, 0.06))     # bıyık
	VM.box(sh, Vector3(0, 0.02, 0.1), Vector3(0.2, 0.12, 0.03), _c(0.15, 0.12, 0.1))            # ense saçı
	if _sofor.is_empty():
		_mesh(_head, sh, _mat)
	# direksiyon (virajda döner)
	_wheel = Node3D.new()
	_wheel.position = WHEEL
	_wheel.rotation = Vector3(-0.45, 0.0, 0.0)
	_root.add_child(_wheel)
	var sw: SurfaceTool = _new_st()
	for i in 14:
		var a: float = float(i) * TAU / 14.0
		VM.box(sw, Vector3(cos(a) * 0.18, sin(a) * 0.18, 0.0), Vector3(0.06, 0.06, 0.04), dark)
	VM.box(sw, Vector3.ZERO, Vector3(0.12, 0.1, 0.05), dark)
	VM.box(sw, Vector3(0.0, -0.09, 0.0), Vector3(0.04, 0.16, 0.03), dark)
	VM.box(sw, Vector3(0.0, 0.0, 0.03), Vector3(0.05, 0.05, 0.01), YELLOW)
	_mesh(_wheel, sw, _mat)
	# camlar
	var sg: SurfaceTool = _new_st()
	_lb(sg, -HX - 0.03, BELT, ZF, -HX - 0.02, ROOF, ZB, _c(1, 1, 1))
	_lb(sg, HX + 0.02, BELT, ZF, HX + 0.03, ROOF, ZB, _c(1, 1, 1))
	_lb(sg, -HX, BELT, ZF - 0.04, HX, ROOF, ZF - 0.03, _c(1, 1, 1))
	_lb(sg, -HX, 1.2, ZB + 0.03, HX, ROOF, ZB + 0.04, _c(1, 1, 1))
	var gm: MeshInstance3D = _mesh(_root, sg, _glass_mat)
	gm.sorting_offset = -1.0
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, ROOF - 0.15, 0.3)
	_light.omni_range = 2.2
	_light.light_energy = 0.0
	_light.light_color = Color(1.0, 0.85, 0.65)
	_light.shadow_enabled = false
	_root.add_child(_light)
	# dikiz aynası + tespih/nazar + çam ağacı koku
	var sm: SurfaceTool = _new_st()
	VM.box(sm, Vector3(0.0, 1.38, ZF + 0.12), Vector3(0.26, 0.07, 0.03), dark)
	VM.box(sm, Vector3(0.0, 1.44, ZF + 0.1), Vector3(0.03, 0.08, 0.03), dark)
	VM.box(sm, Vector3(0.0, 1.38, ZF + 0.136), Vector3(0.23, 0.05, 0.003), _c(0.45, 0.5, 0.55))
	_mesh(_root, sm, _mat)
	_tespih = Node3D.new()
	_tespih.position = Vector3(0.0, 1.34, ZF + 0.12)
	_root.add_child(_tespih)
	var stp: SurfaceTool = _new_st()
	for b in 11:
		var ang: float = float(b) / 10.0 * PI
		VM.box(stp, Vector3(sin(ang) * 0.045 - 0.02, -0.02 - (1.0 - cos(ang)) * 0.08, 0.0), Vector3(0.018, 0.018, 0.018), _c(0.2, 0.45, 0.25))
	VM.box(stp, Vector3(-0.02, -0.2, 0.0), Vector3(0.01, 0.05, 0.01), _c(0.2, 0.45, 0.25))
	VM.box(stp, Vector3(-0.02, -0.25, 0.0), Vector3(0.06, 0.06, 0.01), _c(0.08, 0.25, 0.75))
	VM.box(stp, Vector3(-0.02, -0.25, 0.006), Vector3(0.04, 0.04, 0.004), _c(0.95, 0.95, 0.95))
	VM.box(stp, Vector3(-0.02, -0.25, 0.009), Vector3(0.022, 0.022, 0.004), _c(0.35, 0.65, 0.95))
	VM.box(stp, Vector3(-0.02, -0.25, 0.012), Vector3(0.01, 0.01, 0.004), _c(0.02, 0.02, 0.02))
	for tk in 3:                                                                        # çam ağacı koku
		var tw: float = 0.07 - float(tk) * 0.018
		VM.box(stp, Vector3(0.05, -0.2 + float(tk) * 0.04, 0.0), Vector3(tw, 0.035, 0.004), _c(0.1, 0.55, 0.22))
	VM.box(stp, Vector3(0.05, -0.1, 0.0), Vector3(0.004, 0.1, 0.004), _c(0.9, 0.9, 0.9))
	_mesh(_tespih, stp, _mat)
	# yazılar: taksimetre, radyo, navigasyon, çıkartmalar
	_meter = _label("40,00", Vector3(0.08, BELT + 0.04, ZF + 0.335), 30, 0.0011, Color(1.0, 0.18, 0.12), 0.0)
	_radio = _label("", Vector3(0.0, 0.84, ZF + 0.445), 18, 0.0011, Color(0.4, 1.0, 0.6), 0.0)
	_nav = _label("", Vector3(-0.1, 1.13, ZF + 0.11), 16, 0.00075, Color(0.85, 0.95, 1.0), 110.0)
	_label("LÜTFEN KAPIYI YAVAŞ KAPATINIZ\nBUZDOLABI DEĞİL", Vector3(0.4, 0.92, 0.265), 18, 0.0011, Color(0.95, 0.85, 0.2), 0.0)
	_label("SİGARA İÇİLMEZ\n(şoför hariç)", Vector3(DRV.x, 0.92, 0.265), 18, 0.0011, Color(0.95, 0.95, 0.95), 0.0)
	_label("BiTaksim · Şoför: Recep · 34 TKS 34", Vector3(0.4, 1.12, 0.245), 14, 0.001, Color(0.85, 0.85, 0.85), 0.0)
	# atkı (takım her yolculukta değişir)
	_scarf = MeshInstance3D.new()
	_scarf.material_override = _mat
	_scarf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(_scarf)
	_scarf_lab = _label("", Vector3(0.46, BELT + 0.045, ZF + 0.21), 18, 0.0009, Color(1, 1, 1), 0.0)
	_scarf_lab.rotation = Vector3(-1.2, 0.0, 0.0)


func _build_scarf(ti: int) -> void:
	var tm: Array = TEAMS[ti % TEAMS.size()]
	var c1: Color = tm[1]
	var c2: Color = tm[2]
	var st: SurfaceTool = _new_st()
	for i in 12:
		var x: float = 0.16 + float(i) * 0.055
		VM.box(st, Vector3(x, BELT + 0.02, ZF + 0.2), Vector3(0.055, 0.02, 0.12), c1 if i % 2 == 0 else c2)
	for fx in [0.12, 0.84]:
		for k in 4:
			VM.box(st, Vector3(float(fx) + float(k) * 0.012 - 0.018, BELT - 0.04, ZF + 0.26), Vector3(0.006, 0.1, 0.006), c2)   # püsküller
	_scarf.mesh = st.commit()
	_scarf_lab.text = String(tm[0])
	_scarf_lab.modulate = c2 if c1.get_luminance() > 0.5 else c1.lightened(0.5)


func _taksi():
	return _wd.main.taksi


func _riding() -> bool:
	if not ENABLED or _wd == null:
		return false
	var tk = _taksi()
	return bool(tk.riding) and tk._node != null


func _xf() -> Transform3D:
	return (_taksi()._node as Node3D).global_transform


func _veh_yaw() -> float:
	return (_taksi()._node as Node3D).global_rotation.y


func cam_on() -> bool:
	return _in and _riding()


func toggle_cam() -> String:
	_in = not _in
	_wd.yaw = _veh_yaw()
	if _in:
		_wd.pitch = 0.5
		_prev_vy = _wd.yaw
		return "Arka koltuktan bakış (V: dışarıdan)"
	return "Dışarıdan bakış (V: arka koltuk)"


func camera(cam: Camera3D) -> void:
	var xf: Transform3D = _xf()
	var vy: float = _veh_yaw()
	_wd.yaw += wrapf(vy - _prev_vy, -PI, PI)
	_prev_vy = vy
	var sway: float = sin(_t * 1.9) * 0.008 + _turn * 0.04
	var head: Vector3 = xf * Vector3(ME.x + sway, ME.y + 0.66, ME.z + 0.02)
	var look: Vector3 = Basis(Vector3.UP, float(_wd.yaw)) * (Basis(Vector3.RIGHT, -(float(_wd.pitch) - 0.5) * 0.9) * Vector3(0.0, 0.0, -1.0))
	cam.global_position = head
	cam.look_at(head + look, Vector3.UP)


func _process(delta: float) -> void:
	if _root == null:
		return
	var riding: bool = _riding()
	var tk = _taksi() if _wd != null else null
	if riding and not _was:
		_in = DEFAULT_IN
		_wd.yaw = _veh_yaw()
		_wd.pitch = 0.5
		_prev_vy = _wd.yaw
		_prev_yaw = _wd.yaw
		if _in:
			_wd.main._on_toast("Arka sağ koltuktasın: fareyle etrafa bak, V ile dışarıdan kamera, E ile şoföre seslen.")
	_was = riding
	if not riding:
		_root.visible = false
		return
	var node: Node3D = tk._node
	node.visible = not _in                       # içeriden bakarken dış gövde çizilmez
	if not _in:
		_root.visible = false
		return
	_root.visible = true
	_t += delta
	_root.global_transform = _xf()
	var su = tk.surus
	if int(su.team) != _team:
		_team = int(su.team)
		_build_scarf(_team)
	# viraj: yaw değişimi → direksiyon, tespih, kamera yatması
	var vy: float = _veh_yaw()
	var yr: float = wrapf(vy - _prev_yaw, -PI, PI) / maxf(delta, 0.001)
	_prev_yaw = vy
	_turn = lerpf(_turn, clampf(yr * 0.6, -1.0, 1.0), clampf(delta * 4.0, 0.0, 1.0))
	_wheel.rotation = Vector3(-0.45, 0.0, _turn * 1.6)
	var spd: float = float(su.v) * (3.0 if bool(su.fast) else 1.0)
	var amp: float = 0.1 + clampf(spd / 30.0, 0.0, 0.25)
	_tespih.rotation = Vector3(sin(_t * 2.2) * amp * 0.5, 0.0, sin(_t * 2.8 + 0.6) * amp + _turn * 0.5)
	# şoför: laf atarken başını arkaya çevirir, yoksa yolda (ara sıra aynaya bakar)
	var look_back: float = 1.0 if float(su.talk_t) > 0.4 else 0.0
	var mirror: float = 0.25 if fmod(_t, 9.0) < 1.2 else 0.0
	_head.rotation = Vector3(0.0, lerp_angle(_head.rotation.y, -0.9 * look_back - mirror, clampf(delta * 5.0, 0.0, 1.0)), 0.0)
	if not _sofor.is_empty():
		# v132: model şoför — baş aynı açıyla döner, eller direksiyonla birlikte
		_sofor["bas_y"] = _head.rotation.y
		_sofor["dir"] = _turn
		KR.poz(_sofor, "sur", _t, 1.3)
	# taksimetre
	if int(su.fixed) >= 0:
		_meter.text = "KAPALI" if int(_t * 1.5) % 2 == 0 else "%d TL" % int(su.fixed)
	else:
		var mt: float = float(su.meter)
		_meter.text = "%d,%02d" % [int(mt), int(fmod(mt, 1.0) * 100.0)]
	# radyo
	if int(su.radio_i) != _radio_last:
		_radio_last = int(su.radio_i)
		_radio_t = 0.0
	_radio_t += delta
	var txt: String = String(RADYO[_radio_last % RADYO.size()]) + "     "
	var off: int = int(_radio_t * 6.0) % txt.length()
	_radio.text = (txt.substr(off) + txt).substr(0, 20)
	_nav.text = String(su.nav_text())
	# gece: tavan lambası kısık, göstergeler parlak
	var nk: float = float(_wd.night_k)
	_light.light_energy = 0.35 * nk

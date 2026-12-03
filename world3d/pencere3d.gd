extends Node
# v192 D-GRAFİK: Pencere ışıkları saate göre (city.gdshader `saat`).
# Her hanenin akşam ışığı yakma (16.8-19.2), yatış (22.0-02.2) ve sabah kalkış (05.4-07.8, ~1 saat mutfak) saati ayrı:
# akşam şehir yavaş yavaş yanar, gece yarısından sonra söner, sabah erkenden mutfak pencereleri yanar.
# Hanelerin bir kısmında televizyonun mavi titreşimi (19.00 sonrası), bir kısmı beyaz LED, bir kısmı sarı ampul;
# yatmadan önce bazı evlerde yalnız gece lambası.
# KAPATMA: ENABLED = false → eski sabit desen (pencerelerin ~%45'i bütün gece yanar).

const ENABLED: bool = true

var w = null
var _son: float = -10.0


func setup(w3d) -> void:
	w = w3d


func _process(_delta: float) -> void:
	if not ENABLED or w == null or w.city == null or w.city.material == null:
		return
	var h: float = fposmod(Game.hour(), 24.0)
	if absf(h - _son) < 0.02:
		return                                    # ~1 oyun dakikası: gereksiz uniform yazma
	_son = h
	w.city.material.set_shader_parameter("saat", h)

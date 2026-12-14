extends RefCounted
# v333 G-GRAFİK (d) "TAA/FSR ölçekleme seçeneği": Esc ayarlarında O tuşuyla 3D çözünürlük ölçekleme + zamansal kenar
#  yumuşatma. Kipler:
#    0 Kapalı    — doğal çözünürlük, kenar yumuşatma kaliteye göre (atmosphere3d: FXAA / MSAA).
#    1 TAA       — doğal çözünürlük + zamansal kenar yumuşatma (titreyen ince kenarlar, korkuluk, tel, ağaç dalları
#                  sakinleşir; FXAA kapanır, çift bulanıklık olmasın).
#    2 FSR 1     — 3D %77 çözünürlükte çizilir, AMD FSR 1.0 ile keskinleştirerek büyütülür (FPS dostu, arayüz net kalır).
#    3 FSR 2     — 3D %67 çözünürlükte + FSR 2 (kendi zamansal yumuşatması var; en çok FPS kazancı, hızlı harekette hafif iz).
#  Arayüz (HUD, menüler) her kipte doğal çözünürlükte kalır; yalnız 3D sahne ölçeklenir.
# Bağlar: ui/settings.gd (olcek ayarı, kaydedilir). KAPATMA: ENABLED = false → ayar satırı görünür ama hiçbir şey değiştirmez
#  (viewport doğal çözünürlükte, TAA kapalı).

const ENABLED: bool = true
const AD: Array = ["otomatik", "TAA", "FSR 1 (%77)", "FSR 2 (%67)"]   # v462: 0 = kaliteye göre (Ultra'da FSR 2 %100)
const ULTRA = preload("res://world3d/ultra3d.gd")


static func ad(mod: int) -> String:
	return String(AD[clampi(mod, 0, AD.size() - 1)])


static func uygula(vp: Viewport, mod: int, kalite: int) -> void:
	if vp == null:
		return
	if not ENABLED:
		mod = 0
	match mod:
		1:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = 1.0
			vp.use_taa = true
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		2:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
			vp.scaling_3d_scale = 0.77
			vp.fsr_sharpness = 0.25
			vp.use_taa = false
		3:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
			vp.scaling_3d_scale = 0.67
			vp.fsr_sharpness = 0.3
			vp.use_taa = false
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		_:
			if kalite >= 3 and ULTRA.ENABLED:
				vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2   # v462 Ultra: doğal çözünürlükte FSR 2 = en iyi kenar yumuşatma
				vp.scaling_3d_scale = 1.0
				vp.fsr_sharpness = 0.2
				vp.use_taa = false
				vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
				return
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = 1.0
			vp.use_taa = false
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if kalite >= 1 else Viewport.SCREEN_SPACE_AA_DISABLED

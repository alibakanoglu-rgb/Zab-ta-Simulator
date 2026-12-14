extends Node3D
# 3D sunum katmanı. Oyunun mantığı main.gd'de 2D "piksel" koordinatlarında çalışır (görevler, çarpışma, mekânlar).
# Bu düğüm o durumu okuyup 3D çizer: şehir, oyuncu, araç, yaya, trafik, devriye eşyası, tabela, balon, ışın, gökyüzü.
# Ölçek: 8 piksel = 1 metre (1 karo = 48 px = 6 m).

const Cats = preload("res://cats.gd")
const Veh = preload("res://world/vehicles.gd")
const PeopleMesh = preload("res://world3d/people_mesh.gd")
const PT = preload("res://world3d/people_types.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const PM = preload("res://world3d/props_mesh.gd")
const AC = preload("res://world3d/arac_cesit.gd")     # v84 U6 araç çeşitliliği
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler (TR.ENABLED)
const AGOLGE = preload("res://world3d/ayak_golge3d.gd")   # v271 uzak kalabalık gölgesi kaydı
const DLG = preload("res://world3d/dalga3d.gd")   # v277 vapurların dalgada sallanması (dalga3d.gd ENABLED)
const TV3 = preload("res://world3d/tramvay3d.gd")     # v107 ACİL eklemli T1 (TV3.ENABLED)
const HV = preload("res://world3d/halic_vapur3d.gd")  # v92 U3m-b Haliç tipi vapur (HV.ENABLED)
const VEH_KINDS: Array = ["car", "classic", "taxi", "dolmus", "bus", "tram", "nostalji", "vapur", "araba_vapur", "metrobus", "halic_vapur",
	"kurye", "kamyonet", "servis", "cop", "ambulans", "itfaiye"]   # v84 U6: son altısı world3d/arac_cesit.gd (ENABLED)
const PX_PER_M: float = 8.0
const WATER_Y: float = -0.7
const CULL_M: float = 170.0
const SHIRTS: Array = [Color(0.85, 0.3, 0.2), Color(0.2, 0.45, 0.8), Color(0.2, 0.6, 0.35), Color(0.85, 0.3, 0.45),
	Color(0.92, 0.92, 0.9), Color(0.25, 0.25, 0.27), Color(0.55, 0.35, 0.8), Color(0.9, 0.75, 0.2)]
const CAR_COLORS: Array = [Color(0.95, 0.8, 0.15), Color(0.93, 0.93, 0.93), Color(0.75, 0.18, 0.16), Color(0.2, 0.36, 0.68),
	Color(0.13, 0.13, 0.15), Color(0.6, 0.6, 0.62)]
const ITEM_SIZES: Array = [Vector3(0.5, 0.9, 0.5), Vector3(0.9, 0.75, 0.9), Vector3(1.8, 1.0, 0.9), Vector3(0.6, 0.45, 0.45),
	Vector3(0.6, 1.0, 0.12), Vector3(0.7, 0.35, 1.9), Vector3(2.0, 0.15, 2.0)]
const HEROES: Dictionary = {
	"zabita": [Color(0.11, 0.16, 0.31), true, Color(0.16, 0.11, 0.08)],
	"emre": [Color(0.15, 0.21, 0.38), false, Color(0.07, 0.05, 0.05)],
	"salih": [Color(0.47, 0.67, 0.84), true, Color(0.16, 0.11, 0.08)],
	"elif": [Color(0.43, 0.63, 0.80), true, Color(0.43, 0.24, 0.12)],
	"yusuf": [Color(0.13, 0.24, 0.27), true, Color(0.16, 0.11, 0.08)]}

const SIGN_FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
var landmarks: Node3D
var main                      # main.gd (2D mantık)
var city                      # city3d.gd
var cam: Camera3D
var sun: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var yaw: float = 0.0
var pitch: float = 0.55
# v387 (kullanıcı 10.12 "kafamı yukarı kaldıramıyorum"): pitch 0.05'in altına inince kamera yere yakın kalır,
# bakış noktası yukarı kalkar (en çok ~70°). Kapatma: PITCH_MIN = 0.05.
const PITCH_MIN: float = -0.75
var player_root: Node3D
var scooter: Node3D
var body_mat: ShaderMaterial
var _walk_phase: float = 0.0
var _swing: float = 0.0
var player_body: Node3D          # yürürken sallanan gövde (gerçek model)
const MODEL_SCALE: float = 1.8 / 1.15
const KHM = preload("res://world3d/kahraman_model.gd")
var _kahraman = KHM.new()          # v159: bölüm kahramanının iskeletli modeli
const RITIM_YAYA: bool = true        # v219 D10b: görünen yaya oranı sehir_ritmi3d "yaya" kanalından (false → eski 00-06 kuralı)
const SR3 = preload("res://world3d/sehir_ritmi3d.gd")
const GRAY_HAIR: bool = true          # v24: yaşlı yayalara gri saç (kapatmak: false)
var _hero: String = ""
var car_root: Node3D
var car_light: MeshInstance3D
var car_beam: SpotLight3D
var night_k: float = 0.0
var gfx = null                     # v171 grafik_ek3d.gd (ek görüntü kalitesi)
var atmo = null                    # v39 atmosphere3d.gd (ton eşleme, altın saat, lamba ışıkları, grafik kalitesi)
var ped_mms: Array = []            # yaya tipi varyantı → MultiMeshInstance3D (people_types.gd)
var yaya_model = null              # v129 F1b: yakındaki yayalar iskeletli modelle (world3d/yaya_model3d.gd)
var _ped_look: Array = []
var _ped_slot: PackedInt32Array = PackedInt32Array()
var _ped_var: PackedInt32Array = PackedInt32Array()
var _ped_region: String = ""
var veh_mms: Dictionary = {}        # tür → MultiMeshInstance3D
var veh_mat: ShaderMaterial
var car_mat: ShaderMaterial = null      # v400 oyuncu aracı malzemesi (hasar)
var _veh_kind: Array = []          # araç indeksi → [tür, gövde rengi]
var _veh_slots: Dictionary = {}    # tür → [araç indeksleri]
var _veh_gizli: Dictionary = {}    # v461: tür → PackedByteArray (1 = gizli dönüşüm zaten yazıldı)
const TLOD = preload("res://world/trafik_lod.gd")   # v461 trafik LOD (TLOD.ENABLED)
const SIKISTIR: bool = true          # v463 GPU: görünen araçlar MultiMesh başına sıkışık + visible_instance_count (false → v462)
var item_mms: Array = []           # devriye eşyası ikon sırasıyla
var _item_slots: Array = []        # ikon → [eşya indeksleri]
var _item_count: int = -1
var signs: Array = []
var shop_signs = null              # shop_signs3d.gd
var pazar3d = null                 # pazar3d.gd
var pazar_esnaf = null             # v126 pazar_esnaf3d.gd
var reklam = null                  # v185 D-REKLAM pano + kaçak afiş (reklam3d.gd ENABLED)
var uniforma_leke = null           # v307 uniforma_leke3d (güvercin pisliği / halı tozu lekesi)
var mama_kabi = null               # v305 mama_kabi3d (kedi teyzesi kabı doldurunca haber verir)
var kedi_hayat = null              # v189 D7 gezen kediler + kedi teyzesi (kedi_hayat3d.gd ENABLED)
var pamuk = null                   # v196 D7b kayıp kedi Pamuk + gece kedi kavgası (pamuk3d.gd ENABLED)
var kaldirim = null                # v190 D8 rögar, yangın musluğu, kiralık ilanı, değnekçi (kaldirim3d.gd ENABLED)
var sokak_tipleri = null           # v191 D6 sokak insan tipleri (sokak_tipleri3d.gd ENABLED)
var ek_etkilesim: Array = []       # v210: E etkileşimli ek sistemler (key_e()/hud_prompt() sunar; main.gd tek kancayla sorar)
var kurye_motor = null             # v208 D6b kaldırımdan gelen kurye motoru (kurye_motor3d.gd ENABLED)
var okul_cikisi = null             # v205 D2b okul önü: servisler, hostes, öğrenci akını, satıcılar (okul_cikisi3d.gd ENABLED)
var kopru_insan = null             # v143 F1b-2h köprü oltacıları + lokanta müşterileri (kopru_insan3d.gd ENABLED)
var pazar_tepki = null             # v131 F3b pazar_tepki3d.gd (tezgâh toplama, pazar itibarı)
var pazar_itibar = null            # v135 F3c pazar_itibar3d.gd (itibarın sonuçları: açık kapatma, kaçma, ihbar)
var bubble_labels: Array = []
var beam: MeshInstance3D
var ihbar_beam: MeshInstance3D
var rain: CPUParticles3D
var _sign_t: float = 0.0
var _clock: float = 0.0


static func p3(p: Vector2, y: float) -> Vector3:
	var x: float = p.x / PX_PER_M
	var z: float = p.y / PX_PER_M
	return Vector3(x, y + TR.at(x, z), z)                 # v56: yokuşta zemine otur


# Yön vektöründen (2D piksel uzayı) 3D dönüş açısı: model -Z yönüne bakar.
static func yaw_of(d: Vector2) -> float:
	return atan2(-d.x, -d.y)


func setup(m) -> void:
	main = m
	_build_env()
	city = preload("res://world3d/city3d.gd").new()
	add_child(city)
	landmarks = preload("res://world3d/landmarks.gd").new()
	add_child(landmarks)
	landmarks.rebuild()
	cam = Camera3D.new()
	cam.fov = 70.0
	cam.far = 1200.0
	cam.near = 0.1
	add_child(cam)
	cam.make_current()
	_build_player()
	_build_vehicle_meshes()
	_build_car()
	for v in PT.VARIANTS:
		ped_mms.append(_make_people_mm(PT.build(v)))
	yaya_model = preload("res://world3d/yaya_model3d.gd").new()
	add_child(yaya_model)
	_build_item_meshes()
	for i in 28:
		var l: Label3D = Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.font_size = 44
		l.pixel_size = 0.012
		l.outline_size = 14
		l.font = SIGN_FONT
		l.outline_modulate = Color(0, 0, 0, 0.85)
		l.visible = false
		add_child(l)
		signs.append(l)
	for i in 10:
		var b: Label3D = Label3D.new()
		b.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		b.font_size = 40
		b.pixel_size = 0.011
		b.outline_size = 16
		b.font = SIGN_FONT
		b.modulate = Color(1.0, 0.95, 0.6)
		b.no_depth_test = true
		b.visible = false
		add_child(b)
		bubble_labels.append(b)
	var street3d = preload("res://world3d/street_life3d.gd").new()   # sokak hayatı çizimi
	add_child(street3d)
	street3d.setup(m)
	var lights3d = preload("res://world3d/traffic_lights3d.gd").new()   # trafik ışığı direkleri
	add_child(lights3d)
	lights3d.setup(m)
	var zebra3d = preload("res://world3d/crosswalks3d.gd").new()   # yaya geçidi çizgileri
	add_child(zebra3d)
	zebra3d.setup(m)
	var med3d = preload("res://world3d/medians3d.gd").new()   # v36 geniş caddelerde refüj
	add_child(med3d)
	med3d.setup(self)
	shop_signs = preload("res://world3d/shop_signs3d.gd").new()   # dükkân cephe tabelaları
	add_child(shop_signs)
	shop_signs.setup(m, city)
	var rain_look = preload("res://world3d/rain_look3d.gd").new()   # ıslak zemin, gri gök, şemsiyeler
	add_child(rain_look)
	rain_look.setup(self)
	var islak = preload("res://world3d/islak3d.gd").new()   # v188 ıslak yol yansıması, birikinti, damla halkaları (islak3d.gd ENABLED)
	add_child(islak)
	islak.setup(self)
	var pencere = preload("res://world3d/pencere3d.gd").new()   # v192 pencere ışıkları saate göre (pencere3d.gd ENABLED)
	add_child(pencere)
	pencere.setup(self)
	var salinim = preload("res://world3d/salinim3d.gd").new()   # v195 rüzgârda sallanan çamaşırlar (salinim3d.gd ENABLED)
	add_child(salinim)
	salinim.setup(self)
	var kabartma = preload("res://world3d/kabartma3d.gd").new()   # v218 cephe kabartması: pervaz, silme, derz normalleri (kabartma3d.gd ENABLED)
	add_child(kabartma)
	kabartma.setup(self)
	var kesme_tas = preload("res://world3d/kesme_tas3d.gd").new()   # v345 kesme taş cephe: blok + derz (kesme_tas3d.gd ENABLED)
	add_child(kesme_tas)
	kesme_tas.setup(self)
	var move_snd = preload("res://world3d/move_sounds.gd").new()   # adım ve motor sesleri
	add_child(move_snd)
	move_snd.setup(self)
	pazar3d = preload("res://world3d/pazar3d.gd").new()   # hafta sonu pazar tezgâhları ve kalabalık
	add_child(pazar3d)
	pazar3d.setup(self)
	pazar_tepki = preload("res://world3d/pazar_tepki3d.gd").new()   # v131 F3b (ENABLED)
	add_child(pazar_tepki)
	pazar_tepki.setup(self)
	pazar_esnaf = preload("res://world3d/pazar_esnaf3d.gd").new()   # v126 F3 tezgâh başında denetim + fiyat kartları (ENABLED)
	add_child(pazar_esnaf)
	pazar_esnaf.setup(self)
	pazar_itibar = preload("res://world3d/pazar_itibar3d.gd").new()   # v135 F3c (ENABLED)
	add_child(pazar_itibar)
	pazar_itibar.setup(self)
	kopru_insan = preload("res://world3d/kopru_insan3d.gd").new()
	add_child(kopru_insan)
	kopru_insan.setup(self)
	reklam = preload("res://world3d/reklam3d.gd").new()   # v185 D-REKLAM cadde panoları + kaçak afiş (ENABLED)
	add_child(reklam)
	reklam.setup(self)
	kedi_hayat = preload("res://world3d/kedi_hayat3d.gd").new()
	add_child(kedi_hayat)
	kedi_hayat.setup(self)
	pamuk = preload("res://world3d/pamuk3d.gd").new()
	add_child(pamuk)
	pamuk.setup(self)
	kaldirim = preload("res://world3d/kaldirim3d.gd").new()
	add_child(kaldirim)
	kaldirim.setup(self)
	var sokak_kimlik = preload("res://world3d/sokak_kimlik3d.gd").new()   # v232 D-ÇEŞİT cadde kimliği: ağaç türü, fener, saksı, bank, mavi sokak levhası, cadde adı (sokak_kimlik3d.gd ENABLED)
	add_child(sokak_kimlik)
	sokak_kimlik.setup(self)
	var agac_ruzgar = preload("res://world3d/agac_ruzgar3d.gd").new()   # v238 cadde ağaçları rüzgârda salınır + mevsim rengi (agac_ruzgar3d.gd ENABLED)
	add_child(agac_ruzgar)
	agac_ruzgar.setup(self)
	var yaprak = preload("res://world3d/yaprak3d.gd").new()   # v246 sonbaharda ağaç dibinde dökülmüş + uçuşan yapraklar (yaprak3d.gd ENABLED)
	add_child(yaprak)
	yaprak.setup(self)
	var cesme = preload("res://world3d/cesme3d.gd").new()   # v235 tarihi duvar çeşmesi + su kesintisi kuyruğu (cesme3d.gd ENABLED)
	add_child(cesme)
	cesme.setup(self)
	ek_etkilesim.append(cesme)
	var cesme_ek = preload("res://world3d/cesme_ek3d.gd").new()   # v252 çeşmede güvercin + su içen kedi, kesintide SUDAŞ su tankeri (cesme_ek3d.gd ENABLED)
	add_child(cesme_ek)
	cesme_ek.setup(self, cesme)
	ek_etkilesim.append(cesme_ek)
	var posta_k = preload("res://world3d/posta_kutusu3d.gd").new()   # v315 duvara vidalı sarı POSTAŞ posta kutuları: kaçak ilan, tıkalı ağız, kartpostal (posta_kutusu3d.gd ENABLED)
	add_child(posta_k)
	posta_k.setup(self, cesme)
	ek_etkilesim.append(posta_k)
	var balkon_hayat = preload("res://world3d/balkon_hayat3d.gd").new()   # v240 balkonda halı silkeleyen teyze, çay-sigara amca, telefoncu (balkon_hayat3d.gd ENABLED)
	add_child(balkon_hayat)
	balkon_hayat.setup(self)
	ek_etkilesim.append(balkon_hayat)
	var bayrak = preload("res://world3d/bayrak3d.gd").new()   # v326 kamu binası gönderleri + balkon bayrakları rüzgârda dalgalanır, okul bayrak töreni (bayrak3d.gd ENABLED)
	add_child(bayrak)
	bayrak.setup(self)
	var balkon_hafiza = preload("res://world3d/balkon_hafiza3d.gd").new()   # v318 balkon kavgasında seçtiğin tarafı komşular sonraki günlerde hatırlar (balkon_hafiza3d.gd ENABLED)
	add_child(balkon_hafiza)
	balkon_hafiza.setup(self)
	var elektrik_kesinti = preload("res://world3d/elektrik_kesinti3d.gd").new()   # v245 akşam mahallede elektrik kesintisi + jeneratörlü bakkal (elektrik_kesinti3d.gd ENABLED)
	add_child(elektrik_kesinti)
	elektrik_kesinti.setup(self)
	ek_etkilesim.append(elektrik_kesinti)
	var kesinti_ek = preload("res://world3d/kesinti_ek3d.gd").new()   # v249 kesintide sönen trafik ışığı + el işaretiyle kavşak, fenerli balkonlar, BOĞAZDAŞ arıza aracı (kesinti_ek3d.gd ENABLED)
	add_child(kesinti_ek)
	kesinti_ek.setup(self, elektrik_kesinti)
	ek_etkilesim.append(kesinti_ek)
	var kesinti_esnaf = preload("res://world3d/kesinti_esnaf3d.gd").new()   # v267 gündüz kesintisinde esnaf kapı önünde, kahvede tüpte çay (kesinti_esnaf3d.gd ENABLED)
	add_child(kesinti_esnaf)
	kesinti_esnaf.setup(self)
	ek_etkilesim.append(kesinti_esnaf)
	var atm_kuyruk = preload("res://world3d/atm_kuyruk3d.gd").new()   # v247 banka ATM'si önünde kuyruk + tartışma / kart yuttu olayı (atm_kuyruk3d.gd ENABLED)
	add_child(atm_kuyruk)
	atm_kuyruk.setup(self)
	ek_etkilesim.append(atm_kuyruk)
	var atm_park = preload("res://world3d/atm_park3d.gd").new()   # v324 ATM önüne dörtlü yakıp park eden araç: seslen / uyarı / tutanak (atm_park3d.gd ENABLED)
	add_child(atm_park)
	atm_park.setup(self)
	ek_etkilesim.append(atm_park)
	var banka_kepenk = preload("res://world3d/banka_kepenk3d.gd").new()   # v309 banka kapısında kepenk, kapalı saatte iner (banka_kepenk3d.gd ENABLED)
	add_child(banka_kepenk)
	banka_kepenk.setup(self)
	var cuma_cikisi = preload("res://world3d/cuma_cikisi3d.gd").new()   # v248 Cuma öğlesi cami önü: kalabalık, seyyar tezgâhlar, ayakkabı sırası (cuma_cikisi3d.gd ENABLED)
	add_child(cuma_cikisi)
	cuma_cikisi.setup(self)
	ek_etkilesim.append(cuma_cikisi)
	var pazar_kahvalti = preload("res://world3d/pazar_kahvalti3d.gd").new()   # v282 hafta sonu sabahı kaldırıma taşan kahvaltı, sıra, garson (pazar_kahvalti3d.gd ENABLED)
	add_child(pazar_kahvalti)
	pazar_kahvalti.setup(self)
	ek_etkilesim.append(pazar_kahvalti)
	var camasir_dus = preload("res://world3d/camasir_dus3d.gd").new()   # v283 balkondan kaldırıma düşen çamaşır + seslenen teyze (camasir_dus3d.gd ENABLED)
	add_child(camasir_dus)
	camasir_dus.setup(self)
	ek_etkilesim.append(camasir_dus)
	var mangal = preload("res://world3d/mangal3d.gd").new()   # v250 hafta sonu park pikniği + Pazar balkon mangalı, köz dumanı (mangal3d.gd ENABLED)
	add_child(mangal)
	mangal.setup(self)
	ek_etkilesim.append(mangal)
	var piknik_cop = preload("res://world3d/piknik_cop3d.gd").new()   # v251 piknik sonrası park çöpü, taşan kutu, martılar, sabah çöpçüsü (piknik_cop3d.gd ENABLED)
	add_child(piknik_cop)
	piknik_cop.setup(self)
	ek_etkilesim.append(piknik_cop)
	var acik_saha = preload("res://world3d/acik_saha3d.gd").new()   # v255 açık halı saha / çim saha: çizgi, kale, çit, projektör, 5'e 5 maç (acik_saha3d.gd ENABLED)
	add_child(acik_saha)
	acik_saha.setup(self)
	ek_etkilesim.append(acik_saha)
	var dugun_konvoy = preload("res://world3d/dugun_konvoy3d.gd").new()   # v346 hafta sonu görünür düğün konvoyu trafikte (dugun_konvoy3d.gd ENABLED)
	add_child(dugun_konvoy)
	dugun_konvoy.setup(self)
	ek_etkilesim.append(dugun_konvoy)
	var hurdaci = preload("res://world3d/hurdaci3d.gd").new()   # v351 megafonlu hurdacı kamyoneti trafikte (hurdaci3d.gd ENABLED)
	add_child(hurdaci)
	hurdaci.setup(self)
	ek_etkilesim.append(hurdaci)
	var saygi = preload("res://world3d/saygi_durusu3d.gd").new()   # v356 10 Kasım 09.05 siren + bir dakika duran şehir (saygi_durusu3d.gd ENABLED)
	add_child(saygi)
	saygi.setup(self)
	var cop_kamyonu = preload("res://world3d/cop_kamyonu3d.gd").new()   # v347 gece görünür çöp kamyonu + görevliler (cop_kamyonu3d.gd ENABLED)
	add_child(cop_kamyonu)
	cop_kamyonu.setup(self)
	ek_etkilesim.append(cop_kamyonu)
	var kalabalik_ses = preload("res://world3d/kalabalik_ses3d.gd").new()   # v343 pazar yeri uğultusu + halı saha maç sesi ve gol tezahüratı (kalabalik_ses3d.gd ENABLED)
	add_child(kalabalik_ses)
	kalabalik_ses.setup(self, acik_saha)
	var yaprak_supur = preload("res://world3d/yaprak_supur3d.gd").new()   # v256 çöpçü sabah yaprak süpürür, süpürülen kaldırım temiz (yaprak_supur3d.gd ENABLED)
	add_child(yaprak_supur)
	yaprak_supur.setup(self)
	ek_etkilesim.append(yaprak_supur)
	var yaprak_ses = preload("res://world3d/yaprak_ses3d.gd").new()   # v320 yaprak üstünde adım hışırtısı + yığına basınca ses (yaprak_ses3d.gd ENABLED)
	add_child(yaprak_ses)
	yaprak_ses.setup(self)
	var apt_kapi = preload("res://world3d/apartman_kapi3d.gd").new()   # v237 apartman girişi: zil, kapıcı, ekmek poşeti, kargo, ilan (apartman_kapi3d.gd ENABLED)
	add_child(apt_kapi)
	apt_kapi.setup(self)
	ek_etkilesim.append(apt_kapi)
	var asansor_mahsur = preload("res://world3d/asansor_mahsur3d.gd").new()   # v259 kesintide asansörde mahsur kalanlar (asansor_mahsur3d.gd ENABLED)
	add_child(asansor_mahsur)
	asansor_mahsur.setup(self)
	ek_etkilesim.insert(ek_etkilesim.find(apt_kapi), asansor_mahsur)   # apartman kapısının E'sinden önce sorulur
	var kedi_cop = preload("res://world3d/kedi_cop3d.gd").new()   # v260 kedi konteynerden poşet çekip dağıtır (kedi_cop3d.gd ENABLED)
	add_child(kedi_cop)
	kedi_cop.setup(self)
	ek_etkilesim.append(kedi_cop)
	sokak_tipleri = preload("res://world3d/sokak_tipleri3d.gd").new()
	add_child(sokak_tipleri)
	sokak_tipleri.setup(self)
	okul_cikisi = preload("res://world3d/okul_cikisi3d.gd").new()
	add_child(okul_cikisi)
	okul_cikisi.setup(self)
	kurye_motor = preload("res://world3d/kurye_motor3d.gd").new()
	add_child(kurye_motor)
	kurye_motor.setup(self)
	gorev_kisi = preload("res://world3d/gorev_kisi3d.gd").new()   # v153 G1e yan görev kişileri sokakta (ENABLED)
	add_child(gorev_kisi)
	gorev_kisi.setup(self)
	atmo = preload("res://world3d/atmosphere3d.gd").new()   # v39 atmosfer ve ışık (ENABLED ile kapanır)
	add_child(atmo)
	atmo.setup(self)
	var golge_k = preload("res://world3d/golge_kalite3d.gd").new()   # v338 dinamik gölge kademeleri (golge_kalite3d.gd ENABLED)
	add_child(golge_k)
	golge_k.setup(self)
	gfx = preload("res://world3d/grafik_ek3d.gd").new()   # v171 vinyet/gren/hava perspektifi/SSIL/hacimsel sis (ENABLED ile kapanır)
	add_child(gfx)
	gfx.setup(self)
	var lens = preload("res://world3d/lens_parlama3d.gd").new()   # v226 güneş lens parlaması, derinlikle örtülür (lens_parlama3d.gd ENABLED)
	add_child(lens)
	lens.setup(self)
	var gok = preload("res://world3d/gokyuzu3d.gd").new()   # v184 bulutlu gökyüzü, yıldız, ay (gokyuzu3d.gd ENABLED)
	add_child(gok)
	gok.setup(self)
	var su2 = preload("res://world3d/su_kalite3d.gd").new()   # v258 su shader'ı ikinci kuşak: gök yansıması, güneş/ay yolu, köpük şeridi (su_kalite3d.gd ENABLED)
	add_child(su2)
	su2.setup(self)
	var ofis_isik = preload("res://world3d/ofis_isik3d.gd").new()   # v261 ofis katlarının akşam ışığı türe göre (ofis_isik3d.gd ENABLED)
	add_child(ofis_isik)
	ofis_isik.setup(self)
	var far_city = preload("res://world3d/far_city3d.gd").new()   # v45 H6a uzak şehir silueti (far_city3d.gd ENABLED)
	add_child(far_city)
	far_city.setup(self)
	var kuzey = preload("res://world3d/kuzey_sehir3d.gd").new()   # v123 H12 harita kuzeyinin ötesi: sahte uzak şehir (ENABLED)
	add_child(kuzey)
	kuzey.setup(self)
	var park_isik = preload("res://world3d/park_isik3d.gd").new()   # v124 U6b park etmiş araçlarda dörtlü / alarm ışığı (ENABLED)
	add_child(park_isik)
	park_isik.setup(self)
	var night_det = preload("res://world3d/night_detail3d.gd").new()   # v46 H8b vitrin ışığı, neon titremesi, simge aydınlatma (ENABLED)
	add_child(night_det)
	night_det.setup(self)
	var vitrin_ic = preload("res://world3d/vitrin_ic3d.gd").new()   # v374 yeme-içme vitrin camı + iç mekân eşleme (ENABLED)
	add_child(vitrin_ic)
	vitrin_ic.setup(self)
	kapalicarsi = preload("res://world3d/kapalicarsi_dis3d.gd").new()   # v393 Kapalıçarşı tonozları, kubbeleri, kapıları (ENABLED)
	add_child(kapalicarsi)
	kapalicarsi.setup(self)
	var kampus_cit = preload("res://world3d/kampus_cit3d.gd").new()   # v427 L2-a kampüs çitleri (ENABLED)
	add_child(kampus_cit)
	kampus_cit.setup(self)
	var lastik = preload("res://world3d/lastik_izi3d.gd").new()   # v398 A1-c lastik izi (ENABLED)
	add_child(lastik)
	lastik.setup(self)
	var cay_dis = preload("res://world3d/cay_bahcesi_dis3d.gd").new()   # v375 çay bahçesi dış görünümü (ENABLED)
	add_child(cay_dis)
	cay_dis.setup(self)
	var isik_konisi = preload("res://world3d/isik_konisi3d.gd").new()   # v199 gece lamba ışık konileri + araç far hüzmesi (isik_konisi3d.gd ENABLED)
	add_child(isik_konisi)
	isik_konisi.setup(self)
	var ayak_golge = preload("res://world3d/ayak_golge3d.gd").new()   # v215 karakterlerin ayak altı temas gölgesi (ayak_golge3d.gd ENABLED)
	add_child(ayak_golge)
	ayak_golge.setup(self)
	var arac_golge = preload("res://world3d/arac_golge3d.gd").new()   # v273 araç altı temas gölgesi (arac_golge3d.gd ENABLED)
	add_child(arac_golge)
	arac_golge.setup(self)
	var ocak = preload("res://world3d/ocak_dumani3d.gd").new()   # v212 ocakbaşı/ızgara davlumbaz bacası + duman (ocak_dumani3d.gd ENABLED)
	add_child(ocak)
	ocak.setup(self)
	var baca = preload("res://world3d/baca_dumani3d.gd").new()   # v204 çatı bacası dumanı (baca_dumani3d.gd ENABLED)
	add_child(baca)
	baca.setup(self)
	var trafik_far = preload("res://world3d/trafik_far3d.gd").new()   # v207 gece trafik araçlarının far hüzmesi + asfalt ışık havuzu (trafik_far3d.gd ENABLED)
	add_child(trafik_far)
	trafik_far.setup(self)
	var parilti = preload("res://world3d/lamba_parilti3d.gd").new()   # v231 gece lamba/trafik ışığı yıldız parıltısı (lamba_parilti3d.gd ENABLED)
	add_child(parilti)
	parilti.setup(self)
	var islak_yansima = preload("res://world3d/islak_yansima3d.gd").new()   # v222 ıslak asfaltta lamba/far/stop ışık şeritleri (islak_yansima3d.gd ENABLED)
	add_child(islak_yansima)
	islak_yansima.setup(self)
	var santiye = preload("res://world3d/santiye3d.gd").new()   # v210 kaldırıma taşan şantiye: iskele, malzeme, işçiler (santiye3d.gd ENABLED)
	add_child(santiye)
	santiye.setup(self)
	ek_etkilesim.append(santiye)
	var santiye_olay = preload("res://world3d/santiye_olay3d.gd").new()   # v217 şantiye olayları: sabah gürültüsü, beton mikseri, düşen sıva, kumda kedi (santiye_olay3d.gd ENABLED)
	add_child(santiye_olay)
	santiye_olay.setup(self, santiye)
	ek_etkilesim.insert(ek_etkilesim.size() - 1, santiye_olay)   # şantiyenin genel menüsünden önce sorulur
	var cocuk_oyun = preload("res://world3d/cocuk_oyun3d.gd").new()   # v257 şantiye kumunda ve yaprak yığınında oynayan çocuklar (cocuk_oyun3d.gd ENABLED)
	add_child(cocuk_oyun)
	cocuk_oyun.setup(self, santiye)
	ek_etkilesim.insert(ek_etkilesim.size() - 1, cocuk_oyun)
	var eskici = preload("res://world3d/eskici3d.gd").new()   # v211 el arabalı eskici + balkondan seslenen teyze (eskici3d.gd ENABLED)
	add_child(eskici)
	eskici.setup(self)
	ek_etkilesim.append(eskici)
	var sepet = preload("res://world3d/sepet3d.gd").new()   # v213 balkondan sepet sarkıtan teyze + bakkal çırağı (sepet3d.gd ENABLED)
	add_child(sepet)
	sepet.setup(self)
	ek_etkilesim.append(sepet)
	var postaci = preload("res://world3d/postaci3d.gd").new()   # v214 kapı kapı dolaşan postacı (postaci3d.gd ENABLED)
	add_child(postaci)
	postaci.setup(self)
	ek_etkilesim.append(postaci)
	var kapici_tur = preload("res://world3d/kapici_tur3d.gd").new()   # v348 sabah 06-07 kapıcının görünür ekmek turu (kapici_tur3d.gd ENABLED)
	add_child(kapici_tur)
	kapici_tur.setup(self)
	ek_etkilesim.append(kapici_tur)
	var mahalle = preload("res://world3d/mahalle_tipleri3d.gd").new()   # v216 koşucu, bebek arabalı, köpekli genç, yaşlı çift, beyaz yaka, fotoğrafçı (mahalle_tipleri3d.gd ENABLED)
	add_child(mahalle)
	mahalle.setup(self)
	ek_etkilesim.append(mahalle)
	var mola = preload("res://world3d/sahil_mola3d.gd").new()   # v298 rıhtım bankında simit-çay molası + martı (sahil_mola3d.gd ENABLED)
	add_child(mola)
	mola.setup(self)
	ek_etkilesim.append(mola)
	var leke = preload("res://world3d/uniforma_leke3d.gd").new()   # v307 üniforma lekesi: güvercin pisliği / halı tozu, çeşme + çamaşırhane (uniforma_leke3d.gd ENABLED)
	add_child(leke)
	leke.setup(self)
	uniforma_leke = leke
	var uni_tepki = preload("res://world3d/uniforma_tepki3d.gd").new()   # v363 üniforma hâlinin amir/esnaf tepkisi (uniforma_tepki3d.gd ENABLED)
	add_child(uni_tepki)
	uni_tepki.setup(self)
	var arac_yip = preload("res://world3d/arac_yipranma3d.gd").new()   # v364 zabıta aracının yıpranması + sanayi bakımı (arac_yipranma3d.gd ENABLED)
	add_child(arac_yip)
	arac_yip.setup(self)
	var guv = preload("res://world3d/meydan_guvercin3d.gd").new()   # v299 meydanlarda güvercin sürüsü + yemci teyze (meydan_guvercin3d.gd ENABLED)
	add_child(guv)
	guv.setup(self)
	ek_etkilesim.append(guv)
	var mama = preload("res://world3d/mama_kabi3d.gd").new()   # v302 boş kedi mama kabını doldurma (mama_kabi3d.gd ENABLED)
	add_child(mama)
	mama.setup(self)
	mama_kabi = mama
	ek_etkilesim.append(mama)
	var otomat = preload("res://world3d/mama_otomati3d.gd").new()   # v313 park kenarında belediye mama otomatı: şişe at, mama çıksın (mama_otomati3d.gd ENABLED)
	add_child(otomat)
	otomat.setup(self)
	ek_etkilesim.append(otomat)
	var led = preload("res://world3d/led_ekran3d.gd").new()   # v209 kavşaklarda kayan yazılı belediye LED ekranı (led_ekran3d.gd ENABLED)
	add_child(led)
	led.setup(self)
	var ritim = preload("res://world3d/sehir_ritmi3d.gd").new()   # v200 D10 şehir ritmi: okul zili, fırın kuyruğu, kepenk, çöp kamyonu, düğün konvoyu (sehir_ritmi3d.gd ENABLED)
	add_child(ritim)
	ritim.setup(self)
	seyir3d = preload("res://world3d/seyir3d.gd").new()   # v58 H6c tepelerde seyir terasları (seyir3d.gd ENABLED)
	add_child(seyir3d)
	seyir3d.setup(self)
	tram3d = preload("res://world3d/tramvay3d.gd").new()   # v107 ACİL eklemli T1 gövdesi, kurpta kıvrılır (ENABLED)
	add_child(tram3d)
	tram3d.setup(self)
	var rails = preload("res://world3d/ray3d.gd").new()   # v107 ACİL raylar hat eğrisini izler (ENABLED)
	add_child(rails)
	rails.setup(self)
	var tram_det = preload("res://world3d/tram_kapi3d.gd").new()   # v62 U1b T1 yolcu siluetleri ve açılan kapılar (ENABLED)
	add_child(tram_det)
	tram_det.setup(self)
	var mb_det = preload("res://world3d/metrobus_kapi3d.gd").new()   # v83 U4c metrobüs yolcuları, açılan kapılar, peron kalabalığı (ENABLED)
	add_child(mb_det)
	mb_det.setup(self)
	var bus_det = preload("res://world3d/otobus_kapi3d.gd").new()   # v89 U4c-e cadde otobüsü yolcuları, açılan kapılar, inenler (ENABLED)
	add_child(bus_det)
	bus_det.setup(self)
	metro_giris = preload("res://world3d/metro_giris3d.gd").new()   # v63 U2 metro/Marmaray girişleri + tünel ekranı (ENABLED)
	add_child(metro_giris)
	metro_giris.setup(self)
	vapur3d = preload("res://world3d/vapur3d.gd").new()   # v64 U3 vapur iskeleleri, güverte, martılar (ENABLED)
	add_child(vapur3d)
	vapur3d.setup(self)
	vapur_salon = preload("res://world3d/vapur_salon3d.gd").new()   # v71 U3e vapur salonu (ENABLED; VH.SALON)
	add_child(vapur_salon)
	vapur_salon.setup(self)
	bakis = preload("res://world3d/bakis3d.gd").new()   # v105 Ö0 1. kişi / sinematik bakış (ENABLED; C tuşu)
	add_child(bakis)
	bakis.setup(self)
	hayalet = preload("res://world3d/hayalet3d.gd").new()   # v168 P6 hayalet / gezgin modu (ENABLED; F7)
	add_child(hayalet)
	hayalet.setup(self)
	odak = preload("res://world3d/odak3d.gd").new()   # v122 Ö7 sağ tık basılı: omuz üstü odak + hedef vurgusu (ENABLED)
	add_child(odak)
	odak.setup(self)
	dolmus_ici = preload("res://world3d/dolmus_ici3d.gd").new()   # v94 Ö2 dolmuşun içi, içeriden kamera (ENABLED)
	add_child(dolmus_ici)
	dolmus_ici.setup(self)
	otobus_ici = preload("res://world3d/otobus_ici3d.gd").new()   # v95 Ö2b cadde otobüsünün içi (ENABLED)
	add_child(otobus_ici)
	otobus_ici.setup(self)
	metrobus_ici = preload("res://world3d/metrobus_ici3d.gd").new()   # v106 Ö2c körüklü metrobüsün içi (ENABLED)
	add_child(metrobus_ici)
	metrobus_ici.setup(self)
	tram_ici = preload("res://world3d/tramvay_ici3d.gd").new()   # v140 F1b-2f T1 tramvayının içi (ENABLED)
	add_child(tram_ici)
	tram_ici.setup(self)
	taksi_ici = preload("res://world3d/taksi_ici3d.gd").new()   # v108 Ö2c taksinin içi, arka koltuk kamerası (ENABLED)
	add_child(taksi_ici)
	taksi_ici.setup(self)
	guvercin = preload("res://world3d/guvercin3d.gd").new()   # v72 U3f cami/meydan güvercinleri + yemci (ENABLED)
	add_child(guvercin)
	guvercin.setup(self)
	eminonu = preload("res://world3d/eminonu3d.gd").new()   # v73 U3g Mısır Çarşısı binası + balık-ekmek tekneleri (ENABLED)
	add_child(eminonu)
	eminonu.setup(self)
	carsi = preload("res://world3d/carsi_ici3d.gd").new()   # v75 U3i Mısır Çarşısı içi (ENABLED; eminonu'dan sonra)
	add_child(carsi)
	carsi.setup(self)
	mekan = preload("res://world3d/ic_sablon/ic_temel3d.gd").new()   # v146 İ1 girilebilir mekânlar (ENABLED) + v147 İ2 çay bahçesi (BAHCE_ENABLED) + v178 D0 iç mekân tabanı: banka... (IC_ENABLED)
	add_child(mekan)
	mekan.setup(self)
	var halic_metro = preload("res://world3d/halic_metro3d.gd").new()   # v81 U3m Haliç Metro Köprüsü (ENABLED)
	add_child(halic_metro)
	halic_metro.setup(self)
	beam = _make_beam(Color(1.0, 0.84, 0.3, 0.35))
	ihbar_beam = _make_beam(Color(0.95, 0.5, 0.2, 0.35))
	_build_rain()


# ---------- yapı yardımcıları ----------
# v210: ek sistemlerin E tuşu ve HUD istemi (sırayla; ilk yanıt veren kazanır).
func ek_e() -> bool:
	for e in ek_etkilesim:
		if e != null and e.key_e():
			return true
	return false


func ek_prompt() -> Dictionary:
	for e in ek_etkilesim:
		if e == null:
			continue
		var d: Dictionary = e.hud_prompt()
		if not d.is_empty():
			return d
	return {}


func _mat(c: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.8
	return m


func _capsule(r: float, h: float) -> CapsuleMesh:
	var cm: CapsuleMesh = CapsuleMesh.new()
	cm.radius = r
	cm.height = h
	return cm


func _sphere(r: float) -> SphereMesh:
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	return sm


func _unit_box() -> BoxMesh:
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3.ONE
	return bm


func _part(parent: Node3D, mesh: Mesh, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = _mat(c)
	parent.add_child(mi)
	return mi


func _box_mesh(s: Vector3) -> BoxMesh:
	var bm: BoxMesh = BoxMesh.new()
	bm.size = s
	return bm


func _make_mm(mesh: Mesh, count: int) -> MultiMeshInstance3D:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = count
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.8
	mmi.material_override = m
	add_child(mmi)
	return mmi


func _build_vehicle_meshes() -> void:
	veh_mat = ShaderMaterial.new()
	veh_mat.shader = preload("res://world3d/vehicle.gdshader")
	var meshes: Dictionary = {"car": VM.sedan(), "classic": VM.sedan(false, true), "taxi": VM.sedan(true),
		"dolmus": VM.dolmus(), "bus": VM.bus(), "tram": VM.tram(false), "nostalji": VM.tram(true), "vapur": VM.ferry(), "araba_vapur": VM.car_ferry(), "metrobus": VM.metrobus(), "halic_vapur": HV.mesh()}
	meshes.merge(AC.meshes())
	for k in VEH_KINDS:
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = meshes[k]
		mm.instance_count = 0
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = veh_mat
		add_child(mmi)
		veh_mms[k] = mmi


func _build_item_meshes() -> void:
	for mesh in PM.all():
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = veh_mat
		add_child(mmi)
		item_mms.append(mmi)


# Yayalar: kutulu insan modeli + yürüme shader'ı, kişi başı renk INSTANCE_CUSTOM ile.
func _make_people_mm(mesh: Mesh) -> MultiMeshInstance3D:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 0
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = preload("res://world3d/people.gdshader")
	mmi.material_override = sm
	add_child(mmi)
	return mmi


func _make_beam(c: Color) -> MeshInstance3D:
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 1.1
	cm.bottom_radius = 1.1
	cm.height = 90.0
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = m
	mi.visible = false
	add_child(mi)
	return mi


func _build_env() -> void:
	var we: WorldEnvironment = WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky: Sky = Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.0035
	env.fog_light_color = Color(0.72, 0.78, 0.86)
	env.glow_enabled = true
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 140.0
	add_child(sun)


func _build_player() -> void:
	if player_root:
		player_root.queue_free()
	player_root = Node3D.new()
	player_body = null
	add_child(player_root)
	_build_scooter()
	_hero = Game.hero_sprite
	var cfg: Array = HEROES.get(_hero, HEROES["zabita"])
	var uni: Color = cfg[0]
	var kn: Node3D = _kahraman.kur(_hero, player_root)     # v159: Emre/Salih/Elif/Yusuf kendi modeli
	if kn != null:
		player_body = kn
		body_mat = null
		return
	# Gerçek 3D model varsa onu kullan (Hunyuan3D'den, art/models/<kahraman>.glb); yoksa basit parçalı model.
	var model_path: String = "res://art/models/%s.glb" % ("zabita" if _hero == "" else _hero)
	if not ResourceLoader.exists(model_path):
		model_path = "res://art/models/zabita.glb"
	if ResourceLoader.exists(model_path):
		var ps: PackedScene = load(model_path)
		var inst: Node3D = ps.instantiate()
		inst.scale = Vector3.ONE * MODEL_SCALE        # modelin boyu 1.15 birim → 1.8 m
		inst.rotation.y = PI                          # model +Z'ye bakıyor, oyunda ileri -Z
		player_body = inst
		player_root.add_child(inst)
		_apply_walk_shader(inst)
		return
	_part(player_root, _box_mesh(Vector3(0.16, 0.85, 0.2)), Vector3(-0.12, 0.43, 0.0), Color(0.1, 0.1, 0.12))   # bacaklar
	_part(player_root, _box_mesh(Vector3(0.16, 0.85, 0.2)), Vector3(0.12, 0.43, 0.0), Color(0.1, 0.1, 0.12))
	_part(player_root, _capsule(0.27, 0.95), Vector3(0.0, 1.22, 0.0), uni)                                       # gövde
	_part(player_root, _box_mesh(Vector3(0.1, 0.1, 0.03)), Vector3(0.12, 1.4, -0.27), Color(0.95, 0.78, 0.2))   # rozet
	_part(player_root, _sphere(0.18), Vector3(0.0, 1.82, 0.0), Color(0.88, 0.7, 0.54))                          # baş
	if bool(cfg[1]):
		var cap: CylinderMesh = CylinderMesh.new()
		cap.top_radius = 0.19
		cap.bottom_radius = 0.2
		cap.height = 0.12
		_part(player_root, cap, Vector3(0.0, 1.97, 0.0), uni * 0.7)
		_part(player_root, _box_mesh(Vector3(0.3, 0.03, 0.14)), Vector3(0.0, 1.93, -0.2), uni * 0.6)              # siper
	else:
		_part(player_root, _sphere(0.19), Vector3(0.0, 1.88, 0.03), cfg[2])                                     # saç
	if _hero == "elif":
		_part(player_root, _box_mesh(Vector3(0.1, 0.3, 0.1)), Vector3(0.0, 1.72, 0.2), cfg[2])                   # at kuyruğu


# Modelin kendi dokularını yürüme shader'ına aktar (bacak/kol köşeleri shader'da sallanır).
func _apply_walk_shader(root: Node) -> void:
	body_mat = null
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		var src: BaseMaterial3D = mi.get_active_material(0) as BaseMaterial3D
		if src == null:
			continue
		var sm: ShaderMaterial = ShaderMaterial.new()
		sm.shader = preload("res://world3d/body_walk.gdshader")
		sm.set_shader_parameter("albedo_tex", src.albedo_texture)
		sm.set_shader_parameter("normal_tex", src.normal_texture)
		sm.set_shader_parameter("mr_tex", src.roughness_texture)
		mi.material_override = sm
		body_mat = sm


# Kiralık scooter: deste, gidon, iki tekerlek (Martaş/BinBen yeşili).
func _build_scooter() -> void:
	scooter = Node3D.new()
	player_root.add_child(scooter)
	var green: Color = Color(0.15, 0.7, 0.4)
	_part(scooter, _box_mesh(Vector3(0.18, 0.06, 0.95)), Vector3(0.0, 0.14, 0.0), green)
	_part(scooter, _box_mesh(Vector3(0.05, 1.0, 0.05)), Vector3(0.0, 0.62, -0.44), Color(0.2, 0.2, 0.22))
	_part(scooter, _box_mesh(Vector3(0.55, 0.04, 0.04)), Vector3(0.0, 1.1, -0.44), Color(0.1, 0.1, 0.1))
	for z in [-0.42, 0.42]:
		var w: CylinderMesh = CylinderMesh.new()
		w.top_radius = 0.11
		w.bottom_radius = 0.11
		w.height = 0.06
		var wm: MeshInstance3D = _part(scooter, w, Vector3(0.0, 0.11, z), Color(0.06, 0.06, 0.06))
		wm.rotation.z = PI / 2.0
	scooter.visible = false


func _build_car() -> void:
	car_root = Node3D.new()
	add_child(car_root)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = VM.pickup()
	mi.material_override = veh_mat.duplicate()      # v400: oyuncu aracının kendi kopyası (hasar yalnız ona)
	car_mat = mi.material_override as ShaderMaterial
	car_root.add_child(mi)
	_part(car_root, _box_mesh(Vector3(1.3, 0.12, 0.3)), Vector3(0.0, 1.72, -0.6), Color(0.15, 0.15, 0.17))   # lamba tabanı
	car_light = _part(car_root, _box_mesh(Vector3(1.2, 0.14, 0.26)), Vector3(0.0, 1.84, -0.6), Color(1.0, 0.5, 0.1))
	var lm: StandardMaterial3D = car_light.material_override
	lm.emission_enabled = true
	car_beam = SpotLight3D.new()
	car_beam.position = Vector3(0.0, 0.9, -2.5)
	car_beam.rotation.x = -0.12               # hafif yere doğru
	car_beam.spot_range = 28.0
	car_beam.spot_angle = 38.0
	car_beam.light_energy = 0.0
	car_beam.light_color = Color(1.0, 0.95, 0.82)
	car_root.add_child(car_beam)


func _build_rain() -> void:
	rain = CPUParticles3D.new()
	rain.amount = 1500
	rain.lifetime = 1.0
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(30.0, 1.0, 30.0)
	rain.direction = Vector3(0.05, -1.0, 0.0)
	rain.spread = 3.0
	rain.initial_velocity_min = 22.0
	rain.initial_velocity_max = 26.0
	rain.gravity = Vector3(0.0, -9.8, 0.0)
	var drop: BoxMesh = _box_mesh(Vector3(0.02, 0.45, 0.02))
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(0.75, 0.82, 0.95, 0.45)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.material = m
	rain.mesh = drop
	rain.emitting = false
	add_child(rain)


# ---------- girdi ----------
var cam_dist: float = 6.5                 # fare tekerleğiyle 3-14 m
var mouse_k: float = 1.0                  # fare hassasiyeti (ui/settings.gd)
var car_cam_mode: int = 0                 # araç kamerası: 0 = arkadan, 1 = kaput üstü


# V tuşu: araç kamera modunu değiştir; yeni modun adını döndürür.
func cycle_car_cam() -> String:
	car_cam_mode = (car_cam_mode + 1) % 2
	_cam_snap = true
	return "Kaput kamerası" if car_cam_mode == 1 else "Arka kamera"


func zoom(d: float) -> void:
	cam_dist = clampf(cam_dist + d, 3.0, 14.0)


func look(rel: Vector2) -> void:
	yaw -= rel.x * 0.0035 * mouse_k
	pitch = clampf(pitch + rel.y * 0.003 * mouse_k, PITCH_MIN, 1.3)   # v387: yukarı bakış (eski alt sınır 0.05)


# Kamerayı oyuncunun etrafındaki en açık yöne çevir (başlangıçta duvara bakmasın).
func face_open(p: Vector2) -> void:
	var best: Vector2 = Vector2(0, -1)
	var best_n: int = -1
	for a in 8:
		var d: Vector2 = Vector2.from_angle(float(a) * TAU / 8.0)
		var n: int = 0
		for k in range(1, 7):
			if Game.is_land(p + d * 48.0 * float(k)):
				n += 1
			else:
				break
		if n > best_n:
			best_n = n
			best = d
	yaw = yaw_of(best)
	_clock = 0.0


func region_changed() -> void:
	_veh_kind.clear()
	city.rebuild()
	landmarks.rebuild()
	if shop_signs != null:
		shop_signs.reset()
	if pazar3d != null:
		pazar3d.reset()
	if seyir3d != null:
		seyir3d.rebuild()


# ---------- her kare ----------
func _process(delta: float) -> void:
	if main == null:
		return
	_clock += delta
	var ppx: Vector2 = main.player.position
	city.focus_px = ppx
	if hayalet != null and hayalet.on:
		city.focus_px = hayalet.focus_px()       # v168: şehir parçaları hayalet kameranın çevresinde yüklenir
	main.traffic.lod_fp = city.focus_px          # v461 trafik LOD odağı
	if Game.hero_sprite != _hero:
		_build_player()
	_update_daylight()
	_update_player(delta)
	_update_car()
	_update_camera(delta)
	_update_npcs()
	_update_vehicles()
	_update_items()
	_sign_t -= delta
	if _sign_t <= 0.0:
		_sign_t = 0.4
		_update_signs()
	_update_bubbles()
	_update_beams()
	rain.emitting = bool(main.weather.raining) and not (mekan != null and mekan.inside and not bool(mekan.acik_hava)) and not (kapalicarsi != null and kapalicarsi.cati_altinda(main.player.position))   # v146: içeride yağmur yok (v147: çay bahçesinde yağar)   # v407 tonoz altı
	rain.global_position = cam.global_position + Vector3(0.0, 16.0, 0.0)


func _update_daylight() -> void:
	var h: float = Game.hour()
	var elev: float = sin((h - 6.0) / 12.0 * PI)          # 6:00 doğar, 12:00 tepede, 18:00 batar
	var day: float = clampf(elev * 2.5, 0.0, 1.0)
	sun.rotation = Vector3(-deg_to_rad(maxf(elev * 65.0, 8.0)), deg_to_rad(-40.0 + (h - 6.0) * 10.0), 0.0)
	sun.light_energy = lerpf(0.12, 1.15, day)
	preload("res://world3d/balkon_golge3d.gd").zemin_isik(day)     # v308 kaldırım tente gölgesi gece zayıflar
	sun.light_color = Color(1.0, 0.92, 0.82).lerp(Color(0.55, 0.62, 0.9), 1.0 - day)
	sky_mat.sky_top_color = Color(0.06, 0.08, 0.16).lerp(Color(0.3, 0.52, 0.82), day)
	sky_mat.sky_horizon_color = Color(0.12, 0.13, 0.22).lerp(Color(0.72, 0.8, 0.88), day)
	if h > 17.0 and h < 20.0:
		sky_mat.sky_horizon_color = sky_mat.sky_horizon_color.lerp(Color(1.0, 0.6, 0.35), 0.5)
	env.ambient_light_energy = lerpf(0.35, 0.85, day)
	env.fog_light_color = Color(0.1, 0.12, 0.2).lerp(Color(0.72, 0.78, 0.86), day)
	city.material.set_shader_parameter("night", 1.0 - day)
	veh_mat.set_shader_parameter("night", 1.0 - day)
	if car_mat != null:
		car_mat.set_shader_parameter("night", 1.0 - day)
		car_mat.set_shader_parameter("hasar", float(main.car.hasar))
	night_k = 1.0 - day
	preload("res://world3d/cami_cevre3d.gd").guncelle(1.0 - day, Vector3(main.player.position.x / 8.0, 0.0, main.player.position.y / 8.0))   # v404 avlu güvercinleri
	if atmo != null:
		atmo.update(h, elev, day)
	if gfx != null:
		gfx.update(h, elev, day)


func _update_player(delta: float) -> void:
	var driving: bool = bool(main.car.driving)
	player_root.visible = not driving and not bool(main.tram.riding) and not bool(main.dolmus.riding) and not bool(main.otobus.riding) and not bool(main.metrobus.riding) and not bool(main.taksi.riding) and not (mekan != null and mekan.masa != null and mekan.masa.gizle())     # v149 mekânda oturan zabıta ayrı model; v108 takside; v55: tramvayda, v65 dolmuşta, v80 metrobüste oyuncu görünmez
	var ppx: Vector2 = main.player.position
	var moving: bool = main.last_move.length() > 0.01
	var running: bool = Input.is_key_pressed(KEY_SHIFT)
	var freq: float = 13.0 if running else 9.0
	var bob: float = absf(sin(_walk_phase)) * (0.06 if running else 0.03) if moving else 0.0
	var riding: bool = bool(main.on_scooter)
	scooter.visible = riding and not preload("res://world/scooter_agi.gd").ENABLED   # v93: yeni scooter modeli scooter3d.gd
	if riding:
		bob = 0.12                              # scooter destesinin üstünde dur, zıplama yok
		moving = false
	player_root.position = p3(ppx, bob)
	if carsi != null and carsi.inside:
		player_root.position.y = float(carsi.floor_y) + bob    # v75: çarşı içi döşemesi
	if mekan != null and mekan.inside:
		player_root.position.y = float(mekan.floor_y) + bob    # v146: mekân içi (yer altı hücresi)
	player_root.position.y += float(main.metrobus.plat_y())    # v80: metrobüs peronu zeminden 35 cm yüksek
	player_root.position.y += float(main.ust_gecit.lift())     # v87: üst geçit merdiveni / döşemesi
	player_root.position.y += float(main.oturma.y_fark())      # v419 E3: bankta oturunca kalça oturağa iner
	player_root.position.y = float(main.hareket.kot(player_root.position.y, delta))   # v433 E5: zıplama / düşme
	if player_body:
		# iskelet gelene kadar basit yürüme hissi: öne eğilme + yana salınım
		var lean: float = ((0.1 if running else 0.03) if moving else 0.0) + float(main.hareket.egim())   # v433 sendeleme
		player_body.rotation.x = lerpf(player_body.rotation.x, lean, clampf(delta * 8.0, 0.0, 1.0))
		# adım: faz ilerler, salınım genliği yürürken 0.45, koşarken 0.75 rad; durunca yavaşça sıfırlanır
		if moving:
			_walk_phase += delta * freq * 1.5          # ~4 adım/sn yürürken (3.2 m/s, 0.75 m adım)
		var target_amp: float = (0.75 if running else 0.45) if moving else 0.0
		_swing = lerpf(_swing, sin(_walk_phase) * target_amp, clampf(delta * 12.0, 0.0, 1.0))
		if body_mat:
			body_mat.set_shader_parameter("swing", _swing)
		_kahraman.adim(delta, moving, running)
	var hd: Vector2 = main.heading
	if hd.length() > 0.01:
		player_root.rotation.y = lerp_angle(player_root.rotation.y, yaw_of(hd), clampf(delta * 12.0, 0.0, 1.0))
	# v118 Ö5c: scooter virajda içe yatar, kaldırımda sarsılır, düşünce devrilir (world/scooter_surus.gd)
	var ssr = main.scooter_surus
	var want_roll: float = -float(ssr.lean) if riding and ssr.ENABLED else 0.0
	player_root.rotation.z = lerpf(player_root.rotation.z, want_roll, clampf(delta * 12.0, 0.0, 1.0))
	if riding and ssr.ENABLED:
		player_root.position.y += float(ssr.bump)
	if vapur3d != null:
		vapur3d.place_player(player_root)      # v64: vapurdayken kıç güvertesinde


func _update_car() -> void:
	var cp: Vector2 = main.car.position
	car_root.position = p3(cp, float(main.vapur.car_lift()))     # v68: araba vapurunda güverte yüksekliği
	car_root.rotation.y = -float(main.car.rotation)
	car_root.rotation.x = TR.pitch(car_root.position, car_root.rotation.y, 1.9)   # v56: yokuşta burun kalkar
	var blink: bool = int(_clock * 4.0) % 2 == 0
	var lm: StandardMaterial3D = car_light.material_override
	var lc: Color = Color(1.0, 0.5, 0.1) if blink else Color(0.15, 0.35, 1.0)    # turuncu-mavi tepe lambası
	lm.albedo_color = lc
	lm.emission = lc
	lm.emission_energy_multiplier = 2.0 if main.car.driving else 0.0
	car_beam.light_energy = 3.0 * night_k if main.car.driving else 0.0


func _update_camera(delta: float) -> void:
	var driving: bool = bool(main.car.driving)
	var target: Vector3 = player_root.position + Vector3(0.0, 1.5, 0.0)
	var dist: float = cam_dist
	# hız hissi: araç hızlandıkça görüş açısı 70'ten 82'ye açılır
	var spd_k: float = 0.0
	if driving:
		spd_k = clampf(float(main.car.speed) / 240.0, 0.0, 1.0)
	cam.fov = lerpf(cam.fov, 70.0 + 12.0 * spd_k, clampf(delta * 3.0, 0.0, 1.0))
	if hayalet != null and hayalet.on:
		hayalet.camera(cam, delta)             # v168 P6: serbest uçuş (F7)
		return
	if mekan != null and mekan.get("sahne") != null and mekan.sahne.cam_on(mekan):
		mekan.sahne.camera(mekan, cam, delta)  # v161 G3: mekân içi konuşmada omuz üstü kamera
		return
	if gorev_kisi != null and gorev_kisi.cam_on():
		gorev_kisi.camera(cam, delta)          # v160 G2: görev konuşmasında omuz üstü sahne kamerası
		return
	if odak != null and odak.cam_on():
		odak.camera(cam, delta)                # v122 Ö7: sağ tık basılı, omuz üstü odak
		return
	if bakis != null and bakis.cam_on():
		bakis.camera(cam, delta)               # v105: 1. kişi / sinematik (yolculukta kendi kameraları önce gelir)
		return
	if driving and car_cam_mode == 1:
		_hood_camera(delta)
		return
	if dolmus_ici != null and dolmus_ici.cam_on():
		dolmus_ici.camera(cam)                 # v94: dolmuşta koltuktan bakış
		_cam_snap = true                       # inince kamera oyuncunun arkasına doğrudan otursun
		return
	if otobus_ici != null and otobus_ici.cam_on():
		otobus_ici.camera(cam)                 # v95: otobüste ayakta, kayışa tutunmuş bakış
		_cam_snap = true
		return
	if metrobus_ici != null and metrobus_ici.cam_on():
		metrobus_ici.camera(cam)               # v106: metrobüste ayakta, direğe tutunmuş bakış
		_cam_snap = true
		return
	if tram_ici != null and tram_ici.cam_on():
		tram_ici.camera(cam)                   # v140: tramvayda ayakta, tavan borusuna tutunmuş bakış
		_cam_snap = true
		return
	if taksi_ici != null and taksi_ici.cam_on():
		taksi_ici.camera(cam)                  # v108: takside arka sağ koltuk
		_cam_snap = true
		return
	if driving:
		target = car_root.position + Vector3(0.0, 1.6, 0.0)
		dist = cam_dist + 3.5
		# araç sürerken kamera yavaşça aracın arkasına döner
		yaw = lerp_angle(yaw, -float(main.car.rotation), clampf(delta * 2.5, 0.0, 1.0))
	var dir: Vector3 = Basis(Vector3.UP, yaw) * (Basis(Vector3.RIGHT, -maxf(pitch, 0.05)) * Vector3(0.0, 0.0, 1.0))
	# kamera binanın içine girmesin: hedeften dışa doğru örnekle
	var use: float = dist
	for i in range(1, 11):
		var f: float = float(i) / 10.0
		var q: Vector3 = target + dir * dist * f
		var hq: float = city.top_at_px(Vector2(q.x * PX_PER_M, q.z * PX_PER_M))   # v56: tepe + bina
		if hq > q.y - 0.3:
			use = maxf(1.2, dist * f - 0.8)
			break
	var pos: Vector3 = target + dir * use
	var bak: Vector3 = target + Vector3.UP * (dist * tan(maxf(0.0, 0.05 - pitch) * 1.6))   # v387 yukarı bakış
	if kapalicarsi != null:
		pos = kapalicarsi.cam_fix(pos, target)   # v393: çarşı sokağında kamera tonozun altında
	if carsi != null and carsi.inside:
		pos = carsi.cam_fix(target + dir * dist, target)   # v75: kamera çarşı koridorunda, tonozun altında
	if mekan != null and mekan.inside:
		pos = mekan.cam_fix(target + dir * dist, target)   # v146: kamera mekân odasının içinde
	if (carsi != null and carsi.inside) or (mekan != null and mekan.inside):
		if _cam_snap:
			cam.global_position = pos
			_cam_snap = false
		else:
			cam.global_position = cam.global_position.lerp(pos, clampf(delta * 12.0, 0.0, 1.0))
		if cam.global_position.distance_to(target) > 0.2:
			cam.look_at(bak, Vector3.UP)
		return
	if vapur_salon != null and vapur_salon.inside():
		pos = vapur_salon.cam_fix(pos)        # v71: salonun içinde kal, gecikmesiz (vapur hızla gidiyor)
		cam.global_position = pos
		if pos.distance_to(target) > 0.2:
			cam.look_at(bak, Vector3.UP)
		return
	pos = main.ust_gecit.cam_fix(pos, target)   # v87: üst geçitte kamera çatının altında
	if _clock < 0.2 or _cam_snap:
		cam.global_position = pos             # ilk karede / mod değişiminde doğrudan yerine otur
		_cam_snap = false
	else:
		cam.global_position = cam.global_position.lerp(pos, clampf(delta * 10.0, 0.0, 1.0))
	if cam.global_position.distance_to(target) > 0.2:
		cam.look_at(bak, Vector3.UP)


var _cam_snap: bool = false
var seyir3d = null                    # v58 seyir terasları
var metro_giris = null                # v63 yer altı hat girişleri (main._open_transit ride() çağırır)
var tram3d = null                     # v107 eklemli T1 (world3d/tramvay3d.gd; hide_v iç mekân kancası)
var vapur3d = null                    # v64 vapur iskeleleri + güverte (oyuncuyu güverteye koyar)
var eminonu = null                    # v73 Eminönü (v75: tekneye E ile sipariş, çarşı tabanı)
var kapalicarsi = null                # v393 Kapalıçarşı dış yapı + tonoz altı kamera
var mekan = null                      # v146 İ1 mekân içleri (kahvehane, lokanta, ocakbaşı, börekçi)
var carsi = null                      # v75 Mısır Çarşısı içi (içerideyken kamera/zemin/yürünür alan)
var guvercin = null                   # v72 güvercin sürüleri (v74: main E ile yem al / at)
var tram_ici = null                   # v140 F1b-2f tramvay içi (otobus_ici ile aynı kancalar; gövde tramvay3d.hide_v)
var taksi_ici = null                 # v108 taksi içi (dolmus_ici ile aynı kancalar; gövde BiTaksim düğümü)
var metrobus_ici = null               # v106 metrobüs içi (otobus_ici ile aynı kancalar)
var otobus_ici = null                 # v95 otobüs içi (dolmus_ici ile aynı kancalar)
var gorev_kisi = null                 # v160 G2: görev kişileri + sahne kamerası (world3d/gorev_kisi3d.gd)
var odak = null                       # v122 Ö7 odak/nişan bakışı (world3d/odak3d.gd)
var hayalet = null                    # v168 P6 serbest uçuş kamerası (F7)
var bakis = null                      # v105 bakış açısı: 3. kişi / 1. kişi / sinematik (C)
var dolmus_ici = null                 # v94 dolmuş içi (içeriden kamerada gövdeyi gizler, kamerayı koltuğa koyar)
var vapur_salon = null                # v71 vapur salonu (içerideyken gövdeyi gizler, kamerayı içeride tutar)


# Kaput üstü kamera: aracın ön camının biraz üstünden, aracın baktığı yöne.
func _hood_camera(delta: float) -> void:
	var rot: float = -float(main.car.rotation)
	yaw = lerp_angle(yaw, rot, clampf(delta * 6.0, 0.0, 1.0))   # araçtan inince kamera arkada kalsın
	var fwd: Vector3 = Basis(Vector3.UP, rot) * Vector3(0.0, 0.0, -1.0)
	var pos: Vector3 = car_root.position + Vector3(0.0, 1.3, 0.0) + fwd * 1.3   # ön camın önü, kaputun üstü (tepe lambasına girmesin)
	cam.global_position = pos
	_cam_snap = false
	cam.look_at(pos + fwd * 10.0 + Vector3(0.0, -0.3, 0.0), Vector3.UP)


# Kameranın yatay ileri ve sağ yönleri (2D piksel uzayında): yürüyüş kameraya göre olur.
func forward_px() -> Vector2:
	return Vector2(-sin(yaw), -cos(yaw))


func right_px() -> Vector2:
	return Vector2(cos(yaw), -sin(yaw))


func _hidden() -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0))


func _update_npcs() -> void:
	var peds: Array = main.npcs.peds
	var n: int = peds.size()
	var mms: Array = []
	for mi in ped_mms:
		mms.append((mi as MultiMeshInstance3D).multimesh)
	if _ped_look.size() != n or _ped_region != Game.region:
		_ped_region = Game.region
		_ped_look.resize(n)
		_ped_slot.resize(n)
		_ped_var.resize(n)
		var counts: Array = []
		for v in mms.size():
			counts.append(0)
		for i in n:
			var row: int = int(peds[i]["row"])
			var h: int = absi(hash(i * 7919 + row))
			var vt: int = PT.variant_of(row, i)
			_ped_var[i] = vt
			_ped_slot[i] = int(counts[vt])
			counts[vt] = int(counts[vt]) + 1
			# r: gömlek, g: pantolon, b: ten+saç (0-19), a: yürüme fazı (0-0.5)
			var th: int = (h / 60) % 20                      # ten = th % 4, saç = (th / 4) % 5
			if GRAY_HAIR and (vt == 2 or vt == 3) and (h / 7) % 5 != 0:
				th = 12 + th % 4                             # teyze/amca: gri saç (HAIR 3), %20'si boyalı
			_ped_look[i] = Color(float((row * 3 + h) % 10) / 255.0, float((h / 10) % 6) / 255.0,
				float(th) / 255.0, float((h / 1200) % 100) / 200.0)
		for v2 in mms.size():
			(mms[v2] as MultiMesh).instance_count = int(counts[v2])
	var me: Vector3 = p3(main.player.position, 0.0)
	var hr: float = Game.hour()
	var late: bool = hr < 6.0
	# v219: saat tablosu (sabah işe gidiş, öğle arası, akşam dönüşü dolu; gece 03-05 neredeyse boş, hafta sonu farklı)
	var yf: float = -1.0
	if RITIM_YAYA and SR3.ENABLED:
		yf = clampf(SR3.carpan("yaya", hr) * 1.05, 0.08, 1.0)
	if yaya_model != null:
		yaya_model.basla(get_process_delta_time())
	AGOLGE.kal_temizle()                    # v271 uzak kalabalık temas gölgesi
	for i in n:
		var mm: MultiMesh = mms[_ped_var[i]]
		var slot: int = _ped_slot[i]
		var pp: Vector2 = peds[i]["p"]
		var w: Vector3 = p3(pp, 0.0)
		# gece sokaklar boşalır: saat 0-6 arası yayaların çoğu evde
		var evde: bool = (late and i % 5 > 1) if yf < 0.0 else fposmod(float(i) * 0.61803398, 1.0) > yf
		if w.distance_to(me) > CULL_M or evde:
			mm.set_instance_transform(slot, _hidden())
			continue
		var v: Vector2 = peds[i]["v"]
		var walking: bool = v.length() > 0.1
		var yw: float = yaw_of(v) if walking else float(peds[i].get("yaw", float(i)))
		var b: Basis = Basis(Vector3.UP, yw)   # v42: durakta yola dönük
		if yaya_model != null and yaya_model.ciz(i, int(_ped_var[i]), w, yw, v, w.distance_to(me), "yuru", String(peds[i].get("dk", "dur"))):   # v431 dk: yaya_tepki duruş kipi
			mm.set_instance_transform(slot, _hidden())
			continue
		var sc: float = PT.scale_of(_ped_var[i])
		if sc != 1.0:
			b = b.scaled(Vector3(sc, sc, sc))
		mm.set_instance_transform(slot, Transform3D(b, w))
		AGOLGE.kal_ekle(w)
		var lk: Color = _ped_look[i]
		lk.a = fmod(lk.a, 0.5) + (0.5 if walking else 0.0)
		mm.set_instance_custom_data(slot, lk)
	if yaya_model != null:
		yaya_model.bitir()


# Trafikteki aracın türü ve rengi (2D'deki sprite kaynağından).
func _vehicle_kind(v: Dictionary, i: int) -> Array:
	var src: Rect2 = v["src"]
	if src == Veh.TRAM_SRC:
		return ["tram", Color.WHITE]
	if src == Veh.NOSTALJI_SRC:
		return ["nostalji", Color.WHITE]
	if src == Veh.VAPUR_SRC:
		if HV.is_halic(main.traffic, v):
			return ["halic_vapur", Color.WHITE]   # v92 U3m-b
		return ["vapur", Color.WHITE]
	if src == Veh.ARABA_VAPUR_SRC:
		return ["araba_vapur", Color.WHITE]      # v68 U3c
	if src == Veh.BUS_SRC:
		return ["bus", Color.WHITE]
	if src == Veh.METROBUS_SRC:
		return ["metrobus", Color.WHITE]          # v80 U4b
	if src == Veh.DOLMUS_SRC:
		return ["dolmus", Color.WHITE]
	if v.has("tur3d") and VEH_KINDS.has(String(v["tur3d"])):
		return [String(v["tur3d"]), v.get("renk3d", Color.WHITE)]   # v351 hurdacı kamyoneti (hurdaci3d.gd)
	if v.has("renk3d"):
		return ["car", v["renk3d"]]               # v346 düğün konvoyu (dugun_konvoy3d.gd) kendi rengiyle binek araç
	var h: int = absi(hash(i * 31 + 7))
	if h % 4 == 0:
		return ["taxi", Color(0.98, 0.78, 0.1)]       # İstanbul trafiğinde her dört araçtan biri taksi
	var ek: Array = AC.pick(v, h)
	if not ek.is_empty():
		return ek                                     # v84 U6: kurye, kamyonet, servis, çöp, ambulans, itfaiye
	var c: Color = CAR_COLORS[(h / 4) % CAR_COLORS.size()]
	return ["classic" if h % 7 == 1 else "car", c]


func _update_vehicles() -> void:
	var vs: Array = main.traffic.vehicles
	if _veh_kind.size() != vs.size():
		_veh_kind.clear()
		_veh_slots.clear()
		_veh_gizli.clear()
		for k in VEH_KINDS:
			_veh_slots[k] = []
		for i in vs.size():
			var kc: Array = _vehicle_kind(vs[i], i)
			_veh_kind.append(kc)
			(_veh_slots[kc[0]] as Array).append(i)
		for k in VEH_KINDS:
			var mm: MultiMesh = (veh_mms[k] as MultiMeshInstance3D).multimesh
			var slots: Array = _veh_slots[k]
			mm.instance_count = slots.size()
			for n in slots.size():
				var bc: Color = _veh_kind[slots[n]][1]
				mm.set_instance_custom_data(n, Color(bc.r, bc.g, bc.b, 1.0))
	var me: Vector3 = p3(main.player.position, 0.0)
	var hide_v: Dictionary = {}
	if vapur_salon != null:
		hide_v = vapur_salon.hidden_vehicle()   # v71: salondayken bindiğin vapurun dış gövdesi çizilmez
	if hide_v.is_empty() and dolmus_ici != null:
		hide_v = dolmus_ici.hidden_vehicle()    # v94: dolmuşa içeriden bakarken dış gövde çizilmez
	if hide_v.is_empty() and otobus_ici != null:
		hide_v = otobus_ici.hidden_vehicle()    # v95: otobüste içeriden bakarken
	if hide_v.is_empty() and metrobus_ici != null:
		hide_v = metrobus_ici.hidden_vehicle()  # v106: metrobüste içeriden bakarken
	if hide_v.is_empty():
		hide_v = main.taksi.hidden_vehicle()    # v108: sokakta durdurulan taksi yolculuk boyunca kalkışta bekler, gizli
	if SIKISTIR and TLOD.ENABLED and main.traffic.get("tam") != null and main.traffic.focus != null:
		_araclari_ciz_yakin(p3(city.focus_px, 0.0), hide_v)   # v464: yalnız yakın araçlar gezilir
		return
	for k in VEH_KINDS:
		var mm2: MultiMesh = (veh_mms[k] as MultiMeshInstance3D).multimesh
		var slots2: Array = _veh_slots[k]
		if k == "tram" and TV3.ENABLED:
			mm2.visible_instance_count = 0      # v107: T1 eklemli gövdeyle çizilir (world3d/tramvay3d.gd)
			continue
		var y: float = WATER_Y if k == "vapur" or k == "araba_vapur" or k == "halic_vapur" else 0.0
		var gz: PackedByteArray = _veh_gizli.get(k, PackedByteArray())
		if gz.size() != slots2.size():
			gz.resize(slots2.size())
			gz.fill(0)
		var c: int = 0                                # v463: görünen araçlar 0..c-1 yuvalarına sıkışık yazılır
		for n in slots2.size():
			var vv: Dictionary = vs[slots2[n]]
			if TLOD.ENABLED and TLOD.uzak(vv, city.focus_px):
				if gz[n] == 0 and not SIKISTIR:
					gz[n] = 1
					mm2.set_instance_transform(n, _hidden())   # v461: uzak araç bir kez gizlenir
				continue
			var pose: Array = main.traffic.pose_of(vv)
			var w: Vector3 = p3(pose[0], y)
			if w.distance_to(me) > CULL_M * 1.5:
				if gz[n] == 0 and not SIKISTIR:
					gz[n] = 1
					mm2.set_instance_transform(n, _hidden())
				continue
			gz[n] = 0
			if not hide_v.is_empty() and is_same(vs[slots2[n]], hide_v):
				if not SIKISTIR:
					gz[n] = 1
					mm2.set_instance_transform(n, _hidden())
				continue
			var vxf: Transform3D = Transform3D(TR.tilt(w, yaw_of(pose[1]), 2.0), w)   # v56: yokuşa yatık
			if k == "halic_vapur":
				vxf = HV.xf(vxf)                      # v92: pruva ucu sabit, kısa ve dar gövde
			if y == WATER_Y and DLG.ENABLED and not (main.vapur.riding and w.distance_to(me) < 60.0):
				vxf = DLG.gemi(vxf, 32.0 if k != "halic_vapur" else 22.0, 9.0, 1.0)   # v277 dalgayla iner-kalkar, baş vurur
			if SIKISTIR:
				var bc: Color = (_veh_kind[slots2[n]] as Array)[1]
				mm2.set_instance_transform(c, vxf)
				mm2.set_instance_custom_data(c, Color(bc.r, bc.g, bc.b, float(vv.get("_isik_a", 1.0))))
				c += 1
			else:
				mm2.set_instance_transform(n, vxf)
		_veh_gizli[k] = gz
		if SIKISTIR:
			mm2.visible_instance_count = c            # v463: gizli araçlar hiç çizilmez (eskiden 4.400 araç sıfır boyutla çiziliyordu)


# v464: yalnız tam benzetilen (yakın) araçlar gezilir (her kare 4.400 araç yerine birkaç yüz); her tür MultiMesh'ine
#  sıkışık yazılır, visible_instance_count = görünen sayısı. me: oyuncu ya da hayalet kamera odağı.
func _araclari_ciz_yakin(me: Vector3, hide_v: Dictionary) -> void:
	var say: Dictionary = {}
	for v in main.traffic.tam:
		var vv: Dictionary = v
		var i: int = int(vv.get("_i", -1))
		if i < 0 or i >= _veh_kind.size():
			continue
		var kc: Array = _veh_kind[i]
		var k: String = String(kc[0])
		if k == "tram" and TV3.ENABLED:
			continue                                  # v107: T1 eklemli gövdeyle çizilir (tramvay3d.gd)
		if not hide_v.is_empty() and is_same(vv, hide_v):
			continue
		var y: float = WATER_Y if k == "vapur" or k == "araba_vapur" or k == "halic_vapur" else 0.0
		var pose: Array = main.traffic.pose_of(vv)
		var w: Vector3 = p3(pose[0], y)
		if w.distance_to(me) > CULL_M * 1.5:
			continue
		var vxf: Transform3D = Transform3D(TR.tilt(w, yaw_of(pose[1]), 2.0), w)   # v56: yokuşa yatık
		if k == "halic_vapur":
			vxf = HV.xf(vxf)                          # v92
		if y == WATER_Y and DLG.ENABLED and not (main.vapur.riding and w.distance_to(me) < 60.0):
			vxf = DLG.gemi(vxf, 32.0 if k != "halic_vapur" else 22.0, 9.0, 1.0)   # v277
		var mm: MultiMesh = (veh_mms[k] as MultiMeshInstance3D).multimesh
		var c: int = int(say.get(k, 0))
		if c >= mm.instance_count:
			continue
		var bc: Color = kc[1]
		mm.set_instance_transform(c, vxf)
		mm.set_instance_custom_data(c, Color(bc.r, bc.g, bc.b, float(vv.get("_isik_a", 1.0))))
		say[k] = c + 1
	for k2 in VEH_KINDS:
		(veh_mms[k2] as MultiMeshInstance3D).multimesh.visible_instance_count = int(say.get(k2, 0))


func _update_items() -> void:
	var items: Array = main.patrol.items
	var sig: int = items.size() * 100000
	for it0 in items:
		var ip0: Vector2 = it0["pos"]
		sig += int(it0["icon"]) * 7 + int(ip0.x) % 97
	if sig != _item_count:                        # eşyalar yeniden dağıtıldı (yeni gün/bölge)
		_item_count = sig
		_item_slots.clear()
		for m in item_mms.size():
			_item_slots.append([])
		for i in items.size():
			var icon: int = clampi(int(items[i]["icon"]), 0, item_mms.size() - 1)
			(_item_slots[icon] as Array).append(i)
		for m in item_mms.size():
			(item_mms[m] as MultiMeshInstance3D).multimesh.instance_count = (_item_slots[m] as Array).size()
	var me: Vector3 = p3(main.player.position, 0.0)
	for m in item_mms.size():
		var mm: MultiMesh = (item_mms[m] as MultiMeshInstance3D).multimesh
		var slots: Array = _item_slots[m]
		for n in slots.size():
			var it: Dictionary = items[slots[n]]
			var w: Vector3 = p3(it["pos"], 0.0)
			if int(it["state"]) == 2 or w.distance_to(me) > CULL_M:
				mm.set_instance_transform(n, _hidden())
				continue
			mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, float(slots[n]) * 1.7), w))
			var c: Color = it["color"]
			if int(it["state"]) == 1:
				c = Color(0.55, 0.8, 0.35)                # uyarıldı: yeşile döner
			mm.set_instance_custom_data(n, Color(c.r, c.g, c.b, 1.0))


func _update_signs() -> void:
	var me: Vector2 = main.player.position
	var near: Array = []
	for v in Game.venues:
		var vp: Vector2 = Game.venue_pos(v)
		var d: float = vp.distance_to(me)
		if d < 1100.0:
			near.append([d, v])
	near.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for i in signs.size():
		var l: Label3D = signs[i]
		if i >= near.size():
			l.visible = false
			continue
		var v2: Dictionary = near[i][1]
		var tier: int = int(v2["t"])
		l.text = String(v2["n"])
		l.position = p3(Game.venue_pos(v2), 6.5 if tier == 1 else 4.2)
		# Uzaklık etkisi: 30 m'ye kadar tam boy, 137 m'de %55 boy ve soluk (kalabalık azalsın)
		var dist: float = float(near[i][0])
		var f: float = clampf(1.0 - (dist - 240.0) / 860.0, 0.0, 1.0)
		l.pixel_size = 0.012 * lerpf(0.55, 1.0, f)
		var oc: Color = Cats.color_of(String(v2["c"])).darkened(0.35)
		oc.a = lerpf(0.3, 0.85, f)
		l.modulate = Color(1.0, 1.0, 1.0, lerpf(0.4, 1.0, f))
		l.outline_modulate = oc
		l.font_size = 52 if tier == 1 else 40
		l.visible = true


func _update_bubbles() -> void:
	var its: Array = main.bubbles._items
	for i in bubble_labels.size():
		var b: Label3D = bubble_labels[i]
		if i >= its.size():
			b.visible = false
			continue
		var it: Dictionary = its[i]
		var bp: Vector2 = it["p"]
		b.text = String(it["t"])
		b.position = p3(bp, 2.8 + (3.5 - float(it["life"])) * 0.25)
		b.visible = true


func _update_beams() -> void:
	var tp = main.nav_target()
	if tp != null:
		var t2: Vector2 = tp
		beam.position = p3(t2, 45.0)
		beam.visible = true
	else:
		beam.visible = false
	if not Game.ihbar.is_empty():
		ihbar_beam.position = p3(Game.pos_of(int(Game.ihbar["id"])), 45.0)
		ihbar_beam.visible = true
	else:
		ihbar_beam.visible = false

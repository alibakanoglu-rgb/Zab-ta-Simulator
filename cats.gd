extends RefCounted
# Kategori renkleri ve ikon sırası (art/icons.png ile aynı sıra). Harita sayfasıyla aynı renkler.
const ORDER := ["yemek", "kahve", "market", "avm", "ulasim", "scooter", "kamu", "saglik", "park", "ev", "eglence", "olay", "landmark", "esnaf"]
const COLORS := {
	"yemek": Color("e8622a"), "kahve": Color("2fa860"), "market": Color("3a7fe0"),
	"avm": Color("8a56d6"), "ulasim": Color("e5b81f"), "scooter": Color("17b5a0"),
	"kamu": Color("b04aa8"), "saglik": Color("d94a62"), "park": Color("4a9d3f"),
	"ev": Color("e86fa8"), "eglence": Color("c4572e"), "olay": Color("f0813a"),
	"landmark": Color("3f8fb0"), "esnaf": Color("8c8f3d"),
}


static func color_of(cat: String) -> Color:
	return COLORS.get(cat, Color.WHITE)


static func index_of(cat: String) -> int:
	return maxi(0, ORDER.find(cat))

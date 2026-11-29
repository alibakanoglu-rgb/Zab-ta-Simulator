# Kullanım: python tools/icons_art.py → art/icons.png (14 kategori x 16 px, cats.gd ORDER sırası)
from PIL import Image, ImageDraw
ORDER = ["yemek", "kahve", "market", "avm", "ulasim", "scooter", "kamu", "saglik", "park", "ev", "eglence", "olay", "landmark", "esnaf"]
COL = {"yemek": (232, 98, 42), "kahve": (47, 168, 96), "market": (58, 127, 224), "avm": (138, 86, 214), "ulasim": (229, 184, 31),
       "scooter": (23, 181, 160), "kamu": (176, 74, 168), "saglik": (217, 74, 98), "park": (74, 157, 63), "ev": (232, 111, 168),
       "eglence": (196, 87, 46), "olay": (240, 129, 58), "landmark": (63, 143, 176), "esnaf": (140, 143, 61)}
W = (255, 255, 255); K = (15, 15, 15)
im = Image.new('RGBA', (16 * len(ORDER), 16), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for i, c in enumerate(ORDER):
    x = i * 16
    d.rounded_rectangle([x, 0, x + 15, 15], radius=3, fill=COL[c], outline=K)
    if c == "yemek": d.line([x + 5, 3, x + 5, 12], fill=W); d.line([x + 4, 3, x + 4, 6], fill=W); d.line([x + 6, 3, x + 6, 6], fill=W); d.line([x + 10, 3, x + 10, 12], fill=W); d.rectangle([x + 10, 3, x + 11, 7], fill=W)
    if c == "kahve": d.polygon([(x + 5, 4), (x + 10, 4), (x + 9, 12), (x + 6, 12)], fill=W); d.rectangle([x + 6, 6, x + 9, 10], fill=(170, 60, 30))
    if c == "market": d.line([x + 3, 4, x + 5, 4, x + 6, 10, x + 12, 10, x + 13, 6, x + 6, 6], fill=W); d.point([(x + 7, 12), (x + 11, 12)], fill=W)
    if c == "avm": d.rectangle([x + 4, 6, x + 11, 13], fill=W); d.arc([x + 6, 3, x + 9, 8], 180, 360, fill=W)
    if c == "ulasim": d.rectangle([x + 4, 3, x + 11, 4], fill=W); d.rectangle([x + 7, 3, x + 8, 12], fill=W)
    if c == "scooter": d.line([x + 5, 4, x + 7, 11, x + 11, 11], fill=W); d.point([(x + 5, 12), (x + 11, 12)], fill=K)
    if c == "kamu": d.polygon([(x + 3, 6), (x + 8, 3), (x + 12, 6)], fill=W); d.rectangle([x + 4, 7, x + 11, 12], fill=W); d.line([x + 6, 8, x + 6, 11], fill=COL[c]); d.line([x + 9, 8, x + 9, 11], fill=COL[c])
    if c == "saglik": d.rectangle([x + 6, 3, x + 9, 12], fill=W); d.rectangle([x + 3, 6, x + 12, 9], fill=W)
    if c == "park": d.ellipse([x + 4, 2, x + 11, 10], fill=(40, 110, 40)); d.rectangle([x + 7, 10, x + 8, 13], fill=(120, 80, 40))
    if c == "ev": d.polygon([(x + 3, 8), (x + 8, 3), (x + 12, 8)], fill=W); d.rectangle([x + 4, 8, x + 11, 13], fill=W); d.rectangle([x + 7, 10, x + 8, 13], fill=COL[c])
    if c == "eglence": d.polygon([(x + 8, 2), (x + 10, 6), (x + 14, 7), (x + 11, 10), (x + 12, 14), (x + 8, 12), (x + 4, 14), (x + 5, 10), (x + 2, 7), (x + 6, 6)], fill=W)
    if c == "olay": d.rectangle([x + 7, 3, x + 8, 9], fill=W); d.rectangle([x + 7, 11, x + 8, 12], fill=W)
    if c == "landmark": d.chord([x + 3, 4, x + 12, 13], 180, 360, fill=W); d.rectangle([x + 3, 9, x + 12, 12], fill=W); d.line([x + 8, 2, x + 8, 4], fill=W)
    if c == "esnaf": d.line([x + 8, 3, x + 8, 12], fill=W); d.line([x + 3, 5, x + 13, 5], fill=W); d.arc([x + 2, 5, x + 6, 10], 0, 180, fill=W); d.arc([x + 10, 5, x + 14, 10], 0, 180, fill=W)
im.save('art/icons.png'); im.resize((16 * len(ORDER) * 4, 64), Image.NEAREST).save('tools/icons_preview.png'); print('ok')

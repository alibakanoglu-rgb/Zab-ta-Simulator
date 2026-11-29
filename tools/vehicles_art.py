# Kullanım (proje kökünden): python tools/vehicles_art.py  → art/vehicles.png
# Tüm araçlar YUKARI bakar; oyunda yön açısına göre döndürülür.
from PIL import Image, ImageDraw
OUT = (12, 12, 14); GL = (120, 170, 200); GL2 = (70, 110, 140)
im = Image.new('RGBA', (184, 200), (0, 0, 0, 0)); d = ImageDraw.Draw(im)

def car(x, y, w, h, body, roof=None, sign=None):
    d.rounded_rectangle([x + 1, y + 1, x + w - 2, y + h - 2], radius=5, fill=body, outline=OUT)
    d.rectangle([x + 4, y + 9, x + w - 5, y + 14], fill=GL)          # ön cam
    d.rectangle([x + 4, y + h - 12, x + w - 5, y + h - 8], fill=GL2)   # arka cam
    d.rectangle([x + 5, y + 15, x + w - 6, y + h - 13], fill=roof or tuple(max(0, c - 25) for c in body))
    d.point([(x + 4, y + 2), (x + w - 5, y + 2)], fill=(255, 250, 200))   # farlar
    d.point([(x + 4, y + h - 3), (x + w - 5, y + h - 3)], fill=(220, 40, 40))
    if sign:
        d.rectangle([x + w // 2 - 4, y + 18, x + w // 2 + 3, y + 21], fill=sign, outline=OUT)

cars = [((240, 200, 40), None, (30, 30, 30)), ((235, 235, 235), None, None), ((190, 45, 40), None, None),
        ((50, 90, 170), None, None), ((35, 35, 40), None, None), ((150, 150, 155), (130, 130, 135), None)]
for i, (b, r, s) in enumerate(cars):
    car(i * 24, 0, 24, 44, b, r, s)
# dolmuş (sarı-krem minibüs)
x, y = 0, 48
d.rounded_rectangle([x + 1, y + 1, x + 26, y + 57], radius=4, fill=(236, 214, 120), outline=OUT)
d.rectangle([x + 4, y + 6, x + 23, y + 11], fill=GL); d.rectangle([x + 5, y + 13, x + 22, y + 52], fill=(215, 195, 110))
d.line([x + 5, y + 30, x + 22, y + 30], fill=(60, 120, 60), width=2)
# otobüs (kurgusal belediye otobüsü: lacivert-beyaz)
x = 28
d.rectangle([x + 1, y + 1, x + 27, y + 95], fill=(230, 232, 236), outline=OUT)
d.rectangle([x + 3, y + 4, x + 25, y + 9], fill=GL)
for k in range(5): d.rectangle([x + 6, y + 16 + k * 16, x + 22, y + 26 + k * 16], fill=(200, 204, 210))
d.rectangle([x + 1, y + 44, x + 27, y + 48], fill=(30, 50, 110))
# T1 tramvayı (beyaz-turkuaz, iki gövde)
x = 60
for k in range(2):
    yy = y + 1 + k * 75
    d.rounded_rectangle([x + 1, yy, x + 27, yy + 72], radius=6, fill=(236, 240, 242), outline=OUT)
    d.rectangle([x + 3, yy + 8, x + 25, yy + 64], fill=(30, 160, 175))
    d.rectangle([x + 6, yy + 12, x + 22, yy + 60], fill=(210, 220, 224))
d.line([x + 14, y + 2, x + 14, y + 148], fill=(60, 60, 60))   # pantograf kablosu hizası
# nostaljik tramvay (kırmızı-krem)
x = 92
d.rounded_rectangle([x + 1, y + 1, x + 25, y + 69], radius=5, fill=(170, 30, 30), outline=OUT)
d.rectangle([x + 4, y + 6, x + 22, y + 64], fill=(235, 225, 190)); d.rectangle([x + 7, y + 10, x + 19, y + 60], fill=(150, 25, 25))
# vapur (beyaz üst yapı, siyah gövde, sarı baca)
x = 124
d.polygon([(x + 28, y), (x + 54, y + 30), (x + 54, y + 140), (x + 28, y + 150), (x + 2, y + 140), (x + 2, y + 30)], fill=(30, 30, 34), outline=OUT)
d.polygon([(x + 28, y + 8), (x + 48, y + 34), (x + 48, y + 134), (x + 28, y + 142), (x + 8, y + 134), (x + 8, y + 34)], fill=(240, 240, 236))
d.rectangle([x + 16, y + 50, x + 40, y + 100], fill=(210, 205, 195), outline=(120, 120, 120))
d.ellipse([x + 22, y + 66, x + 34, y + 84], fill=(240, 200, 40), outline=OUT)
for k in range(6): d.rectangle([x + 11, y + 40 + k * 15, x + 13, y + 46 + k * 15], fill=GL2); d.rectangle([x + 43, y + 40 + k * 15, x + 45, y + 46 + k * 15], fill=GL2)
im.save('art/vehicles.png')
im.resize((184 * 3, 200 * 3), Image.NEAREST).save('tools/vehicles_preview.png'); print('ok')

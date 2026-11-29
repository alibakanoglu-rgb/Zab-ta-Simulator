# Kullanım (proje kökünden): python tools/sfx_gen.py → sfx/*.wav
# Tüm sesler sentetik (lisans derdi yok). 22050 Hz mono 16 bit.
import numpy as np, wave
SR = 22050
rng = np.random.default_rng(1)
def t(sec): return np.arange(int(SR * sec)) / SR
def env(n, a=0.01, r=0.1):
    e = np.ones(n); na = max(1, int(SR * a)); nr = max(1, int(SR * r))
    e[:na] = np.linspace(0, 1, na); e[-nr:] *= np.linspace(1, 0, nr); return e
def save(name, x, vol=0.6):
    x = x / (np.abs(x).max() + 1e-9) * vol
    with wave.open(f'sfx/{name}.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
# zabıta düdüğü: 2.9 kHz + hızlı titreşim (bilye trili), iki kısa öttürme
tt = t(0.22); f = 2900 + 180 * np.sin(2 * np.pi * 32 * tt)
b = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(tt), 0.01, 0.05)
save('duduk', np.concatenate([b, np.zeros(int(SR * 0.06)), b]), 0.45)
# toplama: kısa gürültü + düşük "tok"
tt = t(0.25); save('topla', (rng.normal(0, 1, len(tt)) * np.exp(-tt * 25) * 0.5 + np.sin(2 * np.pi * 110 * tt) * np.exp(-tt * 18)), 0.6)
# para: iki zil
def ding(f, d=0.35): tt = t(d); return (np.sin(2 * np.pi * f * tt) + 0.4 * np.sin(2 * np.pi * f * 2.01 * tt)) * np.exp(-tt * 9)
save('para', np.concatenate([ding(1320, 0.12), ding(1760, 0.4)]), 0.5)
# bildirim: iki nota
save('bildirim', np.concatenate([ding(880, 0.12), ding(1175, 0.3)]), 0.45)
# korna: kare dalga 410 + 517 Hz
tt = t(0.45); sq = np.sign(np.sin(2 * np.pi * 410 * tt)) + np.sign(np.sin(2 * np.pi * 517 * tt))
save('korna', sq * env(len(tt), 0.01, 0.06), 0.35)
# tramvay zili: ding-ding
save('tramvay', np.concatenate([ding(1568, 0.25), ding(1568, 0.5)]), 0.5)
# martı: aşağı kayan çığlıklar
parts = []
for k in range(3):
    tt = t(0.18 + 0.05 * k); f = np.linspace(2200, 1300, len(tt)) + 120 * np.sin(2 * np.pi * 40 * tt)
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.3 * np.sin(4 * np.pi * np.cumsum(f) / SR)
    parts += [s * env(len(tt), 0.02, 0.08), np.zeros(int(SR * 0.07))]
save('marti', np.concatenate(parts), 0.35)
# diyalog tıkı
tt = t(0.04); save('tik', np.sin(2 * np.pi * 900 * tt) * np.exp(-tt * 90), 0.3)
# uyku / gün geçişi: yumuşak akor
tt = t(1.2); save('gunaydin', sum(np.sin(2 * np.pi * f * tt) for f in (523, 659, 784)) * env(len(tt), 0.3, 0.6), 0.35)
# şehir uğultusu (döngü): kahverengi gürültü + uzak trafik dalgalanması, uçları eşleşir
n = SR * 8; br = np.cumsum(rng.normal(0, 1, n)); br -= np.convolve(br, np.ones(2000) / 2000, 'same'); br /= np.abs(br).max()
mod = 0.6 + 0.4 * np.sin(2 * np.pi * np.arange(n) / n * 3)
amb = br * mod; fade = int(SR * 0.5); amb[:fade] *= np.linspace(0, 1, fade); amb[-fade:] *= np.linspace(1, 0, fade)
amb[:fade] += amb[-fade:][::-1] * 0  # (basit döngü)
save('sehir', amb, 0.18)
print('ok')

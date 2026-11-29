# Kullanım: python tools/infer_check.py
# ":=" ile tanımlanan bir değişkenin sağ tarafı tipsiz (Variant) bir değişkene dokunuyorsa Godot tip çıkaramaz.
# Bu betik o satırları işaretler (Godot 4'ün "Cannot infer the type" hatası).
import re, glob
SAFE_WRAP = re.compile(r'^(int|float|String|str|bool|Vector2|Vector2i|Color|Rect2|absf|absi|minf|maxf|mini|maxi|clampf|clampi|PackedVector2Array|Array|Dictionary)\(')
for f in sorted(glob.glob('**/*.gd', recursive=True)):
    if f.startswith('tools/'): continue
    src = open(f).read().split('\n')
    untyped = set()
    for l in src:
        m = re.match(r'^var (\w+)\s*(=|$|#)', l.strip()) if not l.startswith('\t') else None
        if m: untyped.add(m.group(1))
    for i, l in enumerate(src, 1):
        s = l.strip()
        m = re.match(r'var (\w+)\s*=\s', s)
        if m and ':=' not in s: untyped.add(m.group(1))
        m = re.match(r'for (\w+) in (.+):', s)
        if m and not re.match(r'(range\(|\d|\w+\.size\(\)|mini\()', m.group(2)): untyped.add(m.group(1))
        m = re.match(r'(?:static )?func \w+\((.*)\)', s)
        if m:
            for p in m.group(1).split(','):
                p = p.strip()
                if p and ':' not in p.split('=')[0]: untyped.add(p.split('=')[0].strip())
    for i, l in enumerate(src, 1):
        m = re.match(r'\s*var (\w+) := (.+)$', l)
        if not m: continue
        rhs = re.sub(r'"(?:\\.|[^"\\])*"', '""', m.group(2)).split('#')[0].strip()
        if SAFE_WRAP.match(rhs) and rhs.count('(') == rhs.count(')') and rhs.endswith(')') and not re.search(r'\)\s*[-+*/%]', rhs) and not ' if ' in rhs:
            continue
        hits = [u for u in untyped if re.search(r'(?<![\w.])%s\b' % re.escape(u), rhs)]
        sub = re.search(r'\w+\[[^\]]*\](?!\s*\))', rhs)  # sözlük/dizi erişimi
        if hits or (sub and not SAFE_WRAP.match(rhs)):
            print('%s:%d  %s   <- %s' % (f, i, l.strip(), ','.join(hits) or 'subscript'))

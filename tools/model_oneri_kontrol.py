"""GitHub Models çıktısını doğrular: geçerli JSON, bilinen tipler, kısa ve yeni replikler.
Kullanım: python3 tools/model_oneri_kontrol.py <yanit> <mevcut npc_lines.json> <çıktı>"""
import json, re, sys, os

def main() -> None:
	raw = open(sys.argv[1], encoding="utf-8").read().strip()
	raw = re.sub(r"^```(?:json)?|```$", "", raw, flags=re.M).strip()  # model kod bloğu eklerse
	data = json.loads(raw)
	cur = json.load(open(sys.argv[2], encoding="utf-8"))
	tipler = set(cur["tipler"])
	eski = {s for v in cur["laflar"].values() for s in v}
	yasak = ("siyaset", "parti", "allah kahretsin")
	out = {}
	for tip, lst in data.items():
		if tip not in tipler or not isinstance(lst, list):
			continue
		temiz = []
		for s in lst:
			if not isinstance(s, str):
				continue
			s = s.strip()
			if 5 <= len(s) <= 140 and s not in eski and not any(y in s.lower() for y in yasak):
				temiz.append(s)
		if temiz:
			out[tip] = temiz
	assert sum(len(v) for v in out.values()) >= 8, "çok az geçerli replik"
	os.makedirs(os.path.dirname(sys.argv[3]), exist_ok=True)
	json.dump({"_kaynak": "GitHub Models öneri — Claude incelemeden oyuna girmez", "laflar": out},
		open(sys.argv[3], "w", encoding="utf-8"), ensure_ascii=False, indent=1)
	print("geçerli replik:", sum(len(v) for v in out.values()))

if __name__ == "__main__":
	main()

# Какие символы из текста probe.json отсутствуют в Roboto веб-клиента
import json, sys, unicodedata
from fontTools.ttLib import TTFont
cmap = TTFont(sys.argv[2]).getBestCmap()
d = json.load(open(sys.argv[1]))
for loc, r in d.items():
    print('==', loc, 'шрифты:', r['fonts'])
    seen = {}
    for t in r['texts']:
        for ch in t:
            if ord(ch) > 127 and ord(ch) not in cmap: seen.setdefault(ch, t[:80])
    for ch, t in seen.items(): print(f'  U+{ord(ch):04X} {unicodedata.name(ch, "?")} | {t!r}')
    print('  строк текста:', len(r['texts']))

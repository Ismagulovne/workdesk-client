# Закрашивает левую панель окна WorkDesk (там ID и пароль). Без найденного окна снимок не сохраняется.
import sys
from PIL import Image, ImageDraw
src, rects, out = sys.argv[1], open(sys.argv[2]).read().split('\n'), sys.argv[3]
scale = 1.0; wins = []
for l in rects:
    p = l.split()
    if p[:1] == ['scale']: scale = float(p[1])
    if p[:1] == ['win']: wins.append([int(v) for v in p[1:]])
if not wins:
    print('окно WorkDesk не найдено - снимок не сохраняю'); sys.exit(2)
im = Image.open(src).convert('RGB'); d = ImageDraw.Draw(im)
for x, y, w, h in wins:
    # левая панель 200-280 точек; закрашиваем с запасом 320 точек на всю высоту окна
    d.rectangle([x * scale, y * scale, (x + min(320, w)) * scale, (y + h) * scale], fill=(0, 0, 0))
im.save(out); print('закрашено окон:', len(wins))

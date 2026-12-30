#!/bin/bash
# Значки WorkDesk в сборке Mac: Dock (AppIcon.icns), строка меню (PNG внутри библиотеки программы) и CFBundleVersion с датой сборки.
# Запуск: .github/mac-icon-check.sh <путь к WorkDesk.app> [корень репозитория, по умолчанию .]
# Работает на macOS и Linux (бандл из dmg можно достать 7z). Код выхода 1 - значок не тот.
set -uo pipefail
APP=${1:?путь к WorkDesk.app}
ROOT=${2:-.}
# Значки RustDesk, которые раньше лежали в репозитории (до 29.12.2026)
OLD_ICNS=41800c48c9c4274477df43caff519219fc156414af7f13790ac347dfdf2a790f
OLD_TRAY_DARK=9cdb04fa68095414b536eb819314a1e018050a7f5ebd9e03771951946c525652
OLD_TRAY_LIGHT=19538515700f63b5a5d5c75d7c1f0dc25253cea37f71f8671be80d25f0839f76
OLD_MAC_ICON=6e1d783459bbb7093f3e3474e44fc6ed5e710f583d1586098b2dd86788f36347
bad=0
fail() { echo "::error::$1"; bad=1; }
h() { shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1 || sha256sum "$1" | cut -d' ' -f1; }

# 1) в репозитории - не значки RustDesk
[ "$(h "$ROOT/flutter/macos/Runner/AppIcon.icns")" != "$OLD_ICNS" ] || fail "в репо AppIcon.icns RustDesk"
[ "$(h "$ROOT/res/mac-tray-dark-x2.png")" != "$OLD_TRAY_DARK" ] || fail "в репо mac-tray-dark-x2.png RustDesk"
[ "$(h "$ROOT/res/mac-tray-light-x2.png")" != "$OLD_TRAY_LIGHT" ] || fail "в репо mac-tray-light-x2.png RustDesk"
[ "$(h "$ROOT/res/mac-icon.png")" != "$OLD_MAC_ICON" ] || fail "в репо mac-icon.png RustDesk"

# 2) значок Dock в бандле = значок из репо, не RustDesk
ICNS="$APP/Contents/Resources/AppIcon.icns"
if [ -f "$ICNS" ]; then
  got=$(h "$ICNS"); want=$(h "$ROOT/flutter/macos/Runner/AppIcon.icns")
  echo "AppIcon.icns в бандле: $got (в репо $want)"
  [ "$got" = "$want" ] || fail "AppIcon.icns в бандле не тот, что в репо"
  [ "$got" != "$OLD_ICNS" ] || fail "AppIcon.icns в бандле - значок RustDesk"
else
  fail "в бандле нет Contents/Resources/AppIcon.icns"
fi
# другие icns бандла - тоже не RustDesk
while IFS= read -r f; do
  [ "$(h "$f")" != "$OLD_ICNS" ] || fail "значок RustDesk: ${f#$APP/}"
done < <(find "$APP" -name '*.icns' -type f)

# 3) значок строки меню: байты PNG из res/ вшиты в библиотеку (include_bytes в src/tray.rs)
python3 - "$APP" "$ROOT/res/mac-tray-dark-x2.png" "$OLD_TRAY_DARK" <<'PY' || bad=1
import hashlib, os, sys
app, new_png, old_hash = sys.argv[1], open(sys.argv[2], 'rb').read(), sys.argv[3]
# старый PNG восстанавливается только по хешу: ищем в бинарниках любой PNG с этим sha256
found_new, found_old = [], []
for d, _, fs in os.walk(app):
    for n in fs:
        p = os.path.join(d, n)
        if os.path.islink(p) or os.path.getsize(p) < 4096:
            continue
        b = open(p, 'rb').read()
        if b[:4] not in (b'\xcf\xfa\xed\xfe', b'\xca\xfe\xba\xbe', b'\xce\xfa\xed\xfe'):
            continue  # только Mach-O
        if new_png in b:
            found_new.append(os.path.relpath(p, app))
        i = b.find(b'\x89PNG\r\n\x1a\n')
        while i >= 0:
            j = b.find(b'IEND', i)
            if j < 0:
                break
            if hashlib.sha256(b[i:j + 8]).hexdigest() == old_hash:
                found_old.append(os.path.relpath(p, app))
                break
            i = b.find(b'\x89PNG\r\n\x1a\n', i + 8)
print('значок строки меню WorkDesk найден в:', ', '.join(found_new) or 'нигде')
if found_old:
    print('::error::значок строки меню RustDesk в: ' + ', '.join(found_old))
if not found_new:
    print('::error::значка строки меню из res/mac-tray-dark-x2.png нет в бинарниках')
sys.exit(1 if found_old or not found_new else 0)
PY

# 4) у каждой сборки свой CFBundleVersion: <номер pubspec>.<ГГГГММДД>.<ЧЧММ> (build.py), иначе macOS берёт старый значок из кеша
python3 - "$APP/Contents/Info.plist" <<'PY' || bad=1
import plistlib, re, sys
v = str(plistlib.load(open(sys.argv[1], 'rb')).get('CFBundleVersion', ''))
print('CFBundleVersion:', v)
if not re.fullmatch(r'\d+\.20\d{6}\.\d{1,4}', v):
    print('::error::CFBundleVersion без даты сборки (ждём <номер>.<ГГГГММДД>.<ЧЧММ>): ' + v)
    sys.exit(1)
PY

[ "$bad" = 0 ] && echo "ДА: значки WorkDesk (Dock и строка меню), значков RustDesk нет" || echo "НЕТ: значки или номер сборки не те"
exit "$bad"

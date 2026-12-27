#!/usr/bin/env bash
# Снимки WorkDesk для Google Play на эмуляторе (вызывается из play-screenshots.yml).
# Демо-компьютер (PEER_ID, PEER_PASS) уже запущен на раннере (demo-pc.sh).
# Экран 1080x1920 (Play: длинная сторона не больше двух коротких).
# Кадры: 01-home (вымышленные компьютеры), 02-session (альбомно, таблица),
#        03-files (передача файлов), 04-login (окно входа над адресной книгой).
set -x
OUT="$GITHUB_WORKSPACE/shots"
UI="python3 $GITHUB_WORKSPACE/.github/play-screens/ui.py"
PEERS="python3 $GITHUB_WORKSPACE/.github/play-screens/peers.py"
PKG=kz.workdesk.app
mkdir -p "$OUT"
APK=$(ls "$GITHUB_WORKSPACE"/apk/*.apk | head -1)
shot() { sleep "${2:-3}"; adb exec-out screencap -p > "$OUT/$1.png"; $UI dump "$1"; }
case "${LOCALE:-ru-RU}" in
  ru*) L=ru ;; kk*) L=kk ;; *) L=en ;;
esac

adb root || true
sleep 3
adb shell "setprop persist.sys.locale ${LOCALE:-ru-RU}; setprop ctl.restart zygote" || true
sleep 20
adb wait-for-device
until adb shell getprop sys.boot_completed 2>/dev/null | grep -q 1; do sleep 2; done
sleep 5
adb shell settings put system screen_off_timeout 1800000
adb shell wm size 1080x1920
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 0
# Ровная строка состояния: 9:30, полная батарея и связь, без значков уведомлений
adb shell settings put global sysui_demo_allowed 1
demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }
demo enter
demo clock -e hhmm 0930
demo battery -e level 100 -e plugged false
demo network -e wifi show -e level 4 -e mobile show -e datatype none -e level 4
demo notifications -e visible false

adb install -r -g "$APK"
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 25
shot 00-start 1
adb logcat -d | grep -iE "FATAL|SIGILL|AndroidRuntime" | tail -20 > "$OUT/logcat-start.txt" || true

# 1. Подключение к демо-компьютеру (сразу, до любых переходов по вкладкам)
adb shell input tap 400 324
sleep 2
adb shell input text "$PEER_ID"
sleep 1
adb shell input keyevent 4
sleep 1
adb shell input tap 970 324
sleep 10
shot 05-password 1
adb shell input text "$PEER_PASS"
sleep 1
$UI tap "OK|ОК" || adb shell input keyevent 66
sleep 20

# 2. Сеанс альбомно: рабочий стол с таблицей
adb shell settings put system accelerometer_rotation 1
adb emu rotate || true
sleep 3
adb shell settings put system user_rotation 1
sleep 8
adb shell dumpsys window displays | grep -iE "mCurrentRotation|cur=" | head -3 > "$OUT/rotation.txt" || true
shot 02-session 2
adb emu rotate || true; adb emu rotate || true; adb emu rotate || true
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 0
sleep 3

# 3. Закрываем приложение (без кнопок сеанса) и подкладываем вымышленные компьютеры
adb shell am force-stop $PKG
sleep 2
REAL=$(adb shell "find /data/data/$PKG -path '*peers*' -name '*.toml'" | tr -d '\r' | grep "/$PEER_ID.toml" | head -1)
echo "real peer file: ${REAL:-нет}"
if [ -n "$REAL" ]; then
  DIR=$(dirname "$REAL")
  WORK=$(mktemp -d)
  adb pull "$REAL" "$WORK/real.toml"
  $PEERS "$L" "$PEER_ID" "$WORK/real.toml" "$WORK/out"
  # порядок «последних» - по времени файла: кладём снизу вверх, демо-компьютер (в сети) - последним
  for f in $(cat "$WORK/order.txt"); do
    adb push "$WORK/out/$f" "$DIR/$f"
    sleep 1
  done
  OWN=$(adb shell "stat -c %u:%g $DIR" | tr -d '\r')
  adb shell "chown -R $OWN $DIR; restorecon -R $DIR" || true
  adb shell "touch $DIR/$PEER_ID.toml"
  adb shell "ls -la $DIR" | tee "$OUT/peers-ls.txt"
fi
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 15
# очистить поле ID (там номер демо-компьютера после подключения)
adb shell input tap 828 326
sleep 1
# клавиатуру прячем, только если она открыта (иначе «назад» закроет приложение)
adb shell dumpsys input_method | grep -q "mInputShown=true" && adb shell input keyevent 4
sleep 1
shot 01-home 2

# 4. Передача файлов: долгое нажатие на карточку демо-компьютера -> «Передача файла»
# меню карточки - кнопка «⋮» справа на первой карточке
adb shell input tap 985 628
sleep 2
shot 06-menu 1
if $UI tap "Передача файла|Transfer file|Файл тасымалдау|Файлды тасымалдау"; then
  sleep 8
  if $UI has "Пароль|Password|Құпия сөз"; then
    adb shell input text "$PEER_PASS"; sleep 1
    $UI tap "OK|ОК" || adb shell input keyevent 66
  fi
  sleep 12
  shot 03-files 2
  adb shell am force-stop $PKG
  sleep 2
  adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
  sleep 12
else
  adb shell input keyevent 4
fi

# 5. Окно входа над адресной книгой (четвёртый значок в ряду вкладок)
adb shell input tap 399 478
sleep 3
$UI tap "Войти|Login|Кіру" && sleep 3 && adb shell input text "${LOGIN_DEMO:-a.serikova}" && adb shell input keyevent 4 && shot 04-login 2

adb logcat -d | grep -iE "FATAL|SIGILL|AndroidRuntime|flutter" | tail -40 > "$OUT/logcat.txt" || true
adb shell am broadcast -a com.android.systemui.demo -e command exit >/dev/null || true
adb shell wm size reset || true
ls -la "$OUT"

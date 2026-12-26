#!/usr/bin/env bash
# Скриншоты WorkDesk для Google Play на эмуляторе (вызывается из play-screenshots.yml).
# Демо-компьютер (PEER_ID, PEER_PASS) уже запущен на раннере.
set -x
OUT="$GITHUB_WORKSPACE/shots"
UI="python3 $GITHUB_WORKSPACE/.github/play-screens/ui.py"
mkdir -p "$OUT"
APK=$(ls "$GITHUB_WORKSPACE"/apk/*.apk | head -1)
shot() { sleep "${2:-3}"; adb exec-out screencap -p > "$OUT/$1.png"; $UI dump "$1"; }

# русский интерфейс
adb root || true
sleep 3
adb shell "setprop persist.sys.locale ${LOCALE:-ru-RU}; setprop ctl.restart zygote" || true
sleep 20
adb wait-for-device
until adb shell getprop sys.boot_completed 2>/dev/null | grep -q 1; do sleep 2; done
sleep 5
adb shell settings put system screen_off_timeout 1800000

adb install -r -g "$APK"
adb shell monkey -p kz.workdesk.app -c android.intent.category.LAUNCHER 1
sleep 25
shot 00-start 1
adb logcat -d | grep -iE "FATAL|SIGILL|AndroidRuntime" | tail -20 > "$OUT/logcat-start.txt" || true

# Настройки, «О приложении» (AGPL и RustDesk) и окно входа - до сеанса, пока открыт главный экран
$UI tap "Настройки|Settings|Баптаулар|Параметрлер" || adb shell input tap 810 2200
shot 02-settings 3
adb shell input swipe 540 1900 540 300 400; sleep 1
adb shell input swipe 540 1900 540 300 400; sleep 1
adb shell input swipe 540 1900 540 300 400
shot 09-about 2
adb shell input swipe 540 400 540 2000 300; sleep 1
adb shell input swipe 540 400 540 2000 300; sleep 1
adb shell input swipe 540 400 540 2000 300; sleep 1
$UI tap "Подключение|Connection|Қосылу" || adb shell input tap 270 2200
sleep 2

# Вкладка Claude (без входа — подсказка и кнопка входа на языке телефона)
$UI tap "Claude" && shot 08-claude 3
$UI tap "Подключение|Connection|Verbindung|Conexión|Connexion|接続|连接" || adb shell input tap 150 2230
sleep 2

# Подключение к демо-компьютеру
$UI tap "Удалённый ID|Удаленный ID|Remote ID" || adb shell input tap 400 324
sleep 1
adb shell input text "$PEER_ID"
sleep 1
adb shell input keyevent 4
shot 04-id 1
$UI has "Пароль|Password" || adb shell input tap 970 324
sleep 10
shot 05-password 1
# поле пароля уже в фокусе
adb shell input text "$PEER_PASS"
sleep 1
$UI tap "OK|ОК" || adb shell input keyevent 66
sleep 20
shot 06-session 2
adb shell input tap 540 1200
sleep 3
shot 07-session-tap 1

# Выход из сеанса (крестик слева на нижней панели) и главный экран с последним подключением
adb shell input tap 63 2337
sleep 2
$UI tap "OK|ОК|Да|Yes|Иә" || true
sleep 4
adb shell input keyevent 4 || true
sleep 2
shot 01-home 2

# Окно входа - последним (диалог не закрываем)
$UI tap "Настройки|Settings|Баптаулар|Параметрлер" || adb shell input tap 810 2200
sleep 2
$UI tap "Войти|Login|Кіру" && sleep 3 && adb shell input text "ivanov" && adb shell input keyevent 4 && shot 03-login 2
adb logcat -d | grep -iE "FATAL|SIGILL|AndroidRuntime|flutter" | tail -40 > "$OUT/logcat.txt" || true
ls -la "$OUT"

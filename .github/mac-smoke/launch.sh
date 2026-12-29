#!/bin/bash
# Запуск и перезапуск WorkDesk, по 60 с: процесс жив, нет отчётов о падении, статус, окно, снимок с закрытой левой панелью.
set -u
check() { # $1 - название шага, $2 - имя снимка
  sleep 60
  P=$(pgrep -f "$APP/Contents/MacOS/WorkDesk" | wc -l | tr -d ' ')
  echo "$1: процессов WorkDesk $P" | tee -a "$OUT/result.txt"
  C=$(ls ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports 2>/dev/null | grep -ci workdesk || true)
  echo "$1: отчётов о падении $C" | tee -a "$OUT/result.txt"
  ST=$("$APP/Contents/MacOS/WorkDesk" --workdesk-online-status 2>/dev/null | tail -1)
  echo "$1: статус $ST (>0 - «Готов»)" | tee -a "$OUT/result.txt"
  ./winrect > rect.txt; echo "$1: окон WorkDesk $(grep -c '^win' rect.txt)" | tee -a "$OUT/result.txt"
  screencapture -x raw.png && python3 .github/mac-smoke/mask.py raw.png rect.txt "$OUT/$2.png" | tee -a "$OUT/result.txt"
  rm -f raw.png
  if [ "$P" -gt 0 ] && [ "$C" = 0 ]; then echo "$1: пройдено" | tee -a "$OUT/result.txt"; else echo "$1: НЕ ПРОЙДЕНО" | tee -a "$OUT/result.txt"; fi
}
open "$APP"; check "запуск" shot-1-start
osascript -e 'quit app "WorkDesk"' || true; sleep 5; pkill -f "$APP/Contents/MacOS/WorkDesk" || true; sleep 3
open "$APP"; check "перезапуск" shot-2-restart

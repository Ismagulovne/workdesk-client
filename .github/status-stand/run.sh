#!/bin/bash
# Стенд статуса «Готов» при закрытом UDP (Linux, хост от root, рабочий сервер WorkDesk).
# Фаза A: UDP 21116 и TCP 21115-21117 закрыты, 443 открыт - «Готов» держится 5 минут без скачков.
# Фаза B: закрыт и 443 - «Не подключено» за разумное время (до 150 с) и держится.
# Фаза C: всё открыто - UDP вернулся, «Готов» по UDP 2 минуты.
set -uo pipefail
OUT=${1:-status-out}; mkdir -p "$OUT"; CSV="$OUT/status.csv"; echo "t,phase,status" > "$CSV"
T0=$(date +%s)
st() { sudo env HOME=/root workdesk --workdesk-online-status 2>/dev/null | tail -1; }
rec() { local s; s=$(st); echo "$(( $(date +%s) - T0 )),$1,$s" >> "$CSV"; echo "$s"; }
blk() { for t in iptables ip6tables; do sudo $t "$1" OUTPUT -p udp --dport 21116 -j DROP; sudo $t "$1" OUTPUT -p tcp --dport 21115:21117 -j DROP; done 2>/dev/null; }
blk443() { for t in iptables ip6tables; do sudo $t "$1" OUTPUT -p tcp --dport 443 -j DROP; done 2>/dev/null; }
fail=0; res() { echo "$1" | tee -a "$OUT/result.txt"; }
pos() { [[ "$1" =~ ^[0-9]+$ ]] && [ "$1" -gt 0 ]; }

# A: ждём «Готов» до 120 с, потом 300 с каждые 5 с
ok=""; for i in $(seq 1 60); do s=$(rec A-wait); pos "$s" && { ok=1; break; }; sleep 2; done
[ -n "$ok" ] || { res "A: «Готов» не появился за 120 с при открытом 443"; fail=1; }
bad=0; n=0; end=$(( $(date +%s) + 300 ))
while [ "$(date +%s)" -lt "$end" ]; do s=$(rec A); n=$((n+1)); pos "$s" || bad=$((bad+1)); sleep 5; done
res "A: UDP и TCP 21115-21117 закрыты, 443 открыт: замеров $n, не «Готов» $bad"
[ "$bad" = 0 ] || fail=1

# B: закрываем 443
blk443 -A; tb=$(date +%s); got=""
for i in $(seq 1 100); do s=$(rec B-wait); [ "$s" = "-1" ] && { got=$(( $(date +%s) - tb )); break; }; sleep 3; done
if [ -z "$got" ]; then res "B: «Не подключено» не наступило за 300 с"; fail=1
else
  res "B: закрыт и 443: «Не подключено» через $got с"; [ "$got" -le 150 ] || fail=1
  bad=0; n=0; end=$(( $(date +%s) + 90 ))
  while [ "$(date +%s)" -lt "$end" ]; do s=$(rec B); n=$((n+1)); [ "$s" = "-1" ] || bad=$((bad+1)); sleep 5; done
  res "B: дальше 90 с: замеров $n, не «Не подключено» $bad (скачки в «Готов» или «Подключение»)"
  [ "$bad" = 0 ] || fail=1
fi

# C: всё открыто
blk443 -D; blk -D; tc=$(date +%s); got=""
for i in $(seq 1 60); do s=$(rec C-wait); pos "$s" && [ "$s" != 50000 ] && { got=$(( $(date +%s) - tc )); break; }; sleep 3; done
if [ -z "$got" ]; then res "C: UDP не вернулся за 180 с"; fail=1
else
  res "C: порты открыты: «Готов» по UDP через $got с"
  bad=0; n=0; end=$(( $(date +%s) + 120 ))
  while [ "$(date +%s)" -lt "$end" ]; do s=$(rec C); n=$((n+1)); pos "$s" || bad=$((bad+1)); sleep 5; done
  res "C: дальше 120 с: замеров $n, не «Готов» $bad"; [ "$bad" = 0 ] || fail=1
fi
sudo grep -rih -E 'switching to WebSocket|Trying UDP|second channel|no answer from the ID server' /root/.local/share/logs 2>/dev/null | tail -40 > "$OUT/log-lines.txt" || true
[ "$fail" = 0 ] && res "ИТОГ: стенд пройден" || res "ИТОГ: стенд НЕ пройден"
exit $fail

#!/bin/bash
# Проверка минимальной macOS: у каждого Mach-O (и объектов в .a) minos не выше $1. Остальные аргументы - файлы и папки.
# Падает, если хоть один файл требует более новую macOS или minos не прочитан.
set -uo pipefail
MAX=$1; shift
ver() { awk -F. '{printf "%d%03d%03d\n", $1, $2, $3}' <<<"$1"; }
LIM=$(ver "$MAX"); bad=0; n=0; top=""
while IFS= read -r -d '' f; do
  file -b "$f" | grep -qE 'Mach-O|ar archive' || continue
  # LC_BUILD_VERSION: minos X; старый LC_VERSION_MIN_MACOSX: version X
  vs=$(otool -l "$f" 2>/dev/null | awk '/LC_BUILD_VERSION/{b=1} b&&/minos/{print $2; b=0} /LC_VERSION_MIN_MACOSX/{m=1} m&&/ version/{print $2; m=0}' | sort -u)
  [ -n "$vs" ] || { echo "::error::нет minos: $f"; bad=1; continue; }
  n=$((n+1))
  for v in $vs; do
    [ "$(ver "$v")" -le "$LIM" ] || { echo "::error::$f требует macOS $v (обещаем $MAX)"; bad=1; }
    [ -z "$top" ] || [ "$(ver "$v")" -gt "$(ver "$top")" ] && top=$v
  done
done < <(find "$@" -type f -print0)
echo "проверено файлов: $n, наибольший minos: ${top:-нет}, предел $MAX"
[ "$n" -gt 0 ] || { echo "::error::не найдено ни одного Mach-O"; exit 1; }
exit $bad

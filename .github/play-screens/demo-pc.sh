#!/usr/bin/env bash
# Демо-компьютер для снимков Google Play: рабочий стол XFCE с таблицей LibreOffice
# на виртуальном экране :99 и WorkDesk в режиме сервера. Все данные выдуманные.
# Вызывается из play-screenshots.yml, LOCALE = ru-RU | kk-KZ | en-US.
set -ex
LOC="${LOCALE:-ru-RU}"
case "$LOC" in
  ru*) L=ru; LANGV=ru_RU.UTF-8; L10N=libreoffice-l10n-ru ;;
  kk*) L=kk; LANGV=kk_KZ.UTF-8; L10N=libreoffice-l10n-kk ;;
  *)   L=en; LANGV=en_US.UTF-8; L10N= ;;
esac

sudo apt-get update -y
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  xvfb dbus-x11 xfce4 xfce4-terminal xfwm4 xfdesktop4 xfce4-panel thunar \
  libreoffice-calc $L10N fonts-dejavu fonts-noto-core wmctrl xdotool locales python3-openpyxl \
  ./pkg/workdesk-1.5.4-x86_64.deb
sudo locale-gen "$LANGV"
sudo systemctl stop workdesk || true
sudo systemctl disable workdesk || true
sudo pkill -f 'workdesk --' || true

# Таблица и файлы с выдуманными данными
python3 "$GITHUB_WORKSPACE/.github/play-screens/demo-data.py" "$L" "$HOME/demo"

# Панель XFCE без вопроса при первом запуске; LibreOffice без совета дня
mkdir -p ~/.config/xfce4/xfconf/xfce-perchannel-xml ~/.config/libreoffice/4/user
# без кнопки пользователя (имени учётной записи раннера) на панели
sed 's/value="actions"/value="separator"/' /etc/xdg/xfce4/panel/default.xml > ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml
cat > ~/.config/libreoffice/4/user/registrymodifications.xcu <<'XCU'
<?xml version="1.0" encoding="UTF-8"?>
<oor:items xmlns:oor="http://openoffice.org/2001/registry" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
<item oor:path="/org.openoffice.Office.Common/Misc"><prop oor:name="ShowTipOfTheDay" oor:op="fuse"><value>false</value></prop></item>
<item oor:path="/org.openoffice.Office.Common/Misc"><prop oor:name="FirstRun" oor:op="fuse"><value>false</value></prop></item>
<item oor:path="/org.openoffice.Setup/Office"><prop oor:name="ooSetupInstCompleted" oor:op="fuse"><value>true</value></prop></item>
<item oor:path="/org.openoffice.Office.Common/Misc"><prop oor:name="ShowDonation" oor:op="fuse"><value>false</value></prop></item>
</oor:items>
XCU

Xvfb :99 -screen 0 1600x900x24 -ac &
sleep 2
export DISPLAY=:99 LANG="$LANGV" LC_ALL="$LANGV" LANGUAGE="${LANGV%%.*}"
dbus-launch --exit-with-session startxfce4 > xfce.log 2>&1 &
sleep 12
soffice --calc --nologo --norestore "$HOME/demo/sheet.xlsx" > lo.log 2>&1 &
for i in $(seq 1 40); do wmctrl -l | grep -qi 'sheet\|xlsx' && break; sleep 2; done
wmctrl -l || true
WIN=$(wmctrl -l | grep -i 'sheet\|xlsx' | head -1 | cut -d' ' -f1)
[ -n "$WIN" ] && wmctrl -i -r "$WIN" -b add,maximized_vert,maximized_horz || true

# Файлы для кадра «Передача файлов» - в домашней папке, которую видит WorkDesk (root)
sudo mkdir -p /root
sudo cp -r "$HOME/demo/files/." /root/

xdotool mousemove 1100 620 || true
sudo -b env DISPLAY=:99 HOME=/root workdesk --server > host.log 2>&1
PASS="Demo-$(openssl rand -hex 4)"
echo "::add-mask::$PASS"
for i in $(seq 1 60); do
  ID=$(sudo env HOME=/root workdesk --get-id 2>/dev/null | tr -dc '0-9')
  [ -n "$ID" ] && break
  sleep 2
done
test -n "$ID"
sudo env HOME=/root workdesk --password "$PASS"
# курсор держим в середине таблицы (иначе после подключения он в углу с подсказкой меню)
nohup bash -c 'while true; do xdotool mousemove 1150 640; sleep 1; done' > /dev/null 2>&1 &
echo "PEER_ID=$ID" >> "$GITHUB_ENV"
echo "PEER_PASS=$PASS" >> "$GITHUB_ENV"
sleep 20
# Контрольный снимок рабочего стола демо-компьютера
mkdir -p "$GITHUB_WORKSPACE/shots"
import -window root "$GITHUB_WORKSPACE/shots/demo-desktop.png" 2>/dev/null || \
  xwd -root -silent | convert xwd:- "$GITHUB_WORKSPACE/shots/demo-desktop.png" 2>/dev/null || true

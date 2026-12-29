set sh1 to "launchctl unload -w /Library/LaunchDaemons/com.carriez.RustDesk_service.plist;"
set sh2 to "/bin/rm -f /Library/LaunchDaemons/com.carriez.RustDesk_service.plist;"
set sh3 to "/bin/rm -f /Library/LaunchAgents/com.carriez.RustDesk_server.plist;"
-- WorkDesk: sh4, sh5 - прежние метки тестовых сборок с ORG com.carriez (до перехода на kz.workdesk).
-- Это не шаблон: имя WorkDesk записано прямо, чужая программа удалённого доступа не затрагивается.
set sh4 to "launchctl unload -w /Library/LaunchDaemons/com.carriez.WorkDesk_service.plist 2>/dev/null;"
set sh5 to "/bin/rm -f /Library/LaunchDaemons/com.carriez.WorkDesk_service.plist /Library/LaunchAgents/com.carriez.WorkDesk_server.plist;"

set sh to sh1 & sh2 & sh3 & sh4 & sh5
do shell script sh with prompt "RustDesk wants to unload daemon" with administrator privileges

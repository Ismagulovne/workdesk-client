// WorkDesk: строки, которых нет в переводах RustDesk (src/lang/*.rs).
// Сначала берётся перевод из src/lang (если ключ там появится), иначе ru/kk/en отсюда,
// для остальных языков - английский. Новые фразы утверждает владелец (координатор 26.12.2026).

import '../common.dart';
import '../consts.dart';
import '../models/platform_model.dart';

const Map<String, Map<String, String>> _kWorkdeskStrings = {
  'wd_check_updates': {
    'ru': 'Проверить обновления',
    'kk': 'Жаңартуларды тексеру',
    'en': 'Check for updates',
  },
  'wd_scan_qr': {
    'ru': 'Сканировать QR-код',
    'kk': 'QR-кодты сканерлеу',
    'en': 'Scan QR code',
  },
  'wd_no_camera_permission': {
    'ru': 'Нет доступа к камере',
    'kk': 'Камераға рұқсат жоқ',
    'en': 'No camera access',
  },
  'wd_offline': {
    'ru': 'Нет подключения к интернету. Проверьте сеть и попробуйте снова.',
    'kk': 'Интернетке қосылым жоқ. Желіні тексеріп, қайталап көріңіз.',
    'en': 'No internet connection. Check your network and try again.',
  },
  // Как заголовок утверждённой страницы workdesk.kz/delete-account (ru/en); документы для kk - на русском
  'wd_delete_account': {
    'ru': 'Удаление аккаунта WorkDesk',
    'kk': 'WorkDesk аккаунтын жою',
    'en': 'Deleting a WorkDesk account',
  },
  'wd_license': {
    'ru': 'AGPL-3.0, исходный код: workdesk.kz/source',
    'kk': 'AGPL-3.0, бастапқы код: workdesk.kz/source',
    'en': 'AGPL-3.0, source code: workdesk.kz/source',
  },
  'wd_rustdesk': {
    'ru': 'Включает компоненты RustDesk © Purslane Tech Pte. Ltd.',
    'kk': 'RustDesk құрамдас бөліктері бар © Purslane Tech Pte. Ltd.',
    'en': 'Includes RustDesk components © Purslane Tech Pte. Ltd.',
  },
  // Обновления: ru/kk/en утверждены владельцем 29.12.2026 (handoffs play/workdesk/teksty-novaya-versiya.md),
  // остальные 17 языков - перевод сессии WorkDesk.
  // Mac, служба установлена: ru/kk/en утверждены владельцем 29.12.2026 (play/workdesk/teksty-mac-obnovlenie.md)
  'wd_mac_autostart': {
    'ru': 'WorkDesk запускается сам вместе с Mac.',
    'kk': 'WorkDesk Mac-пен бірге өзі іске қосылады.',
    'en': 'WorkDesk starts automatically with your Mac.',
    'uz': 'WorkDesk Mac bilan birga o\'zi ishga tushadi.',
    'ky': 'WorkDesk Mac менен кошо өзү иштей баштайт.',
    'uk': 'WorkDesk запускається сам разом із Mac.',
    'zh': 'WorkDesk 会随 Mac 自动启动。',
    'es': 'WorkDesk se inicia automáticamente con su Mac.',
    'hi': 'WorkDesk आपके Mac के साथ अपने आप शुरू होता है।',
    'ar': 'يبدأ WorkDesk تلقائيًا مع جهاز Mac.',
    'pt': 'O WorkDesk inicia automaticamente com o seu Mac.',
    'fr': 'WorkDesk démarre automatiquement avec votre Mac.',
    'de': 'WorkDesk startet automatisch mit Ihrem Mac.',
    'ja': 'WorkDesk は Mac の起動時に自動で起動します。',
    'tr': 'WorkDesk, Mac ile birlikte otomatik olarak başlar.',
    'ko': 'WorkDesk는 Mac과 함께 자동으로 시작됩니다.',
    'id': 'WorkDesk berjalan otomatis bersama Mac Anda.',
    'vi': 'WorkDesk tự khởi động cùng máy Mac.',
    'it': 'WorkDesk si avvia automaticamente con il Mac.',
    'pl': 'WorkDesk uruchamia się automatycznie razem z Makiem.',
  },
  'wd_upd_mac_service': {
    'ru': 'На Mac служба WorkDesk не даёт заменить программу. Перед заменой: значок WorkDesk в строке меню → «Остановить службу». После замены откройте WorkDesk и нажмите «Установить» в карточке службы.',
    'kk': 'Mac-та WorkDesk қызметі бағдарламаны ауыстыруға мүмкіндік бермейді. Ауыстыру алдында: мәзір жолындағы WorkDesk белгішесі → «Қызметті тоқтату». Ауыстырғаннан кейін WorkDesk-ті ашып, қызмет картасындағы «Орнату» түймесін басыңыз.',
    'en': 'On a Mac, the WorkDesk service keeps the app from being replaced. Before replacing it: WorkDesk icon in the menu bar → "Stop service". After replacing it, open WorkDesk and click "Install" on the service card.',
    'uz': 'Mac\'da WorkDesk xizmati dasturni almashtirishga yo\'l qo\'ymaydi. Almashtirishdan oldin: menyu satridagi WorkDesk belgisi → "Xizmatni to\'xtatish". Almashtirgandan keyin WorkDesk\'ni oching va xizmat kartasida "O\'rnatish" tugmasini bosing.',
    'ky': 'Mac\'та WorkDesk кызматы программаны алмаштырууга жол бербейт. Алмаштыруудан мурун: меню сабындагы WorkDesk белгиси → «Кызматты токтотуу». Алмаштыргандан кийин WorkDesk\'ти ачып, кызмат картасындагы «Орнотуу» баскычын басыңыз.',
    'uk': 'На Mac служба WorkDesk не дає замінити програму. Перед заміною: значок WorkDesk у рядку меню → «Зупинити службу». Після заміни відкрийте WorkDesk і натисніть «Встановити» в картці служби.',
    'zh': '在 Mac 上，WorkDesk 服务会阻止替换应用。替换前：点按菜单栏中的 WorkDesk 图标 →“停止服务”。替换后打开 WorkDesk，在服务卡片中点按“安装”。',
    'es': 'En Mac, el servicio de WorkDesk impide reemplazar la app. Antes de reemplazarla: icono de WorkDesk en la barra de menús → «Detener servicio». Después, abra WorkDesk y pulse «Instalar» en la tarjeta del servicio.',
    'hi': 'Mac पर WorkDesk सेवा ऐप को बदलने नहीं देती। बदलने से पहले: मेनू बार में WorkDesk आइकन → "सेवा रोकें"। बदलने के बाद WorkDesk खोलें और सेवा कार्ड में "इंस्टॉल करें" दबाएँ।',
    'ar': 'على Mac تمنع خدمة WorkDesk استبدال التطبيق. قبل الاستبدال: أيقونة WorkDesk في شريط القائمة ← «إيقاف الخدمة». بعد الاستبدال افتح WorkDesk واضغط «تثبيت» في بطاقة الخدمة.',
    'pt': 'No Mac, o serviço do WorkDesk impede a substituição do app. Antes de substituir: ícone do WorkDesk na barra de menus → "Parar serviço". Depois, abra o WorkDesk e clique em "Instalar" no cartão do serviço.',
    'fr': 'Sur Mac, le service WorkDesk empêche de remplacer l\'app. Avant le remplacement : icône WorkDesk dans la barre des menus → « Arrêter le service ». Ensuite, ouvrez WorkDesk et cliquez sur « Installer » dans la carte du service.',
    'de': 'Auf dem Mac verhindert der WorkDesk-Dienst, dass die App ersetzt wird. Vorher: WorkDesk-Symbol in der Menüleiste → „Vermittlungsdienst stoppen“. Danach WorkDesk öffnen und in der Dienst-Karte auf „Installieren“ klicken.',
    'ja': 'Mac では WorkDesk のサービスがアプリの置き換えを妨げます。置き換える前に、メニューバーの WorkDesk アイコン →「サービスを停止」。置き換えた後、WorkDesk を開き、サービスのカードで「インストール」をクリックしてください。',
    'tr': 'Mac\'te WorkDesk hizmeti uygulamanın değiştirilmesini engeller. Değiştirmeden önce: menü çubuğundaki WorkDesk simgesi → "Servisi Durdur". Değiştirdikten sonra WorkDesk\'i açın ve hizmet kartında "Yükle"ye tıklayın.',
    'ko': 'Mac에서는 WorkDesk 서비스 때문에 앱을 교체할 수 없습니다. 교체 전: 메뉴 막대의 WorkDesk 아이콘 → \'서비스 중지\'. 교체 후 WorkDesk를 열고 서비스 카드에서 \'설치하기\'를 클릭하세요.',
    'id': 'Di Mac, layanan WorkDesk mencegah aplikasi diganti. Sebelum mengganti: ikon WorkDesk di bilah menu → "Hentikan Layanan". Setelah mengganti, buka WorkDesk dan klik "Instal" di kartu layanan.',
    'vi': 'Trên Mac, dịch vụ WorkDesk ngăn thay thế ứng dụng. Trước khi thay: biểu tượng WorkDesk trên thanh menu → "Dừng dịch vụ". Sau khi thay, mở WorkDesk và bấm "Cài đặt" trên thẻ dịch vụ.',
    'it': 'Su Mac il servizio WorkDesk impedisce di sostituire l\'app. Prima della sostituzione: icona WorkDesk nella barra dei menu → «Arresta servizio». Dopo, apri WorkDesk e fai clic su «Installa» nella scheda del servizio.',
    'pl': 'Na Macu usługa WorkDesk nie pozwala zastąpić aplikacji. Przed zamianą: ikona WorkDesk na pasku menu → „Zatrzymaj usługę”. Po zamianie otwórz WorkDesk i kliknij „Zainstaluj” na karcie usługi.',
  },
  'wd_claude_ask_command': {
    'ru': 'Команда',
    'kk': 'Команда',
    'en': 'Command',
  },
  'wd_claude_ask_file': {
    'ru': 'Файл',
    'kk': 'Файл',
    'en': 'File',
  },
  'wd_claude_ask_content': {
    'ru': 'Содержимое',
    'kk': 'Мазмұны',
    'en': 'Content',
  },
  'wd_claude_ask_was': {
    'ru': 'Было',
    'kk': 'Бұрын',
    'en': 'Before',
  },
  'wd_claude_ask_became': {
    'ru': 'Стало',
    'kk': 'Кейін',
    'en': 'After',
  },
  'wd_claude_ask_hidden': {
    'ru': 'В тексте есть невидимые символы ({n}), они отмечены ⟦U+…⟧. Проверьте внимательно.',
    'kk': 'Мәтінде көрінбейтін таңбалар бар ({n}), олар ⟦U+…⟧ деп белгіленген. Мұқият тексеріңіз.',
    'en': 'The text contains invisible characters ({n}), marked ⟦U+…⟧. Check carefully.',
  },
  'wd_claude_ask_scroll': {
    'ru': 'Прокрутите до конца, чтобы разрешить',
    'kk': 'Рұқсат беру үшін соңына дейін айналдырыңыз',
    'en': 'Scroll to the end to allow',
  },
  'wd_claude_ask_closed': {
    'ru': 'Вопрос закрыт: {reason}',
    'kk': 'Сұрақ жабылды: {reason}',
    'en': 'Question closed: {reason}',
  },
  // агент на компьютере ниже 0.2 (q-wd-frazy2, пункт 16)
  'wd_claude_agent_outdated': {
    'ru': 'Агент на компьютере устарел ({version}). Скачайте новый на workdesk.kz/download',
    'kk': 'Компьютердегі агент ескірген ({version}). Жаңасын workdesk.kz/download сайтынан жүктеп алыңыз',
    'en': 'The agent on the computer is out of date ({version}). Download the new one at workdesk.kz/download',
  },
  // причины закрытия вопроса по коду из ask_closed (утверждены владельцем 30.12.2026)
  'wd_claude_reason_no_answer': {
    'ru': 'Нет ответа с телефона. Действие не выполнено.',
    'kk': 'Телефоннан жауап жоқ. Әрекет орындалмады.',
    'en': 'No answer from the phone. The action was not performed.',
  },
  'wd_claude_reason_interrupted': {
    'ru': 'Сеанс прерван',
    'kk': 'Сеанс үзілді',
    'en': 'Session interrupted',
  },
  'wd_claude_too_large': {
    'ru': 'Ответ слишком большой, чтобы показать его на телефоне',
    'kk': 'Жауап телефонда көрсету үшін тым үлкен',
    'en': 'The response is too large to show on the phone',
  },
  'wd_upd_banner': {
    'ru': 'Есть новая версия WorkDesk {version}.',
    'kk': 'WorkDesk-тің жаңа нұсқасы шықты: {version}.',
    'en': 'A new version of WorkDesk is available: {version}.',
    'uz': 'WorkDesk\'ning yangi versiyasi chiqdi: {version}.',
    'ky': 'WorkDesk\'тин жаңы версиясы чыкты: {version}.',
    'uk': 'Доступна нова версія WorkDesk {version}.',
    'zh': 'WorkDesk 新版本 {version} 已发布。',
    'es': 'Hay una nueva versión de WorkDesk: {version}.',
    'hi': 'WorkDesk का नया संस्करण उपलब्ध है: {version}।',
    'ar': 'يتوفر إصدار جديد من WorkDesk: {version}.',
    'pt': 'Há uma nova versão do WorkDesk: {version}.',
    'fr': 'Une nouvelle version de WorkDesk est disponible : {version}.',
    'de': 'Eine neue Version von WorkDesk ist verfügbar: {version}.',
    'ja': 'WorkDesk の新しいバージョン {version} があります。',
    'tr': 'WorkDesk\'in yeni sürümü çıktı: {version}.',
    'ko': 'WorkDesk 새 버전이 있습니다: {version}.',
    'id': 'Versi baru WorkDesk tersedia: {version}.',
    'vi': 'Đã có phiên bản WorkDesk mới: {version}.',
    'it': 'È disponibile una nuova versione di WorkDesk: {version}.',
    'pl': 'Dostępna jest nowa wersja WorkDesk: {version}.',
  },
  'wd_upd_download': {
    'ru': 'Скачать',
    'kk': 'Жүктеп алу',
    'en': 'Download',
    'uz': 'Yuklab olish',
    'ky': 'Жүктөп алуу',
    'uk': 'Завантажити',
    'zh': '下载',
    'es': 'Descargar',
    'hi': 'डाउनलोड करें',
    'ar': 'تنزيل',
    'pt': 'Baixar',
    'fr': 'Télécharger',
    'de': 'Herunterladen',
    'ja': 'ダウンロード',
    'tr': 'İndir',
    'ko': '다운로드',
    'id': 'Unduh',
    'vi': 'Tải xuống',
    'it': 'Scarica',
    'pl': 'Pobierz',
  },
  'wd_upd_later': {
    'ru': 'Позже',
    'kk': 'Кейінірек',
    'en': 'Later',
    'uz': 'Keyinroq',
    'ky': 'Кийинчерээк',
    'uk': 'Пізніше',
    'zh': '稍后',
    'es': 'Más tarde',
    'hi': 'बाद में',
    'ar': 'لاحقًا',
    'pt': 'Mais tarde',
    'fr': 'Plus tard',
    'de': 'Später',
    'ja': '後で',
    'tr': 'Daha sonra',
    'ko': '나중에',
    'id': 'Nanti',
    'vi': 'Để sau',
    'it': 'Più tardi',
    'pl': 'Później',
  },
  'wd_upd_avail_title': {
    'ru': 'Доступно обновление',
    'kk': 'Жаңарту бар',
    'en': 'Update available',
    'uz': 'Yangilanish mavjud',
    'ky': 'Жаңыртуу бар',
    'uk': 'Доступне оновлення',
    'zh': '有可用更新',
    'es': 'Actualización disponible',
    'hi': 'अपडेट उपलब्ध है',
    'ar': 'يتوفر تحديث',
    'pt': 'Atualização disponível',
    'fr': 'Mise à jour disponible',
    'de': 'Update verfügbar',
    'ja': 'アップデートがあります',
    'tr': 'Güncelleme var',
    'ko': '업데이트 가능',
    'id': 'Pembaruan tersedia',
    'vi': 'Có bản cập nhật',
    'it': 'Aggiornamento disponibile',
    'pl': 'Dostępna aktualizacja',
  },
  'wd_upd_avail_text': {
    'ru': 'Новая версия WorkDesk {version} от {date}, у вас - {cur_version} от {cur_date}. Файл откроется в браузере, после скачивания установите его поверх текущей версии.',
    'kk': 'WorkDesk-тің жаңа нұсқасы: {version}, {date}. Сізде - {cur_version}, {cur_date}. Файл браузерде ашылады, жүктеп алған соң оны қазіргі нұсқаның үстінен орнатыңыз.',
    'en': 'New WorkDesk version {version} from {date}, you have {cur_version} from {cur_date}. The file opens in your browser; after downloading, install it over the current version.',
    'uz': 'WorkDesk\'ning yangi versiyasi: {version}, {date}. Sizda - {cur_version}, {cur_date}. Fayl brauzerda ochiladi, yuklab olgach uni joriy versiya ustidan o\'rnating.',
    'ky': 'WorkDesk\'тин жаңы версиясы: {version}, {date}. Сизде - {cur_version}, {cur_date}. Файл браузерде ачылат, жүктөп алгандан кийин аны учурдагы версиянын үстүнөн орнотуңуз.',
    'uk': 'Нова версія WorkDesk {version} від {date}, у вас - {cur_version} від {cur_date}. Файл відкриється в браузері, після завантаження встановіть його поверх поточної версії.',
    'zh': 'WorkDesk 新版本 {version}（{date}），您当前为 {cur_version}（{cur_date}）。文件将在浏览器中打开，下载后直接覆盖安装当前版本。',
    'es': 'Nueva versión de WorkDesk {version} del {date}; tiene la {cur_version} del {cur_date}. El archivo se abrirá en el navegador; después de descargarlo, instálelo sobre la versión actual.',
    'hi': 'WorkDesk का नया संस्करण {version} ({date}), आपके पास {cur_version} ({cur_date}) है। फ़ाइल ब्राउज़र में खुलेगी, डाउनलोड के बाद इसे मौजूदा संस्करण के ऊपर इंस्टॉल करें।',
    'ar': 'إصدار جديد من WorkDesk {version} بتاريخ {date}، ولديك {cur_version} بتاريخ {cur_date}. سيُفتح الملف في المتصفح، وبعد التنزيل ثبّته فوق الإصدار الحالي.',
    'pt': 'Nova versão do WorkDesk {version} de {date}; você tem a {cur_version} de {cur_date}. O arquivo abre no navegador; depois de baixar, instale-o sobre a versão atual.',
    'fr': 'Nouvelle version de WorkDesk {version} du {date}, vous avez la {cur_version} du {cur_date}. Le fichier s\'ouvre dans le navigateur ; après le téléchargement, installez-le par-dessus la version actuelle.',
    'de': 'Neue WorkDesk-Version {version} vom {date}, Sie haben {cur_version} vom {cur_date}. Die Datei wird im Browser geöffnet; installieren Sie sie nach dem Herunterladen über die aktuelle Version.',
    'ja': 'WorkDesk の新しいバージョン {version}（{date}）があります。現在のバージョンは {cur_version}（{cur_date}）です。ファイルはブラウザで開きます。ダウンロード後、現在のバージョンに上書きしてインストールしてください。',
    'tr': 'Yeni WorkDesk sürümü {version} ({date}), sizdeki {cur_version} ({cur_date}). Dosya tarayıcıda açılır; indirdikten sonra mevcut sürümün üzerine kurun.',
    'ko': 'WorkDesk 새 버전 {version}({date}), 현재 버전 {cur_version}({cur_date}). 파일은 브라우저에서 열립니다. 다운로드한 후 현재 버전 위에 설치하세요.',
    'id': 'Versi baru WorkDesk {version} tanggal {date}, Anda memakai {cur_version} tanggal {cur_date}. File akan terbuka di browser; setelah diunduh, instal di atas versi saat ini.',
    'vi': 'Phiên bản WorkDesk mới {version} ngày {date}, bạn đang dùng {cur_version} ngày {cur_date}. Tệp sẽ mở trong trình duyệt; sau khi tải xuống, hãy cài đặt đè lên phiên bản hiện tại.',
    'it': 'Nuova versione di WorkDesk {version} del {date}, hai la {cur_version} del {cur_date}. Il file si apre nel browser; dopo il download, installalo sopra la versione attuale.',
    'pl': 'Nowa wersja WorkDesk {version} z {date}, masz {cur_version} z {cur_date}. Plik otworzy się w przeglądarce; po pobraniu zainstaluj go na obecną wersję.',
  },
  'wd_upd_latest_title': {
    'ru': 'Установлена последняя версия',
    'kk': 'Соңғы нұсқа орнатылған',
    'en': 'You have the latest version',
    'uz': 'Eng so\'nggi versiya o\'rnatilgan',
    'ky': 'Акыркы версия орнотулган',
    'uk': 'Встановлено останню версію',
    'zh': '已是最新版本',
    'es': 'Tiene la versión más reciente',
    'hi': 'नवीनतम संस्करण इंस्टॉल है',
    'ar': 'لديك أحدث إصدار',
    'pt': 'Você tem a versão mais recente',
    'fr': 'Vous avez la dernière version',
    'de': 'Sie haben die neueste Version',
    'ja': '最新バージョンです',
    'tr': 'En son sürüm yüklü',
    'ko': '최신 버전입니다',
    'id': 'Anda memakai versi terbaru',
    'vi': 'Bạn đang dùng phiên bản mới nhất',
    'it': 'Hai l\'ultima versione',
    'pl': 'Masz najnowszą wersję',
  },
  'wd_upd_latest_text': {
    'ru': 'У вас WorkDesk {cur_version} от {cur_date} - самая свежая.',
    'kk': 'Сізде WorkDesk {cur_version}, {cur_date} - ең жаңа нұсқа.',
    'en': 'You have WorkDesk {cur_version} from {cur_date}, the latest one.',
    'uz': 'Sizda WorkDesk {cur_version}, {cur_date} - eng so\'nggi versiya.',
    'ky': 'Сизде WorkDesk {cur_version}, {cur_date} - эң жаңы версия.',
    'uk': 'У вас WorkDesk {cur_version} від {cur_date} - найновіша.',
    'zh': '您的 WorkDesk {cur_version}（{cur_date}）已是最新版本。',
    'es': 'Tiene WorkDesk {cur_version} del {cur_date}, la más reciente.',
    'hi': 'आपके पास WorkDesk {cur_version} ({cur_date}) है, यही नवीनतम है।',
    'ar': 'لديك WorkDesk {cur_version} بتاريخ {cur_date}، وهو الأحدث.',
    'pt': 'Você tem o WorkDesk {cur_version} de {cur_date}, a mais recente.',
    'fr': 'Vous avez WorkDesk {cur_version} du {cur_date}, la plus récente.',
    'de': 'Sie haben WorkDesk {cur_version} vom {cur_date}, die neueste.',
    'ja': 'WorkDesk {cur_version}（{cur_date}）は最新です。',
    'tr': 'Sizdeki WorkDesk {cur_version} ({cur_date}) en yeni sürüm.',
    'ko': 'WorkDesk {cur_version}({cur_date})은(는) 최신 버전입니다.',
    'id': 'Anda memakai WorkDesk {cur_version} tanggal {cur_date}, versi terbaru.',
    'vi': 'Bạn đang dùng WorkDesk {cur_version} ngày {cur_date}, bản mới nhất.',
    'it': 'Hai WorkDesk {cur_version} del {cur_date}, la più recente.',
    'pl': 'Masz WorkDesk {cur_version} z {cur_date}, najnowszą.',
  },
  'wd_upd_none_title': {
    'ru': 'Обновление WorkDesk',
    'kk': 'WorkDesk жаңартуы',
    'en': 'WorkDesk update',
    'uz': 'WorkDesk yangilanishi',
    'ky': 'WorkDesk жаңыртуусу',
    'uk': 'Оновлення WorkDesk',
    'zh': 'WorkDesk 更新',
    'es': 'Actualización de WorkDesk',
    'hi': 'WorkDesk अपडेट',
    'ar': 'تحديث WorkDesk',
    'pt': 'Atualização do WorkDesk',
    'fr': 'Mise à jour de WorkDesk',
    'de': 'WorkDesk-Update',
    'ja': 'WorkDesk のアップデート',
    'tr': 'WorkDesk güncellemesi',
    'ko': 'WorkDesk 업데이트',
    'id': 'Pembaruan WorkDesk',
    'vi': 'Cập nhật WorkDesk',
    'it': 'Aggiornamento di WorkDesk',
    'pl': 'Aktualizacja WorkDesk',
  },
  'wd_upd_none_text': {
    'ru': 'Для этой системы на сервере пока нет файла обновления.',
    'kk': 'Бұл жүйе үшін серверде әзірге жаңарту файлы жоқ.',
    'en': 'There is no update file for this system on the server yet.',
    'uz': 'Serverda bu tizim uchun hozircha yangilanish fayli yo\'q.',
    'ky': 'Серверде бул система үчүн азырынча жаңыртуу файлы жок.',
    'uk': 'Для цієї системи на сервері поки немає файлу оновлення.',
    'zh': '服务器上暂无适用于此系统的更新文件。',
    'es': 'Todavía no hay un archivo de actualización para este sistema en el servidor.',
    'hi': 'सर्वर पर इस सिस्टम के लिए अभी कोई अपडेट फ़ाइल नहीं है।',
    'ar': 'لا يوجد على الخادم ملف تحديث لهذا النظام بعد.',
    'pt': 'Ainda não há arquivo de atualização para este sistema no servidor.',
    'fr': 'Il n\'y a pas encore de fichier de mise à jour pour ce système sur le serveur.',
    'de': 'Für dieses System gibt es auf dem Server noch keine Update-Datei.',
    'ja': 'このシステム用のアップデートファイルはまだサーバーにありません。',
    'tr': 'Sunucuda bu sistem için henüz güncelleme dosyası yok.',
    'ko': '서버에 아직 이 시스템용 업데이트 파일이 없습니다.',
    'id': 'Belum ada file pembaruan untuk sistem ini di server.',
    'vi': 'Máy chủ chưa có tệp cập nhật cho hệ thống này.',
    'it': 'Sul server non c\'è ancora un file di aggiornamento per questo sistema.',
    'pl': 'Na serwerze nie ma jeszcze pliku aktualizacji dla tego systemu.',
  },
  'wd_upd_err_title': {
    'ru': 'Не удалось проверить обновления',
    'kk': 'Жаңартуларды тексеру мүмкін болмады',
    'en': 'Could not check for updates',
    'uz': 'Yangilanishlarni tekshirib bo\'lmadi',
    'ky': 'Жаңыртууларды текшерүү мүмкүн болбоду',
    'uk': 'Не вдалося перевірити оновлення',
    'zh': '无法检查更新',
    'es': 'No se pudieron buscar actualizaciones',
    'hi': 'अपडेट की जाँच नहीं हो सकी',
    'ar': 'تعذّر التحقق من التحديثات',
    'pt': 'Não foi possível verificar atualizações',
    'fr': 'Impossible de vérifier les mises à jour',
    'de': 'Updates konnten nicht geprüft werden',
    'ja': 'アップデートを確認できませんでした',
    'tr': 'Güncellemeler denetlenemedi',
    'ko': '업데이트를 확인할 수 없습니다',
    'id': 'Tidak dapat memeriksa pembaruan',
    'vi': 'Không thể kiểm tra cập nhật',
    'it': 'Impossibile verificare gli aggiornamenti',
    'pl': 'Nie udało się sprawdzić aktualizacji',
  },
  'wd_upd_err_text': {
    'ru': 'Сервер WorkDesk не ответил. Проверьте подключение к интернету и попробуйте позже.',
    'kk': 'WorkDesk сервері жауап бермеді. Интернетке қосылымды тексеріп, кейінірек қайталап көріңіз.',
    'en': 'The WorkDesk server did not respond. Check your internet connection and try again later.',
    'uz': 'WorkDesk serveri javob bermadi. Internet ulanishini tekshiring va keyinroq qayta urinib ko\'ring.',
    'ky': 'WorkDesk сервери жооп берген жок. Интернетке туташууну текшерип, кийинчерээк кайра аракет кылыңыз.',
    'uk': 'Сервер WorkDesk не відповів. Перевірте підключення до інтернету та спробуйте пізніше.',
    'zh': 'WorkDesk 服务器没有响应。请检查网络连接，稍后再试。',
    'es': 'El servidor de WorkDesk no respondió. Compruebe su conexión a internet e inténtelo más tarde.',
    'hi': 'WorkDesk सर्वर ने जवाब नहीं दिया। अपना इंटरनेट कनेक्शन जाँचें और बाद में फिर कोशिश करें।',
    'ar': 'لم يستجب خادم WorkDesk. تحقّق من اتصالك بالإنترنت وحاول لاحقًا.',
    'pt': 'O servidor do WorkDesk não respondeu. Verifique sua conexão com a internet e tente mais tarde.',
    'fr': 'Le serveur WorkDesk n\'a pas répondu. Vérifiez votre connexion internet et réessayez plus tard.',
    'de': 'Der WorkDesk-Server hat nicht geantwortet. Prüfen Sie Ihre Internetverbindung und versuchen Sie es später erneut.',
    'ja': 'WorkDesk サーバーから応答がありません。インターネット接続を確認して、後でもう一度お試しください。',
    'tr': 'WorkDesk sunucusu yanıt vermedi. İnternet bağlantınızı kontrol edip daha sonra tekrar deneyin.',
    'ko': 'WorkDesk 서버가 응답하지 않았습니다. 인터넷 연결을 확인하고 나중에 다시 시도하세요.',
    'id': 'Server WorkDesk tidak merespons. Periksa koneksi internet Anda dan coba lagi nanti.',
    'vi': 'Máy chủ WorkDesk không phản hồi. Hãy kiểm tra kết nối internet và thử lại sau.',
    'it': 'Il server WorkDesk non ha risposto. Controlla la connessione a internet e riprova più tardi.',
    'pl': 'Serwer WorkDesk nie odpowiedział. Sprawdź połączenie z internetem i spróbuj później.',
  },
  'wd_upd_all': {
    'ru': 'Все версии',
    'kk': 'Барлық нұсқалар',
    'en': 'All versions',
    'uz': 'Barcha versiyalar',
    'ky': 'Бардык версиялар',
    'uk': 'Усі версії',
    'zh': '所有版本',
    'es': 'Todas las versiones',
    'hi': 'सभी संस्करण',
    'ar': 'كل الإصدارات',
    'pt': 'Todas as versões',
    'fr': 'Toutes les versions',
    'de': 'Alle Versionen',
    'ja': 'すべてのバージョン',
    'tr': 'Tüm sürümler',
    'ko': '모든 버전',
    'id': 'Semua versi',
    'vi': 'Tất cả phiên bản',
    'it': 'Tutte le versioni',
    'pl': 'Wszystkie wersje',
  },
  'wd_upd_close': {
    'ru': 'Закрыть',
    'kk': 'Жабу',
    'en': 'Close',
    'uz': 'Yopish',
    'ky': 'Жабуу',
    'uk': 'Закрити',
    'zh': '关闭',
    'es': 'Cerrar',
    'hi': 'बंद करें',
    'ar': 'إغلاق',
    'pt': 'Fechar',
    'fr': 'Fermer',
    'de': 'Schließen',
    'ja': '閉じる',
    'tr': 'Kapat',
    'ko': '닫기',
    'id': 'Tutup',
    'vi': 'Đóng',
    'it': 'Chiudi',
    'pl': 'Zamknij',
  },

};

String _workdeskLang() {
  var l = '';
  try {
    l = bind.mainGetLocalOption(key: kCommConfKeyLang);
  } catch (_) {}
  if (l.isEmpty || l == 'default') l = localeName;
  l = l.toLowerCase().replaceAll('_', '-');
  if (l.startsWith('ru')) return 'ru';
  if (l.startsWith('kk') || l.startsWith('kz')) return 'kk';
  // Китайский: только упрощённый (zh-cn, zh-hans, zh-sg); zh-tw и zh-hk - английский
  if (l.startsWith('zh')) return RegExp(r'^zh(-(cn|hans|sg)|$)').hasMatch(l) ? 'zh' : 'en';
  if (l.startsWith('ua')) return 'uk';
  final two = l.length >= 2 ? l.substring(0, 2) : l;
  return _kWorkdeskLangs.contains(two) ? two : 'en';
}

// Языки сайта и консоли WorkDesk; у строки без перевода на язык - английский
const _kWorkdeskLangs = {
  'ru', 'kk', 'en', 'uz', 'ky', 'uk', 'zh', 'es', 'hi', 'ar',
  'pt', 'fr', 'de', 'ja', 'tr', 'ko', 'id', 'vi', 'it', 'pl'
};

/// Перевод строки WorkDesk: src/lang, затем язык отсюда, иначе английский.
String wdTr(String key) {
  final t = translate(key);
  if (t != key) return t;
  final m = _kWorkdeskStrings[key];
  if (m == null) return key;
  return m[_workdeskLang()] ?? m['en']!;
}

/// Перевод с подстановкой: wdTrArgs('wd_upd_banner', {'version': '1.5.5'})
String wdTrArgs(String key, Map<String, String> args) {
  var t = wdTr(key);
  args.forEach((k, v) => t = t.replaceAll('{$k}', v));
  return t;
}

/// Ошибка «нет сети» (DNS, сеть недоступна) - понятный текст вместо системного.
bool wdIsOfflineError(String text) {
  final t = text.toLowerCase();
  return t.contains('failed to lookup address') ||
      t.contains('no address associated with hostname') ||
      t.contains('temporary failure in name resolution') ||
      t.contains('nodename nor servname') ||
      t.contains('network is unreachable');
}

/// Страница удаления аккаунта на языке документов сайта (ru/kk/ky - русская редакция, иначе английская).
String wdDeleteAccountUrl() =>
    const {'ru', 'kk', 'ky'}.contains(_workdeskLang()) ? 'https://workdesk.kz/delete-account' : 'https://workdesk.kz/en/delete-account';

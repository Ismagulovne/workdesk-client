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
    'kk': 'Удаление аккаунта WorkDesk',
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
};

String _workdeskLang() {
  var l = '';
  try {
    l = bind.mainGetLocalOption(key: kCommConfKeyLang);
  } catch (_) {}
  if (l.isEmpty || l == 'default') l = localeName;
  l = l.toLowerCase();
  if (l.startsWith('ru')) return 'ru';
  if (l.startsWith('kk') || l.startsWith('kz')) return 'kk';
  return 'en';
}

/// Перевод строки WorkDesk: src/lang, затем ru/kk/en отсюда, иначе английский.
String wdTr(String key) {
  final t = translate(key);
  if (t != key) return t;
  final m = _kWorkdeskStrings[key];
  if (m == null) return key;
  return m[_workdeskLang()] ?? m['en']!;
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
    _workdeskLang() == 'en' ? 'https://workdesk.kz/en/delete-account' : 'https://workdesk.kz/delete-account';

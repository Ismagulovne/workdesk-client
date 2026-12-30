// WorkDesk: проверка обновлений из окна настроек (добавлено prepare_fork.py).
// Сервер WorkDesk отдает последнюю сборку для платформы: GET <api-server>/api/workdesk/update?platform=...
// Сравнение — по дате сборки (у всех сборок одна версия RustDesk), скачивание — в системном браузере.
import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'workdesk_strings.dart';
import '../common.dart';
import '../consts.dart';

import '../models/platform_model.dart';
import 'workdesk_edition.dart';

/// Сборка для Google Play (--dart-define=WORKDESK_PLAY=true): обновления только через магазин
/// (правило Play и решение владельца 24.11). Вкладка Claude — только в WorkDesk AI (kWorkdeskAi).
const bool kWorkdeskPlay = bool.fromEnvironment('WORKDESK_PLAY');

/// Процессор сборки: arm64 или x86_64 (сервер подбирает dmg для Mac; остальным не мешает)
String _workdeskArch() {
  final a = Abi.current().toString();
  return a.endsWith('arm64') ? 'arm64' : a.endsWith('x64') ? 'x86_64' : a.split('_').last;
}

String _workdeskPlatform() {
  if (Platform.isAndroid) return 'android';
  if (Platform.isWindows) return 'windows';
  if (Platform.isLinux) return 'linux';
  if (Platform.isMacOS) return 'macos';
  return 'other';
}

/// Ответ сервера: последняя сборка для этой системы и процессора.
Future<Map<String, dynamic>> _workdeskFetchUpdate() async {
  final api = (await bind.mainGetApiServer()).trim();
  if (api.isEmpty) throw Exception('no api server');
  // WorkDesk AI проверяет свои сборки (сервер отдает их только вошедшим, по токену учетной записи)
  final edition = kWorkdeskAi ? '&edition=ai' : '';
  final r = await http
      .get(Uri.parse('$api/api/workdesk/update?platform=${_workdeskPlatform()}&arch=${_workdeskArch()}$edition'),
          headers: kWorkdeskAi ? getHttpHeaders() : null)
      .timeout(const Duration(seconds: 15));
  if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
  return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
}

/// Дата сборки «2026-12-29 17:32» - дата в формате системы (без времени); не разобралась - как есть.
String workdeskFormatBuildDate(String build) {
  final d = DateTime.tryParse(build.trim());
  if (d == null) return build;
  try {
    return DateFormat.yMd(Intl.canonicalizedLocale(Platform.localeName.split('.').first)).format(d);
  } catch (_) {
    try {
      return DateFormat.yMd().format(d);
    } catch (_) {
      return build.split(' ').first;
    }
  }
}

/// Проверяет обновление и показывает окно с результатом.
Future<void> workdeskCheckUpdate(BuildContext context) async {
  if (kWorkdeskPlay) {
    // Обновление — только через Google Play: открываем страницу приложения в магазине
    final market = Uri.parse('market://details?id=kz.workdesk.app');
    if (!await launchUrl(market, mode: LaunchMode.externalApplication)) {
      await launchUrl(Uri.parse('https://play.google.com/store/apps/details?id=kz.workdesk.app'), mode: LaunchMode.externalApplication);
    }
    return;
  }
  final buildDate = (await bind.mainGetBuildDate()).trim();
  final version = (await bind.mainGetVersion()).trim();
  final cur = {'cur_version': version, 'cur_date': workdeskFormatBuildDate(buildDate)};
  String title;
  String text;
  String? url;
  String? page;
  try {
    final d = await _workdeskFetchUpdate();
    page = d['page'] as String?;
    final latest = (d['build'] ?? '').toString();
    if (d['url'] == null || latest.isEmpty) {
      title = kWorkdeskAi ? 'Обновление WorkDesk AI' : wdTr('wd_upd_none_title');
      text = kWorkdeskAi
          ? 'Сборок WorkDesk AI для этой системы нет, или вы не вошли: войдите в учетную запись WorkDesk.'
          : wdTr('wd_upd_none_text');
    } else if (latest.compareTo(buildDate) > 0) {
      title = wdTr('wd_upd_avail_title');
      text = wdTrArgs('wd_upd_avail_text', {
        'version': (d['version'] ?? '').toString(),
        'date': workdeskFormatBuildDate(latest),
        ...cur,
      });
      url = d['url'] as String?;
      _workdeskRemember(d);
      // Mac: работающая служба не даёт заменить WorkDesk.app - подсказываем порядок (заход владельца 29.12.2026)
      if (Platform.isMacOS && bind.mainIsInstalledDaemon(prompt: false)) {
        text = '$text\n\n${wdTr('wd_upd_mac_service')}';
      }
    } else {
      title = wdTr('wd_upd_latest_title');
      text = wdTrArgs('wd_upd_latest_text', cur);
    }
  } catch (_) {
    // Техническую причину не показываем: человеку нужна понятная фраза
    title = wdTr('wd_upd_err_title');
    text = wdTr('wd_upd_err_text');
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        if (page != null && url == null)
          TextButton(
              onPressed: () => launchUrl(Uri.parse(page!), mode: LaunchMode.externalApplication),
              child: Text(wdTr('wd_upd_all'))),
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(wdTr('wd_upd_close'))),
        if (url != null)
          FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                launchUrl(Uri.parse(url!), mode: LaunchMode.externalApplication);
              },
              child: Text(wdTr('wd_upd_download'))),
      ],
    ),
  );
}

// Строка «Есть новая версия» под ID: сервер спрашиваем не чаще раза в сутки, без сети - молча.
// Найденная версия хранится до следующей проверки; «Позже» скрывает её до следующей сборки.
const _kUpdLast = 'wd-update-last-check';
const _kUpdFound = 'wd-update-found';
const _kUpdLater = 'wd-update-later';
const _kUpdDay = Duration(hours: 24);

/// Новая версия для строки под ID: {version, build, page} или null.
class WorkdeskUpdateNotice {
  final String version;
  final String build;
  final String page;
  const WorkdeskUpdateNotice(this.version, this.build, this.page);
}

void _workdeskRemember(Map<String, dynamic> d) {
  final build = (d['build'] ?? '').toString();
  if (build.isEmpty) return;
  bind.mainSetLocalOption(
      key: _kUpdFound,
      value: jsonEncode({'version': (d['version'] ?? '').toString(), 'build': build, 'page': (d['page'] ?? '').toString()}));
}

/// Проверка для строки под ID. Выключена в сборке для Play и галкой «Проверять обновления при запуске».
Future<WorkdeskUpdateNotice?> workdeskUpdateNotice() async {
  if (kWorkdeskPlay || isWeb) return null;
  if (!mainGetLocalBoolOptionSync(kOptionEnableCheckUpdate)) return null;
  final buildDate = (await bind.mainGetBuildDate()).trim();
  final last = int.tryParse(bind.mainGetLocalOption(key: _kUpdLast)) ?? 0;
  final now = DateTime.now().millisecondsSinceEpoch;
  if (now - last >= _kUpdDay.inMilliseconds || now < last) {
    try {
      final d = await _workdeskFetchUpdate();
      await bind.mainSetLocalOption(key: _kUpdLast, value: '$now');
      if (d['url'] != null && (d['build'] ?? '').toString().isNotEmpty) {
        _workdeskRemember(d);
      } else {
        await bind.mainSetLocalOption(key: _kUpdFound, value: '');
      }
    } catch (_) {
      // без сети - молча, попробуем при следующей проверке
    }
  }
  try {
    final f = jsonDecode(bind.mainGetLocalOption(key: _kUpdFound)) as Map<String, dynamic>;
    final build = (f['build'] ?? '').toString();
    final version = (f['version'] ?? '').toString();
    if (build.isEmpty || version.isEmpty || build.compareTo(buildDate) <= 0) return null;
    if (bind.mainGetLocalOption(key: _kUpdLater) == build) return null;
    final page = (f['page'] ?? '').toString();
    return WorkdeskUpdateNotice(version, build, page.isEmpty ? 'https://workdesk.kz/download' : page);
  } catch (_) {
    return null;
  }
}

/// «Позже»: строка скрыта, пока на сервере не появится сборка новее этой.
Future<void> workdeskUpdateLater(WorkdeskUpdateNotice n) =>
    bind.mainSetLocalOption(key: _kUpdLater, value: n.build);

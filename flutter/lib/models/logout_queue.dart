// Выход без связи: токен стёрт на телефоне, но на сервере ещё действует. Помним его и отзываем, когда связь появится.
// Без Flutter и нативной библиотеки (проверяет flutter test).
import 'dart:convert';

class LogoutQueue {
  static const maxAge = Duration(days: 90);
  static const maxItems = 10;

  final Future<String> Function() read;
  final Future<void> Function(String) write;

  /// Отправляет /api/logout и возвращает код ответа.
  final Future<int> Function(Map<String, dynamic> item) post;
  final DateTime Function() now;
  LogoutQueue({required this.read, required this.write, required this.post, this.now = DateTime.now});

  bool _busy = false;
  Future<void> _turn = Future.value();

  /// Чтение с записью - по очереди, иначе выход, добавленный во время отправки, потерялся бы.
  Future<void> _change(List<Map<String, dynamic>> Function(List<Map<String, dynamic>>) f) {
    final r = _turn.then((_) async {
      final v = f(await items());
      await write(v.isEmpty ? '' : jsonEncode(v));
    });
    _turn = r.catchError((_) {});
    return r;
  }

  Future<List<Map<String, dynamic>>> items() async {
    try {
      final limit = now().subtract(maxAge).millisecondsSinceEpoch;
      return (jsonDecode(await read()) as List)
          .whereType<Map<String, dynamic>>()
          .where((e) => e['at'] is int && e['at'] > limit)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> add(String url, String token, String body) async {
    if (token.isEmpty) return;
    await _change((v) {
      v.add({'url': url, 'token': token, 'body': body, 'at': now().millisecondsSinceEpoch});
      return v.length > maxItems ? v.sublist(v.length - maxItems) : v;
    });
  }

  /// Сервер ответил, что токена больше нет (или его и не было), - забываем; нет связи или сбой сервера - оставляем.
  static bool settled(int status) => status >= 200 && status < 500 && status != 408 && status != 429;

  /// true - очередь пуста.
  Future<bool> flush() async {
    if (_busy) return false;
    _busy = true;
    try {
      await _change((v) => v); // просроченные и испорченные записи убираем с диска
      for (final item in await items()) {
        try {
          if (!settled(await post(item))) continue;
        } catch (_) {
          continue;
        }
        await _change((v) => v.where((e) => e['token'] != item['token']).toList());
      }
      return (await items()).isEmpty;
    } finally {
      _busy = false;
    }
  }
}

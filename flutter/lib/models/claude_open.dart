// WorkDesk+Claude: какой ответ сервера относится к какому open. Без Flutter и нативной библиотеки (проверяет flutter test).
import 'dart:async';
import 'dart:math';

/// Сервер возвращает номер запроса (req) в opened, exit и error. Прежний сервер номера не знает: с ним сеансы открываем
/// по одному, а после молчания переподключаемся - иначе поздний ответ достался бы следующему компьютеру.
class OpenRequests {
  static const lostText = 'Connection to the server lost';
  static const failedText = 'Could not open the session';

  final void Function(Map<String, dynamic>) send;
  final void Function() onStuck;
  final Duration timeout;
  OpenRequests({required this.send, required this.onStuck, this.timeout = const Duration(seconds: 20)});

  final _waiting = <String, Completer<String>>{};
  final _late = <String>{}; // ждать перестали, а ответ ещё может прийти
  final _sids = <String>{}; // наши сеансы этого соединения
  bool _echo = false; // сервер возвращает номера
  int _connection = 0;
  Future<void> _turn = Future.value();
  static final _random = Random.secure();

  Future<String> open(Map<String, dynamic> request) {
    final connection = _connection;
    if (_echo) return _start(request, connection);
    final r = _turn.then((_) => _start(request, connection));
    _turn = r.then((_) {}, onError: (_) {});
    return r;
  }

  Future<String> _start(Map<String, dynamic> request, int connection) async {
    if (connection != _connection) throw lostText;
    final req = List.generate(16, (_) => _random.nextInt(16).toRadixString(16)).join();
    final c = Completer<String>();
    _waiting[req] = c;
    send({...request, 'req': req});
    return c.future.timeout(timeout, onTimeout: () {
      _waiting.remove(req);
      if (_echo) {
        _late.add(req);
      } else {
        onStuck();
      }
      throw failedText;
    });
  }

  /// true - это ответ на open, страницам он не нужен.
  bool onMessage(Map<String, dynamic> m) {
    final t = m['t'];
    if (t != 'opened' && t != 'exit' && t != 'error') return false;
    final req = m['req'];
    if (req is String) {
      _echo = true;
      final c = _waiting.remove(req);
      if (c != null) return _finish(c, m);
      final late = _late.remove(req);
      if (t != 'opened') return late; // exit открытого сеанса - странице
      send({'t': 'close', 'sid': m['sid']});
      return true;
    }
    if (_echo || _waiting.isEmpty) return false;
    // без номера: ждёт ровно один; error и exit по другим сеансам - не ему
    if (t == 'error' && m['sid'] != null || t == 'exit' && _sids.contains('${m['sid']}')) return false;
    return _finish(_waiting.remove(_waiting.keys.first)!, m);
  }

  bool _finish(Completer<String> c, Map<String, dynamic> m) {
    if (m['t'] == 'opened') {
      _sids.add('${m['sid']}');
      c.complete('${m['sid']}');
    } else {
      c.completeError('${m['message'] ?? m['error'] ?? failedText}');
    }
    return true;
  }

  /// Соединение закрыто: ответов не будет, номера и сеансы начинаются заново.
  void lost() {
    _connection++;
    final waiting = _waiting.values.toList();
    _waiting.clear();
    _late.clear();
    _sids.clear();
    _echo = false;
    for (final c in waiting) {
      c.completeError(lostText);
    }
  }
}

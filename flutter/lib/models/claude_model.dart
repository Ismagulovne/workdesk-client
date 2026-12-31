// WorkDesk+Claude: соединение телефона с релеем workdesk.kz (протокол: console/docs/CLAUDE_RELAY.md).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'claude_open.dart';
import 'platform_model.dart';

class ClaudeAgent {
  final String device;
  final String hostname;
  final String os;
  final String claudeVersion;
  final String agentVersion;
  final bool claudeLoggedIn;
  final String cwd;

  ClaudeAgent.fromJson(Map<String, dynamic> j)
      : device = '${j['device'] ?? ''}',
        hostname = '${j['hostname'] ?? ''}',
        os = '${j['os'] ?? ''}',
        claudeVersion = '${j['claude_version'] ?? ''}',
        agentVersion = '${j['agent_version'] ?? ''}',
        claudeLoggedIn = j['claude_logged_in'] == true,
        cwd = '${j['cwd'] ?? ''}';

  String get title => hostname.isEmpty ? device : hostname;
}

/// Одно соединение на приложение; сеансы различаются по sid.
class ClaudeRelay extends ChangeNotifier {
  ClaudeRelay._();
  static final ClaudeRelay instance = ClaudeRelay._();

  WebSocket? _ws;
  bool connecting = false;
  String error = '';
  List<ClaudeAgent> agents = [];
  final _messages = StreamController<Map<String, dynamic>>.broadcast();
  late final _opens = OpenRequests(send: send, onStuck: _reconnect);
  Timer? _retry;
  bool _wanted = false;
  String _token = ''; // с каким токеном подключались
  int _attempt = 0; // отменённая попытка подключения не должна стать текущей

  Stream<Map<String, dynamic>> get messages => _messages.stream;
  bool get connected => _ws != null;

  static String _storedToken() => bind.mainGetLocalOption(key: 'access_token');

  static Future<Uri?> _url() async {
    final api = (await bind.mainGetApiServer()).trim();
    if (api.isEmpty) return null;
    final base = Uri.parse(api.endsWith('/') ? api.substring(0, api.length - 1) : api);
    return base.replace(
      scheme: base.scheme == 'http' ? 'ws' : 'wss',
      path: '${base.path}/api/claude/ws',
      queryParameters: {'role': 'phone'},
    );
  }

  Future<void> connect() async {
    final token = _storedToken();
    if (_ws != null || connecting) {
      if (token == _token) return;
      disconnect(); // соединение прежней учётной записи
    }
    _wanted = true;
    _token = token;
    if (token.isEmpty) {
      error = 'Sign in to your WorkDesk account';
      notifyListeners();
      return;
    }
    final attempt = ++_attempt;
    connecting = true;
    error = '';
    notifyListeners();
    try {
      final url = await _url();
      if (attempt != _attempt) return;
      if (url == null) {
        error = 'WorkDesk server is not set';
        return;
      }
      final ws = await WebSocket.connect(url.toString(), headers: {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 20));
      if (attempt != _attempt) {
        ws.close();
        return;
      }
      ws.pingInterval = const Duration(seconds: 20);
      _ws = ws;
      ws.listen((d) => _onData(ws, d), onDone: () => _onDone(ws), onError: (_) => _onDone(ws), cancelOnError: true);
    } catch (e) {
      if (attempt != _attempt) return;
      final expired = e is WebSocketException && '$e'.contains('401');
      error = expired ? 'WorkDesk session expired, sign in again' : 'No connection to the WorkDesk server';
      if (!expired) _scheduleRetry(); // с тем же токеном повторять незачем, новый вход заметит checkAccount
    } finally {
      if (attempt == _attempt) {
        connecting = false;
        notifyListeners();
      }
    }
  }

  /// Вошли, вышли или сменили учётную запись: прежнее соединение закрыть, с новым токеном подключиться.
  void checkAccount() {
    if (_storedToken() == _token) return;
    disconnect();
    connect();
  }

  void disconnect() {
    _wanted = false;
    _attempt++;
    connecting = false;
    _retry?.cancel();
    _lost();
  }

  /// Соединения больше нет: сеансы и вопросы на экранах закончились.
  void _lost() {
    final ws = _ws;
    _ws = null;
    ws?.close();
    agents = [];
    _opens.lost();
    if (ws != null) _messages.add({'t': 'disconnected'});
    notifyListeners();
  }

  void _reconnect() {
    if (_ws == null) return;
    _lost();
    _scheduleRetry();
  }

  void _scheduleRetry() {
    _retry?.cancel();
    if (_wanted) _retry = Timer(const Duration(seconds: 5), connect);
  }

  void _onDone(WebSocket ws) {
    if (identical(ws, _ws)) _reconnect(); // закрылось прежнее соединение - новое не трогаем
  }

  void _onData(WebSocket ws, dynamic data) {
    if (data is! String || !identical(ws, _ws)) return;
    Map<String, dynamic> m;
    try {
      m = jsonDecode(data) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (m['t'] == 'agents') {
      agents = ((m['items'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ClaudeAgent.fromJson)
          .toList();
      notifyListeners();
    }
    if (!_opens.onMessage(m)) _messages.add(m);
  }

  void send(Map<String, dynamic> m) => _ws?.add(jsonEncode(m));

  /// Открывает сеанс и возвращает его sid (из ответа агента `opened`).
  Future<String> open(String device, String mode,
      {String permission = 'default', String cwd = '', String resume = '', int cols = 80, int rows = 24}) async {
    if (_ws == null) throw OpenRequests.lostText;
    return _opens.open(
        {'t': 'open', 'device': device, 'mode': mode, 'permission': permission, 'cwd': cwd, 'resume': resume, 'cols': cols, 'rows': rows});
  }
}

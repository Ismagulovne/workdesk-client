// WorkDesk+Claude: логика окна разрешения без Flutter и нативной библиотеки (её проверяет flutter test в CI).
import 'dart:convert';

/// Символы, из-за которых текст может выглядеть не так, как выполняется: нулевой ширины, управление направлением,
/// BOM, мягкий перенос, теги Unicode, служебные, пробелы кроме обычного, половины суррогатных пар. Перевод строки и табуляция остаются как есть.
bool isHiddenChar(int c) {
  if (c == 0x0A || c == 0x09) return false;
  if (c < 0x20 || (c >= 0x7F && c <= 0x9F)) return true; // управляющие (в т.ч. \r, ESC)
  return c == 0x00AD || c == 0x034F || c == 0x061C || c == 0x115F || c == 0x1160 || c == 0x17B4 || c == 0x17B5 ||
      c == 0x00A0 || c == 0x1680 || (c >= 0x180B && c <= 0x180F) || (c >= 0x2000 && c <= 0x200F) ||
      (c >= 0x2028 && c <= 0x202F) || (c >= 0x205F && c <= 0x206F) || c == 0x2800 || c == 0x3000 || c == 0x3164 ||
      (c >= 0xD800 && c <= 0xDFFF) || (c >= 0xFE00 && c <= 0xFE0F) || c == 0xFEFF || c == 0xFFA0 ||
      (c >= 0xFFF0 && c <= 0xFFFB) || (c >= 0x1BCA0 && c <= 0x1BCA3) || (c >= 0x1D173 && c <= 0x1D17A) ||
      (c >= 0xE0000 && c <= 0xE0FFF);
}

/// Текст с явными отметками ⟦U+XXXX⟧ вместо невидимых символов; [found] - сколько найдено.
({String text, int found}) markHidden(String s) {
  final out = StringBuffer();
  var found = 0;
  for (final r in s.runes) {
    if (isHiddenChar(r)) {
      found++;
      out.write('⟦U+${r.toRadixString(16).toUpperCase().padLeft(4, '0')}⟧');
    } else {
      out.writeCharCode(r);
    }
  }
  return (text: out.toString(), found: found);
}

String _str(dynamic v) => v is String ? v : const JsonEncoder.withIndent('  ').convert(v);

/// Подписи разделов (переводит вызывающий).
class AskLabels {
  final String command, file, content, was, became;
  const AskLabels({this.command = 'Command', this.file = 'File', this.content = 'Content', this.was = 'Before', this.became = 'After'});
}

/// Один раздел окна. Подпись и текст уже с отметками невидимых символов: названия полей тоже присылает агент.
class AskSection {
  final String label;
  final String text;
  final int hidden;
  AskSection(String rawLabel, String rawText)
      : label = markHidden(rawLabel).text,
        text = markHidden(rawText).text,
        hidden = markHidden(rawLabel).found + markHidden(rawText).found;
}

/// Действие целиком, по разделам: команда, путь и содержимое, было/стало по каждой правке, затем все остальные поля
/// без сокращений.
List<AskSection> describeInput(dynamic input, [AskLabels l = const AskLabels()]) {
  final m = input is Map ? Map<String, dynamic>.from(input) : <String, dynamic>{'input': input};
  final out = <AskSection>[];
  void take(String key, String label) {
    if (m.containsKey(key)) out.add(AskSection(label, _str(m.remove(key))));
  }

  take('command', l.command);
  take('file_path', l.file);
  take('notebook_path', l.file);
  take('content', l.content);
  take('old_string', l.was);
  take('new_string', l.became);
  if (m['edits'] is List) {
    final edits = m.remove('edits') as List;
    if (edits.isEmpty) out.add(AskSection('edits', '[]'));
    for (var i = 0; i < edits.length; i++) {
      final e = edits[i] is Map ? Map<String, dynamic>.from(edits[i]) : <String, dynamic>{'edit': edits[i]};
      final n = '${i + 1}/${edits.length}';
      if (e.isEmpty) out.add(AskSection('edits $n', '{}'));
      if (e.containsKey('old_string')) out.add(AskSection('${l.was} $n', _str(e.remove('old_string'))));
      if (e.containsKey('new_string')) out.add(AskSection('${l.became} $n', _str(e.remove('new_string'))));
      for (final k in e.keys) out.add(AskSection('$k $n', _str(e[k])));
    }
  }
  for (final k in m.keys.toList()..sort()) out.add(AskSection(k, _str(m[k])));
  return out;
}

/// Агент ниже 0.2 (одно «Разрешить» на весь сеанс): предложить обновить. Номер сравнивается по числам
/// (0.10.0 новее 0.2.0); пустой или непонятный номер - false, подсказки нет.
bool agentOutdated(String version, {List<int> min = const [0, 2, 0]}) {
  final m = RegExp(r'^v?(\d{1,6})\.(\d{1,6})(?:\.(\d{1,6}))?').firstMatch(version.trim());
  if (m == null) return false;
  final v = [int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3] ?? '0')];
  for (var i = 0; i < 3; i++) {
    if (v[i] != min[i]) return v[i] < min[i];
  }
  return false;
}

/// Очередь вопросов: по одному окну, ответ по id своего вопроса. Помнит закрытые id, чтобы окно, которое
/// открылось уже после ask_closed или обрыва (до первого кадра), закрылось сразу.
class AskQueue {
  final _pending = <Map<String, dynamic>>[];
  final _closed = <String>{};
  String? current;

  void add(Map<String, dynamic> m) {
    final id = '${m['id']}';
    if (_closed.contains(id) || id == current || _pending.any((a) => '${a['id']}' == id)) return;
    _pending.add(m);
  }

  /// Следующий вопрос, если окно не открыто.
  Map<String, dynamic>? next() {
    if (current != null || _pending.isEmpty) return null;
    final m = _pending.removeAt(0);
    current = '${m['id']}';
    return m;
  }

  /// Окно закрыто (ответ ушёл или вопрос снят): этот id больше не показываем.
  void done() {
    if (current != null) _closed.add(current!);
    current = null;
  }

  /// Ключ строки по коду причины из ask_closed (агент 0.2+): приложение показывает причину на своём языке.
  /// Неизвестный код или его нет (прежний агент) - null, показывается текст reason как есть.
  static String? closedReasonKey(dynamic code) => const {
        'no_answer': 'wd_claude_reason_no_answer',
        'interrupted': 'wd_claude_reason_interrupted',
      }['$code'];

  /// ask_closed: убрать из очереди; true - если это вопрос в открытом окне.
  bool close(String id) {
    _closed.add(id);
    _pending.removeWhere((a) => '${a['id']}' == id);
    return current == id;
  }

  /// Обрыв связи или конец сеанса: все вопросы закрыты; true - если окно открыто.
  bool closeAll() {
    for (final a in _pending) {
      _closed.add('${a['id']}');
    }
    _pending.clear();
    if (current != null) _closed.add(current!);
    return current != null;
  }

  bool isClosed(String id) => _closed.contains(id);
}

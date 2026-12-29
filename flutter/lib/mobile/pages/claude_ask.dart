// WorkDesk+Claude: окно разрешения действия (30.12.2026).
// Одно «Разрешить» = один вызов с ровно этими параметрами (агент 0.2), поэтому человек должен видеть действие целиком:
// вся команда, весь файл или «было/стало», все поля; невидимые и двунаправленные символы показаны явно;
// «Разрешить» доступна, только когда текст прокручен до конца.
import 'dart:convert';

import 'package:flutter/material.dart';

import '../../common.dart';
import '../../common/workdesk_strings.dart';

/// Символы, из-за которых текст может выглядеть не так, как выполняется: нулевой ширины, управление направлением,
/// BOM, мягкий перенос, теги Unicode, служебные. Перевод строки и табуляция остаются как есть.
bool _isHiddenChar(int c) {
  if (c == 0x0A || c == 0x09) return false;
  if (c < 0x20 || (c >= 0x7F && c <= 0x9F)) return true; // управляющие (в т.ч. \r, ESC)
  return c == 0x00AD || c == 0x034F || c == 0x061C || c == 0x115F || c == 0x1160 || c == 0x17B4 || c == 0x17B5 ||
      c == 0x180E || (c >= 0x200B && c <= 0x200F) || (c >= 0x202A && c <= 0x202E) || (c >= 0x2060 && c <= 0x206F) ||
      c == 0x3164 || c == 0xFEFF || c == 0xFFA0 || (c >= 0xFFF9 && c <= 0xFFFB) || (c >= 0xFE00 && c <= 0xFE0F) ||
      (c >= 0xE0000 && c <= 0xE007F) || (c >= 0xE0100 && c <= 0xE01EF);
}

/// Текст с явными отметками ⟦U+XXXX⟧ вместо невидимых символов; [found] - сколько найдено.
({String text, int found}) markHidden(String s) {
  final out = StringBuffer();
  var found = 0;
  for (final r in s.runes) {
    if (_isHiddenChar(r)) {
      found++;
      out.write('⟦U+${r.toRadixString(16).toUpperCase().padLeft(4, '0')}⟧');
    } else {
      out.writeCharCode(r);
    }
  }
  return (text: out.toString(), found: found);
}

String _str(dynamic v) => v is String ? v : const JsonEncoder.withIndent('  ').convert(v);

/// Действие целиком, по разделам: для Bash - команда, для записи - путь и содержимое, для правки - было/стало,
/// затем все остальные поля без сокращений.
List<({String label, String text})> describeInput(String tool, dynamic input) {
  final m = input is Map ? Map<String, dynamic>.from(input) : <String, dynamic>{'input': input};
  final out = <({String label, String text})>[];
  void take(String key, String label) {
    if (m.containsKey(key)) out.add((label: label, text: _str(m.remove(key))));
  }

  take('command', wdTr('wd_claude_ask_command'));
  take('file_path', wdTr('wd_claude_ask_file'));
  take('notebook_path', wdTr('wd_claude_ask_file'));
  take('content', wdTr('wd_claude_ask_content'));
  take('old_string', wdTr('wd_claude_ask_was'));
  take('new_string', wdTr('wd_claude_ask_became'));
  if (m['edits'] is List) {
    final edits = m.remove('edits') as List;
    for (var i = 0; i < edits.length; i++) {
      final e = edits[i] is Map ? Map<String, dynamic>.from(edits[i]) : <String, dynamic>{'edit': edits[i]};
      final n = '${i + 1}/${edits.length}';
      if (e.containsKey('old_string')) out.add((label: '${wdTr('wd_claude_ask_was')} $n', text: _str(e.remove('old_string'))));
      if (e.containsKey('new_string')) out.add((label: '${wdTr('wd_claude_ask_became')} $n', text: _str(e.remove('new_string'))));
      for (final k in e.keys) out.add((label: '$k $n', text: _str(e[k])));
    }
  }
  for (final k in m.keys.toList()..sort()) out.add((label: k, text: _str(m[k])));
  return out;
}

/// Окно вопроса. Результат: true - разрешить, false - запретить, null - закрыто снаружи (ask_closed, обрыв связи).
class ClaudeAskDialog extends StatefulWidget {
  final String computer;
  final String tool;
  final dynamic input;
  final void Function(BuildContext ctx) onOpen; // отдаёт контекст окна, чтобы его можно было закрыть снаружи
  const ClaudeAskDialog({Key? key, required this.computer, required this.tool, required this.input, required this.onOpen})
      : super(key: key);

  @override
  State<ClaudeAskDialog> createState() => _ClaudeAskDialogState();
}

class _ClaudeAskDialogState extends State<ClaudeAskDialog> {
  final _scroll = ScrollController();
  bool _atEnd = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onOpen(context);
      _check();
    });
  }

  void _check() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    final end = p.maxScrollExtent <= 0 || p.pixels >= p.maxScrollExtent - 8;
    if (end && !_atEnd) setState(() => _atEnd = true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sections = describeInput(widget.tool, widget.input);
    var hidden = 0;
    final mono = TextStyle(fontFamily: 'monospace', fontFamilyFallback: const ['Menlo', 'Courier', 'RobotoMono'], fontSize: 13);
    final children = <Widget>[
      Text('${translate('Computer')}: ${widget.computer}'),
      const SizedBox(height: 8),
    ];
    for (final s in sections) {
      final marked = markHidden(s.text);
      hidden += marked.found;
      children
        ..add(Text(s.label, style: const TextStyle(fontWeight: FontWeight.bold)))
        ..add(Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 2, bottom: 10),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(border: Border.all(color: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(4)),
          child: SelectableText(marked.text, style: mono),
        ));
    }
    final maxH = MediaQuery.of(context).size.height * 0.55;
    return AlertDialog(
      title: Text('${translate('claude-allow-tool')}: ${widget.tool}?'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (hidden > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(wdTrArgs('wd_claude_ask_hidden', {'n': '$hidden'}),
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.bold)),
            ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH),
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
              ),
            ),
          ),
          if (!_atEnd)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(wdTr('wd_claude_ask_scroll'), style: Theme.of(context).textTheme.bodySmall),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(translate('claude-deny-tool'))),
        ElevatedButton(
            onPressed: _atEnd ? () => Navigator.pop(context, true) : null, child: Text(translate('claude-allow-tool'))),
      ],
    );
  }
}

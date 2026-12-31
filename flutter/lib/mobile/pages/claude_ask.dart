// WorkDesk+Claude: окно разрешения действия (30.12.2026).
// Одно «Разрешить» = один вызов с ровно этими параметрами (агент 0.2), поэтому человек видит действие целиком:
// невидимые и двунаправленные символы показаны явно (и в названии инструмента, и в названиях полей);
// «Разрешить» доступна только после прокрутки до конца и не раньше чем через секунду после показа окна;
// «Назад» = «Запретить». Тексты передаёт вызывающий, поэтому файл проверяется flutter test без нативной библиотеки.
import 'dart:async';

import 'package:flutter/material.dart';

import 'claude_ask_logic.dart';

class AskTexts {
  final String title; // «Разрешить»
  final String allow, deny, computer, scrollHint;
  final String Function(int n) hiddenWarning;
  const AskTexts({
    required this.title,
    required this.allow,
    required this.deny,
    required this.computer,
    required this.scrollHint,
    required this.hiddenWarning,
  });
}

/// Результат: true - разрешить, false - запретить (в т.ч. «Назад»), null - закрыто снаружи (ask_closed, обрыв).
class ClaudeAskDialog extends StatefulWidget {
  final String computer;
  final String tool;
  final List<AskSection> sections;
  final AskTexts texts;
  final Duration enableDelay;
  final void Function(BuildContext ctx)? onOpen; // контекст окна, чтобы закрыть его снаружи
  const ClaudeAskDialog({
    Key? key,
    required this.computer,
    required this.tool,
    required this.sections,
    required this.texts,
    this.enableDelay = const Duration(seconds: 1),
    this.onOpen,
  }) : super(key: key);

  @override
  State<ClaudeAskDialog> createState() => _ClaudeAskDialogState();
}

class _ClaudeAskDialogState extends State<ClaudeAskDialog> {
  final _scroll = ScrollController();
  bool _atEnd = false;
  bool _delayPassed = false; // защита от второго касания: следующее окно открывается сразу после ответа
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_check);
    _timer = Timer(widget.enableDelay, () {
      if (mounted) setState(() => _delayPassed = true);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onOpen?.call(context);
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
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.texts;
    final tool = markHidden(widget.tool);
    final hidden = tool.found + widget.sections.fold<int>(0, (a, s) => a + s.hidden);
    const mono = TextStyle(fontFamily: 'monospace', fontFamilyFallback: ['Menlo', 'Courier', 'RobotoMono'], fontSize: 13);
    final children = <Widget>[
      if (hidden > 0)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(t.hiddenWarning(hidden),
              key: const Key('ask-hidden'),
              style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.bold)),
        ),
      Text('${t.computer}: ${widget.computer}'),
      const SizedBox(height: 8),
      if (tool.text.length > 40) ...[SelectableText(tool.text, style: mono), const SizedBox(height: 8)], // в заголовке обрезано
    ];
    for (final s in widget.sections) {
      children
        ..add(Text(s.label, style: const TextStyle(fontWeight: FontWeight.bold)))
        ..add(Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 2, bottom: 10),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(border: Border.all(color: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(4)),
          child: SelectableText(s.text, style: mono),
        ));
    }
    final canAllow = _atEnd && _delayPassed;
    return WillPopScope(
      // системная «Назад» - это «Запретить»: иначе ответ не уйдёт и агент будет ждать 5 минут
      onWillPop: () async {
        Navigator.of(context).pop(false);
        return false;
      },
      child: AlertDialog(
        title: Text('${t.title}: ${tool.text}?', maxLines: 2, overflow: TextOverflow.ellipsis),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Flexible: на низком экране область сжимается, а не уходит под кнопки
            Flexible(
              child: Scrollbar(
                controller: _scroll,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  key: const Key('ask-scroll'),
                  controller: _scroll,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
                ),
              ),
            ),
            if (!_atEnd)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(t.scrollHint, style: Theme.of(context).textTheme.bodySmall),
              ),
          ]),
        ),
        actions: [
          TextButton(key: const Key('ask-deny'), onPressed: () => Navigator.of(context).pop(false), child: Text(t.deny)),
          ElevatedButton(
              key: const Key('ask-allow'),
              onPressed: canAllow ? () => Navigator.of(context).pop(true) : null,
              child: Text(t.allow)),
        ],
      ),
    );
  }
}

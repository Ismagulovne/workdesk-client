// Окно разрешения вкладки Claude (30.12.2026): двойное касание, «Назад», вопрос снят до первого кадра,
// невидимые символы в названии инструмента и полей. Без нативной библиотеки: запускается отдельным шагом CI.
import 'package:flutter/material.dart';
import 'package:flutter_hbb/mobile/pages/claude_ask.dart';
import 'package:flutter_hbb/mobile/pages/claude_ask_logic.dart';
import 'package:flutter_test/flutter_test.dart';

const _texts = AskTexts(
  title: 'Allow',
  allow: 'Allow',
  deny: 'Deny',
  computer: 'Computer',
  scrollHint: 'Scroll to the end',
  hiddenWarning: _warn,
);
String _warn(int n) => 'hidden $n';

/// Открывает окно и возвращает Future результата; [closed] имитирует ask_closed до первого кадра.
Future<Future<bool?>> _open(WidgetTester t, {String tool = 'Bash', dynamic input = const {'command': 'ls'}, Set<String>? closed}) async {
  late Future<bool?> result;
  await t.pumpWidget(MaterialApp(home: Builder(builder: (ctx) {
    return TextButton(
      onPressed: () {
        result = showDialog<bool>(
          context: ctx,
          barrierDismissible: false,
          builder: (_) => ClaudeAskDialog(
            computer: 'PC',
            tool: tool,
            sections: describeInput(input),
            texts: _texts,
            onOpen: (c) {
              if (closed?.contains('q1') == true) Navigator.of(c).pop(null);
            },
          ),
        );
      },
      child: const Text('open'),
    );
  })));
  await t.tap(find.text('open'));
  await t.pump();
  await t.pump();
  return result;
}

bool _allowEnabled(WidgetTester t) => t.widget<ElevatedButton>(find.byKey(const Key('ask-allow'))).onPressed != null;

void main() {
  testWidgets('1) короткое действие: «Разрешить» не раньше чем через секунду', (t) async {
    final r = await _open(t);
    expect(_allowEnabled(t), isFalse, reason: 'сразу после показа');
    await t.tap(find.byKey(const Key('ask-allow')));
    await t.pump(const Duration(milliseconds: 500));
    expect(_allowEnabled(t), isFalse, reason: 'через 0,5 с');
    expect(find.byType(ClaudeAskDialog), findsOneWidget, reason: 'касание по неактивной кнопке ничего не разрешило');
    await t.pump(const Duration(milliseconds: 600));
    expect(_allowEnabled(t), isTrue);
    await t.tap(find.byKey(const Key('ask-allow')));
    await t.pumpAndSettle();
    expect(await r, isTrue);
  });

  testWidgets('длинное действие: «Разрешить» только после прокрутки до конца', (t) async {
    final r = await _open(t, input: {'command': List.generate(400, (i) => 'echo $i').join('\n')});
    await t.pump(const Duration(seconds: 2));
    expect(_allowEnabled(t), isFalse);
    await t.drag(find.byKey(const Key('ask-scroll')), const Offset(0, -100000));
    await t.pumpAndSettle();
    expect(_allowEnabled(t), isTrue);
    await t.tap(find.byKey(const Key('ask-deny')));
    await t.pumpAndSettle();
    expect(await r, isFalse);
  });

  testWidgets('2) системная «Назад» = запретить, а не молчание', (t) async {
    final r = await _open(t);
    final nav = t.state<NavigatorState>(find.byType(Navigator));
    await nav.maybePop();
    await t.pumpAndSettle();
    expect(find.byType(ClaudeAskDialog), findsNothing);
    expect(await r, isFalse);
  });

  testWidgets('3) вопрос снят до первого кадра окна: окно закрывается само, без ответа', (t) async {
    final q = AskQueue()..add({'id': 'q1', 'tool': 'Bash'});
    final m = q.next()!;
    expect(q.close('${m['id']}'), isTrue, reason: 'ask_closed пришёл, пока окно открывается');
    final r = await _open(t, closed: {if (q.isClosed('q1')) 'q1'});
    await t.pumpAndSettle();
    expect(find.byType(ClaudeAskDialog), findsNothing);
    expect(await r, isNull);
  });

  testWidgets('4) невидимые символы в названии инструмента и полей показаны явно', (t) async {
    await _open(t, tool: 'Ba\u200Bsh', input: {'comm\u202Eand': 'x', 'ok': 'y'});
    expect(find.textContaining('Ba⟦U+200B⟧sh'), findsOneWidget);
    expect(find.text('comm⟦U+202E⟧and'), findsOneWidget);
    expect(find.text('hidden 2'), findsOneWidget);
  });

  group('логика', () {
    test('markHidden: bidi, нулевой ширины, \\r; перевод строки и таб остаются', () {
      final r = markHidden('a\u202Eb\u200Dc\rd\n\te');
      expect(r.text, 'a⟦U+202E⟧b⟦U+200D⟧c⟦U+000D⟧d\n\te');
      expect(r.found, 3);
    });

    test('describeInput: всё целиком, без сокращений; правки по одной', () {
      final long = 'x' * 5000;
      final s = describeInput({
        'file_path': '/a',
        'content': long,
        'edits': [
          {'old_string': 'o', 'new_string': 'n', 'replace_all': true}
        ],
        'zz': 1,
      });
      expect(s.map((e) => e.label), ['File', 'Content', 'Before 1/1', 'After 1/1', 'replace_all 1/1', 'zz']);
      expect(s[1].text.length, 5000);
    });

    test('AskQueue: по одному, ответ по своему id, обрыв закрывает всё, закрытый id не возвращается', () {
      final q = AskQueue()
        ..add({'id': 'a'})
        ..add({'id': 'b'})
        ..add({'id': 'a'});
      expect(q.next()!['id'], 'a');
      expect(q.next(), isNull, reason: 'окно уже открыто');
      expect(q.close('b'), isFalse);
      q.done();
      expect(q.next(), isNull, reason: 'b снят из очереди');
      q.add({'id': 'b'});
      expect(q.next(), isNull, reason: 'снятый вопрос не возвращается');
      q
        ..add({'id': 'c'})
        ..add({'id': 'd'});
      expect(q.next()!['id'], 'c');
      expect(q.closeAll(), isTrue);
      expect(q.isClosed('c') && q.isClosed('d'), isTrue);
      q.done();
      expect(q.next(), isNull);
    });
  });

  test('код причины ask_closed: известный - ключ строки, нет кода (агент 0.1) или неизвестный - текст reason', () {
    expect(AskQueue.closedReasonKey('no_answer'), 'wd_claude_reason_no_answer');
    expect(AskQueue.closedReasonKey('interrupted'), 'wd_claude_reason_interrupted');
    expect(AskQueue.closedReasonKey(null), isNull);
    expect(AskQueue.closedReasonKey('something_new'), isNull);
  });

  test('старый агент: номер сравнивается по числам, пустой и непонятный номер подсказку не включают', () {
    for (final v in ['0.1.0', '0.1.1', 'v0.1.1', '0.1', '0.1.9-dev.3']) {
      expect(agentOutdated(v), isTrue, reason: v);
    }
    for (final v in ['0.2.0', '0.2', '0.2.0-dev.7', '0.10.0', '1.0.0', '', 'abc', 'dev', '99999999999.1.1', ' ']) {
      expect(agentOutdated(v), isFalse, reason: v);
    }
  });
}

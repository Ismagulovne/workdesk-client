// Вкладка Claude: ответ на open достаётся своему компьютеру; выход без связи доводится до сервера.
import 'dart:async';

import 'package:flutter_hbb/models/claude_open.dart';
import 'package:flutter_hbb/models/logout_queue.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _tick([int ms = 0]) => Future.delayed(Duration(milliseconds: ms));

void main() {
  late List<Map<String, dynamic>> sent;
  late int stuck;
  late OpenRequests o;
  setUp(() {
    sent = [];
    stuck = 0;
    o = OpenRequests(send: sent.add, onStuck: () {
      stuck++;
      o.lost();
    }, timeout: const Duration(milliseconds: 100));
  });
  Map<String, dynamic> opened(int i, String sid) => {'t': 'opened', 'sid': sid, 'req': sent[i]['req']};

  /// После первого ответа с номером известно, что сервер их возвращает.
  Future<void> knowsEcho() async {
    final f = o.open({'device': 'first'});
    await _tick();
    o.onMessage(opened(0, 's0'));
    expect(await f, 's0');
    sent.clear();
  }

  test('ответы пришли в другом порядке: каждый у своего компьютера', () async {
    await knowsEcho();
    final a = o.open({'device': 'A'}), b = o.open({'device': 'B'});
    await _tick();
    expect(sent.map((m) => m['device']), ['A', 'B']);
    expect(o.onMessage(opened(1, 'sB')), isTrue);
    expect(o.onMessage(opened(0, 'sA')), isTrue);
    expect([await a, await b], ['sA', 'sB']);
  });

  test('поздний opened закрывается, следующему компьютеру не достаётся', () async {
    await knowsEcho();
    await expectLater(o.open({'device': 'A'}), throwsA(OpenRequests.failedText));
    final b = o.open({'device': 'B'});
    await _tick();
    o.onMessage(opened(0, 'sA'));
    expect(sent.last, {'t': 'close', 'sid': 'sA'});
    o.onMessage(opened(1, 'sB'));
    expect(await b, 'sB');
    expect(stuck, 0);
  });

  test('прежний сервер без номеров: второй open ждёт ответа на первый', () async {
    final a = o.open({'device': 'A'}), b = o.open({'device': 'B'});
    await _tick();
    expect(sent.length, 1);
    o.onMessage({'t': 'opened', 'sid': 'sA'});
    expect(await a, 'sA');
    await _tick();
    expect(sent.length, 2);
    expect(o.onMessage({'t': 'exit', 'sid': 'sA'}), isFalse, reason: 'конец прежнего сеанса - не ответ на новый open');
    expect(o.onMessage({'t': 'error', 'sid': 'x', 'message': 'm'}), isFalse);
    o.onMessage({'t': 'error', 'message': 'нет в сети'});
    await expectLater(b, throwsA('нет в сети'));
  });

  test('прежний сервер молчит: переподключение, ждавший open не отправляется', () async {
    final a = o.open({'device': 'A'}), b = o.open({'device': 'B'});
    final ra = expectLater(a, throwsA(OpenRequests.failedText)), rb = expectLater(b, throwsA(OpenRequests.lostText));
    await Future.wait([ra, rb]);
    expect(stuck, 1);
    expect(sent.length, 1);
    final c = o.open({'device': 'C'});
    await _tick();
    o.onMessage({'t': 'opened', 'sid': 'sC'});
    expect(await c, 'sC');
  });

  test('обрыв связи: ожидание заканчивается сразу; exit открытого сеанса идёт странице', () async {
    await knowsEcho();
    expect(o.onMessage({'t': 'exit', 'sid': 's0', 'req': 'other'}), isFalse);
    final a = o.open({'device': 'A'});
    final r = expectLater(a, throwsA(OpenRequests.lostText));
    await _tick();
    o.lost();
    await r;
  });

  group('выход без связи', () {
    late String stored;
    late List<String> calls;
    late int Function() status;
    var time = DateTime(2027);
    LogoutQueue queue() => LogoutQueue(
        read: () async => stored,
        write: (v) async => stored = v,
        now: () => time,
        post: (e) async {
          calls.add('${e['url']} ${e['token']}');
          return status();
        });
    setUp(() {
      stored = '';
      calls = [];
      status = () => 200;
      time = DateTime(2027);
    });

    test('токен отзывается, когда связь появилась, и после перезапуска', () async {
      await queue().add('https://a', 't1', '{}');
      status = () => throw TimeoutException('нет связи');
      expect(await queue().flush(), isFalse);
      status = () => 503;
      expect(await queue().flush(), isFalse);
      status = () => 200;
      expect(await queue().flush(), isTrue);
      expect(calls, List.filled(3, 'https://a t1'));
      expect(stored, '');
    });

    test('токен уже недействителен - забываем; испорченная запись и старые записи не мешают', () async {
      stored = '{oops';
      final q = queue();
      expect(await q.items(), isEmpty);
      await q.add('https://a', '', '{}');
      expect(stored, '{oops', reason: 'без токена отзывать нечего');
      await q.add('https://a', 't1', '{}');
      status = () => 401;
      expect(await q.flush(), isTrue);
      await q.add('https://a', 't2', '{}');
      time = time.add(const Duration(days: 91));
      expect(await q.items(), isEmpty);
    });

    test('просроченная запись стирается и без ответа сервера', () async {
      final q = queue();
      await q.add('https://a', 't1', '{}');
      time = time.add(const Duration(days: 91));
      expect(await q.flush(), isTrue);
      expect([stored, calls], ['', []]);
    });

    test('выход во время отправки другого не теряется', () async {
      final q = queue();
      await q.add('https://a', 't1', '{}');
      late Future<void> second;
      status = () {
        if (calls.length == 1) second = q.add('https://a', 't2', '{}');
        return 200;
      };
      expect(await q.flush(), isFalse);
      await second;
      expect((await q.items()).map((e) => e['token']), ['t2']);
    });

    test('не больше десяти записей, остаются новые', () async {
      final q = queue();
      for (var i = 0; i < 12; i++) await q.add('https://a', 't$i', '{}');
      expect((await q.items()).map((e) => e['token']), List.generate(10, (i) => 't${i + 2}'));
    });
  });
}

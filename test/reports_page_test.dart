import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:admin_web/pages.dart';

// Regression: opening the Sales report and changing the period must not trigger
// "setState() callback argument returned a Future" (debug-mode assertion).
void main() {
  testWidgets('sales report opens and reloads on period change', (tester) async {
    final calls = <String>[];
    final client = MockClient((req) async {
      calls.add(req.url.path + '?' + req.url.query);
      final body = {
        'rows': [
          {'month': '2026-11', 'soldCount': 2, 'salesValue': 4000000.0, 'commission': 275000.0, 'installmentCollected': 192857.14, 'salesValueChangePct': null, 'soldCountChangePct': null}
        ],
        'totals': {'soldCount': 2, 'salesValue': 4000000.0, 'commission': 275000.0, 'installmentCollected': 192857.14},
        'note': 'n',
      };
      return http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});
    });
    await http.runWithClient(() async {
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Padding(padding: EdgeInsets.all(16), child: ReportsPage()))));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      expect(find.text('Sales report'), findsOneWidget);
      expect(calls.length, 1);
      // change the "From" dropdown
      await tester.tap(find.byType(DropdownButton<String>).first);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text(calls.isEmpty ? '' : _monthsAgo(8)).last);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(calls.length, 2);
    }, () => client);
  });
}

String _monthsAgo(int k) {
  final n = DateTime.now();
  final d = DateTime(n.year, n.month - k, 1);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}';
}

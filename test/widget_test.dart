// 一覧画面が表示されることを確認する簡単なテストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/main.dart';

void main() {
  testWidgets('一覧にサンプル物品が表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const InventoryApp());
    await tester.pump();

    expect(find.text('物品管理アプリ'), findsOneWidget);
    expect(find.text('ノート'), findsOneWidget);
    expect(find.text('ボールペン'), findsOneWidget);
  });
}

// ロジック（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/app/logic.dart';
import 'package:inventory/app/models.dart';

void main() {
  List<Item> sample() => [
        Item(id: 1, name: 'ノート', quantity: 12, location: '棚A', note: 'A5'),
        Item(id: 2, name: 'ボールペン', quantity: 30, location: '棚A', note: '黒'),
        Item(id: 3, name: 'はさみ', quantity: 5, location: '引き出し'),
      ];

  group('ID採番', () {
    test('最大ID+1を返す', () {
      expect(nextId(sample()), 4);
    });
    test('空なら1', () {
      expect(nextId([]), 1);
    });
  });

  group('検索', () {
    test('品名で部分一致', () {
      final r = searchItems(sample(), 'ペン');
      expect(r.length, 1);
      expect(r.first.name, 'ボールペン');
    });
    test('置き場所で複数一致', () {
      expect(searchItems(sample(), '棚A').length, 2);
    });
    test('空キーワードは全件', () {
      expect(searchItems(sample(), '').length, 3);
    });
    test('該当なしは空', () {
      expect(searchItems(sample(), 'のり').isEmpty, isTrue);
    });
  });

  group('数量の増減', () {
    test('増やす', () {
      expect(adjustQuantity(5, 3), 8);
    });
    test('0未満にはならない', () {
      expect(adjustQuantity(2, -5), 0);
    });
  });

  group('合計数量', () {
    test('全件の合計', () {
      expect(totalQuantity(sample()), 47);
    });
  });
}

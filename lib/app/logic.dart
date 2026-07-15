// =============================================================
// logic.dart
// 物品管理アプリの処理部分（純粋なロジック）。
//   ・次のID採番
//   ・検索（品名・置き場所・メモを対象に部分一致）
//   ・数量の増減（0未満にしない）
//   ・合計数量の集計
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'models.dart';

// 次に使う ID を返す（既存の最大ID + 1。空なら1）。
int nextId(List<Item> items) {
  int maxId = 0;
  for (final it in items) {
    if (it.id > maxId) maxId = it.id;
  }
  return maxId + 1;
}

// キーワードで絞り込む。
// 品名・置き場所・メモのどれかに（大文字小文字を無視して）含まれれば残す。
// キーワードが空なら全件を返す。
List<Item> searchItems(List<Item> items, String keyword) {
  final q = keyword.trim().toLowerCase();
  if (q.isEmpty) return List<Item>.from(items);
  return items.where((it) {
    final target = '${it.name} ${it.location} ${it.note}'.toLowerCase();
    return target.contains(q);
  }).toList();
}

// 数量を delta だけ増減した新しい数量を返す（0未満にはしない）。
int adjustQuantity(int current, int delta) {
  final next = current + delta;
  return next < 0 ? 0 : next;
}

// 全物品の数量合計を返す。
int totalQuantity(List<Item> items) {
  int sum = 0;
  for (final it in items) {
    sum += it.quantity;
  }
  return sum;
}

// =============================================================
// models.dart
// 物品管理アプリのデータ定義。
//   ・登録/編集/削除/検索などの処理は logic.dart
//   ・画面は inventory_screen.dart
// に分けています。データはメモリ内（アプリを閉じると消える）で管理します。
// =============================================================

// 1件の物品。
//   id       … 一意の番号（自動採番）
//   name     … 品名
//   quantity … 数量
//   location … 置き場所（任意）
//   note     … メモ（任意）
class Item {
  final int id;
  String name;
  int quantity;
  String location;
  String note;

  Item({
    required this.id,
    required this.name,
    this.quantity = 0,
    this.location = '',
    this.note = '',
  });

  // 内容を一部だけ変えたコピーを作る（編集確定時に使う）。
  Item copyWith({String? name, int? quantity, String? location, String? note}) {
    return Item(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      location: location ?? this.location,
      note: note ?? this.note,
    );
  }
}

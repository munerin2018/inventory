// =============================================================
// inventory_screen.dart
// 物品管理アプリの本体（一覧・検索・登録/編集/削除）。
//   ・上部：検索ボックスと合計数量
//   ・中央：物品の一覧（数量の +/- ボタン、編集、削除）
//   ・右下：新規登録ボタン
// 計算は logic.dart に分けています。データはメモリ内で保持します。
// =============================================================

import 'package:flutter/material.dart';

import 'logic.dart';
import 'models.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  // メモリ内の物品リスト（最初にサンプルを入れておく）
  final List<Item> _items = [
    Item(id: 1, name: 'ノート', quantity: 12, location: '棚A', note: 'A5サイズ'),
    Item(id: 2, name: 'ボールペン', quantity: 30, location: '棚A', note: '黒'),
    Item(id: 3, name: 'はさみ', quantity: 5, location: '引き出し'),
  ];

  String _keyword = ''; // 検索キーワード

  // 画面に表示するリスト（検索で絞り込んだ結果）
  List<Item> get _visible => searchItems(_items, _keyword);

  // -----------------------------------------------------------
  // データ操作
  // -----------------------------------------------------------
  void _addItem(Item item) {
    setState(() => _items.add(item));
  }

  void _deleteItem(int id) {
    setState(() => _items.removeWhere((it) => it.id == id));
  }

  void _changeQuantity(Item item, int delta) {
    setState(() => item.quantity = adjustQuantity(item.quantity, delta));
  }

  void _applyEdit(Item item, String name, int quantity, String location, String note) {
    setState(() {
      item.name = name;
      item.quantity = quantity;
      item.location = location;
      item.note = note;
    });
  }

  // -----------------------------------------------------------
  // 入力ダイアログ（新規・編集の共通）
  // -----------------------------------------------------------
  Future<void> _openEditDialog({Item? target}) async {
    final isNew = target == null;
    final nameCtrl = TextEditingController(text: target?.name ?? '');
    final qtyCtrl =
        TextEditingController(text: (target?.quantity ?? 0).toString());
    final locCtrl = TextEditingController(text: target?.location ?? '');
    final noteCtrl = TextEditingController(text: target?.note ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isNew ? '物品を登録' : '物品を編集'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(nameCtrl, '品名'),
                _field(qtyCtrl, '数量', number: true),
                _field(locCtrl, '置き場所'),
                _field(noteCtrl, 'メモ'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('キャンセル'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return; // 品名は必須
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                final loc = locCtrl.text.trim();
                final note = noteCtrl.text.trim();
                if (isNew) {
                  _addItem(Item(
                    id: nextId(_items),
                    name: name,
                    quantity: qty < 0 ? 0 : qty,
                    location: loc,
                    note: note,
                  ));
                } else {
                  _applyEdit(target, name, qty < 0 ? 0 : qty, loc, note);
                }
                Navigator.pop(ctx);
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  Widget _field(TextEditingController c, String label, {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        controller: c,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }

  // -----------------------------------------------------------
  // 画面
  // -----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final list = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('物品管理アプリ'),
        actions: [
          // 合計数量を右上に表示
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('合計 ${totalQuantity(_items)}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text('該当する物品がありません',
                        style: TextStyle(color: Colors.grey)))
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) => _buildRow(list[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditDialog(),
        tooltip: '新規登録',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: '品名・置き場所・メモで検索',
          border: OutlineInputBorder(),
          isDense: true,
        ),
        onChanged: (v) => setState(() => _keyword = v),
      ),
    );
  }

  Widget _buildRow(Item item) {
    return ListTile(
      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text([
        if (item.location.isNotEmpty) '📍${item.location}',
        if (item.note.isNotEmpty) '📝${item.note}',
      ].join('  ')),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 数量の減少
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: () => _changeQuantity(item, -1),
          ),
          // 数量表示
          SizedBox(
            width: 36,
            child: Text('${item.quantity}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          // 数量の増加
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _changeQuantity(item, 1),
          ),
          // 編集
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blueGrey),
            onPressed: () => _openEditDialog(target: item),
          ),
          // 削除
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () => _deleteItem(item.id),
          ),
        ],
      ),
    );
  }
}

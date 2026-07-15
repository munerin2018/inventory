// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、一覧画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'app/inventory_screen.dart';

void main() {
  runApp(const InventoryApp());
}

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '物品管理アプリ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const InventoryScreen(),
    );
  }
}

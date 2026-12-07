import 'package:asistanim/db/app_database.dart';
import 'package:asistanim/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ekranlar `AppDatabase.instance` kullandığı için her test, projedeki
/// bellek içi veritabanını (`AppDatabase.openInMemory`) açar.
/// sqflite_common_ffi gerçek asenkron iş yaptığından `runAsync` gerekir.
/// Test başarısız olsa bile kapatılır; aksi halde paylaşılan bellek içi
/// veritabanı bir sonraki teste veri taşır.
Future<void> openTestDatabase(WidgetTester tester) async {
  await tester.runAsync(AppDatabase.openInMemory);
  addTearDown(() => tester.runAsync(() => AppDatabase.instance.close()));
}

/// Veritabanı işlemlerinin bitmesini bekleyip ekranı yeniden çizer.
Future<void> settleDb(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

/// Sayfa geçişi animasyonlarını bitirir. Yüklenme göstergesi sonsuz döndüğü
/// için `pumpAndSettle` yerine sabit süreli kareler kullanılır.
Future<void> settleUi(WidgetTester tester) async {
  await settleDb(tester);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

ThemeData get testTheme => buildAppTheme(AppColors.light, Brightness.light);

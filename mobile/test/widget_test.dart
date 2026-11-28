import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nong_san_viet/app_shell.dart';
import 'package:nong_san_viet/core/app_store.dart';

void main() {
  testWidgets('main navigation has five tabs in the required order', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final store = AppStore(LocalDatabase(), preferences);

    await tester.pumpWidget(MaterialApp(home: AppShell(store: store)));

    final navigation = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navigation.destinations, hasLength(5));
    expect(
      navigation.destinations.cast<NavigationDestination>().map(
        (destination) => destination.label,
      ),
      ['Trang chủ', 'Bảng giá', 'Biểu đồ', 'Mùa vụ', 'Tiện ích'],
    );

    await tester.tap(find.text('Mùa vụ').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
  });
}

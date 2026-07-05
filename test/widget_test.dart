import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/features/ad_area/ad_placeholder.dart';
import 'package:jam_paste/features/sidebar/sidebar.dart';

import 'package:jam_paste/main.dart';

void main() {
  testWidgets('起動時に3カラムのメイン画面が表示される', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const ProviderScope(child: JamPasteApp()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Sidebar), findsOneWidget);
    expect(find.byType(AdPlaceholder), findsOneWidget);
    expect(find.text('個人ワークスペース'), findsOneWidget);
  });
}

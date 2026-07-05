import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jam_paste/main.dart';

void main() {
  testWidgets('起動時にホーム画面（仮）のPlaceholderが表示される', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: JamPasteApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('ホーム画面（仮）'), findsOneWidget);
  });
}

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // ハッシュなしのパス形式URL（例: /share/abc12345）を使えるようにする。
  // これを呼ばないとFlutter Webはデフォルトでハッシュ形式（/#/share/...）に
  // なり、共有リンクを直接開いた際にgo_routerが"/share/:shareId"を認識
  // できず初期ルート（"/"）にフォールバックしてしまう。
  usePathUrlStrategy();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: JamPasteApp()));
}

class JamPasteApp extends StatelessWidget {
  const JamPasteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Jam Paste',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}

// Qiyas CC

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'home.dart';
import 'store.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.init();
  runApp(const YasApp());
}

class YasApp extends StatelessWidget {
  const YasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: store.themeMode,
      builder: (context, mode, _) => _app(mode),
    );
  }

  Widget _app(String mode) {
    return CupertinoApp(
      title: 'Yas Dəftəri',
      debugShowCheckedModeBanner: false,
      locale: const Locale('az'),
      supportedLocales: const [Locale('az')],
      localizationsDelegates: const [
        GlobalCupertinoLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: CupertinoThemeData(
        brightness: mode == 'light'
            ? Brightness.light
            : mode == 'dark'
                ? Brightness.dark
                : null,
        primaryColor: C.text,
        primaryContrastingColor: C.inverse,
        scaffoldBackgroundColor: C.bg,
        barBackgroundColor: const CupertinoDynamicColor.withBrightness(
          color: Color(0xEBF2F2F7),
          darkColor: Color(0xEB000000),
        ),
      ),
      builder: (context, child) {
        final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: const Color(0x00000000),
            systemNavigationBarColor: dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
          ),
          child: child!,
        );
      },
      home: const HomePage(),
    );
  }
}

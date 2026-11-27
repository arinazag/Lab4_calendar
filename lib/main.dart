import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/calendar_screen.dart';

void main() => runApp(const CalendarApp());

// Палитра
const _butter = Color(0xFFF5D56B); 
const _caramel = Color(0xFFC08A1E);
const _milk = Color(0xFFFFFAF0); 
const _cocoa = Color(0xFF4A3B2A);
const _outside = Color(0xFFF1E8D3); 

class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _butter,
      brightness: Brightness.light,
    ).copyWith(
      primary: _butter,
      onPrimary: _cocoa,
      primaryContainer: _butter,
      onPrimaryContainer: _cocoa,
      secondary: _caramel,
      surface: _milk,
      onSurface: _cocoa,
    );

    return MaterialApp(
      title: 'Календарь',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: _milk,
        appBarTheme: const AppBarTheme(
          backgroundColor: _milk,
          foregroundColor: _cocoa,
          surfaceTintColor: Colors.transparent,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: _butter,
          foregroundColor: _cocoa,
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: _milk,
          surfaceTintColor: Colors.transparent,
        ),
        dividerTheme: DividerThemeData(color: _butter.withOpacity(0.6)),
        inputDecorationTheme: const InputDecorationTheme(
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: _caramel, width: 2),
          ),
        ),
      ),
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
            builder: (context, child) {
        final mq = MediaQuery.of(context);
        final width = mq.size.width > 420 ? 420.0 : mq.size.width;
        return ColoredBox(
          color: _outside,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width),
              child: MediaQuery(
                data: mq.copyWith(size: Size(width, mq.size.height)),
                child: child!,
              ),
            ),
          ),
        );
      },
      home: const CalendarScreen(),
    );
  }
}
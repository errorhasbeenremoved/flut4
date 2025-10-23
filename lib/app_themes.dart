import 'package:flutter/material.dart';

class NoteCardTheme extends ThemeExtension<NoteCardTheme> {
  final Color backgroundColor;
  final double borderRadius;
  final List<BoxShadow> boxShadow;

  const NoteCardTheme({
    required this.backgroundColor,
    required this.borderRadius,
    required this.boxShadow,
  });

  static NoteCardTheme of(BuildContext context) {
    return Theme.of(context).extension<NoteCardTheme>()!;
  }

  static const lightCardStyle = NoteCardTheme(
    backgroundColor: Color(0xFFFFFBEA),
    borderRadius: 12.0,
    boxShadow: [
      BoxShadow(
        color: Colors.black12,
        blurRadius: 4.0,
        offset: Offset(0, 2),
      ),
    ],
  );

  static const darkCardStyle = NoteCardTheme(
    backgroundColor: Color(0xFF3C3C3C),
    borderRadius: 8.0,
    boxShadow: [
      BoxShadow(
        color: Colors.black45,
        blurRadius: 6.0,
        offset: Offset(0, 3),
      ),
    ],
  );

  @override
  ThemeExtension<NoteCardTheme> copyWith({
    Color? backgroundColor,
    double? borderRadius,
    List<BoxShadow>? boxShadow,
  }) {
    return NoteCardTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderRadius: borderRadius ?? this.borderRadius,
      boxShadow: boxShadow ?? this.boxShadow,
    );
  }

  @override
  ThemeExtension<NoteCardTheme> lerp(
      covariant ThemeExtension<NoteCardTheme>? other, double t) {
    if (other is! NoteCardTheme) {
      return this;
    }
    return NoteCardTheme(
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t)!,
      borderRadius: (borderRadius + (other.borderRadius - borderRadius) * t),
      boxShadow: const [],
    );
  }
}

class AppThemes {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: Colors.deepPurple,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.light,
      primary: Colors.deepPurple,
      secondary: Colors.amber,
      surface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.deepPurple,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: Colors.black87, fontSize: 16.0),
      titleMedium: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Colors.deepPurple,
      foregroundColor: Colors.white,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      NoteCardTheme.lightCardStyle,
    ],
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: Colors.teal,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: Brightness.dark,
      primary: Colors.teal,
      secondary: Colors.orange,
      surface: Colors.grey[900],
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.teal[800],
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: Colors.white70, fontSize: 16.0),
      titleMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Colors.teal,
      foregroundColor: Colors.white,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      NoteCardTheme.darkCardStyle,
    ],
  );
}
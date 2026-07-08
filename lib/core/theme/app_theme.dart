import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color bg;
  final Color bg2;
  final Color bg3;
  final Color card;
  final Color card2;
  final Color cardBorder;
  final Color text;
  final Color text2;
  final Color text3;
  final Color yellow;
  final Color yellowLight;
  final Color yellowDark;
  final Color green;
  final Color greenLight;
  final Color greenDark;
  final Color red;
  final Color redLight;
  final Color blue;
  final Color blueLight;
  final Color purple;
  final Color purpleLight;
  final Color orange;
  final Color orangeLight;
  final List<BoxShadow> shadow;
  final List<BoxShadow> shadowSm;

  const AppColorsExtension({
    required this.bg,
    required this.bg2,
    required this.bg3,
    required this.card,
    required this.card2,
    required this.cardBorder,
    required this.text,
    required this.text2,
    required this.text3,
    required this.yellow,
    required this.yellowLight,
    required this.yellowDark,
    required this.green,
    required this.greenLight,
    required this.greenDark,
    required this.red,
    required this.redLight,
    required this.blue,
    required this.blueLight,
    required this.purple,
    required this.purpleLight,
    required this.orange,
    required this.orangeLight,
    required this.shadow,
    required this.shadowSm,
  });

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? bg,
    Color? bg2,
    Color? bg3,
    Color? card,
    Color? card2,
    Color? cardBorder,
    Color? text,
    Color? text2,
    Color? text3,
    Color? yellow,
    Color? yellowLight,
    Color? yellowDark,
    Color? green,
    Color? greenLight,
    Color? greenDark,
    Color? red,
    Color? redLight,
    Color? blue,
    Color? blueLight,
    Color? purple,
    Color? purpleLight,
    Color? orange,
    Color? orangeLight,
    List<BoxShadow>? shadow,
    List<BoxShadow>? shadowSm,
  }) {
    return AppColorsExtension(
      bg: bg ?? this.bg,
      bg2: bg2 ?? this.bg2,
      bg3: bg3 ?? this.bg3,
      card: card ?? this.card,
      card2: card2 ?? this.card2,
      cardBorder: cardBorder ?? this.cardBorder,
      text: text ?? this.text,
      text2: text2 ?? this.text2,
      text3: text3 ?? this.text3,
      yellow: yellow ?? this.yellow,
      yellowLight: yellowLight ?? this.yellowLight,
      yellowDark: yellowDark ?? this.yellowDark,
      green: green ?? this.green,
      greenLight: greenLight ?? this.greenLight,
      greenDark: greenDark ?? this.greenDark,
      red: red ?? this.red,
      redLight: redLight ?? this.redLight,
      blue: blue ?? this.blue,
      blueLight: blueLight ?? this.blueLight,
      purple: purple ?? this.purple,
      purpleLight: purpleLight ?? this.purpleLight,
      orange: orange ?? this.orange,
      orangeLight: orangeLight ?? this.orangeLight,
      shadow: shadow ?? this.shadow,
      shadowSm: shadowSm ?? this.shadowSm,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      bg: Color.lerp(bg, other.bg, t)!,
      bg2: Color.lerp(bg2, other.bg2, t)!,
      bg3: Color.lerp(bg3, other.bg3, t)!,
      card: Color.lerp(card, other.card, t)!,
      card2: Color.lerp(card2, other.card2, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      text: Color.lerp(text, other.text, t)!,
      text2: Color.lerp(text2, other.text2, t)!,
      text3: Color.lerp(text3, other.text3, t)!,
      yellow: Color.lerp(yellow, other.yellow, t)!,
      yellowLight: Color.lerp(yellowLight, other.yellowLight, t)!,
      yellowDark: Color.lerp(yellowDark, other.yellowDark, t)!,
      green: Color.lerp(green, other.green, t)!,
      greenLight: Color.lerp(greenLight, other.greenLight, t)!,
      greenDark: Color.lerp(greenDark, other.greenDark, t)!,
      red: Color.lerp(red, other.red, t)!,
      redLight: Color.lerp(redLight, other.redLight, t)!,
      blue: Color.lerp(blue, other.blue, t)!,
      blueLight: Color.lerp(blueLight, other.blueLight, t)!,
      purple: Color.lerp(purple, other.purple, t)!,
      purpleLight: Color.lerp(purpleLight, other.purpleLight, t)!,
      orange: Color.lerp(orange, other.orange, t)!,
      orangeLight: Color.lerp(orangeLight, other.orangeLight, t)!,
      shadow: shadow,
      shadowSm: shadowSm,
    );
  }
}

class AppTheme {
  static final lightColors = AppColorsExtension(
    bg: const Color(0xFFF7F8FA),
    bg2: const Color(0xFFFFF8E8),
    bg3: const Color(0xFFFFEEF0),
    card: const Color(0xFFFFFFFF),
    card2: const Color(0xFFFFFCF3),
    cardBorder: const Color(0x12000000),
    text: const Color(0xFF171A1F),
    text2: const Color(0xFF4D5662),
    text3: const Color(0xFF8A94A3),
    yellow: const Color(0xFFF8CB46),
    yellowLight: const Color(0xFFFFF3C4),
    yellowDark: const Color(0xFF9C6500),
    green: const Color(0xFF0C831F),
    greenLight: const Color(0xFFE7F7EA),
    greenDark: const Color(0xFF086016),
    red: const Color(0xFFE23744),
    redLight: const Color(0xFFFFEAED),
    blue: const Color(0xFF276EF1),
    blueLight: const Color(0xFFEAF1FF),
    purple: const Color(0xFF6D5DF6),
    purpleLight: const Color(0xFFF0EEFF),
    orange: const Color(0xFFFC8019),
    orangeLight: const Color(0xFFFFF0E4),
    shadow: [
      BoxShadow(
        color: const Color(0xFFFC8019).withValues(alpha: 0.10),
        offset: const Offset(0, 8),
        blurRadius: 24,
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        offset: const Offset(0, 2),
        blurRadius: 8,
      ),
    ],
    shadowSm: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.08),
        offset: const Offset(0, 4),
        blurRadius: 14,
      ),
    ],
  );

  static final darkColors = AppColorsExtension(
    bg: const Color(0xFF111316),
    bg2: const Color(0xFF171A1F),
    bg3: const Color(0xFF21181A),
    card: const Color(0xFF1B1F25),
    card2: const Color(0xFF222731),
    cardBorder: const Color(0x1FFFFFFF),
    text: const Color(0xFFF7F8FA),
    text2: const Color(0xFFC2C8D0),
    text3: const Color(0xFF7D8794),
    yellow: const Color(0xFFF8CB46),
    yellowLight: const Color(0x33F8CB46),
    yellowDark: const Color(0xFFFFD76D),
    green: const Color(0xFF3DDC64),
    greenLight: const Color(0x243DDC64),
    greenDark: const Color(0xFF7BF29A),
    red: const Color(0xFFFF5C6C),
    redLight: const Color(0x24FF5C6C),
    blue: const Color(0xFF6EA1FF),
    blueLight: const Color(0x246EA1FF),
    purple: const Color(0xFFA296FF),
    purpleLight: const Color(0x24A296FF),
    orange: const Color(0xFFFF9F43),
    orangeLight: const Color(0x24FF9F43),
    shadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.5),
        offset: const Offset(0, 4),
        blurRadius: 24,
      ),
    ],
    shadowSm: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.4),
        offset: const Offset(0, 2),
        blurRadius: 10,
      ),
    ],
  );

  static ThemeData getLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightColors.bg,
      primaryColor: lightColors.yellow,
      cardColor: Colors.white,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.light().textTheme,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: lightColors.orange,
        brightness: Brightness.light,
        primary: lightColors.orange,
        secondary: lightColors.yellow,
        surface: lightColors.card,
        error: lightColors.red,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightColors.bg,
        foregroundColor: lightColors.text,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: lightColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      extensions: [lightColors],
      useMaterial3: true,
    );
  }

  static ThemeData getDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkColors.bg,
      primaryColor: darkColors.yellow,
      cardColor: darkColors.card,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.dark().textTheme,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: darkColors.orange,
        brightness: Brightness.dark,
        primary: darkColors.orange,
        secondary: darkColors.yellow,
        surface: darkColors.card,
        error: darkColors.red,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkColors.bg,
        foregroundColor: darkColors.text,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: darkColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      extensions: [darkColors],
      useMaterial3: true,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColorsExtension get colors =>
      Theme.of(this).extension<AppColorsExtension>()!;
}

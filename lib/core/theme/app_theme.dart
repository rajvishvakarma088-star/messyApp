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
    bg: const Color(0xFFFFFBEE),
    bg2: const Color(0xFFFFF8E1),
    bg3: const Color(0xFDF5F0DC),
    card: const Color(0xFFFFFFFF),
    card2: const Color(0xFFFFFDF5),
    cardBorder: const Color(0x12000000),
    text: const Color(0xFF1A1A1A),
    text2: const Color(0xFF555555),
    text3: const Color(0xFF999999),
    yellow: const Color(0xFFF0B429),
    yellowLight: const Color(0xFFFFF3CD),
    yellowDark: const Color(0xFFC8820A),
    green: const Color(0xFF0C9E3C),
    greenLight: const Color(0xFFE8F8EE),
    greenDark: const Color(0xFF076B28),
    red: const Color(0xFFE53935),
    redLight: const Color(0xFFFDEAEE),
    blue: const Color(0xFF2563EB),
    blueLight: const Color(0xFFEEF3FF),
    purple: const Color(0xFF7C3AED),
    purpleLight: const Color(0xFFF3F0FF),
    orange: const Color(0xFFF97316),
    orangeLight: const Color(0xFFFFF3EA),
    shadow: [
      BoxShadow(
        color: const Color(0xFFF0B429).withOpacity(0.10),
        offset: const Offset(0, 2),
        blurRadius: 16,
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.06),
        offset: const Offset(0, 1),
        blurRadius: 4,
      ),
    ],
    shadowSm: [
      BoxShadow(
        color: Colors.black.withOpacity(0.07),
        offset: const Offset(0, 1),
        blurRadius: 6,
      ),
    ],
  );

  static final darkColors = AppColorsExtension(
    bg: const Color(0xFF0F0E0A),
    bg2: const Color(0xFF181510),
    bg3: const Color(0xFF1F1B0F),
    card: const Color(0x12FFFFFF),
    card2: const Color(0x0AFFFFFF),
    cardBorder: const Color(0x1AFFFFFF),
    text: const Color(0xFFF5F0E8),
    text2: const Color(0xFFAAA095),
    text3: const Color(0xFF6B6560),
    yellow: const Color(0xFFF0B429),
    yellowLight: const Color(0x24F0B429),
    yellowDark: const Color(0xFFC8820A),
    green: const Color(0xFF2ECC71),
    greenLight: const Color(0x1E2ECC71),
    greenDark: const Color(0xFF25A85E),
    red: const Color(0xFFFF6B6B),
    redLight: const Color(0x1EFF6B6B),
    blue: const Color(0xFF60A5FA),
    blueLight: const Color(0x1E60A5FA),
    purple: const Color(0xFFA78BFA),
    purpleLight: const Color(0x1EA78BFA),
    orange: const Color(0xFFFB923C),
    orangeLight: const Color(0x1EFB923C),
    shadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.5),
        offset: const Offset(0, 4),
        blurRadius: 24,
      ),
    ],
    shadowSm: [
      BoxShadow(
        color: Colors.black.withOpacity(0.4),
        offset: const Offset(0, 2),
        blurRadius: 10,
      ),
    ],
  );

  static ThemeData getLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFFFFBEE),
      primaryColor: const Color(0xFFF0B429),
      cardColor: Colors.white,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData.light().textTheme),
      extensions: [lightColors],
      useMaterial3: true,
    );
  }

  static ThemeData getDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F0E0A),
      primaryColor: const Color(0xFFF0B429),
      cardColor: const Color(0x12FFFFFF),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData.dark().textTheme),
      extensions: [darkColors],
      useMaterial3: true,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColorsExtension get colors =>
      Theme.of(this).extension<AppColorsExtension>()!;
}

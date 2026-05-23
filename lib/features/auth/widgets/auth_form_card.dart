import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class AuthFormCard extends StatelessWidget {
  final Widget child;
  final double padding;

  const AuthFormCard({
    super.key,
    required this.child,
    this.padding = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.cardBorder),
        boxShadow: colors.shadow,
      ),
      child: child,
    );
  }
}

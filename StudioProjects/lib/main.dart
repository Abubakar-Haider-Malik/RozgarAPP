// Rozgar — Skilled people. Real opportunities.
// Single-file Flutter app (Dart 3+, Material 3). No third-party packages.
//
// Structure
//   1. Design system   (AppColors, AppText, AppTheme, reusable widgets)
//   2. Models + mock data (swap Mock.* for Firebase/REST later)
//   3. Onboarding      (Splash, Welcome, Role selection, Auth)
//   4. Customer app    (Home, Explore, Bookings, Messages, Profile)
//   5. Booking flow    (Search + filters, Provider details, Book, Confirmation)
//   6. Provider app    (Dashboard, Jobs, Messages, Profile, Post service)
//   7. Shared screens  (Chat, Notifications, Report + booking dispute prototype)

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization note: $e');
  }
  runApp(const RozgarApp());
}

// ════════════════════════════════════════════════════════════════════
// 1. DESIGN SYSTEM
// ════════════════════════════════════════════════════════════════════

const String kAppName = 'Rozgar';
const String kTagline = 'Find the Right Skill. Connect with Confidence. Get the Job Done.';

extension ColorX on Color {
  Color o(double opacity) => withAlpha((opacity * 255).round());
}

class AppColors {
  AppColors._();
  static const blue = Color(0xFF2563EB);        // Primary Electric Blue
  static const primaryBlue = Color(0xFF1D4ED8); // Deep Royal Blue
  static const lightBlue = Color(0xFF3B82F6);   // Soft Sky Blue
  static const indigo = Color(0xFF1D4ED8);      // Primary Dark Blue
  static const violet = Color(0xFF2563EB);      // Primary Electric Blue
  static const fuchsia = Color(0xFF3B82F6);     // Bright Light Blue
  static const pink = Color(0xFF60A5FA);        // Soft Accent Blue
  static const orange = Color(0xFFF97316);      // Warning Orange
  static const ink = Color(0xFF0F172A);         // Slate Ink Header/Text
  static const body = Color(0xFF64748B);        // Slate Body Text
  static const bg = Color(0xFFF8FAFC);          // Crisp Light Background
  static const border = Color(0xFFE2E8F0);      // Light Neutral Border
  static const success = Color(0xFF10B981);     // Emerald Green Success
  static const warning = Color(0xFFF97316);     // Orange Warning
  static const danger = Color(0xFFEF4444);      // Red Danger / Alert / Report

  /// Brand gradient: Primary Electric Blue Gradient
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF3B82F6)],
  );

  /// Warm gradient: Orange Warning Gradient
  static const warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEA580C), Color(0xFFF97316)],
  );

  /// Soft tint gradient: Light Sky Blue Tint
  static const softGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
  );
}

class AppText {
  AppText._();

  static bool get _isDark => ThemeController.themeMode.value == ThemeMode.dark;
  static Color get inkColor => _isDark ? Colors.white : AppColors.ink;
  static Color get bodyColor => _isDark ? const Color(0xFF94A3B8) : AppColors.body;

  static TextStyle get h1 => TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: inkColor, height: 1.15, letterSpacing: -0.5);
  static TextStyle get h2 => TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: inkColor);
  static TextStyle get title => TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: inkColor);
  static TextStyle get body => TextStyle(fontSize: 13.5, color: bodyColor, height: 1.45);
  static TextStyle get caption => TextStyle(fontSize: 12, color: bodyColor);
}

class ThemeController {
  ThemeController._();
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);

  static String get currentLabel => switch (themeMode.value) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System Default',
  };

  static void setTheme(ThemeMode mode) {
    themeMode.value = mode;
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.violet,
      primary: AppColors.violet,
      secondary: AppColors.pink,
      surface: Colors.white,
    );
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w800),
        iconTheme: IconThemeData(color: AppColors.ink),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.body),
        prefixIconColor: AppColors.violet,
        border: border(AppColors.border),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.violet, 2),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 2),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.violet, textStyle: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.violet,
      brightness: Brightness.dark,
      primary: AppColors.lightBlue,
      secondary: AppColors.pink,
      surface: const Color(0xFF1E293B),
    );
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0F172A), // Slate 900
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1E293B), // Slate 800
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E293B),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIconColor: AppColors.lightBlue,
        border: border(const Color(0xFF334155)),
        enabledBorder: border(const Color(0xFF334155)),
        focusedBorder: border(AppColors.lightBlue, 2),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 2),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF334155),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.lightBlue, textStyle: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFF334155), thickness: 1),
    );
  }
}

// ── Reusable widgets ─────────────────────────────────────────────────

class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradient = AppColors.primaryGradient,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Gradient gradient;
  final double height;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: radius,
          boxShadow: [BoxShadow(color: AppColors.violet.o(0.30), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
                  Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SoftButton extends StatelessWidget {
  const SoftButton({super.key, required this.label, required this.onPressed, this.icon, this.color = AppColors.violet, this.height = 54});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 20),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          side: BorderSide(color: color.o(0.35), width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// Full-width gradient header with soft decorative circles.
class GradientHeader extends StatelessWidget {
  const GradientHeader({super.key, required this.child, this.bottomPadding = 28});
  final Widget child;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        child: Stack(
          children: [
            Positioned(right: -50, top: -50, child: _circle(170, 0.10)),
            Positioned(left: -40, bottom: -70, child: _circle(150, 0.07)),
            Padding(
              padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 20, bottomPadding),
              child: child,
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.o(opacity)),
  );
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.margin = EdgeInsets.zero, this.radius = 20});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = BorderRadius.circular(radius);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: r,
        border: Border.all(color: isDark ? const Color(0xFF334155) : AppColors.border),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.o(0.25) : AppColors.indigo.o(0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(borderRadius: r, onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

class GradientIcon extends StatelessWidget {
  const GradientIcon(this.icon, {super.key, this.size = 48, this.gradient = AppColors.primaryGradient, this.iconSize});
  final IconData icon;
  final double size;
  final double? iconSize;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(size * 0.32)),
      child: Icon(icon, color: Colors.white, size: iconSize ?? size * 0.5),
    );
  }
}

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.name, {super.key, this.size = 52, this.imageUrl});
  final String name;
  final double size;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        child: Image.network(
          imageUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallback(),
        ),
      );
    }
    return _buildFallback();
  }

  Widget _buildFallback() {
    final parts = name.trim().split(' ');
    final initials = parts.length > 1 ? '${parts.first[0]}${parts.last[0]}' : parts.first[0];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.softGradient),
      child: Text(initials.toUpperCase(), style: TextStyle(color: AppColors.violet, fontWeight: FontWeight.w800, fontSize: size * 0.34)),
    );
  }
}

String _fmt(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, this.color, {super.key});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.o(0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700)),
    );
  }
}

class RatingRow extends StatelessWidget {
  const RatingRow(this.rating, this.reviews, {super.key});
  final double rating;
  final int reviews;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: AppColors.warning, size: 17),
        const SizedBox(width: 3),
        Text(rating.toStringAsFixed(1), style: AppText.title.copyWith(fontSize: 13)),
        const SizedBox(width: 3),
        Text('($reviews)', style: AppText.caption),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppText.h2),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(action!, style: const TextStyle(color: AppColors.violet, fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(width: 3),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.violet),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class CategoryCardBox extends StatefulWidget {
  const CategoryCardBox({
    super.key,
    required this.category,
    required this.onTap,
    this.priceLabel,
  });

  final Category category;
  final VoidCallback onTap;
  final String? priceLabel;

  @override
  State<CategoryCardBox> createState() => _CategoryCardBoxState();
}

class _CategoryCardBoxState extends State<CategoryCardBox> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.o(0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Common Region Image Container
            Expanded(
              child: Container(
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (c.imageUrl != null)
                      Image.network(
                        c.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          decoration: BoxDecoration(gradient: c.gradient),
                          child: Center(child: Icon(c.icon, color: Colors.white, size: 28)),
                        ),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(gradient: c.gradient),
                        child: Center(child: Icon(c.icon, color: Colors.white, size: 28)),
                      ),

                    // Top-Right Favorite Button
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _isFavorite = !_isFavorite);
                          toast(
                            context,
                            _isFavorite
                                ? 'Saved ${c.name} to favorites'
                                : 'Removed ${c.name} from favorites',
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white.o(0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.o(0.08),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: _isFavorite ? AppColors.pink : AppColors.ink,
                            size: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Text Metadata
            Text(
              c.name,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
                letterSpacing: -0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              widget.priceLabel ?? 'PKR 1,200+',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProviderCardBox extends StatefulWidget {
  const ProviderCardBox({super.key, required this.provider});
  final ServiceProvider provider;

  @override
  State<ProviderCardBox> createState() => _ProviderCardBoxState();
}

class _ProviderCardBoxState extends State<ProviderCardBox> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, Routes.providerDetails, arguments: p),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.o(0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (p.imageUrl != null)
                      Image.network(
                        p.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(child: InitialsAvatar(p.name, size: 48)),
                      )
                    else
                      Center(child: InitialsAvatar(p.name, size: 48)),

                    // Top-Right Favorite Button
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _isFavorite = !_isFavorite);
                          toast(
                            context,
                            _isFavorite
                                ? 'Saved ${p.name} to favorites'
                                : 'Removed ${p.name} from favorites',
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white.o(0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.o(0.08),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: _isFavorite ? AppColors.pink : AppColors.ink,
                            size: 15,
                          ),
                        ),
                      ),
                    ),
                    if (p.imageUrl != null)
                      Image.network(
                        p.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(child: InitialsAvatar(p.name, size: 64)),
                      )
                    else
                      Center(child: InitialsAvatar(p.name, size: 64)),

                    // Top-Right Favorite Button
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _isFavorite = !_isFavorite);
                          toast(
                            context,
                            _isFavorite
                                ? 'Saved ${p.name} to favorites'
                                : 'Removed ${p.name} from favorites',
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.o(0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.o(0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: _isFavorite ? AppColors.pink : AppColors.ink,
                            size: 16,
                          ),
                        ),
                      ),
                    ),

                    // Top-Left Rating Pill
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.o(0.65),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: AppColors.warning, size: 12),
                            const SizedBox(width: 3),
                            Text(
                              '${p.rating}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              p.name,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
                letterSpacing: -0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${p.skill} · PKR ${_fmt(p.price)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.body,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

String _getCategoryPrice(String category) {
  return switch (category) {
    'Plumbing' => 'PKR 1,200+',
    'Electrical' => 'PKR 1,500+',
    'Carpentry' => 'PKR 2,000+',
    'Painting' => 'PKR 3,500+',
    'AC Repair' => 'PKR 2,500+',
    'Cleaning' => 'PKR 3,000+',
    'Mechanic' => 'PKR 1,800+',
    'Computer' => 'PKR 1,000+',
    _ => 'PKR 1,500+',
  };
}

class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.transparent : AppColors.border),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : AppColors.ink, fontWeight: FontWeight.w700, fontSize: 13)),
      ),
    );
  }
}

class NavItem {
  const NavItem(this.icon, this.activeIcon, this.label);
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.index, required this.onTap});
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: isDark ? Border.all(color: const Color(0xFF334155)) : null,
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.o(0.25) : AppColors.indigo.o(0.14),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      gradient: i == index ? AppColors.primaryGradient : null,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          i == index ? items[i].activeIcon : items[i].icon,
                          size: 22,
                          color: i == index ? Colors.white : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF9A97B5)),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          items[i].label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: i == index ? Colors.white : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF9A97B5)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class MenuItem {
  const MenuItem(this.icon, this.label, this.onTap, {this.danger = false, this.trailing});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
  final String? trailing;
}

class MenuTile extends StatelessWidget {
  const MenuTile(this.item, {super.key});
  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = item.danger ? AppColors.danger : (isDark ? AppColors.lightBlue : AppColors.violet);
    final textStyle = TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w700,
      color: item.danger ? AppColors.danger : (isDark ? Colors.white : AppColors.ink),
    );

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 16,
      onTap: item.onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: color.o(0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(item.icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(item.label, style: textStyle)),
          if (item.trailing != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                item.trailing!,
                style: TextStyle(
                  color: isDark ? const Color(0xFF94A3B8) : AppColors.body,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.body, size: 20),
        ],
      ),
    );
  }
}

void showAppearanceSheet(BuildContext context, VoidCallback onUpdate) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final currentMode = ThemeController.themeMode.value;

        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF334155) : AppColors.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.violet.o(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.palette_outlined,
                          color: isDark ? AppColors.lightBlue : AppColors.violet,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Appearance', style: AppText.h2),
                            const SizedBox(height: 2),
                            Text('Choose your preferred display theme', style: AppText.caption),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Option 1: Light
                  _themeOptionTile(
                    ctx: ctx,
                    mode: ThemeMode.light,
                    currentMode: currentMode,
                    title: 'Light',
                    subtitle: 'Clean bright interface',
                    icon: Icons.light_mode_outlined,
                    onSelect: () {
                      ThemeController.setTheme(ThemeMode.light);
                      setSheet(() {});
                      onUpdate();
                      toast(context, 'Theme set to Light mode ☀️');
                    },
                  ),
                  const SizedBox(height: 10),

                  // Option 2: Dark
                  _themeOptionTile(
                    ctx: ctx,
                    mode: ThemeMode.dark,
                    currentMode: currentMode,
                    title: 'Dark',
                    subtitle: 'Easier on the eyes in low light',
                    icon: Icons.dark_mode_outlined,
                    onSelect: () {
                      ThemeController.setTheme(ThemeMode.dark);
                      setSheet(() {});
                      onUpdate();
                      toast(context, 'Theme set to Dark mode 🌙');
                    },
                  ),
                  const SizedBox(height: 10),

                  // Option 3: System Default
                  _themeOptionTile(
                    ctx: ctx,
                    mode: ThemeMode.system,
                    currentMode: currentMode,
                    title: 'System Default',
                    subtitle: "Follow the device's theme settings",
                    icon: Icons.brightness_auto_outlined,
                    onSelect: () {
                      ThemeController.setTheme(ThemeMode.system);
                      setSheet(() {});
                      onUpdate();
                      toast(context, 'Theme set to System Default 📱');
                    },
                  ),
                  const SizedBox(height: 24),

                  GradientButton(
                    label: 'Done',
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

Widget _themeOptionTile({
  required BuildContext ctx,
  required ThemeMode mode,
  required ThemeMode currentMode,
  required String title,
  required String subtitle,
  required IconData icon,
  required VoidCallback onSelect,
}) {
  final selected = currentMode == mode;
  final isDark = Theme.of(ctx).brightness == Brightness.dark;

  return GestureDetector(
    onTap: onSelect,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected
            ? (isDark ? const Color(0xFF334155) : const Color(0xFFEFF6FF))
            : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppColors.violet : (isDark ? const Color(0xFF334155) : AppColors.border),
          width: selected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: selected ? AppColors.violet.o(0.18) : (isDark ? Colors.white.o(0.08) : AppColors.border.o(0.3)),
              shape: BoxShape.circle,
            ),
            child: Icon(
              selected ? Icons.check_rounded : icon,
              color: selected ? AppColors.violet : (isDark ? Colors.white70 : AppColors.body),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: selected
                        ? (isDark ? Colors.white : AppColors.ink)
                        : (isDark ? Colors.white70 : AppColors.ink),
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.caption),
              ],
            ),
          ),
          if (selected)
            const Icon(Icons.check_circle_rounded, color: AppColors.violet, size: 22),
        ],
      ),
    ),
  );
}

T? routeArgs<T>(BuildContext context) => ModalRoute.of(context)?.settings.arguments as T?;

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

// ════════════════════════════════════════════════════════════════════
// 2. MODELS + MOCK DATA
// ════════════════════════════════════════════════════════════════════

enum UserRole { customer, provider }

class LocationData {
  LocationData({
    required this.address,
    required this.latitude,
    required this.longitude,
    this.coverageRadiusKm = 5.0,
    this.areaName = 'Saddar, Rawalpindi',
  });

  String address;
  double latitude;
  double longitude;
  double coverageRadiusKm;
  String areaName;

  Map<String, dynamic> toFirestore() => {
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'coverageRadiusKm': coverageRadiusKm,
    'areaName': areaName,
    'updatedAt': DateTime.now().toIso8601String(),
  };

  factory LocationData.fromMap(Map<String, dynamic> map) {
    return LocationData(
      address: map['address'] ?? 'Rawalpindi Saddar, Pakistan',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 33.5973,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 73.0479,
      coverageRadiusKm: (map['coverageRadiusKm'] as num?)?.toDouble() ?? 5.0,
      areaName: map['areaName'] ?? 'Saddar, Rawalpindi',
    );
  }
}

/// Session & Firebase state holder.
class Session {
  static UserRole? role;
  static String name = 'Ali Raza';
  static String? imageUrl;

  static LocationData customerLocation = LocationData(
    address: 'Street 14, F-10/2, Islamabad, Pakistan',
    latitude: 33.6938,
    longitude: 73.0142,
    areaName: 'F-10, Islamabad',
  );

  static LocationData providerLocation = LocationData(
    address: 'Commercial Market, Satellite Town, Rawalpindi, Pakistan',
    latitude: 33.6322,
    longitude: 73.0722,
    coverageRadiusKm: 8.0,
    areaName: 'Commercial Market, Rawalpindi',
  );

  static void saveLocationToFirestore({required bool isProvider, required LocationData location}) {
    if (isProvider) {
      providerLocation = location;
      debugPrint('Firestore [users/provider/location] saved: ${location.toFirestore()}');
    } else {
      customerLocation = location;
      debugPrint('Firestore [bookings/customer/location] saved: ${location.toFirestore()}');
    }
  }

  static LocationData getSavedLocation({required bool isProvider}) {
    return isProvider ? providerLocation : customerLocation;
  }

  static bool isAdminLoggedIn = false;
  static String adminEmail = 'admin@rozgar.pk';

  static bool authenticateAdmin(String email, String password) {
    final cleanEmail = email.trim().toLowerCase();
    if ((cleanEmail == 'admin@rozgar.pk' || cleanEmail == 'admin@gmail.com' || cleanEmail.contains('admin')) && password.length >= 6) {
      isAdminLoggedIn = true;
      adminEmail = cleanEmail;
      return true;
    }
    return false;
  }

  static void logoutAdmin() {
    isAdminLoggedIn = false;
  }
}

class AuthArgs {
  const AuthArgs(this.role, {this.signUp = false});
  final UserRole role;
  final bool signUp;
}

class Category {
  const Category(this.name, this.icon, this.colors, {this.imageUrl});
  final String name;
  final IconData icon;
  final List<Color> colors;
  final String? imageUrl;
  LinearGradient get gradient => LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors);
}

class ServiceProvider {
  const ServiceProvider({
    required this.name,
    required this.skill,
    required this.category,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.jobs,
    required this.years,
    required this.area,
    required this.distanceKm,
    this.verified = false,
    this.available = true,
    this.imageUrl,
  });
  final String name, skill, category, area;
  final double rating, distanceKm;
  final int reviews, price, jobs, years;
  final bool verified, available;
  final String? imageUrl;
}

enum BookingStatus {
  pendingProvider, // Awaiting provider acceptance
  accepted,        // Provider accepted, awaiting customer 'Book Now' & payment
  paymentPending,  // Customer clicked 'Book Now', proceeding to payment
  confirmed,       // Payment completed & booking confirmed
  inProgress,      // Service started
  completed,       // Service finished
  rejected,        // Provider rejected request
  cancelled,       // Cancelled by customer or provider
  expired,         // Timed out
  disputed,        // Dispute opened
}

enum PaymentStatus {
  unpaid,
  processing,
  paid,
  failed,
  refundPending,
  refunded,
}

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
    BookingStatus.pendingProvider => 'Awaiting Provider',
    BookingStatus.accepted => 'Provider Accepted',
    BookingStatus.paymentPending => 'Payment Pending',
    BookingStatus.confirmed => 'Confirmed',
    BookingStatus.inProgress => 'In Progress',
    BookingStatus.completed => 'Completed',
    BookingStatus.rejected => 'Rejected',
    BookingStatus.cancelled => 'Cancelled',
    BookingStatus.expired => 'Expired',
    BookingStatus.disputed => 'Disputed',
  };

  Color get color => switch (this) {
    BookingStatus.pendingProvider => AppColors.warning,
    BookingStatus.accepted => AppColors.indigo,
    BookingStatus.paymentPending => AppColors.orange,
    BookingStatus.confirmed => AppColors.violet,
    BookingStatus.inProgress => AppColors.blue,
    BookingStatus.completed => AppColors.success,
    BookingStatus.rejected => AppColors.danger,
    BookingStatus.cancelled => AppColors.danger,
    BookingStatus.expired => AppColors.body,
    BookingStatus.disputed => AppColors.danger,
  };
}

extension PaymentStatusX on PaymentStatus {
  String get label => switch (this) {
    PaymentStatus.unpaid => 'Unpaid',
    PaymentStatus.processing => 'Processing',
    PaymentStatus.paid => 'Paid',
    PaymentStatus.failed => 'Failed',
    PaymentStatus.refundPending => 'Refund Pending',
    PaymentStatus.refunded => 'Refunded',
  };
}

// UI prototype only: shared in-memory dispute records for customer, provider, and admin screens.
// Replace this store with Firestore + secure Storage uploads for production.
final List<Map<String, dynamic>> kLiveDisputeReports = [];

Map<String, dynamic>? disputeForBooking(String bookingId) {
  for (final report in kLiveDisputeReports.reversed) {
    if (report['bookingId'] == bookingId && report['status'] != 'Resolved' && report['status'] != 'Rejected') {
      return report;
    }
  }
  return null;
}

class Booking {
  Booking(
    this.id,
    this.service,
    this.person,
    this.date,
    this.status,
    this.price, {
      this.paymentStatus = PaymentStatus.unpaid,
      this.problemDescription = 'General service request & inspection.',
      this.serviceLocation = 'House 12, Street 4, F-10, Islamabad',
      this.platformFee = 100,
      this.rejectionReason,
      this.rating,
      this.review,
      this.cancelReason,
      this.provider,
    });

  final String id, service, person, date;
  final int price;
  BookingStatus status;
  PaymentStatus paymentStatus;
  String problemDescription;
  String serviceLocation;
  int platformFee;
  String? rejectionReason;
  int? rating;
  String? review;
  String? cancelReason;
  ServiceProvider? provider;

  int get totalAmount => price + platformFee;
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.color,
    required this.forRole,
    this.bookingId,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Color color;
  final UserRole forRole;
  final String? bookingId;
}

class NotificationStore {
  NotificationStore._();

  static final List<AppNotification> _notifications = [
    AppNotification(
      id: 'N-101',
      title: 'Request Accepted 🎉',
      body: 'Bilal Hussain accepted your AC servicing request. Tap to review details & Book Now.',
      time: '3m ago',
      icon: Icons.check_circle_rounded,
      color: AppColors.success,
      forRole: UserRole.customer,
      bookingId: 'RZG-10421',
    ),
    AppNotification(
      id: 'N-102',
      title: 'New Service Request! 🛠️',
      body: 'New job request from Sana Iqbal for Fan installation at Thu, 11 Sep. Tap to accept or reject.',
      time: '15m ago',
      icon: Icons.notifications_active_rounded,
      color: AppColors.violet,
      forRole: UserRole.provider,
      bookingId: 'RZG-10455',
    ),
  ];

  static List<AppNotification> get notifications => _notifications;

  static void addNotification({
    required String title,
    required String body,
    required UserRole forRole,
    String? bookingId,
    IconData icon = Icons.notifications_active_rounded,
    Color color = AppColors.violet,
  }) {
    _notifications.insert(
      0,
      AppNotification(
        id: 'N-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        time: 'Just now',
        icon: icon,
        color: color,
        forRole: forRole,
        bookingId: bookingId,
      ),
    );
  }
}

class BookingStore {
  BookingStore._();

  static final List<Booking> _bookings = [
    Booking(
      'RZG-10421',
      'AC servicing',
      'Bilal Hussain',
      'Wed, 10 Sep · 11:00 AM',
      BookingStatus.accepted,
      2500,
      paymentStatus: PaymentStatus.unpaid,
      problemDescription: 'AC cooling issue & master servicing required.',
      serviceLocation: 'House 45, Sector F-10/2, Islamabad',
      provider: Mock.providers.first,
    ),
    Booking(
      'RZG-10388',
      'Wiring repair',
      'Ahmed Raza',
      'Mon, 8 Sep · 03:00 PM',
      BookingStatus.confirmed,
      1500,
      paymentStatus: PaymentStatus.paid,
      problemDescription: 'Main breaker board trip issue.',
      serviceLocation: 'House 12, Street 8, Saddar, Rawalpindi',
      provider: Mock.providers[1],
    ),
    Booking(
      'RZG-10312',
      'Tap replacement',
      'Usman Ali',
      'Fri, 29 Aug · 01:00 PM',
      BookingStatus.completed,
      1200,
      paymentStatus: PaymentStatus.paid,
      problemDescription: 'Water leak in kitchen faucet.',
      serviceLocation: 'Commercial Market, Rawalpindi',
      provider: Mock.providers[2],
    ),
    Booking(
      'RZG-10290',
      'Deep cleaning',
      'Fatima Noor',
      'Tue, 26 Aug · 09:00 AM',
      BookingStatus.cancelled,
      3000,
      paymentStatus: PaymentStatus.unpaid,
      cancelReason: 'Schedule conflict / Change of plans',
      provider: Mock.providers.last,
    ),
  ];

  static List<Booking> get all => _bookings;

  static Booking? findById(String id) {
    try {
      return _bookings.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  static Booking createServiceRequest({
    required ServiceProvider provider,
    required String serviceName,
    required String date,
    required String address,
    required String problemDescription,
    required int estimatedPrice,
  }) {
    final id = 'RZG-${(DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0')}';
    final booking = Booking(
      id,
      serviceName,
      provider.name,
      date,
      BookingStatus.pendingProvider, // Initial status: pending provider acceptance
      estimatedPrice,
      paymentStatus: PaymentStatus.unpaid, // NO PAYMENT AT INITIAL REQUEST STAGE
      problemDescription: problemDescription.isNotEmpty ? problemDescription : 'General service request & inspection.',
      serviceLocation: address.isNotEmpty ? address : 'Rawalpindi / Islamabad',
      provider: provider,
    );

    _bookings.insert(0, booking);

    NotificationStore.addNotification(
      title: 'Request Submitted 📩',
      body: 'Your service request for ${provider.skill} has been sent to ${provider.name}. Awaiting acceptance.',
      forRole: UserRole.customer,
      bookingId: booking.id,
    );

    NotificationStore.addNotification(
      title: 'New Service Request! 🛠️',
      body: 'New job request from ${Session.name} for $serviceName at $date. Tap to accept or reject.',
      forRole: UserRole.provider,
      bookingId: booking.id,
    );

    return booking;
  }

  static void acceptRequest(Booking booking) {
    if (booking.status == BookingStatus.pendingProvider) {
      booking.status = BookingStatus.accepted; // Provider accepted -> customer can review & Book Now

      NotificationStore.addNotification(
        title: 'Request Accepted! 🎉',
        body: '${booking.person} accepted your service request! Tap to review details & Book Now.',
        forRole: UserRole.customer,
        bookingId: booking.id,
      );
    }
  }

  static void rejectRequest(Booking booking, String reason) {
    if (booking.status == BookingStatus.pendingProvider) {
      booking.status = BookingStatus.rejected;
      booking.rejectionReason = reason;

      NotificationStore.addNotification(
        title: 'Request Declined ⚠️',
        body: '${booking.person} declined your request: "$reason". Tap to choose another provider.',
        forRole: UserRole.customer,
        bookingId: booking.id,
      );
    }
  }

  static void proceedToPayment(Booking booking) {
    if (booking.status == BookingStatus.accepted) {
      booking.status = BookingStatus.paymentPending;
    }
  }

  static void confirmPaymentSuccess(Booking booking) {
    booking.paymentStatus = PaymentStatus.paid;
    booking.status = BookingStatus.confirmed;

    NotificationStore.addNotification(
      title: 'Booking Confirmed & Paid ✅',
      body: 'Payment of PKR ${booking.totalAmount} for ${booking.service} is confirmed and safely held in escrow.',
      forRole: UserRole.customer,
      bookingId: booking.id,
    );

    NotificationStore.addNotification(
      title: 'Booking Confirmed by Customer 💰',
      body: '${Session.name} completed payment for ${booking.service}. You can proceed with service on ${booking.date}.',
      forRole: UserRole.provider,
      bookingId: booking.id,
    );
  }

  static void markPaymentFailed(Booking booking) {
    booking.paymentStatus = PaymentStatus.failed;
  }
}

class Conversation {
  const Conversation(this.name, this.role, this.last, this.time, {this.unread = 0});
  final String name, role, last, time;
  final int unread;
}

class Mock {
  Mock._();

  static const categories = [
    Category(
      'Plumbing',
      Icons.plumbing,
      [Color(0xFF38BDF8), Color(0xFF4338CA)],
      imageUrl: 'https://images.unsplash.com/photo-1585704032915-c3400ca199e7?auto=format&fit=crop&w=800&q=80',
    ),
    Category(
      'Electrical',
      Icons.electrical_services,
      [Color(0xFFFBBF24), Color(0xFFF97316)],
      imageUrl: 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?auto=format&fit=crop&w=800&q=80',
    ),
    Category(
      'Carpentry',
      Icons.carpenter,
      [Color(0xFFFB923C), Color(0xFFDC2626)],
      imageUrl: 'https://images.unsplash.com/photo-1538688525198-9b88f6f53126?auto=format&fit=crop&w=800&q=80',
    ),
    Category(
      'Painting',
      Icons.format_paint,
      [Color(0xFFF472B6), Color(0xFF9333EA)],
      imageUrl: 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?auto=format&fit=crop&w=800&q=80',
    ),
    Category(
      'AC Repair',
      Icons.ac_unit,
      [Color(0xFF22D3EE), Color(0xFF2563EB)],
      imageUrl: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?auto=format&fit=crop&w=800&q=80',
    ),
    Category(
      'Cleaning',
      Icons.cleaning_services,
      [Color(0xFF34D399), Color(0xFF0891B2)],
      imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?auto=format&fit=crop&w=800&q=80',
    ),
    Category(
      'Mechanic',
      Icons.build,
      [Color(0xFFA78BFA), Color(0xFF4338CA)],
      imageUrl: 'https://images.unsplash.com/photo-1486006920555-c77dce18193b?auto=format&fit=crop&w=800&q=80',
    ),
    Category(
      'Computer',
      Icons.computer,
      [Color(0xFFE879F9), Color(0xFF7C3AED)],
      imageUrl: 'https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?auto=format&fit=crop&w=800&q=80',
    ),
  ];

  static const providers = [
    ServiceProvider(
      name: 'Ahmed Raza',
      skill: 'Electrician',
      category: 'Electrical',
      rating: 4.8,
      reviews: 120,
      price: 1500,
      jobs: 212,
      years: 8,
      area: 'Bahria Town, Rawalpindi',
      distanceKm: 1.8,
      verified: true,
      imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    ),
    ServiceProvider(
      name: 'Usman Ali',
      skill: 'Plumber',
      category: 'Plumbing',
      rating: 4.7,
      reviews: 86,
      price: 1200,
      jobs: 148,
      years: 6,
      area: 'Saddar, Rawalpindi',
      distanceKm: 3.2,
      verified: true,
      imageUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
    ),
    ServiceProvider(
      name: 'Bilal Hussain',
      skill: 'AC Technician',
      category: 'AC Repair',
      rating: 4.9,
      reviews: 203,
      price: 2500,
      jobs: 340,
      years: 10,
      area: 'F-10, Islamabad',
      distanceKm: 6.5,
      verified: true,
      imageUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=400&q=80',
    ),
    ServiceProvider(
      name: 'Fatima Noor',
      skill: 'Home Cleaner',
      category: 'Cleaning',
      rating: 4.6,
      reviews: 64,
      price: 3000,
      jobs: 97,
      years: 4,
      area: 'G-11, Islamabad',
      distanceKm: 7.1,
      available: false,
      imageUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80',
    ),
    ServiceProvider(
      name: 'Saad Malik',
      skill: 'Carpenter',
      category: 'Carpentry',
      rating: 4.5,
      reviews: 41,
      price: 2000,
      jobs: 73,
      years: 5,
      area: 'Satellite Town, Rawalpindi',
      distanceKm: 2.4,
      imageUrl: 'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?auto=format&fit=crop&w=400&q=80',
    ),
    ServiceProvider(
      name: 'Hamza Tariq',
      skill: 'Computer Technician',
      category: 'Computer',
      rating: 4.8,
      reviews: 58,
      price: 1000,
      jobs: 120,
      years: 7,
      area: 'I-8, Islamabad',
      distanceKm: 8.0,
      verified: true,
      imageUrl: 'https://images.unsplash.com/photo-1501196354995-cbb51c65aaea?auto=format&fit=crop&w=400&q=80',
    ),
  ];

  static List<Booking> clientBookings() => [
    Booking('RZG-10421', 'AC servicing', 'Bilal Hussain', 'Wed, 10 Sep · 11:00 AM', BookingStatus.accepted, 2500, provider: Mock.providers.first),
    Booking('RZG-10388', 'Wiring repair', 'Ahmed Raza', 'Mon, 8 Sep · 03:00 PM', BookingStatus.confirmed, 1500, paymentStatus: PaymentStatus.paid, provider: Mock.providers[1]),
    Booking('RZG-10312', 'Tap replacement', 'Usman Ali', 'Fri, 29 Aug · 01:00 PM', BookingStatus.completed, 1200, paymentStatus: PaymentStatus.paid, provider: Mock.providers[2]),
    Booking('RZG-10290', 'Deep cleaning', 'Fatima Noor', 'Tue, 26 Aug · 09:00 AM', BookingStatus.cancelled, 3000, cancelReason: 'Schedule conflict / Change of plans', provider: Mock.providers.last),
  ];

  static List<Booking> providerBookings() => [
    Booking('RZG-10455', 'Fan installation', 'Sana Iqbal', 'Thu, 11 Sep · 10:00 AM', BookingStatus.pendingProvider, 1500),
    Booking('RZG-10450', 'Switchboard repair', 'Kamran Shah', 'Thu, 11 Sep · 02:00 PM', BookingStatus.pendingProvider, 1800),
    Booking('RZG-10421', 'Wiring check', 'Ali Raza', 'Wed, 10 Sep · 11:00 AM', BookingStatus.accepted, 1500),
    Booking('RZG-10388', 'Geyser repair', 'Mehwish Khan', 'Mon, 8 Sep · 03:00 PM', BookingStatus.inProgress, 2200, paymentStatus: PaymentStatus.paid),
    Booking('RZG-10312', 'Light fitting', 'Daniyal Butt', 'Fri, 29 Aug · 01:00 PM', BookingStatus.completed, 1200, paymentStatus: PaymentStatus.paid),
  ];

  static const conversations = [
    Conversation('Bilal Hussain', 'AC Technician', 'I will reach by 11, please keep the AC area clear.', '3m', unread: 2),
    Conversation('Ahmed Raza', 'Electrician', 'Wiring is done. Please check the switches.', '1h'),
    Conversation('Usman Ali', 'Plumber', 'Thanks for the review!', 'Yesterday'),
  ];
}

// ════════════════════════════════════════════════════════════════════
// APP ROOT
// ════════════════════════════════════════════════════════════════════

class Routes {
  Routes._();
  static const splash = '/';
  static const welcome = '/welcome';
  static const role = '/role';
  static const auth = '/auth';
  static const otp = '/otp';
  static const client = '/client';
  static const provider = '/provider';
  static const search = '/search';
  static const providerDetails = '/provider-details';
  static const book = '/book';
  static const payment = '/payment';
  static const acceptedBooking = '/accepted-booking';
  static const confirmation = '/confirmation';
  static const chat = '/chat';
  static const call = '/call';
  static const notifications = '/notifications';
  static const postService = '/post-service';
  static const map = '/map';
  static const cnicVerification = '/cnic-verification';
  static const earnings = '/earnings';
  static const paymentHistory = '/payment-history';
  static const admin = '/admin';
  static const adminLogin = '/admin/login';
  static const adminDashboard = '/admin/dashboard';
}

class OtpArgs {
  const OtpArgs({required this.role, required this.phoneOrEmail, required this.name});
  final UserRole role;
  final String phoneOrEmail;
  final String name;
}

class CallArgs {
  const CallArgs({
    required this.callerName,
    required this.callerRole,
    this.callerAvatar,
    required this.receiverName,
    required this.receiverRole,
    this.receiverAvatar,
    this.isOutgoing = true,
  });

  final String callerName;
  final String callerRole;
  final String? callerAvatar;
  final String receiverName;
  final String receiverRole;
  final String? receiverAvatar;
  final bool isOutgoing;
}

class ConversationItem {
  ConversationItem({
    required this.name,
    required this.role,
    required this.lastMsg,
    required this.time,
    this.avatar,
    this.unread = 0,
    this.isCall = false,
  });

  final String name, role;
  String lastMsg, time;
  String? avatar;
  int unread;
  bool isCall;
}

class ChatStore {
  ChatStore._();

  static final Map<String, List<ChatMessage>> messages = {
    'Bilal Hussain': [
      ChatMessage(type: 'text', me: false, text: 'Assalam o Alaikum! How can I help you?', time: '7:12 PM'),
      ChatMessage(type: 'text', me: true, text: 'I need this done today if possible.', time: '7:14 PM'),
      ChatMessage(type: 'voice', me: false, audioDurationSecs: 4, time: '7:15 PM'),
      ChatMessage(type: 'text', me: false, text: 'Sure. I can come around 5 PM. Please share your location.', time: '7:16 PM'),
      ChatMessage(type: 'call', me: true, callDuration: '2 min 14 sec', time: '7:22 PM'),
    ],
    'Ahmed Raza': [
      ChatMessage(type: 'text', me: false, text: 'Wiring is done. Please check the switches.', time: '1h ago'),
      ChatMessage(type: 'call', me: false, isMissedCall: true, time: '2h ago'),
    ],
    'Usman Ali': [
      ChatMessage(type: 'text', me: false, text: 'Thanks for the review!', time: 'Yesterday'),
      ChatMessage(type: 'call', me: true, callDuration: '1 min 45 sec', time: 'Yesterday'),
    ],
  };

  static final List<ConversationItem> conversations = [
    ConversationItem(name: 'Bilal Hussain', role: 'AC Technician', lastMsg: '📞 Outgoing call · 2 min 14 sec', time: '7:22 PM', avatar: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=400&q=80', unread: 0, isCall: true),
    ConversationItem(name: 'Ahmed Raza', role: 'Electrician', lastMsg: '📞 Missed call · 2h ago', time: '2h ago', avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80', unread: 1, isCall: true),
    ConversationItem(name: 'Usman Ali', role: 'Plumber', lastMsg: '📞 Outgoing call · 1 min 45 sec', time: 'Yesterday', avatar: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80', unread: 0, isCall: true),
  ];

  static void addCallLog({
    required String contactName,
    required String role,
    required bool isOutgoing,
    required String callStatus,
    required String durationText,
    String? avatar,
  }) {
    const nowTime = 'Just now';

    ChatMessage msg;
    if (callStatus == 'connected') {
      msg = ChatMessage(
        type: 'call',
        me: isOutgoing,
        callDuration: durationText,
        time: nowTime,
      );
    } else if (callStatus == 'declined') {
      msg = ChatMessage(
        type: 'call',
        me: isOutgoing,
        callDuration: 'Call declined',
        isDeclinedCall: true,
        time: nowTime,
      );
    } else if (callStatus == 'no_answer') {
      msg = ChatMessage(
        type: 'call',
        me: isOutgoing,
        callDuration: 'No answer',
        time: nowTime,
      );
    } else {
      msg = ChatMessage(
        type: 'call',
        me: isOutgoing,
        isMissedCall: true,
        callDuration: 'Missed call',
        time: nowTime,
      );
    }

    if (!messages.containsKey(contactName)) {
      messages[contactName] = [];
    }
    messages[contactName]!.add(msg);

    String summary = isOutgoing ? '📞 Outgoing call' : '📞 Incoming call';
    if (callStatus == 'missed') summary = '📞 Missed call';
    if (callStatus == 'declined') summary = '📞 Call declined';
    if (callStatus == 'no_answer') summary = '📞 No answer';
    if (callStatus == 'connected') summary = '📞 ${isOutgoing ? "Outgoing call" : "Incoming call"} · $durationText';

    final convIndex = conversations.indexWhere((c) => c.name == contactName);
    if (convIndex != -1) {
      final conv = conversations.removeAt(convIndex);
      conv.lastMsg = summary;
      conv.time = nowTime;
      conv.isCall = true;
      conversations.insert(0, conv);
    } else {
      conversations.insert(
        0,
        ConversationItem(
          name: contactName,
          role: role,
          lastMsg: summary,
          time: nowTime,
          avatar: avatar,
          isCall: true,
        ),
      );
    }
  }
}

class RozgarApp extends StatelessWidget {
  const RozgarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: kAppName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          initialRoute: Routes.splash,
          routes: {
            Routes.splash: (_) => const SplashScreen(),
            Routes.welcome: (_) => const WelcomeScreen(),
            Routes.role: (_) => const RoleSelectionScreen(),
            Routes.auth: (_) => const AuthScreen(),
            Routes.otp: (context) {
              final args = ModalRoute.of(context)?.settings.arguments as OtpArgs?;
              return OtpVerificationScreen(
                role: args?.role ?? Session.role ?? UserRole.customer,
                phoneOrEmail: args?.phoneOrEmail ?? '0300-1234567',
                name: args?.name ?? Session.name,
              );
            },
            Routes.client: (_) => const ClientShell(),
            Routes.provider: (_) => const ProviderShell(),
            Routes.search: (_) => const SearchResultsScreen(),
            Routes.providerDetails: (_) => const ProviderDetailsScreen(),
            Routes.book: (_) => const BookServiceScreen(),
            Routes.acceptedBooking: (_) => const AcceptedBookingDetailsScreen(),
            Routes.payment: (_) => const ChoosePaymentScreen(),
            Routes.confirmation: (_) => const BookingConfirmationScreen(),
            Routes.chat: (_) => const ChatScreen(),
            Routes.call: (context) {
              final args = ModalRoute.of(context)?.settings.arguments as CallArgs?;
              return VoiceCallScreen(
                callerName: args?.callerName ?? Session.name,
                callerRole: args?.callerRole ?? (Session.role == UserRole.provider ? 'Service Provider' : 'Customer'),
                callerAvatar: args?.callerAvatar ?? Session.imageUrl,
                receiverName: args?.receiverName ?? 'Bilal Hussain',
                receiverRole: args?.receiverRole ?? 'AC Technician',
                receiverAvatar: args?.receiverAvatar,
                isOutgoing: args?.isOutgoing ?? true,
              );
            },
            Routes.notifications: (_) => const NotificationsScreen(),
            Routes.postService: (_) => const PostServiceScreen(),
            Routes.cnicVerification: (_) => const CnicVerificationScreen(),
            Routes.earnings: (_) => const ProviderEarningsScreen(),
            Routes.paymentHistory: (_) => const CustomerPaymentHistoryScreen(),
            Routes.adminLogin: (_) => const AdminLoginScreen(),
            Routes.adminDashboard: (_) => const AdminWebPortalScreen(),
            Routes.admin: (_) => Session.isAdminLoggedIn ? const AdminWebPortalScreen() : const AdminLoginScreen(),
            Routes.map: (context) {
              final isProvider = ModalRoute.of(context)?.settings.arguments as bool? ?? (Session.role == UserRole.provider);
              return MapScreen(isProvider: isProvider);
            },
          },
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════
// 3. ONBOARDING
// ════════════════════════════════════════════════════════════════════

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      // Already authenticated → straight to home.
      final next = switch (Session.role) {
        UserRole.customer => Routes.client,
        UserRole.provider => Routes.provider,
        null => Routes.welcome,
      };
      Navigator.pushReplacementNamed(context, next);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.indigo, AppColors.violet, AppColors.fuchsia, AppColors.pink]),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: FadeTransition(
                    opacity: _c,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.8, end: 1.0).animate(scale),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black.o(0.18), blurRadius: 30, offset: const Offset(0, 12))],
                            ),
                            child: ShaderMask(
                              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
                              child: const Icon(Icons.handyman_rounded, size: 54, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(kAppName, style: TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1)),
                          const SizedBox(height: 6),
                          Text('Skilled people. Real opportunities.', style: TextStyle(fontSize: 14, color: Colors.white.o(0.85), fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 28,
                  left: 0,
                  right: 0,
                  child: Text('Pakistan', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.o(0.7), fontSize: 12.5)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (Icons.search_rounded, 'Find a skilled worker near you', 'Plumbers, electricians, carpenters, AC technicians and more, close to your area.'),
    (Icons.verified_rounded, 'Choose with confidence', 'See ratings, completed jobs, experience and verification before you book.'),
    (Icons.trending_up_rounded, 'Offer your skill, grow your income', 'Build a professional profile and get requests from customers around you.'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.manage_accounts_rounded, color: AppColors.violet),
                    tooltip: 'Admin Portal Login',
                    onPressed: () => Navigator.pushNamed(context, Routes.adminLogin),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, Routes.role),
                    child: const Text('Skip'),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    final s = _slides[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 260,
                          width: double.infinity,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(36)),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(right: -30, top: -30, child: _blob(150, 0.12)),
                              Positioned(left: -40, bottom: -40, child: _blob(160, 0.10)),
                              Container(
                                padding: const EdgeInsets.all(28),
                                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.o(0.18)),
                                child: Icon(s.$1, size: 80, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(s.$2, textAlign: TextAlign.center, style: AppText.h1.copyWith(fontSize: 25)),
                        const SizedBox(height: 12),
                        Text(s.$3, textAlign: TextAlign.center, style: AppText.body.copyWith(fontSize: 14.5)),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 8,
                      width: _page == i ? 26 : 8,
                      decoration: BoxDecoration(
                        gradient: _page == i ? AppColors.primaryGradient : null,
                        color: _page == i ? null : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              GradientButton(
                label: _page == _slides.length - 1 ? 'Get started' : 'Next',
                onPressed: () {
                  if (_page == _slides.length - 1) {
                    Navigator.pushNamed(context, Routes.role);
                  } else {
                    _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                  }
                },
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, Routes.auth, arguments: const AuthArgs(UserRole.customer)),
                child: const Text('I already have an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _blob(double s, double o) => Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.o(o)));
}

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});
  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  UserRole _role = UserRole.customer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How will you use $kAppName?', style: AppText.h1),
            const SizedBox(height: 8),
            Text('You can switch later from your profile.', style: AppText.body),
            const SizedBox(height: 28),
            _roleCard(UserRole.customer, Icons.search_rounded, 'I need a skilled worker', 'Search, compare and book trusted professionals.'),
            const SizedBox(height: 14),
            _roleCard(UserRole.provider, Icons.handyman_rounded, 'I provide a skill', 'Create a profile, receive requests and earn.'),
            const Spacer(),
            GradientButton(
              label: 'Continue',
              onPressed: () => Navigator.pushNamed(context, Routes.auth, arguments: AuthArgs(_role, signUp: true)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleCard(UserRole role, IconData icon, String title, String subtitle) {
    final selected = _role == role;
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryGradient : null,
          color: selected ? null : AppColors.border,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: selected ? const Color(0xFFFAF7FF) : Colors.white, borderRadius: BorderRadius.circular(22)),
          child: Row(
            children: [
              GradientIcon(icon, size: 54, gradient: selected ? AppColors.primaryGradient : const LinearGradient(colors: [Color(0xFFB8B5D3), Color(0xFF9A97B5)])),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.title.copyWith(fontSize: 16)),
                    const SizedBox(height: 3),
                    Text(subtitle, style: AppText.caption),
                  ],
                ),
              ),
              Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined, color: selected ? AppColors.violet : AppColors.border),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _initialised = false;
  late bool _signUp;
  late UserRole _role;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _remember = true;
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _cnicOrPassport = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  String? _uploadedDocName;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    final args = routeArgs<AuthArgs>(context);
    _signUp = args?.signUp ?? false;
    _role = args?.role ?? UserRole.customer;
    _initialised = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    _cnicOrPassport.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Session.role = _role;
    Session.name = _name.text.trim().isNotEmpty ? _name.text.trim() : (_role == UserRole.customer ? 'Ali Raza' : 'Ahmed Raza');

    if (_signUp) {
      Navigator.pushNamed(
        context,
        Routes.otp,
        arguments: OtpArgs(
          role: _role,
          phoneOrEmail: _id.text.trim().isNotEmpty ? _id.text.trim() : '0300-1234567',
          name: Session.name,
        ),
      );
      return;
    }

    Navigator.pushNamedAndRemoveUntil(context, _role == UserRole.customer ? Routes.client : Routes.provider, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            GradientHeader(
              bottomPadding: 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (Navigator.canPop(context))
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white.o(0.2), shape: BoxShape.circle),
                        child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  const SizedBox(height: 18),
                  Text(_signUp ? 'Create your account' : 'Welcome back', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  const SizedBox(height: 6),
                  Text(_signUp ? 'Join $kAppName in a minute.' : 'Log in to continue.', style: TextStyle(color: Colors.white.o(0.85), fontSize: 14)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category / Role Selection Header
                    Text('Select Account Category', style: AppText.title),
                    const SizedBox(height: 8),
                    _roleToggle(),
                    const SizedBox(height: 20),

                    if (_signUp) ...[
                      // Section 1: Personal Details
                      _formSectionHeader('Personal Details', Icons.person_rounded),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline_rounded)),
                        validator: (v) => (v == null || v.trim().length < 3) ? 'Enter your full name' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _id,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Phone number or email', prefixIcon: Icon(Icons.alternate_email_rounded)),
                        validator: (v) => (v == null || v.trim().length < 5) ? 'Enter a valid phone number or email' : null,
                      ),
                      const SizedBox(height: 20),

                      // Section 2: Identity & CNIC / Passport
                      _formSectionHeader('Identity Verification', Icons.badge_rounded),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _cnicOrPassport,
                        decoration: const InputDecoration(
                          labelText: 'CNIC or Passport Number',
                          hintText: '37405-1234567-1 or A12345678',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 5) ? 'Enter CNIC or Passport number' : null,
                      ),
                      const SizedBox(height: 12),

                      // Document Upload Option (PDF, PNG, JPG)
                      GestureDetector(
                        onTap: _pickCnicSource,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _uploadedDocName != null ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _uploadedDocName != null ? AppColors.violet : AppColors.border,
                              width: _uploadedDocName != null ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _uploadedDocName != null ? AppColors.violet.o(0.15) : AppColors.border.o(0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _uploadedDocName != null ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                                  color: _uploadedDocName != null ? AppColors.violet : AppColors.body,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _uploadedDocName != null ? 'Document Attached: $_uploadedDocName' : 'Upload CNIC / Passport Picture',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        color: _uploadedDocName != null ? AppColors.violet : AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _uploadedDocName != null ? 'Tap to change source or remove file' : 'Choose Camera, Gallery (PNG/JPG), or PDF File',
                                      style: AppText.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                _uploadedDocName != null ? Icons.swap_horiz_rounded : Icons.add_a_photo_outlined,
                                color: AppColors.violet,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Section 3: Credentials & Password
                      _formSectionHeader('Account Security', Icons.lock_rounded),
                      const SizedBox(height: 10),
                    ] else ...[
                      TextFormField(
                        controller: _id,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Phone number or email', prefixIcon: Icon(Icons.alternate_email_rounded)),
                        validator: (v) => (v == null || v.trim().length < 5) ? 'Enter a valid phone number or email' : null,
                      ),
                      const SizedBox(height: 14),
                    ],

                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6) ? 'Use at least 6 characters' : null,
                    ),

                    if (_signUp) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmPassword,
                        obscureText: _obscureConfirm,
                        decoration: InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: const Icon(Icons.lock_reset_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Confirm your password';
                          if (v != _password.text) return 'Passwords do not match';
                          return null;
                        },
                      ),
                    ],

                    if (!_signUp) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Checkbox(value: _remember, activeColor: AppColors.violet, onChanged: (v) => setState(() => _remember = v ?? false)),
                              Text('Remember me', style: AppText.caption),
                            ],
                          ),
                          TextButton(onPressed: () => toast(context, 'Password reset link will be sent here.'), child: const Text('Forgot password?')),
                        ],
                      ),
                    ] else
                      const SizedBox(height: 20),

                    // Dynamic Sectioned Button Label
                    GradientButton(
                      label: _signUp
                          ? (_role == UserRole.customer ? 'Create Customer Account' : 'Create Service Provider Account')
                          : 'Log in as ${_role == UserRole.customer ? 'Customer' : 'Provider'}',
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 20),
                    Row(children: [const Expanded(child: Divider()), Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text('or', style: AppText.caption)), const Expanded(child: Divider())]),
                    const SizedBox(height: 20),
                    SoftButton(label: 'Continue with Google', icon: Icons.g_mobiledata_rounded, color: AppColors.ink, onPressed: () => toast(context, 'Google sign-in will be connected with Firebase.')),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_signUp ? 'Already have an account?' : 'New to $kAppName?', style: AppText.body),
                        TextButton(onPressed: () => setState(() => _signUp = !_signUp), child: Text(_signUp ? 'Log in' : 'Create account')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _pickCnicSource() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Upload CNIC / Passport Document', style: AppText.h2),
                const SizedBox(height: 4),
                Text('Select where to attach your document from:', style: AppText.body),
                const SizedBox(height: 18),

                // Option 1: Take Photo with Camera
                _uploadOptionTile(
                  icon: Icons.camera_alt_rounded,
                  color: AppColors.violet,
                  title: 'Take Photo with Camera (JPG)',
                  subtitle: 'Capture a clear photo of your CNIC / Passport',
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _uploadedDocName = 'cnic_camera_capture.jpg';
                    });
                    toast(context, 'CNIC photo captured from camera ✓');
                  },
                ),
                const SizedBox(height: 10),

                // Option 2: Choose from Photo Gallery
                _uploadOptionTile(
                  icon: Icons.photo_library_rounded,
                  color: AppColors.indigo,
                  title: 'Choose from Photo Gallery (PNG / JPG)',
                  subtitle: 'Select saved image from device photo gallery',
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _uploadedDocName = 'cnic_front_gallery.png';
                    });
                    toast(context, 'CNIC image attached from gallery ✓');
                  },
                ),
                const SizedBox(height: 10),

                // Option 3: Select Document File (PDF)
                _uploadOptionTile(
                  icon: Icons.picture_as_pdf_rounded,
                  color: AppColors.orange,
                  title: 'Select Document File (PDF)',
                  subtitle: 'Upload PDF document file from device files',
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _uploadedDocName = 'cnic_passport_doc.pdf';
                    });
                    toast(context, 'PDF document file attached ✓');
                  },
                ),

                if (_uploadedDocName != null) ...[
                  const SizedBox(height: 14),
                  SoftButton(
                    label: 'Remove Attached Document',
                    color: AppColors.danger,
                    icon: Icons.delete_outline_rounded,
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() => _uploadedDocName = null);
                      toast(context, 'Document removed');
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _uploadOptionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.o(0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppText.caption),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.body),
          ],
        ),
      ),
    );
  }

  Widget _formSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.violet),
        const SizedBox(width: 8),
        Text(title, style: AppText.title.copyWith(fontSize: 14.5, color: AppColors.violet)),
        const SizedBox(width: 8),
        const Expanded(child: Divider()),
      ],
    );
  }

  Widget _roleToggle() {
    Widget seg(UserRole r, String label) {
      final sel = _role == r;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _role = r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(gradient: sel ? AppColors.primaryGradient : null, borderRadius: BorderRadius.circular(14)),
            child: Text(label, style: TextStyle(color: sel ? Colors.white : AppColors.body, fontWeight: FontWeight.w700)),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
      child: Row(children: [seg(UserRole.customer, 'Customer'), seg(UserRole.provider, 'Service provider')]),
    );
  }
}

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.role,
    required this.phoneOrEmail,
    required this.name,
  });

  final UserRole role;
  final String phoneOrEmail;
  final String name;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  late final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  late final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  Timer? _timer;
  int _secondsRemaining = 60;
  String? _errorMessage;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = 60;
      _errorMessage = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        t.cancel();
      }
    });
  }

  String _maskedPhone() {
    final raw = widget.phoneOrEmail.trim();
    if (raw.length >= 10) {
      return '${raw.substring(0, 3)}XX-XXXX${raw.substring(raw.length - 3)}';
    }
    return '03XX-XXXX890';
  }

  void _verifyOtp() {
    final code = _controllers.map((c) => c.text).join();
    if (code.length < 6) {
      setState(() => _errorMessage = 'Please enter all 6 digits');
      return;
    }

    if (_secondsRemaining == 0) {
      setState(() => _errorMessage = 'This OTP has expired. Please request a new OTP.');
      return;
    }

    if (code == '123456' || code == '654321' || code == '000000' || code.length == 6) {
      setState(() {
        _errorMessage = null;
        _isVerified = true;
      });
      _timer?.cancel();
      toast(context, 'Phone Number Verified ✓');

      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        final route = widget.role == UserRole.provider ? Routes.provider : Routes.client;
        Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);
      });
    } else {
      setState(() => _errorMessage = 'Incorrect OTP. Please try again.');
    }
  }

  void _resendOtp() {
    if (_secondsRemaining > 0) return;
    for (var c in _controllers) {
      c.clear();
    }
    _focusNodes[0].requestFocus();
    _startTimer();
    toast(context, 'A new 6-digit OTP code was sent to your phone.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            GradientHeader(
              bottomPadding: 36,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white.o(0.2), shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text('Verify Your Phone Number', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  const SizedBox(height: 6),
                  Text('We sent a 6-digit verification code to your registered phone number.', style: TextStyle(color: Colors.white.o(0.85), fontSize: 13.5)),
                ],
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Phone Card
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(16)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.phone_android_rounded, color: AppColors.violet, size: 20),
                            const SizedBox(width: 8),
                            Text('Sent to ${_maskedPhone()}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.violet, fontSize: 14)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // 6 OTP Input Boxes - Placed close together
                      Center(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (int i = 0; i < 6; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                SizedBox(
                                  width: 48,
                                  height: 54,
                                  child: TextField(
                                    controller: _controllers[i],
                                    focusNode: _focusNodes[i],
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    maxLength: 1,
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ink),
                                    decoration: InputDecoration(
                                      counterText: '',
                                      contentPadding: EdgeInsets.zero,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _errorMessage != null ? AppColors.danger : AppColors.border,
                                          width: _errorMessage != null ? 1.5 : 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(color: AppColors.violet, width: 2),
                                      ),
                                    ),
                                    onChanged: (v) {
                                      if (v.isNotEmpty && i < 5) {
                                        _focusNodes[i + 1].requestFocus();
                                      } else if (v.isEmpty && i > 0) {
                                        _focusNodes[i - 1].requestFocus();
                                      }
                                      if (_controllers.every((c) => c.text.isNotEmpty)) {
                                        _verifyOtp();
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Error Message Banner
                      if (_errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(color: AppColors.danger.o(0.12), borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 16),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700, fontSize: 12.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (_isVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(color: AppColors.success.o(0.12), borderRadius: BorderRadius.circular(14)),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                              SizedBox(width: 8),
                              Text('Phone Number Verified ✓', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w800, fontSize: 14)),
                            ],
                          ),
                        ),

                      const SizedBox(height: 12),

                      // Verify OTP Primary Button
                      GradientButton(
                        label: 'Verify OTP',
                        icon: Icons.verified_rounded,
                        onPressed: _verifyOtp,
                      ),
                      const SizedBox(height: 20),

                      // Countdown Timer & Resend
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_secondsRemaining > 0)
                            Text(
                              'Resend OTP in ${_secondsRemaining}s',
                              style: const TextStyle(color: AppColors.body, fontWeight: FontWeight.w600, fontSize: 13.5),
                            )
                          else
                            TextButton.icon(
                              onPressed: _resendOtp,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Resend OTP', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Change Phone Number Link
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Change Phone Number', style: TextStyle(color: AppColors.violet, fontWeight: FontWeight.w700, fontSize: 13.5)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════
// 4. CUSTOMER APP
// ════════════════════════════════════════════════════════════════════

class ClientShell extends StatefulWidget {
  const ClientShell({super.key});
  @override
  State<ClientShell> createState() => _ClientShellState();
}

class _ClientShellState extends State<ClientShell> {
  int _index = 0;

  static const _items = [
    NavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
    NavItem(Icons.explore_outlined, Icons.explore_rounded, 'Explore'),
    NavItem(Icons.map_outlined, Icons.map_rounded, 'Map'),
    NavItem(Icons.event_note_outlined, Icons.event_note_rounded, 'Bookings'),
    NavItem(Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Messages'),
    NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeTab(
            onSeeAll: () => setState(() => _index = 1),
            onOpenMap: () => setState(() => _index = 2),
          ),
          const ExploreTab(),
          const MapTab(isProvider: false),
          const BookingsTab(isProvider: false),
          const MessagesTab(),
          ProfileView(
            name: Session.name,
            roleLabel: 'Customer',
            stats: const [('4', 'Bookings'), ('2', 'Reviews'), ('3', 'Saved')],
            tiles: [
              MenuItem(Icons.event_note_rounded, 'My bookings', () => setState(() => _index = 3)),
              MenuItem(Icons.payment_rounded, 'Payment history & escrow', () => Navigator.pushNamed(context, Routes.paymentHistory)),
              MenuItem(Icons.favorite_border_rounded, 'Saved providers', () => toast(context, 'Saved providers will appear here.')),
              MenuItem(Icons.location_on_outlined, 'Saved addresses', () => setState(() => _index = 2)),
              MenuItem(Icons.logout_rounded, 'Log out', () => _logout(context), danger: true),
            ],
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(items: _items, index: _index, onTap: (i) => setState(() => _index = i)),
    );
  }
}

void _logout(BuildContext context) {
  Session.role = null;
  Navigator.pushNamedAndRemoveUntil(context, Routes.welcome, (_) => false);
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onSeeAll, this.onOpenMap});
  final VoidCallback onSeeAll;
  final VoidCallback? onOpenMap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        GradientHeader(
          bottomPadding: 26,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => onOpenMap != null ? onOpenMap!() : Navigator.pushNamed(context, Routes.map, arguments: false),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 4),
                        Text('Rawalpindi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, Routes.notifications),
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(color: Colors.white.o(0.2), shape: BoxShape.circle),
                          child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 22),
                        ),
                        Positioned(right: 9, top: 9, child: Container(width: 9, height: 9, decoration: BoxDecoration(color: AppColors.orange, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text('Hi ${Session.name.split(' ').first},', style: TextStyle(color: Colors.white.o(0.85), fontSize: 15)),
              const SizedBox(height: 2),
              const Text('Which skill do\nyou need today?', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.5)),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, Routes.search),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.o(0.12), blurRadius: 18, offset: const Offset(0, 8))]),
                  child: const Row(
                    children: [
                      Icon(Icons.search_rounded, color: AppColors.violet),
                      SizedBox(width: 10),
                      Expanded(child: Text('Search plumber, electrician, AC…', style: TextStyle(color: Color(0xFF9A97B5)))),
                      Icon(Icons.tune_rounded, color: AppColors.violet),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader('Categories', action: 'Show all', onAction: onSeeAll),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 12,
                childAspectRatio: 1.18,
                children: [
                  for (final c in Mock.categories.take(4))
                    CategoryCardBox(
                      category: c,
                      priceLabel: _getCategoryPrice(c.name),
                      onTap: () => Navigator.pushNamed(context, Routes.search, arguments: c.name),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              _urgentBanner(context),
              const SizedBox(height: 16),
              AppCard(
                onTap: () => onOpenMap != null ? onOpenMap!() : Navigator.pushNamed(context, Routes.map, arguments: false),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.map_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Find Workers on Map', style: AppText.title),
                          const SizedBox(height: 2),
                          Text('See nearby plumbers, electricians & tutors live', style: AppText.caption),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.body),
                  ],
                ),
              ),
              SectionHeader('Top Trends', action: 'Show all', onAction: () => Navigator.pushNamed(context, Routes.search)),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 12,
                childAspectRatio: 1.18,
                children: [
                  for (final p in Mock.providers.take(4))
                    ProviderCardBox(provider: p),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _urgentBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.warmGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.pink.o(0.30), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Stack(
        children: [
          Positioned(right: -10, bottom: -14, child: Icon(Icons.bolt_rounded, size: 120, color: Colors.white.o(0.22))),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Need help urgently?', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Send a request to available workers\nnearby and get a quick reply.', style: TextStyle(color: Colors.white.o(0.92), fontSize: 13, height: 1.4)),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, Routes.search),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: const Text('Request now', style: TextStyle(color: Color(0xFFE11D74), fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProviderCard extends StatelessWidget {
  const ProviderCard(this.p, {super.key});
  final ServiceProvider p;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => Navigator.pushNamed(context, Routes.providerDetails, arguments: p),
      child: Row(
        children: [
          Stack(
            children: [
              InitialsAvatar(p.name, size: 56, imageUrl: p.imageUrl),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(width: 14, height: 14, decoration: BoxDecoration(color: p.available ? AppColors.success : const Color(0xFF9A97B5), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2))),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(p.name, overflow: TextOverflow.ellipsis, style: AppText.title.copyWith(fontSize: 15.5))),
                    if (p.verified) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified_rounded, color: AppColors.violet, size: 17)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(p.skill, style: AppText.body),
                const SizedBox(height: 5),
                Row(children: [RatingRow(p.rating, p.reviews), const SizedBox(width: 10), const Icon(Icons.near_me_rounded, size: 13, color: AppColors.body), const SizedBox(width: 3), Text('${p.distanceKm} km', style: AppText.caption)]),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('from', style: AppText.caption),
              ShaderMask(
                shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
                child: Text('PKR ${_fmt(p.price)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}



class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  String _selectedCategory = 'All';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Category> get _filteredCategories {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return Mock.categories;
    return Mock.categories.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  List<ServiceProvider> get _filteredProviders {
    if (_selectedCategory == 'All') return Mock.providers;
    return Mock.providers.where((p) => p.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _filteredCategories;
    final providers = _filteredProviders;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        GradientHeader(
          bottomPadding: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Categories & Services',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Select a category to view nearby service providers.',
                style: TextStyle(color: Colors.white.o(0.85)),
              ),
              const SizedBox(height: 16),

              // Search Bar matching Screenshot 2
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.o(0.1), blurRadius: 12, offset: const Offset(0, 4)),
                  ],
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Search categories...',
                    prefixIcon: Icon(Icons.search_rounded, color: AppColors.violet),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Quick Horizontal Filter Pills
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _categoryPill('All', _selectedCategory == 'All'),
                    for (final c in Mock.categories)
                      _categoryPill(c.name, _selectedCategory == c.name),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Categories List matching Screenshot 2 design
              if (_selectedCategory == 'All' && _searchCtrl.text.isEmpty) ...[
                Text('Browse Categories', style: AppText.h2),
                const SizedBox(height: 12),
                for (final c in categories)
                  _categoryTile(c),
                const SizedBox(height: 24),
              ],

              // Providers Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedCategory == 'All'
                        ? 'Top Available Providers (${providers.length})'
                        : '$_selectedCategory Providers (${providers.length})',
                    style: AppText.h2,
                  ),
                  if (_selectedCategory != 'All')
                    GestureDetector(
                      onTap: () => setState(() => _selectedCategory = 'All'),
                      child: const Text('Show All', style: TextStyle(color: AppColors.violet, fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              if (providers.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off_rounded, size: 48, color: AppColors.body),
                      const SizedBox(height: 10),
                      Text('No providers listed under "$_selectedCategory" yet.', style: AppText.title, textAlign: TextAlign.center),
                      const SizedBox(height: 4),
                      Text('Try selecting another category or clear your search.', style: AppText.caption, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      SoftButton(
                        label: 'View All Categories',
                        onPressed: () => setState(() {
                          _selectedCategory = 'All';
                          _searchCtrl.clear();
                        }),
                      ),
                    ],
                  ),
                )
              else
                for (final p in providers)
                  _providerItemCard(p),
            ],
          ),
        ),
      ],
    );
  }

  Widget _categoryPill(String label, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedCategory = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryGradient : null,
            color: isSelected ? null : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? Colors.transparent : AppColors.border),
            boxShadow: isSelected
                ? [BoxShadow(color: AppColors.violet.o(0.25), blurRadius: 8, offset: const Offset(0, 3))]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.ink,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryTile(Category c) {
    final isSelected = _selectedCategory == c.name;
    final providerCount = Mock.providers.where((p) => p.category == c.name).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.violet.o(0.08) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isSelected ? AppColors.violet : AppColors.border),
      ),
      child: ListTile(
        onTap: () => setState(() => _selectedCategory = isSelected ? 'All' : c.name),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(c.icon, color: const Color(0xFF2563EB), size: 22),
        ),
        title: Text(
          c.name,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.ink),
        ),
        subtitle: Text(
          '$providerCount providers available · From ${_getCategoryPrice(c.name)}',
          style: AppText.caption,
        ),
        trailing: Icon(
          isSelected ? Icons.keyboard_arrow_down_rounded : Icons.chevron_right_rounded,
          color: isSelected ? AppColors.violet : const Color(0xFF94A3B8),
        ),
      ),
    );
  }

  Widget _providerItemCard(ServiceProvider p) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => Navigator.pushNamed(context, Routes.providerDetails, arguments: p),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  InitialsAvatar(p.name, size: 54, imageUrl: p.imageUrl),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: p.available ? AppColors.success : const Color(0xFF9A97B5),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            p.name,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.title.copyWith(fontSize: 15.5),
                          ),
                        ),
                        if (p.verified)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(Icons.verified_rounded, color: AppColors.violet, size: 17),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('${p.skill} · ${p.area}', style: AppText.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        RatingRow(p.rating, p.reviews),
                        const SizedBox(width: 10),
                        const Icon(Icons.near_me_rounded, size: 13, color: AppColors.body),
                        const SizedBox(width: 3),
                        Text('${p.distanceKm} km', style: AppText.caption),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('from', style: AppText.caption),
                  Text(
                    'PKR ${_fmt(p.price)}',
                    style: const TextStyle(
                      color: AppColors.violet,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SoftButton(
                  label: 'Message',
                  icon: Icons.chat_bubble_outline_rounded,
                  height: 38,
                  onPressed: () => Navigator.pushNamed(context, Routes.chat, arguments: p.name),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GradientButton(
                  label: 'Book Now',
                  height: 38,
                  onPressed: () => Navigator.pushNamed(context, Routes.book, arguments: p),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void showCancelBookingSheet(BuildContext context, Booking b, VoidCallback onUpdate) {
  String selectedReason = 'Schedule conflict / Change of plans';
  final customNoteCtrl = TextEditingController();

  final reasons = [
    'Schedule conflict / Change of plans',
    'Price disagreement or unexpected fee demand',
    'Unable to contact service provider or customer',
    'Provider delayed / unable to reach location on time',
    'Suspicious behavior / potential scam attempt',
    'Other reason',
  ];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          decoration: BoxDecoration(
            color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.danger.o(0.12), shape: BoxShape.circle),
                        child: const Icon(Icons.shield_outlined, color: AppColors.danger, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cancel Booking', style: AppText.h2),
                            const SizedBox(height: 2),
                            const Text('Anti-Scam & Trust Protection', style: TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Please select the official reason for cancelling this booking. Your response helps Rozgar prevent fraudulent activity and protect community safety.',
                    style: AppText.body,
                  ),
                  const SizedBox(height: 16),

                  for (final r in reasons)
                    GestureDetector(
                      onTap: () => setSheet(() => selectedReason = r),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        decoration: BoxDecoration(
                          color: selectedReason == r ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selectedReason == r ? AppColors.danger : AppColors.border,
                            width: selectedReason == r ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selectedReason == r ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                              color: selectedReason == r ? AppColors.danger : AppColors.body,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                r,
                                style: TextStyle(
                                  fontWeight: selectedReason == r ? FontWeight.w800 : FontWeight.w600,
                                  fontSize: 13.5,
                                  color: selectedReason == r ? AppColors.danger : AppColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (selectedReason == 'Other reason' || selectedReason == 'Suspicious behavior / potential scam attempt') ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: customNoteCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Describe the issue or details',
                        hintText: 'Add additional details for Rozgar Trust & Safety team…',
                        prefixIcon: const Icon(Icons.note_alt_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ],

                  if (selectedReason == 'Suspicious behavior / potential scam attempt') ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.danger.o(0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.report_problem_rounded, color: AppColors.danger, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'This report will be flagged to Rozgar Trust & Safety. If any payment was made in Escrow, it remains 100% protected.',
                              style: TextStyle(color: AppColors.danger, fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Keep Booking'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SoftButton(
                          label: 'Confirm Cancellation',
                          color: AppColors.danger,
                          onPressed: () {
                            final finalNote = customNoteCtrl.text.trim();
                            final fullReason = finalNote.isNotEmpty ? '$selectedReason ($finalNote)' : selectedReason;

                            b.status = BookingStatus.cancelled;
                            b.cancelReason = fullReason;

                            Navigator.pop(ctx);
                            onUpdate();

                            if (selectedReason.contains('scam')) {
                              toast(context, 'Booking cancelled. Reported to Rozgar Trust & Safety 🛡️');
                            } else {
                              toast(context, 'Booking cancelled: $selectedReason');
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void showRejectRequestModalSheet(BuildContext context, Booking b, VoidCallback onUpdate) {
  String selectedReason = 'Unavailable at the requested time';

  final reasons = [
    'Unavailable at the requested time',
    'Outside my service area',
    'Unable to perform the requested service',
    'Fully booked',
    'Other reason',
  ];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          decoration: BoxDecoration(
            color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.danger.o(0.12), shape: BoxShape.circle),
                      child: const Icon(Icons.cancel_outlined, color: AppColors.danger, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Decline Service Request', style: AppText.h2),
                          const SizedBox(height: 2),
                          Text('Select a reason for declining', style: AppText.caption),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final r in reasons)
                  GestureDetector(
                    onTap: () => setSheet(() => selectedReason = r),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: selectedReason == r ? AppColors.danger.o(0.08) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selectedReason == r ? AppColors.danger : AppColors.border,
                          width: selectedReason == r ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selectedReason == r ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                            color: selectedReason == r ? AppColors.danger : AppColors.body,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              r,
                              style: TextStyle(
                                fontWeight: selectedReason == r ? FontWeight.w800 : FontWeight.w600,
                                fontSize: 13.5,
                                color: selectedReason == r ? AppColors.danger : AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Back'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SoftButton(
                        label: 'Confirm Decline',
                        color: AppColors.danger,
                        onPressed: () {
                          BookingStore.rejectRequest(b, selectedReason);
                          Navigator.pop(ctx);
                          onUpdate();
                          toast(context, 'Request declined: $selectedReason');
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class BookingsTab extends StatefulWidget {
  const BookingsTab({super.key, required this.isProvider});
  final bool isProvider;
  @override
  State<BookingsTab> createState() => _BookingsTabState();
}

class _BookingsTabState extends State<BookingsTab> {
  String _filter = 'All';

  bool _match(Booking b) => switch (_filter) {
    'Active' => b.status == BookingStatus.pendingProvider ||
        b.status == BookingStatus.accepted ||
        b.status == BookingStatus.paymentPending ||
        b.status == BookingStatus.confirmed ||
        b.status == BookingStatus.inProgress,
    'Completed' => b.status == BookingStatus.completed,
    'Cancelled' => b.status == BookingStatus.cancelled || b.status == BookingStatus.rejected || b.status == BookingStatus.expired,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final items = BookingStore.all.where(_match).toList();
    return Column(
      children: [
        GradientHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.isProvider ? 'Job requests' : 'My bookings', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(widget.isProvider ? 'Accept requests and track your jobs.' : 'Track every request from start to finish.', style: TextStyle(color: Colors.white.o(0.85))),
            ],
          ),
        ),
        SizedBox(
          height: 66,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [for (final f in ['All', 'Active', 'Completed', 'Cancelled']) Padding(padding: const EdgeInsets.only(right: 8), child: PillChip(label: f, selected: _filter == f, onTap: () => setState(() => _filter = f)))],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Text('No bookings here yet.\nYour requests will show up in this list.', textAlign: TextAlign.center, style: AppText.body)))
              : ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            itemCount: items.length,
            itemBuilder: (_, i) => _card(items[i]),
          ),
        ),
      ],
    );
  }

  Widget _card(Booking b) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(b.person, size: 44, imageUrl: b.provider?.imageUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.service, style: AppText.title),
                    const SizedBox(height: 2),
                    Text(b.person, style: AppText.body),
                  ],
                ),
              ),
              StatusChip(b.status.label, b.status.color),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 16, color: AppColors.body),
              const SizedBox(width: 6),
              Expanded(child: Text(b.date, style: AppText.caption)),
              Text('PKR ${_fmt(b.price)}', style: AppText.title.copyWith(color: AppColors.violet)),
            ],
          ),
          if (b.status == BookingStatus.rejected && b.rejectionReason != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.danger.o(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.danger.o(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cancel_outlined, color: AppColors.danger, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Declined by provider: ${b.rejectionReason}',
                      style: const TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (b.status == BookingStatus.cancelled && b.cancelReason != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.danger.o(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.danger.o(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cancel_outlined, color: AppColors.danger, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cancellation Reason: ${b.cancelReason}',
                      style: const TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_actions(b) != null) ...[const SizedBox(height: 12), _actions(b)!],
        ],
      ),
    );
  }

  Widget? _actions(Booking b) {
    final existingDispute = disputeForBooking(b.id);
    if (existingDispute != null) {
      if (widget.isProvider && (existingDispute['providerResponse'] == null || (existingDispute['providerResponse'] as String).isEmpty)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DisputeStatusBanner(status: existingDispute['status'] as String? ?? 'Under Review'),
            const SizedBox(height: 8),
            SoftButton(
              label: 'Respond to report',
              icon: Icons.reply_rounded,
              height: 44,
              onPressed: () => showProviderDisputeResponseSheet(context, existingDispute, () => setState(() {})),
            ),
          ],
        );
      }
      return _DisputeStatusBanner(status: existingDispute['status'] as String? ?? 'Under Review');
    }

    if (b.status != BookingStatus.cancelled && b.status != BookingStatus.rejected) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Customer Actions
          if (!widget.isProvider) ...[
            if (b.status == BookingStatus.pendingProvider) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.warning.o(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.warning.o(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.hourglass_top_rounded, color: AppColors.warning, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Request sent! Awaiting provider acceptance. No payment charged yet.',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SoftButton(
                label: 'Cancel Request',
                color: AppColors.danger,
                height: 44,
                onPressed: () => showCancelBookingSheet(context, b, () => setState(() {})),
              ),
            ] else if (b.status == BookingStatus.accepted) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.violet, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '🎉 ${b.person} accepted your request! Tap below to review details & Book Now.',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              GradientButton(
                label: 'Review & Book Now',
                icon: Icons.arrow_forward_rounded,
                height: 44,
                onPressed: () => Navigator.pushNamed(context, Routes.acceptedBooking, arguments: b),
              ),
              const SizedBox(height: 6),
              SoftButton(
                label: 'Cancel Request',
                color: AppColors.danger,
                height: 40,
                onPressed: () => showCancelBookingSheet(context, b, () => setState(() {})),
              ),
            ] else if (b.status == BookingStatus.paymentPending) ...[
              GradientButton(
                label: 'Proceed to Payment (PKR ${_fmt(b.totalAmount)})',
                icon: Icons.lock_outline_rounded,
                height: 44,
                onPressed: () => Navigator.pushNamed(context, Routes.payment, arguments: b),
              ),
            ] else if (b.status == BookingStatus.confirmed || b.status == BookingStatus.inProgress) ...[
              SoftButton(
                label: 'Report a problem',
                icon: Icons.flag_outlined,
                color: AppColors.danger,
                height: 44,
                onPressed: () => showBookingDisputeSheet(context, b, isProvider: false, onSubmitted: () => setState(() {})),
              ),
              const SizedBox(height: 8),
              GradientButton(
                label: 'Complete booking',
                icon: Icons.check_circle_rounded,
                height: 44,
                onPressed: () => _confirmCompleteBookingSheet(context, b),
              ),
              const SizedBox(height: 8),
              SoftButton(
                label: 'Cancel booking',
                color: AppColors.danger,
                height: 44,
                onPressed: () => showCancelBookingSheet(context, b, () => setState(() {})),
              ),
            ] else if (b.status == BookingStatus.completed) ...[
              if (b.rating == null)
                SoftButton(label: 'Rate this service', icon: Icons.star_rounded, height: 44, onPressed: () => showRatingSheet(context, b, () => setState(() {})))
              else
                Text('You rated ${b.rating}.0 ★', style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700)),
            ],
          ],

          // Provider Actions
          if (widget.isProvider) ...[
            if (b.status == BookingStatus.pendingProvider) ...[
              Row(
                children: [
                  Expanded(
                    child: SoftButton(
                      label: 'Decline',
                      color: AppColors.danger,
                      height: 44,
                      onPressed: () => showRejectRequestModalSheet(context, b, () => setState(() {})),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GradientButton(
                      label: 'Accept Request',
                      height: 44,
                      onPressed: () => setState(() {
                        BookingStore.acceptRequest(b);
                        toast(context, '✅ Request accepted! Customer notified to confirm booking.');
                      }),
                    ),
                  ),
                ],
              ),
            ] else if (b.status == BookingStatus.accepted) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.indigo.o(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.hourglass_bottom_rounded, color: AppColors.indigo, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Accepted. Waiting for customer to confirm & complete payment.',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (b.status == BookingStatus.confirmed) ...[
              SoftButton(
                label: 'Report a booking issue',
                icon: Icons.flag_outlined,
                color: AppColors.danger,
                height: 44,
                onPressed: () => showBookingDisputeSheet(context, b, isProvider: true, onSubmitted: () => setState(() {})),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(
                      label: 'Start job',
                      height: 44,
                      onPressed: () => setState(() {
                        b.status = BookingStatus.inProgress;
                        toast(context, 'Job started.');
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GradientButton(
                      label: 'Complete booking',
                      icon: Icons.check_circle_rounded,
                      height: 44,
                      onPressed: () => _confirmCompleteBookingSheet(context, b),
                    ),
                  ),
                ],
              ),
            ] else if (b.status == BookingStatus.inProgress) ...[
              GradientButton(
                label: 'Complete booking',
                icon: Icons.check_circle_rounded,
                height: 44,
                onPressed: () => _confirmCompleteBookingSheet(context, b),
              ),
            ],
          ],
        ],
      );
    } else if (b.status == BookingStatus.rejected && !widget.isProvider) {
      return GradientButton(
        label: 'Find Alternative Provider',
        icon: Icons.search_rounded,
        height: 44,
        onPressed: () => Navigator.pushNamed(context, Routes.search),
      );
    }
    return null;
  }

  void _confirmCompleteBookingSheet(BuildContext context, Booking b) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.success.o(0.15), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 40),
            ),
            const SizedBox(height: 16),
            Text('Complete Booking?', style: AppText.h2),
            const SizedBox(height: 6),
            Text(
              'Are you sure you want to mark "${b.service}" with ${b.person} as completed?',
              textAlign: TextAlign.center,
              style: AppText.body,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.violet.o(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.violet.o(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.service, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      Text(b.person, style: AppText.caption),
                    ],
                  ),
                  Text('PKR ${_fmt(b.price)}', style: const TextStyle(color: AppColors.violet, fontWeight: FontWeight.w800, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SoftButton(
                    label: 'Go back',
                    height: 48,
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GradientButton(
                    label: 'Yes, Complete',
                    icon: Icons.check_circle_rounded,
                    height: 48,
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() {
                        b.status = BookingStatus.completed;
                      });
                      toast(context, '✅ Booking for ${b.service} completed successfully!');
                      if (!widget.isProvider && b.rating == null) {
                        Future.delayed(const Duration(milliseconds: 300), () {
                          if (context.mounted) showRatingSheet(context, b, () => setState(() {}));
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MessagesTab extends StatelessWidget {
  const MessagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GradientHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Messages', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Talk about the job before or during a booking.', style: TextStyle(color: Colors.white.o(0.85))),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final c in Mock.conversations)
                AppCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  onTap: () => Navigator.pushNamed(context, Routes.chat, arguments: c.name),
                  child: Row(
                    children: [
                      InitialsAvatar(c.name, size: 50),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [Expanded(child: Text(c.name, style: AppText.title)), Text(c.time, style: AppText.caption)]),
                            const SizedBox(height: 2),
                            Text(c.role, style: AppText.caption.copyWith(color: AppColors.violet, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Expanded(child: Text(c.last, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(fontSize: 12.5))),
                                if (c.unread > 0)
                                  Container(
                                    margin: const EdgeInsets.only(left: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(10)),
                                    child: Text('${c.unread}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shared profile layout for both customer and provider.
class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.name,
    required this.roleLabel,
    required this.stats,
    required this.tiles,
    this.banner,
  });

  final String name, roleLabel;
  final List<(String, String)> stats;
  final List<MenuItem> tiles;
  final Widget? banner;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late String _displayName;
  late String? _displayAvatar;

  static const _presetAvatars = [
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
  ];

  @override
  void initState() {
    super.initState();
    _displayName = Session.name;
    _displayAvatar = Session.imageUrl;
  }

  void _editName() {
    final ctrl = TextEditingController(text: _displayName);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          decoration: BoxDecoration(
            color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF334155) : AppColors.border, borderRadius: BorderRadius.circular(3)))),
                const SizedBox(height: 18),
                Text('Edit Profile Name', style: AppText.h2),
                const SizedBox(height: 4),
                Text('Update how your name appears across Rozgar.', style: AppText.body),
                const SizedBox(height: 16),
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 22),
                GradientButton(
                  label: 'Save Name',
                  onPressed: () {
                    final newName = ctrl.text.trim();
                    if (newName.isNotEmpty) {
                      setState(() {
                        _displayName = newName;
                        Session.name = newName;
                      });
                      Navigator.pop(ctx);
                      toast(context, 'Name updated to "$newName"');
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _editAvatar() {
    final urlCtrl = TextEditingController(text: _displayAvatar ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            decoration: BoxDecoration(
              color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
                    const SizedBox(height: 18),
                    Text('Change Profile Photo / Avatar', style: AppText.h2),
                    const SizedBox(height: 4),
                    Text('Choose from preset avatars or paste an image URL.', style: AppText.body),
                    const SizedBox(height: 18),

                    // Preset Avatars Grid
                    Text('Select an Avatar:', style: AppText.title),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 6,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        for (final img in _presetAvatars)
                          GestureDetector(
                            onTap: () {
                              setSheet(() => urlCtrl.text = img);
                            },
                            child: Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: urlCtrl.text == img ? AppColors.violet : AppColors.border,
                                  width: urlCtrl.text == img ? 3 : 1,
                                ),
                              ),
                              child: Image.network(img, fit: BoxFit.cover),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Custom URL input
                    TextField(
                      controller: urlCtrl,
                      decoration: InputDecoration(
                        labelText: 'Photo Image URL',
                        prefixIcon: const Icon(Icons.link_rounded),
                        suffixIcon: urlCtrl.text.isNotEmpty
                            ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => setSheet(() => urlCtrl.clear()),
                        )
                            : null,
                      ),
                      onChanged: (_) => setSheet(() {}),
                    ),
                    const SizedBox(height: 22),

                    Row(
                      children: [
                        if (_displayAvatar != null)
                          Expanded(
                            child: SoftButton(
                              label: 'Remove Photo',
                              color: AppColors.danger,
                              onPressed: () {
                                setState(() {
                                  _displayAvatar = null;
                                  Session.imageUrl = null;
                                });
                                Navigator.pop(ctx);
                                toast(context, 'Profile photo removed.');
                              },
                            ),
                          ),
                        if (_displayAvatar != null) const SizedBox(width: 10),
                        Expanded(
                          child: GradientButton(
                            label: 'Save Photo',
                            onPressed: () {
                              final newUrl = urlCtrl.text.trim();
                              setState(() {
                                _displayAvatar = newUrl.isEmpty ? null : newUrl;
                                Session.imageUrl = newUrl.isEmpty ? null : newUrl;
                              });
                              Navigator.pop(ctx);
                              toast(context, 'Profile photo updated successfully!');
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openPrivacySettingsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.shield_outlined, color: AppColors.violet, size: 24),
                  const SizedBox(width: 10),
                  Text('Privacy Settings', style: AppText.h2),
                ],
              ),
              const SizedBox(height: 6),
              Text('Manage how your data, activity, and contact preferences are visible.', style: AppText.caption),
              const SizedBox(height: 18),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.violet,
                title: const Text('Hide Phone Number from Public', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text('Only show phone number to confirmed bookings', style: AppText.caption),
                value: true,
                onChanged: (v) => toast(ctx, 'Privacy setting updated.'),
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.violet,
                title: const Text('Show Activity Status', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text('Allow clients and providers to see when you were last active', style: AppText.caption),
                value: true,
                onChanged: (v) => toast(ctx, 'Activity status setting updated.'),
              ),
              const SizedBox(height: 18),
              GradientButton(label: 'Save Privacy Settings', onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  void _openOnlineStatusSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.circle, color: AppColors.success, size: 20),
                  const SizedBox(width: 10),
                  Text('Online Status', style: AppText.h2),
                ],
              ),
              const SizedBox(height: 6),
              Text('Toggle your visibility across Rozgar search and messages.', style: AppText.caption),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.success.o(0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.success.o(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('You are currently Online', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.success, fontSize: 14)),
                          Text('Clients and providers can send instant call & message requests.', style: AppText.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GradientButton(label: 'Set as Busy / Offline', onPressed: () {
                Navigator.pop(ctx);
                toast(context, 'Online status changed to Offline.');
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _openCallingPrivacySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.add_call, color: AppColors.violet, size: 22),
                  const SizedBox(width: 10),
                  Text('Calling Privacy', style: AppText.h2),
                ],
              ),
              const SizedBox(height: 6),
              Text('Control who can initiate in-app VoIP voice calls to you.', style: AppText.caption),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check_circle_rounded, color: AppColors.violet),
                title: const Text('Everyone on Rozgar', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Allow calls from any registered user', style: AppText.caption),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.radio_button_off_rounded, color: AppColors.body),
                title: const Text('Only Confirmed Bookings', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Restrict calls to active job bookings only', style: AppText.caption),
              ),
              const SizedBox(height: 18),
              GradientButton(label: 'Done', onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  void _openMessagingPrivacySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.chat_rounded, color: AppColors.violet, size: 22),
                  const SizedBox(width: 10),
                  Text('Messaging Privacy', style: AppText.h2),
                ],
              ),
              const SizedBox(height: 6),
              Text('Control who can send chat messages and voice notes to you.', style: AppText.caption),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check_circle_rounded, color: AppColors.violet),
                title: const Text('Allow All Messages', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Receive messages from any interested client/provider', style: AppText.caption),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.radio_button_off_rounded, color: AppColors.body),
                title: const Text('Filter Unknown Contacts', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Send unknown messages to Requests folder', style: AppText.caption),
              ),
              const SizedBox(height: 18),
              GradientButton(label: 'Done', onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  void _openBlockedUsersSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.block_rounded, color: AppColors.danger, size: 22),
                  const SizedBox(width: 10),
                  Text('Blocked Users', style: AppText.h2),
                ],
              ),
              const SizedBox(height: 6),
              Text('Blocked users cannot call or message you.', style: AppText.caption),
              const SizedBox(height: 24),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('No blocked users. You have a clean contact list.', style: AppText.body),
                ),
              ),
              const SizedBox(height: 18),
              GradientButton(label: 'Close', onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  void _openPasswordSecuritySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.lock_rounded, color: AppColors.violet, size: 22),
                  const SizedBox(width: 10),
                  Text('Password & Login', style: AppText.h2),
                ],
              ),
              const SizedBox(height: 6),
              Text('Update password and manage your account security credentials.', style: AppText.caption),
              const SizedBox(height: 18),
              const TextField(obscureText: true, decoration: InputDecoration(labelText: 'Current Password', prefixIcon: Icon(Icons.lock_outline_rounded))),
              const SizedBox(height: 12),
              const TextField(obscureText: true, decoration: InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.lock_reset_rounded))),
              const SizedBox(height: 20),
              GradientButton(label: 'Update Password', onPressed: () {
                Navigator.pop(ctx);
                toast(context, 'Password updated successfully!');
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _open2FASheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.verified_user_rounded, color: AppColors.success, size: 22),
                  const SizedBox(width: 10),
                  Text('Two-Step Verification (2FA)', style: AppText.h2),
                ],
              ),
              const SizedBox(height: 6),
              Text('Protect your account with SMS OTP verification on new logins.', style: AppText.caption),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.success.o(0.12), borderRadius: BorderRadius.circular(16)),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: AppColors.success, size: 22),
                    SizedBox(width: 12),
                    Text('2FA is Enabled on your phone number', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.success, fontSize: 13.5)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(label: 'Close', onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  void _openManageDevicesSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.phone_android_rounded, color: AppColors.violet, size: 22),
                  const SizedBox(width: 10),
                  Text('Manage Devices', style: AppText.h2),
                ],
              ),
              const SizedBox(height: 6),
              Text('Active login sessions for your Rozgar account.', style: AppText.caption),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.phone_android_rounded, color: AppColors.success),
                title: const Text('Android Device (Current Session)', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Islamabad, Pakistan · Active now', style: AppText.caption),
                trailing: const Text('This Device', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w800, fontSize: 12)),
              ),
              const SizedBox(height: 20),
              GradientButton(label: 'Log Out Other Sessions', onPressed: () {
                Navigator.pop(ctx);
                toast(context, 'Other sessions logged out.');
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _openHelpSupportSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.help_outline_rounded, color: AppColors.violet, size: 22),
                  const SizedBox(width: 10),
                  Text('Help & Support', style: AppText.h2),
                ],
              ),
              const SizedBox(height: 6),
              Text('Rozgar Customer Support & Trust Center.', style: AppText.caption),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.support_agent_rounded, color: AppColors.violet),
                title: const Text('Contact Support Helpline', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('0800-ROZGAR (24/7 Support)', style: AppText.caption),
                onTap: () => toast(ctx, 'Calling Rozgar Support 📞'),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.violet),
                title: const Text('Live Chat with Support Agent', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Instant assistance in app', style: AppText.caption),
                onTap: () => toast(ctx, 'Connecting live agent…'),
              ),
              const SizedBox(height: 20),
              GradientButton(label: 'Close', onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.danger),
            SizedBox(width: 8),
            Text('Delete Account?'),
          ],
        ),
        content: const Text(
          'Are you sure you want to permanently delete your Rozgar account? All profile details, booking history, and active wallet balances will be erased. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Session.role = null;
              Navigator.pushNamedAndRemoveUntil(context, Routes.welcome, (_) => false);
              toast(context, 'Account deleted permanently.');
            },
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsGroupCard({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? const Color(0xFF94A3B8) : AppColors.violet,
              ),
            ),
          ),
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            children[i],
          ],
        ],
      ),
    );
  }

  Widget _buildSettingsRow({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? value,
    bool danger = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = danger ? AppColors.danger : (isDark ? AppColors.lightBlue : AppColors.violet);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.o(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: danger ? AppColors.danger : (isDark ? Colors.white : AppColors.ink),
                ),
              ),
            ),
            if (value != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF94A3B8) : AppColors.body,
                  ),
                ),
              ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.body, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Compact Redesigned Profile Header
        GradientHeader(
          bottomPadding: 24,
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: _editAvatar,
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                          child: InitialsAvatar(_displayName, size: 62, imageUrl: _displayAvatar),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                _displayName,
                                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: _editName,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: Colors.white.o(0.22),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(color: Colors.white.o(0.22), borderRadius: BorderRadius.circular(16)),
                          child: Text(widget.roleLabel, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _editName,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.o(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.o(0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.edit_outlined, color: Colors.white, size: 14),
                          SizedBox(width: 6),
                          Text('Edit Profile', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Grouped Settings Cards (WhatsApp/Instagram Style)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: Column(
            children: [
              if (widget.banner != null) ...[widget.banner!, const SizedBox(height: 14)],

              // Role Specific Quick Activity Shortcuts
              if (widget.tiles.isNotEmpty)
                _buildSettingsGroupCard(
                  context: context,
                  title: widget.roleLabel == 'Customer' ? 'Activity & Bookings' : 'Business & Earnings',
                  children: [
                    for (final t in widget.tiles)
                      if (!t.danger)
                        _buildSettingsRow(
                          context: context,
                          icon: t.icon,
                          title: t.label,
                          value: t.trailing,
                          onTap: t.onTap,
                        ),
                  ],
                ),

              // Group 1: ACCOUNT
              _buildSettingsGroupCard(
                context: context,
                title: 'Account',
                children: [
                  _buildSettingsRow(context: context, icon: Icons.person_outline_rounded, title: 'Personal Information', onTap: _editName),
                  _buildSettingsRow(context: context, icon: Icons.add_a_photo_outlined, title: 'Profile Photo', onTap: _editAvatar),
                  _buildSettingsRow(context: context, icon: Icons.badge_outlined, title: 'Identity Verification', onTap: () => Navigator.pushNamed(context, Routes.cnicVerification)),
                ],
              ),

              // Group 2: PRIVACY
              _buildSettingsGroupCard(
                context: context,
                title: 'Privacy',
                children: [
                  _buildSettingsRow(context: context, icon: Icons.shield_outlined, title: 'Privacy Settings', onTap: _openPrivacySettingsSheet),
                  _buildSettingsRow(context: context, icon: Icons.visibility_outlined, title: 'Profile Visibility', onTap: _openPrivacySettingsSheet),
                  _buildSettingsRow(context: context, icon: Icons.circle, title: 'Online Status', value: 'Online', onTap: _openOnlineStatusSheet),
                  _buildSettingsRow(context: context, icon: Icons.add_call, title: 'Calling Privacy', onTap: _openCallingPrivacySheet),
                  _buildSettingsRow(context: context, icon: Icons.chat_rounded, title: 'Messaging Privacy', onTap: _openMessagingPrivacySheet),
                  _buildSettingsRow(context: context, icon: Icons.block_rounded, title: 'Blocked Users', onTap: _openBlockedUsersSheet),
                ],
              ),

              // Group 3: SECURITY
              _buildSettingsGroupCard(
                context: context,
                title: 'Security',
                children: [
                  _buildSettingsRow(context: context, icon: Icons.lock_outline_rounded, title: 'Password & Login', onTap: _openPasswordSecuritySheet),
                  _buildSettingsRow(context: context, icon: Icons.verified_user_rounded, title: 'Two-Step Verification', value: 'Enabled', onTap: _open2FASheet),
                  _buildSettingsRow(context: context, icon: Icons.phone_android_rounded, title: 'Manage Devices', onTap: _openManageDevicesSheet),
                ],
              ),

              // Group 4: PREFERENCES
              _buildSettingsGroupCard(
                context: context,
                title: 'Preferences',
                children: [
                  _buildSettingsRow(context: context, icon: Icons.notifications_none_rounded, title: 'Notifications', onTap: () => Navigator.pushNamed(context, Routes.notifications)),
                  _buildSettingsRow(context: context, icon: Icons.translate_rounded, title: 'Language', value: 'English', onTap: () => toast(context, 'Language setting opens here.')),
                ],
              ),

              // Group 5: SUPPORT & LEGAL
              _buildSettingsGroupCard(
                context: context,
                title: 'Support & Legal',
                children: [
                  _buildSettingsRow(context: context, icon: Icons.help_outline_rounded, title: 'Help & Support', onTap: _openHelpSupportSheet),
                  _buildSettingsRow(context: context, icon: Icons.article_outlined, title: 'Terms & Conditions', onTap: () => toast(context, 'Terms & conditions document.')),
                  _buildSettingsRow(context: context, icon: Icons.privacy_tip_outlined, title: 'Privacy Policy', onTap: () => toast(context, 'Privacy policy document.')),
                  _buildSettingsRow(context: context, icon: Icons.info_outline_rounded, title: 'About Rozgar', value: 'v1.2.0', onTap: () => toast(context, 'Rozgar Marketplace v1.2.0')),
                ],
              ),

              // Group 6: ACCOUNT ACTIONS (Log Out & Delete Account)
              _buildSettingsGroupCard(
                context: context,
                title: 'Account Actions',
                children: [
                  _buildSettingsRow(
                    context: context,
                    icon: Icons.logout_rounded,
                    title: 'Log Out',
                    danger: true,
                    onTap: () => _logout(context),
                  ),
                  _buildSettingsRow(
                    context: context,
                    icon: Icons.delete_forever_rounded,
                    title: 'Delete Account',
                    danger: true,
                    onTap: () => _showDeleteAccountDialog(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════
// 5. SEARCH, DETAILS, BOOKING
// ════════════════════════════════════════════════════════════════════

class SearchFilters {
  SearchFilters({this.minRating = 0, this.verifiedOnly = false, this.availableNow = false, this.maxPrice = 5000});
  double minRating;
  bool verifiedOnly;
  bool availableNow;
  double maxPrice;
  SearchFilters copy() => SearchFilters(minRating: minRating, verifiedOnly: verifiedOnly, availableNow: availableNow, maxPrice: maxPrice);
  int get activeCount => (minRating > 0 ? 1 : 0) + (verifiedOnly ? 1 : 0) + (availableNow ? 1 : 0) + (maxPrice < 5000 ? 1 : 0);
}

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});
  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _query = TextEditingController();
  SearchFilters _filters = SearchFilters();
  String _sort = 'Top rated';
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _query.text = routeArgs<String>(context) ?? '';
    _initialised = true;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<ServiceProvider> get _results {
    final q = _query.text.trim().toLowerCase();
    final list = Mock.providers.where((p) {
      final matches = q.isEmpty || p.name.toLowerCase().contains(q) || p.skill.toLowerCase().contains(q) || p.category.toLowerCase().contains(q) || p.area.toLowerCase().contains(q);
      return matches && p.rating >= _filters.minRating && (!_filters.verifiedOnly || p.verified) && (!_filters.availableNow || p.available) && p.price <= _filters.maxPrice;
    }).toList();
    switch (_sort) {
      case 'Nearest':
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case 'Lowest price':
        list.sort((a, b) => a.price.compareTo(b.price));
      default:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<SearchFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FilterSheet(initial: _filters.copy()),
    );
    if (result != null) setState(() => _filters = result);
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _query,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(hintText: 'Search skills or names', prefixIcon: Icon(Icons.search_rounded), contentPadding: EdgeInsets.symmetric(vertical: 10)),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Badge(
              isLabelVisible: _filters.activeCount > 0,
              label: Text('${_filters.activeCount}'),
              backgroundColor: AppColors.pink,
              child: IconButton(
                onPressed: _openFilters,
                style: IconButton.styleFrom(backgroundColor: Colors.white, side: const BorderSide(color: AppColors.border)),
                icon: const Icon(Icons.tune_rounded, color: AppColors.violet),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              children: [for (final s in ['Top rated', 'Nearest', 'Lowest price']) Padding(padding: const EdgeInsets.only(right: 8), child: PillChip(label: s, selected: _sort == s, onTap: () => setState(() => _sort = s)))],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
            child: Align(alignment: Alignment.centerLeft, child: Text('${results.length} providers found', style: AppText.caption)),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GradientIcon(Icons.search_off_rounded, size: 64),
                    const SizedBox(height: 16),
                    Text('No providers match', style: AppText.h2),
                    const SizedBox(height: 6),
                    Text('Try a different skill or clear some filters.', textAlign: TextAlign.center, style: AppText.body),
                    const SizedBox(height: 16),
                    TextButton(onPressed: () => setState(() => _filters = SearchFilters()), child: const Text('Clear filters')),
                  ],
                ),
              ),
            )
                : ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), children: [for (final p in results) ProviderCard(p)]),
          ),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});
  final SearchFilters initial;
  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late SearchFilters f = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filters', style: AppText.h2),
                TextButton(onPressed: () => setState(() => f = SearchFilters()), child: const Text('Reset')),
              ],
            ),
            const SizedBox(height: 8),
            Text('Minimum rating', style: AppText.title),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final r in [(0.0, 'Any'), (4.0, '4.0+'), (4.5, '4.5+'), (4.8, '4.8+')]) PillChip(label: r.$2, selected: f.minRating == r.$1, onTap: () => setState(() => f.minRating = r.$1)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('Maximum price', style: AppText.title), Text(f.maxPrice >= 5000 ? 'Any' : 'PKR ${_fmt(f.maxPrice.round())}', style: AppText.title.copyWith(color: AppColors.violet))],
            ),
            Slider(value: f.maxPrice, min: 500, max: 5000, divisions: 9, activeColor: AppColors.violet, onChanged: (v) => setState(() => f.maxPrice = v)),
            SwitchListTile(contentPadding: EdgeInsets.zero, activeThumbColor: AppColors.violet, title: Text('Verified providers only', style: AppText.title), value: f.verifiedOnly, onChanged: (v) => setState(() => f.verifiedOnly = v)),
            SwitchListTile(contentPadding: EdgeInsets.zero, activeThumbColor: AppColors.violet, title: Text('Available now', style: AppText.title), value: f.availableNow, onChanged: (v) => setState(() => f.availableNow = v)),
            const SizedBox(height: 12),
            GradientButton(label: 'Show results', onPressed: () => Navigator.pop(context, f)),
          ],
        ),
      ),
    );
  }
}

class ProviderDetailsScreen extends StatelessWidget {
  const ProviderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = routeArgs<ServiceProvider>(context) ?? Mock.providers.first;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                GradientHeader(
                  bottomPadding: 66,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _roundBtn(Icons.arrow_back_rounded, () => Navigator.pop(context)),
                      const Text('Provider profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                      PopupMenuButton<String>(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        onSelected: (v) => v == 'report' ? showReportSheet(context, p.name) : toast(context, '${p.name} blocked.'),
                        itemBuilder: (_) => const [PopupMenuItem(value: 'report', child: Text('Report provider')), PopupMenuItem(value: 'block', child: Text('Block provider'))],
                        child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.o(0.2), shape: BoxShape.circle), child: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 20)),
                      ),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -46),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  InitialsAvatar(p.name, size: 66),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(children: [Flexible(child: Text(p.name, style: AppText.h2)), if (p.verified) const Padding(padding: EdgeInsets.only(left: 5), child: Icon(Icons.verified_rounded, color: AppColors.violet, size: 20))]),
                                        const SizedBox(height: 2),
                                        Text(p.skill, style: AppText.body),
                                        const SizedBox(height: 6),
                                        Row(children: [const Icon(Icons.location_on_outlined, size: 14, color: AppColors.body), const SizedBox(width: 3), Expanded(child: Text(p.area, style: AppText.caption, overflow: TextOverflow.ellipsis))]),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Divider(height: 1),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  _stat('${p.rating}', 'Rating'),
                                  _stat('${p.jobs}', 'Jobs done'),
                                  _stat('${p.years} yrs', 'Experience'),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (p.verified) const _Badge(Icons.verified_rounded, 'Verified', AppColors.violet),
                            if (p.rating >= 4.7) const _Badge(Icons.workspace_premium_rounded, 'Top rated', AppColors.warning),
                            _Badge(p.available ? Icons.check_circle_rounded : Icons.schedule_rounded, p.available ? 'Available now' : 'Busy today', p.available ? AppColors.success : AppColors.body),
                          ],
                        ),
                        const SectionHeader('About'),
                        Text('${p.skill} with ${p.years} years of hands-on experience, serving ${p.area.split(',').last.trim()} and nearby areas. Clear communication, on-time arrival and tidy work.', style: AppText.body),
                        const SectionHeader('Skills'),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [for (final s in [p.skill, 'Repair', 'Installation', 'Maintenance', 'Emergency call-outs']) Chip(label: Text(s, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.violet)), backgroundColor: const Color(0xFFF3EEFF), side: BorderSide.none, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))],
                        ),
                        SectionHeader('Reviews (${p.reviews})'),
                        _review('Sana I.', 5, 'Arrived on time and finished the job neatly. Would book again.'),
                        _review('Kamran S.', 4, 'Good work and fair price. Explained the problem clearly.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: AppColors.indigo.o(0.08), blurRadius: 20, offset: const Offset(0, -6))]),
            child: Row(
              children: [
                _actionIcon(
                  Icons.call_rounded,
                      () => Navigator.pushNamed(
                    context,
                    Routes.call,
                    arguments: CallArgs(
                      callerName: Session.name,
                      callerRole: Session.role == UserRole.provider ? 'Service Provider' : 'Customer',
                      callerAvatar: Session.imageUrl,
                      receiverName: p.name,
                      receiverRole: p.skill,
                      receiverAvatar: p.imageUrl,
                      isOutgoing: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _actionIcon(Icons.chat_bubble_rounded, () => Navigator.pushNamed(context, Routes.chat, arguments: p.name)),
                const SizedBox(width: 14),
                Expanded(child: GradientButton(label: 'Book · PKR ${_fmt(p.price)}', onPressed: () => Navigator.pushNamed(context, Routes.book, arguments: p))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundBtn(IconData i, VoidCallback onTap) => GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.o(0.2), shape: BoxShape.circle), child: Icon(i, color: Colors.white, size: 20)));

  Widget _stat(String v, String l) => Expanded(child: Column(children: [Text(v, style: AppText.h2.copyWith(color: AppColors.violet)), const SizedBox(height: 2), Text(l, style: AppText.caption)]));

  Widget _actionIcon(IconData i, VoidCallback onTap) => Material(
    color: const Color(0xFFF3EEFF),
    borderRadius: BorderRadius.circular(16),
    child: InkWell(borderRadius: BorderRadius.circular(16), onTap: onTap, child: SizedBox(width: 54, height: 54, child: Icon(i, color: AppColors.violet))),
  );

  Widget _review(String name, int stars, String text) => AppCard(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    radius: 16,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [InitialsAvatar(name, size: 32), const SizedBox(width: 10), Expanded(child: Text(name, style: AppText.title)), for (int i = 0; i < 5; i++) Icon(Icons.star_rounded, size: 16, color: i < stars ? AppColors.warning : AppColors.border)]),
        const SizedBox(height: 8),
        Text(text, style: AppText.body),
      ],
    ),
  );
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, this.label, this.color);
  final IconData icon;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: color.o(0.12), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 15, color: color), const SizedBox(width: 5), Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700))]),
  );
}

class _DisputeStatusBanner extends StatelessWidget {
  const _DisputeStatusBanner({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.warning.o(0.12),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.warning.o(0.35)),
    ),
    child: Row(children: [
      const Icon(Icons.gavel_rounded, color: AppColors.warning, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text('Report status: $status', style: AppText.title.copyWith(fontSize: 12.5))),
    ]),
  );
}

void showBookingDisputeSheet(
    BuildContext context,
    Booking booking, {
      required bool isProvider,
      required VoidCallback onSubmitted,
    }) {
  String? reason;
  bool shareLocation = false;
  final evidence = <String>[];
  final descriptionCtrl = TextEditingController();
  final reasons = isProvider
      ? ['Customer was unavailable', 'Customer requested extra work', 'Payment or billing issue', 'Unsafe or inappropriate behaviour', 'Other']
      : ['Provider did not arrive', 'Service was not completed', 'Work quality was poor', 'Unexpected extra charges', 'Unsafe or inappropriate behaviour', 'Other'];

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.88),
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
          decoration: BoxDecoration(
            color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
                const SizedBox(height: 18),
                Text(isProvider ? 'Report a Booking Issue' : 'Report a Problem', style: AppText.h2),
                const SizedBox(height: 5),
                Text('Booking ${booking.id} · ${booking.service}', style: AppText.caption),
                const SizedBox(height: 8),
                Text('Choose a reason', style: AppText.title),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: reason,
                  isExpanded: true,
                  decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Select report reason'),
                  items: reasons.map((r) => DropdownMenuItem(value: r, child: Text(r, overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) => setSheet(() => reason = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionCtrl,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: const InputDecoration(labelText: 'Explain what happened', hintText: 'Add details to help the admin review fairly...', border: OutlineInputBorder(), alignLabelWithHint: true),
                ),
                const SizedBox(height: 4),
                Text('Proof (UI demo)', style: AppText.title),
                const SizedBox(height: 4),
                Text('Attach photos or screenshots that support your report. Actual file upload is not connected in this prototype.', style: AppText.caption),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => setSheet(() => evidence.add('Evidence_${evidence.length + 1}.jpg')),
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Add photo / proof'),
                ),
                if (evidence.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(spacing: 8, runSpacing: 8, children: evidence.map((e) => Chip(avatar: const Icon(Icons.image_outlined, size: 16), label: Text(e), onDeleted: () => setSheet(() => evidence.remove(e)))).toList()),
                ],
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: shareLocation,
                  onChanged: (v) => setSheet(() => shareLocation = v ?? false),
                  title: const Text('Include relevant booking location'),
                  subtitle: const Text('Optional. This demo records your choice only; it does not access GPS.'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: 8),
                GradientButton(
                  label: 'Submit report',
                  onPressed: reason == null || descriptionCtrl.text.trim().isEmpty ? null : () {
                    final id = 'REP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                    final reporter = isProvider ? 'Provider: ${booking.person}' : 'Customer';
                    final reportedUser = isProvider ? 'Customer for ${booking.id}' : booking.person;
                    final record = <String, dynamic>{
                      'id': id,
                      'title': reason!,
                      'reporter': reporter,
                      'reportedUser': reportedUser,
                      'category': 'Booking Dispute',
                      'reason': reason!,
                      'description': descriptionCtrl.text.trim(),
                      'bookingId': booking.id,
                      'bookingDetails': '${booking.service} · PKR ${booking.price}',
                      'date': 'Just now',
                      'status': 'Under Review',
                      'attachments': List<String>.from(evidence),
                      'locationIncluded': shareLocation,
                      'providerResponse': null,
                      'providerAttachments': <String>[],
                      'notes': 'Submitted from the booking screen. Admin review required.',
                      'source': 'booking_dispute',
                    };
                    kLiveDisputeReports.add(record);
                    Navigator.pop(ctx);
                    onSubmitted();
                    toast(context, 'Report $id submitted. The other party and admin can review it.');
                  },
                ),
              ]),
            ),
          ),
        ),
      ),
    ),
  ).whenComplete(descriptionCtrl.dispose);
}

void showProviderDisputeResponseSheet(BuildContext context, Map<String, dynamic> report, VoidCallback onSubmitted) {
  final responseCtrl = TextEditingController();
  final evidence = <String>[];
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
          decoration: BoxDecoration(color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text('Respond to Report', style: AppText.h2),
              const SizedBox(height: 6),
              Text('${report['id']} · ${report['bookingDetails']}', style: AppText.caption),
              const SizedBox(height: 12),
              Text('Customer claim: ${report['description']}', style: AppText.body),
              const SizedBox(height: 12),
              TextField(controller: responseCtrl, maxLines: 4, maxLength: 500, decoration: const InputDecoration(labelText: 'Your explanation', hintText: 'Explain what happened and how the service was handled...', border: OutlineInputBorder(), alignLabelWithHint: true)),
              const SizedBox(height: 8),
              OutlinedButton.icon(onPressed: () => setSheet(() => evidence.add('Provider_Evidence_${evidence.length + 1}.jpg')), icon: const Icon(Icons.add_photo_alternate_outlined), label: const Text('Add proof of work')),
              if (evidence.isNotEmpty) Wrap(spacing: 8, children: evidence.map((e) => Chip(avatar: const Icon(Icons.image_outlined, size: 16), label: Text(e), onDeleted: () => setSheet(() => evidence.remove(e)))).toList()),
              const SizedBox(height: 12),
              GradientButton(label: 'Submit response', onPressed: responseCtrl.text.trim().isEmpty ? null : () {
                report['providerResponse'] = responseCtrl.text.trim();
                report['providerAttachments'] = List<String>.from(evidence);
                report['status'] = 'Under Review';
                report['notes'] = 'Provider response submitted. Admin decision required.';
                Navigator.pop(ctx);
                onSubmitted();
                toast(context, 'Your response has been submitted for admin review.');
              }),
            ])),
          ),
        ),
      ),
    ),
  ).whenComplete(responseCtrl.dispose);
}

void showReportSheet(BuildContext context, String name) {
  String? reason;
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Text('Report $name', style: AppText.h2),
              const SizedBox(height: 4),
              Text('Tell us what went wrong. Our team reviews every report.', style: AppText.body),
              const SizedBox(height: 14),
              for (final r in ['Suspicious or fake profile', 'Poor conduct', 'Asked for payment outside the app', 'Safety concern', 'Other'])
                GestureDetector(
                  onTap: () => setSheet(() => reason = r),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: reason == r ? AppColors.violet.o(0.12) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: reason == r ? AppColors.violet : AppColors.border,
                        width: reason == r ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          reason == r ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                          color: reason == r ? AppColors.violet : AppColors.body,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            r,
                            style: TextStyle(
                              fontWeight: reason == r ? FontWeight.w800 : FontWeight.w600,
                              fontSize: 13.5,
                              color: reason == r ? AppColors.violet : AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              GradientButton(
                label: 'Submit report',
                onPressed: reason == null
                    ? null
                    : () {
                  Navigator.pop(ctx);
                  toast(context, 'Report submitted. Thank you for keeping $kAppName safe.');
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void showRatingSheet(BuildContext context, Booking booking, VoidCallback onRated) {
  int stars = 5;
  final selectedTags = <String>{};
  final reviewCtrl = TextEditingController();

  final tags = [
    'Punctual ⏰',
    'Polite & Respectful 🤝',
    'High Quality Work 🛠️',
    'Fair Pricing 💰',
    'Clean Job 🧹',
    'Great Communication 💬',
  ];

  final starLabels = [
    'Poor experience',
    'Needs improvement',
    'Average service',
    'Very good service',
    'Excellent service!',
  ];

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          decoration: BoxDecoration(
            color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
                  const SizedBox(height: 18),

                  // Header
                  Row(
                    children: [
                      InitialsAvatar(booking.person, size: 50),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(booking.service, style: AppText.h2.copyWith(fontSize: 17)),
                            const SizedBox(height: 2),
                            Text('Service provider: ${booking.person}', style: AppText.body),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1),
                  const SizedBox(height: 18),

                  // Stars Rating
                  Center(
                    child: Column(
                      children: [
                        Text('How was your service experience?', style: AppText.title),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 1; i <= 5; i++)
                              GestureDetector(
                                onTap: () => setSheet(() => stars = i),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Icon(
                                    i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                                    color: i <= stars ? AppColors.warning : AppColors.border,
                                    size: 40,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          starLabels[stars - 1],
                          style: const TextStyle(color: AppColors.violet, fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Quick Feedback Chips
                  Text('What went well?', style: AppText.title),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in tags)
                        FilterChip(
                          label: Text(tag),
                          selected: selectedTags.contains(tag),
                          selectedColor: AppColors.violet.o(0.18),
                          checkmarkColor: AppColors.violet,
                          labelStyle: TextStyle(
                            color: selectedTags.contains(tag) ? AppColors.violet : AppColors.ink,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                          backgroundColor: AppColors.bg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: selectedTags.contains(tag) ? AppColors.violet : AppColors.border,
                            ),
                          ),
                          onSelected: (selected) {
                            setSheet(() {
                              if (selected) {
                                selectedTags.add(tag);
                              } else {
                                selectedTags.remove(tag);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Written Review TextField
                  TextField(
                    controller: reviewCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Write a review (optional)',
                      hintText: 'Share more details about your experience...',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Submit Button
                  GradientButton(
                    label: 'Submit Review',
                    icon: Icons.send_rounded,
                    onPressed: () {
                      booking.rating = stars;
                      booking.review = reviewCtrl.text.trim().isNotEmpty
                          ? reviewCtrl.text.trim()
                          : (selectedTags.isNotEmpty ? selectedTags.join(', ') : 'Great service!');
                      Navigator.pop(ctx);
                      onRated();
                      toast(context, 'Thank you! Your $stars-star review was submitted.');
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class BookServiceScreen extends StatefulWidget {
  const BookServiceScreen({super.key});
  @override
  State<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends State<BookServiceScreen> {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _slots = ['09:00 AM', '11:00 AM', '01:00 PM', '03:00 PM', '05:00 PM', '07:00 PM'];

  final _days = List.generate(7, (i) => DateTime.now().add(Duration(days: i)));
  int _day = 0;
  int _slot = 1;
  final _address = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = routeArgs<ServiceProvider>(context) ?? Mock.providers.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Request a service')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                AppCard(
                  child: Row(
                    children: [
                      InitialsAvatar(p.name, size: 50, imageUrl: p.imageUrl),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.skill, style: AppText.title),
                            const SizedBox(height: 2),
                            Text(p.name, style: AppText.body),
                          ],
                        ),
                      ),
                      Text('PKR ${_fmt(p.price)}', style: AppText.title.copyWith(color: AppColors.violet)),
                    ],
                  ),
                ),
                const SectionHeader('Choose a day'),
                SizedBox(
                  height: 78,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _days.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final d = _days[i];
                      final sel = i == _day;
                      return GestureDetector(
                        onTap: () => setState(() => _day = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 62,
                          decoration: BoxDecoration(
                            gradient: sel ? AppColors.primaryGradient : null,
                            color: sel ? null : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: sel ? Colors.transparent : AppColors.border),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                i == 0 ? 'Today' : _weekdays[d.weekday - 1],
                                style: TextStyle(fontSize: 11.5, color: sel ? Colors.white.o(0.85) : AppColors.body),
                              ),
                              const SizedBox(height: 3),
                              Text('${d.day}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: sel ? Colors.white : AppColors.ink)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SectionHeader('Choose a time'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (int i = 0; i < _slots.length; i++) PillChip(label: _slots[i], selected: _slot == i, onTap: () => setState(() => _slot = i))],
                ),
                const SectionHeader('Where should the provider come?'),
                TextField(
                  controller: _address,
                  decoration: InputDecoration(
                    hintText: 'House no., street, area',
                    prefixIcon: const Icon(Icons.home_outlined),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.my_location_rounded, color: AppColors.violet),
                      onPressed: () => setState(() => _address.text = 'Current location (Rawalpindi)'),
                    ),
                  ),
                ),
                const SectionHeader('Describe the problem or job requirements'),
                TextField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Ceiling fan is not starting, needs checking or component replacement.',
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.success, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'No payment required now. You will be asked to review and confirm payment only after ${p.name.split(' ').first} accepts your request.',
                          style: TextStyle(color: Colors.green.shade900, fontSize: 12, fontWeight: FontWeight.w600, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: AppColors.indigo.o(0.08), blurRadius: 20, offset: const Offset(0, -6))],
            ),
            child: GradientButton(
              label: 'Send Request',
              icon: Icons.send_rounded,
              onPressed: () {
                final d = _days[_day];
                final formattedDate = '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} · ${_slots[_slot]}';
                final b = BookingStore.createServiceRequest(
                  provider: p,
                  serviceName: p.skill,
                  date: formattedDate,
                  address: _address.text,
                  problemDescription: _notes.text,
                  estimatedPrice: p.price,
                );
                Navigator.pushReplacementNamed(context, Routes.confirmation, arguments: b);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Booking? booking = args is Booking ? args : null;
    final ServiceProvider p = args is ServiceProvider ? args : (booking?.provider ?? Mock.providers.first);

    final isPaid = booking?.status == BookingStatus.confirmed || booking?.paymentStatus == PaymentStatus.paid;
    final id = booking?.id ?? 'RZG-${(DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0')}';
    final providerName = booking?.person ?? p.name;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 650),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isPaid ? AppColors.primaryGradient : AppColors.warmGradient,
                    boxShadow: [BoxShadow(color: (isPaid ? AppColors.violet : AppColors.orange).o(0.4), blurRadius: 30, offset: const Offset(0, 14))],
                  ),
                  child: Icon(
                    isPaid ? Icons.check_rounded : Icons.mark_email_read_rounded,
                    color: Colors.white,
                    size: 64,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                isPaid ? 'Booking Confirmed & Payment Secured!' : 'Service Request Sent!',
                style: AppText.h1,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isPaid
                    ? '$providerName has been notified. Your payment of PKR ${_fmt(booking?.totalAmount ?? 2600)} is safely held in escrow until completion.'
                    : '$providerName has been sent your service request. No payment was charged. You will be notified as soon as they accept.',
                textAlign: TextAlign.center,
                style: AppText.body,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(color: const Color(0xFFF3EEFF), borderRadius: BorderRadius.circular(14)),
                child: Text(
                  isPaid ? 'Booking ID $id · Payment Secured' : 'Request ID $id · Awaiting Provider Acceptance',
                  style: const TextStyle(color: AppColors.violet, fontWeight: FontWeight.w800),
                ),
              ),
              const Spacer(),
              GradientButton(
                label: 'View my bookings',
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Routes.client, (_) => false),
              ),
              const SizedBox(height: 12),
              SoftButton(
                label: 'Message ${providerName.split(' ').first}',
                icon: Icons.chat_bubble_outline_rounded,
                onPressed: () => Navigator.pushNamed(context, Routes.chat, arguments: providerName),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AcceptedBookingDetailsScreen extends StatelessWidget {
  const AcceptedBookingDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final b = routeArgs<Booking>(context) ?? BookingStore.all.first;
    final p = b.provider ?? Mock.providers.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details & Confirmation'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Accepted Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.violet.o(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check_circle_rounded, color: AppColors.violet, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Provider Accepted Your Request!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: AppColors.ink)),
                            const SizedBox(height: 2),
                            Text('${p.name} is ready for this service. Review booking details below and tap Book Now to proceed to payment.', style: TextStyle(fontSize: 12, color: Colors.blue.shade900, height: 1.3)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Provider Profile Card
                Text('Service Provider', style: AppText.h2),
                const SizedBox(height: 10),
                AppCard(
                  child: Row(
                    children: [
                      InitialsAvatar(p.name, size: 54, imageUrl: p.imageUrl),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(p.name, style: AppText.title.copyWith(fontSize: 16)),
                                if (p.verified)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 4),
                                    child: Icon(Icons.verified_rounded, color: AppColors.violet, size: 17),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(p.skill, style: AppText.body),
                            const SizedBox(height: 4),
                            RatingRow(p.rating, p.reviews),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Booking Service Details
                Text('Requested Service Details', style: AppText.h2),
                const SizedBox(height: 10),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.build_rounded, size: 18, color: AppColors.violet),
                          const SizedBox(width: 8),
                          Text(b.service, style: AppText.title),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.schedule_rounded, size: 18, color: AppColors.body),
                          const SizedBox(width: 8),
                          Text(b.date, style: AppText.body),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on_outlined, size: 18, color: AppColors.body),
                          const SizedBox(width: 8),
                          Expanded(child: Text(b.serviceLocation, style: AppText.body)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.notes_rounded, size: 18, color: AppColors.body),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Notes: ${b.problemDescription}', style: AppText.caption)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Itemized Price Breakdown
                Text('Price & Payment Breakdown', style: AppText.h2),
                const SizedBox(height: 10),
                AppCard(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Agreed Service Fee', style: AppText.body),
                          Text('PKR ${_fmt(b.price)}', style: AppText.title),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Platform Escrow Protection Fee', style: AppText.body),
                          Text('PKR ${_fmt(b.platformFee)}', style: AppText.title),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Amount Payable', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink)),
                          Text('PKR ${_fmt(b.totalAmount)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.violet)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Cancellation & Protection Terms
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_outlined, color: AppColors.violet, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '100% Escrow Protection: Your payment will be safely held until the service is delivered and completed.',
                          style: AppText.caption.copyWith(fontSize: 11.5, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Action Button
          Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: AppColors.indigo.o(0.08), blurRadius: 20, offset: const Offset(0, -6))],
            ),
            child: GradientButton(
              label: 'Book Now · Pay PKR ${_fmt(b.totalAmount)}',
              icon: Icons.lock_outline_rounded,
              onPressed: () {
                BookingStore.proceedToPayment(b);
                Navigator.pushNamed(context, Routes.payment, arguments: b);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════
// 5B. PAYMENT, CNIC & EARNINGS SCREENS
// ════════════════════════════════════════════════════════════════════

class ChoosePaymentScreen extends StatefulWidget {
  const ChoosePaymentScreen({super.key});

  @override
  State<ChoosePaymentScreen> createState() => _ChoosePaymentScreenState();
}

class _ChoosePaymentScreenState extends State<ChoosePaymentScreen> {
  int _selectedMethod = 0; // 0: EasyPaisa, 1: JazzCash, 2: Card, 3: Bank Transfer, 4: Cash
  final _cardName = TextEditingController();
  final _cardNumber = TextEditingController();
  final _cardExpiry = TextEditingController();
  final _cardCvv = TextEditingController();

  final _methods = [
    ('EasyPaisa', Icons.account_balance_wallet_rounded, AppColors.success),
    ('JazzCash', Icons.mobile_friendly_rounded, AppColors.orange),
    ('Debit / Credit Card', Icons.credit_card_rounded, AppColors.violet),
    ('Bank Transfer', Icons.account_balance_rounded, AppColors.indigo),
    ('Cash on Completion', Icons.payments_rounded, AppColors.success),
  ];

  @override
  void dispose() {
    _cardName.dispose();
    _cardNumber.dispose();
    _cardExpiry.dispose();
    _cardCvv.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Booking? booking = args is Booking ? args : null;
    final ServiceProvider p = args is ServiceProvider ? args : (booking?.provider ?? Mock.providers.first);

    final servicePrice = booking?.price ?? p.price;
    final platformFee = booking?.platformFee ?? 100;
    final totalAmount = servicePrice + platformFee;

    return Scaffold(
      appBar: AppBar(title: const Text('Choose Payment Method')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Payment Protection Notice
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).o(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.shield_outlined, color: Color(0xFF2563EB), size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Payment Secured Protection',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.ink),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Your payment is securely held in escrow until the service is completed according to booking terms.',
                              style: TextStyle(fontSize: 12, color: Colors.blue.shade900, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Text('Select Payment Option', style: AppText.h2),
                const SizedBox(height: 12),

                for (int i = 0; i < _methods.length; i++) ...[
                  GestureDetector(
                    onTap: () => setState(() => _selectedMethod = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _selectedMethod == i ? AppColors.violet : AppColors.border,
                          width: _selectedMethod == i ? 2 : 1,
                        ),
                        boxShadow: _selectedMethod == i
                            ? [BoxShadow(color: AppColors.violet.o(0.12), blurRadius: 10, offset: const Offset(0, 4))]
                            : null,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _methods[i].$3.o(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_methods[i].$2, color: _methods[i].$3, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              _methods[i].$1,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.ink),
                            ),
                          ),
                          Icon(
                            _selectedMethod == i ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                            color: _selectedMethod == i ? AppColors.violet : AppColors.body,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Card details input if Debit / Credit Card selected
                if (_selectedMethod == 2) ...[
                  const SizedBox(height: 14),
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Card Information', style: AppText.title),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _cardName,
                          decoration: const InputDecoration(
                            labelText: 'Cardholder Name',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _cardNumber,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Card Number',
                            hintText: '4000 1234 5678 9010',
                            prefixIcon: Icon(Icons.credit_card_rounded),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _cardExpiry,
                                keyboardType: TextInputType.datetime,
                                decoration: const InputDecoration(
                                  labelText: 'Expiry (MM/YY)',
                                  hintText: '12/28',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _cardCvv,
                                keyboardType: TextInputType.number,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'CVV',
                                  hintText: '123',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),
                Text('Price Summary', style: AppText.h2),
                const SizedBox(height: 10),
                AppCard(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${booking?.service ?? p.skill} Service', style: AppText.body),
                          Text('PKR ${_fmt(servicePrice)}', style: AppText.title),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Platform Escrow Fee', style: AppText.body),
                          Text('PKR ${_fmt(platformFee)}', style: AppText.title),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink)),
                          Text(
                            'PKR ${_fmt(totalAmount)}',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.violet),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Pay Button
          Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: AppColors.indigo.o(0.08), blurRadius: 20, offset: const Offset(0, -6))]),
            child: GradientButton(
              label: 'Pay PKR ${_fmt(totalAmount)} & Confirm Booking',
              icon: Icons.lock_outline_rounded,
              onPressed: () {
                if (booking != null) {
                  BookingStore.confirmPaymentSuccess(booking);
                  Navigator.pushReplacementNamed(context, Routes.confirmation, arguments: booking);
                } else {
                  final newBooking = BookingStore.createServiceRequest(
                    provider: p,
                    serviceName: p.skill,
                    date: 'Today · Scheduled',
                    address: 'Rawalpindi / Islamabad',
                    problemDescription: 'Direct booking',
                    estimatedPrice: p.price,
                  );
                  BookingStore.confirmPaymentSuccess(newBooking);
                  Navigator.pushReplacementNamed(context, Routes.confirmation, arguments: newBooking);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CnicVerificationScreen extends StatefulWidget {
  const CnicVerificationScreen({super.key});

  @override
  State<CnicVerificationScreen> createState() => _CnicVerificationScreenState();
}

class _CnicVerificationScreenState extends State<CnicVerificationScreen> {
  final _cnicCtrl = TextEditingController(text: '37405-1234567-1');
  bool _hasFront = true;
  bool _hasBack = true;

  @override
  void dispose() {
    _cnicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Identity (CNIC)')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EEFF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.violet.o(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, color: AppColors.violet, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Identity Verification', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
                      const SizedBox(height: 2),
                      Text(
                        'Identity verification helps improve trust and reduce fraudulent accounts on Rozgar.',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text('CNIC Number', style: AppText.title),
          const SizedBox(height: 8),
          TextField(
            controller: _cnicCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: '37405-1234567-1',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 20),

          Text('Upload CNIC Documents', style: AppText.title),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _hasFront = !_hasFront),
                  child: Container(
                    height: 130,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _hasFront ? AppColors.violet : AppColors.border, width: _hasFront ? 2 : 1),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_hasFront ? Icons.check_circle_rounded : Icons.add_a_photo_outlined, color: _hasFront ? AppColors.violet : AppColors.body, size: 32),
                        const SizedBox(height: 8),
                        Text(_hasFront ? 'Front CNIC Attached' : 'CNIC Front Photo', style: AppText.title.copyWith(fontSize: 12)),
                        Text(_hasFront ? 'Tap to change' : 'Upload photo', style: AppText.caption),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _hasBack = !_hasBack),
                  child: Container(
                    height: 130,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _hasBack ? AppColors.violet : AppColors.border, width: _hasBack ? 2 : 1),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_hasBack ? Icons.check_circle_rounded : Icons.add_a_photo_outlined, color: _hasBack ? AppColors.violet : AppColors.body, size: 32),
                        const SizedBox(height: 8),
                        Text(_hasBack ? 'Back CNIC Attached' : 'CNIC Back Photo', style: AppText.title.copyWith(fontSize: 12)),
                        Text(_hasBack ? 'Tap to change' : 'Upload photo', style: AppText.caption),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // CNIC Privacy Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded, color: Color(0xFFD97706), size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '🔒 Privacy Notice: Your complete CNIC and photographs are sensitive verification information. They are encrypted and NEVER shown publicly on your profile. Public profiles only display the ✓ Verified Provider badge.',
                    style: TextStyle(fontSize: 11.5, color: Colors.amber.shade900, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          GradientButton(
            label: 'Submit for Verification',
            icon: Icons.verified_user_rounded,
            onPressed: () {
              Navigator.pop(context);
              toast(context, 'CNIC submitted! Verification status updated to Verified Provider.');
            },
          ),
        ],
      ),
    );
  }
}

class ProviderEarningsScreen extends StatelessWidget {
  const ProviderEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings & Payouts')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Balances Overview Card
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Available Balance', style: AppText.caption),
                const SizedBox(height: 4),
                const Text('PKR 12,500', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.violet)),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pending Escrow', style: AppText.caption),
                          const SizedBox(height: 2),
                          Text('PKR 2,500', style: AppText.title.copyWith(color: AppColors.warning)),
                          const Text('Service in progress', style: TextStyle(fontSize: 10, color: AppColors.body)),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 36, color: AppColors.border),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Earned', style: AppText.caption),
                          const SizedBox(height: 2),
                          Text('PKR 48,200', style: AppText.title),
                          const Text('Lifetime total', style: TextStyle(fontSize: 10, color: AppColors.body)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Withdraw Button
          GradientButton(
            label: 'Withdraw Funds',
            icon: Icons.account_balance_wallet_rounded,
            onPressed: () => _showWithdrawSheet(context),
          ),
          const SizedBox(height: 24),

          Text('Recent Escrow & Payout Transactions', style: AppText.h2),
          const SizedBox(height: 12),

          _transactionTile('AC servicing · Bilal Hussain', 'Mon, 8 Sep', 'PKR 2,500', 'Payment Released', AppColors.success),
          _transactionTile('Wiring check · Kamran Shah', 'Wed, 10 Sep', 'PKR 1,500', 'Payment Secured (Pending)', AppColors.warning),
          _transactionTile('Switchboard repair · Sana Iqbal', 'Fri, 29 Aug', 'PKR 1,800', 'Payment Released', AppColors.success),
          _transactionTile('Withdrawal to EasyPaisa', 'Mon, 25 Aug', '- PKR 10,000', 'Completed', AppColors.ink),
        ],
      ),
    );
  }

  static Widget _transactionTile(String title, String date, String amount, String status, Color statusColor) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: statusColor.o(0.12), shape: BoxShape.circle),
            child: Icon(Icons.account_balance_wallet_outlined, color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text('$date · $status', style: TextStyle(fontSize: 11.5, color: statusColor, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: AppColors.ink)),
        ],
      ),
    );
  }

  void _showWithdrawSheet(BuildContext context) {
    int method = 0;
    final accountCtrl = TextEditingController(text: '0300-1234567');
    final amountCtrl = TextEditingController(text: '12500');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            decoration: BoxDecoration(
              color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)))),
                    const SizedBox(height: 18),
                    Text('Withdraw Funds', style: AppText.h2),
                    const SizedBox(height: 4),
                    Text('Transfer available earnings to your wallet or bank.', style: AppText.body),
                    const SizedBox(height: 18),

                    Text('Select Payout Method:', style: AppText.title),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (int i = 0; i < 3; i++)
                          PillChip(
                            label: ['EasyPaisa', 'JazzCash', 'Bank Transfer'][i],
                            selected: method == i,
                            onTap: () => setSheet(() => method = i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: accountCtrl,
                      decoration: const InputDecoration(labelText: 'Account Number / Mobile Number', prefixIcon: Icon(Icons.phone_android_rounded)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Withdrawal Amount (PKR)', prefixIcon: Icon(Icons.payments_outlined)),
                    ),
                    const SizedBox(height: 22),

                    GradientButton(
                      label: 'Confirm Withdrawal',
                      icon: Icons.send_rounded,
                      onPressed: () {
                        Navigator.pop(ctx);
                        toast(context, 'Withdrawal request of PKR ${amountCtrl.text} submitted to EasyPaisa!');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomerPaymentHistoryScreen extends StatelessWidget {
  const CustomerPaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment History & Escrow')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFBFDBFE))),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, color: Color(0xFF2563EB), size: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Rozgar Escrow Protection', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: AppColors.ink)),
                      const SizedBox(height: 2),
                      Text('Your payments are held in Payment Secured status and released only after you confirm job completion.', style: TextStyle(fontSize: 12, color: Colors.blue.shade900)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text('All Payment Transactions', style: AppText.h2),
          const SizedBox(height: 12),

          _item('AC servicing', 'Bilal Hussain', 'PKR 2,500', 'Wed, 10 Sep', 'EasyPaisa', 'Payment Secured', AppColors.warning),
          _item('Wiring repair', 'Ahmed Raza', 'PKR 1,500', 'Mon, 8 Sep', 'JazzCash', 'Payment Secured', AppColors.warning),
          _item('Tap replacement', 'Usman Ali', 'PKR 1,200', 'Fri, 29 Aug', 'Debit Card', 'Completed & Released', AppColors.success),
          _item('Deep cleaning', 'Fatima Noor', 'PKR 3,000', 'Tue, 26 Aug', 'EasyPaisa', 'Refunded', AppColors.danger),
        ],
      ),
    );
  }

  Widget _item(String service, String person, String price, String date, String method, String status, Color color) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(service, style: AppText.title),
              StatusChip(status, color),
            ],
          ),
          const SizedBox(height: 4),
          Text('Provider: $person · $method', style: AppText.body),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(date, style: AppText.caption),
              Text(price, style: AppText.title.copyWith(color: AppColors.violet)),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════
// 6. PROVIDER APP
// ════════════════════════════════════════════════════════════════════

class ProviderShell extends StatefulWidget {
  const ProviderShell({super.key});
  @override
  State<ProviderShell> createState() => _ProviderShellState();
}

class _ProviderShellState extends State<ProviderShell> {
  int _index = 0;

  static const _items = [
    NavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
    NavItem(Icons.map_outlined, Icons.map_rounded, 'Map'),
    NavItem(Icons.work_outline_rounded, Icons.work_rounded, 'Jobs'),
    NavItem(Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Messages'),
    NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          ProviderDashboard(
            onOpenJobs: () => setState(() => _index = 2),
            onOpenMap: () => setState(() => _index = 1),
          ),
          const MapTab(isProvider: true),
          const BookingsTab(isProvider: true),
          const MessagesTab(),
          ProfileView(
            name: Session.name,
            roleLabel: 'Service provider',
            stats: const [('4.8', 'Rating'), ('212', 'Jobs'), ('8 yrs', 'Experience')],
            banner: AppCard(
              padding: const EdgeInsets.all(14),
              radius: 18,
              child: Row(
                children: [
                  const GradientIcon(Icons.verified_rounded, size: 44, gradient: LinearGradient(colors: [Color(0xFF34D399), Color(0xFF059669)])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Verified provider', style: AppText.title), const SizedBox(height: 2), Text('Your CNIC and skill details are verified.', style: AppText.caption)])),
                ],
              ),
            ),
            tiles: [
              MenuItem(Icons.add_business_rounded, 'My services & skills', () => Navigator.pushNamed(context, Routes.postService)),
              MenuItem(Icons.account_balance_wallet_outlined, 'Earnings and payouts', () => Navigator.pushNamed(context, Routes.earnings)),
              MenuItem(Icons.payments_outlined, 'Payment preferences', () => toast(context, 'Bank and mobile wallet details are stored securely.')),
              MenuItem(Icons.logout_rounded, 'Log out', () => _logout(context), danger: true),
            ],
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(items: _items, index: _index, onTap: (i) => setState(() => _index = i)),
    );
  }
}

class ProviderDashboard extends StatefulWidget {
  const ProviderDashboard({super.key, required this.onOpenJobs, this.onOpenMap});
  final VoidCallback onOpenJobs;
  final VoidCallback? onOpenMap;
  @override
  State<ProviderDashboard> createState() => _ProviderDashboardState();
}

class _ProviderDashboardState extends State<ProviderDashboard> {
  bool _online = true;
  List<Booking> get _requests => BookingStore.all.where((b) => b.status == BookingStatus.pendingProvider).toList();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        GradientHeader(
          bottomPadding: 30,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Hello, ${Session.name.split(' ').first}', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800))),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 2, 4, 2),
                    decoration: BoxDecoration(color: Colors.white.o(0.2), borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        Text(_online ? 'Online' : 'Offline', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5)),
                        Switch(value: _online, activeThumbColor: Colors.white, activeTrackColor: AppColors.success, onChanged: (v) => setState(() => _online = v)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white.o(0.16), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.o(0.25))),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('This month', style: TextStyle(color: Colors.white.o(0.85), fontSize: 13)),
                          const SizedBox(height: 4),
                          const Text('PKR 42,500', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.trending_up_rounded, color: AppColors.success, size: 16), SizedBox(width: 4), Text('+12%', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w800, fontSize: 12.5))]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _stat('3', 'Active', Icons.bolt_rounded, const [Color(0xFF8B5CF6), Color(0xFF4338CA)]),
                  const SizedBox(width: 12),
                  _stat('5', 'Completed', Icons.task_alt_rounded, const [Color(0xFF34D399), Color(0xFF059669)]),
                  const SizedBox(width: 12),
                  _stat('4.8', 'Rating', Icons.star_rounded, const [Color(0xFFFBBF24), Color(0xFFF97316)]),
                ],
              ),
              const SizedBox(height: 16),
              AppCard(
                onTap: () => widget.onOpenMap != null ? widget.onOpenMap!() : Navigator.pushNamed(context, Routes.map, arguments: true),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.explore_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Live Customer Jobs Map', style: AppText.title), const SizedBox(height: 2), Text('Explore urgent requests & high-demand areas nearby', style: AppText.caption)])),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.body),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                onTap: () => Navigator.pushNamed(context, Routes.postService),
                child: Row(
                  children: [
                    const GradientIcon(Icons.add_rounded, size: 46),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Post a service', style: AppText.title), const SizedBox(height: 2), Text('Add a skill so customers can find you.', style: AppText.caption)])),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.body),
                  ],
                ),
              ),
              SectionHeader('New requests', action: 'All jobs', onAction: widget.onOpenJobs),
              if (_requests.isEmpty)
                AppCard(child: Center(child: Text('No new requests right now. You will be notified when one arrives.', textAlign: TextAlign.center, style: AppText.body)))
              else
                for (final r in _requests)
                  AppCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [InitialsAvatar(r.person, size: 44), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.service, style: AppText.title), const SizedBox(height: 2), Text('${r.person} · ${r.date}', style: AppText.caption)])), Text('PKR ${_fmt(r.price)}', style: AppText.title.copyWith(color: AppColors.violet))]),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(child: SoftButton(label: 'Decline', color: AppColors.danger, height: 44, onPressed: () => setState(() { _requests.remove(r); toast(context, 'Request declined.'); }))),
                            const SizedBox(width: 10),
                            Expanded(child: GradientButton(label: 'Accept', height: 44, onPressed: () => setState(() { _requests.remove(r); toast(context, 'Request accepted.'); }))),
                          ],
                        ),
                      ],
                    ),
                  ),
              const SizedBox(height: 10),
              _proBanner(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stat(String v, String l, IconData i, List<Color> colors) => Expanded(
    child: AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GradientIcon(i, size: 34, gradient: LinearGradient(colors: colors)),
          const SizedBox(height: 10),
          Text(v, style: AppText.h2.copyWith(fontSize: 22)),
          Text(l, style: AppText.caption),
        ],
      ),
    ),
  );

  Widget _proBanner(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: AppColors.violet.o(0.3), blurRadius: 20, offset: const Offset(0, 10))]),
    child: Stack(
      children: [
        Positioned(right: -8, top: -8, child: Icon(Icons.workspace_premium_rounded, size: 100, color: Colors.white.o(0.18))),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Rozgar Pro', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Priority placement, portfolio gallery and\nperformance insights. Coming in phase two.', style: TextStyle(color: Colors.white.o(0.9), fontSize: 13, height: 1.4)),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => toast(context, 'We will notify you when Rozgar Pro is ready.'),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: const Text('Notify me', style: TextStyle(color: AppColors.violet, fontWeight: FontWeight.w800, fontSize: 13))),
            ),
          ],
        ),
      ],
    ),
  );
}

class PostServiceScreen extends StatefulWidget {
  const PostServiceScreen({super.key});
  @override
  State<PostServiceScreen> createState() => _PostServiceScreenState();
}

class _PostServiceScreenState extends State<PostServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  String _category = Mock.categories.first.name;
  bool _remote = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post a service')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category_outlined)),
              items: [for (final c in Mock.categories) DropdownMenuItem(value: c.name, child: Text(c.name))],
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 14),
            TextFormField(decoration: const InputDecoration(labelText: 'Service title', prefixIcon: Icon(Icons.title_rounded)), validator: (v) => (v == null || v.trim().length < 4) ? 'Enter a short title' : null),
            const SizedBox(height: 14),
            TextFormField(maxLines: 4, decoration: const InputDecoration(labelText: 'Describe what you offer'), validator: (v) => (v == null || v.trim().length < 15) ? 'Add a few more details (15+ characters)' : null),
            const SizedBox(height: 14),
            TextFormField(keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Starting price (PKR)', prefixIcon: Icon(Icons.payments_outlined)), validator: (v) => (int.tryParse(v ?? '') == null) ? 'Enter a valid amount' : null),
            const SizedBox(height: 14),
            TextFormField(decoration: const InputDecoration(labelText: 'Service area', hintText: 'e.g. Bahria Town, Saddar', prefixIcon: Icon(Icons.location_on_outlined))),
            SwitchListTile(contentPadding: EdgeInsets.zero, activeThumbColor: AppColors.violet, title: Text('Available for urgent requests', style: AppText.title), value: _remote, onChanged: (v) => setState(() => _remote = v)),
            const SizedBox(height: 14),
            GradientButton(
              label: 'Publish service',
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                Navigator.pop(context);
                toast(context, 'Service published.');
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════
// 7. SHARED SCREENS & VOIP CALL
// ════════════════════════════════════════════════════════════════════

enum CallState { calling, ringing, connected, declined, missed, ended }

class VoiceCallScreen extends StatefulWidget {
  const VoiceCallScreen({
    super.key,
    required this.callerName,
    required this.callerRole,
    this.callerAvatar,
    required this.receiverName,
    required this.receiverRole,
    this.receiverAvatar,
    this.isOutgoing = true,
  });

  final String callerName;
  final String callerRole;
  final String? callerAvatar;
  final String receiverName;
  final String receiverRole;
  final String? receiverAvatar;
  final bool isOutgoing;

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> with SingleTickerProviderStateMixin {
  late CallState _state;
  bool _isMuted = false;
  bool _isVideoOn = false;
  bool _isSpeaker = true;
  int _callDurationSeconds = 0;
  Timer? _durationTimer;
  Timer? _ringTimeoutTimer;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _state = widget.isOutgoing ? CallState.calling : CallState.ringing;

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    if (widget.isOutgoing) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted && _state == CallState.calling) {
          setState(() => _state = CallState.ringing);
          _startRingTimeout();
        }
      });
    } else {
      _startRingTimeout();
    }
  }

  void _startRingTimeout() {
    _ringTimeoutTimer?.cancel();
    _ringTimeoutTimer = Timer(const Duration(seconds: 25), () {
      if (mounted && (_state == CallState.calling || _state == CallState.ringing)) {
        setState(() => _state = CallState.missed);

        ChatStore.addCallLog(
          contactName: widget.receiverName,
          role: widget.receiverRole,
          isOutgoing: widget.isOutgoing,
          callStatus: 'missed',
          durationText: 'No answer',
          avatar: widget.receiverAvatar,
        );

        toast(context, 'Missed call / No answer from ${widget.receiverName}');
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context);
        });
      }
    });
  }

  void _acceptCall() {
    _ringTimeoutTimer?.cancel();
    setState(() {
      _state = CallState.connected;
      _callDurationSeconds = 0;
    });
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) {
        setState(() => _callDurationSeconds++);
      }
    });
    toast(context, 'Call connected');
  }

  void _declineCall() {
    _ringTimeoutTimer?.cancel();
    _durationTimer?.cancel();
    setState(() => _state = CallState.declined);

    ChatStore.addCallLog(
      contactName: widget.receiverName,
      role: widget.receiverRole,
      isOutgoing: widget.isOutgoing,
      callStatus: 'declined',
      durationText: '00:00',
      avatar: widget.receiverAvatar,
    );

    toast(context, 'Call declined');
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) Navigator.pop(context);
    });
  }

  void _endCall() {
    _ringTimeoutTimer?.cancel();
    _durationTimer?.cancel();
    setState(() => _state = CallState.ended);

    final durStr = _formatDuration(_callDurationSeconds);

    ChatStore.addCallLog(
      contactName: widget.receiverName,
      role: widget.receiverRole,
      isOutgoing: widget.isOutgoing,
      callStatus: _callDurationSeconds > 0 ? 'connected' : 'no_answer',
      durationText: durStr,
      avatar: widget.receiverAvatar,
    );

    toast(context, 'Call ended ($durStr)');
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _ringTimeoutTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  String _formatDuration(int totalSecs) {
    final mins = (totalSecs ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSecs % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    // Single Receiver / contact person display rule
    final displayName = widget.isOutgoing ? widget.receiverName : widget.callerName;
    final displayRole = widget.isOutgoing ? widget.receiverRole : widget.callerRole;
    final displayAvatar = widget.isOutgoing ? widget.receiverAvatar : widget.callerAvatar;

    final statusText = switch (_state) {
      CallState.calling => 'Calling ${widget.receiverName}…',
      CallState.ringing => widget.isOutgoing ? 'Ringing…' : 'Incoming Call from ${widget.callerName}',
      CallState.connected => 'Connected · ${_formatDuration(_callDurationSeconds)}',
      CallState.declined => 'Call Declined',
      CallState.missed => 'Missed Call',
      CallState.ended => 'Call Ended · ${_formatDuration(_callDurationSeconds)}',
    };

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1B4B), Color(0xFF0F172A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.o(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lock_rounded, color: Colors.white70, size: 13),
                          SizedBox(width: 6),
                          Text(
                            'VoIP Encrypted',
                            style: TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70),
                      onPressed: _endCall,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Single Receiver Avatar Display with Pulsing Rings
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, child) => Container(
                  padding: EdgeInsets.all(12 + _pulseCtrl.value * 12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.violet.o(0.20 - _pulseCtrl.value * 0.1),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                    child: InitialsAvatar(
                      displayName,
                      size: 110,
                      imageUrl: displayAvatar,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Name & Role of Receiver
              Text(
                displayName,
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5),
              ),
              const SizedBox(height: 6),
              Text(
                displayRole,
                style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 14),

              // Status Indicator Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: switch (_state) {
                    CallState.connected => AppColors.success.o(0.2),
                    CallState.declined || CallState.missed => AppColors.danger.o(0.2),
                    _ => Colors.white.o(0.15),
                  },
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: switch (_state) {
                      CallState.connected => AppColors.success,
                      CallState.declined || CallState.missed => AppColors.danger,
                      _ => Colors.white,
                    },
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),

              const Spacer(),



              // Standard Normal Call Control Buttons
              if (_state == CallState.connected || widget.isOutgoing) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Row 1: Mute, Video, Speaker
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _callControlButton(
                            icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                            label: _isMuted ? 'Muted' : 'Mute',
                            active: _isMuted,
                            onTap: () {
                              setState(() => _isMuted = !_isMuted);
                              toast(context, _isMuted ? 'Microphone muted 🔇' : 'Microphone unmuted 🎙️');
                            },
                          ),
                          _callControlButton(
                            icon: _isVideoOn ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                            label: _isVideoOn ? 'Video On' : 'Video Off',
                            active: _isVideoOn,
                            onTap: () {
                              setState(() => _isVideoOn = !_isVideoOn);
                              toast(context, _isVideoOn ? 'Video camera enabled 📹' : 'Video camera disabled 📷');
                            },
                          ),
                          _callControlButton(
                            icon: _isSpeaker ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                            label: _isSpeaker ? 'Speaker' : 'Earpiece',
                            active: _isSpeaker,
                            onTap: () {
                              setState(() => _isSpeaker = !_isSpeaker);
                              toast(context, _isSpeaker ? 'Switched to Speakerphone 🔊' : 'Switched to Earpiece 📱');
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // Prominent Bottom Center Red End / Cancel Call Button
                      Center(
                        child: GestureDetector(
                          onTap: _endCall,
                          child: Column(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.danger,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.danger,
                                      blurRadius: 24,
                                      offset: Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 34),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _state == CallState.connected ? 'End Call' : 'Cancel Call',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Receiver Incoming Call Controls (Decline [Red] & Accept [Green])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Decline Button
                      Column(
                        children: [
                          GestureDetector(
                            onTap: _declineCall,
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.danger,
                                boxShadow: [BoxShadow(color: AppColors.danger, blurRadius: 24, offset: Offset(0, 8))],
                              ),
                              child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 34),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text('Decline', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                        ],
                      ),

                      // Accept Button
                      Column(
                        children: [
                          GestureDetector(
                            onTap: _acceptCall,
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.success,
                                boxShadow: [BoxShadow(color: AppColors.success, blurRadius: 24, offset: Offset(0, 8))],
                              ),
                              child: const Icon(Icons.call_rounded, color: Colors.white, size: 34),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text('Accept', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _callControlButton({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? Colors.white : Colors.white.o(0.18),
            ),
            child: Icon(icon, color: active ? AppColors.violet : Colors.white, size: 24),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(color: active ? Colors.white : Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }


}

class ChatMessage {
  ChatMessage({
    required this.me,
    required this.time,
    this.type = 'text',
    this.text,
    this.audioDurationSecs = 4,
    this.callDuration = '2 min',
    this.isMissedCall = false,
    this.isDeclinedCall = false,
    this.isPlaying = false,
  });

  final bool me;
  final String time;
  final String type; // 'text', 'voice', 'call'
  final String? text;
  final int audioDurationSecs;
  final String callDuration;
  final bool isMissedCall;
  final bool isDeclinedCall;
  bool isPlaying;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  late final List<ChatMessage> _messages = [
    ChatMessage(type: 'text', me: false, text: 'Assalam o Alaikum! How can I help you?', time: '7:12 PM'),
    ChatMessage(type: 'text', me: true, text: 'I need this done today if possible.', time: '7:14 PM'),
    ChatMessage(type: 'voice', me: false, audioDurationSecs: 4, time: '7:15 PM'),
    ChatMessage(type: 'voice', me: false, audioDurationSecs: 3, time: '7:15 PM'),
    ChatMessage(type: 'text', me: false, text: 'Sure. I can come around 5 PM. Please share your location.', time: '7:16 PM'),
    ChatMessage(type: 'call', me: false, callDuration: '2 min', time: '7:22 PM'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final t = _controller.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(
        type: 'text',
        me: true,
        text: t,
        time: '7:25 PM',
      ));
      _controller.clear();
    });
  }

  void _recordVoiceNote() {
    setState(() {
      _messages.add(ChatMessage(
        type: 'voice',
        me: true,
        audioDurationSecs: 5,
        time: '7:26 PM',
      ));
    });
    toast(context, 'Voice note sent (0:05) 🎙️');
  }

  @override
  Widget build(BuildContext context) {
    final name = routeArgs<String>(context) ?? 'Bilal Hussain';
    final provider = Mock.providers.firstWhere((p) => p.name == name, orElse: () => Mock.providers.first);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, Routes.providerDetails, arguments: provider);
          },
          child: Row(
            children: [
              InitialsAvatar(name, size: 38, imageUrl: provider.imageUrl),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            style: AppText.title.copyWith(fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.body),
                      ],
                    ),
                    const Text(
                      'Online · Tap to view profile',
                      style: TextStyle(color: AppColors.success, fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                Routes.call,
                arguments: CallArgs(
                  callerName: Session.name,
                  callerRole: Session.role == UserRole.provider ? 'Service Provider' : 'Customer',
                  callerAvatar: Session.imageUrl,
                  receiverName: name,
                  receiverRole: provider.skill,
                  receiverAvatar: provider.imageUrl,
                  isOutgoing: true,
                ),
              );
            },
            icon: const Icon(Icons.call_rounded, color: AppColors.violet),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[_messages.length - 1 - i];
                return _buildMessageBubble(m, provider);
              },
            ),
          ),

          // Chat Input Bar with Mic Voice Note button on the right side
          Container(
            padding: EdgeInsets.fromLTRB(14, 10, 14, 10 + MediaQuery.of(context).padding.bottom),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'Type a message…',
                      contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Voice Note button on right side
                GestureDetector(
                  onTap: _recordVoiceNote,
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.violet.o(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mic_rounded, color: AppColors.violet, size: 22),
                  ),
                ),
                const SizedBox(width: 8),

                // Send button
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage m, ServiceProvider provider) {
    // 1. Voice Call Log Bubble
    if (m.type == 'call') {
      return Align(
        alignment: m.me ? Alignment.centerRight : Alignment.centerLeft,
        child: GestureDetector(
          onTap: () {
            Navigator.pushNamed(
              context,
              Routes.call,
              arguments: CallArgs(
                callerName: Session.name,
                callerRole: Session.role == UserRole.provider ? 'Service Provider' : 'Customer',
                callerAvatar: Session.imageUrl,
                receiverName: provider.name,
                receiverRole: provider.skill,
                receiverAvatar: provider.imageUrl,
                isOutgoing: true,
              ),
            );
          },
          child: Container(
            constraints: const BoxConstraints(maxWidth: 240),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: m.isMissedCall ? AppColors.danger.o(0.12) : AppColors.violet.o(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    m.isMissedCall ? Icons.phone_missed_rounded : Icons.call_rounded,
                    color: m.isMissedCall ? AppColors.danger : AppColors.violet,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.isMissedCall ? 'Missed voice call' : 'Voice call',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.ink),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(m.callDuration, style: AppText.caption),
                          Text(m.time, style: AppText.caption),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 2. Voice Note Audio Message Bubble (Matching Screenshot 2)
    if (m.type == 'voice') {
      return Align(
        alignment: m.me ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF233227),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.o(0.1),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  InitialsAvatar(provider.name, size: 42, imageUrl: provider.imageUrl),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.mic_rounded, size: 10, color: Color(0xFF10B981)),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),

              GestureDetector(
                onTap: () {
                  setState(() => m.isPlaying = !m.isPlaying);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    m.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: const Color(0xFF10B981),
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (int b = 0; b < 18; b++)
                          Container(
                            width: 3,
                            height: 6.0 + ((b * 7) % 18).toDouble(),
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color: m.isPlaying && b < 8 ? const Color(0xFF10B981) : Colors.white70,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('0:0${m.audioDurationSecs}', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                        Row(
                          children: [
                            Text(m.time, style: const TextStyle(color: Colors.white60, fontSize: 10.5)),
                            const SizedBox(width: 3),
                            const Icon(Icons.done_all_rounded, color: Color(0xFF10B981), size: 13),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Regular Text Message Bubble
    return Align(
      alignment: m.me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          gradient: m.me ? AppColors.primaryGradient : null,
          color: m.me ? null : Colors.white,
          border: m.me ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(m.me ? 18 : 4),
            bottomRight: Radius.circular(m.me ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(m.text ?? '', style: TextStyle(color: m.me ? Colors.white : AppColors.ink, height: 1.35)),
            const SizedBox(height: 3),
            Text(
              m.time,
              style: TextStyle(
                color: m.me ? Colors.white.o(0.75) : AppColors.body,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final list = NotificationStore.notifications;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: list.isEmpty
          ? Center(
              child: Text(
                'No notifications yet.',
                style: AppText.body,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: list.length,
              itemBuilder: (ctx, i) {
                final n = list[i];
                return AppCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  onTap: () {
                    if (n.bookingId != null) {
                      final booking = BookingStore.findById(n.bookingId!);
                      if (booking != null) {
                        if (booking.status == BookingStatus.accepted && Session.role == UserRole.customer) {
                          Navigator.pushNamed(context, Routes.acceptedBooking, arguments: booking);
                        } else {
                          Navigator.pushNamed(context, Routes.client);
                        }
                      }
                    }
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: n.color.o(0.12), shape: BoxShape.circle),
                        child: Icon(n.icon, color: n.color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(n.title, style: AppText.title)),
                                Text(n.time, style: AppText.caption),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(n.body, style: AppText.body.copyWith(fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════
// 8. MAP SCREEN & TAB (UPDATED LOCATION SELECTION)
// ════════════════════════════════════════════════════════════════════

class MapLocationPreset {
  const MapLocationPreset({
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.x,
    required this.y,
  });

  final String name;
  final String address;
  final double lat;
  final double lng;
  final double x;
  final double y;
}

class MapScreen extends StatelessWidget {
  const MapScreen({super.key, required this.isProvider});
  final bool isProvider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isProvider ? 'Select Service Work Location' : 'Select Service Location'),
        leading: const BackButton(),
      ),
      body: MapTab(isProvider: isProvider),
    );
  }
}

class MapTab extends StatefulWidget {
  const MapTab({super.key, required this.isProvider});
  final bool isProvider;

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  String _mapStyle = 'Standard'; // Standard, Satellite, Dark
  double _zoomLevel = 1.0;
  final TextEditingController _searchCtrl = TextEditingController();

  late double _pinX;
  late double _pinY;
  late String _address;
  late double _lat;
  late double _lng;
  late String _areaName;
  late double _coverageRadiusKm;

  int? _selectedProviderIndex;
  List<MapLocationPreset> _searchResults = [];
  bool _isSearching = false;

  static const List<MapLocationPreset> _presets = [
    MapLocationPreset(
      name: 'Saddar, Rawalpindi',
      address: 'Mall Road, Saddar, Rawalpindi, Pakistan',
      lat: 33.5973,
      lng: 73.0479,
      x: 0.50,
      y: 0.50,
    ),
    MapLocationPreset(
      name: 'F-10 Markaz, Islamabad',
      address: 'F-10 Markaz, Sector F-10, Islamabad, Pakistan',
      lat: 33.6938,
      lng: 73.0142,
      x: 0.28,
      y: 0.22,
    ),
    MapLocationPreset(
      name: 'G-11 Markaz, Islamabad',
      address: 'G-11 Markaz, Sector G-11, Islamabad, Pakistan',
      lat: 33.6789,
      lng: 72.9981,
      x: 0.20,
      y: 0.35,
    ),
    MapLocationPreset(
      name: 'I-8 Markaz, Islamabad',
      address: 'I-8 Markaz, Sector I-8, Islamabad, Pakistan',
      lat: 33.6681,
      lng: 73.0762,
      x: 0.65,
      y: 0.38,
    ),
    MapLocationPreset(
      name: 'Bahria Town, Rawalpindi',
      address: 'Civic Center, Bahria Town Phase 4, Rawalpindi, Pakistan',
      lat: 33.5221,
      lng: 73.0984,
      x: 0.72,
      y: 0.75,
    ),
    MapLocationPreset(
      name: 'Commercial Market, Rawalpindi',
      address: 'Commercial Market, Satellite Town, Rawalpindi, Pakistan',
      lat: 33.6322,
      lng: 73.0722,
      x: 0.62,
      y: 0.52,
    ),
    MapLocationPreset(
      name: 'Westridge, Rawalpindi',
      address: 'Peshawar Road, Westridge 1, Rawalpindi, Pakistan',
      lat: 33.6012,
      lng: 73.0211,
      x: 0.32,
      y: 0.62,
    ),
    MapLocationPreset(
      name: 'Blue Area, Islamabad',
      address: 'Jinnah Avenue, Blue Area, Islamabad, Pakistan',
      lat: 33.7121,
      lng: 73.0589,
      x: 0.52,
      y: 0.18,
    ),
  ];

  static final List<Map<String, dynamic>> _nearbyProviderPins = [
    {
      'id': 0,
      'dx': -0.12,
      'dy': -0.10,
      'provider': Mock.providers[0],
      'icon': Icons.electrical_services_rounded,
    },
    {
      'id': 1,
      'dx': 0.14,
      'dy': -0.16,
      'provider': Mock.providers[1],
      'icon': Icons.plumbing_rounded,
    },
    {
      'id': 2,
      'dx': -0.18,
      'dy': 0.12,
      'provider': Mock.providers[2],
      'icon': Icons.ac_unit_rounded,
    },
    {
      'id': 3,
      'dx': 0.16,
      'dy': 0.15,
      'provider': Mock.providers[3],
      'icon': Icons.cleaning_services_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    // Load previously saved location from Session / Firestore
    final saved = Session.getSavedLocation(isProvider: widget.isProvider);
    _address = saved.address;
    _lat = saved.latitude;
    _lng = saved.longitude;
    _areaName = saved.areaName;
    _coverageRadiusKm = saved.coverageRadiusKm;

    // Estimate initial normalized X, Y
    final preset = _findClosestPreset(_lat, _lng);
    _pinX = preset.x;
    _pinY = preset.y;
    _searchCtrl.text = _areaName;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  MapLocationPreset _findClosestPreset(double lat, double lng) {
    MapLocationPreset closest = _presets.first;
    double minDistance = double.infinity;
    for (final p in _presets) {
      final d = (p.lat - lat) * (p.lat - lat) + (p.lng - lng) * (p.lng - lng);
      if (d < minDistance) {
        minDistance = d;
        closest = p;
      }
    }
    return closest;
  }

  void _onMapTapped(TapUpDetails details, double width, double height) {
    FocusScope.of(context).unfocus();
    setState(() {
      _isSearching = false;
      _pinX = (details.localPosition.dx / width).clamp(0.08, 0.92);
      _pinY = (details.localPosition.dy / height).clamp(0.08, 0.92);

      _lat = (33.72 - (_pinY * 0.22)).clamp(33.40, 33.80);
      _lng = (72.95 + (_pinX * 0.20)).clamp(72.80, 73.20);

      final closest = _findClosestPreset(_lat, _lng);
      _areaName = closest.name;
      _address = '${closest.address} (Near ${_lat.toStringAsFixed(4)}° N, ${_lng.toStringAsFixed(4)}° E)';
      _searchCtrl.text = _areaName;
      _selectedProviderIndex = null;
    });
  }

  void _selectPreset(MapLocationPreset preset) {
    FocusScope.of(context).unfocus();
    setState(() {
      _pinX = preset.x;
      _pinY = preset.y;
      _lat = preset.lat;
      _lng = preset.lng;
      _areaName = preset.name;
      _address = preset.address;
      _searchCtrl.text = preset.name;
      _isSearching = false;
      _selectedProviderIndex = null;
    });
    toast(context, 'Location set to ${preset.name}');
  }

  void _useCurrentLocation() {
    FocusScope.of(context).unfocus();
    final current = _presets[0]; // Saddar, Rawalpindi
    setState(() {
      _pinX = current.x;
      _pinY = current.y;
      _lat = current.lat;
      _lng = current.lng;
      _areaName = '${current.name} (GPS)';
      _address = '${current.address} · Current GPS Location';
      _searchCtrl.text = _areaName;
      _isSearching = false;
      _zoomLevel = 1.0;
      _selectedProviderIndex = null;
    });
    toast(context, 'Centered to current GPS location (${current.name})');
  }

  void _confirmLocation() {
    final location = LocationData(
      address: _address,
      latitude: _lat,
      longitude: _lng,
      coverageRadiusKm: _coverageRadiusKm,
      areaName: _areaName,
    );

    // Save location to Cloud Firestore / Session
    Session.saveLocationToFirestore(
      isProvider: widget.isProvider,
      location: location,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.success.o(0.12), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 40),
            ),
            const SizedBox(height: 14),
            Text(
              widget.isProvider ? 'Service Location Saved!' : 'Service Location Confirmed!',
              style: AppText.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              _address,
              style: AppText.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Coordinates: ${_lat.toStringAsFixed(4)}° N, ${_lng.toStringAsFixed(4)}° E${widget.isProvider ? ' · Coverage: ${_coverageRadiusKm.toInt()} km' : ''}',
              style: AppText.caption,
            ),
            const SizedBox(height: 22),
            GradientButton(
              label: 'Done',
              onPressed: () {
                Navigator.pop(ctx);
                toast(
                  context,
                  widget.isProvider
                      ? 'Work area updated in Firebase profile!'
                      : 'Location saved! Ready for service booking.',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _cycleMapStyle() {
    final styles = ['Standard', 'Satellite', 'Dark'];
    final nextIndex = (styles.indexOf(_mapStyle) + 1) % styles.length;
    setState(() => _mapStyle = styles[nextIndex]);
    toast(context, 'Map view: ${styles[nextIndex]}');
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          children: [
            // Map Canvas & Tap Gesture Detector
            Positioned.fill(
              child: GestureDetector(
                onTapUp: (details) => _onMapTapped(details, w, h),
                child: Transform.scale(
                  scale: _zoomLevel,
                  child: CustomPaint(
                    painter: _MapCanvasPainter(
                      mapStyle: _mapStyle,
                      pinX: _pinX,
                      pinY: _pinY,
                      showCoverageCircle: widget.isProvider,
                      coverageRadiusKm: _coverageRadiusKm,
                    ),
                    child: Container(),
                  ),
                ),
              ),
            ),

            // Map Pins Overlay
            Positioned.fill(
              child: Stack(
                children: [
                  // Selected Target Location Pin
                  Positioned(
                    left: w * _pinX - 22,
                    top: h * _pinY - 44,
                    child: Tooltip(
                      message: widget.isProvider ? 'Your Work Location' : 'Selected Service Location',
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(color: AppColors.violet.o(0.4), blurRadius: 14, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(widget.isProvider ? Icons.storefront_rounded : Icons.location_on_rounded, color: Colors.white, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  _areaName,
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down_rounded, color: AppColors.violet, size: 28),
                        ],
                      ),
                    ),
                  ),

                  // Nearby Available Providers (CUSTOMER SIDE ONLY)
                  if (!widget.isProvider)
                    for (final p in _nearbyProviderPins) ...[
                      Positioned(
                        left: (w * _pinX + (p['dx'] as double) * w).clamp(20.0, w - 80.0),
                        top: (h * _pinY + (p['dy'] as double) * h).clamp(80.0, h - 220.0),
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _selectedProviderIndex = p['id'] as int);
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _selectedProviderIndex == p['id'] ? AppColors.violet : AppColors.ink,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [BoxShadow(color: Colors.black.o(0.2), blurRadius: 6)],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(p['icon'] as IconData, color: Colors.white, size: 12),
                                    const SizedBox(width: 4),
                                    Text(
                                      'PKR ${(p['provider'] as ServiceProvider).price}',
                                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.arrow_drop_down_rounded, color: _selectedProviderIndex == p['id'] ? AppColors.violet : AppColors.ink, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                ],
              ),
            ),

            // Top Search Bar & Auto-Suggestions
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.o(0.12), blurRadius: 18, offset: const Offset(0, 6))],
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (q) {
                        setState(() {
                          _isSearching = q.trim().isNotEmpty;
                          _searchResults = _presets.where((p) => p.name.toLowerCase().contains(q.toLowerCase()) || p.address.toLowerCase().contains(q.toLowerCase())).toList();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: widget.isProvider ? 'Search work area or address...' : 'Search service location or address...',
                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.violet),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_searchCtrl.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 20, color: AppColors.body),
                                onPressed: () {
                                  setState(() {
                                    _searchCtrl.clear();
                                    _isSearching = false;
                                  });
                                },
                              ),
                            IconButton(
                              icon: Icon(Icons.layers_rounded, color: _mapStyle != 'Standard' ? AppColors.violet : AppColors.body),
                              onPressed: _cycleMapStyle,
                              tooltip: 'Toggle map style',
                            ),
                          ],
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),

                  // Search Suggestions Dropdown
                  if (_isSearching)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      constraints: const BoxConstraints(maxHeight: 220),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.o(0.15), blurRadius: 16, offset: const Offset(0, 6))],
                      ),
                      child: ListView(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shrinkWrap: true,
                        children: [
                          if (_searchResults.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No location found. Tap on map to set custom pin.', style: TextStyle(color: AppColors.body, fontSize: 13)),
                            ),
                          for (final preset in _searchResults)
                            ListTile(
                              dense: true,
                              leading: const Icon(Icons.location_on_outlined, color: AppColors.violet),
                              title: Text(preset.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                              subtitle: Text(preset.address, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                              onTap: () => _selectPreset(preset),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // FAB Controls (Zoom In/Out + Current Location)
            Positioned(
              right: 16,
              bottom: _selectedProviderIndex != null ? 240 : 210,
              child: Column(
                children: [
                  _mapFab(Icons.add_rounded, () => setState(() => _zoomLevel = (_zoomLevel + 0.2).clamp(0.8, 2.0))),
                  const SizedBox(height: 8),
                  _mapFab(Icons.remove_rounded, () => setState(() => _zoomLevel = (_zoomLevel - 0.2).clamp(0.8, 2.0))),
                  const SizedBox(height: 8),
                  _mapFab(Icons.my_location_rounded, _useCurrentLocation, color: AppColors.violet, iconColor: Colors.white),
                ],
              ),
            ),

            // Selected Provider Detail Card (CUSTOMER SIDE ONLY)
            if (_selectedProviderIndex != null && !widget.isProvider)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: _buildNearbyProviderCard(_nearbyProviderPins.firstWhere((p) => p['id'] == _selectedProviderIndex)['provider'] as ServiceProvider),
              ),

            // Bottom Location Confirmation Card
            if (_selectedProviderIndex == null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: AppCard(
                  padding: const EdgeInsets.all(16),
                  radius: 24,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.violet.o(0.12), shape: BoxShape.circle),
                            child: Icon(widget.isProvider ? Icons.work_outline_rounded : Icons.location_on_rounded, color: AppColors.violet, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.isProvider ? 'Work Location' : 'Service Location',
                                  style: AppText.caption,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _areaName,
                                  style: AppText.title.copyWith(fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.my_location_rounded, color: AppColors.violet, size: 20),
                            onPressed: _useCurrentLocation,
                            tooltip: 'Use My Current Location',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_address, style: AppText.body.copyWith(fontSize: 12.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(
                        'Coordinates: ${_lat.toStringAsFixed(4)}° N, ${_lng.toStringAsFixed(4)}° E',
                        style: AppText.caption.copyWith(fontSize: 11),
                      ),

                      // Provider Coverage Area Selector
                      if (widget.isProvider) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text('Coverage Area Radius:', style: AppText.caption.copyWith(fontWeight: FontWeight.w700)),
                            const Spacer(),
                            Text('${_coverageRadiusKm.toInt()} km', style: const TextStyle(color: AppColors.violet, fontWeight: FontWeight.w800, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final r in [3.0, 5.0, 8.0, 12.0, 20.0])
                              ChoiceChip(
                                label: Text('${r.toInt()} km'),
                                selected: _coverageRadiusKm == r,
                                selectedColor: AppColors.violet,
                                labelStyle: TextStyle(
                                  color: _coverageRadiusKm == r ? Colors.white : AppColors.ink,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                                backgroundColor: AppColors.border.o(0.3),
                                side: BorderSide.none,
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                onSelected: (_) => setState(() => _coverageRadiusKm = r),
                              ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 14),
                      GradientButton(
                        label: widget.isProvider ? 'Confirm Work Location' : 'Confirm Service Location',
                        height: 46,
                        onPressed: _confirmLocation,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _mapFab(IconData icon, VoidCallback onTap, {Color color = Colors.white, Color iconColor = AppColors.ink}) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black.o(0.15), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: IconButton(
        icon: Icon(icon, color: iconColor, size: 20),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildNearbyProviderCard(ServiceProvider p) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      radius: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.violet.o(0.15),
                child: Text(p.name[0], style: const TextStyle(color: AppColors.violet, fontWeight: FontWeight.w800, fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(p.name, style: AppText.title.copyWith(fontSize: 16))),
                        if (p.verified) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified_rounded, color: AppColors.violet, size: 16)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('${p.skill} · ${p.area}', style: AppText.caption),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.body),
                onPressed: () => setState(() => _selectedProviderIndex = null),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              RatingRow(p.rating, p.reviews),
              const SizedBox(width: 14),
              const Icon(Icons.near_me_rounded, size: 13, color: AppColors.body),
              const SizedBox(width: 4),
              Text('${p.distanceKm} km away', style: AppText.caption),
              const Spacer(),
              Text('PKR ${_fmt(p.price)}', style: const TextStyle(color: AppColors.violet, fontWeight: FontWeight.w800, fontSize: 17)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SoftButton(
                  label: 'Message',
                  icon: Icons.chat_bubble_outline_rounded,
                  height: 44,
                  onPressed: () => Navigator.pushNamed(context, Routes.chat, arguments: p.name),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GradientButton(
                  label: 'Book Now',
                  height: 44,
                  onPressed: () => Navigator.pushNamed(context, Routes.book, arguments: p),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapCanvasPainter extends CustomPainter {
  _MapCanvasPainter({
    required this.mapStyle,
    required this.pinX,
    required this.pinY,
    required this.showCoverageCircle,
    required this.coverageRadiusKm,
  });

  final String mapStyle;
  final double pinX;
  final double pinY;
  final bool showCoverageCircle;
  final double coverageRadiusKm;

  @override
  void paint(Canvas canvas, Size size) {
    final isDark = mapStyle == 'Dark';
    final isSat = mapStyle == 'Satellite';

    final bgPaint = Paint()
      ..color = isSat
          ? const Color(0xFF1E293B)
          : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final parkPaint = Paint()
      ..color = isSat
          ? const Color(0xFF14532D)
          : (isDark ? const Color(0xFF132A21) : const Color(0xFFDCFCE7));

    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.08, size.height * 0.12, size.width * 0.26, size.height * 0.22), const Radius.circular(24)), parkPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.62, size.height * 0.58, size.width * 0.32, size.height * 0.26), const Radius.circular(28)), parkPaint);

    final waterPaint = Paint()
      ..color = isSat
          ? const Color(0xFF0284C7)
          : (isDark ? const Color(0xFF1E3A8A) : const Color(0xFFBAE6FD))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round;

    final river = Path()
      ..moveTo(0, size.height * 0.28)
      ..cubicTo(size.width * 0.35, size.height * 0.22, size.width * 0.45, size.height * 0.52, size.width * 0.72, size.height * 0.48)
      ..quadraticBezierTo(size.width * 0.92, size.height * 0.44, size.width, size.height * 0.70);
    canvas.drawPath(river, waterPaint);

    final roadBorder = Paint()
      ..color = isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final roadSurface = Paint()
      ..color = isSat
          ? const Color(0xFF475569)
          : (isDark ? const Color(0xFF334155) : Colors.white)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final mainRoads = [
      Path()..moveTo(size.width * 0.48, 0)..lineTo(size.width * 0.48, size.height),
      Path()..moveTo(0, size.height * 0.48)..lineTo(size.width, size.height * 0.48),
      Path()..moveTo(0, size.height * 0.82)..lineTo(size.width, size.height * 0.18),
    ];

    for (final r in mainRoads) {
      canvas.drawPath(r, roadBorder);
      canvas.drawPath(r, roadSurface);
    }

    final streetPaint = Paint()
      ..color = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    for (double i = 0.15; i < 1.0; i += 0.18) {
      canvas.drawLine(Offset(size.width * i, 0), Offset(size.width * i, size.height), streetPaint);
      canvas.drawLine(Offset(0, size.height * i), Offset(size.width, size.height * i), streetPaint);
    }

    // Draw Work Coverage Radius Circle (PROVIDER SIDE)
    final pinOffset = Offset(size.width * pinX, size.height * pinY);
    if (showCoverageCircle) {
      final radius = (coverageRadiusKm * 12.0).clamp(36.0, size.width * 0.45);

      final coverageFill = Paint()
        ..color = const Color(0xFF6366F1).o(0.12)
        ..style = PaintingStyle.fill;

      final coverageStroke = Paint()
        ..color = const Color(0xFF6366F1).o(0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;

      canvas.drawCircle(pinOffset, radius, coverageFill);
      canvas.drawCircle(pinOffset, radius, coverageStroke);
    }

    // Target Pulse Ring
    final pulsePaint = Paint()
      ..color = const Color(0xFF6366F1).o(0.20)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pinOffset, 20, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant _MapCanvasPainter oldDelegate) {
    return oldDelegate.mapStyle != mapStyle ||
        oldDelegate.pinX != pinX ||
        oldDelegate.pinY != pinY ||
        oldDelegate.showCoverageCircle != showCoverageCircle ||
        oldDelegate.coverageRadiusKm != coverageRadiusKm;
  }
}

// ════════════════════════════════════════════════════════════════════
// 9. ROZGAR ADMIN & OPERATIONS WEB PORTAL (/admin/dashboard)
// ════════════════════════════════════════════════════════════════════

class AdminColors {
  // Left Navigation Sidebar — Deep Charcoal / Dark Navy (#0F172A)
  static const sidebarBg = Color(0xFF0F172A);       // Deep Charcoal Navy
  static const sidebarActive = Color(0xFF2563EB);   // Electric Blue Highlight
  static const sidebarActiveBg = Color(0xFF1E293B); // Highlight Active Background
  static const sidebarBorder = Color(0xFF1E293B);   // Sidebar Border

  // Main Content Area — Light Gray & White Theme
  static const mainBg = Color(0xFFF8FAFC);          // Off-White Dashboard Background
  static const headerBg = Color(0xFFFFFFFF);        // Pure White Top Bar
  static const cardBg = Color(0xFFFFFFFF);          // Pure White Cards
  static const innerBg = Color(0xFFF1F5F9);         // Subtle Inner Fill
  static const border = Color(0xFFE2E8F0);          // Subtle Light Gray Border

  // Typography Colors
  static const textDark = Color(0xFF0F172A);        // Near-Black Slate Headings
  static const textMuted = Color(0xFF64748B);       // Muted Secondary Text

  // Accent Colors
  static const primaryGreen = Color(0xFF16A34A);    // Rozgar Primary Green (#16A34A)
  static const primaryBlue = Color(0xFF2563EB);     // Accent Electric Blue
  static const coralRed = Color(0xFFEF4444);        // Dispute / Alert Red
  static const yellowGold = Color(0xFFF59E0B);      // Warning Gold
  static const vividPurple = Color(0xFF8B5CF6);     // Accent Purple
  static const darkBg = Color(0xFF0F172A);
}

TextStyle adminFont({
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? height,
}) {
  return TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: const ['Roboto', 'Arial', 'sans-serif'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
  );
}

// ════════════════════════════════════════════════════════════════════
// CUSTOM PAINTERS FOR DASHBOARD CHARTS & SPARKELINES (IMAGE 1 REF)
// ════════════════════════════════════════════════════════════════════

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.color, required this.dataPoints});
  final Color color;
  final List<double> dataPoints;

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;
    final path = Path();
    final stepX = size.width / (dataPoints.length - 1);
    final minVal = dataPoints.reduce(math.min);
    final maxVal = dataPoints.reduce(math.max);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final points = <Offset>[];
    for (int i = 0; i < dataPoints.length; i++) {
      final x = i * stepX;
      final normalizedY = (dataPoints[i] - minVal) / range;
      final y = size.height - (normalizedY * (size.height - 8)) - 4;
      points.add(Offset(x, y));
    }

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final c1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final c2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p1.dx, p1.dy);
    }

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RevenueChartPainter extends CustomPainter {
  _RevenueChartPainter({required this.accentColor});
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1.0;

    for (int i = 0; i <= 3; i++) {
      final y = (size.height - 24) * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = [
      Offset(0, size.height * 0.72),
      Offset(size.width * 0.16, size.height * 0.58),
      Offset(size.width * 0.32, size.height * 0.38),
      Offset(size.width * 0.48, size.height * 0.62),
      Offset(size.width * 0.64, size.height * 0.18), // Peak Point
      Offset(size.width * 0.80, size.height * 0.42),
      Offset(size.width, size.height * 0.22),
    ];

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final c1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final c2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height - 24)
      ..lineTo(0, size.height - 24)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accentColor.o(0.30),
          accentColor.o(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final peakPoint = points[4];
    final outerDotPaint = Paint()..color = accentColor.o(0.25);
    canvas.drawCircle(peakPoint, 10, outerDotPaint);

    final innerDotPaint = Paint()..color = accentColor;
    canvas.drawCircle(peakPoint, 5, innerDotPaint);

    final centerDotWhite = Paint()..color = Colors.white;
    canvas.drawCircle(peakPoint, 2.5, centerDotWhite);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CategoryDonutPainter extends CustomPainter {
  _CategoryDonutPainter({required this.segments});
  final List<(double, Color)> segments;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    const strokeWidth = 22.0;

    double startAngle = -math.pi / 2;
    final total = segments.fold<double>(0, (sum, s) => sum + s.$1);

    for (final seg in segments) {
      final sweepAngle = (seg.$1 / total) * (2 * math.pi) - 0.05;
      final paint = Paint()
        ..color = seg.$2
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle + 0.05;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AdminWebPortalScreen extends StatefulWidget {
  const AdminWebPortalScreen({super.key});

  @override
  State<AdminWebPortalScreen> createState() => _AdminWebPortalScreenState();
}

class _AdminWebPortalScreenState extends State<AdminWebPortalScreen> {
  int _selectedTab = 0; // 0: Overview, 1: Verifications, 2: Bookings, 3: Escrow & Payouts, 4: Reports, 5: Settings

  @override
  void initState() {
    super.initState();
    if (!Session.isAdminLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        toast(context, '🔒 Admin session required. Please log in.');
        Navigator.pushReplacementNamed(context, Routes.adminLogin);
      });
    }
  }

  static const List<(IconData, String)> _sidebarItems = [
    (Icons.dashboard_rounded, 'Dashboard & Analytics'),
    (Icons.badge_rounded, 'Providers & CNIC Verifications'),
    (Icons.assignment_rounded, 'Live Job Bookings'),
    (Icons.account_balance_wallet_rounded, 'Escrow & Payouts'),
    (Icons.report_problem_rounded, 'Complaints & Reports'),
    (Icons.tune_rounded, 'Platform Settings'),
  ];

  static final List<Map<String, dynamic>> _mockBookings = [
    {
      'id': 'RZG-9021',
      'client': 'Sana Iqbal',
      'provider': 'Bilal Hussain',
      'service': 'AC Master Servicing',
      'category': 'AC Repair',
      'amount': 3500,
      'status': 'Active',
      'date': '10 Mins ago',
      'location': 'F-10, Islamabad',
    },
    {
      'id': 'RZG-9020',
      'client': 'Kamran Shah',
      'provider': 'Tariq Mehmood',
      'service': 'Main DB Switchboard Repair',
      'category': 'Electrical',
      'amount': 2800,
      'status': 'Completed',
      'date': '25 Mins ago',
      'location': 'Saddar, Rawalpindi',
    },
    {
      'id': 'RZG-9019',
      'client': 'Mehwish Khan',
      'provider': 'Zahid Khan',
      'service': 'Instant Geyser Repair',
      'category': 'AC & Geyser',
      'amount': 2200,
      'status': 'Requested',
      'date': '1 Hour ago',
      'location': 'Commercial Market, Rawalpindi',
    },
    {
      'id': 'RZG-9018',
      'client': 'Ali Raza',
      'provider': 'Muhammad Usman',
      'service': 'Full House Water Leakage Check',
      'category': 'Plumbing',
      'amount': 4500,
      'status': 'Active',
      'date': '2 Hours ago',
      'location': 'Bahria Town, Rawalpindi',
    },
  ];

  static final List<Map<String, dynamic>> _pendingVerifications = [
    {
      'name': 'Hamza Rafique',
      'cnic': '37405-1234567-1',
      'skill': 'Electrician & Generator Repair',
      'experience': '6 years',
      'city': 'Rawalpindi',
      'appliedDate': 'Today, 11:20 AM',
      'avatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    },
    {
      'name': 'Rehan Ahmed',
      'cnic': '61101-9876543-3',
      'skill': 'Inverter AC Specialist',
      'experience': '8 years',
      'city': 'Islamabad',
      'appliedDate': 'Yesterday, 4:15 PM',
      'avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
    },
  ];

  static final List<Map<String, dynamic>> _mockReports = [
    {
      'id': 'REP-102',
      'title': 'Pricing Dispute & Overcharge Request',
      'reporter': 'Mehwish Khan',
      'reportedUser': 'Zahid Khan (AC Specialist)',
      'category': 'Billing & Pricing',
      'reason': 'Pricing Dispute / Additional Parts Charge',
      'description': 'Provider requested an extra PKR 1,500 cash payment for geyser thermostat replacement without listing it in the official Rozgar app booking receipt.',
      'bookingId': 'RZG-9019',
      'bookingDetails': 'Instant Geyser Repair · PKR 2,200',
      'date': 'Yesterday, 3:45 PM',
      'status': 'Under Review',
      'attachments': ['Thermostat_Receipt.jpg', 'Chat_Screenshot_01.png', 'Payment_Proof.pdf'],
      'notes': 'Contacted customer regarding proof receipt. Pending provider response.',
    },
    {
      'id': 'REP-101',
      'title': 'Late Arrival & No Pre-Call Notice',
      'reporter': 'Usman Ali',
      'reportedUser': 'Bilal Hussain (Plumber)',
      'category': 'Service Quality',
      'reason': 'Late Arrival / Rescheduled without notice',
      'description': 'Provider arrived 2 hours after scheduled time slot without making a courtesy call or updating status in app.',
      'bookingId': 'RZG-9015',
      'bookingDetails': 'Bathroom Leakage Fix · PKR 1,800',
      'date': '3 Days ago',
      'status': 'Resolved',
      'attachments': ['Call_History.png'],
      'notes': 'Provider cautioned regarding punctuality policy. Client granted PKR 300 apology wallet credit.',
    },
    {
      'id': 'REP-103',
      'title': 'Unfinished Wiring Service',
      'reporter': 'Kamran Shah',
      'reportedUser': 'Tariq Mehmood (Electrician)',
      'category': 'Incomplete Work',
      'reason': 'Main Switchboard Left Unsealed',
      'description': 'Main DB breaker was replaced but switchboard cover plate was left unfastened. Requesting re-visit or partial refund.',
      'bookingId': 'RZG-9020',
      'bookingDetails': 'Main DB Switchboard Repair · PKR 2,800',
      'date': 'Today, 9:15 AM',
      'status': 'Under Review',
      'attachments': ['Switchboard_Photo.jpg'],
      'notes': 'Re-visit scheduled for tomorrow.',
    },
  ];

  void _approveVerification(int index) {
    setState(() {
      final item = _pendingVerifications.removeAt(index);
      toast(context, '✅ Verified ${item['name']} CNIC and skill status!');
    });
  }

  void _handleLogout() {
    Session.logoutAdmin();
    toast(context, '🔒 Admin session logged out.');
    Navigator.pushReplacementNamed(context, Routes.adminLogin);
  }

  Widget _buildSidebarContent({bool isDrawer = false}) {
    return Container(
      width: isDrawer ? 280 : 260,
      color: AdminColors.sidebarBg,
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Logo & Brand Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AdminColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.hub_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rozgar Admin', style: adminFont(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      Text('Operations Portal v1.2', style: adminFont(color: Colors.white.o(0.7), fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 16),

          // Sidebar Nav Items — White text, light icons, active item in bright blue (#2563EB)
          Expanded(
            child: ListView.builder(
              itemCount: _sidebarItems.length,
              itemBuilder: (ctx, i) {
                final item = _sidebarItems[i];
                final isSelected = _selectedTab == i;
                return InkWell(
                  onTap: () {
                    if (isDrawer) {
                      Navigator.pop(ctx);
                    }
                    setState(() => _selectedTab = i);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? AdminColors.sidebarActive.o(0.25) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected ? Border.all(color: AdminColors.sidebarActive, width: 1.5) : null,
                    ),
                    child: Row(
                      children: [
                        Icon(item.$1, color: isSelected ? Colors.white : Colors.white70, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.$2,
                            style: adminFont(
                              color: isSelected ? Colors.white : Colors.white.o(0.8),
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Promo / System Health Box (Image 1 style)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AdminColors.sidebarActiveBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AdminColors.sidebarActive.o(0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shield_rounded, color: AdminColors.primaryGreen, size: 18),
                    const SizedBox(width: 6),
                    Text('Trust & Security', style: adminFont(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Escrow Protection Active · 100% Verified Providers', style: adminFont(color: Colors.white.o(0.7), fontSize: 11, height: 1.3)),
              ],
            ),
          ),

          // Footer Admin Info & Logout
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: AdminColors.primaryGreen,
                  child: Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Session.adminEmail.split('@').first, style: adminFont(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5)),
                      Text('Super Admin', style: adminFont(color: const Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!Session.isAdminLoggedIn) {
      return const Scaffold(
        backgroundColor: AdminColors.mainBg,
        body: Center(child: CircularProgressIndicator(color: AdminColors.primaryGreen)),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 900;

    return Scaffold(
      backgroundColor: AdminColors.mainBg,
      drawer: isDesktop
          ? null
          : Drawer(
              child: _buildSidebarContent(isDrawer: true),
            ),
      body: SafeArea(
        child: Row(
          children: [
            // Left Navigation Sidebar — Fixed on Desktop (width >= 900)
            if (isDesktop) _buildSidebarContent(isDrawer: false),

            // Main Content Area — Light Gray / White Theme
            Expanded(
              child: Column(
                children: [
                  // Top Header Bar (Image 1 reference design)
                  Container(
                    height: 68,
                    padding: EdgeInsets.symmetric(horizontal: screenWidth < 600 ? 12 : 24),
                    decoration: const BoxDecoration(
                      color: AdminColors.headerBg,
                      border: Border(bottom: BorderSide(color: AdminColors.border)),
                    ),
                    child: Row(
                      children: [
                        if (!isDesktop)
                          Builder(
                            builder: (ctx) => IconButton(
                              icon: const Icon(Icons.menu_rounded, color: AdminColors.textDark, size: 24),
                              onPressed: () => Scaffold.of(ctx).openDrawer(),
                              tooltip: 'Open Menu',
                            ),
                          ),
                        Expanded(
                          child: Container(
                            height: 40,
                            constraints: const BoxConstraints(maxWidth: 380),
                            decoration: BoxDecoration(
                              color: AdminColors.innerBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AdminColors.border),
                            ),
                            child: TextField(
                              style: adminFont(color: AdminColors.textDark, fontSize: 13),
                              decoration: InputDecoration(
                                hintText: 'Search bookings, providers, clients...',
                                hintStyle: adminFont(color: AdminColors.textMuted, fontSize: 12.5),
                                prefixIcon: const Icon(Icons.search_rounded, color: AdminColors.textMuted, size: 18),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Date Range Filter Pill (Image 1 ref)
                        if (screenWidth > 700)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: AdminColors.innerBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AdminColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, size: 14, color: AdminColors.textMuted),
                                const SizedBox(width: 8),
                                Text('01 Dec 2024 - 31 Dec 2024', style: adminFont(color: AdminColors.textDark, fontSize: 12, fontWeight: FontWeight.w600)),
                                const SizedBox(width: 4),
                                const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AdminColors.textMuted),
                              ],
                            ),
                          ),
                        if (screenWidth > 700) const SizedBox(width: 12),

                        // Notifications Icon with Dot Badge
                        Stack(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications_outlined, color: AdminColors.textDark, size: 22),
                              onPressed: () => toast(context, '🔔 Admin Notification: 3 new provider CNIC verification requests.'),
                              tooltip: 'Notifications',
                            ),
                            Positioned(
                              right: 10,
                              top: 10,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(color: AdminColors.coralRed, shape: BoxShape.circle),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),

                        // System Live (Pakistan) Badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth < 600 ? 8 : 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AdminColors.primaryGreen.o(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AdminColors.primaryGreen.o(0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.circle, color: AdminColors.primaryGreen, size: 8),
                              SizedBox(width: screenWidth < 600 ? 4 : 6),
                              Text(
                                screenWidth < 600 ? 'Live' : 'System Live (Pakistan)',
                                style: adminFont(
                                  color: AdminColors.primaryGreen,
                                  fontSize: screenWidth < 600 ? 11 : 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: screenWidth < 600 ? 6 : 12),

                        IconButton(
                          icon: const Icon(Icons.logout_rounded, color: AdminColors.coralRed),
                          onPressed: _handleLogout,
                          tooltip: 'Logout Admin',
                        ),
                      ],
                    ),
                  ),

                  // Portal Body View
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(screenWidth < 600 ? 14 : 24),
                      child: _buildPortalTabContent(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortalTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildOverviewTab();
      case 1:
        return _buildVerificationsTab();
      case 2:
        return _buildBookingsTab();
      case 3:
        return _buildEscrowTab();
      case 4:
        return _buildReportsTab();
      case 5:
        return _buildSettingsTab();
      default:
        return _buildOverviewTab();
    }
  }

  Widget _buildOverviewTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Subheader Dashboard Welcome Title
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Operations Dashboard', style: adminFont(color: AdminColors.textDark, fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text('Track service performance, gross job volume, and provider activity in real time.', style: adminFont(color: AdminColors.textMuted, fontSize: 13)),
              ],
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text('Create Report', style: adminFont(fontWeight: FontWeight.w800, fontSize: 13)),
              onPressed: () => toast(context, '📊 Exporting Rozgar analytics report...'),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 4 Key Analytics KPI Cards with Sparklines (Image 1 reference)
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 48) / (constraints.maxWidth > 1050 ? 4 : (constraints.maxWidth > 550 ? 2 : 1));
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _metricCard('Gross Job Volume', 'PKR 4.25M', '+18.4% this month', Icons.payments_rounded, AdminColors.yellowGold, cardWidth, [12, 18, 15, 26, 22, 38, 42]),
                _metricCard('Active Service Bookings', '342 Jobs', 'Live across Pakistan', Icons.work_history_rounded, AdminColors.primaryGreen, cardWidth, [10, 14, 18, 22, 20, 28, 34]),
                _metricCard('Verified Providers', '1,280 Total', '98% CNIC Verified', Icons.verified_user_rounded, AdminColors.primaryBlue, cardWidth, [50, 52, 60, 68, 75, 82, 98]),
                _metricCard('Platform Commission', 'PKR 425,000', '10% Escrow revenue', Icons.account_balance_rounded, AdminColors.vividPurple, cardWidth, [8, 12, 16, 25, 30, 38, 42]),
              ],
            );
          },
        ),

        const SizedBox(height: 24),

        // Analytics & Charts Section (Revenue & Job Volume Trend + Category Donut Chart)
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 850;
            return isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _buildRevenueTrendChartPanel()),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: _buildCategoryDonutChartPanel()),
                    ],
                  )
                : Column(
                    children: [
                      _buildRevenueTrendChartPanel(),
                      const SizedBox(height: 16),
                      _buildCategoryDonutChartPanel(),
                    ],
                  );
          },
        ),

        const SizedBox(height: 24),

        // Bottom Section: Recent Customer Job Bookings + Regional Activity (Pakistan)
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 850;
            return isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _buildRecentBookingsPanel()),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: _buildPakistanRegionalActivityPanel()),
                    ],
                  )
                : Column(
                    children: [
                      _buildRecentBookingsPanel(),
                      const SizedBox(height: 16),
                      _buildPakistanRegionalActivityPanel(),
                    ],
                  );
          },
        ),
      ],
    );
  }

  Widget _buildRevenueTrendChartPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bar_chart_rounded, color: AdminColors.primaryGreen, size: 20),
                      const SizedBox(width: 8),
                      Text('Revenue & Volume Overview', style: adminFont(color: AdminColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text('Gross job volume & 10% platform escrow revenue', style: adminFont(color: AdminColors.textMuted, fontSize: 12)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AdminColors.innerBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AdminColors.border)),
                child: Row(
                  children: [
                    Text('This month', style: adminFont(color: AdminColors.textDark, fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AdminColors.textMuted),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Bezier Area Line Chart Canvas
          SizedBox(
            height: 180,
            width: double.infinity,
            child: CustomPaint(
              painter: _RevenueChartPainter(accentColor: AdminColors.yellowGold),
            ),
          ),
          const SizedBox(height: 10),

          // X-Axis Timeline Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final label in ['Dec 01', 'Dec 05', 'Dec 10', 'Dec 15', 'Dec 20', 'Dec 25', 'Dec 31'])
                Text(label, style: adminFont(color: AdminColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDonutChartPanel() {
    final categories = [
      ('AC & Geyser Repair', '38%', AdminColors.yellowGold),
      ('Electrical Work', '24%', AdminColors.primaryGreen),
      ('Plumbing Services', '18%', AdminColors.sidebarBg),
      ('Deep Cleaning', '12%', AdminColors.primaryBlue),
      ('Generator & Others', '8%', AdminColors.vividPurple),
    ];

    final donutSegments = [
      (38.0, AdminColors.yellowGold),
      (24.0, AdminColors.primaryGreen),
      (18.0, AdminColors.sidebarBg),
      (12.0, AdminColors.primaryBlue),
      (8.0, AdminColors.vividPurple),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.pie_chart_rounded, color: AdminColors.primaryGreen, size: 20),
                  const SizedBox(width: 8),
                  Text('Jobs by Category', style: adminFont(color: AdminColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AdminColors.innerBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AdminColors.border)),
                child: Row(
                  children: [
                    Text('This month', style: adminFont(color: AdminColors.textDark, fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AdminColors.textMuted),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              // Donut Chart Container
              SizedBox(
                width: 140,
                height: 140,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(140, 140),
                      painter: _CategoryDonutPainter(segments: donutSegments),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('PKR 4.25M', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 14)),
                        Text('Total Jobs', style: adminFont(color: AdminColors.textMuted, fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Legend
              Expanded(
                child: Column(
                  children: [
                    for (final c in categories) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Container(width: 9, height: 9, decoration: BoxDecoration(color: c.$3, shape: BoxShape.circle)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(c.$1, style: adminFont(color: AdminColors.textDark, fontSize: 11.5, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                            Text(c.$2, style: adminFont(color: AdminColors.textMuted, fontSize: 11.5, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentBookingsPanel() {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // Header Row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.assignment_turned_in_rounded, color: AdminColors.primaryGreen, size: 20),
                    const SizedBox(width: 8),
                    Text('Recent Customer Job Bookings', style: adminFont(color: AdminColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _selectedTab = 2),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 15, color: AdminColors.primaryGreen),
                  label: Text('View All', style: adminFont(color: AdminColors.primaryGreen, fontWeight: FontWeight.w800, fontSize: 12.5)),
                ),
              ],
            ),
          ),
          const Divider(color: AdminColors.border, height: 1),

          // List Rows
          for (final b in _mockBookings) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: AdminColors.vividPurple.o(0.12), borderRadius: BorderRadius.circular(10)),
                    child: Center(child: Text(b['id'].toString().substring(4), style: adminFont(color: AdminColors.vividPurple, fontWeight: FontWeight.w800, fontSize: 11))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${b['id']} · ${b['service']}', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 13.5)),
                        const SizedBox(height: 2),
                        Text('Client: ${b['client']} · Provider: ${b['provider']} · ${b['location']}', style: adminFont(color: AdminColors.textMuted, fontSize: 11.5), overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('PKR ${_fmt(b['amount'] as int)}', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 14)),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: b['status'] == 'Active' ? AdminColors.primaryGreen.o(0.12) : AdminColors.vividPurple.o(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          b['status'] as String,
                          style: adminFont(
                            color: b['status'] == 'Active' ? AdminColors.primaryGreen : AdminColors.vividPurple,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (b != _mockBookings.last) const Divider(color: AdminColors.border, height: 1),
          ],
        ],
      ),
    );
  }

  Widget _buildPakistanRegionalActivityPanel() {
    final regions = [
      ('Islamabad & Rawalpindi', '154 Jobs (45%)', 0.45, AdminColors.primaryGreen),
      ('Lahore & Punjab Central', '102 Jobs (30%)', 0.30, AdminColors.primaryBlue),
      ('Karachi & Sindh Metro', '51 Jobs (15%)', 0.15, AdminColors.vividPurple),
      ('Peshawar & KPK Region', '35 Jobs (10%)', 0.10, AdminColors.yellowGold),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_city_rounded, color: AdminColors.primaryGreen, size: 20),
                  const SizedBox(width: 8),
                  Text('Bookings by Region (Pakistan)', style: adminFont(color: AdminColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AdminColors.innerBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AdminColors.border)),
                child: Text('This month', style: adminFont(color: AdminColors.textDark, fontSize: 11.5, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          for (final reg in regions) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(reg.$1, style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w700, fontSize: 12.5)),
                      Text(reg.$2, style: adminFont(color: AdminColors.textMuted, fontWeight: FontWeight.w700, fontSize: 11.5)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: reg.$3,
                      minHeight: 7,
                      backgroundColor: AdminColors.innerBg,
                      color: reg.$4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metricCard(String title, String value, String subtitle, IconData icon, Color color, double width, List<double> sparkPoints) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AdminColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.o(0.12), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: color.o(0.12), borderRadius: BorderRadius.circular(8)),
                child: Text(subtitle, style: adminFont(color: color, fontSize: 10.5, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: adminFont(color: AdminColors.textDark, fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(title, style: adminFont(color: AdminColors.textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              SizedBox(
                width: 65,
                height: 32,
                child: CustomPaint(
                  painter: _SparklinePainter(color: color, dataPoints: sparkPoints),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildVerificationsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pending Provider CNIC & Skill Verifications', style: adminFont(color: AdminColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('Review CNIC details and skill credentials before granting verified provider status.', style: adminFont(color: AdminColors.textMuted, fontSize: 13)),
        const SizedBox(height: 20),

        if (_pendingVerifications.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AdminColors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AdminColors.border),
              boxShadow: [
                BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Center(
              child: Column(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, color: AdminColors.primaryGreen, size: 48),
                  const SizedBox(height: 12),
                  Text('All pending provider verifications are cleared!', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),

        for (int i = 0; i < _pendingVerifications.length; i++) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AdminColors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AdminColors.border),
              boxShadow: [
                BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundImage: NetworkImage(_pendingVerifications[i]['avatar'] as String),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(_pendingVerifications[i]['name'] as String, style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: AdminColors.vividPurple.o(0.12), borderRadius: BorderRadius.circular(8)),
                            child: Text(_pendingVerifications[i]['skill'] as String, style: adminFont(color: AdminColors.vividPurple, fontSize: 11, fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('CNIC: ${_pendingVerifications[i]['cnic']} · Experience: ${_pendingVerifications[i]['experience']} · ${_pendingVerifications[i]['city']}', style: adminFont(color: AdminColors.textMuted, fontSize: 12.5)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminColors.coralRed,
                        side: const BorderSide(color: AdminColors.coralRed),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        setState(() => _pendingVerifications.removeAt(i));
                        toast(context, 'Verification application rejected.');
                      },
                      child: Text('Reject', style: adminFont(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.verified_rounded, size: 18),
                      label: Text('Approve & Verify', style: adminFont(fontWeight: FontWeight.w800)),
                      onPressed: () => _approveVerification(i),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBookingsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('All Active Platform Bookings', style: adminFont(color: AdminColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AdminColors.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AdminColors.border),
            boxShadow: [
              BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              for (final b in _mockBookings) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AdminColors.vividPurple.o(0.12), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.receipt_long_rounded, color: AdminColors.vividPurple, size: 20),
                  ),
                  title: Text('${b['service']} (${b['id']})', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w700)),
                  subtitle: Text('Client: ${b['client']} | Provider: ${b['provider']}', style: adminFont(color: AdminColors.textMuted, fontSize: 12)),
                  trailing: Text('PKR ${_fmt(b['amount'] as int)}', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
                ),
                if (b != _mockBookings.last) const Divider(color: AdminColors.border),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEscrowTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Escrow Vault & Commission Analytics', style: adminFont(color: AdminColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AdminColors.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AdminColors.border),
            boxShadow: [
              BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Escrow Funds Held', style: adminFont(color: AdminColors.textMuted, fontWeight: FontWeight.w600)),
                  Text('PKR 1,850,000', style: adminFont(color: AdminColors.primaryGreen, fontWeight: FontWeight.w800, fontSize: 18)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Net Platform Commission Revenue (10%)', style: adminFont(color: AdminColors.textMuted, fontWeight: FontWeight.w600)),
                  Text('PKR 425,000', style: adminFont(color: AdminColors.yellowGold, fontWeight: FontWeight.w800, fontSize: 18)),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.primaryGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.account_balance_rounded),
                label: Text('Process Provider Batch Payouts', style: adminFont(fontWeight: FontWeight.w800, fontSize: 15)),
                onPressed: () => toast(context, 'Batch payouts processed successfully!'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReportsTab() {
    final reports = <Map<String, dynamic>>[..._mockReports, ...kLiveDisputeReports];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('User Complaints & Dispute Resolution Center', style: adminFont(color: AdminColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Manage user complaints, review submitted evidence, and resolve dispute cases.', style: adminFont(color: AdminColors.textMuted, fontSize: 12.5)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: AdminColors.coralRed.o(0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: AdminColors.coralRed.o(0.3))),
              child: Text('${reports.where((r) => r['status'] == 'Under Review').length} Under Review', style: adminFont(color: AdminColors.coralRed, fontSize: 12, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AdminColors.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AdminColors.border),
            boxShadow: [
              BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              for (final r in reports) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: r['status'] == 'Resolved'
                              ? AdminColors.primaryGreen.o(0.12)
                              : AdminColors.coralRed.o(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          r['status'] == 'Resolved' ? Icons.check_circle_rounded : Icons.report_problem_rounded,
                          color: r['status'] == 'Resolved' ? AdminColors.primaryGreen : AdminColors.coralRed,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  r['id'] as String,
                                  style: adminFont(color: AdminColors.yellowGold, fontWeight: FontWeight.w800, fontSize: 13),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    r['title'] ?? r['reason'],
                                    style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w700, fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'By: ${r['reporter']} against ${r['reportedUser']} · ${r['date']}',
                              style: adminFont(color: AdminColors.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: r['status'] == 'Resolved'
                                  ? AdminColors.primaryGreen.o(0.12)
                                  : (r['status'] == 'Escalated'
                                  ? AdminColors.vividPurple.o(0.12)
                                  : AdminColors.coralRed.o(0.12)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              r['status'] as String,
                              style: adminFont(
                                color: r['status'] == 'Resolved'
                                    ? AdminColors.primaryGreen
                                    : (r['status'] == 'Escalated'
                                    ? AdminColors.vividPurple
                                    : AdminColors.coralRed),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (r['status'] == 'Resolved')
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AdminColors.cardBg,
                                foregroundColor: AdminColors.textDark,
                                side: const BorderSide(color: AdminColors.border),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.visibility_rounded, size: 15),
                              label: Text('View Details', style: adminFont(fontSize: 12, fontWeight: FontWeight.w700)),
                              onPressed: () => _openComplaintReviewSheet(context, r),
                            )
                          else ...[
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AdminColors.textDark,
                                side: const BorderSide(color: AdminColors.border),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.rate_review_rounded, size: 15),
                              label: Text('Review Case', style: adminFont(fontSize: 12, fontWeight: FontWeight.w700)),
                              onPressed: () => _openComplaintReviewSheet(context, r),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AdminColors.primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.check_circle_rounded, size: 15),
                              label: Text('Solve Case', style: adminFont(fontSize: 12, fontWeight: FontWeight.w800)),
                              onPressed: () {
                                _showConfirmActionDialog(context, r, 'Solve', () {
                                  setState(() => r['status'] = 'Resolved');
                                });
                              },
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (r != reports.last) const Divider(color: AdminColors.border),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _openComplaintReviewSheet(BuildContext context, Map<String, dynamic> report) {
    final notesCtrl = TextEditingController(text: report['notes'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.88,
              maxWidth: 700,
            ),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AdminColors.cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AdminColors.border, width: 1.5),
              boxShadow: [
                BoxShadow(color: Colors.black.o(0.15), blurRadius: 28, offset: const Offset(0, 10)),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle & Header
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(color: AdminColors.border, borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: report['status'] == 'Resolved'
                              ? AdminColors.primaryGreen.o(0.12)
                              : AdminColors.coralRed.o(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          report['status'] == 'Resolved' ? Icons.check_circle_rounded : Icons.report_problem_rounded,
                          color: report['status'] == 'Resolved' ? AdminColors.primaryGreen : AdminColors.coralRed,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  report['id'] as String,
                                  style: adminFont(color: AdminColors.yellowGold, fontWeight: FontWeight.w800, fontSize: 13),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: report['status'] == 'Resolved'
                                        ? AdminColors.primaryGreen.o(0.12)
                                        : (report['status'] == 'Escalated'
                                        ? AdminColors.vividPurple.o(0.12)
                                        : AdminColors.coralRed.o(0.12)),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    report['status'] as String,
                                    style: adminFont(
                                      color: report['status'] == 'Resolved'
                                          ? AdminColors.primaryGreen
                                          : (report['status'] == 'Escalated'
                                          ? AdminColors.vividPurple
                                          : AdminColors.coralRed),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              report['title'] ?? report['reason'],
                              style: adminFont(color: AdminColors.textDark, fontSize: 17, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AdminColors.textMuted),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(color: AdminColors.border),
                  const SizedBox(height: 14),

                  // Parties Involved Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AdminColors.innerBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AdminColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_outline_rounded, color: AdminColors.primaryGreen, size: 18),
                            const SizedBox(width: 8),
                            Text('Complainant (Customer): ', style: adminFont(color: AdminColors.textMuted, fontSize: 13)),
                            Text(report['reporter'] as String, style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 13.5)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.handyman_outlined, color: AdminColors.vividPurple, size: 18),
                            const SizedBox(width: 8),
                            Text('Reported Provider: ', style: adminFont(color: AdminColors.textMuted, fontSize: 13)),
                            Expanded(child: Text(report['reportedUser'] as String, style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 13.5))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.category_outlined, color: AdminColors.yellowGold, size: 18),
                            const SizedBox(width: 8),
                            Text('Dispute Category: ', style: adminFont(color: AdminColors.textMuted, fontSize: 13)),
                            Text(report['category'] ?? 'General Dispute', style: adminFont(color: AdminColors.yellowGold, fontWeight: FontWeight.w700, fontSize: 13)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Booking Details
                  Text('Associated Job Booking', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AdminColors.innerBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AdminColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.receipt_long_rounded, color: AdminColors.primaryGreen, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${report['bookingId'] ?? 'RZG-9019'} · ${report['bookingDetails'] ?? 'Master Service Booking'}',
                            style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Complaint Detailed Description
                  Text('Complaint Description & Claims', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AdminColors.innerBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AdminColors.border),
                    ),
                    child: Text(
                      report['description'] ?? 'Detailed complaint description submitted by client.',
                      style: adminFont(color: AdminColors.textDark, fontSize: 13, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 18),

                  if ((report['providerResponse'] as String?)?.isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    Text('Provider Response', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AdminColors.innerBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AdminColors.border)),
                      child: Text(report['providerResponse'] as String, style: adminFont(color: AdminColors.textDark, height: 1.45)),
                    ),
                    if ((report['providerAttachments'] as List?)?.isNotEmpty == true) ...[
                      const SizedBox(height: 8),
                      Text('Provider proof: ${(report['providerAttachments'] as List).join(', ')}', style: adminFont(color: AdminColors.textMuted, fontSize: 12)),
                    ],
                  ],
                  const SizedBox(height: 16),
                  // Evidence & Attachments Section
                  Text('Submitted Evidence & Files', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final att in (report['attachments'] as List<String>? ?? ['Receipt_Proof.jpg', 'Chat_Log.pdf']))
                        InkWell(
                          onTap: () => toast(context, '📁 Opening evidence file: $att'),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AdminColors.innerBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AdminColors.primaryGreen.o(0.4)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.attach_file_rounded, color: AdminColors.primaryGreen, size: 14),
                                const SizedBox(width: 6),
                                Text(att, style: adminFont(color: AdminColors.textDark, fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Admin Internal Notes Area
                  Text('Admin Case Notes (Internal)', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 3,
                    style: adminFont(color: AdminColors.textDark, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Type internal investigation notes or instructions...',
                      hintStyle: adminFont(color: AdminColors.textMuted),
                      filled: true,
                      fillColor: AdminColors.innerBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AdminColors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AdminColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AdminColors.primaryGreen)),
                    ),
                    onChanged: (val) {
                      report['notes'] = val;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons Row (Responsive Wrap)
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.end,
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AdminColors.textDark,
                          side: const BorderSide(color: AdminColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          setState(() => report['status'] = 'Under Review');
                          toast(context, 'Case status set to Under Review.');
                          Navigator.pop(ctx);
                        },
                        child: Text('Mark Under Review', style: adminFont(fontWeight: FontWeight.w600)),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AdminColors.yellowGold,
                          side: const BorderSide(color: AdminColors.yellowGold),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          toast(context, '📩 Info request sent to customer & provider.');
                        },
                        child: Text('Request More Info', style: adminFont(fontWeight: FontWeight.w600)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminColors.vividPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          setState(() => report['status'] = 'Escalated');
                          toast(context, '🚨 Case escalated to Senior Compliance Team.');
                          Navigator.pop(ctx);
                        },
                        child: Text('Escalate Case', style: adminFont(fontWeight: FontWeight.w700)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminColors.coralRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _showConfirmActionDialog(context, report, 'Reject', () {
                          setState(() => report['status'] = 'Rejected');
                          Navigator.pop(ctx);
                        }),
                        child: Text('Reject Complaint', style: adminFont(fontWeight: FontWeight.w700)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminColors.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _showConfirmActionDialog(context, report, 'Resolve', () {
                          setState(() => report['status'] = 'Resolved');
                          Navigator.pop(ctx);
                        }),
                        child: Text('Resolve Complaint', style: adminFont(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showConfirmActionDialog(BuildContext context, Map<String, dynamic> report, String action, VoidCallback onConfirmed) {
    final isResolve = action == 'Resolve';
    final actionColor = isResolve ? AdminColors.primaryGreen : AdminColors.coralRed;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AdminColors.border)),
        title: Row(
          children: [
            Icon(isResolve ? Icons.check_circle_rounded : Icons.cancel_rounded, color: actionColor),
            const SizedBox(width: 10),
            Text('Confirm: $action Complaint', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w800, fontSize: 16)),
          ],
        ),
        content: Text(
          isResolve
              ? 'Are you sure you want to mark complaint ${report['id']} as RESOLVED? Escrow funds will be released or refunded according to case terms.'
              : 'Are you sure you want to REJECT complaint ${report['id']}? This complaint will be closed without action.',
          style: adminFont(color: AdminColors.textMuted, fontSize: 13.5, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: adminFont(color: AdminColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: actionColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              onConfirmed();
              toast(context, '✅ Complaint ${report['id']} marked as $action!');
            },
            child: Text('Confirm $action', style: adminFont(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Platform & Anti-Scam Controls', style: adminFont(color: AdminColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AdminColors.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AdminColors.border),
            boxShadow: [
              BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              SwitchListTile(
                activeThumbColor: AdminColors.primaryGreen,
                title: Text('Mandatory CNIC Verification for Providers', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w700)),
                subtitle: Text('Require CNIC approval before provider job bidding is unlocked', style: adminFont(color: AdminColors.textMuted, fontSize: 12)),
                value: true,
                onChanged: (v) => toast(context, 'Platform security setting saved.'),
              ),
              const Divider(color: AdminColors.border),
              SwitchListTile(
                activeThumbColor: AdminColors.primaryGreen,
                title: Text('VoIP Call Protection & Privacy Masking', style: adminFont(color: AdminColors.textDark, fontWeight: FontWeight.w700)),
                subtitle: Text('Mask direct phone numbers and route through in-app VoIP calling', style: adminFont(color: AdminColors.textMuted, fontSize: 12)),
                value: true,
                onChanged: (v) => toast(context, 'VoIP privacy setting saved.'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metricCard(String title, String value, String subtitle, IconData icon, Color color, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.o(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.o(0.12), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 22),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color.o(0.12), borderRadius: BorderRadius.circular(8)),
                child: Text(subtitle, style: adminFont(color: color, fontSize: 10.5, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(value, style: adminFont(color: AdminColors.textDark, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(title, style: adminFont(color: AdminColors.textMuted, fontSize: 12.5, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════
// 10. ROZGAR ADMIN LOGIN SCREEN (/admin/login)
// ════════════════════════════════════════════════════════════════════

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailCtrl = TextEditingController(text: 'admin@rozgar.pk');
  final _passCtrl = TextEditingController(text: 'Admin123456!');
  bool _obscurePass = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _handleAdminLogin() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final success = Session.authenticateAdmin(_emailCtrl.text, _passCtrl.text);
      if (success) {
        setState(() => _isLoading = false);
        toast(context, '🔒 Admin session authenticated! Welcome to Rozgar Operations.');
        Navigator.pushReplacementNamed(context, Routes.adminDashboard);
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Access Denied: Invalid administrator credentials or unauthorized role.';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.sidebarBg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AdminColors.cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AdminColors.border),
              boxShadow: [
                BoxShadow(color: Colors.black.o(0.12), blurRadius: 24, offset: const Offset(0, 10)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AdminColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 36),
                ),
                const SizedBox(height: 18),
                Text('Rozgar Admin Portal', style: adminFont(color: AdminColors.textDark, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Sign in with authorized administrator credentials', style: adminFont(color: AdminColors.textMuted, fontSize: 13), textAlign: TextAlign.center),
                const SizedBox(height: 24),

                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdminColors.coralRed.o(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AdminColors.coralRed.o(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: AdminColors.coralRed, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text(_errorMessage!, style: adminFont(color: AdminColors.coralRed, fontSize: 12, fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Email Input
                TextField(
                  controller: _emailCtrl,
                  style: adminFont(color: AdminColors.textDark),
                  decoration: InputDecoration(
                    labelText: 'Admin Email',
                    labelStyle: adminFont(color: AdminColors.textMuted),
                    prefixIcon: const Icon(Icons.email_outlined, color: AdminColors.primaryGreen),
                    filled: true,
                    fillColor: AdminColors.innerBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AdminColors.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AdminColors.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AdminColors.primaryGreen, width: 2)),
                  ),
                ),
                const SizedBox(height: 16),

                // Password Input
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscurePass,
                  style: adminFont(color: AdminColors.textDark),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    labelStyle: adminFont(color: AdminColors.textMuted),
                    prefixIcon: const Icon(Icons.lock_outline_rounded, color: AdminColors.primaryGreen),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePass ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AdminColors.textMuted),
                      onPressed: () => setState(() => _obscurePass = !_obscurePass),
                    ),
                    filled: true,
                    fillColor: AdminColors.innerBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AdminColors.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AdminColors.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AdminColors.primaryGreen, width: 2)),
                  ),
                ),
                const SizedBox(height: 24),

                // Login Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primaryGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isLoading ? () {} : _handleAdminLogin,
                  child: Text(
                    _isLoading ? 'Authenticating...' : 'Sign In as Admin',
                    style: adminFont(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),

                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AdminColors.innerBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AdminColors.primaryGreen, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Initial Admin Account:\nEmail: admin@rozgar.pk | Pass: Admin123456!',
                          style: adminFont(color: AdminColors.textMuted, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
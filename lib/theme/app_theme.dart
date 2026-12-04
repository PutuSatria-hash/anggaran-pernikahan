import 'package:flutter/material.dart';

/// Warna dan tema aplikasi sesuai SPEC dan DESAIN.
///
/// Hanya enam warna yang terkunci. Warna lain yang dipakai hanyalah turunan
/// opasitas: teks 70%, garis 12%, indikator tab 16%.
class AppTheme {
  const AppTheme._();

  static const Color latar = Color(0xFFFBF7F2);
  static const Color teks = Color(0xFF1C1917);
  static const Color aksen = Color(0xFF8C6A3D);
  static const Color kartu = Color(0xFFFFFFFF);
  static const Color bahaya = Color(0xFF9F2D2D);
  static const Color aman = Color(0xFF2F6B4F);

  /// Teks 70%, untuk label dan keterangan.
  static const Color teksSekunder = Color(0xB31C1917);

  /// Teks 12%, untuk garis pemisah dan tepi kartu.
  static const Color garis = Color(0x1F1C1917);

  /// Aksen 16%, untuk indikator tab aktif dan latar chip.
  static const Color aksenLembut = Color(0x298C6A3D);

  static const double judulLayar = 22;
  static const double angkaBesar = 28;
  static const double judulKartu = 16;
  static const double isi = 16;
  static const double label = 14;

  /// Gaya angka uang: rata kolom dan tidak terpotong.
  static TextStyle uang({
    double ukuran = isi,
    Color warna = teks,
    FontWeight tebal = FontWeight.w500,
  }) {
    return TextStyle(
      fontSize: ukuran,
      color: warna,
      fontWeight: tebal,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  static ThemeData get terang {
    final ColorScheme skema = ColorScheme.fromSeed(
      seedColor: aksen,
      brightness: Brightness.light,
      surface: latar,
    ).copyWith(
      primary: aksen,
      onPrimary: kartu,
      onSurface: teks,
      surface: latar,
      error: bahaya,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: latar,
      visualDensity: VisualDensity.comfortable,
      appBarTheme: const AppBarTheme(
        backgroundColor: latar,
        foregroundColor: teks,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: judulLayar,
          fontWeight: FontWeight.w600,
          color: teks,
        ),
      ),
      cardTheme: CardThemeData(
        color: kartu,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: garis),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: latar,
        surfaceTintColor: Colors.transparent,
        indicatorColor: aksenLembut,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: label, fontWeight: FontWeight.w500),
        ),
      ),
      dividerTheme: const DividerThemeData(color: garis, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kartu,
        labelStyle: const TextStyle(fontSize: label, color: teksSekunder),
        helperStyle: const TextStyle(fontSize: label, color: teksSekunder),
        errorStyle: const TextStyle(fontSize: label, color: bahaya),
        hintStyle: const TextStyle(fontSize: isi, color: teksSekunder),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: garis),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: garis),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: garis),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: aksen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: bahaya),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: bahaya, width: 1.5),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: teks,
        contentTextStyle: TextStyle(fontSize: isi, color: kartu),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: aksen,
          foregroundColor: kartu,
          textStyle: const TextStyle(fontSize: isi, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: aksen,
          side: const BorderSide(color: aksen),
          textStyle: const TextStyle(fontSize: isi, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: aksen,
          textStyle: const TextStyle(fontSize: label, fontWeight: FontWeight.w600),
        ),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: judulLayar, fontWeight: FontWeight.w600, color: teks),
        titleMedium: TextStyle(fontSize: judulKartu, fontWeight: FontWeight.w600, color: teks),
        bodyLarge: TextStyle(fontSize: isi, color: teks),
        bodyMedium: TextStyle(fontSize: isi, color: teks),
        bodySmall: TextStyle(fontSize: label, color: teksSekunder),
        labelLarge: TextStyle(fontSize: label, fontWeight: FontWeight.w500, color: teks),
      ),
    );
  }
}

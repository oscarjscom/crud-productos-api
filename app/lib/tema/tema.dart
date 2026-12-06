import 'package:flutter/material.dart';

/// Colores de la app (atardecer morado).
class AppColores {
  static const noche = Color(0xFF17123D);
  static const acento = Color(0xFF6D28D9);
  static const coral = Color(0xFFF97366);
  static const sol = Color(0xFFFFD29D);
  static const fondo = Color(0xFFF5F3FF);
  static const textoSuave = Color(0xFF5F5A7D);
  static const verde = Color(0xFF059669);
  static const naranja = Color(0xFFEA7A0C);
  static const rojo = Color(0xFFE11D48);

  /// Degradado de los botones principales.
  static const degradado = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [coral, acento],
  );
}

/// Tema global: lo usan todas las pantallas.
ThemeData crearTema() {
  const radio = BorderRadius.all(Radius.circular(16));

  return ThemeData(
    useMaterial3: true,
    colorSchemeSeed: AppColores.acento,
    scaffoldBackgroundColor: AppColores.fondo,
    fontFamily: 'Poppins',
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Color(0xD9FFFFFF),
      prefixIconColor: AppColores.acento,
      border: OutlineInputBorder(
        borderRadius: radio,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radio,
        borderSide: BorderSide(color: Color(0x336D28D9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radio,
        borderSide: BorderSide(color: AppColores.acento, width: 1.6),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColores.noche,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radio),
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import '../tema/tema.dart';

/// Imagen de fondo con una capa clara encima para que los textos se lean.
class Fondo extends StatelessWidget {
  final Widget child;

  const Fondo({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/img/fondo_degradado.jpg', fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColores.fondo.withValues(alpha: 0.86),
                AppColores.fondo.withValues(alpha: 0.66),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

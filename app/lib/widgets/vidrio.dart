import 'dart:ui';

import 'package:flutter/material.dart';

/// Tarjeta con efecto de vidrio: blanco translúcido con borde claro.
/// Con [desenfocar] además difumina lo que tiene detrás.
class Vidrio extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radio;
  final bool desenfocar;

  const Vidrio({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radio = 22,
    this.desenfocar = false,
  });

  @override
  Widget build(BuildContext context) {
    final bordes = BorderRadius.circular(radio);

    // Material permite que el efecto al tocar se vea sobre la tarjeta.
    Widget tarjeta = Material(
      color: Colors.white.withValues(alpha: desenfocar ? 0.70 : 0.82),
      shape: RoundedRectangleBorder(
        borderRadius: bordes,
        side: BorderSide(color: Colors.white.withValues(alpha: 0.9)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );

    if (desenfocar) {
      tarjeta = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: tarjeta,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: bordes,
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F6D28D9),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: bordes, child: tarjeta),
    );
  }
}

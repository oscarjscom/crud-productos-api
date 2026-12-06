import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tema.dart';

/// Parte superior con la imagen del atardecer, el título y, abajo,
/// esquinas redondeadas.
class Encabezado extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  /// Si es true muestra el botón para volver; si no, el saludo.
  final bool conVolver;

  const Encabezado({
    super.key,
    required this.titulo,
    required this.subtitulo,
    this.conVolver = false,
  });

  @override
  Widget build(BuildContext context) {
    // Iconos claros en la barra de estado del celular.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
          image: DecorationImage(
            image: AssetImage('assets/img/fondo.jpg'),
            fit: BoxFit.cover,
            alignment: Alignment(0, -0.1),
            // Capa oscura para que el texto blanco se lea.
            colorFilter: ColorFilter.mode(Color(0x7317123D), BlendMode.srcATop),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (conVolver) const _BotonVolver() else const _Saludo(),
                const SizedBox(height: 22),
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitulo,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 14,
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

class _Saludo extends StatelessWidget {
  const _Saludo();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppColores.sol, AppColores.coral],
            ),
          ),
          child: const CircleAvatar(
            radius: 22,
            backgroundColor: AppColores.noche,
            child: Icon(Icons.storefront_rounded, color: AppColores.sol),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bienvenidos',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 13,
                ),
              ),
              const Text(
                'Mi tienda',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BotonVolver extends StatelessWidget {
  const _BotonVolver();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Volver',
      onPressed: () => Navigator.pop(context),
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.18),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
      ),
      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
    );
  }
}

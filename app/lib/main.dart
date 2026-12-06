import 'package:flutter/material.dart';

import 'pantallas/formulario_pantalla.dart';
import 'pantallas/lista_pantalla.dart';
import 'tema/tema.dart';

void main() {
  runApp(const CrudApp());
}

/// Nombres de las rutas de la app.
class Rutas {
  static const lista = '/';
  static const formulario = '/formulario';
}

class CrudApp extends StatelessWidget {
  const CrudApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mis Productos',
      debugShowCheckedModeBanner: false,
      // Tema global: lo usan todas las pantallas.
      theme: crearTema(),
      initialRoute: Rutas.lista,
      routes: {
        Rutas.lista: (context) => const ListaPantalla(),
        Rutas.formulario: (context) => const FormularioPantalla(),
      },
    );
  }
}

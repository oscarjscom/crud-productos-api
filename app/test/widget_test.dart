import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:lab15/datos/api_productos.dart';
import 'package:lab15/main.dart';
import 'package:lab15/modelos/producto.dart';

/// Servidor de mentira: responde como lo hace la API real (mismas rutas, mismos
/// códigos) pero guarda todo en una lista. Así se prueba el código HTTP de la
/// app sin internet. También anota cada petición en [pedidos].
class ServidorFalso {
  final filas = <Map<String, Object?>>[
    {'id': 1, 'nombre': 'Laptop', 'descripcion': '', 'precio': 3500, 'stock': 10},
    {'id': 2, 'nombre': 'Mouse', 'descripcion': '', 'precio': 50, 'stock': 25},
    {'id': 3, 'nombre': 'Teclado', 'descripcion': '', 'precio': 120, 'stock': 15},
  ];
  final pedidos = <String>[];
  final cuerpos = <Object?>[];
  int _siguiente = 4;

  /// Si es true, todas las peticiones fallan como cuando no hay internet.
  bool sinConexion = false;

  ApiProductos get api => ApiProductos(
    cliente: MockClient(_responder),
    urlBase: 'http://prueba/api',
  );

  http.Response _json(Object? datos, [int estado = 200]) => http.Response.bytes(
    utf8.encode(jsonEncode(datos)),
    estado,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Future<http.Response> _responder(http.Request peticion) async {
    if (sinConexion) throw http.ClientException('sin internet');
    final ruta = peticion.url.path.replaceFirst('/api', '');
    pedidos.add('${peticion.method} $ruta');
    final partes = ruta.split('/'); // ['', 'productos'] o ['', 'productos', '2']
    final id = partes.length > 2 ? int.parse(partes[2]) : null;
    final posicion = filas.indexWhere((f) => f['id'] == id);

    switch (peticion.method) {
      case 'GET':
        final texto = (peticion.url.queryParameters['buscar'] ?? '')
            .toLowerCase();
        return _json(
          filas.reversed
              .where((f) => (f['nombre'] as String).toLowerCase().contains(texto))
              .toList(),
        );
      case 'POST':
        final datos = jsonDecode(peticion.body) as Map<String, Object?>;
        cuerpos.add(datos);
        if ((datos['nombre'] as String).trim().isEmpty) {
          return _json({'error': 'El nombre es obligatorio'}, 400);
        }
        final nuevo = {'id': _siguiente++, ...datos};
        filas.add(nuevo);
        return _json(nuevo, 201);
      case 'PUT':
        if (posicion == -1) return _json({'error': 'Producto no encontrado'}, 404);
        final datos = jsonDecode(peticion.body) as Map<String, Object?>;
        cuerpos.add(datos);
        filas[posicion] = {'id': id, ...datos};
        return _json(filas[posicion]);
      case 'DELETE':
        if (posicion == -1) return _json({'error': 'Producto no encontrado'}, 404);
        filas.removeAt(posicion);
        return http.Response('', 204);
    }
    return http.Response('', 405);
  }
}

void main() {
  group('Cliente de la API', () {
    late ServidorFalso servidor;
    late ApiProductos api;

    setUp(() {
      servidor = ServidorFalso();
      api = servidor.api;
    });

    test('Create: POST /productos manda el JSON y devuelve el id nuevo', () async {
      final id = await api.insertar(
        const Producto(nombre: 'Audífonos', descripcion: 'Con ruido', precio: 199.9, stock: 7),
      );

      expect(id, 4);
      expect(servidor.pedidos.single, 'POST /productos');
      expect(servidor.cuerpos.single, {
        'nombre': 'Audífonos',
        'descripcion': 'Con ruido',
        'precio': 199.9,
        'stock': 7,
      }); // el id no viaja en el cuerpo
      expect((await api.listar()).first.nombre, 'Audífonos');
    });

    test('Read: GET /productos lista y ?buscar= filtra', () async {
      expect((await api.listar()).map((p) => p.nombre), ['Teclado', 'Mouse', 'Laptop']);
      expect((await api.listar(busqueda: ' mou ')).single.nombre, 'Mouse');
      expect(await api.listar(busqueda: 'zzz'), isEmpty);
      expect(servidor.pedidos, ['GET /productos', 'GET /productos', 'GET /productos']);
    });

    test('Update: PUT /productos/2 cambia solo ese producto', () async {
      await api.actualizar(
        const Producto(id: 2, nombre: 'Mouse Gamer', precio: 90, stock: 5),
      );

      expect(servidor.pedidos.single, 'PUT /productos/2');
      final productos = await api.listar();
      expect(productos.length, 3);
      expect(productos.firstWhere((p) => p.id == 2).nombre, 'Mouse Gamer');
      expect(productos.firstWhere((p) => p.id == 1).nombre, 'Laptop');
    });

    test('Delete: DELETE /productos/3 borra el producto', () async {
      await api.eliminar(3);

      expect(servidor.pedidos.single, 'DELETE /productos/3');
      expect((await api.listar()).length, 2);
    });

    test('Un error 400 de la API llega con su mensaje', () async {
      expect(
        api.insertar(const Producto(nombre: ' ', precio: 1, stock: 1)),
        throwsA(isA<ErrorApi>().having((e) => e.mensaje, 'mensaje', 'El nombre es obligatorio')),
      );
    });

    test('Un 404 llega con su mensaje', () async {
      expect(
        api.eliminar(99),
        throwsA(isA<ErrorApi>().having((e) => e.mensaje, 'mensaje', 'Producto no encontrado')),
      );
    });

    test('Sin internet lanza un ErrorApi entendible', () async {
      servidor.sinConexion = true;
      expect(
        api.listar(),
        throwsA(isA<ErrorApi>().having((e) => e.mensaje, 'mensaje', contains('No hay conexión'))),
      );
    });

    test('Una respuesta de error que no es JSON usa el código HTTP', () async {
      final api500 = ApiProductos(
        cliente: MockClient((_) async => http.Response('<html>caído</html>', 500)),
        urlBase: 'http://prueba/api',
      );
      expect(
        api500.listar(),
        throwsA(isA<ErrorApi>().having((e) => e.mensaje, 'mensaje', contains('500'))),
      );
    });
  });

  group('Pantallas', () {
    late ServidorFalso servidor;

    Future<void> iniciar(WidgetTester tester, [Size? tamano]) async {
      servidor = ServidorFalso();
      ApiProductos.instancia = servidor.api;
      tester.view.physicalSize = tamano ?? const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const CrudApp());
      await tester.pumpAndSettle();
    }

    testWidgets('Muestra los productos que manda la API', (tester) async {
      await iniciar(tester);

      expect(find.text('Laptop'), findsOneWidget);
      expect(find.text('Mouse'), findsOneWidget);
      expect(find.text('Teclado'), findsOneWidget);
      expect(servidor.pedidos, contains('GET /productos'));
    });

    testWidgets('Crear: valida el formulario y hace POST', (tester) async {
      await iniciar(tester);
      await tester.tap(find.text('Nuevo'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar'));
      await tester.pump();
      expect(find.text('Escribe el nombre'), findsOneWidget);
      expect(servidor.pedidos.where((p) => p.startsWith('POST')), isEmpty);

      final campos = find.byType(TextFormField);
      await tester.enterText(campos.at(0), 'Audífonos');
      await tester.enterText(campos.at(2), '199,90');
      await tester.enterText(campos.at(3), '7');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(servidor.pedidos, contains('POST /productos'));
      expect(find.text('Producto registrado'), findsOneWidget);
      expect(find.text('Audífonos'), findsOneWidget);
      expect(find.textContaining('S/ 199.90'), findsOneWidget);
    });

    testWidgets('Editar: carga los datos y hace PUT', (tester) async {
      await iniciar(tester);
      await tester.tap(find.text('Mouse'));
      await tester.pumpAndSettle();
      expect(find.text('Editar producto'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Mouse Gamer');
      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();

      expect(servidor.pedidos, contains('PUT /productos/2'));
      expect(find.text('Mouse Gamer'), findsOneWidget);
      expect(find.text('Mouse'), findsNothing);
    });

    testWidgets('Eliminar: pide confirmación y hace DELETE', (tester) async {
      await iniciar(tester);
      await tester.tap(find.byTooltip('Eliminar').first);
      await tester.pumpAndSettle();

      // Cancelar no borra nada.
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Teclado'), findsOneWidget);
      expect(servidor.pedidos.where((p) => p.startsWith('DELETE')), isEmpty);

      await tester.tap(find.byTooltip('Eliminar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      expect(servidor.pedidos, contains('DELETE /productos/3'));
      expect(find.text('Teclado'), findsNothing);
      expect(find.text('Producto eliminado'), findsOneWidget);
    });

    testWidgets('Buscar: filtra y avisa si no hay resultados', (tester) async {
      await iniciar(tester);
      await tester.enterText(find.byType(TextField), 'lap');
      await tester.pumpAndSettle();
      expect(find.text('Laptop'), findsOneWidget);
      expect(find.text('Mouse'), findsNothing);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No se encontraron productos'), findsOneWidget);
    });

    testWidgets('Sin internet muestra el error y Reintentar lo recupera', (tester) async {
      servidor = ServidorFalso()..sinConexion = true;
      ApiProductos.instancia = servidor.api;
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const CrudApp());
      await tester.pumpAndSettle();

      expect(find.textContaining('No hay conexión'), findsOneWidget);

      servidor.sinConexion = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Laptop'), findsOneWidget);
    });

    testWidgets('Cabe en un celular pequeño (320x568)', (tester) async {
      await iniciar(tester, const Size(320, 568));
      await tester.tap(find.text('Nuevo'));
      await tester.pumpAndSettle();

      expect(find.text('Nuevo producto'), findsOneWidget);
    });
  });
}

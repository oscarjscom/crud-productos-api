import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modelos/producto.dart';

/// Error que se le muestra al usuario (sin conexión, 400, 404, 500...).
class ErrorApi implements Exception {
  final String mensaje;

  const ErrorApi(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Única puerta de acceso a la API REST. Aquí están las 4 operaciones del CRUD,
/// cada una con su método HTTP: POST, GET, PUT y DELETE.
class ApiProductos {
  ApiProductos({http.Client? cliente, String? urlBase})
    : _cliente = cliente ?? http.Client(),
      _urlBase = urlBase ?? urlPorDefecto;

  /// Se puede cambiar al compilar: flutter run --dart-define=API_URL=http://...
  static const urlPorDefecto = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://crud-productos-api.vercel.app/api',
  );

  /// Instancia compartida por toda la app (las pruebas pueden reemplazarla).
  static ApiProductos instancia = ApiProductos();

  final http.Client _cliente;
  final String _urlBase;

  /// Tiempo máximo de espera: la primera petición puede tardar unos segundos
  /// porque el servidor "despierta".
  static const _espera = Duration(seconds: 20);

  static const _cabeceras = {'Content-Type': 'application/json; charset=utf-8'};

  Uri _uri(String ruta, [Map<String, String>? parametros]) =>
      Uri.parse('$_urlBase$ruta').replace(queryParameters: parametros);

  /// Envía la petición y convierte los fallos en un [ErrorApi] con un mensaje claro.
  Future<http.Response> _enviar(Future<http.Response> Function() peticion) async {
    final http.Response respuesta;
    try {
      respuesta = await peticion().timeout(_espera);
    } on TimeoutException {
      throw const ErrorApi('El servidor tardó demasiado en responder');
    } on http.ClientException {
      throw const ErrorApi('No hay conexión con el servidor. Revisa tu internet');
    }

    if (respuesta.statusCode >= 200 && respuesta.statusCode < 300) {
      return respuesta;
    }
    // La API manda los errores así: {"error": "mensaje"}
    try {
      final cuerpo = jsonDecode(utf8.decode(respuesta.bodyBytes));
      if (cuerpo is Map && cuerpo['error'] is String) {
        throw ErrorApi(cuerpo['error'] as String);
      }
    } on FormatException {
      // La respuesta no era JSON: se usa el mensaje de abajo.
    }
    throw ErrorApi('El servidor respondió con error ${respuesta.statusCode}');
  }

  /// Los cuerpos se decodifican como UTF-8 para que las tildes salgan bien.
  dynamic _json(http.Response respuesta) =>
      jsonDecode(utf8.decode(respuesta.bodyBytes));

  // ---------- C: Create (crear) ----------

  /// POST /productos. Devuelve el id que le asignó la API.
  Future<int> insertar(Producto producto) async {
    final respuesta = await _enviar(
      () => _cliente.post(
        _uri('/productos'),
        headers: _cabeceras,
        body: jsonEncode(producto.toJson()),
      ),
    );
    return Producto.fromJson(_json(respuesta) as Map<String, dynamic>).id!;
  }

  // ---------- R: Read (leer) ----------

  /// GET /productos. Si hay texto, la API filtra por nombre (?buscar=texto).
  Future<List<Producto>> listar({String busqueda = ''}) async {
    final texto = busqueda.trim();
    final respuesta = await _enviar(
      () => _cliente.get(
        _uri('/productos', texto.isEmpty ? null : {'buscar': texto}),
      ),
    );
    final filas = _json(respuesta) as List<dynamic>;
    return filas
        .map((fila) => Producto.fromJson(fila as Map<String, dynamic>))
        .toList();
  }

  // ---------- U: Update (actualizar) ----------

  /// PUT /productos/{id}. Reemplaza los datos del producto.
  Future<void> actualizar(Producto producto) async {
    await _enviar(
      () => _cliente.put(
        _uri('/productos/${producto.id}'),
        headers: _cabeceras,
        body: jsonEncode(producto.toJson()),
      ),
    );
  }

  // ---------- D: Delete (eliminar) ----------

  /// DELETE /productos/{id}.
  Future<void> eliminar(int id) async {
    await _enviar(() => _cliente.delete(_uri('/productos/$id')));
  }

  void cerrar() => _cliente.close();
}

import 'package:flutter/material.dart';

import '../datos/api_productos.dart';
import '../main.dart';
import '../modelos/producto.dart';
import '../tema/tema.dart';
import '../utils/formato.dart';
import '../widgets/encabezado.dart';
import '../widgets/fondo.dart';
import '../widgets/tarjeta_producto.dart';
import '../widgets/vidrio.dart';

/// Pantalla principal: lee los productos de la API y los muestra en una lista.
class ListaPantalla extends StatefulWidget {
  const ListaPantalla({super.key});

  @override
  State<ListaPantalla> createState() => _ListaPantallaState();
}

class _ListaPantallaState extends State<ListaPantalla> {
  List<Producto> _productos = [];

  /// Todos los productos (sin filtro): sirven para el resumen de arriba.
  List<Producto> _todos = [];
  String _busqueda = '';
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  /// READ: pide los productos a la API (GET) y vuelve a dibujar la pantalla.
  Future<void> _cargar() async {
    final consulta = _busqueda;
    try {
      final todos = await ApiProductos.instancia.listar();
      final productos = consulta.trim().isEmpty
          ? todos
          : await ApiProductos.instancia.listar(busqueda: consulta);
      // Si mientras tanto se escribió otra búsqueda, se ignora este resultado.
      if (!mounted || consulta != _busqueda) return;
      setState(() {
        _todos = todos;
        _productos = productos;
        _cargando = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = 'No se pudo conectar con la API:\n$e';
      });
    }
  }

  /// Abre el formulario. Sin producto sirve para crear; con producto, para editar.
  Future<void> _abrirFormulario([Producto? producto]) async {
    final mensaje = await Navigator.pushNamed(
      context,
      Rutas.formulario,
      arguments: producto,
    );
    if (mensaje is String) {
      await _cargar();
      _avisar(mensaje);
    }
  }

  /// DELETE: pide confirmación y borra el producto en la API.
  Future<void> _eliminar(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const CircleAvatar(
          radius: 28,
          backgroundColor: Color(0x1FE11D48),
          child: Icon(Icons.delete_rounded, color: AppColores.rojo, size: 30),
        ),
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Seguro que quieres eliminar "${producto.nombre}"?',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColores.rojo),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    await ApiProductos.instancia.eliminar(producto.id!);
    await _cargar();
    _avisar('Producto eliminado');
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColores.sol),
              const SizedBox(width: 10),
              Expanded(child: Text(texto)),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColores.degradado,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Color(0x666D28D9),
              blurRadius: 16,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _abrirFormulario,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          highlightElevation: 0,
          shape: const StadiumBorder(),
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Nuevo',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      // Todo se desplaza junto, así cabe también con el teclado abierto.
      body: Fondo(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Encabezado(
                titulo: 'Mis productos',
                subtitulo: '${_todos.length} guardados en la nube',
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _Resumen(productos: _todos),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar por nombre...',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                  onChanged: (texto) {
                    _busqueda = texto;
                    _cargar();
                  },
                ),
              ),
            ),
            _contenido(),
          ],
        ),
      ),
    );
  }

  Widget _contenido() {
    if (_cargando) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null) {
      return _mensaje(Icons.cloud_off_rounded, _error!, reintentar: true);
    }

    if (_productos.isEmpty) {
      return _mensaje(
        Icons.inventory_2_outlined,
        _busqueda.trim().isEmpty
            ? 'Todavía no hay productos'
            : 'No se encontraron productos',
      );
    }

    return SliverPadding(
      // Espacio abajo para que el botón "Nuevo" no tape el último producto.
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      sliver: SliverList.builder(
        itemCount: _productos.length,
        itemBuilder: (context, indice) {
          final producto = _productos[indice];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TarjetaProducto(
              producto: producto,
              onEditar: () => _abrirFormulario(producto),
              onEliminar: () => _eliminar(producto),
            ),
          );
        },
      ),
    );
  }

  Widget _mensaje(IconData icono, String texto, {bool reintentar = false}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        child: Vidrio(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: const Color(0x1F6D28D9),
                child: Icon(icono, size: 34, color: AppColores.acento),
              ),
              const SizedBox(height: 14),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (reintentar) ...[
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    setState(() => _cargando = true);
                    _cargar();
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reintentar'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Tres datos del inventario: productos, unidades y valor total.
class _Resumen extends StatelessWidget {
  final List<Producto> productos;

  const _Resumen({required this.productos});

  @override
  Widget build(BuildContext context) {
    final unidades = productos.fold(0, (suma, p) => suma + p.stock);
    final valor = productos.fold(0.0, (suma, p) => suma + p.precio * p.stock);

    return Vidrio(
      desenfocar: true,
      child: Row(
        children: [
          _Dato(Icons.category_rounded, '${productos.length}', 'Productos'),
          _Dato(Icons.inventory_2_rounded, '$unidades', 'Unidades'),
          _Dato(Icons.payments_rounded, formatearPrecio(valor), 'Valor total'),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;

  const _Dato(this.icono, this.valor, this.etiqueta);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icono, color: AppColores.acento, size: 22),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valor,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColores.noche,
              ),
            ),
          ),
          Text(
            etiqueta,
            style: const TextStyle(fontSize: 11, color: AppColores.textoSuave),
          ),
        ],
      ),
    );
  }
}

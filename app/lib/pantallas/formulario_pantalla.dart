import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../datos/api_productos.dart';
import '../modelos/producto.dart';
import '../widgets/boton_degradado.dart';
import '../widgets/encabezado.dart';
import '../widgets/fondo.dart';
import '../widgets/vidrio.dart';

/// Formulario para CREAR un producto nuevo o ACTUALIZAR uno existente.
class FormularioPantalla extends StatefulWidget {
  const FormularioPantalla({super.key});

  @override
  State<FormularioPantalla> createState() => _FormularioPantallaState();
}

class _FormularioPantallaState extends State<FormularioPantalla> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _descripcion = TextEditingController();
  final _precio = TextEditingController();
  final _stock = TextEditingController();

  /// El producto que se está editando (null si es nuevo).
  Producto? _original;
  bool _iniciado = false;
  bool _guardando = false;

  bool get _editando => _original != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;

    // Argumento que envió Navigator.pushNamed(..., arguments: producto)
    final argumento = ModalRoute.of(context)?.settings.arguments;
    if (argumento is Producto) {
      _original = argumento;
      _nombre.text = argumento.nombre;
      _descripcion.text = argumento.descripcion;
      _precio.text = argumento.precio.toStringAsFixed(2);
      _stock.text = '${argumento.stock}';
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _precio.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando || !_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final producto = Producto(
      id: _original?.id,
      nombre: _nombre.text.trim(),
      descripcion: _descripcion.text.trim(),
      precio: double.parse(_precio.text.replaceAll(',', '.')),
      stock: int.parse(_stock.text),
    );

    try {
      if (_editando) {
        await ApiProductos.instancia.actualizar(producto); // PUT
      } else {
        await ApiProductos.instancia.insertar(producto); // POST
      }
      if (!mounted) return;
      // Vuelve a la lista y le devuelve el mensaje que debe mostrar.
      Navigator.pop(
        context,
        _editando ? 'Producto actualizado' : 'Producto registrado',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo guardar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Fondo(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Encabezado(
                conVolver: true,
                titulo: _editando ? 'Editar producto' : 'Nuevo producto',
                subtitulo: _editando
                    ? 'Cambia los datos y actualiza'
                    : 'Completa los datos para guardarlo',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
                child: Vidrio(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nombre,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nombre',
                            prefixIcon: Icon(Icons.label_outline),
                          ),
                          validator: (valor) => (valor ?? '').trim().isEmpty
                              ? 'Escribe el nombre'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descripcion,
                          minLines: 1,
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Descripción',
                            prefixIcon: Icon(Icons.notes),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _precio,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          // Solo permite números y un punto o coma decimal.
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Precio (S/)',
                            prefixIcon: Icon(Icons.sell_outlined),
                          ),
                          validator: (valor) {
                            final numero = double.tryParse(
                              (valor ?? '').replaceAll(',', '.'),
                            );
                            return numero == null || numero <= 0
                                ? 'Ingresa un precio válido'
                                : null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _stock,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          onFieldSubmitted: (_) => _guardar(),
                          decoration: const InputDecoration(
                            labelText: 'Stock',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                          validator: (valor) =>
                              int.tryParse(valor ?? '') == null
                              ? 'Ingresa el stock'
                              : null,
                        ),
                        const SizedBox(height: 28),
                        BotonDegradado(
                          texto: _editando ? 'Actualizar' : 'Guardar',
                          icono: Icons.save_rounded,
                          onPressed: _guardando ? null : _guardar,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

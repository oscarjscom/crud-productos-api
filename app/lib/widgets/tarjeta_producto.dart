import 'package:flutter/material.dart';

import '../modelos/producto.dart';
import '../tema/tema.dart';
import '../utils/formato.dart';
import 'vidrio.dart';

/// Colores que se van alternando en las tarjetas.
const _colores = [
  Color(0xFF6D28D9),
  Color(0xFF2563EB),
  Color(0xFFDB2777),
  Color(0xFF059669),
  Color(0xFFEA7A0C),
];

/// Tarjeta de un producto con su precio, stock y botones de editar y eliminar.
class TarjetaProducto extends StatelessWidget {
  final Producto producto;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const TarjetaProducto({
    super.key,
    required this.producto,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final color = _colores[(producto.id ?? 0) % _colores.length];

    return Vidrio(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onEditar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              // Cuadro de color con la inicial del producto.
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color.withValues(alpha: 0.65), color],
                  ),
                ),
                child: Text(
                  producto.nombre.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColores.noche,
                      ),
                    ),
                    Text(
                      formatearPrecio(producto.precio),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _EtiquetaStock(stock: producto.stock),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit_rounded, color: AppColores.acento),
                onPressed: onEditar,
              ),
              IconButton(
                tooltip: 'Eliminar',
                icon: const Icon(Icons.delete_rounded, color: AppColores.rojo),
                onPressed: onEliminar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Etiqueta de color según la cantidad: verde, naranja (queda poco) o rojo.
class _EtiquetaStock extends StatelessWidget {
  final int stock;

  const _EtiquetaStock({required this.stock});

  @override
  Widget build(BuildContext context) {
    final color = stock == 0
        ? AppColores.rojo
        : stock < 10
        ? AppColores.naranja
        : AppColores.verde;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        stock == 0 ? 'Agotado' : 'Stock: $stock',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

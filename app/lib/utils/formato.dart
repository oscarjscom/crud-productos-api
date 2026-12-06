/// Convierte 3500 en "S/ 3,500.00".
String formatearPrecio(double valor) {
  final partes = valor.toStringAsFixed(2).split('.');
  final entero = partes[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return 'S/ $entero.${partes[1]}';
}

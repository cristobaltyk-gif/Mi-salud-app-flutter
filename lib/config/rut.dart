// RUT chileno: misma regla que el backend (única fuente de verdad).
// Se envía y guarda como 12345678-9; se muestra como 12.345.678-9.

String normalizarRut(String raw) {
  final limpio = raw.replaceAll(RegExp(r'[^0-9kK]'), '').toUpperCase();
  if (limpio.length < 2) return limpio;
  return '${limpio.substring(0, limpio.length - 1)}-${limpio[limpio.length - 1]}';
}

String formatearRut(String raw) {
  final n = normalizarRut(raw);
  if (!n.contains('-')) return n;
  final partes = n.split('-');
  final cuerpo = partes[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
  return '$cuerpo-${partes[1]}';
}

bool rutValido(String raw) {
  final n = normalizarRut(raw);
  if (!RegExp(r'^\d{1,8}-[\dK]$').hasMatch(n)) return false;
  final partes = n.split('-');
  var suma = 0, factor = 2;
  for (var i = partes[0].length - 1; i >= 0; i--) {
    suma += int.parse(partes[0][i]) * factor;
    factor = factor == 7 ? 2 : factor + 1;
  }
  final e = 11 - suma % 11;
  return partes[1] == (e == 11 ? '0' : e == 10 ? 'K' : '$e');
}

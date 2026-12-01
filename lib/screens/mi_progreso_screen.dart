/// lib/screens/mi_progreso_screen.dart
///
/// "Mi progreso": las evaluaciones del gimnasio (preparación física) del
/// paciente o de la persona que cuida. Cada medida con su curva y la
/// diferencia con la evaluación anterior. Backend ICA: GET /api/paciente/progreso
library;

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import '../i18n/idioma.dart';
import '../services/http_sesion.dart' as http;
import '../services/storage_service.dart';

/// Botón bajo "Mi ficha clínica": aparece SOLO si hay evaluaciones del gimnasio.
class BotonMiProgreso extends StatefulWidget {
  final String? rutPaciente;
  const BotonMiProgreso({super.key, this.rutPaciente});
  @override
  State<BotonMiProgreso> createState() => _BotonMiProgresoState();
}

class _BotonMiProgresoState extends State<BotonMiProgreso> {
  bool _hay = false;

  @override
  void initState() {
    super.initState();
    _ver();
  }

  Future<void> _ver() async {
    try {
      final token = await StorageService.obtenerToken();
      final q = widget.rutPaciente != null ? '?rut_paciente=${Uri.encodeQueryComponent(widget.rutPaciente!)}' : '';
      final res = await http.get(Uri.parse('${AppConfig.progresoEndpoint}$q'),
          headers: {if (token != null) 'Authorization': 'Bearer $token'});
      if (res.statusCode != 200) return;
      final d = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final hay = (d['evaluaciones'] as List<dynamic>? ?? []).isNotEmpty;
      if (mounted && hay) setState(() => _hay = true);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (!_hay) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: ListTile(
          leading: const Text('🏋️', style: TextStyle(fontSize: 28)),
          title: Text(tr('Mi evaluación del gimnasio'), style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(tr('Tu progreso en cada evaluación')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => MiProgresoScreen(rutPaciente: widget.rutPaciente))),
        ),
      ),
    );
  }
}

class MiProgresoScreen extends StatefulWidget {
  final String? rutPaciente;
  const MiProgresoScreen({super.key, this.rutPaciente});
  @override
  State<MiProgresoScreen> createState() => _MiProgresoScreenState();
}

class _MiProgresoScreenState extends State<MiProgresoScreen> {
  late Future<Map<String, dynamic>> _datos;

  @override
  void initState() {
    super.initState();
    _datos = _cargar();
  }

  Future<Map<String, dynamic>> _cargar() async {
    final token = await StorageService.obtenerToken();
    final q = widget.rutPaciente != null ? '?rut_paciente=${Uri.encodeQueryComponent(widget.rutPaciente!)}' : '';
    final res = await http.get(Uri.parse('${AppConfig.progresoEndpoint}$q'),
        headers: {if (token != null) 'Authorization': 'Bearer $token'});
    if (res.statusCode != 200) throw Exception(tr('No se pudo cargar tu progreso'));
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  String _fecha(String f) {
    final d = DateTime.tryParse(f);
    return d == null ? f : DateFormat('d MMM yy', Idioma.actual.value).format(d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Mi progreso'))),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _datos,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text(snap.error.toString().replaceFirst('Exception: ', '')));
          }
          final d = snap.data!;
          final evals = (d['evaluaciones'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final campos = (d['campos'] as Map<String, dynamic>? ?? {});
          if (evals.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Text(tr('Aún no tienes evaluaciones del gimnasio. Aparecerán aquí después de tu primera evaluación.'),
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[700])),
            );
          }
          final medidas = campos.keys.where((k) => evals.any((e) => (e['datos'] as Map?)?[k] != null)).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (d['requiere_medico'] == true)
                Card(
                  color: const Color(0xFFFFFBEB),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(tr('⚠️ Antes de subir la exigencia, consulta con tu médico (lo indicó tu evaluación de ingreso).'),
                        style: const TextStyle(color: Color(0xFF92400E))),
                  ),
                ),
              if ((d['objetivo'] ?? '').toString().isNotEmpty)
                Text('🎯 ${d['objetivo']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              if (d['proxima'] != null)
                Text(trp('Próxima evaluación: {0}', [_fecha(d['proxima'].toString())]),
                    style: TextStyle(color: Colors.grey[700])),
              const SizedBox(height: 12),
              for (final m in medidas) _Medida(
                etiqueta: (campos[m] as Map)['etiqueta'].toString(),
                unidad: (campos[m] as Map)['unidad'].toString(),
                puntos: [
                  for (final e in evals)
                    if ((e['datos'] as Map?)?[m] != null)
                      MapEntry(_fecha(e['fecha'].toString()), ((e['datos'] as Map)[m] as num).toDouble()),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Medida extends StatelessWidget {
  final String etiqueta;
  final String unidad;
  final List<MapEntry<String, double>> puntos;
  const _Medida({required this.etiqueta, required this.unidad, required this.puntos});

  String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final ultimo = puntos.last.value;
    final dif = puntos.length > 1 ? ultimo - puntos[puntos.length - 2].value : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(etiqueta, style: const TextStyle(fontWeight: FontWeight.w700))),
                Text('${_num(ultimo)} $unidad', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                if (dif != null && dif != 0)
                  Text('  (${dif > 0 ? '+' : ''}${_num(dif)})', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
            if (puntos.length > 1) ...[
              const SizedBox(height: 8),
              SizedBox(height: 60, width: double.infinity, child: CustomPaint(painter: _Curva(puntos.map((p) => p.value).toList()))),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(puntos.first.key, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                  Text(puntos.last.key, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Curva extends CustomPainter {
  final List<double> v;
  _Curva(this.v);
  @override
  void paint(Canvas canvas, Size size) {
    final lo = v.reduce((a, b) => a < b ? a : b), hi = v.reduce((a, b) => a > b ? a : b);
    final rango = (hi - lo) == 0 ? 1.0 : hi - lo;
    Offset p(int i) => Offset(size.width * i / (v.length - 1), size.height - 6 - (size.height - 12) * (v[i] - lo) / rango);
    final linea = Paint()
      ..color = const Color(0xFF1A3B8C)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final camino = Path()..moveTo(p(0).dx, p(0).dy);
    for (var i = 1; i < v.length; i++) {
      camino.lineTo(p(i).dx, p(i).dy);
    }
    canvas.drawPath(camino, linea);
    final punto = Paint()..color = const Color(0xFF1A3B8C);
    for (var i = 0; i < v.length; i++) {
      canvas.drawCircle(p(i), 3.5, punto);
    }
  }

  @override
  bool shouldRepaint(covariant _Curva old) => old.v != v;
}

/// lib/widgets/resumen_salud.dart
///
/// Resumen de la pantalla inicial de la ficha (propia y de quien se cuida).
/// Cada línea se muestra solo si dice algo útil:
///   - Alergias: siempre (en una urgencia, "sin alergias" también es dato).
///   - Medicamentos habituales y enfermedades crónicas: solo si hay.
///   - Sin nada registrado: una sola línea.
///   - Gimnasio, solo si tiene evaluaciones: resultado del PAR-Q+ (apto o
///     consultar al médico), próxima evaluación y su evolución (las medidas
///     que cambiaron desde la evaluación anterior). Toca y abre su progreso.
library;

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import '../i18n/idioma.dart';
import '../screens/mi_progreso_screen.dart';
import '../services/http_sesion.dart' as http;
import '../services/storage_service.dart';

class ResumenSalud extends StatefulWidget {
  final Map<String, dynamic> antecedentes;
  final String? rutPaciente;
  final VoidCallback? onVerTodo;
  final bool propia; // false: ficha de alguien que se cuida ("sus antecedentes")
  const ResumenSalud({super.key, required this.antecedentes, this.rutPaciente, this.onVerTodo, this.propia = true});
  @override
  State<ResumenSalud> createState() => _ResumenSaludState();
}

class _ResumenSaludState extends State<ResumenSalud> {
  Map<String, dynamic>? _gym;

  // Medidas que se muestran en la evolución, en este orden (máx. 2)
  static const _prioridad = ['caminata_6min', 'sentarse_30s', 'dinamometro', 'peso', 'cintura', 'equilibrio'];

  @override
  void initState() {
    super.initState();
    _cargarGym();
  }

  Future<void> _cargarGym() async {
    try {
      final token = await StorageService.obtenerToken();
      final q = widget.rutPaciente != null ? '?rut_paciente=${Uri.encodeQueryComponent(widget.rutPaciente!)}' : '';
      final res = await http.get(Uri.parse('${AppConfig.progresoEndpoint}$q'),
          headers: {if (token != null) 'Authorization': 'Bearer $token'});
      if (res.statusCode != 200) return;
      final d = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if ((d['evaluaciones'] as List<dynamic>? ?? []).isNotEmpty && mounted) setState(() => _gym = d);
    } catch (_) {}
  }

  List<String> _items(String k) => (widget.antecedentes[k] as List<dynamic>? ?? [])
      .map((x) => x is Map ? (x['descripcion'] ?? '').toString() : x.toString())
      .where((x) => x.trim().isNotEmpty)
      .toList();

  String _num(num v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  /// "Caminata de 6 minutos 455 m (+35)" para las medidas que cambiaron.
  String? _evolucion(Map<String, dynamic> d) {
    final ev = (d['evaluaciones'] as List<dynamic>).cast<Map<String, dynamic>>();
    if (ev.length < 2) return null;
    final ult = Map<String, dynamic>.from(ev.last['datos'] as Map? ?? {});
    final ant = Map<String, dynamic>.from(ev[ev.length - 2]['datos'] as Map? ?? {});
    final campos = Map<String, dynamic>.from(d['campos'] as Map? ?? {});
    final partes = <String>[];
    for (final k in _prioridad) {
      if (partes.length >= 2) break;
      final a = ant[k], b = ult[k];
      if (a is! num || b is! num || a == b) continue;
      final c = Map<String, dynamic>.from(campos[k] as Map? ?? {});
      final dif = b - a;
      partes.add('${c['etiqueta'] ?? k} ${_num(b)} ${c['unidad'] ?? ''} (${dif > 0 ? '+' : ''}${_num(dif)})');
    }
    return partes.isEmpty ? null : partes.join(' · ');
  }

  Widget _linea(String texto, {Color color = const Color(0xFF334155), bool fuerte = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(texto, style: TextStyle(color: color, fontSize: 14.5, fontWeight: fuerte ? FontWeight.w700 : FontWeight.w500)),
      );

  @override
  Widget build(BuildContext context) {
    final alergias = _items('alergia');
    final meds = _items('medicamento_habitual');
    final cronicas = _items('enfermedad_cronica');
    final nada = alergias.isEmpty && meds.isEmpty && cronicas.isEmpty;
    final g = _gym;
    String? proxima;
    if (g?['proxima'] != null) {
      final f = DateTime.tryParse(g!['proxima'].toString());
      if (f != null) proxima = DateFormat('d MMM', Idioma.actual.value).format(f);
    }
    final evolucion = g == null ? null : _evolucion(g);

    return Card(
      color: const Color(0xFFFFFDF0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFFDE68A)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (nada)
              _linea(tr('Sin alergias, medicamentos ni enfermedades crónicas registradas'))
            else ...[
              if (alergias.isEmpty)
                _linea(tr('Sin alergias conocidas'))
              else
                // Con alergias: franja roja bien visible (es lo primero que importa en una urgencia)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFDC2626), width: 1.5),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('⚠️', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('ALÉRGICO A'),
                                style: const TextStyle(color: Color(0xFF991B1B), fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                            Text(alergias.join(', '),
                                style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 17, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (meds.isNotEmpty) _linea('💊 ${meds.join(', ')}', color: const Color(0xFF1E40AF)),
              if (cronicas.isNotEmpty) _linea('🩺 ${cronicas.join(', ')}', color: const Color(0xFF065F46)),
            ],
            if (g != null)
              InkWell(
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => MiProgresoScreen(rutPaciente: widget.rutPaciente))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _linea(
                      g['requiere_medico'] == true
                          ? tr('🏋️ Consulta a tu médico antes de subir la exigencia')
                          : (proxima != null
                              ? trp('🏋️ Apto para ejercicio · próxima evaluación {0}', [proxima])
                              : tr('🏋️ Apto para ejercicio')),
                      color: g['requiere_medico'] == true ? const Color(0xFF92400E) : const Color(0xFF334155),
                    ),
                    if (evolucion != null) _linea('📈 $evolucion', color: const Color(0xFF0F766E)),
                  ],
                ),
              ),
            if (widget.onVerTodo != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: widget.onVerTodo,
                    child: Text(widget.propia ? tr('Ver todos mis antecedentes →') : tr('Ver todos sus antecedentes →'))),
              ),
          ],
        ),
      ),
    );
  }
}

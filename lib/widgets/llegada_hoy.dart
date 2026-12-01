/// lib/widgets/llegada_hoy.dart
///
/// "Llegué": aparece SOLO cuando el paciente tiene una hora presencial hoy y
/// está entre 1 hora antes y el término de la sesión (cualquier servicio:
/// médico, kinesiología, gimnasio…). Un toque abre la cámara, lee el QR de
/// recepción y queda la llegada. Sin hora en ese rato no se muestra nada.
library;

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../i18n/idioma.dart';
import '../services/agenda_service.dart';

class LlegadaHoy extends StatefulWidget {
  final String? rutPaciente;
  const LlegadaHoy({super.key, this.rutPaciente});
  @override
  State<LlegadaHoy> createState() => _LlegadaHoyState();
}

class _LlegadaHoyState extends State<LlegadaHoy> {
  Cita? _cita;
  String? _listo;
  bool _llego = true;

  @override
  void initState() {
    super.initState();
    _buscar();
  }

  Future<void> _buscar() async {
    try {
      final citas = await AgendaService.misCitas(rutPaciente: widget.rutPaciente);
      final c = citas.where((c) => c.llegadaAbierta && !c.llegadaMarcada).toList();
      if (mounted) setState(() => _cita = c.isEmpty ? null : c.first);
    } catch (_) {
      // Sin conexión: no se muestra
    }
  }

  Future<void> _llegue() async {
    final codigo = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const EscanearQrLlegada()));
    if (codigo == null || codigo.isEmpty || !mounted) return;
    try {
      final (msg, llego) = await AgendaService.marcarLlegada(codigo, rutPaciente: widget.rutPaciente);
      if (mounted) setState(() { _listo = msg; _llego = llego; });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_listo != null) {
      return Card(
        color: _llego ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(_llego ? '✅ $_listo\n${tr('Te llamarán por la pantalla.')}' : '🧾 $_listo',
              style: TextStyle(
                  color: _llego ? const Color(0xFF166534) : const Color(0xFF92400E), fontWeight: FontWeight.w600)),
        ),
      );
    }
    final c = _cita;
    if (c == null) return const SizedBox.shrink();
    return Card(
      color: const Color(0xFFEFF6FF),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Tu hora de hoy'), style: const TextStyle(fontSize: 13, color: Color(0xFF1E40AF))),
            const SizedBox(height: 4),
            Text('${c.horaVer} · ${c.profesional}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _llegue,
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(tr('Llegué — escanear QR de recepción')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lee el QR de recepción y devuelve su texto.
class EscanearQrLlegada extends StatefulWidget {
  const EscanearQrLlegada({super.key});
  @override
  State<EscanearQrLlegada> createState() => _EscanearQrLlegadaState();
}

class _EscanearQrLlegadaState extends State<EscanearQrLlegada> {
  bool _listo = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Escanea el QR de recepción'))),
      body: MobileScanner(onDetect: (capture) {
        if (_listo || capture.barcodes.isEmpty) return;
        final v = capture.barcodes.first.rawValue;
        if (v == null || v.isEmpty) return;
        _listo = true;
        Navigator.of(context).pop(v);
      }),
    );
  }
}

/// lib/screens/agenda_tab_unificada.dart
///
/// Pestaña "Agenda" (5° botón de abajo): agendar horas NUEVAS y administrar
/// las ya agendadas (cambiar de hora o cancelar). El seguimiento de las
/// citas (mapa, código, tiempo de llegada) vive en Recordatorios.
///
/// Funciona según la carpeta de arriba: en la propia, tus horas; en la de
/// una persona cuidada, las de ella (cualquier nivel de acceso: agendar no
/// expone la ficha clínica). Backend de ICA: /api/paciente/citas.
///
/// Reglas (las aplica el backend; aquí solo se muestran):
/// - Cambiar o cancelar: hasta 24 h antes. Después, llamando al centro.
/// - Cancelar: solo presenciales. Las pagadas en línea (domicilio,
///   telemedicina) solo se cambian de hora.
library;

import '../widgets/tarjetas.dart';
import 'package:intl/intl.dart';
import '../i18n/idioma.dart';
import 'package:flutter/material.dart';
import '../models/carpeta_activa.dart';
import '../services/agenda_service.dart';
import '../widgets/tarjeta_visita_domicilio.dart';
import 'agendar_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'mi_progreso_screen.dart';

const _azul = Color(0xFF1A3B8C);

class AgendaTabUnificada extends StatefulWidget {
  final CarpetaActiva carpeta;
  const AgendaTabUnificada({super.key, required this.carpeta});

  @override
  State<AgendaTabUnificada> createState() => _AgendaTabUnificadaState();
}

class _AgendaTabUnificadaState extends State<AgendaTabUnificada> {
  Future<List<Cita>>? _future;

  String? get _rut => widget.carpeta.esPropia ? null : widget.carpeta.rutPaciente;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final f = AgendaService.misCitas(rutPaciente: _rut);
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {}
  }

  void _agendar(String modalidad) {
    Navigator.of(context)
        .push(MaterialPageRoute(
          builder: (_) => AgendarScreen(
            modalidadInicial: modalidad,
            paraNombre: widget.carpeta.esPropia ? null : widget.carpeta.nombreMostrar,
            paraRut: widget.carpeta.esPropia ? null : widget.carpeta.rutPaciente,
          ),
        ))
        .then((_) => _cargar());
  }

  // ── Sala de kinesiología / preparación física ──
  Future<void> _dejarFijo(Cita cita) async {
    try {
      _avisar(await AgendaService.dejarFijo(cita, rutPaciente: _rut));
      _cargar();
    } catch (e) {
      _avisar(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _quitarFijo(HorarioFijo f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('Quitar horario fijo')),
        content: Text(trp('Se anularán tus sesiones futuras de {0}.', [f.texto])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Volver'))),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Quitar'))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await AgendaService.quitarFijo(f, rutPaciente: _rut);
      _avisar(tr('Horario fijo quitado'));
      _cargar();
    } catch (e) {
      _avisar(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _aceptar(HorarioFijo f, String fecha) async {
    try {
      await AgendaService.aceptarAlternativa(f, fecha, rutPaciente: _rut);
      _avisar(tr('Hora reservada'));
      _cargar();
    } catch (e) {
      _avisar(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _marcarLlegada() async {
    final codigo = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const _EscanearLlegada()));
    if (codigo == null || codigo.isEmpty) return;
    try {
      _avisar(await AgendaService.marcarLlegada(codigo, rutPaciente: _rut));
      _cargar();
    } catch (e) {
      _avisar(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Widget _fijos() {
    final fijos = AgendaService.ultimosFijos;
    if (fijos.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(tr('Horario fijo'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        for (final f in fijos)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🔁 ${f.texto}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(f.profesional, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                  for (final a in f.avisos) ...[
                    const SizedBox(height: 8),
                    Text(
                      a['alternativa'] != null
                          ? trp('El {0} no hay cupo a las {1}. ¿Te reservo a las {2}?',
                              [a['fecha'].toString(), a['hora'].toString(), a['alternativa'].toString()])
                          : trp('El {0} no hay cupo a las {1} ni otra hora libre ese día.',
                              [a['fecha'].toString(), a['hora'].toString()]),
                      style: const TextStyle(fontSize: 13, color: Color(0xFFB45309)),
                    ),
                    if (a['alternativa'] != null)
                      TextButton(onPressed: () => _aceptar(f, a['fecha'].toString()), child: Text(tr('Reservar esa hora'))),
                  ],
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      style: TextButton.styleFrom(foregroundColor: Colors.red[700]),
                      onPressed: () => _quitarFijo(f),
                      child: Text(tr('Quitar horario fijo')),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _cancelar(Cita cita) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Cancelar hora')),
        content: Text(trp('¿Cancelar la hora del {0} a las {1} con {2}?', [cita.fechaCorta, cita.hora, cita.profesional])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Volver'))),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('Cancelar hora')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await AgendaService.cancelar(cita, rutPaciente: _rut);
      _avisar(tr('Hora cancelada. Te enviamos la confirmación por correo.'));
    } catch (e) {
      _avisar(e.toString().replaceFirst('Exception: ', ''));
    }
    _cargar();
  }

  Future<void> _cambiar(Cita cita) async {
    final cambiada = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => _CambiarHora(cita: cita, rutPaciente: _rut),
    );
    if (cambiada == true) {
      _avisar(tr('Hora cambiada. Te enviamos la confirmación por correo.'));
      _cargar();
    }
  }

  Widget _acciones(Cita cita) {
    if (!cita.puedeCambiar && !cita.puedeCancelar) {
      return Text(cita.motivo, style: TextStyle(fontSize: 12.5, color: Colors.grey[600]));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (cita.sala && !cita.horarioFijo) ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _dejarFijo(cita),
              icon: const Icon(Icons.repeat, size: 18),
              label: Text(tr('Siempre este día y hora')),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            if (cita.puedeCambiar)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _cambiar(cita),
                  icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                  label: Text(tr('Cambiar hora')),
                ),
              ),
            if (cita.puedeCambiar && cita.puedeCancelar) const SizedBox(width: 8),
            if (cita.puedeCancelar)
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red[700]),
                  onPressed: () => _cancelar(cita),
                  icon: const Icon(Icons.event_busy_outlined, size: 18),
                  label: Text(tr('Cancelar')),
                ),
              ),
          ],
        ),
        if (cita.motivo.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(cita.motivo, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final paraOtro = !widget.carpeta.esPropia;
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(paraOtro ? trp('Agendar hora para {0}', [widget.carpeta.nombreMostrar]) : tr('Agendar hora'),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _azul)),
          const SizedBox(height: 10),
          GrillaOpciones(opciones: [
            TarjetaOpcion(icono: '🏠', titulo: tr('A domicilio'), sub: tr('Te atienden en casa'),
                onTap: () => _agendar('domicilio')),
            TarjetaOpcion(icono: '🏥', titulo: tr('Presencial'), sub: tr('En un centro'),
                onTap: () => _agendar('presencial')),
            TarjetaOpcion(icono: '📱', titulo: tr('Telemedicina'), sub: tr('Por videollamada'),
                onTap: () => _agendar('telemedicina')),
            TarjetaOpcion(icono: '💻', titulo: tr('Derma online'), sub: tr('Sin hora, con fotos'),
                onTap: () => _agendar('online')),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _marcarLlegada,
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(tr('Marcar mi llegada (QR de recepción)')),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => MiProgresoScreen(rutPaciente: _rut))),
              icon: const Icon(Icons.show_chart),
              label: Text(tr('Mi progreso en el gimnasio')),
            ),
          ),
          const SizedBox(height: 24),
          Text(paraOtro ? trp('Horas agendadas de {0}', [widget.carpeta.nombreMostrar]) : tr('Tus horas agendadas'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          Text(tr('Puedes cambiarlas o cancelarlas hasta 24 horas antes. Kinesiología y gimnasio: hasta que termine tu sesión.'),
              style: TextStyle(fontSize: 12.5, color: Colors.grey[600])),
          const SizedBox(height: 10),
          FutureBuilder<List<Cita>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snap.hasError) {
                return Column(
                  children: [
                    Text(snap.error.toString().replaceFirst('Exception: ', ''),
                        textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[700])),
                    TextButton(onPressed: _cargar, child: Text(tr('Reintentar'))),
                  ],
                );
              }
              final citas = snap.data ?? [];
              if (citas.isEmpty) {
                return Column(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(tr('No hay horas agendadas.'),
                        textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
                  ),
                  _fijos(),
                ]);
              }
              return Column(
                children: [
                  ...citas.map((c) => TarjetaCita(cita: c, onActualizar: _cargar, acciones: _acciones(c))),
                  _fijos(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Elegir día y hora nuevos (mismo profesional, mismo tipo de atención).
class _CambiarHora extends StatefulWidget {
  final Cita cita;
  final String? rutPaciente;
  const _CambiarHora({required this.cita, this.rutPaciente});

  @override
  State<_CambiarHora> createState() => _CambiarHoraState();
}

class _CambiarHoraState extends State<_CambiarHora> {
  static const _dias = 21;
  late final List<DateTime> _fechas;
  late DateTime _fecha;
  Future<List<String>>? _horas;
  String? _hora;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final hoy = DateTime.now();
    _fechas = List.generate(_dias, (i) => DateTime(hoy.year, hoy.month, hoy.day + i));
    _fecha = _fechas.first;
    _cargarHoras();
  }

  String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _cargarHoras() {
    setState(() {
      _hora = null;
      _horas = AgendaService.horasDisponibles(widget.cita, _iso(_fecha));
    });
  }

  Future<void> _confirmar() async {
    if (_hora == null) return;
    setState(() { _guardando = true; _error = null; });
    try {
      await AgendaService.reprogramar(widget.cita, _iso(_fecha), _hora!, rutPaciente: widget.rutPaciente);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() { _guardando = false; _error = e.toString().replaceFirst('Exception: ', ''); });
      _cargarHoras();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Cambiar hora'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text('${widget.cita.profesional} · ${widget.cita.tipoTexto}',
                style: TextStyle(color: Colors.grey[700])),
            Text(trp('Hora actual: {0} a las {1}', [widget.cita.fechaCorta, widget.cita.hora]),
                style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            const SizedBox(height: 14),
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _fechas.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final d = _fechas[i];
                  final activo = d == _fecha;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () { _fecha = d; _cargarHoras(); },
                    child: Container(
                      width: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: activo ? _azul : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: activo ? _azul : const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(DateFormat('EEE', Idioma.actual.value).format(d),
                              style: TextStyle(fontSize: 11, color: activo ? Colors.white : Colors.grey[600])),
                          Text('${d.day}',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                                  color: activo ? Colors.white : Colors.black87)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60, maxHeight: 220),
              child: FutureBuilder<List<String>>(
                future: _horas,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return Text(snap.error.toString().replaceFirst('Exception: ', ''));
                  }
                  final horas = snap.data ?? [];
                  if (horas.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(tr('No hay horas libres este día.'), style: TextStyle(color: Colors.grey[600])),
                    );
                  }
                  return SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: horas.map((h) => ChoiceChip(
                        label: Text(h),
                        selected: _hora == h,
                        onSelected: (_) => setState(() => _hora = h),
                      )).toList(),
                    ),
                  );
                },
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _hora == null || _guardando ? null : _confirmar,
                child: Text(_guardando
                    ? tr('Guardando…')
                    : _hora == null ? tr('Elige una hora') : trp('Cambiar a las {0}', [_hora])),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// Escanea el QR de recepción para marcar la llegada.
class _EscanearLlegada extends StatefulWidget {
  const _EscanearLlegada();
  @override
  State<_EscanearLlegada> createState() => _EscanearLlegadaState();
}

class _EscanearLlegadaState extends State<_EscanearLlegada> {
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

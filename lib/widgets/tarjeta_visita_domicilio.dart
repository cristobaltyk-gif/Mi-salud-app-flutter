/// lib/widgets/tarjeta_visita_domicilio.dart
///
/// Tarjetas de citas agendadas (pestañas Recordatorios y Agenda):
/// - TarjetaCita: cualquier hora (presencial, domicilio, telemedicina).
/// - TarjetaVisitaDomicilio: visita a domicilio con seguimiento — estado,
///   código para el profesional, tiempo de llegada y botón al mapa.
/// Son citas, no ficha clínica.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../i18n/idioma.dart';
import '../services/agenda_service.dart';
import '../screens/reserva_web_screen.dart';
import '../screens/consulta_video_screen.dart';

/// Visita a domicilio: estado, código para el profesional, tiempo de llegada
/// y botón al mapa de seguimiento (se abre dentro de la app).
class TarjetaVisitaDomicilio extends StatelessWidget {
  final VisitaDomicilio visita;
  final Future<void> Function() onActualizar;
  const TarjetaVisitaDomicilio({super.key, required this.visita, required this.onActualizar});

  @override
  Widget build(BuildContext context) {
    final enCamino = visita.estado == 'en_camino';
    final llego = visita.estado == 'en_domicilio';
    final color = llego ? const Color(0xFF166534) : enCamino ? const Color(0xFFB45309) : const Color(0xFF1D4ED8);
    final fondo = llego ? const Color(0xFFF0FDF4) : enCamino ? const Color(0xFFFFFBEB) : const Color(0xFFEFF6FF);
    final titulo = llego
        ? tr('📍 El profesional llegó')
        : enCamino
            ? tr('🚗 Tu profesional va en camino')
            : tr('🏠 Visita a domicilio confirmada');
    final eta = enCamino ? visita.minutosRestantes : null;

    return Card(
      color: fondo,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color)),
            if (eta != null) ...[
              const SizedBox(height: 4),
              Text(trp('Llega en aproximadamente {0} min', [eta]), style: const TextStyle(fontSize: 15)),
            ],
            const SizedBox(height: 6),
            Text('${visita.profesional} · ${visita.fecha} · ${visita.hora}',
                style: TextStyle(color: Colors.grey[800])),
            Text('📍 ${visita.direccion}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            if (visita.codigo != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    Text(tr('Código para el profesional'),
                        style: TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.w600, fontSize: 12)),
                    Text(visita.codigo!,
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800,
                            letterSpacing: 10, color: Color(0xFF14532D))),
                    Text(tr('Entrégaselo cuando llegue'), style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                  ],
                ),
              ),
            ],
            if (!llego) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      // Mapa dentro de la app (WebView), sin salir al navegador
                      onPressed: () async {
                        await Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => ReservaWebScreen(
                            url: Uri.parse(visita.link),
                            titulo: enCamino ? tr('Tu profesional va en camino') : tr('Seguimiento de tu visita'),
                          ),
                        ));
                        await onActualizar();
                      },
                      icon: const Icon(Icons.map_outlined),
                      label: Text(tr('Ver en el mapa')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: tr('Actualizar'),
                    onPressed: onActualizar,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}



/// Hora agendada. Si es a domicilio y ya tiene seguimiento, muestra la
/// tarjeta de la visita (código, mapa, tiempo de llegada).
class TarjetaCita extends StatelessWidget {
  final Cita cita;
  final Future<void> Function() onActualizar;
  /// Botones de abajo (Cambiar hora / Cancelar) — solo en la pestaña Agenda.
  final Widget? acciones;
  /// Hora del propio paciente (no de alguien a quien cuida): solo él entra a su videollamada.
  final bool propia;
  const TarjetaCita({super.key, required this.cita, required this.onActualizar, this.acciones, this.propia = true});

  @override
  Widget build(BuildContext context) {
    final visita = cita.visita;
    if (visita != null && acciones == null) {
      return TarjetaVisitaDomicilio(visita: visita, onActualizar: onActualizar);
    }
    final confirmada = cita.estado == 'confirmada';
    final porConfirmar = cita.estado == 'por_confirmar';
    // Videollamada con pago pendiente: tocar la cita lleva a pagarla
    final irAPagar = cita.pagoPendiente && cita.pagoUrl != null
        ? () => launchUrl(Uri.parse(cita.pagoUrl!), mode: LaunchMode.inAppBrowserView)
        : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFBFDBFE)),
      ),
      child: InkWell(
        onTap: irAPagar,
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('${cita.fechaCorta} · ${cita.horaVer.isNotEmpty ? cita.horaVer : cita.hora}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF1A3B8C))),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: cita.pagoPendiente || porConfirmar
                        ? const Color(0xFFFFFBEB)
                        : confirmada ? const Color(0xFFF0FDF4) : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cita.pagoPendiente
                        ? tr('Pendiente de pago')
                        : porConfirmar ? tr('Por confirmar') : confirmada ? tr('Confirmada') : tr('Reservada'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: cita.pagoPendiente || porConfirmar
                          ? const Color(0xFFB45309)
                          : confirmada ? const Color(0xFF166534) : const Color(0xFF1D4ED8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(cita.profesional, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              [cita.tipoTexto, if (cita.centro.isNotEmpty) cita.centro].join(' · '),
              style: TextStyle(color: Colors.grey[700], fontSize: 13),
            ),
            if (cita.direccion.isNotEmpty)
              Text('📍 ${cita.direccion}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            if (cita.horarioFijo)
              Text(tr('🔁 Horario fijo'), style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            if (cita.paquete != null)
              Text(trp('🎟 {0}: quedan {1} de {2} sesiones', [
                cita.paquete!['nombre'].toString(),
                '${cita.paquete!['saldo']}',
                '${cita.paquete!['sesiones']}',
              ]), style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            if (cita.pago == 'efectivo')
              Text(tr('💵 Pago en efectivo al profesional'), style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            if (cita.pago == 'mensual')
              Text(tr('🗓 Convenio mensual'), style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            if (cita.tipo == 'telemedicina' && propia && cita.salaAbre != null) ...[
              const SizedBox(height: 12),
              BotonEntrarVideo(cita: cita),
            ],
            if (acciones != null) ...[
              const SizedBox(height: 12),
              acciones!,
            ],
          ],
        ),
      ),
      ),
    );
  }
}

/// "Entrar a la consulta": se habilita solo cuando la sala está abierta
/// (se revisa cada 30 s) y con un toque abre el video.
class BotonEntrarVideo extends StatefulWidget {
  final Cita cita;
  const BotonEntrarVideo({super.key, required this.cita});
  @override
  State<BotonEntrarVideo> createState() => _BotonEntrarVideoState();
}

class _BotonEntrarVideoState extends State<BotonEntrarVideo> {
  Timer? _reloj;

  /// Avisos de la consulta (los calcula el servidor). Cerrada por atraso: se reprograma
  /// con "Cambiar" de la cita (el servidor la deja cambiar sin la regla de 24 h).
  String _aviso(String estado) {
    switch (estado) {
      case 'medico_atrasado':
        return tr('⏰ Médico atrasado');
      case 'medico_en_otra':
        return tr('⏳ El médico está atendiendo a otro paciente');
      case 'cerrada_atraso':
        return tr('❌ Se cerró tu consulta por atraso. Puedes reprogramarla (sin devolución).');
      default:
        return '';
    }
  }

  @override
  void initState() {
    super.initState();
    _reloj = Timer.periodic(const Duration(seconds: 30), (_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final abierta = widget.cita.salaAbierta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFF97316),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: abierta
              ? () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ConsultaVideoScreen(cita: widget.cita)))
              : null,
          icon: const Text('🎥', style: TextStyle(fontSize: 18)),
          label: Text(tr('Entrar a la consulta'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ),
        if (widget.cita.pagoPendiente) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(tr('💳 Pago pendiente: debes pagar antes de poder entrar a la consulta.'),
                style: const TextStyle(color: Color(0xFF9A3412), fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          if (widget.cita.pagoUrl != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinedButton(
                onPressed: () => launchUrl(Uri.parse(widget.cita.pagoUrl!), mode: LaunchMode.inAppBrowserView),
                child: Text(tr('Pagar')),
              ),
            ),
        ],
        if (!abierta && widget.cita.salaEstado != 'cerrada_atraso' && !widget.cita.pagoPendiente)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(tr('Se habilita 10 minutos antes de tu hora.'),
                style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ),
        if (_aviso(widget.cita.salaEstado).isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_aviso(widget.cita.salaEstado),
                style: const TextStyle(color: Color(0xFF9A3412), fontSize: 13, fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}

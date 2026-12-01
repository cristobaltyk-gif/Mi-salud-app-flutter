/// lib/screens/ficha_tab_cuidado.dart
///
/// Pestaña "Ficha" de FichaCuidadoScreen: contenido clínico según el
/// nivel de acceso autorizado (medicamentos / indicaciones / completo).
/// No incluye recordatorios ni "Autorizar médico" — cada uno vive en su
/// propio archivo/pestaña (ver recordatorios_tab_cuidado.dart y
/// autorizar_tab_cuidado.dart). El historial de consultas (nivel
/// completo) tampoco se lista acá directo — es una tarjeta-link hacia
/// HistorialConsultasCuidadoScreen, para no obnubilar esta pantalla si
/// el paciente tiene muchas consultas.
library;

import 'package:flutter/material.dart';
import '../i18n/idioma.dart';
import '../models/ficha_cuidado.dart';
import '../widgets/estado_vacio.dart';
import 'historial_consultas_cuidado_screen.dart';
import '../widgets/resumen_salud.dart';
import 'ficha_screen.dart' show AntecedentesScreen;

class TabFichaCuidado extends StatelessWidget {
  final FichaCuidado ficha;
  final String rutPaciente;
  const TabFichaCuidado({super.key, required this.ficha, required this.rutPaciente});

  @override
  Widget build(BuildContext context) {
    if (ficha.esMedicamentos) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          EstadoVacio(texto: tr('Este nivel de acceso solo autoriza ver medicamentos y controles.\nRevisa la pestaña "Recordatorios".')),
        ],
      );
    }

    if (ficha.esIndicaciones) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            tr('Acceso autorizado: indicaciones'),
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          const SizedBox(height: 12),
          if (ficha.eventosConIndicaciones.isEmpty)
            EstadoVacio(texto: tr('Sin indicaciones registradas'))
          else
            ...ficha.eventosConIndicaciones.map((ev) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ev.fecha, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                        const SizedBox(height: 6),
                        Text(ev.indicaciones, style: const TextStyle(height: 1.4)),
                      ],
                    ),
                  ),
                )),
        ],
      );
    }

    if (ficha.esCompleto) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            tr('Acceso autorizado: completo'),
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          const SizedBox(height: 12),

          if (ficha.antecedentes != null) ...[
            ResumenSalud(
              antecedentes: ficha.antecedentes!,
              rutPaciente: rutPaciente,
              propia: false,
              onVerTodo: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => AntecedentesScreen(antecedentes: ficha.antecedentes!, titulo: tr('Sus antecedentes')))),
            ),
            const SizedBox(height: 16),
          ],

          _TarjetaHistorialLink(ficha: ficha, rutPaciente: rutPaciente),
        ],
      );
    }

    return Center(child: Text(tr('Nivel de acceso no reconocido')));
  }
}

/// Tarjeta-link hacia el historial completo de consultas — mismo
/// patrón visual que "Mi ficha clínica" en el dashboard propio.
class _TarjetaHistorialLink extends StatelessWidget {
  final FichaCuidado ficha;
  final String rutPaciente;
  const _TarjetaHistorialLink({required this.ficha, required this.rutPaciente});

  @override
  Widget build(BuildContext context) {
    final n = ficha.totalConsultas ?? ficha.eventos.length;
    final subtitulo = n == 0
        ? tr('Sin consultas registradas')
        : (n == 1 ? tr('1 consulta registrada') : trp('{0} consultas registradas', [n]));

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => HistorialConsultasCuidadoScreen(
                rutPaciente: rutPaciente,
                nombrePaciente: ficha.paciente.nombreCompleto,
                eventos: ficha.eventos,
                hayMas: ficha.hayMas,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.history, color: Color(0xFF0F766E)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('Historial de consultas'),
                        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF134E4A))),
                    const SizedBox(height: 2),
                    Text(subtitulo, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}


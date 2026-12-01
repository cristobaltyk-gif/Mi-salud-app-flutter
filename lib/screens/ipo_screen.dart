/// lib/screens/ipo_screen.dart
///
/// Ipo dentro de la app: abre app.icarticular.cl?modo=app&motivo=dolor en una
/// vista web. Ipo pregunta por el dolor, propone los exámenes y deja la orden;
/// desde él, el paciente puede pasar a Sophia (evidencia) o a Ica (hora).
/// - Cuando la página avisa "listo", la app le entrega los datos del paciente
///   (nombre, RUT, correo, edad, sexo) y el código de MiSalud para que la orden
///   quede grabada en su ficha. Así no se los vuelven a preguntar.
/// - "terminado" trae la orden (PDF en base64): se guarda y se abre.
/// - "cerrar" (la ✕ de Ipo) vuelve a la app.
/// Sin micrófono en la vista web, Ipo funciona con botones y escribiendo.
library;

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../config/app_config.dart';
import '../i18n/idioma.dart';
import '../services/http_sesion.dart' as http;
import '../services/storage_service.dart';

class IpoScreen extends StatefulWidget {
  const IpoScreen({super.key});
  static const String url = 'https://app.icarticular.cl/?modo=app&motivo=dolor';
  @override
  State<IpoScreen> createState() => _IpoScreenState();
}

class _IpoScreenState extends State<IpoScreen> {
  late final WebViewController _web;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('MiSaludApp', onMessageReceived: (m) => _alMensaje(m.message))
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) {
        if (mounted) setState(() => _cargando = false);
      }))
      ..loadRequest(Uri.parse(IpoScreen.url));
  }

  Future<Map<String, dynamic>> _datosPaciente() async {
    final token = await StorageService.obtenerToken();
    final h = {if (token != null) 'Authorization': 'Bearer $token', 'Content-Type': 'application/json'};
    final datos = <String, dynamic>{'quien': 'HypokratIA'};
    try {
      final r = await http.get(Uri.parse(AppConfig.meEndpoint), headers: h);
      if (r.statusCode == 200) {
        final p = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
        datos['nombre'] = [p['nombre'], p['apellido_paterno'] ?? p['apellido'], p['apellido_materno']]
            .where((x) => x != null && x.toString().trim().isNotEmpty).join(' ');
        datos['rut'] = p['rut'];
        datos['email'] = p['email'];
        datos['sexo'] = p['sexo'];
        final fn = DateTime.tryParse('${p['fecha_nacimiento'] ?? ''}');
        if (fn != null) {
          final hoy = DateTime.now();
          var edad = hoy.year - fn.year;
          if (hoy.month < fn.month || (hoy.month == fn.month && hoy.day < fn.day)) edad--;
          datos['edad'] = edad;
        }
      }
    } catch (_) {}
    try {
      // Código cifrado de MiSalud: con él, la orden queda grabada en la ficha
      final r = await http.post(Uri.parse('${AppConfig.authBase}/asistente/codigo'), headers: h);
      if (r.statusCode == 200) datos['codigo'] = (jsonDecode(r.body) as Map)['codigo'];
    } catch (_) {}
    return datos;
  }

  Future<void> _alMensaje(String texto) async {
    Map<String, dynamic> m;
    try {
      m = jsonDecode(texto) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (m['fuente'] != 'ica-asistente') return;
    switch (m['tipo']) {
      case 'listo':
        final datos = await _datosPaciente();
        await _web.runJavaScript('window.recibirPacienteApp && window.recibirPacienteApp(${jsonEncode(datos)});');
        break;
      case 'terminado':
        final b64 = (m['orden'] ?? '').toString();
        if (b64.isNotEmpty) {
          try {
            final dir = await getTemporaryDirectory();
            final f = File('${dir.path}/orden_ipo_${DateTime.now().millisecondsSinceEpoch}.pdf');
            await f.writeAsBytes(base64Decode(b64));
            await OpenFile.open(f.path);
          } catch (_) {}
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(b64.isNotEmpty ? tr('Tu orden quedó en tu ficha.') : tr('Listo.'))));
          Navigator.of(context).pop();
        }
        break;
      case 'cerrar':
        if (mounted) Navigator.of(context).pop();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Ipo · dolor y exámenes'))),
      body: Stack(
        children: [
          WebViewWidget(controller: _web),
          if (_cargando) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

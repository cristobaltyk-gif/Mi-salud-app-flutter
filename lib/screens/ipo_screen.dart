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
/// - Voz: la vista web no tiene micrófono. La página pide "escuchar" y es el
///   teléfono el que escucha (speech_to_text) y le devuelve el texto
///   (window.__vozApp). El permiso de micrófono se pide una vez, para la app.
/// - Sin "Comenzar": la vista deja sonar el audio sin toque, así Ipo parte solo.
library;

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../config/app_config.dart';
import '../i18n/idioma.dart';
import '../services/http_sesion.dart' as http;
import '../services/storage_service.dart';

class IpoScreen extends StatefulWidget {
  /// motivo "dolor": Ipo. "profundizar": Sophia explica con evidencia el
  /// diagnóstico y el tratamiento de una atención (sin nombre ni RUT).
  final String motivo;
  final String diagnostico;
  final String tratamiento;
  const IpoScreen({super.key, this.motivo = 'dolor', this.diagnostico = '', this.tratamiento = ''});

  /// Sophia, para profundizar en una atención
  const IpoScreen.sophia({super.key, required this.diagnostico, this.tratamiento = ''}) : motivo = 'profundizar';

  static const String base = 'https://app.icarticular.cl/?modo=app&motivo=';
  @override
  State<IpoScreen> createState() => _IpoScreenState();
}

class _IpoScreenState extends State<IpoScreen> {
  late final WebViewController _web;
  bool _cargando = true;
  final SpeechToText _stt = SpeechToText();
  bool _sttListo = false;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('MiSaludApp', onMessageReceived: (m) => _alMensaje(m.message))
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) {
        if (mounted) setState(() => _cargando = false);
      }))
      ..loadRequest(Uri.parse('${IpoScreen.base}${widget.motivo}'));
    // Que Ipo pueda hablar sin que el paciente toque "Comenzar"
    final plataforma = _web.platform;
    if (plataforma is AndroidWebViewController) {
      plataforma.setMediaPlaybackRequiresUserGesture(false);
    }
  }

  @override
  void dispose() {
    _stt.cancel();
    super.dispose();
  }

  Future<void> _js(String codigo) async {
    try {
      await _web.runJavaScript('window.__vozApp && window.__vozApp.$codigo;');
    } catch (_) {}
  }

  Future<bool> _prepararVoz() async {
    if (_sttListo) return true;
    _sttListo = await _stt.initialize(
      onStatus: (estado) {
        if (estado == 'listening') _js('inicio()');
        if (estado == 'done' || estado == 'notListening') _js('fin()');
      },
      onError: (e) {
        final m = e.errorMsg;
        _js("error('${m.contains('permission') ? 'not-allowed' : m.contains('network') ? 'network' : 'no-speech'}')");
      },
    );
    return _sttListo;
  }

  Future<void> _voz(Map<String, dynamic> m) async {
    switch (m['accion']) {
      case 'permiso':
        final ok = await _prepararVoz();
        await _js('permiso($ok)');
        break;
      case 'escuchar':
        if (!await _prepararVoz()) {
          await _js("error('not-allowed')");
          return;
        }
        if (_stt.isListening) await _stt.cancel();
        await _stt.listen(
          localeId: 'es_CL',
          listenFor: const Duration(seconds: 60),
          pauseFor: const Duration(seconds: 3),
          listenOptions: SpeechListenOptions(partialResults: true, cancelOnError: true),
          onResult: (r) => _js('resultado(${jsonEncode(r.recognizedWords)}, ${r.finalResult})'),
        );
        break;
      case 'parar':
        if (_stt.isListening) await _stt.stop();
        break;
    }
  }

  Future<Map<String, dynamic>> _datosPaciente() async {
    final token = await StorageService.obtenerToken();
    final h = {if (token != null) 'Authorization': 'Bearer $token', 'Content-Type': 'application/json'};
    final datos = <String, dynamic>{'quien': 'HypokratIA'};
    if (widget.diagnostico.isNotEmpty) {
      datos['diagnostico'] = widget.diagnostico;
      datos['tratamiento'] = widget.tratamiento;
    }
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
      case 'voz':
        await _voz(m);
        break;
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
      appBar: AppBar(title: Text(widget.motivo == 'profundizar' ? tr('Sophia · evidencia científica') : tr('Ipo · dolor y exámenes'))),
      body: Stack(
        children: [
          WebViewWidget(controller: _web),
          if (_cargando) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

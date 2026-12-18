/// lib/screens/consulta_video_screen.dart
///
/// Telemedicina: la videollamada con el profesional, con un solo toque desde la cita.
/// Abre la sala del Portal HypokratIA (portal.hipokratia.health/consulta) con la
/// misma sesión de la app: no pide iniciar sesión otra vez ni un segundo botón.
/// La sala la crea y la controla el servidor (pase por hora, cifrada, no se graba).
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../config/app_config.dart';
import '../i18n/idioma.dart';
import '../services/agenda_service.dart';
import '../services/storage_service.dart';

class ConsultaVideoScreen extends StatefulWidget {
  final Cita cita;
  const ConsultaVideoScreen({super.key, required this.cita});

  @override
  State<ConsultaVideoScreen> createState() => _ConsultaVideoScreenState();
}

class _ConsultaVideoScreenState extends State<ConsultaVideoScreen> {
  WebViewController? _web;
  bool _cargando = true;
  bool _sesionPuesta = false;

  @override
  void initState() {
    super.initState();
    _abrir();
  }

  Future<void> _abrir() async {
    // La cámara y el micrófono los pide el sistema; si el paciente no los da,
    // igual entra: verá y escuchará al profesional.
    await [Permission.camera, Permission.microphone].request();

    final token = await StorageService.obtenerToken() ?? '';
    final llave = await StorageService.obtenerLlave() ?? '';
    final rut = await StorageService.obtenerRut() ?? '';
    final nombre = await StorageService.obtenerNombre() ?? '';
    final c = widget.cita;
    final destino = '/consulta?p=${Uri.encodeComponent(c.professional)}'
        '&f=${Uri.encodeComponent(c.fecha)}&h=${Uri.encodeComponent(c.hora)}';

    late final WebViewController web;
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) async {
        if (!_sesionPuesta) {
          // Primera carga (una página liviana del Portal): se deja la sesión de la
          // app en el Portal y se va directo a la sala.
          _sesionPuesta = true;
          await web.runJavaScript(
            'try{'
            'localStorage.setItem("misalud_token",${jsonEncode(token)});'
            '${llave.isNotEmpty ? 'localStorage.setItem("misalud_llave",${jsonEncode(llave)});' : ''}'
            'localStorage.setItem("misalud_paciente",${jsonEncode(jsonEncode({'rut': rut, 'nombre': nombre}))});'
            '}catch(e){}'
            'location.replace(${jsonEncode(destino)});',
          );
          return;
        }
        if (mounted) setState(() => _cargando = false);
      }));

    final plataforma = web.platform;
    if (plataforma is AndroidWebViewController) {
      plataforma.setMediaPlaybackRequiresUserGesture(false);
      // La página de la sala pide cámara y micrófono: se los da la app
      plataforma.setOnPlatformPermissionRequest((pedido) => pedido.grant());
    }

    await web.loadRequest(Uri.parse('${AppConfig.misaludWebUrl}/manifest.webmanifest'));
    if (mounted) setState(() => _web = web);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A3B8C),
        foregroundColor: Colors.white,
        title: Text(tr('Consulta por videollamada')),
      ),
      body: Stack(
        children: [
          if (_web != null) WebViewWidget(controller: _web!),
          if (_cargando)
            const Center(child: CircularProgressIndicator(color: Color(0xFFF97316))),
        ],
      ),
    );
  }
}

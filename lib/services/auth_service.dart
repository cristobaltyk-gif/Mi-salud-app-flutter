/// lib/services/auth_service.dart — v2.0
///
/// Cliente HTTP para auth_router.py.
///
/// v2.0 (alineado con misalud-backend ya corregido — auditoría CRÍTICO-2):
/// /api/auth/buscar y /api/auth/activar cambiaron de contrato. Antes
/// /buscar devolvía {existe, ya_activado, nombre, email} — exponía datos
/// personales de cualquier paciente sin autenticación, dado solo su RUT.
/// Ahora /buscar solo dispara (si corresponde) el envío de un link de
/// activación de un solo uso al correo ya registrado, y responde siempre
/// el mismo mensaje genérico, exista o no el RUT.
///
/// /api/auth/activar ya no existe — se reemplaza por dos pasos, ambos
/// completados en el NAVEGADOR (la app no maneja deep linking del
/// token — no hay signing de producción ni publicación en tiendas aún,
/// se evalúa a futuro): el paciente pide el link desde la app
/// (buscarRut), y completa la activación en el link del correo, en el
/// navegador del teléfono. Después vuelve a la app y hace login normal.
///
/// v2.1 (huella y código al correo, auth_router v2.4):
/// - login() manda la llave del teléfono (si es de confianza entra directo).
///   Si el teléfono es nuevo, el backend manda un código de 6 dígitos al
///   correo: login() devuelve ResultadoLogin con `desafio` y se completa con
///   loginCodigo(). Al completar, el teléfono queda de confianza (llave).
/// - renovar(): después de la huella, sesión nueva con la llave (sin contraseña).
/// - cerrarSesionServidor(): al tocar "Salir", anula la sesión; la llave
///   solo si se eligió "Olvidar este teléfono".
library;

import 'dart:io' show Platform;
import 'package:flutter/services.dart';
import '../i18n/idioma.dart';

import 'dart:convert';
import 'http_sesion.dart' as http;
import '../config/app_config.dart';
import '../models/paciente.dart';
import 'storage_service.dart';

/// Excepción con el mensaje exacto que viene del backend (`detail` de FastAPI).
class AuthException implements Exception {
  final int statusCode;
  final String mensaje;
  AuthException(this.statusCode, this.mensaje);

  @override
  String toString() => mensaje;
}

/// Resultado del login: o ya hay sesión (paciente), o falta el código del correo.
class ResultadoLogin {
  final Paciente? paciente;
  final String? desafio;
  final String? email;
  ResultadoLogin({this.paciente, this.desafio, this.email});
  bool get requiereCodigo => desafio != null;
}

class AuthService {
  /// Nombre real del equipo (p. ej. "Xiaomi Redmi Note 13") para la lista de
  /// teléfonos de confianza y la auditoría: así se ve si la cuenta se abrió en
  /// otro teléfono. Lo informa el propio teléfono (no es prueba de identidad).
  static String? _nombreEquipo;
  static const _canalEquipo = MethodChannel('misalud/equipo');

  static Future<Map<String, String>> _dispositivo() async {
    if (_nombreEquipo == null) {
      String? modelo;
      if (Platform.isAndroid) {
        try {
          modelo = await _canalEquipo.invokeMethod<String>('modelo');
        } catch (_) {}
      }
      _nombreEquipo = (modelo != null && modelo.trim().isNotEmpty)
          ? modelo.trim()
          : (Platform.isAndroid ? 'Teléfono Android' : (Platform.isIOS ? 'iPhone' : 'Teléfono'));
    }
    return {'tipo': 'app', 'nombre_dispositivo': _nombreEquipo!};
  }

  /// La clave con que entró no cumple la regla de clave segura (o es
  /// temporal): antes de seguir se pide una nueva (CambiarClaveScreen).
  static bool debeCambiarClave = false;
  static List<String?> nombresSesion = const [];

  static Future<Paciente> _guardar(Map<String, dynamic> body) async {
    debeCambiarClave = body['debe_cambiar_clave'] == true;
    nombresSesion = [body['nombre'] as String?, body['apellido'] as String?];
    await StorageService.guardarSesion(
      token: body['token'],
      rut: body['rut'],
      nombre: body['nombre'] ?? '',
    );
    await StorageService.guardarLlave(body['llave_dispositivo'] as String?);
    return Paciente.fromLogin(body);
  }

  static Map<String, String> get _headersJson => {
        'Content-Type': 'application/json',
      };

  static String _detailDe(http.Response r) {
    // El cuerpo se lee como UTF-8 (el servidor no declara la codificación y los
    // acentos llegaban mal). Si no trae "detail" (no lo mandó el Portal sino lo que
    // está delante, p. ej. el servidor reiniciándose), se explica en palabras.
    try {
      final body = jsonDecode(utf8.decode(r.bodyBytes));
      final d = body is Map ? body['detail'] : null;
      if (d != null && d.toString().trim().isNotEmpty) return d.toString();
    } catch (_) {}
    if (r.statusCode >= 500) {
      return trp('No pudimos conectar con el servidor. Intenta de nuevo en un momento ({0}).', [r.statusCode]);
    }
    return trp('Error inesperado ({0})', [r.statusCode]);
  }

  /// POST /api/auth/buscar — dispara (si corresponde) el correo de
  /// activación. Respuesta siempre genérica, sin importar si el RUT
  /// existe o no — no se puede usar para enumerar pacientes.
  /// Devuelve el mensaje del backend para mostrarlo tal cual en la UI.
  /// El correo es necesario para el paciente nuevo (RUT sin ficha en el Portal):
  /// ahí la invitación va a ese correo. Si ya tiene ficha, va al correo de la ficha.
  static Future<String> buscarRut(String rut, {String? email}) async {
    final res = await http.post(
      Uri.parse(AppConfig.buscarRutEndpoint),
      headers: _headersJson,
      body: jsonEncode({'rut': rut, if (email != null && email.isNotEmpty) 'email': email}),
    );
    if (res.statusCode != 200) {
      throw AuthException(res.statusCode, _detailDe(res));
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['mensaje'] ??
        tr('Si el RUT corresponde a una ficha registrada, se enviarán instrucciones al correo asociado.');
  }

  /// POST /api/auth/recuperar — ¿Olvidaste tu clave?
  /// Manda la llave del teléfono (si es de confianza el enlace llega directo al
  /// correo de la ficha); si no, los últimos 4 dígitos del teléfono y el número
  /// de la dirección de la ficha. La respuesta es siempre el mismo mensaje.
  static Future<String> recuperarClave(String rut, {String? telefono4, String? numeroDireccion}) async {
    final res = await http.post(
      Uri.parse(AppConfig.recuperarClaveEndpoint),
      headers: _headersJson,
      body: jsonEncode({
        'rut': rut,
        'llave_dispositivo': await StorageService.obtenerLlave(),
        if (telefono4 != null && telefono4.isNotEmpty) 'telefono4': telefono4,
        if (numeroDireccion != null && numeroDireccion.isNotEmpty) 'numero_direccion': numeroDireccion,
      }),
    );
    if (res.statusCode != 200) {
      throw AuthException(res.statusCode, _detailDe(res));
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['mensaje'] ??
        tr('Si tus datos coinciden, te llegará un correo con el enlace para crear tu nueva clave.');
  }

  /// POST /api/auth/login
  /// Lanza AuthException con el detalle exacto:
  ///   404 → "RUT no registrado"
  ///   401 → "Cuenta no activada" | "Contraseña incorrecta"
  static Future<ResultadoLogin> login(String rut, String password) async {
    final res = await http.post(
      Uri.parse(AppConfig.loginEndpoint),
      headers: _headersJson,
      body: jsonEncode({
        'rut': rut,
        'password': password,
        'soporta_codigo': true,
        'llave_dispositivo': await StorageService.obtenerLlave(),
        ...await _dispositivo(),
      }),
    );

    if (res.statusCode != 200) {
      throw AuthException(res.statusCode, _detailDe(res));
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (body['requiere_codigo'] == true) {
      return ResultadoLogin(desafio: body['desafio'] as String?, email: body['email'] as String?);
    }
    return ResultadoLogin(paciente: await _guardar(body));
  }

  /// POST /api/auth/login/codigo — código de 6 dígitos del correo (teléfono nuevo).
  static Future<Paciente> loginCodigo(String desafio, String codigo) async {
    final res = await http.post(
      Uri.parse(AppConfig.loginCodigoEndpoint),
      headers: _headersJson,
      body: jsonEncode({'desafio': desafio, 'codigo': codigo, ...await _dispositivo()}),
    );
    if (res.statusCode != 200) {
      throw AuthException(res.statusCode, _detailDe(res));
    }
    return _guardar(jsonDecode(res.body) as Map<String, dynamic>);
  }

  /// POST /api/auth/renovar — después de la huella: sesión nueva sin contraseña.
  /// Lanza AuthException(403) si el teléfono ya no está vinculado.
  static Future<void> renovar() async {
    final llave = await StorageService.obtenerLlave();
    if (llave == null || llave.isEmpty) {
      throw AuthException(403, tr('Este teléfono no está vinculado'));
    }
    final res = await http.post(
      Uri.parse(AppConfig.renovarEndpoint),
      headers: _headersJson,
      body: jsonEncode({'llave_dispositivo': llave}),
    );
    if (res.statusCode != 200) {
      if (res.statusCode == 403) {
        // Llave anulada (salió, cambió la contraseña o la quitó): vuelve la contraseña
        await StorageService.guardarBiometria(false);
      }
      throw AuthException(res.statusCode, _detailDe(res));
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    await StorageService.guardarSesion(token: body['token'], rut: body['rut'], nombre: body['nombre'] ?? '');
  }

  /// POST /api/auth/dispositivos/vincular — con sesión y la contraseña confirmada,
  /// este teléfono queda de confianza (para activar la huella sin salir).
  static Future<void> vincularTelefono(String password) async {
    final token = await StorageService.obtenerToken();
    final res = await http.post(
      Uri.parse(AppConfig.vincularEndpoint),
      headers: {..._headersJson, 'Authorization': 'Bearer $token'},
      body: jsonEncode({'password': password, ...await _dispositivo()}),
    );
    if (res.statusCode != 200) {
      throw AuthException(res.statusCode, _detailDe(res));
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    await StorageService.guardarLlave(body['llave_dispositivo'] as String?);
  }

  /// POST /api/auth/cambiar-password — el servidor exige la regla de clave
  /// segura, cierra todas las sesiones y quita los teléfonos de confianza:
  /// aquí se borra la sesión y la llave, y hay que entrar con la clave nueva.
  static Future<void> cambiarPassword(String actual, String nueva) async {
    final token = await StorageService.obtenerToken();
    final res = await http.post(
      Uri.parse(AppConfig.cambiarPasswordEndpoint),
      headers: {..._headersJson, 'Authorization': 'Bearer $token'},
      body: jsonEncode({'password_actual': actual, 'nueva_password': nueva}),
    );
    if (res.statusCode != 200) {
      throw AuthException(res.statusCode, _detailDe(res));
    }
    debeCambiarClave = false;
    await StorageService.cerrarSesion();
    await StorageService.guardarLlave(null);
    await StorageService.guardarBiometria(false);
  }

  /// "Salir": anula la sesión en el backend (si falla, igual se sale). La llave
  /// del teléfono solo se anula con olvidar=true ("Olvidar este teléfono").
  static Future<void> cerrarSesionServidor({bool olvidar = false}) async {
    try {
      final token = await StorageService.obtenerToken();
      if (token == null || token.isEmpty) return;
      await http.post(
        Uri.parse(AppConfig.logoutEndpoint),
        headers: {..._headersJson, 'Authorization': 'Bearer $token'},
        body: jsonEncode({
          'llave_dispositivo': await StorageService.obtenerLlave(),
          'olvidar_dispositivo': olvidar,
        }),
      ).timeout(const Duration(seconds: 6));
    } catch (_) {
      // sin conexión: se sale igual
    }
  }

  /// POST /api/auth/eliminar-cuenta — borra la cuenta del Portal (acceso,
  /// recordatorios, cuidadores). La ficha clínica la conserva el centro.
  static Future<String> eliminarCuenta(String password) async {
    final token = await StorageService.obtenerToken();
    final res = await http.post(
      Uri.parse(AppConfig.eliminarCuentaEndpoint),
      headers: {..._headersJson, 'Authorization': 'Bearer $token'},
      body: jsonEncode({'password': password}),
    );
    if (res.statusCode != 200) {
      throw AuthException(res.statusCode, _detailDe(res));
    }
    return (jsonDecode(res.body) as Map<String, dynamic>)['mensaje'] as String? ?? tr('Tu cuenta fue eliminada.');
  }

  /// GET /api/auth/me — requiere token guardado.
  static Future<Paciente> me() async {
    final token = await StorageService.obtenerToken();
    if (token == null) {
      throw AuthException(401, 'No hay sesión activa');
    }

    final res = await http.get(
      Uri.parse(AppConfig.meEndpoint),
      headers: {..._headersJson, 'Authorization': 'Bearer $token'},
    );

    if (res.statusCode != 200) {
      throw AuthException(res.statusCode, _detailDe(res));
    }

    return Paciente.fromMe(jsonDecode(res.body));
  }

  static Future<void> logout({bool olvidar = false}) async {
    await StorageService.cerrarSesion(olvidar: olvidar);
  }
}

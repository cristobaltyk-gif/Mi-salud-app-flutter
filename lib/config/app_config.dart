/// lib/config/app_config.dart
///
/// Configuración central de la app MiSalud.
library;

class AppConfig {
  AppConfig._(); // no instanciable

  static const String backendBaseUrl = 'https://portal-api.hipokratia.health';

  /// URL del frontend web de MiSalud (distinta del backend/API de arriba).
  /// Se usa para armar links que un humano debe abrir en un navegador —
  /// hoy solo el de "acceso médico" (QR/Email), que apunta a la pantalla
  /// MedicoAcceso.jsx del frontend web, la cual valida identidad/RNPI y
  /// luego redirige a clinica.icarticular.cl/acceso-externo.
  ///
  /// FIX: antes compartir_ficha_cuidado_screen.dart armaba este link con
  /// backendBaseUrl por error — el médico terminaba escaneando un QR que
  /// apuntaba a la API (JSON, sin ninguna página que renderizar), lo que
  /// producía una pantalla en blanco al abrir el link. El link por Email
  /// nunca tuvo este problema porque el backend (ficha_compartida_router.py
  /// -> email_service.py) ya arma el link con la URL correcta del lado
  /// del servidor.
  static const String misaludWebUrl = 'https://portal.hipokratia.health';

  /// Backend de ICA (distinto del backend de MiSalud) — usado solo para
  /// descargar PDFs clínicos (Documentospdf/pdfPacienteRouter.py).
  static const String icaBaseUrl = 'https://services.icarticular.cl';

  // --- Endpoints de autenticación (auth_router.py, prefix /api/auth) ---
  static const String authBase = '$backendBaseUrl/api/auth';
  static const String loginEndpoint = '$authBase/login';
  static const String buscarRutEndpoint = '$authBase/buscar';
  static const String recuperarClaveEndpoint = '$authBase/recuperar';   // ¿Olvidaste tu clave?
  static const String registroEndpoint = '$authBase/registro';
  static const String meEndpoint = '$authBase/me';
  static const String loginCodigoEndpoint = '$authBase/login/codigo';   // código del correo (teléfono nuevo)
  static const String renovarEndpoint = '$authBase/renovar';             // sesión nueva después de la huella
  static const String logoutEndpoint = '$authBase/logout';
  static const String vincularEndpoint = '$authBase/dispositivos/vincular'; // huella sin salir
  static const String eliminarCuentaEndpoint = '$authBase/eliminar-cuenta';  // exigencia de Google Play
  static const String privacidadUrl = '$misaludWebUrl/privacidad';
  static const String cambiarPasswordEndpoint = '$authBase/cambiar-password';

  /// v2.0 — reemplazan a activarCuentaEndpoint (POST /api/auth/activar,
  /// ya no existe: exponía datos personales sin auth vía /buscar,
  /// CRÍTICO-2 de la auditoría). El flujo ahora es por link de correo,
  /// de un solo uso — ver auth_service.dart.
  static String activarValidarEndpoint(String token) =>
      '$authBase/activar/validar/$token';
  static const String activarCompletarEndpoint = '$authBase/activar/completar';

  // --- Endpoints de ficha clínica (ficha_router.py, prefix /api/ficha) ---
  static const String fichaBase = '$backendBaseUrl/api/ficha';
  static const String fichaResumenEndpoint = '$fichaBase/resumen';
  static const String fichaExplicarEndpoint = '$fichaBase/explicar'; // SSE
  static String fichaEventoExplicarEndpoint(int eventoId) =>
      '$fichaBase/evento/$eventoId'; // SSE

  /// Visitas a domicilio del paciente (estado, código, tiempo de llegada, link al mapa)
  static const String fichaDomicilioEndpoint = '$fichaBase/domicilio';

  static String fichaCuidadoEndpoint(String rutPaciente) =>
      '$fichaBase/cuidado/$rutPaciente';

  /// Copia cifrada de la ficha para leerla sin internet (copia_cifrada_router.py)
  static const String copiaFichaEndpoint = '$backendBaseUrl/api/copia/ficha';
  /// Copia cifrada de una persona que el usuario cuida (según su nivel de acceso)
  static String copiaCuidadoEndpoint(String rutPaciente) => '$backendBaseUrl/api/copia/cuidado/$rutPaciente';
  /// Notas de consultas sin conexión: se envían al volver la red
  static const String notasOfflineEndpoint = '$backendBaseUrl/api/copia/notas-offline';
  /// Accesos de profesionales en consultas sin conexión (historial de accesos)
  static const String accesosOfflineEndpoint = '$backendBaseUrl/api/copia/accesos-offline';
  /// Traducción al instante (IA) de la ficha que lee un médico, solo a su idioma
  static const String copiaTraducirEndpoint = '$backendBaseUrl/api/copia/traducir';

  // --- Endpoints de PDF clínico (Documentospdf/pdfPacienteRouter.py,
  //     backend de ICA, prefix /api/paciente/pdf) ---
  static String pdfDescargarEndpoint(int eventoId, String tipo, {String? rutPaciente}) {
    final base = '$icaBaseUrl/api/paciente/pdf/$eventoId/$tipo';
    return rutPaciente != null ? '$base?rut_paciente=$rutPaciente' : base;
  }

  // --- Agendar hora (backend de ICA, público): centros por modalidad
  //     ("domicilio" | "presencial") con sus profesionales ---
  static String serviciosCentrosEndpoint(String modalidad) =>
      '$icaBaseUrl/api/servicios/centros?modalidad=$modalidad';

  // --- Citas del paciente (backend de ICA, agenda/paciente_router.py):
  //     ver, cambiar de hora y cancelar. ?rut_paciente= para un cuidado ---
  static const String citasBase = '$icaBaseUrl/api/paciente/citas';
  static String citasEndpoint({String? rutPaciente}) =>
      rutPaciente != null ? '$citasBase?rut_paciente=${Uri.encodeQueryComponent(rutPaciente)}' : citasBase;
  static String citasDisponiblesEndpoint(String professional, String fecha, String tipo) =>
      '$citasBase/disponibles?professional=${Uri.encodeQueryComponent(professional)}&fecha=$fecha&tipo=$tipo';
  static const String citasCancelarEndpoint = '$citasBase/cancelar';
  static const String citasReprogramarEndpoint = '$citasBase/reprogramar';
  static const String citasLlegueEndpoint = '$citasBase/llegue';
  // Horario fijo en la sala (agenda/horario_fijo.py)
  static const String fijoBase = '$icaBaseUrl/api/paciente/fijo';
  // Mi progreso: evaluaciones del gimnasio (modules/preparacion/evaluaciones.py)
  static const String progresoEndpoint = '$icaBaseUrl/api/paciente/progreso';

  // --- Endpoints de recordatorios (recordatorios_router.py, prefix /api/recordatorios) ---
  static const String recordatoriosBase = '$backendBaseUrl/api/recordatorios';
  static String recordatoriosGenerarEndpoint(int eventoId) =>
      '$recordatoriosBase/generar/$eventoId';
  static const String recordatoriosGenerarAgendaEndpoint =
      '$recordatoriosBase/generar-agenda';
  static const String recordatoriosMisRecordatoriosEndpoint =
      '$recordatoriosBase/mis-recordatorios';
  static String recordatorioEditarEndpoint(int recordatorioId) =>
      '$recordatoriosBase/$recordatorioId';

  // --- Endpoints de dispositivos (dispositivos_router.py, prefix /api/dispositivos) ---
  static const String dispositivosBase = '$backendBaseUrl/api/dispositivos';
  static const String dispositivosRegistrarEndpoint = '$dispositivosBase/registrar';

  // --- Endpoints de cuidador (cuidador_router.py, prefix /api/cuidador) ---
  static const String cuidadorBase = '$backendBaseUrl/api/cuidador';
  static const String cuidadorInvitarEndpoint = '$cuidadorBase/invitar';
  static const String cuidadorNivelesAccesoEndpoint = '$cuidadorBase/niveles-acceso';
  static const String cuidadorMisInvitacionesEndpoint = '$cuidadorBase/mis-invitaciones';
  static String cuidadorRevocarInvitacionEndpoint(int invitacionId) =>
      '$cuidadorBase/invitar/$invitacionId';
  static String cuidadorRevocarVinculoEndpoint(int vinculoId) =>
      '$cuidadorBase/vinculo/$vinculoId';
  static const String cuidadorEscanearEndpoint = '$cuidadorBase/escanear';
  static const String cuidadorMisCuidadosEndpoint = '$cuidadorBase/mis-cuidados';
  // v2 (estilo GitHub): el invitado acepta o rechaza desde su cuenta
  static const String cuidadorRecibidasEndpoint = '$cuidadorBase/invitaciones-recibidas';
  static String cuidadorResponderEndpoint(int id, bool aceptar) =>
      '$cuidadorBase/invitaciones/$id/${aceptar ? 'aceptar' : 'rechazar'}';
  static const String cuidadorVerQREndpoint = '$cuidadorBase/escanear/ver';

  // --- Endpoints de ficha compartida (ficha_compartida_router.py, prefix /api/compartir) ---
  static const String compartirBase = '$backendBaseUrl/api/compartir';
  static const String compartirGenerarEndpoint = '$compartirBase/generar';
  static const String compartirMisLinksEndpoint = '$compartirBase/mis-links';
  static String compartirRevocarEndpoint(int linkId) =>
      '$compartirBase/$linkId';
  static const String compartirEnviarEndpoint = '$compartirBase/enviar';

  // --- Endpoint de perfil público RNPI (rnpi.py, prefix /api/rnpi) ---
  // Dato público, sin auth — muestra al paciente quién es el médico
  // que ingresó a su ficha compartida (nombre, título, especialidad).
  static const String rnpiBase = '$backendBaseUrl/api/rnpi';
  static String rnpiPerfilPublicoEndpoint(String rut) =>
      '$rnpiBase/perfil-publico/$rut';

  // --- Endpoints del cotizador (cotizador_router.py, prefix /api/cotizador) ---
  static const String cotizadorBase = '$backendBaseUrl/api/cotizador';
  static const String cotizadorCotizarEndpoint = '$cotizadorBase/cotizar';

  // --- Almacenamiento local (shared_preferences keys) ---
  static const String prefsJwtKey = 'misalud_jwt_token';
  static const String prefsRutKey = 'misalud_rut_paciente';
  static const String prefsNombreKey = 'misalud_nombre_paciente';
  static const String prefsRecordatoriosKey = 'misalud_recordatorios';
  static const String prefsLlaveKey = 'misalud_llave_dispositivo';   // teléfono de confianza (huella)
  static const String prefsBiometriaKey = 'misalud_biometria';         // 'si' | 'no' (ya se le preguntó)
  static const String prefsCopiaLlaveKey = 'misalud_copia_llave';       // llave de la copia cifrada de la ficha
  static const String copiaArchivoNombre = 'copia_ficha.enc';           // la copia cifrada (en el sandbox de la app)
  static const String prefsNotasOfflineKey = 'misalud_notas_offline';   // notas de consultas sin conexión aún no enviadas
  static const String prefsAccesosOfflineKey = 'misalud_accesos_offline'; // accesos de consultas sin conexión aún no enviados

  // --- Notificaciones / Alarmas ---
  static const String notifChannelId = 'misalud_alarmas_medicamentos';
  static const String notifChannelName = 'Alarmas de medicamentos';
  static const String notifChannelDescription =
      'Alarmas sonoras para recordatorios de medicamentos y controles';

  static const String alarmSoundName = 'alarma';

  // --- Supabase Storage (foto/video de referencia de ejercicios de
  //     plan domiciliario, bucket público 'kinesiologia') ---
  static const String supabaseStoragePublicUrl =
      'https://lixsezfbzetvaikvsazp.supabase.co/storage/v1/object/public/kinesiologia';
}

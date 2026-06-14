// iOS: para habilitar push no iOS, configure no Xcode:
//   1. Signing & Capabilities → Add Capability → Push Notifications
//   2. Signing & Capabilities → Background Modes → Remote notifications
//   3. No Firebase Console: Project Settings → Cloud Messaging → Apple app configuration
//      → faça upload da APNs Authentication Key (.p8) gerada no Apple Developer Portal.
// O alerta simulado (dispararAlertaSimulado) funciona sem nenhuma dessas configurações.

import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/app_alert.dart';
import '../repositories/alerts_repository.dart';

/// Handler de mensagens recebidas em background — deve ser top-level e anotado
/// com @pragma para não ser removido pelo tree-shaking do Dart.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // O sistema operacional exibe a notificação automaticamente em background.
  // flutter_local_notifications não está disponível neste isolate separado.
  debugPrint('[FCM-bg] Mensagem recebida: ${message.notification?.title}');
}

/// Serviço central de notificações.
/// Gerencia permissões, FCM em primeiro plano e notificações locais simuladas.
class NotificationsService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _canalId = 'omni_alertas';
  static const _canalNome = 'Alertas Omni-Tribo';
  static const _canalDesc = 'Notificações de missões e alertas do sistema';

  static const AndroidNotificationChannel _canal = AndroidNotificationChannel(
    _canalId,
    _canalNome,
    description: _canalDesc,
    importance: Importance.high,
  );

  static AlertsRepository? _repo;
  static int _notifId = 0;

  /// Inicializa local notifications e FCM.
  /// Deve ser chamado após Firebase.initializeApp() (tolera Firebase ausente).
  static Future<void> initialize(AlertsRepository repo) async {
    _repo = repo;
    try {
      await _initLocal();
    } catch (e) {
      debugPrint('[Notificações] Local notifications não disponíveis: $e');
    }
    // Fire-and-forget: permission dialog + token fetch happen after runApp
    _initFcm();
  }

  // ── Notificações locais ──────────────────────────────────────────────────

  static Future<void> _initLocal() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: _aoTocarNotificacao,
    );

    // Cria o canal Android de alta importância (necessário no Android 8+)
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_canal);
  }

  static void _aoTocarNotificacao(NotificationResponse response) {
    // A OmniTopBar já oferece acesso à Central de Notificações via ícone de sino.
    debugPrint('[Notificação] Tocada: payload=${response.payload}');
  }

  static Future<void> _mostrarLocal({
    required String titulo,
    required String corpo,
  }) async {
    try {
      const detalhesAndroid = AndroidNotificationDetails(
        _canalId,
        _canalNome,
        channelDescription: _canalDesc,
        importance: Importance.high,
        priority: Priority.high,
      );
      const detalhesIos = DarwinNotificationDetails();

      await _plugin.show(
        _notifId++,
        titulo,
        corpo,
        const NotificationDetails(android: detalhesAndroid, iOS: detalhesIos),
      );
    } catch (e) {
      debugPrint('[Notificações] Falha ao exibir notificação local: $e');
    }
  }

  static void _registrarAlerta({
    required String titulo,
    required String corpo,
  }) {
    _repo?.adicionarAlerta(
      AppAlert(titulo: titulo, corpo: corpo, timestamp: DateTime.now()),
    );
  }

  // ── Firebase Cloud Messaging ─────────────────────────────────────────────

  static Future<void> _initFcm() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('[FCM] Permissão: ${settings.authorizationStatus}');

      // Token para envio de push real pelo Firebase Console
      final token = await FirebaseMessaging.instance.getToken();
      debugPrint('[FCM] Token (use no Console para testar push real): $token');

      // Mensagens recebidas com app em primeiro plano
      FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
        final titulo = msg.notification?.title ?? 'Alerta Omni-Tribo';
        final corpo = msg.notification?.body ?? '';
        _mostrarLocal(titulo: titulo, corpo: corpo);
        _registrarAlerta(titulo: titulo, corpo: corpo);
      });

      // App reaberto após toque na notificação (estava em background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
        debugPrint('[FCM] App aberto pela notificação: ${msg.notification?.title}');
      });
    } catch (e) {
      // Firebase Messaging não disponível — somente alertas locais funcionarão.
      debugPrint('[FCM] Não disponível: $e');
    }
  }

  // ── API pública ──────────────────────────────────────────────────────────

  /// Dispara um alerta simulado localmente.
  /// Funciona independente do Firebase estar configurado — ideal para demonstração.
  static Future<void> dispararAlertaSimulado({
    String titulo = 'Missão de Coleta disponível!',
    String corpo = 'Nova missão de coleta perto de você — raio de 50 m.',
  }) async {
    await _mostrarLocal(titulo: titulo, corpo: corpo);
    _registrarAlerta(titulo: titulo, corpo: corpo);
  }
}

/// Modelo de alerta recebido via FCM ou gerado localmente pelo simulador.
class AppAlert {
  final String titulo;
  final String corpo;
  final DateTime timestamp;
  bool lido;

  AppAlert({
    required this.titulo,
    required this.corpo,
    required this.timestamp,
    this.lido = false,
  });
}

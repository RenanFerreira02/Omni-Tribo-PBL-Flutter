import 'package:flutter/foundation.dart';
import '../models/app_alert.dart';

/// Repositório em memória de alertas do sistema.
/// Notifica ouvintes ao receber novo alerta ou ao alterar status de leitura.
class AlertsRepository extends ChangeNotifier {
  final List<AppAlert> _alertas = [];

  List<AppAlert> get alertas => List.unmodifiable(_alertas);

  int get naoLidos => _alertas.where((a) => !a.lido).length;

  void adicionarAlerta(AppAlert alerta) {
    _alertas.insert(0, alerta);
    notifyListeners();
  }

  void marcarComoLido(int index) {
    if (index < 0 || index >= _alertas.length) return;
    _alertas[index].lido = true;
    notifyListeners();
  }

  void marcarTodosComoLidos() {
    for (final alerta in _alertas) {
      alerta.lido = true;
    }
    notifyListeners();
  }
}

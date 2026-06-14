import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_alert.dart';
import '../repositories/alerts_repository.dart';
import '../services/notifications_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Central de Notificações: lista alertas recebidos via FCM ou simulados.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AlertsRepository>();
    final alertas = repo.alertas;

    return Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Notificações',
          style: TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (alertas.isNotEmpty && repo.naoLidos > 0)
            TextButton(
              onPressed: () =>
                  context.read<AlertsRepository>().marcarTodosComoLidos(),
              child: const Text(
                'Marcar todas',
                style: TextStyle(color: greenPrimary, fontSize: 12),
              ),
            ),
        ],
      ),
      body: alertas.isEmpty
          ? const _EstadoVazio()
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: alertas.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: line),
              itemBuilder: (context, i) => _AlertaItem(
                alerta: alertas[i],
                onTap: () => context.read<AlertsRepository>().marcarComoLido(i),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => NotificationsService.dispararAlertaSimulado(),
        backgroundColor: greenPrimary,
        icon: const Icon(
          Icons.notifications_active_outlined,
          color: Colors.white,
        ),
        label: const Text(
          'Simular alerta do sistema',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  const _EstadoVazio();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.notifications_off_outlined, size: 64, color: ink50),
          const SizedBox(height: 16),
          Text(
            'Nenhuma notificação',
            style: AppTextStyles.cardTitle.copyWith(color: ink70),
          ),
          const SizedBox(height: 8),
          const Text(
            'Use o botão abaixo para simular\num alerta do sistema.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 96),
        ],
      ),
    );
  }
}

class _AlertaItem extends StatelessWidget {
  final AppAlert alerta;
  final VoidCallback onTap;

  const _AlertaItem({required this.alerta, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ColoredBox(
        color: alerta.lido ? Colors.transparent : greenLight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_outlined,
                  color: greenPrimary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            alerta.titulo,
                            style: AppTextStyles.cardTitle,
                          ),
                        ),
                        if (!alerta.lido)
                          const Padding(
                            padding: EdgeInsets.only(left: 8, top: 4),
                            child: CircleAvatar(
                              radius: 4,
                              backgroundColor: coral,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(alerta.corpo, style: AppTextStyles.subtitle),
                    const SizedBox(height: 4),
                    Text(
                      _formatarHora(alerta.timestamp),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatarHora(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Agora mesmo';
    if (diff.inMinutes < 60) return 'Há ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Há ${diff.inHours}h';
    return 'Há ${diff.inDays} dia${diff.inDays > 1 ? 's' : ''}';
  }
}

import 'package:flutter/material.dart';
import '../data/app_settings.dart';
import '../data/auth_service.dart';
import '../data/deck_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  final DeckController controller;
  final AuthService auth;
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.auth,
  });

  Future<void> _reset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Скинути прогрес?'),
        content: const Text('Усі слова знову стануть «невивченими».'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Ні'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Скинути'),
          ),
        ],
      ),
    );
    if (ok == true) await controller.resetProgress();
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: child,
    );
  }

  Widget _switchCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return _card(
      child: Row(
        children: [
          Icon(icon, color: AppTheme.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.ink.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: AppTheme.green,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          'Налаштування',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        _card(
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppTheme.lightGreen,
                child: Icon(Icons.person_rounded, color: AppTheme.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.currentName ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      auth.currentEmail ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.ink.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _card(
          child: Row(
            children: [
              const Text('🎯', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Мета: вивчити ${controller.goal} слів',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        ListenableBuilder(
          listenable: settings,
          builder: (context, _) => Column(
            children: [
              _switchCard(
                icon: Icons.volume_up_rounded,
                title: 'Звук натискання',
                subtitle: 'М\'який клік при торканні екрана',
                value: settings.soundOn,
                onChanged: settings.setSound,
              ),
              _switchCard(
                icon: Icons.vibration_rounded,
                title: 'Вібрація',
                subtitle: 'Легка вібрація при натисканні',
                value: settings.vibrationOn,
                onChanged: settings.setVibration,
              ),
            ],
          ),
        ),
        _card(
          child: Row(
            children: [
              const Icon(Icons.restart_alt_rounded, color: AppTheme.danger),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Скинути прогрес',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => _reset(context),
                child: const Text('Скинути'),
              ),
            ],
          ),
        ),
        _card(
          child: Row(
            children: [
              const Icon(Icons.logout_rounded, color: AppTheme.green),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Вийти з акаунта',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: auth.logout,
                child: const Text('Вийти'),
              ),
            ],
          ),
        ),
        _card(
          child: Row(
            children: [
              const Icon(Icons.menu_book_rounded, color: AppTheme.green),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'WordNest · флеш-картки для вивчення слів\nFlutter · Dart',
                  style: TextStyle(color: AppTheme.ink.withValues(alpha: 0.7)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
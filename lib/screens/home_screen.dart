import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../services/appointment_storage.dart';
import '../services/calendar_service.dart';
import '../services/notification_service.dart';
import 'appointment_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Appointment> _appointments = [];

  @override
  void initState() {
    super.initState();
    _appointments = AppointmentStorage.instance.loadAll()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  Future<void> _persist() async {
    _appointments.sort((a, b) => a.start.compareTo(b.start));
    await AppointmentStorage.instance.saveAll(_appointments);
    if (mounted) setState(() {});
  }

  int _generateId() =>
      DateTime.now().microsecondsSinceEpoch.remainder(2147483647);

  Future<void> _openForm([Appointment? existing]) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => AppointmentFormScreen(appointment: existing),
      ),
    );
    if (result == null) return;

    final appointment = Appointment(
      id: existing?.id ?? _generateId(),
      title: result['title'] as String,
      start: result['start'] as DateTime,
      durationMinutes: result['durationMinutes'] as int,
      reminder: result['reminder'] as ReminderOption,
      location: result['location'] as String,
      notes: result['notes'] as String,
    );

    final index =
        _appointments.indexWhere((item) => item.id == appointment.id);
    if (index == -1) {
      _appointments.add(appointment);
    } else {
      _appointments[index] = appointment;
    }

    await _persist();

    try {
      await NotificationService.instance.requestPermissions();
      await NotificationService.instance.schedule(appointment);
    } catch (_) {
      _showMessage(
        'Rendez-vous enregistré, mais le rappel n’a pas pu être programmé.',
      );
    }

    if (result['addToCalendar'] == true) {
      try {
        await CalendarService.add(appointment);
      } catch (_) {
        _showMessage(
          'Rendez-vous enregistré, mais l’ajout au calendrier a échoué.',
        );
      }
    }
  }

  Future<void> _delete(Appointment appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer ce rendez-vous ?'),
        content: Text(
          '« ${appointment.title} » sera supprimé de RdvGo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    _appointments.removeWhere((item) => item.id == appointment.id);
    await NotificationService.instance.cancel(appointment.id);
    await _persist();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _dateLabel(DateTime date) {
    const weekdays = [
      'lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.',
    ];
    const months = [
      'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
      'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
    ];
    return '${weekdays[date.weekday - 1]} ${date.day} '
        '${months[date.month - 1]} ${date.year}';
  }

  String _timeLabel(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';

  String _durationLabel(int minutes) {
    if (minutes % 60 == 0) return '${minutes ~/ 60} h';
    if (minutes > 60) return '${minutes ~/ 60} h ${minutes % 60} min';
    return '$minutes min';
  }

  Widget _sectionTitle(String title, int count, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(width: 8),
          Text('$count'),
        ],
      ),
    );
  }

  Widget _appointmentCard(
    Appointment appointment, {
    required bool isPast,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    appointment.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') _openForm(appointment);
                    if (value == 'delete') _delete(appointment);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('Modifier'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Supprimer'),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 16),
                const SizedBox(width: 7),
                Text(_dateLabel(appointment.start)),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16),
                const SizedBox(width: 7),
                Text(
                  '${_timeLabel(appointment.start)} – '
                  '${_timeLabel(appointment.end)} '
                  '(${_durationLabel(appointment.durationMinutes)})',
                ),
              ],
            ),
            if (appointment.location.isNotEmpty) ...[
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 16),
                  const SizedBox(width: 7),
                  Expanded(child: Text(appointment.location)),
                ],
              ),
            ],
            if (appointment.notes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  appointment.notes,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                Chip(
                  avatar: const Icon(Icons.notifications_none, size: 16),
                  label: Text(appointment.reminder.label),
                  visualDensity: VisualDensity.compact,
                ),
                if (isPast)
                  const Chip(
                    label: Text('Terminé'),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcoming = _appointments
        .where((appointment) => appointment.end.isAfter(now))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final past = _appointments
        .where((appointment) => !appointment.end.isAfter(now))
        .toList()
      ..sort((a, b) => b.start.compareTo(a.start));

    return Scaffold(
      appBar: AppBar(
        title: const Text('RdvGo'),
        actions: [
          IconButton(
            tooltip: 'Autoriser les notifications',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () async {
              final granted =
                  await NotificationService.instance.requestPermissions();
              _showMessage(
                granted
                    ? 'Autorisation des notifications demandée.'
                    : 'Notifications désactivées dans les réglages.',
              );
            },
          ),
        ],
      ),
      body: _appointments.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_available,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Aucun rendez-vous',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Appuyez sur + pour ajouter votre premier rendez-vous.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              children: [
                _sectionTitle(
                  'À venir',
                  upcoming.length,
                  Icons.upcoming_outlined,
                ),
                if (upcoming.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Aucun rendez-vous à venir.'),
                  )
                else
                  ...upcoming.map(
                    (appointment) =>
                        _appointmentCard(appointment, isPast: false),
                  ),
                _sectionTitle('Passés', past.length, Icons.history),
                if (past.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Aucun rendez-vous passé.'),
                  )
                else
                  ...past.map(
                    (appointment) =>
                        _appointmentCard(appointment, isPast: true),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Rendez-vous'),
      ),
    );
  }
}

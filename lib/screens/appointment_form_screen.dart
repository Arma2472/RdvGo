import 'package:flutter/material.dart';

import '../models/appointment.dart';

class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen({super.key, this.appointment});

  final Appointment? appointment;

  @override
  State<AppointmentFormScreen> createState() =>
      _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;

  late DateTime _date;
  late TimeOfDay _time;
  late int _durationMinutes;
  late ReminderOption _reminder;
  bool _addToCalendar = true;

  @override
  void initState() {
    super.initState();
    final appointment = widget.appointment;

    _titleController = TextEditingController(text: appointment?.title ?? '');
    _locationController =
        TextEditingController(text: appointment?.location ?? '');
    _notesController = TextEditingController(text: appointment?.notes ?? '');

    final initial = appointment?.start ??
        DateTime.now().add(const Duration(hours: 1));
    _date = DateTime(initial.year, initial.month, initial.day);
    _time = TimeOfDay.fromDateTime(initial);
    _durationMinutes = appointment?.durationMinutes ?? 30;
    _reminder = appointment?.reminder ?? ReminderOption.thirtyMinutes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (selected != null) setState(() => _time = selected);
  }

  Future<void> _pickCustomDuration() async {
    final controller =
        TextEditingController(text: _durationMinutes.toString());

    final value = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Durée personnalisée'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Durée en minutes (1 à 1440)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text);
              if (parsed != null && parsed > 0 && parsed <= 1440) {
                Navigator.pop(dialogContext, parsed);
              }
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );

    controller.dispose();
    if (value != null) setState(() => _durationMinutes = value);
  }

  String _durationLabel(int minutes) {
    if (minutes % 60 == 0) return '${minutes ~/ 60} h';
    if (minutes > 60) return '${minutes ~/ 60} h ${minutes % 60} min';
    return '$minutes min';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final start = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );

    Navigator.pop(context, <String, dynamic>{
      'title': _titleController.text.trim(),
      'start': start,
      'durationMinutes': _durationMinutes,
      'reminder': _reminder,
      'location': _locationController.text.trim(),
      'notes': _notesController.text.trim(),
      'addToCalendar': _addToCalendar,
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        '${_date.day.toString().padLeft(2, '0')}/'
        '${_date.month.toString().padLeft(2, '0')}/${_date.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.appointment == null
              ? 'Nouveau rendez-vous'
              : 'Modifier le rendez-vous',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Titre *',
                  prefixIcon: Icon(Icons.event),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Le titre est obligatoire.'
                    : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_month),
                      label: Text(dateLabel),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule),
                      label: Text(_time.format(context)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                value: [15, 30, 60, 120].contains(_durationMinutes)
                    ? _durationMinutes
                    : -1,
                decoration: const InputDecoration(
                  labelText: 'Durée',
                  prefixIcon: Icon(Icons.timelapse),
                ),
                items: [
                  const DropdownMenuItem(value: 15, child: Text('15 min')),
                  const DropdownMenuItem(value: 30, child: Text('30 min')),
                  const DropdownMenuItem(value: 60, child: Text('1 h')),
                  const DropdownMenuItem(value: 120, child: Text('2 h')),
                  if (![15, 30, 60, 120].contains(_durationMinutes))
                    DropdownMenuItem(
                      value: -1,
                      child: Text(
                        '${_durationLabel(_durationMinutes)} (personnalisée)',
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value == -1) {
                    _pickCustomDuration();
                  } else if (value != null) {
                    setState(() => _durationMinutes = value);
                  }
                },
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _pickCustomDuration,
                  icon: const Icon(Icons.tune),
                  label: const Text('Durée personnalisée'),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<ReminderOption>(
                value: _reminder,
                decoration: const InputDecoration(
                  labelText: 'Rappel',
                  prefixIcon: Icon(Icons.notifications_active_outlined),
                ),
                items: ReminderOption.values
                    .map(
                      (option) => DropdownMenuItem(
                        value: option,
                        child: Text(option.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _reminder = value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Lieu (facultatif)',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesController,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Notes (facultatif)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _addToCalendar,
                onChanged: (value) =>
                    setState(() => _addToCalendar = value),
                title: const Text(
                  'Ajouter aussi au calendrier du téléphone',
                ),
                subtitle: const Text(
                  'Le calendrier natif peut demander confirmation.',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: Text(
                  widget.appointment == null
                      ? 'Enregistrer'
                      : 'Enregistrer les modifications',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

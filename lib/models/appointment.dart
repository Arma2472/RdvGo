enum ReminderOption {
  none,
  atTime,
  tenMinutes,
  thirtyMinutes,
  oneHour,
  oneDay,
}

extension ReminderOptionLabel on ReminderOption {
  String get label => switch (this) {
        ReminderOption.none => 'Aucun',
        ReminderOption.atTime => 'À l’heure pile',
        ReminderOption.tenMinutes => '10 min avant',
        ReminderOption.thirtyMinutes => '30 min avant',
        ReminderOption.oneHour => '1 h avant',
        ReminderOption.oneDay => '1 jour avant',
      };

  Duration get offset => switch (this) {
        ReminderOption.none || ReminderOption.atTime => Duration.zero,
        ReminderOption.tenMinutes => const Duration(minutes: 10),
        ReminderOption.thirtyMinutes => const Duration(minutes: 30),
        ReminderOption.oneHour => const Duration(hours: 1),
        ReminderOption.oneDay => const Duration(days: 1),
      };
}

class Appointment {
  const Appointment({
    required this.id,
    required this.title,
    required this.start,
    required this.durationMinutes,
    required this.reminder,
    this.location = '',
    this.notes = '',
  });

  final int id;
  final String title;
  final DateTime start;
  final int durationMinutes;
  final ReminderOption reminder;
  final String location;
  final String notes;

  DateTime get end => start.add(Duration(minutes: durationMinutes));

  DateTime? get reminderDate {
    if (reminder == ReminderOption.none) return null;
    return start.subtract(reminder.offset);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'start': start.toIso8601String(),
        'durationMinutes': durationMinutes,
        'reminder': reminder.name,
        'location': location,
        'notes': notes,
      };

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] as int,
      title: json['title'] as String,
      start: DateTime.parse(json['start'] as String),
      durationMinutes: json['durationMinutes'] as int,
      reminder: ReminderOption.values.firstWhere(
        (option) => option.name == json['reminder'],
        orElse: () => ReminderOption.none,
      ),
      location: json['location'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }
}

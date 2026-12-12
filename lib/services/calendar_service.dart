import 'package:add_2_calendar/add_2_calendar.dart';

import '../models/appointment.dart';

class CalendarService {
  static Future<void> add(Appointment appointment) async {
    final event = Event(
      title: appointment.title,
      description: appointment.notes,
      location: appointment.location,
      startDate: appointment.start,
      endDate: appointment.end,
    );

    await Add2Calendar.addEvent2Cal(event);
  }
}

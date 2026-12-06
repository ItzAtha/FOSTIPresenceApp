import 'package:attendance_management/shared/models/event_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EventModel', () {
    final eventDate = DateTime.utc(2026, 6, 12, 9, 30);
    final createdAt = DateTime.utc(2026, 6, 1, 8);

    test('uses false as the default active state', () {
      final event = EventModel(
        eventId: 'event-1',
        title: 'Flutter Workshop',
        description: 'A system testing workshop',
        location: 'FOSTI Room',
        eventDate: eventDate,
        createdAt: createdAt,
      );

      expect(event.isActive, isFalse);
    });

    test('serializes and deserializes JSON', () {
      final event = EventModel(
        eventId: 'event-2',
        title: 'Coding Night',
        description: 'Build and test',
        location: 'Lab C',
        eventDate: eventDate,
        isActive: true,
        createdAt: createdAt,
      );

      final decoded = EventModel.fromJson(event.toJson());

      expect(decoded, event);
      expect(decoded.eventDate, eventDate);
      expect(decoded.createdAt, createdAt);
    });
  });
}

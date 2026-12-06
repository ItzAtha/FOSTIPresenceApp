import 'package:attendance_management/shared/models/event_log_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EventLogModel', () {
    test('serializes nullable attendance data', () {
      final log = EventLogModel(
        eventId: 'event-1',
        cardId: 'CARD-1',
        role: Roles.committe,
        loginDate: DateTime.utc(2026, 6, 12, 8),
        logoutDate: null,
        information: Information.present,
      );

      final decoded = EventLogModel.fromJson(log.toJson());

      expect(decoded, log);
      expect(decoded.role, Roles.committe);
      expect(decoded.information, Information.present);
      expect(decoded.logoutDate, isNull);
    });

    test('supports absent information and no role', () {
      final log = EventLogModel(
        eventId: 'event-2',
        cardId: 'CARD-2',
        role: null,
        loginDate: null,
        logoutDate: null,
        information: Information.absent,
      );

      expect(log.toJson()['role'], isNull);
      expect(log.toJson()['information'], 'ABSENT');
      expect(EventLogModel.fromJson(log.toJson()), log);
    });
  });
}

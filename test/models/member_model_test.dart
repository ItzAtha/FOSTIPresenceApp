import 'package:attendance_management/shared/models/member_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MemberModel', () {
    test('serializes and deserializes a card UID', () {
      final createdAt = DateTime.utc(2026, 1, 10);
      final member = MemberModel(
        memberId: 'member-1',
        cardId: 'A1B2C3',
        name: 'Atha',
        nim: 'L200234001',
        division: Divisions.ristek,
        createdAt: createdAt,
      );

      final decoded = MemberModel.fromJson(member.toJson());

      expect(decoded, member);
      expect(decoded.cardId, 'A1B2C3');
      expect(decoded.division, Divisions.ristek);
      expect(decoded.createdAt, createdAt);
    });

    test('serializes the division enum to its coded value', () {
      final member = MemberModel(
        memberId: 'member-2',
        cardId: 'UID-2',
        name: 'Nisa',
        nim: 'L200244002',
        division: Divisions.bphi,
        createdAt: DateTime.utc(2026, 2, 1),
      );

      expect(member.toJson()['divisi'], 'BPHI');
      expect(MemberModel.fromJson(member.toJson()).division, Divisions.bphi);
    });
  });
}

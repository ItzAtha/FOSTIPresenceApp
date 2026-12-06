import 'package:attendance_management/features/dashboard/models/member_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MemberFilter models', () {
    test('FilterIndexSelection supports copy and equality', () {
      const initial = FilterIndexSelection();
      final selected = initial.copyWith(divisionIndex: 2, generationIndex: 1);

      expect(initial.divisionIndex, isNull);
      expect(selected.divisionIndex, 2);
      expect(selected.generationIndex, 1);
      expect(selected, selected.copyWith());
    });

    test('MemberFilterQuery preserves optional values', () {
      const query = MemberFilterQuery(divisionName: 'Riset dan Teknologi', generationName: '24/25');

      expect(query.divisionName, 'Riset dan Teknologi');
      expect(query.generationName, '24/25');
    });
  });
}

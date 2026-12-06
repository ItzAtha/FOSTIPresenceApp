import 'package:attendance_management/features/dashboard/widgets/member_card_widget.dart';
import 'package:attendance_management/shared/models/member_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Widget buildCard({
    required Divisions division,
    required VoidCallback onEdit,
    required VoidCallback onRescan,
  }) {
    return EasyLocalization(
      supportedLocales: const [Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: Builder(
        builder: (context) => MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          home: Scaffold(
            body: MemberCardWidget(
              name: 'Atha',
              nim: 'L200234001',
              division: division,
              editButton: onEdit,
              rescanButton: onRescan,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('displays member details and invokes BPHI actions', (tester) async {
    var editCount = 0;
    var rescanCount = 0;

    await tester.pumpWidget(
      buildCard(division: Divisions.bphi, onEdit: () => editCount++, onRescan: () => rescanCount++),
    );
    await tester.pumpAndSettle();

    expect(find.text('Atha'), findsOneWidget);
    expect(find.textContaining('L200234001'), findsOneWidget);
    expect(find.textContaining('23/24'), findsOneWidget);

    await tester.drag(find.byType(MemberCardWidget), const Offset(-100, 0));
    await tester.pumpAndSettle();

    expect(find.byType(InkWell), findsNWidgets(2));

    await tester.tap(find.byType(InkWell).at(0));
    await tester.tap(find.byType(InkWell).at(1));
    await tester.pump();

    expect(editCount, 1);
    expect(rescanCount, 1);
  });
}

import 'package:attendance_management/features/dashboard/widgets/event_card_widget.dart';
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
    required VoidCallback onEdit,
    required VoidCallback onDelete,
    required VoidCallback onDownload,
  }) {
    return EasyLocalization(
      supportedLocales: const [Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MaterialApp(
        home: Scaffold(
          body: EventCardWidget(
            title: 'Flutter Workshop',
            description: 'Learn Flutter widget testing',
            location: 'FOSTI Hall',
            date: DateTime(2026, 6, 12, 9, 30),
            editButton: onEdit,
            deleteButton: onDelete,
            downloadButton: onDownload,
          ),
        ),
      ),
    );
  }

  testWidgets('displays event information', (tester) async {
    await tester.pumpWidget(buildCard(onEdit: () {}, onDelete: () {}, onDownload: () {}));
    await tester.pumpAndSettle();

    expect(find.text('Flutter Workshop'), findsOneWidget);
    expect(find.text('Learn Flutter widget testing'), findsOneWidget);
    expect(find.text('FOSTI Hall'), findsOneWidget);
  });

  testWidgets('reveals action buttons and invokes the selected callback', (tester) async {
    var editCount = 0;
    var deleteCount = 0;
    var downloadCount = 0;

    await tester.pumpWidget(
      buildCard(
        onEdit: () => editCount++,
        onDelete: () => deleteCount++,
        onDownload: () => downloadCount++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(EventCardWidget), const Offset(-100, 0));
    await tester.pumpAndSettle();

    expect(find.byType(InkWell), findsNWidgets(3));

    await tester.tap(find.byType(InkWell).at(0));
    await tester.tap(find.byType(InkWell).at(1));
    await tester.tap(find.byType(InkWell).at(2));
    await tester.pump();

    expect(editCount, 1);
    expect(deleteCount, 1);
    expect(downloadCount, 1);
  });
}

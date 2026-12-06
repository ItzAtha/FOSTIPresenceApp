import 'package:attendance_management/core/utils/debouncer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Debouncer runs only the latest action after delay', (tester) async {
    var value = 0;
    final debouncer = Debouncer(delay: const Duration(milliseconds: 100));

    debouncer.run(() => value = 1);
    await tester.pump(const Duration(milliseconds: 50));
    debouncer.run(() => value = 2);
    await tester.pump(const Duration(milliseconds: 50));

    expect(value, 0);

    await tester.pump(const Duration(milliseconds: 100));
    expect(value, 2);

    debouncer.dispose();
  });

  test('Debouncer dispose prevents a scheduled action', () async {
    var value = 0;
    final debouncer = Debouncer(delay: const Duration(milliseconds: 10));

    debouncer.run(() => value = 1);
    debouncer.dispose();

    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(value, 0);
  });
}

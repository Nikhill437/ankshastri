import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/widgets/form_kit.dart';

void main() {
  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppDateField(
            label: 'Date Of Birth',
            value: null,
            onChanged: (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('backspacing through an auto-inserted slash keeps deleting',
      (tester) async {
    await pump(tester);
    final field = find.byType(TextField);

    await tester.enterText(field, '26/12/2016');
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, '26/12/2016');

    // Each enterText call here simulates what a single backspace keypress
    // would hand the formatter pre-formatting: the current text minus its
    // last character — including the step that lands right on a '/'.
    const backspaceSteps = [
      '26/12/201',
      '26/12/20',
      '26/12/2',
      '26/12/', // cursor now sits right after the auto-inserted '/'
      '26/12',
      '26/1',
      '26/',
      '26',
      '2',
      '',
    ];

    for (final step in backspaceSteps) {
      await tester.enterText(field, step);
      await tester.pump();
    }

    // The field must end up fully empty, not stuck with a lingering '/'.
    expect(tester.widget<TextField>(field).controller!.text, '');
  });
}

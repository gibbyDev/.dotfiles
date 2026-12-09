import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_tasks/main.dart';

void main() {
  testWidgets('adds a task and checks it off', (tester) async {
    await tester.pumpWidget(const PocketTasksApp());
    expect(find.text('Nothing to do'), findsOneWidget);
    expect(find.text('0 open'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Buy milk');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('1 open'), findsOneWidget);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(find.text('0 open'), findsOneWidget);
  });

  testWidgets('ignores an empty task', (tester) async {
    await tester.pumpWidget(const PocketTasksApp());
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Nothing to do'), findsOneWidget);
  });
}

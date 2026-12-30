import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/data/visitors/visitor_repository.dart';
import 'package:nanay_anita/views/splash/visitor_gate_form.dart';

class _ControlledRepo extends VisitorRepository {
  final List<String> calls = <String>[];

  _ControlledRepo();

  @override
  Future<void> saveVisitorLocal({
    required String name,
    required String address,
  }) async {
    calls.add('local');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('gate saves locally and enters', (tester) async {
    final repo = _ControlledRepo();

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageProvider(),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: VisitorGateForm(
                repository: repo,
                onEntered: () => repo.calls.add('entered'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField).at(0), 'Test Visitor');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Purok 3, Mercedes, Camarines Norte',
    );
    await tester.pump();

    await tester.tap(find.text('Pumasok'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(repo.calls, ['local', 'entered']);
  });
}

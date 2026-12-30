import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nanay_anita/data/visitors/visitor_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('fresh device has no visitor', () async {
    const repo = VisitorRepository();
    expect(await repo.hasVisitor(), isFalse);
  });

  test('saveVisitorLocal remembers without touching the network', () async {
    const repo = VisitorRepository();
    await repo.saveVisitorLocal(
      name: 'Test Visitor',
      address: 'Purok 3, Mercedes, Camarines Norte',
    );
    expect(await repo.hasVisitor(), isTrue);
    expect(await repo.localName(), 'Test Visitor');

    await repo.clearVisitor();
    expect(await repo.hasVisitor(), isFalse);
  });

  test('saveVisitor saves locally and returns true', () async {
    const repo = VisitorRepository();
    expect(
      await repo.saveVisitor(
        name: 'Test Visitor',
        address: 'Purok 3, Mercedes, Camarines Norte',
      ),
      isTrue,
    );
    expect(await repo.hasVisitor(), isTrue);
  });

  test('validateAddress rejects empty and too-short input', () {
    expect(VisitorRepository.validateAddress(''), 'visitor_address_required');
    expect(
      VisitorRepository.validateAddress('  '),
      'visitor_address_required',
    );
    expect(VisitorRepository.validateAddress('Ab'), 'visitor_address_invalid');
    expect(VisitorRepository.validateAddress('Abc'), isNull);
    // Short real place names must pass (Daet, Labo, Naga).
    expect(VisitorRepository.validateAddress('Daet'), isNull);
    expect(VisitorRepository.validateAddress('Labo'), isNull);
    expect(
      VisitorRepository.validateAddress('Purok 3, Mercedes'),
      isNull,
    );
  });
}

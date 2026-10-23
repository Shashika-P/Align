import 'package:align/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

/// FR-PLN-02: the field is pre-filled from the last plan, else one neutral
/// default string. It is never filled from a closing sentence.
void main() {
  const neutral = 'Close everything. Write what you already remember.';

  test('a stored last plan is the pre-fill', () {
    expect(
      PlanRules.prefill(
        lastPlan: const LastPlan('read chapter two', 1000),
        neutralDefault: neutral,
      ),
      'read chapter two',
    );
  });

  test('with no last plan the pre-fill is the neutral default', () {
    expect(PlanRules.prefill(lastPlan: null, neutralDefault: neutral), neutral);
  });

  test('a blank last plan counts as none', () {
    expect(
      PlanRules.prefill(
        lastPlan: const LastPlan('   ', 1000),
        neutralDefault: neutral,
      ),
      neutral,
    );
  });

  group('sanitise', () {
    test('trims, folds whitespace and newlines to single spaces', () {
      expect(PlanRules.sanitize('  a \n\n b\tc  '), 'a b c');
    });

    test('caps the length', () {
      expect(PlanRules.sanitize('x' * 400).length, PlanRules.maxLength);
    });

    test('empty stays empty', () {
      expect(PlanRules.sanitize(' \n '), '');
    });
  });
}

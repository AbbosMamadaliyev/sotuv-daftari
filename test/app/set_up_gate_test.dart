import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/onboarding/set_up_gate.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';

import '../data/db_test_utils.dart';

void main() {
  late Repos r;
  setUp(() => r = Repos.fresh());
  tearDown(() => r.db.close());

  Future<bool> resolve() => resolveSetUp(settings: r.settings, books: r.books);

  test('a new, empty book is not set up', () async {
    expect(await resolve(), isFalse);
    expect((await r.settings.load()).onboardingDone, isFalse);
  });

  test('the flag means set up', () async {
    await r.settings.completeOnboarding();
    expect(await resolve(), isTrue);
  });

  test('a book with data counts as set up and the flag is written', () async {
    // E.g. an install from before onboarding, or a phone backup restored
    // by the system: never show the first-launch screens over real data.
    await r.products.create(const ProductDraft(name: 'Daftar'));
    expect(await resolve(), isTrue);
    expect((await r.settings.load()).onboardingDone, isTrue);
  });

  test('any record counts, not only products', () async {
    final category = (await r.books.loadBook()).expenseCategories.first;
    await r.expenses.add(
      ExpenseDraft(
        amount: m(5000),
        categoryId: category.id,
        date: d(2026, 12, 7),
      ),
    );
    expect(await resolve(), isTrue);
  });

  test('the default expense categories alone are an empty book', () async {
    expect((await r.books.loadBook()).expenseCategories, isNotEmpty);
    expect((await r.books.loadBook()).isEmpty, isTrue);
    expect(await resolve(), isFalse);
  });

  test('the gate only opens', () {
    final gate = SetUpGate(open: false);
    var changes = 0;
    gate.changes.addListener(() => changes++);
    expect(gate.isOpen, isFalse);
    gate
      ..open()
      ..open();
    expect(gate.isOpen, isTrue);
    expect(changes, 1);
    gate.dispose();
  });
}

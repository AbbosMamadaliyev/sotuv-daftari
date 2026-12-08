import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sotuv_daftari/app/onboarding/set_up_gate.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/first_product_cubit.dart';

import '../../data/db_test_utils.dart';

class _MockSettings extends Mock implements SettingsRepository {}

void main() {
  late Repos r;
  late _MockSettings settings;
  late SetUpGate gate;
  late FirstProductCubit cubit;

  setUp(() {
    r = Repos.fresh();
    settings = _MockSettings();
    gate = SetUpGate(open: false);
    cubit = FirstProductCubit(
      products: r.products,
      settings: settings,
      gate: gate,
    );
  });
  tearDown(() async {
    await cubit.close();
    gate.dispose();
    await r.db.close();
  });

  test('a failed finish stays on the screen; the retry adds the product '
      'only once', () async {
    var calls = 0;
    when(() => settings.completeOnboarding()).thenAnswer((_) async {
      if (calls++ == 0) throw StateError('disk full');
    });
    cubit.typeName('Daftar');

    expect(await cubit.start(), isFalse);
    expect(cubit.state.failed, isTrue);
    expect(cubit.state.saving, isFalse);
    expect(gate.isOpen, isFalse);

    expect(await cubit.start(), isTrue);
    expect(gate.isOpen, isTrue);
    final products = (await r.books.loadBook()).products;
    expect(products.map((p) => p.name), ['Daftar']);
  });

  test('a changed name after a failure adds the new one', () async {
    var calls = 0;
    when(() => settings.completeOnboarding()).thenAnswer((_) async {
      if (calls++ == 0) throw StateError('disk full');
    });
    cubit.typeName('Daftar');
    await cubit.start();
    cubit.typeName('Ruchka');
    expect(cubit.state.failed, isTrue);
    await cubit.start();
    final products = (await r.books.loadBook()).products;
    expect(products.map((p) => p.name), ['Daftar', 'Ruchka']);
  });

  test('a product that fails to save keeps the gate shut', () async {
    when(() => settings.completeOnboarding()).thenAnswer((_) async {});
    cubit.typeName('x' * 101);
    expect(await cubit.start(), isFalse);
    expect(cubit.state.failed, isTrue);
    expect(gate.isOpen, isFalse);
    verifyNever(() => settings.completeOnboarding());
  });
}

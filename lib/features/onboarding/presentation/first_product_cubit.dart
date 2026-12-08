import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/onboarding/set_up_gate.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

final class FirstProductState extends Equatable {
  const FirstProductState({
    this.name = '',
    this.saving = false,
    this.failed = false,
  });

  final String name;
  final bool saving;

  /// The last Start didn't go through (nothing more to explain: the book is
  /// empty, so the name can't be taken).
  final bool failed;

  @override
  List<Object?> get props => [name, saving, failed];
}

/// First launch, step 3: an optional first product, then "Start" — the book
/// is marked set up and the app goes to Home.
class FirstProductCubit extends Cubit<FirstProductState> {
  FirstProductCubit({
    required this._products,
    required this._settings,
    required this._gate,
  }) : super(const FirstProductState());

  final ProductRepository _products;
  final SettingsRepository _settings;
  final SetUpGate _gate;

  /// The name the product was saved under; a retry after a failed finish
  /// doesn't add it twice.
  String? _created;

  void typeName(String text) =>
      emit(FirstProductState(name: text, failed: state.failed));

  /// Saves the product when a name is typed, then marks the book set up and
  /// opens the gate (the router moves to Home). Returns whether it did.
  Future<bool> start() async {
    if (state.saving) return false;
    emit(FirstProductState(name: state.name, saving: true));
    try {
      final name = cleanLine(state.name);
      if (name != null && name != _created) {
        await _products.create(ProductDraft(name: name));
        _created = name;
      }
      await _settings.completeOnboarding();
    } on Object catch (error) {
      debugPrint('[onboarding] start: $error');
      if (!isClosed) emit(FirstProductState(name: state.name, failed: true));
      return false;
    }
    _gate.open();
    return true;
  }
}

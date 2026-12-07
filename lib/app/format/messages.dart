import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Plain words for a write the database refused (shown inline, never as a
/// popup — spec §6.2).
String writeRejectionMessage(AppLocalizations l10n, WriteRejection reason) =>
    switch (reason) {
      WriteRejection.monthLocked => l10n.errorMonthClosed,
      WriteRejection.futureDate => l10n.errorFutureDate,
      WriteRejection.productArchived => l10n.errorProductArchived,
      WriteRejection.notFound => l10n.errorNotFound,
      WriteRejection.nameTaken => l10n.errorNameTaken,
      WriteRejection.nameEmpty => l10n.errorNameEmpty,
      WriteRejection.customerRequired => l10n.errorCustomerMissing,
      WriteRejection.dueBeforeSale => l10n.errorDueBeforeSale,
      WriteRejection.saleBelowReturned => l10n.errorSaleBelowReturned,
      WriteRejection.saleAfterLinkedRecord => l10n.errorSaleAfterLinked,
      _ => l10n.errorSaveGeneric,
    };

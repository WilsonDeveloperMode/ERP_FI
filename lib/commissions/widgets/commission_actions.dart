import 'package:flutter/material.dart';

import 'package:erp_fi/commissions/data/commission_repository.dart';
import 'package:erp_fi/commissions/models/commission_models.dart';
import 'package:erp_fi/commissions/widgets/commission_dialogs.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/shared/widgets/feedback.dart';

/// Asks for payout details and saves them. Returns true if saved.
Future<bool> recordCommissionPayout(
  BuildContext context,
  CommissionRepository repository,
  CommissionShare share,
) async {
  final input = await showDialog<PayoutInput>(
    context: context,
    builder: (_) => PayoutDialog(share: share),
  );
  if (input == null || !context.mounted) {
    return false;
  }
  try {
    await repository.recordPayout(
      share: share,
      amount: input.amount,
      paidAt: input.paidAt,
      notes: input.notes,
      proof: input.proof,
    );
    if (context.mounted) {
      showSuccess(
        context,
        'Paid ${formatRupiah(input.amount)} to ${share.staffName}.',
      );
    }
    return true;
  } catch (error) {
    if (context.mounted) {
      showFailure(context, 'Could not record the payment.', error);
    }
    return false;
  }
}

/// Shows payout history. Returns true if a payout was deleted.
Future<bool> showCommissionPayouts(
  BuildContext context,
  CommissionRepository repository,
  CommissionShare share, {
  required bool canEdit,
}) async {
  final changed = await showDialog<bool>(
    context: context,
    builder: (_) => PayoutHistoryDialog(
      share: share,
      repository: repository,
      canEdit: canEdit,
    ),
  );
  return changed ?? false;
}

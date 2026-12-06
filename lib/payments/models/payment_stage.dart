import 'package:erp_fi/shared/formatters.dart';

enum PaymentStageState { paid, pending, overdue }

/// One part of a split payment for a contract.
class PaymentStage {
  const PaymentStage({
    required this.id,
    required this.contractId,
    required this.stageNumber,
    required this.dueDate,
    required this.amount,
    required this.isPaid,
    this.label = '',
    this.paidAt,
    this.proofPath,
    this.notes = '',
  });

  final String id;
  final String contractId;
  final int stageNumber;
  final String label;
  final DateTime dueDate;
  final double amount;
  final bool isPaid;
  final DateTime? paidAt;
  final String? proofPath;
  final String notes;

  String get title => label.isEmpty ? 'Stage $stageNumber' : label;

  /// Overdue is not stored: a pending stage past its due date is overdue.
  PaymentStageState stateOn(DateTime today) {
    if (isPaid) {
      return PaymentStageState.paid;
    }
    final day = DateTime(today.year, today.month, today.day);
    return dueDate.isBefore(day)
        ? PaymentStageState.overdue
        : PaymentStageState.pending;
  }

  factory PaymentStage.fromMap(Map<String, dynamic> map) {
    final paidAt = map['paid_at'] as String?;
    return PaymentStage(
      id: map['id'] as String,
      contractId: map['contract_id'] as String,
      stageNumber: map['stage_number'] as int,
      label: (map['label'] as String?) ?? '',
      dueDate: DateTime.parse(map['due_date'] as String),
      amount: parseNumeric(map['amount']),
      isPaid: map['status'] == 'Paid',
      paidAt: paidAt == null ? null : DateTime.parse(paidAt),
      proofPath: map['proof_path'] as String?,
      notes: (map['notes'] as String?) ?? '',
    );
  }
}

/// Totals shown in the payment progress bar.
class PaymentSummary {
  PaymentSummary(this.contractValue, List<PaymentStage> stages, DateTime today)
    : paid = _sum(stages, today, PaymentStageState.paid),
      pending = _sum(stages, today, PaymentStageState.pending),
      overdue = _sum(stages, today, PaymentStageState.overdue),
      scheduled = stages.fold(0.0, (total, s) => total + s.amount);

  final double contractValue;
  final double paid;
  final double pending;
  final double overdue;
  final double scheduled;

  /// Part of the contract value that has no payment stage yet.
  double get unscheduled =>
      (contractValue - scheduled).clamp(0, double.infinity).toDouble();

  double shareOf(double amount) =>
      contractValue <= 0 ? 0 : (amount / contractValue).clamp(0, 1).toDouble();

  static double _sum(
    List<PaymentStage> stages,
    DateTime today,
    PaymentStageState state,
  ) {
    return stages
        .where((stage) => stage.stateOn(today) == state)
        .fold(0.0, (total, stage) => total + stage.amount);
  }
}

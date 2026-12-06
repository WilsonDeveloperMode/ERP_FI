import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:erp_fi/commissions/models/commission_models.dart';
import 'package:erp_fi/payments/models/payment_stage.dart';
import 'package:erp_fi/shared/formatters.dart';

class DashboardContract {
  const DashboardContract({
    required this.id,
    required this.contractNumber,
    required this.customerName,
    required this.projectTitle,
    required this.status,
    required this.totalAmount,
  });

  final String id;
  final String contractNumber;
  final String customerName;
  final String projectTitle;
  final String status;
  final double totalAmount;

  factory DashboardContract.fromMap(Map<String, dynamic> map) {
    return DashboardContract(
      id: map['id'] as String,
      contractNumber: (map['contract_number'] as String?) ?? '',
      customerName: (map['customer_name'] as String?) ?? '',
      projectTitle: (map['project_title'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'Pending',
      totalAmount: parseNumeric(map['total_amount']),
    );
  }
}

/// A payment stage with the contract it belongs to.
class DuePayment {
  const DuePayment(this.stage, this.contract);

  final PaymentStage stage;
  final DashboardContract contract;
}

/// Everything the dashboard shows, worked out from what the user may see.
class DashboardData {
  DashboardData({
    required this.contracts,
    required List<PaymentStage> stages,
    required this.commission,
    required DateTime today,
  }) : _today = DateTime(today.year, today.month, today.day) {
    final byId = {for (final c in contracts) c.id: c};
    for (final stage in stages) {
      final contract = byId[stage.contractId];
      final state = stage.stateOn(_today);
      if (state == PaymentStageState.paid) {
        collected += stage.amount;
        final paidAt = stage.paidAt;
        if (paidAt != null &&
            paidAt.year == _today.year &&
            paidAt.month == _today.month) {
          collectedThisMonth += stage.amount;
        }
        continue;
      }
      scheduledUnpaid += stage.amount;
      if (state == PaymentStageState.overdue) {
        overdue += stage.amount;
        overdueCount++;
      }
      if (contract != null &&
          !stage.dueDate.isAfter(_today.add(const Duration(days: 30)))) {
        due.add(DuePayment(stage, contract));
      }
    }
    due.sort((a, b) => a.stage.dueDate.compareTo(b.stage.dueDate));
  }

  final List<DashboardContract> contracts;
  final List<CommissionShare> commission;
  final DateTime _today;

  double collected = 0;
  double collectedThisMonth = 0;
  double scheduledUnpaid = 0;
  double overdue = 0;
  int overdueCount = 0;

  /// Unpaid stages that are overdue or due in the next 30 days, soonest first.
  final List<DuePayment> due = [];

  double get contractValue =>
      contracts.fold(0.0, (total, c) => total + c.totalAmount);

  double get outstanding =>
      (contractValue - collected).clamp(0, double.infinity).toDouble();

  /// Contract value that has no payment stage yet.
  double get unscheduled => (contractValue - collected - scheduledUnpaid)
      .clamp(0, double.infinity)
      .toDouble();

  int countWithStatus(String status) =>
      contracts.where((c) => c.status == status).length;

  double get commissionTotal =>
      commission.fold(0.0, (t, s) => t + s.commissionAmount);
  double get commissionPaid => commission.fold(0.0, (t, s) => t + s.paidAmount);
}

class DashboardRepository {
  DashboardRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Row Level Security limits all of this to what the user may see.
  Future<DashboardData> load({required bool includeCommission}) async {
    final results = await Future.wait([
      _client
          .from('contracts')
          .select(
            'id, contract_number, customer_name, project_title, status, total_amount',
          ),
      _client.from('payment_stages').select(),
      if (includeCommission)
        _client.from('commission_overview').select()
      else
        Future.value(const <Map<String, dynamic>>[]),
    ]);

    return DashboardData(
      contracts: results[0].map(DashboardContract.fromMap).toList(),
      stages: results[1].map(PaymentStage.fromMap).toList(),
      commission: results[2].map(CommissionShare.fromMap).toList(),
      today: DateTime.now(),
    );
  }
}

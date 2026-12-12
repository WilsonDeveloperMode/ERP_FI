import 'package:erp_fi/shared/formatters.dart';

enum CommissionPayState { unpaid, partial, paid }

/// One staff member's share of one contract's commission
/// (a row of the `commission_overview` view).
class CommissionShare {
  const CommissionShare({
    required this.id,
    required this.contractId,
    required this.contractNumber,
    required this.projectTitle,
    required this.customerName,
    required this.contractStatus,
    required this.commissionPool,
    required this.staffId,
    required this.staffName,
    required this.commissionPercent,
    required this.commissionAmount,
    required this.paidAmount,
    this.department,
    this.responsibility = '',
  });

  final String id;
  final String contractId;
  final String contractNumber;
  final String projectTitle;
  final String customerName;
  final String contractStatus;
  final double commissionPool;
  final String staffId;
  final String staffName;
  final String? department;
  final String responsibility;
  final double commissionPercent;
  final double commissionAmount;
  final double paidAmount;

  double get remaining =>
      (commissionAmount - paidAmount).clamp(0, double.infinity).toDouble();

  CommissionPayState get payState {
    if (paidAmount <= 0) {
      return CommissionPayState.unpaid;
    }
    return paidAmount >= commissionAmount
        ? CommissionPayState.paid
        : CommissionPayState.partial;
  }

  String get payStateLabel => switch (payState) {
    CommissionPayState.paid => 'Paid',
    CommissionPayState.partial => 'Partly Paid',
    CommissionPayState.unpaid => 'Unpaid',
  };

  factory CommissionShare.fromMap(Map<String, dynamic> map) {
    return CommissionShare(
      id: map['contract_staff_id'] as String,
      contractId: map['contract_id'] as String,
      contractNumber: (map['contract_number'] as String?) ?? '',
      projectTitle: (map['project_title'] as String?) ?? '',
      customerName: (map['customer_name'] as String?) ?? '',
      contractStatus: (map['contract_status'] as String?) ?? '',
      commissionPool: parseNumeric(map['commission_pool']),
      staffId: map['staff_id'] as String,
      staffName: formatPersonName(map['staff_name'] as String?),
      department: map['department'] as String?,
      responsibility: (map['responsibility'] as String?) ?? '',
      commissionPercent: parseNumeric(map['commission_percent']),
      commissionAmount: parseNumeric(map['commission_amount']),
      paidAmount: parseNumeric(map['paid_amount']),
    );
  }
}

class CommissionPayout {
  const CommissionPayout({
    required this.id,
    required this.contractStaffId,
    required this.amount,
    required this.paidAt,
    this.proofPath,
    this.notes = '',
  });

  final String id;
  final String contractStaffId;
  final double amount;
  final DateTime paidAt;
  final String? proofPath;
  final String notes;

  factory CommissionPayout.fromMap(Map<String, dynamic> map) {
    return CommissionPayout(
      id: map['id'] as String,
      contractStaffId: map['contract_staff_id'] as String,
      amount: parseNumeric(map['amount']),
      paidAt: DateTime.parse(map['paid_at'] as String),
      proofPath: map['proof_path'] as String?,
      notes: (map['notes'] as String?) ?? '',
    );
  }
}

/// A staff member who can be assigned to a contract.
class StaffMember {
  const StaffMember({
    required this.id,
    required this.fullName,
    this.department,
  });

  final String id;
  final String fullName;
  final String? department;

  String get label => department == null || department!.isEmpty
      ? fullName
      : '$fullName ($department)';

  factory StaffMember.fromMap(Map<String, dynamic> map) {
    return StaffMember(
      id: map['id'] as String,
      fullName: formatPersonName(map['full_name'] as String?),
      department: map['department'] as String?,
    );
  }
}

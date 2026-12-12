import 'package:erp_fi/shared/formatters.dart';

/// One priced line under a section, e.g.
/// `1 ls | Pintu Sliding Uk. (125,5x304,5) ... | Rp 58.000.000`.
class ContractLineItem {
  const ContractLineItem({
    this.quantity = '',
    this.unit = '',
    required this.description,
    this.amount = 0,
  });

  /// Kept as text so "1", "2,5" or "" all work.
  final String quantity;

  /// "ls", "unit", "m2" ...
  final String unit;
  final String description;
  final double amount;

  factory ContractLineItem.fromJson(Object? value) {
    // Older contracts stored each line as plain text.
    if (value is! Map) {
      return ContractLineItem(description: value?.toString() ?? '');
    }
    return ContractLineItem(
      quantity: (value['quantity'] ?? '').toString(),
      unit: (value['unit'] as String?) ?? '',
      description: (value['description'] as String?) ?? '',
      amount: parseNumeric(value['amount']),
    );
  }

  Map<String, dynamic> toMap() => {
    'quantity': quantity,
    'unit': unit,
    'description': description,
    'amount': amount,
  };
}

/// A heading group in the offer (the green bar), e.g. "Kamar Bagus",
/// with its own lines and notes.
class ContractSection {
  const ContractSection({
    required this.title,
    required this.items,
    this.finish = '',
    this.sectionNotes = '',
  });

  final String title;
  final List<ContractLineItem> items;
  final String finish;

  /// Free text, one note per line ("Finishing duco milesi", ...).
  final String sectionNotes;

  double get subtotal => items.fold(0, (sum, item) => sum + item.amount);

  factory ContractSection.fromMap(Map<String, dynamic> map) {
    final rawItems = map['line_items'] as List<dynamic>? ?? const [];

    return ContractSection(
      title: (map['title'] as String?) ?? '',
      items: rawItems.map(ContractLineItem.fromJson).toList(),
      finish: (map['finish'] as String?) ?? '',
      sectionNotes: (map['section_notes'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'line_items': items.map((item) => item.toMap()).toList(),
      'finish': finish,
      'section_notes': sectionNotes,
    };
  }
}

class ContractRecord {
  const ContractRecord({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.recipientName,
    required this.recipientAddress,
    required this.contractNumber,
    required this.subject,
    required this.projectTitle,
    required this.city,
    required this.status,
    required this.contractDate,
    required this.totalAmount,
    required this.sections,
    this.introMessage = '',
    this.materialDetails = '',
    this.closingNotes = '',
    required this.createdAt,
    this.contractFilePath,
    this.commissionPool = 0,
    this.createdBy,
    this.picId,
    this.picName = '',
  });

  /// Contract statuses from the PDD.
  static const statuses = ['Pending', 'Active', 'Completed'];

  final String id;
  final String customerId;
  final String customerName;
  final String recipientName;
  final String recipientAddress;
  final String contractNumber;
  final String subject;
  final String projectTitle;
  final String city;
  final String status;
  final DateTime contractDate;
  final double totalAmount;
  final List<ContractSection> sections;
  final String introMessage;
  final String materialDetails;
  final String closingNotes;
  final DateTime createdAt;

  /// Path of the uploaded contract PDF in the `contract-files` bucket.
  final String? contractFilePath;

  /// Total commission for this contract, split between assigned staff.
  final double commissionPool;
  final String? createdBy;

  /// Staff member in charge of this contract (row in `public.profiles`).
  final String? picId;
  final String picName;

  /// Columns to select, with the PIC's name joined from `profiles`.
  static const selectColumns = '*, pic:profiles!pic_id(full_name)';

  ContractRecord copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? recipientName,
    String? recipientAddress,
    String? contractNumber,
    String? subject,
    String? projectTitle,
    String? city,
    String? status,
    DateTime? contractDate,
    double? totalAmount,
    List<ContractSection>? sections,
    String? introMessage,
    String? materialDetails,
    String? closingNotes,
    DateTime? createdAt,
    String? contractFilePath,
    double? commissionPool,
    String? picId,
    String? picName,
  }) {
    return ContractRecord(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      recipientName: recipientName ?? this.recipientName,
      recipientAddress: recipientAddress ?? this.recipientAddress,
      contractNumber: contractNumber ?? this.contractNumber,
      subject: subject ?? this.subject,
      projectTitle: projectTitle ?? this.projectTitle,
      city: city ?? this.city,
      status: status ?? this.status,
      contractDate: contractDate ?? this.contractDate,
      totalAmount: totalAmount ?? this.totalAmount,
      sections: sections ?? this.sections,
      introMessage: introMessage ?? this.introMessage,
      materialDetails: materialDetails ?? this.materialDetails,
      closingNotes: closingNotes ?? this.closingNotes,
      createdAt: createdAt ?? this.createdAt,
      contractFilePath: contractFilePath ?? this.contractFilePath,
      commissionPool: commissionPool ?? this.commissionPool,
      createdBy: createdBy,
      picId: picId ?? this.picId,
      picName: picName ?? this.picName,
    );
  }

  factory ContractRecord.fromMap(Map<String, dynamic> map) {
    final rawSections = map['sections'] as List<dynamic>? ?? const [];
    final totalAmountValue = map['total_amount'];

    return ContractRecord(
      id: map['id'] as String,
      customerId: map['customer_id'] as String,
      customerName: (map['customer_name'] as String?) ?? '',
      recipientName: (map['recipient_name'] as String?) ?? '',
      recipientAddress: (map['recipient_address'] as String?) ?? '',
      contractNumber: map['contract_number'] as String,
      subject: map['subject'] as String,
      projectTitle: map['project_title'] as String,
      city: (map['city'] as String?) ?? 'Surabaya',
      status: (map['status'] as String?) ?? 'Pending',
      contractDate: DateTime.parse(map['contract_date'] as String),
      totalAmount: totalAmountValue is int
          ? totalAmountValue.toDouble()
          : (totalAmountValue as num?)?.toDouble() ?? 0,
      sections: rawSections
          .map(
            (section) =>
                ContractSection.fromMap(section as Map<String, dynamic>),
          )
          .toList(),
      introMessage: (map['intro_message'] as String?) ?? '',
      materialDetails: (map['material_details'] as String?) ?? '',
      closingNotes: (map['closing_notes'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      contractFilePath: map['contract_file_path'] as String?,
      commissionPool: parseNumeric(map['commission_pool']),
      createdBy: map['created_by'] as String?,
      picId: map['pic_id'] as String?,
      picName: formatPersonName(
        (map['pic'] as Map<String, dynamic>?)?['full_name'] as String?,
      ),
    );
  }

  /// Leaves out an empty contract number: the database assigns the next one.
  Map<String, dynamic> toInsertMap() {
    final map = _toDatabaseMap();
    if (contractNumber.trim().isEmpty) {
      map.remove('contract_number');
    }
    return map;
  }

  Map<String, dynamic> toUpdateMap() {
    return _toDatabaseMap();
  }

  Map<String, dynamic> _toDatabaseMap() {
    return {
      'customer_id': customerId,
      'customer_name': customerName,
      'recipient_name': recipientName,
      'recipient_address': recipientAddress,
      'contract_number': contractNumber,
      'subject': subject,
      'project_title': projectTitle,
      'city': city,
      'status': status,
      'contract_date': contractDate.toIso8601String().split('T').first,
      'total_amount': totalAmount,
      'sections': sections.map((section) => section.toMap()).toList(),
      'intro_message': introMessage.isEmpty ? null : introMessage,
      'material_details': materialDetails.isEmpty ? null : materialDetails,
      'closing_notes': closingNotes.isEmpty ? null : closingNotes,
      'pic_id': picId,
    };
  }
}

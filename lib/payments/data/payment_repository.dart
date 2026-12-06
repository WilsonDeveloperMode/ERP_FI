import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:erp_fi/payments/models/payment_stage.dart';
import 'package:erp_fi/shared/data/file_storage.dart';
import 'package:erp_fi/shared/formatters.dart';

class PaymentRepository {
  PaymentRepository({SupabaseClient? client, FileStorage? storage})
    : _client = client ?? Supabase.instance.client,
      _storage = storage ?? FileStorage(client: client);

  final SupabaseClient _client;
  final FileStorage _storage;

  Future<List<PaymentStage>> fetchStages(String contractId) async {
    final rows = await _client
        .from('payment_stages')
        .select()
        .eq('contract_id', contractId)
        .order('stage_number');
    return rows.map(PaymentStage.fromMap).toList();
  }

  Future<void> createStage({
    required String contractId,
    required int stageNumber,
    required String label,
    required DateTime dueDate,
    required double amount,
  }) async {
    await _client.from('payment_stages').insert({
      'contract_id': contractId,
      'stage_number': stageNumber,
      'label': label.isEmpty ? null : label,
      'due_date': toDateColumn(dueDate),
      'amount': amount,
    });
  }

  Future<void> updateStage({
    required String stageId,
    required String label,
    required DateTime dueDate,
    required double amount,
  }) async {
    await _client
        .from('payment_stages')
        .update({
          'label': label.isEmpty ? null : label,
          'due_date': toDateColumn(dueDate),
          'amount': amount,
        })
        .eq('id', stageId);
  }

  Future<void> deleteStage(String stageId) async {
    await _client.from('payment_stages').delete().eq('id', stageId);
  }

  /// Splits [total] into [count] equal monthly stages, rounding into the last one.
  Future<void> createEqualStages({
    required String contractId,
    required double total,
    required int count,
    required DateTime firstDueDate,
    int startNumber = 1,
  }) async {
    final each = (total / count).floorToDouble();
    final rows = List.generate(count, (index) {
      final due = DateTime(
        firstDueDate.year,
        firstDueDate.month + index,
        firstDueDate.day,
      );
      final amount = index == count - 1 ? total - each * (count - 1) : each;
      return {
        'contract_id': contractId,
        'stage_number': startNumber + index,
        'due_date': toDateColumn(due),
        'amount': amount,
      };
    });
    await _client.from('payment_stages').insert(rows);
  }

  Future<void> markPaid({
    required PaymentStage stage,
    required DateTime paidAt,
    required String notes,
    PickedUpload? proof,
  }) async {
    String? proofPath = stage.proofPath;
    if (proof != null) {
      proofPath = await _storage.upload(
        bucket: StorageBuckets.paymentProofs,
        path:
            '${stage.contractId}/${stage.id}-${DateTime.now().millisecondsSinceEpoch}.${proof.extension}',
        file: proof,
      );
    }
    await _client
        .from('payment_stages')
        .update({
          'status': 'Paid',
          'paid_at': toDateColumn(paidAt),
          'proof_path': proofPath,
          'notes': notes.isEmpty ? null : notes,
        })
        .eq('id', stage.id);
  }

  Future<void> markUnpaid(String stageId) async {
    await _client
        .from('payment_stages')
        .update({'status': 'Pending', 'paid_at': null})
        .eq('id', stageId);
  }

  Future<void> openProof(PaymentStage stage) {
    return _storage.open(
      bucket: StorageBuckets.paymentProofs,
      path: stage.proofPath!,
    );
  }
}

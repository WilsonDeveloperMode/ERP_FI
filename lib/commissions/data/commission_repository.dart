import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:erp_fi/commissions/models/commission_models.dart';
import 'package:erp_fi/shared/data/file_storage.dart';
import 'package:erp_fi/shared/formatters.dart';

class CommissionRepository {
  CommissionRepository({SupabaseClient? client, FileStorage? storage})
    : _client = client ?? Supabase.instance.client,
      _storage = storage ?? FileStorage(client: client);

  final SupabaseClient _client;
  final FileStorage _storage;

  /// Staff see only their own rows; admin and finance see everyone's.
  Future<List<CommissionShare>> fetchShares({String? contractId}) async {
    var query = _client.from('commission_overview').select();
    if (contractId != null) {
      query = query.eq('contract_id', contractId);
    }
    final rows = await query.order('contract_number', ascending: false);
    return rows.map(CommissionShare.fromMap).toList();
  }

  Future<List<StaffMember>> fetchStaff() async {
    final rows = await _client.from('profiles').select().order('full_name');
    return rows.map(StaffMember.fromMap).toList();
  }

  Future<void> setCommissionPool(String contractId, double amount) async {
    await _client
        .from('contracts')
        .update({'commission_pool': amount})
        .eq('id', contractId);
  }

  Future<void> addShare({
    required String contractId,
    required String staffId,
    required String responsibility,
    required double percent,
  }) async {
    await _client.from('contract_staff').insert({
      'contract_id': contractId,
      'staff_id': staffId,
      'responsibility': responsibility.isEmpty ? null : responsibility,
      'commission_percent': percent,
    });
  }

  Future<void> updateShare({
    required String shareId,
    required String responsibility,
    required double percent,
  }) async {
    await _client
        .from('contract_staff')
        .update({
          'responsibility': responsibility.isEmpty ? null : responsibility,
          'commission_percent': percent,
        })
        .eq('id', shareId);
  }

  Future<void> removeShare(String shareId) async {
    await _client.from('contract_staff').delete().eq('id', shareId);
  }

  Future<List<CommissionPayout>> fetchPayouts(String shareId) async {
    final rows = await _client
        .from('commission_payouts')
        .select()
        .eq('contract_staff_id', shareId)
        .order('paid_at');
    return rows.map(CommissionPayout.fromMap).toList();
  }

  Future<void> recordPayout({
    required CommissionShare share,
    required double amount,
    required DateTime paidAt,
    required String notes,
    PickedUpload? proof,
  }) async {
    String? proofPath;
    if (proof != null) {
      proofPath = await _storage.upload(
        bucket: StorageBuckets.commissionProofs,
        path:
            '${share.staffId}/${share.id}-${DateTime.now().millisecondsSinceEpoch}.${proof.extension}',
        file: proof,
      );
    }
    await _client.from('commission_payouts').insert({
      'contract_staff_id': share.id,
      'amount': amount,
      'paid_at': toDateColumn(paidAt),
      'proof_path': proofPath,
      'notes': notes.isEmpty ? null : notes,
    });
  }

  Future<void> deletePayout(String payoutId) async {
    await _client.from('commission_payouts').delete().eq('id', payoutId);
  }

  Future<void> openProof(CommissionPayout payout) {
    return _storage.open(
      bucket: StorageBuckets.commissionProofs,
      path: payout.proofPath!,
    );
  }
}

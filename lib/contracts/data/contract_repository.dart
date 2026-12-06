import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/shared/data/file_storage.dart';

class ContractRepository {
  ContractRepository({SupabaseClient? client, FileStorage? storage})
    : _client = client ?? Supabase.instance.client,
      _storage = storage ?? FileStorage(client: client);

  final SupabaseClient _client;
  final FileStorage _storage;

  Future<List<ContractRecord>> fetchContracts() async {
    final rows = await _client
        .from('contracts')
        .select()
        .order('contract_date', ascending: false)
        .order('created_at', ascending: false);

    return rows.map((row) => ContractRecord.fromMap(row)).toList();
  }

  Future<ContractRecord> createContract(ContractRecord contract) async {
    final row = await _client
        .from('contracts')
        .insert(contract.toInsertMap())
        .select()
        .single();

    return ContractRecord.fromMap(row);
  }

  Future<ContractRecord> updateContract(ContractRecord contract) async {
    final row = await _client
        .from('contracts')
        .update(contract.toUpdateMap())
        .eq('id', contract.id)
        .select()
        .single();

    return ContractRecord.fromMap(row);
  }

  Future<ContractRecord> fetchContract(String id) async {
    final row = await _client.from('contracts').select().eq('id', id).single();
    return ContractRecord.fromMap(row);
  }

  /// Uploads (or replaces) the single contract PDF.
  Future<ContractRecord> uploadContractFile(
    ContractRecord contract,
    PickedUpload file,
  ) async {
    final path = await _storage.upload(
      bucket: StorageBuckets.contractFiles,
      path:
          '${contract.id}/${contract.contractNumber.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.pdf',
      file: file,
    );
    final row = await _client
        .from('contracts')
        .update({'contract_file_path': path})
        .eq('id', contract.id)
        .select()
        .single();
    return ContractRecord.fromMap(row);
  }

  Future<void> openContractFile(ContractRecord contract) {
    return _storage.open(
      bucket: StorageBuckets.contractFiles,
      path: contract.contractFilePath!,
    );
  }
}

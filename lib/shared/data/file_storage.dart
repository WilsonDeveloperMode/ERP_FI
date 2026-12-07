import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// Private Supabase storage buckets created by the Phase 1 migration.
abstract final class StorageBuckets {
  static const contractFiles = 'contract-files';
  static const paymentProofs = 'payment-proofs';
  static const commissionProofs = 'commission-proofs';
}

class PickedUpload {
  const PickedUpload({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  String get extension {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  String get contentType => switch (extension) {
    'pdf' => 'application/pdf',
    'png' => 'image/png',
    'jpg' || 'jpeg' => 'image/jpeg',
    'webp' => 'image/webp',
    'heic' => 'image/heic',
    'xls' => 'application/vnd.ms-excel',
    'xlsx' =>
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    _ => 'application/octet-stream',
  };
}

class FileStorage {
  FileStorage({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const proofExtensions = ['pdf', 'png', 'jpg', 'jpeg', 'webp', 'heic'];

  /// Contract files: PDF, a photo of the signed contract, or an Excel sheet.
  static const contractExtensions = [...proofExtensions, 'xls', 'xlsx'];

  /// Opens the system file picker. Returns null if the user cancels.
  static Future<PickedUpload?> pick({required List<String> extensions}) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    if (file == null) {
      return null;
    }
    return PickedUpload(name: file.name, bytes: await file.readAsBytes());
  }

  Future<String> upload({
    required String bucket,
    required String path,
    required PickedUpload file,
  }) async {
    await _client.storage
        .from(bucket)
        .uploadBinary(
          path,
          file.bytes,
          fileOptions: FileOptions(contentType: file.contentType, upsert: true),
        );
    return path;
  }

  /// Opens a private file in the browser or default viewer for 10 minutes.
  Future<void> open({required String bucket, required String path}) async {
    final url = await _client.storage.from(bucket).createSignedUrl(path, 600);
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}

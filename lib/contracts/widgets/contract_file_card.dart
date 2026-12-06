import 'package:flutter/material.dart';

import 'package:erp_fi/contracts/data/contract_repository.dart';
import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/erp_shell/widgets/erp_section_heading.dart';
import 'package:erp_fi/shared/data/file_storage.dart';
import 'package:erp_fi/shared/widgets/feedback.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// The signed contract PDF: one file per contract.
class ContractFileCard extends StatefulWidget {
  const ContractFileCard({
    required this.contract,
    required this.repository,
    required this.canEdit,
    required this.onUploaded,
    super.key,
  });

  final ContractRecord contract;
  final ContractRepository repository;
  final bool canEdit;
  final ValueChanged<ContractRecord> onUploaded;

  @override
  State<ContractFileCard> createState() => _ContractFileCardState();
}

class _ContractFileCardState extends State<ContractFileCard> {
  bool _isBusy = false;

  @override
  Widget build(BuildContext context) {
    final path = widget.contract.contractFilePath;
    final hasFile = path != null;

    return ErpPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ErpSectionHeading(
            title: 'Contract File',
            subtitle: 'The signed contract PDF',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  hasFile
                      ? Icons.picture_as_pdf_rounded
                      : Icons.upload_file_rounded,
                  color: hasFile ? AppColors.danger : AppColors.secondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    hasFile ? path.split('/').last : 'No PDF uploaded yet.',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_isBusy)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else ...[
                  if (hasFile)
                    TextButton.icon(
                      onPressed: _open,
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: const Text('Open'),
                    ),
                  if (widget.canEdit)
                    TextButton.icon(
                      onPressed: _upload,
                      icon: const Icon(Icons.upload_rounded, size: 18),
                      label: Text(hasFile ? 'Replace' : 'Upload PDF'),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _upload() async {
    final file = await FileStorage.pick(extensions: const ['pdf']);
    if (file == null || !mounted) {
      return;
    }
    if (widget.contract.contractFilePath != null) {
      final confirmed = await confirmAction(
        context,
        title: 'Replace contract PDF?',
        message: 'The current file will be replaced by ${file.name}.',
        confirmLabel: 'Replace',
      );
      if (!confirmed) {
        return;
      }
    }
    setState(() => _isBusy = true);
    try {
      final updated = await widget.repository.uploadContractFile(
        widget.contract,
        file,
      );
      widget.onUploaded(updated);
      if (mounted) {
        showSuccess(context, 'Contract PDF uploaded.');
      }
    } catch (error) {
      if (mounted) {
        showFailure(context, 'Could not upload the PDF.', error);
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _open() async {
    try {
      await widget.repository.openContractFile(widget.contract);
    } catch (error) {
      if (mounted) {
        showFailure(context, 'Could not open the PDF.', error);
      }
    }
  }
}

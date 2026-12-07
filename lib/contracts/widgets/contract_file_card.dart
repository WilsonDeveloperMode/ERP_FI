import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/contracts/data/contract_repository.dart';
import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/contracts/widgets/contract_form_dialog.dart';
import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/erp_shell/widgets/erp_section_heading.dart';
import 'package:erp_fi/shared/data/file_storage.dart';
import 'package:erp_fi/shared/widgets/feedback.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// The signed contract file (PDF, photo or Excel): one file per contract.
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
            subtitle: 'The signed contract: PDF, photo or Excel',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  contractFileIcon(path),
                  color: hasFile ? AppColors.primary : AppColors.secondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    hasFile ? path.split('/').last : 'No file uploaded yet.',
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
                      icon: const Icon(AppIcons.arrowSquareOut, size: 18),
                      label: const Text('Open'),
                    ),
                  if (widget.canEdit)
                    TextButton.icon(
                      onPressed: _upload,
                      icon: const Icon(AppIcons.uploadSimple, size: 18),
                      label: Text(hasFile ? 'Replace' : 'Upload file'),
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
    final file = await FileStorage.pick(
      extensions: FileStorage.contractExtensions,
    );
    if (file == null || !mounted) {
      return;
    }
    if (widget.contract.contractFilePath != null) {
      final confirmed = await confirmAction(
        context,
        title: 'Replace contract file?',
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
        showSuccess(context, 'Contract file uploaded.');
      }
    } catch (error) {
      if (mounted) {
        showFailure(context, 'Could not upload the file.', error);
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
        showFailure(context, 'Could not open the file.', error);
      }
    }
  }
}

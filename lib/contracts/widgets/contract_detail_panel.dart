import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/erp_shell/models/erp_record_models.dart';
import 'package:erp_fi/erp_shell/widgets/erp_key_value_grid.dart';
import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/erp_shell/widgets/erp_section_heading.dart';
import 'package:erp_fi/erp_shell/widgets/erp_status_badge.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/theme/app_colors.dart';

class ContractDetailPanel extends StatelessWidget {
  const ContractDetailPanel({required this.contract, super.key});

  final ContractRecord? contract;

  @override
  Widget build(BuildContext context) {
    if (contract == null) {
      return ErpPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ErpSectionHeading(
              title: 'Contract Detail',
              subtitle: 'Select a contract to review its offer structure.',
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'No contract selected yet. Pick one from the list or create a new contract from a customer.',
              ),
            ),
          ],
        ),
      );
    }

    final selectedContract = contract!;

    return ErpPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ErpSectionHeading(
                  title: selectedContract.projectTitle,
                  subtitle: selectedContract.contractNumber,
                ),
              ),
              ErpStatusBadge(value: selectedContract.status),
            ],
          ),
          const SizedBox(height: 18),
          ErpKeyValueGrid(entries: _buildSummaryEntries(selectedContract)),
          // Older contracts were written as full offers; keep showing that
          // content when it exists.
          if (selectedContract.introMessage.isNotEmpty) ...[
            const SizedBox(height: 16),
            _DetailCard(
              title: 'Intro',
              child: Text(selectedContract.introMessage),
            ),
          ],
          if (selectedContract.sections.isNotEmpty) ...[
            const SizedBox(height: 16),
            _DetailCard(
              title: 'Scope of Work',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...selectedContract.sections.map(
                    (section) => _SectionBlock(section: section),
                  ),
                  Text(
                    'Grand total  ${formatRupiah(selectedContract.totalAmount)}',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ],
          if (selectedContract.materialDetails.isNotEmpty) ...[
            const SizedBox(height: 16),
            _DetailCard(
              title: 'Material Details',
              child: Text(selectedContract.materialDetails),
            ),
          ],
          if (selectedContract.closingNotes.isNotEmpty) ...[
            const SizedBox(height: 16),
            _DetailCard(
              title: 'Closing Notes',
              child: Text(selectedContract.closingNotes),
            ),
          ],
        ],
      ),
    );
  }

  List<KeyValueEntry> _buildSummaryEntries(ContractRecord contract) {
    return [
      KeyValueEntry('Customer', contract.customerName),
      KeyValueEntry('Project Title', contract.projectTitle),
      KeyValueEntry('Value', formatRupiah(contract.totalAmount)),
      KeyValueEntry('PIC', contract.picName.isEmpty ? '-' : contract.picName),
      KeyValueEntry(
        'Contract Date',
        DateFormat('dd MMMM yyyy').format(contract.contractDate),
      ),
    ];
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({required this.section});

  final ContractSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notes = section.sectionNotes
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.sectionBand,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              section.title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              children: [
                for (final item in section.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 56,
                          child: Text(
                            [
                              item.quantity,
                              item.unit,
                            ].where((part) => part.isNotEmpty).join(' '),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          item.amount > 0 ? formatRupiah(item.amount) : '',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (section.finish.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Finish / Option: ${section.finish}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Note',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final note in notes)
                    Text(
                      '*) $note',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                ],
              ),
            ),
          if (section.subtotal > 0)
            Container(
              color: AppColors.canvas,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Sub total  ${formatRupiah(section.subtotal)}',
                textAlign: TextAlign.right,
                style: theme.textTheme.titleSmall,
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/erp_shell/widgets/erp_simple_search_bar.dart';
import 'package:erp_fi/erp_shell/widgets/erp_states.dart';
import 'package:erp_fi/erp_shell/widgets/erp_status_badge.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/theme/app_colors.dart';

class ContractListPanel extends StatefulWidget {
  const ContractListPanel({
    required this.contracts,
    required this.onOpen,
    required this.searchController,
    required this.onSearchChanged,
    super.key,
  });

  final List<ContractRecord> contracts;
  final ValueChanged<ContractRecord> onOpen;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  @override
  State<ContractListPanel> createState() => _ContractListPanelState();
}

class _ContractListPanelState extends State<ContractListPanel> {
  String? _status;

  @override
  Widget build(BuildContext context) {
    final contracts = _status == null
        ? widget.contracts
        : widget.contracts.where((c) => c.status == _status).toList();

    final search = ErpSimpleSearchBar(
      hint: 'Search by contract no., customer or project',
      controller: widget.searchController,
      onChanged: widget.onSearchChanged,
    );
    final filter = SegmentedButton<String?>(
      showSelectedIcon: false,
      segments: [
        const ButtonSegment(value: null, label: Text('All')),
        for (final status in ContractRecord.statuses)
          ButtonSegment(value: status, label: Text(status)),
      ],
      selected: {_status},
      onSelectionChanged: (value) => setState(() => _status = value.first),
    );

    return ErpPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 720) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [search, const SizedBox(height: 12), filter],
                );
              }
              return Row(
                children: [
                  Expanded(child: search),
                  const SizedBox(width: 16),
                  filter,
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          if (contracts.isEmpty)
            ErpEmptyState(
              icon: AppIcons.fileText,
              title: widget.contracts.isEmpty && _status == null
                  ? 'No contracts found'
                  : 'Nothing matches this filter',
              message: widget.contracts.isEmpty && _status == null
                  ? 'Create a contract with "New contract", or change your '
                        'search.'
                  : null,
            )
          else
            for (var i = 0; i < contracts.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _ContractRow(
                contract: contracts[i],
                onTap: () => widget.onOpen(contracts[i]),
              ),
            ],
        ],
      ),
    );
  }
}

class _ContractRow extends StatefulWidget {
  const _ContractRow({required this.contract, required this.onTap});

  final ContractRecord contract;
  final VoidCallback onTap;

  @override
  State<_ContractRow> createState() => _ContractRowState();
}

class _ContractRowState extends State<_ContractRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contract = widget.contract;

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${contract.contractNumber}  ·  ${contract.customerName}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          [
            contract.projectTitle,
            formatDate(contract.contractDate),
            if (contract.contractFilePath != null) 'File attached',
          ].join('  ·  '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _hovered
              ? AppColors.surfaceTint.withValues(alpha: 0.6)
              : AppColors.canvas,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _hovered ? AppColors.border : Colors.transparent,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      AppIcons.fileText,
                      size: 20,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: details),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRupiah(contract.totalAmount),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ErpStatusBadge(value: contract.status),
                    ],
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    AppIcons.caretRight,
                    color: _hovered
                        ? AppColors.ink
                        : AppColors.textSecondary.withValues(alpha: 0.6),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

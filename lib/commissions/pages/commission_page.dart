import 'package:flutter/material.dart';

import 'package:erp_fi/auth/data/session_controller.dart';
import 'package:erp_fi/commissions/data/commission_repository.dart';
import 'package:erp_fi/commissions/models/commission_models.dart';
import 'package:erp_fi/commissions/widgets/commission_actions.dart';
import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/erp_shell/widgets/erp_stat_card.dart';
import 'package:erp_fi/erp_shell/widgets/erp_states.dart';
import 'package:erp_fi/erp_shell/widgets/erp_top_header.dart';
import 'package:erp_fi/erp_shell/widgets/erp_status_badge.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// Commission across all contracts.
/// Staff see only their own ("My Commission"); admin and finance see everyone.
class CommissionPage extends StatefulWidget {
  const CommissionPage({this.repository, super.key});

  final CommissionRepository? repository;

  @override
  State<CommissionPage> createState() => _CommissionPageState();
}

class _CommissionPageState extends State<CommissionPage> {
  late final CommissionRepository _repository =
      widget.repository ?? CommissionRepository();
  late Future<List<CommissionShare>> _shares = _repository.fetchShares();
  String? _staffFilter;
  CommissionPayState? _stateFilter;

  void _reload() {
    setState(() {
      _shares = _repository.fetchShares();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = SessionScope.profileOf(context);
    final isManager = profile.isManager;

    return FutureBuilder<List<CommissionShare>>(
      future: _shares,
      builder: (context, snapshot) {
        final header = ErpTopHeader(
          title: 'Commission',
          emphasis: isManager ? 'Staff Commission' : 'My Commission',
          subtitle: isManager
              ? 'Every staff member\'s share per contract, and what has been paid.'
              : 'Your share of each contract you worked on, and what has been paid.',
          actions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: _reload,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        );
        if (snapshot.connectionState != ConnectionState.done) {
          return Column(children: [header, const ErpLoading()]);
        }
        if (snapshot.hasError) {
          return Column(
            children: [
              header,
              const SizedBox(height: 24),
              ErpEmptyState.error(onRetry: _reload),
            ],
          );
        }

        final all = snapshot.data!;
        final shares = all
            .where((s) => _staffFilter == null || s.staffId == _staffFilter)
            .where((s) => _stateFilter == null || s.payState == _stateFilter)
            .toList();
        final total = shares.fold(0.0, (t, s) => t + s.commissionAmount);
        final paid = shares.fold(0.0, (t, s) => t + s.paidAmount);
        final staffNames = {for (final s in all) s.staffId: s.staffName};

        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 24),
                ErpStatGrid(
                  children: [
                    ErpStatCard(
                      icon: Icons.percent_rounded,
                      label: 'Total commission',
                      value: formatRupiah(total),
                      caption: '${shares.length} contract shares',
                    ),
                    ErpStatCard(
                      icon: Icons.check_circle_outline_rounded,
                      label: 'Paid',
                      value: formatRupiah(paid),
                      color: AppColors.success,
                    ),
                    ErpStatCard(
                      icon: Icons.hourglass_bottom_rounded,
                      label: 'Not paid yet',
                      value: formatRupiah(
                        (total - paid).clamp(0, double.infinity),
                      ),
                      color: AppColors.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ErpPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (isManager)
                            SizedBox(
                              width: 240,
                              child: DropdownButtonFormField<String?>(
                                initialValue: _staffFilter,
                                decoration: const InputDecoration(
                                  labelText: 'Staff',
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: null,
                                    child: Text('All staff'),
                                  ),
                                  for (final entry in staffNames.entries)
                                    DropdownMenuItem(
                                      value: entry.key,
                                      child: Text(entry.value),
                                    ),
                                ],
                                onChanged: (value) =>
                                    setState(() => _staffFilter = value),
                              ),
                            ),
                          SegmentedButton<CommissionPayState?>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(value: null, label: Text('All')),
                              ButtonSegment(
                                value: CommissionPayState.unpaid,
                                label: Text('Unpaid'),
                              ),
                              ButtonSegment(
                                value: CommissionPayState.partial,
                                label: Text('Partly'),
                              ),
                              ButtonSegment(
                                value: CommissionPayState.paid,
                                label: Text('Paid'),
                              ),
                            ],
                            selected: {_stateFilter},
                            onSelectionChanged: (value) =>
                                setState(() => _stateFilter = value.first),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      if (shares.isEmpty)
                        ErpEmptyState(
                          icon: Icons.percent_rounded,
                          compact: true,
                          title: all.isEmpty
                              ? 'No commission yet'
                              : 'Nothing matches these filters',
                          message: all.isEmpty
                              ? (isManager
                                    ? 'Assign staff to a contract from the '
                                          'contract page to see it here.'
                                    : 'Your commission appears here once you '
                                          'are assigned to a contract.')
                              : null,
                        )
                      else
                        _buildTable(theme, shares, isManager),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTable(
    ThemeData theme,
    List<CommissionShare> shares,
    bool isManager,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingTextStyle: theme.textTheme.labelLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
          dataTextStyle: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.ink,
          ),
          columns: [
            const DataColumn(label: Text('Contract')),
            const DataColumn(label: Text('Customer / Project')),
            if (isManager) const DataColumn(label: Text('Staff')),
            const DataColumn(label: Text('Share'), numeric: true),
            const DataColumn(label: Text('Commission'), numeric: true),
            const DataColumn(label: Text('Paid'), numeric: true),
            const DataColumn(label: Text('Status')),
            const DataColumn(label: Text('')),
          ],
          rows: [
            for (final share in shares)
              DataRow(
                cells: [
                  DataCell(Text(share.contractNumber)),
                  DataCell(
                    Text('${share.customerName}\n${share.projectTitle}'),
                  ),
                  if (isManager) DataCell(Text(share.staffName)),
                  DataCell(
                    Text(
                      '${share.commissionPercent.toStringAsFixed(share.commissionPercent.truncateToDouble() == share.commissionPercent ? 0 : 2)}%',
                    ),
                  ),
                  DataCell(Text(formatRupiah(share.commissionAmount))),
                  DataCell(Text(formatRupiah(share.paidAmount))),
                  DataCell(ErpStatusBadge(value: share.payStateLabel)),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Payment history',
                          onPressed: () async {
                            if (await showCommissionPayouts(
                              context,
                              _repository,
                              share,
                              canEdit: isManager,
                            )) {
                              _reload();
                            }
                          },
                          icon: const Icon(Icons.receipt_long_outlined),
                        ),
                        if (isManager && share.remaining > 0)
                          IconButton(
                            tooltip: 'Record payment',
                            onPressed: () async {
                              if (await recordCommissionPayout(
                                context,
                                _repository,
                                share,
                              )) {
                                _reload();
                              }
                            },
                            icon: const Icon(Icons.payments_outlined),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

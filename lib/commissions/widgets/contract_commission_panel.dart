import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/commissions/data/commission_repository.dart';
import 'package:erp_fi/commissions/models/commission_models.dart';
import 'package:erp_fi/commissions/widgets/commission_actions.dart';
import 'package:erp_fi/commissions/widgets/commission_dialogs.dart';
import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/erp_shell/widgets/erp_section_heading.dart';
import 'package:erp_fi/erp_shell/widgets/erp_status_badge.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/shared/widgets/feedback.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// "Assigned Staff & Commission" for one contract.
/// Admin and finance see and edit everyone; staff see only their own share.
class ContractCommissionPanel extends StatefulWidget {
  const ContractCommissionPanel({
    required this.contract,
    required this.isManager,
    required this.onContractChanged,
    this.repository,
    super.key,
  });

  final ContractRecord contract;
  final bool isManager;

  /// Called after the commission pool changes so the page can reload the contract.
  final VoidCallback onContractChanged;
  final CommissionRepository? repository;

  @override
  State<ContractCommissionPanel> createState() =>
      _ContractCommissionPanelState();
}

class _ContractCommissionPanelState extends State<ContractCommissionPanel> {
  late final CommissionRepository _repository =
      widget.repository ?? CommissionRepository();
  List<CommissionShare> _shares = const [];
  bool _isLoading = true;
  bool _isSaving = false;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ContractCommissionPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contract.commissionPool != widget.contract.commissionPool ||
        oldWidget.contract.id != widget.contract.id) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final shares = await _repository.fetchShares(
        contractId: widget.contract.id,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _shares = shares;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  double get _totalPercent =>
      _shares.fold(0.0, (total, s) => total + s.commissionPercent);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contract = widget.contract;

    return ErpPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ErpSectionHeading(
                  title: widget.isManager
                      ? 'Assigned Staff & Commission'
                      : 'Your Commission',
                  subtitle: widget.isManager
                      ? 'Total commission ${formatRupiah(contract.commissionPool)}'
                      : 'Your share of this contract\'s commission',
                ),
              ),
              if (widget.isManager) ...[
                OutlinedButton.icon(
                  onPressed: _isSaving ? null : _editPool,
                  icon: const Icon(AppIcons.pencilSimple, size: 18),
                  label: const Text('Total commission'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _isSaving || _isLoading || _totalPercent >= 100
                      ? null
                      : _addShare,
                  icon: const Icon(AppIcons.userPlus, size: 18),
                  label: const Text('Assign staff'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_loadError != null)
            Row(
              children: [
                const Expanded(child: Text('Could not load commission.')),
                TextButton(onPressed: _load, child: const Text('Try again')),
              ],
            )
          else if (_shares.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                widget.isManager
                    ? 'No staff assigned yet. Assign the staff who worked on '
                          'this contract and their share of the commission.'
                    : 'You have no commission on this contract.',
              ),
            )
          else ...[
            _buildTable(theme),
            if (widget.isManager) ...[
              const SizedBox(height: 12),
              _buildTotalHint(theme),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildTotalHint(ThemeData theme) {
    final total = _totalPercent;
    final complete = (total - 100).abs() < 0.001;
    final noPool = widget.contract.commissionPool <= 0;
    final text = noPool
        ? 'Set the total commission so each share can be worked out.'
        : complete
        ? 'Shares add up to 100%.'
        : 'Shares add up to ${_percentText(total)}%. '
              '${_percentText(100 - total)}% is not assigned yet.';
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: complete && !noPool ? AppColors.success : AppColors.warning,
      ),
    );
  }

  Widget _buildTable(ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(10),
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
            const DataColumn(label: Text('Staff')),
            const DataColumn(label: Text('Responsibility')),
            const DataColumn(label: Text('Share'), numeric: true),
            const DataColumn(label: Text('Commission'), numeric: true),
            const DataColumn(label: Text('Paid'), numeric: true),
            const DataColumn(label: Text('Status')),
            const DataColumn(label: Text('')),
          ],
          rows: [
            for (final share in _shares)
              DataRow(
                cells: [
                  DataCell(Text(share.staffName)),
                  DataCell(
                    Text(
                      share.responsibility.isEmpty
                          ? (share.department ?? '-')
                          : share.responsibility,
                    ),
                  ),
                  DataCell(Text('${_percentText(share.commissionPercent)}%')),
                  DataCell(Text(formatRupiah(share.commissionAmount))),
                  DataCell(Text(formatRupiah(share.paidAmount))),
                  DataCell(ErpStatusBadge(value: share.payStateLabel)),
                  DataCell(_buildRowActions(share)),
                ],
              ),
            if (widget.isManager && _shares.length > 1)
              DataRow(
                cells: [
                  const DataCell(
                    Text(
                      'Total',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const DataCell(Text('')),
                  DataCell(Text('${_percentText(_totalPercent)}%')),
                  DataCell(
                    Text(
                      formatRupiah(
                        _shares.fold(0.0, (t, s) => t + s.commissionAmount),
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      formatRupiah(
                        _shares.fold(0.0, (t, s) => t + s.paidAmount),
                      ),
                    ),
                  ),
                  const DataCell(Text('')),
                  const DataCell(Text('')),
                ],
              ),
          ],
        ),
      ),
    );
  }

  static String _percentText(double value) => value == value.truncateToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);

  Widget _buildRowActions(CommissionShare share) {
    final history = IconButton(
      tooltip: 'Payment history',
      onPressed: () => _showHistory(share),
      icon: const Icon(AppIcons.receipt),
    );
    if (!widget.isManager) {
      return history;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        history,
        PopupMenuButton<String>(
          enabled: !_isSaving,
          tooltip: 'Commission actions',
          onSelected: (action) => switch (action) {
            'pay' => _pay(share),
            'edit' => _editShare(share),
            _ => _removeShare(share),
          },
          itemBuilder: (context) => [
            if (share.remaining > 0)
              const PopupMenuItem(value: 'pay', child: Text('Record payment')),
            const PopupMenuItem(value: 'edit', child: Text('Edit share')),
            const PopupMenuItem(
              value: 'remove',
              child: Text('Remove from contract'),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _run(
    Future<void> Function() action, {
    required String success,
    required String failure,
  }) async {
    setState(() => _isSaving = true);
    try {
      await action();
      if (mounted) {
        showSuccess(context, success);
      }
      await _load();
    } catch (error) {
      if (mounted) {
        showFailure(context, failure, error);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _editPool() async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => CommissionPoolDialog(
        current: widget.contract.commissionPool,
        contractValue: widget.contract.totalAmount,
      ),
    );
    if (amount == null) {
      return;
    }
    await _run(
      () => _repository.setCommissionPool(widget.contract.id, amount),
      success: 'Total commission saved.',
      failure: 'Could not save the total commission.',
    );
    widget.onContractChanged();
  }

  Future<void> _addShare() async {
    List<StaffMember> staff;
    try {
      staff = await _repository.fetchStaff();
    } catch (error) {
      if (mounted) {
        showFailure(context, 'Could not load staff.', error);
      }
      return;
    }
    final assigned = _shares.map((s) => s.staffId).toSet();
    final available = staff.where((s) => !assigned.contains(s.id)).toList();
    if (!mounted) {
      return;
    }
    if (available.isEmpty) {
      showSuccess(context, 'Every staff member is already on this contract.');
      return;
    }
    final input = await showDialog<ShareInput>(
      context: context,
      builder: (_) => StaffShareDialog(
        staff: available,
        maxPercent: 100 - _totalPercent,
        commissionPool: widget.contract.commissionPool,
      ),
    );
    if (input == null) {
      return;
    }
    await _run(
      () => _repository.addShare(
        contractId: widget.contract.id,
        staffId: input.staffId,
        responsibility: input.responsibility,
        percent: input.percent,
      ),
      success: 'Staff assigned.',
      failure: 'Could not assign staff.',
    );
  }

  Future<void> _editShare(CommissionShare share) async {
    final input = await showDialog<ShareInput>(
      context: context,
      builder: (_) => StaffShareDialog(
        staff: const [],
        maxPercent: 100 - _totalPercent + share.commissionPercent,
        commissionPool: widget.contract.commissionPool,
        initial: share,
      ),
    );
    if (input == null) {
      return;
    }
    await _run(
      () => _repository.updateShare(
        shareId: share.id,
        responsibility: input.responsibility,
        percent: input.percent,
      ),
      success: 'Share updated.',
      failure: 'Could not update the share.',
    );
  }

  Future<void> _removeShare(CommissionShare share) async {
    final confirmed = await confirmAction(
      context,
      title: 'Remove ${share.staffName}?',
      message: share.paidAmount > 0
          ? 'This also deletes ${formatRupiah(share.paidAmount)} of recorded '
                'commission payments for this staff member on this contract.'
          : 'They will no longer see this contract or its commission.',
      confirmLabel: 'Remove',
    );
    if (!confirmed) {
      return;
    }
    await _run(
      () => _repository.removeShare(share.id),
      success: '${share.staffName} removed from the contract.',
      failure: 'Could not remove staff.',
    );
  }

  Future<void> _pay(CommissionShare share) async {
    if (await recordCommissionPayout(context, _repository, share)) {
      await _load();
    }
  }

  Future<void> _showHistory(CommissionShare share) async {
    final changed = await showCommissionPayouts(
      context,
      _repository,
      share,
      canEdit: widget.isManager,
    );
    if (changed) {
      await _load();
    }
  }
}

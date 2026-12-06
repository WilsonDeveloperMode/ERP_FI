import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/erp_shell/widgets/erp_legend_row.dart';
import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/erp_shell/widgets/erp_section_heading.dart';
import 'package:erp_fi/erp_shell/widgets/erp_status_badge.dart';
import 'package:erp_fi/payments/data/payment_repository.dart';
import 'package:erp_fi/payments/models/payment_stage.dart';
import 'package:erp_fi/payments/widgets/payment_dialogs.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/shared/widgets/feedback.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// Payment stages and progress for one contract.
/// Admin and finance can add stages and record payments; staff can only view.
class PaymentPanel extends StatefulWidget {
  const PaymentPanel({
    required this.contract,
    required this.canEdit,
    this.repository,
    super.key,
  });

  final ContractRecord contract;
  final bool canEdit;
  final PaymentRepository? repository;

  @override
  State<PaymentPanel> createState() => _PaymentPanelState();
}

class _PaymentPanelState extends State<PaymentPanel> {
  late final PaymentRepository _repository =
      widget.repository ?? PaymentRepository();
  List<PaymentStage> _stages = const [];
  bool _isLoading = true;
  bool _isSaving = false;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant PaymentPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contract.id != widget.contract.id) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final stages = await _repository.fetchStages(widget.contract.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _stages = stages;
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

  @override
  Widget build(BuildContext context) {
    final contract = widget.contract;
    final today = DateTime.now();
    final summary = PaymentSummary(contract.totalAmount, _stages, today);

    return ErpPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ErpSectionHeading(
                  title: 'Payment Progress',
                  subtitle:
                      'Contract No. ${contract.contractNumber} · '
                      'Value ${formatRupiah(contract.totalAmount)}',
                ),
              ),
              if (widget.canEdit && !_isLoading && _loadError == null)
                _buildActions(summary),
            ],
          ),
          const SizedBox(height: 18),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_loadError != null)
            _Message(
              text: 'Could not load payment stages.',
              actionLabel: 'Try again',
              onAction: _load,
            )
          else if (_stages.isEmpty)
            _Message(
              text: widget.canEdit
                  ? 'No payment stages yet. Add stages to split this '
                        'contract into several payments.'
                  : 'No payment stages have been set up for this contract yet.',
            )
          else ...[
            _buildTable(today),
            const SizedBox(height: 24),
            _ProgressOverview(summary: summary),
          ],
          if (!_isLoading &&
              _loadError == null &&
              summary.unscheduled > 0 &&
              _stages.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              '${formatRupiah(summary.unscheduled)} of the contract value has '
              'no payment stage yet.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.warning),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActions(PaymentSummary summary) {
    final canAdd = summary.unscheduled > 0;
    return Wrap(
      spacing: 8,
      children: [
        if (_stages.isEmpty && canAdd)
          OutlinedButton.icon(
            onPressed: _isSaving ? null : () => _split(summary.unscheduled),
            icon: const Icon(AppIcons.arrowsSplit, size: 18),
            label: const Text('Split equally'),
          ),
        FilledButton.icon(
          onPressed: _isSaving || !canAdd
              ? null
              : () => _addStage(summary.unscheduled),
          icon: const Icon(AppIcons.plus, size: 18),
          label: const Text('Add stage'),
        ),
      ],
    );
  }

  Widget _buildTable(DateTime today) {
    final theme = Theme.of(context);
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
            const DataColumn(label: Text('Stage')),
            const DataColumn(label: Text('Due Date')),
            const DataColumn(label: Text('Amount'), numeric: true),
            const DataColumn(label: Text('Status')),
            const DataColumn(label: Text('Paid On')),
            const DataColumn(label: Text('Proof')),
            if (widget.canEdit) const DataColumn(label: Text('')),
          ],
          rows: [
            for (final stage in _stages)
              DataRow(
                cells: [
                  DataCell(Text(stage.title)),
                  DataCell(Text(formatDate(stage.dueDate))),
                  DataCell(Text(formatRupiah(stage.amount))),
                  DataCell(
                    ErpStatusBadge(
                      value: switch (stage.stateOn(today)) {
                        PaymentStageState.paid => 'Paid',
                        PaymentStageState.pending => 'Pending',
                        PaymentStageState.overdue => 'Overdue',
                      },
                    ),
                  ),
                  DataCell(
                    Text(
                      stage.paidAt == null ? '-' : formatDate(stage.paidAt!),
                    ),
                  ),
                  DataCell(
                    stage.proofPath == null
                        ? const Text('-')
                        : IconButton(
                            tooltip: 'View proof of payment',
                            onPressed: () => _openProof(stage),
                            icon: const Icon(AppIcons.eye),
                          ),
                  ),
                  if (widget.canEdit) DataCell(_buildRowMenu(stage)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRowMenu(PaymentStage stage) {
    return PopupMenuButton<String>(
      enabled: !_isSaving,
      tooltip: 'Stage actions',
      onSelected: (action) => switch (action) {
        'paid' => _markPaid(stage),
        'unpaid' => _markUnpaid(stage),
        'edit' => _editStage(stage),
        _ => _deleteStage(stage),
      },
      itemBuilder: (context) => [
        if (!stage.isPaid)
          const PopupMenuItem(value: 'paid', child: Text('Mark as paid')),
        if (stage.isPaid)
          const PopupMenuItem(value: 'paid', child: Text('Update payment')),
        if (stage.isPaid)
          const PopupMenuItem(value: 'unpaid', child: Text('Mark as unpaid')),
        const PopupMenuItem(value: 'edit', child: Text('Edit stage')),
        const PopupMenuItem(value: 'delete', child: Text('Delete stage')),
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

  int get _nextStageNumber => _stages.isEmpty
      ? 1
      : _stages.map((s) => s.stageNumber).reduce((a, b) => a > b ? a : b) + 1;

  Future<void> _addStage(double unscheduled) async {
    final input = await showDialog<StageInput>(
      context: context,
      builder: (_) => PaymentStageDialog(
        stageNumber: _nextStageNumber,
        maxAmount: unscheduled,
      ),
    );
    if (input == null) {
      return;
    }
    await _run(
      () => _repository.createStage(
        contractId: widget.contract.id,
        stageNumber: _nextStageNumber,
        label: input.label,
        dueDate: input.dueDate,
        amount: input.amount,
      ),
      success: 'Payment stage added.',
      failure: 'Could not add the stage.',
    );
  }

  Future<void> _split(double amount) async {
    final input = await showDialog<SplitInput>(
      context: context,
      builder: (_) => SplitStagesDialog(amount: amount),
    );
    if (input == null) {
      return;
    }
    await _run(
      () => _repository.createEqualStages(
        contractId: widget.contract.id,
        total: amount,
        count: input.count,
        firstDueDate: input.firstDueDate,
        startNumber: _nextStageNumber,
      ),
      success: '${input.count} payment stages created.',
      failure: 'Could not create the stages.',
    );
  }

  Future<void> _editStage(PaymentStage stage) async {
    final otherStages = _stages
        .where((s) => s.id != stage.id)
        .fold(0.0, (total, s) => total + s.amount);
    final input = await showDialog<StageInput>(
      context: context,
      builder: (_) => PaymentStageDialog(
        stageNumber: stage.stageNumber,
        maxAmount: widget.contract.totalAmount - otherStages,
        initial: stage,
      ),
    );
    if (input == null) {
      return;
    }
    await _run(
      () => _repository.updateStage(
        stageId: stage.id,
        label: input.label,
        dueDate: input.dueDate,
        amount: input.amount,
      ),
      success: 'Payment stage updated.',
      failure: 'Could not update the stage.',
    );
  }

  Future<void> _deleteStage(PaymentStage stage) async {
    final confirmed = await confirmAction(
      context,
      title: 'Delete ${stage.title}?',
      message:
          'This removes the stage of ${formatRupiah(stage.amount)} from the '
          'contract.',
    );
    if (!confirmed) {
      return;
    }
    await _run(
      () => _repository.deleteStage(stage.id),
      success: 'Payment stage deleted.',
      failure: 'Could not delete the stage.',
    );
  }

  Future<void> _markPaid(PaymentStage stage) async {
    final input = await showDialog<PaidInput>(
      context: context,
      builder: (_) => MarkPaidDialog(stage: stage),
    );
    if (input == null) {
      return;
    }
    await _run(
      () => _repository.markPaid(
        stage: stage,
        paidAt: input.paidAt,
        notes: input.notes,
        proof: input.proof,
      ),
      success: '${stage.title} marked as paid.',
      failure: 'Could not save the payment.',
    );
  }

  Future<void> _markUnpaid(PaymentStage stage) async {
    await _run(
      () => _repository.markUnpaid(stage.id),
      success: '${stage.title} marked as unpaid.',
      failure: 'Could not update the stage.',
    );
  }

  Future<void> _openProof(PaymentStage stage) async {
    try {
      await _repository.openProof(stage);
    } catch (error) {
      if (mounted) {
        showFailure(context, 'Could not open the file.', error);
      }
    }
  }
}

class _ProgressOverview extends StatelessWidget {
  const _ProgressOverview({required this.summary});

  final PaymentSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paidShare = summary.shareOf(summary.paid);

    String line(double amount) =>
        '${formatRupiah(amount)} (${(summary.shareOf(amount) * 100).round()}%)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Progress Overview',
                style: theme.textTheme.titleMedium,
              ),
            ),
            Text(
              '${(paidShare * 100).round()}% paid',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: paidShare,
            minHeight: 12,
            backgroundColor: AppColors.surfaceTint,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(height: 18),
        ErpLegendRow(
          label: 'Paid',
          value: line(summary.paid),
          color: AppColors.success,
        ),
        const SizedBox(height: 10),
        ErpLegendRow(
          label: 'Pending',
          value: line(summary.pending),
          color: AppColors.warning,
        ),
        const SizedBox(height: 10),
        ErpLegendRow(
          label: 'Overdue',
          value: line(summary.overdue),
          color: AppColors.danger,
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(child: Text(text)),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

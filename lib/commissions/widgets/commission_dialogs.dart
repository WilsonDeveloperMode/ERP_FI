import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/commissions/data/commission_repository.dart';
import 'package:erp_fi/commissions/models/commission_models.dart';
import 'package:erp_fi/shared/data/file_storage.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/shared/widgets/feedback.dart';
import 'package:erp_fi/shared/widgets/form_fields.dart';
import 'package:erp_fi/theme/app_colors.dart';

class ShareInput {
  const ShareInput(this.staffId, this.responsibility, this.percent);

  final String staffId;
  final String responsibility;
  final double percent;
}

/// Assign a staff member to a contract with their commission %.
class StaffShareDialog extends StatefulWidget {
  const StaffShareDialog({
    required this.staff,
    required this.maxPercent,
    required this.commissionPool,
    this.initial,
    super.key,
  });

  /// Staff who are not yet on this contract (ignored when editing).
  final List<StaffMember> staff;
  final double maxPercent;
  final double commissionPool;
  final CommissionShare? initial;

  @override
  State<StaffShareDialog> createState() => _StaffShareDialogState();
}

class _StaffShareDialogState extends State<StaffShareDialog> {
  final _formKey = GlobalKey<FormState>();
  late String? _staffId = widget.initial?.staffId;
  late final _responsibilityController = TextEditingController(
    text: widget.initial?.responsibility ?? '',
  );
  late final _percentController = TextEditingController(
    text: _formatPercent(
      widget.initial?.commissionPercent ?? widget.maxPercent,
    ),
  );

  static String _formatPercent(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  @override
  void dispose() {
    _responsibilityController.dispose();
    _percentController.dispose();
    super.dispose();
  }

  double? get _percent =>
      double.tryParse(_percentController.text.replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final percent = _percent ?? 0;

    return AlertDialog(
      title: Text(
        widget.initial == null
            ? 'Assign staff'
            : 'Edit ${widget.initial!.staffName}',
      ),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.initial == null)
                DropdownButtonFormField<String>(
                  initialValue: _staffId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Staff member'),
                  items: [
                    for (final member in widget.staff)
                      DropdownMenuItem(
                        value: member.id,
                        child: Text(member.label),
                      ),
                  ],
                  validator: (value) =>
                      value == null ? 'Choose a staff member.' : null,
                  onChanged: (value) => setState(() => _staffId = value),
                ),
              if (widget.initial == null) const SizedBox(height: 16),
              TextFormField(
                controller: _responsibilityController,
                decoration: const InputDecoration(
                  labelText: 'Responsibility (optional)',
                  hintText: 'e.g. Sales, Design, Logistics',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _percentController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Commission share',
                  suffixText: '%',
                  helperText:
                      'Up to ${_formatPercent(widget.maxPercent)}% is still free',
                ),
                onChanged: (_) => setState(() {}),
                validator: (_) {
                  final value = _percent;
                  if (value == null || value <= 0) {
                    return 'Enter a percentage.';
                  }
                  if (value > widget.maxPercent + 0.001) {
                    return 'Shares on this contract would add up to more than 100%.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Commission: ${formatRupiah(widget.commissionPool * percent / 100)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) {
              return;
            }
            Navigator.of(context).pop(
              ShareInput(
                _staffId ?? widget.initial!.staffId,
                _responsibilityController.text.trim(),
                _percent!,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// Set the total commission amount for a contract.
class CommissionPoolDialog extends StatefulWidget {
  const CommissionPoolDialog({
    required this.current,
    required this.contractValue,
    super.key,
  });

  final double current;
  final double contractValue;

  @override
  State<CommissionPoolDialog> createState() => _CommissionPoolDialogState();
}

class _CommissionPoolDialogState extends State<CommissionPoolDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: widget.current > 0 ? RupiahField.format(widget.current) : '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Total commission'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'The total commission for this contract. It is split between '
                'the assigned staff by their percentage.',
              ),
              const SizedBox(height: 16),
              RupiahField(
                controller: _controller,
                label: 'Commission amount',
                helperText:
                    'Contract value ${formatRupiah(widget.contractValue)}',
                validator: (value) =>
                    value == null ? 'Enter an amount (0 is allowed).' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) {
              return;
            }
            Navigator.of(context).pop(parseRupiahInput(_controller.text) ?? 0);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class PayoutInput {
  const PayoutInput(this.amount, this.paidAt, this.notes, this.proof);

  final double amount;
  final DateTime paidAt;
  final String notes;
  final PickedUpload? proof;
}

/// Record a commission payment to a staff member.
class PayoutDialog extends StatefulWidget {
  const PayoutDialog({required this.share, super.key});

  final CommissionShare share;

  @override
  State<PayoutDialog> createState() => _PayoutDialogState();
}

class _PayoutDialogState extends State<PayoutDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _amountController = TextEditingController(
    text: RupiahField.format(widget.share.remaining),
  );
  final _notesController = TextEditingController();
  DateTime _paidAt = DateTime.now();
  PickedUpload? _proof;

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final share = widget.share;

    return AlertDialog(
      title: Text('Pay ${share.staffName}'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${share.contractNumber} · commission '
                '${formatRupiah(share.commissionAmount)}, '
                'already paid ${formatRupiah(share.paidAmount)}',
              ),
              const SizedBox(height: 16),
              RupiahField(controller: _amountController, label: 'Amount paid'),
              const SizedBox(height: 16),
              DateField(
                label: 'Payment date',
                value: _paidAt,
                onChanged: (value) => setState(() => _paidAt = value),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
              const SizedBox(height: 16),
              ProofPickerField(
                file: _proof,
                onChanged: (file) => setState(() => _proof = file),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) {
              return;
            }
            Navigator.of(context).pop(
              PayoutInput(
                parseRupiahInput(_amountController.text)!,
                _paidAt,
                _notesController.text.trim(),
                _proof,
              ),
            );
          },
          child: const Text('Record payment'),
        ),
      ],
    );
  }
}

/// List of commission payments for one staff member on one contract.
/// Returns true if something was deleted.
class PayoutHistoryDialog extends StatefulWidget {
  const PayoutHistoryDialog({
    required this.share,
    required this.repository,
    required this.canEdit,
    super.key,
  });

  final CommissionShare share;
  final CommissionRepository repository;
  final bool canEdit;

  @override
  State<PayoutHistoryDialog> createState() => _PayoutHistoryDialogState();
}

class _PayoutHistoryDialogState extends State<PayoutHistoryDialog> {
  late Future<List<CommissionPayout>> _payouts = widget.repository.fetchPayouts(
    widget.share.id,
  );
  bool _changed = false;

  @override
  Widget build(BuildContext context) {
    final share = widget.share;

    return AlertDialog(
      title: Text('Commission payments · ${share.staffName}'),
      content: SizedBox(
        width: 520,
        child: FutureBuilder<List<CommissionPayout>>(
          future: _payouts,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return const Text('Could not load payments.');
            }
            final payouts = snapshot.data!;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${share.contractNumber} · ${share.projectTitle}\n'
                  'Commission ${formatRupiah(share.commissionAmount)} · '
                  'paid ${formatRupiah(share.paidAmount)} · '
                  'remaining ${formatRupiah(share.remaining)}',
                ),
                const SizedBox(height: 16),
                if (payouts.isEmpty)
                  const Text('No payments recorded yet.')
                else
                  for (final payout in payouts)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        AppIcons.money,
                        color: AppColors.success,
                      ),
                      title: Text(formatRupiah(payout.amount)),
                      subtitle: Text(
                        [
                          formatDate(payout.paidAt),
                          if (payout.notes.isNotEmpty) payout.notes,
                        ].join(' · '),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (payout.proofPath != null)
                            IconButton(
                              tooltip: 'View proof',
                              onPressed: () => _openProof(payout),
                              icon: const Icon(AppIcons.eye),
                            ),
                          if (widget.canEdit)
                            IconButton(
                              tooltip: 'Delete payment',
                              onPressed: () => _delete(payout),
                              icon: const Icon(AppIcons.trash),
                            ),
                        ],
                      ),
                    ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(_changed),
          child: const Text('Close'),
        ),
      ],
    );
  }

  Future<void> _openProof(CommissionPayout payout) async {
    try {
      await widget.repository.openProof(payout);
    } catch (error) {
      if (mounted) {
        showFailure(context, 'Could not open the file.', error);
      }
    }
  }

  Future<void> _delete(CommissionPayout payout) async {
    final confirmed = await confirmAction(
      context,
      title: 'Delete payment?',
      message: 'Remove the payment of ${formatRupiah(payout.amount)}?',
    );
    if (!confirmed) {
      return;
    }
    try {
      await widget.repository.deletePayout(payout.id);
      _changed = true;
      setState(() {
        _payouts = widget.repository.fetchPayouts(widget.share.id);
      });
    } catch (error) {
      if (mounted) {
        showFailure(context, 'Could not delete the payment.', error);
      }
    }
  }
}

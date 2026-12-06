import 'package:flutter/material.dart';

import 'package:erp_fi/payments/models/payment_stage.dart';
import 'package:erp_fi/shared/data/file_storage.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/shared/widgets/form_fields.dart';

class StageInput {
  const StageInput(this.label, this.dueDate, this.amount);

  final String label;
  final DateTime dueDate;
  final double amount;
}

/// Add or edit one payment stage.
class PaymentStageDialog extends StatefulWidget {
  const PaymentStageDialog({
    required this.stageNumber,
    required this.maxAmount,
    this.initial,
    super.key,
  });

  final int stageNumber;

  /// Largest amount that still fits within the contract value.
  final double maxAmount;
  final PaymentStage? initial;

  @override
  State<PaymentStageDialog> createState() => _PaymentStageDialogState();
}

class _PaymentStageDialogState extends State<PaymentStageDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _labelController = TextEditingController(
    text: widget.initial?.label ?? '',
  );
  late final _amountController = TextEditingController(
    text: RupiahField.format(widget.initial?.amount ?? widget.maxAmount),
  );
  late DateTime _dueDate = widget.initial?.dueDate ?? DateTime.now();

  @override
  void dispose() {
    _labelController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initial == null
            ? 'Add Stage ${widget.stageNumber}'
            : 'Edit ${widget.initial!.title}',
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _labelController,
                decoration: InputDecoration(
                  labelText: 'Name (optional)',
                  hintText: 'Stage ${widget.stageNumber}, e.g. "Down payment"',
                ),
              ),
              const SizedBox(height: 16),
              DateField(
                label: 'Due date',
                value: _dueDate,
                onChanged: (value) => setState(() => _dueDate = value),
              ),
              const SizedBox(height: 16),
              RupiahField(
                controller: _amountController,
                label: 'Amount',
                helperText: 'Up to ${formatRupiah(widget.maxAmount)}',
                validator: (value) {
                  if (value == null || value <= 0) {
                    return 'Enter an amount.';
                  }
                  if (value > widget.maxAmount) {
                    return 'More than the contract value left to schedule.';
                  }
                  return null;
                },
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
              StageInput(
                _labelController.text.trim(),
                _dueDate,
                parseRupiahInput(_amountController.text)!,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class SplitInput {
  const SplitInput(this.count, this.firstDueDate);

  final int count;
  final DateTime firstDueDate;
}

/// Split the unscheduled contract value into equal monthly stages.
class SplitStagesDialog extends StatefulWidget {
  const SplitStagesDialog({required this.amount, super.key});

  final double amount;

  @override
  State<SplitStagesDialog> createState() => _SplitStagesDialogState();
}

class _SplitStagesDialogState extends State<SplitStagesDialog> {
  int _count = 3;
  DateTime _firstDueDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Split into equal stages'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount to split: ${formatRupiah(widget.amount)}'),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _count,
              decoration: const InputDecoration(labelText: 'Number of stages'),
              items: [
                for (var i = 1; i <= 12; i++)
                  DropdownMenuItem(value: i, child: Text('$i')),
              ],
              onChanged: (value) => setState(() => _count = value ?? _count),
            ),
            const SizedBox(height: 16),
            DateField(
              label: 'First due date (then monthly)',
              value: _firstDueDate,
              onChanged: (value) => setState(() => _firstDueDate = value),
            ),
            const SizedBox(height: 16),
            Text(
              '$_count × ${formatRupiah((widget.amount / _count).floorToDouble())}',
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(SplitInput(_count, _firstDueDate)),
          child: const Text('Create stages'),
        ),
      ],
    );
  }
}

class PaidInput {
  const PaidInput(this.paidAt, this.notes, this.proof);

  final DateTime paidAt;
  final String notes;
  final PickedUpload? proof;
}

/// Record that a stage was paid, with optional proof of payment.
class MarkPaidDialog extends StatefulWidget {
  const MarkPaidDialog({required this.stage, super.key});

  final PaymentStage stage;

  @override
  State<MarkPaidDialog> createState() => _MarkPaidDialogState();
}

class _MarkPaidDialogState extends State<MarkPaidDialog> {
  DateTime _paidAt = DateTime.now();
  PickedUpload? _proof;
  late final _notesController = TextEditingController(text: widget.stage.notes);

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.stage.title} paid'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount: ${formatRupiah(widget.stage.amount)}'),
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
                hintText: 'e.g. Transfer BCA',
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
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop(PaidInput(_paidAt, _notesController.text.trim(), _proof)),
          child: const Text('Mark as paid'),
        ),
      ],
    );
  }
}

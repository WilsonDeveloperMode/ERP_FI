import 'package:flutter/material.dart';

import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/shared/widgets/form_fields.dart';
import 'package:erp_fi/theme/app_colors.dart';
import 'package:erp_fi/theme/app_icons.dart';

/// Edits the offer's sections (e.g. "Kamar Bagus"), each with its own priced
/// lines and notes. Reports every change through [onChanged].
class ContractSectionsEditor extends StatefulWidget {
  const ContractSectionsEditor({
    required this.initialSections,
    required this.onChanged,
    super.key,
  });

  final List<ContractSection> initialSections;
  final ValueChanged<List<ContractSection>> onChanged;

  @override
  State<ContractSectionsEditor> createState() => _ContractSectionsEditorState();
}

class _ContractSectionsEditorState extends State<ContractSectionsEditor> {
  late final List<_SectionDraft> _sections = widget.initialSections
      .map((section) => _SectionDraft.from(section, _notify))
      .toList();

  @override
  void dispose() {
    for (final section in _sections) {
      section.dispose();
    }
    super.dispose();
  }

  void _notify() {
    widget.onChanged(_sections.map((section) => section.build()).toList());
  }

  void _update(VoidCallback change) {
    setState(change);
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sections',
          style: theme.textTheme.labelLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Group the work by room or area, e.g. "Kamar Bagus". '
          'The contract value is the total of every line.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < _sections.length; i++) ...[
          _SectionCard(
            key: ObjectKey(_sections[i]),
            draft: _sections[i],
            onAddItem: () => _update(
              () => _sections[i].items.add(_ItemDraft.empty(_notify)),
            ),
            onRemoveItem: (item) => _update(() {
              _sections[i].items.remove(item);
              item.dispose();
            }),
            onRemove: () => _update(() {
              _sections.removeAt(i).dispose();
            }),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: () =>
              _update(() => _sections.add(_SectionDraft.empty(_notify))),
          icon: const Icon(AppIcons.plus, size: 18),
          label: const Text('Add section'),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.draft,
    required this.onAddItem,
    required this.onRemoveItem,
    required this.onRemove,
    super.key,
  });

  final _SectionDraft draft;
  final VoidCallback onAddItem;
  final ValueChanged<_ItemDraft> onRemoveItem;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header band, like the green bar on the printed offer.
          Container(
            color: AppColors.sectionBand,
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: draft.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Section name, e.g. Kamar Bagus',
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Name this section.'
                        : null,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove section',
                  onPressed: onRemove,
                  icon: const Icon(AppIcons.trash, size: 18),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in draft.items) ...[
                  _ItemRow(
                    key: ObjectKey(item),
                    draft: item,
                    onRemove: () => onRemoveItem(item),
                  ),
                  const SizedBox(height: 10),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onAddItem,
                    icon: const Icon(AppIcons.plus, size: 16),
                    label: const Text('Add line'),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: TextFormField(
              controller: draft.notes,
              minLines: 2,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'One per line, e.g. Finishing duco milesi',
                alignLabelWithHint: true,
              ),
            ),
          ),
          ListenableBuilder(
            listenable: Listenable.merge(draft.items.map((i) => i.amount)),
            builder: (context, _) => Container(
              color: AppColors.canvas,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                'Sub total  ${formatRupiah(draft.build().subtotal)}',
                textAlign: TextAlign.right,
                style: theme.textTheme.titleSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.draft, required this.onRemove, super.key});

  final _ItemDraft draft;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    const dense = InputDecoration(isDense: true);

    return LayoutBuilder(
      builder: (context, constraints) {
        final qty = SizedBox(
          width: 64,
          child: TextFormField(
            controller: draft.quantity,
            textAlign: TextAlign.center,
            decoration: dense.copyWith(labelText: 'Qty'),
          ),
        );
        final unit = SizedBox(
          width: 72,
          child: TextFormField(
            controller: draft.unit,
            decoration: dense.copyWith(labelText: 'Unit', hintText: 'ls'),
          ),
        );
        final description = TextFormField(
          controller: draft.description,
          minLines: 1,
          maxLines: 4,
          decoration: dense.copyWith(labelText: 'Description'),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? 'Describe this line.' : null,
        );
        final amount = TextFormField(
          controller: draft.amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [RupiahInputFormatter()],
          textAlign: TextAlign.right,
          decoration: dense.copyWith(labelText: 'Amount', prefixText: 'Rp '),
        );
        final remove = IconButton(
          tooltip: 'Remove line',
          onPressed: onRemove,
          icon: const Icon(AppIcons.x, size: 16),
        );

        // Narrow dialogs: description on its own row.
        if (constraints.maxWidth < 560) {
          return Column(
            children: [
              Row(
                children: [
                  qty,
                  const SizedBox(width: 8),
                  unit,
                  const SizedBox(width: 8),
                  Expanded(child: amount),
                  remove,
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 48),
                child: description,
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            qty,
            const SizedBox(width: 8),
            unit,
            const SizedBox(width: 8),
            Expanded(child: description),
            const SizedBox(width: 8),
            SizedBox(width: 170, child: amount),
            remove,
          ],
        );
      },
    );
  }
}

class _SectionDraft {
  _SectionDraft(this.title, this.notes, this.items, this.finish, this._onEdit) {
    title.addListener(_onEdit);
    notes.addListener(_onEdit);
  }

  factory _SectionDraft.empty(VoidCallback onEdit) => _SectionDraft(
    TextEditingController(),
    TextEditingController(),
    [_ItemDraft.empty(onEdit)],
    '',
    onEdit,
  );

  factory _SectionDraft.from(ContractSection section, VoidCallback onEdit) =>
      _SectionDraft(
        TextEditingController(text: section.title),
        TextEditingController(text: section.sectionNotes),
        section.items.map((item) => _ItemDraft.from(item, onEdit)).toList(),
        section.finish,
        onEdit,
      );

  final TextEditingController title;
  final TextEditingController notes;
  final List<_ItemDraft> items;

  /// Kept from older contracts; not edited here.
  final String finish;
  final VoidCallback _onEdit;

  ContractSection build() => ContractSection(
    title: title.text.trim(),
    items: items.map((item) => item.build()).toList(),
    finish: finish,
    sectionNotes: notes.text.trim(),
  );

  void dispose() {
    title.removeListener(_onEdit);
    notes.removeListener(_onEdit);
    title.dispose();
    notes.dispose();
    for (final item in items) {
      item.dispose();
    }
  }
}

class _ItemDraft {
  _ItemDraft(
    this.quantity,
    this.unit,
    this.description,
    this.amount,
    this._onEdit,
  ) {
    for (final controller in _all) {
      controller.addListener(_onEdit);
    }
  }

  factory _ItemDraft.empty(VoidCallback onEdit) => _ItemDraft(
    TextEditingController(text: '1'),
    TextEditingController(text: 'ls'),
    TextEditingController(),
    TextEditingController(),
    onEdit,
  );

  factory _ItemDraft.from(ContractLineItem item, VoidCallback onEdit) =>
      _ItemDraft(
        TextEditingController(text: item.quantity),
        TextEditingController(text: item.unit),
        TextEditingController(text: item.description),
        TextEditingController(
          text: item.amount > 0 ? RupiahField.format(item.amount) : '',
        ),
        onEdit,
      );

  final TextEditingController quantity;
  final TextEditingController unit;
  final TextEditingController description;
  final TextEditingController amount;
  final VoidCallback _onEdit;

  List<TextEditingController> get _all => [quantity, unit, description, amount];

  ContractLineItem build() => ContractLineItem(
    quantity: quantity.text.trim(),
    unit: unit.text.trim(),
    description: description.text.trim(),
    amount: parseRupiahInput(amount.text) ?? 0,
  );

  void dispose() {
    for (final controller in _all) {
      controller.removeListener(_onEdit);
      controller.dispose();
    }
  }
}

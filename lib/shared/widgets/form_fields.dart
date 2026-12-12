import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:erp_fi/shared/data/file_storage.dart';
import 'package:erp_fi/shared/formatters.dart';

/// Text field for Rupiah amounts in the form `1.250.000.000,50`:
/// dots between thousands are added as you type, a comma starts the cents.
class RupiahField extends StatelessWidget {
  const RupiahField({
    required this.controller,
    required this.label,
    this.validator,
    this.helperText,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final String? Function(double? value)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [RupiahInputFormatter()],
      decoration: InputDecoration(
        labelText: label,
        prefixText: 'Rp ',
        helperText: helperText,
      ),
      validator: (text) {
        final value = parseRupiahInput(text ?? '');
        if (validator != null) {
          return validator!(value);
        }
        return value == null || value <= 0 ? 'Enter an amount.' : null;
      },
    );
  }

  /// `1250000000.5` → `1.250.000.000,50`, for pre-filling the field.
  static String format(double value) =>
      formatRupiah(value).replaceFirst('Rp', '').trim();
}

/// Formats typed amounts as `xxx.xxx.xxx,xx`.
class RupiahInputFormatter extends TextInputFormatter {
  static final _thousands = NumberFormat('#,##0', 'id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = formatTyped(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Keeps what was typed (including a trailing comma or one cent digit)
  /// and only fixes the separators.
  static String formatTyped(String raw) {
    final comma = raw.indexOf(',');
    final hasComma = comma >= 0;
    final whole = (hasComma ? raw.substring(0, comma) : raw).replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    var cents = hasComma
        ? raw.substring(comma + 1).replaceAll(RegExp(r'[^0-9]'), '')
        : '';
    if (cents.length > 2) {
      cents = cents.substring(0, 2);
    }
    if (whole.isEmpty && !hasComma) {
      return '';
    }
    final wholeText = _thousands.format(
      whole.isEmpty ? 0 : BigInt.parse(whole).toInt(),
    );
    return hasComma ? '$wholeText,$cents' : wholeText;
  }
}

/// A read-only field that opens a date picker.
class DateField extends StatelessWidget {
  const DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2015),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(AppIcons.calendarBlank, size: 18),
        ),
        child: Text(formatDate(value)),
      ),
    );
  }
}

/// Button that picks a proof-of-payment file (photo or PDF) and shows its name.
class ProofPickerField extends StatelessWidget {
  const ProofPickerField({
    required this.file,
    required this.onChanged,
    this.label = 'Proof of payment',
    super.key,
  });

  final PickedUpload? file;
  final ValueChanged<PickedUpload?> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await FileStorage.pick(
              extensions: FileStorage.proofExtensions,
            );
            if (picked != null) {
              onChanged(picked);
            }
          },
          icon: const Icon(AppIcons.paperclip),
          label: Text(file == null ? label : 'Change file'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            file?.name ?? 'Photo or PDF (optional)',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (file != null)
          IconButton(
            tooltip: 'Remove file',
            onPressed: () => onChanged(null),
            icon: const Icon(AppIcons.x),
          ),
      ],
    );
  }
}

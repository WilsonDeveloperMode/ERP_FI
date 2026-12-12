import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/commissions/models/commission_models.dart';
import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/contracts/widgets/contract_sections_editor.dart';
import 'package:erp_fi/customers/models/customer.dart';
import 'package:erp_fi/shared/data/file_storage.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/shared/widgets/form_fields.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// What the contract form returns: the contract and, if one was picked,
/// the contract file to upload once the contract is saved.
class ContractFormResult {
  const ContractFormResult({required this.contract, this.file});

  final ContractRecord contract;
  final PickedUpload? file;
}

class ContractFormDialog extends StatefulWidget {
  const ContractFormDialog({
    required this.customers,
    required this.staff,
    this.defaultPicId,
    this.initialContract,
    this.onCreateCustomer,
    super.key,
  });

  final List<Customer> customers;

  /// Staff to choose the PIC from.
  final List<StaffMember> staff;

  /// PIC picked for a new contract: normally the logged-in staff member.
  final String? defaultPicId;
  final ContractRecord? initialContract;
  final Future<Customer?> Function()? onCreateCustomer;

  @override
  State<ContractFormDialog> createState() => _ContractFormDialogState();
}

class _ContractFormDialogState extends State<ContractFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _projectTitleController = TextEditingController();
  final _valueController = TextEditingController();

  late List<Customer> _availableCustomers;
  Customer? _selectedCustomer;
  String? _picId;
  List<ContractSection> _sections = const [];
  PickedUpload? _pickedFile;
  String _selectedStatus = ContractRecord.statuses.first;
  String? _customerError;
  String? _fileError;

  bool get _isEditing => widget.initialContract != null;
  bool get _hasExistingFile => widget.initialContract?.contractFilePath != null;

  @override
  void initState() {
    super.initState();
    _availableCustomers = List<Customer>.from(widget.customers);
    _seedInitialState();
  }

  @override
  void didUpdateWidget(covariant ContractFormDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.customers != widget.customers) {
      _availableCustomers = List<Customer>.from(widget.customers);
    }
  }

  @override
  void dispose() {
    _projectTitleController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860, maxHeight: 900),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: _availableCustomers.isEmpty
              ? _EmptyCustomerState(onClose: () => Navigator.of(context).pop())
              : Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isEditing ? 'Edit contract' : 'New contract',
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(color: AppColors.ink),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.initialContract?.contractNumber ??
                                      'Contract number is assigned when saved',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(AppIcons.x),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildCustomerField(context),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _projectTitleController,
                                decoration: const InputDecoration(
                                  labelText: 'Project title',
                                ),
                                validator: (value) => _requiredValue(
                                  value,
                                  'Enter the project title.',
                                ),
                              ),
                              const SizedBox(height: 16),
                              ContractSectionsEditor(
                                initialSections: _sections,
                                onChanged: _onSectionsChanged,
                              ),
                              const SizedBox(height: 16),
                              IgnorePointer(
                                ignoring: _valueFromSections,
                                child: RupiahField(
                                  controller: _valueController,
                                  label: 'Contract value (Grand total)',
                                  helperText: _valueFromSections
                                      ? 'Total of all section lines.'
                                      : null,
                                  validator: (value) =>
                                      value == null || value <= 0
                                      ? 'Enter the contract value.'
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                initialValue: _picId,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'PIC',
                                  hintText: 'Staff member in charge',
                                ),
                                items: [
                                  for (final member in widget.staff)
                                    DropdownMenuItem(
                                      value: member.id,
                                      child: Text(
                                        member.label,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (value) =>
                                    setState(() => _picId = value),
                                validator: (value) =>
                                    value == null ? 'Choose the PIC.' : null,
                              ),
                              if (_isEditing) ...[
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedStatus,
                                  decoration: const InputDecoration(
                                    labelText: 'Status',
                                  ),
                                  items: [
                                    for (final status
                                        in ContractRecord.statuses)
                                      DropdownMenuItem(
                                        value: status,
                                        child: Text(status),
                                      ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _selectedStatus = value);
                                    }
                                  },
                                ),
                              ],
                              const SizedBox(height: 16),
                              _buildFileField(context),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: _submit,
                            child: Text(
                              _isEditing ? 'Save changes' : 'Save contract',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  void _seedInitialState() {
    final initialContract = widget.initialContract;
    if (initialContract == null) {
      if (_availableCustomers.isNotEmpty) {
        _selectedCustomer = _availableCustomers.first;
      }
      _picId = _staffIdOrNull(widget.defaultPicId);
      return;
    }

    for (final customer in _availableCustomers) {
      if (customer.id == initialContract.customerId) {
        _selectedCustomer = customer;
        break;
      }
    }
    _projectTitleController.text = initialContract.projectTitle;
    _picId = _staffIdOrNull(initialContract.picId);
    _valueController.text = RupiahField.format(initialContract.totalAmount);
    _sections = initialContract.sections;
    _selectedStatus = ContractRecord.statuses.contains(initialContract.status)
        ? initialContract.status
        : ContractRecord.statuses.first;
  }

  /// When any line has an amount, the contract value is their total.
  bool get _valueFromSections => _sectionsTotal > 0;

  double get _sectionsTotal =>
      _sections.fold(0, (sum, section) => sum + section.subtotal);

  void _onSectionsChanged(List<ContractSection> sections) {
    setState(() {
      _sections = sections;
      if (_valueFromSections) {
        _valueController.text = RupiahField.format(_sectionsTotal);
      }
    });
  }

  Widget _buildFileField(BuildContext context) {
    final picked = _pickedFile;
    final existingPath = widget.initialContract?.contractFilePath;
    final label = picked != null
        ? picked.name
        : existingPath != null
        ? '${existingPath.split('/').last} (current)'
        : 'No file chosen';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contract file',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _fileError == null ? AppColors.border : AppColors.danger,
            ),
          ),
          child: Row(
            children: [
              Icon(
                contractFileIcon(picked?.name ?? existingPath),
                color: AppColors.secondary,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label, overflow: TextOverflow.ellipsis)),
              TextButton.icon(
                onPressed: _pickFile,
                icon: const Icon(AppIcons.uploadSimple, size: 18),
                label: Text(
                  picked != null || existingPath != null ? 'Change' : 'Choose',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _fileError ?? 'PDF, photo (JPG/PNG) or Excel (XLS/XLSX).',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: _fileError == null
                ? AppColors.textSecondary
                : AppColors.danger,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerField(BuildContext context) {
    final selectedCustomer = _selectedCustomer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _pickCustomer,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _customerError == null
                    ? AppColors.border
                    : AppColors.danger,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedCustomer?.fullName ?? 'Choose customer',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(AppIcons.magnifyingGlass, size: 18),
              ],
            ),
          ),
        ),
        if (_customerError != null) ...[
          const SizedBox(height: 6),
          Text(
            _customerError!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.danger),
          ),
        ],
        if (widget.onCreateCustomer != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _createCustomerQuick,
              icon: const Icon(AppIcons.userPlus, size: 18),
              label: const Text('New customer'),
            ),
          ),
      ],
    );
  }

  /// The id, if it belongs to someone in the staff list.
  String? _staffIdOrNull(String? id) {
    return widget.staff.any((member) => member.id == id) ? id : null;
  }

  Future<void> _pickCustomer() async {
    final customer = await showDialog<Customer>(
      context: context,
      builder: (context) => _CustomerPickerDialog(
        customers: _availableCustomers,
        selectedCustomerId: _selectedCustomer?.id,
      ),
    );

    if (customer == null || !mounted) {
      return;
    }

    setState(() {
      _selectedCustomer = customer;
      _customerError = null;
    });
  }

  Future<void> _createCustomerQuick() async {
    final callback = widget.onCreateCustomer;
    if (callback == null) {
      return;
    }

    final customer = await callback();
    if (customer == null || !mounted) {
      return;
    }

    setState(() {
      _availableCustomers = [customer, ..._availableCustomers];
      _selectedCustomer = customer;
      _customerError = null;
    });
  }

  Future<void> _pickFile() async {
    final file = await FileStorage.pick(
      extensions: FileStorage.contractExtensions,
    );
    if (file == null || !mounted) {
      return;
    }
    setState(() {
      _pickedFile = file;
      _fileError = null;
    });
  }

  void _submit() {
    final hasValidForm = _formKey.currentState!.validate();
    final customer = _selectedCustomer;
    final needsFile = _pickedFile == null && !_hasExistingFile;

    setState(() {
      _customerError = customer == null ? 'Please choose a customer.' : null;
      _fileError = needsFile ? 'Upload the contract file.' : null;
    });

    if (!hasValidForm || customer == null || needsFile) {
      return;
    }

    final projectTitle = _projectTitleController.text.trim();
    final initialContract = widget.initialContract;
    final base =
        initialContract ??
        ContractRecord(
          id: '',
          customerId: customer.id,
          customerName: customer.fullName,
          recipientName: '',
          recipientAddress: '',
          contractNumber: '',
          subject: projectTitle,
          projectTitle: projectTitle,
          city: 'Surabaya',
          status: ContractRecord.statuses.first,
          contractDate: DateTime.now(),
          totalAmount: 0,
          sections: const [],
          createdAt: DateTime.now(),
        );

    final pic = widget.staff.firstWhere((member) => member.id == _picId);
    final contract = base.copyWith(
      customerId: customer.id,
      customerName: customer.fullName,
      recipientName: customer.contactPerson?.trim().isNotEmpty == true
          ? customer.contactPerson!.trim()
          : customer.fullName,
      picId: pic.id,
      picName: pic.fullName,
      recipientAddress: customer.primaryAddress,
      subject: projectTitle,
      projectTitle: projectTitle,
      status: _selectedStatus,
      sections: _sections,
      totalAmount: _valueFromSections
          ? _sectionsTotal
          : parseRupiahInput(_valueController.text),
    );

    Navigator.of(
      context,
    ).pop(ContractFormResult(contract: contract, file: _pickedFile));
  }

  String? _requiredValue(String? value, String message) {
    if ((value ?? '').trim().isEmpty) {
      return message;
    }

    return null;
  }
}

/// Icon for a contract file, by its extension.
IconData contractFileIcon(String? name) {
  final ext = name == null || !name.contains('.')
      ? ''
      : name.split('.').last.toLowerCase();
  return switch (ext) {
    'pdf' => AppIcons.filePdf,
    'jpg' || 'jpeg' || 'png' || 'webp' || 'heic' => AppIcons.fileImage,
    'xls' || 'xlsx' => AppIcons.fileXls,
    '' => AppIcons.fileArrowUp,
    _ => AppIcons.fileText,
  };
}

class _CustomerPickerDialog extends StatefulWidget {
  const _CustomerPickerDialog({
    required this.customers,
    required this.selectedCustomerId,
  });

  final List<Customer> customers;
  final String? selectedCustomerId;

  @override
  State<_CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends State<_CustomerPickerDialog> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCustomers = widget.customers.where((customer) {
      if (_query.isEmpty) {
        return true;
      }

      final query = _query.toLowerCase();
      return customer.fullName.toLowerCase().contains(query) ||
          customer.contactNumber.toLowerCase().contains(query) ||
          customer.primaryAddress.toLowerCase().contains(query) ||
          (customer.contactPerson ?? '').toLowerCase().contains(query);
    }).toList();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 720),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose customer',
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: 6),
              Text(
                'Search by customer name, PIC, phone number, or address.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _query = value.trim();
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Search customer',
                  prefixIcon: Icon(AppIcons.magnifyingGlass),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: filteredCustomers.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text('No customers match your search.'),
                      )
                    : ListView.separated(
                        itemCount: filteredCustomers.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final customer = filteredCustomers[index];
                          final isSelected =
                              customer.id == widget.selectedCustomerId;

                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => Navigator.of(context).pop(customer),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.surfaceTint
                                    : AppColors.canvas,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    customer.fullName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: AppColors.ink,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    customer.contactPerson?.trim().isNotEmpty ==
                                            true
                                        ? 'PIC: ${customer.contactPerson}'
                                        : customer.contactNumber,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.textPrimary,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    customer.contactNumber,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    customer.primaryAddress,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCustomerState extends StatelessWidget {
  const _EmptyCustomerState({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.users, size: 42, color: AppColors.secondary),
          const SizedBox(height: 14),
          Text(
            'Create a customer first',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text(
            'Contracts are linked to customers, so the customer record needs to exist before this document can be created.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onClose, child: const Text('Close')),
        ],
      ),
    );
  }
}

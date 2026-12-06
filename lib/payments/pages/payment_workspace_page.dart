import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/auth/data/session_controller.dart';
import 'package:erp_fi/contracts/data/contract_repository.dart';
import 'package:erp_fi/contracts/models/contract_record.dart';
import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/erp_shell/widgets/erp_states.dart';
import 'package:erp_fi/erp_shell/widgets/erp_top_header.dart';
import 'package:erp_fi/shared/formatters.dart';
import '../widgets/payment_panel.dart';

/// Pick a contract and see or record its split payments.
class PaymentWorkspacePage extends StatefulWidget {
  const PaymentWorkspacePage({this.initialContractId, super.key});

  /// Contract to show first, e.g. when opened from the dashboard.
  final String? initialContractId;

  @override
  State<PaymentWorkspacePage> createState() => _PaymentWorkspacePageState();
}

class _PaymentWorkspacePageState extends State<PaymentWorkspacePage> {
  final ContractRepository _repository = ContractRepository();
  late Future<List<ContractRecord>> _contracts = _repository.fetchContracts();
  late String? _selectedId = widget.initialContractId;

  @override
  Widget build(BuildContext context) {
    final profile = SessionScope.profileOf(context);

    return FutureBuilder<List<ContractRecord>>(
      future: _contracts,
      builder: (context, snapshot) {
        final header = ErpTopHeader(
          title: 'Payments',
          emphasis: 'Payment Progress',
          subtitle: profile.isManager
              ? 'Split contracts into stages and record each payment.'
              : 'Follow the payments of your contracts. Admin and finance '
                    'record payments.',
        );

        Widget body;
        if (snapshot.connectionState != ConnectionState.done) {
          body = const ErpLoading();
        } else if (snapshot.hasError) {
          body = ErpEmptyState.error(
            onRetry: () => setState(() {
              _contracts = _repository.fetchContracts();
            }),
          );
        } else if (snapshot.data!.isEmpty) {
          body = const ErpEmptyState(
            icon: AppIcons.fileText,
            title: 'No contracts yet',
            message:
                'Create a contract first, then split it into payment stages '
                'here.',
          );
        } else {
          final contracts = snapshot.data!;
          final selected =
              contracts.where((c) => c.id == _selectedId).firstOrNull ??
              contracts.first;
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpPanel(
                padding: const EdgeInsets.all(16),
                child: DropdownButtonFormField<String>(
                  initialValue: selected.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Contract',
                    prefixIcon: Icon(AppIcons.fileText),
                  ),
                  items: [
                    for (final contract in contracts)
                      DropdownMenuItem(
                        value: contract.id,
                        child: Text(
                          '${contract.contractNumber}  ·  '
                          '${contract.customerName}  ·  '
                          '${contract.projectTitle}  ·  '
                          '${formatRupiah(contract.totalAmount)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (id) => setState(() => _selectedId = id),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: PaymentPanel(
                  key: ValueKey(selected.id),
                  contract: selected,
                  canEdit: profile.isManager,
                ),
              ),
            ],
          );
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, const SizedBox(height: 24), body],
          ),
        );
      },
    );
  }
}

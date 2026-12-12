import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/customers/models/customer.dart';
import 'package:erp_fi/erp_shell/widgets/erp_states.dart';
import 'package:erp_fi/erp_shell/widgets/erp_status_badge.dart';
import 'package:erp_fi/theme/app_colors.dart';

class CustomerListCard extends StatelessWidget {
  const CustomerListCard({
    required this.customers,
    required this.onSelected,
    required this.selectedCustomerId,
    this.searchBar,
    super.key,
  });

  final List<Customer> customers;
  final ValueChanged<Customer> onSelected;
  final String? selectedCustomerId;
  final Widget? searchBar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (searchBar != null) ...[searchBar!, const SizedBox(height: 16)],
        if (customers.isEmpty)
          const Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: ErpEmptyState(
                  icon: AppIcons.users,
                  title: 'No customers found',
                  message:
                      'Add a customer with "New customer", or change your '
                      'search.',
                ),
              ),
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              itemCount: customers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _CustomerRow(
                customer: customers[index],
                selected: customers[index].id == selectedCustomerId,
                onTap: () => onSelected(customers[index]),
              ),
            ),
          ),
      ],
    );
  }
}

class _CustomerRow extends StatefulWidget {
  const _CustomerRow({
    required this.customer,
    required this.selected,
    required this.onTap,
  });

  final Customer customer;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_CustomerRow> createState() => _CustomerRowState();
}

class _CustomerRowState extends State<_CustomerRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customer = widget.customer;
    final initials = customer.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: widget.selected
              ? AppColors.glaze
              : _hovered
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
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                    child: Text(
                      initials.isEmpty ? '?' : initials,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.fullName,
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
                            customer.contactNumber,
                            if (customer.addresses.isNotEmpty)
                              customer.primaryAddress,
                          ].join('  ·  '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ErpStatusBadge(value: customer.status),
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

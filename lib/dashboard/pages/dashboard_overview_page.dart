import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:erp_fi/auth/data/session_controller.dart';
import 'package:erp_fi/auth/models/app_profile.dart';
import 'package:erp_fi/dashboard/data/dashboard_repository.dart';
import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/erp_shell/widgets/erp_stat_card.dart';
import 'package:erp_fi/erp_shell/widgets/erp_states.dart';
import 'package:erp_fi/erp_shell/widgets/erp_status_badge.dart';
import 'package:erp_fi/erp_shell/widgets/erp_top_header.dart';
import 'package:erp_fi/payments/models/payment_stage.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/theme/app_colors.dart';

typedef DashboardNavigate =
    void Function(String sectionId, {String? contractId, String? action});

class DashboardOverviewPage extends StatefulWidget {
  const DashboardOverviewPage({
    required this.onNavigate,
    this.repository,
    super.key,
  });

  final DashboardNavigate onNavigate;
  final DashboardRepository? repository;

  @override
  State<DashboardOverviewPage> createState() => _DashboardOverviewPageState();
}

class _DashboardOverviewPageState extends State<DashboardOverviewPage> {
  late final DashboardRepository _repository =
      widget.repository ?? DashboardRepository();
  Future<DashboardData>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<DashboardData> _load() {
    final profile = SessionScope.profileOf(context);
    return _repository.load(includeCommission: !profile.isManager);
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() => _data = next);
    await next;
  }

  @override
  Widget build(BuildContext context) {
    final profile = SessionScope.profileOf(context);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ErpTopHeader(
              title: _greeting(),
              emphasis: profile.displayName,
              subtitle: formatLongDate(DateTime.now()),
              actions: [
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh_rounded),
                ),
                if (profile.isManager)
                  OutlinedButton.icon(
                    onPressed: () => widget.onNavigate('payment'),
                    icon: const Icon(Icons.payments_outlined, size: 18),
                    label: const Text('Record payment'),
                  ),
              ],
              actionLabel: 'New contract',
              onActionPressed: () =>
                  widget.onNavigate('contract', action: 'new-contract'),
            ),
            const SizedBox(height: 24),
            FutureBuilder<DashboardData>(
              future: _data,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const ErpLoading();
                }
                if (snapshot.hasError) {
                  return ErpEmptyState.error(onRetry: _refresh);
                }
                return _DashboardBody(
                  data: snapshot.data!,
                  profile: profile,
                  onNavigate: widget.onNavigate,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) {
      return 'Good morning';
    }
    if (hour < 15) {
      return 'Good afternoon';
    }
    if (hour < 19) {
      return 'Good evening';
    }
    return 'Good night';
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.data,
    required this.profile,
    required this.onNavigate,
  });

  final DashboardData data;
  final AppProfile profile;
  final DashboardNavigate onNavigate;

  @override
  Widget build(BuildContext context) {
    final active = data.countWithStatus('Active');
    final pending = data.countWithStatus('Pending');
    final completed = data.countWithStatus('Completed');
    final collectedShare = data.contractValue <= 0
        ? 0
        : (data.collected / data.contractValue * 100).round();

    final stats = <Widget>[
      ErpStatCard(
        icon: Icons.description_outlined,
        label: 'Active contracts',
        value: '$active',
        caption: '$pending pending · $completed completed',
        onTap: () => onNavigate('contract'),
      ),
      Tooltip(
        message: formatRupiah(data.contractValue),
        child: ErpStatCard(
          icon: Icons.account_balance_outlined,
          label: 'Contract value',
          value: formatRupiahCompact(data.contractValue),
          caption: '${data.contracts.length} contracts in total',
          color: AppColors.secondary,
        ),
      ),
      Tooltip(
        message: formatRupiah(data.collected),
        child: ErpStatCard(
          icon: Icons.savings_outlined,
          label: 'Collected',
          value: formatRupiahCompact(data.collected),
          caption:
              '$collectedShare% of value · '
              '${formatRupiahCompact(data.collectedThisMonth)} this month',
          color: AppColors.success,
          onTap: () => onNavigate('payment'),
        ),
      ),
      Tooltip(
        message: formatRupiah(data.overdue),
        child: ErpStatCard(
          icon: Icons.warning_amber_rounded,
          label: 'Overdue',
          value: formatRupiahCompact(data.overdue),
          caption: data.overdueCount == 0
              ? 'Nothing overdue'
              : '${data.overdueCount} payment${data.overdueCount == 1 ? '' : 's'} late',
          color: data.overdueCount == 0 ? AppColors.success : AppColors.danger,
          onTap: () => onNavigate('payment'),
        ),
      ),
      if (!profile.isManager)
        Tooltip(
          message: formatRupiah(data.commissionTotal),
          child: ErpStatCard(
            icon: Icons.percent_rounded,
            label: 'My commission',
            value: formatRupiahCompact(data.commissionTotal),
            caption:
                '${formatRupiahCompact(data.commissionPaid)} paid to you so far',
            color: AppColors.warning,
            onTap: () => onNavigate('commission'),
          ),
        ),
    ];

    final duePanel = _DuePaymentsPanel(data: data, onNavigate: onNavigate);
    final sidePanels = Column(
      children: [
        _CollectionPanel(data: data),
        const SizedBox(height: 20),
        _StatusPanel(
          active: active,
          pending: pending,
          completed: completed,
          onTap: () => onNavigate('contract'),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ErpStatGrid(children: stats),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 900) {
              return Column(
                children: [duePanel, const SizedBox(height: 20), sidePanels],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: duePanel),
                const SizedBox(width: 20),
                Expanded(flex: 2, child: sidePanels),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle({required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _DuePaymentsPanel extends StatelessWidget {
  const _DuePaymentsPanel({required this.data, required this.onNavigate});

  final DashboardData data;
  final DashboardNavigate onNavigate;

  @override
  Widget build(BuildContext context) {
    final items = data.due.take(8).toList();

    return ErpPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelTitle(
            title: 'Payments due',
            subtitle: 'Overdue and due in the next 30 days',
            trailing: TextButton(
              onPressed: () => onNavigate('payment'),
              child: const Text('View all'),
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const ErpEmptyState(
              icon: Icons.event_available_rounded,
              title: 'All caught up',
              message: 'No payments are overdue or due in the next 30 days.',
              compact: true,
            )
          else
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _DueRow(
                item: items[i],
                onTap: () =>
                    onNavigate('payment', contractId: items[i].contract.id),
              ),
            ],
          if (data.due.length > items.length) ...[
            const SizedBox(height: 10),
            Text(
              '+ ${data.due.length - items.length} more',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class _DueRow extends StatelessWidget {
  const _DueRow({required this.item, required this.onTap});

  final DuePayment item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stage = item.stage;
    final isOverdue =
        stage.stateOn(DateTime.now()) == PaymentStageState.overdue;
    final accent = isOverdue ? AppColors.danger : AppColors.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    '${stage.dueDate.day}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: accent,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    _month(stage.dueDate.month),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: accent,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.contract.customerName} · ${stage.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${item.contract.contractNumber} · ${item.contract.projectTitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatRupiah(stage.amount),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                ErpStatusBadge(value: isOverdue ? 'Overdue' : 'Pending'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _month(int month) => const [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ][month - 1];
}

class _CollectionPanel extends StatelessWidget {
  const _CollectionPanel({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = data.contractValue;
    final pendingNotOverdue = (data.scheduledUnpaid - data.overdue)
        .clamp(0, double.infinity)
        .toDouble();
    final segments = [
      _Segment('Collected', data.collected, AppColors.success),
      _Segment('Scheduled', pendingNotOverdue, AppColors.warning),
      _Segment('Overdue', data.overdue, AppColors.danger),
      _Segment('Not scheduled', data.unscheduled, AppColors.border),
    ];
    final share = total <= 0 ? 0 : (data.collected / total * 100).round();

    return ErpPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PanelTitle(
            title: 'Collection',
            subtitle: 'Across all contract value',
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 132,
                height: 132,
                child: CustomPaint(
                  painter: _DonutPainter(segments, total),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$share%', style: theme.textTheme.headlineSmall),
                        Text('collected', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: [
                    for (final segment in segments)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: segment.color,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                segment.label,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Tooltip(
                              message: formatRupiah(segment.value),
                              child: Text(
                                formatRupiahCompact(segment.value),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Segment {
  const _Segment(this.label, this.value, this.color);

  final String label;
  final double value;
  final Color color;
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.segments, this.total);

  final List<_Segment> segments;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.surfaceTint;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, base);
    if (total <= 0) {
      return;
    }

    var start = -math.pi / 2;
    for (final segment in segments) {
      if (segment.value <= 0) {
        continue;
      }
      final sweep = (segment.value / total).clamp(0, 1) * math.pi * 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = segment.color;
      canvas.drawArc(arcRect, start, sweep.toDouble(), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.total != total || oldDelegate.segments != segments;
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.active,
    required this.pending,
    required this.completed,
    required this.onTap,
  });

  final int active;
  final int pending;
  final int completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = math.max(1, active + pending + completed);
    final rows = [
      ('Active', active, AppColors.success),
      ('Pending', pending, AppColors.warning),
      ('Completed', completed, AppColors.secondary),
    ];

    return ErpPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelTitle(
            title: 'Contracts by status',
            trailing: TextButton(onPressed: onTap, child: const Text('Open')),
          ),
          const SizedBox(height: 14),
          for (final (label, count, color) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(label, style: theme.textTheme.bodyMedium),
                      ),
                      Text(
                        '$count',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: count / total,
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceTint,
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

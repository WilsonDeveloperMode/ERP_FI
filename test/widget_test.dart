import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:erp_fi/auth/models/app_profile.dart';
import 'package:erp_fi/auth/pages/login_page.dart';
import 'package:erp_fi/commissions/models/commission_models.dart';
import 'package:erp_fi/dashboard/data/dashboard_repository.dart';
import 'package:erp_fi/payments/models/payment_stage.dart';
import 'package:erp_fi/shared/formatters.dart';
import 'package:erp_fi/shared/widgets/form_fields.dart';
import 'package:erp_fi/theme/app_theme.dart';

Widget _loginApp(SignInCallback onSignIn) => MaterialApp(
  theme: buildAppTheme(),
  home: LoginPage(onSignIn: onSignIn),
);

PaymentStage _stage(int n, String due, double amount, {bool paid = false}) {
  return PaymentStage.fromMap({
    'id': 's$n',
    'contract_id': 'c1',
    'stage_number': n,
    'due_date': due,
    'amount': amount,
    'status': paid ? 'Paid' : 'Pending',
    'paid_at': paid ? due : null,
  });
}

CommissionShare _share({required double amount, required double paid}) {
  return CommissionShare.fromMap({
    'contract_staff_id': 'cs1',
    'contract_id': 'c1',
    'contract_number': 'FI-1',
    'staff_id': 'u1',
    'staff_name': 'Tanty',
    'commission_pool': 10000000,
    'commission_percent': 50,
    'commission_amount': amount,
    'paid_amount': paid,
  });
}

void main() {
  group('login page', () {
    testWidgets('renders branding and email login', (tester) async {
      await tester.pumpWidget(_loginApp((_, _) async {}));

      expect(find.byType(Image), findsWidgets);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('sends email and password to sign in', (tester) async {
      String? email;
      String? password;
      await tester.pumpWidget(
        _loginApp((e, p) async {
          email = e;
          password = p;
        }),
      );

      await tester.enterText(
        find.byType(TextField).first,
        ' michelle@fi.test ',
      );
      await tester.enterText(find.byType(TextField).last, 'secret');
      await tester.ensureVisible(find.text('Login'));
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(email, 'michelle@fi.test');
      expect(password, 'secret');
    });

    testWidgets('asks for both fields when empty', (tester) async {
      var called = false;
      await tester.pumpWidget(_loginApp((_, _) async => called = true));

      await tester.ensureVisible(find.text('Login'));
      await tester.tap(find.text('Login'));
      await tester.pump();

      expect(called, isFalse);
      expect(find.text('Enter your email and password.'), findsOneWidget);
    });
  });

  group('payment stages', () {
    final today = DateTime(2026, 6, 15);

    test('pending stage past its due date is overdue', () {
      expect(
        _stage(1, '2026-06-14', 1).stateOn(today),
        PaymentStageState.overdue,
      );
      expect(
        _stage(1, '2026-06-15', 1).stateOn(today),
        PaymentStageState.pending,
      );
      expect(
        _stage(1, '2026-01-01', 1, paid: true).stateOn(today),
        PaymentStageState.paid,
      );
    });

    test('summary splits contract value into paid, pending, overdue', () {
      final summary = PaymentSummary(1000000000, [
        _stage(1, '2026-01-01', 200000000, paid: true),
        _stage(2, '2026-02-01', 200000000, paid: true),
        _stage(3, '2026-03-01', 200000000),
        _stage(4, '2026-07-01', 200000000),
      ], today);

      expect(summary.paid, 400000000);
      expect(summary.overdue, 200000000);
      expect(summary.pending, 200000000);
      expect(summary.unscheduled, 200000000);
      expect(summary.shareOf(summary.paid), 0.4);
    });
  });

  group('commission', () {
    test('pay state follows paid amount', () {
      expect(
        _share(amount: 5000000, paid: 0).payState,
        CommissionPayState.unpaid,
      );
      expect(
        _share(amount: 5000000, paid: 1000000).payState,
        CommissionPayState.partial,
      );
      expect(
        _share(amount: 5000000, paid: 5000000).payState,
        CommissionPayState.paid,
      );
      expect(_share(amount: 5000000, paid: 1000000).remaining, 4000000);
    });
  });

  group('dashboard', () {
    test('totals collected, overdue and due payments', () {
      DashboardContract contract(String id, double total, String status) =>
          DashboardContract.fromMap({
            'id': id,
            'contract_number': 'FI-$id',
            'customer_name': 'Bu Leny',
            'project_title': 'Kitchen',
            'status': status,
            'total_amount': total,
          });
      PaymentStage stage(
        String contractId,
        int n,
        String due,
        double amount, {
        String? paidAt,
      }) => PaymentStage.fromMap({
        'id': '$contractId-$n',
        'contract_id': contractId,
        'stage_number': n,
        'due_date': due,
        'amount': amount,
        'status': paidAt == null ? 'Pending' : 'Paid',
        'paid_at': paidAt,
      });

      final data = DashboardData(
        contracts: [
          contract('1', 1000, 'Active'),
          contract('2', 500, 'Pending'),
        ],
        stages: [
          stage('1', 1, '2026-05-01', 400, paidAt: '2026-06-02'),
          stage('1', 2, '2026-06-10', 300),
          stage('1', 3, '2026-07-01', 300),
          stage('2', 1, '2026-09-01', 200),
        ],
        commission: const [],
        today: DateTime(2026, 6, 15),
      );

      expect(data.contractValue, 1500);
      expect(data.collected, 400);
      expect(data.collectedThisMonth, 400);
      expect(data.overdue, 300);
      expect(data.overdueCount, 1);
      expect(data.unscheduled, 300);
      expect(data.outstanding, 1100);
      // Overdue first, then due within 30 days; September is too far out.
      expect(data.due.map((d) => d.stage.id), ['1-2', '1-3']);
      expect(data.countWithStatus('Active'), 1);
    });

    test('compact rupiah', () {
      expect(formatRupiahCompact(1250000000), 'Rp 1,25 M');
      expect(formatRupiahCompact(250000000), 'Rp 250 jt');
    });
  });

  group('formatting', () {
    test('reads rupiah input with separators', () {
      expect(parseRupiahInput('1.250.000.000'), 1250000000);
      expect(parseRupiahInput('Rp 200.000'), 200000);
      expect(parseRupiahInput(''), isNull);
      expect(parseRupiahInput('1.250.000,50'), 1250000.5);
      expect(parseRupiahInput('Rp 200.000,05'), 200000.05);
    });

    test('rupiah shown as xxx.xxx.xxx,xx', () {
      expect(formatRupiah(1250000000.5), endsWith('1.250.000.000,50'));
      expect(RupiahInputFormatter.formatTyped('1250000'), '1.250.000');
      expect(RupiahInputFormatter.formatTyped('1.250.000,'), '1.250.000,');
      expect(RupiahInputFormatter.formatTyped('1250000,567'), '1.250.000,56');
      expect(RupiahInputFormatter.formatTyped(''), '');
    });

    test('roles: admin and finance are managers', () {
      AppProfile profile(String role) =>
          AppProfile.fromMap({'id': 'u', 'full_name': 'A', 'role': role});
      expect(profile('admin').isManager, isTrue);
      expect(profile('finance').isManager, isTrue);
      expect(profile('staff').isManager, isFalse);
      expect(profile('unknown').role, AppRole.staff);
    });
  });
}

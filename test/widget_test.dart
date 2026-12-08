import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:accordadvisory/main.dart';
import 'package:accordadvisory/models/consultant_post.dart';
import 'package:accordadvisory/services/advisory_repository.dart';
import 'package:accordadvisory/services/tax_calculator_service.dart';

void main() {
  group('TaxCalculatorService (FBR FY 2025-26)', () {
    test('Salaried income up to 600,000 is tax-free', () {
      final res = TaxCalculatorService.calculate(
        category: TaxCategory.salaried,
        incomeAmount: 50000,
        isMonthlyInput: true,
      );
      expect(res.annualIncome, 600000);
      expect(res.totalAnnualTax, 0);
      expect(res.surchargeAnnualTax, 0);
    });

    test('Salaried income 3,000,000/yr matches 23% slab', () {
      // 116,000 + 23% of (3,000,000 - 2,200,000) = 116,000 + 184,000 = 300,000
      final res = TaxCalculatorService.calculate(
        category: TaxCategory.salaried,
        incomeAmount: 250000,
        isMonthlyInput: true,
      );
      expect(res.annualIncome, 3000000);
      expect(res.totalAnnualTax, closeTo(300000, 0.01));
      expect(res.totalMonthlyTax, closeTo(25000, 0.01));
    });

    test('Salaried income > 10M adds 9% surcharge', () {
      // 616,000 + 35% of (12,000,000 - 4,100,000 = 7,900,000) = 616,000 + 2,765,000 = 3,381,000
      // Surcharge 9% = 304,290 -> Total = 3,685,290
      final res = TaxCalculatorService.calculate(
        category: TaxCategory.salaried,
        incomeAmount: 12000000,
        isMonthlyInput: false,
      );
      expect(res.baseAnnualTax, closeTo(3381000, 0.01));
      expect(res.surchargeAnnualTax, closeTo(304290, 0.01));
      expect(res.totalAnnualTax, closeTo(3685290, 0.01));
    });

    test('Business/AOP 1,500,000/yr matches 20% slab', () {
      // 90,000 + 20% of (1,500,000 - 1,200,000) = 90,000 + 60,000 = 150,000
      final res = TaxCalculatorService.calculate(
        category: TaxCategory.businessAop,
        incomeAmount: 1500000,
        isMonthlyInput: false,
      );
      expect(res.totalAnnualTax, closeTo(150000, 0.01));
    });

    test('Freelancer PSEB 0.25% & Non-PSEB 1% FTR', () {
      final pseb = TaxCalculatorService.calculate(
        category: TaxCategory.freelancerPseb,
        incomeAmount: 4000000,
        isMonthlyInput: false,
      );
      expect(pseb.totalAnnualTax, closeTo(10000, 0.01));

      final nonPseb = TaxCalculatorService.calculate(
        category: TaxCategory.freelancerNonPseb,
        incomeAmount: 4000000,
        isMonthlyInput: false,
      );
      expect(nonPseb.totalAnnualTax, closeTo(40000, 0.01));
    });
  });

  group('AdvisoryRepository & App Widget Tests', () {
    test('Creating a post increments active consultant client count', () async {
      final repo = AdvisoryRepository(firebaseEnabled: false);
      final ceo = repo.ceo!;
      final beforeClients = ceo.totalClients;

      repo.signInAsDemoConsultant(ceo);
      await repo.createPost(
        category: PostCategory.clientMilestone,
        title: 'Filed 5 Corporate Returns',
        content: 'Completed filings for 5 corporate clients.',
        newClientsCount: 5,
      );

      expect(repo.posts.first.title, 'Filed 5 Corporate Returns');
      expect(repo.ceo!.totalClients, beforeClients + 5);
    });

    testWidgets('Customer window shows CEO, consultants, and opens Tax Calc',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = AdvisoryRepository(firebaseEnabled: false);
      await tester.pumpWidget(AccordAdvisoryApp(repository: repo));
      await tester.pumpAndSettle();

      // Customer window is shown by default with CEO spotlight & consultants.
      expect(find.text('Accord Advisory Group'), findsOneWidget);
      expect(find.text('Executive Leadership'), findsOneWidget);
      expect(find.text('Zain Ul Abideen'), findsOneWidget);
      expect(find.text('Contact CEO'), findsOneWidget);

      // Open Tax Calculator via hero CTA.
      await tester.tap(find.text('Open FBR Tax Calculator'));
      await tester.pumpAndSettle();

      expect(find.text('Pakistan FBR Income Tax Calculator'), findsOneWidget);
      expect(find.text('Calculated Tax Summary'), findsOneWidget);
    });
  });
}

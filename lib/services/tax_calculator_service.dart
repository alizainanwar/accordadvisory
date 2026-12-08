enum TaxCategory {
  salaried(
    'Salaried Individual',
    'Applies when salary exceeds 75% of total taxable income (FY 2025-26).',
  ),
  businessAop(
    'Business / AOP / Non-Salaried',
    'Applies to sole proprietors, traders, partnerships & non-salaried earners.',
  ),
  freelancerPseb(
    'Freelancer / IT Export (PSEB)',
    '0.25% Final Tax Regime under Section 154A for PSEB-registered IT exporters.',
  ),
  freelancerNonPseb(
    'Freelancer / IT Export (Non-PSEB)',
    '1.00% Final Tax Regime under Section 154A for non-PSEB IT/service exports.',
  );

  const TaxCategory(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

class TaxSlabRow {
  final double minIncome;
  final double? maxIncome;
  final double fixedTax;
  final double ratePercent;
  final String label;

  const TaxSlabRow({
    required this.minIncome,
    required this.maxIncome,
    required this.fixedTax,
    required this.ratePercent,
    required this.label,
  });

  bool matches(double annualIncome) {
    if (annualIncome < minIncome) return false;
    if (maxIncome == null) return true;
    return annualIncome <= maxIncome!;
  }
}

class TaxCalculationResult {
  final TaxCategory category;
  final double annualIncome;
  final double monthlyIncome;
  final double baseAnnualTax;
  final double surchargeAnnualTax;
  final double totalAnnualTax;
  final double totalMonthlyTax;
  final double netAnnualIncome;
  final double netMonthlyIncome;
  final double effectiveRatePercent;
  final String appliedSlabDescription;
  final int activeSlabIndex;
  final List<TaxSlabRow> slabs;

  const TaxCalculationResult({
    required this.category,
    required this.annualIncome,
    required this.monthlyIncome,
    required this.baseAnnualTax,
    required this.surchargeAnnualTax,
    required this.totalAnnualTax,
    required this.totalMonthlyTax,
    required this.netAnnualIncome,
    required this.netMonthlyIncome,
    required this.effectiveRatePercent,
    required this.appliedSlabDescription,
    required this.activeSlabIndex,
    required this.slabs,
  });
}

class TaxCalculatorService {
  static const List<TaxSlabRow> salariedSlabs = [
    TaxSlabRow(
      minIncome: 0,
      maxIncome: 600000,
      fixedTax: 0,
      ratePercent: 0,
      label: 'Up to Rs. 600,000 — 0%',
    ),
    TaxSlabRow(
      minIncome: 600001,
      maxIncome: 1200000,
      fixedTax: 0,
      ratePercent: 1,
      label: 'Rs. 600,001 – 1,200,000 — 1% over 600k',
    ),
    TaxSlabRow(
      minIncome: 1200001,
      maxIncome: 2200000,
      fixedTax: 6000,
      ratePercent: 11,
      label: 'Rs. 1,200,001 – 2,200,000 — Rs. 6k + 11% over 1.2M',
    ),
    TaxSlabRow(
      minIncome: 2200001,
      maxIncome: 3200000,
      fixedTax: 116000,
      ratePercent: 23,
      label: 'Rs. 2,200,001 – 3,200,000 — Rs. 116k + 23% over 2.2M',
    ),
    TaxSlabRow(
      minIncome: 3200001,
      maxIncome: 4100000,
      fixedTax: 346000,
      ratePercent: 30,
      label: 'Rs. 3,200,001 – 4,100,000 — Rs. 346k + 30% over 3.2M',
    ),
    TaxSlabRow(
      minIncome: 4100001,
      maxIncome: null,
      fixedTax: 616000,
      ratePercent: 35,
      label: 'Above Rs. 4,100,000 — Rs. 616k + 35% over 4.1M',
    ),
  ];

  static const List<TaxSlabRow> businessSlabs = [
    TaxSlabRow(
      minIncome: 0,
      maxIncome: 600000,
      fixedTax: 0,
      ratePercent: 0,
      label: 'Up to Rs. 600,000 — 0%',
    ),
    TaxSlabRow(
      minIncome: 600001,
      maxIncome: 1200000,
      fixedTax: 0,
      ratePercent: 15,
      label: 'Rs. 600,001 – 1,200,000 — 15% over 600k',
    ),
    TaxSlabRow(
      minIncome: 1200001,
      maxIncome: 1600000,
      fixedTax: 90000,
      ratePercent: 20,
      label: 'Rs. 1,200,001 – 1,600,000 — Rs. 90k + 20% over 1.2M',
    ),
    TaxSlabRow(
      minIncome: 1600001,
      maxIncome: 3200000,
      fixedTax: 170000,
      ratePercent: 30,
      label: 'Rs. 1,600,001 – 3,200,000 — Rs. 170k + 30% over 1.6M',
    ),
    TaxSlabRow(
      minIncome: 3200001,
      maxIncome: 5600000,
      fixedTax: 650000,
      ratePercent: 40,
      label: 'Rs. 3,200,001 – 5,600,000 — Rs. 650k + 40% over 3.2M',
    ),
    TaxSlabRow(
      minIncome: 5600001,
      maxIncome: null,
      fixedTax: 1610000,
      ratePercent: 45,
      label: 'Above Rs. 5,600,000 — Rs. 1.61M + 45% over 5.6M',
    ),
  ];

  static TaxCalculationResult calculate({
    required TaxCategory category,
    required double incomeAmount,
    required bool isMonthlyInput,
  }) {
    final safeInput = incomeAmount < 0 ? 0.0 : incomeAmount;
    final annualIncome = isMonthlyInput ? safeInput * 12 : safeInput;
    final monthlyIncome = annualIncome / 12;

    if (category == TaxCategory.freelancerPseb ||
        category == TaxCategory.freelancerNonPseb) {
      final rate = category == TaxCategory.freelancerPseb ? 0.25 : 1.0;
      final totalAnnualTax = annualIncome * (rate / 100);
      final slab = TaxSlabRow(
        minIncome: 0,
        maxIncome: null,
        fixedTax: 0,
        ratePercent: rate,
        label: 'Flat $rate% Final Tax (Sec 154A on IT Export Remittances)',
      );
      return TaxCalculationResult(
        category: category,
        annualIncome: annualIncome,
        monthlyIncome: monthlyIncome,
        baseAnnualTax: totalAnnualTax,
        surchargeAnnualTax: 0,
        totalAnnualTax: totalAnnualTax,
        totalMonthlyTax: totalAnnualTax / 12,
        netAnnualIncome: annualIncome - totalAnnualTax,
        netMonthlyIncome: (annualIncome - totalAnnualTax) / 12,
        effectiveRatePercent: annualIncome > 0 ? rate : 0,
        appliedSlabDescription: slab.label,
        activeSlabIndex: 0,
        slabs: [slab],
      );
    }

    final slabs = category == TaxCategory.salaried ? salariedSlabs : businessSlabs;
    var activeIndex = 0;
    for (var i = 0; i < slabs.length; i++) {
      if (slabs[i].matches(annualIncome)) {
        activeIndex = i;
        break;
      }
    }

    final slab = slabs[activeIndex];
    final threshold = slab.minIncome > 0 ? slab.minIncome - 1 : 0.0;
    final taxableExcess =
        annualIncome > threshold ? (annualIncome - threshold) : 0.0;
    final baseAnnualTax = slab.fixedTax + (taxableExcess * slab.ratePercent / 100);

    // High-income surcharge above Rs. 10,000,000: 9% for Salaried, 10% for Business/AOP.
    double surcharge = 0;
    if (annualIncome > 10000000) {
      final surchargeRate = category == TaxCategory.salaried ? 0.09 : 0.10;
      surcharge = baseAnnualTax * surchargeRate;
    }

    final totalAnnualTax = baseAnnualTax + surcharge;
    final effectiveRate =
        annualIncome > 0 ? (totalAnnualTax / annualIncome) * 100 : 0.0;

    return TaxCalculationResult(
      category: category,
      annualIncome: annualIncome,
      monthlyIncome: monthlyIncome,
      baseAnnualTax: baseAnnualTax,
      surchargeAnnualTax: surcharge,
      totalAnnualTax: totalAnnualTax,
      totalMonthlyTax: totalAnnualTax / 12,
      netAnnualIncome: annualIncome - totalAnnualTax,
      netMonthlyIncome: (annualIncome - totalAnnualTax) / 12,
      effectiveRatePercent: effectiveRate,
      appliedSlabDescription: slab.label,
      activeSlabIndex: activeIndex,
      slabs: slabs,
    );
  }
}
